# ArticleCard

知识库文章卡片：分类标签、衬线标题、摘要与作者页脚。

| 框架 | 实现 |
|---|---|
| React | `NotionArticleCard(item, compact, highlightQuery, onLike)` |
| Vue | `NotionArticleCard.vue`（`item`，`@like`） |
| Swift | `NotionArticleCard(_:highlight:onOpen:onToggleLike:)` · `NotionArticleCardData` |
| WPF | 无 |

- 标题用衬线体半粗体，最多两行；摘要 `text.muted`。
- 搜索命中用 `highlight.flashBg` 直接标在标题和摘要里，不另起提示条。
- 阅读时长、点赞数、评论数用等宽小字。
- 悬停：只叠 `interaction.hover`，边框与底色不变。
- 点赞是卡片内独立的点击目标；已点赞用 `statuses.danger.fg`。
- 调用方提供：标题、摘要、分类、作者、阅读分钟、日期、点赞与评论数。
