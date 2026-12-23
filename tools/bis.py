"""Finds the best sets there are, from all gear in the game, and writes down which pieces are in them.

    pip install lupa==2.8
    python tools/bis.py OUT.json            every job, some at a time
    python tools/bis.py OUT.json DRK RDM    only these

It gives the scoring of //ap best every piece of level 99 gear in Windower's item list, with its top augments, instead of what somebody owns.
OUT.json then has for each job the pieces in the best set of each kind of action, and the runners-up for each slot, for when a piece is out of reach.
tools/gear_db.py makes gearswap/data/BestInSlot-Gear.lua from it. Run both again after an update of the game or a change of the weights.
"""
import concurrent.futures, json, os, re, shutil, sys, tempfile

import best_sets
from best_sets import JOBS, REPO, run

RUNNERS_UP = 2
RARE = 0x8000
TWICE = 1 << 11 | 1 << 12 | 1 << 13 | 1 << 14  # ears and rings


def all_gear(job):
    """Every piece this job can wear, twice when you can have two. Weapons, shields and instruments are not scored."""
    with open(os.path.join(run.RES, 'items.lua'), encoding='utf-8') as f:
        text = f.read()
    out = []
    for m in re.finditer(r'\[(\d+)\] = \{id=\d+,en="(?:[^"\\]|\\.)*"([^\n]*)', text):
        def field(name):
            found = re.search(r'[,{]%s=(\d+)' % name, m[2])
            return int(found[1]) if found else 0
        if field('slots') & ~7 and field('level') >= 99 and field('jobs') & 1 << JOBS.index(job) + 1:
            out += [{'id': int(m[1]), 'bag': 'wardrobe', 'augments': [], 'rank': 30, 'path': 'top'}] * (2 if field('slots') & TWICE and not field('flags') & RARE else 1)
    return out


def ideal(job):
    root = os.path.realpath(tempfile.mkdtemp(prefix='autopilot_bis_'))
    try:
        run.make_windower(root)
        return best_sets.make(root, {'character': 'Ideal', 'job_levels': {job: 99}, 'gear': all_gear(job)}, job, RUNNERS_UP)['jobs'][0]
    finally:
        shutil.rmtree(root, ignore_errors=True)


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    jobs = [j.upper() for j in sys.argv[2:]] or JOBS
    out = {}
    with concurrent.futures.ProcessPoolExecutor(max(1, min(6, (os.cpu_count() or 2) // 2))) as pool:
        for job, found in zip(jobs, pool.map(ideal, jobs)):
            if found.get('problem'):
                sys.exit(job + ': ' + found['problem'])
            out[job] = found['rows']
            print(job, len(found['rows']), 'sets', flush=True)
    with open(sys.argv[1], 'w', encoding='utf-8') as f:
        json.dump(out, f)


if __name__ == '__main__':
    main()
