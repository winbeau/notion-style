import Charts
import SwiftUI

/// Swift Charts defaults ignore the palette: axis labels use `.secondary`, grid
/// lines use the system separator and series cycle through system blue/green/
/// orange. These helpers bind charts to the token set in both appearances.
public enum NotionChartPalette {
    /// Ordered series colours: chart primary/secondary first, then domain hues.
    public static let categorical: [Color] = [
        NotionTokens.Colors.chartPrimary,
        NotionTokens.Colors.chartSecondary,
        NotionCategory.recommend.foreground,
        NotionCategory.course.foreground,
        NotionCategory.competition.foreground,
        NotionCategory.life.foreground,
        NotionCategory.research.foreground,
    ]

    /// Muted fill for de-emphasised bars (archived, expired, "other").
    public static let muted: Color = NotionTokens.Colors.textFaint.opacity(0.45)
}

/// Token-styled axis marks: `chartGrid` hairlines (optional), `textMuted` 11pt
/// labels, no tick marks. (`AxisContent` cannot be adopted by custom types, so
/// this is a factory rather than a struct.)
///
/// ```swift
/// Chart(data) { … }
///     .chartYAxis { NotionAxis.marks(showsGrid: false) }
///     .chartXAxis { NotionAxis.marks() }
/// ```
public enum NotionAxis {
    public static func marks(showsGrid: Bool = true, showsLabels: Bool = true) -> some AxisContent {
        AxisMarks { _ in
            AxisGridLine(stroke: StrokeStyle(lineWidth: 1))
                .foregroundStyle(showsGrid ? NotionTokens.Colors.chartGrid : Color.clear)
            AxisValueLabel()
                .font(NotionFont.caption)
                .foregroundStyle(showsLabels ? NotionTokens.Colors.textMuted : Color.clear)
        }
    }
}
