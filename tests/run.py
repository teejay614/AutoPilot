"""Runs AutoPilot in a pretend game and checks what it does. No game needed, and your own settings are never touched.

    pip install lupa==2.8
    python tests/run.py                 all tests
    python tests/run.py heal web        only test_heal.lua and test_web.lua
    python tests/run.py --coverage      also say which functions no test has run

It uses Windower's real libraries and item lists: from this Windower folder, or from WINDOWER_LIBS and WINDOWER_RES.
Each test file gets a fresh copy of the addon, with only the files that are in git, and several files run at the same time.
"""
import collections, concurrent.futures, functools, operator, os, re, shutil, subprocess, sys, tempfile, threading, time

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import dialect
from lupa import lua51

LIBS = os.environ.get('WINDOWER_LIBS') or os.path.join(REPO, '..', 'libs')
RES = os.environ.get('WINDOWER_RES') or os.path.join(REPO, '..', '..', 'res')
TOO_LONG = 300  # seconds for one test file: then something goes round and round for ever
# These start first, the slowest one first, so none is left to run alone at the end
SLOWEST = ('test_web.lua', 'test_fit.lua', 'test_fight.lua', 'test_gearswap.lua', 'test_needs.lua', 'test_area.lua', 'test_watch.lua', 'test_idlegear.lua')
NOT_ADDON = ('tests', 'tools', '.github')  # not used in the game


def read(path):
    with open(path, encoding='latin-1', newline='') as f:
        return f.read().replace('\r\n', '\n')


def addon_files():
    out = subprocess.run(['git', 'ls-files', '--cached', '--others', '--exclude-standard'], cwd=REPO, capture_output=True, text=True, check=True).stdout
    mine = re.compile(r'profiles/[^/]+\.json$')  # the owner's saved profiles: the tests start from the starter ones
    return sorted({f for f in out.splitlines() if f.split('/')[0] not in NOT_ADDON and not mine.match(f) and os.path.isfile(os.path.join(REPO, f))})


def make_windower(root):
    """A Windower folder with AutoPilot in it, and made-up settings of the addons it takes over."""
    def copy(a, *b):
        to = os.path.join(root, *b)
        os.makedirs(os.path.dirname(to), exist_ok=True)
        shutil.copyfile(a, to)
    for f in addon_files():
        copy(os.path.join(REPO, f), 'addons', 'AutoPilot', f)
    os.makedirs(os.path.join(root, 'addons', 'AutoPilot', 'data'), exist_ok=True)
    fixtures = os.path.join(HERE, 'fixtures')
    for folder, _, names in os.walk(fixtures):
        for name in names:
            path = os.path.join(folder, name)
            copy(path, os.path.relpath(path, fixtures))


def signed(x):
    x &= 0xffffffff
    return x - (1 << 32) if x >> 31 else x


def bits(lua):
    def u(x):
        return int(x) & 0xffffffff

    def many(op):
        return lambda *a: signed(functools.reduce(op, map(u, a)))
    return lua.table_from({
        'band': many(operator.and_), 'bor': many(operator.or_), 'bxor': many(operator.xor), 'bnot': lambda a: signed(~u(a)),
        'lshift': lambda a, n: signed(u(a) << int(n)), 'rshift': lambda a, n: signed(u(a) >> int(n)),
        'arshift': lambda a, n: signed(signed(u(a)) >> int(n)), 'tobit': lambda a: signed(u(a)),
        'rol': lambda a, n: signed((u(a) << (int(n) & 31) | u(a) >> (32 - (int(n) & 31))) & 0xffffffff),
        'ror': lambda a, n: signed((u(a) >> (int(n) & 31) | u(a) << (32 - (int(n) & 31))) & 0xffffffff),
        'tohex': lambda a, n=8: '%0*x' % (int(n), u(a) & ((1 << 4 * int(n)) - 1))})  # as LuaJIT's, which the hashing in Whereisdi needs


def start(root, coverage):
    """Lua with tests/game.lua loaded, for the Windower folder in root."""
    lua = lua51.LuaRuntime(encoding='latin-1')
    base = os.path.normpath(root).replace('\\', '/') + '/'

    def real(path):  # the libraries and item lists are read where they are
        path = os.path.normpath(path).replace('\\', '/')
        for prefix, folder in (('addons/libs', LIBS), ('res', RES)):
            if (path + '/').lower().startswith((base + prefix + '/').lower()):
                return os.path.join(folder, path[len(base + prefix) + 1:])
        return path

    def load(path):
        path = real(path)
        if not os.path.isfile(path):
            return None
        text = read(path)
        name = path[len(base):].replace('addons/AutoPilot/', '') if path.startswith(base) else os.path.basename(path)
        return lua.table_from({'text': text, 'plain': lambda: dialect.plain(text), 'name': name})

    def get_dir(path):
        path = real(path)
        return lua.table_from(os.listdir(path)) if os.path.isdir(path) else None

    def make_dir(path):
        os.makedirs(real(path), exist_ok=True)
        return True

    g = lua.globals()
    g.ROOT = base[:-1]
    g.py = lua.table_from({
        'isfile': lambda p: os.path.isfile(real(p)), 'isdir': lambda p: os.path.isdir(real(p)), 'mkdir': make_dir, 'dir': get_dir, 'real': real,
        'load': load, 'bits': bits(lua), 'coverage': coverage, 'files': lua.table_from(addon_files())})
    lua.execute(read(os.path.join(HERE, 'game.lua')))
    return lua


def functions(text):
    """The lines a function starts on, with its name if it has one."""
    text = re.sub(r'--\[\[.*?\]\]', lambda m: '\n' * m.group(0).count('\n'), text, flags=re.S)
    out = {}
    for n, line in enumerate(text.split('\n'), 1):
        if 'function' in dialect.tokens(line):
            m = re.search(r'function ([\w.:]+)|([\w.]+) = function', line)
            out[n] = m and (m.group(1) or m.group(2)) or line.strip()[:60]
    return out


def report(ran):
    total, done = 0, 0
    print('\nFunctions the tests ran:')
    for f in addon_files():
        if not f.endswith('.lua') or f != 'AutoPilot.lua' and f.split('/')[0] not in ('lib', 'displays'):
            continue
        all_of = functions(read(os.path.join(REPO, f)))
        missed = [(n, name) for n, name in all_of.items() if n not in ran[f]]
        n = len(all_of)
        total, done = total + n, done + n - len(missed)
        print('  %3d%%  %3d of %3d  %s' % (100 * (n - len(missed)) // n if n else 100, n - len(missed), n, f))
        if not f.startswith('displays/'):
            for line, name in missed:
                print('              never: line %d, %s' % (line, name))
    print('  %d of %d in all' % (done, total))


def run_file(f, coverage, ran):
    """Returns [(name of the test, problem or None)]."""
    root, results = tempfile.mkdtemp(prefix='autopilot_test_'), []
    root = os.path.realpath(root)
    try:
        make_windower(root)
        lua = start(root, coverage)
        g = lua.globals()
        g.report = lambda name, problem: results.append((name, problem))
        try:
            g.run_tests(read(os.path.join(HERE, f)), f)
        except lua51.LuaError as e:
            results.append(('the file itself', str(e)))
        for name, lines in g.ran.items():
            ran[name].update(int(n) for n in lines.keys())
    finally:
        shutil.rmtree(root, ignore_errors=True)
    return results or [('the file itself', 'there are no tests in it')]


def give_up(f):
    print('%-20s is still busy after %d seconds, so something never ends' % (f, TOO_LONG))
    sys.stdout.flush()
    os._exit(1)


def at_once():
    """How many test files run at the same time: all GitHub's computer can do, but only half of what yours can, as you may be playing."""
    cores = os.cpu_count() or 1
    return cores if os.environ.get('GITHUB_ACTIONS') else max(1, cores // 2)


def one_file(f, coverage):
    """Runs one test file in a process of its own. Returns its name, its results, the seconds it took and the lines that ran."""
    sys.stdout.reconfigure(errors='replace')
    began, ran = time.time(), collections.defaultdict(set)
    watch = threading.Timer(TOO_LONG, give_up, [f])
    watch.daemon = True
    watch.start()
    try:
        results = run_file(f, coverage, ran)
    finally:
        watch.cancel()
    return f, results, time.time() - began, ran


def main():
    sys.stdout.reconfigure(errors='replace')
    words = [a for a in sys.argv[1:] if not a.startswith('-')]
    coverage = '--coverage' in sys.argv
    for path, what in ((LIBS, 'WINDOWER_LIBS'), (RES, 'WINDOWER_RES')):
        if not os.path.isdir(path):
            sys.exit('%s is missing. Set %s to where it is' % (path, what))
    files = sorted(f for f in os.listdir(HERE) if re.match(r'test_\w+\.lua$', f) and (not words or f[5:-4] in words))
    if not files:
        sys.exit('No such test')
    passed, failed, ran = 0, 0, collections.defaultdict(set)
    files.sort(key=lambda f: SLOWEST.index(f) if f in SLOWEST else len(SLOWEST))
    pool = concurrent.futures.ProcessPoolExecutor(min(at_once(), len(files)))
    for job in concurrent.futures.as_completed([pool.submit(one_file, f, coverage) for f in files]):
        try:
            f, results, seconds, lines = job.result()
        except concurrent.futures.process.BrokenProcessPool:
            sys.exit('A test file stopped before its end, so the rest did not run')
        for name, numbers in lines.items():
            ran[name] |= numbers
        bad = [(name, problem) for name, problem in results if problem]
        passed, failed = passed + len(results) - len(bad), failed + len(bad)
        print('%-20s %3d of %3d passed, %.1fs' % (f, len(results) - len(bad), len(results), seconds))
        for name, problem in bad:
            print('  FAILED  %s\n          %s' % (name, problem.replace('\n', '\n          ')))
        sys.stdout.flush()
    if coverage:
        report(ran)
    print('\n%d passed, %d failed' % (passed, failed))
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
