# TextField

单行文本输入。

| 框架 | 实现 |
|---|---|
| React | `NotionTextField(value, onValueChange, size, surface, monospaced, clearable, leading)` |
| Vue | `NotionTextField.vue`（`v-model`，`size`，`surface`，`monospaced`，`clearable`，`#leading`） |
| Swift | `NotionTextField(_:text:systemImage:monospaced:size:surface:isClearable:onSubmit:)` |
| WPF | `NotionInputBoxStyle`（用于 `TextBox`） |

- 边框：常态 `border.subtle`，悬停 `border.strong`，焦点 `brand.focus` 加 3px `interaction.focusRing` 光晕。
- 填充：`subtle` 用 `surface.bgSubtle`，放在白色画布上；`raised` 用 `surface.bg`，放在 `bgSubtle` 表面上。
- 占位符与前置图标用 `text.faint`。
- 高度取 `layout.controlHeightXs / Sm / Md`，圆角 `radii.sm`。
- disabled：`opacity.disabled`。
- 调用方提供：占位符、绑定文本，可选前置图标、等宽、清除按钮。
