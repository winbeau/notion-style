"""Preview markup for every card. Bodies are written once and rendered into a light and a dark pane."""
import json, os, re

REPO = os.environ.get('NS_REPO') or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = json.load(open(f'{REPO}/core/tokens.json', encoding='utf-8'))
CATS = T['categories']
STATS = T['statuses']

# ------------------------------------------------------------------ icons: copied from the repo's lucide-react (ISC), never redrawn
LUCIDE = os.path.realpath(f'{REPO}/node_modules/lucide-react') + '/dist/esm/icons'
_icon_cache = {}

def _icon_inner(name):
    if name in _icon_cache:
        return _icon_cache[name]
    src = open(f'{LUCIDE}/{name}.js', encoding='utf-8').read()
    alias = re.search(r"export \{ default \} from './([a-z0-9-]+)\.js'", src)
    if alias:
        _icon_cache[name] = _icon_inner(alias.group(1))
        return _icon_cache[name]
    arr = src[src.index('[', src.index('createLucideIcon(')):src.rindex(']);') + 1]
    arr = re.sub(r'([A-Za-z][A-Za-z0-9]*):\s*"', r'"\1": "', arr)
    nodes = json.loads(arr)
    parts = []
    for tag, attrs in nodes:
        a = ' '.join(f'{k}="{v}"' for k, v in attrs.items() if k != 'key')
        parts.append(f'<{tag} {a}/>')
    _icon_cache[name] = ''.join(parts)
    return _icon_cache[name]

def ico(name, cls=''):
    c = ('ns-ico ' + cls).strip()
    return f'<svg class="{c}" viewBox="0 0 24 24" aria-hidden="true">{_icon_inner(name)}</svg>'

CAT_ICON = {'Microscope': 'microscope', 'BookOpen': 'book-open', 'GraduationCap': 'graduation-cap', 'Trophy': 'trophy',
            'BarChart3': 'bar-chart-3', 'Wrench': 'wrench', 'Coffee': 'coffee'}

# ------------------------------------------------------------------ small helpers
NONE = '<span class="ns-cap">—</span>'
UNDEF = '<span class="ns-na">未定义</span>'
STAT_ICON = {'neutral': 'text-quote', 'info': 'info', 'success': 'circle-check', 'warning': 'triangle-alert', 'danger': 'octagon-alert'}

def cap(t):
    return f'<p class="ns-cap">{t}</p>'

def cell(label, html, width=None):
    w = f' style="gap:6px;width:{width}px"' if width else ' style="gap:6px;align-items:flex-start"'
    return f'<div class="ns-col"{w}>{html}{cap(label)}</div>'

def cells(items, width=None, gap=None):
    return '<div class="ns-row" style="align-items:flex-end">' + ''.join(cell(l, h, width) for l, h in items) + '</div>'

def block(title, html, first=False):
    cls = 'ns-col' if first else 'ns-col ns-block'
    return f'<div class="{cls}">{cap(title)}{html}</div>'

def matrix(states, rows):
    n = len(states)
    out = [f'<div class="ns-matrix" style="grid-template-columns:auto repeat({n},auto)">', '<span></span>']
    out += [cap(s) for s in states]
    for label, cs in rows:
        out.append(cap(label))
        out += [f'<div>{c}</div>' for c in cs]
    out.append('</div>')
    return ''.join(out)

def btn(variant, label, extra='', disabled=False, icon=None, size=''):
    ov = '' if variant == 'primary' else ' ns-ov'
    sz = f' ns-btn--{size}' if size else ''
    dis = ' disabled' if disabled else ''
    ic = ico(icon) if icon else ''
    aria = f' aria-label="{label}" title="{label}"' if variant == 'icon' else ''
    text = '' if variant == 'icon' else label
    return f'<button type="button" class="ns-btn ns-btn--{variant}{ov}{sz} {extra}"{dis}{aria}>{ic}{text}</button>'.replace(' "', '"')

def link(label, extra='', mono=False):
    m = ' ns-link--mono' if mono else ''
    return f'<button type="button" class="ns-link{m} {extra}">{label}</button>'.replace(' "', '"')

def catpill(cid):
    return f'<span class="ns-catpill" data-cat="{cid}">{CATS[cid]["label"]}</span>'

def statuspill(sid, label=None):
    return f'<span class="ns-statuspill" data-status="{sid}"><i class="ns-dot"></i>{label or STATS[sid]["label"]}</span>'

def badge(text, attr='', mono=False, dot=False):
    m = ' ns-badge--mono' if mono else ''
    d = '<i class="ns-dot"></i>' if dot else ''
    return f'<span class="ns-badge{m}"{(" " + attr) if attr else ""}>{d}{text}</span>'

def field(placeholder='', value='', extra='', icon=None, clear=False, disabled=False):
    ic = ico(icon) if icon else ''
    dis = ' disabled' if disabled else ''
    val = f' value="{value}"' if value else ''
    cl = f'<button type="button" class="ns-field-clear" aria-label="清除">{ico("circle-x")}</button>' if clear else ''
    return f'<div class="ns-field {extra}">{ic}<input type="text" placeholder="{placeholder}" aria-label="{placeholder}"{val}{dis}>{cl}</div>'.replace(' "', '"')

def menu(style, label, extra=''):
    chev = 'chevrons-up-down' if style == 'field' else 'chevron-down'
    return f'<button type="button" class="ns-menu ns-menu--{style} ns-ov ns-ov--nopress {extra}"><span>{label}</span>{ico(chev)}</button>'.replace(' "', '"')

def switch(label, on=False, extra=''):
    chk = ' checked' if on else ''
    return f'<label class="ns-switch {extra}"><span>{label}</span><input type="checkbox" class="ns-sr" role="switch"{chk}><span class="ns-switch-track"></span></label>'.replace(' "', '"')

def check(on=False):
    return f'<span class="ns-check{" is-on" if on else ""}">{ico("check")}</span>'

def checkbox(label, on=False):
    chk = ' checked' if on else ''
    return f'<label class="ns-checkbox"><input type="checkbox" class="ns-sr"{chk}><span class="ns-check">{ico("check")}</span>{label}</label>'

# ------------------------------------------------------------------ cards
CARDS = {}

def card(name, group, body, stacked=False, page=False, summary='', readme=''):
    CARDS[name] = dict(group=group, body=body, stacked=stacked, page=page, readme=readme)

# ============================== 按钮与操作
card('Button', '按钮与操作', stacked=True, body=
    matrix(['idle', 'hover', 'pressed', 'selected', 'disabled', 'focus'], [
        ('primary', [btn('primary', '新建项目'), btn('primary', '新建项目', 'is-hover'), btn('primary', '新建项目', 'is-pressed'), NONE, btn('primary', '新建项目', disabled=True), btn('primary', '新建项目', 'is-focus')]),
        ('quiet', [btn('quiet', '取消'), btn('quiet', '取消', 'is-hover'), btn('quiet', '取消', 'is-pressed'), NONE, btn('quiet', '取消', disabled=True), btn('quiet', '取消', 'is-focus')]),
        ('ghost', [btn('ghost', '清除筛选', size='xs'), btn('ghost', '清除筛选', 'is-hover', size='xs'), btn('ghost', '清除筛选', 'is-pressed', size='xs'), btn('ghost', '清除筛选', 'is-selected', size='xs'), btn('ghost', '清除筛选', disabled=True, size='xs'), btn('ghost', '清除筛选', 'is-focus', size='xs')]),
        ('icon', [btn('icon', '添加', icon='plus', size='xs'), btn('icon', '添加', 'is-hover', icon='plus', size='xs'), btn('icon', '添加', 'is-pressed', icon='plus', size='xs'), NONE, btn('icon', '添加', icon='plus', size='xs', disabled=True), btn('icon', '添加', 'is-focus', icon='plus', size='xs')]),
        ('link', [link('打开官网'), link('打开官网', 'is-hover'), link('打开官网', 'is-pressed'), NONE, link('打开官网', 'is-disabled'), link('打开官网', 'is-focus')]),
    ])
    + '<div class="ns-cols3 ns-block">'
    + block('xs 26 · sm 32 · md 36 · lg 40', '<div class="ns-row">' + btn('primary', '保存', size='xs') + btn('primary', '保存') + btn('primary', '保存', size='md') + btn('primary', '保存', size='lg') + '</div><div class="ns-row" style="margin-top:8px">' + btn('quiet', '导出', icon='external-link', size='xs') + btn('quiet', '导出', icon='external-link') + btn('quiet', '导出', icon='external-link', size='md') + '</div>', first=True)
    + block('danger · quiet / ghost / icon（icon 悬停才变红）', '<div class="ns-row">' + btn('quiet', '删除', 'is-danger') + btn('ghost', '移除', 'is-danger', size='xs') + btn('icon', '删除', 'is-danger', icon='trash-2', size='xs') + btn('icon', '删除', 'is-danger is-hover', icon='trash-2', size='xs') + '</div>', first=True)
    + block('link · monospaced', '<div class="ns-row">' + link('github.com/winbeau/notion-style', mono=True) + '</div>', first=True)
    + '</div>',
    readme='''主操作、次要操作与内联链接的五种按钮样式，四端同名同值。

| 框架 | 实现 |
|---|---|
| React | `NotionButton`，变体 `primary / quiet / ghost / link / danger / success`（`secondary`、`outline` 是 `quiet` 的旧名），尺寸 `xs / sm / md / lg / icon` |
| Vue | `NotionButton.vue`，`variant`：`primary / quiet / ghost / icon / link`，`size`：`xs / sm / md / lg`，`danger` |
| Swift | `NotionPrimaryButtonStyle` · `NotionQuietButtonStyle` · `NotionGhostButtonStyle` · `NotionIconButtonStyle` · `NotionLinkButtonStyle`，尺寸 `NotionControlSize`（`.small` 26 / `.regular` 32 / `.large` 36），`isDestructive` |
| WPF | `NotionPrimaryButtonStyle` · `NotionQuietButtonStyle` · `NotionDangerButtonStyle` · `NotionGhostButtonStyle` · `NotionIconButtonStyle` · `NotionLinkButtonStyle` |

- 一屏只放一个 primary；其余用 quiet、ghost、icon、link。
- 高度阶梯取 `layout.controlHeightXs / Sm / Md / Lg`（26 / 32 / 36 / 40）；lg 只在 Web 落地页使用。
- primary：`brand.primary` 填充，悬停与按下换 `brand.primaryHover`，按下缩到 0.985。
- quiet、ghost、icon：底色不变，状态用 `interaction.*` 叠加；quiet 悬停时边框由 `border.subtle` 换 `border.strong`。
- ghost 的 `isActive` 对应 selected；icon 按钮必须带无障碍标签与提示。
- link：`brand.link`，悬停才出现下划线，手形光标只给链接。
- 键盘聚焦：3px `interaction.focusRing` 光晕，鼠标点击不显示。
- disabled：整体不透明度 `opacity.disabled`（0.5）。
- danger 用红字，不用红底。
- 调用方提供：文字或图标、尺寸、是否 danger。
''')

card('Chip', '按钮与操作', body=
    cells([('idle', '<button type="button" class="ns-chip ns-ov">仅看进行中</button>'),
           ('hover', '<button type="button" class="ns-chip ns-ov is-hover">仅看进行中</button>'),
           ('pressed', '<button type="button" class="ns-chip ns-ov is-pressed">仅看进行中</button>'),
           ('selected', '<button type="button" class="ns-chip ns-ov is-selected">仅看进行中</button>'),
           ('disabled', '<button type="button" class="ns-chip ns-ov is-disabled" disabled>仅看进行中</button>'),
           ('focus', '<button type="button" class="ns-chip ns-ov is-focus">仅看进行中</button>')])
    + block('筛选行：Chip 与菜单触发器同高同圆角',
            '<div class="ns-row" style="gap:6px">' + menu('chip', '全部分类') + menu('chip', '状态：已通过', 'is-selected')
            + '<button type="button" class="ns-chip ns-ov is-selected">' + ico('check') + '必填</button>'
            + '<button type="button" class="ns-chip ns-ov">仅看进行中</button></div>'),
    readme='''布尔筛选条件用的小标签按钮。

| 框架 | 实现 |
|---|---|
| React | `NotionChip(selected, onSelectedChange)` |
| Vue | `NotionChip.vue`（`v-model`） |
| Swift | `NotionChipButtonStyle(isActive:size:)` |
| WPF | 无 |

- 高 `layout.controlHeightXs`（26），圆角 `radii.xs` + 1，与菜单的 chip 触发器几何一致，可以排在同一行。
- 激活：`interaction.selected` 叠加、`border.strong` 边框、`text.primary` 半粗体。
- 未激活：`text.muted`，悬停叠 `interaction.hover` 并把边框换成 `border.strong`。
- 键盘聚焦：3px `interaction.focusRing` 光晕。disabled：`opacity.disabled`。
- 调用方提供：文字、可选图标、是否激活。
''')

card('TabBar', '按钮与操作', body=
    '<div class="ns-tabs" role="tablist">'
    '<button type="button" role="tab" aria-selected="true" class="ns-tab ns-ov">全部<i>24</i></button>'
    '<button type="button" role="tab" aria-selected="false" class="ns-tab ns-ov">进行中<i>8</i></button>'
    '<button type="button" role="tab" aria-selected="false" class="ns-tab ns-ov">已提交<i>13</i></button>'
    '<button type="button" role="tab" aria-selected="false" class="ns-tab ns-ov">已归档<i>3</i></button>'
    '</div>'
    + '<div class="ns-block">' + cells([
        ('idle', '<div class="ns-tabs"><button type="button" class="ns-tab ns-ov" aria-selected="false">进行中<i>8</i></button></div>'),
        ('hover', '<div class="ns-tabs"><button type="button" class="ns-tab ns-ov is-hover" aria-selected="false">进行中<i>8</i></button></div>'),
        ('pressed', '<div class="ns-tabs"><button type="button" class="ns-tab ns-ov is-pressed" aria-selected="false">进行中<i>8</i></button></div>'),
        ('selected', '<div class="ns-tabs"><button type="button" class="ns-tab ns-ov" aria-selected="true">进行中<i>8</i></button></div>'),
        ('disabled', '<div class="ns-tabs"><button type="button" class="ns-tab ns-ov is-disabled" aria-selected="false" disabled>进行中<i>8</i></button></div>'),
        ('focus', '<div class="ns-tabs"><button type="button" class="ns-tab ns-ov is-focus" aria-selected="false">进行中<i>8</i></button></div>')]) + '</div>',
    readme='''数据库视图的标签页切换。

| 框架 | 实现 |
|---|---|
| React | `NotionTabBar(items, value, onValueChange)` |
| Vue | `NotionTabBar.vue`（`v-model`，`items`） |
| Swift | `NotionTabBar(selection:items:)`，`Item(value, title:, count:)` |
| WPF | `NotionTabItemStyle`（用于 `TabItem`） |

- 选中项：`text.primary` 半粗体，下方 2px 墨色下划线；不加选中底色。
- 未选中项：`text.muted`，悬停与按下叠 `interaction.hover` / `interaction.pressed`。
- 计数用等宽、`text.faint`。
- 左右方向键在标签之间移动，只有选中项在 Tab 顺序里。
- 用它替换分段选择器和一排实心标签，避免与主按钮抢视觉。
- 调用方提供：选项列表与当前选中值。
''')

card('MenuPicker', '按钮与操作', body=
    block('field', cells([('idle', menu('field', '推免')), ('hover', menu('field', '推免', 'is-hover')), ('disabled', menu('field', '推免', 'is-disabled'))], width=132), first=True)
    + block('chip', cells([('idle', menu('chip', '全部分类')), ('hover', menu('chip', '全部分类', 'is-hover')), ('selected', menu('chip', '分类：科研', 'is-selected')), ('disabled', menu('chip', '全部分类', 'is-disabled'))]))
    + block('ghost', cells([('idle', menu('ghost', '按截止日期')), ('hover', menu('ghost', '按截止日期', 'is-hover')), ('pressed', NONE), ('focus', menu('ghost', '按截止日期', 'is-focus'))])),
    readme='''单选下拉：token 样式的触发器加系统原生菜单。

| 框架 | 实现 |
|---|---|
| React | `NotionSelect(options, value, onValueChange, variant)` |
| Vue | `NotionSelect.vue`（`v-model`，`options`，`variant`） |
| Swift | `NotionMenuButton(style:size:)` · `NotionMenuPicker(selection:options:title:)`，触发器样式 `.field` / `.chip(isActive:)` / `.ghost` |
| WPF | 无 |

- field：表单里替换系统下拉框，占满宽度，`surface.bgSubtle` 填充，1px 边框，右侧上下箭头。
- chip：筛选行里用，值不是默认时表现同 selected。
- ghost：属性行与工具栏里的内联值，悬停才出现底色。
- 展开的列表交给系统：桌面端是 `NSMenu`，Web 端是盖在触发器上的透明原生 `<select>`，键盘、读屏与移动端选择器都可用。触发器没有 pressed 状态。
- 键盘聚焦：3px `interaction.focusRing` 光晕。disabled：`opacity.disabled`。
- 调用方提供：选项、当前值、每项标题。
''')

# ============================== 输入
card('TextField', '输入', body=
    cells([('idle', field('搜索项目')), ('hover', field('搜索项目', extra='is-hover')), ('focus', field('搜索项目', extra='is-focus')),
           ('已输入 · isClearable', field('搜索项目', value='清华大学', icon='search', clear=True)),
           ('disabled', field('搜索项目', extra='is-disabled', disabled=True)),
           ('monospaced', field('https://', value='https://admission.example.edu', extra='ns-field--mono'))], width=200)
    + block('xs 26 · sm 32 · md 36', cells([('xs', field('筛选', extra='ns-field--sm', icon='search')), ('sm', field('筛选', icon='search')), ('md', field('筛选', extra='ns-field--lg', icon='search'))], width=128))
    + block('surface：filled 放在 bg 上，raised 放在 bgSubtle 上',
            '<div class="ns-cols2"><div class="ns-surface ns-surface--bg">' + field('filled') + '</div><div class="ns-surface ns-surface--subtle">' + field('raised', extra='ns-field--raised') + '</div></div>'),
    readme='''单行文本输入。

| 框架 | 实现 |
|---|---|
| React | `NotionTextField(value, onValueChange, size, surface, monospaced, clearable, leading)` |
| Vue | `NotionTextField.vue`（`v-model`，`size`，`surface`，`monospaced`，`clearable`，`#leading`） |
| Swift | `NotionTextField(_:text:systemImage:monospaced:size:surface:isClearable:onSubmit:)` |
| WPF | `NotionInputBoxStyle`（用于 `TextBox`） |

- 边框：常态 `border.subtle`，悬停 `border.strong`，焦点 `brand.focus` 加 3px `interaction.focusRing` 光晕。
- 填充：`subtle` 用 `surface.bgSubtle`，放在白色画布上；`raised` 用 `surface.bg`，放在 `bgSubtle` 表面上。
- 占位符与前置图标用 `text.faint`。
- 高度取 `layout.controlHeightXs / Sm / Md`，圆角 `radii.sm`。
- disabled：`opacity.disabled`。
- 调用方提供：占位符、绑定文本，可选前置图标、等宽、清除按钮。
''')

card('TextEditor', '输入', body=
    '<div class="ns-cols2">'
    + cell('idle', '<textarea class="ns-editor" placeholder="补充说明" aria-label="补充说明"></textarea>')
    + cell('hover', '<textarea class="ns-editor is-hover" placeholder="补充说明" aria-label="补充说明"></textarea>')
    + cell('focus', '<textarea class="ns-editor is-focus" aria-label="补充说明">推荐信已寄出，等待系统确认。\n成绩单需要教务处盖章。</textarea>')
    + cell('disabled', '<textarea class="ns-editor" aria-label="补充说明" disabled>已归档，不可编辑。</textarea>')
    + '</div>',
    readme='''多行文本输入，边框与焦点表现和 TextField 相同。

| 框架 | 实现 |
|---|---|
| React | `NotionTextEditor(value, onValueChange, surface, rows)` |
| Vue | `NotionTextEditor.vue`（`v-model`，`surface`，`rows`） |
| Swift | `NotionTextEditor(_:text:minHeight:fontSize:surface:)` |
| WPF | `NotionTextEditorStyle`（用于 `TextBox`） |

- 最小高度 96，圆角 `radii.md`。
- 隐藏系统文本视图自带的底色，改用 token 表面。
- 调用方提供：占位符、绑定文本，可选最小高度与表面。
''')

card('Switch', '输入', body=
    cells([('off', switch('开机时启动')), ('on', switch('开机时启动', on=True)), ('hover', switch('开机时启动', extra='is-hover')),
           ('disabled', switch('开机时启动', on=True, extra='is-disabled')), ], width=180)
    + '<div class="ns-block">' + cells([('focus', switch('开机时启动', extra='is-focus')), ('pressed', NONE)], width=180) + '</div>',
    readme='''开关：文字在左，胶囊开关在右。

| 框架 | 实现 |
|---|---|
| React | `NotionSwitch(checked, onCheckedChange, label)` |
| Vue | `NotionSwitch.vue`（`v-model`，`label`） |
| Swift | `NotionSwitchToggleStyle` |
| WPF | `NotionSwitchStyle`（用于 `ToggleButton`） |

- 轨道 26 × 15：关闭 `border.control`（与表面 ≥ 3:1），开启 `brand.link`；滑块 11px，`brand.primaryFg`。
- 悬停时轨道叠 `interaction.hover`；键盘聚焦时轨道外绕 3px `interaction.focusRing`。
- 切换动效用 `motion.spring`。
- disabled：`opacity.disabled`。
- 调用方提供：标签与绑定的布尔值。
''')

card('Checkbox', '输入', body=
    cells([('未选', checkbox('包含已归档')), ('已选', checkbox('包含已归档', on=True)), ('focus', '<label class="ns-checkbox"><input type="checkbox" class="ns-sr"><span class="ns-check is-focus">' + ico('check') + '</span>包含已归档</label>'), ('disabled', '<label class="ns-checkbox is-disabled"><input type="checkbox" class="ns-sr" checked disabled><span class="ns-check">' + ico('check') + '</span>包含已归档</label>'), ('hover', NONE)])
    + block('CheckboxRow：只有方框和文字切换勾选，行内操作悬停才出现',
            '<div class="ns-col" style="gap:0">'
            '<div class="ns-checkrow ns-ov ns-ov--nopress"><div class="ns-checkrow-main"><label class="ns-checkrow-toggle"><input type="checkbox" class="ns-sr" checked><span class="ns-check">' + ico('check') + '</span><span class="ns-checkrow-text"><span class="ns-checkrow-title">个人陈述</span></span></label>' + badge('PDF', mono=True) + '</div></div>'
            '<div class="ns-checkrow ns-ov ns-ov--nopress is-hover"><div class="ns-checkrow-main"><label class="ns-checkrow-toggle"><input type="checkbox" class="ns-sr"><span class="ns-check">' + ico('check') + '</span><span class="ns-checkrow-text"><span class="ns-checkrow-title">成绩单</span><span class="ns-checkrow-sub">需要教务处盖章</span></span></label><span class="ns-reveal">' + btn('icon', '删除', 'is-danger', icon='trash-2', size='xs') + '</span></div></div>'
            '<div class="ns-checkrow ns-ov ns-ov--nopress"><div class="ns-checkrow-main"><label class="ns-checkrow-toggle"><input type="checkbox" class="ns-sr"><span class="ns-check">' + ico('check') + '</span><span class="ns-checkrow-text"><span class="ns-checkrow-title">推荐信两封</span></span></label><span class="ns-reveal">' + btn('icon', '删除', 'is-danger', icon='trash-2', size='xs') + '</span></div><div class="ns-checkrow-detail">' + link('推荐信模板.docx', mono=True) + '</div></div>'
            '</div>'),
    readme='''勾选框与待办行。

| 框架 | 实现 |
|---|---|
| React | `NotionCheckbox(checked, onCheckedChange, label)` |
| Vue | `NotionCheckbox.vue`（`v-model`，`label`） |
| Swift | `NotionCheckboxToggleStyle` · `NotionCheckboxGlyph` · `NotionCheckboxRow(isChecked:title:subtitle:trailing:detail:)` |
| WPF | `NotionCheckBoxStyle`（用于 `CheckBox`） |

- 方框 16 × 16，圆角 `radii.xs` − 1。未选：`surface.bg` 填充、`border.control` 1.25px 描边（与表面 ≥ 3:1）；已选：`brand.link` 填充、`brand.primaryFg` 对勾。
- 键盘聚焦：方框外绕 3px `interaction.focusRing`。disabled：`opacity.disabled`。方框本身没有悬停样式。
- CheckboxRow（仅 Swift）：已完成的标题加删除线并降为 `text.muted`；整行悬停叠 `interaction.hover`。
- 行尾的徽章和按钮放在 `trailing`，标题下的文件链接放在 `detail`，它们不在勾选的点击区内。
- 调用方提供：标题、可选副标题、`trailing` 与 `detail` 内容。
''')

card('FormSection', '输入', body=
    '<div class="ns-formsection"><div class="ns-formsection-head"><b>基本信息</b><hr class="ns-divider"></div>'
    '<div class="ns-cols2">'
    '<div class="ns-formfield"><span class="ns-formlabel">项目名称<span class="ns-req" aria-label="必填">*</span></span>' + field('例如：2027 冬令营', value='智能产业研究院冬令营') + '</div>'
    '<div class="ns-formfield"><span class="ns-formlabel">分类</span>' + menu('field', '推免') + '</div>'
    '</div>'
    '<div class="ns-formfield"><span class="ns-formlabel">备注</span><textarea class="ns-editor" placeholder="补充说明" aria-label="备注" style="min-height:72px"></textarea></div>'
    '</div>',
    readme='''Sheet 表单里的分组标题与「标签在上、控件在下」的表单行。

| 框架 | 实现 |
|---|---|
| React | `NotionFormSection(title)` · `NotionFormField(label, required)` |
| Vue | `NotionFormSection.vue` · `NotionFormField.vue` |
| Swift | `NotionFormSection(_:content:)` · `NotionFormField(_:isRequired:control:)` |
| WPF | 无 |

- 分组标题半粗体，下接一条 `border.subtle` 发丝线，组内行距 14。
- 表单行标签中等字重、`text.muted`；必填在标签后加 `text.faint` 的 `*`，无障碍标签「必填」。
- 桌面端用 `ScrollView` + FormSection + FormField 替换 macOS 的分组 `Form`。
- 调用方提供：分组标题、每行的标签与控件。
''')

# ============================== 容器
_card_inner = '<div class="ns-t-headline">Transformer 复现笔记</div><div class="ns-t-callout ns-muted" style="margin-top:4px">注意力层的三处实现细节</div><div class="ns-card-meta">' + catpill('research') + '<span class="ns-t-monocap ns-faint">2026-11-28</span></div>'
card('Card', '容器', stacked=True, body=
    '<div class="ns-cols3">'
    + cell('平面卡片', f'<div class="ns-card" style="width:100%">{_card_inner}</div>')
    + cell('平面卡片 · subtle', f'<div class="ns-card ns-card--subtle" style="width:100%">{_card_inner}</div>')
    + cell('可点击 · subtle', f'<button type="button" class="ns-cardbtn ns-cardbtn--subtle ns-ov">{_card_inner}</button>')
    + cell('可点击 · idle', f'<button type="button" class="ns-cardbtn ns-ov">{_card_inner}</button>')
    + cell('可点击 · hover', f'<button type="button" class="ns-cardbtn ns-ov is-hover">{_card_inner}</button>')
    + cell('可点击 · pressed', f'<button type="button" class="ns-cardbtn ns-ov is-pressed">{_card_inner}</button>')
    + cell('可点击 · focus', f'<button type="button" class="ns-cardbtn ns-ov is-focus">{_card_inner}</button>')
    + cell('可点击 · disabled', f'<button type="button" class="ns-cardbtn ns-ov is-disabled" disabled>{_card_inner}</button>')
    + '</div>',
    readme='''平面卡片与可点击卡片。

| 框架 | 实现 |
|---|---|
| React | `NotionCard`（`interactive` · `subtle`） |
| Vue | `NotionCard.vue`（`interactive` · `subtle` · `compact`，插槽 `meta / title / default / footer`） |
| Swift | `NotionCard(subtle:padding:)` · `NotionCardButtonStyle(cornerRadius:subtle:)` |
| WPF | `NotionCardBorderStyle` · `NotionSubtleCardBorderStyle` |

- 平面卡片：`surface.bg`（subtle 用 `surface.bgSubtle`）、1px `border.subtle`、圆角 `radii.md`、`shadow.card`，内边距 16。
- 可点击卡片：边框、底色、阴影与位置都不变，悬停与按下只在内容之下叠 `interaction.hover` / `interaction.pressed`。四端一致。
- 键盘聚焦：3px `interaction.focusRing` 光晕。disabled：`opacity.disabled`。
- 卡片保持箭头光标；画廊里不在每张卡片上重复主按钮。
- 调用方提供：卡片内容。
''')

card('ArticleCard', '容器', body=
    '<div class="ns-col" style="gap:12px">'
    '<article class="ns-article" data-cat="research"><div class="ns-article-meta"><span class="ns-catpill" data-cat="research">科研</span><span class="ns-article-time">' + ico('clock') + '8m</span></div>'
    '<h3>从零复现 <mark class="ns-hit">Transformer</mark>：注意力层的三处细节</h3>'
    '<p>位置编码、掩码广播与缩放因子最容易写错，这里给出逐行对照。</p>'
    '<div class="ns-article-foot"><span class="ns-article-author"><span class="ns-article-initial">L</span><span class="ns-muted">Lin</span><span aria-hidden="true">·</span><span>3 天前</span></span>'
    '<span class="ns-article-stats"><button type="button" class="ns-article-stat is-liked" aria-pressed="true">' + ico('heart') + '42</button><span class="ns-article-stat">' + ico('message-square') + '7</span></span></div></article>'
    '<article class="ns-article is-hover" data-cat="tools"><div class="ns-article-meta"><span class="ns-catpill" data-cat="tools">工具</span><span class="ns-article-time">' + ico('clock') + '5m</span></div>'
    '<h3>用 Git worktree 并行开发</h3>'
    '<p>一个仓库同时检出多个分支，互不打扰。</p>'
    '<div class="ns-article-foot"><span class="ns-article-author"><span class="ns-article-initial">W</span><span class="ns-muted">Wen</span><span aria-hidden="true">·</span><span>上周</span></span>'
    '<span class="ns-article-stats"><button type="button" class="ns-article-stat" aria-pressed="false">' + ico('heart') + '18</button><span class="ns-article-stat">' + ico('message-square') + '2</span></span></div></article>'
    + cap('上：搜索命中直接高亮在标题里 · 下：hover') + '</div>',
    readme='''知识库文章卡片：分类标签、衬线标题、摘要与作者页脚。

| 框架 | 实现 |
|---|---|
| React | `NotionArticleCard(item, compact, highlightQuery, onLike)` |
| Vue | `NotionArticleCard.vue`（`item`，`@like`） |
| Swift | `NotionArticleCard(_:highlight:onOpen:onToggleLike:)` · `NotionArticleCardData` |
| WPF | 无 |

- 标题用衬线体半粗体，最多两行；摘要 `text.muted`。
- 搜索命中用 `highlight.flashBg` 直接标在标题和摘要里，不另起提示条。
- 阅读时长、点赞数、评论数用等宽小字。
- 悬停：只叠 `interaction.hover`，边框与底色不变。
- 点赞是卡片内独立的点击目标；已点赞用 `statuses.danger.fg`。
- 调用方提供：标题、摘要、分类、作者、阅读分钟、日期、点赞与评论数。
''')

card('SheetScaffold', '容器', stacked=True, body=
    '<div class="ns-sheet" style="margin:0 auto">'
    '<div class="ns-sheet-head"><h3>新建项目</h3></div>'
    '<div class="ns-sheet-body">'
    '<div class="ns-formsection"><div class="ns-formsection-head"><b>基本信息</b><hr class="ns-divider"></div>'
    '<div class="ns-cols2"><div class="ns-formfield"><span class="ns-formlabel">项目名称<span class="ns-req" aria-label="必填">*</span></span>' + field('例如：2027 冬令营') + '</div>'
    '<div class="ns-formfield"><span class="ns-formlabel">分类</span>' + menu('field', '推免') + '</div></div></div>'
    '<div class="ns-formsection"><div class="ns-formsection-head"><b>提醒</b><hr class="ns-divider"></div>' + switch('截止前三天提醒', on=True) + '</div>'
    '</div>'
    '<div class="ns-sheet-foot">' + btn('quiet', '取消') + btn('primary', '创建') + '</div>'
    '</div>',
    readme='''Sheet 骨架：标题区、可滚动内容区、底部操作栏，三段之间用发丝线分隔。

| 框架 | 实现 |
|---|---|
| React | `NotionSheetScaffold(title, footer)` |
| Vue | `NotionSheet.vue`（`title`，`#footer`） |
| Swift | `NotionSheetScaffold(width:height:header:content:footer:)` |
| WPF | 无 |

- 默认宽 560；标题区内边距 24 / 上 20 / 下 16，内容区 24，底栏 24 × 12。
- 画布用 `surface.bg`，底栏用 `surface.bgSubtle`。
- 底栏只放一个 primary，取消用 quiet。
- 调用方提供：标题、内容区、底栏三段内容。

预览外框的 1px 边线只用来标出 Sheet 的范围，圆角与阴影由宿主（系统 Sheet 或对话框容器）提供。
''')

def callout(tone, title, text):
    t = f'<b>{title}</b>' if title else ''
    return f'<div class="ns-callout" data-status="{tone}">{ico(STAT_ICON[tone])}<div>{t}<span>{text}</span></div></div>'
card('Callout', '容器', body=
    '<div class="ns-col" style="gap:8px">'
    + callout('neutral', '', '材料清单以学院官网公告为准。')
    + callout('info', '报名通道已开放', '系统在 12 月 20 日 17:00 关闭。')
    + callout('success', '', '推荐信已全部收到。')
    + callout('warning', '还差一项材料', '成绩单尚未上传。')
    + callout('danger', '提交失败', 'detail: file exceeds 10 MB')
    + cap('neutral · info · success · warning · danger') + '</div>',
    readme='''正文里的提示块，五种语气。

| 框架 | 实现 |
|---|---|
| React | `NotionCallout(tone, title)` |
| Vue | `NotionCallout.vue`（`tone`，`title`） |
| Swift | `NotionCallout(tone:title:systemImage:content:)`，`NotionCalloutTone` |
| WPF | `NotionCalloutBorderStyle` 与 `NotionCallout<Success/Warning/Danger/Info/Neutral>BorderStyle` |

- 五种语气一一对应 `statuses.neutral / info / success / warning / danger` 的 fg / bg / border。
- 圆角 `radii.md`，内边距 12 × 10；标题半粗体，正文用 `text.primary`。
- danger 带 `role="alert"`，其余为 `role="note"`。
- 只在确实需要提醒时用；不要用它写「本区域怎么用」。
- 调用方提供：语气、可选标题、正文。
''')

card('Toast', '容器', body=
    '<div class="ns-row">'
    '<div class="ns-toast" data-status="success" role="status"><i class="ns-dot"></i>已保存</div>'
    '<div class="ns-toast" data-status="warning" role="status"><i class="ns-dot"></i>网络较慢，正在重试</div>'
    '<div class="ns-toast" data-status="danger" role="status"><i class="ns-dot"></i>导出失败</div>'
    '<div class="ns-toast" data-status="info" role="status"><i class="ns-dot"></i>有新版本可用</div>'
    '<div class="ns-toast" data-status="neutral" role="status"><i class="ns-dot"></i>已归档</div>'
    '</div>',
    readme='''右下角的短暂确认提示。

| 框架 | 实现 |
|---|---|
| React | `NotionToast(message, status)` |
| Vue | `NotionToast.vue`（`message`，`status`） |
| Swift | `NotionToast(_:status:)` |
| WPF | `NotionToastBorderStyle` |

- `surface.bgElevated` 底、1px `border.subtle`、圆角 `radii.md`、`shadow.panel`。
- 左侧 7px 状态圆点取 `statuses.*.fg`；文字中等字重、`text.primary`。
- 一句话说完结果，不放按钮。带 `role="status"`。
- 调用方提供：消息与状态（默认 success）。
''')

# ============================== 数据展示
def trow(name, cat, tier, date, status, slabel, extra='', disabled=False):
    dis = ' disabled' if disabled else ''
    return (f'<button type="button" class="ns-table-row ns-ov {extra}"{dis}><span>{name}</span><span>{catpill(cat)}</span>'
            f'<span class="ns-al-c">{badge(tier, mono=True)}</span><span class="ns-t-mono ns-al-r">{date}</span><span>{statuspill(status, slabel)}</span>'
            f'<span class="ns-reveal ns-al-r">{ico("external-link")}</span></button>').replace(' "', '"')
card('DataTable', '数据展示', stacked=True, body=
    '<div class="ns-table" style="--ns-cols:minmax(180px,1fr) 72px 56px 104px 92px 20px">'
    '<div class="ns-table-head"><span class="ns-th">' + ico('file-text') + '项目</span><span class="ns-th">' + ico('tag') + '分类</span><span class="ns-th ns-al-c">档位</span><span class="ns-th ns-al-r">' + ico('calendar') + '截止</span><span class="ns-th">状态</span><span></span></div>'
    + trow('智能产业研究院冬令营', 'recommend', 'S', '2026-12-20', 'warning', '待提交')
    + trow('数学建模校内选拔', 'competition', 'A', '2026-12-15', 'success', '已通过', 'is-hover')
    + trow('机器学习导论期末项目', 'course', 'B', '2026-12-28', 'neutral', '已归档', 'is-pressed')
    + trow('Kaggle 表格赛复盘', 'kaggle', 'B', '2027-01-06', 'danger', '已拒绝', 'is-disabled', disabled=True)
    + '</div>'
    + '<div class="ns-row" style="margin-top:8px;gap:16px">' + cap('第 1 行 idle') + cap('第 2 行 hover，行尾操作显现') + cap('第 3 行 pressed') + cap('第 4 行 disabled') + cap('focus：3px 光晕，同其他可点击行') + '</div>'
    + block('空表', '<div class="ns-table" style="--ns-cols:minmax(180px,1fr) 72px 56px 104px 92px 20px"><div class="ns-table-head"><span class="ns-th">' + ico('file-text') + '项目</span><span class="ns-th">' + ico('tag') + '分类</span><span class="ns-th ns-al-c">档位</span><span class="ns-th ns-al-r">' + ico('calendar') + '截止</span><span class="ns-th">状态</span><span></span></div><div class="ns-table-empty">暂无数据</div></div>'),
    readme='''数据库表格视图：表头与每一行共用同一组列定义。

| 框架 | 实现 |
|---|---|
| React | `NotionDataTable(columns, rows, rowKey, onSelect)`，列的 `cell(row)` 渲染单元格 |
| Vue | `NotionDataTable.vue`（`columns`，`rows`，`row-key`，`selectable`，插槽 `cell-<id>`） |
| Swift | `NotionDataTable(columns:rows:onSelect:row:)` · `NotionTableColumn`（`.fixed` / `.flexible(min:)`）· `NotionTableRowLayout` |
| WPF | 无 |

- 列宽只定义一次：表头和各行都从同一组列定义取 x 位置，禁止逐格手写宽度。Web 端对应同一个 `--ns-cols` 网格模板。
- 表头高 32、`surface.bgSubtle`、中等字重 `text.muted`，可带 `text.faint` 小图标。
- 行内边距 12 × 9，行间 1px `border.subtle`；整行悬停与按下叠 `interaction.*`，圆角为 0。
- 外框 1px `border.subtle`、圆角 `radii.md`。
- 行尾的次要操作悬停才出现。
- 日期、数量、ID 用等宽字体。空表默认文案「暂无数据」。
- 调用方提供：列定义、行数据、每行各列的单元格，可选的选中回调。
''')

card('PropertyRow', '数据展示', body=
    '<div class="ns-col" style="gap:0">'
    '<div class="ns-prop"><span class="ns-prop-label">' + ico('circle-check') + '状态</span><span class="ns-prop-value">' + statuspill('warning', '待提交') + '</span></div>'
    '<div class="ns-prop"><span class="ns-prop-label">' + ico('tag') + '分类</span><span class="ns-prop-value">' + catpill('recommend') + '</span></div>'
    '<div class="ns-prop"><span class="ns-prop-label">' + ico('calendar') + '截止日期</span><span class="ns-prop-value ns-t-mono">2026-12-20</span></div>'
    '<div class="ns-prop"><span class="ns-prop-label">' + ico('link') + '报名链接</span><span class="ns-prop-value">' + link('admission.example.edu', mono=True) + '</span></div>'
    '<div class="ns-prop"><span class="ns-prop-label">' + ico('user') + '联系人</span><span class="ns-prop-value">招生办公室</span></div>'
    '</div>',
    readme='''详情页里的「属性名 · 值」一行。

| 框架 | 实现 |
|---|---|
| React | `NotionPropertyRow(label, icon, labelWidth)` |
| Vue | `NotionPropertyRow.vue`（`label`，`label-width`，`#icon`） |
| Swift | `NotionPropertyRow(_:systemImage:labelWidth:value:)` |
| WPF | 无 |

- 标签列固定宽 120，`text.muted`，可带 `text.faint` 图标；值用 `text.primary`。
- 值可以是文字、标签、链接或内联菜单。
- 用属性行代替叙述句来陈述规格与约束。
- 调用方提供：标签、可选图标、值。
''')

card('StatStrip', '数据展示', stacked=True, body=
    '<div class="ns-stats">'
    '<div class="ns-stat"><span class="ns-stat-label">全部项目</span><span class="ns-stat-value">24</span><span class="ns-stat-detail">本学期</span></div>'
    '<div class="ns-stat" data-status="warning"><span class="ns-stat-label"><i class="ns-dot"></i>待提交</span><span class="ns-stat-value">8</span><span class="ns-stat-detail">最近截止 12-15</span></div>'
    '<div class="ns-stat" data-status="success"><span class="ns-stat-label"><i class="ns-dot"></i>已通过</span><span class="ns-stat-value">5</span><span class="ns-stat-detail">通过率 38%</span></div>'
    '<div class="ns-stat" data-status="neutral"><span class="ns-stat-label"><i class="ns-dot"></i>已归档</span><span class="ns-stat-value">3</span></div>'
    '</div>',
    readme='''一条带竖向分割线的指标条。

| 框架 | 实现 |
|---|---|
| React | `NotionStatStrip(items)` |
| Vue | `NotionStatStrip.vue`（`items`） |
| Swift | `NotionStatStrip(_:)` · `NotionStat(_:value:detail:tint:)` |
| WPF | 无 |

- 整条共用一个 1px `border.subtle` 外框，圆角 `radii.md`；指标之间用竖线分隔，不做成四张独立的阴影卡片。
- 标签 `text.muted`，可带 6px 着色圆点；数值等宽半粗体；补充说明 `text.faint`。
- 调用方提供：每项的标签、数值，可选补充说明与圆点颜色（分类或状态）。
''')

card('ProgressBar', '数据展示', body=
    '<div class="ns-col" style="gap:14px">'
    '<div class="ns-col" style="gap:6px"><div class="ns-progress" role="progressbar" aria-valuenow="35" aria-valuemin="0" aria-valuemax="100"><i style="width:35%"></i></div>' + cap('35%') + '</div>'
    '<div class="ns-col" style="gap:6px"><div class="ns-progress" role="progressbar" aria-valuenow="72" aria-valuemin="0" aria-valuemax="100"><i style="width:72%"></i></div>' + cap('72%') + '</div>'
    '<div class="ns-col" style="gap:6px"><div class="ns-progress is-complete" role="progressbar" aria-valuenow="100" aria-valuemin="0" aria-valuemax="100"><i style="width:100%"></i></div>' + cap('100%，自动换 chart.secondary') + '</div>'
    '<div class="ns-col" style="gap:6px"><div class="ns-progress ns-progress--tint" data-status="warning" role="progressbar" aria-valuenow="48" aria-valuemin="0" aria-valuemax="100"><i style="width:48%"></i></div>' + cap('指定 tint') + '</div>'
    '</div>',
    readme='''细进度条。

| 框架 | 实现 |
|---|---|
| React | `NotionProgressBar(value, category, status)` |
| Vue | `NotionProgressBar.vue`（`value`，`category`，`status`） |
| Swift | `NotionProgressBar(_:tint:height:)` |
| WPF | `NotionProgressBarStyle`（用于 `ProgressBar`） |

- 高 4，胶囊形；轨道 `border.subtle`，填充 `chart.primary`。
- 到 100% 自动换成 `chart.secondary`，除非指定了着色。
- 带 `role="progressbar"` 与 0–100 的当前值。
- 调用方提供：0–1 的进度，可选着色。
''')

def _chart():
    vals = [('界面', 48, 'ns-s1'), ('数据', 41, 'ns-s2'), ('推免', 36, 'ns-s3'), ('课程', 30, 'ns-s4'), ('竞赛', 24, 'ns-s5'), ('日常', 17, 'ns-s6'), ('科研', 12, 'ns-s7'), ('其他', 8, 'ns-s-muted')]
    W, H, left, base, top = 400, 190, 28, 160, 14
    out = [f'<svg class="ns-chart" viewBox="0 0 {W} {H}" role="img" aria-label="chart.categorical 的七个序列色与 muted 填充">']
    for v in (0, 20, 40):
        y = base - v * (base - top) / 50
        out.append(f'<line class="ns-chart-grid" x1="{left}" x2="{W}" y1="{y:.1f}" y2="{y:.1f}"/><text x="{left - 6}" y="{y + 3.5:.1f}" text-anchor="end">{v}</text>')
    bw, gap = 38, 8
    for i, (lab, v, cls) in enumerate(vals):
        x = left + 8 + i * (bw + gap)
        h = v * (base - top) / 50
        y = base - h
        out.append(f'<path class="{cls}" d="M{x} {base}V{y + 4:.1f}a4 4 0 0 1 4-4h{bw - 8}a4 4 0 0 1 4 4V{base}z"><title>{lab} {v}</title></path>')
        out.append(f'<text class="ns-chart-value" x="{x + bw / 2}" y="{y - 5:.1f}" text-anchor="middle">{v}</text>')
        out.append(f'<text x="{x + bw / 2}" y="{base + 15}" text-anchor="middle">{lab}</text>')
    out.append('</svg>')
    return ''.join(out)
card('ChartPalette', '数据展示', body=
    _chart()
    + '<div class="ns-legend"><span><i class="ns-bg1"></i>1 蓝</span><span><i class="ns-bg2"></i>2 青</span><span><i class="ns-bg3"></i>3 红</span><span><i class="ns-bg4"></i>4 紫</span><span><i class="ns-bg5"></i>5 橙</span><span><i class="ns-bg6"></i>6 玫</span><span><i class="ns-bg7"></i>7 棕</span><span><i class="ns-bg-muted"></i>muted</span></div>',
    readme='''图表的序列配色与坐标轴样式。

| 框架 | 实现 |
|---|---|
| React · Vue | `CHART_SERIES_VARS`（`core/generated/tokens.ts`），CSS `--chart-1` … `--chart-7` |
| Swift | `NotionChartPalette.categorical` · `NotionChartPalette.muted` · `NotionAxis.marks(showsGrid:showsLabels:)` |
| WPF | `Notion.Chart.Series1.Brush` … `Series7.Brush` · `Notion.Chart.Grid.Brush` |

- 序列取 `themes.*.chart.categorical`：蓝、青、红、紫、橙、玫、棕。两个主题顺序相同，按固定顺序取用，不循环、不换序；超过 7 个系列归入「其他」。
- 两套主题各自校验过：相邻系列在红绿色觉障碍（protan / deutan）模拟下 ΔE ≥ 10，与图表底色对比 ≥ 3:1。蓝黄色觉障碍下区分较弱（最差 ΔE 3.1），所以图例或直接标签不能省。
- muted：`text.faint` 的 45%，用于归档、过期、「其他」这类弱化的柱。
- 坐标轴：`chart.grid` 1px 网格线，`text.muted` 标签，不画刻度。
- 数值与标签用文字色，不跟随序列色；多序列时保留图例。
- 图表系列色与七个分类色是两套 token：分类色表达领域，系列色只保证彼此可分。
- 调用方提供：数据与图表本身；配色与坐标轴从这里取。
''')

card('Badge', '数据展示', body=
    cells([('neutral', badge('草稿')), ('neutral · monospaced', badge('v1.0.0', mono=True)), ('neutral · showsDot', badge('3 项', dot=True))])
    + block('category', '<div class="ns-row" style="gap:6px">' + ''.join(badge(c['label'], f'data-cat="{cid}"') for cid, c in CATS.items()) + '</div>')
    + block('status · showsDot', '<div class="ns-row" style="gap:6px">' + ''.join(badge(s['label'], f'data-status="{sid}"', dot=True) for sid, s in STATS.items()) + '</div>'),
    readme='''通用的行内标签，三种语气。

| 框架 | 实现 |
|---|---|
| React | `NotionBadge(category, status, monospaced, showsDot)`；分类与状态另有 `CategoryBadge`、`StatusBadge` |
| Vue | `NotionBadge.vue`（`dot` / `chip` / `status`） |
| Swift | `NotionBadge(_:tone:monospaced:showsDot:)`，`Tone`：`.neutral` / `.category(_)` / `.status(_)` |
| WPF | `NotionBadgeBorderStyle` + `NotionBadgeTextStyle` |

- neutral：`surface.bgSubtle` 底、1px `border.subtle`、`text.muted`，用于元数据和计数。
- category：分类底色 `bg`、文字 `text`，无边框。
- status：状态 fg / bg / border，可带前置圆点。
- 圆角 `radii.xs`，内边距 6 × 2.5。
- 调用方提供：文字、语气，可选等宽与圆点。
''')

card('CategoryPill', '数据展示', stacked=True, body=
    block('chip', '<div class="ns-row" style="gap:8px">' + ''.join(catpill(c) for c in CATS) + '</div>', first=True)
    + block('dot', '<div class="ns-row" style="gap:16px">' + ''.join(f'<span class="ns-catdot" data-cat="{cid}"><i class="ns-dot"></i>{c["label"]}</span>' for cid, c in CATS.items()) + '</div>')
    + block('icon-chip', '<div class="ns-row" style="gap:8px">' + ''.join(f'<span class="ns-catpill" data-cat="{cid}">{ico(CAT_ICON[c["icon"]])}{c["label"]}</span>' for cid, c in CATS.items()) + '</div>')
    + block('full', '<div class="ns-row" style="gap:14px 28px;align-items:flex-start">' + ''.join(f'<div class="ns-catfull" data-cat="{cid}"><b>{ico(CAT_ICON[c["icon"]])}{c["label"]}</b><span>{c["desc"]}</span></div>' for cid, c in CATS.items()) + '</div>'),
    readme='''七个领域分类的标签。

| 框架 | 实现 |
|---|---|
| React | `CategoryBadge`（`dot` / `chip` / `icon-chip` / `full`） |
| Vue | `NotionBadge.vue`（`category` + `dot` / `chip`） |
| Swift | `NotionCategoryPill(_:showDot:)` |
| WPF | `NotionCat<Research/…/Life>PillBorderStyle` + `…PillTextStyle` |

- chip：文字 `categories.<id>.text`（压在浅底上 ≥ 4.5:1），底 `categories.<id>.bg`，圆角 `radii.xs`，无边框。
- dot：7px 圆点取 `fg`，文字用 `text.muted`。
- 图标取 `fg`；`fg` 只做强调色，不直接当小字用。
- `course` 在两个主题下都是橙色，与黄色的 `warning` 状态区分。
- 分类的中文名、英文名、说明和图标名都在 `core/tokens.json` 的 `categories` 里，不在代码里另写。
- 调用方提供：分类 id 与变体。
''')

card('StatusPill', '数据展示', body=
    block('圆点 + 文字', '<div class="ns-row" style="gap:8px">' + ''.join(statuspill(s) for s in STATS) + '</div>', first=True)
    + block('用在业务里：文字由调用方给', '<div class="ns-row" style="gap:8px">' + statuspill('success', '已通过') + statuspill('warning', '待提交') + statuspill('danger', '已拒绝') + statuspill('info', '评审中') + statuspill('neutral', '已归档') + '</div>'),
    readme='''五种通用状态的标签：圆点加文字。

| 框架 | 实现 |
|---|---|
| React | `StatusBadge(status, label, outlined)` |
| Vue | `NotionBadge.vue`（`status` 变体） |
| Swift | `NotionStatusPill(_:label:)` |
| WPF | `NotionStatus<Success/Warning/Danger/Info/Neutral>PillBorderStyle` + `…PillTextStyle` |

- 五种状态：`success` / `warning` / `danger` / `info` / `neutral`。每种是一组三元色：fg 文字与圆点、bg 底色、border 1px 边框。
- 透明度规则：浅色底 12%、边 32%；深色底 15%、边 35%；`neutral` 更安静。
- fg 压在自身 bg 上 ≥ 4.5:1。
- 同一套状态贯穿表单校验、判题结果、AI Diff 增删、系统横幅和 Callout。
- 状态必须带文字，不只靠颜色。
- 调用方提供：状态 id 与文字。
''')

card('Avatar', '数据展示', body=
    cells([('24', '<span class="ns-avatar" data-cat="tools" style="--ns-size:24px">W</span>'),
           ('32（默认）', '<span class="ns-avatar" data-cat="tools">W</span>'),
           ('40', '<span class="ns-avatar" data-cat="research" style="--ns-size:40px">L</span>'),
           ('recommend', '<span class="ns-avatar" data-cat="recommend">Z</span>'),
           ('kaggle', '<span class="ns-avatar" data-cat="kaggle">K</span>')]),
    readme='''首字母头像，着色取分类色。

| 框架 | 实现 |
|---|---|
| React | `NotionAvatar(name, category, size)` |
| Vue | `NotionAvatar.vue`（`name`，`category`，`size`） |
| Swift | `NotionAvatar(name:category:size:)` |
| WPF | 无 |

- 取名字首字母大写；字号为边长的 0.4，圆角为边长的 0.32。
- 文字 `categories.<id>.text`，底 `categories.<id>.bg`，默认分类 tools，默认边长 32。
- 调用方提供：名字，可选分类与边长。
''')

# ============================== 导航
def siderow(icon, title, extra='', trailing='', disabled=False):
    dis = ' disabled' if disabled else ''
    return f'<button type="button" class="ns-siderow ns-ov {extra}"{dis}>{ico(icon)}<span>{title}</span>{trailing}</button>'.replace(' "', '"')
card('SidebarRow', '导航', body=
    '<div style="display:grid;grid-template-columns:220px auto;gap:0 14px;align-items:start">'
    '<div class="ns-sidebar">'
    + siderow('house', '概览')
    + siderow('folder', '申请项目', 'is-hover', '<span class="ns-reveal">' + ico('plus') + '</span>')
    + siderow('list-checks', '材料清单', 'is-selected', '<span class="ns-sidebadge">12</span>')
    + siderow('calendar', '日程', 'is-pressed')
    + siderow('settings', '设置', 'is-disabled', disabled=True)
    + '</div>'
    '<div class="ns-col" style="gap:1px;padding:8px 0">' + ''.join(f'<p class="ns-cap" style="height:30px;line-height:30px">{s}</p>' for s in ('idle', 'hover，行尾操作显现', 'selected', 'pressed', 'disabled')) + '</div>'
    '</div><div class="ns-block">' + cells([('focus', '<div class="ns-sidebar" style="width:220px">' + siderow('house', '概览', 'is-focus') + '</div>')]) + '</div>',
    readme='''侧栏里的一行导航项。

| 框架 | 实现 |
|---|---|
| React | `NotionSidebar` · `NotionSidebarRow(label, icon, badge, selected)` |
| Vue | `NotionSidebarRow.vue`（`label`，`badge`，`selected`，`#icon`） |
| Swift | `NotionSidebarRow(_:systemImage:badge:isSelected:action:)` · `NotionSidebarBadge` · `NotionRowButtonStyle(isSelected:)` |
| WPF | 无 |

- 行高 30，圆角 `radii.sm`，图标 13px 占 18 宽。
- idle 透明；hover、selected、pressed 分别叠 `interaction.hover` / `selected` / `pressed`，在 `surface.bgSubtle` 的侧栏上三者仍能区分。
- 选中项文字与图标升为 `text.primary` 半粗体，其余为 `text.muted`；选中项带 `aria-current="page"`。
- 不要用不透明的 `surface.bgHover` 做侧栏悬停：它在 `bgSubtle` 上约 1.05:1，看不见。
- 行尾可放计数徽章（`interaction.selected` 底），或悬停才出现的次要操作。
- 键盘聚焦：3px `interaction.focusRing` 光晕。disabled：`opacity.disabled`。
- 调用方提供：标题、图标、是否选中、点击动作，可选行尾内容。
''')

card('SectionHeader', '导航', body=
    '<div class="ns-col" style="gap:14px">'
    '<div class="ns-sechead"><h3>申请项目</h3><i>24</i><div>' + btn('ghost', '筛选', size='xs') + btn('icon', '添加', icon='plus', size='xs') + '</div></div>'
    '<hr class="ns-divider">'
    '<div class="ns-sechead"><h3>材料清单</h3></div>'
    + cap('NotionSectionHeader · NotionDivider')
    + '<p class="ns-eyebrow">Recently updated</p>' + cap('NotionEyebrow：中文界面不加英文 eyebrow')
    + '</div>',
    readme='''页面内的区块标题：衬线标题、可选计数、右侧操作。

| 框架 | 实现 |
|---|---|
| React | `NotionSectionHeader(title, count)` |
| Vue | `NotionSectionHeader.vue`（`title`，`count`，默认插槽放右侧操作） |
| Swift | `NotionSectionHeader(_:count:trailing:)` · `NotionDivider(_:)` · `NotionEyebrow(_:)` |
| WPF | `NotionSerifHeadingStyle` · `NotionDividerStyle` · `NotionEyebrowTextStyle` |

- 标题用字号角色 `title` 的衬线半粗体；计数等宽 `text.faint`；右侧放 ghost 或 icon 按钮。
- 标题只负责命名区块，下面不跟解释句。
- 分割线 1px `border.subtle`，不用系统分隔线。
- Eyebrow 是等宽大写小标签；中文界面上不加英文 eyebrow。
- 调用方提供：标题，可选计数与右侧操作。
''')

# ============================== 异步三态
card('LoadingSkeleton', '异步三态', stacked=True, body=
    '<div class="ns-cols3" role="status" aria-live="polite" aria-label="加载中">'
    + cell('list', '<div class="ns-skel" style="width:100%">' + ''.join('<div class="ns-skel-row"><i class="ns-bone" style="width:32px;height:32px;border-radius:var(--radius-sm)"></i><div class="ns-skel-lines"><i class="ns-bone" style="width:180px;height:12px"></i><i class="ns-bone" style="width:120px;height:10px"></i></div></div>' for _ in range(3)) + '</div>')
    + cell('card', '<div class="ns-skel-card" style="width:100%"><i class="ns-bone" style="height:88px;border-radius:var(--radius-sm)"></i><i class="ns-bone" style="width:210px;height:13px"></i><i class="ns-bone" style="width:140px;height:11px"></i></div>')
    + cell('paragraph', '<div class="ns-skel" style="width:100%">' + ''.join('<div class="ns-skel-para"><i class="ns-bone" style="height:12px"></i><i class="ns-bone" style="height:12px;margin-right:32px"></i><i class="ns-bone" style="height:12px;margin-right:84px"></i></div>' for _ in range(2)) + '</div>')
    + '</div>',
    readme='''加载态：按目标布局选骨架预设。

| 框架 | 实现 |
|---|---|
| React | `LoadingSkeleton(preset, count)` · `SkeletonBar` |
| Vue | `StateTriad.vue` 的 `loading`，`skeleton-preset` |
| Swift | `NotionLoadingSkeleton(preset:count:accessibilityLabel:)` |
| WPF | `NotionSkeletonBarStyle`（按目标布局叠放） |

- 三个预设：`list` / `card` / `paragraph`。
- 骨架条用 `surface.bgHover`，圆角 `radii.xs`，不透明度在 1 与 0.45 之间往复。
- 带 `role="status"`、`aria-live="polite"`，无障碍标签「加载中」；系统开启「减弱动态效果」时停止脉动。
- 在目标内容所在的同一个容器里原位切换，不另起占位提示框。
- 调用方提供：预设与条数。
''')

card('EmptyState', '异步三态', stacked=True, body=
    '<div class="ns-cols2">'
    + cell('Web：带虚线容器', '<div class="ns-empty ns-empty--boxed" role="status" style="width:100%">' + ico('inbox') + '<p class="ns-state-title">暂无内容</p><p class="ns-state-msg">新建一个项目，开始跟踪截止日期与材料。</p>' + btn('primary', '新建项目', 'ns-state-action') + '</div>')
    + cell('桌面：放进已有容器，不再套框；图标 28、字号取桌面一列', '<div class="ns-empty" data-density="desktop" role="status" style="width:100%">' + ico('inbox') + '<p class="ns-state-title">暂无内容</p><p class="ns-state-msg">新建一个项目，开始跟踪截止日期与材料。</p>' + btn('primary', '新建项目', 'ns-state-action') + '</div>')
    + '</div>',
    readme='''空状态：线框图标、一句话说明、可选的主操作。

| 框架 | 实现 |
|---|---|
| React | `EmptyState(icon, title, description, action)` |
| Vue | `StateTriad.vue` 的 `empty`（`empty-title`，`empty-description`，`empty-action-label`） |
| Swift | `NotionEmptyState(systemImage:title:message:actionTitle:action:)` |
| WPF | `NotionEmptyStateStyle`（用于 `HeaderedContentControl`） |

- 图标用 `text.faint`，线宽 1.5：Web 36px，桌面 28pt。
- 标题半粗体，默认文案「暂无内容」；说明用 `text.muted`，只写一句。
- 主操作可选；有的话就是这个区域唯一的 primary。
- Web 端带 `border.strong` 虚线框与半透明 `surface.bgSubtle` 底；桌面端放在已有的卡片或分栏里，不再套框。
- 调用方提供：标题，可选图标、说明与操作。
''')

card('ErrorState', '异步三态', stacked=True, body=
    '<div class="ns-cols2">'
    + cell('有重试', '<div class="ns-error" role="alert" style="width:100%">' + ico('circle-alert') + '<p class="ns-state-title">加载失败</p><p class="ns-state-msg">detail: upstream timed out after 30s</p>' + btn('quiet', '重试', 'ns-state-action') + '</div>')
    + cell('无重试', '<div class="ns-error" role="alert" style="width:100%">' + ico('circle-alert') + '<p class="ns-state-title">加载失败</p><p class="ns-state-msg">detail: permission denied</p></div>')
    + '</div>',
    readme='''错误态：警示图标、后端返回的错误信息、重试按钮。

| 框架 | 实现 |
|---|---|
| React | `ErrorState(title, message, onRetry, retryLabel)` |
| Vue | `StateTriad.vue` 的 `error`（`error-title`，`retry-label`，`@retry`） |
| Swift | `NotionErrorState(systemImage:title:message:retryTitle:onRetry:)` |
| WPF | `NotionErrorStateStyle`（用于 `HeaderedContentControl`） |

- 容器：1px `statuses.danger.border`，底为 `statuses.danger.bg` 的 45%，圆角 `radii.md`，带 `role="alert"`。
- 图标用 `statuses.danger.fg`；标题 `text.primary`，默认「加载失败」；信息 `text.muted`，直接展示后端的 `detail`。
- 重试用 quiet 按钮，默认文案「重试」，不用 primary。
- 不用 `alert()`，不留空白容器。
- 调用方提供：错误信息与重试回调，可选标题。
''')

# ============================== 排版
card('Prose', '排版', body=
    '<div class="prose-notion">'
    '<h2>布局即引导</h2>'
    '<p>多步操作用 <code>① → ② → ③</code> 的步骤槽呈现因果，规格拆成等宽键值签，例如 <code>720px · 1.75lh</code>。<mark class="flash-highlight" style="animation:none">反馈紧贴触发它的控件</mark>，详见 <a href="#">PARADIGM.md</a>。</p>'
    '<blockquote>界面需要两句话才能解释清楚时，改布局。</blockquote>'
    '<ul><li>界面用无衬线体，15px / 1.5</li><li>长文用衬线体，16px / 1.75</li></ul>'
    '<pre><code>node scripts/build-tokens.mjs --check</code></pre>'
    '</div>',
    readme='''长文排版容器。

| 框架 | 实现 |
|---|---|
| React · Vue | `core/css/prose-notion.css` 的 `.prose-notion` |
| Swift | `NotionProse` · `NotionProseHeading` · `NotionProseParagraph` · `NotionInlineCode` · `NotionBlockquote` |
| WPF | `NotionBodyTextStyle` · `NotionDisplayHeadingStyle` · `NotionInlineCodeTextStyle` 自行组合 |

- 衬线体，`typography.proseFontSize` / `lineHeightProse`，最大行宽 `layout.readingWidth`。
- H2 下带 `border.subtle` 发丝线；表格圆角包边、`surface.bgSubtle` 表头。
- 行内代码用 `code.inlineBg` / `code.inlineFg`；跳转闪烁与搜索高亮用 `highlight.flashBg`。
- Web 端把 Markdown 渲染结果包在 `<div class="prose-notion">` 里；代码块用 CodeBlock。
- 调用方提供：渲染好的内容。

预览用的样式是 `core/css/prose-notion.css` 的原文。
''')

_code = 'from notion_style_api import CamelModel, UtcDateTime\n\nclass Note(CamelModel):\n    note_id: str\n    created_at: UtcDateTime'
def codeblock(copy_cls, copy_label, copy_icon):
    return ('<div class="ns-code"><div class="ns-code-head"><div><span class="ns-code-lang">python</span><span class="ns-code-title">schemas.py</span></div>'
            f'<button type="button" class="ns-code-copy {copy_cls}" aria-label="复制代码">{ico(copy_icon)}{copy_label}</button></div><pre><code>{_code}</code></pre></div>').replace(' "', '"')
card('CodeBlock', '排版', body=
    codeblock('', '复制', 'copy')
    + '<div class="ns-block">' + cells([
        ('idle', f'<button type="button" class="ns-code-copy">{ico("copy")}复制</button>'),
        ('hover', f'<button type="button" class="ns-code-copy is-hover">{ico("copy")}复制</button>'),
        ('focus', f'<button type="button" class="ns-code-copy is-focus">{ico("copy")}复制</button>'),
        ('已复制，2 秒后复原', f'<button type="button" class="ns-code-copy is-copied">{ico("check")}已复制</button>')]) + '</div>',
    readme='''代码块：语言签、文件名、复制按钮。

| 框架 | 实现 |
|---|---|
| React | `CodeBlock(code, language, title, maxHeightClass, highlightedChildren)` |
| Vue | `NotionCodeBlock.vue`（`code`，`language`，`title`） |
| Swift | `NotionCodeBlock(_:language:title:)` |
| WPF | `NotionCodeBlockBorderStyle` + `NotionCodeTextStyle` |

- 容器 `surface.bgSubtle`、1px `border.subtle`、圆角 `radii.md`；代码用等宽体。
- 复制按钮文案「复制」；成功后直接在按钮上换成「已复制」与 `statuses.success` 三元色，2 秒后复原。
- 悬停只叠 `interaction.hover`；键盘聚焦显示 3px `interaction.focusRing`。
- Web 端最大高度 440，超出滚动，滚动条用 `.scrollbar-notion`。
- 调用方提供：代码文本，可选语言与标题。
''')

# ============================== Tokens（展示页）
def tk(css_token, name, value, chip_style=''):
    return f'<div class="ns-tk"><i class="ns-tk-chip" style="background:var(--{css_token});{chip_style}"></i><div><b>{name}</b><span>{value}</span></div></div>'

def theme_palette(theme):
    L = T['themes'][theme]
    out = []
    for g in ('surface', 'text', 'border', 'brand', 'code', 'highlight', 'chart'):
        out.append(f'<p class="ns-tk-group">{g}</p><div class="ns-tk-list">')
        for k, v in L[g].items():
            if isinstance(v, list):
                out += [tk(f'{g}-{k}-{i}', f'{k}[{i - 1}]', x) for i, x in enumerate(v, start=1)]
            else:
                out.append(tk(f'{g}-{k}', k, v))
        out.append('</div>')
    out.append('<p class="ns-tk-group">shadow</p><div class="ns-cols3" style="padding:6px 4px 10px">')
    for k, v in L['shadow'].items():
        out.append(f'<div class="ns-col" style="gap:8px"><div class="ns-tk-shadow" style="box-shadow:var(--shadow-{k})"></div><p class="ns-cap">{k}</p></div>')
    out.append('</div>')
    out.append(cap('interaction.* 是叠加色，见 InteractionOverlay'))
    return ''.join(out)
card('ThemePalette', 'Tokens', page=True, body=theme_palette,
     readme='`themes.light` 与 `themes.dark` 的 surface、text、border、brand、code、highlight、chart、shadow，取自 `core/tokens.json`。\n')

def overlay_demo(theme):
    L = T['themes'][theme]['interaction']
    def surf(cls, label):
        rows = ''.join(f'<div class="ns-ovrow ns-ov {state}"><span>{name}</span><i>{val}</i></div>' for name, state, val in (
            ('idle', '', '透明'), ('hover', 'is-hover', L['hover']), ('selected', 'is-selected', L['selected']), ('pressed', 'is-pressed', L['pressed'])))
        return (f'<div class="ns-col" style="gap:6px"><div class="ns-surface {cls}"><div class="ns-ovdemo">{rows}'
                f'<div class="ns-ovfocus">focusRing</div>'
                f'<div class="ns-ovrow ns-ovrow--opaque" style="margin-top:6px"><span>bgHover</span><i>不透明</i></div></div></div>{cap(label)}</div>')
    return ('<div class="ns-col" style="gap:14px">' + surf('ns-surface--bg', '叠在 surface.bg 上') + surf('ns-surface--subtle', '叠在 surface.bgSubtle 上（侧栏）')
            + surf('ns-surface--elevated', '叠在 surface.bgElevated 上（浮层）') + cap(f'focusRing {L["focusRing"]}，3px') + '</div>')
card('InteractionOverlay', 'Tokens', page=True, body=overlay_demo, readme='`interaction.hover / selected / pressed / focusRing` 叠在 `surface.bg`、`bgSubtle`、`bgElevated` 上的效果，末行对照不透明的 `surface.bgHover`。\n')

def semantic(theme):
    out = ['<p class="ns-tk-group">categories</p><div class="ns-col" style="gap:8px;margin-bottom:18px">']
    for cid, c in CATS.items():
        v = c[theme]
        out.append(f'<div style="display:grid;grid-template-columns:64px 64px 86px 1fr 330px;gap:12px;align-items:center" data-cat="{cid}">'
                   f'<span>{catpill(cid)}</span><span class="ns-catdot" data-cat="{cid}"><i class="ns-dot"></i>{c["label"]}</span>'
                   f'<span class="ns-cap">{cid}</span><span class="ns-t-callout">{c["labelEn"]} · {c["desc"]}</span>'
                   f'<span class="ns-cap">fg {v["fg"]} · text {v["text"]} · bg {v["bg"]}</span></div>')
    out.append('</div><p class="ns-tk-group">statuses</p><div class="ns-col" style="gap:8px">')
    for sid, s in STATS.items():
        v = s[theme]
        out.append(f'<div style="display:grid;grid-template-columns:140px 86px 1fr;gap:12px;align-items:center"><span>{statuspill(sid)}</span>'
                   f'<span class="ns-cap">{sid}</span><span class="ns-cap">{v["fg"]} · {v["bg"]} · {v["border"]}</span></div>')
    out.append('</div>')
    return ''.join(out)
card('SemanticColors', 'Tokens', page=True, stacked=True, body=semantic, readme='`categories` 七个分类色（fg 强调、text 文字、bg 浅底）与 `statuses` 五个状态色（fg、bg、border），取自 `core/tokens.json`。\n')

def radii(theme):
    R = T['radii']
    out = ['<p class="ns-tk-group">radii</p><div class="ns-row" style="gap:12px;margin-bottom:18px;align-items:flex-end">']
    for k in ('xs', 'sm', 'md', 'lg', 'xl', 'pill'):
        out.append(cell(f'{k} {R[k]}', f'<div class="ns-radius-box" style="border-radius:var(--radius-{k})"></div>'))
    out.append('</div><p class="ns-tk-group">presets</p><div class="ns-col" style="gap:12px">')
    for pid, p in R['presets'].items():
        boxes = ''.join(f'<div class="ns-radius-box" style="width:52px;height:38px;border-radius:var(--radii-presets-{pid}-{k})"></div>' for k in ('sm', 'md', 'lg'))
        out.append(f'<div style="display:grid;grid-template-columns:180px 1fr;gap:12px;align-items:center"><div class="ns-row" style="gap:8px">{boxes}</div>'
                   f'<div><p class="ns-cap">{pid} · {p["sm"]} / {p["md"]} / {p["lg"]}</p><p class="ns-t-caption" style="margin:2px 0 0">{p["desc"]}</p></div></div>')
    out.append('</div>')
    return ''.join(out)
card('RadiiPresets', 'Tokens', page=True, body=radii, readme='`radii` 的六档圆角与 `presets` 三套预设，取自 `core/tokens.json`。\n')

def motion_layout(theme):
    M, Lay = T['motion'], T['layout']
    out = ['<p class="ns-tk-group">motion</p><div class="ns-row" style="gap:12px;margin-bottom:6px">',
           '<div class="ns-motion-demo ns-ov ns-motion-demo--fast">fast · 悬停</div>', '<div class="ns-motion-demo ns-motion-demo--spring">spring · 悬停</div></div>',
           f'<p class="ns-cap">fast {M["fast"]}</p><p class="ns-cap" style="margin-bottom:18px">spring {M["spring"]}</p>',
           '<p class="ns-tk-group">layout · 控件与触控</p><div class="ns-col" style="gap:8px;margin-bottom:18px">']
    for key in ('controlHeightXs', 'controlHeightSm', 'controlHeightMd', 'controlHeightLg', 'touchTarget', 'headerHeight'):
        w = Lay[key] if key == 'touchTarget' else 120
        out.append(f'<div class="ns-measure"><i style="width:{w}px;height:var(--layout-{key})"></i>{key} {Lay[key]}</div>')
    out.append('</div><p class="ns-tk-group">layout · 宽度（按比例缩小）</p><div class="ns-col" style="gap:8px">')
    for key in ('readingWidth', 'contentWidth', 'wideWidth'):
        out.append(f'<div class="ns-col" style="gap:4px"><div class="ns-widthbar" style="width:calc(var(--layout-{key}) * 100% / {Lay["wideWidth"]}px)"></div><p class="ns-cap">{key} {Lay[key]}</p></div>')
    out.append('</div><p class="ns-tk-group" style="margin-top:18px">spacing</p><div class="ns-col" style="gap:6px">')
    for key, px in T['spacing'].items():
        out.append(f'<div class="ns-measure"><i style="width:var(--spacing-{key});height:14px;border-radius:2px"></i>{key} {px}</div>')
    out.append(f'</div><p class="ns-tk-group" style="margin-top:18px">opacity</p><div class="ns-row">{btn("quiet", "disabled", disabled=True)}<p class="ns-cap">disabled {T["opacity"]["disabled"]}</p></div>')
    return ''.join(out)
card('MotionLayout', 'Tokens', page=True, body=motion_layout, readme='`motion` 的两条过渡、`layout` 的控件高度阶梯与三档宽度、`spacing` 间距阶梯、`opacity.disabled`，取自 `core/tokens.json`。\n')

def type_scale(theme):
    S = T['typography']['scale']
    fam = {'display': 'serif', 'title': 'serif', 'mono': 'mono'}
    weight = {'display': 700, 'title': 600, 'headline': 600, 'control': 500}
    sample = {'display': '设计范式', 'title': '跨端必选交互', 'headline': '异步数据三态组件', 'body': '任何涉及网络请求的视图都要显式实现三态。',
              'control': '重试 · 新建条目', 'callout': '直接展示后端返回的 detail', 'caption': '科研 · 12-09 · 3 条', 'mono': 'build-tokens.mjs --check'}
    out = ['<div style="display:grid;grid-template-columns:72px minmax(0,1fr) minmax(0,1fr);gap:12px 16px;align-items:baseline">',
           '<span></span>' + cap('Web') + cap('桌面 · data-density="desktop"')]
    for role in sample:
        style = f'font-family:var(--font-{fam.get(role, "sans")});font-weight:{weight.get(role, 400)};line-height:1.3;overflow:hidden;text-overflow:ellipsis;white-space:nowrap'
        out.append(cap(f'{role}<br>{S[role]["web"]} / {S[role]["desktop"]:g}'))
        out.append(f'<span style="font-size:var(--typography-scale-{role}-web);{style}">{sample[role]}</span>')
        out.append(f'<span style="font-size:var(--typography-scale-{role}-desktop);{style}">{sample[role]}</span>')
    out.append('</div>')
    return ''.join(out)
card('TypeScale', 'Tokens', page=True, stacked=True, body=type_scale, readme='`typography.scale` 的八个字号角色，每个角色有 Web 与桌面两个取值，取自 `core/tokens.json`。Web 输出 `--font-size-<role>`，容器加 `data-density="desktop"` 即切到桌面一列。\n')
