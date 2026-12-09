# Callout

正文里的提示块，五种语气。

| 框架 | 实现 |
|---|---|
| React | `NotionCallout(tone, title)` |
| Vue | `NotionCallout.vue`（`tone`，`title`） |
| Swift | `NotionCallout(tone:title:systemImage:content:)`，`NotionCalloutTone` |
| WPF | `NotionCalloutBorderStyle` 与 `NotionCallout<Success/Warning/Danger/Info/Neutral>BorderStyle` |

- 五种语气一一对应 `statuses.neutral / info / success / warning / danger` 的 fg / bg / border。
- 圆角 `radii.md`，内边距 12 × 10；标题半粗体，正文用 `text.primary`。
- danger 带 `role="alert"`，其余为 `role="note"`。
- 只在确实需要提醒时用；不要用它写「本区域怎么用」。
- 调用方提供：语气、可选标题、正文。
