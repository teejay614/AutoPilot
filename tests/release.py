"""Checks what tools/release.py decides and does, in throwaway repositories, without sending anything."""
import contextlib, io, os, pathlib, re, subprocess, sys, tempfile

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(root, 'tools'))
import history, release

for old, sizes, wanted in (('0.17.0', ['fix'], '0.17.1'), ('0.17.1', ['fix', 'new'], '0.18.0'), ('0.17', ['fix'], '0.17.1'),
                           ('0.9.9', ['fix'], '0.9.10'), ('0.18.2', ['big', 'fix'], '1.0.0')):
    assert release.following(old, sizes) == wanted, (old, sizes, release.following(old, sizes))

assert release.change('a.md', '\ufefffix\r\n\r\n- One.\r\nTwo - three.\r\n') == ('fix', ['One.', 'Two - three.'])
for wrong in ('', 'Fixed it.\nOne.', 'fix', 'new\n\n'):
    try:
        release.change('a.md', wrong)
    except ValueError as e:
        assert 'a.md' in str(e)
    else:
        raise AssertionError(repr(wrong) + ' is taken')

assert release.problem(['changes/a.md'], '0.17.0', '0.17.0') is None
assert 'has no file in changes/' in release.problem([''], '0.17.0', '0.17.0')
assert 'GitHub does that' in release.problem(['changes/a.md'], '0.17.0', '0.18.0')

page = """const NEWS = [
  {version: '0.15.0', items: [
    "Say \\"hi\\" with //ap hi <name> [now].",
    "Two."]},
  {version: '0.14.1', items: [
    "Three."]},
  {version: '0.14.0', items: [
    "Old."]},
];"""
assert release.news(page)[0] == ('0.15.0', ['Say "hi" with //ap hi <name> [now].', 'Two.'])
only = release.text(page, '0.15.0', ['0.14.1', '0.14.0'])
assert 'Two.' in only and 'Three.' not in only and r'\<name>' in only and 'AutoPilot.zip' in only
assert 'Three.' in release.text(page, '0.15.0', ['0.14.0']), 'one that got no release is in the next one'
assert 'Two.' not in release.text(page, '0.14.1', ['0.14.0'])

lines = ['It\'s "quoted", with a \\ and </script> and <!-- <script> in it.', 'Vana\'diel – é.']
lua, new, version = release.numbered("_addon.version = '0.15.0'\r\n", page, [('changes/a.md', 'fix', lines), ('changes/b.md', 'fix', ['Last.'])])
assert version == '0.15.1' and lua == "_addon.version = '0.15.1'\r\n"
assert release.news(new)[0] == ('0.15.1', lines + ['Last.']) and release.news(new)[1:] == release.news(page)
assert '</script' not in new and '<!--' not in new, 'the browser would stop reading the script of the page there'
real_lua, real_page = release.read('AutoPilot.lua'), release.read('docs/index.html')
assert release.text(real_page, release.version_in(real_lua), []), 'the real page can be read'
_, new, version = release.numbered(real_lua, real_page, [('changes/a.md', 'new', ['One.'])])
assert release.news(new)[0] == (version, ['One.']) and release.news(new)[1:] == release.news(real_page), 'the real page can be added to'

# The history that the Release notes page shows.
some = [{'version': '0.14.1', 'date': '2026-12-29T20:15Z', 'items': ['Three – "é" </script>.'], 'prs': [[7, 'Seven']]}, {'version': '0.14.0', 'date': '2026-12-28T20:15Z', 'items': [], 'prs': []}]
assert history.read(history.written(some)) == some
short = release.shorter(page, some, 1)
assert [v for v, _ in release.news(short)] == ['0.15.0'], 'what the history has can leave the page'
assert release.news(short) == release.news(page)[:1] and short.endswith('\n];')
assert [v for v, _ in release.news(release.shorter(page, some[1:], 1))] == ['0.15.0', '0.14.1'], 'what the history misses stays'
assert release.shorter(page, some, 3) == page
real = history.read(release.read('docs/history.js'))
numbers = [release.number(v['version']) for v in real]
assert numbers == sorted(set(numbers), reverse=True), 'the history goes from new to old, each version once'
assert all(v['date'].endswith('Z') and isinstance(v['items'], list) for v in real)
pulls = [n for v in real for n, _ in v['prs']]
assert len(pulls) == len(set(pulls)), 'a pull request is in one version'
missing = [v for v, _ in release.news(real_page) if release.number(v) <= numbers[0] and release.number(v) not in numbers]
assert not missing, missing

with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
    def git(where, *command):
        who = ('-c', 'user.name=Tester', '-c', 'user.email=tester@example.com', '-c', 'core.autocrlf=false')
        return subprocess.run(['git', *who, *command], cwd=where, check=True, stdout=subprocess.PIPE).stdout.decode().strip()
    def commit(where, files):
        for name, what in files.items():
            pathlib.Path(where, name).parent.mkdir(exist_ok=True)
            pathlib.Path(where, name).write_bytes(what.encode())
        git(where, 'add', '-A')
        git(where, 'commit', '-q', '-m', 'Something')
    def stops(*what):
        try:
            release.main(*what)
        except SystemExit as e:
            return str(e.code)
    github, pc, other, runner = (os.path.join(folder, name) for name in ('github', 'pc', 'other', 'runner'))
    git(folder, 'init', '-q', '--bare', '-b', 'main', github)
    git(folder, 'clone', '-q', github, pc)
    git(pc, 'checkout', '-q', '-B', 'main')
    commit(pc, {'AutoPilot.lua': "_addon.version = '0.14.1'\n", 'docs/index.html': page, 'docs/history.js': history.written(some)})
    git(pc, 'checkout', '-q', '-b', 'older')
    commit(pc, {'older.lua': 'x'})
    git(pc, 'checkout', '-q', 'main')
    git(pc, 'merge', '-q', '--no-ff', '-m', 'Merge pull request #8 from me/older', '-m', 'Older: it has no history yet', 'older')
    commit(pc, {'AutoPilot.lua': "_addon.version = '0.15.0'\n"})
    git(pc, 'push', '-q', 'origin', 'main')
    url = pathlib.Path(github).as_uri()

    # On a PC: only what the branch itself adds counts, also when main went on.
    release.REPO = pc
    git(pc, 'checkout', '-q', '-b', 'mine')
    commit(pc, {'lib.lua': 'x'})
    assert 'no file in changes/' in stops('check')
    commit(pc, {'changes/mine.md': 'fixed\nOne.\n'})
    assert 'has to be fix, new or big' in stops('check') and 'has to be fix, new or big' in stops('read')
    commit(pc, {'changes/mine.md': 'new\nOne.\n'})
    git(folder, 'clone', '-q', github, other)
    commit(other, {'changes/theirs.md': 'fix\nTheirs.\n', 'AutoPilot.lua': "_addon.version = '0.15.1'\n"})
    git(other, 'push', '-q', 'origin', 'main')
    git(pc, 'fetch', '-q', 'origin')
    assert stops('check') is None, 'main went on, which is nothing this branch did'
    # As GitHub has it: the merge that it tests, with only the commit before it.
    git(pc, 'checkout', '-q', '--detach', 'origin/main')
    git(pc, 'merge', '-q', '--no-ff', '-m', 'Merge pull request #9 from me/mine', '-m', 'Mine: what "it" does', 'mine')
    git(pc, 'push', '-q', 'origin', 'HEAD:refs/heads/tested')
    git(folder, 'clone', '-q', '--depth=2', '-b', 'tested', url, runner)
    release.REPO = runner
    assert stops('check', 'HEAD^1') is None
    commit(runner, {'lib.lua': 'y'})
    assert 'no file in changes/' in stops('check', 'HEAD^1'), 'the file of another one is not yours'
    assert stops('read') is None, 'somebody else does not need one'

    # Ship: the number, the notes, no files left, and a second time there is nothing to do.
    asked, really = [], release.run
    def run(*command):
        if command[0] != 'gh':
            if command[:2] == ('git', 'push') and len(asked) == 0: # somebody else is just before us, once
                asked.append('push')
                commit(other, {'theirs.lua': 'z'})
                git(other, 'push', '-q', 'origin', 'HEAD:refs/heads/main')
            return really(*command)
        asked.append(command)
        asked.append(pathlib.Path(command[command.index('--notes-file') + 1]).read_text(encoding='utf-8'))
        git(github, 'tag', command[3], command[command.index('--target') + 1])
        return ''
    release.run = run
    git(other, 'fetch', '-q')
    git(pc, 'push', '-q', 'origin', 'HEAD:refs/heads/main')
    git(other, 'reset', '-q', '--hard', 'origin/main')
    git(other, 'pull', '-q', 'origin', 'main')
    on = os.environ.pop('GITHUB_ACTIONS', None)
    assert 'Only GitHub' in stops('ship')
    os.environ['GITHUB_ACTIONS'] = 'true'
    runner2 = os.path.join(folder, 'runner2')
    git(folder, 'clone', '-q', '--depth=1', url, runner2)
    release.REPO = runner2
    assert stops('ship') is None
    assert [a[3] for a in asked if isinstance(a, tuple)] == ['v0.16.0'], asked
    assert 'One.' in asked[-1] and 'Theirs.' in asked[-1] and asked[-1].index('One.') < asked[-1].index('Theirs.')
    files = git(github, 'ls-tree', '-r', '--name-only', 'main').split()
    assert not [f for f in files if f.startswith('changes/')] and 'theirs.lua' in files and 'lib.lua' in files, files
    assert "'0.16.0'" in git(github, 'show', 'main:AutoPilot.lua')
    assert git(github, 'rev-parse', 'v0.16.0') == git(github, 'rev-parse', 'main')
    told = history.read(git(github, 'show', 'main:docs/history.js'))
    assert [v['version'] for v in told] == ['0.16.0', '0.15.0', '0.14.1', '0.14.0'], told
    assert told[0]['prs'] == [[9, 'Mine: what "it" does']] and told[0]['items'] == ['One.', 'Theirs.'], told[0]
    assert told[1]['prs'] == [[8, 'Older: it has no history yet']] and told[1]['items'][1] == 'Two.', 'one it missed is filled in later'
    assert told[2:] == some and re.fullmatch(r'\d{4}-\d\d-\d\dT\d\d:\d\dZ', told[0]['date'])
    count = len(asked)
    assert stops('ship') is None and len(asked) == count, 'it made a second release'
    # The version is on main, but GitHub couldn't make its release: the next time it does.
    git(github, 'tag', '-d', 'v0.16.0')
    assert stops('ship') is None and asked[-2][3] == 'v0.16.0'
    # A history that can't be read must not stop a release.
    git(other, 'pull', '-q', 'origin', 'main')
    commit(other, {'changes/more.md': 'fix\nMore.\n', 'docs/history.js': 'broken'})
    git(other, 'push', '-q', 'origin', 'HEAD:refs/heads/main')
    with contextlib.redirect_stdout(io.StringIO()) as said: # or GitHub shows the warning with each pull request
        assert stops('ship') is None and asked[-2][3] == 'v0.16.1' and 'More.' in asked[-1]
    assert '::warning::' in said.getvalue()
    assert git(github, 'show', 'main:docs/history.js') == 'broken'
    if on is None:
        del os.environ['GITHUB_ACTIONS']
print('Releases are fine')
