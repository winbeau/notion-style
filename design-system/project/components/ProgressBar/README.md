# ProgressBar

细进度条。

| 框架 | 实现 |
|---|---|
| React | `NotionProgressBar(value, category, status)` |
| Vue | `NotionProgressBar.vue`（`value`，`category`，`status`） |
| Swift | `NotionProgressBar(_:tint:height:)` |
| WPF | `NotionProgressBarStyle`（用于 `ProgressBar`） |

- 高 4，胶囊形；轨道 `border.subtle`，填充 `chart.primary`。
- 到 100% 自动换成 `chart.secondary`，除非指定了着色。
- 带 `role="progressbar"` 与 0–100 的当前值。
- 调用方提供：0–1 的进度，可选着色。
