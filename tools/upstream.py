"""Looks if the addons built into AutoPilot were changed by their own authors, and keeps one issue about it.

    python tools/upstream.py          shows what is new
    python tools/upstream.py --issue  also makes the branches, and opens, updates or closes the issue (GitHub does this every week)

Most of the addons were changed to fit in, and ours stays as it is: only what the author changed since the version we have
is added, the way git merges. If both changed the same lines it leaves the whole addon alone and says so.
What can be added goes on a branch of its own, never on main. The issue has a link that makes a pull request of it.
Needs git and the gh command of GitHub, signed in.
"""
import base64
import json
import os
import subprocess
import sys
import tempfile
from pathlib import Path
from urllib.parse import quote

ROOT = Path(__file__).resolve().parent.parent
TITLE = 'Updates to the built-in addons'
BOT = 'github-actions[bot]'
MOST = 10  # changes to name for each addon


def gh(where, method='GET', **fields):
    """Asks GitHub. Lists that don't fit on a page are cut off: the newest come first."""
    args = ['gh', 'api', '-X', method, where]
    if method != 'GET':
        args += ['--input', '-']
    else:
        for k, v in fields.items():
            args += ['-f', f'{k}={v}']
    r = subprocess.run(args, input=json.dumps(fields) if method != 'GET' else None, capture_output=True, text=True, encoding='utf-8', timeout=60)
    if r.returncode:
        raise RuntimeError(r.stderr.strip() or 'gh failed')
    return json.loads(r.stdout)


def plain(text):
    """Somebody else's words, so that nothing in them is a link or calls a person."""
    line = (text or '').strip().split('\n')[0].replace('`', "'").strip()[:100]
    return f'`{line or "no title"}`'


def new_commits(ask, a):
    """What was changed since the one we have, newest first, and whether there may be more."""
    got = ask(f"repos/{a['repo']}/commits", sha=a['branch'], path=a['path'], per_page=100)
    if not got:
        raise RuntimeError('it is not there any more')
    for i, c in enumerate(got):
        if c['sha'] == a['seen']:
            return got[:i], False
    return got, True


def new_releases(ask, d):
    got = [r for r in ask(f"repos/{d['repo']}/releases", per_page=30) if not r['draft'] and not r['prerelease']]
    for i, r in enumerate(got):
        if r['tag_name'] == d['seen']:
            return got[:i]
    return got


def files_at(ask, a, ref):
    """The files of an addon in one version: what each is called, and the mark of what is in it."""
    return {f['name']: f['sha'] for f in ask(f"repos/{a['repo']}/contents/{a['path']}".rstrip('/'), ref=ref) if f['type'] == 'file'}


def blob(ask, a, sha):
    return base64.b64decode(ask(f"repos/{a['repo']}/git/blobs/{sha}")['content'])


def merge(ours, base, theirs):
    """Ours with what changed from base to theirs, or None if both changed the same lines."""
    unix = [x.replace(b'\r\n', b'\n') for x in (ours, base, theirs)]
    if unix[0] == unix[1]:
        return theirs
    if any(b'\0' in x for x in unix):
        return None
    with tempfile.TemporaryDirectory() as d:
        names = [Path(d) / n for n in ('ours', 'base', 'theirs')]
        for path, text in zip(names, unix):
            path.write_bytes(text)
        r = subprocess.run(['git', 'merge-file', '-p'] + [str(n) for n in names], capture_output=True, timeout=60)
    if r.returncode:
        return None
    return r.stdout.replace(b'\n', b'\r\n') if b'\r\n' in ours else r.stdout


def bring_in(ask, a, to, root=ROOT):
    """Our files as they would be with the author's changes, and why it has to be done by hand ([] if it doesn't)."""
    base, new, done, by_hand = files_at(ask, a, a['seen']), files_at(ask, a, to), {}, []
    have = {p.name.lower(): p for p in (root / a['ours']).iterdir() if p.is_file()}
    for name in sorted(base.keys() | new.keys()):
        path = have.get(name.lower())
        if base.get(name) == new.get(name):
            continue
        if name not in base:
            if name.endswith('.lua'):
                by_hand.append(f'{name} is new')
        elif not path:
            continue  # one we left out
        elif name not in new:
            by_hand.append(f'{name} is gone')
        else:
            ours = path.read_bytes()
            merged = merge(ours, blob(ask, a, base[name]), blob(ask, a, new[name]))
            if merged is None:
                by_hand.append(f'{name} changed in the same places as ours')
            elif merged != ours:
                done[path] = merged
    return done, by_hand


def git(*args):
    r = subprocess.run(['git', *args], cwd=ROOT, capture_output=True, text=True, encoding='utf-8', timeout=120)
    if r.returncode:
        raise RuntimeError(f'git {args[0]}: {r.stderr.strip()}')
    return r.stdout.strip()


def make_branch(name, a, to, files):
    """Puts the changed files on a branch of their own on GitHub, unless it is there already. Gives its name."""
    branch = f'update/{name.lower()}-{to[:8]}'
    if git('ls-remote', '--heads', 'origin', branch):
        return branch
    start = git('rev-parse', 'HEAD')
    try:
        git('checkout', '-q', '-B', branch, start)
        for path, text in files.items():
            path.write_bytes(text)
        listed = ROOT / 'tools/upstream.json'
        listed.write_bytes(listed.read_bytes().replace(a['seen'].encode(), to.encode()))
        news = ROOT / 'changes' / (branch.replace('/', '-') + '.md') # every pull request has one, see CLAUDE.md
        news.parent.mkdir(exist_ok=True)
        news.write_text(f'fix\n{name} has the latest changes of its author.\n', encoding='utf-8')
        git('add', '--', 'tools/upstream.json', str(news), *[str(p) for p in files])
        git('-c', f'user.name={BOT}', '-c', 'user.email=41898282+github-actions[bot]@users.noreply.github.com', 'commit', '-q', '-m',
            f"{name}: what its author changed\n\nhttps://github.com/{a['repo']}/compare/{a['seen'][:12]}...{to[:12]}")
        git('push', '-q', 'origin', branch)
    finally:
        git('checkout', '-q', '-f', start)
    return branch


def how(ask, name, a, to, repo, publish, root=ROOT):
    """What to do with the new version, in a sentence."""
    files, by_hand = bring_in(ask, a, to, root)
    if by_hand:
        return 'This one has to be done by hand: ' + ', '.join(plain(x) for x in by_hand) + f'. Then put `{to}` in `seen`.'
    what = ', '.join(f'`{p.name}`' for p in files) or 'None of our files'
    if not publish:
        return f'{what} would change, and nothing of ours is in the way.'
    link = f"https://github.com/{repo}/compare/main...{publish(name, a, to, files)}?quick_pull=1&title={quote(name + ': what its author changed')}"
    return (f'{what} would change, and nothing of ours is in the way. **[See it and open the pull request]({link})**. '
            'It merges by itself when the tests pass, so read it first.')


def look(ask, sources, repo='', publish=None, root=ROOT):
    """The text of the issue ('' if there is nothing new), a short line for each new thing, and what it could not look at."""
    parts, short, failed = [], {}, []
    for name, a in sources['addons'].items():
        try:
            new, more = new_commits(ask, a)
            todo = new and how(ask, name, a, new[0]['sha'], repo, publish, root)
        except Exception as e:
            failed.append(f'{name}: {e}')
            continue
        if not new:
            continue
        short[new[0]['sha'][:8]] = name
        where = f"https://github.com/{a['repo']}/commits/{a['branch']}/{a['path']}".rstrip('/')
        count = f"{len(new)}{' or more' if more else ''} change{'' if len(new) == 1 and not more else 's'}"
        lines = [f"### {name}", f"[{count}]({where}). Ours is in `{a['ours']}`.", '']
        lines += [f"- {c['commit']['committer']['date'][:10]} {plain(c['commit']['message'])}" for c in new[:MOST]]
        if len(new) > MOST:
            lines.append(f'- and {len(new) - MOST} older')
        lines += ['', todo]
        parts.append('\n'.join(lines))
    loose = []
    for name, d in sources.get('downloads', {}).items():
        try:
            new = new_releases(ask, d)
        except Exception as e:
            failed.append(f'{name}: {e}')
            continue
        if new:
            short[new[0]['tag_name']] = name
            loose.append(f"- {name} {plain(new[0]['tag_name'])}, {new[0]['published_at'][:10]}. [Get it](https://github.com/{d['repo']}/releases), then put its name in `seen`.")
    if loose:
        parts.append('\n'.join(['### To download yourself', 'Not part of AutoPilot.', ''] + loose))
    if not parts:
        return '', short, failed
    top = 'Their authors changed these since they were built into AutoPilot. None of it is in AutoPilot yet. `tools/upstream.json` says which versions we have.'
    return '\n\n'.join([top] + parts) + '\n', short, failed


def keep_issue(ask, repo, body, short, failed):
    """One issue at most: opened when something is new, updated while it is open, closed when all is in."""
    mine = [i for i in ask(f'repos/{repo}/issues', state='open', creator=BOT, per_page=100) if i['title'] == TITLE and 'pull_request' not in i]
    if not body:
        if mine and not failed:  # something it could not look at may still be new
            ask(f"repos/{repo}/issues/{mine[0]['number']}", 'PATCH', state='closed')
            return 'closed'
        return 'nothing to do'
    if failed:
        body += '\nCould not look at: ' + ', '.join(plain(f) for f in failed) + '\n'
    if not mine:
        ask(f'repos/{repo}/issues', 'POST', title=TITLE, body=body)
        return 'opened'
    old = (mine[0]['body'] or '').replace('\r\n', '\n')
    if old.strip() == body.strip():
        return 'still the same'
    ask(f"repos/{repo}/issues/{mine[0]['number']}", 'PATCH', body=body)
    fresh = sorted({name for mark, name in short.items() if mark not in old})
    if fresh:  # GitHub tells nobody about an edit, but it does about a comment
        ask(f"repos/{repo}/issues/{mine[0]['number']}/comments", 'POST', body='New since last time: ' + ', '.join(fresh) + '.')
    return 'updated'


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    sources = json.loads((Path(__file__).parent / 'upstream.json').read_text(encoding='utf-8'))
    issue = '--issue' in sys.argv
    body, short, failed = look(gh, sources, os.environ.get('GH_REPO', ''), make_branch if issue else None)
    print(body or 'Nothing new.')
    if issue:
        print('Issue:', keep_issue(gh, os.environ['GH_REPO'], body, short, failed))
    if failed:
        sys.exit('Could not look at:\n' + '\n'.join(failed))


if __name__ == '__main__':
    main()
