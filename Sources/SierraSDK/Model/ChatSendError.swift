// Copyright Sierra

import Foundation

/// Experimental: this API may change in future releases. Why `AgentChatController.sendUserMessage`
/// could not send a message. `message` is a developer
/// description; the app should show its own user-visible text.
@_spi(ExperimentalNativeComposer) public struct ChatSendError: LocalizedError, Equatable, Sendable {
    @_spi(ExperimentalNativeComposer) public enum Code: String, Equatable, Sendable {
        /// The chat cannot accept a message yet or anymore: it is still loading, the conversation
        /// has ended, the conversation list shows, or the chat page cannot be reached. Wait for
        /// `onCanSendMessageChange(true)` before you send again.
        case notReady
        /// The chat already holds one message to send after the current agent turn, or another
        /// send is in progress. Retry after the turn ends.
        case busy
        /// The text or attachments were rejected, for example an empty message with no
        /// attachments or text over the chat's character limit.
        case invalidMessage
        /// The agent does not accept image uploads.
        case imagesUnavailable
        /// An image is not an image, or its type is not in `ImageUploadPolicy.acceptedMIMETypes`.
        case unsupportedImageType
        /// The images together exceed `ImageUploadPolicy.maxTotalBytes`.
        case imagesTooLarge
        /// The message has more images than the agent accepts in one message.
        case tooManyImages
        /// An image upload failed. The message was not sent.
        case uploadFailed
        /// The conversation changed while images were uploading. The message was not sent.
        case conversationChanged
        /// The chat web content predates this SDK feature. Text and custom attachments still
        /// send; images do not.
        case unsupportedWebVersion
        /// The chat returned a failure this SDK version does not know.
        case unknown
    }

    public let code: Code
    public let message: String

    public init(code: Code, message: String) {
        self.code = code
        self.message = message
    }

    public var errorDescription: String? { message }
}

extension ChatSendError {
    /// Decodes the `SendResult` value that `sierraMobile.sendUserMessage` resolves with. An
    /// undefined or null result comes from chat web content that predates `SendResult`; it is
    /// success for a text or custom-attachment send and `unsupportedWebVersion` when
    /// `requiresResult` is set, because that web content cannot have uploaded images.
    static func checkSendResult(_ value: Any?, requiresResult: Bool) throws {
        guard let value, !(value is NSNull) else {
            if requiresResult {
                throw ChatSendError(
                    code: .unsupportedWebVersion,
                    message: "The chat web content does not support image uploads from the app."
                )
            }
            return
        }
        guard let result = value as? [String: Any], let ok = result["ok"] as? Bool else {
            throw ChatSendError(code: .unknown, message: "The chat returned an unexpected send result.")
        }
        if ok {
            return
        }
        let error = result["error"] as? [String: Any]
        let code = (error?["code"] as? String).flatMap(Code.init(rawValue:)) ?? .unknown
        throw ChatSendError(
            code: code,
            message: error?["message"] as? String ?? "The message could not be sent."
        )
    }
}
