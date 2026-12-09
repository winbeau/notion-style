# StatusPill

五种通用状态的标签：圆点加文字。

| 框架 | 实现 |
|---|---|
| React | `StatusBadge(status, label, outlined)` |
| Vue | `NotionBadge.vue`（`status` 变体） |
| Swift | `NotionStatusPill(_:label:)` |
| WPF | `NotionStatus<Success/Warning/Danger/Info/Neutral>PillBorderStyle` + `…PillTextStyle` |

- 五种状态：`success` / `warning` / `danger` / `info` / `neutral`。每种是一组三元色：fg 文字与圆点、bg 底色、border 1px 边框。
- 透明度规则：浅色底 12%、边 32%；深色底 15%、边 35%；`neutral` 更安静。
- fg 压在自身 bg 上 ≥ 4.5:1。
- 同一套状态贯穿表单校验、判题结果、AI Diff 增删、系统横幅和 Callout。
- 状态必须带文字，不只靠颜色。
- 调用方提供：状态 id 与文字。
