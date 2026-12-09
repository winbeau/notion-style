---
name: notion-style-csharp
description: >-
  Builds and themes C# / .NET 8 WPF and WinUI desktop applications in the Notion-Style
  paradigm (distilled from FastFinder and Panthera-WAM). Provides auto-generated Light/Dark
  XAML ResourceDictionaries (NotionTokens.Light/Dark.xaml), NotionControls.xaml DynamicResource
  styles, NotionThemeManager runtime switcher, MVVM RelayCommand/AsyncRelayCommand, and
  FastAPI-compatible NotionApiClient. Use when authoring C# or XAML desktop UI.
---

# Notion-Style for C# (.NET 8 WPF / WinUI)

Use this skill when building Windows desktop tools or terminals in C# / WPF (standalone or alongside `WPF-UI` `lepo.co/wpfui`). Also adhere to [`notion-style-core`](../notion-style-core/SKILL.md).

## 1. XAML ResourceDictionary Setup (`App.xaml`)

Merge [`NotionTokens.Light.xaml`](../../frameworks/csharp/NotionStyle.Wpf/Themes/NotionTokens.Light.xaml) and [`NotionControls.xaml`](../../frameworks/csharp/NotionStyle.Wpf/Themes/NotionControls.xaml) into `Application.Resources`:

```xml
<Application.Resources>
    <ResourceDictionary>
        <ResourceDictionary.MergedDictionaries>
            <ResourceDictionary Source="pack://application:,,,/NotionStyle.Wpf;component/Themes/NotionTokens.Light.xaml" />
            <ResourceDictionary Source="pack://application:,,,/NotionStyle.Wpf;component/Themes/NotionControls.xaml" />
        </ResourceDictionary.MergedDictionaries>
    </ResourceDictionary>
</Application.Resources>
```

At startup in `App.xaml.cs`, call `NotionThemeManager.Apply(NotionThemeMode.System)` ([`NotionThemeManager.cs`](../../frameworks/csharp/NotionStyle.Wpf/Infrastructure/NotionThemeManager.cs)) to follow Windows 11 `AppsUseLightTheme` or toggle Light/Dark live at runtime.

## 2. Reusable XAML & C# Building Blocks

From [`frameworks/csharp/NotionStyle.Wpf/`](../../frameworks/csharp/NotionStyle.Wpf/):

- **Layout as Guidance**: Use WPF `Grid` split columns, toolbar status pills, and `NotionEyebrowTextStyle` headers to guide the operator spatially; avoid wordy instructional `TextBlock` paragraphs.
- **Always bind brushes via `{DynamicResource Notion.*.Brush}`** (never `{StaticResource}`) inside views and control templates so runtime Light/Dark switching updates open windows immediately.
- **Core Styles** ([`NotionControls.xaml`](../../frameworks/csharp/NotionStyle.Wpf/Themes/NotionControls.xaml)): cards (`NotionCardBorderStyle`, `NotionSubtleCardBorderStyle`, `NotionDividerStyle`), text (`NotionDisplayHeadingStyle`, `NotionSerifHeadingStyle`, `NotionHeadlineTextStyle`, `NotionBodyTextStyle`, `NotionMutedBodyStyle`, `NotionCaptionTextStyle`, `NotionEyebrowTextStyle`, `NotionMonoTextStyle`), buttons (`NotionPrimaryButtonStyle`, `NotionQuietButtonStyle`, `NotionDangerButtonStyle`, `NotionGhostButtonStyle`, `NotionIconButtonStyle`, `NotionLinkButtonStyle`), inputs (`NotionInputBoxStyle`, `NotionTextEditorStyle`, `NotionCheckBoxStyle`, `NotionSwitchStyle` for `ToggleButton`, `NotionTabItemStyle`), pills as `Border` + `TextBlock` pairs (`NotionBadge…`, `NotionStatus<Success|Warning|Danger|Info|Neutral>Pill…`, `NotionCat<Research|…|Life>Pill…`), the triad (`NotionSkeletonBarStyle`, `NotionEmptyStateStyle` / `NotionErrorStateStyle` for `HeaderedContentControl`), `NotionCallout<Status>BorderStyle`, `NotionProgressBarStyle`, `NotionToastBorderStyle`, `NotionCodeBlockBorderStyle` / `NotionCodeTextStyle` / `NotionInlineCodeTextStyle`. Sizes, font sizes, shadows and the disabled opacity come from `Notion.Layout.*`, `Notion.FontSize.*`, `Notion.Shadow.*`, `Notion.Opacity.Disabled`; hover and pressed composite `Notion.Interaction.*` and keyboard focus shows a 3px `Notion.FocusRing` halo.
- **No .NET SDK at hand?** `python3 scripts/check-xaml.py` checks that both token dictionaries define the same keys and that every resource reference in `NotionControls.xaml` resolves.
- **MVVM Commands**: [`RelayCommand.cs`](../../frameworks/csharp/NotionStyle.Wpf/Infrastructure/RelayCommand.cs) provides `RelayCommand` and non-reentrant `AsyncRelayCommand`.
- **API Client**: [`NotionApiClient.cs`](../../frameworks/csharp/NotionStyle.Wpf/Api/NotionApiClient.cs) configures `JsonNamingPolicy.CamelCase`, `CursorPage<T>`, and parses FastAPI `{"detail": "..."}` errors into `NotionApiException`.
