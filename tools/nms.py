"""Builds lib/nms.lua, the notorious monsters of every zone, for the Hunts page and the hunt helper. Run again after a big game update:
    python tools/nms.py FOLDER
After a change to tools/nm_waits.py alone, this puts those waits in the list there is, without downloading anything:
    python tools/nms.py waits
FOLDER keeps what it downloads, so a second run is quick. Empty it to start afresh. The first run takes about half an hour, as BG Wiki asks robots for
30 seconds between two requests. It needs git, Windower and the game on this PC. Where each thing comes from:
- which NMs there are, how they appear, their place, times and drops: BG Wiki (https://www.bg-wiki.com). Only such facts, never its sentences.
- the numbers that tell enemies apart: the game's own files. Items and zones: Windower's lists.
- regions, the numbers of placeholders, and what the wiki leaves out: LandSandBoat (https://github.com/LandSandBoat/server), GNU GPL version 3.
- how long some NMs with a placeholder stay away, where BG Wiki doesn't say: tools/nm_waits.py.
Nothing is guessed. A time is only there when a wiki gives it, or when LandSandBoat has a range of its own for that one NM. One that is only
what some players saw is marked with an a."""
import collections, json, pathlib, re, struct, subprocess, sys, time, urllib.parse, urllib.request
import nm_waits

root = pathlib.Path(__file__).resolve().parent.parent
if sys.argv[1:] == ['waits']:
    path = root / 'lib' / 'nms.lua'
    filled, new = nm_waits.fill(path.read_text('utf8').split('\n'))
    path.write_text('\n'.join(filled), encoding='utf8', newline='\n')
    sys.exit(print(new, 'new waits'))
import winreg
kept = pathlib.Path(sys.argv[1]).resolve()
kept.mkdir(parents=True, exist_ok=True)
res = root.parent.parent / 'res'
if not res.exists(): res = pathlib.Path('C:/Games/Windower/res')
API, WAIT = 'https://www.bg-wiki.com/api.php?', 30
FIRST = 0x1000000  # full numbers start here: this, then 4096 for each zone, then the short number
norm = lambda s: re.sub(r'[^a-z0-9]', '', s.lower())

# Where the wiki uses another name than the game
PAGES = {'Ship bound for Mhaura': 'Ferry - Mhaura/Selbina', 'Ship bound for Selbina': 'Ferry - Mhaura/Selbina',
    'Open sea route to Al Zahbi': 'Ferry - Mhaura/Al Zahbi', 'Open sea route to Mhaura': 'Ferry - Mhaura/Al Zahbi',
    'Silver Sea route to Al Zahbi': 'Ferry - Nashmau/Al Zahbi', 'Silver Sea route to Nashmau': 'Ferry - Nashmau/Al Zahbi'}
# Regions neither source gives. The others without one are listed by their expansion alone.
REGIONS = {263: 'East Ulbuka Territory', 220: 'Ferries', 221: 'Ferries', 227: 'Ferries', 228: 'Ferries', 46: 'Ferries', 47: 'Ferries', 58: 'Ferries', 59: 'Ferries'}
ORDER = ['Original areas', 'Rise of the Zilart', 'Chains of Promathia', 'Treasures of Aht Urhgan', 'Wings of the Goddess', 'Abyssea', 'Seekers of Adoulin', "Rhapsodies of Vana'diel"]
ZILART = {113, 114, 121, 122, 123, 124, 125, 128, 130, 134, 135, 153, 154, 159, 160, 163, 168, 170, 173, 174, 176, 177, 178, 179, 180, 181, 185, 186, 187, 188,
    201, 202, 203, 205, 207, 208, 209, 211, 212, 213, 226}
GODDESS = {129, 136, 137, 138, 155, 156, 164, 171, 175, 182}
ABYSSEA = {15, 45, 132, 215, 216, 217, 218, 253, 254, 255}

def expansion(z):
    if z in ABYSSEA: return 'Abyssea'
    if z in GODDESS or 80 <= z <= 99: return 'Wings of the Goddess'
    if z in ZILART: return 'Rise of the Zilart'
    if z <= 44: return 'Chains of Promathia'
    if z <= 79: return 'Treasures of Aht Urhgan'
    if 256 <= z <= 280: return 'Seekers of Adoulin'
    if z > 280: return "Rhapsodies of Vana'diel"
    return 'Original areas'

def lua_list(name, *fields):
    text = (res / f'{name}.lua').read_text('utf8')
    out = {}
    for line in re.findall(r'^    \[\d+\] = \{(.*)\},?$', text, re.M):
        f = dict((k, v.replace('\\', '')) for k, v in re.findall(r'(\w+)="((?:[^"\\]|\\.)*)"', line))
        out[int(re.search(r'\bid=(\d+)', line)[1])] = [f.get(x, '') for x in fields]
    return out

ZONES = {z: n for z, (n,) in lua_list('zones', 'en').items()}
ITEMS = {}
for number, (short, long, kind) in lua_list('items', 'en', 'enl', 'category').items():
    for n in (short, long): ITEMS.setdefault(norm(n), (short, kind in ('Weapon', 'Armor')))

# ---- what it reads

last = 0
def ask(**q):
    global last
    time.sleep(max(0, WAIT - (time.time() - last)))
    q.update(format='json', formatversion=2, action='query', maxlag=5)
    with urllib.request.urlopen(urllib.request.Request(API + urllib.parse.urlencode(q), headers={'User-Agent': 'ffxi-nm-list-script'}), timeout=90) as f: d = json.load(f)
    last = time.time()
    if 'error' in d: sys.exit(f"BG Wiki said: {d['error']}")
    return d

def wiki(name, asks):
    """{title: text}, and '>old title': new title. Kept in a file."""
    path, got = kept / (name + '.json'), {}
    if path.exists(): return json.loads(path.read_text('utf8'))
    for q in asks:
        more = {}
        while True:
            d = ask(prop='revisions', rvprop='content', rvslots='main', **q, **more)
            for p in d.get('query', {}).get('pages', []):
                if p.get('revisions'): got[p['title']] = p['revisions'][0]['slots']['main']['content']
            for r in d.get('query', {}).get('redirects', []): got['>' + r['from']] = r['to']
            print(name, len(got), flush=True)
            if 'continue' not in d: break
            more = d['continue']
    path.write_text(json.dumps(got), 'utf8')
    return got

page = lambda n: PAGES.get(n) or re.sub(r'\[(.*?)\]', r'(\1)', n).replace('#', '')
titles = sorted({page(n) for n in ZONES.values()})
zone_pages = wiki('zones', [dict(titles='|'.join(titles[i:i + 50]), redirects=1) for i in range(0, len(titles), 50)])
nm_pages = wiki('nms', [dict(generator='categorymembers', gcmtitle='Category:Notorious Monster', gcmtype='page', gcmlimit=50)])

lsb = kept / 'lsb'
if not lsb.exists():
    subprocess.run(['git', 'clone', '-q', '--depth', '1', '--filter=blob:none', '--sparse', 'https://github.com/LandSandBoat/server.git', str(lsb)], check=True)
    subprocess.run(['git', '-C', str(lsb), 'sparse-checkout', 'set', '--no-cone', '/data/enums/*', '/data/zones/*/mobs.yaml', '/scripts/zones/*/mobs/*',
        '/src/map/utils/zoneutils.cpp'], check=True)

with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, r'SOFTWARE\WOW6432Node\PlayOnlineUS\InstallFolder') as key: game = pathlib.Path(winreg.QueryValueEx(key, '0001')[0])
def client(z):
    """{full number: name} of every enemy and person of a zone, from the game's own files. See lib/mobids.lua."""
    number = 6720 + z if z < 256 else 86235 + z
    for rom in range(1, 10):
        folder, n = game if rom == 1 else game / f'ROM{rom}', '' if rom == 1 else rom
        if not (folder / f'VTABLE{n}.DAT').exists(): continue
        has = (folder / f'VTABLE{n}.DAT').read_bytes()
        if number < len(has) and has[number] == rom:
            at = struct.unpack_from('<H', (folder / f'FTABLE{n}.DAT').read_bytes(), number * 2)[0]
            data, out = (game / f'ROM{n}' / str(at >> 7) / f'{at & 127}.DAT').read_bytes(), {}
            for i in range(0, len(data) - 31, 32):
                full, name = struct.unpack_from('<I', data, i + 28)[0], data[i:i + 28].split(b'\0')[0].decode('latin1')
                if (full - FIRST) >> 12 == z and name.strip(): out[full] = name
            return out
    return {}

slugs = {m[1]: int(m[2]) for m in re.finditer(r'^  (\w+): +(\d+)', (lsb / 'data/enums/zone.yaml').read_text('utf8').split('values:')[1], re.M)}
def server(slug):
    """What LandSandBoat has: templates {key: {show, type, how, loot}}, spawns {number: key}, slots [{number: chance}]."""
    path = lsb / 'data/zones' / slug / 'mobs.yaml'
    parts = re.split(r'^(templates|spawns|slots):\n', path.read_text('utf8') if path.exists() else '', flags=re.M)
    part, templates, spawns, slots = dict(zip(parts[1::2], parts[2::2])), {}, {}, []
    for b in re.split(r'^  (?=\S)', part.get('templates', ''), flags=re.M)[1:]:
        get = lambda pattern: (re.search(pattern, b, re.M) or ['', ''])[1]
        name = b.split(':')[0]
        templates[name] = {'show': norm(get(r'^    display_name: +(.*)$') or name), 'type': re.findall(r'\w+', get(r'^    type: +\[(.*?)\]')),
            'how': re.findall(r'\w+', get(r'^        type: +\[(.*?)\]')), 'loot': re.findall(r'^ +item: +(\w+)', b, re.M)}
    for m in re.finditer(r'^  (\d+):\n    template: +(\S+)', part.get('spawns', ''), re.M): spawns[int(m[1])] = m[2]
    for b in re.split(r'^  - ', part.get('slots', ''), flags=re.M)[1:]:
        slots.append({int(a): 'chance' in c for a, c in re.findall(r'^ +(\d{8}): \{(.*?)\}', b, re.M)})
    return templates, spawns, slots

code = (lsb / 'src/map/utils/zoneutils.cpp').read_text('utf8')
region_of, waiting = {}, []
for m in re.finditer(r'case xi::ZoneId::(\w+):|return xi::Region::(\w+);', code[code.index('auto GetCurrentRegion(const'):]):
    if m[1]: waiting.append(norm(m[1]))
    else: region_of.update((x, norm(m[2])) for x in waiting); waiting = []
NAMES = {norm(n): n for (n,) in lua_list('regions', 'en').values()}
NAMES.update(qufimisland='Qufim', mamooljasavage=NAMES['mamooljasavagelands'], halvung=NAMES['halvungterritory'], arrapago=NAMES['arrapagoislands'],
    alzadaal=NAMES['ruinsofalzadaal'], eastulbuka=NAMES['eastulbukaterritory'], adoulinislands=NAMES['theadoulinislands'],
    **{x + 'front': NAMES['the' + x + 'front'] for x in ('ronfaure', 'norvallen', 'gustaberg', 'derfland', 'sarutabaruta', 'aragoneu', 'fauregandi', 'valdeaunia')})

# ---- reading the wiki's text

def templates(text, name):
    """Every use of a template, as {field: text}. Fields are on lines of their own, like |NM.Name=..."""
    out = []
    for m in re.finditer(r'\{\{\s*' + name + r'\s*(?=\n|\|)', text):
        deep, i = 0, m.end()
        while i < len(text):
            two = text[i:i + 2]
            if two == '{{': deep += 1; i += 2
            elif two == '}}':
                if not deep: break
                deep -= 1; i += 2
            else: i += 1
        found = re.split(r'^\s*\|\s*([\w. ]+?)\s*=', text[m.end():i], flags=re.M)
        out.append({k: v.strip() for k, v in zip(found[1::2], found[2::2])})
    return out

def links(text): return [x.strip() for x in re.findall(r'\[\[:?(?!File:|Image:)(?:[^\]|]*\|)*([^\]|]*)\]\]', text) if x.strip() not in ('???', '')]
def plain(text):
    text = re.sub(r'\{\{!\}\}', '|', re.sub(r'<!--.*?-->', '', text, flags=re.S))
    text = re.sub(r'\[\[:?(?:[^\]|]*\|)*([^\]|]*)\]\]', r'\1', text)
    return re.sub(r'\s+', ' ', re.sub(r"<[^>]*>|'{2,}|\{\{[^{}]*\}\}", ' ', text)).strip()

HOUR = {'min': 1, 'hr': 60, 'hou': 60, 'day': 1440, 'ear': 1440}
def minutes(text):
    """(first, last) minute after its death, from '2-4 hrs.' or '48 to 72 hours', or None. Nothing with a question mark or a verification mark."""
    if re.search(r'question|verification', text, re.I): return None
    unit = r'\s*(?:(min|hr|hou|day|earth)\w*\.?)?\s*'
    m = re.search(r'(\d+(?:\.\d+)?)' + unit + r'(?:(?:-|~|to)\s*(\d+(?:\.\d+)?)' + unit + ')?', text.replace('\u2013', '-'), re.I)
    if not m or not (m[2] or m[4]): return None
    last = HOUR[(m[4] or m[2])[:3].lower()]
    first, end = int(float(m[1]) * (HOUR[m[2][:3].lower()] if m[2] else last)), int(float(m[3]) * last) if m[3] else None
    if end is None: end = first
    return (first, end) if 0 < first <= end else None

WEATHER = {'fire': 'fire', 'ice': 'ice', 'wind': 'wind', 'earth': 'earth', 'lightning': 'lightning', 'thunder': 'lightning', 'water': 'water', 'light': 'light', 'dark': 'dark'}
def when(text):
    """The weather, the time of day or the moon it needs, in our own words."""
    out = []
    for w in re.findall(r'\{\{\s*(\w+)\s*\}\}', text) + re.findall(r'during (\w+) weather', text):
        if w.lower() in WEATHER and f'in {WEATHER[w.lower()]} weather' not in out: out.append(f'in {WEATHER[w.lower()]} weather')
    if re.search(r'\bfog\b', text, re.I): out.append('in fog')
    hours = re.search(r'(\d+:00)\s*(?:-|to|and)\s*(\d+:00)', text)
    if hours: out.append(f'from {hours[1]} to {hours[2]}')
    elif re.search(r'during the day', text): out.append('by day')
    moon = re.search(r'(Full|New) Moon', text)
    if moon: out.append(f'at {moon[1].lower()} moon')
    return ' '.join(out)

OWN, HOLDER, ITEM, QUEST, OTHER = 'own', 'holder', 'item', 'quest', 'other'
def how(text):
    """(kind, detail, names of placeholders, (first, last minute) or None, shared) from what the wiki says about how an NM appears."""
    text = text.replace('\n', ' ').strip()
    label = plain((re.match(r"'''(.*?)'''?:?|(\w+)", text) or [''])[0]).strip(': ').lower()
    rest = re.sub(r"^'''.*?'''?\s*:?", '', text) if text.startswith("'''") else text
    named, names = links(rest), ', '.join(dict.fromkeys(links(rest)))[:150]
    if label.startswith('lottery') or re.search(r'spawn from \[\[|placeholder', text, re.I): return HOLDER, when(text), links(text), minutes(rest), False
    if re.search(r'^(timed?\b|random|weather|full moon|new moon|undead|always|17:00|time of day)', label): return OWN, when(text), [], minutes(text) if label.startswith('time') and label != 'time of day' else None, 'share' in text
    if label.startswith(('forc', 'defeat')) or re.match(r'trad(e|ing)\b|examin|check', label) or re.search(r'\b[Tt]rad(e|ing)\b.*\?\?\?', text): return ITEM, names, [], None, False
    if label in ('voidwatch', 'voidwalker'): return ITEM, f'{label.capitalize()}: {names}', [], None, False
    if label == 'unm':
        cost = re.search(r'([\d,]+)\s*Unity', rest)
        return ITEM, f'Unity, {cost[1]} accolades' if cost else 'Unity', [], None, False
    if label in ('quest', 'mission'): return QUEST, named[0] if named else '', [], None, False
    if label.startswith(('assists', 'pet', 'summoned')) or re.search(r'[Ss]pawn(s|ed) with', rest): return OTHER, f'with {(links(text) or ["another NM"])[0]}', [], None, False
    if re.search(r'^(morphs|changes)', plain(rest), re.I) and named: return OTHER, f'{named[0]} turns into it when left alone', [], None, False
    if re.search(r'fished', label): return OTHER, 'fished up', [], None, False
    if label.startswith(('besieged', 'wildskeeper', 'domain', 'zone boss', 'mid-boss', 'disjoined', 'archaic', 'failed lock')): return OTHER, label, [], None, False
    if label == 'special': return OTHER, '', [], None, 'share' in text
    return '', '', [], None, False

def place(text):
    """'E/F-8/9' or 'map 2, H-7'. Only when it names squares of the map."""
    text = plain(re.sub(r'<br\s*/?>', ' ', text))
    squares = list(dict.fromkeys(re.findall(r'\b[A-P](?:/[A-P])*-\d+(?:/\d+)*', text)))
    if not squares: return ''
    maps = set(re.findall(r'[Mm]ap (\d+)', text))
    return (f'map {maps.pop()}, ' if len(maps) == 1 and maps != {'1'} else '') + (', '.join(squares[:4]) if len(maps) < 2 else '')

def drops(names):
    found = list(dict.fromkeys(ITEMS[norm(n)] for n in names if norm(n) in ITEMS))
    return [n for n, gear in sorted(found, key=lambda x: not x[1])]

clean = lambda name: re.sub(r'\s*\((?:Notorious )?(?:Monster|NM)\)$', '', plain(name).split('|')[-1]).strip()

# ---- putting it together

by_page = collections.defaultdict(list)  # [zone's name] = NMs that have a page of their own
for title, text in nm_pages.items():
    if title[0] == '>': continue
    for r in templates(text, r'Adversary Row(?: 2)?'):
        kind = r.get('SpawnType', '')
        said = r.get('SpawnCondition') or r.get('Spawn Condition') or ''
        if kind and not said.startswith("'''"): said = f"'''{plain(kind)}''': {said}"
        by_page[norm(plain(r.get('Zone', '')))].append((clean(title), said, said, r.get('Treasure', '')))

ours = collections.defaultdict(dict)  # the ones the hunt helper already had, with details of their own in lib/hunt.lua: name, number, placeholder and place
for z, line in re.findall(r"^    \{(\d+), '[^']*', (.*(?:\n        .*)*)", (root / 'lib/hunt.lua').read_text('utf8'), re.M):
    ours[int(z)].update((norm(m[0]), m) for m in re.findall(r"\{'([^']+)', (0x\w+), (false|'[^']+'), '([^']+)'", line))
assert sum(map(len, ours.values())) == 24, ours

found, count, left_out = {}, collections.Counter(), collections.defaultdict(list)
server_zone = {z: s for s, z in slugs.items()}
for z, zone in sorted(ZONES.items()):
    here = client(z)
    if not here: continue
    text = zone_pages.get(zone_pages.get('>' + page(zone), page(zone)), '')
    said = [(clean(r.get('NM.Name', '')), r.get('NM.Spawn_Condition', ''), r.get('NM.Position', ''), r.get('NM.Treasure', '')) for r in templates(text, 'Zone NM Row 2')]
    said += by_page.get(norm(page(zone)), [])
    common = {norm(clean(r.get('Adversaries.Name', ''))) for r in templates(text, 'Zone Adversaries Row 2')}
    numbers = collections.defaultdict(list)
    for i, n in sorted(here.items()): numbers[norm(n)].append(i)
    template, spawns, slots = server(server_zone.get(z, ''))
    kinds = {i: template[k] for i, k in spawns.items() if k in template and template[k]['show'] == norm(here.get(i, ''))}  # only where the game agrees
    nms = {}
    for name, cond, at, treasure in said:
        key = norm(name)
        if not key or key not in numbers: count['not in the game files' if key else 'no name'] += 1; continue
        ids = numbers[key]
        kind, detail, holders, back, shared = how(cond)
        if key in nms:  # its own page can fill in what the zone's page leaves out
            nm = nms[key]
            if not nm['kind'] and kind: nm.update(kind=kind, detail=detail, holders=holders, back=back, shared=shared)
            elif nm['kind'] == kind:
                for k, v in (('detail', detail), ('holders', holders), ('back', back)): nm[k] = nm[k] or v
                nm['shared'] = nm['shared'] or shared
            nm['at'] = nm['at'] or place(at)
            nm['drops'] = nm['drops'] or drops(links(treasure) + re.findall(r'ItemIcon\|([^|}]*)', treasure))
            continue
        special = [i for i in ids if 'notorious' in kinds.get(i, {}).get('type', [])]
        if special: ids = [i for i in ids if i in special or i not in kinds]
        elif key in common: ids = []  # ordinary enemies there have the same name, so nothing tells them apart
        nms[key] = {'name': here[numbers[key][0]], 'ids': ids, 'kind': kind, 'detail': detail, 'holders': holders, 'back': back, 'shared': shared, 'at': place(at),
            'drops': drops(links(treasure) + re.findall(r'ItemIcon\|([^|}]*)', treasure))}
    for key, (name, number, holder, at) in ours[z].items():
        full = FIRST + z * 4096 + int(number, 16)
        assert norm(here.get(full, '')) == key, f'{name} has another number now: look at lib/hunt.lua'
        nms.setdefault(key, {'name': here[full], 'back': None, 'drops': []}).update(ids=[full], kind=OWN if holder == 'false' else HOLDER, at=at, detail='', shared=False,
            holders=[] if holder == 'false' else [holder.strip("'")])
        if holder == 'false': nms[key]['back'] = 17, 20
    for key, nm in nms.items():
        nm['holder ids'] = []
        known = [kinds[i] for i in nm['ids'] if i in kinds]
        near = [j for s in slots for i in nm['ids'] if s.get(i) for j, chance in s.items() if not chance and j in kinds and norm(here[j]) != key]
        if not nm['kind']:
            if near: nm['kind'] = HOLDER
            elif known and any('battlefield' in t['type'] for t in known): nm.update(kind=OTHER, detail='battlefield')
            elif known and all('scripted' not in t['how'] and 'lottery' not in t['how'] for t in known): nm['kind'] = OWN
        if nm['kind'] == HOLDER:
            names = {norm(n) for n in nm['holders']}
            if names & {norm(here[j]) for j in near}: near = [j for j in near if norm(here[j]) in names]
            elif names & set(numbers): near = []  # the wiki names another one
            nm['holder ids'] = sorted(set(near))
            nm['holders'] = list(dict.fromkeys(here[j] for j in nm['holder ids'])) or list(dict.fromkeys(here[numbers[norm(n)][0]] for n in nm['holders'] if norm(n) in numbers))
        if nm['kind'] == OWN:
            if not nm['detail']:
                types = {x for t in known for x in t['how']}
                nm['detail'] = 'from 20:00 to 4:00' if 'at_night' in types else 'from 18:00 to 6:00' if 'at_evening' in types else 'in fog' if 'fog' in types else ''
            script = lsb / 'scripts/zones' / re.sub(r'[^\w]', '', zone.replace(' ', '_').replace('-', '')) / 'mobs' / (nm['name'].replace(' ', '_') + '.lua')
            if not nm['back'] and script.exists():
                own = re.findall(r'setRespawnTime\(math\.randomInt\((\d+), (\d+)\)\)', script.read_text('utf8', 'replace').split('onMobDe')[-1])
                if own and int(own[-1][0]) >= 600: nm['back'] = int(own[-1][0]) // 60, int(own[-1][1]) // 60; count['time from the server'] += 1
        if not nm['drops']: nm['drops'] = drops(x for t in known for x in t['loot'])
    # From a page of its own, and nothing says where, how or why: mostly soldiers of Campaign and the like, under the wiki's label for NMs.
    listed = {norm(clean(r.get('NM.Name', ''))) for r in templates(text, 'Zone NM Row 2')}
    for key in [k for k, nm in nms.items() if k not in listed and not nm['kind'] and not nm['at']]: left_out[ZONES[z]].append(nms.pop(key)['name'])
    if nms: found[z] = nms

# One that comes in several zones has one timer for all of them, so a kill here says nothing about when it is back here.
far = collections.Counter(k for nms in found.values() for k, nm in nms.items() if nm['kind'] == OWN and nm['back'] and nm['back'][1] >= 720)
lines, zones = [], 0
for z in sorted(found, key=lambda z: (ORDER.index(expansion(z)), z)):
    name = region_of.get(norm(server_zone.get(z, '')))
    text = zone_pages.get(page(ZONES[z]), '')
    region = REGIONS.get(z) or NAMES.get(name) or NAMES.get(norm(plain((re.search(r'^\|\s*Description\.Region\s*=(.*)', text, re.M) or ['', ''])[1])), '')
    if z >= 294 and z <= 297: region = 'Dynamis'
    lines.append(f'@{z}|{ZONES[z]}|{region}|{expansion(z)}')
    zones += 1
    for key, nm in sorted(found[z].items(), key=lambda x: x[1]['name'].lower()):
        if far[key] > 1: nm['back'] = None
        hexes = lambda ids: ' '.join(f'{i % 4096:03X}' for i in ids)
        back = '-'.join(map(str, nm['back'])) if nm['back'] else ''
        flags = ('s' if nm['shared'] else '') + ('o' if key in ours[z] else '')
        line = [nm['name'], nm['kind'], hexes(nm['ids']), nm['at'], back, ', '.join(nm['holders']), hexes(nm['holder ids']), nm['detail'], flags, ', '.join(nm['drops'])]
        assert not any('|' in x or ']]' in x or '\n' in x for x in line), line
        lines.append('|'.join(line))
        for k in ('kind ' + (nm['kind'] or 'not known'), 'place' if nm['at'] else 'no place', 'time' if back else 'no time', 'drops' if nm['drops'] else 'no drops',
            'number' if nm['ids'] else 'no number'): count[k] += 1
        if nm['kind'] == OWN: count['own with time' if back else 'own without time'] += 1
        if nm['kind'] == OWN and len(nm['ids']) > 1: count['own, several'] += 1
lines, count['waits from tools/nm_waits.py'] = nm_waits.fill(lines)
total = len(lines) - zones
assert total > 1500, total
(root / 'lib' / 'nms.lua').write_text('''-- Made by tools/nms.py, December 2026. Don't change it by hand. The notorious monsters of every zone, for lib/nmlist.lua and the Hunts page.
-- Which NMs there are, how they appear, places, times and drops are facts players gathered on BG Wiki (https://www.bg-wiki.com). None of its text is here.
-- Regions, placeholders and what the wiki leaves out are from LandSandBoat (https://github.com/LandSandBoat/server), copyright the LandSandBoat developers,
-- free software under the GNU General Public License, version 3: see LICENSE. The numbers of the enemies are from the game's own files.
-- How long some with a placeholder stay away is from players on https://wiki.ffo.jp, see tools/nm_waits.py: the list of those is by hikaruoshino, MIT licence.
-- A zone: @number|name|region|expansion. Then its NMs: name|kind|numbers|place|minutes until it is back, first-last|placeholders|their numbers|
-- what it takes to make it appear, or when|s: shares its timer, o: lib/hunt.lua knows more, a: a time some players saw|drops. Empty is not known.
return [[
''' + '\n'.join(lines) + '\n]]\n', encoding='utf8', newline='\n')
print(total, 'NMs in', zones, 'zones')
for k, n in sorted(count.items()): print(f'{n:6} {k}')
print('Left out, as nothing is known about them:', sum(map(len, left_out.values())), dict(left_out))
print('No NMs known for:', ', '.join(n for z, n in sorted(ZONES.items()) if z not in found and z))
