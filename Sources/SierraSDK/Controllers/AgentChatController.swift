// Copyright Sierra

import UIKit
import WebKit

/// Built-in send glyph. Full-button SVG overrides take precedence.
public enum SendButtonIcon: String {
    case paperPlane
    case arrowUp
}

/// Controls whether the message label (speaker name and timestamp) is shown
/// above or below chat message bubbles.
public enum MessageLabelPlacement: String {
    /// Use the server-configured value from the Style panel.
    case `default` = ""
    /// Show the message label above chat bubbles.
    case above = "above"
    /// Show the message label below chat bubbles.
    case below = "below"
}

/// Controls which view(s) the disclosure text is displayed in.
public enum DisclosurePlacement: String {
    /// Display the disclosure above the conversation transcript.
    case conversation = "conversation"
    /// Display the disclosure below the "start new chat" button in the conversation
    /// list, and not in the conversation itself. Requires `enableConversationList`.
    case conversationList = "conversationList"
    /// Display the disclosure in both views.
    case both = "both"
}

/// Controls where the disclosure sits within the conversation view.
public enum DisclosurePosition: String {
    /// Scroll with the conversation transcript.
    case scrollingInTranscript = "scrollingInTranscript"
    /// Remain visible above the conversation transcript.
    case pinnedAboveTranscript = "pinnedAboveTranscript"
    /// Remain visible below the message composer.
    case pinnedBelowComposer = "pinnedBelowComposer"
}

/// Controls when an enabled end-conversation confirmation is shown.
public enum EndConversationConfirmationMode: String {
    /// Confirm whenever the user ends a conversation.
    case always = "always"
    /// Confirm only while waiting for or speaking with a human agent.
    case liveChat = "liveChat"
}

/// Controls how often the initial user message is sent.
public enum InitialUserMessageFrequency: String {
    /// Send the message when every new conversation starts.
    case everyConversation
    /// Send the message only for the first new conversation in this controller instance.
    case oncePerChatInstance
}

/// Controls the text direction of the chat interface.
public enum TextDirection: String {
    /// Left-to-right layout (default).
    case ltr = "ltr"
    /// Right-to-left layout, for languages like Arabic and Hebrew.
    case rtl = "rtl"
    /// Automatically configured from the conversation locale.
    case auto = "auto"
}

/// Options for adding tags to the active conversation.
public struct AddAgentTagsOptions {
    /// Add tags as developer-only tags.
    public var dev: Bool?
    /// Skip tags already present on the conversation.
    public var omitPresent: Bool?
    /// Store `name:value` tags as custom fields visible in Agent Studio.
    public var customField: Bool?

    public init(dev: Bool? = nil, omitPresent: Bool? = nil, customField: Bool? = nil) {
        self.dev = dev
        self.omitPresent = omitPresent
        self.customField = customField
    }

    package var jsonValue: [String: Bool] {
        var value: [String: Bool] = [:]
        if let dev {
            value["dev"] = dev
        }
        if let omitPresent {
            value["omitPresent"] = omitPresent
        }
        if let customField {
            value["customField"] = customField
        }
        return value
    }
}

public struct AgentChatControllerOptions {
    /// Name for this virtual agent, displayed as the navigation item title.
    public let name: String

    /// Deprecated: Agent Studio chat strings are used by default, and this option will be removed
    /// in a future release. Set chat strings in these options to override Agent Studio instead.
    /// When false, Agent Studio chat strings, including its locale and text direction settings,
    /// are not used.
    @available(*, deprecated, message: "Agent Studio chat strings are used by default, and this option will be removed in a future release. Remove this line, and set chat strings in AgentChatControllerOptions to override Agent Studio.")
    public var useConfiguredChatStrings: Bool = true

    /// Deprecated: Agent Studio styling is used by default, and this option will be removed in a
    /// future release. Set styles in these options to override Agent Studio instead. When false,
    /// Agent Studio styling (colors, typography, logo, etc.) is not used, and the chat uses only
    /// chatStyle and the other style options.
    @available(*, deprecated, message: "Agent Studio styling is used by default, and this option will be removed in a future release. Remove this line, and set chatStyle and the other style options to override Agent Studio.")
    public var useConfiguredStyle: Bool = true

    /// Message shown from the agent when starting the conversation. When left at its default, the
    /// Agent Studio value or a translated default is used.
    public var greetingMessage: String = "How can I help you today?"

    /// Secondary text to display above the agent message at the start of a conversation. When not
    /// set, the Agent Studio disclosure is used.
    public var disclosure: String?

    /// Message shown when an error is encountered during the conversation unless the server
    /// provided an alternate message to display. When left at its default, the Agent Studio value
    /// or a translated default is used.
    public var errorMessage: String = "Oops, an error was encountered! Please try again."

    // Message shown when a conversation was ended due to inactivity. When left at its default, the
    // Agent Studio value or a translated default is used.
    public var inactivityMessage: String?

    /// Message shown when waiting for a human agent to join the conversation. When left at its
    /// default, the Agent Studio value or a translated default is used.
    public var humanAgentTransferWaitingMessage: String = "Waiting for agent…"

    /// Message shown when waiting for a human agent to join the conversation, and the queue size is
    /// known. "{QUEUE_SIZE}" will be replaced with the size of the queue. When left at its default,
    /// the Agent Studio value or a translated default is used.
    public var humanAgentTransferQueueSizeMessage: String = "Queue Size: {QUEUE_SIZE}"

    /// Message shown when waiting for a human agent to join the conversation, and the user is next
    /// in line. When left at its default, the Agent Studio value or a translated default is used.
    public var humanAgentTransferQueueNextMessage: String = "You are next in line"

    /// Message shown when a human agent has joined the conversation. When left at its default, the
    /// Agent Studio value or a translated default is used.
    public var humanAgentTransferJoinedMessage: String = "Agent connected"

    /// Message shown when a human agent has left the conversation. When left at its default, the
    /// Agent Studio value or a translated default is used.
    public var humanAgentTransferLeftMessage: String = "Agent disconnected"

    /// Placeholder value displayed in the chat input when it is empty. When left at its default,
    /// the Agent Studio value or a translated default is used. Defaults to "Message…" when this
    /// value is empty.
    public var inputPlaceholder: String = ""

    /// Shown in place of the chat input when the conversation has ended. When left at its default,
    /// the Agent Studio value or a translated default is used. Defaults to "Chat ended" when this
    /// value is empty.
    public var conversationEndedMessage: String = ""

    /// Message shown when there is no internet connection.
    public var noInternetConnectionErrorMessage: String = "No internet connection. Please check your connection and try again."

    /// Message shown when the chat cannot be loaded.
    public var chatLoadErrorMessage: String = "Could not load the chat"

    /// Customize the look and feel of the chat.
    ///
    /// Colors and typography set here take precedence over Agent Studio, which provides the rest.
    /// This property is also used for native iOS UI elements:
    /// - colors.titleBar: Navigation bar background color
    /// - colors.titleBarText: Navigation bar text color
    /// - colors.text: Loading spinner color, when it contrasts with colors.backgroundColor;
    ///   otherwise the spinner falls back to black or white against that background
    /// - typography.customFonts: Custom fonts to load for the web content
    public var chatStyle: ChatStyle = DEFAULT_CHAT_STYLE

    /// Built-in send glyph. Omit to retain the paper plane. Full-button SVGs take precedence.
    public var sendButtonIcon: SendButtonIcon?

    /// Inline SVG markup for the chat send button. Replaces the default send arrow (including its
    /// background) when provided. When set, this value takes precedence over Agent Studio.
    public var sendButtonSVG: String?

    /// Inline SVG markup for the send button when it is disabled (e.g. the input is empty). Falls
    /// back to sendButtonSVG when not provided. When set, this value takes precedence over Agent
    /// Studio.
    public var sendButtonDisabledSVG: String?

    /// Inline SVG markup for the file upload button icon. Replaces only the default photo/paperclip
    /// glyph; the button keeps its behavior and accessible label. Paths that use `currentColor` (or
    /// omit a fill) take chatStyle.colors.uploadButtonIcon; explicit SVG colors win. When set, this
    /// value takes precedence over Agent Studio.
    public var uploadButtonIconSVG: String?

    /// Inline SVG markup for the icon shown next to live agent display names. Replaces the default
    /// headset icon when provided. When set, this value takes precedence over Agent Studio.
    public var liveAgentIconSVG: String?

    /// If set to true user will be able to save a conversation transcript via a menu item.
    public var canSaveTranscript: Bool = false;

    /// If set to true user will be able to end a conversation via a menu item.
    public var canEndConversation: Bool = false;

    /// If set to true, the user is asked to confirm before the conversation ends. The
    /// confirmation is shown inline within the chat (covering the transcript and input). Only
    /// effective when `canEndConversation` is true.
    public var confirmEndConversation: Bool = false;

    /// Label for the confirm button when ending a conversation. Nil or empty keeps the existing
    /// label. Does not change the action that opens the confirmation.
    public var confirmEndConversationDialogConfirmButtonLabel: String? = nil

    /// Controls when confirmation is shown when `confirmEndConversation` is true.
    public var confirmEndConversationMode: EndConversationConfirmationMode = .always

    /// If set to true, an end conversation button is shown in the input area, below the transcript
    /// divider, while the user is waiting for or speaking with a live agent. While waiting, the
    /// agent's transfer waiting message takes precedence when the agent has it enabled. Only
    /// effective when `canEndConversation` is true.
    public var footerEndConversationButton: Bool = false;
    /// Optional style for the input-area end conversation button.
    public var footerEndConversationButtonStyle: ChatButtonStyle? = nil
    /// Optional text-message action above the composer.
    public var messageInputPresetAction: MessageInputPresetAction? = nil

    /// If set to true, indicates the app uses a custom action bar and the SDK should not show
    /// its native end conversation button, even when canEndConversation is true. The end
    /// conversation functionality remains available via the endConversation() method.
    public var useCustomActionBar: Bool = false;

    /// If set to true, a "new chat" button is shown on the conversation view after the
    /// conversation has ended. Only effective when `canEndConversation` is true. When the
    /// conversation list is enabled, the list view always includes its own button to start
    /// a new chat regardless of this setting.
    public var canStartNewChat: Bool = false;

    /// Start the chat with messages at the top of the chat frame, allowing the conversation to
    /// expand downward until the frame height has been reached, at which point older messages
    /// scroll out of view.
    public var startAtTop: Bool = false;

    /// Dismiss the on-screen keyboard after submitting a message. Tap the input to type again.
    /// Defaults to false, keeping the input focused after sending.
    public var dismissKeyboardOnSend: Bool = false

    /// When true, removes the divider (top border) drawn between the chat transcript and the
    /// message input area. Defaults to false.
    public var removeInputDivider: Bool = false;

    /// Draw a 1pt title-bar divider using chatStyle.colors.border. Defaults to false.
    /// Applies to the native navigation bar; hiding that bar also hides the divider.
    public var showTitleBarDivider: Bool = false

    /// Prevent the message input from automatically receiving focus when chat loads.
    /// Defaults to false. Users can still tap the input to focus it and type.
    public var disableAutoFocus: Bool = false;

    /// Experimental: this API may change in future releases. Hide the chat's text input and its
    /// upload controls so the app can show its own composer
    /// below the chat. The ended-conversation message and the new-chat button stay. Send messages
    /// with `AgentChatController.sendUserMessage(_:attachments:images:)` and drive the composer
    /// from `NativeComposerCallbacks`. Defaults to false.
    @_spi(ExperimentalNativeComposer) public var hideComposer: Bool = false

    /// Optional layout overrides for the message composer (insets, height, corner radius,
    /// border, and action button size). When nil, the composer keeps its default layout.
    public var composerStyle: ChatComposerStyle? = nil;
    /// Layout of the ended message and its optional new-conversation action.
    public var conversationEndedStyle: ChatConversationEndedStyle? = nil;

    /// Style overrides for inline end-conversation confirmation. Nil keeps the default style.
    public var endConversationConfirmationStyle: EndConversationConfirmationStyle? = nil;

    /// Whether to show a scroll-to-bottom indicator when the user scrolls up in the chat.
    public var showScrollToBottom: Bool = false;

    /// Retained for backward compatibility. When `disclosurePosition` is `nil`,
    /// `true` is equivalent to `disclosurePosition = .pinnedAboveTranscript`.
    /// Has no effect when `disclosurePlacement` is `.conversationList`.
    public var pinDisclosure: Bool = false;

    /// Where the disclosure sits within the conversation view. Defaults to
    /// `.scrollingInTranscript` unless `pinDisclosure` is `true`.
    /// This takes precedence over `pinDisclosure`.
    public var disclosurePosition: DisclosurePosition?

    /// Hide the conversation disclosure while waiting for or speaking with a live agent.
    public var hideDisclosureDuringLiveChat: Bool = false

    /// Which view(s) the disclosure text is displayed in. Defaults to `.conversation`.
    public var disclosurePlacement: DisclosurePlacement = .conversation

    /// Whether to show timestamps on chat messages. When set, this value takes precedence over
    /// Agent Studio.
    public var showTimestamps: Bool?

    /// Whether to show speaker labels (e.g. the agent name) on chat messages. When set, this value
    /// takes precedence over Agent Studio.
    public var showSpeakerLabels: Bool?

    /// Whether to show per-message avatars for agents. When enabled, the chat shows avatars next to
    /// live agent messages using image URLs provided by the contact center. If agentAvatarURL is
    /// also set, that image is shown next to virtual agent messages. When set, this value takes
    /// precedence over Agent Studio.
    public var showAvatars: Bool?

    /// Whether to hide all chat bubble tails. When set, this value takes precedence over Agent
    /// Studio.
    public var hideBubbleTails: Bool?

    /// Bubble geometry overrides. Omitted fields preserve existing appearance. Ignored with hosted chat CSS.
    public var bubbleStyle: ChatBubbleStyle? = nil

    /// Padding on all four sides of the message list in pixels. Must be finite and nonnegative.
    /// Zero removes that padding; omission preserves existing padding.
    /// Ignored with hosted chat CSS.
    public var transcriptInset: Double? = nil

    /// HTTPS URL of an image to show next to virtual agent messages when showAvatars is enabled.
    /// Values are trimmed and must be 2048 characters or fewer. When set, this value takes
    /// precedence over Agent Studio.
    public var agentAvatarURL: String?

    /// Controls whether the message label (speaker name and timestamp) is shown above or below chat
    /// message bubbles. When set, this value takes precedence over Agent Studio.
    public var messageLabelPlacement: MessageLabelPlacement = .default

    /// Whether chat interface strings (button labels, tooltips, etc.) and text direction are
    /// automatically localized from the conversation locale at the start of the conversation. When
    /// nil, the Agent Studio setting is used.
    public var autoDetectChatStrings: Bool?

    /// Whether chat interface strings (button labels, tooltips, etc.) and text direction are
    /// automatically updated when the agent changes the conversation locale mid-conversation. When
    /// nil, the Agent Studio setting is used.
    public var autoUpdateChatStrings: Bool?

    /// Explicitly set the text direction of the chat window, taking precedence over
    /// autoDetectChatStrings and autoUpdateChatStrings:
    /// - `.ltr`: Forces the chat window to use a left-to-right language layout.
    /// - `.rtl`: Forces the chat window to use a right-to-left language layout.
    /// - `.auto`: Text direction automatically follows the conversation locale.
    /// When nil, text direction follows the conversation locale if autoDetectChatStrings is
    /// active or once autoUpdateChatStrings applies a mid-conversation locale change.
    /// Otherwise, follows the Agent Studio "Text direction" setting, or defaults to left-to-right.
    public var textDirection: TextDirection?

    /// Menu label for the conversation transcript saving item. When left at its default and
    /// useConfiguredChatStrings is true, the Agent Studio value is used if one is set.
    public var saveTranscriptLabel: String = "Save Transcript"

    /// Menu label for the conversation ending item. When left at its default and
    /// useConfiguredChatStrings is true, the Agent Studio value is used if one is set.
    public var endConversationLabel: String = "End Conversation"

    /// Label for the new chat button.
    public var newChatButtonLabel: String = "Start new chat"

    /// File name for the generated transcript file.
    public var transcriptFileName: String = "Transcript"

    /// Message sent from the customer when a conversation starts. This property has no effect when
    /// the agent enables the `start` client event, which runs for every new conversation.
    public var initialUserMessage: String?

    /// Controls how often `initialUserMessage` is sent. Defaults to every new conversation.
    /// `oncePerChatInstance` resets when the controller is recreated.
    public var initialUserMessageFrequency: InitialUserMessageFrequency = .everyConversation

    /// A signed JWT that identifies the end user for this session. When set, the token is
    /// forwarded to the server on every chat request for identity resolution. The server
    /// extracts the `sub` claim and resolves a persistent EndUser, enabling cross-session
    /// memory and conversation history. Must be an RS256-signed JWT with `aud: "sierra.ai"`.
    public var userIdentityToken: String?

    /// Whether to show the conversation list UI. Requires userIdentityToken.
    public var enableConversationList: Bool = false

    /// Whether to show the conversation list by default when the chat opens.
    /// Only takes effect when enableConversationList is true.
    public var showConversationListByDefault: Bool = false

    /// When true, the variables and secrets supplied via `conversationOptions` are re-sent when an
    /// existing conversation is resumed (e.g. when the controller is recreated with new values), so
    /// the resumed conversation picks them up. Values are merged per key (later values win); keys
    /// not supplied are left unchanged. When false (the default), variables and secrets are only
    /// applied when the conversation is first created.
    public var updateVariablesAndSecretsOnSessionResume: Bool = false

    /// Customization of the Conversation that the controller will create.
    public var conversationOptions: ConversationOptions?

    /// Optional callbacks that will be invoked at various points in the conversation lifecycle.
    public weak var conversationCallbacks: ConversationCallbacks?

    @available(*, deprecated, message: "Use conversationCallbacks instead.")
    public weak var conversationDelegate: ConversationDelegate?

    public init(name: String) {
        self.name = name
    }

    // MARK: - SDK-internal options
    //
    // These options are configured by `AgentVoiceChatCoordinator` and are not part of the
    // public SDK surface. To opt into unified voice/chat flows, use the coordinator rather
    // than setting these directly.

    /// When set, shows a native navigation-bar button in the chat title bar that lets the user
    /// reconnect to voice, but only while this chat conversation is open. The coordinator sets
    /// it only when the conversation started in voice and can be resumed there.
    package var reconnectVoiceConversationID: String?

    /// Label used for the reconnect-voice button.
    package var reconnectVoiceLabel: String = "Reconnect voice"

    /// Callback invoked when the reconnect-voice button is tapped.
    package var onReconnectVoice: (() -> Void)?

    /// Invoked when the conversation ends, separate from the host's
    /// `conversationCallbacks.onConversationEnded` so the coordinator can clear its own
    /// state without interposing on the host's callbacks.
    package var onConversationEnded: (() -> Void)?
}

private extension AgentChatControllerOptions {
    // A baseline instance with the hardcoded English defaults, used to detect which fields the
    // caller has actually customized. Any field still equal to its default is omitted so Agent
    // Studio values or locale defaults can take effect.
    static let defaults = AgentChatControllerOptions(name: "")

    // The page applies Agent Studio's localization settings when either useConfigured option is on,
    // so English defaults are sent only when both are off and nothing else localizes.
    var shouldOmitDefaultChatStrings: Bool {
        autoDetectChatStrings == true || autoUpdateChatStrings == true || useConfiguredChatStrings
            || useConfiguredStyle
    }

    var hasCustomGreetingMessage: Bool {
        greetingMessage != Self.defaults.greetingMessage
    }

    var shouldUseGreetingMessageAsCustomGreeting: Bool {
        !greetingMessage.isEmpty && (hasCustomGreetingMessage || !shouldOmitDefaultChatStrings)
    }
}

extension AgentChatControllerOptions {
    func initialConversation(conversationState: String?, conversationID: String?) -> [String: Any] {
        var target: [String: String] = ["kind": "none"]
        if let conversationState, !conversationState.isEmpty {
            target = ["kind": "state", "state": conversationState]
        } else if let conversationID, !conversationID.isEmpty, userIdentityToken?.isEmpty == false {
            target = ["kind": "conversationID", "conversationID": conversationID]
        }
        var payload: [String: Any] = ["target": target]
        if let userIdentityToken, !userIdentityToken.isEmpty {
            payload["userIdentityToken"] = userIdentityToken
        }
        return payload
    }

    func toQueryItems() -> [URLQueryItem] {
        var queryItems = [URLQueryItem]()

        // Should match the web embed's Brand shape. With explicitBrand=true, the web embed treats
        // every value here as set by the app, so it beats Agent Studio. Send only values the app
        // changed from their defaults.
        var brand: [String: Any] = [
            "greetingMessage": greetingMessage,
            "errorMessage": errorMessage,
            "agentTransferWaitingMessage": humanAgentTransferWaitingMessage,
            "agentTransferQueueSizeMessage": humanAgentTransferQueueSizeMessage,
            "agentTransferQueueNextMessage": humanAgentTransferQueueNextMessage,
            "agentJoinedMessage": humanAgentTransferJoinedMessage,
            "agentLeftMessage": humanAgentTransferLeftMessage,
        ]
        if !name.isEmpty { brand["botName"] = name }
        if let inactivityMessage { brand["inactivityMessage"] = inactivityMessage }
        if messageLabelPlacement != .default { brand["messageLabelPlacement"] = messageLabelPlacement.rawValue }
        // Agent Studio has only a light palette, so in dark mode send every system color, and the
        // page uses these colors instead of Agent Studio's, as before Agent Studio styling. Without
        // Agent Studio styling, also send every color so the page keeps the SDK's palette.
        let isDarkMode = UITraitCollection.current.userInterfaceStyle == .dark
        let omittingDefaultColors = useConfiguredStyle && !isDarkMode
        let appStyle = chatStyle.toJSON(omittingDefaultColors: omittingDefaultColors)
        if appStyle["type"] != nil || (appStyle["colors"] as? [String: Any])?.isEmpty == false {
            brand["chatStyle"] = chatStyle.toJSONString(omittingDefaultColors: omittingDefaultColors)
        }
        if let showTimestamps { brand["showTimestamps"] = showTimestamps }
        if let showSpeakerLabels { brand["showBotName"] = showSpeakerLabels }
        if let showAvatars { brand["showAvatars"] = showAvatars }
        if let hideBubbleTails { brand["hideBubbleTails"] = hideBubbleTails }
        if let transcriptInset, transcriptInset.isFinite, transcriptInset >= 0 {
            brand["transcriptInset"] = transcriptInset
        }
        if let bubbleStyleJSON = bubbleStyle?.toJSON() { brand["bubbleStyle"] = bubbleStyleJSON }
        if let agentAvatarURL { brand["agentAvatarURL"] = agentAvatarURL }
        if let sendButtonSVG { brand["sendButtonSVG"] = sendButtonSVG }
        if let sendButtonDisabledSVG { brand["sendButtonDisabledSVG"] = sendButtonDisabledSVG }
        if let uploadButtonIconSVG { brand["uploadButtonIconSVG"] = uploadButtonIconSVG }
        if let liveAgentIconSVG { brand["liveAgentIconSVG"] = liveAgentIconSVG }
        // Remove messages set to their default value so Agent Studio values or locale defaults can win.
        if shouldOmitDefaultChatStrings {
            if !hasCustomGreetingMessage {
                brand.removeValue(forKey: "greetingMessage")
            }
            if errorMessage == Self.defaults.errorMessage {
                brand.removeValue(forKey: "errorMessage")
            }
            if humanAgentTransferWaitingMessage == Self.defaults.humanAgentTransferWaitingMessage {
                brand.removeValue(forKey: "agentTransferWaitingMessage")
            }
            if humanAgentTransferQueueSizeMessage == Self.defaults.humanAgentTransferQueueSizeMessage {
                brand.removeValue(forKey: "agentTransferQueueSizeMessage")
            }
            if humanAgentTransferQueueNextMessage == Self.defaults.humanAgentTransferQueueNextMessage {
                brand.removeValue(forKey: "agentTransferQueueNextMessage")
            }
            if humanAgentTransferJoinedMessage == Self.defaults.humanAgentTransferJoinedMessage {
                brand.removeValue(forKey: "agentJoinedMessage")
            }
            if humanAgentTransferLeftMessage == Self.defaults.humanAgentTransferLeftMessage {
                brand.removeValue(forKey: "agentLeftMessage")
            }
        }
        do {
            let brandData = try JSONSerialization.data(withJSONObject: brand, options: [])
            if let brandJSON = String(data: brandData, encoding: .utf8) {
                queryItems.append(URLQueryItem(name: "brand", value: brandJSON))
            } else {
                debugLog("Error: Unable to encode brand data as a string")
            }
        } catch {
            debugLog ("Error serializing brand object: \(error)")
        }

        // Subset of the ChatUiStrings type from chat/ui-strings.ts
        var chatInterfaceStrings: [String: Any] = [
            "newChatButtonLabel": newChatButtonLabel,
        ]
        if !inputPlaceholder.isEmpty { chatInterfaceStrings["inputPlaceholder"] = inputPlaceholder }
        if let disclosure { chatInterfaceStrings["disclosure"] = disclosure }
        if !conversationEndedMessage.isEmpty { chatInterfaceStrings["conversationEndedMessage"] = conversationEndedMessage }
        if let label = confirmEndConversationDialogConfirmButtonLabel, !label.isEmpty {
            chatInterfaceStrings["confirmEndConversationDialogConfirmButtonLabel"] = label
        }
        if shouldOmitDefaultChatStrings, newChatButtonLabel == Self.defaults.newChatButtonLabel {
            chatInterfaceStrings.removeValue(forKey: "newChatButtonLabel")
        }
        do {
            let chatInterfaceStringsData = try JSONSerialization.data(withJSONObject: chatInterfaceStrings, options: [])
            if let chatInterfaceStringsJSON = String(data: chatInterfaceStringsData, encoding: .utf8) {
                queryItems.append(URLQueryItem(name: "chatInterfaceStrings", value: chatInterfaceStringsJSON))
            } else {
                debugLog("Error: Unable to encode chatInterfaceStrings data as a string")
            }
        } catch {
            debugLog("Error serializing chatInterfaceStrings object: \(error)")
        }

        if let co = conversationOptions {
            let locale = co.locale ?? Locale.current
            queryItems.append(URLQueryItem(name: "locale", value: locale.identifier))
            // Variables and secrets are intentionally not added to the URL. They are delivered to
            // the web embed via the window.__sierraInitialMemory bridge global (see
            // addInitialMemoryUserScript) so they cannot leak into device, proxy, or analytics logs.
            if let enableContactCenter = co.enableContactCenter {
                queryItems.append(URLQueryItem(name: "enableContactCenter", value: "\(enableContactCenter)"))
            }
            if let customGreeting = co.customGreeting, !customGreeting.isEmpty {
                queryItems.append(URLQueryItem(name: "greeting", value: customGreeting))
            }
        }

        if canEndConversation {
            queryItems.append(URLQueryItem(name: "canEndConversation", value: "true"))
        }

        if confirmEndConversation {
            queryItems.append(URLQueryItem(name: "confirmEndConversation", value: "true"))
        }

        if confirmEndConversationMode == .liveChat {
            queryItems.append(
                URLQueryItem(
                    name: "confirmEndConversationMode",
                    value: confirmEndConversationMode.rawValue
                )
            )
        }

        if footerEndConversationButton {
            queryItems.append(URLQueryItem(name: "footerEndConversationButton", value: "true"))
        }
        if let value = footerEndConversationButtonStyle?.toJSONString() {
            queryItems.append(URLQueryItem(name: "footerEndConversationButtonStyle", value: value))
        }
        if let value = messageInputPresetAction?.toJSONString() {
            queryItems.append(URLQueryItem(name: "messageInputPresetAction", value: value))
        }

        if canStartNewChat {
            queryItems.append(URLQueryItem(name: "canStartNewChat", value: "true"))
        }

        if dismissKeyboardOnSend {
            queryItems.append(URLQueryItem(name: "dismissKeyboardOnSend", value: "true"))
        }
        if startAtTop {
            queryItems.append(URLQueryItem(name: "startAtTop", value: "true"))
        }

        if disableAutoFocus {
            queryItems.append(URLQueryItem(name: "disableAutoFocus", value: "true"))
        }

        if removeInputDivider {
            queryItems.append(URLQueryItem(name: "removeInputDivider", value: "true"))
        }

        if let sendButtonIcon {
            queryItems.append(URLQueryItem(name: "sendButtonIcon", value: sendButtonIcon.rawValue))
        }
        if hideComposer {
            queryItems.append(URLQueryItem(name: "hideComposer", value: "true"))
        }

        if let composerStyleJSON = composerStyle?.toJSONString() {
            queryItems.append(URLQueryItem(name: "composerStyle", value: composerStyleJSON))
        }
        if let styleJSON = endConversationConfirmationStyle?.toJSONString() {
            queryItems.append(URLQueryItem(name: "endConversationConfirmationStyle", value: styleJSON))
        }
        if let styleJSON = conversationEndedStyle?.toJSONString() {
            queryItems.append(URLQueryItem(name: "conversationEndedStyle", value: styleJSON))
        }

        if showScrollToBottom {
            queryItems.append(URLQueryItem(name: "showScrollToBottom", value: "true"))
        }

        if pinDisclosure {
            queryItems.append(URLQueryItem(name: "pinDisclosure", value: "true"))
        }

        if let disclosurePosition {
            queryItems.append(URLQueryItem(name: "disclosurePosition", value: disclosurePosition.rawValue))
        }

        if hideDisclosureDuringLiveChat {
            queryItems.append(URLQueryItem(name: "hideDisclosureDuringLiveChat", value: "true"))
        }

        if disclosurePlacement != .conversation {
            queryItems.append(URLQueryItem(name: "disclosurePlacement", value: disclosurePlacement.rawValue))
        }

        if canSaveTranscript {
            queryItems.append(URLQueryItem(name: "canPrintTranscript", value: "true"))
        }

        if let initialUserMessage = initialUserMessage, !initialUserMessage.isEmpty {
            queryItems.append(URLQueryItem(name: "initialUserMessage", value: initialUserMessage))
        }

        if initialUserMessageFrequency == .oncePerChatInstance {
            queryItems.append(
                URLQueryItem(
                    name: "initialUserMessageFrequency",
                    value: initialUserMessageFrequency.rawValue
                )
            )
        }

        // Embed pages treat a missing param as off, which older SDKs rely on.
        if useConfiguredChatStrings {
            queryItems.append(URLQueryItem(name: "useConfiguredChatStrings", value: "true"))
        }
        if useConfiguredStyle {
            queryItems.append(URLQueryItem(name: "useConfiguredStyle", value: "true"))
        }
        // brand and chatInterfaceStrings hold only values the app set (see their construction).
        queryItems.append(URLQueryItem(name: "explicitBrand", value: "true"))
        queryItems.append(URLQueryItem(name: "colorScheme", value: isDarkMode ? "dark" : "light"))

        if let autoDetectChatStrings {
            queryItems.append(
                URLQueryItem(
                    name: "autoDetectChatStrings",
                    value: autoDetectChatStrings ? "true" : "false"
                )
            )
        }

        if let autoUpdateChatStrings {
            queryItems.append(
                URLQueryItem(
                    name: "autoUpdateChatStrings",
                    value: autoUpdateChatStrings ? "true" : "false"
                )
            )
        }

        if let textDirection = textDirection {
            queryItems.append(URLQueryItem(name: "textDirection", value: textDirection.rawValue))
        }

        if enableConversationList {
            queryItems.append(URLQueryItem(name: "enableConversationList", value: "true"))
        }

        if showConversationListByDefault {
            queryItems.append(URLQueryItem(name: "showConversationListByDefault", value: "true"))
        }

        if updateVariablesAndSecretsOnSessionResume {
            queryItems.append(
                URLQueryItem(name: "updateVariablesAndSecretsOnSessionResume", value: "true")
            )
        }

        return queryItems
    }
}

/// Forwards script messages to a `weak` delegate so that `WKUserContentController` does not
/// strongly retain the message handler. Registering a `UIViewController` directly as the handler
/// creates a controller -> webView -> userContentController -> controller retain cycle that
/// prevents deallocation; this proxy breaks that cycle.
private final class WeakScriptMessageHandler: NSObject, WKScriptMessageHandler, WKScriptMessageHandlerWithReply {
    weak var delegate: (WKScriptMessageHandler & WKScriptMessageHandlerWithReply)?

    init(delegate: WKScriptMessageHandler & WKScriptMessageHandlerWithReply) {
        self.delegate = delegate
        super.init()
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        delegate?.userContentController(userContentController, didReceive: message)
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage, replyHandler: @escaping (Any?, String?) -> Void) {
        guard let delegate else {
            replyHandler(nil, nil)
            return
        }
        delegate.userContentController(userContentController, didReceive: message, replyHandler: replyHandler)
    }
}

public class AgentChatController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler, WKScriptMessageHandlerWithReply {
    private var webView: CustomWebView!
    private var scriptMessageHandler: WeakScriptMessageHandler?
    private var webViewLoaded = false
    private let agent: Agent
    internal private(set) var options: AgentChatControllerOptions
    private let conversationState: String?
    private let conversationID: String?
    private var loadingSpinner: UIActivityIndicatorView?
    private weak var optionsConversationCallbacks: ConversationCallbacks?
    private var requestEndConversationEnabled = false
    private var conversationEnded = false
    private var transferredToHumanAgent = false
    /// Agent Studio chat interface strings for the opening locale, keyed like the web embed's
    /// ChatUiStrings. The embed sends an empty map unless useConfiguredChatStrings is true.
    private var studioChatInterfaceStrings: [String: String] = [:]
    private var currentConversationID: String?
    /// The conversation the embed most recently reported through `onConversationIDAvailable`.
    /// Identified reloads resume it through the bridge, since the embed does not persist the
    /// credentials of an explicitly resumed conversation to native storage.
    private var activeConversationID: String?
    /// Set once the user leaves the conversation the controller was created to resume (the
    /// conversation list, a new chat, or the embed clearing its store), after which a reload must
    /// not replay the original `conversationState` / `conversationID`.
    private var initialConversationConsumed = false
    private var showingConversationList = false
    private var isPageVisible = false
    private var lifecycleObservers: [NSObjectProtocol] = []
    private var didRevealContent = false
    private var revealFallbackWorkItem: DispatchWorkItem?

    /// The chat's composer state from `onComposerStateChange`. Nil until the loaded chat or the new
    /// conversation reports it. Chat web content that predates `onComposerStateChange` never sets it.
    /// Main thread only.
    private var composerState: ComposerState?
    /// Set when the conversation shown ends, and cleared when a new composer state is awaited, so a
    /// waiting first send fails at once. Main thread only.
    private var composerStateConversationEnded = false
    /// Set once the loaded chat first reports `canSendMessage`, or proves to be legacy content
    /// that never reports it. `sendUserMessage` waits for the chat only until then; later sends go
    /// straight to the chat, which answers `notReady` itself.
    private var sendReadyObserved = false
    /// Sends waiting for the chat to load or become ready, in call order. Resumed, and
    /// re-checked, on every relevant bridge event or when their task is cancelled. Main thread only.
    private var sendStateWaiters: [(id: UUID, continuation: CheckedContinuation<Void, Never>)] = []
    /// Bumped on every send-state change so a waiter that was mid-await when the change arrived
    /// re-checks instead of parking. Main thread only.
    private var sendStateVersion = 0
    /// How long `sendUserMessage` waits for a loading chat before failing with `notReady`.
    private static let sendReadyTimeout: TimeInterval = 15

    /// Creates a chat controller backed by a WKWebView.
    ///
    /// - Parameters:
    ///   - agent: The Sierra agent to chat with.
    ///   - options: Long-lived configuration that is safe to reuse across presentations.
    ///   - conversationState: Optional opaque state token returned by the public Sierra API
    ///     identifying a specific conversation to resume. Supply this only on the controller
    ///     instance that should resume that conversation; do not retain it on long-lived
    ///     configuration, since reusing the same value after the user starts a new
    ///     conversation will cause that new conversation to be replaced by the original one.
    ///   - conversationID: Optional external conversation ID associated with an existing
    ///     conversation. Requires `options.userIdentityToken` for the user associated with the
    ///     conversation. Do not provide both `conversationState` and `conversationID`.
    public init(
        agent: Agent,
        options: AgentChatControllerOptions,
        conversationState: String? = nil,
        conversationID: String? = nil
    ) {
        self.agent = agent
        self.options = options
        self.conversationState = conversationState
        self.conversationID = conversationID

        // The custom greeting was initially a UI-only concept and thus specified via AgentChatControllerOptions,
        // but it now also affects the API, so it's in ConversationOptions. Read it from both places
        // so that old clients don't need to change anything.
        var conversationOptions = options.conversationOptions
        if options.shouldUseGreetingMessageAsCustomGreeting && conversationOptions?.customGreeting == nil {
            if conversationOptions == nil {
                conversationOptions = ConversationOptions()
            }
            conversationOptions?.customGreeting = options.greetingMessage
            self.options.conversationOptions = conversationOptions
        }

        optionsConversationCallbacks = options.conversationCallbacks
        // The embed does not show the list on load when it opens a given conversation.
        showingConversationList = options.enableConversationList && options.showConversationListByDefault && options.userIdentityToken != nil
            && conversationState?.isEmpty != false && conversationID?.isEmpty != false

        super.init(nibName: nil, bundle: nil)
        setupWebView()

        navigationItem.title = options.name
        updateNavigationBarAppearance()
        updateNavigationItems()
    }

    private func updateNavigationBarAppearance() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = options.chatStyle.colors.titleBar
        appearance.titleTextAttributes[.foregroundColor] = options.chatStyle.colors.titleBarText
        if options.showTitleBarDivider {
            // Match the Web border fallback when the color is omitted from the style.
            let color = (options.chatStyle.colors.border ?? UIColor(white: 221.0 / 255.0, alpha: 1))
                .withAlphaComponent(1)
            appearance.shadowColor = color
            appearance.shadowImage = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { context in
                color.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
            }
        }
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
        navigationItem.compactScrollEdgeAppearance = appearance
    }

    private func updateNavigationItems() {
        guard !options.useCustomActionBar else { return }

        if options.enableConversationList && !showingConversationList {
            if #available(iOS 16.0, *) {
                navigationItem.backAction = UIAction { [weak self] _ in
                    guard let self else { return }
                    Task { await self.showConversationList() }
                }
                navigationItem.leftBarButtonItem = nil
                navigationItem.hidesBackButton = false
            } else {
                let backAction = UIAction(title: "", image: UIImage(systemName: "chevron.backward")) { [weak self] _ in
                    guard let self else { return }
                    Task { await self.showConversationList() }
                }
                navigationItem.leftBarButtonItem = UIBarButtonItem(primaryAction: backAction)
                navigationItem.hidesBackButton = true
            }
        } else {
            if #available(iOS 16.0, *) {
                navigationItem.backAction = nil
            }
            navigationItem.leftBarButtonItem = nil
            navigationItem.hidesBackButton = false
        }

        updateActionMenu()
    }

    required public init?(coder aDecoder: NSCoder) {
        fatalError("Unreachable")
    }

    private func setupWebView() {
        let configuration = WKWebViewConfiguration()
        let contentController = configuration.userContentController

        // Add the script message handler via a weak-forwarding proxy so the content controller does
        // not strongly retain this controller (which would create a retain cycle and leak the
        // controller and its WKWebView).
        let messageHandler = WeakScriptMessageHandler(delegate: self)
        scriptMessageHandler = messageHandler
        contentController.add(messageHandler, name: "chatHandler")
        contentController.addScriptMessageHandler(messageHandler, contentWorld: .page, name: "chatReplyHandler")

        // Pre-populate storage before the web content loads. This allows the web embed to read
        // stored conversation state synchronously during init.
        addStorageUserScript(to: contentController)
        addCapabilitiesUserScript(to: contentController)
        addInitialMemoryUserScript(to: contentController)
        addInitialConversationUserScript(to: contentController)

        applyAppBoundDomainsConfig(configuration)
        webView = CustomWebView(frame: .zero, configuration: configuration)

        // Make the content invisible until fully loaded
        webView.scrollView.alpha = 0.0

        // The spinner color is resolved in startLoadingSpinner(), not here: this runs from init,
        // before the controller is in a window and its trait collection is settled.
        let loadingSpinner = UIActivityIndicatorView(style: .large)
        loadingSpinner.translatesAutoresizingMaskIntoConstraints = false
        loadingSpinner.hidesWhenStopped = true

        webView.addSubview(loadingSpinner)
        NSLayoutConstraint.activate([
            loadingSpinner.centerXAnchor.constraint(equalTo: webView.centerXAnchor),
            loadingSpinner.centerYAnchor.constraint(equalTo: webView.centerYAnchor)
        ])
        self.loadingSpinner = loadingSpinner

        webView.navigationDelegate = self
        webView.customUserAgent = getUserAgent(isWebView: true)
        applyChatBackgroundColor()
        webView.scrollView.keyboardDismissMode = .interactive

#if targetEnvironment(simulator)
        if #available(iOS 16.4, *) {
            webView.isInspectable = true
        }
#endif
    }

    /// With Agent Studio styling in light mode, the web embed paints the chat background, which can
    /// come from Agent Studio, so the native layers stay clear. Otherwise the page uses only the
    /// SDK's colors, so an opaque SDK background also paints the native layers while loading and
    /// during overscroll, as before Agent Studio styling. Re-read after an appearance change: a
    /// dynamic color can be opaque in one appearance and translucent in the other.
    private func applyChatBackgroundColor() {
        let usesSDKColors = !options.useConfiguredStyle || traitCollection.userInterfaceStyle == .dark
        let background = options.chatStyle.colors.backgroundColor
        let isOpaque = usesSDKColors && (background.rgbaComponents(using: traitCollection)?.alpha ?? 1) >= 1
        let nativeBackground = isOpaque ? background : .clear
        // When false, WebKit does not paint an opaque backdrop over the app's content.
        webView.isOpaque = isOpaque
        webView.backgroundColor = nativeBackground
        webView.scrollView.backgroundColor = nativeBackground
        webView.underPageBackgroundColor = usesSDKColors ? background : .clear
        viewIfLoaded?.backgroundColor = nativeBackground
    }

    public override func loadView() {
        // Create a container view to hold the webview with keyboard layout guide constraints
        let containerView = UIView()

        // Add webview to container
        webView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(webView)

        // Keep the keyboard guide defined if a SwiftUI container temporarily detaches its layout engine.
        let keyboardGuideFallback = containerView.keyboardLayoutGuide.topAnchor.constraint(
            equalTo: containerView.safeAreaLayoutGuide.bottomAnchor
        )
        keyboardGuideFallback.priority = .defaultLow

        // Set up constraints using keyboard layout guide
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: containerView.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: containerView.keyboardLayoutGuide.topAnchor),
            keyboardGuideFallback
        ])

        self.view = containerView
        applyChatBackgroundColor()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        // Chat does not apply the response yet, and it asks for no access token: only voice needs one,
        // and every mint counts against the server's rate limits.
        ExperienceBootstrapClient.shared.fetch(config: agent.config, userIdentityToken: options.userIdentityToken, capabilities: []) { _ in }
    }

    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Try again to load if we didn't get successfully do it the first time we were shown.
        if !webViewLoaded {
            startLoadingSpinner()
            loadChatURL()
        }
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        addLifecycleObservers()
        dispatchAppStatusChange(true)
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        dispatchAppStatusChange(false)
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        removeLifecycleObservers()
    }

    public override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)

        guard traitCollection.hasDifferentColorAppearance(comparedTo: previousTraitCollection) else { return }

        // Update native UI elements for the new appearance
        updateNavigationBarAppearance()
        applyChatBackgroundColor()

        // Reload the WebView with updated color values. This restarts the spinner, which
        // re-resolves its color for the new appearance.
        reloadWebViewForAppearanceChange()
    }

    /// Reloads the WebView with current color values after an appearance change.
    /// Conversation state, identity, and the conversation list view survive because `loadChatURL`
    /// rebuilds the bridge scripts and the URL from current state.
    private func reloadWebViewForAppearanceChange() {
        webViewLoaded = false
        isPageVisible = false
        didRevealContent = false
        revealFallbackWorkItem?.cancel()
        revealFallbackWorkItem = nil
        webView.scrollView.alpha = 0.0
        startLoadingSpinner()
        loadChatURL()
    }

    private func leaveInitialConversation() {
        activeConversationID = nil
        initialConversationConsumed = true
        updateActionMenu()
    }

    /// The storage key under which the web embed persists its conversation record.
    private var persistedConversationKey: String {
        "embed-chat-\(agent.config.token)"
    }

    private func persistedConversationHasID(_ value: String) -> Bool {
        guard let record = try? JSONSerialization.jsonObject(with: Data(value.utf8)) as? [String: Any],
              let id = record["conversationID"] as? String
        else {
            return false
        }
        return !id.isEmpty
    }

    /// Rebuilds the document-start bridge scripts from current state so every document load,
    /// including retries and reloads after a token refresh, injects the same identity that the
    /// request header carries.
    private func refreshBootstrapUserScripts() {
        let contentController = webView.configuration.userContentController
        contentController.removeAllUserScripts()
        addStorageUserScript(to: contentController)
        addCapabilitiesUserScript(to: contentController)
        addInitialMemoryUserScript(to: contentController)
        addInitialConversationUserScript(to: contentController)
    }

    /// Builds a document-start script that assigns a JSON-serializable value to a `window`
    /// global. JSON is not a strict subset of JavaScript source: U+2028 and U+2029 are legal
    /// unescaped in JSON strings but terminate a JavaScript line, so they are escaped here to keep
    /// host-supplied values such as identity tokens, stored state, and memory from breaking the
    /// script.
    private func documentStartGlobalScript(_ name: String, value: Any) -> WKUserScript? {
        guard let jsonData = try? JSONSerialization.data(withJSONObject: value) else {
            return nil
        }
        let jsonString = String(decoding: jsonData, as: UTF8.self)
            .replacingOccurrences(of: "\u{2028}", with: "\\u2028")
            .replacingOccurrences(of: "\u{2029}", with: "\\u2029")
        return WKUserScript(
            source: "window.\(name) = \(jsonString);",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
    }

    /// Adds a user script that pre-populates conversation storage for the web embed.
    private func addStorageUserScript(to contentController: WKUserContentController) {
        if let storageScript = documentStartGlobalScript("__sierraSyncStorage", value: agent.getStorage().getAll()) {
            contentController.addUserScript(storageScript)
        }
    }

    /// Advertises which optional native callbacks this SDK build supports so the web embed can
    /// avoid registering bridge functions that would no-op or hang on older hosts.
    private func addCapabilitiesUserScript(to contentController: WKUserContentController) {
        let capabilitiesScript = WKUserScript(
            source: "window.__sierraMobileCapabilities = { onUserIdentityTokenExpiry: true, composerState: true };",
            injectionTime: .atDocumentStart,
            forMainFrameOnly: true
        )
        contentController.addUserScript(capabilitiesScript)
    }

    /// Delivers the initial agent memory (variables and secrets) to the web embed via a
    /// document-start global instead of URL query parameters, so the values cannot leak into
    /// device, proxy, or analytics logs.
    private func addInitialMemoryUserScript(to contentController: WKUserContentController) {
        var memory: [String: [String: String]] = [:]
        if let variables = options.conversationOptions?.variables, !variables.isEmpty {
            memory["variables"] = variables
        }
        if let secrets = options.conversationOptions?.secrets, !secrets.isEmpty {
            memory["secrets"] = secrets
        }
        if let memoryScript = documentStartGlobalScript("__sierraInitialMemory", value: memory) {
            contentController.addUserScript(memoryScript)
        }
    }

    /// Picks what a (re)loaded document resumes. An identified controller follows the live
    /// conversation the embed last reported, so an appearance-change reload or Retry reopens what
    /// the user was looking at. Otherwise the `conversationState` / `conversationID` the controller
    /// was created with is replayed until the user leaves that conversation; for an anonymous
    /// state resume it is the only durable resume source, because the embed keeps resolved
    /// credentials in memory rather than in native storage. After the user leaves, the document
    /// bootstraps with no target and the embed follows its own persisted state; `loadChatURL`
    /// separately asks for the conversation list when that is the view the user left for.
    private func addInitialConversationUserScript(to contentController: WKUserContentController) {
        let payload: [String: Any]
        if options.userIdentityToken?.isEmpty == false, let activeConversationID {
            payload = options.initialConversation(conversationState: nil, conversationID: activeConversationID)
        } else if initialConversationConsumed {
            payload = options.initialConversation(conversationState: nil, conversationID: nil)
        } else {
            payload = options.initialConversation(conversationState: conversationState, conversationID: conversationID)
        }
        if let conversationScript = documentStartGlobalScript("__sierraInitialConversation", value: payload) {
            contentController.addUserScript(conversationScript)
        }
    }

    private func loadChatURL() {
        awaitNewComposerState()
        refreshBootstrapUserScripts()
        guard var urlComponents = URLComponents(string: self.agent.config.url) else {
            debugLog("Invalid URL: \(self.agent.config.url)")
            return
        }

        // Turn config and options into query parameters that the iOS web embed expects. The embed
        // only opens the conversation list on load when asked to by default, so a reload while the
        // user is on the list (appearance change, Retry) must request it or the new document
        // renders a new conversation instead.
        var chatOptions = self.options
        chatOptions.showConversationListByDefault = chatOptions.showConversationListByDefault || showingConversationList
        var queryItems = chatOptions.toQueryItems()
        if let target = self.agent.config.target, !target.isEmpty {
            queryItems.append(URLQueryItem(name: "target", value: target))
        }

        // Always hideTitleBar for iOS
        queryItems.append(URLQueryItem(name: "hideTitleBar", value: "true"))

        // Use custom persistence mode to enable Agent-level storage via JS bridge.
        // This allows conversation state to persist across controller recreation
        // (when the same Agent is reused) and optionally survive app restarts (DISK mode).
        queryItems.append(URLQueryItem(name: "persistenceMode", value: "custom"))

        urlComponents.queryItems = queryItems

        // Fix RFC 3986 vs WHATWG mismatch: JavaScript's URLSearchParams decodes + as space,
        // but iOS doesn't encode + by default. Force-encode + as %2B for compatibility.
        urlComponents.percentEncodedQuery = urlComponents.percentEncodedQuery?
            .replacingOccurrences(of: "+", with: "%2B")

        if let url = urlComponents.url {
            var request = URLRequest(url: url)
            if let identity = options.userIdentityToken, !identity.isEmpty {
                request.setValue(identity, forHTTPHeaderField: "X-Sierra-User-Identity-Token")
            }
            webView.load(request)
        }
    }

    private func updateActionMenu() {
        if showingConversationList {
            navigationItem.rightBarButtonItems = nil
            return
        }

        var rightItems: [UIBarButtonItem] = []
        if !conversationEnded, !transferredToHumanAgent, let reconnectVoiceButton = makeReconnectVoiceButton() {
            rightItems.append(reconnectVoiceButton)
        }

        var menuItems: [UIMenuElement] = []

        if options.canEndConversation && !options.useCustomActionBar {
            let endConversationLabel = nativeLabel(
                options.endConversationLabel,
                sdkDefault: AgentChatControllerOptions.defaults.endConversationLabel,
                studioKey: "endConversationMenuLabel"
            )
            let endConversationAction = UIAction(title: endConversationLabel, image: UIImage(systemName: "xmark.circle")) { [weak self] _ in
                Task {
                    await self?.endConversation()
                }
            }
            endConversationAction.attributes = requestEndConversationEnabled ? [] : [.disabled]
            menuItems.append(endConversationAction)
        }

        if options.canSaveTranscript && !options.useCustomActionBar {
            let saveTranscriptLabel = nativeLabel(
                options.saveTranscriptLabel,
                sdkDefault: AgentChatControllerOptions.defaults.saveTranscriptLabel,
                studioKey: "printTranscriptMenuLabel"
            )
            menuItems.append(UIAction(title: saveTranscriptLabel, image: UIImage(systemName: "square.and.arrow.down.on.square")) { [weak self] _ in
                Task {
                    await self?.saveTranscript()
                }
            })
        }
        if !menuItems.isEmpty {
            let menuButton = UIBarButtonItem(image: UIImage(systemName: "ellipsis.circle"), style: .plain, target: self, action: nil)
            menuButton.menu = UIMenu(children: menuItems)
            rightItems.append(menuButton)
        }
        navigationItem.rightBarButtonItems = rightItems.isEmpty ? nil : rightItems
    }

    /// Returns the Agent Studio value for a native label, unless the app set its own label.
    private func nativeLabel(_ label: String, sdkDefault: String, studioKey: String) -> String {
        guard label == sdkDefault, let studioLabel = studioChatInterfaceStrings[studioKey], !studioLabel.isEmpty else {
            return label
        }
        return studioLabel
    }

    private func makeReconnectVoiceButton() -> UIBarButtonItem? {
        guard isShowingReconnectVoiceConversation else { return nil }
        return UIBarButtonItem(
            primaryAction: UIAction(
                title: nativeLabel(
                    options.reconnectVoiceLabel,
                    sdkDefault: AgentChatControllerOptions.defaults.reconnectVoiceLabel,
                    studioKey: "reconnectVoiceButtonLabel"
                ),
                image: UIImage(systemName: "waveform")
            ) { [weak self] _ in
                // The user may have left the conversation since the menu was last rebuilt.
                guard let self, self.isShowingReconnectVoiceConversation else { return }
                self.options.onReconnectVoice?()
            }
        )
    }

    /// Whether the embed last reported the conversation that the reconnect-to-voice action resumes.
    /// A new chat, the conversation list, or another conversation hides the button.
    private var isShowingReconnectVoiceConversation: Bool {
        guard let reconnectVoiceConversationID = options.reconnectVoiceConversationID,
              let activeConversationID
        else {
            return false
        }
        return activeConversationID == Self.withoutTypePrefix(reconnectVoiceConversationID)
    }

    /// Matches the embed's `removeTypePrefix`, which it applies to `unprefixedConversationID`.
    private static func withoutTypePrefix(_ id: String) -> String {
        guard let separator = id.firstIndex(of: "-") else { return id }
        return String(id[id.index(after: separator)...])
    }

    /// How long to keep the spinner up for a resumed conversation while waiting for
    /// `onConversationReady`. Only reached when the embed does not send that message (e.g. an
    /// older embed build); the normal path reveals as soon as the transcript has rendered.
    private static let revealFallbackInterval: TimeInterval = 10

    /// Starts the loading spinner, resolving its color against the current appearance. The color
    /// is set here rather than once at setup time because it is derived from colors that can be
    /// dynamic, and because the controller's trait collection is not settled until it is in a
    /// window.
    private func startLoadingSpinner() {
        // Over a clear native background, the spinner sits on the host app's surface, which the SDK
        // cannot read, so use a gray that shows on both light and dark surfaces.
        loadingSpinner?.color = webView.isOpaque
            ? options.chatStyle.colors.loadingSpinnerColor(using: traitCollection)
            : .systemGray
        loadingSpinner?.startAnimating()
    }

    /// Stops the loading spinner and fades in the web content. Idempotent: the reveal animation
    /// runs only once per load. Cancels any pending fallback reveal.
    private func revealWebContent() {
        revealFallbackWorkItem?.cancel()
        revealFallbackWorkItem = nil
        guard !didRevealContent else { return }
        didRevealContent = true
        loadingSpinner?.stopAnimating()
        UIView.animate(withDuration: 0.3, animations: {
            self.webView.scrollView.alpha = 1.0
        })
    }

    /// Keeps the spinner up for a resumed conversation until `onConversationReady` arrives,
    /// scheduling a fallback reveal so the spinner is never stranded if that message never comes.
    private func scheduleRevealFallback() {
        guard !didRevealContent, revealFallbackWorkItem == nil else { return }
        let workItem = DispatchWorkItem { [weak self] in
            self?.revealWebContent()
        }
        revealFallbackWorkItem = workItem
        DispatchQueue.main.asyncAfter(
            deadline: .now() + Self.revealFallbackInterval,
            execute: workItem
        )
    }

    // MARK: - WKScriptMessageHandler

    /// WebKit exposes these handlers to every frame, including the opaque-origin sandbox that runs
    /// customer MCP UI templates, so only the embed's main frame may use the bridge.
    private func isTrustedBridgeMessage(_ message: WKScriptMessage) -> Bool {
        guard message.frameInfo.isMainFrame, let trustedURL = URL(string: agent.config.url) else {
            return false
        }
        return isTrustedEmbedOrigin(
            scheme: message.frameInfo.securityOrigin.protocol,
            host: message.frameInfo.securityOrigin.host,
            port: message.frameInfo.securityOrigin.port,
            trustedURL: trustedURL
        )
    }

    private func isTrustedEmbedOrigin(scheme: String?, host: String?, port: Int, trustedURL: URL) -> Bool {
        // WKSecurityOrigin reports 0 for a scheme's default port, as does a URL without one.
        return scheme?.lowercased() == trustedURL.scheme?.lowercased()
            && host?.lowercased() == trustedURL.host?.lowercased()
            && port == (trustedURL.port ?? 0)
    }

    public func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard isTrustedBridgeMessage(message) else {
            debugLog("Rejected bridge message from untrusted frame")
            return
        }
        guard let body = message.body as? [String: Any] else { return }

        if message.name == "chatHandler" {
            if let type = body["type"] as? String {
                switch type {
                case "onOpen":
                    let isNewConversation = body["isNewConversation"] as? Bool ?? true
                    DispatchQueue.main.async {
                        self.webViewLoaded = true
                        self.notifySendStateWaiters()
                        // If we became visible before the web content finished loading,
                        // ensure that appstatuschange is dispatched now.
                        self.dispatchAppStatusChange(true)

                        if isNewConversation {
                            // New conversation: the greeting is already rendered, so reveal now.
                            self.revealWebContent()
                        } else {
                            // Resuming an existing conversation: keep the spinner up until the
                            // transcript has rendered (onConversationReady) so we don't flash an
                            // empty greeting state. A fallback timer guards against older embeds
                            // that never send onConversationReady.
                            self.scheduleRevealFallback()
                        }
                    }
                case "onConversationReady":
                    DispatchQueue.main.async {
                        self.revealWebContent()
                    }
                case "onConversationIDAvailable":
                    if let unprefixedConversationID = body["unprefixedConversationID"] as? String {
                        activeConversationID = unprefixedConversationID
                        // A live conversation means the list is no longer the current view, even
                        // if the embed's onHideConversationList did not arrive first.
                        if showingConversationList {
                            showingConversationList = false
                            updateNavigationItems()
                        }
                        // A different conversation is now active in this controller (e.g. the user
                        // started a new chat or switched conversations). Clear per-conversation UI
                        // state so a prior transfer doesn't keep the reconnect-voice button hidden;
                        // the embed re-sends onTransfer for the new conversation if it too is
                        // transferred.
                        if unprefixedConversationID != currentConversationID {
                            currentConversationID = unprefixedConversationID
                            transferredToHumanAgent = false
                        }
                        optionsConversationCallbacks?.onConversationStart(conversationID: unprefixedConversationID)
                    }
                    updateActionMenu()
                case "onTransfer":
                    if let dataJSONStr = body["dataJSONStr"] as? String {
                        if let transfer = ConversationTransfer.fromJSON(dataJSONStr) {
                            // A synchronous transfer hands the conversation off and continues it in
                            // this chat (the user waits for / talks to a live agent); contact-center
                            // transfers always continue in chat too. In both cases reconnecting to
                            // voice would resume the now-inactive virtual agent, so hide the button.
                            if transfer.isSynchronous || transfer.isContactCenter {
                                transferredToHumanAgent = true
                                updateActionMenu()
                            }
                            optionsConversationCallbacks?.onConversationTransfer(transfer: transfer)
                        }
                    }
                case "onStudioChatInterfaceStrings":
                    if let strings = body["strings"] as? [String: String] {
                        studioChatInterfaceStrings = strings
                        updateActionMenu()
                    }
                case "onUserMessage":
                    optionsConversationCallbacks?.onUserMessage()
                case "onAgentMessageEnd":
                    optionsConversationCallbacks?.onAgentMessageEnd()
                case "onRequestEndConversationEnabledChange":
                    if let enabled = body["enabled"] as? Bool {
                        requestEndConversationEnabled = enabled
                        updateActionMenu()
                        optionsConversationCallbacks?.onRequestEndConversationEnabledChange(enabled)
                    }
                case "onExternalAgentJoin":
                    // Backstop for onTransfer (e.g. resuming into a conversation a human agent has
                    // already joined): the conversation is now text-based with the human agent.
                    transferredToHumanAgent = true
                    updateActionMenu()
                    let externalConversationID = body["externalConversationID"] as? String
                    let externalAgentID = body["externalAgentID"] as? String
                    optionsConversationCallbacks?.onExternalAgentJoin(externalConversationID: externalConversationID, externalAgentID: externalAgentID)
                case "onEndChat":
                    optionsConversationCallbacks?.onConversationEnded()
                    options.onConversationEnded?()
                    conversationEnded = true
                    composerStateConversationEnded = true
                    updateActionMenu()
                    notifySendStateWaiters()
                case "onNewConversation":
                    awaitNewComposerState()
                    optionsConversationCallbacks?.onNewConversation()
                case "onComposerStateChange":
                    if let state = ComposerState(bridgeMessageBody: body) {
                        let previous = composerState
                        composerState = state
                        if state.canSendMessage {
                            sendReadyObserved = true
                        }
                        let callbacks = optionsConversationCallbacks as? NativeComposerCallbacks
                        if previous?.canSendMessage != state.canSendMessage {
                            callbacks?.onCanSendMessageChange(state.canSendMessage)
                        }
                        if previous == nil || previous?.imageUpload != state.imageUpload {
                            callbacks?.onImageUploadChange(state.imageUpload)
                        }
                        notifySendStateWaiters()
                    } else {
                        debugLog("Ignored onComposerStateChange without a state")
                    }
                case "onShowConversationList":
                    leaveInitialConversation()
                    showingConversationList = true
                    notifySendStateWaiters()
                    updateNavigationItems()
                    optionsConversationCallbacks?.onShowConversationList()
                case "onHideConversationList":
                    // The page reports this before the chat it opens posts its composer state.
                    awaitNewComposerState()
                    showingConversationList = false
                    updateNavigationItems()
                    optionsConversationCallbacks?.onHideConversationList()
                case "onPrint":
                    if let urlString = body["url"] as? String,
                       let formData = body["formData"] as? String,
                       let url = URL(string: urlString),
                       let trustedURL = URL(string: agent.config.url),
                       url.scheme?.lowercased() == "https",
                       isTrustedEmbedOrigin(scheme: url.scheme, host: url.host, port: url.port ?? 0, trustedURL: trustedURL) {
                        handlePrint(url: url, formData: formData)
                    } else {
                        debugLog("Rejected onPrint with an invalid or off-origin URL")
                    }
                case "storeValue":
                    if let key = body["key"] as? String, let value = body["value"] as? String {
                        if key == persistedConversationKey && !persistedConversationHasID(value) {
                            // Starting a new chat resets the embed's state and persists a record
                            // without a conversation ID before the new conversation reports one.
                            leaveInitialConversation()
                        }
                        agent.getStorage().setItem(key, value)
                    }
                case "clearStorage":
                    leaveInitialConversation()
                    // The embed clears its store before it reports the list opening (which sets
                    // the flag again) and when a new chat starts from the list, before the list
                    // reports hiding. Dropping the flag here keeps a reload in that second window
                    // from reopening the list.
                    if showingConversationList {
                        showingConversationList = false
                        updateNavigationItems()
                    }
                    agent.getStorage().clear()
                default:
                    debugLog("Received unknown message type: \(type)")
                    break
                }
            }
        } else {
            debugLog("Received unknown message: \(message.name)")
        }
    }


    // MARK: - WKScriptMessageHandlerWithReply

    public func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage, replyHandler: @escaping (Any?, String?) -> Void) {
        guard isTrustedBridgeMessage(message) else {
            debugLog("Rejected bridge reply message from untrusted frame")
            replyHandler(nil, "Untrusted frame")
            return
        }
        guard let body = message.body as? [String: Any] else {
            replyHandler(nil, "Invalid message")
            return
        }

        if message.name == "chatReplyHandler" {
            if let type = body["type"] as? String {
                switch type {
                case "onSecretExpiry":
                    if let secretName = body["secretName"] as? String {
                        if let optionsConversationCallbacks {
                            optionsConversationCallbacks.onSecretExpiry(secretName: secretName) { result in
                                switch result {
                                case .success(let value): replyHandler(value, nil)
                                case .failure(let error): replyHandler(nil, error.localizedDescription)
                                }
                            }
                        } else {
                            replyHandler(nil, nil)
                        }
                    } else {
                        replyHandler(nil, "secretName is missing")
                    }
                case "onUserIdentityTokenExpiry":
                    if let optionsConversationCallbacks {
                        optionsConversationCallbacks.onUserIdentityTokenExpiry { [weak self] result in
                            DispatchQueue.main.async {
                                switch result {
                                case .success(let value):
                                    self?.options.userIdentityToken = value?.isEmpty == false ? value : nil
                                    replyHandler(value, nil)
                                case .failure(let error):
                                    replyHandler(nil, error.localizedDescription)
                                }
                            }
                        }
                    } else {
                        options.userIdentityToken = nil
                        replyHandler(nil, nil)
                    }
                case "getCustomFonts":
                    guard let customFonts = options.chatStyle.typography?.customFonts else {
                        // No custom fonts configured
                        replyHandler([], nil)
                        return
                    }
                    var fontsArray: [[String: String]] = []

                    for customFont in customFonts {
                        do {
                            let fontData = try Data(contentsOf: customFont.dataURL)
                            let base64String = fontData.base64EncodedString()
                            let dataURL = "data:\(customFont.fontType.mimeType);base64,\(base64String)"

                            // Should match the web embed's custom font shape.
                            fontsArray.append([
                                "fontFamily": customFont.fontFamily,
                                "fontData": dataURL,
                                "fontWeight": customFont.fontWeight,
                                "fontStyle": customFont.fontStyle
                            ])
                        } catch {
                            debugLog("Failed to load custom font '\(customFont.fontFamily)' from URL: \(customFont.dataURL). Error: \(error)")
                        }
                    }

                    replyHandler(fontsArray, nil)
                default:
                    debugLog("Received unknown message type: \(type)")
                    replyHandler(nil, "Unknown message type: \(type)")
                    break
                }
            } else {
                replyHandler(nil, "Invalid message")
            }
        } else {
            debugLog("Received unknown reply message: \(message.name)")
            replyHandler(nil, "Invalid message")
        }
    }

    deinit {
        removeLifecycleObservers()
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "chatHandler")
        webView.configuration.userContentController.removeScriptMessageHandler(forName: "chatReplyHandler", contentWorld: .page)
    }

    private func openExternalURL(_ url: URL) {
        if optionsConversationCallbacks?.onLinkClick(url: url) == true {
            return
        }

        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    // MARK: - WKNavigationDelegate Methods

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        loadingSpinner?.stopAnimating()
        handleNavigationError(error)
    }

    public func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        loadingSpinner?.stopAnimating()
        handleNavigationError(error)
    }

    public func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        // Allow navigation within the app
        if navigationAction.navigationType == .linkActivated,
           let url = navigationAction.request.url,
           !url.absoluteString.hasPrefix(self.agent.config.url) {
            // Let the host app intercept external links before falling back to the system handler.
            openExternalURL(url)
            decisionHandler(.cancel)
            return
        }

        decisionHandler(.allow)
    }

    public func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping (WKNavigationResponsePolicy) -> Void) {
        decisionHandler(.allow)
    }

    private func handleNavigationError(_ error: Error) {
        let errorCode = (error as NSError).code

        if errorCode == NSURLErrorCancelled {
            return
        }

        if optionsConversationCallbacks?.onConversationInitializationError() == true {
            return
        }

        let errorMessage: String
        if errorCode == NSURLErrorNotConnectedToInternet {
            errorMessage = options.noInternetConnectionErrorMessage
        } else {
            errorMessage = options.chatLoadErrorMessage
        }

        let alert = UIAlertController(title: "Error", message: errorMessage, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Close", style: .destructive) { [weak self] _ in
            // If presented modally, dismiss the view controller
            if self?.presentingViewController != nil {
                self?.dismiss(animated: true)
            }
            // If pushed onto a navigation stack, pop back
            else if let navigationController = self?.navigationController {
                navigationController.popViewController(animated: true)
            }
        })
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.loadChatURL()
            self?.startLoadingSpinner()
        })
        present(alert, animated: true)
    }

    private func addLifecycleObservers() {
        guard lifecycleObservers.isEmpty else { return }
        let nc = NotificationCenter.default
        if let windowScene = view.window?.windowScene {
            let sceneWillEnterForeground = nc.addObserver(forName: UIScene.willEnterForegroundNotification, object: windowScene, queue: .main) { [weak self] _ in
                self?.dispatchAppStatusChange(true)
            }
            let sceneDidEnterBackground = nc.addObserver(forName: UIScene.didEnterBackgroundNotification, object: windowScene, queue: .main) { [weak self] _ in
                self?.dispatchAppStatusChange(false)
            }
            lifecycleObservers.append(contentsOf: [sceneWillEnterForeground, sceneDidEnterBackground])
        }
        let willResign = nc.addObserver(forName: UIApplication.willResignActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.dispatchAppStatusChange(false)
        }
        let didEnterBg = nc.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
            self?.dispatchAppStatusChange(false)
        }
        let didBecome = nc.addObserver(forName: UIApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self] _ in
            self?.dispatchAppStatusChange(true)
        }
        lifecycleObservers.append(contentsOf: [willResign, didEnterBg, didBecome])
    }

    private func removeLifecycleObservers() {
        if !lifecycleObservers.isEmpty {
            lifecycleObservers.forEach(NotificationCenter.default.removeObserver)
            lifecycleObservers.removeAll()
        }
    }

    private func dispatchAppStatusChange(_ isVisible: Bool) {
        guard view.window != nil else { return }
        guard webViewLoaded else { return }
        if isVisible {
            if isPageVisible { return }
            isPageVisible = true
        } else {
            if !isPageVisible { return }
            isPageVisible = false
        }
        let nowMs = Int(Date().timeIntervalSince1970 * 1000)
        let status = isVisible ? "FOREGROUNDED" : "BACKGROUNDED"
        let js = "window.dispatchEvent(new CustomEvent('appstatuschange', { detail: { status: '" + status + "', localTimestampMs: " + String(nowMs) + " } }))"
        webView.evaluateJavaScript(js, completionHandler: nil)
    }

    // MARK: - Printing Support

    private func handlePrint(url: URL, formData: String) {
        Task {
            do {
                let pdfData = try await generatePDFData(url: url, formData: formData)
                let pdfDataURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(self.options.transcriptFileName).pdf")
                try pdfData.write(to: pdfDataURL)
                let documentInteractionController = UIDocumentInteractionController(url: pdfDataURL)
                documentInteractionController.delegate = self
                documentInteractionController.presentPreview(animated: true)
            } catch {
                debugLog("Cannot save transcript, error: \(error)")
                let alert = UIAlertController(title: nil, message: self.options.errorMessage, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self.present(alert, animated: true)
            }
        }
    }

    func generatePDFData(url: URL, formData: String) async throws -> Data {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = formData.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        let generator = TranscriptPDFGenerator(request: request)
        let pdfData = try await generator.generate()
        return pdfData
    }
}

class CustomWebView: WKWebView {
    override var inputAccessoryView: UIView? {
        return nil
    }
}

extension AgentChatController: UIDocumentInteractionControllerDelegate {
    private func saveTranscript() async {
        let activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.color = .tintColor
        let barButton = UIBarButtonItem(customView: activityIndicator)
        let previousRightBarButtonItem = self.navigationItem.rightBarButtonItem
        self.navigationItem.rightBarButtonItem = barButton
        activityIndicator.startAnimating()
        defer {
            activityIndicator.stopAnimating()
            self.navigationItem.rightBarButtonItem = previousRightBarButtonItem
        }

        do {
            _ = try await webView.evaluateJavaScript(
                "sierraMobile.printTranscript(); true",
                in: nil,
                contentWorld: .page
            )
        } catch {
            debugLog("Cannot save transcript, error: \(error)")
        }
    }

    /// Send user attachments without text message (equivalent to web SDK's sendUserAttachment)
    /// - Parameter attachments: Array of UserAttachment objects to send
    /// - Throws: AgentChatError.invalidAttachments if attachments are invalid
    public func sendUserAttachment(_ attachments: [UserAttachment]) async throws {
        do {
            _ = try await webView.callAsyncJavaScript(
                """
                const fn = window.sierraMobile?.sendUserAttachment;
                if (typeof fn === 'function') {
                  return fn(attachments);
                }
                throw new Error('sendUserAttachment is not available');
                """,
                arguments: ["attachments": serializedAttachments(attachments)],
                in: nil,
                contentWorld: .page
            )
        } catch {
            throw AgentChatError.invalidAttachments("Failed to send attachments: \(error.localizedDescription)")
        }
    }

    /// Send a user message with optional attachments.
    /// - Parameters:
    ///   - message: Text to send on behalf of the user.
    ///   - attachments: Optional attachments to include with the message.
    /// - Throws: An error if the message or attachments cannot be sent.
    public func sendUserMessage(_ message: String, attachments: [UserAttachment] = []) async throws {
        do {
            _ = try await webView.callAsyncJavaScript(
                """
                const fn = window.sierraMobile?.sendUserMessage;
                if (typeof fn === 'function') {
                  return fn(message, attachments);
                }
                throw new Error('sendUserMessage is not available');
                """,
                arguments: [
                    "message": message,
                    "attachments": serializedAttachments(attachments)
                ],
                in: nil,
                contentWorld: .page
            )
        } catch {
            throw AgentChatError.sendUserMessageFailed("Failed to send user message: \(error.localizedDescription)")
        }
    }

    /// Experimental: this API may change in future releases. Send a user message with optional
    /// attachments and images, and report why the chat did not accept it.
    ///
    /// The first send after the chat loads or a new conversation starts waits until the chat
    /// reports that it can accept a message, for at most 15 seconds, so the app can send as soon
    /// as it shows the chat. Later sends go to the chat at once. A send during an agent turn waits
    /// and returns when the message is sent after the turn. Only one send can wait: another send
    /// during the same turn fails with `busy`. A send after the conversation ends fails with
    /// `notReady`. Returns when the chat sends the message, not when the agent replies. Cancelling
    /// the calling task before the message reaches the chat throws `CancellationError` and sends
    /// nothing.
    ///
    /// Images are downscaled and encoded off the main thread (see `UserImage`), then the chat
    /// checks them against the agent's upload settings and uploads them before the message is
    /// sent. During an agent turn, the chat waits for the turn to end before it checks the images,
    /// because the turn can change the settings. Chat web content that predates image sends fails
    /// with `unsupportedWebVersion` and sends nothing.
    ///
    /// - Parameters:
    ///   - message: Text to send on behalf of the user. May be empty when attachments or images
    ///     are present.
    ///   - attachments: Optional custom attachments to include with the message.
    ///   - images: Images to upload and send with the message. Pass `[]` for a text-only send.
    /// - Throws: `ChatSendError` describing why the message was not sent, or `CancellationError`.
    @_spi(ExperimentalNativeComposer) public func sendUserMessage(
        _ message: String,
        attachments: [UserAttachment] = [],
        images: [UserImage]
    ) async throws {
        try await waitUntilReadyToSend()

        var bridgeImages: [[String: String]] = []
        if !images.isEmpty {
            guard let composerState else {
                throw ChatSendError(
                    code: .unsupportedWebVersion,
                    message: "The chat web content does not support image uploads from the app."
                )
            }
            let maxTotalBytes = composerState.imageUpload?.maxTotalBytes
            bridgeImages = try await Task.detached(priority: .userInitiated) {
                try UserImage.encodeForBridge(images, maxTotalBytes: maxTotalBytes)
            }.value.map(\.bridgeValue)
        }
        try Task.checkCancellation()

        let result: Any?
        do {
            result = try await webView.callAsyncJavaScript(
                """
                const mobile = window.sierraMobile;
                const fn = mobile?.sendUserMessage;
                if (typeof fn !== 'function') {
                  throw new Error('sendUserMessage is not available');
                }
                if (images.length > 0 && !mobile.capabilities?.images) {
                  return { ok: false, error: { code: 'unsupportedWebVersion',
                    message: 'The chat web content does not support image uploads from the app.' } };
                }
                return await fn(message, attachments, images.length > 0 ? images : undefined);
                """,
                arguments: [
                    "message": message,
                    "attachments": serializedAttachments(attachments),
                    "images": bridgeImages
                ],
                in: nil,
                contentWorld: .page
            )
        } catch {
            throw ChatSendError(code: .notReady, message: "Failed to send user message: \(error.localizedDescription)")
        }
        try ChatSendError.checkSendResult(result, requiresResult: !images.isEmpty)
    }

    /// What the loaded page says about the bridge: `legacy` web content has `sendUserMessage` but
    /// never reports `onComposerStateChange`; `composerState` content reports it once the chat is bound.
    private enum BridgeGeneration: String {
        case unavailable, legacy, composerState
    }

    private func probeBridgeGeneration() async -> BridgeGeneration {
        let value = try? await webView.callAsyncJavaScript(
            """
            const mobile = window.sierraMobile;
            if (typeof mobile?.sendUserMessage !== 'function') { return 'unavailable'; }
            return mobile.capabilities?.composerState ? 'composerState' : 'legacy';
            """,
            arguments: [:],
            in: nil,
            contentWorld: .page
        )
        return (value as? String).flatMap(BridgeGeneration.init(rawValue:)) ?? .unavailable
    }

    /// Returns once the loaded chat can accept a message, or at once after it first could. Throws
    /// `notReady` when the conversation ends first, the conversation list shows, or the chat does
    /// not become ready within `sendReadyTimeout`. Legacy web content, which never reports its
    /// state, returns as soon as its bridge exists.
    private func waitUntilReadyToSend() async throws {
        if sendReadyObserved {
            return
        }
        let deadline = Date().addingTimeInterval(Self.sendReadyTimeout)
        let timeout = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(Self.sendReadyTimeout * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await MainActor.run { self?.notifySendStateWaiters() }
        }
        defer { timeout.cancel() }

        while true {
            try Task.checkCancellation()
            if sendReadyObserved {
                return
            }
            let observedVersion = sendStateVersion
            // Only a page that reports its composer state counts as ended here: older pages post
            // `onEndChat` but not `onNewConversation`, so the flag would never clear for them.
            if composerStateConversationEnded, composerState != nil {
                throw ChatSendError(code: .notReady, message: "The conversation has ended.")
            }
            if composerState == nil, await probeBridgeGeneration() == .legacy {
                // Legacy content never reports readiness, so later sends skip the probe too.
                sendReadyObserved = true
                return
            }
            // No chat is open, so a waiting send must not go to the chat the user opens next.
            if showingConversationList {
                throw ChatSendError(code: .notReady, message: "The conversation list is showing.")
            }
            if Date() >= deadline {
                throw ChatSendError(code: .notReady, message: "The chat did not become ready to send in time.")
            }
            // A state change that arrived during the probe found no waiter to resume; re-check it.
            if sendStateVersion != observedVersion {
                continue
            }
            await waitForSendStateChange()
        }
    }

    private func waitForSendStateChange() async {
        let id = UUID()
        await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                if Task.isCancelled {
                    continuation.resume()
                } else {
                    sendStateWaiters.append((id: id, continuation: continuation))
                }
            }
        } onCancel: {
            Task { @MainActor in self.resumeSendStateWaiter(id: id) }
        }
    }

    /// Wakes one waiter so its loop can observe the cancellation; send state is unchanged.
    private func resumeSendStateWaiter(id: UUID) {
        guard let index = sendStateWaiters.firstIndex(where: { $0.id == id }) else { return }
        sendStateWaiters.remove(at: index).continuation.resume()
    }

    /// A new document, a new conversation, or the chat opened from the conversation list reports
    /// its own composer state once it is bound, and the first send waits for it.
    private func awaitNewComposerState() {
        composerState = nil
        composerStateConversationEnded = false
        sendReadyObserved = false
        notifySendStateWaiters()
    }

    private func notifySendStateWaiters() {
        sendStateVersion &+= 1
        let waiters = sendStateWaiters
        sendStateWaiters = []
        waiters.forEach { $0.continuation.resume() }
    }

    private func serializedAttachments(_ attachments: [UserAttachment]) -> [[String: Any]] {
        attachments.map { [
            "type": $0.type.rawValue,
            "data": $0.data
        ] }
    }

    /// Add tags to the active conversation.
    ///
    /// Returns `true` when the tags were recorded. Returns `false` when the chat WebView is not
    /// ready yet or there is no active conversation, matching the Android SDK. Throws only when the
    /// underlying WebView fails to evaluate the request.
    public func addAgentTags(_ tags: [String], options: AddAgentTagsOptions? = nil) async throws -> Bool {
        let optionsArgument: Any
        if let options {
            optionsArgument = options.jsonValue
        } else {
            optionsArgument = NSNull()
        }
        let result = try await webView.callAsyncJavaScript(
            """
            const fn = window.sierraMobile?.addAgentTags;
            if (typeof fn !== 'function') {
              return false;
            }
            try {
              return await fn(tags, options === null ? undefined : options);
            } catch (e) {
              return false;
            }
            """,
            arguments: [
                "tags": tags,
                "options": optionsArgument
            ],
            in: nil,
            contentWorld: .page
        )
        return result as? Bool ?? false
    }

    /// End the current conversation programmatically.
    /// This is the public API that customers can call themselves. When
    /// `confirmEndConversation` is enabled and `confirmEndConversationMode`
    /// applies, the user is asked to confirm before the conversation actually
    /// ends.
    public func endConversation() async {
        debugLog("Ending conversation")
        do {
            _ = try await webView.evaluateJavaScript(
                "sierraMobile.endConversation(); true",
                in: nil,
                contentWorld: .page
            )
        } catch {
            debugLog("Cannot end conversation, error: \(error)")
        }
    }

    /// Navigate to the conversation list programmatically
    /// This is the public API that customers can call themselves.
    public func showConversationList() async {
        debugLog("Showing conversation list")
        do {
            _ = try await webView.evaluateJavaScript(
                "sierraMobile.showConversationList(); true",
                in: nil,
                contentWorld: .page
            )
        } catch {
            debugLog("Cannot show conversation list, error: \(error)")
        }
    }

    public func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
}

@available(*, deprecated)
public class DeprecatedAgentChatController : UIViewController, ConversationDelegate {
    private let options: AgentChatControllerOptions
    private let conversation: Conversation
    private let messagesController: MessagesController
    private let inputController: InputController
    private weak var optionsConversationDelegate: ConversationDelegate?

    public init(agent: Agent, options: AgentChatControllerOptions) {
        self.options = options

        // The custom greeting was initially a UI-only concept and thus specified via AgentChatControllerOptions,
        // but it now also affects the API. We copy it over to ConversationOptions so that it can be included in
        // API requests.
        var conversationOptions = options.conversationOptions
        if !options.greetingMessage.isEmpty && conversationOptions?.customGreeting == nil {
            if conversationOptions == nil {
                conversationOptions = ConversationOptions()
            }
            conversationOptions?.customGreeting = options.greetingMessage
        }

        conversation = agent.newConversation(options: conversationOptions)
        if !options.greetingMessage.isEmpty {
            conversation.addGreetingMessage(options.greetingMessage)
        } else if let customGreeting = conversationOptions?.customGreeting {
            // Conversely, if the custom greeting is only in ConversationOptions, make sure the UI reflects it too.
            conversation.addGreetingMessage(customGreeting)
        }

        messagesController = MessagesController(conversation: conversation, options: MessagesControllerOptions(
            disclosure: options.disclosure,
            humanAgentTransferWaitingMessage: options.humanAgentTransferWaitingMessage,
            humanAgentTransferQueueSizeMessage: options.humanAgentTransferQueueSizeMessage,
            humanAgentTransferQueueNextMessage: options.humanAgentTransferQueueNextMessage,
            humanAgentTransferJoinedMessage: options.humanAgentTransferJoinedMessage,
            humanAgentTransferLeftMessage: options.humanAgentTransferLeftMessage,
            errorMessage: options.errorMessage,
            chatStyle: options.chatStyle
        ))
        inputController = InputController(conversation: conversation, placeholder: options.inputPlaceholder, conversationEndedMessage: options.conversationEndedMessage, chatStyle: options.chatStyle)
        optionsConversationDelegate = options.conversationDelegate
        super.init(nibName: nil, bundle: nil)

        addChild(messagesController)
        addChild(inputController)

        navigationItem.title = options.name

        // The default transparent appearance does not work well with the inverted scrolling
        // used by MessagesController. Default to an opaque appearance (that has a bottom
        // border). By doing this in the initializer, we give the embedding app a chance to
        // override this behavior if they don't like it.
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = options.chatStyle.colors.titleBar
        appearance.titleTextAttributes[.foregroundColor] = options.chatStyle.colors.titleBarText
        navigationItem.standardAppearance = appearance
        navigationItem.scrollEdgeAppearance = appearance
        navigationItem.compactAppearance = appearance
        navigationItem.compactScrollEdgeAppearance = appearance
    }

    required public init?(coder aDecoder: NSCoder) {
        fatalError("Unreachable")
    }

    public override func loadView() {
        let view = UIView(frame: UIScreen.main.bounds)
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.backgroundColor = options.chatStyle.colors.backgroundColor
        self.view = view
        if let tintColor = options.chatStyle.colors.tintColor {
            view.tintColor = tintColor
        }

        let messagesView = messagesController.view!
        let inputView = inputController.view!

        messagesView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        inputView.setContentCompressionResistancePriority(.defaultHigh, for: .vertical)
        messagesView.translatesAutoresizingMaskIntoConstraints = false
        inputView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(messagesView)
        view.addSubview(inputView)
        messagesController.tableView.keyboardDismissMode = .interactive

        let safeAreaGuide = view.safeAreaLayoutGuide
        let keyboardGuide = view.keyboardLayoutGuide
        NSLayoutConstraint.activate([
            messagesView.leadingAnchor.constraint(equalTo: safeAreaGuide.leadingAnchor),
            messagesView.trailingAnchor.constraint(equalTo: safeAreaGuide.trailingAnchor),
            messagesView.topAnchor.constraint(equalTo: safeAreaGuide.topAnchor),
            messagesView.bottomAnchor.constraint(equalTo: inputView.topAnchor, constant: -12),
            inputView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            inputView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            inputView.bottomAnchor.constraint(equalTo: keyboardGuide.topAnchor, constant: -9),
        ])
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        conversation.addDelegate(self)
        if let optionsConversationDelegate {
            conversation.addDelegate(optionsConversationDelegate)
        }
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        conversation.removeDelegate(self)
        if let optionsConversationDelegate {
            conversation.removeDelegate(optionsConversationDelegate)
        }
    }

    // MARK: ConversationDelegate

    public func conversation(_ conversation: Conversation, didChangeCanSaveTranscript canSaveTranscript: Bool) {
        updateActionMenu()
    }

    private func updateActionMenu() {
        var menuItems: [UIMenuElement] = []

        if options.canSaveTranscript && conversation.canSaveTranscript {
            menuItems.append(UIAction(title: options.saveTranscriptLabel, image: UIImage(systemName: "square.and.arrow.down.on.square")) { [weak self] _ in
                Task {
                    await self?.saveTranscript()
                }
            })
        }

        if !menuItems.isEmpty {
            let menuButton = UIBarButtonItem(image: UIImage(systemName: "ellipsis.circle"), style: .plain, target: self, action: nil)
            menuButton.menu = UIMenu(children: menuItems)
            navigationItem.rightBarButtonItem = menuButton
        }
    }
}

extension DeprecatedAgentChatController: UIDocumentInteractionControllerDelegate {
    private func saveTranscript() async {
        let activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.color = .tintColor
        let barButton = UIBarButtonItem(customView: activityIndicator)
        let previousRightBarButtonItem = self.navigationItem.rightBarButtonItem
        self.navigationItem.rightBarButtonItem = barButton
        activityIndicator.startAnimating()
        defer {
            activityIndicator.stopAnimating()
            self.navigationItem.rightBarButtonItem = previousRightBarButtonItem
        }

        do {
            let pdfData = try await self.conversation.saveTranscript()

            let pdfDataURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(self.options.transcriptFileName).pdf")
            try pdfData.write(to: pdfDataURL)

            let documentInteractionController = UIDocumentInteractionController(url: pdfDataURL)
            documentInteractionController.delegate = self
            documentInteractionController.presentPreview(animated: true)
        } catch {
            debugLog("Cannot save transcript, error: \(error)")
            let alert = UIAlertController(title: nil, message: self.options.errorMessage, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }
    }

    public func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
}
