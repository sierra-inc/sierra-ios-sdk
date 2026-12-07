// Copyright Sierra

import XCTest
@testable import SierraSDK

final class ExperienceBootstrapClientTests: XCTestCase {
    // A background refresh can outlive its test, so each test uses its own agent token and reads
    // only the requests for that token.
    private var config = AgentConfig(token: "agent-token")
    private var now = Date(timeIntervalSince1970: 1_800_000_000)
    private lazy var client = ExperienceBootstrapClient(urlSession: BootstrapStubProtocol.session(), now: { [unowned self] in self.now })

    override func setUp() {
        super.setUp()
        config = AgentConfig(token: "agent-\(UUID().uuidString.lowercased())", target: "staging-target")
    }

    func testReusesTokenUntilItNearsExpiryThenFetchesAgain() throws {
        let expiresAt = now.addingTimeInterval(600)
        BootstrapStubProtocol.respond(to: config.token) { count in
            .ok(Self.tokenResponse(token: "token-\(count)", expiresAt: expiresAt))
        }

        let first = fetch([.accessToken])
        XCTAssertEqual(first.accessToken, "token-1")
        XCTAssertEqual(first.source, .network)
        XCTAssertNil(first.response?["session"])

        let request = try XCTUnwrap(BootstrapStubProtocol.requestBodies(for: config.token).first)
        XCTAssertEqual(request["agentToken"] as? String, config.token)
        XCTAssertEqual(request["release"] as? String, "staging-target")
        let context = try XCTUnwrap(request["context"] as? [String: Any])
        XCTAssertEqual(context["isNativeMobile"] as? Bool, true)
        XCTAssertEqual(context["userIdentityToken"] as? String, "user-identity-token")
        let sessionID = try XCTUnwrap(context["sessionId"] as? String)
        XCTAssertEqual(sessionID, sessionID.lowercased())
        let capabilities = try XCTUnwrap(request["requestedCapabilities"] as? [String: Any])
        XCTAssertEqual((capabilities["accessToken"] as? [String: Any])?["enabled"] as? Bool, true)

        // A cache hit answers at once and refreshes the response in the background without minting a token.
        let second = fetch([.accessToken])
        XCTAssertEqual(second.accessToken, "token-1")
        XCTAssertEqual(second.source, .cache)

        // Every token expires at `expiresAt`, so the cache has none left whether or not the refresh finished.
        now = expiresAt.addingTimeInterval(-ExperienceBootstrapClient.accessTokenRefreshMargin)
        let third = fetch([.accessToken])
        XCTAssertEqual(third.source, .network)
        XCTAssertNotEqual(third.accessToken, "token-1")
    }

    func testCachesTokenWhoseExpiryHasFractionalSeconds() {
        let expiresAt = now.addingTimeInterval(600)
        BootstrapStubProtocol.respond(to: config.token) { count in
            .ok(Self.tokenResponse(token: "token-\(count)", expiresAt: expiresAt, fractionalSeconds: true))
        }

        XCTAssertEqual(fetch([.accessToken]).accessToken, "token-1")
        XCTAssertEqual(fetch([.accessToken]).source, .cache)
    }

    func testAnswersFromTheCacheWhenBootstrapGivesNoToken() {
        BootstrapStubProtocol.respond(to: config.token) { _ in
            .ok(#"{"status":"ready","experience":{},"session":{"id":"session"}}"#)
        }

        XCTAssertNil(fetch([.accessToken]).accessToken)

        // A bot that is not allowlisted gets no token, so later connections do not wait on bootstrap.
        let second = fetch([.accessToken])
        XCTAssertNil(second.accessToken)
        XCTAssertEqual(second.source, .cache)
    }

    func testRequestWithoutAccessTokenOmitsItAndKeepsTheCachedToken() {
        let tokenResponse = Self.tokenResponse(token: "token-1", expiresAt: now.addingTimeInterval(600))
        BootstrapStubProtocol.respond(to: config.token) { count in
            count == 1 ? .ok(tokenResponse) : .ok(#"{"status":"ready","experience":{}}"#)
        }
        XCTAssertEqual(fetch([.accessToken]).accessToken, "token-1")

        let otherConfig = AgentConfig(token: "agent-\(UUID().uuidString.lowercased())")
        BootstrapStubProtocol.respond(to: otherConfig.token) { _ in .ok(#"{"status":"ready","experience":{}}"#) }
        let withoutToken = fetch([], config: otherConfig)
        XCTAssertNil(withoutToken.accessToken)
        XCTAssertNil(BootstrapStubProtocol.requestBodies(for: otherConfig.token).first?["requestedCapabilities"])

        XCTAssertNil(fetch([]).accessToken)
        XCTAssertEqual(fetch([.accessToken]).accessToken, "token-1")
    }

    func testFallsBackToTheCachedResponseWhenBootstrapFails() throws {
        BootstrapStubProtocol.respond(to: config.token) { count in
            count == 1 ? .ok(#"{"status":"ready","experience":{"agent":{"token":"agent-token"}}}"#) : .status(500)
        }
        XCTAssertEqual(fetch([]).source, .network)

        // A token request misses the cache, so it waits for the network and falls back on failure.
        let fallback = fetch([.accessToken])
        XCTAssertEqual(fallback.source, .cache)
        let experience = try XCTUnwrap(fallback.response?["experience"] as? [String: Any])
        XCTAssertEqual((experience["agent"] as? [String: Any])?["token"] as? String, "agent-token")
        XCTAssertNil(fallback.accessToken)

        let otherConfig = AgentConfig(token: "agent-\(UUID().uuidString.lowercased())")
        BootstrapStubProtocol.respond(to: otherConfig.token) { _ in .status(500) }
        let uncached = fetch([], config: otherConfig)
        XCTAssertEqual(uncached.source, .noResponse)
        XCTAssertNil(uncached.response)
    }

    private func fetch(_ capabilities: Set<ExperienceBootstrapCapability>, config: AgentConfig? = nil) -> ExperienceBootstrapResult {
        let fetched = expectation(description: "bootstrap fetched")
        var result: ExperienceBootstrapResult?
        client.fetch(config: config ?? self.config, userIdentityToken: "user-identity-token", capabilities: capabilities) { value in
            result = value
            fetched.fulfill()
        }
        wait(for: [fetched], timeout: 5)
        return result ?? .noResponse
    }

    private static func tokenResponse(token: String, expiresAt: Date, fractionalSeconds: Bool = false) -> String {
        let formatter = ISO8601DateFormatter()
        if fractionalSeconds {
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        }
        let expiresAtString = formatter.string(from: expiresAt)
        return #"{"status":"ready","experience":{},"session":{"id":"session","accessToken":{"token":"\#(token)","expiresAt":"\#(expiresAtString)","scope":"voice"}}}"#
    }
}

private final class BootstrapStubProtocol: URLProtocol {
    enum Reply {
        case ok(String)
        case status(Int)
    }

    private static let lock = NSLock()
    // Guarded by `lock`, keyed by agent token.
    private static var bodies: [String: [[String: Any]]] = [:]
    private static var replies: [String: (Int) -> Reply] = [:]

    static func session() -> URLSession {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [BootstrapStubProtocol.self]
        return URLSession(configuration: configuration)
    }

    /// `reply` gets the 1-based number of the request for `agentToken`.
    static func respond(to agentToken: String, with reply: @escaping (Int) -> Reply) {
        lock.lock()
        replies[agentToken] = reply
        lock.unlock()
    }

    static func requestBodies(for agentToken: String) -> [[String: Any]] {
        lock.lock()
        defer { lock.unlock() }
        return bodies[agentToken] ?? []
    }

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        // URLSession moves httpBody to httpBodyStream before a URLProtocol sees the request.
        let body = request.httpBodyStream.map(Self.readAll) ?? request.httpBody ?? Data()
        let json = (try? JSONSerialization.jsonObject(with: body) as? [String: Any]) ?? [:]
        let agentToken = json["agentToken"] as? String ?? ""
        Self.lock.lock()
        Self.bodies[agentToken, default: []].append(json)
        let count = Self.bodies[agentToken]?.count ?? 0
        let reply = Self.replies[agentToken]?(count) ?? .status(404)
        Self.lock.unlock()

        let status: Int
        let data: Data
        switch reply {
        case let .ok(text):
            status = 200
            data = Data(text.utf8)
        case let .status(code):
            status = code
            data = Data()
        }
        let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: data)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    private static func readAll(_ stream: InputStream) -> Data {
        stream.open()
        defer { stream.close() }
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 4096)
        while stream.hasBytesAvailable {
            let read = stream.read(&buffer, maxLength: buffer.count)
            guard read > 0 else { break }
            data.append(buffer, count: read)
        }
        return data
    }
}
