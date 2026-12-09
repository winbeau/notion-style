import SwiftUI

/// Distilled from `winbeau/email-sift` (`Design.swift`) and unified onto `NotionTokens`.
public struct NotionEyebrow: View {
    public var title: String
    public init(_ title: String) { self.title = title }

    public var body: some View {
        Text(title.uppercased())
            .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
            .tracking(1.2)
            .foregroundStyle(NotionTokens.Colors.textFaint)
    }
}

public struct NotionCategoryPill: View {
    public var category: NotionCategory
    public var showDot: Bool

    public init(_ category: NotionCategory, showDot: Bool = false) {
        self.category = category
        self.showDot = showDot
    }

    public var body: some View {
        if showDot {
            HStack(spacing: 6) {
                Circle()
                    .fill(category.foreground)
                    .frame(width: 7, height: 7)
                Text(category.label)
                    .font(.system(size: 12))
                    .foregroundStyle(NotionTokens.Colors.textMuted)
            }
        } else {
            Text(category.label)
                .font(.system(size: 11, weight: .medium))
                .padding(.horizontal, 7)
                .padding(.vertical, 3)
                .foregroundStyle(category.tintForeground)
                .background(
                    category.tintBackground,
                    in: RoundedRectangle(cornerRadius: NotionTokens.Radius.xs)
                )
        }
    }
}

public struct NotionStatusPill: View {
    public var status: NotionStatus
    public var label: String

    public init(_ status: NotionStatus, label: String) {
        self.status = status
        self.label = label
    }

    public var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(status.foreground)
                .frame(width: 6, height: 6)
            Text(label)
                .font(.system(size: 11, weight: .medium))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .foregroundStyle(status.foreground)
        .background(status.background, in: RoundedRectangle(cornerRadius: NotionTokens.Radius.xs))
        .overlay(
            RoundedRectangle(cornerRadius: NotionTokens.Radius.xs)
                .stroke(status.border, lineWidth: 1)
                .allowsHitTesting(false)
        )
    }
}

public struct NotionAvatar: View {
    public let name: String
    public var category: NotionCategory = .tools
    public var size: CGFloat = 32

    public init(name: String, category: NotionCategory = .tools, size: CGFloat = 32) {
        self.name = name
        self.category = category
        self.size = size
    }

    public var body: some View {
        Text(String(name.prefix(1)).uppercased())
            .font(.system(size: size * 0.4, weight: .semibold))
            .foregroundStyle(category.foreground)
            .frame(width: size, height: size)
            .background(
                category.tintBackground,
                in: RoundedRectangle(cornerRadius: size * 0.32)
            )
    }
}

public struct NotionCard<Content: View>: View {
    public var subtle: Bool
    public var padding: CGFloat
    @ViewBuilder public var content: Content

    public init(
        subtle: Bool = false,
        padding: CGFloat = 16,
        @ViewBuilder content: () -> Content
    ) {
        self.subtle = subtle
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .background(
                subtle ? NotionTokens.Colors.bgSubtle : NotionTokens.Colors.bg,
                in: RoundedRectangle(cornerRadius: NotionTokens.Radius.md)
            )
            .overlay(
                RoundedRectangle(cornerRadius: NotionTokens.Radius.md)
                    .stroke(NotionTokens.Colors.border, lineWidth: 1)
                    .allowsHitTesting(false)
            )
            .notionShadow(NotionTokens.Shadow.card)
    }
}

// MARK: - Controls: Size

/// Control height ladder shared by buttons, text fields and menu triggers so a
/// toolbar row never mixes 26 / 29 / 30 / 34pt controls.
public enum NotionControlSize: Sendable, CaseIterable {
    case small
    case regular
    case large

    public var height: CGFloat {
        switch self {
        case .small: return NotionTokens.Layout.controlHeightXs
        case .regular: return NotionTokens.Layout.controlHeightSm
        case .large: return NotionTokens.Layout.controlHeightMd
        }
    }

    public var fontSize: CGFloat {
        switch self {
        case .small: return NotionTokens.FontSize.callout
        case .regular: return NotionTokens.FontSize.control
        case .large: return NotionTokens.FontSize.body
        }
    }

    public var horizontalPadding: CGFloat {
        switch self {
        case .small: return 9
        case .regular: return 13
        case .large: return 15
        }
    }

    public var iconSize: CGFloat {
        switch self {
        case .small: return 11
        case .regular: return 12
        case .large: return 13
        }
    }
}

// MARK: - Buttons

/// Solid ink (light) / accent blue (dark) button. Hover → `primaryHover`,
/// press → `primaryHover` + 0.985 scale, disabled → `opacity.disabled`.
/// Use at most once per view region: it is the region's single primary action.
public struct NotionPrimaryButtonStyle: ButtonStyle {
    public var size: NotionControlSize

    public init(size: NotionControlSize = .regular) {
        self.size = size
    }

    public func makeBody(configuration: Configuration) -> some View {
        NotionButtonBody(configuration: configuration, variant: .primary, size: size)
    }
}

/// Hairline secondary button. Hover → `interaction.hover` + `borderStrong`.
public struct NotionQuietButtonStyle: ButtonStyle {
    public var size: NotionControlSize
    public var isDestructive: Bool

    public init(size: NotionControlSize = .regular, isDestructive: Bool = false) {
        self.size = size
        self.isDestructive = isDestructive
    }

    public func makeBody(configuration: Configuration) -> some View {
        NotionButtonBody(configuration: configuration, variant: .quiet(destructive: isDestructive), size: size)
    }
}

/// Borderless text button (toolbar actions, "Clear filters", inline row actions).
/// Idle shows muted text only; hover adds the overlay and promotes text to `text`.
public struct NotionGhostButtonStyle: ButtonStyle {
    public var size: NotionControlSize
    public var isActive: Bool
    public var isDestructive: Bool

    public init(size: NotionControlSize = .small, isActive: Bool = false, isDestructive: Bool = false) {
        self.size = size
        self.isActive = isActive
        self.isDestructive = isDestructive
    }

    public func makeBody(configuration: Configuration) -> some View {
        NotionButtonBody(
            configuration: configuration,
            variant: .ghost(active: isActive, destructive: isDestructive),
            size: size
        )
    }
}

/// Square icon-only ghost button (`+`, trash, copy, more). Always pair with
/// `.help(...)` and an accessibility label.
public struct NotionIconButtonStyle: ButtonStyle {
    public var size: NotionControlSize
    public var isDestructive: Bool

    public init(size: NotionControlSize = .small, isDestructive: Bool = false) {
        self.size = size
        self.isDestructive = isDestructive
    }

    public func makeBody(configuration: Configuration) -> some View {
        NotionButtonBody(configuration: configuration, variant: .icon(destructive: isDestructive), size: size)
    }
}

/// Inline hyperlink: `link` colour, underline appears on hover only, pointing-hand cursor.
public struct NotionLinkButtonStyle: ButtonStyle {
    public var monospaced: Bool
    public var fontSize: CGFloat

    public init(monospaced: Bool = false, fontSize: CGFloat = 12.5) {
        self.monospaced = monospaced
        self.fontSize = fontSize
    }

    public func makeBody(configuration: Configuration) -> some View {
        NotionLinkButtonBody(configuration: configuration, monospaced: monospaced, fontSize: fontSize)
    }
}

private enum NotionButtonVariant: Equatable {
    case primary
    case quiet(destructive: Bool)
    case ghost(active: Bool, destructive: Bool)
    case icon(destructive: Bool)
}

private struct NotionButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let variant: NotionButtonVariant
    let size: NotionControlSize

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.isFocused) private var isFocused
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var hovered: Bool { isHovered && isEnabled }

    private var foreground: Color {
        switch variant {
        case .primary:
            return NotionTokens.Colors.primaryFg
        case .quiet(let destructive):
            return destructive ? NotionStatus.danger.foreground : NotionTokens.Colors.text
        case .ghost(let active, let destructive):
            if destructive { return NotionStatus.danger.foreground }
            return (active || hovered || configuration.isPressed) ? NotionTokens.Colors.text : NotionTokens.Colors.textMuted
        case .icon(let destructive):
            if destructive, hovered { return NotionStatus.danger.foreground }
            return (hovered || configuration.isPressed) ? NotionTokens.Colors.text : NotionTokens.Colors.textMuted
        }
    }

    private var fill: Color {
        switch variant {
        case .primary:
            return (hovered || configuration.isPressed) ? NotionTokens.Colors.primaryHover : NotionTokens.Colors.primary
        case .quiet:
            return NotionTokens.Colors.bg
        case .ghost, .icon:
            return .clear
        }
    }

    private var overlay: Color {
        if case .primary = variant { return .clear }
        let isActive: Bool
        if case .ghost(let active, _) = variant { isActive = active } else { isActive = false }
        return NotionInteractionState(
            isPressed: configuration.isPressed,
            isSelected: isActive,
            isHovered: hovered
        ).overlay
    }

    private var stroke: Color? {
        guard case .quiet = variant else { return nil }
        return hovered ? NotionTokens.Colors.borderStrong : NotionTokens.Colors.border
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: NotionTokens.Radius.sm, style: .continuous)
        let isIcon: Bool = { if case .icon = variant { return true } else { return false } }()

        configuration.label
            .font(.system(size: size.fontSize, weight: variant == .primary ? .semibold : .medium))
            .labelStyle(NotionCompactLabelStyle(iconSize: size.iconSize))
            .lineLimit(1)
            .padding(.horizontal, isIcon ? 0 : size.horizontalPadding)
            .frame(width: isIcon ? size.height : nil, height: size.height)
            .foregroundStyle(foreground)
            .contentShape(shape)
            .background {
                shape.fill(fill)
                shape.fill(overlay)
            }
            .overlay {
                if let stroke {
                    shape.strokeBorder(stroke, lineWidth: 1).allowsHitTesting(false)
                }
            }
            // Keyboard focus: the same 3pt `focusRing` halo text inputs use.
            .background(
                RoundedRectangle(cornerRadius: NotionTokens.Radius.sm + 3, style: .continuous)
                    .fill(NotionTokens.Colors.focusRing)
                    .padding(-3)
                    .opacity(isFocused && isEnabled ? 1 : 0)
                    .allowsHitTesting(false)
            )
            .opacity(isEnabled ? 1 : NotionTokens.Opacity.disabled)
            .scaleEffect(configuration.isPressed && variant == .primary ? 0.985 : 1)
            .onHover { isHovered = $0 }
            .animation(NotionMotion.resolved(NotionMotion.hover, reduceMotion: reduceMotion), value: hovered)
            .animation(NotionMotion.resolved(NotionMotion.fast, reduceMotion: reduceMotion), value: configuration.isPressed)
    }
}

private struct NotionLinkButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let monospaced: Bool
    let fontSize: CGFloat

    @State private var isHovered = false

    var body: some View {
        configuration.label
            .font(.system(size: fontSize, weight: .regular, design: monospaced ? .monospaced : .default))
            .foregroundStyle(NotionTokens.Colors.link)
            .underline(isHovered, color: NotionTokens.Colors.link.opacity(0.6))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Rectangle())
            .onHover { isHovered = $0 }
            .notionCursor(.pointingHand)
    }
}

/// Icon + title label with a tighter 5pt gap and a token-sized glyph — the system
/// `Label` gap (≈8pt) and inherited glyph size look loose inside 26pt controls.
public struct NotionCompactLabelStyle: LabelStyle {
    public var iconSize: CGFloat

    public init(iconSize: CGFloat = 12) {
        self.iconSize = iconSize
    }

    public func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 5) {
            configuration.icon
                .font(.system(size: iconSize, weight: .medium))
            configuration.title
        }
    }
}

public struct NotionEmptyState: View {
    public var systemImage: String
    public var title: String
    public var message: String?
    public var actionTitle: String?
    public var action: (() -> Void)?

    public init(
        systemImage: String = "tray",
        title: String,
        message: String? = nil,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(NotionTokens.Colors.textFaint)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(NotionTokens.Colors.text)
            if let message {
                Text(message)
                    .font(.system(size: 12.5))
                    .foregroundStyle(NotionTokens.Colors.textMuted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 340)
            }
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(NotionPrimaryButtonStyle())
                    .padding(.top, 4)
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Three-State Triad (PARADIGM.md §3.1)

public enum NotionSkeletonPreset: String, CaseIterable, Sendable {
    case list
    case card
    case paragraph
}

public struct NotionLoadingSkeleton: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPulsing = false

    public var preset: NotionSkeletonPreset
    public var count: Int
    public var accessibilityLabelText: String

    public init(
        preset: NotionSkeletonPreset = .list,
        count: Int = 3,
        accessibilityLabel: String = "加载中"
    ) {
        self.preset = preset
        self.count = max(1, count)
        self.accessibilityLabelText = accessibilityLabel
    }

    private var barOpacity: Double {
        if reduceMotion { return 0.85 }
        return isPulsing ? 0.45 : 1.0
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(0..<count, id: \.self) { _ in
                switch preset {
                case .list:
                    HStack(spacing: 12) {
                        skeletonBar(width: 32, height: 32, radius: NotionTokens.Radius.sm)
                        VStack(alignment: .leading, spacing: 8) {
                            skeletonBar(width: 180, height: 12)
                            skeletonBar(width: 120, height: 10)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 4)

                case .card:
                    VStack(alignment: .leading, spacing: 10) {
                        skeletonBar(height: 88, radius: NotionTokens.Radius.sm)
                        skeletonBar(width: 210, height: 13)
                        skeletonBar(width: 140, height: 11)
                    }
                    .padding(16)
                    .background(
                        NotionTokens.Colors.bg,
                        in: RoundedRectangle(cornerRadius: NotionTokens.Radius.md)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: NotionTokens.Radius.md)
                            .stroke(NotionTokens.Colors.border, lineWidth: 1)
                            .allowsHitTesting(false)
                    )

                case .paragraph:
                    VStack(alignment: .leading, spacing: 8) {
                        skeletonBar(height: 12)
                        skeletonBar(height: 12)
                            .padding(.trailing, 32)
                        skeletonBar(height: 12)
                            .padding(.trailing, 84)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabelText)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }

    @ViewBuilder
    private func skeletonBar(
        width: CGFloat? = nil,
        height: CGFloat,
        radius: CGFloat = NotionTokens.Radius.xs
    ) -> some View {
        RoundedRectangle(cornerRadius: radius)
            .fill(NotionTokens.Colors.bgHover)
            .frame(maxWidth: width == nil ? .infinity : nil)
            .frame(width: width, height: height)
            .opacity(barOpacity)
    }
}

public struct NotionErrorState: View {
    public var systemImage: String
    public var title: String
    public var message: String
    public var retryTitle: String
    public var onRetry: (() -> Void)?

    public init(
        systemImage: String = "exclamationmark.circle",
        title: String = "加载失败",
        message: String,
        retryTitle: String = "重试",
        onRetry: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    public var body: some View {
        VStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 28, weight: .regular))
                .foregroundStyle(NotionStatus.danger.foreground)
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(NotionTokens.Colors.text)
            Text(message)
                .font(.system(size: 12.5))
                .foregroundStyle(NotionTokens.Colors.textMuted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 380)
            if let onRetry {
                Button(retryTitle, action: onRetry)
                    .buttonStyle(NotionQuietButtonStyle())
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 32)
        .frame(maxWidth: .infinity)
        .background(
            NotionStatus.danger.background.opacity(0.45),
            in: RoundedRectangle(cornerRadius: NotionTokens.Radius.md)
        )
        .overlay(
            RoundedRectangle(cornerRadius: NotionTokens.Radius.md)
                .stroke(NotionStatus.danger.border, lineWidth: 1)
                .allowsHitTesting(false)
        )
        .accessibilityElement(children: .contain)
    }
}
