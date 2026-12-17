// Copyright Sierra

import Foundation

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
    package let source: Source

    static let noResponse = ExperienceBootstrapResult(response: nil, source: .noResponse)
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

    private static let requestDeadline: TimeInterval = 3

    private enum FetchOutcome {
        case ready(response: [String: Any])
        case failed(reason: String)
    }

    private let urlSession: URLSession
    private let lock = NSLock()
    // Guarded by `lock`.
    private var cache: [String: [String: Any]] = [:]
    // Guarded by `lock`. Cache keys with a background refresh in flight.
    private var refreshingKeys: Set<String> = []

    package init(urlSession: URLSession) {
        self.urlSession = urlSession
    }

    /// Calls `completion` on the main queue.
    package func fetch(
        config: AgentConfig,
        userIdentityToken: String?,
        completion: @escaping (ExperienceBootstrapResult) -> Void
    ) {
        let key = Self.cacheKey(config)
        let (cached, startRefresh) = withLock { () -> (ExperienceBootstrapResult?, Bool) in
            guard let cached = cachedResult(key: key) else {
                return (nil, false)
            }
            return (cached, refreshingKeys.insert(key).inserted)
        }
        if let cached {
            Self.log("event=cache_hit")
            DispatchQueue.main.async { completion(cached) }
            if startRefresh {
                send(config: config, userIdentityToken: userIdentityToken, key: key) { [weak self] _ in
                    self?.endRefresh(key: key)
                }
            }
            return
        }
        send(config: config, userIdentityToken: userIdentityToken, key: key) { result in
            DispatchQueue.main.async { completion(result) }
        }
    }

    // `context` is a strict server schema, so servers reject keys they do not know. Add
    // `context.platform` (CH-2461) only after the server that accepts it is live in every region.
    private static func requestBody(
        config: AgentConfig,
        userIdentityToken: String?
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
        return body
    }

    private static func cacheKey(_ config: AgentConfig) -> String {
        "\(config.apiHost.rawValue)|\(config.token)|\(config.target ?? "")"
    }

    /// Calls `completion` on a URLSession queue.
    private func send(
        config: AgentConfig,
        userIdentityToken: String?,
        key: String,
        completion: @escaping (ExperienceBootstrapResult) -> Void
    ) {
        Self.log("event=request")
        guard let url = URL(string: "\(config.apiHost.embedBaseURL)/-/api/bootstrap"),
              let body = try? JSONSerialization.data(withJSONObject: Self.requestBody(
                  config: config,
                  userIdentityToken: userIdentityToken
              )) else {
            completion(fallback(key: key, reason: "invalid_request"))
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
            case let .ready(readyResponse):
                self.withLock { self.cache[key] = readyResponse }
                Self.log("event=response")
                completion(ExperienceBootstrapResult(response: readyResponse, source: .network))
            case let .failed(reason):
                completion(self.fallback(key: key, reason: reason))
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
        var response = json
        // The session is per request, so it is never cached or shared.
        response["session"] = nil
        return .ready(response: response)
    }

    private func fallback(key: String, reason: String) -> ExperienceBootstrapResult {
        let cached = withLock { cachedResult(key: key) }
        Self.log("event=failure reason=\(reason) fallback=\(cached == nil ? "app" : "cache")")
        return cached ?? .noResponse
    }

    /// Caller holds `lock`.
    private func cachedResult(key: String) -> ExperienceBootstrapResult? {
        cache[key].map { ExperienceBootstrapResult(response: $0, source: .cache) }
    }

    private func endRefresh(key: String) {
        withLock { _ = refreshingKeys.remove(key) }
    }

    private func withLock<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    private static func log(_ fields: String) {
        debugLog("ExperienceBootstrap: platform=ios \(fields)")
    }
}
