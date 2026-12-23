"""Makes the best set for each kind of action from a gear export, without the game.

    pip install lupa==2.8
    python tools/best_sets.py exports/NAME_gear.json            every job
    python tools/best_sets.py exports/NAME_gear.json DRK RDM    only these

The export is what //ap export gear writes in the game. One from the xigear addon works too.
It does what //ap best does, with the job files in gearswap/data, and writes exports/NAME_JOB_best_sets.lua. Nothing else is changed.
"""
import json, os, re, shutil, sys, tempfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, 'tests'))
import run

RACES = {'Hume': 1, 'Elvaan': 3, 'Tarutaru': 5, 'Mithra': 7, 'Galka': 8}
FIRST = '''
start_addon()
for id = 1, 22 do game.player.jobs[require('resources').jobs[id].ens] = JOB_LEVELS and JOB_LEVELS[require('resources').jobs[id].ens] or 99 end
game.player.name = NAME
local at = {}
for _, x in ipairs(GEAR) do
    at[x.bag] = (at[x.bag] or 0) + 1
    game.items[x.bag] = game.items[x.bag] or {}
    game.items[x.bag][at[x.bag]] = {id = x.id, count = 1, status = 0, slot = at[x.bag], bazaar = 0, known = {augments = x.augments, rank = x.rank, path = x.path, unsure = x.unsure}}
end
local fit, done = require('lib/gearfit'), nil
local problem = fit.start(JOB, function() done = true end, function(why) done = why end, true)
assert(not problem, problem)
while not done do play(1) end
assert(done == true, done)
RESULT = require('lib/json').encode(fit.state().best)
'''


def bag_of(name):
    return name.lower().replace(' ', '')


JOBS = 'WAR MNK WHM BLM RDM THF PLD DRK BST BRD RNG SAM NIN DRG SMN BLU COR PUP DNC SCH GEO RUN'.split()


def read_gear(path):
    with open(path, encoding='utf-8') as f:
        data = json.load(f)
    data['gear'] = data.get('gear') or data.get('items')
    for x in data['gear']:
        x['bag'] = bag_of(x['bag'])
        x['path'] = x.get('path') or next((a[6:7] for a in x.get('augments') or [] if a.startswith('Path: ')), None)
    return data


def item_names():
    """{id: its names in lower case}, from Windower's own list"""
    with open(os.path.join(REPO, '..', '..', 'res', 'items.lua'), encoding='utf-8') as f:
        return {int(a): (b.lower().replace('\\', ''), c.lower().replace('\\', '')) for a, b, c in re.findall(r'\[(\d+)\] = \{id=\d+,en="((?:[^"\\]|\\.)*)"[^\n]*?enl="((?:[^"\\]|\\.)*)"', f.read())}


def make(root, data, job):
    """What //ap best finds for one job, or for all with None. root: made by run.make_windower"""
    lua = run.start(root, False)
    g = lua.globals()
    g.NAME, g.JOB = data['character'], job
    g.JOB_LEVELS = lua.table_from(data.get('job_levels') or {})
    keep = ('id', 'bag', 'augments', 'rank', 'path', 'unsure')
    g.GEAR = lua.table_from([lua.table_from({k: lua.table_from(v) if isinstance(v, list) else v for k, v in x.items() if k in keep and v is not None}) for x in data['gear']])
    g.report = lambda name, problem: problem and sys.exit(problem)
    g.run_tests("test('best sets', function()\n" + FIRST + "\nend)", 'best_sets')
    return json.loads(g.RESULT)


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    sys.stdout.reconfigure(errors='replace')
    data = read_gear(sys.argv[1])
    jobs = [j.upper() for j in sys.argv[2:]] or [None]
    os.makedirs(os.path.join(REPO, 'exports'), exist_ok=True)
    root = os.path.realpath(tempfile.mkdtemp(prefix='autopilot_best_'))
    try:
        run.make_windower(root)
        for job in jobs:
            for j in make(root, data, job)['jobs']:
                print('%s: %d sets%s' % (j['job'], len(j['rows']), '. ' + j['problem'] if j.get('problem') else ''))
                if j.get('written'):
                    shutil.copy(os.path.join(root, 'addons', 'AutoPilot', 'exports', j['written']), os.path.join(REPO, 'exports'))
    finally:
        shutil.rmtree(root, ignore_errors=True)


if __name__ == '__main__':
    main()
