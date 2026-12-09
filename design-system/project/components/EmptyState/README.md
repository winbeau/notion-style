# EmptyState

空状态：线框图标、一句话说明、可选的主操作。

| 框架 | 实现 |
|---|---|
| React | `EmptyState(icon, title, description, action)` |
| Vue | `StateTriad.vue` 的 `empty`（`empty-title`，`empty-description`，`empty-action-label`） |
| Swift | `NotionEmptyState(systemImage:title:message:actionTitle:action:)` |
| WPF | `NotionEmptyStateStyle`（用于 `HeaderedContentControl`） |

- 图标用 `text.faint`，线宽 1.5：Web 36px，桌面 28pt。
- 标题半粗体，默认文案「暂无内容」；说明用 `text.muted`，只写一句。
- 主操作可选；有的话就是这个区域唯一的 primary。
- Web 端带 `border.strong` 虚线框与半透明 `surface.bgSubtle` 底；桌面端放在已有的卡片或分栏里，不再套框。
- 调用方提供：标题，可选图标、说明与操作。
