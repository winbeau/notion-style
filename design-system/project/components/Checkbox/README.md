# Checkbox

勾选框与待办行。

| 框架 | 实现 |
|---|---|
| React | `NotionCheckbox(checked, onCheckedChange, label)` |
| Vue | `NotionCheckbox.vue`（`v-model`，`label`） |
| Swift | `NotionCheckboxToggleStyle` · `NotionCheckboxGlyph` · `NotionCheckboxRow(isChecked:title:subtitle:trailing:detail:)` |
| WPF | `NotionCheckBoxStyle`（用于 `CheckBox`） |

- 方框 16 × 16，圆角 `radii.xs` − 1。未选：`surface.bg` 填充、`border.control` 1.25px 描边（与表面 ≥ 3:1）；已选：`brand.link` 填充、`brand.primaryFg` 对勾。
- 键盘聚焦：方框外绕 3px `interaction.focusRing`。disabled：`opacity.disabled`。方框本身没有悬停样式。
- CheckboxRow（仅 Swift）：已完成的标题加删除线并降为 `text.muted`；整行悬停叠 `interaction.hover`。
- 行尾的徽章和按钮放在 `trailing`，标题下的文件链接放在 `detail`，它们不在勾选的点击区内。
- 调用方提供：标题、可选副标题、`trailing` 与 `detail` 内容。
