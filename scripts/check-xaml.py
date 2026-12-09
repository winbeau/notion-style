#!/usr/bin/env python3
"""Static check for the WPF theme dictionaries (no .NET SDK required).

Verifies that the three XAML files are well-formed and that every
{StaticResource K} / {DynamicResource K} used by NotionControls.xaml resolves:
dynamic keys must exist in BOTH token dictionaries (or in the controls file),
static keys must be defined earlier in the controls file or in both token files.

Usage: python3 scripts/check-xaml.py
"""
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

THEMES = Path(__file__).resolve().parent.parent / "frameworks/csharp/NotionStyle.Wpf/Themes"
X = "{http://schemas.microsoft.com/winfx/2006/xaml}"


def keys_in_order(path: Path) -> list[str]:
    root = ET.parse(path).getroot()  # raises on malformed XML
    return [el.attrib[X + "Key"] for el in root.iter() if X + "Key" in el.attrib]


def main() -> int:
    light = set(keys_in_order(THEMES / "NotionTokens.Light.xaml"))
    dark = set(keys_in_order(THEMES / "NotionTokens.Dark.xaml"))
    problems: list[str] = []
    if light != dark:
        problems.append(f"token keys differ between themes: {sorted(light ^ dark)}")
    tokens = light & dark

    controls_path = THEMES / "NotionControls.xaml"
    controls = keys_in_order(controls_path)
    dupes = {k for k in controls if controls.count(k) > 1}
    if dupes:
        problems.append(f"duplicate x:Key in NotionControls.xaml: {sorted(dupes)}")

    text = controls_path.read_text(encoding="utf-8")
    text = re.sub(r"<!--.*?-->", lambda m: " " * len(m.group(0)), text, flags=re.S)
    defined_at = {k: text.find(f'x:Key="{k}"') for k in controls}
    for m in re.finditer(r"\{(StaticResource|DynamicResource)\s+([^}\s]+)\}", text):
        kind, key = m.groups()
        if key in tokens:
            continue
        if key in defined_at:
            if kind == "StaticResource" and defined_at[key] > m.start():
                problems.append(f"StaticResource {key} is used before it is defined")
            continue
        line = text.count("\n", 0, m.start()) + 1
        problems.append(f"line {line}: {kind} {key} is not defined")

    for p in problems:
        print("FAIL", p)
    if not problems:
        print(f"OK  {len(tokens)} token keys per theme, {len(controls)} control resources, all references resolve")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
