// Copyright Sierra

import ImageIO
import UIKit
import UniformTypeIdentifiers
import XCTest
@_spi(ExperimentalNativeComposer) @testable import SierraSDK

/// Fixtures match the mobile bridge contract for `onComposerStateChange` and `SendResult`.
final class ComposerStateTests: XCTestCase {
    private func body(_ json: String) throws -> [String: Any] {
        try XCTUnwrap(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
    }

    func testDecodesComposerStateChangeAndIgnoresUnknownFields() throws {
        let state = try XCTUnwrap(ComposerState(bridgeMessageBody: body("""
        {
          "type": "onComposerStateChange",
          "state": {
            "canSendMessage": false,
            "imageUpload": { "acceptedMIMETypes": ["image/jpeg", "image/png"], "maxTotalBytes": 10485760 },
            "futureField": { "nested": 1 }
          },
          "futureTopLevel": true
        }
        """)))

        XCTAssertEqual(state, ComposerState(
            canSendMessage: false,
            imageUpload: ImageUploadPolicy(acceptedMIMETypes: ["image/jpeg", "image/png"], maxTotalBytes: 10_485_760)
        ))
    }

    func testMissingViewIsRejected() throws {
        XCTAssertNil(ComposerState(bridgeMessageBody: try body("""
        { "type": "onComposerStateChange" }
        """)))
    }

    func testImageUploadPolicyAcceptsPatterns() {
        let policy = ImageUploadPolicy(acceptedMIMETypes: ["image/*"], maxTotalBytes: 1)
        XCTAssertTrue(policy.accepts(mimeType: "image/heic"))
        XCTAssertFalse(policy.accepts(mimeType: "application/pdf"))

        let exact = ImageUploadPolicy(acceptedMIMETypes: ["image/JPEG"], maxTotalBytes: 1)
        XCTAssertTrue(exact.accepts(mimeType: "image/jpeg"))
        XCTAssertFalse(exact.accepts(mimeType: "image/png"))
    }

    func testSendResultDecoding() throws {
        XCTAssertNoThrow(try ChatSendError.checkSendResult(try body("""
        { "ok": true }
        """), requiresResult: true))

        XCTAssertThrowsError(try ChatSendError.checkSendResult(try body("""
        { "ok": false, "error": { "code": "imagesTooLarge", "message": "Images exceed 20 MiB" } }
        """), requiresResult: true)) { error in
            XCTAssertEqual(error as? ChatSendError, ChatSendError(code: .imagesTooLarge, message: "Images exceed 20 MiB"))
        }

        // A code this SDK version does not know still surfaces the message.
        XCTAssertThrowsError(try ChatSendError.checkSendResult(try body("""
        { "ok": false, "error": { "code": "rateLimited", "message": "Slow down" } }
        """), requiresResult: false)) { error in
            XCTAssertEqual(error as? ChatSendError, ChatSendError(code: .unknown, message: "Slow down"))
        }

        // Legacy web content resolves with nothing: fine for text, not for images.
        XCTAssertNoThrow(try ChatSendError.checkSendResult(nil, requiresResult: false))
        XCTAssertNoThrow(try ChatSendError.checkSendResult(NSNull(), requiresResult: false))
        XCTAssertThrowsError(try ChatSendError.checkSendResult(nil, requiresResult: true)) { error in
            XCTAssertEqual((error as? ChatSendError)?.code, .unsupportedWebVersion)
        }
    }

    func testImageAttachmentKeepsPNGAndConvertsOtherFormatsToJPEG() throws {
        let png = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 3)).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 3))
        }
        let kept = try UserImage(data: png, fileName: "shot.png")
        XCTAssertEqual(kept.mimeType, "image/png")
        XCTAssertEqual(kept.fileName, "shot.png")
        XCTAssertEqual(try kept.encodedData(), png)

        // A phone photo stored sideways: the conversion must keep the orientation tag.
        let tiff = try XCTUnwrap(UIImage(data: png)?.cgImage).tiffData(orientation: .right)
        let converted = try UserImage(data: tiff, fileName: "shot.tiff")
        XCTAssertEqual(converted.mimeType, "image/jpeg")
        XCTAssertEqual(converted.fileName, "shot.jpg")
        let jpeg = try converted.encodedData()
        XCTAssertEqual(jpeg.prefix(2), Data([0xFF, 0xD8]))
        XCTAssertEqual(try XCTUnwrap(UIImage(data: jpeg)).imageOrientation, .right)
        XCTAssertEqual(jpeg.imageOrientation, .right)

        XCTAssertThrowsError(try UserImage(data: Data("not an image".utf8), fileName: "note.txt")) { error in
            XCTAssertEqual((error as? ChatSendError)?.code, .unsupportedImageType)
        }
    }

    func testImageOverMaxPixelSizeIsDownscaledAndKeepsPNG() throws {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let png = UIGraphicsImageRenderer(size: CGSize(width: 3000, height: 1500), format: format).pngData { _ in }
        let image = try UserImage(data: png, fileName: "wide.png")
        XCTAssertEqual(image.mimeType, "image/png")
        XCTAssertEqual(image.fileName, "wide.png")

        let downscaled = try XCTUnwrap(UIImage(data: try image.encodedData())?.cgImage)
        XCTAssertEqual(downscaled.width, UserImage.maxPixelSize)
        XCTAssertEqual(downscaled.height, UserImage.maxPixelSize / 2)
    }

    func testEncodeForBridgeChecksTotalSizeBeforeBase64() throws {
        let png = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).pngData { _ in }
        let image = try UserImage(data: png, fileName: "dot.png")

        let encoded = try UserImage.encodeForBridge([image, image], maxTotalBytes: png.count * 2)
        XCTAssertEqual(encoded.map(\.name), ["dot.png", "dot.png"])
        XCTAssertEqual(encoded.first?.base64, png.base64EncodedString())

        XCTAssertThrowsError(try UserImage.encodeForBridge([image, image], maxTotalBytes: png.count * 2 - 1)) { error in
            XCTAssertEqual((error as? ChatSendError)?.code, .imagesTooLarge)
        }
    }
    /// The posts the web bridge makes over one mobile session, as `publishMobileComposerState` and the
    /// unbound state in `web/sites/embed/lib/mobile-composer-state-bridge.ts` produce them: the list
    /// shown (no chat bound), a new Studio conversation (no upload policy until the first reply),
    /// and the reply with uploads on.
    func testDecodesTheWebBridgePosts() throws {
        let posts: [(json: String, expected: ComposerState)] = [
            (
                #"{"type":"onComposerStateChange","state":{"canSendMessage":false,"imageUpload":null}}"#,
                ComposerState(canSendMessage: false, imageUpload: nil)
            ),
            (
                #"{"type":"onComposerStateChange","state":{"canSendMessage":true,"imageUpload":null}}"#,
                ComposerState(canSendMessage: true, imageUpload: nil)
            ),
            (
                #"{"type":"onComposerStateChange","state":{"canSendMessage":true,"imageUpload":{"acceptedMIMETypes":["image/*"],"maxTotalBytes":10485760}}}"#,
                ComposerState(canSendMessage: true, imageUpload: ImageUploadPolicy(acceptedMIMETypes: ["image/*"], maxTotalBytes: 10_485_760))
            ),
        ]
        for post in posts {
            XCTAssertEqual(ComposerState(bridgeMessageBody: try body(post.json)), post.expected, post.json)
        }

        // Every `SendErrorCode` in `web/bots/host-message.ts` decodes to its own code, never `.unknown`.
        let webCodes = ["notReady", "busy", "invalidMessage", "imagesUnavailable", "unsupportedImageType", "imagesTooLarge", "tooManyImages", "uploadFailed", "conversationChanged"]
        for code in webCodes {
            XCTAssertThrowsError(try ChatSendError.checkSendResult(try body(#"{"ok":false,"error":{"code":"\#(code)","message":"m"}}"#), requiresResult: true), code) { error in
                XCTAssertEqual((error as? ChatSendError)?.code.rawValue, code)
            }
        }
        XCTAssertNoThrow(try ChatSendError.checkSendResult(try body(#"{"ok":true}"#), requiresResult: true))
    }

}

private extension CGImage {
    func tiffData(orientation: CGImagePropertyOrientation) -> Data {
        let output = NSMutableData()
        let destination = CGImageDestinationCreateWithData(output, UTType.tiff.identifier as CFString, 1, nil)!
        CGImageDestinationAddImage(destination, self, [kCGImagePropertyOrientation: orientation.rawValue] as CFDictionary)
        CGImageDestinationFinalize(destination)
        return output as Data
    }
}

private extension Data {
    /// The orientation tag ImageIO reads from the encoded file.
    var imageOrientation: CGImagePropertyOrientation? {
        guard let source = CGImageSourceCreateWithData(self as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let raw = properties[kCGImagePropertyOrientation] as? UInt32
        else { return nil }
        return CGImagePropertyOrientation(rawValue: raw)
    }
}
