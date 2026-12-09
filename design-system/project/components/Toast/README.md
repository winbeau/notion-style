# Toast

右下角的短暂确认提示。

| 框架 | 实现 |
|---|---|
| React | `NotionToast(message, status)` |
| Vue | `NotionToast.vue`（`message`，`status`） |
| Swift | `NotionToast(_:status:)` |
| WPF | `NotionToastBorderStyle` |

- `surface.bgElevated` 底、1px `border.subtle`、圆角 `radii.md`、`shadow.panel`。
- 左侧 7px 状态圆点取 `statuses.*.fg`；文字中等字重、`text.primary`。
- 一句话说完结果，不放按钮。带 `role="status"`。
- 调用方提供：消息与状态（默认 success）。
