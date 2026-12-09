# SidebarRow

侧栏里的一行导航项。

| 框架 | 实现 |
|---|---|
| React | `NotionSidebar` · `NotionSidebarRow(label, icon, badge, selected)` |
| Vue | `NotionSidebarRow.vue`（`label`，`badge`，`selected`，`#icon`） |
| Swift | `NotionSidebarRow(_:systemImage:badge:isSelected:action:)` · `NotionSidebarBadge` · `NotionRowButtonStyle(isSelected:)` |
| WPF | 无 |

- 行高 30，圆角 `radii.sm`，图标 13px 占 18 宽。
- idle 透明；hover、selected、pressed 分别叠 `interaction.hover` / `selected` / `pressed`，在 `surface.bgSubtle` 的侧栏上三者仍能区分。
- 选中项文字与图标升为 `text.primary` 半粗体，其余为 `text.muted`；选中项带 `aria-current="page"`。
- 不要用不透明的 `surface.bgHover` 做侧栏悬停：它在 `bgSubtle` 上约 1.05:1，看不见。
- 行尾可放计数徽章（`interaction.selected` 底），或悬停才出现的次要操作。
- 键盘聚焦：3px `interaction.focusRing` 光晕。disabled：`opacity.disabled`。
- 调用方提供：标题、图标、是否选中、点击动作，可选行尾内容。
