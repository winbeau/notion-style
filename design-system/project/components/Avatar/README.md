# Avatar

首字母头像，着色取分类色。

| 框架 | 实现 |
|---|---|
| React | `NotionAvatar(name, category, size)` |
| Vue | `NotionAvatar.vue`（`name`，`category`，`size`） |
| Swift | `NotionAvatar(name:category:size:)` |
| WPF | 无 |

- 取名字首字母大写；字号为边长的 0.4，圆角为边长的 0.32。
- 文字 `categories.<id>.text`，底 `categories.<id>.bg`，默认分类 tools，默认边长 32。
- 调用方提供：名字，可选分类与边长。
