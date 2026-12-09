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

## 2. Modes & Core Editorial Rules (Print Contrast & Anti-AI-Slop Guardrails)

- **Default Editorial Mode** (`\usepackage{notion-editorial}` / `[compact]`): Print-calibrated Warm Editorial Paper (`#181817` ink, `#454440` muted, `#CFCBC4` hairlines, zero colored accent stripes).
- **Zero-Gray Academic Monograph Mode** (`\usepackage[academic]{notion-editorial}` / `[academic,compact]`): For Chinese/English academic portfolios, CVs, and research statements requiring a classic LaTeX paper aesthetic—**pure `#000000` ink on pure `#FFFFFF` paper (zero gray fills, zero gray pills, zero gray text)**, Chinese FangSong (`FZFangSong-Z02S`, `UprightFeatures={FakeBold=0.40}`) body + XiaoBiaoSong (`FZXiaoBiaoSong-B05S`) headings, **Latin Modern Roman + `latinmodern-math.otf`** for all Latin text and quantitative math formulas (`$4.34$`, `$\Delta \le 0.021$`, `$1.85\text{--}3.62\times$`), unshaded `0.45pt` black hairline tags, and classic `booktabs` tables.

1. **ZERO thick colored accent stripes / bars anywhere (Hard Rule)**: Never draw thick colored top bars (`borderline north` / `toprule`), colored left accent stripes (`borderline west` / `leftrule`), or saturated colored borders on boxes, cards, headers, or callouts. Thick colored stripes on rounded cards look generic and AI-generated—delete them completely.
2. **Print-Calibrated Ink Contrast (Never Washed-Out Web Grays in PDF!)**: Web-calibrated tokens (`#37352F` / `#787774` / `#9B9A97` / `#EDECE9`) look faint and low-contrast on macOS Preview and PDF printouts. `notion-editorial.sty` derives print-calibrated inks (`#181817` primary, `#454440` muted/captions, `#62615C` eyebrows/footers, `#CFCBC4` `0.65pt–0.85pt` structural rules, `#D6D4CE` `0.55pt–0.6pt` frames) and uses solid print-weight CJK fonts (`FandolHei Regular/Bold` or `PingFang SC Regular/Semibold` for body, `Songti SC Black` for Serif headings — never spindly `Hiragino Sans GB W3` or `Songti SC Regular` for headings!).
3. **Strict 3-Tier Typographic Scale & Thin-Line Minimalism (No Font-Size Soup!)**: Never stack varying tiny micro-annotations (`6.5pt` / `7.5pt` / `8pt` eyebrows, redundant sub-captions under figures, multi-line tiny subtitles, or cluttered footers). Keep strictly 3 clear sizes—**Title** (`11.5–20pt`), **Unified Body** (`9.0–9.5pt`), and **Single Quiet Label** (`8.0pt` for pills/numbers/page counter)—and use clean thin neutral lines (`0.6pt–0.85pt #CFCBC4`) + whitespace to separate sections and works.
4. **Explicit Inter-Work Connection & Clear Separation**: Open multi-work pages with a clean single-line `\notionPillarHeader{PILLAR XX}{Title}{Thread}` + thin rule (no boxed micro-paragraphs), anchor each work with a high-contrast numbered `\notionWorkHeader[01]{}{Title}{Pills}` badge, omit redundant figure micro-captions when bullets explain the figure, and separate consecutive works with `\notionWorkDivider` (`0.85pt #CFCBC4` thin line + generous breathing room).
5. **Full-width figures**: Always render figures at `width=\linewidth` via `\notionFigure[caption]{filepath}` with a crisp `0.6pt #D6D4CE` frame on pure white and `#454440` caption *outside* and beneath the frame.
6. **Print-legible Notion pills**: Use `\notionPill[category]{label}` (`research`, `course`, `recommend`, `competition`, `kaggle`, `tools`, `life`, `neutral`)—darker print-calibrated foreground ink on crisp soft tints, zero heavy strokes.

## 3. Macro Quick Reference

- `\notionHeader{eyebrow}{title}{subtitle}{metaLine}` and `\notionHeaderSplit{eyebrow}{title}{subtitle}{metaLine}{rightStack}`
- `\notionSection[rightMeta]{01}{Title}`
- `\notionPillarHeader{PILLAR 01}{Title}{Concise connection}` (clean thin-line header, no box or micro-paragraph)
- `\notionWorkHeader[01]{}{Title}{badges}` and `\notionWorkDivider`
- `\notionPill[category]{label}`, `\notionWorkNum{01}`, `\notionCode{text}`, `\notionMetric[tone]{value}`, `\notionEyebrow{text}`
- `\notionCallout{body}` (uniform `0.55pt #D6D4CE` hairline on `#F4F3EE`, strictly no colored accent bar)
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
