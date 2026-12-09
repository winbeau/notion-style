# FormSection

Sheet 表单里的分组标题与「标签在上、控件在下」的表单行。

| 框架 | 实现 |
|---|---|
| React | `NotionFormSection(title)` · `NotionFormField(label, required)` |
| Vue | `NotionFormSection.vue` · `NotionFormField.vue` |
| Swift | `NotionFormSection(_:content:)` · `NotionFormField(_:isRequired:control:)` |
| WPF | 无 |

- 分组标题半粗体，下接一条 `border.subtle` 发丝线，组内行距 14。
- 表单行标签中等字重、`text.muted`；必填在标签后加 `text.faint` 的 `*`，无障碍标签「必填」。
- 桌面端用 `ScrollView` + FormSection + FormField 替换 macOS 的分组 `Form`。
- 调用方提供：分组标题、每行的标签与控件。
