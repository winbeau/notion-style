"""AUTO-GENERATED FROM core/tokens.json — DO NOT EDIT DIRECTLY.

Provides canonical Notion-Style palette & typography tokens for FastAPI backends:
- Server-rendered status / OpenAPI docs pages
- Transactional HTML emails & SVG/PDF report badges
- Shared CategoryId / StatusId Literal types aligned byte-for-byte with TS/Swift/C#
"""
from __future__ import annotations

from dataclasses import dataclass
from typing import Final, Literal

CategoryId = Literal["research", "course", "recommend", "competition", "kaggle", "tools", "life"]
StatusId = Literal["success", "warning", "danger", "info", "neutral"]

CATEGORY_IDS: Final[tuple[CategoryId, ...]] = ("research", "course", "recommend", "competition", "kaggle", "tools", "life",)
STATUS_IDS: Final[tuple[StatusId, ...]] = ("success", "warning", "danger", "info", "neutral",)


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
    bg="#ffffff",
    bg_subtle="#f7f6f3",
    bg_hover="#f1f1ef",
    bg_elevated="#ffffff",
    text="#37352f",
    text_muted="#72716e",
    text_faint="#8f8e8b",
    border="#edece9",
    border_strong="#dcdad4",
    primary="#37352f",
    primary_hover="#25231f",
    primary_fg="#ffffff",
    link="#0172cf",
    focus="#2383e2",
    border_control="#8f8e8b",
    code_inline_bg="rgba(135, 131, 120, 0.15)",
    code_inline_fg="#c12d35",
    interaction_hover="rgba(55, 53, 47, 0.05)",
    interaction_selected="rgba(55, 53, 47, 0.08)",
    interaction_pressed="rgba(55, 53, 47, 0.12)",
    focus_ring="rgba(35, 131, 226, 0.28)",
    chart_primary="#2383e2",
    chart_secondary="#2fa492",
    chart_grid="#edece9",
    chart_categorical=("#2383e2", "#2fa492", "#e03e3e", "#9065b0", "#d9730d", "#b8405e", "#be8947",),
    shadow_card="0 1px 2px rgba(0, 0, 0, 0.04)",
    shadow_panel="0 8px 24px rgba(55, 53, 47, 0.06)",
    shadow_dialog="0 14px 40px rgba(55, 53, 47, 0.12)",
)

DARK_PALETTE: Final[ThemePalette] = ThemePalette(
    bg="#0d1117",
    bg_subtle="#161b22",
    bg_hover="#1c2128",
    bg_elevated="#21262d",
    text="#e6edf3",
    text_muted="#8b949e",
    text_faint="#6e7681",
    border="#30363d",
    border_strong="#444c56",
    primary="#388bfd",
    primary_hover="#58a6ff",
    primary_fg="#0d1117",
    link="#58a6ff",
    focus="#388bfd",
    border_control="#6e7681",
    code_inline_bg="rgba(110, 118, 129, 0.22)",
    code_inline_fg="#ff7b72",
    interaction_hover="rgba(177, 186, 196, 0.08)",
    interaction_selected="rgba(177, 186, 196, 0.12)",
    interaction_pressed="rgba(177, 186, 196, 0.16)",
    focus_ring="rgba(56, 139, 253, 0.35)",
    chart_primary="#52a0f8",
    chart_secondary="#3fb950",
    chart_grid="#30363d",
    chart_categorical=("#52a0f8", "#3fb950", "#d9312f", "#b080f2", "#e57e32", "#e86aac", "#c5924b",),
    shadow_card="0 1px 3px rgba(0, 0, 0, 0.32), 0 0 0 1px rgba(255, 255, 255, 0.04)",
    shadow_panel="0 8px 24px rgba(0, 0, 0, 0.42)",
    shadow_dialog="0 16px 48px rgba(0, 0, 0, 0.56)",
)

CATEGORY_LABELS: Final[dict[CategoryId, str]] = {
    "research": "科研",
    "course": "课程",
    "recommend": "推免",
    "competition": "竞赛",
    "kaggle": "数据",
    "tools": "工具",
    "life": "日常",
}

STATUS_LABELS: Final[dict[StatusId, str]] = {
    "success": "通过 / 正常",
    "warning": "提示 / 待处理",
    "danger": "异常 / 拒绝",
    "info": "说明 / 信息",
    "neutral": "归档 / 锁定",
}

LIGHT_CATEGORY_COLORS: Final[dict[CategoryId, CategoryColors]] = {
    "research": CategoryColors(fg="#e03e3e", text="#c72129", bg="rgba(224, 62, 62, 0.12)"),
    "course": CategoryColors(fg="#d9730d", text="#a25404", bg="rgba(217, 115, 13, 0.12)"),
    "recommend": CategoryColors(fg="#9065b0", text="#80569f", bg="rgba(144, 101, 176, 0.12)"),
    "competition": CategoryColors(fg="#b8405e", text="#b23a59", bg="rgba(184, 64, 94, 0.12)"),
    "kaggle": CategoryColors(fg="#0b6e99", text="#096d98", bg="rgba(11, 110, 153, 0.12)"),
    "tools": CategoryColors(fg="#0f7b6c", text="#037365", bg="rgba(15, 123, 108, 0.12)"),
    "life": CategoryColors(fg="#b5926a", text="#85643e", bg="rgba(181, 146, 106, 0.12)"),
}

DARK_CATEGORY_COLORS: Final[dict[CategoryId, CategoryColors]] = {
    "research": CategoryColors(fg="#f85149", text="#fd564d", bg="rgba(248, 81, 73, 0.16)"),
    "course": CategoryColors(fg="#f0883e", text="#f0883e", bg="rgba(240, 136, 62, 0.16)"),
    "recommend": CategoryColors(fg="#bc8cff", text="#bc8cff", bg="rgba(188, 140, 255, 0.16)"),
    "competition": CategoryColors(fg="#f778ba", text="#f778ba", bg="rgba(247, 120, 186, 0.16)"),
    "kaggle": CategoryColors(fg="#58a6ff", text="#58a6ff", bg="rgba(88, 166, 255, 0.16)"),
    "tools": CategoryColors(fg="#3fb950", text="#3fb950", bg="rgba(63, 185, 80, 0.16)"),
    "life": CategoryColors(fg="#d4a76a", text="#d4a76a", bg="rgba(212, 167, 106, 0.16)"),
}

LIGHT_STATUS_COLORS: Final[dict[StatusId, StatusColors]] = {
    "success": StatusColors(fg="#0f5e54", bg="rgba(15, 123, 108, 0.12)", border="rgba(15, 123, 108, 0.32)"),
    "warning": StatusColors(fg="#876706", bg="rgba(223, 171, 1, 0.12)", border="rgba(223, 171, 1, 0.32)"),
    "danger": StatusColors(fg="#b91c1c", bg="rgba(224, 62, 62, 0.12)", border="rgba(224, 62, 62, 0.32)"),
    "info": StatusColors(fg="#096d98", bg="rgba(11, 110, 153, 0.12)", border="rgba(11, 110, 153, 0.32)"),
    "neutral": StatusColors(fg="#6c6b68", bg="rgba(155, 154, 151, 0.10)", border="rgba(155, 154, 151, 0.28)"),
}

DARK_STATUS_COLORS: Final[dict[StatusId, StatusColors]] = {
    "success": StatusColors(fg="#3fb950", bg="rgba(63, 185, 80, 0.15)", border="rgba(63, 185, 80, 0.35)"),
    "warning": StatusColors(fg="#d29922", bg="rgba(210, 153, 34, 0.15)", border="rgba(210, 153, 34, 0.35)"),
    "danger": StatusColors(fg="#fc554c", bg="rgba(248, 81, 73, 0.15)", border="rgba(248, 81, 73, 0.35)"),
    "info": StatusColors(fg="#58a6ff", bg="rgba(88, 166, 255, 0.15)", border="rgba(88, 166, 255, 0.35)"),
    "neutral": StatusColors(fg="#8b949e", bg="rgba(110, 118, 129, 0.12)", border="rgba(110, 118, 129, 0.30)"),
}

RADII: Final[dict[str, int]] = {"xs": 4, "sm": 6, "md": 8, "lg": 12, "xl": 16, "pill": 9999}
SPACING: Final[dict[str, float]] = {"xxs": 2, "xs": 4, "sm": 6, "md": 8, "lg": 12, "xl": 16, "xxl": 24, "xxxl": 32}
FONT_SIZES_PX: Final[dict[str, float]] = {"display": 32, "title": 24, "headline": 18, "body": 15, "control": 14, "callout": 13, "caption": 12, "mono": 13}
MOTION_MS: Final[dict[str, int]] = {"fast": 150, "spring": 220}


def notion_status_page_css() -> str:
    """Minimal self-contained CSS snippet for FastAPI HTML status / docs pages."""
    return (
        f":root{{color-scheme:light dark;--bg:{LIGHT_PALETTE.bg};--bg-subtle:{LIGHT_PALETTE.bg_subtle};--fg:{LIGHT_PALETTE.text};--muted:{LIGHT_PALETTE.text_muted};--border:{LIGHT_PALETTE.border};--link:{LIGHT_PALETTE.link};--shadow:{LIGHT_PALETTE.shadow_card};}}"
        f"@media (prefers-color-scheme:dark){{:root{{--bg:{DARK_PALETTE.bg};--bg-subtle:{DARK_PALETTE.bg_subtle};--fg:{DARK_PALETTE.text};--muted:{DARK_PALETTE.text_muted};--border:{DARK_PALETTE.border};--link:{DARK_PALETTE.link};--shadow:{DARK_PALETTE.shadow_card};}}}}"
        "body{margin:0;padding:48px 24px;background:var(--bg-subtle);color:var(--fg);"
        "font-family:'Inter Tight', 'Geist', 'PingFang SC', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;line-height:1.6;-webkit-font-smoothing:antialiased;}"
        ".card{max-width:720px;margin:0 auto;padding:28px 32px;background:var(--bg);"
        "border:1px solid var(--border);border-radius:12px;box-shadow:var(--shadow);}"
        "h1{font-family:'Source Serif 4', 'Noto Serif SC', Georgia, 'Songti SC', serif;margin:0 0 8px;font-size:1.75rem;}"
        "a{color:var(--link);}.muted{color:var(--muted);}"
    )
