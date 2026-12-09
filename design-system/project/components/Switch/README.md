# Switch

开关：文字在左，胶囊开关在右。

| 框架 | 实现 |
|---|---|
| React | `NotionSwitch(checked, onCheckedChange, label)` |
| Vue | `NotionSwitch.vue`（`v-model`，`label`） |
| Swift | `NotionSwitchToggleStyle` |
| WPF | `NotionSwitchStyle`（用于 `ToggleButton`） |

- 轨道 26 × 15：关闭 `border.control`（与表面 ≥ 3:1），开启 `brand.link`；滑块 11px，`brand.primaryFg`。
- 悬停时轨道叠 `interaction.hover`；键盘聚焦时轨道外绕 3px `interaction.focusRing`。
- 切换动效用 `motion.spring`。
- disabled：`opacity.disabled`。
- 调用方提供：标签与绑定的布尔值。
