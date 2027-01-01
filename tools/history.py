"""Keeps docs/history.js, what the Release notes page of the editor shows: each version with its date, its notes and its pull requests.

GitHub runs it with each release (tools/release.py), so nobody has to. It only adds the versions that are missing, and never changes one
that is there. The notes come from NEWS in docs/index.html, and the pull requests from the merges in git.

    python tools/history.py     adds what is missing here, to look at it. Needs the whole history of git, so no shallow clone

The versions before 0.12 were added once, in December 2026, with the text of their releases on GitHub. 0.2, 0.3, 0.8 and 0.10 had no release,
so they have no notes. Before 0.14.0 the number didn't go up with each pull request: one counts for the first version that had it in its release,
and all that came after 0.13 and before 0.14.0 count for 0.13, as its notes grew along. #232 has no merge of its own: it came in with #233.
"""
import datetime, json, re

NAME = 'docs/history.js'
TOP = '// Made by tools/history.py, which GitHub runs with each release. Newest first. prs: the number and title of each pull request.\nconst HISTORY = [\n'


def read(script):
    """The versions in docs/history.js, newest first."""
    return json.loads(re.search(r'^const HISTORY = (\[.*\]);\s*$', script.replace('\r\n', '\n'), re.S | re.M).group(1))


def written(versions):
    """docs/history.js with these versions, one on each line."""
    return TOP + ',\n'.join(json.dumps(v, ensure_ascii=False) for v in versions) + '\n];\n'


def utc(time):
    return time.astimezone(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%MZ')


def began(git, version):
    """The commit on main that set this version, and when. None if there is none yet."""
    rows = git('log', '--first-parent', '-m', '--reverse', '--format=%H %cI', f"-S_addon.version = '{version}'", '--', 'AutoPilot.lua').split('\n')
    if rows[0]:
        commit, time = rows[0].split()
        return commit, utc(datetime.datetime.fromisoformat(time))


def pulls(git, start, end):
    """The pull requests merged after one commit, up to another: [[number, title], ...], newest first."""
    found = {}
    def look(pattern, *more):
        for entry in git('log', '--format=%s%x1f%b%x1e', *more, f'{start}..{end}').split('\x1e'):
            subject, _, body = entry.strip().partition('\x1f')
            m = re.match(pattern, subject)
            if m:
                found.setdefault(int(m['number']), m.groupdict().get('title') or body.strip().split('\n')[0].strip())
    look(r'Merge pull request #(?P<number>\d+) from ', '--merges')
    look(r'(?P<title>.+) \(#(?P<number>\d+)\)$', '--first-parent', '--no-merges') # merged as one commit
    return [[n, found[n]] for n in sorted(found, reverse=True)]


def fill(git, versions, news):
    """The history with the versions of news that are newer than it. One that no commit has yet is being made right now.
    git: runs git and returns what it says. news: [(version, [line, ...]), ...], newest first."""
    had = {n for v in versions for n, _ in v['prs']}
    order = lambda version: [int(n) for n in (version + '.0').split('.')[:3]]
    last = versions[0]['version']
    for version, items in sorted((n for n in news if order(n[0]) > order(last)), key=lambda n: order(n[0])):
        start, _ = began(git, last)
        commit, time = began(git, version) or ('HEAD', utc(datetime.datetime.now(datetime.timezone.utc)))
        prs = [p for p in pulls(git, start, commit) if p[0] not in had]
        had.update(n for n, _ in prs)
        versions = [{'version': version, 'date': time, 'items': items, 'prs': prs}] + versions
        last = version
    return versions


if __name__ == '__main__':
    import release
    before = read(release.read(NAME))
    after = fill(release.run_git, before, release.news(release.read('docs/index.html')))
    release.write(NAME, written(after))
    print(len(after) - len(before), 'versions added to', NAME)
