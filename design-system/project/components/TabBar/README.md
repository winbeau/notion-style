# TabBar

数据库视图的标签页切换。

| 框架 | 实现 |
|---|---|
| React | `NotionTabBar(items, value, onValueChange)` |
| Vue | `NotionTabBar.vue`（`v-model`，`items`） |
| Swift | `NotionTabBar(selection:items:)`，`Item(value, title:, count:)` |
| WPF | `NotionTabItemStyle`（用于 `TabItem`） |

- 选中项：`text.primary` 半粗体，下方 2px 墨色下划线；不加选中底色。
- 未选中项：`text.muted`，悬停与按下叠 `interaction.hover` / `interaction.pressed`。
- 计数用等宽、`text.faint`。
- 左右方向键在标签之间移动，只有选中项在 Tab 顺序里。
- 用它替换分段选择器和一排实心标签，避免与主按钮抢视觉。
- 调用方提供：选项列表与当前选中值。
