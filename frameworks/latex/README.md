# Notion-Style for LaTeX / XeLaTeX (`frameworks/latex`)

An authentic **Warm Editorial Paper** PDF kit compiled directly from [`core/tokens.json`](../../core/tokens.json). Built for academic portfolios, research summaries, technical reports, CVs, and reading notes in Chinese + English.

> **Design rule:** Never use loud colored `tcolorbox` title banners, **thick colored top/left accent stripes** (`borderline north`/`west`, `toprule`/`leftrule`), or box-inside-box borders. Authentic Notion Editorial PDFs win through typography contrast (Editorial Serif + UI Sans + Mono), generous whitespace, uniform `0.4pt–0.5pt #EDECE9` hairline rules, and 12%-tinted Notion pills.

## Files

| File | Purpose |
| --- | --- |
| `notion-tokens.sty` | **Auto-generated** from `core/tokens.json` via `node scripts/build-tokens.mjs`. Defines all Warm Editorial Paper surface, ink, hairline, brand, code, 7 Notion category (with exact pre-composited 12% tint on `#FFFFFF`), and 4 semantic status triad colors. |
| `notion-editorial.sty` | XeLaTeX editorial package providing the tri-font stack with macOS/TeX Live fallbacks, page geometry presets (`editorial` / `compact`), quiet running footers (`01 / 04`), and restrained layout macros. |
| `example.tex` | Self-contained 1-page reference document showcasing every macro. |

## Quick Start

1. Vendor or symlink `notion-tokens.sty` and `notion-editorial.sty` into your document's `style/` directory (or add `frameworks/latex` to `TEXINPUTS`).
2. Compile with **XeLaTeX** (two passes for `LastPage` footer counters):

```bash
TEXINPUTS=/path/to/notion-style/frameworks/latex//: xelatex main.tex
TEXINPUTS=/path/to/notion-style/frameworks/latex//: xelatex main.tex
```

Or compile the bundled example into `/tmp`:

```bash
TEXINPUTS=frameworks/latex//: xelatex -output-directory=/tmp frameworks/latex/example.tex
TEXINPUTS=frameworks/latex//: xelatex -output-directory=/tmp frameworks/latex/example.tex
```

## Package Options

- `\usepackage{notion-editorial}` — Default `editorial` margins (`1.75cm / 2.0cm`), UI Sans body + Editorial Serif headings.
- `\usepackage[compact]{notion-editorial}` — High-density portfolio margins (`1.05cm / 1.60cm`).
- `\usepackage[serifbody]{notion-editorial}` — Long-form `.prose-notion` Editorial Serif body.
- `\usepackage[academic]{notion-editorial}` (or `[academic,compact]`) — **Zero-gray Academic Monograph mode**: pure `#000000` ink on `#FFFFFF` paper (zero gray shading/pills/text), Chinese FangSong (`方正仿宋简体` / `FZFangSong-Z02S`) body + XiaoBiaoSong (`方正小标宋简体` / `FZXiaoBiaoSong-B05S`) headings + authentic **Computer Modern / Latin Modern Roman & Latin Modern Math** (`latinmodern-math.otf`) formula typography + pure black `booktabs` tables.

## Core Macros

| Macro / Environment | Usage |
| --- | --- |
| `\notionHeader{eyebrow}{title}{subtitle}{meta}` | Clean unboxed editorial page header with `0.5pt #EDECE9` bottom hairline. |
| `\notionHeaderSplit{eyebrow}{title}{subtitle}{meta}{rightStack}` | Split editorial header with right-aligned contact/metadata stack. |
| `\notionEyebrow{text}` | `7.5pt` tracked uppercase mono eyebrow in `#9B9A97`. |
| `\notionSection[right]{01}{Title}` | Editorial Serif H2 with quiet mono index + `0.5pt #EDECE9` bottom hairline. |
| `\notionWorkHeader[01]{eyebrow}{title}{badges}` | Unboxed typographic entry header with optional high-contrast `#181817` numbered badge (`01`..`06`), mono eyebrow, Serif title, right-aligned pills, and `0.65pt #CFCBC4` hairline rule. |
| `\notionPillarHeader{PILLAR 01}{Title}{Thread}` | Minimal single-line Pillar header + `0.75pt #CFCBC4` thin rule stating the shared research thread (no box, no micro-paragraph). |
| `\notionWorkDivider` | Crisp neutral `0.85pt #CFCBC4` divider with vertical breathing room cleanly separating consecutive works on the same page. |
| `\notionPill[category]{label}` | Soft 12%-tinted Notion tag (`research`, `course`, `recommend`, `competition`, `kaggle`, `tools`, `life`, `neutral`, `success`, `warning`, `danger`). |
| `\notionCallout{body}` | Sparingly used `#F7F6F3` warm paper strip with a uniform `0.5pt #EDECE9` neutral hairline (strictly zero colored accent bars on any edge). |
| `\notionFigure[caption]{filepath}` | Full-width (`width=\linewidth`) figure inside a `0.4pt #EDECE9` hairline frame on pure white, with muted `#787774` caption underneath. |
| `\begin{notiontable}{colspec} ... \end{notiontable}` | Borderless-sides table with `#F7F6F3` header row (`\notionTableHeadRow`), uppercase mono `\notionTh{...}`, and `0.4pt #EDECE9` row dividers (`\notionRowRule`). |
| `\notionFooterLeft{text}` | Configures the quiet `#9B9A97` running footer paired with automatic `01 / 04` mono page numbers. |

## Syncing Tokens

Whenever `core/tokens.json` changes, regenerate `notion-tokens.sty` and verify CI parity:

```bash
node scripts/build-tokens.mjs
node scripts/build-tokens.mjs --check
```
