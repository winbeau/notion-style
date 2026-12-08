import SwiftUI

// MARK: - Callout

public enum NotionCalloutTone: String, CaseIterable, Sendable {
    case neutral
    case info
    case success
    case warning
    case danger

    public var foreground: Color {
        switch self {
        case .neutral: return NotionStatus.neutral.foreground
        case .info: return NotionCategory.kaggle.foreground
        case .success: return NotionStatus.success.foreground
        case .warning: return NotionStatus.warning.foreground
        case .danger: return NotionStatus.danger.foreground
        }
    }

    public var background: Color {
        switch self {
        case .neutral: return NotionStatus.neutral.background
        case .info: return NotionCategory.kaggle.tintBackground
        case .success: return NotionStatus.success.background
        case .warning: return NotionStatus.warning.background
        case .danger: return NotionStatus.danger.background
        }
    }

    public var border: Color {
        switch self {
        case .neutral: return NotionStatus.neutral.border
        case .info: return NotionCategory.kaggle.foreground.opacity(0.32)
        case .success: return NotionStatus.success.border
        case .warning: return NotionStatus.warning.border
        case .danger: return NotionStatus.danger.border
        }
    }

    public var defaultSystemImage: String {
        switch self {
        case .neutral: return "text.quote"
        case .info: return "info.circle"
        case .success: return "checkmark.circle"
        case .warning: return "exclamationmark.triangle"
        case .danger: return "exclamationmark.octagon"
        }
    }
}

public struct NotionCallout<Content: View>: View {
    public var tone: NotionCalloutTone
    public var title: String?
    public var systemImage: String
    @ViewBuilder public var content: Content

    public init(
        tone: NotionCalloutTone = .neutral,
        title: String? = nil,
        systemImage: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.tone = tone
        self.title = title
        self.systemImage = systemImage ?? tone.defaultSystemImage
        self.content = content()
    }

    public var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(tone.foreground)
                .frame(width: 18, height: 18)
                .padding(.top, 1)

            VStack(alignment: .leading, spacing: 4) {
                if let title, !title.isEmpty {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(NotionTokens.Colors.text)
                }
                content
                    .font(.system(size: 12.5))
                    .foregroundStyle(NotionTokens.Colors.text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(
            tone.background,
            in: RoundedRectangle(cornerRadius: NotionTokens.Radius.md)
        )
        .overlay(
            RoundedRectangle(cornerRadius: NotionTokens.Radius.md)
                .stroke(tone.border, lineWidth: 1)
                .allowsHitTesting(false)
        )
    }
}

public extension NotionCallout where Content == Text {
    init(
        _ message: String,
        tone: NotionCalloutTone = .neutral,
        title: String? = nil,
        systemImage: String? = nil
    ) {
        self.init(tone: tone, title: title, systemImage: systemImage) {
            Text(message)
        }
    }
}

// MARK: - Property Row

public struct NotionPropertyRow<Value: View>: View {
    public var label: String
    public var systemImage: String?
    public var labelWidth: CGFloat
    @ViewBuilder public var value: Value

    public init(
        _ label: String,
        systemImage: String? = nil,
        labelWidth: CGFloat = 120,
        @ViewBuilder value: () -> Value
    ) {
        self.label = label
        self.systemImage = systemImage
        self.labelWidth = labelWidth
        self.value = value()
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(NotionTokens.Colors.textFaint)
                        .frame(width: 14)
                }
                Text(label)
                    .font(.system(size: 12.5, weight: .regular))
                    .foregroundStyle(NotionTokens.Colors.textMuted)
                    .lineLimit(1)
            }
            .frame(width: labelWidth, alignment: .leading)

            value
                .font(.system(size: 13))
                .foregroundStyle(NotionTokens.Colors.text)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 5)
    }
}

public extension NotionPropertyRow where Value == Text {
    init(
        _ label: String,
        value: String,
        systemImage: String? = nil,
        labelWidth: CGFloat = 120
    ) {
        self.init(label, systemImage: systemImage, labelWidth: labelWidth) {
            Text(value)
        }
    }
}

// MARK: - Checkbox Row

/// Notion to-do block.
///
/// Only the checkbox + text toggle the item; `trailing` (badges, delete) and
/// `detail` (file links, inline actions under the title) sit outside the toggle
/// hit area, so nested buttons work and a click on "Open" never ticks the box.
/// Hover paints the `interaction.hover` overlay across the whole row.
public struct NotionCheckboxRow<Trailing: View, Detail: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @Binding public var isChecked: Bool
    public var title: String
    public var subtitle: String?
    @ViewBuilder public var trailing: Trailing
    @ViewBuilder public var detail: Detail

    public init(
        isChecked: Binding<Bool>,
        title: String,
        subtitle: String? = nil,
        @ViewBuilder trailing: () -> Trailing,
        @ViewBuilder detail: () -> Detail
    ) {
        self._isChecked = isChecked
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing()
        self.detail = detail()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .top, spacing: 8) {
                Button {
                    withAnimation(NotionMotion.resolved(NotionMotion.fast, reduceMotion: reduceMotion)) {
                        isChecked.toggle()
                    }
                } label: {
                    HStack(alignment: .top, spacing: 10) {
                        NotionCheckboxGlyph(isChecked: isChecked)
                            .padding(.top, 1.5)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(title)
                                .font(.system(size: 13.5))
                                .strikethrough(isChecked, color: NotionTokens.Colors.textFaint)
                                .foregroundStyle(
                                    isChecked ? NotionTokens.Colors.textMuted : NotionTokens.Colors.text
                                )
                                .fixedSize(horizontal: false, vertical: true)
                            if let subtitle, !subtitle.isEmpty {
                                Text(subtitle)
                                    .font(.system(size: 12))
                                    .foregroundStyle(NotionTokens.Colors.textFaint)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(.isToggle)
                .accessibilityValue(isChecked ? "Done" : "To do")

                trailing
            }

            detail
                .padding(.leading, 26)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .notionHover(cornerRadius: NotionTokens.Radius.sm)
    }
}

public extension NotionCheckboxRow where Detail == EmptyView {
    init(
        isChecked: Binding<Bool>,
        title: String,
        subtitle: String? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(isChecked: isChecked, title: title, subtitle: subtitle, trailing: trailing) {
            EmptyView()
        }
    }
}

public extension NotionCheckboxRow where Trailing == EmptyView, Detail == EmptyView {
    init(
        isChecked: Binding<Bool>,
        title: String,
        subtitle: String? = nil
    ) {
        self.init(isChecked: isChecked, title: title, subtitle: subtitle) {
            EmptyView()
        } detail: {
            EmptyView()
        }
    }
}

// MARK: - Sidebar Row

public struct NotionSidebarBadge: View {
    public var text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .medium, design: .monospaced))
            .foregroundStyle(NotionTokens.Colors.textFaint)
            .padding(.horizontal, 6)
            .padding(.vertical, 1.5)
            .background(
                NotionTokens.Colors.bgSubtle,
                in: RoundedRectangle(cornerRadius: NotionTokens.Radius.xs)
            )
    }
}

public struct NotionSidebarRow<Leading: View, Trailing: View>: View {
    public var title: String
    public var isSelected: Bool
    public var action: (() -> Void)?
    @ViewBuilder public var leading: Leading
    @ViewBuilder public var trailing: Trailing

    public init(
        title: String,
        isSelected: Bool = false,
        action: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.isSelected = isSelected
        self.action = action
        self.leading = leading()
        self.trailing = trailing()
    }

    private var rowContent: some View {
        HStack(spacing: 8) {
            leading
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(
                    isSelected ? NotionTokens.Colors.text : NotionTokens.Colors.textMuted
                )
                .frame(width: 18, alignment: .center)

            Text(title)
                .font(.system(size: 13, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(
                    isSelected ? NotionTokens.Colors.text : NotionTokens.Colors.textMuted
                )
                .lineLimit(1)

            Spacer(minLength: 6)

            trailing
        }
        .padding(.horizontal, 8)
        .frame(height: 30)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Idle → transparent, hover → `interaction.hover`, selected →
    /// `interaction.selected` + semibold ink. Both overlays are translucent, so
    /// they read on the `bgSubtle` sidebar where opaque `bgHover` disappears.
    public var body: some View {
        if let action {
            Button(action: action) {
                rowContent
            }
            .buttonStyle(NotionRowButtonStyle(isSelected: isSelected))
        } else {
            rowContent
                .notionHover(isSelected: isSelected)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }
}

public extension NotionSidebarRow where Leading == Image, Trailing == EmptyView {
    init(
        _ title: String,
        systemImage: String,
        isSelected: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.init(title: title, isSelected: isSelected, action: action) {
            Image(systemName: systemImage)
        } trailing: {
            EmptyView()
        }
    }
}

public extension NotionSidebarRow where Leading == Image, Trailing == NotionSidebarBadge? {
    init(
        _ title: String,
        systemImage: String,
        badge: String?,
        isSelected: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.init(title: title, isSelected: isSelected, action: action) {
            Image(systemName: systemImage)
        } trailing: {
            badge.map(NotionSidebarBadge.init)
        }
    }
}

public extension NotionSidebarRow where Leading == Image {
    init(
        _ title: String,
        systemImage: String,
        isSelected: Bool = false,
        action: (() -> Void)? = nil,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(title: title, isSelected: isSelected, action: action) {
            Image(systemName: systemImage)
        } trailing: {
            trailing()
        }
    }
}
