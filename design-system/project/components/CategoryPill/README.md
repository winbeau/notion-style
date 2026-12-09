# CategoryPill

七个领域分类的标签。

| 框架 | 实现 |
|---|---|
| React | `CategoryBadge`（`dot` / `chip` / `icon-chip` / `full`） |
| Vue | `NotionBadge.vue`（`category` + `dot` / `chip`） |
| Swift | `NotionCategoryPill(_:showDot:)` |
| WPF | `NotionCat<Research/…/Life>PillBorderStyle` + `…PillTextStyle` |

- chip：文字 `categories.<id>.text`（压在浅底上 ≥ 4.5:1），底 `categories.<id>.bg`，圆角 `radii.xs`，无边框。
- dot：7px 圆点取 `fg`，文字用 `text.muted`。
- 图标取 `fg`；`fg` 只做强调色，不直接当小字用。
- `course` 在两个主题下都是橙色，与黄色的 `warning` 状态区分。
- 分类的中文名、英文名、说明和图标名都在 `core/tokens.json` 的 `categories` 里，不在代码里另写。
- 调用方提供：分类 id 与变体。
