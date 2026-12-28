"""Builds docs/data.js (weaponskills, abilities, trusts, items, spells), lib/items.lua and lib/spells.lua from Windower's own resource files.
Run again after a game update adds new ones:  python tools/make_site_data.py"""
import json, pathlib, re
from ability_jobs import JOB_OF
import descriptions
from items import GIVES, MEDICINES, OPTIONS, STATUS
from spells import ACCESSION, BETTER, BUFFS, CURAGAS, CURES, DEBUFFS, DISPELS, GEO, HELPERS, NUKES, RAISES, REMOVALS, ROLLS, RUNES, SONG_KINDS
from trust_jobs import TRUST_JOBS
root = pathlib.Path(__file__).resolve().parent.parent
res = root.parent.parent / 'res'

def rows(name):
    for line in (res / f'{name}.lua').read_text(encoding='utf8').splitlines():
        if re.match(r'\s+\[\d+\]', line):
            row = {k: v for k, v in re.findall(r'(\w+)="((?:[^"\\]|\\.)*)"', line)}
            row.update({k: int(v) for k, v in re.findall(r'[,{](\w+)=(-?\d+)', line)})
            yield row

skills = {r['id']: r['en'] for r in rows('skills')}
ws = {}
for r in rows('weapon_skills'):
    props = [r[k] for k in ('skillchain_a', 'skillchain_b', 'skillchain_c') if r.get(k)]
    kind = skills.get(r.get('skill'))
    if kind and kind != '(N/A)': # Sanguine Blade and others make no skillchain, but you can still pick them
        ws.setdefault(kind, {})[r['en']] = props
ja = {}
for r in rows('job_abilities'):
    if r.get('type') in ('JobAbility', 'PetCommand', 'Samba', 'Step', 'Jig', 'Rune', 'Scholar', 'Ward', 'Effusion', 'Flourish2') and r['en'] not in ja:
        ja[r['en']] = {k: v for k, v in (('buff', r.get('status')), ('enemy', r.get('targets') == 32)) if v}

# These only open a menu in game, so they can't be used by name.
MENUS = {'Phantom Roll', 'Quick Draw', 'Blood Pact: Rage', 'Blood Pact: Ward', 'Ready'}
job_of = {n: JOB_OF[n] for n in ja if n in JOB_OF and n not in MENUS}
merits = [r['en'] for r in rows('merit_points') if r['en'] in job_of]

trusts = {r['en']: r['party_name'] for r in rows('spells') if r.get('type') == 'Trust'}
print('Trusts without a job:', [n for n in trusts if n not in TRUST_JOBS] or 'none', ' Unknown names:', [n for n in TRUST_JOBS if n not in trusts] or 'none')
spells = {r['en'] for r in rows('spells')}
jobs = {r['id']: r['ens'] for r in rows('jobs')}
raises = {n: {} for n in [*RAISES, *(n for d in DEBUFFS.values() for n in d['spells']), *(n for group in NUKES.values() for n in group)]}
levels = {} # which jobs learn each spell
for line in (res / 'spells.lua').read_text(encoding='utf8').splitlines():
    m = re.search(r'en="([^"]+)".*?levels=\{([^}]*)\}', line)
    if m and m[1] in raises: raises[m[1]] = {jobs[int(i)]: int(v) for i, v in re.findall(r'\[(\d+)\]=(\d+)', m[2])}
    if m: levels[m[1]] = [jobs[int(i)] for i in re.findall(r'\[(\d+)\]', m[2])]
status = {}
for r in rows('spells'): status.setdefault(r['en'], r.get('status'))
ELEMENT = ['Fire', 'Ice', 'Wind', 'Earth', 'Thunder', 'Water', 'Light', 'Dark']
elements = {r['en']: ELEMENT[r['element']] for r in rows('spells') if r['en'] in raises and r['en'] not in RAISES}
assert not [n for n, v in raises.items() if not v], 'nobody learns these'
def jobs_for(names): return [j for j in jobs.values() if any(j in levels[n] for n in names)]
for name, b in BUFFS.items():
    b['status'] = b.get('status') or sorted({status[n] for n in b['spells'] if status[n]})
    b['jobs'] = jobs_for(b['spells'])
    # Jobs that only learn a weaker spell than the one the buff is named after, like Barwater on RDM: the page names that one for them.
    if name in levels and set(b['jobs']) - set(levels[name]):
        b['names'] = {n: own for n in b['spells'] if (own := [j for j in jobs_for([n]) if j not in levels[name]])}
BUFFS['Boost-CHR']['status'] = [86, 125] # the game's spell list and buff list disagree
BUFFS['Flurry']['status'] = [265, 581]
BUFFS['Utsusemi']['status'] = [66, 444, 445, 446] # one for each number of shadows
for name, b in BUFFS.items(): assert b['status'] and b['jobs'], name
for r in REMOVALS: r['jobs'] = jobs_for(r.get('spells') or [r['spell']])
cure_jobs = jobs_for(CURES)
assert not [n for n in ACCESSION if n not in levels]
for b in BUFFS.values():
    if any(n in ACCESSION for n in b['spells']): b['accession'] = True
# Songs, rolls, geomancy and runes: see lib/roles.lua.
everyone = {r['en']: r for r in rows('spells')}
songs = {n: r['status'] for n, r in everyone.items() if r.get('type') == 'BardSong' and r['targets'] == 1 and r['status'] in SONG_KINDS and levels[n] and 'unlearnable' not in n}
rolls = {}
for r in rows('job_abilities'):
    if r.get('type') == 'CorsairRoll':
        lucky, unlucky, what = ROLLS[r['en'].removesuffix(' Roll')]
        rolls[r['en']] = {'id': r['id'], 'status': r['status'], 'lucky': lucky, 'unlucky': unlucky, 'about': what}
assert len(rolls) == len(ROLLS)
geo = {n: {'about': what, 'enemy': everyone['Geo-' + n]['targets'] == 32} for n, what in GEO.items()}
runes = {r['en']: r['status'] for r in rows('job_abilities') if r.get('type') == 'Rune'}
assert set(runes) == set(RUNES)
about = {r['id']: r['en'] for r in rows('item_descriptions')}
usable = {r['en']: r for r in rows('items') if r.get('category') == 'Usable' and r['targets'] & 1}
missing = [n for n in MEDICINES if n not in usable]
assert not missing, missing
# Food isn't marked as such: it stacks or is a dish (flag 8), and its text lists stats. Drinks say how long they last instead.
STAT = re.compile(r'[Pp]izza|\b(HP|MP|STR|DEX|VIT|AGI|INT|MND|CHR|Attack|Accuracy|Atk\.|Acc\.|Defense|DEF)\s?[+-]\d')
foods = {n for n, r in usable.items() if r['flags'] & 8 and n not in spells and STAT.search(about.get(r['id'], '')) and not re.search(r'\[\d+s', about[r['id']])}
foods = sorted(foods | {n for n in usable if n.removesuffix(' +1') in foods or n + ' +1' in foods}) # the +1 of a food sometimes has no stats in its text

# What the game says about everything on the page.
said = descriptions.read()
info = {n: said['abilities'].get(n) for n in [*job_of, *(n for group in ws.values() for n in group)]}
info |= {n: said['spells'].get(n) or said['spells'].get(b['spells'][-1]) for n, b in BUFFS.items()}
info |= {n: said['spells'].get(n) for b in BUFFS.values() for n in b.get('names', {})}
info |= {r['spell']: said['spells'].get(r['spell']) for r in REMOVALS} | {n: said['spells'].get(n) for n in raises} | {n: said['abilities'].get(n) for n in HELPERS}
info |= {n: said['spells'].get(n) for n in songs} | {n: said['abilities'].get(n) for n in [*rolls, *runes]} | {x + n: said['spells'].get(x + n) for n in geo for x in ('Indi-', 'Geo-')}
def item_text(r):
    lines = about.get(r['id'], '').replace('\\"', '"').split('\\n')
    if r['en'] in MEDICINES: return ' '.join(lines)
    while not STAT.search(lines[0]) and len(lines) > 1: lines.pop(0) # foods: only what they do for you
    return '\n'.join(lines)
info |= {n: item_text(r) for n, r in usable.items() if n in MEDICINES or n in foods}
print('Without help text:', [n for n, text in info.items() if not text] or 'none')
info = {n: text for n, text in info.items() if text}

def js(name, value):
    return f'const {name} = ' + json.dumps(value, ensure_ascii=False) + ';\n'
out = js('WEAPONSKILLS', ws) + js('ABILITIES', ja) + js('ABILITY_JOB', job_of) + js('MERITS', merits) \
    + js('TRUSTS', trusts) + js('TRUST_JOBS', TRUST_JOBS) + js('MEDICINES', MEDICINES) + js('OPTIONS', OPTIONS) + js('STATUSES', list(STATUS)) + js('FOODS', foods) \
    + js('BUFFS', {n: {k: b[k] for k in ('to', 'enemy', 'group', 'jobs', 'names', 'about', 'accession') if k in b} for n, b in sorted(BUFFS.items())}) \
    + js('REMOVALS', [{k: r[k] for k in ('name', 'spell', 'jobs', 'about') if k in r} | ({'waltz': True} if 'waltz' in r else {}) for r in REMOVALS]) \
    + js('HELPERS', {n: {k: h[k] for k in ('jobs', 'main', 'about') if k in h} for n, h in sorted(HELPERS.items())}) + js('CURE_JOBS', cure_jobs) + js('CURAGA_JOBS', jobs_for(CURAGAS)) + js('RAISES', RAISES) + js('LEARN', raises) + js('ELEMENTS', elements) \
    + js('DEBUFFS', {n: {k: d[k] for k in ('spells', 'about')} for n, d in DEBUFFS.items()}) + js('NUKES', NUKES) \
    + js('SONGS', {n: SONG_KINDS[b] for n, b in songs.items()}) + js('ROLLS', {n: {k: x[k] for k in ('lucky', 'unlucky', 'about')} for n, x in rolls.items()}) + js('GEO', geo) + js('RUNES', RUNES) + js('INFO', info)
(root / 'docs' / 'data.js').write_text(out, encoding='utf8', newline='\n')

def lua(v):
    if isinstance(v, bool): return str(v).lower()
    if isinstance(v, str): return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list): return '{' + ', '.join(map(lua, v)) + '}'
    if isinstance(v, dict): return '{' + ', '.join(f'[{lua(k)}] = {lua(x)}' for k, x in v.items()) + '}'
    return str(v)
(root / 'lib' / 'items.lua').write_text('-- Made by tools/make_site_data.py from tools/items.py and the game\'s item list.\nreturn {\n    status = '
    + lua(STATUS) + ',\n    medicines = {\n' + ''.join(f'        [{lua(k)}] = {lua(v)},\n' for k, v in MEDICINES.items())
    + '    },\n    options = {\n' + ''.join(f'        [{lua(k)}] = {lua(v)},\n' for k, v in OPTIONS.items())
    + '    },\n    gives = ' + lua({buff: ids for buff, ids in GIVES.values()}) + ',\n    foods = ' + lua(foods) + ',\n}\n', encoding='utf8', newline='\n')
def table(d): return '{\n' + ''.join(f'        [{lua(k)}] = {lua(v)},\n' for k, v in d.items()) + '    }'
(root / 'lib' / 'spells.lua').write_text('-- Made by tools/make_site_data.py from tools/spells.py and the game\'s spell list.\nreturn {\n    buffs = '
    + table({n: {k: b[k] for k in ('spells', 'area', 'to', 'enemy', 'group', 'status', 'accession', 'any') if k in b} for n, b in sorted(BUFFS.items())})
    + ',\n    removals = {\n' + ''.join(f"        {lua({k: r[k] for k in ('name', 'spell', 'spells', 'status', 'waltz') if k in r})},\n" for r in REMOVALS)
    + '    },\n    cures = ' + lua(CURES) + ',\n    curagas = ' + lua(CURAGAS)
    + ',\n    raises = ' + lua(RAISES) + ',\n    accession = ' + lua({n: True for n in sorted(ACCESSION)})
    + ',\n    debuffs = {\n' + ''.join(f"        {lua({'name': n, 'spells': d['spells'], 'status': d['status']})},\n" for n, d in DEBUFFS.items())
    + '    },\n    nukes = {\n' + ''.join(f"        {lua({'name': n, 'spells': v})},\n" for n, v in NUKES.items())
    + '    },\n    elements = ' + lua(elements)
    + ',\n    songs = ' + lua(songs) + ',\n    rolls = ' + lua({n: {k: x[k] for k in ('id', 'status', 'lucky', 'unlucky')} for n, x in rolls.items()})
    + ',\n    geo = ' + lua({n: x['enemy'] for n, x in geo.items()}) + ',\n    runes = ' + lua(runes)
    + ',\n    -- Buffs a job in your party does better, so you leave them to it.\n    better = ' + lua(BETTER) + ',\n    dispels = ' + lua(DISPELS)
    + ',\n    helpers = ' + lua({n: h['buff'] for n, h in HELPERS.items()}) + ',\n}\n', encoding='utf8', newline='\n')
print({k: len(v) for k, v in ws.items()}, len(ja), 'abilities', len(trusts), 'trusts', len(foods), 'foods', len(out), 'bytes')
