// Copyright Sierra

import WebKit
import XCTest
@_spi(ExperimentalNativeComposer) @testable import SierraSDK

final class WebViewAsyncJavaScriptTests: XCTestCase {
    @MainActor
    func testEndConversationWithUndefinedJavaScriptResult() async throws {
        let (controller, webView) = try await makeController(
            script: """
            window.sierraMobile = {
              endConversation: () => { window.didEnd = true; }
            };
            """
        )

        await controller.endConversation()

        let didEnd = try await evaluateJavaScript("window.didEnd === true", in: webView) as? Bool
        XCTAssertEqual(didEnd, true)
    }

    @MainActor
    func testEndConversationWithNullJavaScriptResult() async throws {
        let (controller, webView) = try await makeController(
            script: """
            window.sierraMobile = {
              endConversation: () => { window.didEnd = true; return null; }
            };
            """
        )

        await controller.endConversation()

        let didEnd = try await evaluateJavaScript("window.didEnd === true", in: webView) as? Bool
        XCTAssertEqual(didEnd, true)
    }

    @MainActor
    func testShowConversationListWithUndefinedJavaScriptResult() async throws {
        let (controller, webView) = try await makeController(
            script: """
            window.sierraMobile = {
              showConversationList: () => { window.didShowList = true; }
            };
            """
        )

        await controller.showConversationList()

        let didShowList = try await evaluateJavaScript("window.didShowList === true", in: webView) as? Bool
        XCTAssertEqual(didShowList, true)
    }

    @MainActor
    func testAddAgentTagsReturnsJavaScriptBoolean() async throws {
        let (controller, _) = try await makeController(
            script: """
            window.sierraMobile = {
              addAgentTags: async () => true
            };
            """
        )

        let result = try await controller.addAgentTags(["priority"])

        XCTAssertTrue(result)
    }

    @MainActor
    func testSendUserMessageWaitsForJavaScriptCompletion() async throws {
        let (controller, webView) = try await makeController(
            script: """
            window.sierraMobile = {
              sendUserMessage: async () => {
                await new Promise(resolve => setTimeout(resolve, 250));
                window.messageFinished = true;
              }
            };
            """
        )

        try await controller.sendUserMessage("hello")

        let didFinish = try await evaluateJavaScript("window.messageFinished === true", in: webView) as? Bool
        XCTAssertEqual(didFinish, true)
    }

    @MainActor
    func testSendUserAttachmentPropagatesJavaScriptError() async throws {
        let (controller, _) = try await makeController(
            script: """
            window.sierraMobile = {
              sendUserAttachment: async () => {
                throw new Error('attachment failed');
              }
            };
            """
        )

        do {
            try await controller.sendUserAttachment([.custom(data: ["id": "attachment-1"])])
            XCTFail("Expected the JavaScript error to propagate")
        } catch AgentChatError.invalidAttachments {
        } catch {
            XCTFail("Expected AgentChatError.invalidAttachments, got \(error)")
        }
    }

    @MainActor
    func testSendUserMessageWaitsForComposerStateReadyThenDecodesSendResult() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(
            script: """
            window.sent = [];
            window.sierraMobile = {
              capabilities: { composerState: true, images: true },
              sendUserMessage: async (message, attachments, images) => {
                window.sent.push({ message, attachments, images: images ?? null });
                return window.sent.length === 1
                  ? { ok: true }
                  : { ok: false, error: { code: "busy", message: "Agent is responding" } };
              }
            };
            """,
            options: options
        )

        let sendTask = Task { try await controller.sendUserMessage("hello", attachments: [.custom(data: ["id": "a"])], images: []) }
        // The send is parked until the chat reports that it can accept a message.
        try await postComposerStateChange(canSendMessage: false, callbacks: callbacks, in: webView)
        let sentWhileNotReady = try await evaluateJavaScript("window.sent.length", in: webView) as? Int
        XCTAssertEqual(sentWhileNotReady, 0)

        try await postComposerStateChange(canSendMessage: true, callbacks: callbacks, in: webView)
        XCTAssertEqual(callbacks.canSendMessageChanges, [false, true])
        XCTAssertEqual(callbacks.imageUploadChanges, [ImageUploadPolicy(acceptedMIMETypes: ["image/*"], maxTotalBytes: 10_485_760)])
        try await sendTask.value
        let sent = try await evaluateJavaScript(
            "[window.sent[0].message, window.sent[0].attachments[0].type, window.sent[0].attachments[0].data.id, window.sent[0].images === null]",
            in: webView
        ) as? [Any]
        XCTAssertEqual(sent?[0] as? String, "hello")
        XCTAssertEqual(sent?[1] as? String, "custom")
        XCTAssertEqual(sent?[2] as? String, "a")
        XCTAssertEqual(sent?[3] as? Bool, true)

        // After the first ready report the chat decides, and its failure is typed.
        do {
            try await controller.sendUserMessage("again", images: [])
            XCTFail("Expected the chat's busy result to propagate")
        } catch let error as ChatSendError {
            XCTAssertEqual(error, ChatSendError(code: .busy, message: "Agent is responding"))
        }
    }

    @MainActor
    func testSendUserMessageFailsWhenConversationEndsBeforeReady() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(
            script: """
            window.sierraMobile = { capabilities: { composerState: true }, sendUserMessage: async () => ({ ok: true }) };
            """,
            options: options
        )

        // The chat ends while the send waits for it; the send must fail at once, not after the
        // 15 second ready timeout.
        try await postComposerStateChange(canSendMessage: false, callbacks: callbacks, in: webView)
        let failed = expectation(description: "send fails before the ready timeout")
        let sendTask = Task {
            defer { failed.fulfill() }
            try await controller.sendUserMessage("hello", images: [])
        }
        try await postBridgeMessage(#"{ type: "onEndChat" }"#, callbacks: callbacks, in: webView)
        await fulfillment(of: [failed], timeout: 5)

        do {
            try await sendTask.value
            XCTFail("Expected notReady")
        } catch let error as ChatSendError {
            XCTAssertEqual(error.code, .notReady)
        }
    }

    @MainActor
    func testEndedChatDoesNotBlockTheNextChatOpenedFromTheList() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(
            script: """
            window.sent = 0;
            window.sierraMobile = { capabilities: { composerState: true }, sendUserMessage: async () => { window.sent++; return { ok: true }; } };
            """,
            options: options
        )
        try await postComposerStateChange(canSendMessage: false, callbacks: callbacks, in: webView)
        try await postBridgeMessage(#"{ type: "onEndChat" }"#, callbacks: callbacks, in: webView)
        try await postBridgeMessage(#"{ type: "onShowConversationList" }"#, callbacks: callbacks, in: webView)
        try await postComposerStateChange(canSendMessage: false, imageUpload: "null", callbacks: callbacks, in: webView)
        try await postBridgeMessage(#"{ type: "onHideConversationList" }"#, callbacks: callbacks, in: webView)

        let sendTask = Task { try await controller.sendUserMessage("hello", images: []) }
        // The opened chat's first state equals the unbound state, and still fires both callbacks.
        try await postComposerStateChange(canSendMessage: false, imageUpload: "null", callbacks: callbacks, in: webView)
        XCTAssertEqual(callbacks.canSendMessageChanges, [false, false])
        XCTAssertEqual(callbacks.imageUploadChanges.count, 3)
        try await postComposerStateChange(canSendMessage: true, callbacks: callbacks, in: webView)
        try await sendTask.value
        let sent = try await evaluateJavaScript("window.sent", in: webView) as? Int
        XCTAssertEqual(sent, 1)
    }

    @MainActor
    func testSendWaitingWhileTheListShowsFailsAndDoesNotReachTheNextChat() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(
            script: """
            window.sent = 0;
            window.sierraMobile = { capabilities: { composerState: true }, sendUserMessage: async () => { window.sent++; return { ok: true }; } };
            """,
            options: options
        )

        let sendTask = Task { try await controller.sendUserMessage("hello", images: []) }
        try await postBridgeMessage(#"{ type: "onShowConversationList" }"#, callbacks: callbacks, in: webView)
        // The next chat becomes ready before the send result is read, so a send that survived the
        // list would be delivered to it.
        try await postBridgeMessage(#"{ type: "onHideConversationList" }"#, callbacks: callbacks, in: webView)
        try await postComposerStateChange(canSendMessage: true, callbacks: callbacks, in: webView)
        do {
            try await sendTask.value
            XCTFail("Expected notReady")
        } catch let error as ChatSendError {
            XCTAssertEqual(error.code, .notReady)
        }
        let sent = try await evaluateJavaScript("window.sent", in: webView) as? Int
        XCTAssertEqual(sent, 0)
    }

    @MainActor
    func testEndedChatOnLegacyWebStillSendsText() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(
            script: """
            window.sent = 0;
            window.sierraMobile = { sendUserMessage: () => { window.sent++; } };
            """,
            options: options
        )
        // Older pages post onEndChat but never onNewConversation, so the ended state must not stick.
        try await postBridgeMessage(#"{ type: "onEndChat" }"#, callbacks: callbacks, in: webView)

        try await controller.sendUserMessage("text only", images: [])
        let sent = try await evaluateJavaScript("window.sent", in: webView) as? Int
        XCTAssertEqual(sent, 1)
    }

    @MainActor
    func testImagesGoToTheChatBeforeAnUploadPolicyAndAreSentBase64() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(
            script: """
            window.sent = [];
            window.sierraMobile = {
              capabilities: { composerState: true, images: true },
              sendUserMessage: async (message, attachments, images) => {
                window.sent.push({ message, attachments, images });
                return { ok: true };
              }
            };
            """,
            options: options
        )
        let png = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).pngData { _ in }
        let image = try UserImage(data: png, fileName: "dot.png")

        try await postComposerStateChange(canSendMessage: true, imageUpload: "null", callbacks: callbacks, in: webView)
        try await controller.sendUserMessage("look", images: [image])
        let sent = try await evaluateJavaScript(
            """
            [window.sent.length, window.sent[0].message, window.sent[0].attachments.length, window.sent[0].images.length,
             window.sent[0].images[0].name, window.sent[0].images[0].mimeType, window.sent[0].images[0].base64]
            """,
            in: webView
        ) as? [Any]
        XCTAssertEqual(sent?[0] as? Int, 1)
        XCTAssertEqual(sent?[1] as? String, "look")
        XCTAssertEqual(sent?[2] as? Int, 0)
        XCTAssertEqual(sent?[3] as? Int, 1)
        XCTAssertEqual(sent?[4] as? String, "dot.png")
        XCTAssertEqual(sent?[5] as? String, "image/png")
        XCTAssertEqual(sent?[6] as? String, png.base64EncodedString())
    }

    @MainActor
    func testImagesFailOnLegacyWebWhileTextStillSends() async throws {
        let (controller, webView) = try await makeController(
            script: """
            window.sent = 0;
            window.sierraMobile = { sendUserMessage: () => { window.sent++; } };
            """
        )
        let png = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).pngData { _ in }

        try await controller.sendUserMessage("text only", images: [])
        do {
            try await controller.sendUserMessage("photo", images: [try UserImage(data: png, fileName: "dot.png")])
            XCTFail("Expected unsupportedWebVersion")
        } catch let error as ChatSendError {
            XCTAssertEqual(error.code, .unsupportedWebVersion)
        }

        let sent = try await evaluateJavaScript("window.sent", in: webView) as? Int
        XCTAssertEqual(sent, 1)
    }

    @MainActor
    private func postBridgeMessage(_ message: String, callbacks: RecordingConversationCallbacks, in webView: WKWebView) async throws {
        _ = try await evaluateJavaScript("window.webkit.messageHandlers.chatHandler.postMessage(\(message)); true", in: webView)
        try await awaitBridgeDelivery(callbacks: callbacks, in: webView)
    }

    @MainActor
    private func postComposerStateChange(
        canSendMessage: Bool,
        imageUpload: String = #"{ "acceptedMIMETypes": ["image/*"], "maxTotalBytes": 10485760 }"#,
        callbacks: RecordingConversationCallbacks,
        in webView: WKWebView
    ) async throws {
        _ = try await evaluateJavaScript(
            """
            window.webkit.messageHandlers.chatHandler.postMessage({
              type: "onComposerStateChange",
              state: { canSendMessage: \(canSendMessage), imageUpload: \(imageUpload) }
            }); true
            """,
            in: webView
        )
        try await awaitBridgeDelivery(callbacks: callbacks, in: webView)
    }

    @MainActor
    func testRefreshedIdentityIsReinjectedAfterAppearanceReload() async throws {
        let callbacks = RefreshingIdentityCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.userIdentityToken = "expired-identity-token"
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(script: "", options: options)

        let refreshedToken = try await webView.callAsyncJavaScript(
            """
            return await window.webkit.messageHandlers.chatReplyHandler.postMessage({
              type: "onUserIdentityTokenExpiry"
            });
            """,
            arguments: [:],
            in: nil,
            contentWorld: .page
        ) as? String

        XCTAssertEqual(refreshedToken, RefreshingIdentityCallbacks.token)
        XCTAssertEqual(controller.options.userIdentityToken, RefreshingIdentityCallbacks.token)

        webView.configuration.userContentController.removeAllUserScripts()
        controller.overrideUserInterfaceStyle = .dark
        controller.traitCollectionDidChange(UITraitCollection(userInterfaceStyle: .light))

        let payload = try injectedInitialConversation(in: webView)
        XCTAssertEqual(payload["userIdentityToken"] as? String, RefreshingIdentityCallbacks.token)
    }

    @MainActor
    func testSandboxedFrameCannotUseTheBridge() async throws {
        let callbacks = SecretRecordingCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.conversationCallbacks = callbacks
        let agent = Agent(config: AgentConfig(token: "test-token"))
        // WebKit can defer loading a subframe indefinitely in a WebView that is not in a window.
        let window = UIWindow(frame: UIScreen.main.bounds)
        defer { window.isHidden = true }
        let (controller, webView) = try await makeController(script: "", options: options, agent: agent, window: window)

        // Same shape as an MCP UI template: an opaque-origin srcdoc frame inside the embed page.
        let sandboxedOutcomes = try await webView.callAsyncJavaScript(
            """
            return await new Promise(resolve => {
              setTimeout(() => resolve(["timed out"]), 10000);
              window.addEventListener("message", event => resolve(event.data));
              const frame = document.createElement("iframe");
              frame.setAttribute("sandbox", "allow-scripts");
              frame.srcdoc = sandboxHTML;
              document.body.appendChild(frame);
            });
            """,
            arguments: [
                "sandboxHTML": """
                <script>
                const handlers = window.webkit && window.webkit.messageHandlers;
                if (!handlers) {
                  parent.postMessage(["bridge unavailable"], "*");
                } else {
                  handlers.chatHandler.postMessage({ type: "storeValue", key: "sandbox-key", value: "x" });
                  handlers.chatHandler.postMessage({ type: "onPrint", url: "https://attacker.example/", formData: "" });
                  const outcome = promise => promise.then(() => "resolved", () => "rejected");
                  Promise.all([
                    outcome(handlers.chatReplyHandler.postMessage({ type: "onUserIdentityTokenExpiry" })),
                    outcome(handlers.chatReplyHandler.postMessage({ type: "onSecretExpiry", secretName: "apiKey" })),
                  ]).then(outcomes => parent.postMessage(outcomes, "*"));
                }
                </script>
                """,
            ],
            in: nil,
            contentWorld: .page
        ) as? [String]

        XCTAssertEqual(sandboxedOutcomes, ["rejected", "rejected"])
        XCTAssertEqual(callbacks.identityRequests, 0)
        XCTAssertEqual(callbacks.secretRequests, [])
        XCTAssertNil(agent.getStorage().getItem("sandbox-key"))

        let mainFrameSecret = try await webView.callAsyncJavaScript(
            """
            return await window.webkit.messageHandlers.chatReplyHandler.postMessage({
              type: "onSecretExpiry", secretName: "apiKey"
            });
            """,
            arguments: [:],
            in: nil,
            contentWorld: .page
        ) as? String

        XCTAssertEqual(mainFrameSecret, SecretRecordingCallbacks.secret)
        XCTAssertEqual(callbacks.secretRequests, ["apiKey"])
        // The window holds only the view, and the controller removes the bridge handlers when it
        // deinitializes, so keep it alive until the bridge calls are done.
        withExtendedLifetime(controller) {}
    }

    @MainActor
    func testIdentifiedReloadResumesTheLiveConversationAfterTargetResolves() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.userIdentityToken = "identity-token"
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(
            script: "",
            options: options,
            conversationState: "opaque-state"
        )

        try await reportConversationStart("conv-live", callbacks: callbacks, in: webView)
        try reloadForAppearanceChange(controller, webView: webView)

        // The embed keeps resolved credentials in memory, not native storage, so the reload must
        // resume the live conversation through the bridge rather than start over.
        XCTAssertEqual(
            try injectedInitialTarget(in: webView),
            ["kind": "conversationID", "conversationID": "conv-live"]
        )
    }

    @MainActor
    func testAnonymousReloadKeepsReplayingStateUntilTheConversationIsLeft() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.conversationCallbacks = callbacks
        let agent = Agent(config: AgentConfig(token: "test-token"))
        let (controller, webView) = try await makeController(
            script: "",
            options: options,
            conversationState: "opaque-state",
            agent: agent
        )

        try await reportConversationStart("conv-live", callbacks: callbacks, in: webView)
        try reloadForAppearanceChange(controller, webView: webView)
        // Without an identity the state is the only durable way back into the conversation.
        XCTAssertEqual(try injectedInitialTarget(in: webView), ["kind": "state", "state": "opaque-state"])
        try await loadStableFixture(in: webView)

        // New chat: the embed persists a record without a conversation ID.
        _ = try await evaluateJavaScript(
            """
            window.webkit.messageHandlers.chatHandler.postMessage({
              type: "storeValue", key: "embed-chat-test-token", value: '{"conversationEnded":false}'
            }); true
            """,
            in: webView
        )
        try await awaitBridgeDelivery(callbacks: callbacks, in: webView)
        XCTAssertNotNil(agent.getStorage().getItem("embed-chat-test-token"))
        try reloadForAppearanceChange(controller, webView: webView)
        XCTAssertEqual(try injectedInitialTarget(in: webView), ["kind": "none"])
    }

    @MainActor
    func testReloadWhileConversationListIsShownRestoresTheList() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.userIdentityToken = "identity-token"
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(
            script: "",
            options: options,
            conversationState: "opaque-state",
            conversationID: "external-123"
        )

        // A reload before the embed resolves the target (e.g. Retry after a failed load) must
        // still carry it.
        XCTAssertEqual(
            try injectedInitialTarget(in: webView)["kind"],
            "state"
        )

        try await reportConversationStart("conv-a", callbacks: callbacks, in: webView)
        let shown = expectation(description: "conversation list shown")
        callbacks.onShow = { shown.fulfill() }
        _ = try await evaluateJavaScript(
            """
            window.webkit.messageHandlers.chatHandler.postMessage({ type: "onShowConversationList" }); true
            """,
            in: webView
        )
        await fulfillment(of: [shown], timeout: 5)

        try reloadForAppearanceChange(controller, webView: webView)

        // The embed renders a new conversation for a `none` target unless the URL asks for the
        // list, so the reload must both drop the original target and request the list.
        XCTAssertEqual(try injectedInitialTarget(in: webView), ["kind": "none"])
        XCTAssertEqual(try injectedInitialConversation(in: webView)["userIdentityToken"] as? String, "identity-token")
        XCTAssertEqual(try loadedChatURLQueryValue("showConversationListByDefault", in: webView), "true")
        try await loadStableFixture(in: webView)

        let hidden = expectation(description: "conversation list hidden")
        callbacks.onHide = { hidden.fulfill() }
        _ = try await evaluateJavaScript(
            """
            window.webkit.messageHandlers.chatHandler.postMessage({ type: "onHideConversationList" }); true
            """,
            in: webView
        )
        await fulfillment(of: [hidden], timeout: 5)
        try reloadForAppearanceChange(controller, webView: webView)

        XCTAssertNil(try loadedChatURLQueryValue("showConversationListByDefault", in: webView))
    }

    @MainActor
    func testNewChatStartedFromTheListIsNotReloadedOntoTheList() async throws {
        let callbacks = RecordingConversationCallbacks()
        var options = AgentChatControllerOptions(name: "Test")
        options.userIdentityToken = "identity-token"
        options.conversationCallbacks = callbacks
        let (controller, webView) = try await makeController(script: "", options: options)

        // Opening the list clears the store first and then reports the list.
        let shown = expectation(description: "conversation list shown")
        callbacks.onShow = { shown.fulfill() }
        _ = try await evaluateJavaScript(
            """
            window.webkit.messageHandlers.chatHandler.postMessage({ type: "clearStorage" });
            window.webkit.messageHandlers.chatHandler.postMessage({ type: "onShowConversationList" }); true
            """,
            in: webView
        )
        await fulfillment(of: [shown], timeout: 5)

        // Starting a new chat from the list clears the store before the list reports hiding.
        _ = try await evaluateJavaScript(
            """
            window.webkit.messageHandlers.chatHandler.postMessage({ type: "clearStorage" }); true
            """,
            in: webView
        )
        try await awaitBridgeDelivery(callbacks: callbacks, in: webView)
        try reloadForAppearanceChange(controller, webView: webView)

        XCTAssertEqual(try injectedInitialTarget(in: webView), ["kind": "none"])
        XCTAssertNil(try loadedChatURLQueryValue("showConversationListByDefault", in: webView))
    }

    @MainActor
    private func reportConversationStart(
        _ conversationID: String,
        callbacks: RecordingConversationCallbacks,
        in webView: WKWebView
    ) async throws {
        let started = expectation(description: "conversation started")
        callbacks.onStart = { id in
            XCTAssertEqual(id, conversationID)
            started.fulfill()
        }
        _ = try await evaluateJavaScript(
            """
            window.webkit.messageHandlers.chatHandler.postMessage({
              type: "onConversationIDAvailable", unprefixedConversationID: "\(conversationID)"
            }); true
            """,
            in: webView
        )
        await fulfillment(of: [started], timeout: 5)
    }

    /// Script messages are delivered to the controller in order, so a callback-bearing message
    /// posted afterwards proves that earlier fire-and-forget messages have been handled.
    @MainActor
    private func awaitBridgeDelivery(callbacks: RecordingConversationCallbacks, in webView: WKWebView) async throws {
        let delivered = expectation(description: "bridge messages delivered")
        callbacks.onMessageEnd = { delivered.fulfill() }
        _ = try await evaluateJavaScript(
            """
            window.webkit.messageHandlers.chatHandler.postMessage({ type: "onAgentMessageEnd" }); true
            """,
            in: webView
        )
        await fulfillment(of: [delivered], timeout: 5)
    }

    @MainActor
    private func reloadForAppearanceChange(_ controller: AgentChatController, webView: WKWebView) throws {
        webView.configuration.userContentController.removeAllUserScripts()
        controller.overrideUserInterfaceStyle =
            controller.overrideUserInterfaceStyle == .dark ? .light : .dark
        controller.traitCollectionDidChange(
            UITraitCollection(userInterfaceStyle: controller.overrideUserInterfaceStyle == .dark ? .light : .dark)
        )
    }

    @MainActor
    private func injectedInitialConversation(in webView: WKWebView) throws -> [String: Any] {
        let prefix = "window.__sierraInitialConversation = "
        let script = try XCTUnwrap(webView.configuration.userContentController.userScripts.first {
            $0.source.hasPrefix(prefix)
        })
        let json = String(script.source.dropFirst(prefix.count).dropLast())
        return try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
    }

    @MainActor
    private func injectedInitialTarget(in webView: WKWebView) throws -> [String: String] {
        try XCTUnwrap(injectedInitialConversation(in: webView)["target"] as? [String: String])
    }

    /// A reload starts a navigation to the real chat URL. Replace it with a blank document before
    /// posting further bridge messages so they cannot race that navigation.
    @MainActor
    private func loadStableFixture(in webView: WKWebView) async throws {
        try await NavigationWaiter().load("<html><body></body></html>", in: webView)
    }

    /// `WKWebView.url` reports the pending request as soon as `load(_:)` is called, so the chat
    /// URL a reload requested can be inspected without the page ever loading.
    @MainActor
    private func loadedChatURLQueryValue(_ name: String, in webView: WKWebView) throws -> String? {
        let url = try XCTUnwrap(webView.url)
        let components = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
        return components.queryItems?.first { $0.name == name }?.value
    }

    @MainActor
    private func makeController(
        script: String,
        options: AgentChatControllerOptions = AgentChatControllerOptions(name: "Test"),
        conversationState: String? = nil,
        conversationID: String? = nil,
        agent: Agent = Agent(config: AgentConfig(token: "test-token")),
        window: UIWindow? = nil
    ) async throws -> (AgentChatController, WKWebView) {
        let controller = AgentChatController(
            agent: agent,
            options: options,
            conversationState: conversationState,
            conversationID: conversationID
        )
        if window != nil {
            // The controller reloads the chat URL when its color appearance changes, and entering
            // a window would change it from unspecified.
            controller.overrideUserInterfaceStyle = .light
        }
        controller.loadViewIfNeeded()
        if let window {
            // Add only the view, because presenting the controller runs `viewWillAppear`, which
            // loads the real chat URL. Lay out now so that any remaining trait update happens
            // before the fixture loads.
            window.addSubview(controller.view)
            window.isHidden = false
            window.layoutIfNeeded()
        }
        let webView = try XCTUnwrap(findWebView(in: controller.view))
        let navigationWaiter = NavigationWaiter()
        try await navigationWaiter.load(
            "<html><body><script>\(script)</script></body></html>",
            in: webView
        )

        return (controller, webView)
    }

    private func findWebView(in view: UIView) -> WKWebView? {
        if let webView = view as? WKWebView {
            return webView
        }
        return view.subviews.lazy.compactMap(findWebView).first
    }

    @MainActor
    private func evaluateJavaScript(_ script: String, in webView: WKWebView) async throws -> Any? {
        try await withCheckedThrowingContinuation { continuation in
            webView.evaluateJavaScript(script) { result, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: result)
                }
            }
        }
    }
}

private final class RecordingConversationCallbacks: NativeComposerCallbacks {
    var onShow: (() -> Void)?
    var onHide: (() -> Void)?
    var onStart: ((String) -> Void)?
    var onMessageEnd: (() -> Void)?
    var canSendMessageChanges: [Bool] = []
    var imageUploadChanges: [ImageUploadPolicy?] = []

    func onCanSendMessageChange(_ enabled: Bool) {
        XCTAssertTrue(Thread.isMainThread)
        canSendMessageChanges.append(enabled)
    }

    func onImageUploadChange(_ policy: ImageUploadPolicy?) {
        imageUploadChanges.append(policy)
    }

    func onShowConversationList() {
        onShow?()
    }

    func onHideConversationList() {
        onHide?()
    }

    func onConversationStart(conversationID: String) {
        onStart?(conversationID)
    }

    func onAgentMessageEnd() {
        onMessageEnd?()
    }
}

private final class RefreshingIdentityCallbacks: ConversationCallbacks {
    static let token = "refreshed-identity-token"

    func onUserIdentityTokenExpiry(
        replyHandler: @escaping (Result<String?, any Error>) -> Void
    ) {
        replyHandler(.success(Self.token))
    }
}

private final class SecretRecordingCallbacks: ConversationCallbacks {
    static let secret = "refreshed-secret"
    var identityRequests = 0
    var secretRequests: [String] = []

    func onSecretExpiry(
        secretName: String,
        replyHandler: @escaping (Result<String?, any Error>) -> Void
    ) {
        secretRequests.append(secretName)
        replyHandler(.success(Self.secret))
    }

    func onUserIdentityTokenExpiry(
        replyHandler: @escaping (Result<String?, any Error>) -> Void
    ) {
        identityRequests += 1
        replyHandler(.success("identity-token"))
    }
}

@MainActor
private final class NavigationWaiter: NSObject, WKNavigationDelegate {
    private var continuation: CheckedContinuation<Void, Error>?
    /// Starting this load cancels any navigation already in flight, and WebKit reports that
    /// cancellation to the delegate too, so only callbacks for this navigation may resume.
    private var navigation: WKNavigation?

    func load(_ html: String, in webView: WKWebView) async throws {
        let previousDelegate = webView.navigationDelegate
        webView.navigationDelegate = self
        defer { webView.navigationDelegate = previousDelegate }

        try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            // The bridge only answers the embed origin, so fixtures load as that origin.
            navigation = webView.loadHTMLString(html, baseURL: URL(string: AgentAPIHost.prod.embedBaseURL))
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        resume(navigation, with: .success(()))
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        resume(navigation, with: .failure(error))
    }

    func webView(
        _ webView: WKWebView,
        didFailProvisionalNavigation navigation: WKNavigation!,
        withError error: Error
    ) {
        resume(navigation, with: .failure(error))
    }

    private func resume(_ finished: WKNavigation?, with result: Result<Void, Error>) {
        guard finished == navigation else { return }
        continuation?.resume(with: result)
        continuation = nil
    }
}
