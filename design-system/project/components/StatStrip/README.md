# StatStrip

一条带竖向分割线的指标条。

| 框架 | 实现 |
|---|---|
| React | `NotionStatStrip(items)` |
| Vue | `NotionStatStrip.vue`（`items`） |
| Swift | `NotionStatStrip(_:)` · `NotionStat(_:value:detail:tint:)` |
| WPF | 无 |

- 整条共用一个 1px `border.subtle` 外框，圆角 `radii.md`；指标之间用竖线分隔，不做成四张独立的阴影卡片。
- 标签 `text.muted`，可带 6px 着色圆点；数值等宽半粗体；补充说明 `text.faint`。
- 调用方提供：每项的标签、数值，可选补充说明与圆点颜色（分类或状态）。
