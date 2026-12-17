// Copyright Sierra

import SierraSDK
import SierraChatKit
import UIKit

public struct AgentAttachment {
    public let type: String
    public let data: [String: Any]

    public init(type: String, data: [String: Any]) {
        self.type = type
        self.data = data
    }

    fileprivate init?(raw: [String: Any]) {
        guard
            let type = raw["type"] as? String,
            let data = raw["data"] as? [String: Any]
        else {
            return nil
        }
        self.init(type: type, data: data)
    }
}

private let userConversationEventRole = "user"
private let defaultMuteControlBackgroundColor = UIColor(red: 231 / 255, green: 231 / 255, blue: 231 / 255, alpha: 1)
private let defaultMuteControlIconColor = UIColor(red: 17 / 255, green: 17 / 255, blue: 17 / 255, alpha: 1)
private let messageRailHorizontalInset: CGFloat = 16
private let customControlsSpacing: CGFloat = 8
private let compactControlsSpacing: CGFloat = 4
private let compactComposerControlsSpacing: CGFloat = 8
private let rendererFullscreenBarHeight: CGFloat = 44
private let rendererFullscreenDismissDistance: CGFloat = 140
private let rendererFullscreenDismissVelocity: CGFloat = 600
private let rendererFullscreenFlickMinimumDistance: CGFloat = 20
private let rendererFullscreenScaleDistance: CGFloat = 420
private let rendererFullscreenMaximumShrink: CGFloat = 0.16
private let rendererFullscreenMaximumFade: CGFloat = 0.08
private let rendererFullscreenMaximumCornerRadius: CGFloat = 28
private let rendererFullscreenUpwardResistance: CGFloat = 0.25
private let rendererFullscreenAnimationDuration: TimeInterval = 0.32

public struct AgentVoiceStyle {
    /// Background color for the native voice screen.
    public var backgroundColor: UIColor

    /// Background color for the native navigation bar.
    public var titleBarColor: UIColor

    /// Text/icon color for the native navigation bar.
    public var titleBarTextColor: UIColor

    /// Legacy control tint retained for compatibility with existing style initializers.
    @available(*, deprecated, message: "No longer applied; pass colors to the legacy/pill buttons directly.")
    public var controlsColor: UIColor {
        get { legacyControlsColor }
        set { legacyControlsColor = newValue }
    }

    internal var legacyControlsColor: UIColor

    /// Optional fill color override for the mute button. Defaults to `#E7E7E7`.
    public var muteButtonColor: UIColor?

    /// Optional fill color override for the end conversation button. Defaults to a red control.
    public var endConversationButtonColor: UIColor?

    /// Tint color applied to the mute button glyph and label.
    /// Defaults to `#111111` for the light default mute control; set this explicitly when using a
    /// dark custom mute button color.
    public var muteButtonIconColor: UIColor

    /// Tint color applied to the end conversation button glyph and label.
    public var endConversationButtonIconColor: UIColor

    /// Text color for the optional disclosure shown below the controls.
    public var conversationDisclosureTextColor: UIColor

    /// Font for the optional disclosure shown below the controls.
    /// Set a custom `UIFont` to configure both the typeface and point size.
    public var conversationDisclosureFont: UIFont

    /// Color for Markdown links (`[label](https://...)`) in the disclosure. Links are underlined.
    /// When nil, links use the system link color.
    public var conversationDisclosureLinkColor: UIColor?

    /// Optional override for the voice renderer background color.
    /// When nil, the renderer falls back to `backgroundColor`.
    public var rendererBackgroundColor: UIColor?

    /// Transcript bubble colors in the voice renderer.
    public var messageColors: ChatStyleColors

    /// Transcript bubble typography in the voice renderer.
    public var messageTypography: ChatStyleTypography

    /// Tint color for the send arrow in the native text composer.
    /// When nil, the default composer uses `messageColors.userBubble`.
    public var textComposerSendButtonTintColor: UIColor?

    /// Color of the voice waveform bars driven by the agent's speech.
    public var voiceWaveformAgentColor: UIColor

    /// Color of the voice waveform bars driven by the end user's microphone.
    public var voiceWaveformUserColor: UIColor

    /// Scales the waveform shown during a voice call, as a multiplier of its default size: `1` (the
    /// default) leaves it unchanged, `0.5` renders it at half size, and `2` at double size. Values
    /// outside `0` to `3` are clamped, so a bad value can't break the voice screen layout.
    public var voiceWaveformSize: CGFloat

    /// Font for the placeholder shown below the voice waveform.
    public var voicePlaceholderFont: UIFont

    /// Spacing between the voice waveform and placeholder text, in points.
    /// Negative values are treated as zero.
    public var voicePlaceholderSpacing: CGFloat

    public init(
        backgroundColor: UIColor = .systemBackground,
        titleBarColor: UIColor = .systemBackground,
        titleBarTextColor: UIColor = .label,
        controlsColor: UIColor = UIColor(red: 16 / 255, green: 34 / 255, blue: 76 / 255, alpha: 1),
        muteButtonColor: UIColor? = nil,
        endConversationButtonColor: UIColor? = nil,
        muteButtonIconColor: UIColor = UIColor(red: 17 / 255, green: 17 / 255, blue: 17 / 255, alpha: 1),
        endConversationButtonIconColor: UIColor = .white,
        conversationDisclosureTextColor: UIColor = .secondaryLabel,
        conversationDisclosureFont: UIFont = .systemFont(ofSize: 12, weight: .regular),
        conversationDisclosureLinkColor: UIColor? = nil,
        rendererBackgroundColor: UIColor? = nil,
        messageColors: ChatStyleColors = DEFAULT_CHAT_STYLE_COLORS,
        messageTypography: ChatStyleTypography = ChatStyleTypography(),
        textComposerSendButtonTintColor: UIColor? = nil,
        voiceWaveformAgentColor: UIColor = DEFAULT_VOICE_WAVEFORM_AGENT_COLOR,
        voiceWaveformUserColor: UIColor = DEFAULT_VOICE_WAVEFORM_USER_COLOR,
        voiceWaveformSize: CGFloat = DEFAULT_VOICE_WAVEFORM_SCALE,
        voicePlaceholderFont: UIFont = .systemFont(ofSize: 15, weight: .regular),
        voicePlaceholderSpacing: CGFloat = 18
    ) {
        self.backgroundColor = backgroundColor
        self.titleBarColor = titleBarColor
        self.titleBarTextColor = titleBarTextColor
        self.legacyControlsColor = controlsColor
        self.muteButtonColor = muteButtonColor
        self.endConversationButtonColor = endConversationButtonColor
        self.muteButtonIconColor = muteButtonIconColor
        self.endConversationButtonIconColor = endConversationButtonIconColor
        self.conversationDisclosureTextColor = conversationDisclosureTextColor
        self.conversationDisclosureFont = conversationDisclosureFont
        self.conversationDisclosureLinkColor = conversationDisclosureLinkColor
        self.rendererBackgroundColor = rendererBackgroundColor
        self.messageColors = messageColors
        self.messageTypography = messageTypography
        self.textComposerSendButtonTintColor = textComposerSendButtonTintColor
        self.voiceWaveformAgentColor = voiceWaveformAgentColor
        self.voiceWaveformUserColor = voiceWaveformUserColor
        self.voiceWaveformSize = voiceWaveformSize
        self.voicePlaceholderFont = voicePlaceholderFont
        self.voicePlaceholderSpacing = voicePlaceholderSpacing
    }

    @available(*, deprecated, message: "Use messageColors and messageTypography instead.")
    public init(
        backgroundColor: UIColor = .systemBackground,
        titleBarColor: UIColor = .systemBackground,
        titleBarTextColor: UIColor = .label,
        controlsColor: UIColor = UIColor(red: 16 / 255, green: 34 / 255, blue: 76 / 255, alpha: 1),
        muteButtonColor: UIColor? = nil,
        endConversationButtonColor: UIColor? = nil,
        muteButtonIconColor: UIColor = UIColor(red: 17 / 255, green: 17 / 255, blue: 17 / 255, alpha: 1),
        endConversationButtonIconColor: UIColor = .white,
        conversationDisclosureTextColor: UIColor = .secondaryLabel,
        conversationDisclosureFont: UIFont = .systemFont(ofSize: 12, weight: .regular),
        rendererBackgroundColor: UIColor? = nil,
        textComposerSendButtonTintColor: UIColor? = nil,
        userBubble: UIColor,
        userBubbleText: UIColor,
        assistantBubble: UIColor,
        assistantBubbleText: UIColor,
        messageFontFamily: String = "SF Pro, -apple-system, BlinkMacSystemFont, sans-serif",
        messageFontWeight: Int = 510,
        messageFontSize: String = "14px",
        messageLineHeight: String = "20px",
        messageLetterSpacing: String = "-0.32px"
    ) {
        let fontSize = Self.cssPixelValue(messageFontSize).map { max(1, Int($0.rounded())) }
        let fontSizeDouble = Self.cssPixelValue(messageFontSize)
        let messageBubble = ChatTextStyle(
            fontWeight: messageFontWeight,
            lineHeight: Self.cssPixelValue(messageLineHeight).flatMap { lineHeight in
                fontSizeDouble.map { lineHeight / $0 }
            },
            letterSpacing: Self.cssPixelValue(messageLetterSpacing).flatMap { letterSpacing in
                fontSizeDouble.map { letterSpacing / $0 }
            }
        )
        self.init(
            backgroundColor: backgroundColor,
            titleBarColor: titleBarColor,
            titleBarTextColor: titleBarTextColor,
            controlsColor: controlsColor,
            muteButtonColor: muteButtonColor,
            endConversationButtonColor: endConversationButtonColor,
            muteButtonIconColor: muteButtonIconColor,
            endConversationButtonIconColor: endConversationButtonIconColor,
            conversationDisclosureTextColor: conversationDisclosureTextColor,
            conversationDisclosureFont: conversationDisclosureFont,
            rendererBackgroundColor: rendererBackgroundColor,
            messageColors: ChatStyleColors(
                assistantBubble: assistantBubble,
                assistantBubbleText: assistantBubbleText,
                userBubble: userBubble,
                userBubbleText: userBubbleText
            ),
            messageTypography: ChatStyleTypography(
                fontFamily: messageFontFamily,
                fontSize: fontSize,
                userBubble: messageBubble,
                assistantBubble: messageBubble
            ),
            textComposerSendButtonTintColor: textComposerSendButtonTintColor
        )
    }

    private static func cssPixelValue(_ value: String) -> Double? {
        guard value.hasSuffix("px") else { return nil }
        return Double(value.dropLast(2))
    }
}

extension AgentVoiceStyle {
    /// User transcript bubble background color in the voice renderer.
    @available(*, deprecated, message: "Use messageColors instead.")
    public var userBubble: UIColor {
        get { messageColors.userBubble }
        set { messageColors = messageColors.with(userBubble: newValue) }
    }

    /// User transcript text color in the voice renderer.
    @available(*, deprecated, message: "Use messageColors instead.")
    public var userBubbleText: UIColor {
        get { messageColors.userBubbleText }
        set { messageColors = messageColors.with(userBubbleText: newValue) }
    }

    /// Assistant transcript bubble background color in the voice renderer.
    @available(*, deprecated, message: "Use messageColors instead.")
    public var assistantBubble: UIColor {
        get { messageColors.assistantBubble }
        set { messageColors = messageColors.with(assistantBubble: newValue) }
    }

    /// Assistant transcript text color in the voice renderer.
    @available(*, deprecated, message: "Use messageColors instead.")
    public var assistantBubbleText: UIColor {
        get { messageColors.assistantBubbleText }
        set { messageColors = messageColors.with(assistantBubbleText: newValue) }
    }

    /// Transcript bubble font family in the voice renderer.
    @available(*, deprecated, message: "Use messageTypography instead.")
    public var messageFontFamily: String {
        get { messageTypography.fontFamily ?? "SF Pro, -apple-system, BlinkMacSystemFont, sans-serif" }
        set { messageTypography = messageTypography.withGlobal(fontFamily: newValue) }
    }

    /// Transcript bubble font weight in the voice renderer.
    @available(*, deprecated, message: "Use messageTypography instead.")
    public var messageFontWeight: Int {
        get { messageTypography.userBubble?.fontWeight ?? 510 }
        set { messageTypography = messageTypography.withMessageBubble(fontWeight: newValue) }
    }

    /// Transcript bubble font size in CSS pixels.
    @available(*, deprecated, message: "Use messageTypography instead.")
    public var messageFontSize: String {
        get { "\(messageTypography.fontSize ?? 14)px" }
        set {
            messageTypography = messageTypography.withGlobal(
                fontSize: Self.cssPixelValue(newValue).map { max(1, Int($0.rounded())) }
            )
        }
    }

    /// Transcript bubble line height in CSS pixels.
    @available(*, deprecated, message: "Use messageTypography instead.")
    public var messageLineHeight: String {
        get {
            guard let lineHeight = messageTypography.userBubble?.lineHeight else { return "20px" }
            return "\(lineHeight * Double(messageTypography.fontSize ?? 14))px"
        }
        set {
            let fontSize = Double(messageTypography.fontSize ?? 14)
            messageTypography = messageTypography.withMessageBubble(
                lineHeight: Self.cssPixelValue(newValue).map { $0 / fontSize }
            )
        }
    }

    /// Transcript bubble letter spacing in CSS pixels.
    @available(*, deprecated, message: "Use messageTypography instead.")
    public var messageLetterSpacing: String {
        get {
            guard let letterSpacing = messageTypography.userBubble?.letterSpacing else { return "-0.32px" }
            return "\(letterSpacing * Double(messageTypography.fontSize ?? 14))px"
        }
        set {
            let fontSize = Double(messageTypography.fontSize ?? 14)
            messageTypography = messageTypography.withMessageBubble(
                letterSpacing: Self.cssPixelValue(newValue).map { $0 / fontSize }
            )
        }
    }

    func messageStyleJSONString() -> String {
        ChatStyle(colors: messageColors, typography: messageTypography).toJSONString()
    }
}

private extension ChatStyleColors {
    func with(
        assistantBubble: UIColor? = nil,
        assistantBubbleText: UIColor? = nil,
        userBubble: UIColor? = nil,
        userBubbleText: UIColor? = nil
    ) -> ChatStyleColors {
        ChatStyleColors(
            backgroundColor: backgroundColor,
            text: text,
            border: border,
            assistantBubble: assistantBubble ?? self.assistantBubble,
            assistantBubbleText: assistantBubbleText ?? self.assistantBubbleText,
            userBubble: userBubble ?? self.userBubble,
            userBubbleText: userBubbleText ?? self.userBubbleText,
            newChatButton: newChatButton,
            newChatButtonText: newChatButtonText,
            inputPlaceholder: inputPlaceholder,
            uploadButtonIcon: uploadButtonIcon,
            disclosure: disclosure,
            disclosureLink: disclosureLink,
            userBubbleLink: userBubbleLink,
            assistantBubbleLink: assistantBubbleLink,
            disclosureText: disclosureText,
            errorText: errorText,
            humanAgentTransferWaitingText: statusText,
            titleBar: titleBar,
            titleBarText: titleBarText,
            tintColor: tintColor
        )
    }
}

private extension ChatStyleTypography {
    /// Returns a copy with the global `fontFamily`/`fontSize` replaced, preserving
    /// the per-region typography overrides.
    func withGlobal(fontFamily: String? = nil, fontSize: Int? = nil) -> ChatStyleTypography {
        ChatStyleTypography(
            fontFamily: fontFamily ?? self.fontFamily,
            fontSize: fontSize ?? self.fontSize,
            userBubble: userBubble,
            assistantBubble: assistantBubble,
            titleBar: titleBar,
            disclosure: disclosure,
            customFonts: customFonts
        )
    }

    /// Returns a copy with the message-bubble typography updated. Voice styles
    /// user and assistant transcript bubbles identically, so the same
    /// `ChatTextStyle` is mirrored into both regions.
    func withMessageBubble(
        fontWeight: Int? = nil,
        lineHeight: Double? = nil,
        letterSpacing: Double? = nil
    ) -> ChatStyleTypography {
        let base = userBubble ?? ChatTextStyle()
        let updated = ChatTextStyle(
            fontSize: base.fontSize,
            fontWeight: fontWeight ?? base.fontWeight,
            lineHeight: lineHeight ?? base.lineHeight,
            letterSpacing: letterSpacing ?? base.letterSpacing,
            fontFamily: base.fontFamily,
            fontStyle: base.fontStyle,
            link: base.link
        )
        return ChatStyleTypography(
            fontFamily: fontFamily,
            fontSize: fontSize,
            userBubble: updated,
            assistantBubble: updated,
            titleBar: titleBar,
            disclosure: disclosure,
            customFonts: customFonts
        )
    }
}

/// Configuration for `AgentVoiceController`.
public struct AgentVoiceControllerOptions {
    /// Name for this voice agent, displayed as the navigation item title.
    public let name: String

    /// Optional override for the navigation bar title.
    public var titleBarMessage: String?

    /// Hide the native navigation bar. The containing view is then responsible for any title or
    /// app bar UI.
    public var hideTitleBar: Bool = false

    /// Customize the look and feel of native voice UI elements.
    public var voiceStyle: AgentVoiceStyle = AgentVoiceStyle()

    /// Optional override for the native mute button component.
    public var muteButton: UIButton?

    /// Optional override for the native unmute button component.
    public var unmuteButton: UIButton?

    /// Optional override for the native end-call button component.
    public var endCallButton: UIButton?

    /// Optional override for the compact mute button shown beside the text composer.
    public var compactMuteButton: UIButton?

    /// Optional override for the compact unmute button shown beside the text composer.
    public var compactUnmuteButton: UIButton?

    /// Optional override for the compact end-call button shown beside the text composer.
    public var compactEndCallButton: UIButton?

    /// Optional override for the native text composer component.
    public var textComposerView: VoiceTextComposerView?

    /// Optional spacing override for the native mute/end controls row.
    /// Set this when providing custom buttons that need a spacing different from the SDK defaults.
    public var controlsSpacing: CGFloat?

    /// Optional distribution override for the native mute/end controls row.
    /// Set this when providing custom buttons that should not use the SDK's pill or legacy layout.
    public var controlsDistribution: UIStackView.Distribution?

    /// Text shown in the native voice waveform placeholder before the first
    /// renderable attachment is displayed.
    public var voicePlaceholderText: String = "How can I help you today?"

    /// Optional icon override for the central waveform. Use an SVG/vector asset from the host app
    /// asset catalog or any `UIImage`. The image is rendered as-provided (its own colors), so pass a
    /// template image if you want it tinted. It replaces the live waveform entirely and is shown
    /// statically, so `voiceStyle.voiceWaveformSize` and the waveform colors do not apply.
    public var voiceWaveformIcon: UIImage?

    /// Optional disclosure text shown below the native mute/end controls.
    public var disclosureText: String?

    /// Optional icon override for the mute button. Use an SVG/vector asset from
    /// the host app asset catalog or any template `UIImage`.
    /// When set, this replaces the default animated waveform.
    public var muteIcon: UIImage?

    /// Optional icon override for the muted state. Defaults to the SDK mic-off icon.
    public var mutedIcon: UIImage?

    /// Optional icon override for the end conversation button. Use an SVG/vector asset from
    /// the host app asset catalog or any template `UIImage`.
    public var endConversationIcon: UIImage?

    /// Optional key/value pairs to include in SVP `open.subMsg.agentParameters`.
    /// These values are treated as secrets by the voice backend and should be
    /// used for sensitive runtime context needed at voice start.
    public var voiceAgentParameters: [String: String]?

    /// A signed JWT that identifies the end user for this voice session.
    /// Empty values are normalized to nil, so downstream code can treat nil
    /// as the single "no token" state.
    public var userIdentityToken: String? {
        didSet {
            if userIdentityToken?.isEmpty == true {
                userIdentityToken = nil
            }
        }
    }

    /// Locale used for SVP voice session setup.
    /// Defaults to the current device locale.
    public var locale: Locale = .current

    /// An optional external conversation ID supplied by the host app for a new voice conversation.
    /// Use a unique value of at most 256 UTF-8 bytes for each new conversation. Reusing an external
    /// ID does not resume a prior voice session. Use `AgentVoiceChatCoordinator` and its
    /// `prepareVoiceReconnect()` (or the built-in reconnect button) to continue an existing voice
    /// and chat conversation; it manages the required resume state. When nil, the SDK generates a
    /// conversation ID.
    public var voiceConversationID: String?

    /// Requests resume only when the SDK also supplies the server-issued resume token.
    /// `AgentVoiceChatCoordinator` manages this state; setting this directly without the token does
    /// not resume a prior voice session.
    public var resumeConversation: Bool = false

    /// When true, mutes microphone capture while the agent is speaking.
    /// Prevents speaker audio from being picked up by the mic and
    /// misinterpreted as a user interruption.
    public var disableInterruptions: Bool = false

    /// Sent as `enableText` in the SVP `open` submessage. Defaults to `true`.
    public var enableText: Bool = true

    /// Sent as `forwardAgentAttachments` in the SVP `open` submessage. Defaults to `true`.
    public var forwardAgentAttachments: Bool = true

    /// When true, adds a text input and conversation-event transcript to the native voice surface.
    public var enableTextInput: Bool = false

    /// When true, keeps the loading indicator on screen from the start of the voice session until
    /// the agent's first message renders, instead of switching to the waveform and
    /// `voicePlaceholderText` when the greeting starts. The message renders when its first
    /// attachment draws (a loading card counts; an "attachment unavailable" box doesn't) or asks to
    /// go fullscreen. Greeting audio can play while it waits. The wait also ends on a renderer
    /// error, a session error, the end of the call, 5 seconds after greeting audio starts, or 12
    /// seconds after the voice session starts, whichever comes first. When the wait ends, the
    /// screen shows what it would show with this option off. While waiting, the loading screen
    /// uses `backgroundColor` if it is opaque, and `UIColor.systemBackground` otherwise. With
    /// `enableTextInput`, the transcript loads under the loading indicator and the text composer is
    /// hidden until the wait ends; the mute and end-call controls stay usable. Text bubbles alone
    /// do not end the wait. Defaults to `false`.
    public var holdLoadingUntilFirstMessageRenders: Bool = false

    /// When true, uses compact mute and end-call controls, keeping them beside the text composer.
    public var useCompactControls: Bool = false

    /// When true with `enableTextInput`, streams live user transcription text in the renderer.
    public var enableLiveTranscription: Bool = false

    /// Placeholder shown in the native text composer.
    public var textComposerPlaceholder: String = "Type a reply"

    /// Accessibility action label for exiting a fullscreen interactive attachment.
    public var fullscreenAttachmentExitLabel: String = "Exit full screen"

    /// Error banner text shown when the server rejects the voice connection's credentials
    /// (HTTP 401 or 403).
    public var voiceConnectionErrorMessage: String = "Voice connection failed: Please check your credentials or try again later"

    /// Error banner text shown when the voice session fails for any other reason, such as a lost
    /// connection that could not be re-established.
    public var voiceConnectionLostErrorMessage: String = "Voice connection lost. Please try again."

    /// Error banner text shown when the device refuses audio as voice starts, for example during
    /// another call.
    public var voiceAudioUnavailableErrorMessage: String = "Voice audio isn't available right now."

    /// Error banner text shown when an audio interruption from another app ends the voice session.
    public var voiceAudioInterruptedErrorMessage: String = "Voice ended because another app is using audio."

    /// Banner text shown while the SDK reconnects after a dropped connection.
    public var voiceReconnectingMessage: String = "Reconnecting…"

    public init(name: String) {
        self.name = name
        self.titleBarMessage = nil
    }

    @available(*, deprecated, message: "Use voiceAgentParameters instead.")
    public var voiceAgentSecrets: [String: String]? {
        get { voiceAgentParameters }
        set { voiceAgentParameters = newValue }
    }

    // MARK: - SDK-internal options
    //
    // These options are configured by `AgentVoiceChatCoordinator` and are not part of the public
    // SDK surface. To opt into unified voice/chat flows, use the coordinator rather than setting
    // these directly.

    /// When true, shows a navigation-bar button that lets the user switch from voice to chat
    /// without ending the conversation. Tapping the button disconnects the SVP session with the
    /// `continue_in_chat` close reason and invokes `onSwitchToChat`.
    internal var canSwitchToChat: Bool = false

    /// Accessibility label and (when an icon is unavailable) title used for the switch-to-chat
    /// button.
    internal var switchToChatLabel: String = "Continue in chat"

    /// Callback invoked when the conversation switches from voice to chat. `agentInitiated` is true
    /// for a server/agent-driven handoff (the agent requested continue-in-chat) and false for a
    /// user action (the switch-to-chat button or an end that routes to chat).
    internal var onSwitchToChat: ((_ agentInitiated: Bool) -> Void)?

    /// When true, tapping End closes the SVP session with the `continue_in_chat` close reason and
    /// invokes `onSwitchToChat` instead of `onVoiceEnded`.
    internal var autoShowChatOnEnd: Bool = false

    /// When true, dismissing the voice view (e.g. back navigation) while the session is still
    /// active closes the SVP session with the `continue_in_chat` close reason instead of `normal`,
    /// keeping the conversation resumable in chat. `onVoiceDismissed` still fires.
    internal var continueInChatOnDismiss: Bool = false

    /// Optional hint describing why the client is resuming. Only meaningful when
    /// `resumeConversation` is true; when set, the server emits a `continue-in-voice` client event
    /// so the agent can greet the user back to voice.
    internal var resumeReason: AgentVoiceResumeReason?

    /// Server-issued SVP resume token from a prior `opened` message. Sent on the open submessage to
    /// authorize resuming the existing conversation. Captured and persisted by
    /// `AgentVoiceChatCoordinator`; do not set directly.
    internal var resumeToken: String?

}

public extension AgentVoiceControllerOptions {
    /// Replaces the default compact controls with the legacy circular controls.
    ///
    /// Reuses the `muteIcon`, `mutedIcon`, and `endConversationIcon` overrides when set, falling back
    /// to the SDK's circular-control glyphs otherwise. With no arguments, it uses
    /// `voiceStyle.muteButtonColor`, `voiceStyle.endConversationButtonColor`,
    /// `voiceStyle.endConversationButtonIconColor`, and `voiceStyle.controlsColor`. Pass
    /// `backgroundColor` or `iconColor` to force all controls to the same fill or glyph color.
    mutating func useLegacyVoiceControls(
        backgroundColor: UIColor? = nil,
        iconColor: UIColor? = nil
    ) {
        let muteBackground = backgroundColor ?? voiceStyle.muteButtonColor ?? voiceStyle.legacyControlsColor
        let endCallBackground = backgroundColor ?? voiceStyle.endConversationButtonColor ?? voiceStyle.legacyControlsColor
        let muteIconColor = iconColor ?? .white
        let endCallIconColor = iconColor ?? voiceStyle.endConversationButtonIconColor
        muteButton = MuteButtonLegacy(backgroundColor: muteBackground, iconColor: muteIconColor, muteIcon: muteIcon)
        unmuteButton = UnmuteButtonLegacy(backgroundColor: muteBackground, iconColor: muteIconColor, unmuteIcon: mutedIcon)
        endCallButton = EndCallButtonLegacy(backgroundColor: endCallBackground, iconColor: endCallIconColor, icon: endConversationIcon)
    }
}

/// Displays a native voice conversation with an embedded WebView for rendering
/// agent attachments. Voice audio is handled natively via VoiceSessionManager
/// (SVP WebSocket), while attachments are rendered by a VoiceRendererView
/// that loads the agent's web bundle directly -- no conversation state, no
/// credential seeding, no refresh polling.
public class AgentVoiceController: UIViewController, VoiceSessionDelegate, VoiceRendererDelegate, VoiceRendererContentDelegate {
    private let agent: Agent
    internal private(set) var options: AgentVoiceControllerOptions
    private var voiceSession: VoiceSessionManager?
    private var secretRefreshOrchestrator: SecretRefreshOrchestrator?
    private var renderer: VoiceRendererView?
    private var rendererContainer: UIView?
    private var rendererFullscreenBar: UIView?
    private var rendererFullscreenHandle: UIView?
    private var rendererInlineConstraints: [NSLayoutConstraint] = []
    private var rendererFullscreenConstraints: [NSLayoutConstraint] = []
    private var rendererInlineTopConstraint: NSLayoutConstraint?
    private var rendererFullscreenTopConstraint: NSLayoutConstraint?
    private var rendererFullscreenAnimator: UIViewPropertyAnimator?
    private var rendererFullscreenPanStartTranslationY: CGFloat = 0
    private var isRendererPastDismissThreshold = false
    private let rendererFullscreenHaptic = UIImpactFeedbackGenerator(style: .light)
    private var isRendererFullscreen = false
    private var hasShownFirstAttachment = false
    private var rendererFailed = false
    private var hasAttemptedRendererLoad = false
    private var pendingRenderableAttachmentBatches: [[[String: Any]]] = []
    private var lastRenderableAttachmentsSignature: String?
    private var deliveredConversationAttachmentSignatures: Set<String> = []
    private var isMuted = false
    private var latestInputAudioLevel: Float = 0
    private var latestOutputAudioLevel: Float = 0

    /// The center visual shown above the placeholder label: the live waveform by default, or the
    /// host's static `voiceWaveformIcon` when one is supplied. Exactly one exists per controller.
    private enum PlaceholderCenterVisual {
        case waveform(VoiceWaveformView)
        case icon(UIImageView)

        var view: UIView {
            switch self {
            case .waveform(let waveform): return waveform
            case .icon(let icon): return icon
            }
        }
    }

    private let placeholderContainer = UIView()
    private let placeholderCenterVisual: PlaceholderCenterVisual
    private let placeholderLabel = UILabel()
    private let loadingContainer = UIView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let errorBannerView = UIView()
    private let errorBannerLabel = UILabel()
    private var isShowingReconnectingBanner = false
    private let errorBannerColor = UIColor(red: 242 / 255, green: 75 / 255, blue: 39 / 255, alpha: 1)
    private let bannerHeight: CGFloat = 48
    /// Keeps the renderer, inline or fullscreen, below the banner while the banner shows.
    private var rendererContainerTopConstraint: NSLayoutConstraint?

    private var muteButton: UIButton?
    private var unmuteButton: UIButton?
    private var endButton: UIButton?
    private var compactMuteButton: UIButton?
    private var compactUnmuteButton: UIButton?
    private var compactEndButton: UIButton?
    private var muteLevelDisplay: VoiceMuteLevelDisplaying?
    private var compactMuteLevelDisplay: VoiceMuteLevelDisplaying?
    private let controlsContainer = UIView()
    private var textComposerView: VoiceTextComposerView?
    private var normalButtonsStack: UIStackView?
    private var compactButtonsStack: UIStackView?
    private var shouldNormalButtonsFillMessageRail = false
    private let disclosureTextView = UITextView()
    private lazy var disclosureLinkDelegate = DisclosureLinkDelegate { [weak self] url in
        self?.openLink(url)
    }
    private var previousNavigationBarHidden: Bool?
    private var hasShutdownVoiceSession = false
    private var hasFiredMessageSendReady = false
    private enum ControlState {
        case active
        case errorAwaitingExit
        case ended

        var sessionEnabled: Bool { self == .active }
        var exitEnabled: Bool { self != .ended }
    }

    private var controlState: ControlState = .active
    private var hasReceivedInitialGreeting = false
    private var hasReceivedInitialAudioMessage = false
    private var initialGreetingFallbackWorkItem: DispatchWorkItem?
    private let initialGreetingFallbackDelay: TimeInterval = 2.0
    /// Set while `holdLoadingUntilFirstMessageRenders` keeps the loading indicator over the renderer.
    /// System uptime, like Android's, so a wall-clock change can't move the timeout.
    private var firstMessageHoldDeadline: TimeInterval?
    private var isHoldingLoadingForFirstMessage: Bool { firstMessageHoldDeadline != nil }
    /// An attachment arrived while the hold was on; the hold defers its reveal.
    private var hasAttachmentAwaitingReveal = false
    private var firstMessageHoldTimeoutWorkItem: DispatchWorkItem?
    /// Covers the start turn's lookups, a cold renderer load, and the first card render with
    /// headroom, while still recovering from a missing card before the screen looks stuck.
    static let firstMessageHoldTimeout: TimeInterval = 12.0
    /// How long the hold continues once greeting audio plays, so an agent that sends no opening
    /// card doesn't leave the spinner up for most of its greeting.
    static let firstMessageHoldGreetingGrace: TimeInterval = 5.0
    /// Internal so tests can run the timeout without waiting for it.
    var scheduleFirstMessageHoldTimeout: (TimeInterval, DispatchWorkItem) -> Void = { delay, workItem in
        DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
    }
    private var automaticallyStartsVoiceSession = true

    private var shouldHideTitleBar: Bool {
        options.hideTitleBar && !options.canSwitchToChat
    }

    public weak var voiceCallbacks: VoiceCallbacks?

    public init(agent: Agent, options: AgentVoiceControllerOptions = AgentVoiceControllerOptions(name: "Voice Agent")) {
        self.agent = agent
        self.options = options
        if let waveformIcon = options.voiceWaveformIcon {
            placeholderCenterVisual = .icon(UIImageView(image: waveformIcon))
        } else {
            placeholderCenterVisual = .waveform(VoiceWaveformView())
        }
        let trimmedTitleBarMessage = options.titleBarMessage?.trimmingCharacters(in: .whitespacesAndNewlines)
        let title = (trimmedTitleBarMessage?.isEmpty == false) ? trimmedTitleBarMessage! : options.name
        super.init(nibName: nil, bundle: nil)
        navigationItem.title = title
        if options.canSwitchToChat {
            navigationItem.rightBarButtonItem = UIBarButtonItem(
                primaryAction: UIAction(
                    title: options.switchToChatLabel,
                    image: UIImage(systemName: "bubble.left.and.bubble.right")
                ) { [weak self] _ in
                    self?.switchToChatTapped()
                }
            )
        }
        updateNavigationBarAppearance()
    }

    internal convenience init(
        agent: Agent,
        options: AgentVoiceControllerOptions,
        automaticallyStartsVoiceSession: Bool
    ) {
        self.init(agent: agent, options: options)
        self.automaticallyStartsVoiceSession = automaticallyStartsVoiceSession
    }

    required init?(coder: NSCoder) {
        fatalError("Unreachable")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = options.voiceStyle.backgroundColor
        debugLog("AgentVoiceController: voice view loaded, conversationRendererURL=\(agent.config.conversationRendererURL)")
        setupBottomControls()
        setupWaveformPlaceholder()
        setupErrorBanner()
        setLoadingStateVisible(true)
        if automaticallyStartsVoiceSession {
            startVoiceSession()
        }
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        guard shouldHideTitleBar, let navigationController else { return }
        previousNavigationBarHidden = navigationController.isNavigationBarHidden
        navigationController.setNavigationBarHidden(true, animated: animated)
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        updateWaveformCompositingBackdrop()
        voiceSession?.resumeListening()
    }

    public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.hasDifferentColorAppearance(comparedTo: traitCollection) == true {
            updateWaveformCompositingBackdrop()
        }
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if isRendererFullscreen {
            renderer?.requestInlineDisplayMode()
            setRendererFullscreen(false)
        }
        if let previousNavigationBarHidden, let navigationController {
            navigationController.setNavigationBarHidden(previousNavigationBarHidden, animated: animated)
            self.previousNavigationBarHidden = nil
        }
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if shouldShutdownVoiceSessionOnDisappear {
            shutdownVoiceSessionIfNeeded(closeReason: dismissalCloseReason)
            fireDismissedIfNeeded()
        }
    }

    deinit {
        cancelInitialGreetingFallback()
        firstMessageHoldTimeoutWorkItem?.cancel()
        shutdownVoiceSessionIfNeeded(closeReason: dismissalCloseReason)
        fireDismissedIfNeeded()
    }

    // MARK: - Voice Session

    private func startVoiceSession() {
        setControlState(.active)
        let voiceAgentParameters = options.voiceAgentParameters ?? [:]
        let voiceConversationID: String
        if let id = options.voiceConversationID {
            voiceConversationID = id
        } else {
            assert(!options.resumeConversation, "voiceConversationID must be set when resumeConversation is true")
            voiceConversationID = UUID().uuidString
        }
        let session = VoiceSessionManager(
            config: agent.config,
            conversationId: voiceConversationID,
            resumeConversation: options.resumeConversation,
            resumeReason: options.resumeReason,
            resumeToken: options.resumeToken,
            disableInterruptions: options.disableInterruptions,
            locale: options.locale,
            agentParameters: voiceAgentParameters,
            userIdentityToken: options.userIdentityToken,
            enableText: options.enableText,
            forwardAgentAttachments: options.forwardAgentAttachments,
            enableConversationEvents: options.enableTextInput,
            delegate: self
        )
        self.voiceSession = session
        self.secretRefreshOrchestrator = SecretRefreshOrchestrator(voiceSession: session, callbacks: voiceCallbacks)
        // The hold starts first so a text-input transcript is created under the loading cover.
        beginFirstMessageHoldIfNeeded()
        if options.enableTextInput {
            ensureVoiceRendererLoaded()
        }
        session.connect()
        updateUI(for: .connecting)
    }

    private func shutdownVoiceSessionIfNeeded(closeReason: AgentVoiceCloseReason = .normal) {
        guard !hasShutdownVoiceSession else { return }
        hasShutdownVoiceSession = true
        secretRefreshOrchestrator?.cancel()
        secretRefreshOrchestrator = nil
        voiceSession?.disconnect(closeReason: closeReason)
        voiceSession = nil
    }

    private var shouldShutdownVoiceSessionOnDisappear: Bool {
        isBeingDismissed || isMovingFromParent || navigationController?.isBeingDismissed == true
    }

    /// Dismissal of a coordinator-managed session keeps the conversation resumable in chat; direct
    /// integrations keep the pre-existing terminal close.
    private var dismissalCloseReason: AgentVoiceCloseReason {
        options.continueInChatOnDismiss ? .continueInChat : .normal
    }

    // MARK: - VoiceSessionDelegate

    public func voiceSession(_ session: VoiceSessionManager, didReceiveCredentials conversationID: String, encryptionKey: String) {
        debugLog("Voice session received credentials: conversationID=\(conversationID)")
        DispatchQueue.main.async {
            self.voiceCallbacks?.onSessionInfoReceived(conversationID: conversationID, encryptionKey: encryptionKey)
        }
    }

    public func voiceSession(_ session: VoiceSessionManager, didReceiveResumeToken token: String) {
        DispatchQueue.main.async {
            self.voiceCallbacks?.onResumeTokenReceived(token: token)
        }
    }

    public func voiceSession(_ session: VoiceSessionManager, didChangeState state: VoiceSessionManager.State) {
        DispatchQueue.main.async {
            self.updateUI(for: state)
            self.fireMessageSendReadyIfNeeded(state: state)
        }
    }

    private func fireMessageSendReadyIfNeeded(state: VoiceSessionManager.State) {
        guard !hasFiredMessageSendReady, state == .listening || state == .speaking else { return }
        hasFiredMessageSendReady = true
        voiceCallbacks?.onMessageSendReady()
    }

    public func voiceSessionDidReceiveInitialAudio(_ session: VoiceSessionManager) {
        DispatchQueue.main.async {
            self.hasReceivedInitialAudioMessage = true
            self.cancelInitialGreetingFallback()
        }
    }

    public func voiceSessionDidStartInitialAudioPlayback(_ session: VoiceSessionManager) {
        DispatchQueue.main.async {
            if let deadline = self.firstMessageHoldDeadline {
                self.armFirstMessageHoldTimeout(
                    until: min(deadline, ProcessInfo.processInfo.systemUptime + Self.firstMessageHoldGreetingGrace)
                )
            }
            self.markInitialGreetingReceivedIfNeeded()
        }
    }

    public func voiceSession(_ session: VoiceSessionManager, didUpdateInputAudioLevel level: Float) {
        guard !isMuted else { return }
        latestInputAudioLevel = level
        muteLevelDisplay?.setInputLevel(level)
        if compactButtonsStack?.isHidden == false {
            compactMuteLevelDisplay?.setInputLevel(level)
        }
    }

    public func voiceSession(_ session: VoiceSessionManager, didUpdateOutputAudioLevel level: Float) {
        latestOutputAudioLevel = level
        muteLevelDisplay?.setOutputLevel(level)
        if compactButtonsStack?.isHidden == false {
            compactMuteLevelDisplay?.setOutputLevel(level)
        }
    }

    public func voiceSession(_ session: VoiceSessionManager, didUpdateInputAudioBands bands: [Float]) {
        guard !isMuted else { return }
        setWaveformUserLevels(bands)
    }

    public func voiceSession(_ session: VoiceSessionManager, didUpdateOutputAudioBands bands: [Float]) {
        setWaveformAgentLevels(bands)
    }

    public func voiceSession(_ session: VoiceSessionManager, didReceiveConversationEvent event: AgentVoiceConversationEvent) {
        DispatchQueue.main.async {
            guard self.options.enableTextInput else {
                return
            }
            self.deliverConversationEventAttachmentsIfNeeded(event)
            if self.rendererFailed {
                return
            }
            self.ensureVoiceRendererLoaded()
            self.revealRendererContentIfNeeded()
            self.markInitialGreetingReceivedIfNeeded()
            self.renderer?.pushConversationEvent(event)
        }
    }

    public func voiceSession(_ session: VoiceSessionManager, didReceiveAttachments attachments: [[String: Any]]) {
        // Peel off any secret_refresh custom attachments and route them to
        // the orchestrator. The renderer cannot handle these and the host's
        // VoiceCallbacks is the right destination.
        var attachments = attachments
        var secretRefreshAttachments: [[String: Any]] = []
        attachments.removeAll { raw in
            if SecretRefreshOrchestrator.isSecretRefreshAttachment(raw) {
                secretRefreshAttachments.append(raw)
                return true
            }
            return false
        }
        if !secretRefreshAttachments.isEmpty, let secretRefreshOrchestrator {
            // Pick up the latest callbacks reference each time, in case the host
            // assigned voiceCallbacks after we constructed the orchestrator.
            secretRefreshOrchestrator.setCallbacks(voiceCallbacks)
            for attachment in secretRefreshAttachments {
                secretRefreshOrchestrator.handle(attachment: attachment)
            }
        }

        let attachmentTypes = attachments.compactMap { $0["type"] as? String }
        debugLog(
            "AgentVoiceController: received \(attachments.count) attachment(s) from SVP, types=\(attachmentTypes), renderer=\(renderer != nil ? "ready" : "nil")"
        )

        if options.enableTextInput {
            // Text input mode renders assistant text and attachments from ordered conversation
            // events so cards stay attached to the transcript message they belong to. Rendering
            // attachments_server batches as well would duplicate those cards and can reorder them.
            debugLog("AgentVoiceController: skipping attachments_server render because enableTextInput uses conversation events")
            return
        }

        if !attachments.isEmpty {
            let signature = renderableBatchSignature(attachments)
            if let signature, signature == lastRenderableAttachmentsSignature {
                debugLog("AgentVoiceController: dropping duplicate renderable attachment batch")
                return
            }
            lastRenderableAttachmentsSignature = signature

            let agentAttachments = attachments.compactMap(AgentAttachment.init(raw:))
            DispatchQueue.main.async {
                if !agentAttachments.isEmpty {
                    self.voiceCallbacks?.onAgentAttachments(attachments: agentAttachments)
                }

                if self.rendererFailed {
                    return
                }

                // Lazily load the renderer so voice startup/UI presentation is never blocked by WebView load.
                self.ensureVoiceRendererLoaded()
                if self.rendererFailed {
                    return
                }

                self.revealRendererContentIfNeeded()

                if let renderer = self.renderer {
                    renderer.pushAttachments(attachments)
                } else {
                    self.pendingRenderableAttachmentBatches.append(attachments)
                }
            }
        } else {
            debugLog("AgentVoiceController: no renderable attachments in batch; renderer load skipped")
        }
    }

    private func deliverConversationEventAttachmentsIfNeeded(_ event: AgentVoiceConversationEvent) {
        let attachments = event.attachments.filter { !SecretRefreshOrchestrator.isSecretRefreshAttachment($0) }
        guard !attachments.isEmpty, let batchSignature = renderableBatchSignature(attachments) else {
            return
        }
        guard deliveredConversationAttachmentSignatures.insert("\(event.messageId):\(batchSignature)").inserted else {
            return
        }
        let parsedAttachments = attachments.compactMap(AgentAttachment.init(raw:))
        guard !parsedAttachments.isEmpty else {
            return
        }
        if event.role == userConversationEventRole {
            voiceCallbacks?.onUserAttachments(attachments: parsedAttachments)
        } else {
            voiceCallbacks?.onAgentAttachments(attachments: parsedAttachments)
        }
    }

    private func renderableBatchSignature(_ attachments: [[String: Any]]) -> String? {
        guard let data = try? JSONSerialization.data(withJSONObject: attachments, options: [.sortedKeys]) else {
            return nil
        }
        return data.base64EncodedString()
    }

    private func revealRendererContentIfNeeded() {
        guard !hasShownFirstAttachment else { return }
        if isHoldingLoadingForFirstMessage {
            hasAttachmentAwaitingReveal = true
            return
        }
        hasShownFirstAttachment = true
        placeholderContainer.isHidden = true
        placeholderWaveform?.resetLevels()
        rendererContainer?.isHidden = false
    }

    public func voiceSession(_ session: VoiceSessionManager, didEncounterError error: Error) {
        debugLog("Voice session error: \(error)")
        showErrorState(message: userFacingErrorMessage(for: error, rejectionStatusCode: session.handshakeRejectionStatusCode))
        DispatchQueue.main.async {
            self.voiceCallbacks?.onVoiceError(error: error)
        }
    }

    public func voiceSessionDidStartReconnecting(_ session: VoiceSessionManager) {
        DispatchQueue.main.async {
            guard self.controlState == .active else { return }
            self.isShowingReconnectingBanner = true
            self.showBanner(
                message: self.options.voiceReconnectingMessage,
                backgroundColor: defaultMuteControlBackgroundColor,
                textColor: defaultMuteControlIconColor
            )
            self.voiceCallbacks?.onVoiceReconnecting()
        }
    }

    public func voiceSessionDidReconnect(_ session: VoiceSessionManager) {
        DispatchQueue.main.async {
            if self.isShowingReconnectingBanner {
                self.isShowingReconnectingBanner = false
                self.setBannerHidden(true)
            }
            self.voiceCallbacks?.onVoiceReconnected()
        }
    }

    public func voiceSessionDidEnd(_ session: VoiceSessionManager) {
        DispatchQueue.main.async {
            self.updateUI(for: .ended)
            guard !self.hasShutdownVoiceSession else { return }
            self.hasShutdownVoiceSession = true
            self.fireEndedIfNeeded()
        }
    }

    public func voiceSessionDidRequestContinueInChat(_ session: VoiceSessionManager) {
        DispatchQueue.main.async {
            self.updateUI(for: .ended)
            // The server already closed the SVP session for the handoff; mark it shut down and
            // fire the switch-to-chat exit so the coordinator presents chat. The exit-callback
            // guard prevents double-firing if the user had also tapped Continue in chat.
            self.hasShutdownVoiceSession = true
            self.fireSwitchedToChatIfNeeded(agentInitiated: true)
        }
    }

    // MARK: - Voice Renderer

    private func loadVoiceRenderer() {
        guard !hasAttemptedRendererLoad else { return }
        hasAttemptedRendererLoad = true

        let rendererView = VoiceRendererView(
            agent: agent,
            options: options,
            delegate: self,
            supportsFullscreen: true
        )
        rendererView.contentDelegate = self
        rendererView.backgroundColor = options.voiceStyle.backgroundColor
        self.renderer = rendererView

        let containerView = UIView()
        containerView.translatesAutoresizingMaskIntoConstraints = false
        containerView.backgroundColor = options.voiceStyle.rendererBackgroundColor ?? options.voiceStyle.backgroundColor
        // A held renderer stays laid out and drawing under the loading indicator; a hidden web view
        // may never report its first card.
        containerView.isHidden = !isHoldingLoadingForFirstMessage
        containerView.accessibilityElementsHidden = isHoldingLoadingForFirstMessage
        containerView.layer.cornerCurve = .continuous
        containerView.layer.masksToBounds = true
        rendererContainer = containerView
        if isHoldingLoadingForFirstMessage {
            view.insertSubview(containerView, belowSubview: placeholderContainer)
        } else {
            view.addSubview(containerView)
        }

        let fullscreenBar = makeRendererFullscreenBar()
        rendererFullscreenBar = fullscreenBar
        containerView.addSubview(fullscreenBar)

        rendererView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(rendererView)

        let inlineTopConstraint = rendererView.topAnchor.constraint(equalTo: containerView.topAnchor)
        let fullscreenTopConstraint = rendererView.topAnchor.constraint(equalTo: fullscreenBar.bottomAnchor)
        rendererInlineTopConstraint = inlineTopConstraint
        rendererFullscreenTopConstraint = fullscreenTopConstraint

        // Shared by inline and fullscreen, so a banner never covers the fullscreen bar.
        let containerTopConstraint = containerView.topAnchor.constraint(
            equalTo: view.safeAreaLayoutGuide.topAnchor,
            constant: errorBannerView.isHidden ? 0 : bannerHeight
        )
        rendererContainerTopConstraint = containerTopConstraint
        rendererInlineConstraints = [
            containerView.bottomAnchor.constraint(equalTo: controlsContainer.topAnchor),
        ]
        // Fullscreen stays within the safe area: seat maps and similar embedded UI
        // content is task UI, which per platform convention never extends
        // under the notch or home indicator (that treatment is for media).
        rendererFullscreenConstraints = [
            containerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
        ]
        NSLayoutConstraint.activate([
            containerTopConstraint,
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            fullscreenBar.topAnchor.constraint(equalTo: containerView.topAnchor),
            fullscreenBar.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            fullscreenBar.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            fullscreenBar.heightAnchor.constraint(equalToConstant: rendererFullscreenBarHeight),
            rendererView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            rendererView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            rendererView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
            inlineTopConstraint,
        ] + rendererInlineConstraints)
    }

    private func makeRendererFullscreenBar() -> UIView {
        let bar = UIView()
        bar.translatesAutoresizingMaskIntoConstraints = false
        bar.backgroundColor = options.voiceStyle.titleBarColor
        bar.isHidden = true
        bar.isAccessibilityElement = true
        bar.accessibilityLabel = options.fullscreenAttachmentExitLabel
        bar.accessibilityCustomActions = [
            UIAccessibilityCustomAction(name: options.fullscreenAttachmentExitLabel) { [weak self] _ in
                guard self?.isRendererFullscreen == true else { return false }
                self?.exitRendererFullscreen()
                return true
            },
        ]

        let handle = UIView()
        handle.translatesAutoresizingMaskIntoConstraints = false
        handle.backgroundColor = options.voiceStyle.titleBarTextColor.withAlphaComponent(0.24)
        handle.layer.cornerRadius = 2.5
        rendererFullscreenHandle = handle
        bar.addSubview(handle)

        let separator = UIView()
        separator.translatesAutoresizingMaskIntoConstraints = false
        separator.backgroundColor = .separator
        bar.addSubview(separator)

        let panGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handleRendererFullscreenPan(_:)))
        bar.addGestureRecognizer(panGestureRecognizer)

        NSLayoutConstraint.activate([
            handle.topAnchor.constraint(equalTo: bar.topAnchor, constant: 7),
            handle.centerXAnchor.constraint(equalTo: bar.centerXAnchor),
            handle.widthAnchor.constraint(equalToConstant: 36),
            handle.heightAnchor.constraint(equalToConstant: 5),
            separator.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            separator.bottomAnchor.constraint(equalTo: bar.bottomAnchor),
            separator.heightAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale),
        ])
        return bar
    }

    private func setRendererFullscreen(_ fullscreen: Bool, animated: Bool = false) {
        dispatchPrecondition(condition: .onQueue(.main))
        guard fullscreen != isRendererFullscreen,
              let rendererContainer,
              let rendererFullscreenBar,
              let rendererInlineTopConstraint,
              let rendererFullscreenTopConstraint else { return }

        rendererFullscreenAnimator?.stopAnimation(true)
        rendererFullscreenAnimator = nil
        isRendererFullscreen = fullscreen

        if fullscreen {
            NSLayoutConstraint.deactivate(rendererInlineConstraints)
            rendererInlineTopConstraint.isActive = false
            rendererFullscreenBar.isHidden = false
            rendererFullscreenBar.alpha = 1
            rendererFullscreenTopConstraint.isActive = true
            NSLayoutConstraint.activate(rendererFullscreenConstraints)
            resetRendererFullscreenPresentation()
            view.bringSubviewToFront(rendererContainer)
            view.layoutIfNeeded()
            UIAccessibility.post(notification: .screenChanged, argument: rendererFullscreenBar)
        } else {
            NSLayoutConstraint.deactivate(rendererFullscreenConstraints)
            rendererFullscreenTopConstraint.isActive = false
            rendererInlineTopConstraint.isActive = true
            NSLayoutConstraint.activate(rendererInlineConstraints)
            updateRendererDismissThreshold(false)
            if animated {
                let timing = UICubicTimingParameters(
                    controlPoint1: CGPoint(x: 0.32, y: 0.72),
                    controlPoint2: CGPoint(x: 0, y: 1)
                )
                let animator = UIViewPropertyAnimator(
                    duration: rendererFullscreenAnimationDuration,
                    timingParameters: timing
                )
                animator.addAnimations {
                    self.resetRendererFullscreenPresentation()
                    rendererFullscreenBar.alpha = 0
                    self.view.layoutIfNeeded()
                }
                animator.addCompletion { [weak self, weak rendererFullscreenBar] _ in
                    guard let self, !self.isRendererFullscreen else { return }
                    rendererFullscreenBar?.isHidden = true
                    rendererFullscreenBar?.alpha = 1
                    self.rendererFullscreenAnimator = nil
                    UIAccessibility.post(notification: .layoutChanged, argument: nil)
                }
                rendererFullscreenAnimator = animator
                animator.startAnimation()
                return
            }
            resetRendererFullscreenPresentation()
            rendererFullscreenBar.isHidden = true
        }
        view.layoutIfNeeded()
    }

    private func resetRendererFullscreenPresentation() {
        rendererContainer?.transform = .identity
        rendererContainer?.alpha = 1
        rendererContainer?.layer.cornerRadius = 0
    }

    private func updateRendererDismissThreshold(_ isPastThreshold: Bool) {
        guard isPastThreshold != isRendererPastDismissThreshold else { return }
        isRendererPastDismissThreshold = isPastThreshold
        rendererFullscreenHandle?.backgroundColor = options.voiceStyle.titleBarTextColor.withAlphaComponent(
            isPastThreshold ? 0.48 : 0.24
        )
        if isPastThreshold {
            rendererFullscreenHaptic.impactOccurred(intensity: 0.7)
        }
    }

    private func exitRendererFullscreen() {
        guard isRendererFullscreen else { return }
        setRendererFullscreen(false, animated: true)
        renderer?.requestInlineDisplayMode()
    }

    @objc private func handleRendererFullscreenPan(_ gestureRecognizer: UIPanGestureRecognizer) {
        guard isRendererFullscreen, let rendererContainer else { return }

        switch gestureRecognizer.state {
        case .began:
            if let rendererFullscreenAnimator {
                if let presentationLayer = rendererContainer.layer.presentation() {
                    let transform = CATransform3DGetAffineTransform(presentationLayer.transform)
                    let scale = hypot(transform.a, transform.c)
                    let displayedTranslationY = transform.ty +
                        rendererContainer.bounds.height * (1 - scale) / 2
                    rendererFullscreenPanStartTranslationY = displayedTranslationY < 0
                        ? displayedTranslationY / rendererFullscreenUpwardResistance
                        : displayedTranslationY
                } else {
                    rendererFullscreenPanStartTranslationY = 0
                }
                rendererFullscreenAnimator.stopAnimation(true)
                self.rendererFullscreenAnimator = nil
                applyRendererFullscreenDrag(
                    translationY: rendererFullscreenPanStartTranslationY,
                    to: rendererContainer
                )
            } else {
                rendererFullscreenPanStartTranslationY = 0
            }
            gestureRecognizer.setTranslation(.zero, in: view)
            rendererFullscreenHaptic.prepare()
        case .changed:
            let translationY = rendererFullscreenPanStartTranslationY + gestureRecognizer.translation(in: view).y
            applyRendererFullscreenDrag(translationY: translationY, to: rendererContainer)
        case .ended:
            let translationY = rendererFullscreenPanStartTranslationY + gestureRecognizer.translation(in: view).y
            rendererFullscreenPanStartTranslationY = 0
            let velocityY = gestureRecognizer.velocity(in: view).y
            let isDownwardFlick = velocityY > rendererFullscreenDismissVelocity &&
                translationY > rendererFullscreenFlickMinimumDistance
            if translationY > rendererFullscreenDismissDistance || isDownwardFlick {
                exitRendererFullscreen()
            } else {
                snapRendererFullscreenBack()
            }
        case .cancelled, .failed:
            rendererFullscreenPanStartTranslationY = 0
            snapRendererFullscreenBack()
        default:
            break
        }
    }

    private func applyRendererFullscreenDrag(translationY: CGFloat, to rendererContainer: UIView) {
        let resistedTranslationY = translationY < 0
            ? translationY * rendererFullscreenUpwardResistance
            : translationY
        let progress = min(max(translationY, 0) / rendererFullscreenScaleDistance, 1)
        let scale = 1 - rendererFullscreenMaximumShrink * progress
        let scaleOffset = rendererContainer.bounds.height * (1 - scale) / 2
        rendererContainer.transform = CGAffineTransform(
            a: scale,
            b: 0,
            c: 0,
            d: scale,
            tx: 0,
            ty: resistedTranslationY - scaleOffset
        )
        rendererContainer.alpha = 1 - rendererFullscreenMaximumFade * progress
        rendererContainer.layer.cornerRadius = rendererFullscreenMaximumCornerRadius * progress
        updateRendererDismissThreshold(translationY > rendererFullscreenDismissDistance)
    }

    private func snapRendererFullscreenBack() {
        guard isRendererFullscreen else { return }
        updateRendererDismissThreshold(false)
        rendererFullscreenAnimator?.stopAnimation(true)
        let animator = UIViewPropertyAnimator(
            duration: rendererFullscreenAnimationDuration,
            dampingRatio: 0.82
        ) { [weak self] in
            self?.resetRendererFullscreenPresentation()
        }
        animator.addCompletion { [weak self] _ in
            self?.rendererFullscreenAnimator = nil
        }
        rendererFullscreenAnimator = animator
        animator.startAnimation()
    }

    public override func accessibilityPerformEscape() -> Bool {
        guard isRendererFullscreen else {
            return super.accessibilityPerformEscape()
        }
        exitRendererFullscreen()
        return true
    }

    private func ensureVoiceRendererLoaded() {
        if renderer == nil {
            debugLog("AgentVoiceController: loading voice renderer, conversationRendererURL=\(agent.config.conversationRendererURL)")
            loadVoiceRenderer()
            if let renderer {
                let pending = pendingRenderableAttachmentBatches
                pendingRenderableAttachmentBatches.removeAll()
                for batch in pending {
                    renderer.pushAttachments(batch)
                }
            }
        }
    }

    // MARK: - VoiceRendererDelegate

    public func mobileRenderer(_ renderer: VoiceRendererView, didSendMessage text: String, attachments: [[String: Any]]) {
        debugLog("VoiceRendererDelegate: didSendMessage text=\(text.isEmpty ? "(empty)" : "\"\(text.prefix(80))\""), attachments=\(attachments.count)")

        if !text.isEmpty {
            debugLog("VoiceRendererDelegate: sending text_client: \(text.prefix(80))")
            voiceSession?.sendTextClient(text)
        }

        if !attachments.isEmpty {
            debugLog("VoiceRendererDelegate: sending attachments_client with \(attachments.count) attachment(s)")
            voiceSession?.sendAttachmentsClient(attachments)
        }
    }

    public func mobileRenderer(_ renderer: VoiceRendererView, didChangeContentHeight height: CGFloat) {
        // Layout is handled by the WebView's scroll view
    }

    func voiceRenderer(_ renderer: VoiceRendererView, didRenderAttachment cardRendered: Bool?) {
        dispatchPrecondition(condition: .onQueue(.main))
        // nil comes from renderers that predate `cardRendered`; their first report ends the hold.
        guard cardRendered != false, isHoldingLoadingForFirstMessage else { return }
        endFirstMessageHoldOnRenderedContent()
    }

    private func endFirstMessageHoldOnRenderedContent() {
        // Something drew, so end on it even if its attachment never passed through the reveal gate.
        hasAttachmentAwaitingReveal = true
        endFirstMessageHold()
        // The drawn card stands in for the greeting, matching Android, where it keeps a recreated
        // view from showing the loading indicator again.
        markInitialGreetingReceivedIfNeeded()
    }

    public func mobileRenderer(_ renderer: VoiceRendererView, didChangeDisplayMode displayMode: VoiceRendererDisplayMode) {
        DispatchQueue.main.async {
            let fullscreen = self.controlState == .active && displayMode == .fullscreen
            // Only a mounted attachment asks for fullscreen, so the request ends the hold like a
            // drawn card does, and the renderer never goes fullscreen above the cover.
            if fullscreen, self.isHoldingLoadingForFirstMessage {
                self.endFirstMessageHoldOnRenderedContent()
            }
            self.setRendererFullscreen(fullscreen)
        }
    }

    public func mobileRenderer(_ renderer: VoiceRendererView, didEncounterError error: Error) {
        debugLog("AgentVoiceController: renderer error: \(error)")
        rendererFailed = true
        DispatchQueue.main.async {
            // A failed renderer has nothing to reveal.
            self.hasAttachmentAwaitingReveal = false
            self.endFirstMessageHold()
            self.setRendererFullscreen(false)
            self.rendererContainer?.isHidden = true
            self.placeholderContainer.isHidden = false
        }
    }

    public func mobileRenderer(_ renderer: VoiceRendererView, didClickLink url: URL) {
        openLink(url)
    }

    private func openLink(_ url: URL) {
        if voiceCallbacks?.onLinkClick(url: url) == true {
            return
        }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    // MARK: - Navigation Bar

    private func updateNavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = options.voiceStyle.titleBarColor
        appearance.titleTextAttributes = [
            .foregroundColor: options.voiceStyle.titleBarTextColor,
            .font: UIFont.systemFont(ofSize: 17, weight: .medium),
        ]
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
        navigationItem.compactScrollEdgeAppearance = appearance
    }

    // MARK: - Placeholder UI

    private func setupWaveformPlaceholder() {
        placeholderContainer.translatesAutoresizingMaskIntoConstraints = false
        placeholderContainer.backgroundColor = .clear
        view.addSubview(placeholderContainer)

        // The waveform sizes itself from `voiceWaveformSize`, while a host-supplied icon is
        // aspect-fit into a fixed slot because a host image's intrinsic size is arbitrary.
        let centerVisual = placeholderCenterVisual.view
        centerVisual.translatesAutoresizingMaskIntoConstraints = false
        var centerVisualConstraints: [NSLayoutConstraint] = []
        switch placeholderCenterVisual {
        case .icon(let icon):
            icon.contentMode = .scaleAspectFit
            centerVisualConstraints = [
                icon.widthAnchor.constraint(equalToConstant: Self.placeholderWaveformIconSize),
                icon.heightAnchor.constraint(equalToConstant: Self.placeholderWaveformIconSize),
            ]
        case .waveform(let waveform):
            // Web hides the input row for two seconds to avoid Chrome capturing its startup sound.
            // Native iOS has no equivalent browser artifact, so it deliberately starts immediately.
            waveform.compositingBackdropColor = options.voiceStyle.backgroundColor
            waveform.agentColor = options.voiceStyle.voiceWaveformAgentColor
            waveform.userColor = options.voiceStyle.voiceWaveformUserColor
            waveform.scale = options.voiceStyle.voiceWaveformSize
        }
        placeholderContainer.addSubview(centerVisual)

        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLabel.text = options.voicePlaceholderText
        placeholderLabel.textColor = UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 238 / 255, green: 238 / 255, blue: 238 / 255, alpha: 184 / 255)
                : UIColor(red: 17 / 255, green: 17 / 255, blue: 17 / 255, alpha: 184 / 255)
        }
        placeholderLabel.font = options.voiceStyle.voicePlaceholderFont
        placeholderLabel.textAlignment = .center
        placeholderContainer.addSubview(placeholderLabel)

        loadingContainer.translatesAutoresizingMaskIntoConstraints = false
        loadingContainer.backgroundColor = .clear
        placeholderContainer.addSubview(loadingContainer)

        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false
        loadingIndicator.hidesWhenStopped = false
        loadingIndicator.color = options.voiceStyle.titleBarTextColor
        loadingContainer.addSubview(loadingIndicator)

        NSLayoutConstraint.activate([
            placeholderContainer.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            placeholderContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            placeholderContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            placeholderContainer.bottomAnchor.constraint(equalTo: controlsContainer.topAnchor),

            centerVisual.centerXAnchor.constraint(equalTo: placeholderContainer.centerXAnchor),
            centerVisual.centerYAnchor.constraint(equalTo: placeholderContainer.centerYAnchor, constant: -22),

            placeholderLabel.topAnchor.constraint(
                equalTo: centerVisual.bottomAnchor,
                constant: max(0, options.voiceStyle.voicePlaceholderSpacing)
            ),
            placeholderLabel.leadingAnchor.constraint(equalTo: placeholderContainer.leadingAnchor, constant: 24),
            placeholderLabel.trailingAnchor.constraint(equalTo: placeholderContainer.trailingAnchor, constant: -24),

            loadingContainer.centerXAnchor.constraint(equalTo: placeholderContainer.centerXAnchor),
            // Align loading spinner with the waveform's center so the load-to-ready transition has
            // no vertical jump.
            loadingContainer.centerYAnchor.constraint(equalTo: placeholderContainer.centerYAnchor, constant: -22),
            loadingContainer.leadingAnchor.constraint(greaterThanOrEqualTo: placeholderContainer.leadingAnchor, constant: 24),
            loadingContainer.trailingAnchor.constraint(lessThanOrEqualTo: placeholderContainer.trailingAnchor, constant: -24),

            loadingIndicator.centerXAnchor.constraint(equalTo: loadingContainer.centerXAnchor),
            loadingIndicator.topAnchor.constraint(equalTo: loadingContainer.topAnchor),
            loadingIndicator.bottomAnchor.constraint(equalTo: loadingContainer.bottomAnchor),
        ] + centerVisualConstraints)
    }

    /// Side of the square slot a host-supplied `voiceWaveformIcon` is aspect-fit into.
    private static let placeholderWaveformIconSize: CGFloat = 36

    /// The live waveform when it is the center visual, or nil when the host's static
    /// `voiceWaveformIcon` is shown instead (level updates are meaningless then).
    private var placeholderWaveform: VoiceWaveformView? {
        if case .waveform(let waveform) = placeholderCenterVisual { return waveform }
        return nil
    }

    private func updateWaveformCompositingBackdrop() {
        guard
            let waveform = placeholderWaveform,
            let window = view.window,
            !waveform.bounds.isEmpty
        else {
            return
        }

        let waveformOrigin = waveform.convert(waveform.bounds.origin, to: window)
        let placeholderWasHidden = placeholderContainer.isHidden
        placeholderContainer.isHidden = true
        defer { placeholderContainer.isHidden = placeholderWasHidden }

        let format = UIGraphicsImageRendererFormat()
        format.scale = window.screen.scale
        format.opaque = true
        waveform.compositingBackdropImage = UIGraphicsImageRenderer(
            size: waveform.bounds.size,
            format: format
        ).image { rendererContext in
            let context = rendererContext.cgContext
            context.setFillColor(UIColor.black.cgColor)
            context.fill(waveform.bounds)
            context.translateBy(x: -waveformOrigin.x, y: -waveformOrigin.y)
            window.layer.render(in: context)
        }
    }

    /// Level updates stop once the renderer takes over the center of the screen, so the waveform's
    /// display link isn't kept alive behind it.
    private func setWaveformUserLevels(_ bands: [Float]) {
        guard !placeholderContainer.isHidden else { return }
        placeholderWaveform?.setUserLevels(bands)
    }

    private func setWaveformAgentLevels(_ bands: [Float]) {
        guard !placeholderContainer.isHidden else { return }
        placeholderWaveform?.setAgentLevels(bands)
    }

    private func setupErrorBanner() {
        errorBannerView.translatesAutoresizingMaskIntoConstraints = false
        errorBannerView.backgroundColor = errorBannerColor
        errorBannerView.isHidden = true
        view.addSubview(errorBannerView)

        errorBannerLabel.translatesAutoresizingMaskIntoConstraints = false
        errorBannerLabel.textColor = .white
        errorBannerLabel.font = .systemFont(ofSize: 13, weight: .regular)
        errorBannerLabel.textAlignment = .center
        errorBannerLabel.numberOfLines = 2
        errorBannerView.addSubview(errorBannerLabel)

        NSLayoutConstraint.activate([
            errorBannerView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            errorBannerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            errorBannerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            errorBannerView.heightAnchor.constraint(equalToConstant: bannerHeight),

            errorBannerLabel.leadingAnchor.constraint(equalTo: errorBannerView.leadingAnchor, constant: 16),
            errorBannerLabel.trailingAnchor.constraint(equalTo: errorBannerView.trailingAnchor, constant: -16),
            errorBannerLabel.centerYAnchor.constraint(equalTo: errorBannerView.centerYAnchor),
        ])
    }

    // MARK: - Bottom Controls

    private func setupBottomControls() {
        controlsContainer.translatesAutoresizingMaskIntoConstraints = false
        controlsContainer.backgroundColor = .clear
        view.addSubview(controlsContainer)

        let buttonsStack: UIStackView?
        if !options.enableTextInput || !options.useCompactControls || usesOnlyNormalControlsWithTextInput {
            let usesDefaultCompactControls =
                options.useCompactControls &&
                options.muteButton == nil && options.unmuteButton == nil && options.endCallButton == nil
            let muteButton = options.muteButton ?? defaultMuteButton(useCompactLayout: usesDefaultCompactControls)
            let unmuteButton = options.unmuteButton ?? defaultUnmuteButton(useCompactLayout: usesDefaultCompactControls)
            let endCallButton = options.endCallButton ?? defaultEndCallButton(useCompactLayout: usesDefaultCompactControls)
            buttonsStack = makeControlButtonsStack(
                muteButton: muteButton,
                unmuteButton: unmuteButton,
                endButton: endCallButton
            )
        } else {
            buttonsStack = nil
        }
        configureControlsLayout(buttonsStack: buttonsStack)
    }

    private var usesOnlyNormalControlsWithTextInput: Bool {
        let hasCompactOverrides =
            options.compactMuteButton != nil ||
            options.compactUnmuteButton != nil ||
            options.compactEndCallButton != nil
        let hasNormalOverrides =
            options.muteButton != nil || options.unmuteButton != nil || options.endCallButton != nil
        return options.enableTextInput &&
            options.useCompactControls &&
            !hasCompactOverrides &&
            hasNormalOverrides
    }

    private func defaultMuteButton(useCompactLayout: Bool) -> UIButton {
        if useCompactLayout {
            return defaultCompactMuteButton()
        }
        let muteButtonColor = options.voiceStyle.muteButtonColor ?? defaultMuteControlBackgroundColor
        return MuteButtonPill(
            backgroundColor: muteButtonColor,
            iconColor: defaultMuteButtonIconColor(for: muteButtonColor),
            muteIcon: options.muteIcon,
            waveformIcon: nil,
            waveformUserColor: options.voiceStyle.voiceWaveformUserColor,
            waveformAgentColor: options.voiceStyle.voiceWaveformAgentColor
        )
    }

    private func defaultUnmuteButton(useCompactLayout: Bool) -> UIButton {
        if useCompactLayout {
            return defaultCompactUnmuteButton()
        }
        let muteButtonColor = options.voiceStyle.muteButtonColor ?? defaultMuteControlBackgroundColor
        return UnmuteButtonPill(
            backgroundColor: muteButtonColor,
            unmuteIcon: options.mutedIcon
        )
    }

    private func defaultMuteButtonIconColor(for backgroundColor: UIColor) -> UIColor {
        let configuredIconColor = options.voiceStyle.muteButtonIconColor
        guard
            options.voiceStyle.muteButtonColor != nil,
            configuredIconColor.matches(defaultMuteControlIconColor, using: traitCollection)
        else {
            return configuredIconColor
        }
        return backgroundColor.contrastingBlackOrWhite(
            using: traitCollection,
            darkColor: defaultMuteControlIconColor
        )
    }

    private func defaultEndCallButton(useCompactLayout: Bool) -> UIButton {
        if useCompactLayout {
            return defaultCompactEndCallButton()
        }
        let endConversationButtonColor = options.voiceStyle.endConversationButtonColor ?? UIColor(red: 242 / 255, green: 75 / 255, blue: 39 / 255, alpha: 1)
        return EndCallButtonPill(
            backgroundColor: endConversationButtonColor,
            iconColor: options.voiceStyle.endConversationButtonIconColor,
            icon: options.endConversationIcon
        )
    }

    private func makeControlButtonsStack(
        muteButton: UIButton,
        unmuteButton: UIButton,
        endButton: UIButton
    ) -> UIStackView {
        muteButton.addTarget(self, action: #selector(muteTapped), for: .touchUpInside)
        unmuteButton.addTarget(self, action: #selector(muteTapped), for: .touchUpInside)
        endButton.addTarget(self, action: #selector(endTapped), for: .touchUpInside)

        self.muteButton = muteButton
        self.unmuteButton = unmuteButton
        self.endButton = endButton
        muteLevelDisplay = muteButton as? VoiceMuteLevelDisplaying

        let buttonsStack = UIStackView()
        buttonsStack.translatesAutoresizingMaskIntoConstraints = false
        buttonsStack.axis = .horizontal
        buttonsStack.alignment = .center
        let usesDefaultCompactControls =
            options.useCompactControls &&
            options.muteButton == nil && options.unmuteButton == nil && options.endCallButton == nil
        if usesLegacyControls(muteButton: muteButton, unmuteButton: unmuteButton, endButton: endButton) {
            buttonsStack.distribution = .fill
            buttonsStack.spacing = 28
            shouldNormalButtonsFillMessageRail = false
        } else if usesDefaultCompactControls {
            buttonsStack.distribution = .fill
            buttonsStack.spacing = compactControlsSpacing
            shouldNormalButtonsFillMessageRail = false
        } else {
            buttonsStack.distribution = .fillEqually
            buttonsStack.spacing = customControlsSpacing
            shouldNormalButtonsFillMessageRail = true
        }
        if let controlsDistribution = options.controlsDistribution {
            buttonsStack.distribution = controlsDistribution
            shouldNormalButtonsFillMessageRail = false
        }
        if let controlsSpacing = options.controlsSpacing {
            buttonsStack.spacing = controlsSpacing
        }
        buttonsStack.addArrangedSubview(makeMuteToggleContainer(muteButton: muteButton, unmuteButton: unmuteButton))
        buttonsStack.addArrangedSubview(endButton)
        updateMuteControl(isMuted: false)
        normalButtonsStack = buttonsStack
        return buttonsStack
    }

    private func usesLegacyControls(muteButton: UIButton, unmuteButton: UIButton, endButton: UIButton) -> Bool {
        muteButton is MuteButtonLegacy ||
            unmuteButton is UnmuteButtonLegacy ||
            endButton is EndCallButtonLegacy
    }

    private func makeMuteToggleContainer(muteButton: UIButton, unmuteButton: UIButton) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false

        for button in [muteButton, unmuteButton] {
            container.addSubview(button)
            NSLayoutConstraint.activate([
                button.topAnchor.constraint(equalTo: container.topAnchor),
                button.leadingAnchor.constraint(equalTo: container.leadingAnchor),
                button.trailingAnchor.constraint(equalTo: container.trailingAnchor),
                button.bottomAnchor.constraint(equalTo: container.bottomAnchor),
            ])
        }

        return container
    }

    private func makeCompactControlButtonsStack() -> UIStackView {
        let muteButton = options.compactMuteButton ?? defaultCompactMuteButton()
        let unmuteButton = options.compactUnmuteButton ?? defaultCompactUnmuteButton()
        let endButton = options.compactEndCallButton ?? defaultCompactEndCallButton()

        muteButton.addTarget(self, action: #selector(muteTapped), for: .touchUpInside)
        unmuteButton.addTarget(self, action: #selector(muteTapped), for: .touchUpInside)
        endButton.addTarget(self, action: #selector(endTapped), for: .touchUpInside)

        compactMuteButton = muteButton
        compactUnmuteButton = unmuteButton
        compactEndButton = endButton
        compactMuteLevelDisplay = muteButton as? VoiceMuteLevelDisplaying

        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = compactControlsSpacing
        let muteToggleContainer = makeMuteToggleContainer(muteButton: muteButton, unmuteButton: unmuteButton)
        muteToggleContainer.setContentHuggingPriority(.required, for: .horizontal)
        muteToggleContainer.setContentCompressionResistancePriority(.required, for: .horizontal)
        endButton.setContentHuggingPriority(.required, for: .horizontal)
        endButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        stack.addArrangedSubview(muteToggleContainer)
        stack.addArrangedSubview(endButton)
        compactButtonsStack = stack
        updateMuteControl(isMuted: isMuted)
        return stack
    }

    private func defaultCompactMuteButton() -> UIButton {
        let muteButtonColor = options.voiceStyle.muteButtonColor ?? defaultMuteControlBackgroundColor
        return MuteButtonPill(
            backgroundColor: muteButtonColor,
            iconColor: defaultMuteButtonIconColor(for: muteButtonColor),
            muteIcon: options.muteIcon,
            waveformUserColor: options.voiceStyle.voiceWaveformUserColor,
            waveformAgentColor: options.voiceStyle.voiceWaveformAgentColor,
            layout: .compact
        )
    }

    private func defaultCompactUnmuteButton() -> UIButton {
        let muteButtonColor = options.voiceStyle.muteButtonColor ?? defaultMuteControlBackgroundColor
        return UnmuteButtonPill(
            backgroundColor: muteButtonColor,
            unmuteIcon: options.mutedIcon,
            title: "Unmute",
            layout: .compact
        )
    }

    private func defaultCompactEndCallButton() -> UIButton {
        let endConversationButtonColor = options.voiceStyle.endConversationButtonColor ?? UIColor(red: 242 / 255, green: 75 / 255, blue: 39 / 255, alpha: 1)
        return EndCallButtonPill(
            backgroundColor: endConversationButtonColor,
            iconColor: options.voiceStyle.endConversationButtonIconColor,
            icon: options.endConversationIcon,
            layout: .compact
        )
    }

    private func configureControlsLayout(buttonsStack: UIStackView?) {
        disclosureTextView.translatesAutoresizingMaskIntoConstraints = false
        configureDisclosureText()
        disclosureTextView.isHidden = options.disclosureText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
        let controlsBottomPadding: CGFloat = disclosureTextView.isHidden ? 18 : 4

        let controlsStack = UIStackView()
        controlsStack.translatesAutoresizingMaskIntoConstraints = false
        controlsStack.axis = .vertical
        controlsStack.alignment = .center
        controlsStack.spacing = 12
        controlsContainer.addSubview(controlsStack)

        if options.enableTextInput {
            let composer = makeTextComposerView()
            let editingRow = UIStackView(arrangedSubviews: [composer])
            editingRow.translatesAutoresizingMaskIntoConstraints = false
            editingRow.axis = .horizontal
            editingRow.alignment = .center
            editingRow.spacing = compactComposerControlsSpacing
            composer.setContentHuggingPriority(.defaultLow, for: .horizontal)
            composer.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            if !usesOnlyNormalControlsWithTextInput {
                let compactControls = makeCompactControlButtonsStack()
                compactControls.setContentHuggingPriority(.required, for: .horizontal)
                compactControls.setContentCompressionResistancePriority(.required, for: .horizontal)
                editingRow.addArrangedSubview(compactControls)
            }
            controlsStack.addArrangedSubview(editingRow)
            editingRow.widthAnchor.constraint(equalTo: controlsStack.widthAnchor).isActive = true
        }
        if let buttonsStack {
            controlsStack.addArrangedSubview(buttonsStack)
        }
        controlsStack.addArrangedSubview(disclosureTextView)

        let controlsBottomConstraint: NSLayoutConstraint
        if options.enableTextInput, #available(iOS 15.0, *) {
            controlsBottomConstraint = controlsContainer.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor)
        } else {
            controlsBottomConstraint = controlsContainer.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        }

        var constraints = [
            controlsContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            controlsContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            controlsBottomConstraint,

            controlsStack.topAnchor.constraint(equalTo: controlsContainer.topAnchor, constant: 16),
            controlsStack.leadingAnchor.constraint(equalTo: controlsContainer.leadingAnchor, constant: messageRailHorizontalInset),
            controlsStack.trailingAnchor.constraint(equalTo: controlsContainer.trailingAnchor, constant: -messageRailHorizontalInset),
            controlsStack.bottomAnchor.constraint(equalTo: controlsContainer.bottomAnchor, constant: -controlsBottomPadding),
            disclosureTextView.leadingAnchor.constraint(equalTo: controlsContainer.leadingAnchor, constant: 24),
            disclosureTextView.trailingAnchor.constraint(equalTo: controlsContainer.trailingAnchor, constant: -24),
        ]
        if let buttonsStack {
            constraints.append(
                shouldNormalButtonsFillMessageRail
                    ? buttonsStack.widthAnchor.constraint(equalTo: controlsStack.widthAnchor)
                    : buttonsStack.widthAnchor.constraint(lessThanOrEqualTo: controlsStack.widthAnchor)
            )
        }
        NSLayoutConstraint.activate(constraints)
        updateTextComposerEditingState(isEditing: false)
    }

    private func configureDisclosureText() {
        var disclosure = DisclosureMarkdown.attributedText(
            options.disclosureText ?? "",
            font: options.voiceStyle.conversationDisclosureFont
        )
        let hasLinks = disclosure.runs.contains { $0.link != nil }
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        disclosure.uiKit.foregroundColor = options.voiceStyle.conversationDisclosureTextColor
        disclosure.uiKit.paragraphStyle = paragraphStyle
        disclosureTextView.attributedText = NSAttributedString(disclosure)
        disclosureTextView.linkTextAttributes = [
            .foregroundColor: options.voiceStyle.conversationDisclosureLinkColor ?? .link,
            .underlineStyle: NSUnderlineStyle.single.rawValue,
        ]
        disclosureTextView.isEditable = false
        disclosureTextView.isScrollEnabled = false
        // Links in a UITextView are tappable only when it is selectable.
        disclosureTextView.isSelectable = hasLinks
        disclosureTextView.isUserInteractionEnabled = hasLinks
        disclosureTextView.backgroundColor = .clear
        disclosureTextView.textContainerInset = .zero
        disclosureTextView.textContainer.lineFragmentPadding = 0
        disclosureTextView.delegate = disclosureLinkDelegate
    }

    private func makeTextComposerView() -> UIView {
        let composer = options.textComposerView ?? VoiceTextComposerView(
            placeholder: options.textComposerPlaceholder,
            sendButtonTintColor: options.voiceStyle.textComposerSendButtonTintColor ?? options.voiceStyle.messageColors.userBubble
        )
        composer.onEditingChanged = { [weak self] isEditing in
            self?.updateTextComposerEditingState(isEditing: isEditing)
        }
        composer.onSend = { [weak self] in
            self?.sendComposerText()
        }
        textComposerView = composer
        return composer
    }

    private func updateTextComposerEditingState(isEditing: Bool) {
        guard options.enableTextInput else { return }
        let useOnlyNormalControls = usesOnlyNormalControlsWithTextInput
        let showNormalControls = useOnlyNormalControls || (!options.useCompactControls && !isEditing)
        let showCompactControls = !useOnlyNormalControls && (options.useCompactControls || isEditing)
        compactButtonsStack?.isHidden = !showCompactControls
        normalButtonsStack?.isHidden = !showNormalControls
        let disclosureIsEmpty = options.disclosureText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true
        disclosureTextView.isHidden = disclosureIsEmpty || (!options.useCompactControls && isEditing)
        if showCompactControls, !isMuted {
            compactMuteLevelDisplay?.setInputLevel(latestInputAudioLevel)
            compactMuteLevelDisplay?.setOutputLevel(latestOutputAudioLevel)
        } else {
            compactMuteLevelDisplay?.resetLevels()
        }
    }

    private func updateMuteControl(isMuted: Bool) {
        muteButton?.isHidden = isMuted
        unmuteButton?.isHidden = !isMuted
        compactMuteButton?.isHidden = isMuted
        compactUnmuteButton?.isHidden = !isMuted
        if isMuted {
            muteLevelDisplay?.resetLevels()
            compactMuteLevelDisplay?.resetLevels()
        } else {
            muteLevelDisplay?.setInputLevel(latestInputAudioLevel)
            muteLevelDisplay?.setOutputLevel(latestOutputAudioLevel)
            if compactButtonsStack?.isHidden == false {
                compactMuteLevelDisplay?.setInputLevel(latestInputAudioLevel)
                compactMuteLevelDisplay?.setOutputLevel(latestOutputAudioLevel)
            }
        }
    }

    private func updateUI(for state: VoiceSessionManager.State) {
        switch state {
        case .connecting:
            refreshActiveControls()
            setLoadingStateVisible(!hasReceivedInitialGreeting)
            cancelInitialGreetingFallback()
        case .listening:
            setLoadingStateVisible(!hasReceivedInitialGreeting)
            scheduleInitialGreetingFallbackIfNeeded()
            refreshActiveControls()
        case .speaking:
            setLoadingStateVisible(!hasReceivedInitialGreeting)
            cancelInitialGreetingFallback()
            refreshActiveControls()
        case .ended:
            endFirstMessageHold()
            setLoadingStateVisible(false)
            cancelInitialGreetingFallback()
            if isShowingReconnectingBanner {
                isShowingReconnectingBanner = false
                setBannerHidden(true)
            }
            latestInputAudioLevel = 0
            latestOutputAudioLevel = 0
            placeholderWaveform?.resetLevels()
            muteLevelDisplay?.resetLevels()
            compactMuteLevelDisplay?.resetLevels()
            if controlState != .errorAwaitingExit {
                setControlState(.ended)
            }
        }
    }

    private func refreshActiveControls() {
        if controlState == .active {
            setControlState(.active)
        }
    }

    private func setControlState(_ state: ControlState) {
        controlState = state
        let sessionEnabled = state.sessionEnabled
        let exitEnabled = state.exitEnabled
        let sessionAlpha: CGFloat = sessionEnabled ? 1.0 : 0.5
        for button in [muteButton, unmuteButton, compactMuteButton, compactUnmuteButton].compactMap({ $0 }) {
            button.isEnabled = sessionEnabled
            button.alpha = sessionAlpha
        }
        let exitAlpha: CGFloat = exitEnabled ? 1.0 : 0.5
        for button in [endButton, compactEndButton].compactMap({ $0 }) {
            button.isEnabled = exitEnabled
            button.alpha = exitAlpha
        }
        if !isHoldingLoadingForFirstMessage {
            textComposerView?.setEnabled(sessionEnabled && options.enableTextInput)
        }
        navigationItem.rightBarButtonItem?.isEnabled = sessionEnabled
    }

    private func showErrorState(message: String) {
        DispatchQueue.main.async {
            self.endFirstMessageHold()
            self.setControlState(.errorAwaitingExit)
            self.latestInputAudioLevel = 0
            self.latestOutputAudioLevel = 0
            self.placeholderWaveform?.resetLevels()
            self.muteLevelDisplay?.resetLevels()
            self.compactMuteLevelDisplay?.resetLevels()
            self.shutdownVoiceSessionIfNeeded()
            self.showErrorBanner(message: message)

            if self.isRendererFullscreen {
                self.setRendererFullscreen(false)
                self.renderer?.requestInlineDisplayMode()
            }

            if self.hasShownFirstAttachment {
                // Keep the existing renderer content visible if the call drops mid-conversation.
                self.rendererContainer?.isHidden = false
                self.placeholderContainer.isHidden = true
            } else {
                // Failure before initial response: show a clean canvas behind the error banner.
                self.rendererContainer?.isHidden = true
                self.placeholderContainer.isHidden = true
            }

            self.setLoadingStateVisible(false)
        }
    }

    private func showErrorBanner(message: String) {
        isShowingReconnectingBanner = false
        showBanner(message: message, backgroundColor: errorBannerColor, textColor: .white)
    }

    private func showBanner(message: String, backgroundColor: UIColor, textColor: UIColor) {
        errorBannerView.backgroundColor = backgroundColor
        errorBannerLabel.textColor = textColor
        errorBannerLabel.text = message
        setBannerHidden(false)
        view.bringSubviewToFront(errorBannerView)
    }

    private func setBannerHidden(_ hidden: Bool) {
        errorBannerView.isHidden = hidden
        rendererContainerTopConstraint?.constant = hidden ? 0 : bannerHeight
    }

    private func userFacingErrorMessage(for error: Error, rejectionStatusCode: Int?) -> String {
        if let audio = error as? VoiceAudioError {
            switch audio.reason {
            case .unavailable:
                return options.voiceAudioUnavailableErrorMessage
            case .interrupted:
                return options.voiceAudioInterruptedErrorMessage
            }
        }
        switch rejectionStatusCode {
        case 401, 403:
            return options.voiceConnectionErrorMessage
        default:
            return options.voiceConnectionLostErrorMessage
        }
    }

    public func endConversation(closeReason: AgentVoiceCloseReason = .normal) {
        endConversationForExit(closeReason: closeReason)
    }

    /// Sends a message on behalf of the user, with optional attachments, into the voice
    /// conversation. The agent treats the text as if the user had said it.
    ///
    /// Returns `false` without sending when the voice session cannot accept messages yet or has
    /// ended. Wait for `VoiceCallbacks.onMessageSendReady()` before sending. `true` means the
    /// message was sent, not that the agent has processed it.
    @discardableResult
    public func sendUserMessage(_ message: String, attachments: [UserAttachment] = []) -> Bool {
        dispatchPrecondition(condition: .onQueue(.main))
        guard !message.isEmpty || !attachments.isEmpty else { return false }
        guard let voiceSession, voiceSession.isMessageSendReady else { return false }
        if !message.isEmpty, !voiceSession.sendTextClient(message) {
            return false
        }
        if !attachments.isEmpty {
            return voiceSession.sendAttachmentsClient(attachments.map(\.svpPayload))
        }
        return true
    }

    /// Sends attachments on behalf of the user into the voice conversation.
    ///
    /// Returns `false` without sending when the voice session cannot accept messages yet or has
    /// ended. Wait for `VoiceCallbacks.onMessageSendReady()` before sending. `true` means the
    /// attachments were sent, not that the agent has processed them.
    @discardableResult
    public func sendUserAttachment(_ attachments: [UserAttachment]) -> Bool {
        sendUserMessage("", attachments: attachments)
    }

    private func endConversationForExit(closeReason: AgentVoiceCloseReason = .normal) {
        shutdownVoiceSessionIfNeeded(closeReason: closeReason)
        fireEndedIfNeeded()
    }

    private enum ExitCallbackFired {
        case none, ended, dismissed, switchedToChat
    }
    private var exitCallbackFired: ExitCallbackFired = .none

    private func fireEndedIfNeeded() {
        guard exitCallbackFired == .none else { return }
        exitCallbackFired = .ended
        voiceCallbacks?.onVoiceEnded()
    }

    private func fireDismissedIfNeeded() {
        guard exitCallbackFired == .none else { return }
        exitCallbackFired = .dismissed
        voiceCallbacks?.onVoiceDismissed()
    }

    private func fireSwitchedToChatIfNeeded(agentInitiated: Bool) {
        guard exitCallbackFired == .none else { return }
        exitCallbackFired = .switchedToChat
        options.onSwitchToChat?(agentInitiated)
    }

    private func dismissVoiceController() {
        if let navigationController, navigationController.topViewController === self {
            if navigationController.viewControllers.count > 1 {
                navigationController.popViewController(animated: true)
            } else if navigationController.presentingViewController != nil {
                navigationController.dismiss(animated: true)
            } else {
                dismiss(animated: true)
            }
            return
        }

        if presentingViewController != nil {
            dismiss(animated: true)
        } else {
            navigationController?.dismiss(animated: true)
        }
    }

    private func markInitialGreetingReceivedIfNeeded() {
        guard !hasReceivedInitialGreeting else { return }
        hasReceivedInitialGreeting = true
        cancelInitialGreetingFallback()
        setLoadingStateVisible(false)
    }

    private func scheduleInitialGreetingFallbackIfNeeded() {
        guard !hasReceivedInitialGreeting, !hasReceivedInitialAudioMessage, initialGreetingFallbackWorkItem == nil else { return }
        let workItem = DispatchWorkItem { [weak self] in
            self?.markInitialGreetingReceivedIfNeeded()
        }
        initialGreetingFallbackWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + initialGreetingFallbackDelay, execute: workItem)
    }

    private func cancelInitialGreetingFallback() {
        initialGreetingFallbackWorkItem?.cancel()
        initialGreetingFallbackWorkItem = nil
    }

    /// Internal so tests can start the hold without connecting a voice session.
    func beginFirstMessageHoldIfNeeded() {
        guard options.holdLoadingUntilFirstMessageRenders else { return }
        // The cover must be opaque to hide the renderer drawing underneath it.
        let background = options.voiceStyle.backgroundColor
        placeholderContainer.backgroundColor =
            background.resolvedColor(with: traitCollection).cgColor.alpha >= 1 ? background : .systemBackground
        armFirstMessageHoldTimeout(until: ProcessInfo.processInfo.systemUptime + Self.firstMessageHoldTimeout)
        updateTextComposerForFirstMessageHold()
        ensureVoiceRendererLoaded()
    }

    /// Keeps the composer out of the loading screen. Transparent rather than hidden so the stack
    /// view keeps the end-call control beside it in place and usable.
    private func updateTextComposerForFirstMessageHold() {
        guard let composer = textComposerView else { return }
        let held = isHoldingLoadingForFirstMessage
        if held {
            composer.endEditing(true)
            composer.alpha = 0
        } else {
            composer.setEnabled(controlState.sessionEnabled && options.enableTextInput)
        }
        composer.isUserInteractionEnabled = !held
        composer.accessibilityElementsHidden = held
    }

    private func armFirstMessageHoldTimeout(until deadline: TimeInterval) {
        firstMessageHoldDeadline = deadline
        firstMessageHoldTimeoutWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.endFirstMessageHold()
        }
        firstMessageHoldTimeoutWorkItem = workItem
        scheduleFirstMessageHoldTimeout(max(0, deadline - ProcessInfo.processInfo.systemUptime), workItem)
    }

    /// Ends the hold and shows what the screen would show without it: renderer content if an
    /// attachment arrived, otherwise the loading or waveform state the greeting flags imply.
    func endFirstMessageHold() {
        guard isHoldingLoadingForFirstMessage else { return }
        firstMessageHoldDeadline = nil
        firstMessageHoldTimeoutWorkItem?.cancel()
        firstMessageHoldTimeoutWorkItem = nil
        placeholderContainer.backgroundColor = .clear
        updateTextComposerForFirstMessageHold()
        rendererContainer?.accessibilityElementsHidden = false
        if hasAttachmentAwaitingReveal {
            revealRendererContentIfNeeded()
        } else {
            rendererContainer?.isHidden = true
        }
        setLoadingStateVisible(!hasReceivedInitialGreeting)
    }

    private func setLoadingStateVisible(_ visible: Bool) {
        let visible = visible || isHoldingLoadingForFirstMessage
        loadingContainer.isHidden = !visible
        if !visible {
            updateWaveformCompositingBackdrop()
        }
        placeholderCenterVisual.view.isHidden = visible
        placeholderLabel.isHidden = visible
        if visible {
            placeholderWaveform?.resetLevels()
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }
    }

    @objc private func muteTapped() {
        isMuted.toggle()
        debugLog("AgentVoiceController: mute toggled -> \(isMuted ? "muted" : "unmuted")")
        if isMuted {
            voiceSession?.pauseListening()
            latestInputAudioLevel = 0
            muteLevelDisplay?.setInputLevel(0)
            compactMuteLevelDisplay?.setInputLevel(0)
            setWaveformUserLevels(AudioSpectrumAnalyser.restingLevels())
        } else {
            voiceSession?.resumeListening()
        }
        updateMuteControl(isMuted: isMuted)
    }

    @objc private func endTapped() {
        if options.autoShowChatOnEnd {
            switchToChatTapped()
            return
        }
        endConversation()
    }

    @objc private func switchToChatTapped() {
        shutdownVoiceSessionIfNeeded(closeReason: .continueInChat)
        fireSwitchedToChatIfNeeded(agentInitiated: false)
    }

    private func sendComposerText() {
        guard options.enableTextInput else { return }
        let text = (textComposerView?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        guard voiceSession?.sendTextClient(text) == true else {
            debugLog("AgentVoiceController: text_client send skipped; voice session is not connected")
            return
        }
        textComposerView?.text = ""
    }
}

/// Callbacks for voice session lifecycle events.
///
/// Inherits from `AgentEventListener` so that events emitted by the agent
/// runtime (e.g. `onSecretExpiry`, `onLinkClick`) can be implemented once and
/// satisfy both voice and chat surfaces.
public protocol VoiceCallbacks: AgentEventListener {
    /// Called when the user explicitly ends the voice session (e.g., taps the End button).
    /// Mutually exclusive with `onVoiceDismissed()` -- only one fires per controller lifetime.
    func onVoiceEnded()

    /// Called when the voice view is dismissed without an explicit End tap,
    /// e.g. the user navigates back, the controller is deallocated, or an error
    /// state is dismissed. Mutually exclusive with `onVoiceEnded()`.
    func onVoiceDismissed()

    func onVoiceError(error: Error)
    /// Called when the agent sends attachments. With `enableTextInput` on, this includes
    /// attachments on human agent messages.
    func onAgentAttachments(attachments: [AgentAttachment])
    /// Called when the user sends attachments. Fires only when `enableTextInput` is on, because
    /// user attachments arrive on conversation events.
    func onUserAttachments(attachments: [AgentAttachment])
    func onSessionInfoReceived(conversationID: String, encryptionKey: String)
    func onResumeTokenReceived(token: String)
    /// Called once the voice session can accept `sendUserMessage` and `sendUserAttachment`.
    func onMessageSendReady()
    /// Called when the voice connection dropped and the SDK started reconnecting.
    func onVoiceReconnecting()
    /// Called when the SDK reconnected after `onVoiceReconnecting()`.
    func onVoiceReconnected()
}

public extension VoiceCallbacks {
    func onVoiceDismissed() {}
    func onAgentAttachments(attachments: [AgentAttachment]) {}
    func onUserAttachments(attachments: [AgentAttachment]) {}
    func onSessionInfoReceived(conversationID: String, encryptionKey: String) {}
    func onResumeTokenReceived(token: String) {}
    func onMessageSendReady() {}
    func onVoiceReconnecting() {}
    func onVoiceReconnected() {}
}

private extension UserAttachment {
    var svpPayload: [String: Any] {
        ["type": type.rawValue, "data": data]
    }
}

private extension UIColor {
    func matches(_ other: UIColor, using traitCollection: UITraitCollection) -> Bool {
        guard
            let lhs = rgbaComponents(using: traitCollection),
            let rhs = other.rgbaComponents(using: traitCollection)
        else {
            return false
        }
        let tolerance: CGFloat = 0.001
        return abs(lhs.red - rhs.red) < tolerance &&
            abs(lhs.green - rhs.green) < tolerance &&
            abs(lhs.blue - rhs.blue) < tolerance &&
            abs(lhs.alpha - rhs.alpha) < tolerance
    }
}
