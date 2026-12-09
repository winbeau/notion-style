# MenuPicker

单选下拉：token 样式的触发器加系统原生菜单。

| 框架 | 实现 |
|---|---|
| React | `NotionSelect(options, value, onValueChange, variant)` |
| Vue | `NotionSelect.vue`（`v-model`，`options`，`variant`） |
| Swift | `NotionMenuButton(style:size:)` · `NotionMenuPicker(selection:options:title:)`，触发器样式 `.field` / `.chip(isActive:)` / `.ghost` |
| WPF | 无 |

- field：表单里替换系统下拉框，占满宽度，`surface.bgSubtle` 填充，1px 边框，右侧上下箭头。
- chip：筛选行里用，值不是默认时表现同 selected。
- ghost：属性行与工具栏里的内联值，悬停才出现底色。
- 展开的列表交给系统：桌面端是 `NSMenu`，Web 端是盖在触发器上的透明原生 `<select>`，键盘、读屏与移动端选择器都可用。触发器没有 pressed 状态。
- 键盘聚焦：3px `interaction.focusRing` 光晕。disabled：`opacity.disabled`。
- 调用方提供：选项、当前值、每项标题。
