"""Gives every pull request its own release. GitHub runs it (.github/workflows/tests.yml).

    python tools/release.py check     fails when the version isn't higher than the one on main
    python tools/release.py show      prints the text of the release and makes exports/AutoPilot.zip, and sends nothing
    python tools/release.py make      makes the tag and the release for the commit that is checked out

It never changes a release or tag that is there already.
"""
import json, os, re, subprocess, sys, tempfile

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INSTALL = """## Install
Unzip `AutoPilot.zip` into `Windower/addons`, then type `//lua load autopilot`. Updating? Unzip over the old folder, \
or run `git pull` in `addons/AutoPilot`, then `//lua reload autopilot`. Your profiles and settings stay."""
NOT_IN_ZIP = ('tests', 'specs', '.github', '.claude', '.gitignore', '.gitattributes', 'CLAUDE.md') # what a player has no use for


def run(*command):
    return subprocess.run(command, cwd=REPO, check=True, stdout=subprocess.PIPE).stdout.decode('utf-8')


def read(name):
    with open(os.path.join(REPO, name), encoding='utf-8') as f:
        return f.read()


def version_in(lua):
    return re.search(r"_addon\.version = '([\d.]+)'", lua).group(1)


def number(version):
    """0.14.0 as (0, 14, 0), and 0.13 as (0, 13, 0), so 0.10 is higher than 0.9."""
    parts = [int(n) for n in version.split('.')]
    return tuple(parts + [0] * (3 - len(parts)))


def problem(mine, main):
    """Why this pull request can't merge with this version, or None."""
    if number(mine) > number(main):
        return None
    return (f'This pull request is version {mine}, and main is already {main}. Every pull request gets its own, higher version. '
            f"To fix it: merge origin/main, set a version above {main} in AutoPilot.lua, "
            'and put your line under a new heading with that version at the top of NEWS in docs/index.html. '
            'See "The version number" in CLAUDE.md.')


def news(page):
    """What's new on the editor page: [(version, [line, ...]), ...], newest first."""
    block = re.search(r'const NEWS = \[\n(.*?)\n\];', page, re.S).group(1)
    found = []
    for part in re.split(r"^  (?=\{version: ')", block, flags=re.M)[1:]:
        version, items = re.match(r"\{version: '([\d.]+)', items: \[(.*)\]\},?\s*$", part, re.S).groups()
        found.append((version, json.loads('[' + items + ']')))
    return found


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


def main(what):
    version = version_in(read('AutoPilot.lua'))
    if what == 'check':
        # Only where the history is cut off already, as on GitHub. On a PC, --depth would cut it off for every worktree.
        short = run('git', 'rev-parse', '--is-shallow-repository').strip() == 'true'
        run('git', 'fetch', '-q', *(['--depth=1'] if short else []), 'origin', 'main')
        wrong = problem(version, version_in(run('git', 'show', 'FETCH_HEAD:AutoPilot.lua')))
        if wrong:
            sys.exit('::error::' + wrong)
        return print(f'Version {version} is higher than the one on main')
    there = tags()
    if what == 'show':
        os.makedirs(os.path.join(REPO, 'exports'), exist_ok=True)
        pack(os.path.join(REPO, 'exports', 'AutoPilot.zip'))
        sys.stdout.reconfigure(encoding='utf-8')
        return print(f'AutoPilot {version}\n\n' + text(read('docs/index.html'), version, there))
    if what != 'make':
        sys.exit(__doc__)
    commit = run('git', 'rev-parse', 'HEAD').strip()
    if version in there:
        if there[version] == commit:
            return print(f'v{version} is there already')
        sys.exit(f'::error::There is already a v{version} of another commit, so this has no release. It is left as it is.')
    with tempfile.TemporaryDirectory() as folder:
        notes, zipped = os.path.join(folder, 'notes.md'), os.path.join(folder, 'AutoPilot.zip')
        with open(notes, 'w', encoding='utf-8') as f:
            f.write(text(read('docs/index.html'), version, there))
        pack(zipped)
        print(run('gh', 'release', 'create', 'v' + version, zipped, '--target', commit, '--title', 'AutoPilot ' + version, '--notes-file', notes))


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) == 2 else '')
