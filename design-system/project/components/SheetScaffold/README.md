# SheetScaffold

Sheet 骨架：标题区、可滚动内容区、底部操作栏，三段之间用发丝线分隔。

| 框架 | 实现 |
|---|---|
| React | `NotionSheetScaffold(title, footer)` |
| Vue | `NotionSheet.vue`（`title`，`#footer`） |
| Swift | `NotionSheetScaffold(width:height:header:content:footer:)` |
| WPF | 无 |

- 默认宽 560；标题区内边距 24 / 上 20 / 下 16，内容区 24，底栏 24 × 12。
- 画布用 `surface.bg`，底栏用 `surface.bgSubtle`。
- 底栏只放一个 primary，取消用 quiet。
- 调用方提供：标题、内容区、底栏三段内容。

预览外框的 1px 边线只用来标出 Sheet 的范围，圆角与阴影由宿主（系统 Sheet 或对话框容器）提供。
