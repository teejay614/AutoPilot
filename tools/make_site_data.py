"""Builds docs/data.js (weaponskills and abilities) from Windower's own resource files.
Run again after a game update adds new ones:  python tools/make_site_data.py"""
import json, pathlib, re
from ability_jobs import JOB_OF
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
out = 'const WEAPONSKILLS = ' + json.dumps(ws, ensure_ascii=False) + ';\nconst ABILITIES = ' + json.dumps(ja, ensure_ascii=False) + ';\nconst ABILITY_JOB = ' + json.dumps({n: JOB_OF[n] for n in ja if n in JOB_OF}, ensure_ascii=False) + ';\n'
(root / 'docs' / 'data.js').write_text(out, encoding='utf8')
print({k: len(v) for k, v in ws.items()}, len(ja), 'abilities', len(out), 'bytes')
