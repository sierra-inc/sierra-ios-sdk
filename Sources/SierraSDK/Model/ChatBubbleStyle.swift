// Copyright Sierra

/// Bubble geometry overrides. Omitted fields preserve existing appearance.
/// Ignored with hosted chat CSS. Dimensions are in points.
public struct ChatBubbleStyle {
    /// Nonnegative radius for ordinary corners; zero is valid. Does not hide tails.
    public let cornerRadius: Double?
    /// Nonnegative sender-side bottom radius, mirrored in RTL. Overrides cornerRadius and hides tails, including at zero.
    public let tailCornerRadius: Double?
    /// Positive finite absolute maximum width, with no default cap. Short bubbles remain content-sized.
    public let maxWidth: Double?
    /// Positive percentage of transcript content width, capped at 100. The smaller width limit applies;
    /// available space for avatars and controls may further constrain width.
    public let maxWidthPercent: Double?

    public init(cornerRadius: Double? = nil, tailCornerRadius: Double? = nil,
                maxWidth: Double? = nil, maxWidthPercent: Double? = nil) {
        self.cornerRadius = cornerRadius
        self.tailCornerRadius = tailCornerRadius
        self.maxWidth = maxWidth
        self.maxWidthPercent = maxWidthPercent
    }

    package func toJSON() -> [String: Any]? {
        var json: [String: Any] = [:]
        for (key, value) in [("cornerRadius", cornerRadius), ("tailCornerRadius", tailCornerRadius)] {
            if let value, value.isFinite, value >= 0 { json[key] = value }
        }
        if let maxWidth, maxWidth.isFinite, maxWidth > 0 { json["maxWidth"] = maxWidth }
        if let maxWidthPercent, maxWidthPercent.isFinite, maxWidthPercent > 0 {
            json["maxWidthPercent"] = min(maxWidthPercent, 100)
        }
        return json.isEmpty ? nil : json
    }
}
