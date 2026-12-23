"""Builds gearswap/data/BestInSlot-Hidden.lua: the numbers of gear whose text only says 'Enhances "Fast Cast" effect'.

    python tools/hidden.py            reads LandSandBoat's list from the internet
    python tools/hidden.py FILE       reads item_mods.sql from a file

Only the stats below: for these LandSandBoat has the same number as the game's text on nearly all gear that does show one.
"""
import pathlib, re, sys, urllib.request

SOURCE = 'https://raw.githubusercontent.com/LandSandBoat/server/base/sql/item_mods.sql'
STATS = {'Fast Cast': (170, 'fc'), 'Dual Wield': (259, 'dw'), 'Double Attack': (288, 'da'), 'Triple Attack': (302, 'ta'), 'Snapshot': (365, 'snap'),
         'Martial Arts': (173, 'ma'), 'Counter': (291, 'counter'), 'Zanshin': (306, 'zanshin')}
root = pathlib.Path(__file__).resolve().parent.parent
res = root.parent.parent / 'res'


def names(path):
    return {int(m[1]): m[2] for m in re.finditer(r'\[(\d+)\] = \{id=\d+,en="((?:[^"\\]|\\.)*)"', path.read_text(encoding='utf-8'))}


sql = pathlib.Path(sys.argv[1]).read_text(encoding='utf-8', errors='replace') if len(sys.argv) > 1 else urllib.request.urlopen(SOURCE, timeout=120).read().decode('utf-8', 'replace')
mods = {}
for item, mod, value in re.findall(r'INSERT INTO `item_mods` VALUES \((\d+),\s*(\d+),\s*(-?\d+)\)', sql):
    mods.setdefault(int(item), {})[int(mod)] = int(value)
items, about = names(res / 'items.lua'), names(res / 'item_descriptions.lua')
rows = {}
for item, text in about.items():
    text = text.replace('\\n', ' ').replace('\\"', '"')
    text = re.sub(r'Set:.*$', '', text)  # those are in D.set_bonus
    for stat, (mod, short) in STATS.items():
        value = mods.get(item, {}).get(mod, 0)
        if item in items and value > 0 and re.search(r'[Ee]nhances "%s" effect' % stat, text) and not re.search(r'"%s" ?\+\d' % stat, text):
            rows.setdefault(items[item].lower(), {})[short] = value
lines = ['    ["%s"] = {%s},' % (name, ', '.join('%s = %d' % x for x in sorted(stats.items()))) for name, stats in sorted(rows.items())]
(root / 'gearswap' / 'data' / 'BestInSlot-Hidden.lua').write_text('''-- Made by tools/hidden.py from sql/item_mods.sql of LandSandBoat (https://github.com/LandSandBoat/server), December 2026.
-- Copyright the LandSandBoat developers. Free software under the GNU General Public License, version 3: see LICENSE.
-- What a piece has when its text only says that it enhances something.
return {
''' + '\n'.join(lines) + '\n}\n', encoding='utf-8', newline='\n')
print(len(lines), 'pieces')
