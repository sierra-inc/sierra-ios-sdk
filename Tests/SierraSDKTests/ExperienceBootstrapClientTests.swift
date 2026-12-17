// Copyright Sierra

import XCTest
@testable import SierraSDK

final class ExperienceBootstrapClientTests: XCTestCase {
    // A background refresh can outlive its test, so each test uses its own agent token and reads
    // only the requests for that token.
    private var config = AgentConfig(token: "agent-token")
    private let client = ExperienceBootstrapClient(urlSession: BootstrapStubProtocol.session())

    override func setUp() {
        super.setUp()
        config = AgentConfig(token: "agent-\(UUID().uuidString.lowercased())", target: "staging-target")
    }

    func testCachesTheResponseAndAnswersLaterFetchesFromTheCache() throws {
        BootstrapStubProtocol.respond(to: config.token) { _ in
            .ok(#"{"status":"ready","experience":{},"session":{"id":"session"}}"#)
        }

        let first = fetch()
        XCTAssertEqual(first.source, .network)
        XCTAssertNil(first.response?["session"])

        let request = try XCTUnwrap(BootstrapStubProtocol.requestBodies(for: config.token).first)
        XCTAssertEqual(request["agentToken"] as? String, config.token)
        XCTAssertEqual(request["release"] as? String, "staging-target")
        XCTAssertNil(request["requestedCapabilities"])
        let context = try XCTUnwrap(request["context"] as? [String: Any])
        XCTAssertEqual(context["isNativeMobile"] as? Bool, true)
        XCTAssertEqual(context["userIdentityToken"] as? String, "user-identity-token")
        let sessionID = try XCTUnwrap(context["sessionId"] as? String)
        XCTAssertEqual(sessionID, sessionID.lowercased())

        // A cache hit answers at once and refreshes the response in the background.
        let second = fetch()
        XCTAssertEqual(second.source, .cache)
        XCTAssertNil(second.response?["session"])
    }

    func testReturnsNoResponseWhenBootstrapFailsWithNothingCached() {
        BootstrapStubProtocol.respond(to: config.token) { _ in .status(500) }
        let result = fetch()
        XCTAssertEqual(result.source, .noResponse)
        XCTAssertNil(result.response)
    }

    private func fetch(config: AgentConfig? = nil) -> ExperienceBootstrapResult {
        let fetched = expectation(description: "bootstrap fetched")
        var result: ExperienceBootstrapResult?
        client.fetch(config: config ?? self.config, userIdentityToken: "user-identity-token") { value in
            result = value
            fetched.fulfill()
        }
        wait(for: [fetched], timeout: 5)
        return result ?? .noResponse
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
