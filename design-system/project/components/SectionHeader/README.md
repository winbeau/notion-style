# SectionHeader

页面内的区块标题：衬线标题、可选计数、右侧操作。

| 框架 | 实现 |
|---|---|
| React | `NotionSectionHeader(title, count)` |
| Vue | `NotionSectionHeader.vue`（`title`，`count`，默认插槽放右侧操作） |
| Swift | `NotionSectionHeader(_:count:trailing:)` · `NotionDivider(_:)` · `NotionEyebrow(_:)` |
| WPF | `NotionSerifHeadingStyle` · `NotionDividerStyle` · `NotionEyebrowTextStyle` |

- 标题用字号角色 `title` 的衬线半粗体；计数等宽 `text.faint`；右侧放 ghost 或 icon 按钮。
- 标题只负责命名区块，下面不跟解释句。
- 分割线 1px `border.subtle`，不用系统分隔线。
- Eyebrow 是等宽大写小标签；中文界面上不加英文 eyebrow。
- 调用方提供：标题，可选计数与右侧操作。
