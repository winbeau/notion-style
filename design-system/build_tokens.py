#!/usr/bin/env python3
"""Mirror of notion-style/core/tokens.json in the Design System file format.

Every value is read from the repository; this script never writes outside design-system/.
Outputs (under OUT): tokens.json, 01-tokens.md, and build artefacts in GEN/out.
"""
import datetime, json, os, re, subprocess, sys

GEN = os.path.dirname(os.path.abspath(__file__))
REPO = os.environ.get('NS_REPO') or os.path.dirname(GEN)
OUT = os.environ.get('NS_DS_OUT') or os.path.join(GEN, 'project')
TMP = os.path.join(GEN, '.out')
os.makedirs(OUT, exist_ok=True)
os.makedirs(TMP, exist_ok=True)

T = json.load(open(f'{REPO}/core/tokens.json', encoding='utf-8'))
CSS = open(f'{REPO}/core/generated/tokens.css', encoding='utf-8').read()
SWIFT = open(f'{REPO}/frameworks/swift/Sources/NotionStyleKit/GeneratedTokens.swift', encoding='utf-8').read()
XAML = open(f'{REPO}/frameworks/csharp/NotionStyle.Wpf/Themes/NotionTokens.Light.xaml', encoding='utf-8').read()
PY = open(f'{REPO}/frameworks/fastapi/notion_style_api/tokens.py', encoding='utf-8').read()

def _git(*args):
    try:
        return subprocess.run(['git', '-C', REPO, *args], capture_output=True, text=True, check=True).stdout.strip()
    except Exception:
        return ''

# The mirror is committed together with the sources it reads, so it names the branch, not a commit hash.
COMMIT = os.environ.get('NS_REF') or _git('rev-parse', '--abbrev-ref', 'HEAD') or 'main'
SYNCED = os.environ.get('NS_SYNCED') or datetime.date.today().isoformat()

# ---------------------------------------------------------------- repo tokens.css -> per-theme var map
def css_block(selector):
    m = re.search(re.escape(selector) + r'\s*\{(.*?)\n\}', CSS, re.S)
    body = m.group(1)
    out = {}
    for name, val in re.findall(r'(--[a-z0-9-]+):\s*([^;]+);', body):
        out[name] = val.strip()
    return out

CSS_LIGHT = css_block(':root')
CSS_DARK = css_block('.dark')

# ---------------------------------------------------------------- theme colour tokens
# (group, key, css var, swift name, wpf key stem, python field, usage)
THEME = [
    ('surface', 'bg', '--color-bg', 'bg', 'Notion.Bg', 'bg', '页面画布、卡片与数据表底色。'),
    ('surface', 'bgSubtle', '--color-bg-subtle', 'bgSubtle', 'Notion.BgSubtle', 'bg_subtle', '次级表面：侧栏、表头、输入框填充、Sheet 底栏。'),
    ('surface', 'bgHover', '--color-bg-hover', 'bgHover', 'Notion.BgHover', 'bg_hover', '不透明填充：骨架条、表格行悬停。放在 bgSubtle 上约 1.05:1，行与卡片的悬停反馈用 interaction.*。旧名 --bg-hover 仍可用。'),
    ('surface', 'bgElevated', '--color-bg-elevated', 'bgElevated', 'Notion.BgElevated', 'bg_elevated', '浮层：弹出菜单、Toast。'),
    ('surface', 'glowWarm', '--brand-panel-glow-warm', 'glowWarm', 'Notion.GlowWarm', None, '品牌面板的暖色光晕，半透明。'),
    ('surface', 'glowCool', '--brand-panel-glow-cool', 'glowCool', 'Notion.GlowCool', None, '品牌面板的冷色光晕，半透明。'),
    ('surface', 'gridLine', '--brand-panel-grid', 'gridLine', 'Notion.GridLine', None, '品牌面板的网格线，半透明。'),
    ('text', 'primary', '--color-text', 'text', 'Notion.Text', 'text', '正文与标题，用在 bg、bgSubtle、bgElevated 上。'),
    ('text', 'muted', '--color-text-muted', 'textMuted', 'Notion.TextMuted', 'text_muted', '次要文字、表头、未选中项，用在 bg、bgSubtle 上。'),
    ('text', 'faint', '--color-text-faint', 'textFaint', 'Notion.TextFaint', 'text_faint', '占位符、计数、时间戳、装饰图标，用在 bg、bgSubtle 上（≥ 3:1）；不承载必须读到的信息。'),
    ('border', 'subtle', '--color-border', 'border', 'Notion.Border', 'border', '1px 发丝边、分割线、进度条轨道。'),
    ('border', 'strong', '--color-border-strong', 'borderStrong', 'Notion.BorderStrong', 'border_strong', '输入框与 quiet 按钮悬停时的边框、空状态虚线框、引用块竖线。旧名 --line-strong 仍可用。'),
    ('border', 'control', '--color-border-control', 'borderControl', 'Notion.BorderControl', 'border_control', '要靠边框本身被识别的控件：未选中的勾选框描边、开关关闭态轨道。与相邻表面 ≥ 3:1。'),
    ('brand', 'primary', '--color-primary', 'primary', 'Notion.Primary', 'primary', '主按钮填充；一屏只出现一次。'),
    ('brand', 'primaryHover', '--color-primary-hover', 'primaryHover', 'Notion.PrimaryHover', 'primary_hover', '主按钮悬停与按下。'),
    ('brand', 'primaryFg', '--color-primary-fg', 'primaryFg', 'Notion.PrimaryFg', 'primary_fg', '主按钮文字，用在 primary、primaryHover 上；也是勾选标记与开关滑块。'),
    ('brand', 'link', '--color-link', 'link', 'Notion.Link', 'link', '内联链接，用在 bg、bgSubtle 上（≥ 4.5:1）；也是开关开启态与勾选框选中态的填充。'),
    ('brand', 'focus', '--color-focus', 'focus', 'Notion.Focus', 'focus', '输入框获得焦点时的 1px 边框。'),
    ('code', 'inlineBg', '--code-inline-bg', 'codeInlineBg', 'Notion.Code.InlineBg', 'code_inline_bg', '行内代码底色，半透明。'),
    ('code', 'inlineFg', '--code-inline-fg', 'codeInlineFg', 'Notion.Code.InlineFg', 'code_inline_fg', '行内代码文字，用在 inlineBg 上。'),
    ('highlight', 'flashBg', '--highlight-flash-bg', 'highlightFlashBg', 'Notion.Highlight.FlashBg', 'highlight_flash_bg', '搜索命中与锚点跳转的高亮底色，半透明。'),
    ('interaction', 'hover', '--interaction-hover', 'interactionHover', 'Notion.Interaction.Hover', None, '悬停叠加层：半透明，叠在 bg、bgSubtle、bgElevated 之上。预览见 InteractionOverlay。'),
    ('interaction', 'selected', '--interaction-selected', 'interactionSelected', 'Notion.Interaction.Selected', None, '选中叠加层：半透明，优先于 hover。预览见 InteractionOverlay。'),
    ('interaction', 'pressed', '--interaction-pressed', 'interactionPressed', 'Notion.Interaction.Pressed', None, '按下叠加层：半透明，优先于 selected。预览见 InteractionOverlay。'),
    ('interaction', 'focusRing', '--focus-ring', 'focusRing', 'Notion.FocusRing', None, '键盘焦点光晕：半透明，3px，绕在所有可聚焦控件外。预览见 InteractionOverlay。'),
    ('chart', 'primary', '--chart-primary', 'chartPrimary', 'Notion.Chart.Primary', 'chart_primary', '单序列图表、进度条填充。旧名 --chart-blue 仍可用。'),
    ('chart', 'secondary', '--chart-secondary', 'chartSecondary', 'Notion.Chart.Secondary', 'chart_secondary', '双序列图表的第二序列、进度条到 100% 时的填充。旧名 --chart-teal 仍可用。'),
    ('chart', 'grid', '--chart-grid', 'chartGrid', 'Notion.Chart.Grid', 'chart_grid', '图表网格线。'),
]
SHADOW = [
    ('card', '--shadow-card', '平面卡片的极轻阴影，始终配 1px 边框。'),
    ('panel', '--shadow-panel', '浮层：弹出菜单、Toast。'),
    ('dialog', '--shadow-dialog', '模态框与 Sheet。'),
]

def has_swift(name):
    return name is not None and re.search(r'static let ' + re.escape(name) + r'\b', SWIFT) is not None

def has_wpf(stem):
    return stem is not None and f'x:Key="{stem}.Brush"' in XAML

def has_py(field):
    return field is not None and re.search(r'^\s+' + re.escape(field) + r': str', PY, re.M) is not None

def norm(v):
    return re.sub(r'\s+', ' ', str(v).strip()).lower()

problems = []      # repo-internal mismatches found while mirroring
coverage = []      # (token path, css, swift, wpf, py)
colors = []
bridge = []        # (repo css var, design-system token name)

def usage_with_names(text, css, swift=None, wpf=None):
    parts = [f'CSS {css}']
    if swift:
        parts.append(f'Swift {swift}')
    if wpf:
        parts.append(f'WPF {wpf}')
    return text + ' ' + ' · '.join(parts)

for group, key, cssvar, swift, wpf, pyf, usage in THEME:
    lv, dv = T['themes']['light'][group][key], T['themes']['dark'][group][key]
    name = f'{group}-{key}'
    if norm(CSS_LIGHT.get(cssvar)) != norm(lv) or norm(CSS_DARK.get(cssvar)) != norm(dv):
        problems.append(f'tokens.css {cssvar} != tokens.json themes.*.{group}.{key}')
    s_ok, w_ok, p_ok = has_swift(swift), has_wpf(wpf), has_py(pyf)
    coverage.append((f'themes.{group}.{key}', cssvar, s_ok, w_ok, p_ok))
    colors.append({'name': name, 'value': {'light': lv, 'dark': dv},
                   'usage': usage_with_names(usage, cssvar,
                                             f'NotionTokens.Colors.{swift}' if s_ok else None,
                                             f'{wpf}.Brush' if w_ok else None)})
    if cssvar != '--' + name:
        bridge.append((cssvar, name))

SERIES_NAMES = ['蓝', '青', '红', '紫', '橙', '玫', '棕']
LCAT, DCAT = T['themes']['light']['chart']['categorical'], T['themes']['dark']['chart']['categorical']
assert len(LCAT) == len(DCAT) == len(SERIES_NAMES)
for i, (lv, dv) in enumerate(zip(LCAT, DCAT), start=1):
    cssvar, name = f'--chart-{i}', f'chart-categorical-{i}'
    if norm(CSS_LIGHT.get(cssvar)) != norm(lv) or norm(CSS_DARK.get(cssvar)) != norm(dv):
        problems.append(f'tokens.css {cssvar} != tokens.json themes.*.chart.categorical[{i - 1}]')
    wpf = f'Notion.Chart.Series{i}'
    s_ok, w_ok = 'chartCategorical' in SWIFT, has_wpf(wpf)
    coverage.append((f'themes.chart.categorical[{i - 1}]', cssvar, s_ok, w_ok, 'chart_categorical' in PY))
    colors.append({'name': name, 'value': {'light': lv, 'dark': dv},
                   'usage': usage_with_names(f'分类图表第 {i} 个系列（{SERIES_NAMES[i - 1]}）。按固定顺序取用，不循环；超过 7 个系列归入「其他」。',
                                             cssvar, f'NotionTokens.Colors.chartCategorical[{i - 1}]' if s_ok else None,
                                             f'{wpf}.Brush' if w_ok else None)})
    bridge.append((cssvar, name))

for cid, c in T['categories'].items():
    for part, cssvar, text in (
        ('fg', f'--cat-{cid}', f'「{c["label"]}」{c["labelEn"]} 分类的强调色：圆点、图标、实心徽标与头像底色。'),
        ('text', f'--cat-{cid}-text', f'「{c["label"]}」{c["labelEn"]} 分类的标签文字，用在同组 bg 上（≥ 4.5:1）。'),
        ('bg', f'--tag-{cid}-bg', f'「{c["label"]}」{c["labelEn"]} 分类标签的底色，半透明，叠在 bg 或 bgSubtle 上。'),
    ):
        lv, dv = c['light'][part], c['dark'][part]
        name = f'category-{cid}-{part}'
        if norm(CSS_LIGHT.get(cssvar)) != norm(lv) or norm(CSS_DARK.get(cssvar)) != norm(dv):
            problems.append(f'tokens.css {cssvar} != tokens.json categories.{cid}.*.{part}')
        cap = cid[0].upper() + cid[1:]
        wpf = f'Notion.Cat.{cap}.{part.capitalize()}'
        w_ok = has_wpf(wpf)
        s_ok = re.search(r'case \.' + cid + r': return NotionDynamicColor', SWIFT) is not None
        coverage.append((f'categories.{cid}.{part}', cssvar, s_ok, w_ok, False))
        colors.append({'name': name, 'value': {'light': lv, 'dark': dv},
                       'usage': usage_with_names(text, cssvar,
                                                 f'NotionCategory.{cid}.{ {"fg": "foreground", "text": "tintForeground", "bg": "tintBackground"}[part] }' if s_ok else None,
                                                 f'{wpf}.Brush' if w_ok else None)})
        bridge.append((cssvar, name))

for sid, s in T['statuses'].items():
    for part, text in (
        ('fg', f'「{s["label"]}」状态的文字、图标与圆点，用在同组 bg 上（≥ 4.5:1）。'),
        ('bg', f'「{s["label"]}」状态的底色，半透明，叠在 bg 或 bgSubtle 上。'),
        ('border', f'「{s["label"]}」状态的 1px 边框，半透明。'),
    ):
        lv, dv = s['light'][part], s['dark'][part]
        name = f'status-{sid}-{part}'
        cssvar = '--' + name
        if norm(CSS_LIGHT.get(cssvar)) != norm(lv) or norm(CSS_DARK.get(cssvar)) != norm(dv):
            problems.append(f'tokens.css {cssvar} != tokens.json statuses.{sid}.*.{part}')
        wpf = f'Notion.Status.{sid.capitalize()}.{part.capitalize()}'
        w_ok = has_wpf(wpf)
        s_ok = re.search(r'case \.' + sid + r': return NotionDynamicColor', SWIFT) is not None
        swift_prop = {'fg': 'foreground', 'bg': 'background', 'border': 'border'}[part]
        coverage.append((f'statuses.{sid}.{part}', cssvar, s_ok, w_ok, False))
        colors.append({'name': name, 'value': {'light': lv, 'dark': dv},
                       'usage': usage_with_names(text, cssvar,
                                                 f'NotionStatus.{sid}.{swift_prop}' if s_ok else None,
                                                 f'{wpf}.Brush' if w_ok else None)})

shadows = []
for key, cssvar, usage in SHADOW:
    lv, dv = T['themes']['light']['shadow'][key], T['themes']['dark']['shadow'][key]
    if norm(CSS_LIGHT.get(cssvar)) != norm(lv) or norm(CSS_DARK.get(cssvar)) != norm(dv):
        problems.append(f'tokens.css {cssvar} != tokens.json themes.*.shadow.{key}')
    s_ok, w_ok = f'static let {key} = NotionShadowStyle' in SWIFT, f'x:Key="Notion.Shadow.{key.capitalize()}"' in XAML
    coverage.append((f'themes.shadow.{key}', cssvar, s_ok, w_ok, f'shadow_{key}' in PY))
    shadows.append({'name': f'shadow-{key}', 'value': {'light': lv, 'dark': dv},
                    'usage': usage_with_names(usage, cssvar, f'NotionTokens.Shadow.{key}' if s_ok else None,
                                              f'Notion.Shadow.{key.capitalize()}' if w_ok else None)})

# ---------------------------------------------------------------- radii
RADII_USE = {
    'xs': '徽章、标签、勾选框、骨架条、行内代码。',
    'sm': '按钮、输入框、行与标签页的悬停形状。',
    'md': '卡片、数据表、Callout、Toast、多行输入。',
    'lg': '对话框与 Sheet 的圆角。',
    'xl': '预留给整页面板与大图容器。',
    'pill': '胶囊：开关轨道、进度条。',
}
radius = []
for k in ('xs', 'sm', 'md', 'lg', 'xl', 'pill'):
    v = f'{T["radii"][k]}px'
    cssvar = f'--radius-{k}'
    if norm(CSS_LIGHT.get(cssvar)) != norm(v):
        problems.append(f'tokens.css {cssvar} != tokens.json radii.{k}')
    s_ok = re.search(r'static let ' + k + r': CGFloat = ' + str(T['radii'][k]) + r'\b', SWIFT) is not None
    wpf = f'Notion.Radius.{k.capitalize()}'
    w_ok = f'x:Key="{wpf}"' in XAML
    coverage.append((f'radii.{k}', cssvar, s_ok, w_ok, False))
    radius.append({'name': f'radii-{k}', 'value': v,
                   'usage': usage_with_names(RADII_USE[k], cssvar,
                                             f'NotionTokens.Radius.{k}' if s_ok else None,
                                             wpf if w_ok else None)})
    bridge.append((cssvar, f'radii-{k}'))
for pid, p in T['radii']['presets'].items():
    for k in ('sm', 'md', 'lg'):
        radius.append({'name': f'radii-presets-{pid}-{k}', 'value': f'{p[k]}px',
                       'usage': f'{pid} 档的 {k}：{p["desc"]}。换档时把这组值写回 radii.sm / md / lg。'})

# ---------------------------------------------------------------- layout / motion / typography (plain families)
LAYOUT = [
    ('readingWidth', '--layout-reading-width', '长文阅读区的最大行宽。'),
    ('contentWidth', '--layout-content-width', '常规内容区宽度。'),
    ('wideWidth', '--layout-wide-width', '宽版内容区宽度。'),
    ('headerHeight', '--layout-header-height', '顶部导航栏高度。'),
    ('controlHeightXs', '--control-height-xs', '紧凑控件高度：工具栏 ghost / icon 按钮、筛选标签。Web 尺寸 xs，SwiftUI .small。'),
    ('controlHeightSm', '--control-height-sm', '常规控件高度：按钮、输入框、菜单触发器。Web 尺寸 sm，SwiftUI .regular。'),
    ('controlHeightMd', '--control-height-md', '大号控件高度：表单主操作。Web 尺寸 md，SwiftUI .large。'),
    ('controlHeightLg', '--control-height-lg', '落地页行动按钮高度，仅 Web 使用。'),
    ('touchTarget', '--size-target', '触控目标的最小边长。'),
]
layout = []
for key, cssvar, usage in LAYOUT:
    v = f'{T["layout"][key]}px'
    if cssvar and norm(CSS_LIGHT.get(cssvar)) != norm(v):
        problems.append(f'tokens.css {cssvar} != tokens.json layout.{key}')
    s_ok = re.search(r'static let ' + key + r': CGFloat', SWIFT) is not None
    wpf = f'Notion.Layout.{key[0].upper() + key[1:]}'
    w_ok = f'x:Key="{wpf}"' in XAML
    coverage.append((f'layout.{key}', cssvar, s_ok, w_ok, False))
    names = []
    if cssvar:
        names.append(f'CSS {cssvar}')
    if s_ok:
        names.append(f'Swift NotionTokens.Layout.{key}')
    if w_ok:
        names.append(f'WPF {wpf}')
    layout.append({'name': f'layout-{key}', 'value': v, 'usage': usage + (' ' + ' · '.join(names) if names else '')})
    if cssvar:
        bridge.append((cssvar, f'layout-{key}'))

SPACE_USE = {
    'xxs': '徽章与标签的纵向内边距。', 'xs': '图标与文字的间隙。', 'sm': '紧凑行内元素之间。', 'md': '控件内边距、行内元素之间。',
    'lg': '卡片内分组之间。', 'xl': '卡片内边距、区块之间。', 'xxl': '页面分区之间。', 'xxxl': '页面大分区之间。',
}
for key, px in T['spacing'].items():
    cssvar, wpf = f'--space-{key}', f'Notion.Space.{key.capitalize()}'
    if norm(CSS_LIGHT.get(cssvar)) != norm(f'{px}px'):
        problems.append(f'tokens.css {cssvar} != tokens.json spacing.{key}')
    s_ok = re.search(r'enum Spacing\b', SWIFT) is not None and re.search(r'static let ' + key + r': CGFloat', SWIFT) is not None
    w_ok = f'x:Key="{wpf}"' in XAML
    coverage.append((f'spacing.{key}', cssvar, s_ok, w_ok, 'SPACING' in PY))
    layout.append({'name': f'spacing-{key}', 'value': f'{px}px',
                   'usage': usage_with_names(SPACE_USE[key], cssvar, f'NotionTokens.Spacing.{key}' if s_ok else None, wpf if w_ok else None)})
    bridge.append((cssvar, f'spacing-{key}'))

_od = T['opacity']['disabled']
if norm(CSS_LIGHT.get('--opacity-disabled')) != norm(_od):
    problems.append('tokens.css --opacity-disabled != tokens.json opacity.disabled')
_s_ok, _w_ok = 'enum Opacity' in SWIFT, 'x:Key="Notion.Opacity.Disabled"' in XAML
coverage.append(('opacity.disabled', '--opacity-disabled', _s_ok, _w_ok, False))
layout.append({'name': 'opacity-disabled', 'value': str(_od),
               'usage': usage_with_names('禁用态的整体不透明度；各端不另设灰色配色。', '--opacity-disabled',
                                         'NotionTokens.Opacity.disabled' if _s_ok else None, 'Notion.Opacity.Disabled' if _w_ok else None)})
bridge.append(('--opacity-disabled', 'opacity-disabled'))

motion = [
    {'name': 'motion-fast', 'value': T['motion']['fast'], 'usage': '悬停与焦点过渡，各端统一。CSS --transition（另拆为 --duration-fast / --ease-fast）· Swift NotionMotion.fast · WPF Notion.Motion.Fast'},
    {'name': 'motion-spring', 'value': T['motion']['spring'], 'usage': '抽屉与浮层进出、开关切换。CSS --transition-spring（另拆为 --duration-spring / --ease-spring）· Swift NotionMotion.spring · WPF Notion.Motion.Spring'},
]
for key, cssvar in (('fast', '--transition'), ('spring', '--transition-spring')):
    if norm(CSS_LIGHT.get(cssvar)) != norm(T['motion'][key]):
        problems.append(f'tokens.css {cssvar} != tokens.json motion.{key}')
    bridge.append((cssvar, f'motion-{key}'))
    coverage.append((f'motion.{key}', cssvar, f'static let {key}Duration' in SWIFT, f'x:Key="Notion.Motion.{key.capitalize()}"' in XAML, 'MOTION_MS' in PY))

TY = T['typography']
typo = [
    {'name': 'typography-uiFontSize', 'value': TY['uiFontSize'], 'usage': '界面字号，与字体样式 ui 同值。CSS --ui-font-size'},
    {'name': 'typography-proseFontSize', 'value': TY['proseFontSize'], 'usage': '长文字号，与字体样式 prose 同值。CSS --prose-font-size'},
    {'name': 'typography-lineHeightUi', 'value': TY['lineHeightUi'], 'usage': '界面行高。CSS --line-height-ui'},
    {'name': 'typography-lineHeightProse', 'value': TY['lineHeightProse'], 'usage': '长文行高。CSS --line-height-prose'},
]
for key, cssvar in (('uiFontSize', '--ui-font-size'), ('proseFontSize', '--prose-font-size'),
                    ('lineHeightUi', '--line-height-ui'), ('lineHeightProse', '--line-height-prose')):
    if norm(CSS_LIGHT.get(cssvar)) != norm(TY[key]):
        problems.append(f'tokens.css {cssvar} != tokens.json typography.{key}')
    bridge.append((cssvar, f'typography-{key}'))
    coverage.append((f'typography.{key}', cssvar, False, False, False))
SCALE = TY['scale']
ROLE_USE = {
    'display': ('serif', '页面大标题、品牌标识。', '设计范式'),
    'title': ('serif', '区块标题、Sheet 标题。', '跨端必选交互'),
    'headline': ('sans', '卡片与列表标题、三态标题。', '异步数据三态组件'),
    'body': ('sans', '正文、输入框文字、表格单元格。', '任何涉及网络请求的视图都要显式实现三态。'),
    'control': ('sans', '按钮、标签页、菜单项。', '重试 · 新建条目'),
    'callout': ('sans', '说明文字、表头、次要信息。', '直接展示后端返回的 detail'),
    'caption': ('sans', '徽章、标签、计数、时间戳。', '科研 · 12-09 · 3 条'),
    'mono': ('mono', '代码、快捷键、ID、元数据。', 'node scripts/build-tokens.mjs --check'),
}
DESKTOP_CSS = dict(re.findall(r'(--font-size-[a-z]+):\s*([^;]+);', re.search(r"\[data-density='desktop'\]\s*\{(.*?)\}", CSS, re.S).group(1)))
for role in ROLE_USE:
    web, desk = SCALE[role]['web'], SCALE[role]['desktop']
    cssvar = f'--font-size-{role}'
    if norm(CSS_LIGHT.get(cssvar)) != norm(f'{web}px') or norm(DESKTOP_CSS.get(cssvar)) != norm(f'{desk}px'):
        problems.append(f'tokens.css {cssvar} != tokens.json typography.scale.{role}')
    s_ok = re.search(r'enum FontSize\b', SWIFT) is not None and re.search(r'static let ' + role + r': CGFloat = ' + re.escape(f'{desk:g}'), SWIFT) is not None
    wpf = f'Notion.FontSize.{role.capitalize()}'
    w_ok = f'x:Key="{wpf}"' in XAML
    coverage.append((f'typography.scale.{role}', cssvar, s_ok, w_ok, 'FONT_SIZES_PX' in PY))
    typo.append({'name': f'typography-scale-{role}-web', 'value': f'{web}px',
                 'usage': f'{ROLE_USE[role][1]} Web 取值。CSS {cssvar}'})
    typo.append({'name': f'typography-scale-{role}-desktop', 'value': f'{desk:g}px',
                 'usage': f'{ROLE_USE[role][1]} 桌面取值；容器加 data-density="desktop" 后 {cssvar} 取此值。' + ' · '.join(
                     ([f'Swift NotionTokens.FontSize.{role}'] if s_ok else []) + ([f'WPF {wpf}'] if w_ok else []))})
    bridge.append((cssvar, f'typography-scale-{role}-web'))

for key in ('sans', 'serif', 'mono'):
    if norm(CSS_LIGHT.get(f'--font-{key}')) != norm(TY[key]):
        problems.append(f'tokens.css --font-{key} != tokens.json typography.{key}')
    coverage.append((f'typography.{key}', f'--font-{key}', False, f'x:Key="Notion.Font.{key.capitalize()}"' in XAML, key in ('sans', 'serif') and TY[key][:12] in PY))

tokens = {
    'name': 'Notion-Style',
    'version': 1,
    'meta': {
        'source': 'github',
        'repo': 'winbeau/notion-style',
        'ref': COMMIT,
        'paths': {
            'tokens': ['core/tokens.json', 'core/generated/tokens.css', 'core/css/components-notion.css'],
            'fonts': [],
            'assets': ['assets/logo.svg'],
            'docs': ['core/specs/PARADIGM.md', 'AGENTS.md', 'rules/AGENTS.md', 'skills/notion-style-core/SKILL.md',
                     'skills/notion-style-react-ts/SKILL.md', 'skills/notion-style-vue-ts/SKILL.md',
                     'skills/notion-style-swift/SKILL.md', 'skills/notion-style-csharp/SKILL.md',
                     'skills/notion-style-fastapi/SKILL.md'],
        },
        'synced': SYNCED,
    },
    'color': {
        'themes': [{'id': 'light', 'name': '浅色'}, {'id': 'dark', 'name': '深色'}],
        'tokens': colors,
    },
    'type': {
        'fonts': [],
        'families': {'sans': TY['sans'], 'serif': TY['serif'], 'mono': TY['mono']},
        'groups': [
            {'name': '界面', 'family': 'sans', 'styles': [
                {'name': 'ui', 'fontSize': TY['uiFontSize'], 'lineHeight': float(TY['lineHeightUi']),
                 'sample': '布局即引导 Layout as Guidance', 'usage': '控件与高密度表格。typography.uiFontSize / lineHeightUi。'}]},
            {'name': '长文', 'family': 'serif', 'styles': [
                {'name': 'prose', 'fontSize': TY['proseFontSize'], 'lineHeight': float(TY['lineHeightProse']),
                 'sample': '以布局表达引导与解释，克制冗余文字说明。', 'usage': '长文阅读区，最大行宽 layout.readingWidth。typography.proseFontSize / lineHeightProse。'}]},
        ] + [
            {'name': f'字号角色 · {label}', 'family': fam, 'styles': [
                {'name': f'scale-{role}', 'fontSize': f'{SCALE[role]["web"]}px',
                 'lineHeight': 1.3 if role in ('display', 'title', 'headline') else float(TY['lineHeightUi']),
                 'sample': ROLE_USE[role][2],
                 'usage': f'{ROLE_USE[role][1]} Web {SCALE[role]["web"]}px / 桌面 {SCALE[role]["desktop"]:g}px。typography.scale.{role}'}
                for role in roles]}
            for label, fam, roles in (('衬线标题', 'serif', ['display', 'title']),
                                      ('无衬线', 'sans', ['headline', 'body', 'control', 'callout', 'caption']),
                                      ('等宽', 'mono', ['mono']))
        ],
    },
    'radius': {'tokens': radius},
    'shadow': {'tokens': shadows},
    'typography': {'tokens': typo},
    'layout': {'tokens': layout},
    'motion': {'tokens': motion},
}

# name hygiene: page grammar
NAME_RE = re.compile(r'^[A-Za-z0-9][A-Za-z0-9_.-]{0,63}$')
seen = set()
for fam in ('color', 'radius', 'shadow', 'typography', 'layout', 'motion'):
    for t in tokens[fam]['tokens']:
        assert NAME_RE.match(t['name']), t['name']
        assert t['name'] not in seen, ('duplicate', t['name'])
        seen.add(t['name'])
        assert len(t['usage']) <= 1000

json.dump(tokens, open(f'{OUT}/tokens.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=2)
json.dump({'bridge': bridge, 'problems': problems, 'coverage': coverage}, open(f'{TMP}/tokens_meta.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)

# ---------------------------------------------------------------- tokens.css exactly as the page compiles it (local preview only)
def compile_tokens_css(tk):
    themes = [t['id'] for t in tk['color']['themes']]
    first = themes[0]
    out = [f':root, [data-theme="{first}"] {{']
    for t in tk['color']['tokens']:
        out.append(f'  --{t["name"]}: {t["value"][first]};')
    for t in tk['shadow']['tokens']:
        out.append(f'  --{t["name"]}: {t["value"][first]};')
    out.append('}')
    for th in themes[1:]:
        out.append(f'[data-theme="{th}"] {{')
        for t in tk['color']['tokens']:
            out.append(f'  --{t["name"]}: {t["value"][th]};')
        for t in tk['shadow']['tokens']:
            out.append(f'  --{t["name"]}: {t["value"][th]};')
        out.append('}')
    out.append(':root {')
    for fam in ('radius', 'typography', 'layout', 'motion'):
        for t in tk[fam]['tokens']:
            v = t['value']
            if fam == 'motion' and isinstance(v, (int, float)):
                v = f'{round(v)}ms'
            out.append(f'  --{t["name"]}: {v};')
    for k, v in tk['type']['families'].items():
        out.append(f'  --font-{k}: {v};')
    out.append('}')
    for g in tk['type']['groups']:
        for s in g['styles']:
            out += [f'.{s["name"]} {{', f'  font-family: var(--font-{g["family"]});', f'  font-size: {s["fontSize"]};',
                    f'  line-height: {s["lineHeight"]};', '}']
    return '\n'.join(out) + '\n'

open(f'{TMP}/tokens.css', 'w', encoding='utf-8').write(compile_tokens_css(tokens))

# ---------------------------------------------------------------- 01-tokens.md : tokens.json groups, light | dark side by side
L, D = T['themes']['light'], T['themes']['dark']
GROUP_TITLE = {
    'surface': 'surface · 表面', 'text': 'text · 文字', 'border': 'border · 边框', 'brand': 'brand · 品牌与焦点',
    'code': 'code · 行内代码', 'highlight': 'highlight · 高亮', 'interaction': 'interaction · 交互叠加层',
    'chart': 'chart · 图表', 'shadow': 'shadow · 阴影',
}
cssname = {(g, k): c for g, k, c, *_ in THEME}
cssname.update({('shadow', k): c for k, c, _ in SHADOW})
md = ['# Tokens', '',
      f'`core/tokens.json` 的原样对照，同步自分支 `{COMMIT}`（{SYNCED}）。取值只在 `core/tokens.json` 里改，改完运行 `pnpm tokens:build`，再运行 `design-system/` 下的三个脚本。', '',
      '## themes', '']
for g in ('surface', 'text', 'border', 'brand', 'code', 'highlight', 'interaction', 'chart', 'shadow'):
    md += [f'### {GROUP_TITLE[g]}', '', '| key | 浅色 | 深色 | CSS 变量 |', '|---|---|---|---|']
    for k in L[g]:
        if isinstance(L[g][k], list):
            for i, (lv, dv) in enumerate(zip(L[g][k], D[g][k]), start=1):
                md.append(f'| `{k}[{i - 1}]` | `{lv}` | `{dv}` | `--chart-{i}` |')
            continue
        md.append(f'| `{k}` | `{L[g][k]}` | `{D[g][k]}` | `{cssname[(g, k)]}` |')
    md.append('')
    if g == 'chart':
        md += ['`categorical` 是分类图表的 7 色序列（蓝、青、红、紫、橙、玫、棕），两个主题顺序相同；按固定顺序取用，不循环。旧名 `--chart-blue`、`--chart-teal` 是 `--chart-primary`、`--chart-secondary` 的别名。', '']
    if g == 'border':
        md += ['`subtle`、`strong` 是装饰性发丝线；`control` 用于要靠边框本身被识别的控件，与相邻表面 ≥ 3:1。旧名 `--line-strong` 是 `--color-border-strong` 的别名。', '']
    if g == 'interaction':
        md += ['hover、selected、pressed、focusRing 都是半透明色，必须叠在某个表面上才有意义；叠加效果见 InteractionOverlay 预览。', '']
md += ['## categories', '', '| id | label | labelEn | desc | icon | 浅色 fg | 浅色 text | 浅色 bg | 深色 fg | 深色 text | 深色 bg |', '|---|---|---|---|---|---|---|---|---|---|---|']
for cid, c in T['categories'].items():
    md.append(f'| `{cid}` | {c["label"]} | {c["labelEn"]} | {c["desc"]} | `{c["icon"]}` | `{c["light"]["fg"]}` | `{c["light"]["text"]}` | `{c["light"]["bg"]}` | `{c["dark"]["fg"]}` | `{c["dark"]["text"]}` | `{c["dark"]["bg"]}` |')
md += ['', 'CSS 变量：强调色 `--cat-<id>`（圆点、图标），标签文字 `--cat-<id>-text`（压在浅底上 ≥ 4.5:1），标签底色 `--tag-<id>-bg`。', '',
       '## statuses', '', '| id | label | 浅色 fg | 浅色 bg | 浅色 border | 深色 fg | 深色 bg | 深色 border |', '|---|---|---|---|---|---|---|---|']
for sid, s in T['statuses'].items():
    md.append(f'| `{sid}` | {s["label"]} | `{s["light"]["fg"]}` | `{s["light"]["bg"]}` | `{s["light"]["border"]}` | `{s["dark"]["fg"]}` | `{s["dark"]["bg"]}` | `{s["dark"]["border"]}` |')
md += ['', 'CSS 变量：`--status-<id>-fg`、`--status-<id>-bg`、`--status-<id>-border`。', '',
       '## typography', '', '| key | 值 | CSS 变量 |', '|---|---|---|']
for k, c in (('sans', '--font-sans'), ('serif', '--font-serif'), ('mono', '--font-mono'), ('uiFontSize', '--ui-font-size'),
             ('proseFontSize', '--prose-font-size'), ('lineHeightUi', '--line-height-ui'), ('lineHeightProse', '--line-height-prose')):
    md.append(f'| `{k}` | `{TY[k]}` | `{c}` |')
md += ['', '### scale · 字号角色', '', '| 角色 | Web | 桌面 | CSS 变量 | 用途 |', '|---|---|---|---|---|']
for role in ROLE_USE:
    md.append(f'| `{role}` | `{SCALE[role]["web"]}` | `{SCALE[role]["desktop"]:g}` | `--font-size-{role}` | {ROLE_USE[role][1]} |')
md += ['', '容器加 `data-density="desktop"` 后，`--font-size-*` 取桌面一列。Swift 为 `NotionTokens.FontSize`，WPF 为 `Notion.FontSize.*`（均为桌面取值）。',
       '', '## spacing', '', '| key | 值 | CSS 变量 |', '|---|---|---|']
for key, px in T['spacing'].items():
    md.append(f'| `{key}` | `{px}` | `--space-{key}` |')
md += ['', '## opacity', '', '| key | 值 | CSS 变量 |', '|---|---|---|', f'| `disabled` | `{T["opacity"]["disabled"]}` | `--opacity-disabled` |']
md += ['', '## radii', '', '| key | 值 | CSS 变量 |', '|---|---|---|']
for k in ('xs', 'sm', 'md', 'lg', 'xl', 'pill'):
    md.append(f'| `{k}` | `{T["radii"][k]}` | `--radius-{k}` |')
md += ['', '### presets', '', '| 档位 | sm | md | lg | desc |', '|---|---|---|---|---|']
for pid, p in T['radii']['presets'].items():
    md.append(f'| `{pid}` | `{p["sm"]}` | `{p["md"]}` | `{p["lg"]}` | {p["desc"]} |')
md += ['', '## motion', '', '| key | 值 | CSS 变量 |', '|---|---|---|',
       f'| `fast` | `{T["motion"]["fast"]}` | `--transition`、`--duration-fast`、`--ease-fast` |',
       f'| `spring` | `{T["motion"]["spring"]}` | `--transition-spring`、`--duration-spring`、`--ease-spring` |',
       '', '## layout', '', '| key | 值 | CSS 变量 |', '|---|---|---|']
for key, cssvar, _ in LAYOUT:
    md.append(f'| `{key}` | `{T["layout"][key]}` | {("`" + cssvar + "`") if cssvar else "—"} |')
md.append('')
open(f'{OUT}/01-tokens.md', 'w', encoding='utf-8').write('\n'.join(md))

# ---------------------------------------------------------------- report
print('problems:', problems or 'none')
print('bridge aliases:', len(bridge))
print('colors:', len(colors), 'radius:', len(radius), 'shadow:', len(shadows))
print('--- coverage gaps (token path: css / swift / wpf / python)')
for path, cssv, s_ok, w_ok, p_ok in coverage:
    if not (cssv and s_ok and w_ok) and not path.startswith('typography.'):
        print(f'  {path:34s} css={"yes" if cssv else "NO ":3s} swift={"yes" if s_ok else "NO "} wpf={"yes" if w_ok else "NO "} py={"yes" if p_ok else "no"}')
