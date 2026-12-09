# Tokens

`core/tokens.json` 的原样对照，同步自分支 `fix/design-audit`（2026-12-09）。取值只在 `core/tokens.json` 里改，改完运行 `pnpm tokens:build`，再运行 `design-system/` 下的三个脚本。

## themes

### surface · 表面

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `bg` | `#ffffff` | `#0d1117` | `--color-bg` |
| `bgSubtle` | `#f7f6f3` | `#161b22` | `--color-bg-subtle` |
| `bgHover` | `#f1f1ef` | `#1c2128` | `--color-bg-hover` |
| `bgElevated` | `#ffffff` | `#21262d` | `--color-bg-elevated` |
| `glowWarm` | `rgba(217, 115, 13, 0.06)` | `rgba(210, 153, 34, 0.08)` | `--brand-panel-glow-warm` |
| `glowCool` | `rgba(11, 110, 153, 0.05)` | `rgba(56, 139, 253, 0.08)` | `--brand-panel-glow-cool` |
| `gridLine` | `rgba(55, 53, 47, 0.06)` | `rgba(230, 237, 243, 0.05)` | `--brand-panel-grid` |

### text · 文字

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `primary` | `#37352f` | `#e6edf3` | `--color-text` |
| `muted` | `#72716e` | `#8b949e` | `--color-text-muted` |
| `faint` | `#8f8e8b` | `#6e7681` | `--color-text-faint` |

### border · 边框

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `subtle` | `#edece9` | `#30363d` | `--color-border` |
| `strong` | `#dcdad4` | `#444c56` | `--color-border-strong` |
| `control` | `#8f8e8b` | `#6e7681` | `--color-border-control` |

`subtle`、`strong` 是装饰性发丝线；`control` 用于要靠边框本身被识别的控件，与相邻表面 ≥ 3:1。旧名 `--line-strong` 是 `--color-border-strong` 的别名。

### brand · 品牌与焦点

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `primary` | `#37352f` | `#388bfd` | `--color-primary` |
| `primaryHover` | `#25231f` | `#58a6ff` | `--color-primary-hover` |
| `primaryFg` | `#ffffff` | `#0d1117` | `--color-primary-fg` |
| `link` | `#0172cf` | `#58a6ff` | `--color-link` |
| `focus` | `#2383e2` | `#388bfd` | `--color-focus` |

### code · 行内代码

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `inlineBg` | `rgba(135, 131, 120, 0.15)` | `rgba(110, 118, 129, 0.22)` | `--code-inline-bg` |
| `inlineFg` | `#c12d35` | `#ff7b72` | `--code-inline-fg` |

### highlight · 高亮

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `flashBg` | `rgba(255, 213, 79, 0.45)` | `rgba(210, 153, 34, 0.35)` | `--highlight-flash-bg` |

### interaction · 交互叠加层

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `hover` | `rgba(55, 53, 47, 0.05)` | `rgba(177, 186, 196, 0.08)` | `--interaction-hover` |
| `selected` | `rgba(55, 53, 47, 0.08)` | `rgba(177, 186, 196, 0.12)` | `--interaction-selected` |
| `pressed` | `rgba(55, 53, 47, 0.12)` | `rgba(177, 186, 196, 0.16)` | `--interaction-pressed` |
| `focusRing` | `rgba(35, 131, 226, 0.28)` | `rgba(56, 139, 253, 0.35)` | `--focus-ring` |

hover、selected、pressed、focusRing 都是半透明色，必须叠在某个表面上才有意义；叠加效果见 InteractionOverlay 预览。

### chart · 图表

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `primary` | `#2383e2` | `#52a0f8` | `--chart-primary` |
| `secondary` | `#2fa492` | `#3fb950` | `--chart-secondary` |
| `grid` | `#edece9` | `#30363d` | `--chart-grid` |
| `categorical[0]` | `#2383e2` | `#52a0f8` | `--chart-1` |
| `categorical[1]` | `#2fa492` | `#3fb950` | `--chart-2` |
| `categorical[2]` | `#e03e3e` | `#d9312f` | `--chart-3` |
| `categorical[3]` | `#9065b0` | `#b080f2` | `--chart-4` |
| `categorical[4]` | `#d9730d` | `#e57e32` | `--chart-5` |
| `categorical[5]` | `#b8405e` | `#e86aac` | `--chart-6` |
| `categorical[6]` | `#be8947` | `#c5924b` | `--chart-7` |

`categorical` 是分类图表的 7 色序列（蓝、青、红、紫、橙、玫、棕），两个主题顺序相同；按固定顺序取用，不循环。旧名 `--chart-blue`、`--chart-teal` 是 `--chart-primary`、`--chart-secondary` 的别名。

### shadow · 阴影

| key | 浅色 | 深色 | CSS 变量 |
|---|---|---|---|
| `card` | `0 1px 2px rgba(0, 0, 0, 0.04)` | `0 1px 3px rgba(0, 0, 0, 0.32), 0 0 0 1px rgba(255, 255, 255, 0.04)` | `--shadow-card` |
| `panel` | `0 8px 24px rgba(55, 53, 47, 0.06)` | `0 8px 24px rgba(0, 0, 0, 0.42)` | `--shadow-panel` |
| `dialog` | `0 14px 40px rgba(55, 53, 47, 0.12)` | `0 16px 48px rgba(0, 0, 0, 0.56)` | `--shadow-dialog` |

## categories

| id | label | labelEn | desc | icon | 浅色 fg | 浅色 text | 浅色 bg | 深色 fg | 深色 text | 深色 bg |
|---|---|---|---|---|---|---|---|---|---|---|
| `research` | 科研 | Research | 论文阅读 · Idea 探索 · 实验复现 | `Microscope` | `#e03e3e` | `#c72129` | `rgba(224, 62, 62, 0.12)` | `#f85149` | `#fd564d` | `rgba(248, 81, 73, 0.16)` |
| `course` | 课程 | Course | 选课指南 · 课堂笔记 · 考核要点 | `BookOpen` | `#d9730d` | `#a25404` | `rgba(217, 115, 13, 0.12)` | `#f0883e` | `#f0883e` | `rgba(240, 136, 62, 0.16)` |
| `recommend` | 推免 | Admission | 夏令营 · 预推免 · 导师沟通 | `GraduationCap` | `#9065b0` | `#80569f` | `rgba(144, 101, 176, 0.12)` | `#bc8cff` | `#bc8cff` | `rgba(188, 140, 255, 0.16)` |
| `competition` | 竞赛 | Contest | ACM · 数学建模 · 机器人赛 | `Trophy` | `#b8405e` | `#b23a59` | `rgba(184, 64, 94, 0.12)` | `#f778ba` | `#f778ba` | `rgba(247, 120, 186, 0.16)` |
| `kaggle` | 数据 | Data & AI | 特征工程 · 评测榜单 · 训练流水线 | `BarChart3` | `#0b6e99` | `#096d98` | `rgba(11, 110, 153, 0.12)` | `#58a6ff` | `#58a6ff` | `rgba(88, 166, 255, 0.16)` |
| `tools` | 工具 | Tooling | Linux · Git · CLI · 自动化工作流 | `Wrench` | `#0f7b6c` | `#037365` | `rgba(15, 123, 108, 0.12)` | `#3fb950` | `#3fb950` | `rgba(63, 185, 80, 0.16)` |
| `life` | 日常 | Notes | 团队周记 · 经验沉淀 · 随笔记录 | `Coffee` | `#b5926a` | `#85643e` | `rgba(181, 146, 106, 0.12)` | `#d4a76a` | `#d4a76a` | `rgba(212, 167, 106, 0.16)` |

CSS 变量：强调色 `--cat-<id>`（圆点、图标），标签文字 `--cat-<id>-text`（压在浅底上 ≥ 4.5:1），标签底色 `--tag-<id>-bg`。

## statuses

| id | label | 浅色 fg | 浅色 bg | 浅色 border | 深色 fg | 深色 bg | 深色 border |
|---|---|---|---|---|---|---|---|
| `success` | 通过 / 正常 | `#0f5e54` | `rgba(15, 123, 108, 0.12)` | `rgba(15, 123, 108, 0.32)` | `#3fb950` | `rgba(63, 185, 80, 0.15)` | `rgba(63, 185, 80, 0.35)` |
| `warning` | 提示 / 待处理 | `#876706` | `rgba(223, 171, 1, 0.12)` | `rgba(223, 171, 1, 0.32)` | `#d29922` | `rgba(210, 153, 34, 0.15)` | `rgba(210, 153, 34, 0.35)` |
| `danger` | 异常 / 拒绝 | `#b91c1c` | `rgba(224, 62, 62, 0.12)` | `rgba(224, 62, 62, 0.32)` | `#fc554c` | `rgba(248, 81, 73, 0.15)` | `rgba(248, 81, 73, 0.35)` |
| `info` | 说明 / 信息 | `#096d98` | `rgba(11, 110, 153, 0.12)` | `rgba(11, 110, 153, 0.32)` | `#58a6ff` | `rgba(88, 166, 255, 0.15)` | `rgba(88, 166, 255, 0.35)` |
| `neutral` | 归档 / 锁定 | `#6c6b68` | `rgba(155, 154, 151, 0.10)` | `rgba(155, 154, 151, 0.28)` | `#8b949e` | `rgba(110, 118, 129, 0.12)` | `rgba(110, 118, 129, 0.30)` |

CSS 变量：`--status-<id>-fg`、`--status-<id>-bg`、`--status-<id>-border`。

## typography

| key | 值 | CSS 变量 |
|---|---|---|
| `sans` | `'Inter Tight', 'Geist', 'PingFang SC', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif` | `--font-sans` |
| `serif` | `'Source Serif 4', 'Noto Serif SC', Georgia, 'Songti SC', serif` | `--font-serif` |
| `mono` | `'JetBrains Mono', 'SF Mono', Menlo, Consolas, monospace` | `--font-mono` |
| `uiFontSize` | `15px` | `--ui-font-size` |
| `proseFontSize` | `16px` | `--prose-font-size` |
| `lineHeightUi` | `1.5` | `--line-height-ui` |
| `lineHeightProse` | `1.75` | `--line-height-prose` |

### scale · 字号角色

| 角色 | Web | 桌面 | CSS 变量 | 用途 |
|---|---|---|---|---|
| `display` | `32` | `30` | `--font-size-display` | 页面大标题、品牌标识。 |
| `title` | `24` | `19` | `--font-size-title` | 区块标题、Sheet 标题。 |
| `headline` | `18` | `14` | `--font-size-headline` | 卡片与列表标题、三态标题。 |
| `body` | `15` | `13` | `--font-size-body` | 正文、输入框文字、表格单元格。 |
| `control` | `14` | `12.5` | `--font-size-control` | 按钮、标签页、菜单项。 |
| `callout` | `13` | `12` | `--font-size-callout` | 说明文字、表头、次要信息。 |
| `caption` | `12` | `11` | `--font-size-caption` | 徽章、标签、计数、时间戳。 |
| `mono` | `13` | `12` | `--font-size-mono` | 代码、快捷键、ID、元数据。 |

容器加 `data-density="desktop"` 后，`--font-size-*` 取桌面一列。Swift 为 `NotionTokens.FontSize`，WPF 为 `Notion.FontSize.*`（均为桌面取值）。

## spacing

| key | 值 | CSS 变量 |
|---|---|---|
| `xxs` | `2` | `--space-xxs` |
| `xs` | `4` | `--space-xs` |
| `sm` | `6` | `--space-sm` |
| `md` | `8` | `--space-md` |
| `lg` | `12` | `--space-lg` |
| `xl` | `16` | `--space-xl` |
| `xxl` | `24` | `--space-xxl` |
| `xxxl` | `32` | `--space-xxxl` |

## opacity

| key | 值 | CSS 变量 |
|---|---|---|
| `disabled` | `0.5` | `--opacity-disabled` |

## radii

| key | 值 | CSS 变量 |
|---|---|---|
| `xs` | `4` | `--radius-xs` |
| `sm` | `6` | `--radius-sm` |
| `md` | `8` | `--radius-md` |
| `lg` | `12` | `--radius-lg` |
| `xl` | `16` | `--radius-xl` |
| `pill` | `9999` | `--radius-pill` |

### presets

| 档位 | sm | md | lg | desc |
|---|---|---|---|---|
| `compact` | `4` | `6` | `8` | 高密度开发工具 / OJ 判题台 (xju-OJ, cs336) |
| `editorial` | `6` | `8` | `12` | 知识库与通用 SaaS 默认档 (xju-feiyue, auth-login) |
| `native` | `8` | `12` | `16` | macOS / 桌面卡片舒展档 (email-sift) |

## motion

| key | 值 | CSS 变量 |
|---|---|---|
| `fast` | `150ms ease` | `--transition`、`--duration-fast`、`--ease-fast` |
| `spring` | `220ms cubic-bezier(0.2, 0.8, 0.2, 1)` | `--transition-spring`、`--duration-spring`、`--ease-spring` |

## layout

| key | 值 | CSS 变量 |
|---|---|---|
| `readingWidth` | `720` | `--layout-reading-width` |
| `contentWidth` | `1120` | `--layout-content-width` |
| `wideWidth` | `1400` | `--layout-wide-width` |
| `headerHeight` | `56` | `--layout-header-height` |
| `controlHeightXs` | `26` | `--control-height-xs` |
| `controlHeightSm` | `32` | `--control-height-sm` |
| `controlHeightMd` | `36` | `--control-height-md` |
| `controlHeightLg` | `40` | `--control-height-lg` |
| `touchTarget` | `44` | `--size-target` |
