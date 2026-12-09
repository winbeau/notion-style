# Button

主操作、次要操作与内联链接的五种按钮样式，四端同名同值。

| 框架 | 实现 |
|---|---|
| React | `NotionButton`，变体 `primary / quiet / ghost / link / danger / success`（`secondary`、`outline` 是 `quiet` 的旧名），尺寸 `xs / sm / md / lg / icon` |
| Vue | `NotionButton.vue`，`variant`：`primary / quiet / ghost / icon / link`，`size`：`xs / sm / md / lg`，`danger` |
| Swift | `NotionPrimaryButtonStyle` · `NotionQuietButtonStyle` · `NotionGhostButtonStyle` · `NotionIconButtonStyle` · `NotionLinkButtonStyle`，尺寸 `NotionControlSize`（`.small` 26 / `.regular` 32 / `.large` 36），`isDestructive` |
| WPF | `NotionPrimaryButtonStyle` · `NotionQuietButtonStyle` · `NotionDangerButtonStyle` · `NotionGhostButtonStyle` · `NotionIconButtonStyle` · `NotionLinkButtonStyle` |

- 一屏只放一个 primary；其余用 quiet、ghost、icon、link。
- 高度阶梯取 `layout.controlHeightXs / Sm / Md / Lg`（26 / 32 / 36 / 40）；lg 只在 Web 落地页使用。
- primary：`brand.primary` 填充，悬停与按下换 `brand.primaryHover`，按下缩到 0.985。
- quiet、ghost、icon：底色不变，状态用 `interaction.*` 叠加；quiet 悬停时边框由 `border.subtle` 换 `border.strong`。
- ghost 的 `isActive` 对应 selected；icon 按钮必须带无障碍标签与提示。
- link：`brand.link`，悬停才出现下划线，手形光标只给链接。
- 键盘聚焦：3px `interaction.focusRing` 光晕，鼠标点击不显示。
- disabled：整体不透明度 `opacity.disabled`（0.5）。
- danger 用红字，不用红底。
- 调用方提供：文字或图标、尺寸、是否 danger。
