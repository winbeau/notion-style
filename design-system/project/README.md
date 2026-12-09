# Notion-Style

跨框架的 Notion 风格设计范式。一份 `core/tokens.json` 编译出 React、Vue、SwiftUI、WPF、FastAPI 五端的设计底座，另含 LaTeX 排版套件。

| | |
|---|---|
| 仓库 | [github.com/winbeau/notion-style](https://github.com/winbeau/notion-style) |
| 同步 | 分支 `fix/design-audit` · 2026-12-09 |
| 生成 | 仓库 `design-system/`：依次运行 `build_tokens.py`、`build_site.py`，产物在 `design-system/project/` |
| 事实源 | `core/tokens.json`，改完运行 `node scripts/build-tokens.mjs` |
| 框架 | React-TS · Vue-TS · Swift（SwiftUI / AppKit）· C#（WPF）· FastAPI |

这里是仓库的可浏览镜像。取值只在仓库里改，再用 `design-system/` 下的脚本重新生成。

## 两套主题

| | 浅色 · Warm Editorial Paper | 深色 · Neutral Developer Dark |
|---|---|---|
| 画布 `surface.bg` | `#ffffff` | `#0d1117` |
| 次级表面 `surface.bgSubtle` | `#f7f6f3` | `#161b22` |
| 正文 `text.primary` | `#37352f` | `#e6edf3` |
| 边框 `border.subtle` | `#edece9` | `#30363d` |
| 主操作 `brand.primary` | `#37352f` | `#388bfd` |

不用霓虹紫蓝渐变。平面卡片靠 1px 实体边框加 `shadow.card`，`shadow.panel` 与 `shadow.dialog` 只给浮层和对话框。

## 布局即引导

用空间排布传递操作路径，不写解释界面的句子。

| 要表达的 | 用 | 不用 |
|---|---|---|
| 多步操作的先后 | `① → ② → ③` 步骤槽、左控右显分栏 | 标题下的说明段落 |
| 规格与约束 | 等宽键值签：`720px · 1.75lh` | 叙述句 |
| 多种数据状态 | 同一容器里原位切换列表、骨架、空、错误 | 另起的占位提示框 |
| 操作反馈 | 紧贴触发它的控件 | 脱离上下文的横幅 |

## 使用

- **表面与文字**：`surface.bg` 是画布，`surface.bgSubtle` 是侧栏、表头、输入框底，`surface.bgElevated` 是浮层。正文 `text.primary`，次要 `text.muted`；`text.faint` 只给占位符、计数、时间戳。
- **交互状态**：hover、selected、pressed 用 `interaction.*` 叠加在所在表面上，不用不透明的 `surface.bgHover`。键盘聚焦一律是 3px `interaction.focusRing` 光晕，输入框同时把边框换成 `brand.focus`。禁用态用 `opacity.disabled`。
- **语义色**：五个状态各有 fg / bg / border 三元色；七个分类各有 fg（圆点、图标）/ text（标签文字）/ bg（浅底）。状态必须带文字。图表用单独的 `chart.categorical` 七色序列。
- **字体**：界面用 `typography.sans`；品牌标识、区块标题与长文用 `typography.serif`（长文 16px / 1.75，行宽 720）；代码、日期、数量、ID 用 `typography.mono`。
- **字号与间距**：字号按 `typography.scale` 的八个角色取用，每个角色有 Web 与桌面两个取值（`body` 15 / 13）；间距取 `spacing` 阶梯。见 TypeScale 与 MotionLayout。
- **圆角**：`radii.xs` 4 给标签与勾选框，`radii.sm` 6 给按钮、输入框与行，`radii.md` 8 给卡片与表格。换档位时改 `radii.sm / md / lg` 为 `presets` 里的一组。
- **动效**：悬停与焦点 `motion.fast`，抽屉与浮层 `motion.spring`；必须响应 `prefers-reduced-motion`。
- **按钮**：一屏一个 primary。四端共用 primary / quiet / ghost / icon / link 五种变体与 26 / 32 / 36 / 40 的高度阶梯。

## 预览的写法

- 每张预览左右（或上下）各渲染一次，分别在 `data-theme="light"` 与 `data-theme="dark"` 下。
- 预览直接使用仓库的 Web 组件样式表 `core/css/components-notion.css`（React 与 Vue 组件输出的就是这些 `.ns-*` 类），原文并入 `components/bundle.css`。
- 颜色只引用仓库 `core/generated/tokens.css` 的变量名（`--color-bg`、`--interaction-hover`、`--cat-research` 等）；`bundle.css` 开头的桥接段把这些名字指到本页 `tokens.json` 生成的变量上。
- 预览按 Web 密度绘制；桌面密度（SwiftUI、WPF）只是字号取另一列，见 TypeScale。
- 状态格里的「—」表示这个状态对该组件不适用。

## 图标

- React 组件用 `lucide-react` 0.468.0，预览里的图标路径取自仓库 `node_modules` 中的同一版本；Vue 套件把用到的 13 个图标内联在 `components/icons.ts`。
- Swift 组件用 SF Symbols，不能随页面分发；预览里用外形最接近的 lucide 图标代替。
- 分类图标名在 `core/tokens.json` 的 `categories.<id>.icon`。

## 未收录

- `NotionWindowChrome`、`.notionSurface`、`NotionFlowLayout`：窗口与布局行为，没有可静态呈现的外观。
- `core/css/scrollbar-notion.css`：滚动条样式。
- `frameworks/latex`：XeLaTeX 排版套件。
- `NotionAPIClient` 与 FastAPI 的通信契约：见仓库 `core/specs/PARADIGM.md` §3.2。
