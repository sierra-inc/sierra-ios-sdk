// Copyright Sierra

import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Experimental: this API may change in future releases. An image a host app sends with a message
/// through `AgentChatController.sendUserMessage`.
///
/// The initializer only reads the image header, so it is cheap to call on the main thread. Images
/// cross to the chat as base64 strings, so the SDK sends photos at a chat size: an image whose
/// longest edge is over `maxPixelSize` is downscaled to that edge while the message is sent, off the
/// main thread. JPEG, PNG, GIF, and WebP bytes that fit are sent as they are. HEIC, HEIF, every other
/// format ImageIO can read, and downscaled images other than PNG are sent as JPEG. A downscaled PNG
/// stays PNG to keep its transparency; a downscaled GIF keeps only its first frame. `fileName` and
/// `mimeType` describe the file as the agent receives it.
@_spi(ExperimentalNativeComposer) public struct UserImage: Sendable {
    /// The longest edge, in pixels, of an image the agent receives.
    public static let maxPixelSize = 2048

    /// The file name the agent receives. Its extension is `jpg` when the image is sent as JPEG.
    public let fileName: String
    /// The MIME type the agent receives, such as `image/jpeg`.
    public let mimeType: String

    private enum Encoding: Sendable {
        case unchanged
        /// Converts to JPEG at full size and keeps the EXIF orientation.
        case jpeg
        case downscaledJPEG
        case downscaledPNG
    }

    private let data: Data
    private let encoding: Encoding

    /// Formats whose bytes are sent unchanged when they fit in `maxPixelSize`.
    private static let passthroughTypes: [(UTType, String)] = [
        (.jpeg, "image/jpeg"),
        (.png, "image/png"),
        (.gif, "image/gif"),
        (.webP, "image/webp"),
    ]

    /// - Parameters:
    ///   - data: The encoded image file, for example from `PHPickerViewController` or
    ///     `UIImage.jpegData`.
    ///   - fileName: The name to send with the image. The extension is corrected when the image is
    ///     sent as JPEG.
    /// - Throws: `ChatSendError` with code `unsupportedImageType` when `data` is not an image
    ///   ImageIO can read.
    public init(data: Data, fileName: String) throws {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let typeIdentifier = CGImageSourceGetType(source) as String?,
              let type = UTType(typeIdentifier), type.conforms(to: .image)
        else {
            throw ChatSendError(code: .unsupportedImageType, message: "The data is not a readable image.")
        }
        self.data = data
        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        let width = properties?[kCGImagePropertyPixelWidth] as? Int ?? 0
        let height = properties?[kCGImagePropertyPixelHeight] as? Int ?? 0
        let oversized = max(width, height) > Self.maxPixelSize
        let passthrough = Self.passthroughTypes.first(where: { type.conforms(to: $0.0) })
        if let passthrough, !oversized || passthrough.0 == .png {
            mimeType = passthrough.1
            self.fileName = fileName.isEmpty ? "image.\(type.preferredFilenameExtension ?? "img")" : fileName
            encoding = oversized ? .downscaledPNG : .unchanged
        } else {
            mimeType = "image/jpeg"
            let baseName = (fileName as NSString).deletingPathExtension
            self.fileName = "\(baseName.isEmpty ? "image" : baseName).jpg"
            encoding = oversized ? .downscaledJPEG : .jpeg
        }
    }

    /// The bytes the agent receives, downscaling or converting when needed. Call off the main thread.
    func encodedData() throws -> Data {
        if case .unchanged = encoding { return data }
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            throw ChatSendError(code: .unsupportedImageType, message: "The data is not a readable image.")
        }
        let output = NSMutableData()
        let outputType = encoding == .downscaledPNG ? UTType.png : UTType.jpeg
        guard let destination = CGImageDestinationCreateWithData(output, outputType.identifier as CFString, 1, nil) else {
            throw ChatSendError(code: .unsupportedImageType, message: "The image could not be encoded.")
        }
        let jpegOptions = [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary
        switch encoding {
        case .unchanged:
            return data
        case .jpeg:
            // Copying from the source keeps the EXIF orientation, so a rotated HEIC photo stays upright.
            CGImageDestinationAddImageFromSource(destination, source, 0, jpegOptions)
        case .downscaledJPEG, .downscaledPNG:
            // ImageIO decodes straight to the smaller size, and the transform bakes in the
            // orientation, so a large photo never decodes at full resolution.
            let thumbnailOptions = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: Self.maxPixelSize,
            ] as CFDictionary
            guard let image = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions) else {
                throw ChatSendError(code: .unsupportedImageType, message: "The image could not be downscaled.")
            }
            CGImageDestinationAddImage(destination, image, encoding == .downscaledPNG ? nil : jpegOptions)
        }
        guard CGImageDestinationFinalize(destination) else {
            throw ChatSendError(code: .unsupportedImageType, message: "The image could not be encoded.")
        }
        return output as Data
    }
}

/// An image encoded for `sierraMobile.sendUserMessage`.
struct BridgeImage: Sendable {
    let name: String
    let mimeType: String
    let base64: String

    var bridgeValue: [String: String] {
        ["name": name, "mimeType": mimeType, "base64": base64]
    }
}

extension UserImage {
    /// Encodes `images` for the bridge, checking the total size against `maxTotalBytes`, when known,
    /// before base64. Stops converting as soon as the running total passes the limit. Does file
    /// work, so call off the main thread.
    static func encodeForBridge(_ images: [UserImage], maxTotalBytes: Int?) throws -> [BridgeImage] {
        var files: [(UserImage, Data)] = []
        var totalBytes = 0
        for image in images {
            let data = try image.encodedData()
            totalBytes += data.count
            if let maxTotalBytes, totalBytes > maxTotalBytes {
                throw ChatSendError(
                    code: .imagesTooLarge,
                    message: "The images exceed the \(maxTotalBytes) bytes the chat accepts per message."
                )
            }
            files.append((image, data))
        }
        return files.map { file in
            BridgeImage(name: file.0.fileName, mimeType: file.0.mimeType, base64: file.1.base64EncodedString())
        }
    }
}
