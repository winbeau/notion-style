# 待修

上一版清单（同步自 `8f2e767`）已在分支 `fix/design-audit` 上处理。先列仍未解决或没能验证的，再逐项对照已修的。

## 仍待处理

| # | 位置 | 现状 |
|---|---|---|
| R1 | WPF `NotionControls.xaml` | 本机没有 .NET SDK，没有编译运行过。只做了静态检查（`python3 scripts/check-xaml.py`：XML 合法、浅深两套字典的键一致、62 个样式里的资源引用全部可解析）。需要在 Windows 上 `dotnet build` 并在浅色、深色下各看一遍 |
| R2 | WPF 组件覆盖 | 仍没有 Chip、下拉选择、表单分区、Sheet 骨架、数据表、PropertyRow、StatStrip、Avatar、侧栏行、文章卡 |
| R3 | CheckboxRow、Eyebrow | 只有 Swift 实现 |
| R4 | `text.faint` | 浅色在 `bg` / `bgSubtle` 上 3.28 / 3.03，深色 4.12 / 3.77，低于小字的 4.5:1。规范把它限定为占位符、计数、时间戳这类辅助信息（下限 3:1）；提到 4.5 会和 `text.muted` 并成一档，丢掉三级文字层次，所以保留 |
| R5 | `border.subtle` | 与画布 1.18（浅）/ 1.55（深），按装饰性发丝线保留。输入框靠填充色、悬停边框和焦点光晕识别；要靠边框识别的勾选框与开关轨道已改用 `border.control` |
| R6 | Swift 按钮的键盘焦点光晕 | 已通过编译与单元测试，没有在开启「键盘导航」的 macOS 上逐个截图确认 |
| R7 | React 的两种写法 | 原有的 Button、Card、Badge、CodeBlock 仍是 Tailwind 类；新增的表单与工作区组件、空态与错误态用共享样式表 `core/css/components-notion.css`。两者取同一组 token，外观一致，但实现方式有两套 |
| R8 | 链接按下态 | 整体不透明度 0.7，浅色下瞬时对比度 2.94 |
| R9 | `radii.xl` | 仍没有组件使用，作为预留档位保留 |
| R10 | Vue 套件 | 仓库里没有 Vue 工程配置；26 个 SFC 是在临时环境里用 `@vue/compiler-sfc` 与 `vue-tsc` 检查通过的（`zod` 用了类型桩） |

## 已修 · A Token 缺口与导出

| # | 处理 |
|---|---|
| A1 | 新增 `--control-height-xs / sm / md / lg`、`--duration-fast / spring`、`--ease-fast / spring` |
| A2 | Swift 生成 `glowWarm / glowCool / gridLine`、`NotionTokens.Shadow`、`Typography`、`FontSize`、`Spacing`、`Opacity`、`Motion`、`Layout.wideWidth / touchTarget` |
| A3 | `NotionCard`、`NotionToast`、开关滑块改用 `.notionShadow(NotionTokens.Shadow.*)` |
| A4 | WPF 生成 `Notion.Code.*`、`Highlight.*`、`Chart.*`、`Shadow.*`、`Glow* / GridLine`、`Radius.Xl / Pill`、`Layout.*`、`Motion.*`、`FontSize.*`、`Space.*`、`Opacity.Disabled` |
| A5 | `tokens.py` 导出完整调色板、分类色、状态色、圆角、间距、字号、动效；`notion_status_page_css()` 支持深色，圆角取 token |
| A6 | `tokens.json` 新增 `spacing`（2 / 4 / 6 / 8 / 12 / 16 / 24 / 32）与 `typography.scale`（八个字号角色，各有 Web 与桌面取值，含等宽） |
| A7 | 字号改为按角色取用：Web `body` 15，桌面 `body` 13；Swift、WPF 读 `FontSize` |
| A8 | 新增 `layout.controlHeightXs`（26）、`opacity.disabled`（0.5，四端统一）；`NotionMotion.hover` 并入 `fast`（150ms） |
| A9 | 新增 `statuses.info`；Callout 的 info 不再借用 `categories.kaggle` |
| A10 | 规范名改为 `--chart-primary / secondary`、`--color-bg-hover`、`--color-border-strong`；旧名保留为别名 |
| A11 | 删除 `motion.durationMs`，时长从 `motion.fast` 派生 |
| A12 | `radii.lg` 明确用于对话框与 Sheet；`radii.xl` 见 R9 |

## 已修 · B 组件覆盖

| # | 处理 |
|---|---|
| B1 · B5 | React 新增 21 个组件（`Controls.tsx`、`Workspace.tsx`）：输入框、多行输入、开关、勾选框、下拉、Chip、TabBar、表单分区、Sheet、Badge、Avatar、Callout、PropertyRow、StatStrip、ProgressBar、Toast、侧栏、区块标题、数据表 |
| B2 | Vue 新增 23 个 SFC（含按钮、代码块、文章卡），与 React 同名同样式；`StateTriad` 补齐三种骨架预设与图标 |
| B3 | WPF 从 8 个样式扩到 62 个：六种按钮、输入、勾选框、开关、标签页、徽章、五种状态标签、七种分类标签、三态、Callout、进度条、Toast、代码块（未编译验证，见 R1；缺口见 R2） |
| B4 | Swift 新增 `NotionCodeBlock`、`NotionArticleCard`、`NotionProse` 一组长文排版 |

## 已修 · C 文档与代码

| # | 处理 |
|---|---|
| C1 | React、Vue 的可点击卡片与文章卡悬停只叠 `interaction.hover`，不换边、不上浮，箭头光标 |
| C2 | React 按钮与卡片、Vue 组件、Element Plus 桥接、WPF 按钮都改用 `interaction.*` 叠加 |
| C3 | 图标统一为线宽 1.5，Web 36px、桌面 28pt；规范同步写明 |
| C4 | 规范改为：桌面密度下卡片与列表标题用无衬线 14pt，衬线体留给页面标题、品牌标识与长文 |
| C5 | Swift 悬停并入 150ms |
| C6 | 规范按实际取值重写：浅色 12% 底 / 32% 边，深色 15% / 35%，`neutral` 更安静 |
| C7 | 统一为 primary / quiet / ghost / icon / link（加 danger），高度 26 / 32 / 36 / 40；React 的 `secondary`、`outline` 保留为 `quiet` 的旧名 |
| C8 | 所有可聚焦控件键盘聚焦时显示 3px `interaction.focusRing`：Web 样式表、React 按钮、Swift 按钮、WPF 模板（Swift 未截图确认，见 R6） |
| C9 | 默认文案统一为简体中文，四端逐字一致 |
| C10 | `NotionInputBoxStyle` 重写模板：圆角、`bgSubtle` 填充、悬停边框、焦点边框与光晕 |
| C11 | `NotionSidebarBadge` 填充改为 `interaction.selected`，文字用 `text.primary` |
| C12 | 链接文字改为 `useApiClient.ts` |
| C13 | PARADIGM 新增 §3.9「中文文案规范」，列出全部默认文案 |

## 已修 · D 对比度

改动后重新实测。

| # | 组合 | 浅色 | 深色 |
|---|---|---|---|
| D1 | `text.muted` 在 `bg` / `bgSubtle` 上 | 4.88 / 4.52 | 6.15 / 5.62 |
| D2 | `text.faint` | 3.28 / 3.03（见 R4）；表格空态、勾选行副标题、指标补充说明改用 `text.muted` | 4.12 / 3.77 |
| D3 | `brand.link` 在 `bg` / `bgSubtle` 上 | 4.87 / 4.51 | 7.49 / 6.85 |
| D4 | `brand.primaryFg` 在 `brand.primary` / `primaryHover` 上 | 12.26 / 15.68 | 5.66 / 7.49（深色主按钮改为深色字） |
| D5 | `code.inlineFg` 在 `code.inlineBg` 上 | 4.83 | 5.94 |
| D6 · D7 | 状态 fg 在自身 bg 上 | success 6.49 · warning 4.84 · danger 5.48 · info 4.85 · neutral 4.88 | 最低 5.04（danger） |
| D8 | 分类标签文字（新增的 `text`）在自身 bg 上 | 七类 4.84–4.89 | 最低 5.02（research） |
| D9 | 分类标签文字在 `bg` 上 | 最低 5.40（life） | 最低 5.96 |
| D10 | 开关关闭态轨道、未选勾选框描边改用 `border.control` | 3.28 / 3.03 | 4.12 / 3.77 |

`text.muted`、`text.faint`、`brand.link`、`code.inlineFg`、`statuses.warning / neutral` 的色值在原色相上加深；分类的 `fg` 没动，另加一档 `text` 专门压浅底。

## 已修 · E 图表配色

新增 `themes.*.chart.categorical` 七色序列（蓝、青、红、紫、橙、玫、棕），两个主题同序；图表不再借用分类色。

| 检查 | 浅色（`#ffffff`） | 深色（`#0d1117`） |
|---|---|---|
| 明度带 | 通过 | 通过 |
| 彩度下限 | 通过 | 通过 |
| 红绿色觉障碍区分 | 通过（最差 ΔE 11.2） | 通过（最差 ΔE 10.2） |
| 正常视觉区分 | 通过（最差 ΔE 16.8） | 通过（最差 ΔE 17.1） |
| 与画布对比 | 通过（最低 3.06） | 通过（最低 3.99） |

蓝黄色觉障碍下相邻系列区分较弱（最差 ΔE 4.5 / 3.1），图表须保留图例或直接标签。`course` 在两个主题下都改为橙色，`warning` 为黄色，不再同值。
