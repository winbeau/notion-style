# PropertyRow

详情页里的「属性名 · 值」一行。

| 框架 | 实现 |
|---|---|
| React | `NotionPropertyRow(label, icon, labelWidth)` |
| Vue | `NotionPropertyRow.vue`（`label`，`label-width`，`#icon`） |
| Swift | `NotionPropertyRow(_:systemImage:labelWidth:value:)` |
| WPF | 无 |

- 标签列固定宽 120，`text.muted`，可带 `text.faint` 图标；值用 `text.primary`。
- 值可以是文字、标签、链接或内联菜单。
- 用属性行代替叙述句来陈述规格与约束。
- 调用方提供：标签、可选图标、值。
