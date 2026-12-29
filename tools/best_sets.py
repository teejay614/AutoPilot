"""Makes the best set for each kind of action from a gear export, without the game.

    pip install lupa==2.8
    python tools/best_sets.py exports/NAME_gear.json            every job
    python tools/best_sets.py exports/NAME_gear.json DRK RDM    only these

The export is what //ap export gear writes in the game. One from the xigear addon works too.
It does what //ap best does, with the job files in gearswap/data, and writes exports/NAME_JOB_best_sets.lua, and
exports/NAME_upgrades.txt with the pieces to get next for all jobs together. Nothing else is changed.
"""
import concurrent.futures, json, os, re, shutil, sys, tempfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(REPO, 'tests'))
import run

RACES = {'Hume': 1, 'Elvaan': 3, 'Tarutaru': 5, 'Mithra': 7, 'Galka': 8}
FIRST = '''
start_addon()
for id = 1, 22 do game.player.jobs[require('resources').jobs[id].ens] = JOB_LEVELS and JOB_LEVELS[require('resources').jobs[id].ens] or 99 end
game.player.name = NAME
game.player.nation = NATION
local at = {}
for _, x in ipairs(GEAR) do
    at[x.bag] = (at[x.bag] or 0) + 1
    game.items[x.bag] = game.items[x.bag] or {}
    game.items[x.bag][at[x.bag]] = {id = x.id, count = 1, status = 0, slot = at[x.bag], bazaar = 0, known = {augments = x.augments, rank = x.rank, path = x.path, unsure = x.unsure, where = x.where}}
end
local fit, done = require('lib/gearfit'), nil
fit.next, fit.ideal = NEXT, IDEAL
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
        x['where'] = x['bag']
        x['bag'] = bag_of(x['bag'])
        if x['bag'].startswith('storageslip'):
            x['bag'] = 'storage'  # it counts as put away, and says which slip
        x['path'] = x.get('path') or next((a[6:7] for a in x.get('augments') or [] if a.startswith('Path: ')), None)
    return data


def item_names():
    """{id: its names in lower case}, from Windower's own list"""
    with open(os.path.join(REPO, '..', '..', 'res', 'items.lua'), encoding='utf-8') as f:
        return {int(a): (b.lower().replace('\\', ''), c.lower().replace('\\', '')) for a, b, c in re.findall(r'\[(\d+)\] = \{id=\d+,en="((?:[^"\\]|\\.)*)"[^\n]*?enl="((?:[^"\\]|\\.)*)"', f.read())}


def make(root, data, job, runners_up=None, ideal=None):
    """What //ap best finds for one job, or for all with None. root: made by run.make_windower"""
    lua = run.start(root, False)
    g = lua.globals()
    g.NAME, g.JOB, g.NEXT, g.IDEAL = data['character'], job, runners_up, ideal
    g.NATION = data.get('nation', -1)  # an older export doesn't say: then what only citizens get counts for nobody
    g.JOB_LEVELS = lua.table_from(data.get('job_levels') or {})
    keep = ('id', 'bag', 'augments', 'rank', 'path', 'unsure', 'where')
    g.GEAR = lua.table_from([lua.table_from({k: lua.table_from(v) if isinstance(v, list) else v for k, v in x.items() if k in keep and v is not None}) for x in data['gear']])
    g.report = lambda name, problem: problem and sys.exit(problem)
    g.run_tests("test('best sets', function()\n" + FIRST + "\nend)", 'best_sets')
    return json.loads(g.RESULT)


def one_job(args):
    """The best sets of one job, and the file about them"""
    data, job = args
    root = os.path.realpath(tempfile.mkdtemp(prefix='autopilot_best_'))
    try:
        run.make_windower(root)
        report = make(root, data, job, ideal=True)
        j = report['jobs'][0]
        text = None
        if j.get('written'):
            with open(os.path.join(root, 'addons', 'AutoPilot', 'exports', j['written']), 'rb') as f:
                text = f.read()
        return report, text
    finally:
        shutil.rmtree(root, ignore_errors=True)


def what_to_get(report):
    """The text about the pieces to get next, for all jobs in the report"""
    root = os.path.realpath(tempfile.mkdtemp(prefix='autopilot_best_'))
    try:
        run.make_windower(root)
        g = run.start(root, False).globals()
        g.FOUND = json.dumps(report)
        g.report = lambda name, problem: problem and sys.exit(problem)
        g.run_tests("test('what to get', function() start_addon() TEXT = require('lib/gearfit').what_to_get(require('lib/json').decode(FOUND)) end)", 'best_sets')
        return g.TEXT
    finally:
        shutil.rmtree(root, ignore_errors=True)


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    sys.stdout.reconfigure(errors='replace')
    data = read_gear(sys.argv[1])
    levels = data.get('job_levels')
    jobs = [j.upper() for j in sys.argv[2:]] or [j for j in JOBS if not levels or levels.get(j)]
    folder = os.path.join(REPO, 'exports')
    os.makedirs(folder, exist_ok=True)
    whole = None
    with concurrent.futures.ProcessPoolExecutor(max(1, min(6, (os.cpu_count() or 2) // 2))) as pool:
        for report, text in pool.map(one_job, [(data, job) for job in jobs]):
            j = report['jobs'][0]
            print('%s: %d sets%s' % (j['job'], len(j['rows']), '. ' + j['problem'] if j.get('problem') else ''), flush=True)
            if text:
                with open(os.path.join(folder, j['written']), 'wb') as f:
                    f.write(text)
            if whole:
                whole['jobs'].append(j)
            else:
                whole = report
    name = whole['character'] + ('_' + jobs[0] if len(jobs) == 1 else '') + '_upgrades.txt'
    with open(os.path.join(folder, name), 'w', encoding='utf-8', newline='') as f:
        f.write(what_to_get(whole))
    print('What to get next: exports/' + name)


if __name__ == '__main__':
    main()
