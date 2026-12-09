# ChartPalette

图表的序列配色与坐标轴样式。

| 框架 | 实现 |
|---|---|
| React · Vue | `CHART_SERIES_VARS`（`core/generated/tokens.ts`），CSS `--chart-1` … `--chart-7` |
| Swift | `NotionChartPalette.categorical` · `NotionChartPalette.muted` · `NotionAxis.marks(showsGrid:showsLabels:)` |
| WPF | `Notion.Chart.Series1.Brush` … `Series7.Brush` · `Notion.Chart.Grid.Brush` |

- 序列取 `themes.*.chart.categorical`：蓝、青、红、紫、橙、玫、棕。两个主题顺序相同，按固定顺序取用，不循环、不换序；超过 7 个系列归入「其他」。
- 两套主题各自校验过：相邻系列在红绿色觉障碍（protan / deutan）模拟下 ΔE ≥ 10，与图表底色对比 ≥ 3:1。蓝黄色觉障碍下区分较弱（最差 ΔE 3.1），所以图例或直接标签不能省。
- muted：`text.faint` 的 45%，用于归档、过期、「其他」这类弱化的柱。
- 坐标轴：`chart.grid` 1px 网格线，`text.muted` 标签，不画刻度。
- 数值与标签用文字色，不跟随序列色；多序列时保留图例。
- 图表系列色与七个分类色是两套 token：分类色表达领域，系列色只保证彼此可分。
- 调用方提供：数据与图表本身；配色与坐标轴从这里取。
