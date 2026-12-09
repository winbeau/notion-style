# Prose

长文排版容器。

| 框架 | 实现 |
|---|---|
| React · Vue | `core/css/prose-notion.css` 的 `.prose-notion` |
| Swift | `NotionProse` · `NotionProseHeading` · `NotionProseParagraph` · `NotionInlineCode` · `NotionBlockquote` |
| WPF | `NotionBodyTextStyle` · `NotionDisplayHeadingStyle` · `NotionInlineCodeTextStyle` 自行组合 |

- 衬线体，`typography.proseFontSize` / `lineHeightProse`，最大行宽 `layout.readingWidth`。
- H2 下带 `border.subtle` 发丝线；表格圆角包边、`surface.bgSubtle` 表头。
- 行内代码用 `code.inlineBg` / `code.inlineFg`；跳转闪烁与搜索高亮用 `highlight.flashBg`。
- Web 端把 Markdown 渲染结果包在 `<div class="prose-notion">` 里；代码块用 CodeBlock。
- 调用方提供：渲染好的内容。

预览用的样式是 `core/css/prose-notion.css` 的原文。
