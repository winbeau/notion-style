#!/usr/bin/env node
/**
 * Multi-Target Design Token Compiler — Notion-Style
 * ---------------------------------------------------------------------------
 * Reads `core/tokens.json` (Single Source of Truth) and compiles deterministic
 * token artifacts across all 6 target ecosystems:
 *   1. core/generated/tokens.css                                (Web CSS + shadcn HSL bridge)
 *   2. core/generated/tokens.ts                                 (React-TS / Vue-TS typed tokens)
 *   3. frameworks/vue-ts/styles/element-plus-bridge.css         (Vue 3 Element Plus Light/Dark bridge)
 *   4. frameworks/swift/Sources/NotionStyleKit/GeneratedTokens.swift (macOS/iOS SwiftUI adaptive tokens)
 *   5. frameworks/csharp/NotionStyle.Wpf/Themes/NotionTokens.Light.xaml & NotionTokens.Dark.xaml (WPF XAML)
 *   6. frameworks/fastapi/notion_style_api/tokens.py            (Python FastAPI server-side tokens)
 *   7. frameworks/latex/notion-tokens.sty                       (XeLaTeX Editorial PDF Warm Paper tokens)
 *
 * Usage:
 *   node scripts/build-tokens.mjs           # Write all generated artifacts
 *   node scripts/build-tokens.mjs --check   # Verify artifacts are up-to-date (CI)
 */

import { mkdir, readFile, writeFile } from 'node:fs/promises'
import { dirname, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const SOURCE_PATH = resolve(ROOT, 'core/tokens.json')
const CHECK_MODE = process.argv.includes('--check')

/** Parse `#rrggbb` or `rgba(r, g, b, a)` into `{ r, g, b, a }` (0..255, a: 0..1). */
function parseColor(input) {
  const s = input.trim()
  if (s.startsWith('#')) {
    const hex = s.slice(1)
    const full =
      hex.length === 3
        ? hex
            .split('')
            .map((c) => c + c)
            .join('')
        : hex
    const n = Number.parseInt(full, 16)
    return {
      r: (n >> 16) & 255,
      g: (n >> 8) & 255,
      b: n & 255,
      a: 1,
    }
  }
  const m = s.match(/^rgba?\(\s*([\d.]+)\s*,\s*([\d.]+)\s*,\s*([\d.]+)(?:\s*[,/]\s*([\d.]+))?\s*\)$/i)
  if (m) {
    return {
      r: Math.round(Number(m[1])),
      g: Math.round(Number(m[2])),
      b: Math.round(Number(m[3])),
      a: m[4] !== undefined ? Number(m[4]) : 1,
    }
  }
  throw new Error(`Unsupported color literal: ${input}`)
}

/** Convert `#rrggbb` to shadcn bare HSL triplet string `"H S% L%"`. */
function hexToShadcnHsl(hex) {
  const { r: r255, g: g255, b: b255 } = parseColor(hex)
  const r = r255 / 255
  const g = g255 / 255
  const b = b255 / 255
  const max = Math.max(r, g, b)
  const min = Math.min(r, g, b)
  let h = 0
  let s = 0
  const l = (max + min) / 2
  if (max !== min) {
    const d = max - min
    s = l > 0.5 ? d / (2 - max - min) : d / (max + min)
    switch (max) {
      case r:
        h = (g - b) / d + (g < b ? 6 : 0)
        break
      case g:
        h = (b - r) / d + 2
        break
      case b:
        h = (r - g) / d + 4
        break
    }
    h /= 6
  }
  return `${Math.round(h * 360)} ${Math.round(s * 100)}% ${Math.round(l * 100)}%`
}

/** Convert parsed color to XAML `#AARRGGBB` or `#RRGGBB`. */
function toXamlHex(input) {
  const { r, g, b, a } = parseColor(input)
  const hex2 = (v) => v.toString(16).padStart(2, '0').toUpperCase()
  if (a >= 0.999) {
    return `#${hex2(r)}${hex2(g)}${hex2(b)}`
  }
  return `#${hex2(Math.round(a * 255))}${hex2(r)}${hex2(g)}${hex2(b)}`
}

/** Convert parsed color to Swift `(r, g, b, a)` tuple literal. */
function toSwiftRgba(input) {
  const { r, g, b, a } = parseColor(input)
  const f = (v) => (v / 255).toFixed(4)
  return `(${f(r)}, ${f(g)}, ${f(b)}, ${a.toFixed(2)})`
}

/**
 * Alpha-composite `input` onto `bgHex` (default `#ffffff`) and return bare
 * 6-digit uppercase hex `RRGGBB` suitable for LaTeX `\definecolor{...}{HTML}{RRGGBB}`.
 */
function toLatexHex(input, bgHex = '#ffffff') {
  const fg = parseColor(input)
  const bg = parseColor(bgHex)
  const a = fg.a
  const mix = (f, b) => Math.round(f * a + b * (1 - a))
  const hex2 = (v) => Math.max(0, Math.min(255, v)).toString(16).padStart(2, '0').toUpperCase()
  return `${hex2(mix(fg.r, bg.r))}${hex2(mix(fg.g, bg.g))}${hex2(mix(fg.b, bg.b))}`
}

/** Parse a `motion.*` shorthand (`150ms ease`) into `{ ms, seconds, easing, bezier }`. */
function parseMotion(input) {
  const m = input.trim().match(/^(\d+)ms\s+(.+)$/)
  if (!m) throw new Error(`Unsupported motion shorthand: ${input}`)
  const easing = m[2].trim()
  const cb = easing.match(/^cubic-bezier\(([^)]+)\)$/)
  return {
    ms: Number(m[1]),
    seconds: Number(m[1]) / 1000,
    easing,
    bezier: cb ? cb[1].split(',').map((v) => Number(v.trim())) : null,
  }
}

/**
 * Parse a CSS `box-shadow` list into layers `{ x, y, blur, spread, color }`.
 * Native targets (SwiftUI / WPF) can only draw the first blurred layer; spread-only
 * rings (the dark card hairline) are returned too so callers can decide.
 */
function parseShadow(input) {
  const layers = input.split(/,(?![^(]*\))/).map((part) => {
    const colorMatch = part.match(/(rgba?\([^)]+\)|#[0-9a-fA-F]{3,8})/)
    if (!colorMatch) throw new Error(`Shadow layer without colour: ${part}`)
    const nums = part
      .replace(colorMatch[1], '')
      .trim()
      .split(/\s+/)
      .map((v) => Number.parseFloat(v))
    const [x = 0, y = 0, blur = 0, spread = 0] = nums
    return { x, y, blur, spread, color: colorMatch[1] }
  })
  return layers
}

/** First layer that actually blurs (falls back to the first layer). */
function primaryShadowLayer(input) {
  const layers = parseShadow(input)
  return layers.find((l) => l.blur > 0) ?? layers[0]
}

function kebabCase(str) {
  return str.replace(/([a-z0-9])([A-Z])/g, '$1-$2').toLowerCase()
}

function pascalCase(str) {
  return str
    .split(/[-_\s]+/)
    .map((p) => p.charAt(0).toUpperCase() + p.slice(1))
    .join('')
}

/* -------------------------------------------------------------------------- */
/* 1. CSS Generator (core/generated/tokens.css)                               */
/* -------------------------------------------------------------------------- */
function generateCss(t) {
  const L = t.themes.light
  const D = t.themes.dark
  const catIds = Object.keys(t.categories)
  const statusIds = Object.keys(t.statuses)

  const renderThemeVars = (mode, theme) => {
    const lines = [
      `  /* Surfaces */`,
      `  --color-bg: ${theme.surface.bg};`,
      `  --color-bg-subtle: ${theme.surface.bgSubtle};`,
      `  --color-bg-hover: ${theme.surface.bgHover};`,
      `  --color-bg-elevated: ${theme.surface.bgElevated};`,
      `  --brand-panel-grid: ${theme.surface.gridLine};`,
      `  --brand-panel-glow-warm: ${theme.surface.glowWarm};`,
      `  --brand-panel-glow-cool: ${theme.surface.glowCool};`,
      ``,
      `  /* Text */`,
      `  --color-text: ${theme.text.primary};`,
      `  --color-text-muted: ${theme.text.muted};`,
      `  --color-text-faint: ${theme.text.faint};`,
      ``,
      `  /* Borders */`,
      `  --color-border: ${theme.border.subtle};`,
      `  --color-border-strong: ${theme.border.strong};`,
      `  --color-border-control: ${theme.border.control};`,
      ``,
      `  /* Brand & Focus */`,
      `  --color-primary: ${theme.brand.primary};`,
      `  --color-primary-hover: ${theme.brand.primaryHover};`,
      `  --color-primary-fg: ${theme.brand.primaryFg};`,
      `  --color-link: ${theme.brand.link};`,
      `  --color-focus: ${theme.brand.focus};`,
      ``,
      `  /* Code & Highlight */`,
      `  --code-inline-bg: ${theme.code.inlineBg};`,
      `  --code-inline-fg: ${theme.code.inlineFg};`,
      `  --highlight-flash-bg: ${theme.highlight.flashBg};`,
      ``,
      `  /* Interaction overlays (surface-agnostic hover / selected / pressed + focus halo) */`,
      `  --interaction-hover: ${theme.interaction.hover};`,
      `  --interaction-selected: ${theme.interaction.selected};`,
      `  --interaction-pressed: ${theme.interaction.pressed};`,
      `  --focus-ring: ${theme.interaction.focusRing};`,
      ``,
      `  /* Charts */`,
      `  --chart-primary: ${theme.chart.primary};`,
      `  --chart-secondary: ${theme.chart.secondary};`,
      `  --chart-grid: ${theme.chart.grid};`,
      ...theme.chart.categorical.map((hex, i) => `  --chart-${i + 1}: ${hex};`),
      ``,
      `  /* Shadows */`,
      `  --shadow-card: ${theme.shadow.card};`,
      `  --shadow-panel: ${theme.shadow.panel};`,
      `  --shadow-dialog: ${theme.shadow.dialog};`,
      ``,
      `  /* 7 Semantic Categories */`,
      ...catIds.map((id) => `  --cat-${id}: ${t.categories[id][mode].fg};`),
      ...catIds.map((id) => `  --cat-${id}-text: ${t.categories[id][mode].text};`),
      ...catIds.map((id) => `  --tag-${id}-bg: ${t.categories[id][mode].bg};`),
      `  --tag-tool-bg: var(--tag-tools-bg);`,
      ``,
      `  /* Universal Status Triads (unifies AI diff / OJ status / notice) */`,
      ...statusIds.flatMap((id) => [
        `  --status-${id}-fg: ${t.statuses[id][mode].fg};`,
        `  --status-${id}-bg: ${t.statuses[id][mode].bg};`,
        `  --status-${id}-border: ${t.statuses[id][mode].border};`,
      ]),
      `  --ai-add-fg: var(--status-success-fg);`,
      `  --ai-add-bg: var(--status-success-bg);`,
      `  --ai-add-border: var(--status-success-border);`,
      `  --ai-del-fg: var(--status-danger-fg);`,
      `  --ai-del-bg: var(--status-danger-bg);`,
      `  --ai-del-border: var(--status-danger-border);`,
      ``,
      `  /* Legacy names (kept so existing stylesheets keep resolving per theme) */`,
      `  --bg-hover: var(--color-bg-hover);`,
      `  --line-strong: var(--color-border-strong);`,
      `  --chart-blue: var(--chart-primary);`,
      `  --chart-teal: var(--chart-secondary);`,
      ``,
      `  /* shadcn/ui HSL Bridge (auto-derived from hex tokens) */`,
      `  --background: ${hexToShadcnHsl(theme.surface.bg)};`,
      `  --foreground: ${hexToShadcnHsl(theme.text.primary)};`,
      `  --card: ${hexToShadcnHsl(mode === 'dark' ? theme.surface.bgSubtle : theme.surface.bg)};`,
      `  --card-foreground: ${hexToShadcnHsl(theme.text.primary)};`,
      `  --popover: ${hexToShadcnHsl(theme.surface.bgElevated)};`,
      `  --popover-foreground: ${hexToShadcnHsl(theme.text.primary)};`,
      `  --primary: ${hexToShadcnHsl(theme.brand.primary)};`,
      `  --primary-foreground: ${hexToShadcnHsl(theme.brand.primaryFg)};`,
      `  --secondary: ${hexToShadcnHsl(theme.surface.bgSubtle)};`,
      `  --secondary-foreground: ${hexToShadcnHsl(theme.text.primary)};`,
      `  --muted: ${hexToShadcnHsl(theme.surface.bgSubtle)};`,
      `  --muted-foreground: ${hexToShadcnHsl(theme.text.muted)};`,
      `  --accent: ${hexToShadcnHsl(theme.surface.bgSubtle)};`,
      `  --accent-foreground: ${hexToShadcnHsl(theme.text.primary)};`,
      `  --destructive: ${hexToShadcnHsl(t.categories.research[mode].fg)};`,
      `  --destructive-foreground: 0 0% 100%;`,
      `  --border: ${hexToShadcnHsl(theme.border.subtle)};`,
      `  --input: ${hexToShadcnHsl(theme.border.subtle)};`,
      `  --ring: ${hexToShadcnHsl(theme.brand.focus)};`,
    ]
    return lines.join('\n')
  }

  return [
    `/* ==========================================================================`,
    `   AUTO-GENERATED FROM core/tokens.json — DO NOT EDIT DIRECTLY`,
    `   Run \`pnpm tokens:build\` (node scripts/build-tokens.mjs) after micro-tuning.`,
    `   ========================================================================== */`,
    ``,
    `:root {`,
    renderThemeVars('light', L),
    ``,
    `  /* Typography */`,
    `  --font-sans: ${t.typography.sans};`,
    `  --font-serif: ${t.typography.serif};`,
    `  --font-mono: ${t.typography.mono};`,
    `  --ui-font-size: ${t.typography.uiFontSize};`,
    `  --prose-font-size: ${t.typography.proseFontSize};`,
    `  --line-height-ui: ${t.typography.lineHeightUi};`,
    `  --line-height-prose: ${t.typography.lineHeightProse};`,
    ...Object.entries(t.typography.scale).map(([role, v]) => `  --font-size-${role}: ${v.web}px;`),
    ``,
    `  /* Spacing */`,
    ...Object.entries(t.spacing).map(([k, v]) => `  --space-${k}: ${v}px;`),
    ``,
    `  /* Radii */`,
    `  --radius-xs: ${t.radii.xs}px;`,
    `  --radius-sm: ${t.radii.sm}px;`,
    `  --radius-md: ${t.radii.md}px;`,
    `  --radius-lg: ${t.radii.lg}px;`,
    `  --radius-xl: ${t.radii.xl}px;`,
    `  --radius-pill: ${t.radii.pill}px;`,
    `  --radius: ${t.radii.md}px;`,
    ``,
    `  /* Motion & Layout */`,
    `  --transition: ${t.motion.fast};`,
    `  --transition-spring: ${t.motion.spring};`,
    `  --duration-fast: ${parseMotion(t.motion.fast).ms}ms;`,
    `  --duration-spring: ${parseMotion(t.motion.spring).ms}ms;`,
    `  --ease-fast: ${parseMotion(t.motion.fast).easing};`,
    `  --ease-spring: ${parseMotion(t.motion.spring).easing};`,
    `  --opacity-disabled: ${t.opacity.disabled};`,
    `  --layout-reading-width: ${t.layout.readingWidth}px;`,
    `  --layout-content-width: ${t.layout.contentWidth}px;`,
    `  --layout-wide-width: ${t.layout.wideWidth}px;`,
    `  --layout-header-height: ${t.layout.headerHeight}px;`,
    `  --control-height-xs: ${t.layout.controlHeightXs}px;`,
    `  --control-height-sm: ${t.layout.controlHeightSm}px;`,
    `  --control-height-md: ${t.layout.controlHeightMd}px;`,
    `  --control-height-lg: ${t.layout.controlHeightLg}px;`,
    `  --size-target: ${t.layout.touchTarget}px;`,
    ``,
    `  /* Legacy Short Aliases (xju-feiyue / xju-OJ compatibility) */`,
    `  --bg: var(--color-bg);`,
    `  --bg-soft: var(--color-bg-subtle);`,
    `  --fg: var(--color-text);`,
    `  --fg-muted: var(--color-text-muted);`,
    `  --fg-faint: var(--color-text-faint);`,
    `  --line: var(--color-border);`,
    `  --link: var(--color-link);`,
    `  --t-fast: var(--transition);`,
    `  --font-ui: var(--font-sans);`,
    `  --r-sm: var(--radius-xs);`,
    `  --r-md: var(--radius-sm);`,
    `  --r-lg: var(--radius-md);`,
    `}`,
    ``,
    `.dark {`,
    renderThemeVars('dark', D),
    `}`,
    ``,
    `/* Desktop density: the font-size roles SwiftUI / WPF use (typography.scale.*.desktop) */`,
    `[data-density='desktop'] {`,
    ...Object.entries(t.typography.scale).map(([role, v]) => `  --font-size-${role}: ${v.desktop}px;`),
    `}`,
    ``,
  ].join('\n')
}

/* -------------------------------------------------------------------------- */
/* 2. TypeScript Generator (core/generated/tokens.ts)                         */
/* -------------------------------------------------------------------------- */
function generateTs(t) {
  const catIds = Object.keys(t.categories)
  const statusIds = Object.keys(t.statuses)
  return `/* AUTO-GENERATED FROM core/tokens.json — DO NOT EDIT DIRECTLY */

export const NOTION_TOKENS = ${JSON.stringify(t, null, 2)} as const

export type ThemeMode = 'light' | 'dark'
export type RadiusPresetId = keyof typeof NOTION_TOKENS.radii.presets

export const CATEGORY_IDS = ${JSON.stringify(catIds)} as const
export type CategoryId = (typeof CATEGORY_IDS)[number]

export const STATUS_IDS = ${JSON.stringify(statusIds)} as const
export type StatusId = (typeof STATUS_IDS)[number]

/** Durations derived from \`motion.*\` so timers and CSS transitions never drift apart. */
export const MOTION_MS = { fast: ${parseMotion(t.motion.fast).ms}, spring: ${parseMotion(t.motion.spring).ms} } as const

/** Ordered chart series colours as CSS custom properties (\`--chart-1\` …). */
export const CHART_SERIES_VARS = ${JSON.stringify(t.themes.light.chart.categorical.map((_, i) => `--chart-${i + 1}`))} as const

export type CategoryMeta = {
  id: CategoryId
  label: string
  labelEn: string
  desc: string
  icon: string
  colorVar: \`--cat-\${CategoryId}\`
  textVar: \`--cat-\${CategoryId}-text\`
  tagBgVar: \`--tag-\${CategoryId}-bg\`
}

export const CATEGORIES: readonly CategoryMeta[] = [
${catIds
  .map((id) => {
    const c = t.categories[id]
    return `  {
    id: '${id}',
    label: ${JSON.stringify(c.label)},
    labelEn: ${JSON.stringify(c.labelEn)},
    desc: ${JSON.stringify(c.desc)},
    icon: ${JSON.stringify(c.icon)},
    colorVar: '--cat-${id}',
    textVar: '--cat-${id}-text',
    tagBgVar: '--tag-${id}-bg',
  },`
  })
  .join('\n')}
] as const

export function getCategoryMeta(id: CategoryId): CategoryMeta {
  const found = CATEGORIES.find((c) => c.id === id)
  if (!found) throw new Error(\`Unknown CategoryId: \${id}\`)
  return found
}

/** Read resolved CSS custom property at runtime (useful for Canvas / ECharts / Monaco). */
export function readCssToken(varName: string, fallback = '#37352f'): string {
  if (typeof window === 'undefined') return fallback
  const v = getComputedStyle(document.documentElement).getPropertyValue(varName).trim()
  return v || fallback
}
`
}

/* -------------------------------------------------------------------------- */
/* 3. Vue Element Plus Bridge (frameworks/vue-ts/styles/element-plus-bridge.css) */
/* -------------------------------------------------------------------------- */
function generateVueElementPlusCss(t) {
  return `/* ==========================================================================
   AUTO-GENERATED FROM core/tokens.json — Vue 3 Element Plus Notion Bridge
   Distilled & upgraded from xju-OJ/frontend/src/styles/feiyue-theme.less
   Supports both Light (:root) and Dark (.dark) themes automatically.
   ========================================================================== */

:root,
.dark {
  --el-color-primary: var(--color-primary);
  --el-color-primary-light-3: color-mix(in srgb, var(--color-primary) 72%, var(--color-bg));
  --el-color-primary-light-5: color-mix(in srgb, var(--color-primary) 52%, var(--color-bg));
  --el-color-primary-light-7: color-mix(in srgb, var(--color-primary) 30%, var(--color-bg));
  --el-color-primary-light-8: color-mix(in srgb, var(--color-primary) 18%, var(--color-bg));
  --el-color-primary-light-9: var(--color-bg-subtle);
  --el-color-primary-dark-2: var(--color-primary-hover);

  --el-color-success: var(--status-success-fg);
  --el-color-warning: var(--status-warning-fg);
  --el-color-danger: var(--status-danger-fg);
  --el-color-info: var(--status-info-fg);

  --el-text-color-primary: var(--color-text);
  --el-text-color-regular: var(--color-text-muted);
  --el-text-color-secondary: var(--color-text-faint);
  --el-text-color-placeholder: var(--color-text-faint);

  --el-border-color: var(--color-border);
  --el-border-color-light: var(--color-border);
  --el-border-color-lighter: var(--color-border);

  --el-bg-color: var(--color-bg);
  --el-bg-color-page: var(--color-bg);
  --el-bg-color-overlay: var(--color-bg-elevated);
  --el-fill-color: var(--color-bg-subtle);
  --el-fill-color-light: var(--color-bg-subtle);
  --el-fill-color-blank: var(--color-bg);

  --el-box-shadow-light: var(--shadow-card);
  --el-box-shadow: var(--shadow-panel);
  --el-border-radius-base: var(--radius-sm);
  --el-border-radius-small: var(--radius-xs);
  --el-border-radius-round: var(--radius-pill);
  --el-font-family: var(--font-sans);
}

.el-button {
  min-height: ${t.layout.controlHeightMd}px;
  border-radius: var(--radius-sm);
  border-color: var(--color-border);
  color: var(--color-text);
  background: var(--color-bg);
  font-weight: 500;
  transition:
    background-color var(--transition),
    border-color var(--transition),
    color var(--transition),
    transform var(--transition);
}
.el-button:hover {
  color: var(--color-text);
  background-image: linear-gradient(var(--interaction-hover), var(--interaction-hover));
}
.el-button:active {
  background-image: linear-gradient(var(--interaction-pressed), var(--interaction-pressed));
  transform: scale(0.985);
}
.el-button:focus-visible {
  outline: none;
  box-shadow: 0 0 0 3px var(--focus-ring);
}
.el-button.is-disabled,
.el-button.is-disabled:hover {
  opacity: var(--opacity-disabled);
  background-image: none;
}
.el-button--primary {
  color: var(--color-primary-fg);
  background: var(--color-primary);
  border-color: var(--color-primary);
}
.el-button--primary:hover,
.el-button--primary:focus {
  color: var(--color-primary-fg);
  background: var(--color-primary-hover);
  background-image: none;
  border-color: var(--color-primary-hover);
}
.el-button--success {
  color: var(--status-success-fg);
  border-color: var(--status-success-border);
  background: var(--status-success-bg);
}
.el-button--warning {
  color: var(--status-warning-fg);
  border-color: var(--status-warning-border);
  background: var(--status-warning-bg);
}
.el-button--danger {
  color: var(--status-danger-fg);
  border-color: var(--status-danger-border);
  background: var(--status-danger-bg);
}

.el-input__wrapper,
.el-textarea__inner {
  border-radius: var(--radius-sm);
  background: var(--color-bg);
  box-shadow: 0 0 0 1px var(--color-border) inset;
  transition: box-shadow var(--transition), background-color var(--transition);
}
.el-input__wrapper:hover {
  box-shadow: 0 0 0 1px var(--color-border-strong) inset;
}
.el-input__wrapper.is-focus,
.el-textarea__inner:focus {
  box-shadow:
    0 0 0 1px var(--color-focus) inset,
    0 0 0 3px var(--focus-ring);
}

.el-card {
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
  background: var(--color-bg);
  box-shadow: var(--shadow-card);
}
.el-card__header {
  border-bottom: 1px solid var(--color-border);
  padding: 16px 20px;
}

.el-table {
  --el-table-border-color: var(--color-border);
  --el-table-header-bg-color: var(--color-bg-subtle);
  --el-table-row-hover-bg-color: var(--color-bg-hover);
  color: var(--color-text);
}
.el-table th.el-table__cell {
  color: var(--color-text-muted);
  font-weight: 600;
  background: var(--color-bg-subtle);
}

.el-tag {
  border-radius: var(--radius-xs);
  border-color: transparent;
  font-weight: 500;
}
.el-tag--success { color: var(--status-success-fg); background: var(--status-success-bg); }
.el-tag--warning { color: var(--status-warning-fg); background: var(--status-warning-bg); }
.el-tag--danger  { color: var(--status-danger-fg);  background: var(--status-danger-bg); }
.el-tag--info    { color: var(--status-neutral-fg); background: var(--status-neutral-bg); }

.el-dialog {
  border-radius: var(--radius-lg);
  border: 1px solid var(--color-border);
  background: var(--color-bg-elevated);
  box-shadow: var(--shadow-dialog);
}
`
}

/* -------------------------------------------------------------------------- */
/* 4. SwiftUI Generator (frameworks/swift/Sources/NotionStyleKit/GeneratedTokens.swift) */
/* -------------------------------------------------------------------------- */
function generateSwift(t) {
  const L = t.themes.light
  const D = t.themes.dark
  const catIds = Object.keys(t.categories)
  const statusIds = Object.keys(t.statuses)

  const dynProp = (name, lightVal, darkVal) =>
    `    public static let ${name} = NotionDynamicColor.make(light: ${toSwiftRgba(lightVal)}, dark: ${toSwiftRgba(darkVal)})`
  const dynColor = (lightVal, darkVal) =>
    `NotionDynamicColor.make(light: ${toSwiftRgba(lightVal)}, dark: ${toSwiftRgba(darkVal)})`

  // CSS blur radius ≈ 2 × SwiftUI shadow radius.
  const swiftShadowLayer = (css) => {
    const l = primaryShadowLayer(css)
    return `NotionShadowLayer(radius: ${l.blur / 2}, x: ${l.x}, y: ${l.y})`
  }
  const swiftShadow = (name) => {
    const l = primaryShadowLayer(L.shadow[name])
    const d = primaryShadowLayer(D.shadow[name])
    return `        public static let ${name} = NotionShadowStyle(
            color: ${dynColor(l.color, d.color)},
            light: ${swiftShadowLayer(L.shadow[name])},
            dark: ${swiftShadowLayer(D.shadow[name])}
        )`
  }
  const fast = parseMotion(t.motion.fast)
  const spring = parseMotion(t.motion.spring)
  const firstFamily = (stack) => stack.split(',')[0].trim().replace(/^['"]|['"]$/g, '')

  return `// AUTO-GENERATED FROM core/tokens.json — DO NOT EDIT DIRECTLY
import SwiftUI
#if canImport(AppKit)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

public enum NotionDynamicColor {
    public static func make(
        light: (Double, Double, Double, Double),
        dark: (Double, Double, Double, Double)
    ) -> Color {
        #if canImport(AppKit)
        let nsColor = NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let c = isDark ? dark : light
            return NSColor(srgbRed: c.0, green: c.1, blue: c.2, alpha: c.3)
        }
        return Color(nsColor: nsColor)
        #elseif canImport(UIKit)
        let uiColor = UIColor { traits in
            let c = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: c.0, green: c.1, blue: c.2, alpha: c.3)
        }
        return Color(uiColor: uiColor)
        #else
        return Color(.sRGB, red: light.0, green: light.1, blue: light.2, opacity: light.3)
        #endif
    }
}

public enum NotionTokens {
    public enum Colors {
${dynProp('bg', L.surface.bg, D.surface.bg)}
${dynProp('bgSubtle', L.surface.bgSubtle, D.surface.bgSubtle)}
${dynProp('bgHover', L.surface.bgHover, D.surface.bgHover)}
${dynProp('bgElevated', L.surface.bgElevated, D.surface.bgElevated)}
${dynProp('text', L.text.primary, D.text.primary)}
${dynProp('textMuted', L.text.muted, D.text.muted)}
${dynProp('textFaint', L.text.faint, D.text.faint)}
${dynProp('border', L.border.subtle, D.border.subtle)}
${dynProp('borderStrong', L.border.strong, D.border.strong)}
${dynProp('borderControl', L.border.control, D.border.control)}
    public static let lineStrong = borderStrong
${dynProp('glowWarm', L.surface.glowWarm, D.surface.glowWarm)}
${dynProp('glowCool', L.surface.glowCool, D.surface.glowCool)}
${dynProp('gridLine', L.surface.gridLine, D.surface.gridLine)}
${dynProp('primary', L.brand.primary, D.brand.primary)}
${dynProp('primaryHover', L.brand.primaryHover, D.brand.primaryHover)}
${dynProp('primaryFg', L.brand.primaryFg, D.brand.primaryFg)}
${dynProp('link', L.brand.link, D.brand.link)}
${dynProp('focus', L.brand.focus, D.brand.focus)}
${dynProp('codeInlineBg', L.code.inlineBg, D.code.inlineBg)}
${dynProp('codeInlineFg', L.code.inlineFg, D.code.inlineFg)}
${dynProp('highlightFlashBg', L.highlight.flashBg, D.highlight.flashBg)}
${dynProp('interactionHover', L.interaction.hover, D.interaction.hover)}
${dynProp('interactionSelected', L.interaction.selected, D.interaction.selected)}
${dynProp('interactionPressed', L.interaction.pressed, D.interaction.pressed)}
${dynProp('focusRing', L.interaction.focusRing, D.interaction.focusRing)}
${dynProp('chartPrimary', L.chart.primary, D.chart.primary)}
${dynProp('chartSecondary', L.chart.secondary, D.chart.secondary)}
${dynProp('chartGrid', L.chart.grid, D.chart.grid)}
        /// Fixed series order — never cycled, never re-sorted by rank.
        public static let chartCategorical: [Color] = [
${L.chart.categorical.map((hex, i) => `            ${dynColor(hex, D.chart.categorical[i])},`).join('\n')}
        ]
    }

    public enum Shadow {
${['card', 'panel', 'dialog'].map(swiftShadow).join('\n')}
    }

    public enum Typography {
        public static let sansFamily = ${JSON.stringify(firstFamily(t.typography.sans))}
        public static let serifFamily = ${JSON.stringify(firstFamily(t.typography.serif))}
        public static let monoFamily = ${JSON.stringify(firstFamily(t.typography.mono))}
        public static let lineHeightUi: CGFloat = ${t.typography.lineHeightUi}
        public static let lineHeightProse: CGFloat = ${t.typography.lineHeightProse}
    }

    /// Desktop-density font sizes (pt) from \`typography.scale.*.desktop\`.
    public enum FontSize {
${Object.entries(t.typography.scale)
  .map(([role, v]) => `        public static let ${role}: CGFloat = ${v.desktop}`)
  .join('\n')}
    }

    public enum Spacing {
${Object.entries(t.spacing)
  .map(([k, v]) => `        public static let ${k}: CGFloat = ${v}`)
  .join('\n')}
    }

    public enum Opacity {
        public static let disabled: Double = ${t.opacity.disabled}
    }

    public enum Motion {
        public static let fastDuration: Double = ${fast.seconds}
        public static let springDuration: Double = ${spring.seconds}
        public static let springCurve: (Double, Double, Double, Double) = (${(spring.bezier ?? [0.2, 0.8, 0.2, 1]).join(', ')})
    }

    public enum Radius {
        public static let xs: CGFloat = ${t.radii.xs}
        public static let sm: CGFloat = ${t.radii.sm}
        public static let md: CGFloat = ${t.radii.md}
        public static let lg: CGFloat = ${t.radii.lg}
        public static let xl: CGFloat = ${t.radii.xl}
        public static let pill: CGFloat = ${t.radii.pill}
    }

    public enum Layout {
        public static let readingWidth: CGFloat = ${t.layout.readingWidth}
        public static let contentWidth: CGFloat = ${t.layout.contentWidth}
        public static let wideWidth: CGFloat = ${t.layout.wideWidth}
        public static let headerHeight: CGFloat = ${t.layout.headerHeight}
        public static let controlHeightXs: CGFloat = ${t.layout.controlHeightXs}
        public static let controlHeightSm: CGFloat = ${t.layout.controlHeightSm}
        public static let controlHeightMd: CGFloat = ${t.layout.controlHeightMd}
        public static let controlHeightLg: CGFloat = ${t.layout.controlHeightLg}
        public static let touchTarget: CGFloat = ${t.layout.touchTarget}
    }
}

/// Geometry of one shadow layer. \`radius\` is already converted to SwiftUI units.
public struct NotionShadowLayer: Sendable, Equatable {
    public let radius: CGFloat
    public let x: CGFloat
    public let y: CGFloat

    public init(radius: CGFloat, x: CGFloat, y: CGFloat) {
        self.radius = radius
        self.x = x
        self.y = y
    }
}

/// A \`shadow.*\` token: adaptive colour plus per-appearance geometry.
public struct NotionShadowStyle: Sendable {
    public let color: Color
    public let light: NotionShadowLayer
    public let dark: NotionShadowLayer

    public init(color: Color, light: NotionShadowLayer, dark: NotionShadowLayer) {
        self.color = color
        self.light = light
        self.dark = dark
    }

    public func layer(for colorScheme: ColorScheme) -> NotionShadowLayer {
        colorScheme == .dark ? dark : light
    }
}

private struct NotionShadowModifier: ViewModifier {
    @Environment(\\.colorScheme) private var colorScheme
    let style: NotionShadowStyle
    let isEnabled: Bool

    func body(content: Content) -> some View {
        let layer = style.layer(for: colorScheme)
        content.shadow(
            color: isEnabled ? style.color : .clear,
            radius: isEnabled ? layer.radius : 0,
            x: isEnabled ? layer.x : 0,
            y: isEnabled ? layer.y : 0
        )
    }
}

public extension View {
    /// Applies a \`shadow.*\` token (\`NotionTokens.Shadow.card\` / \`.panel\` / \`.dialog\`).
    func notionShadow(_ style: NotionShadowStyle, isEnabled: Bool = true) -> some View {
        modifier(NotionShadowModifier(style: style, isEnabled: isEnabled))
    }
}

public typealias NotionColors = NotionTokens.Colors

public enum NotionCategory: String, CaseIterable, Sendable {
${catIds.map((id) => `    case ${id}`).join('\n')}

    public var label: String {
        switch self {
${catIds.map((id) => `        case .${id}: return ${JSON.stringify(t.categories[id].label)}`).join('\n')}
        }
    }

    public var foreground: Color {
        switch self {
${catIds
  .map(
    (id) =>
      `        case .${id}: return NotionDynamicColor.make(light: ${toSwiftRgba(t.categories[id].light.fg)}, dark: ${toSwiftRgba(t.categories[id].dark.fg)})`,
  )
  .join('\n')}
        }
    }

    /// Label colour on \`tintBackground\` (≥ 4.5:1). Use \`foreground\` for dots, icons and rails.
    public var tintForeground: Color {
        switch self {
${catIds
  .map(
    (id) =>
      `        case .${id}: return NotionDynamicColor.make(light: ${toSwiftRgba(t.categories[id].light.text)}, dark: ${toSwiftRgba(t.categories[id].dark.text)})`,
  )
  .join('\n')}
        }
    }

    public var tintBackground: Color {
        switch self {
${catIds
  .map(
    (id) =>
      `        case .${id}: return NotionDynamicColor.make(light: ${toSwiftRgba(t.categories[id].light.bg)}, dark: ${toSwiftRgba(t.categories[id].dark.bg)})`,
  )
  .join('\n')}
        }
    }
}

public enum NotionStatus: String, CaseIterable, Sendable {
${statusIds.map((id) => `    case ${id}`).join('\n')}

    public var foreground: Color {
        switch self {
${statusIds
  .map(
    (id) =>
      `        case .${id}: return NotionDynamicColor.make(light: ${toSwiftRgba(t.statuses[id].light.fg)}, dark: ${toSwiftRgba(t.statuses[id].dark.fg)})`,
  )
  .join('\n')}
        }
    }

    public var background: Color {
        switch self {
${statusIds
  .map(
    (id) =>
      `        case .${id}: return NotionDynamicColor.make(light: ${toSwiftRgba(t.statuses[id].light.bg)}, dark: ${toSwiftRgba(t.statuses[id].dark.bg)})`,
  )
  .join('\n')}
        }
    }

    public var border: Color {
        switch self {
${statusIds
  .map(
    (id) =>
      `        case .${id}: return NotionDynamicColor.make(light: ${toSwiftRgba(t.statuses[id].light.border)}, dark: ${toSwiftRgba(t.statuses[id].dark.border)})`,
  )
  .join('\n')}
        }
    }
}
`
}

/* -------------------------------------------------------------------------- */
/* 5. C# WPF XAML Generator (NotionTokens.Light.xaml & Dark.xaml)             */
/* -------------------------------------------------------------------------- */
function generateWpfXaml(t, mode) {
  const theme = t.themes[mode]
  const catIds = Object.keys(t.categories)
  const statusIds = Object.keys(t.statuses)

  const colorBrushPair = (key, rawColor) => {
    const hex = toXamlHex(rawColor)
    return [
      `    <Color x:Key="Notion.${key}.Color">${hex}</Color>`,
      `    <SolidColorBrush x:Key="Notion.${key}.Brush" Color="{StaticResource Notion.${key}.Color}" />`,
    ].join('\n')
  }

  return `<!-- AUTO-GENERATED FROM core/tokens.json (${mode.toUpperCase()} THEME) — DO NOT EDIT DIRECTLY -->
<ResourceDictionary xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
                    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
                    xmlns:sys="clr-namespace:System;assembly=mscorlib">

    <!-- Surfaces & Text -->
${colorBrushPair('Bg', theme.surface.bg)}
${colorBrushPair('BgSubtle', theme.surface.bgSubtle)}
${colorBrushPair('BgHover', theme.surface.bgHover)}
${colorBrushPair('BgElevated', theme.surface.bgElevated)}
${colorBrushPair('Text', theme.text.primary)}
${colorBrushPair('TextMuted', theme.text.muted)}
${colorBrushPair('TextFaint', theme.text.faint)}
${colorBrushPair('Border', theme.border.subtle)}
${colorBrushPair('BorderStrong', theme.border.strong)}
${colorBrushPair('BorderControl', theme.border.control)}
${colorBrushPair('GlowWarm', theme.surface.glowWarm)}
${colorBrushPair('GlowCool', theme.surface.glowCool)}
${colorBrushPair('GridLine', theme.surface.gridLine)}

    <!-- Brand & Focus -->
${colorBrushPair('Primary', theme.brand.primary)}
${colorBrushPair('PrimaryHover', theme.brand.primaryHover)}
${colorBrushPair('PrimaryFg', theme.brand.primaryFg)}
${colorBrushPair('Link', theme.brand.link)}
${colorBrushPair('Focus', theme.brand.focus)}

    <!-- Interaction Overlays -->
${colorBrushPair('Interaction.Hover', theme.interaction.hover)}
${colorBrushPair('Interaction.Selected', theme.interaction.selected)}
${colorBrushPair('Interaction.Pressed', theme.interaction.pressed)}
${colorBrushPair('FocusRing', theme.interaction.focusRing)}

    <!-- Code & Highlight -->
${colorBrushPair('Code.InlineBg', theme.code.inlineBg)}
${colorBrushPair('Code.InlineFg', theme.code.inlineFg)}
${colorBrushPair('Highlight.FlashBg', theme.highlight.flashBg)}

    <!-- Charts (Series.N is the fixed categorical order) -->
${colorBrushPair('Chart.Primary', theme.chart.primary)}
${colorBrushPair('Chart.Secondary', theme.chart.secondary)}
${colorBrushPair('Chart.Grid', theme.chart.grid)}
${theme.chart.categorical.map((hex, i) => colorBrushPair(`Chart.Series${i + 1}`, hex)).join('\n')}

    <!-- Shadows (first blurred layer of shadow.*) -->
${['card', 'panel', 'dialog']
  .map((name) => {
    const l = primaryShadowLayer(theme.shadow[name])
    const c = parseColor(l.color)
    return `    <DropShadowEffect x:Key="Notion.Shadow.${pascalCase(name)}" BlurRadius="${l.blur}" ShadowDepth="${l.y}" Direction="270" Color="${toXamlHex(`rgb(${c.r}, ${c.g}, ${c.b})`)}" Opacity="${c.a}" />`
  })
  .join('\n')}

    <!-- Categories -->
${catIds
  .flatMap((id) => [
    colorBrushPair(`Cat.${pascalCase(id)}.Fg`, t.categories[id][mode].fg),
    colorBrushPair(`Cat.${pascalCase(id)}.Text`, t.categories[id][mode].text),
    colorBrushPair(`Cat.${pascalCase(id)}.Bg`, t.categories[id][mode].bg),
  ])
  .join('\n')}

    <!-- Status Triads -->
${statusIds
  .flatMap((id) => [
    colorBrushPair(`Status.${pascalCase(id)}.Fg`, t.statuses[id][mode].fg),
    colorBrushPair(`Status.${pascalCase(id)}.Bg`, t.statuses[id][mode].bg),
    colorBrushPair(`Status.${pascalCase(id)}.Border`, t.statuses[id][mode].border),
  ])
  .join('\n')}

    <!-- Radii & Typography -->
    <CornerRadius x:Key="Notion.Radius.Xs">${t.radii.xs}</CornerRadius>
    <CornerRadius x:Key="Notion.Radius.Sm">${t.radii.sm}</CornerRadius>
    <CornerRadius x:Key="Notion.Radius.Md">${t.radii.md}</CornerRadius>
    <CornerRadius x:Key="Notion.Radius.Lg">${t.radii.lg}</CornerRadius>
    <CornerRadius x:Key="Notion.Radius.Xl">${t.radii.xl}</CornerRadius>
    <CornerRadius x:Key="Notion.Radius.Pill">${t.radii.pill}</CornerRadius>
    <FontFamily x:Key="Notion.Font.Sans">Inter Tight, Segoe UI Variable Text, Segoe UI, Microsoft YaHei UI</FontFamily>
    <FontFamily x:Key="Notion.Font.Serif">Source Serif 4, Noto Serif SC, Georgia, Songti SC</FontFamily>
    <FontFamily x:Key="Notion.Font.Mono">JetBrains Mono, Cascadia Mono, Consolas</FontFamily>

    <!-- Font sizes (typography.scale.*.desktop) -->
${Object.entries(t.typography.scale)
  .map(([role, v]) => `    <sys:Double x:Key="Notion.FontSize.${pascalCase(role)}">${v.desktop}</sys:Double>`)
  .join('\n')}

    <!-- Spacing -->
${Object.entries(t.spacing)
  .map(([k, v]) => `    <sys:Double x:Key="Notion.Space.${pascalCase(k)}">${v}</sys:Double>`)
  .join('\n')}

    <!-- Layout -->
${Object.entries(t.layout)
  .map(([k, v]) => `    <sys:Double x:Key="Notion.Layout.${pascalCase(k)}">${v}</sys:Double>`)
  .join('\n')}

    <!-- Motion & State -->
    <Duration x:Key="Notion.Motion.Fast">0:0:${parseMotion(t.motion.fast).seconds}</Duration>
    <Duration x:Key="Notion.Motion.Spring">0:0:${parseMotion(t.motion.spring).seconds}</Duration>
    <sys:Double x:Key="Notion.Opacity.Disabled">${t.opacity.disabled}</sys:Double>
</ResourceDictionary>
`
}

/* -------------------------------------------------------------------------- */
/* 6. Python FastAPI Generator (frameworks/fastapi/notion_style_api/tokens.py)*/
/* -------------------------------------------------------------------------- */
function generatePython(t) {
  const L = t.themes.light
  const D = t.themes.dark
  const catIds = Object.keys(t.categories)
  const statusIds = Object.keys(t.statuses)

  const pyPaletteExtras = (theme) =>
    [
      `    focus="${theme.brand.focus}",`,
      `    border_control="${theme.border.control}",`,
      `    code_inline_bg="${theme.code.inlineBg}",`,
      `    code_inline_fg="${theme.code.inlineFg}",`,
      `    interaction_hover="${theme.interaction.hover}",`,
      `    interaction_selected="${theme.interaction.selected}",`,
      `    interaction_pressed="${theme.interaction.pressed}",`,
      `    focus_ring="${theme.interaction.focusRing}",`,
      `    chart_primary="${theme.chart.primary}",`,
      `    chart_secondary="${theme.chart.secondary}",`,
      `    chart_grid="${theme.chart.grid}",`,
      `    chart_categorical=(${theme.chart.categorical.map((h) => `"${h}"`).join(', ')},),`,
      `    shadow_card="${theme.shadow.card}",`,
      `    shadow_panel="${theme.shadow.panel}",`,
      `    shadow_dialog="${theme.shadow.dialog}",`,
    ].join('\n')
  const pyCategoryColors = (mode) =>
    catIds
      .map((id) => {
        const c = t.categories[id][mode]
        return `    "${id}": CategoryColors(fg="${c.fg}", text="${c.text}", bg="${c.bg}"),`
      })
      .join('\n')
  const pyStatusColors = (mode) =>
    statusIds
      .map((id) => {
        const c = t.statuses[id][mode]
        return `    "${id}": StatusColors(fg="${c.fg}", bg="${c.bg}", border="${c.border}"),`
      })
      .join('\n')
  const cssVars = (p) =>
    `--bg:{${p}.bg};--bg-subtle:{${p}.bg_subtle};--fg:{${p}.text};--muted:{${p}.text_muted};` +
    `--border:{${p}.border};--link:{${p}.link};--shadow:{${p}.shadow_card};`

  return `"""AUTO-GENERATED FROM core/tokens.json — DO NOT EDIT DIRECTLY.

Provides canonical Notion-Style palette & typography tokens for FastAPI backends:
- Server-rendered status / OpenAPI docs pages
- Transactional HTML emails & SVG/PDF report badges
- Shared CategoryId / StatusId Literal types aligned byte-for-byte with TS/Swift/C#
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Final, Literal

CategoryId = Literal[${catIds.map((id) => `"${id}"`).join(', ')}]
StatusId = Literal[${statusIds.map((id) => `"${id}"`).join(', ')}]

CATEGORY_IDS: Final[tuple[CategoryId, ...]] = (${catIds.map((id) => `"${id}"`).join(', ')},)
STATUS_IDS: Final[tuple[StatusId, ...]] = (${statusIds.map((id) => `"${id}"`).join(', ')},)


@dataclass(frozen=True, slots=True)
class ThemePalette:
    bg: str
    bg_subtle: str
    bg_hover: str
    bg_elevated: str
    text: str
    text_muted: str
    text_faint: str
    border: str
    border_strong: str
    primary: str
    primary_hover: str
    primary_fg: str
    link: str
    focus: str
    border_control: str
    code_inline_bg: str
    code_inline_fg: str
    interaction_hover: str
    interaction_selected: str
    interaction_pressed: str
    focus_ring: str
    chart_primary: str
    chart_secondary: str
    chart_grid: str
    chart_categorical: tuple[str, ...]
    shadow_card: str
    shadow_panel: str
    shadow_dialog: str


@dataclass(frozen=True, slots=True)
class CategoryColors:
    fg: str
    text: str
    bg: str


@dataclass(frozen=True, slots=True)
class StatusColors:
    fg: str
    bg: str
    border: str


LIGHT_PALETTE: Final[ThemePalette] = ThemePalette(
    bg="${L.surface.bg}",
    bg_subtle="${L.surface.bgSubtle}",
    bg_hover="${L.surface.bgHover}",
    bg_elevated="${L.surface.bgElevated}",
    text="${L.text.primary}",
    text_muted="${L.text.muted}",
    text_faint="${L.text.faint}",
    border="${L.border.subtle}",
    border_strong="${L.border.strong}",
    primary="${L.brand.primary}",
    primary_hover="${L.brand.primaryHover}",
    primary_fg="${L.brand.primaryFg}",
    link="${L.brand.link}",
${pyPaletteExtras(L)}
)

DARK_PALETTE: Final[ThemePalette] = ThemePalette(
    bg="${D.surface.bg}",
    bg_subtle="${D.surface.bgSubtle}",
    bg_hover="${D.surface.bgHover}",
    bg_elevated="${D.surface.bgElevated}",
    text="${D.text.primary}",
    text_muted="${D.text.muted}",
    text_faint="${D.text.faint}",
    border="${D.border.subtle}",
    border_strong="${D.border.strong}",
    primary="${D.brand.primary}",
    primary_hover="${D.brand.primaryHover}",
    primary_fg="${D.brand.primaryFg}",
    link="${D.brand.link}",
${pyPaletteExtras(D)}
)

CATEGORY_LABELS: Final[dict[CategoryId, str]] = {
${catIds.map((id) => `    "${id}": ${JSON.stringify(t.categories[id].label)},`).join('\n')}
}

STATUS_LABELS: Final[dict[StatusId, str]] = {
${statusIds.map((id) => `    "${id}": ${JSON.stringify(t.statuses[id].label)},`).join('\n')}
}

LIGHT_CATEGORY_COLORS: Final[dict[CategoryId, CategoryColors]] = {
${pyCategoryColors('light')}
}

DARK_CATEGORY_COLORS: Final[dict[CategoryId, CategoryColors]] = {
${pyCategoryColors('dark')}
}

LIGHT_STATUS_COLORS: Final[dict[StatusId, StatusColors]] = {
${pyStatusColors('light')}
}

DARK_STATUS_COLORS: Final[dict[StatusId, StatusColors]] = {
${pyStatusColors('dark')}
}

RADII: Final[dict[str, int]] = {${['xs', 'sm', 'md', 'lg', 'xl', 'pill'].map((k) => `"${k}": ${t.radii[k]}`).join(', ')}}
SPACING: Final[dict[str, float]] = {${Object.entries(t.spacing).map(([k, v]) => `"${k}": ${v}`).join(', ')}}
FONT_SIZES_PX: Final[dict[str, float]] = {${Object.entries(t.typography.scale).map(([k, v]) => `"${k}": ${v.web}`).join(', ')}}
MOTION_MS: Final[dict[str, int]] = {"fast": ${parseMotion(t.motion.fast).ms}, "spring": ${parseMotion(t.motion.spring).ms}}


def notion_status_page_css() -> str:
    """Minimal self-contained CSS snippet for FastAPI HTML status / docs pages."""
    return (
        f":root{{color-scheme:light dark;${cssVars('LIGHT_PALETTE')}}}"
        f"@media (prefers-color-scheme:dark){{:root{{${cssVars('DARK_PALETTE')}}}}}"
        "body{margin:0;padding:48px 24px;background:var(--bg-subtle);color:var(--fg);"
        ${JSON.stringify(`font-family:${t.typography.sans};line-height:1.6;-webkit-font-smoothing:antialiased;}`)}
        ".card{max-width:720px;margin:0 auto;padding:28px 32px;background:var(--bg);"
        ${JSON.stringify(`border:1px solid var(--border);border-radius:${t.radii.lg}px;box-shadow:var(--shadow);}`)}
        ${JSON.stringify(`h1{font-family:${t.typography.serif};margin:0 0 8px;font-size:1.75rem;}`)}
        "a{color:var(--link);}.muted{color:var(--muted);}"
    )
`
}

/* -------------------------------------------------------------------------- */
/* 7. XeLaTeX Editorial PDF Generator (frameworks/latex/notion-tokens.sty)    */
/* -------------------------------------------------------------------------- */
function generateLatex(t) {
  const L = t.themes.light
  const bgHex = L.surface.bg
  const catIds = Object.keys(t.categories)
  const statusIds = Object.keys(t.statuses)

  const def = (name, value, comment = '') => {
    const hex = toLatexHex(value, bgHex)
    const pad = ' '.repeat(Math.max(1, 28 - name.length))
    const note = comment ? ` % ${comment}` : ''
    return `\\definecolor{${name}}{HTML}{${hex}}${pad}${note}`.trimEnd()
  }

  return [
    `% ==========================================================================`,
    `% AUTO-GENERATED FROM core/tokens.json — DO NOT EDIT DIRECTLY`,
    `% Run \`node scripts/build-tokens.mjs\` (or \`pnpm tokens:build\`) to update.`,
    `% Theme: Warm Editorial Paper (Light, alpha tints pre-composited onto ${bgHex.toUpperCase()})`,
    `% ==========================================================================`,
    `\\NeedsTeXFormat{LaTeX2e}`,
    `\\ProvidesPackage{notion-tokens}[2026/01/01 Notion-Style Warm Editorial Paper Color Tokens]`,
    ``,
    `\\RequirePackage{xcolor}`,
    ``,
    `% --- Surfaces ---`,
    def('notionBg', L.surface.bg, L.surface.bg),
    def('notionBgSubtle', L.surface.bgSubtle, L.surface.bgSubtle),
    def('notionBgHover', L.surface.bgHover, L.surface.bgHover),
    def('notionBgElevated', L.surface.bgElevated, L.surface.bgElevated),
    ``,
    `% --- Borders & Hairlines ---`,
    def('notionBorder', L.border.subtle, L.border.subtle),
    def('notionLineStrong', L.border.strong, L.border.strong),
    `\\colorlet{notionBorderStrong}{notionLineStrong}`,
    def('notionBorderControl', L.border.control, L.border.control),
    ``,
    `% --- Ink & Text Hierarchy ---`,
    def('notionText', L.text.primary, L.text.primary),
    def('notionTextMuted', L.text.muted, L.text.muted),
    def('notionTextFaint', L.text.faint, L.text.faint),
    ``,
    `% --- Brand & Links ---`,
    def('notionPrimary', L.brand.primary, L.brand.primary),
    def('notionPrimaryHover', L.brand.primaryHover, L.brand.primaryHover),
    def('notionPrimaryFg', L.brand.primaryFg, L.brand.primaryFg),
    def('notionLink', L.brand.link, L.brand.link),
    def('notionFocus', L.brand.focus, L.brand.focus),
    ``,
    `% --- Inline Code & Highlight ---`,
    def('notionCodeFg', L.code.inlineFg, L.code.inlineFg),
    def('notionCodeBg', L.code.inlineBg, `${L.code.inlineBg} on ${bgHex}`),
    def('notionHighlightBg', L.highlight.flashBg, `${L.highlight.flashBg} on ${bgHex}`),
    ``,
    `% --- Charts ---`,
    def('notionChartPrimary', L.chart.primary, L.chart.primary),
    def('notionChartSecondary', L.chart.secondary, L.chart.secondary),
    def('notionChartGrid', L.chart.grid, L.chart.grid),
    ...L.chart.categorical.map((hex, i) => def(`notionChart${'ABCDEFGHIJ'[i]}`, hex, `series ${i + 1}: ${hex}`)),
    ``,
    `% --- 7 Notion Categories (fg + exact pre-composited 12% tint bg on #FFFFFF) ---`,
    ...catIds.flatMap((id) => {
      const P = pascalCase(id)
      const c = t.categories[id].light
      return [
        def(`notionCat${P}Fg`, c.fg, `${id} fg: ${c.fg}`),
        def(`notionCat${P}Text`, c.text, `${id} text on tint: ${c.text}`),
        def(`notionCat${P}Bg`, c.bg, `${id} bg: ${c.bg} on ${bgHex}`),
      ]
    }),
    ``,
    `% --- Semantic Status Triads (fg + bg + border pre-composited on #FFFFFF) ---`,
    ...statusIds.flatMap((id) => {
      const P = pascalCase(id)
      const s = t.statuses[id].light
      return [
        def(`notionStatus${P}Fg`, s.fg, `${id} fg: ${s.fg}`),
        def(`notionStatus${P}Bg`, s.bg, `${id} bg: ${s.bg} on ${bgHex}`),
        def(`notionStatus${P}Border`, s.border, `${id} border: ${s.border} on ${bgHex}`),
      ]
    }),
    ``,
    `\\endinput`,
    ``,
  ].join('\n')
}

async function main() {
  const raw = await readFile(SOURCE_PATH, 'utf8')
  const tokens = JSON.parse(raw)

  const targets = [
    ['core/generated/tokens.css', generateCss(tokens)],
    ['core/generated/tokens.ts', generateTs(tokens)],
    ['frameworks/vue-ts/styles/element-plus-bridge.css', generateVueElementPlusCss(tokens)],
    ['frameworks/swift/Sources/NotionStyleKit/GeneratedTokens.swift', generateSwift(tokens)],
    ['frameworks/csharp/NotionStyle.Wpf/Themes/NotionTokens.Light.xaml', generateWpfXaml(tokens, 'light')],
    ['frameworks/csharp/NotionStyle.Wpf/Themes/NotionTokens.Dark.xaml', generateWpfXaml(tokens, 'dark')],
    ['frameworks/fastapi/notion_style_api/tokens.py', generatePython(tokens)],
    ['frameworks/latex/notion-tokens.sty', generateLatex(tokens)],
  ]

  let staleCount = 0
  for (const [relPath, content] of targets) {
    const absPath = resolve(ROOT, relPath)
    if (CHECK_MODE) {
      const existing = await readFile(absPath, 'utf8').catch(() => '')
      if (existing !== content) {
        console.error(`[STALE] ${relPath}`)
        staleCount += 1
      }
    } else {
      await mkdir(dirname(absPath), { recursive: true })
      await writeFile(absPath, content, 'utf8')
      console.log(`[WROTE] ${relPath}`)
    }
  }

  if (CHECK_MODE) {
    if (staleCount > 0) {
      console.error(`\n${staleCount} generated file(s) out of sync with core/tokens.json. Run: node scripts/build-tokens.mjs`)
      process.exit(1)
    }
    console.log(`All ${targets.length} generated token files match core/tokens.json.`)
  }
}

main().catch((err) => {
  console.error(err)
  process.exit(1)
})
