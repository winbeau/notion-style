import SwiftUI

// MARK: - Typography (core/tokens.json → typography, desktop scale)

/// Three-family type system on Apple platforms:
/// - **Editorial serif** (`design: .serif`, New York + Songti fallback): page titles, section titles.
/// - **UI sans** (SF Pro + PingFang SC): controls, rows, body copy.
/// - **Mono** (SF Mono): dates, counts, IDs, URLs, eyebrows.
///
/// Use the named scale (`NotionFont.body`, `.title`, …) instead of ad-hoc
/// `.system(size:)` calls so a screen never drifts into 11 / 11.5 / 12 / 12.5 /
/// 13 / 13.5 / 14 / 15pt soup.
public enum NotionFont {
    public static func serif(_ size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }

    public static func sans(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    public static func mono(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }

    // Sizes come from `typography.scale.*.desktop` (NotionTokens.FontSize).

    /// 30pt serif bold — one per page.
    public static let display = serif(NotionTokens.FontSize.display, weight: .bold)
    /// 19pt serif semibold — section headings inside a page.
    public static let title = serif(NotionTokens.FontSize.title, weight: .semibold)
    /// 14pt sans semibold — card titles, primary row text (desktop density keeps
    /// card titles sans; serif is reserved for page and section titles).
    public static let headline = sans(NotionTokens.FontSize.headline, weight: .semibold)
    /// 13pt sans — default body / property values.
    public static let body = sans(NotionTokens.FontSize.body)
    /// 12.5pt sans medium — controls (buttons, menus, inputs).
    public static let control = sans(NotionTokens.FontSize.control, weight: .medium)
    /// 12pt sans — secondary lines, notes.
    public static let callout = sans(NotionTokens.FontSize.callout)
    /// 11pt sans — tertiary meta.
    public static let caption = sans(NotionTokens.FontSize.caption)
    /// 12pt mono — dates, URLs, emails.
    public static let monoBody = mono(NotionTokens.FontSize.mono)
    /// 11pt mono medium — counts, tabular figures.
    public static let monoCaption = mono(NotionTokens.FontSize.caption, weight: .medium)
}

// MARK: - Divider

/// 1px hairline in `border`. Prefer this over `Divider()`, whose colour is the
/// system separator (cool grey in light mode, too bright in dark mode).
public struct NotionDivider: View {
    public var axis: Axis

    public init(_ axis: Axis = .horizontal) {
        self.axis = axis
    }

    public var body: some View {
        Rectangle()
            .fill(NotionTokens.Colors.border)
            .frame(width: axis == .vertical ? 1 : nil, height: axis == .horizontal ? 1 : nil)
            .accessibilityHidden(true)
    }
}

// MARK: - Section Header

/// Page section heading: serif title, optional mono count, trailing actions.
/// Replaces the "ENGLISH EYEBROW + 中文标题 + explanatory sentence" stack — the
/// heading names the block; the block itself shows what to do.
public struct NotionSectionHeader<Trailing: View>: View {
    public var title: String
    public var count: String?
    @ViewBuilder public var trailing: Trailing

    public init(_ title: String, count: String? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.count = count
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(NotionFont.title)
                .foregroundStyle(NotionTokens.Colors.text)
                .accessibilityAddTraits(.isHeader)
            if let count {
                Text(count)
                    .font(NotionFont.monoCaption)
                    .foregroundStyle(NotionTokens.Colors.textFaint)
            }
            Spacer(minLength: 8)
            trailing
        }
    }
}

public extension NotionSectionHeader where Trailing == EmptyView {
    init(_ title: String, count: String? = nil) {
        self.init(title, count: count) { EmptyView() }
    }
}

// MARK: - Progress Bar

/// 4–5pt pill track (`border`) with a token fill. Switches to `chartSecondary`
/// automatically at 100% unless a tint is forced.
public struct NotionProgressBar: View {
    public var progress: Double
    public var tint: Color?
    public var height: CGFloat

    public init(_ progress: Double, tint: Color? = nil, height: CGFloat = 4) {
        self.progress = progress
        self.tint = tint
        self.height = height
    }

    var clamped: Double { max(0, min(1, progress.isFinite ? progress : 0)) }

    public var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(NotionTokens.Colors.border)
                Capsule(style: .continuous)
                    .fill(tint ?? (clamped >= 1 ? NotionTokens.Colors.chartSecondary : NotionTokens.Colors.chartPrimary))
                    .frame(width: clamped * geo.size.width)
            }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityValue("\(Int((clamped * 100).rounded()))%")
    }
}

// MARK: - Badge

/// General-purpose inline tag. One component instead of hand-rolled capsules:
/// - `.neutral` — `bgSubtle` fill + hairline (metadata, counts)
/// - `.category(_)` — domain tint, no border (Notion multi-select tags)
/// - `.status(_)` — status triad fill + border, optional leading dot
public struct NotionBadge: View {
    public enum Tone: Equatable, Sendable {
        case neutral
        case category(NotionCategory)
        case status(NotionStatus)
    }

    public var text: String
    public var tone: Tone
    public var monospaced: Bool
    public var showsDot: Bool

    public init(_ text: String, tone: Tone = .neutral, monospaced: Bool = false, showsDot: Bool = false) {
        self.text = text
        self.tone = tone
        self.monospaced = monospaced
        self.showsDot = showsDot
    }

    private var foreground: Color {
        switch tone {
        case .neutral: return NotionTokens.Colors.textMuted
        case .category(let c): return c.foreground
        case .status(let s): return s.foreground
        }
    }

    private var background: Color {
        switch tone {
        case .neutral: return NotionTokens.Colors.bgSubtle
        case .category(let c): return c.tintBackground
        case .status(let s): return s.background
        }
    }

    private var stroke: Color? {
        switch tone {
        case .neutral: return NotionTokens.Colors.border
        case .category: return nil
        case .status(let s): return s.border
        }
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: NotionTokens.Radius.xs, style: .continuous)
        HStack(spacing: 5) {
            if showsDot {
                Circle()
                    .fill(foreground)
                    .frame(width: 5.5, height: 5.5)
            }
            Text(text)
                .font(monospaced ? NotionFont.mono(11, weight: .medium) : NotionFont.sans(11.5, weight: .medium))
                .lineLimit(1)
                .fixedSize()
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 2.5)
        .foregroundStyle(foreground)
        .background(background, in: shape)
        .overlay {
            if let stroke {
                shape.strokeBorder(stroke, lineWidth: 1).allowsHitTesting(false)
            }
        }
    }
}

// MARK: - Stat Strip

/// One metric in a ``NotionStatStrip``.
public struct NotionStat: Identifiable, Sendable {
    public var id: String { label }
    public var label: String
    public var value: String
    public var detail: String?
    public var tint: Color?

    public init(_ label: String, value: String, detail: String? = nil, tint: Color? = nil) {
        self.label = label
        self.value = value
        self.detail = detail
        self.tint = tint
    }
}

/// KPI row as a single hairline-framed strip with vertical dividers — the
/// Notion-dashboard alternative to four separately shadowed KPI cards
/// (card-in-card noise). Optional trailing slot for a progress meter.
public struct NotionStatStrip: View {
    public var stats: [NotionStat]

    public init(_ stats: [NotionStat]) {
        self.stats = stats
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(stats.enumerated()), id: \.element.id) { index, stat in
                if index > 0 {
                    NotionDivider(.vertical)
                }
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        if let tint = stat.tint {
                            Circle().fill(tint).frame(width: 6, height: 6)
                        }
                        Text(stat.label)
                            .font(NotionFont.callout)
                            .foregroundStyle(NotionTokens.Colors.textMuted)
                            .lineLimit(1)
                    }
                    Text(stat.value)
                        .font(NotionFont.mono(24, weight: .semibold))
                        .foregroundStyle(NotionTokens.Colors.text)
                        .monospacedDigit()
                    if let detail = stat.detail {
                        Text(detail)
                            .font(NotionFont.caption)
                            .foregroundStyle(NotionTokens.Colors.textMuted)
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .background(NotionTokens.Colors.bg, in: RoundedRectangle(cornerRadius: NotionTokens.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: NotionTokens.Radius.md, style: .continuous)
                .strokeBorder(NotionTokens.Colors.border, lineWidth: 1)
                .allowsHitTesting(false)
        )
    }
}

// MARK: - Toast

/// Transient confirmation pill (bottom-trailing). Elevated surface, hairline and
/// the token `panel` shadow — dark mode gets a deeper shadow instead of the
/// invisible 0.08 black used by ad-hoc toasts.
public struct NotionToast: View {
    public var message: String
    public var status: NotionStatus

    public init(_ message: String, status: NotionStatus = .success) {
        self.message = message
        self.status = status
    }

    public var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(status.foreground)
                .frame(width: 7, height: 7)
            Text(message)
                .font(NotionFont.sans(12.5, weight: .medium))
                .foregroundStyle(NotionTokens.Colors.text)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(NotionTokens.Colors.bgElevated, in: RoundedRectangle(cornerRadius: NotionTokens.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: NotionTokens.Radius.md, style: .continuous)
                .strokeBorder(NotionTokens.Colors.border, lineWidth: 1)
        )
        .notionShadow(NotionTokens.Shadow.panel)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.updatesFrequently)
    }
}

// MARK: - Form

/// Label-above-control form row for sheets. `isRequired` adds a faint `*`.
/// Replaces `Form { }.formStyle(.grouped)`, whose inset grey groups, trailing
/// labels and system separators read as System Settings, not as a document.
public struct NotionFormField<Control: View>: View {
    public var label: String
    public var isRequired: Bool
    @ViewBuilder public var control: Control

    public init(_ label: String, isRequired: Bool = false, @ViewBuilder control: () -> Control) {
        self.label = label
        self.isRequired = isRequired
        self.control = control()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 2) {
                Text(label)
                    .font(NotionFont.sans(12, weight: .medium))
                    .foregroundStyle(NotionTokens.Colors.textMuted)
                if isRequired {
                    Text("*")
                        .font(NotionFont.sans(12, weight: .medium))
                        .foregroundStyle(NotionTokens.Colors.textFaint)
                        .accessibilityLabel("必填")
                }
            }
            control
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Group heading inside a sheet form: 13pt sans semibold + hairline.
public struct NotionFormSection<Content: View>: View {
    public var title: String
    @ViewBuilder public var content: Content

    public init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(NotionFont.sans(13, weight: .semibold))
                    .foregroundStyle(NotionTokens.Colors.text)
                    .accessibilityAddTraits(.isHeader)
                NotionDivider()
            }
            content
        }
    }
}

/// Sheet chrome: header / scrolling body / footer separated by hairlines on the
/// `bg` canvas. The footer uses `bgSubtle` so the action bar reads as a document
/// footer rather than a grey macOS dialog button row.
public struct NotionSheetScaffold<Header: View, Content: View, Footer: View>: View {
    public var width: CGFloat
    public var height: CGFloat?
    @ViewBuilder public var header: Header
    @ViewBuilder public var content: Content
    @ViewBuilder public var footer: Footer

    public init(
        width: CGFloat = 560,
        height: CGFloat? = nil,
        @ViewBuilder header: () -> Header,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.width = width
        self.height = height
        self.header = header()
        self.content = content()
        self.footer = footer()
    }

    public var body: some View {
        VStack(spacing: 0) {
            header
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            NotionDivider()
            ScrollView {
                content
                    .padding(24)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollIndicators(.automatic)
            NotionDivider()
            HStack(spacing: 8) {
                footer
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(NotionTokens.Colors.bgSubtle)
        }
        .frame(width: width, height: height)
        .background(NotionTokens.Colors.bg)
    }
}

// MARK: - Flow Layout

/// Wrapping row layout for tag/badge clusters (multi-select values, focus tags).
public struct NotionFlowLayout: Layout {
    public var spacing: CGFloat
    public var lineSpacing: CGFloat

    public init(spacing: CGFloat = 6, lineSpacing: CGFloat = 6) {
        self.spacing = spacing
        self.lineSpacing = lineSpacing
    }

    private func rows(for maxWidth: CGFloat, subviews: Subviews) -> [[(index: Int, size: CGSize)]] {
        var rows: [[(index: Int, size: CGSize)]] = [[]]
        var x: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                rows.append([])
                x = 0
            }
            rows[rows.count - 1].append((index, size))
            x += size.width + spacing
        }
        return rows
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        let rows = rows(for: maxWidth, subviews: subviews)
        var width: CGFloat = 0
        var height: CGFloat = 0
        for (rowIndex, row) in rows.enumerated() where !row.isEmpty {
            let rowWidth = row.reduce(CGFloat(0)) { $0 + $1.size.width } + spacing * CGFloat(row.count - 1)
            width = max(width, rowWidth)
            height += (row.map(\.size.height).max() ?? 0) + (rowIndex > 0 ? lineSpacing : 0)
        }
        return CGSize(width: proposal.width ?? width, height: height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(for: bounds.width, subviews: subviews) where !row.isEmpty {
            let rowHeight = row.map(\.size.height).max() ?? 0
            var x = bounds.minX
            for item in row {
                subviews[item.index].place(
                    at: CGPoint(x: x, y: y + (rowHeight - item.size.height) / 2),
                    proposal: ProposedViewSize(item.size)
                )
                x += item.size.width + spacing
            }
            y += rowHeight + lineSpacing
        }
    }
}
