# Card

平面卡片与可点击卡片。

| 框架 | 实现 |
|---|---|
| React | `NotionCard`（`interactive` · `subtle`） |
| Vue | `NotionCard.vue`（`interactive` · `subtle` · `compact`，插槽 `meta / title / default / footer`） |
| Swift | `NotionCard(subtle:padding:)` · `NotionCardButtonStyle(cornerRadius:subtle:)` |
| WPF | `NotionCardBorderStyle` · `NotionSubtleCardBorderStyle` |

- 平面卡片：`surface.bg`（subtle 用 `surface.bgSubtle`）、1px `border.subtle`、圆角 `radii.md`、`shadow.card`，内边距 16。
- 可点击卡片：边框、底色、阴影与位置都不变，悬停与按下只在内容之下叠 `interaction.hover` / `interaction.pressed`。四端一致。
- 键盘聚焦：3px `interaction.focusRing` 光晕。disabled：`opacity.disabled`。
- 卡片保持箭头光标；画廊里不在每张卡片上重复主按钮。
- 调用方提供：卡片内容。
