// Copyright Sierra

import Foundation

struct ComposerState: Equatable {
    let canSendMessage: Bool
    let imageUpload: ImageUploadPolicy?
}

/// Experimental: this API may change in future releases. The image uploads a chat accepts with a
/// single message.
@_spi(ExperimentalNativeComposer) public struct ImageUploadPolicy: Equatable, Sendable {
    /// Accepted MIME types or patterns such as `image/jpeg` and `image/*`.
    public let acceptedMIMETypes: [String]
    /// The maximum total size, in bytes, of all image files sent with one message.
    public let maxTotalBytes: Int

    public init(acceptedMIMETypes: [String], maxTotalBytes: Int) {
        self.acceptedMIMETypes = acceptedMIMETypes
        self.maxTotalBytes = maxTotalBytes
    }

    /// Whether `mimeType` matches one of `acceptedMIMETypes`.
    public func accepts(mimeType: String) -> Bool {
        let candidate = mimeType.lowercased()
        return acceptedMIMETypes.contains { pattern in
            let pattern = pattern.lowercased()
            if pattern.hasSuffix("/*") {
                return candidate.hasPrefix(pattern.dropLast())
            }
            return candidate == pattern
        }
    }
}

extension ComposerState {
    /// Decodes the body of an `onComposerStateChange` bridge message. Returns nil when `state` is
    /// missing. Fields this SDK version does not know are ignored.
    init?(bridgeMessageBody body: [String: Any]) {
        guard let state = body["state"] as? [String: Any] else {
            return nil
        }
        var imageUpload: ImageUploadPolicy?
        if let policy = state["imageUpload"] as? [String: Any],
           let acceptedMIMETypes = policy["acceptedMIMETypes"] as? [String],
           let maxTotalBytes = policy["maxTotalBytes"] as? Int {
            imageUpload = ImageUploadPolicy(acceptedMIMETypes: acceptedMIMETypes, maxTotalBytes: maxTotalBytes)
        }
        self.init(canSendMessage: state["canSendMessage"] as? Bool ?? false, imageUpload: imageUpload)
    }
}
