# Badge

通用的行内标签，三种语气。

| 框架 | 实现 |
|---|---|
| React | `NotionBadge(category, status, monospaced, showsDot)`；分类与状态另有 `CategoryBadge`、`StatusBadge` |
| Vue | `NotionBadge.vue`（`dot` / `chip` / `status`） |
| Swift | `NotionBadge(_:tone:monospaced:showsDot:)`，`Tone`：`.neutral` / `.category(_)` / `.status(_)` |
| WPF | `NotionBadgeBorderStyle` + `NotionBadgeTextStyle` |

- neutral：`surface.bgSubtle` 底、1px `border.subtle`、`text.muted`，用于元数据和计数。
- category：分类底色 `bg`、文字 `text`，无边框。
- status：状态 fg / bg / border，可带前置圆点。
- 圆角 `radii.xs`，内边距 6 × 2.5。
- 调用方提供：文字、语气，可选等宽与圆点。
