import SwiftUI
#if canImport(AppKit)
import AppKit
#endif

// MARK: - Motion (core/tokens.json → motion)

/// SwiftUI mirrors of `motion.fast` and `motion.spring`, built from
/// `NotionTokens.Motion` so durations and the spring curve are stated once in
/// `core/tokens.json`. Hover and focus share `fast` (PARADIGM §3.3).
public enum NotionMotion {
    public static let fast: Animation = .easeOut(duration: NotionTokens.Motion.fastDuration)
    public static let spring: Animation = .timingCurve(
        NotionTokens.Motion.springCurve.0,
        NotionTokens.Motion.springCurve.1,
        NotionTokens.Motion.springCurve.2,
        NotionTokens.Motion.springCurve.3,
        duration: NotionTokens.Motion.springDuration
    )
    /// Same curve as `fast`; kept as a separate name for call-site intent.
    public static let hover: Animation = fast

    /// Returns `nil` when Reduce Motion is on, so callers can write
    /// `.animation(NotionMotion.resolved(.hover, reduceMotion), value: …)`.
    public static func resolved(_ animation: Animation, reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : animation
    }
}

// MARK: - Interaction State

/// The four visual states every clickable surface in the kit resolves to.
///
/// All fills come from the surface-agnostic `interaction.*` overlay tokens: a
/// translucent ink layer that stays visible on `bg`, `bgSubtle` and `bgElevated`
/// alike. (The opaque `bgHover` token is ~1.05:1 against `bgSubtle`, which is why
/// sidebar hover used to be invisible.)
public enum NotionInteractionState: Equatable, Sendable {
    case idle
    case hovered
    case selected
    case pressed

    public init(isPressed: Bool, isSelected: Bool, isHovered: Bool) {
        if isPressed {
            self = .pressed
        } else if isSelected {
            self = .selected
        } else if isHovered {
            self = .hovered
        } else {
            self = .idle
        }
    }

    public var overlay: Color {
        switch self {
        case .idle: return .clear
        case .hovered: return NotionTokens.Colors.interactionHover
        case .selected: return NotionTokens.Colors.interactionSelected
        case .pressed: return NotionTokens.Colors.interactionPressed
        }
    }
}

// MARK: - Pointer Cursor

public enum NotionHoverCursor: Sendable {
    /// Leave the system cursor alone (rows, cards, list items — Notion keeps the arrow).
    case automatic
    /// Pointing hand for inline links and URL buttons only.
    case pointingHand
}

#if canImport(AppKit)
/// Balanced `NSCursor` push/pop. A plain `onHover { NSCursor.pointingHand.push() }`
/// leaks a cursor whenever the view disappears while hovered (row deleted, list
/// re-filtered); this modifier pops on disappear too.
private struct NotionCursorModifier: ViewModifier {
    var cursor: NotionHoverCursor
    @State private var didPush = false

    func body(content: Content) -> some View {
        content
            .onHover { hovering in
                guard cursor == .pointingHand else { return }
                if hovering, !didPush {
                    NSCursor.pointingHand.push()
                    didPush = true
                } else if !hovering, didPush {
                    NSCursor.pop()
                    didPush = false
                }
            }
            .onDisappear {
                if didPush {
                    NSCursor.pop()
                    didPush = false
                }
            }
    }
}
#endif

public extension View {
    /// Sets the pointer cursor while hovering (macOS only; no-op elsewhere).
    @ViewBuilder
    func notionCursor(_ cursor: NotionHoverCursor) -> some View {
        #if canImport(AppKit)
        modifier(NotionCursorModifier(cursor: cursor))
        #else
        self
        #endif
    }
}

// MARK: - Hover Reveal (row actions)

private struct NotionHoverSurfaceKey: EnvironmentKey {
    static let defaultValue: Bool? = nil
}

public extension EnvironmentValues {
    /// Hover state of the nearest enclosing interactive surface
    /// (``notionHover(isSelected:cornerRadius:cursor:)``, ``NotionRowButtonStyle``,
    /// ``NotionCardButtonStyle``). `nil` outside any such surface.
    var notionSurfaceHovered: Bool? {
        get { self[NotionHoverSurfaceKey.self] }
        set { self[NotionHoverSurfaceKey.self] = newValue }
    }
}

/// Notion's "actions appear on hover": secondary row actions (copy, delete,
/// open) stay out of the way until the pointer is over the row.
///
/// Uses opacity rather than removal, so the controls keep their layout slot
/// (no jump on hover), stay in the accessibility tree and remain clickable.
/// Outside a hover surface it is a no-op.
private struct NotionRevealOnHoverModifier: ViewModifier {
    var isPinned: Bool
    @Environment(\.notionSurfaceHovered) private var surfaceHovered
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let isVisible = isPinned || surfaceHovered != false
        content
            .opacity(isVisible ? 1 : 0)
            .animation(NotionMotion.resolved(NotionMotion.hover, reduceMotion: reduceMotion), value: isVisible)
    }
}

public extension View {
    /// Shows this view only while the enclosing hover surface is hovered.
    /// - Parameter isPinned: keep it visible regardless (e.g. a menu is open, an item is selected).
    func notionRevealOnHover(isPinned: Bool = false) -> some View {
        modifier(NotionRevealOnHoverModifier(isPinned: isPinned))
    }
}

// MARK: - Hover Highlight (non-button surfaces)

/// Paints the hover / selected overlay behind arbitrary content.
///
/// Prefer ``NotionRowButtonStyle`` for anything clickable — it also handles the
/// pressed state. Use this modifier for hover-only affordances such as a table
/// row that hosts its own inline buttons.
public struct NotionHoverHighlight: ViewModifier {
    public var isSelected: Bool
    public var cornerRadius: CGFloat
    public var cursor: NotionHoverCursor

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    public init(isSelected: Bool = false, cornerRadius: CGFloat = NotionTokens.Radius.sm, cursor: NotionHoverCursor = .automatic) {
        self.isSelected = isSelected
        self.cornerRadius = cornerRadius
        self.cursor = cursor
    }

    public func body(content: Content) -> some View {
        let state = NotionInteractionState(
            isPressed: false,
            isSelected: isSelected,
            isHovered: isHovered && isEnabled
        )
        content
            .environment(\.notionSurfaceHovered, isHovered && isEnabled)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(state.overlay)
                    .allowsHitTesting(false)
            )
            .onHover { isHovered = $0 }
            .notionCursor(cursor)
            .animation(NotionMotion.resolved(NotionMotion.hover, reduceMotion: reduceMotion), value: state)
    }
}

public extension View {
    /// Hover / selected overlay using the `interaction.*` tokens.
    func notionHover(
        isSelected: Bool = false,
        cornerRadius: CGFloat = NotionTokens.Radius.sm,
        cursor: NotionHoverCursor = .automatic
    ) -> some View {
        modifier(NotionHoverHighlight(isSelected: isSelected, cornerRadius: cornerRadius, cursor: cursor))
    }
}

// MARK: - Row Button Style

/// The one style for clickable rows: sidebar items, list rows, table rows,
/// menu-like option lists. Idle is transparent; hover, selected and pressed are
/// three distinct `interaction.*` overlays, so "selected" is never confused with
/// "the pointer happens to be here".
///
/// No scale effect: rows are large targets and scaling them makes text shimmer.
public struct NotionRowButtonStyle: ButtonStyle {
    public var isSelected: Bool
    public var cornerRadius: CGFloat

    public init(isSelected: Bool = false, cornerRadius: CGFloat = NotionTokens.Radius.sm) {
        self.isSelected = isSelected
        self.cornerRadius = cornerRadius
    }

    public func makeBody(configuration: Configuration) -> some View {
        NotionRowButtonBody(configuration: configuration, isSelected: isSelected, cornerRadius: cornerRadius)
    }
}

private struct NotionRowButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let isSelected: Bool
    let cornerRadius: CGFloat

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = NotionInteractionState(
            isPressed: configuration.isPressed,
            isSelected: isSelected,
            isHovered: isHovered && isEnabled
        )
        configuration.label
            .environment(\.notionSurfaceHovered, isHovered && isEnabled)
            .contentShape(Rectangle())
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(state.overlay)
                    .allowsHitTesting(false)
            )
            .opacity(isEnabled ? 1 : NotionTokens.Opacity.disabled)
            .onHover { isHovered = $0 }
            .animation(NotionMotion.resolved(NotionMotion.hover, reduceMotion: reduceMotion), value: state)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Card Button Style

/// Clickable card (gallery tiles, focus cards). Keeps its 1px hairline and
/// background constant and only layers the hover overlay on top — changing fill
/// *and* border at once is what made cards "flash".
public struct NotionCardButtonStyle: ButtonStyle {
    public var cornerRadius: CGFloat
    public var subtle: Bool

    public init(cornerRadius: CGFloat = NotionTokens.Radius.md, subtle: Bool = false) {
        self.cornerRadius = cornerRadius
        self.subtle = subtle
    }

    public func makeBody(configuration: Configuration) -> some View {
        NotionCardButtonBody(configuration: configuration, cornerRadius: cornerRadius, subtle: subtle)
    }
}

private struct NotionCardButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let cornerRadius: CGFloat
    let subtle: Bool

    @State private var isHovered = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let state = NotionInteractionState(
            isPressed: configuration.isPressed,
            isSelected: false,
            isHovered: isHovered && isEnabled
        )
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        configuration.label
            .environment(\.notionSurfaceHovered, isHovered && isEnabled)
            .contentShape(shape)
            .background {
                // Overlay sits *behind* the content so emblems and text are never tinted.
                shape.fill(subtle ? NotionTokens.Colors.bgSubtle : NotionTokens.Colors.bg)
                shape.fill(state.overlay)
            }
            .overlay(shape.strokeBorder(NotionTokens.Colors.border, lineWidth: 1).allowsHitTesting(false))
            .onHover { isHovered = $0 }
            .animation(NotionMotion.resolved(NotionMotion.hover, reduceMotion: reduceMotion), value: state)
    }
}
