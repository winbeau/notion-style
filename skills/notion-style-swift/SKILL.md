---
name: notion-style-swift
description: >-
  Designs and builds native macOS and iOS apps in Swift (SwiftUI & AppKit) following the
  Notion-Style paradigm (distilled from email-sift and pptx-precise-mac). Provides NotionStyleKit
  Swift Package with dynamic Aqua/DarkAqua NotionTokens, NotionCard, NotionCategoryPill,
  NotionStatusPill, NotionPrimaryButtonStyle/NotionQuietButtonStyle, NotionEmptyState, and
  Sendable NotionAPIClient actor. Use when writing SwiftUI or AppKit code.
---

# Notion-Style for Swift (SwiftUI & AppKit)

Use this skill when building macOS or iOS applications in Swift. Also adhere to [`notion-style-core`](../notion-style-core/SKILL.md).

## 1. Integrate `NotionStyleKit`

Add [`frameworks/swift`](../../frameworks/swift/Package.swift) as a local Swift Package dependency or copy `Sources/NotionStyleKit/*.swift` into your app target:

- [`GeneratedTokens.swift`](../../frameworks/swift/Sources/NotionStyleKit/GeneratedTokens.swift): Auto-compiled from `core/tokens.json`. Uses `NSColor(name:dynamicProvider:)` on macOS and `UIColor(dynamicProvider:)` on iOS so every `NotionTokens.Colors.*` (`NotionColors` alias — including `lineStrong`, `highlightFlashBg`, `chartPrimary`, `chartSecondary`, `chartGrid`), `NotionCategory`, and `NotionStatus` adapts live between Light (warm paper) and Dark (neutral slate) system appearances.
- [`Components.swift`](../../frameworks/swift/Sources/NotionStyleKit/Components.swift):
  - `NotionEyebrow("WORKSPACE")` — `10.5pt` monospaced uppercase section label (`1.2pt` tracking).
  - `NotionCard(subtle:padding:)` — `1px` `NotionTokens.Colors.border` stroke + dark-mode-aware shadow (`0.04` light / `0.32` dark).
  - `NotionCategoryPill(.research)` & `NotionStatusPill(.success, label: "Ready")`.
  - `NotionPrimaryButtonStyle()` & `NotionQuietButtonStyle()` — `0.985` tactile press scale + `.contentShape(Rectangle())` so the entire padded area is clickable on macOS.
  - Three-State Triad (`PARADIGM.md` §3.1): `NotionLoadingSkeleton(preset:count:)`, `NotionEmptyState(systemImage:title:message:actionTitle:action:)`, and `NotionErrorState(title:message:retryTitle:onRetry:)`.
- [`WorkspaceComponents.swift`](../../frameworks/swift/Sources/NotionStyleKit/WorkspaceComponents.swift):
  - `NotionCallout(_:tone:title:systemImage:)` — 5 semantic tones (`neutral`, `info`, `success`, `warning`, `danger`) with `1px` hairline border and tinted surface.
  - `NotionPropertyRow(_:value:systemImage:labelWidth:)` — Notion page metadata key-value row with fixed muted label width + trailing value slot.
  - `NotionCheckboxRow(isChecked:title:subtitle:trailing:)` — `16×16` rounded-xs square checkbox, accent checked fill, muted strikethrough title, and optional trailing badge.
  - `NotionSidebarRow(_:systemImage:badge:isSelected:action:)` — workspace sidebar navigation row with flat `--bg-hover` active highlight.
- [`APIClient.swift`](../../frameworks/swift/Sources/NotionStyleKit/APIClient.swift): `NotionAPIClient` actor with `.iso8601` dates, Bearer auth header, `NotionCursorPage<T>`, and FastAPI `{"detail": "..."}` decoding into `LocalizedError`.

## 2. macOS Ergonomics Guardrails

- **Layout as Guidance**: Prefer macOS `HSplitView` / `NavigationSplitView`, inspector sidebars, and `NotionEyebrow` + inline status pills over explanatory description blocks.
- Always attach `.contentShape(Rectangle())` inside custom `ButtonStyle`s on macOS so clicks outside glyph bounds still register.
- Keep desktop window typography crisp: `12.5–13.5pt` body/controls, `20–26pt` `.semibold` window headers, `11pt` monospaced log panes (`AppKit` `NSTextView` or SwiftUI `ScrollView`).
- Verify compilation and unit tests with `swift test` before finishing.
