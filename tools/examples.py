"""Copies your own saved profiles (profiles/JOB_SUB.json) into examples/, so other people can use them, then rebuilds docs/examples.js.
Run it after changing a profile you want to share:  python tools/examples.py   or only some:  python tools/examples.py WAR_SAM MNK_WAR
To read them from another copy of the addon, add its profiles folder:  python tools/examples.py C:/Games/Windower/addons/AutoPilot/profiles

Other players' names are taken out: who gets your buffs, and who you assist. Your own files are only read."""
import json, pathlib, re, runpy, sys

root = pathlib.Path(__file__).resolve().parent.parent
wanted = [a for a in sys.argv[1:] if re.fullmatch(r'[A-Z]{3}_[A-Z]{3,4}', a)]
folders = [a for a in sys.argv[1:] if a not in wanted]
source = pathlib.Path(folders[0]) if folders else root / 'profiles'


def without_players(v):
    if isinstance(v, list): return [without_players(x) for x in v]
    if not isinstance(v, dict): return v
    return {k: [] if k == 'names' else '' if k == 'assist' else without_players(x) for k, x in v.items()}


found = {f.stem: f for f in sorted(source.glob('*.json'))}
for name in wanted:
    if name not in found: sys.exit(f'No {name}.json in {source}')
if not found: sys.exit(f'No saved profiles in {source}')
(root / 'examples').mkdir(exist_ok=True)
for name in wanted or found:
    p = without_players(json.loads(found[name].read_text(encoding='utf8')))
    (root / f'examples/{name}.json').write_text(json.dumps(p, indent=2, ensure_ascii=False) + '\n', encoding='utf8', newline='\n')
    print('Copied', name)
runpy.run_path(str(root / 'tools/starters.py'))
