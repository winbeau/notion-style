# Guidelines

提炼自 `core/specs/PARADIGM.md`、`skills/notion-style-core/SKILL.md` 与 `skills/notion-style-swift/SKILL.md`，同步自分支 `fix/design-audit`。

## 布局即引导

- 禁止在区块标题下或卡片里写「本区域是什么、怎么点」的说明性长句。
- 一个界面要两句话才能讲清按钮或标签页的作用时，改布局。
- 先后顺序用 `① → ② → ③` 步骤槽、流向箭头，或「左边输入、右边实时结果」的分栏。
- 规格、契约、参数拆成等宽键值签（`150ms · 0.985x`、`Model: CamelModel`）或对齐的边注。
- 多状态视图在同一个容器里原位切换，不渲染解释性的占位框。
- 反馈紧贴触发点：搜索命中直接高亮在卡片正文里，复制确认出现在复制按钮上。
- 桌面端优先用分栏、属性行、标签栏和带计数的区块标题。

## 加载、空、错误三态

凡是涉及网络请求或异步计算的区域都要显式实现三态，禁止留空白容器或调用 `alert()`。

| 状态 | 组件 | 要求 |
|---|---|---|
| 加载 | LoadingSkeleton | 按目标布局选 `list` / `card` / `paragraph`；带 `role="status"` 与 `aria-live="polite"` |
| 空 | EmptyState | 居中的 `text.faint` 线框图标（Web 36px / 桌面 28pt，线宽 1.5），一句话说明，可选一个主操作 |
| 错误 | ErrorState | `role="alert"`，红色警示图标，直接展示后端返回的 `detail`，带 quiet 重试按钮 |

## 交互状态

- 每个可点击的表面有四种互斥且可区分的状态：idle（透明）、hover、selected、pressed。
- 优先级：**pressed > selected > hover > idle**。
- 四态全部取 `interaction.*` 叠加层：浅色 5% / 8% / 12%，深色 8% / 12% / 16%。
- 不用同一种填充同时表示「选中」和「鼠标在这里」。
- 不用不透明的 `surface.bgHover` 做悬停：它在 `surface.bgSubtle` 上约 1.05:1，看不见。
- 卡片悬停只叠加、不换边：边框、底色、阴影与位置不变，只在内容之下叠一层 hover。四端一致。
- 行、卡片与按钮保持箭头光标，只有内联链接用手形。
- 键盘聚焦：所有可聚焦控件显示 3px `interaction.focusRing` 光晕；鼠标点击不显示。
- 禁用态统一用 `opacity.disabled`（0.5）。
- 悬停与焦点过渡 `150ms ease`（`motion.fast`，四端统一），状态切换用 `motion.spring`；开启「减弱动态效果」时全部短路。
- 只读页面 `caret-color: transparent`，只在真实输入控件里恢复光标。

## 按钮与控件尺寸

| 变体 | 用途 |
|---|---|
| primary | 一屏唯一的主操作 |
| quiet | 带发丝边的常规按钮 |
| ghost | 无边框的次要动作 |
| icon | 方形图标按钮，必须带无障碍标签 |
| link | 内联链接 |
| danger | 破坏性操作，红字，不用红底 |

| 高度 | Token | Web 尺寸名 | SwiftUI |
|---|---|---|---|
| 26 | `layout.controlHeightXs` | `xs` | `.small` |
| 32 | `layout.controlHeightSm` | `sm` | `.regular` |
| 36 | `layout.controlHeightMd` | `md` | `.large` |
| 40 | `layout.controlHeightLg` | `lg` | 仅 Web |

## 对比度底线

- `text.primary`、`text.muted` 在所有表面上 ≥ 4.5:1。
- `text.faint` 只用于占位符、计数、时间戳，≥ 3:1；必须读到的内容不用它。
- 链接、状态标签文字、分类标签文字（`categories.<id>.text`）压在各自底色上 ≥ 4.5:1。
- 要靠边框识别的控件用 `border.control`（≥ 3:1）；`border.subtle` 只做装饰性发丝线。

## 按表面选样式（Swift）


| 表面 | 样式 |
|---|---|
| 列表行、侧栏行、表格行、选项行 | `NotionRowButtonStyle(isSelected:)` |
| 可点击卡片 | `NotionCardButtonStyle()` |
| 工具栏文字操作 | `NotionGhostButtonStyle` |
| 工具栏图标 | `NotionIconButtonStyle` |
| 每屏唯一的主操作 | `NotionPrimaryButtonStyle` |
| 带边框的次要操作 | `NotionQuietButtonStyle` |
| 内联网址、文件操作 | `NotionLinkButtonStyle` |
| 自带内联按钮的行 | 在行上用 `.notionHover()`，不要再包一层 `Button` |

## 次要操作悬停才出现

- 复制、删除、打开官网这类次要操作，在行或卡片悬停时才显现。
- 用透明度隐藏，保留布局占位和无障碍树；Swift 用 `.notionRevealOnHover()`。
- 主信息与状态始终可见。
- 画廊和列表里不在每一项上重复主按钮。

## macOS 原生控件替换

扁平风格与 AppKit 默认外观冲突，下列原生控件一律换成 Kit 组件。

| 现象 | 原因 | 改用 |
|---|---|---|
| 侧栏悬停看不见 | `bgHover`（#F1F1EF）叠在 `bgSubtle`（#F7F6F3）上约 1.05:1 | `NotionRowButtonStyle` 或 `.notionHover()` 的 `interaction.*` 叠加层 |
| 悬停和选中长得一样 | 两者用了同一种填充 | `NotionInteractionState`：pressed > selected > hovered |
| 卡片悬停时闪一下 | 填充和边框同时变化 | `NotionCardButtonStyle`：边框不变，叠加层放在内容之下 |
| 卡片上的悬停层不显示 | `.background(bg)` 写在 `.notionHover()` 里面，盖住了叠加层 | 顺序改为 `content.notionHover().background(bg)` |
| 自定义 `ButtonStyle` 没有悬停 | `ButtonStyle` 不能持有 `@State` | 把 `@State isHovered` 放进私有 `View` 的 body 结构里 |
| `Menu` 出现原生边框、丢掉自定义标签或变成 `⌄ 标签 ⌄` | `.menuStyle(.borderlessButton)` 会改写标签 | `NotionMenuButton`：`.menuStyle(.button)` + `.buttonStyle(.plain)` + `.menuIndicator(.hidden)`，悬停在 `Menu` 外面跟踪 |
| `Picker` 渲染成 Aqua 弹出菜单 | `.pickerStyle(.menu)` 由 AppKit 绘制 | `NotionMenuPicker`：`NotionMenuButton` 里放内联 `Picker`，当前项仍有对勾 |
| `TextField` 有凹陷边框、蓝色焦点环，占位符改不了颜色 | `.roundedBorder` 加系统焦点效果；macOS 忽略占位符颜色 | `NotionTextField`：`.plain`、`.focusEffectDisabled()`、自绘占位符、`focusRing` 光晕 |
| `TextEditor` 画出不透明的白块或黑块 | 底层 `NSTextView` 自带背景 | `NotionTextEditor`：`.scrollContentBackground(.hidden)` 加 token 表面 |
| 勾选框和开关用了系统强调色 | `.toggleStyle(.checkbox / .switch)` | `NotionCheckboxToggleStyle` / `NotionSwitchToggleStyle` |
| `Form { }` 出现灰色分组框 | macOS 14 起默认 `.formStyle(.grouped)` | `ScrollView` + `NotionFormSection` + `NotionFormField` |
| 内容上方有灰色标题栏和分隔线 | 窗口工具栏背景与基线分隔线 | `.notionWindowChrome(title:)`；为红绿灯留出 `NotionWindowChrome.titlebarHeight`（28pt） |
| 点行尾的徽章或按钮却切换了整行 | 整行的 `Button` 吞掉了嵌套按钮 | `NotionCheckboxRow` 只包住方框和标题，操作放进 `trailing` / `detail` |
| 列表重新筛选后光标停在手形 | `NSCursor.push()` 没有在消失时配对 pop | `.notionCursor(.pointingHand)` |
| `struct MyAxis: AxisContent` 编译不过 | 自定义类型不能采纳 `AxisContent` | 工厂函数 `NotionAxis.marks()` |
| 表头和各行的列对不齐 | 每格手抄 `.frame(width:)` | 表头和行共用一个 `[NotionTableColumn]`，经 `NotionTableRowLayout` 排布 |
| 简体中文下图标渲染成文字（「格式」） | 部分 SF Symbols（`textformat`）是本地化字形 | 列图标用不本地化的符号（`doc.text`） |
| VoiceOver 把图标按钮读错（月亮读成「勿扰模式」） | 用符号名当了标签 | 图标按钮一律加 `.accessibilityLabel` 和 `.help` |

另外：

- 自定义 `ButtonStyle` 里加 `.contentShape(Rectangle())`，点在字形外也能触发。
- 字号只用 `NotionFont`（读 `typography.scale` 的桌面取值）；控件高度取 `NotionControlSize`（26 / 32 / 36）；侧栏行高 30。
- 每次界面改动在浅色和深色下各截一次图，包含悬停态。

## 中文文案

- 不写解释界面的句子。
- 空状态只写一句说明。
- 错误信息直接展示后端的 `detail`，不改写。
- 规格写成等宽键值签，不写成叙述句。
- 中文界面不加英文 eyebrow。
- 日期、数量、ID 用等宽字体。
- 分类与状态的名称取 `core/tokens.json`，不另起：

| 分类 | 科研 · 课程 · 推免 · 竞赛 · 数据 · 工具 · 日常 |
|---|---|
| 状态 | 通过 / 正常 · 提示 / 待处理 · 异常 / 拒绝 · 说明 / 信息 · 归档 / 锁定 |

- 组件的默认文案四端逐字一致，调用方可以覆盖：

| 场景 | 默认文案 |
|---|---|
| 加载中（骨架屏的无障碍标签） | 加载中 |
| 空状态标题 / 空表格 | 暂无内容 / 暂无数据 |
| 错误态标题 / 重试按钮 | 加载失败 / 重试 |
| 代码块复制按钮 | 复制 → 已复制 |
| 输入框清除按钮 | 清除 |
| 必填标记的无障碍标签 | 必填 |
| 下拉选择占位 | 请选择 |
| 开关的无障碍值 | 开 / 关 |
| 待办勾选的无障碍值 | 已完成 / 未完成 |

- 标题不加句号，按钮用动词（「重试」「新建条目」），不写「点击此处」。
- 中文与西文、数字之间留一个半角空格；标点使用全角。
