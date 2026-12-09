# Chip

布尔筛选条件用的小标签按钮。

| 框架 | 实现 |
|---|---|
| React | `NotionChip(selected, onSelectedChange)` |
| Vue | `NotionChip.vue`（`v-model`） |
| Swift | `NotionChipButtonStyle(isActive:size:)` |
| WPF | 无 |

- 高 `layout.controlHeightXs`（26），圆角 `radii.xs` + 1，与菜单的 chip 触发器几何一致，可以排在同一行。
- 激活：`interaction.selected` 叠加、`border.strong` 边框、`text.primary` 半粗体。
- 未激活：`text.muted`，悬停叠 `interaction.hover` 并把边框换成 `border.strong`。
- 键盘聚焦：3px `interaction.focusRing` 光晕。disabled：`opacity.disabled`。
- 调用方提供：文字、可选图标、是否激活。
