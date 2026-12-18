"""Looks if the addons built into AutoPilot were changed by their own authors, and keeps one issue about it.

    python tools/upstream.py          shows what is new
    python tools/upstream.py --issue  also opens, updates or closes the issue (GitHub does this every week)

It never changes a file: most of the addons were changed to fit in, so a new version can't just be copied over them.
After you bring a change in, put the newest commit in "seen" in tools/upstream.json and the issue closes by itself.
Needs the gh command of GitHub, signed in.
"""
import json
import os
import subprocess
import sys
from pathlib import Path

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


def look(ask, sources):
    """The text of the issue ('' if there is nothing new), a short line for each new thing, and what it could not look at."""
    parts, short, failed = [], {}, []
    for name, a in sources['addons'].items():
        try:
            new, more = new_commits(ask, a)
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
        lines += ['', f"Once it is in, `seen` is `{new[0]['sha']}`."]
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
    top = 'Their authors changed these since they were built into AutoPilot. Nothing was changed here. `tools/upstream.json` says what we have.'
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
    body, short, failed = look(gh, sources)
    print(body or 'Nothing new.')
    if '--issue' in sys.argv:
        print('Issue:', keep_issue(gh, os.environ['GH_REPO'], body, short, failed))
    if failed:
        sys.exit('Could not look at:\n' + '\n'.join(failed))


if __name__ == '__main__':
    main()
