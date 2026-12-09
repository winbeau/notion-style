---
name: notion-style-swift
description: >-
  Designs and builds native macOS and iOS apps in Swift (SwiftUI & AppKit) following the
  Notion-Style paradigm (distilled from email-sift, pptx-precise-mac and WinterCampTracker).
  Provides the NotionStyleKit Swift Package: dynamic Aqua/DarkAqua NotionTokens with
  interaction.* hover/selected/pressed overlays, row/card/ghost/icon/link button styles,
  token-driven inputs (NotionTextField, NotionTextEditor, NotionMenuPicker, switch/checkbox
  toggle styles, NotionTabBar), NotionDataTable, NotionWindowChrome, Charts axis/palette
  helpers, and a Sendable NotionAPIClient actor. Use when writing SwiftUI or AppKit code,
  and before replacing any native macOS control with a flat Notion-style one.
---

# Notion-Style for Swift (SwiftUI & AppKit)

Use this skill when building macOS or iOS applications in Swift. Also adhere to [`notion-style-core`](../notion-style-core/SKILL.md).

## 1. Integrate `NotionStyleKit`

Add [`frameworks/swift`](../../frameworks/swift/Package.swift) as a local Swift Package dependency. If the app must build without this repo, **vendor** the package with an rsync script that has a `--check` mode, and run that check in the app's build script so the copy cannot silently fork. Do not copy individual files into the app target and edit them there.

| File | What it gives you |
|---|---|
| [`GeneratedTokens.swift`](../../frameworks/swift/Sources/NotionStyleKit/GeneratedTokens.swift) | Compiled from `core/tokens.json`. `NSColor(name:dynamicProvider:)` / `UIColor(dynamicProvider:)`, so every `NotionTokens.Colors.*` (alias `NotionColors`) follows Aqua ↔ DarkAqua live. Includes `interactionHover/Selected/Pressed`, `focusRing`, `borderControl`, `chartCategorical`, plus `NotionTokens.FontSize` / `Spacing` / `Shadow` (`.notionShadow(_:)`) / `Opacity.disabled` / `Motion`. |
| [`Interaction.swift`](../../frameworks/swift/Sources/NotionStyleKit/Interaction.swift) | `NotionMotion` (`fast` 150ms, `spring` 220ms, both read from `NotionTokens.Motion`; `hover` is an alias of `fast`; Reduce-Motion aware), `NotionInteractionState`, `.notionHover(isSelected:cornerRadius:cursor:)`, `.notionRevealOnHover()`, `.notionCursor(_:)`, `NotionRowButtonStyle`, `NotionCardButtonStyle`. |
| [`Components.swift`](../../frameworks/swift/Sources/NotionStyleKit/Components.swift) | `NotionControlSize` (26 / 32 / 36pt), `NotionPrimaryButtonStyle`, `NotionQuietButtonStyle`, `NotionGhostButtonStyle`, `NotionIconButtonStyle`, `NotionLinkButtonStyle`, `NotionCompactLabelStyle`, `NotionCard`, pills, eyebrow, the Three-State Triad (`NotionLoadingSkeleton`, `NotionEmptyState`, `NotionErrorState`). |
| [`Controls.swift`](../../frameworks/swift/Sources/NotionStyleKit/Controls.swift) | `NotionTextField`, `NotionTextEditor`, `NotionMenuButton`, `NotionMenuPicker`, `NotionSwitchToggleStyle`, `NotionCheckboxToggleStyle`, `NotionCheckboxGlyph`, `NotionTabBar`, `NotionChipButtonStyle`. |
| [`Layout.swift`](../../frameworks/swift/Sources/NotionStyleKit/Layout.swift) | `NotionFont` type scale (display 30 serif → caption 11), `NotionDivider`, `NotionSectionHeader`, `NotionProgressBar`, `NotionBadge`, `NotionStat` / `NotionStatStrip`, `NotionToast`, `NotionFormField`, `NotionFormSection`, `NotionSheetScaffold`, `NotionFlowLayout`. |
| [`DataTable.swift`](../../frameworks/swift/Sources/NotionStyleKit/DataTable.swift) | `NotionTableColumn` (`.fixed` / `.flexible(min:)`), `NotionTableRowLayout` (a `Layout` that keeps header and rows on identical x positions), `NotionDataTable`. |
| [`WindowChrome.swift`](../../frameworks/swift/Sources/NotionStyleKit/WindowChrome.swift) | `.notionWindowChrome(title:)` (macOS) and `.notionSurface(_:)` (cross-platform edge-to-edge background). |
| [`Charts.swift`](../../frameworks/swift/Sources/NotionStyleKit/Charts.swift) | `NotionChartPalette.categorical` / `.muted`, `NotionAxis.marks(showsGrid:showsLabels:)`. |
| [`WorkspaceComponents.swift`](../../frameworks/swift/Sources/NotionStyleKit/WorkspaceComponents.swift) | `NotionCallout`, `NotionPropertyRow`, `NotionCheckboxRow(isChecked:title:subtitle:trailing:detail:)`, `NotionSidebarRow`. |
| [`Editorial.swift`](../../frameworks/swift/Sources/NotionStyleKit/Editorial.swift) | `NotionCodeBlock` (language tag, title, copy), `NotionArticleCard` + `NotionArticleCardData`, and the long-form set `NotionProse`, `NotionProseHeading`, `NotionProseParagraph`, `NotionInlineCode`, `NotionBlockquote`. |
| [`APIClient.swift`](../../frameworks/swift/Sources/NotionStyleKit/APIClient.swift) | `NotionAPIClient` actor: `.iso8601`, Bearer auth, `NotionCursorPage<T>`, FastAPI `{"detail": …}` → `LocalizedError`. |

## 2. Interaction Model (hover is not optional)

- **Every clickable surface has four distinct states**: idle (transparent), hovered, selected, pressed. They are translucent `interaction.*` ink overlays, never the opaque `bgHover`, so the same style is visible on `bg`, `bgSubtle` (sidebars) and `bgElevated` (popovers).
- **Pick by surface, not by taste**:
  - list / sidebar / table / option rows → `NotionRowButtonStyle(isSelected:)`
  - clickable cards → `NotionCardButtonStyle()` (constant hairline, overlay only)
  - toolbar text actions → `NotionGhostButtonStyle`; toolbar glyphs → `NotionIconButtonStyle`
  - one primary action per view → `NotionPrimaryButtonStyle`; secondary bordered → `NotionQuietButtonStyle`
  - inline URLs / file actions → `NotionLinkButtonStyle` (underline + pointing hand on hover)
  - rows hosting their own inline buttons → `.notionHover()` on the row, not a wrapping `Button`
- **Secondary row actions appear on hover** (`.notionRevealOnHover()`): copy, delete, open-site. Keep the row's primary information and status always visible.
- **Cursor**: arrow for rows and cards (as Notion does); pointing hand only for links, via `.notionCursor(.pointingHand)`.
- **Motion**: hover and focus `NotionMotion.fast` (150ms), state changes `NotionMotion.spring`; always route through `NotionMotion.resolved(_:reduceMotion:)`.

## 3. macOS SwiftUI Pitfalls → Kit Fix

| Symptom | Cause | Fix |
|---|---|---|
| Sidebar hover invisible | `bgHover` (#F1F1EF) on `bgSubtle` (#F7F6F3) is ~1.05:1 | `interaction.*` overlays via `NotionRowButtonStyle` / `.notionHover()` |
| Hover and selected look identical | Same fill for both | `NotionInteractionState` precedence: pressed > selected > hovered |
| Cards "flash" on hover | Fill **and** border change together | `NotionCardButtonStyle`: border constant, overlay behind content |
| Hover overlay never shows on a card | `.background(bg)` applied *inside* `.notionHover()` covers the overlay | Order: `content.notionHover().background(bg)` |
| Custom `ButtonStyle` has no hover | `ButtonStyle` cannot own `@State` | Put `@State isHovered` in a private `View` body struct (kit pattern) |
| `Menu` shows a native bezel, drops the custom label, or adds `⌄ label ⌄` | `.menuStyle(.borderlessButton)` restyles the label | `NotionMenuButton`: `.menuStyle(.button)` + `.buttonStyle(.plain)` + `.menuIndicator(.hidden)`, hover tracked *outside* the `Menu` |
| `Picker` renders an Aqua pop-up | `.pickerStyle(.menu)` is AppKit-backed | `NotionMenuPicker`: an inline `Picker` inside `NotionMenuButton`, so the current option still gets a checkmark |
| TextField has a bezel, a blue focus ring, grey prompt you can't recolor | `.roundedBorder` + system focus effect; macOS ignores prompt colors | `NotionTextField`: `.plain` style, `.focusEffectDisabled()`, custom placeholder `Text`, `focusRing` token halo |
| `TextEditor` paints an opaque white/black box | Backing `NSTextView` draws its own background | `NotionTextEditor`: `.scrollContentBackground(.hidden)` + token surface |
| Checkbox / switch use the system accent | `.toggleStyle(.checkbox/.switch)` | `NotionCheckboxToggleStyle` / `NotionSwitchToggleStyle` |
| `Form { }` shows grouped inset grey boxes | `.formStyle(.grouped)` default on macOS 14+ | `ScrollView` + `NotionFormSection` + `NotionFormField` |
| Grey titlebar band + separator above content | Window toolbar background and baseline separator | `.notionWindowChrome(title:)` (`.toolbarBackground(.hidden, for: .windowToolbar)` + transparent titlebar + `fullSizeContentView` + no separator); leave `NotionWindowChrome.titlebarHeight` clear for the traffic lights |
| Clicking a trailing badge/button in a row toggles the row | A whole-row `Button` swallows nested buttons | `NotionCheckboxRow` wraps only glyph + title; actions go in `trailing` / `detail` |
| Cursor stays a pointing hand after a list re-filters | `NSCursor.push()` without a matching pop on disappear | `.notionCursor(.pointingHand)` (balanced, pops on disappear) |
| `struct MyAxis: AxisContent` does not compile | `AxisContent` can't be adopted by custom types | Factory function: `NotionAxis.marks()` |
| Header and row columns drift apart | Hand-copied `.frame(width:)` per cell | One `[NotionTableColumn]` shared by header and rows via `NotionTableRowLayout` |
| A symbol renders as text ("格式") in zh-Hans | Some SF Symbols (`textformat`) are localized glyphs | Use non-localized symbols (`doc.text`) for table/column icons |
| VoiceOver reads an icon button wrong (moon → "Do Not Disturb") | Symbol name used as the label | Always add `.accessibilityLabel` and `.help` to icon-only buttons |

## 4. Layout & Copy Guardrails

- **Layout as Guidance**: Prefer `NavigationSplitView`/split layouts, property rows, tab bars and section headers with counts over explanatory paragraphs. No English eyebrows on a Chinese UI, no "how to use this page" copy.
- **One primary action per view**; everything else ghost/quiet/link. Galleries never repeat a primary button per card.
- **Type scale**: use `NotionFont` only; display 30 serif bold for page titles, 13pt body, 12–12.5pt controls, 11pt captions, mono for dates/counts/IDs.
- **Densities**: control heights from `NotionControlSize`; sidebar rows 30pt; table rows ~44pt with hairline dividers.
- Always attach `.contentShape(Rectangle())` inside custom `ButtonStyle`s on macOS so clicks outside glyph bounds still register (the kit styles already do).

## 5. Verify

- `cd frameworks/swift && swift test`, and build for iOS too (`xcodebuild -scheme NotionStyleKit -destination 'generic/platform=iOS' build`) because the package declares iOS 17.
- Screenshot light **and** dark. For deterministic captures without stealing focus, render views offscreen: host them in a borderless `NSWindow` at a negative origin, set `window.appearance`, then `cacheDisplay(in:to:)`. To capture hover, make the window key-capable and send `mouseEntered` + `mouseMoved` to the hosting view's tracking-area owners. Pass the appearance with `-<defaultsKey> dark` (argument domain) so the user's saved preference is untouched.
