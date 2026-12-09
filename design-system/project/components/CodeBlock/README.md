# CodeBlock

代码块：语言签、文件名、复制按钮。

| 框架 | 实现 |
|---|---|
| React | `CodeBlock(code, language, title, maxHeightClass, highlightedChildren)` |
| Vue | `NotionCodeBlock.vue`（`code`，`language`，`title`） |
| Swift | `NotionCodeBlock(_:language:title:)` |
| WPF | `NotionCodeBlockBorderStyle` + `NotionCodeTextStyle` |

- 容器 `surface.bgSubtle`、1px `border.subtle`、圆角 `radii.md`；代码用等宽体。
- 复制按钮文案「复制」；成功后直接在按钮上换成「已复制」与 `statuses.success` 三元色，2 秒后复原。
- 悬停只叠 `interaction.hover`；键盘聚焦显示 3px `interaction.focusRing`。
- Web 端最大高度 440，超出滚动，滚动条用 `.scrollbar-notion`。
- 调用方提供：代码文本，可选语言与标题。
