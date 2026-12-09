"""Assemble components/bundle.css, every preview.html + README.md, and local harness copies."""
import json, os, re, shutil, sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import previews as P

REPO = P.REPO
OUT = os.environ.get('NS_DS_OUT') or os.path.join(HERE, 'project')
LOCAL = os.path.join(HERE, '.out', 'local')
HEIGHTS = os.path.join(HERE, 'heights.json')
heights = json.load(open(HEIGHTS)) if os.path.exists(HEIGHTS) else {}

FONTS = ('https://fonts.googleapis.com/css2?family=Inter+Tight:wght@400;500;600;700&amp;family=JetBrains+Mono:wght@400;500;600'
         '&amp;family=Noto+Serif+SC:wght@400;600;700&amp;family=Source+Serif+4:ital,opsz,wght@0,8..60,400..700;1,8..60,400..700&amp;display=swap')

def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)

# ------------------------------------------------------------------ bundle.css
meta = json.load(open(os.path.join(HERE, '.out', 'tokens_meta.json'), encoding='utf-8'))
bridge = ['/* ==========================================================================',
          '   1. 桥接：把 winbeau/notion-style 的 core/generated/tokens.css 变量名',
          '   映射到本设计系统 tokens.json 生成的变量名。只做别名，不含任何取值。',
          '   声明在 :root 与 [data-theme] 上，嵌套的主题面板会重新解析。',
          '   ========================================================================== */',
          ':root,[data-theme]{']
for css_var, token in meta['bridge']:
    bridge.append(f'  {css_var}:var(--{token});')
bridge.append('}')
# tokens.css 里由其他变量派生的名字：拆开的时长与曲线、旧别名、桌面密度字号。
tokens_css = open(f'{REPO}/core/generated/tokens.css', encoding='utf-8').read()
root = re.search(r':root\s*\{(.*?)\n\}', tokens_css, re.S).group(1)
derived = dict(re.findall(r'(--[a-z0-9-]+):\s*([^;]+);', root))
bridge.append(':root,[data-theme]{')
for name in ('--duration-fast', '--ease-fast', '--duration-spring', '--ease-spring', '--bg-hover', '--line-strong', '--chart-blue', '--chart-teal'):
    bridge.append(f'  {name}:{derived[name]};')
bridge.append('}')
bridge.append('[data-density="desktop"],[data-density="desktop"] [data-theme]{')
for role in P.T['typography']['scale']:
    if role != 'desc':
        bridge.append(f'  --font-size-{role}:var(--typography-scale-{role}-desktop);')
bridge.append('}')
ns = open(os.path.join(HERE, 'ns.css'), encoding='utf-8').read()
comp = open(f'{REPO}/core/css/components-notion.css', encoding='utf-8').read()
prose = open(f'{REPO}/core/css/prose-notion.css', encoding='utf-8').read()
bundle = ('\n'.join(bridge) + '\n\n/* ==========================================================================\n   2. core/css/components-notion.css 原文（Web 组件的规范样式）\n   ========================================================================== */\n'
          + comp.rstrip() + '\n\n' + ns.rstrip() + '\n\n/* ==========================================================================\n   4. core/css/prose-notion.css 原文\n   ========================================================================== */\n' + prose)
write(os.path.join(OUT, 'components', 'bundle.css'), bundle)

# ------------------------------------------------------------------ previews
def pane(theme, label, body):
    return f'<section class="ns-pane" data-theme="{theme}"><p class="ns-pane-tag">{label}</p>{body}</section>'

def page(name, c):
    body = c['body']
    light = body('light') if callable(body) else body
    dark = body('dark') if callable(body) else body
    h = heights.get(name, 320)
    cls = 'ns-themes is-stacked' if c['stacked'] else 'ns-themes'
    w = ' width=880' if name in ('Button', 'DataTable', 'SemanticColors', 'TypeScale') else ''
    return (f'<!-- @dsCard group="{c["group"]}" height={h}{w} -->\n<!doctype html>\n<html lang="zh-CN">\n<head>\n<meta charset="utf-8">\n'
            f'<title>{name}</title>\n<link rel="preconnect" href="https://fonts.googleapis.com">\n<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>\n'
            f'<link rel="stylesheet" href="{FONTS}">\n</head>\n<body class="ns-doc">\n<div class="{cls}">\n'
            f'{pane("light", "浅色", light)}\n{pane("dark", "深色", dark)}\n</div>\n</body>\n</html>\n')

LOCAL_HEAD = ('<link rel="stylesheet" href="tokens.css"><link rel="stylesheet" href="bundle.css">'
              '<script>document.documentElement.setAttribute("data-theme",location.hash==="#dark"?"dark":"light")</script></head>')

if os.path.isdir(LOCAL):
    shutil.rmtree(LOCAL)
os.makedirs(LOCAL)
for name, c in P.CARDS.items():
    html = page(name, c)
    write(os.path.join(OUT, 'components', name, 'preview.html'), html)
    write(os.path.join(OUT, 'components', name, 'README.md'), f'# {name}\n\n' + c['readme'])
    write(os.path.join(LOCAL, f'{name}.html'), html.replace('</head>', LOCAL_HEAD, 1))

cover = os.path.join(HERE, 'cover.html')
if os.path.exists(cover):
    html = open(cover, encoding='utf-8').read()
    write(os.path.join(OUT, 'components', 'Cover', 'preview.html'), html)
    write(os.path.join(LOCAL, 'Cover.html'), html.replace('</head>', LOCAL_HEAD, 1))

shutil.copy(os.path.join(HERE, '.out', 'tokens.css'), os.path.join(LOCAL, 'tokens.css'))
write(os.path.join(LOCAL, 'bundle.css'), bundle)
shutil.copy(os.path.join(HERE, 'audit.js'), os.path.join(LOCAL, 'audit.js'))
names = list(P.CARDS) + (['Cover'] if os.path.exists(cover) else [])
write(os.path.join(LOCAL, 'index.html'), '<!doctype html><meta charset="utf-8"><title>harness</title><style>body{margin:0;font:12px monospace}iframe{display:block;border:0;border-bottom:1px solid #888;width:100%}</style>'
      + ''.join(f'<p>{n}</p><iframe data-name="{n}" src="{n}.html"></iframe>' for n in names)
      + '<script src="audit.js"></script><script>const t=location.hash||"#light";document.querySelectorAll("iframe").forEach(f=>{f.src=f.dataset.name+".html"+t;f.onload=()=>{f.style.height=f.contentDocument.documentElement.scrollHeight+"px"}})</script>')

# ------------------------------------------------------------------ checks
defined = set(re.findall(r'^\s*(--[A-Za-z0-9_-]+)\s*:', open(os.path.join(HERE, '.out', 'tokens.css')).read(), re.M))
defined |= set(re.findall(r'(--[A-Za-z0-9_-]+)\s*:', bundle))
allhtml = ''.join(open(os.path.join(OUT, 'components', n, 'preview.html'), encoding='utf-8').read() for n in names)
defined |= set(re.findall(r'(--[A-Za-z0-9_-]+)\s*:', allhtml))
used = set(re.findall(r'var\((--[A-Za-z0-9_-]+)', bundle + allhtml))
print('undefined vars:', sorted(used - defined) or 'none')
classes_css = set(re.findall(r'\.((?:ns|prose|flash)-[A-Za-z0-9_-]+|is-[A-Za-z0-9_-]+)', bundle))
classes_html = set()
for m in re.findall(r'class="([^"]*)"', allhtml):
    classes_html |= set(m.split())
print('html classes without css:', sorted(c for c in classes_html if c not in classes_css) or 'none')
literal = re.compile(r'#[0-9a-fA-F]{3,8}\b|rgba?\(|hsla?\(|oklch\(|(?<![-\w])(?:white|black)(?![-\w])')
def strip_comments(s):
    return re.sub(r'/\*.*?\*/', '', re.sub(r'<!--.*?-->', '', s, flags=re.S), flags=re.S)
hits = []
for n in names:
    src = strip_comments(open(os.path.join(OUT, 'components', n, 'preview.html'), encoding='utf-8').read())
    for m in re.finditer(r'style="([^"]*)"|<style>(.*?)</style>|(?:fill|stroke|color)="([^"]*)"', src, re.S):
        seg = next(g for g in m.groups() if g is not None)
        if literal.search(seg):
            hits.append((n, seg[:80]))
print('literal colors in previews:', hits or 'none')
css_hits = [(i + 1, l.strip()[:110]) for i, l in enumerate(strip_comments(bundle).split('\n')) if literal.search(l)]
print('literal colors in bundle.css:', css_hits or 'none')
print('cards:', len(P.CARDS), 'bundle bytes:', len(bundle.encode()))
