---
name: notion-style-latex
description: >-
  Designs and typesets authentic Notion-Style Warm Editorial Paper PDFs in XeLaTeX
  (academic portfolios, research summaries, technical reports, CVs, reading notes).
  Provides `notion-tokens.sty` (compiled from `core/tokens.json`) and `notion-editorial.sty`
  with tri-font fallbacks (Source Serif 4 + Inter + Mono + CJK), hairline rules, 12%-tinted
  Notion category pills, unboxed typographic headers, full-width figures, and quiet mono
  running footers. Use whenever authoring or refactoring LaTeX/XeLaTeX documents under the
  Notion-Style paradigm.
---

# Notion-Style for LaTeX / XeLaTeX

Use this skill when creating or refactoring XeLaTeX PDFs (research portfolios, technical whitepapers, CVs, lecture notes). Also adhere to [`notion-style-core`](../notion-style-core/SKILL.md).

## 1. Integrate the Kit

Copy (or sync via a `Makefile` `sync-theme` target) both files from [`frameworks/latex/`](../../frameworks/latex/) into your document's `style/` directory—never edit `notion-tokens.sty` by hand:

| File | Role |
| --- | --- |
| [`notion-tokens.sty`](../../frameworks/latex/notion-tokens.sty) | Generated from `core/tokens.json` by `node scripts/build-tokens.mjs`. Pre-composites all 12% category tints and semantic status tints onto `#FFFFFF`. |
| [`notion-editorial.sty`](../../frameworks/latex/notion-editorial.sty) | XeLaTeX package: tri-font setup (`Source Serif 4` / `Georgia` / `TeX Gyre Pagella` + `Songti SC`, `Inter` / `Helvetica Neue` / `TeX Gyre Heros` + `PingFang SC` / `Hiragino Sans GB`, `JetBrains Mono` / `SF Mono` / `Source Code Pro` / `Menlo`), quiet running footer (`01 / 04`), and editorial macros. |
| [`example.tex`](../../frameworks/latex/example.tex) | Minimal reference document proving zero-warning compilation. |

## 2. Core Editorial Rules (Hard Anti-AI-Slop Guardrails)

1. **ZERO thick colored accent stripes / bars anywhere (Hard Rule)**: Never draw thick colored top bars (`borderline north` / `toprule`), colored left accent stripes (`borderline west` / `leftrule`), or saturated colored borders on boxes, cards, headers, or callouts. Thick colored stripes on rounded cards look generic and AI-generated—delete them completely.
2. **Zero heavy brochure boxes & zero box-inside-box nesting**: Never wrap papers, work entries, or page headers in `tcolorbox` title banners or nested borders. Use `\notionHeader` / `\notionHeaderSplit`, `\notionSection`, and `\notionWorkHeader`—pure `#FFFFFF` canvas separated by whisper-thin `0.4pt–0.5pt #EDECE9` horizontal hairlines and generous whitespace.
3. **Use `#F7F6F3` warm paper sparingly with uniform neutral hairlines**: Reserve `notionBgSubtle` (`#F7F6F3`) for table header rows (`\notionTableHeadRow`) and at most 1–2 understated `\notionCallout` strips per page—always bounded ONLY by a uniform `0.5pt #EDECE9` (`notionBorder`) hairline on all four sides (never any accent bar on any edge).
4. **Tri-font discipline**:
   - **Editorial Serif** (`\notionserif`): Document title, H2 section headings, and work entry titles.
   - **UI Sans** (`\notionsans`): Body prose, bullet lists, table cells, figure captions.
   - **Mono** (`\notionmono`): Tracked uppercase eyebrows (`\notionEyebrow`), section indices (`01`, `02`), table column headers (`\notionTh`), inline code (`\notionCode`), arXiv IDs, and page counters (`01 / 04`).
5. **Full-width figures**: Always render figures at `width=\linewidth` via `\notionFigure[caption]{filepath}` with a whisper-thin `0.4pt #EDECE9` frame on pure white and muted `#787774` caption *outside* and beneath the frame.
6. **12%-tinted Notion pills**: Use `\notionPill[category]{label}` (`research`, `course`, `recommend`, `competition`, `kaggle`, `tools`, `life`, `neutral`)—no heavy strokes, no saturated solid badges.

## 3. Macro Quick Reference

- `\notionHeader{eyebrow}{title}{subtitle}{metaLine}` and `\notionHeaderSplit{eyebrow}{title}{subtitle}{metaLine}{rightStack}`
- `\notionSection[rightMeta]{01}{Title}`
- `\notionWorkHeader{eyebrow}{title}{badges}`
- `\notionPill[category]{label}`, `\notionCode{text}`, `\notionMetric[tone]{value}`, `\notionEyebrow{text}`
- `\notionCallout{body}` (uniform `0.5pt #EDECE9` hairline on `#F7F6F3`, strictly no colored accent bar)
- `\notionFigure[caption]{filepath}`
- `\begin{notiontable}{colspec} \notionTableHeadRow \notionTh{...} \\ \notionRowRule ... \end{notiontable}`
- `\notionFooterLeft{running label}` (paired automatically with zero-padded `01 / 04` right counter)

## 4. Verification Checklist

1. Compile with `xelatex` twice (so `LastPage` resolves cleanly) with `-interaction=nonstopmode -halt-on-error`.
2. Render **every page** to PNG (e.g. via `pymupdf` at 180 DPI) and visually inspect every page for:
   - Whitespace & vertical breathing room (no cramped corners, no orphan headings)
   - Crisp Editorial Serif vs UI Sans vs Mono typographic contrast
   - Zero overfull hboxes, zero clipped text, zero awkward page breaks
   - Full-width figure alignment and legible captions
