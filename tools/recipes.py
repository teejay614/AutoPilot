"""Builds lib/recipes.lua, every synthesis, from LandSandBoat's list. Run again when the game gets new recipes:  python tools/recipes.py"""
import pathlib, re, urllib.request
SOURCE = 'https://raw.githubusercontent.com/LandSandBoat/server/base/sql/synth_recipes.sql'
CRAFTS = 'wsgclbak'  # woodworking, smithing, goldsmithing, clothcraft, leathercraft, bonecraft, alchemy, cooking: the order of its columns
root = pathlib.Path(__file__).resolve().parent.parent

lines = []
with urllib.request.urlopen(SOURCE, timeout=60) as f:
    source = f.read().decode('utf8')
for row in re.findall(r'^INSERT INTO `synth_recipes` VALUES \((.*)\);', source, re.M):  # a -- in front is one they know is wrong
    v = [int(x) for x in row.split(',')[:29]]
    desynth, key_item, levels, crystal, parts, made, many = v[1], v[2], v[3:11], v[11], v[13:21], v[21:25], v[25:29]
    if desynth or not any(levels) or max(levels) > 150: continue  # 255 is one that nobody can make
    count = {}
    for i in parts:
        if i: count[i] = count.get(i, 0) + 1
    skill = ' '.join(f'{c}{n}' for c, n in zip(CRAFTS, levels) if n)
    lines.append(f"{skill};{key_item};{crystal};{' '.join(f'{i}x{n}' for i, n in count.items())};{made[0]}x{many[0]};{made[1]}x{many[1]}")
assert len(lines) > 3000, len(lines)
lines = list(dict.fromkeys(lines))
(root / 'lib' / 'recipes.lua').write_text('''-- Made by tools/recipes.py from sql/synth_recipes.sql of LandSandBoat (https://github.com/LandSandBoat/server), December 2026.
-- Copyright the LandSandBoat developers. Free software under the GNU General Public License, version 3: see LICENSE.
-- Each line: the levels needed; the key item needed, or 0; the crystal; what goes in; what comes out; the first high quality result.
return [[
''' + '\n'.join(lines) + '\n]]\n', encoding='utf8', newline='\n')
print(len(lines), 'recipes')
