import SwiftUI

// MARK: - Columns

/// Column definition for ``NotionDataTable`` / ``NotionTableRowLayout``.
public struct NotionTableColumn: Identifiable, Hashable, Sendable {
    public enum Width: Hashable, Sendable {
        /// Exact width in points (badges, counts, dates).
        case fixed(CGFloat)
        /// Shares the remaining width with other flexible columns; never below `min`.
        case flexible(min: CGFloat)
    }

    public enum Alignment: Hashable, Sendable {
        case leading
        case center
        case trailing
    }

    public var id: String
    public var title: String
    public var systemImage: String?
    public var width: Width
    public var alignment: Alignment

    public init(
        _ title: String,
        id: String? = nil,
        systemImage: String? = nil,
        width: Width = .flexible(min: 120),
        alignment: Alignment = .leading
    ) {
        self.id = id ?? title
        self.title = title
        self.systemImage = systemImage
        self.width = width
        self.alignment = alignment
    }

    /// Resolves column widths for a row of `totalWidth` points.
    public static func resolveWidths(_ columns: [NotionTableColumn], totalWidth: CGFloat, spacing: CGFloat) -> [CGFloat] {
        guard !columns.isEmpty else { return [] }
        let gaps = spacing * CGFloat(columns.count - 1)
        let fixedTotal = columns.reduce(CGFloat(0)) { partial, column in
            if case .fixed(let w) = column.width { return partial + w }
            return partial
        }
        let flexibleColumns = columns.filter {
            if case .flexible = $0.width { return true }
            return false
        }
        let remaining = max(0, totalWidth - gaps - fixedTotal)
        let share = flexibleColumns.isEmpty ? 0 : remaining / CGFloat(flexibleColumns.count)
        return columns.map { column in
            switch column.width {
            case .fixed(let w): return w
            case .flexible(let minWidth): return max(minWidth, share)
            }
        }
    }
}

// MARK: - Row Layout

/// Lays out one subview per column so header titles and every row's cells share
/// identical x positions — without `Grid` (which cannot wrap a row in a Button)
/// or hand-copied `.frame(width:)` numbers that drift between header and rows.
///
/// Extra subviews beyond `columns.count` are ignored.
public struct NotionTableRowLayout: Layout {
    public var columns: [NotionTableColumn]
    public var spacing: CGFloat

    public init(columns: [NotionTableColumn], spacing: CGFloat = 12) {
        self.columns = columns
        self.spacing = spacing
    }

    private func minimumWidth() -> CGFloat {
        let widths = columns.map { column -> CGFloat in
            switch column.width {
            case .fixed(let w): return w
            case .flexible(let minWidth): return minWidth
            }
        }
        return widths.reduce(0, +) + spacing * CGFloat(max(0, columns.count - 1))
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = max(proposal.width ?? minimumWidth(), minimumWidth())
        let widths = NotionTableColumn.resolveWidths(columns, totalWidth: width, spacing: spacing)
        var height: CGFloat = 0
        for (index, subview) in subviews.prefix(columns.count).enumerated() {
            let size = subview.sizeThatFits(ProposedViewSize(width: widths[index], height: nil))
            height = max(height, size.height)
        }
        return CGSize(width: width, height: height)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let widths = NotionTableColumn.resolveWidths(columns, totalWidth: bounds.width, spacing: spacing)
        var x = bounds.minX
        for (index, subview) in subviews.enumerated() {
            guard index < columns.count else {
                subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY), proposal: .zero)
                continue
            }
            let columnWidth = widths[index]
            let size = subview.sizeThatFits(ProposedViewSize(width: columnWidth, height: nil))
            let cellWidth = min(size.width, columnWidth)
            let offsetX: CGFloat
            switch columns[index].alignment {
            case .leading: offsetX = 0
            case .center: offsetX = (columnWidth - cellWidth) / 2
            case .trailing: offsetX = columnWidth - cellWidth
            }
            subview.place(
                at: CGPoint(x: x + offsetX, y: bounds.midY),
                anchor: .leading,
                proposal: ProposedViewSize(width: cellWidth, height: nil)
            )
            x += columnWidth + spacing
        }
    }
}

// MARK: - Data Table

/// Notion database "Table" view: sans column headers with optional property
/// icons on `bgSubtle`, hairline row dividers, `interaction.*` hover/press on
/// whole rows, and a framed `md` container.
///
/// ```swift
/// NotionDataTable(columns: cols, rows: camps, onSelect: open) { camp in
///     Text(camp.name)                       // column 0
///     NotionBadge(camp.tier, tone: …)       // column 1
///     Text(camp.deadline).font(NotionFont.monoBody) // column 2
/// }
/// ```
public struct NotionDataTable<Rows: RandomAccessCollection, Row: View>: View where Rows.Element: Identifiable {
    public var columns: [NotionTableColumn]
    public var rows: Rows
    public var rowVerticalPadding: CGFloat
    public var emptyTitle: String
    public var onSelect: ((Rows.Element) -> Void)?
    @ViewBuilder public var row: (Rows.Element) -> Row

    public init(
        columns: [NotionTableColumn],
        rows: Rows,
        rowVerticalPadding: CGFloat = 9,
        emptyTitle: String = "No rows",
        onSelect: ((Rows.Element) -> Void)? = nil,
        @ViewBuilder row: @escaping (Rows.Element) -> Row
    ) {
        self.columns = columns
        self.rows = rows
        self.rowVerticalPadding = rowVerticalPadding
        self.emptyTitle = emptyTitle
        self.onSelect = onSelect
        self.row = row
    }

    private let horizontalPadding: CGFloat = 12

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: NotionTokens.Radius.md, style: .continuous)
        VStack(spacing: 0) {
            NotionTableRowLayout(columns: columns) {
                ForEach(columns) { column in
                    HStack(spacing: 5) {
                        if let symbol = column.systemImage {
                            Image(systemName: symbol)
                                .font(.system(size: 10.5))
                                .foregroundStyle(NotionTokens.Colors.textFaint)
                        }
                        Text(column.title)
                            .font(NotionFont.sans(12, weight: .medium))
                            .foregroundStyle(NotionTokens.Colors.textMuted)
                            .lineLimit(1)
                    }
                }
            }
            .padding(.horizontal, horizontalPadding)
            .frame(height: 32)
            .background(NotionTokens.Colors.bgSubtle)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            NotionDivider()

            if rows.isEmpty {
                Text(emptyTitle)
                    .font(NotionFont.callout)
                    .foregroundStyle(NotionTokens.Colors.textFaint)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 22)
            } else {
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, element in
                    if index > 0 {
                        NotionDivider()
                    }
                    rowView(element)
                }
            }
        }
        .background(NotionTokens.Colors.bg, in: shape)
        .clipShape(shape)
        .overlay(shape.strokeBorder(NotionTokens.Colors.border, lineWidth: 1).allowsHitTesting(false))
    }

    @ViewBuilder
    private func rowView(_ element: Rows.Element) -> some View {
        let content = NotionTableRowLayout(columns: columns) {
            row(element)
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, rowVerticalPadding)
        .frame(maxWidth: .infinity, alignment: .leading)

        if let onSelect {
            Button {
                onSelect(element)
            } label: {
                content
            }
            .buttonStyle(NotionRowButtonStyle(cornerRadius: 0))
        } else {
            content
                .notionHover(cornerRadius: 0)
        }
    }
}
