# ErrorState

错误态：警示图标、后端返回的错误信息、重试按钮。

| 框架 | 实现 |
|---|---|
| React | `ErrorState(title, message, onRetry, retryLabel)` |
| Vue | `StateTriad.vue` 的 `error`（`error-title`，`retry-label`，`@retry`） |
| Swift | `NotionErrorState(systemImage:title:message:retryTitle:onRetry:)` |
| WPF | `NotionErrorStateStyle`（用于 `HeaderedContentControl`） |

- 容器：1px `statuses.danger.border`，底为 `statuses.danger.bg` 的 45%，圆角 `radii.md`，带 `role="alert"`。
- 图标用 `statuses.danger.fg`；标题 `text.primary`，默认「加载失败」；信息 `text.muted`，直接展示后端的 `detail`。
- 重试用 quiet 按钮，默认文案「重试」，不用 primary。
- 不用 `alert()`，不留空白容器。
- 调用方提供：错误信息与重试回调，可选标题。
