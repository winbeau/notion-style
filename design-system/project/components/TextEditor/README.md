# TextEditor

多行文本输入，边框与焦点表现和 TextField 相同。

| 框架 | 实现 |
|---|---|
| React | `NotionTextEditor(value, onValueChange, surface, rows)` |
| Vue | `NotionTextEditor.vue`（`v-model`，`surface`，`rows`） |
| Swift | `NotionTextEditor(_:text:minHeight:fontSize:surface:)` |
| WPF | `NotionTextEditorStyle`（用于 `TextBox`） |

- 最小高度 96，圆角 `radii.md`。
- 隐藏系统文本视图自带的底色，改用 token 表面。
- 调用方提供：占位符、绑定文本，可选最小高度与表面。
