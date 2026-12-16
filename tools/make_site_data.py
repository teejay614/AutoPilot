"""Builds docs/data.js (weaponskills, abilities, trusts, items) and lib/items.lua from Windower's own resource files.
Run again after a game update adds new ones:  python tools/make_site_data.py"""
import json, pathlib, re
from ability_jobs import JOB_OF
from items import MEDICINES, OPTIONS, STATUS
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
    if kind and kind != '(N/A)' and props:
        ws.setdefault(kind, {})[r['en']] = props
ja = {}
for r in rows('job_abilities'):
    if r.get('type') in ('JobAbility', 'PetCommand', 'Samba', 'Step', 'Jig', 'Rune', 'Scholar', 'Ward', 'Effusion') and r['en'] not in ja:
        ja[r['en']] = {k: v for k, v in (('buff', r.get('status')), ('enemy', r.get('targets') == 32)) if v}

# These only open a menu in game, so they can't be used by name.
MENUS = {'Phantom Roll', 'Quick Draw', 'Blood Pact: Rage', 'Blood Pact: Ward', 'Ready'}
job_of = {n: JOB_OF[n] for n in ja if n in JOB_OF and n not in MENUS}
merits = [r['en'] for r in rows('merit_points') if r['en'] in job_of]

trusts = {r['en']: r['party_name'] for r in rows('spells') if r.get('type') == 'Trust'}
print('Trusts without a job:', [n for n in trusts if n not in TRUST_JOBS] or 'none', ' Unknown names:', [n for n in TRUST_JOBS if n not in trusts] or 'none')
spells = {r['en'] for r in rows('spells')}
about = {r['id']: r['en'] for r in rows('item_descriptions')}
usable = {r['en']: r for r in rows('items') if r.get('category') == 'Usable' and r['targets'] & 1}
missing = [n for n in MEDICINES if n not in usable]
assert not missing, missing
# Food isn't marked as such: it stacks or is a dish (flag 8), and its text lists stats. Drinks say how long they last instead.
STAT = re.compile(r'[Pp]izza|\b(HP|MP|STR|DEX|VIT|AGI|INT|MND|CHR|Attack|Accuracy|Atk\.|Acc\.|Defense|DEF)\s?[+-]\d')
foods = {n for n, r in usable.items() if r['flags'] & 8 and n not in spells and STAT.search(about.get(r['id'], '')) and not re.search(r'\[\d+s', about[r['id']])}
foods = sorted(foods | {n for n in usable if n.removesuffix(' +1') in foods or n + ' +1' in foods}) # the +1 of a food sometimes has no stats in its text

def js(name, value):
    return f'const {name} = ' + json.dumps(value, ensure_ascii=False) + ';\n'
out = js('WEAPONSKILLS', ws) + js('ABILITIES', ja) + js('ABILITY_JOB', job_of) + js('MERITS', merits) \
    + js('TRUSTS', trusts) + js('TRUST_JOBS', TRUST_JOBS) + js('MEDICINES', MEDICINES) + js('OPTIONS', OPTIONS) + js('STATUSES', list(STATUS)) + js('FOODS', foods)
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
    + '    },\n    foods = ' + lua(foods) + ',\n}\n', encoding='utf8', newline='\n')
print({k: len(v) for k, v in ws.items()}, len(ja), 'abilities', len(trusts), 'trusts', len(foods), 'foods', len(out), 'bytes')
