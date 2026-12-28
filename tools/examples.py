"""Copies your own saved profiles (profiles/JOB_SUB.json) into examples/, so other people can use them, then rebuilds docs/examples.js.
Run it after changing a profile you want to share:  python tools/examples.py   or only some:  python tools/examples.py WAR_SAM MNK_WAR
To read them from another copy of the addon, add its profiles folder:  python tools/examples.py C:/Games/Windower/addons/AutoPilot/profiles

Other players' names are taken out: who gets your buffs, and who you assist. Your own files are only read.
With no names given it also copies your settings of the built-in addons (data/) to examples/settings/,
without logs, saved prices, icons, what is in your bags, or names of players and accounts."""
import json, pathlib, re, runpy, sys

root = pathlib.Path(__file__).resolve().parent.parent
wanted = [a for a in sys.argv[1:] if re.fullmatch(r'[A-Z]{3}_[A-Z]{3,4}', a)]
folders = [a for a in sys.argv[1:] if a not in wanted]
source = pathlib.Path(folders[0]) if folders else root / 'profiles'


PEOPLE = {'names', 'assist', 'first', 'who', 'devotion_to', 'geo_to', 'entrust_to'}
def without_players(v):
    if isinstance(v, list): return [without_players(x) for x in v]
    if not isinstance(v, dict): return v
    return {k: [] if k in PEOPLE and isinstance(x, list) else '' if k in PEOPLE and isinstance(x, str) else without_players(x) for k, x in v.items()}


found = {f.stem: f for f in sorted(source.glob('*.json')) if '@' not in f.stem} # not the extra ones, like WAR_SAM@Sortie
for name in wanted:
    if name not in found: sys.exit(f'No {name}.json in {source}')
if not found: sys.exit(f'No saved profiles in {source}')
(root / 'examples').mkdir(exist_ok=True)
for name in wanted or found:
    p = without_players(json.loads(found[name].read_text(encoding='utf8')))
    (root / f'examples/{name}.json').write_text(json.dumps(p, indent=2, ensure_ascii=False) + '\n', encoding='utf8', newline='\n')
    print('Copied', name)


# ------------------------------------------------------------------ your settings of the built-in addons
# data/ becomes examples/settings/, without what is only yours: logs, saved prices, icons, what is in your bags,
# and names of players and accounts. Settings for one character are folded into everyone's, so no name is left.
SKIP = re.compile(r'(^icons/|\.tsv$|_fishing|^findall/(?!settings\.xml$)|^sellnpc/.*\.json$)')
NAMES = {'accounts', 'ignore_players', 'whitelist', 'blacklist', 'names', 'assist'}
TOKEN = re.compile(r'<\?.*?\?>|<!--.*?-->|<[^>]+>|[^<]+', re.S)


def parse(text):
    top = {'tag': None, 'kids': [], 'text': ''}
    stack = [top]
    for t in TOKEN.findall(text):
        if t.startswith('<?'): continue
        if t.startswith('<!--'): stack[-1]['kids'].append({'comment': t})
        elif t.startswith('</'): stack.pop()
        elif t.startswith('<'):
            node = {'tag': re.match(r'<\s*([^\s/>]+)', t)[1], 'kids': [], 'text': ''}
            stack[-1]['kids'].append(node)
            if not t.endswith('/>'): stack.append(node)
        else: stack[-1]['text'] += t
    return top


def merge(into, more):
    for k in more['kids']:
        if 'comment' in k: continue
        same = next((x for x in into['kids'] if x.get('tag') == k['tag']), None)
        if same and same['kids'] and k['kids']: merge(same, k)
        elif same: same.update(kids=k['kids'], text=k['text'])
        else: into['kids'].append(k)


def tidy(node):
    for k in node['kids']:
        if 'comment' in k: continue
        if k['tag'] in NAMES: k['kids'], k['text'] = [], ''
        tidy(k)


def write(node, depth=0):
    pad, out = '    ' * depth, []
    for k in node['kids']:
        if 'comment' in k: out.append(pad + k['comment'])
        elif k['kids']: out += [f"{pad}<{k['tag']}>", *write(k, depth + 1), f"{pad}</{k['tag']}>"]
        elif k['text'].strip(): out.append(f"{pad}<{k['tag']}>{k['text'].strip()}</{k['tag']}>")
        else: out.append(f"{pad}<{k['tag']} />")
    return out


def settings_example(text):
    """One addon's settings file, with every character's own settings in global and no names of players."""
    doc = parse(text)
    settings = next(k for k in doc['kids'] if k.get('tag') == 'settings')
    sections = [k for k in settings['kids'] if 'tag' in k]
    everyone = next((k for k in sections if k['tag'] == 'global'), None)
    if everyone:
        for k in sections:
            if k is not everyone: merge(everyone, k)
        settings['kids'] = [k for k in settings['kids'] if 'comment' in k or k is everyone]
    tidy(settings)
    return '\n'.join(['<?xml version="1.1" ?>', *write(doc)]) + '\n'


if not wanted:
    data, to = source.parent / 'data', root / 'examples/settings'
    for f in sorted(data.rglob('*')) if data.is_dir() else []:
        name = f.relative_to(data).as_posix()
        if not f.is_file() or SKIP.search(name) or f.suffix not in ('.xml', '.lua'): continue
        text = f.read_text(encoding='utf8', errors='replace')
        (to / name).parent.mkdir(parents=True, exist_ok=True)
        (to / name).write_text(settings_example(text) if f.suffix == '.xml' else text, encoding='utf8', newline='\n')
        print('Copied settings', name)

runpy.run_path(str(root / 'tools/starters.py'))
