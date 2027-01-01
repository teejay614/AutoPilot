"""Gives every update its version, its What's new and its release. GitHub runs it (.github/workflows/tests.yml).

A pull request doesn't choose a number. It brings a file in changes/ that says how big it is, and what is new in it. After the merge
GitHub counts the version up, moves those lines to What's new on the editor page, adds them to its Release notes (tools/history.py), and makes the release.

    python tools/release.py check [BASE]   fails when this branch has no good file in changes/, or sets the version itself. BASE is what it goes into
    python tools/release.py read           fails only when a file in changes/ can't be read, for a pull request by somebody else
    python tools/release.py show           prints the text of the next release and makes exports/AutoPilot.zip, and sends nothing
    python tools/release.py ship           only for GitHub: counts the version up on main, and makes the tag and the release

It never changes a release or tag that is there already.
"""
import json, os, re, subprocess, sys, tempfile

import history

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INSTALL = """## Install
Unzip `AutoPilot.zip` into `Windower/addons`, then type `//lua load autopilot`. Updating? Unzip over the old folder, \
or run `git pull` in `addons/AutoPilot`, then `//lua reload autopilot`. Your profiles and settings stay."""
NOT_IN_ZIP = ('tests', 'specs', '.github', '.claude', '.gitignore', '.gitattributes', 'CLAUDE.md', 'changes') # what a player has no use for

KEEP = 10 # so many versions stay in NEWS in the page. All of them are in docs/history.js
SIZES = ('fix', 'new', 'big') # the last number goes up, the middle one, or the first one
BOT = ('-c', 'user.name=github-actions[bot]', '-c', 'user.email=41898282+github-actions[bot]@users.noreply.github.com')


def run(*command):
    return subprocess.run(command, cwd=REPO, check=True, stdout=subprocess.PIPE).stdout.decode('utf-8')


def run_git(*command):
    return run('git', *command)


def read(name):
    with open(os.path.join(REPO, name), encoding='utf-8') as f:
        return f.read()


def version_in(lua):
    return re.search(r"_addon\.version = '([\d.]+)'", lua).group(1)


def number(version):
    """0.14.0 as (0, 14, 0), and 0.13 as (0, 13, 0), so 0.10 is higher than 0.9."""
    parts = [int(n) for n in version.split('.')]
    return tuple(parts + [0] * (3 - len(parts)))


def following(version, sizes):
    """The version after this one, for changes of these sizes. The biggest one counts."""
    big, middle, last = number(version)
    if 'big' in sizes:
        return f'{big + 1}.0.0'
    if 'new' in sizes:
        return f'{big}.{middle + 1}.0'
    return f'{big}.{middle}.{last + 1}'


def change(name, written):
    """What a file in changes/ says: how big it is, and the lines for What's new."""
    size, *lines = [line.strip() for line in written.lstrip('\ufeff').splitlines() if line.strip()] or ['']
    if size not in SIZES:
        raise ValueError(f'The first line of {name} has to be fix, new or big, and nothing else. It is "{size}".')
    lines = [re.sub(r'^[-*] +', '', line) for line in lines]
    if not lines:
        raise ValueError(f"{name} has no line for What's new under the word {size}.")
    return size, lines


def waiting():
    """The changes that have no version yet: [(file, size, [line, ...]), ...], the biggest first."""
    folder = os.path.join(REPO, 'changes')
    names = sorted(n for n in os.listdir(folder) if n.endswith('.md')) if os.path.isdir(folder) else []
    found = [('changes/' + n, *change('changes/' + n, read('changes/' + n))) for n in names]
    return sorted(found, key=lambda c: -SIZES.index(c[1]))


def problem(added, before, after):
    """Why this pull request can't merge, or None. added: the files it adds in changes/. before and after: the version there and here."""
    if before != after:
        return (f'This pull request changes the version from {before} to {after}. GitHub does that after the merge. '
                f'Put it back to {before} in AutoPilot.lua, and move your lines from NEWS in docs/index.html to a file in changes/. '
                'See "The version number" in CLAUDE.md.')
    if not any(name.endswith('.md') for name in added):
        return ("This pull request has no file in changes/, so GitHub can't give it a version. Add one, like changes/my-change.md: "
                "the first line is fix or new, and the lines under it are for What's new. See \"The version number\" in CLAUDE.md.")
    return None


def news(page):
    """What's new on the editor page: [(version, [line, ...]), ...], newest first."""
    block = re.search(r'const NEWS = \[\n(.*?)\n\];', page, re.S).group(1)
    found = []
    for part in re.split(r"^  (?=\{version: ')", block, flags=re.M)[1:]:
        version, items = re.match(r"\{version: '([\d.]+)', items: \[(.*)\]\},?\s*$", part, re.S).groups()
        found.append((version, json.loads('[' + items + ']')))
    return found


def numbered(lua, page, changes):
    """AutoPilot.lua and the editor page with the next version in them, and that version."""
    old = version_in(lua)
    version = following(old, [size for _, size, _ in changes])
    lines = ',\n'.join('    ' + json.dumps(line, ensure_ascii=False).replace('<', '\\u003c') for _, _, some in changes for line in some)
    lua = lua.replace(f"_addon.version = '{old}'", f"_addon.version = '{version}'", 1)
    page = page.replace('const NEWS = [\n', f"const NEWS = [\n  {{version: '{version}', items: [\n{lines}]}},\n", 1)
    return lua, page, version


def shorter(page, versions, keep=KEEP):
    """The editor page without the older versions in NEWS, as the page is read each time. Only those that the history has go."""
    there = {v['version'] for v in versions}
    top, block, rest = re.match(r'(.*?const NEWS = \[\n)(.*?)(\n\];.*)', page, re.S).groups()
    parts = re.split(r"^(?=  \{version: ')", block, flags=re.M)[1:]
    stay = [p for i, p in enumerate(parts) if i < keep or re.match(r"  \{version: '([\d.]+)'", p).group(1) not in there]
    return page if len(stay) == len(parts) else top + ''.join(stay).rstrip('\n') + rest


def plain(line):
    """So that GitHub shows a line as it is: no <name> that disappears, and no @name that tells somebody."""
    return re.sub(r'([\\`*_<\[~#])', r'\\\1', line).replace('@', '@\u200b')


def text(page, version, released):
    """The text of a release: all that is new since the last one that was released."""
    last = max((number(v) for v in released if number(v) < number(version)), default=(0,))
    new = [(v, lines) for v, lines in news(page) if last < number(v) <= number(version)]
    if not new or new[0][0] != version:
        sys.exit(f"What's new in docs/index.html has nothing for {version}")
    parts = [f'## New in {v}\n' + '\n'.join('- ' + plain(line) for line in lines) for v, lines in new]
    return '\n\n'.join(parts + [INSTALL]) + '\n'


def tags():
    """The versions that have a tag on GitHub, and the commit of each."""
    rows = [row.split() for row in run('git', 'ls-remote', '--tags', 'origin', 'v*').splitlines()]
    return {ref[len('refs/tags/v'):]: sha for sha, ref in rows if re.fullmatch(r'refs/tags/v\d+(\.\d+)*', ref)}


def pack(path):
    run('git', 'archive', '--format=zip', '--prefix=AutoPilot/', '-o', path, 'HEAD', '--', '.', *(':(exclude)' + name for name in NOT_IN_ZIP))


def write(name, new):
    """Writes a file of ours with the line ends it had."""
    path = os.path.join(REPO, name)
    with open(path, 'rb') as f:
        ends = '\r\n' if b'\r\n' in f.read() else '\n'
    with open(path, 'w', encoding='utf-8', newline=ends) as f:
        f.write(new)


def remember(page):
    """Adds the new version to the Release notes, and returns the page without what it then has twice.
    If that goes wrong, the release goes on without it, and the next one adds what is missing."""
    try:
        if run_git('rev-parse', '--is-shallow-repository').strip() == 'true':
            run_git('fetch', '-q', '--unshallow', 'origin', 'main') # which pull request it was is in the history of git
        versions = history.fill(run_git, history.read(read(history.NAME)), news(page))
        page = shorter(page, versions)
        write(history.NAME, history.written(versions))
    except Exception as e:
        print(f'::warning::The Release notes page misses this version until the next one: {e!r}')
    return page


def count_up():
    """Gives the changes that wait on main their version, in a commit of its own. Somebody may push at the same moment, so it can try again."""
    for left in reversed(range(5)):
        run('git', 'fetch', '-q', 'origin', 'main')
        run('git', 'reset', '-q', '--hard', 'FETCH_HEAD')
        changes = waiting()
        if not changes:
            return
        lua, page, version = numbered(read('AutoPilot.lua'), read('docs/index.html'), changes)
        write('AutoPilot.lua', lua)
        write('docs/index.html', remember(page))
        run('git', 'rm', '-q', '--', *(name for name, _, _ in changes))
        run('git', 'add', '--', 'AutoPilot.lua', 'docs')
        run('git', *BOT, 'commit', '-q', '-m', 'Version ' + version)
        try:
            return run('git', 'push', '-q', 'origin', 'HEAD:refs/heads/main')
        except subprocess.CalledProcessError:
            if not left:
                raise


def release():
    """Makes the release of the version that is checked out, if it has none yet."""
    version, there = version_in(read('AutoPilot.lua')), tags()
    if version in there:
        return print(f'v{version} is there already, and nothing waits for a new version')
    commit = run('git', 'rev-parse', 'HEAD').strip()
    with tempfile.TemporaryDirectory() as folder:
        notes, zipped = os.path.join(folder, 'notes.md'), os.path.join(folder, 'AutoPilot.zip')
        with open(notes, 'w', encoding='utf-8') as f:
            f.write(text(read('docs/index.html'), version, there))
        pack(zipped)
        print(run('gh', 'release', 'create', 'v' + version, zipped, '--target', commit, '--title', 'AutoPilot ' + version, '--notes-file', notes))


def check(base):
    """What this branch adds to the one it goes into. Only what is committed counts."""
    added = run('git', 'diff', '--name-only', '--diff-filter=AR', f'{base}...HEAD', '--', 'changes').split('\n')
    start = run('git', 'merge-base', base, 'HEAD').strip()
    try:
        waiting() # all of them can be read
        wrong = problem(added, version_in(run('git', 'show', start + ':AutoPilot.lua')), version_in(read('AutoPilot.lua')))
    except ValueError as e:
        wrong = str(e)
    if wrong:
        sys.exit('::error::' + wrong)
    print('GitHub can give this one its version')


def main(what, *more):
    if what == 'check' and len(more) <= 1:
        return check(*more or ['origin/main'])
    if what == 'read' and not more:
        try:
            return print(len(waiting()), 'waiting in changes/')
        except ValueError as e:
            sys.exit(f'::error::{e}')
    if what == 'show' and not more:
        os.makedirs(os.path.join(REPO, 'exports'), exist_ok=True)
        pack(os.path.join(REPO, 'exports', 'AutoPilot.zip'))
        lua, page, changes = read('AutoPilot.lua'), read('docs/index.html'), waiting()
        version = version_in(lua)
        if changes:
            lua, page, version = numbered(lua, page, changes)
        sys.stdout.reconfigure(encoding='utf-8')
        return print(f'AutoPilot {version}\n\n' + text(page, version, tags()))
    if what == 'ship' and not more:
        if not os.environ.get('GITHUB_ACTIONS'):
            sys.exit('Only GitHub does this: it throws away what is not committed, and changes main.')
        count_up()
        return release()
    sys.exit(__doc__)


if __name__ == '__main__':
    main(*sys.argv[1:] or [''])
