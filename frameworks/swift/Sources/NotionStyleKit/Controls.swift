import SwiftUI

// MARK: - Field Chrome

/// Background treatment for text-entry chrome.
public enum NotionFieldSurface: Sendable {
    /// `bgSubtle` fill — inputs placed on the white page / sheet canvas.
    case filled
    /// `bg` fill — inputs placed on a `bgSubtle` surface (sidebar, footer bars).
    case raised

    var fill: Color {
        switch self {
        case .filled: return NotionTokens.Colors.bgSubtle
        case .raised: return NotionTokens.Colors.bg
        }
    }
}

/// Shared hairline + focus halo chrome for ``NotionTextField`` and
/// ``NotionTextEditor``: idle `border`, hover `borderStrong`, focus `focus` plus a
/// 3pt `focusRing` halo — never the system blue bezel.
struct NotionFieldChrome: ViewModifier {
    var surface: NotionFieldSurface
    var isFocused: Bool
    var cornerRadius: CGFloat

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let stroke: Color = isFocused
            ? NotionTokens.Colors.focus
            : (isHovered && isEnabled ? NotionTokens.Colors.borderStrong : NotionTokens.Colors.border)
        content
            .background(surface.fill, in: shape)
            .overlay(shape.strokeBorder(stroke, lineWidth: 1).allowsHitTesting(false))
            .background(
                RoundedRectangle(cornerRadius: cornerRadius + 3, style: .continuous)
                    .fill(NotionTokens.Colors.focusRing)
                    .padding(-3)
                    .opacity(isFocused ? 1 : 0)
                    .allowsHitTesting(false)
            )
            .opacity(isEnabled ? 1 : NotionTokens.Opacity.disabled)
            .onHover { isHovered = $0 }
            .animation(NotionMotion.resolved(NotionMotion.fast, reduceMotion: reduceMotion), value: isFocused)
            .animation(NotionMotion.resolved(NotionMotion.hover, reduceMotion: reduceMotion), value: isHovered)
    }
}

// MARK: - Text Field

/// Hairline text field with token placeholder, optional leading SF Symbol and
/// clear button. Replaces `TextField` + `.roundedBorder` (system bezel + blue ring).
///
/// The placeholder is drawn by the kit instead of `prompt:` because macOS ignores
/// colour modifiers on `TextField` prompts.
public struct NotionTextField: View {
    public var placeholder: String
    @Binding public var text: String
    public var systemImage: String?
    public var monospaced: Bool
    public var size: NotionControlSize
    public var surface: NotionFieldSurface
    public var isClearable: Bool
    public var onSubmit: (() -> Void)?

    @FocusState private var isFocused: Bool

    public init(
        _ placeholder: String,
        text: Binding<String>,
        systemImage: String? = nil,
        monospaced: Bool = false,
        size: NotionControlSize = .regular,
        surface: NotionFieldSurface = .filled,
        isClearable: Bool = false,
        onSubmit: (() -> Void)? = nil
    ) {
        self.placeholder = placeholder
        self._text = text
        self.systemImage = systemImage
        self.monospaced = monospaced
        self.size = size
        self.surface = surface
        self.isClearable = isClearable
        self.onSubmit = onSubmit
    }

    private var font: Font {
        let pointSize = size.fontSize + 0.5
        return monospaced
            ? .system(size: pointSize - 0.5, weight: .regular, design: .monospaced)
            : .system(size: pointSize)
    }

    public var body: some View {
        HStack(spacing: 6) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: size.iconSize))
                    .foregroundStyle(NotionTokens.Colors.textFaint)
                    .accessibilityHidden(true)
            }

            ZStack(alignment: .leading) {
                if text.isEmpty {
                    Text(placeholder)
                        .font(font)
                        .foregroundStyle(NotionTokens.Colors.textFaint)
                        .lineLimit(1)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                TextField("", text: $text)
                    .textFieldStyle(.plain)
                    .font(font)
                    .foregroundStyle(NotionTokens.Colors.text)
                    .focused($isFocused)
                    .onSubmit { onSubmit?() }
                    .accessibilityLabel(placeholder)
            }

            if isClearable, !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: size.iconSize))
                        .foregroundStyle(NotionTokens.Colors.textFaint)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("清除")
            }
        }
        .padding(.horizontal, size == .small ? 8 : 10)
        .frame(height: size.height)
        .contentShape(Rectangle())
        .onTapGesture { isFocused = true }
        .modifier(NotionFieldChrome(surface: surface, isFocused: isFocused, cornerRadius: NotionTokens.Radius.sm))
        .focusEffectDisabled()
    }
}

// MARK: - Text Editor

/// Multi-line editor with the same chrome as ``NotionTextField``.
/// Hides the `NSTextView` scroll background (`scrollContentBackground(.hidden)`),
/// which otherwise paints an opaque white/grey box in both appearances.
public struct NotionTextEditor: View {
    public var placeholder: String
    @Binding public var text: String
    public var minHeight: CGFloat
    public var fontSize: CGFloat
    public var surface: NotionFieldSurface

    @FocusState private var isFocused: Bool

    public init(
        _ placeholder: String,
        text: Binding<String>,
        minHeight: CGFloat = 96,
        fontSize: CGFloat = 13.5,
        surface: NotionFieldSurface = .filled
    ) {
        self.placeholder = placeholder
        self._text = text
        self.minHeight = minHeight
        self.fontSize = fontSize
        self.surface = surface
    }

    public var body: some View {
        ZStack(alignment: .topLeading) {
            if text.isEmpty {
                Text(placeholder)
                    .font(.system(size: fontSize))
                    .foregroundStyle(NotionTokens.Colors.textFaint)
                    .padding(.leading, 5) // NSTextView lineFragmentPadding
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            TextEditor(text: $text)
                .font(.system(size: fontSize))
                .foregroundStyle(NotionTokens.Colors.text)
                .lineSpacing(fontSize * 0.35)
                .scrollContentBackground(.hidden)
                .scrollIndicators(.never)
                .focused($isFocused)
                .accessibilityLabel(placeholder)
        }
        .frame(minHeight: minHeight)
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .modifier(NotionFieldChrome(surface: surface, isFocused: isFocused, cornerRadius: NotionTokens.Radius.md))
        .focusEffectDisabled()
    }
}

// MARK: - Menu Trigger

/// Visual treatment for ``NotionMenuButton`` / ``NotionMenuPicker`` triggers.
public enum NotionMenuTriggerStyle: Equatable, Sendable {
    /// Form field: full width, hairline, `chevron.up.chevron.down` (replaces `Picker`).
    case field
    /// Filter chip: compact, hairline; `isActive` marks a non-default filter value.
    case chip(isActive: Bool)
    /// Inline value (property rows, toolbars): no border until hovered.
    case ghost
}

/// A `Menu` whose label is rendered exactly as designed.
///
/// `Menu` + `.menuStyle(.borderlessButton)` on macOS flattens the label to text +
/// image, drops backgrounds/borders and prepends its own chevron (the "⌄ Label ⌄"
/// bug). The fix is `.menuStyle(.button)` + `.buttonStyle(.plain)` +
/// `.menuIndicator(.hidden)`, with hover tracked *outside* the `Menu`.
public struct NotionMenuButton<Label: View, Content: View>: View {
    public var style: NotionMenuTriggerStyle
    public var size: NotionControlSize
    public var showsIndicator: Bool
    @ViewBuilder public var content: Content
    @ViewBuilder public var label: Label

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(
        style: NotionMenuTriggerStyle = .chip(isActive: false),
        size: NotionControlSize = .small,
        showsIndicator: Bool = true,
        @ViewBuilder content: () -> Content,
        @ViewBuilder label: () -> Label
    ) {
        self.style = style
        self.size = size
        self.showsIndicator = showsIndicator
        self.content = content()
        self.label = label()
    }

    private var isActive: Bool {
        if case .chip(let active) = style { return active }
        return false
    }

    private var indicatorSymbol: String {
        style == .field ? "chevron.up.chevron.down" : "chevron.down"
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: style == .field ? NotionTokens.Radius.sm : NotionTokens.Radius.xs + 1, style: .continuous)
        let hovered = isHovered && isEnabled
        let stroke: Color? = {
            switch style {
            case .field: return hovered ? NotionTokens.Colors.borderStrong : NotionTokens.Colors.border
            case .chip: return (hovered || isActive) ? NotionTokens.Colors.borderStrong : NotionTokens.Colors.border
            case .ghost: return nil
            }
        }()
        let fill: Color = {
            switch style {
            case .field: return NotionTokens.Colors.bgSubtle
            case .chip, .ghost: return .clear
            }
        }()
        let overlay = NotionInteractionState(isPressed: false, isSelected: isActive, isHovered: hovered).overlay

        Menu {
            content
        } label: {
            HStack(spacing: 5) {
                label
                    .font(.system(size: size.fontSize, weight: isActive ? .semibold : .medium))
                    .foregroundStyle(isActive || style == .field ? NotionTokens.Colors.text : NotionTokens.Colors.textMuted)
                    .lineLimit(1)
                if style == .field { Spacer(minLength: 4) }
                if showsIndicator {
                    Image(systemName: indicatorSymbol)
                        .font(.system(size: style == .field ? 9.5 : 8.5, weight: .semibold))
                        .foregroundStyle(NotionTokens.Colors.textFaint)
                        .accessibilityHidden(true)
                }
            }
            // One AX element per trigger; otherwise the chevron is announced as
            // a second menu button ("move down").
            .accessibilityElement(children: .combine)
            .padding(.horizontal, style == .field ? 10 : 8)
            .frame(height: size.height)
            .frame(maxWidth: style == .field ? .infinity : nil, alignment: .leading)
            .contentShape(shape)
            .background {
                shape.fill(fill)
                shape.fill(overlay)
            }
            .overlay {
                if let stroke {
                    shape.strokeBorder(stroke, lineWidth: 1)
                }
            }
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize(horizontal: style != .field, vertical: true)
        .opacity(isEnabled ? 1 : NotionTokens.Opacity.disabled)
        .onHover { isHovered = $0 }
        .animation(NotionMotion.resolved(NotionMotion.hover, reduceMotion: reduceMotion), value: hovered)
    }
}

// MARK: - Menu Picker

/// Single-selection dropdown built on ``NotionMenuButton``: native `NSMenu` list
/// (with checkmark on the current value) behind a token-styled trigger. Replaces
/// `Picker` (`.menu` / `.automatic`), whose grey capsule + ⇕ bezel breaks the
/// hairline aesthetic.
public struct NotionMenuPicker<Value: Hashable, Label: View>: View {
    @Binding public var selection: Value
    public var options: [Value]
    public var title: (Value) -> String
    public var systemImage: ((Value) -> String?)?
    public var style: NotionMenuTriggerStyle
    public var size: NotionControlSize
    @ViewBuilder public var label: (Value) -> Label

    public init(
        selection: Binding<Value>,
        options: [Value],
        style: NotionMenuTriggerStyle = .field,
        size: NotionControlSize = .regular,
        title: @escaping (Value) -> String,
        systemImage: ((Value) -> String?)? = nil,
        @ViewBuilder label: @escaping (Value) -> Label
    ) {
        self._selection = selection
        self.options = options
        self.style = style
        self.size = size
        self.title = title
        self.systemImage = systemImage
        self.label = label
    }

    public var body: some View {
        NotionMenuButton(style: style, size: size) {
            Picker(selection: $selection) {
                ForEach(options, id: \.self) { option in
                    if let symbol = systemImage?(option) {
                        SwiftUI.Label(title(option), systemImage: symbol).tag(option)
                    } else {
                        Text(title(option)).tag(option)
                    }
                }
            } label: {
                EmptyView()
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            label(selection)
        }
    }
}

public extension NotionMenuPicker where Label == Text {
    init(
        selection: Binding<Value>,
        options: [Value],
        style: NotionMenuTriggerStyle = .field,
        size: NotionControlSize = .regular,
        title: @escaping (Value) -> String,
        systemImage: ((Value) -> String?)? = nil
    ) {
        self.init(
            selection: selection,
            options: options,
            style: style,
            size: size,
            title: title,
            systemImage: systemImage
        ) { value in
            Text(title(value))
        }
    }
}

// MARK: - Toggle Styles

/// Compact pill switch: `borderStrong` track off, `link` track on, white knob.
/// Replaces `.toggleStyle(.switch)` whose system-accent track ignores tokens.
public struct NotionSwitchToggleStyle: ToggleStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        NotionSwitchBody(configuration: configuration)
    }
}

private struct NotionSwitchBody: View {
    let configuration: ToggleStyleConfiguration
    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 8) {
                configuration.label
                Spacer(minLength: 0)
                ZStack(alignment: configuration.isOn ? .trailing : .leading) {
                    Capsule(style: .continuous)
                        .fill(configuration.isOn ? NotionTokens.Colors.link : NotionTokens.Colors.borderControl)
                        .frame(width: 26, height: 15)
                        .overlay(
                            Capsule(style: .continuous)
                                .fill(NotionTokens.Colors.interactionHover)
                                .opacity(isHovered && isEnabled ? 1 : 0)
                        )
                    Circle()
                        .fill(NotionTokens.Colors.primaryFg)
                        .frame(width: 11, height: 11)
                        .notionShadow(NotionTokens.Shadow.card)
                        .padding(2)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(isEnabled ? 1 : NotionTokens.Opacity.disabled)
        .onHover { isHovered = $0 }
        .animation(NotionMotion.resolved(NotionMotion.spring, reduceMotion: reduceMotion), value: configuration.isOn)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isToggle)
        .accessibilityValue(configuration.isOn ? "开" : "关")
    }
}

/// 16×16 square checkbox (radius xs) matching ``NotionCheckboxRow``.
/// Replaces `.toggleStyle(.checkbox)` (system accent fill, 14pt bezel).
public struct NotionCheckboxToggleStyle: ToggleStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            HStack(spacing: 8) {
                NotionCheckboxGlyph(isChecked: configuration.isOn)
                configuration.label
                    .font(.system(size: 12.5))
                    .foregroundStyle(NotionTokens.Colors.text)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(.isToggle)
        .accessibilityValue(configuration.isOn ? "开" : "关")
    }
}

/// The checkbox square itself, shared by ``NotionCheckboxToggleStyle`` and
/// ``NotionCheckboxRow``.
public struct NotionCheckboxGlyph: View {
    public var isChecked: Bool
    public var size: CGFloat

    public init(isChecked: Bool, size: CGFloat = 16) {
        self.isChecked = isChecked
        self.size = size
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: NotionTokens.Radius.xs - 1, style: .continuous)
        ZStack {
            shape.fill(isChecked ? NotionTokens.Colors.link : NotionTokens.Colors.bg)
            if isChecked {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.6, weight: .bold))
                    .foregroundStyle(NotionTokens.Colors.primaryFg)
            } else {
                shape.strokeBorder(NotionTokens.Colors.borderControl, lineWidth: 1.25)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Tab Bar (database view tabs)

/// Notion database-view tabs: text items with an ink underline on the selected
/// tab and the hover overlay on the rest. Replaces segmented `Picker` and rows of
/// filled "chips" that compete with real primary buttons.
public struct NotionTabBar<Value: Hashable>: View {
    public struct Item: Identifiable {
        public var value: Value
        public var title: String
        public var count: Int?
        public var id: Value { value }

        public init(_ value: Value, title: String, count: Int? = nil) {
            self.value = value
            self.title = title
            self.count = count
        }
    }

    @Binding public var selection: Value
    public var items: [Item]

    public init(selection: Binding<Value>, items: [Item]) {
        self._selection = selection
        self.items = items
    }

    public var body: some View {
        HStack(spacing: 2) {
            ForEach(items) { item in
                NotionTabBarButton(item: item, isSelected: item.value == selection) {
                    selection = item.value
                }
            }
        }
    }
}

private struct NotionTabBarButton<Value: Hashable>: View {
    let item: NotionTabBar<Value>.Item
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(item.title)
                    .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium))
                    .foregroundStyle(isSelected ? NotionTokens.Colors.text : NotionTokens.Colors.textMuted)
                if let count = item.count {
                    Text("\(count)")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(NotionTokens.Colors.textFaint)
                }
            }
            .padding(.horizontal, 8)
            .frame(height: 28)
        }
        .buttonStyle(NotionRowButtonStyle(cornerRadius: NotionTokens.Radius.sm))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(NotionTokens.Colors.text)
                .frame(height: 2)
                .padding(.horizontal, 6)
                .offset(y: 5)
                .opacity(isSelected ? 1 : 0)
                .allowsHitTesting(false)
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Chip Button

/// Boolean filter chip ("Active only", "Required"): same geometry as a
/// ``NotionMenuButton`` `.chip` trigger so toggles and dropdowns line up in one
/// filter row. Active = `interaction.selected` + `borderStrong` + semibold ink.
public struct NotionChipButtonStyle: ButtonStyle {
    public var isActive: Bool
    public var size: NotionControlSize

    public init(isActive: Bool, size: NotionControlSize = .small) {
        self.isActive = isActive
        self.size = size
    }

    public func makeBody(configuration: Configuration) -> some View {
        NotionChipBody(configuration: configuration, isActive: isActive, size: size)
    }
}

private struct NotionChipBody: View {
    let configuration: ButtonStyleConfiguration
    let isActive: Bool
    let size: NotionControlSize

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NotionTokens.Radius.xs + 1, style: .continuous)
        let hovered = isHovered && isEnabled
        configuration.label
            .font(.system(size: size.fontSize, weight: isActive ? .semibold : .medium))
            .labelStyle(NotionCompactLabelStyle(iconSize: size.iconSize - 1))
            .foregroundStyle(isActive ? NotionTokens.Colors.text : NotionTokens.Colors.textMuted)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .frame(height: size.height)
            .contentShape(shape)
            .background(
                shape.fill(NotionInteractionState(isPressed: configuration.isPressed, isSelected: isActive, isHovered: hovered).overlay)
            )
            .overlay(
                shape.strokeBorder((hovered || isActive) ? NotionTokens.Colors.borderStrong : NotionTokens.Colors.border, lineWidth: 1)
            )
            .opacity(isEnabled ? 1 : NotionTokens.Opacity.disabled)
            .onHover { isHovered = $0 }
            .animation(NotionMotion.resolved(NotionMotion.hover, reduceMotion: reduceMotion), value: hovered)
            .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}
