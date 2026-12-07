// Copyright Sierra

import Foundation

/// A capability a caller needs from Experience Bootstrap (`POST /-/api/bootstrap`).
package enum ExperienceBootstrapCapability: Hashable {
    /// A short-lived direct SVP access token, which the server mints only for allowlisted agents.
    case accessToken
    // `requestedCapabilities` and `context` are strict server schemas, so servers reject keys they
    // do not know. Add `nativeVoice`, `nativeChat`, and `context.platform` (CH-2461) only after the
    // server that accepts them is live in every region.
}

/// What one bootstrap fetch produced.
package struct ExperienceBootstrapResult {
    package enum Source {
        case network
        case cache
        /// Neither the network nor the cache had a response, so the caller uses its app values.
        case noResponse
    }

    /// The last `ready` response, without its per-request `session` object.
    package let response: [String: Any]?
    /// Set only when the caller requested `.accessToken` and the token is not near expiry.
    package let accessToken: String?
    package let source: Source

    static let noResponse = ExperienceBootstrapResult(response: nil, accessToken: nil, source: .noResponse)
}

/// The one Experience Bootstrap client that voice and chat share. It caches the last `ready`
/// response per host, agent token, and release target. A fetch that the cache can satisfy completes
/// at once and refreshes the cache in the background. Otherwise it waits for the network, at most
/// `requestDeadline`, and on failure falls back to the cache and then to nothing, so the caller uses
/// its app values.
package final class ExperienceBootstrapClient {
    package static let shared: ExperienceBootstrapClient = {
        // A URLRequest timeout is an idle timeout that resets as data arrives, so cap the whole request instead.
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForResource = ExperienceBootstrapClient.requestDeadline
        return ExperienceBootstrapClient(urlSession: URLSession(configuration: configuration))
    }()

    /// A cached access token is handed out only while more than this much time remains.
    package static let accessTokenRefreshMargin: TimeInterval = 60
    package static let requestDeadline: TimeInterval = 3
    // The schema allows fractional seconds, which the default formatter rejects.
    private static let expiryFormatters: [ISO8601DateFormatter] = {
        let fractional = ISO8601DateFormatter()
        fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return [ISO8601DateFormatter(), fractional]
    }()

    private struct CachedAccessToken {
        let token: String
        let expiresAt: Date
    }

    private enum AccessTokenState {
        /// Never requested, dropped after a rejection, or minted with an unreadable expiry.
        case unknown
        /// The last request for a token got a `ready` response without one, as for a bot that is not
        /// allowlisted.
        case unavailable
        case available(CachedAccessToken)
    }

    private struct CacheEntry {
        let response: [String: Any]
        let accessToken: AccessTokenState
    }

    private struct ParsedAccessToken {
        let token: String
        let expiresAt: String?
    }

    private enum FetchOutcome {
        case ready(response: [String: Any], accessToken: ParsedAccessToken?)
        case failed(reason: String)
    }

    private let urlSession: URLSession
    private let now: () -> Date
    private let lock = NSLock()
    // Guarded by `lock`.
    private var cache: [String: CacheEntry] = [:]
    // Guarded by `lock`. Cache keys with a background refresh in flight.
    private var refreshingKeys: Set<String> = []

    package init(urlSession: URLSession, now: @escaping () -> Date = Date.init) {
        self.urlSession = urlSession
        self.now = now
    }

    /// Calls `completion` on the main queue.
    package func fetch(
        config: AgentConfig,
        userIdentityToken: String?,
        capabilities: Set<ExperienceBootstrapCapability>,
        completion: @escaping (ExperienceBootstrapResult) -> Void
    ) {
        let key = Self.cacheKey(config)
        let (cached, startRefresh) = withLock { () -> (ExperienceBootstrapResult?, Bool) in
            guard let cached = cachedResult(key: key, capabilities: capabilities, requireAccessToken: true) else {
                return (nil, false)
            }
            return (cached, refreshingKeys.insert(key).inserted)
        }
        if let cached {
            Self.log("event=cache_hit capabilities=\(Self.describe(capabilities))")
            DispatchQueue.main.async { completion(cached) }
            if startRefresh {
                // A cached token is still good, so the refresh does not mint another: every mint
                // counts against the server's per-IP and per-bot limits. Without one, the refresh asks
                // again, so a bot added to the allowlist gets a token on a later connection.
                let refreshCapabilities = cached.accessToken == nil ? capabilities : capabilities.subtracting([.accessToken])
                send(config: config, userIdentityToken: userIdentityToken, capabilities: refreshCapabilities, key: key) { [weak self] _ in
                    self?.endRefresh(key: key)
                }
            }
            return
        }
        send(config: config, userIdentityToken: userIdentityToken, capabilities: capabilities, key: key) { result in
            DispatchQueue.main.async { completion(result) }
        }
    }

    /// Drops the cached access token, for example after the SVP handshake rejected it, so no later
    /// fetch hands it out again. The cached response stays.
    package func invalidateAccessToken(config: AgentConfig) {
        let key = Self.cacheKey(config)
        withLock {
            guard let entry = cache[key] else { return }
            cache[key] = CacheEntry(response: entry.response, accessToken: .unknown)
        }
    }

    package static func requestBody(
        config: AgentConfig,
        userIdentityToken: String?,
        capabilities: Set<ExperienceBootstrapCapability>
    ) -> [String: Any] {
        var context: [String: Any] = [
            // The server requires a canonical lowercase UUID.
            "sessionId": UUID().uuidString.lowercased(),
            "isNativeMobile": true,
        ]
        if let userIdentityToken, !userIdentityToken.isEmpty {
            context["userIdentityToken"] = userIdentityToken
        }
        var body: [String: Any] = [
            "agentToken": config.token,
            "context": context,
        ]
        if let target = config.target, !target.isEmpty {
            body["release"] = target
        }
        var requestedCapabilities: [String: Any] = [:]
        for capability in capabilities {
            switch capability {
            case .accessToken:
                requestedCapabilities["accessToken"] = ["enabled": true]
            }
        }
        if !requestedCapabilities.isEmpty {
            body["requestedCapabilities"] = requestedCapabilities
        }
        return body
    }

    private static func cacheKey(_ config: AgentConfig) -> String {
        "\(config.apiHost.rawValue)|\(config.token)|\(config.target ?? "")"
    }

    /// Calls `completion` on a URLSession queue.
    private func send(
        config: AgentConfig,
        userIdentityToken: String?,
        capabilities: Set<ExperienceBootstrapCapability>,
        key: String,
        completion: @escaping (ExperienceBootstrapResult) -> Void
    ) {
        Self.log("event=request capabilities=\(Self.describe(capabilities))")
        guard let url = URL(string: "\(config.apiHost.embedBaseURL)/-/api/bootstrap"),
              let body = try? JSONSerialization.data(withJSONObject: Self.requestBody(
                  config: config,
                  userIdentityToken: userIdentityToken,
                  capabilities: capabilities
              )) else {
            completion(fallback(key: key, capabilities: capabilities, reason: "invalid_request"))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(getUserAgent(isWebView: false), forHTTPHeaderField: "User-Agent")
        urlSession.dataTask(with: request) { [weak self] data, response, error in
            guard let self else {
                completion(.noResponse)
                return
            }
            switch Self.parse(data: data, response: response, error: error) {
            case let .ready(readyResponse, accessToken):
                let result = self.store(
                    key: key,
                    response: readyResponse,
                    accessToken: accessToken,
                    requestedAccessToken: capabilities.contains(.accessToken)
                )
                Self.log("event=response hasAccessToken=\(result.accessToken != nil)")
                completion(result)
            case let .failed(reason):
                completion(self.fallback(key: key, capabilities: capabilities, reason: reason))
            }
        }.resume()
    }

    private static func parse(data: Data?, response: URLResponse?, error: Error?) -> FetchOutcome {
        if let error {
            return .failed(reason: (error as? URLError)?.code == .timedOut ? "deadline" : "network")
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else {
            return .failed(reason: "status_\(status)")
        }
        guard let data,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              json["status"] as? String == "ready" else {
            return .failed(reason: "not_ready")
        }
        var accessToken: ParsedAccessToken?
        if let session = json["session"] as? [String: Any],
           let tokenJSON = session["accessToken"] as? [String: Any],
           let token = tokenJSON["token"] as? String, !token.isEmpty {
            accessToken = ParsedAccessToken(token: token, expiresAt: tokenJSON["expiresAt"] as? String)
        }
        var response = json
        // The session is per request, so it is never cached or shared.
        response["session"] = nil
        return .ready(response: response, accessToken: accessToken)
    }

    private func store(
        key: String,
        response: [String: Any],
        accessToken: ParsedAccessToken?,
        requestedAccessToken: Bool
    ) -> ExperienceBootstrapResult {
        var receivedState = AccessTokenState.unavailable
        if let accessToken {
            // A token with an unreadable expiry is still good for this session; it just isn't cached.
            receivedState = .unknown
            if let expiresAtString = accessToken.expiresAt,
               let expiresAt = Self.expiryFormatters.lazy.compactMap({ $0.date(from: expiresAtString) }).first {
                receivedState = .available(CachedAccessToken(token: accessToken.token, expiresAt: expiresAt))
            } else {
                Self.log("event=uncached_token reason=unreadable_expiry")
            }
        }
        return withLock {
            // A response to a request without `accessToken` says nothing about the token, so keep the
            // cached state. A response to a request with it replaces the state.
            let keptToken = requestedAccessToken ? receivedState : cache[key]?.accessToken ?? .unknown
            cache[key] = CacheEntry(response: response, accessToken: keptToken)
            return ExperienceBootstrapResult(
                response: response,
                accessToken: requestedAccessToken ? accessToken?.token : nil,
                source: .network
            )
        }
    }

    private func fallback(
        key: String,
        capabilities: Set<ExperienceBootstrapCapability>,
        reason: String
    ) -> ExperienceBootstrapResult {
        let cached = withLock { cachedResult(key: key, capabilities: capabilities, requireAccessToken: false) }
        Self.log("event=failure reason=\(reason) fallback=\(cached == nil ? "app" : "cache")")
        return cached ?? .noResponse
    }

    /// Caller holds `lock`. With `requireAccessToken`, a caller that requested `.accessToken` gets a
    /// result only when the cache holds a token that is not near expiry, or knows that bootstrap
    /// gives none for this key.
    private func cachedResult(
        key: String,
        capabilities: Set<ExperienceBootstrapCapability>,
        requireAccessToken: Bool
    ) -> ExperienceBootstrapResult? {
        guard let entry = cache[key] else { return nil }
        var token: String?
        if capabilities.contains(.accessToken) {
            switch entry.accessToken {
            case let .available(cached) where cached.expiresAt.timeIntervalSince(now()) > Self.accessTokenRefreshMargin:
                token = cached.token
            case .unavailable:
                break
            case .available, .unknown:
                if requireAccessToken {
                    return nil
                }
            }
        }
        return ExperienceBootstrapResult(response: entry.response, accessToken: token, source: .cache)
    }

    private func endRefresh(key: String) {
        withLock { _ = refreshingKeys.remove(key) }
    }

    private func withLock<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    private static func describe(_ capabilities: Set<ExperienceBootstrapCapability>) -> String {
        capabilities.contains(.accessToken) ? "accessToken" : "none"
    }

    private static func log(_ fields: String) {
        debugLog("ExperienceBootstrap: platform=ios \(fields)")
    }
}
