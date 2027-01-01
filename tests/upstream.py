"""Checks tools/upstream.py without asking GitHub: python tests/upstream.py"""
import base64
import json
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools'))
import upstream  # noqa: E402

A = {'ours': 'displays/a', 'repo': 'x/y', 'branch': 'dev', 'path': 'addons/a', 'seen': 'a' * 40}
SRC = {'addons': {'Alpha': A}, 'downloads': {'Big': {'repo': 'x/big', 'seen': 'v1'}}}


def commit(sha, message='Fix'):
    return {'sha': sha * 40, 'commit': {'message': message, 'committer': {'date': '2026-12-18T00:00:00Z'}}}


BASE = b'one\ntwo\nthree\nfour\nfive\nsix\nseven\n'
OURS = BASE.replace(b'two', b'ours')
WHERE = Path(tempfile.mkdtemp())
(WHERE / 'displays/a').mkdir(parents=True)
(WHERE / 'displays/a/alpha.lua').write_bytes(OURS.replace(b'\n', b'\r\n'))


class GitHub:
    """A pretend GitHub that remembers the issues."""
    def __init__(self, commits, tags=('v1',)):
        self.commits, self.tags, self.issues, self.comments = commits, tags, [], []
        self.theirs, self.branches = BASE.replace(b'six', b'theirs'), {}

    def __call__(self, where, method='GET', **f):
        if where.endswith('/commits'):
            if self.commits is None:
                raise RuntimeError('down')
            return self.commits
        if '/contents/' in where:
            return [{'name': 'Alpha.lua', 'type': 'file', 'sha': 'old' if f['ref'] == A['seen'] else 'new'}]
        if '/git/blobs/' in where:
            return {'content': base64.b64encode(BASE if where.endswith('old') else self.theirs).decode()}
        if where.endswith('/releases'):
            return [{'tag_name': t, 'draft': False, 'prerelease': False, 'published_at': '2026-12-18T00:00:00Z'} for t in self.tags]
        if where.endswith('/comments'):
            return self.comments.append(f['body'])
        if method == 'POST':
            return self.issues.append({'number': len(self.issues) + 1, 'state': 'open', **f})
        if method == 'PATCH':
            return self.issues[int(where.split('/')[-1]) - 1].update(f)
        return [i for i in self.issues if i['state'] == 'open']

    def publish(self, name, a, to, files):
        self.branches[f'update/{name.lower()}-{to[:8]}'] = {p.name: text for p, text in files.items()}
        return f'update/{name.lower()}-{to[:8]}'

    def week(self):
        return upstream.keep_issue(self, 'me/mine', *upstream.look(self, SRC, 'me/mine', self.publish, WHERE))


def same(got, wanted, what):
    assert got == wanted, f'{what}: got {got!r}, wanted {wanted!r}'


g = GitHub([commit('a')])
same(g.week(), 'nothing to do', 'nothing new')
g.commits = [commit('b', 'Fix @someone `x` #12\n\nmore'), commit('a'), commit('0')]
same(g.week(), 'opened', 'a change')
body = g.issues[0]['body']
assert "`Fix @someone 'x' #12`" in body and '[1 change](' in body and 'compare/main...update/alpha-bbbbbbbb?' in body and 'Big' not in body, body
same(g.branches['update/alpha-bbbbbbbb'], {'alpha.lua': OURS.replace(b'six', b'theirs').replace(b'\n', b'\r\n')}, 'ours with theirs added')
same(g.week(), 'still the same', 'a week later')
same(len(g.issues), 1, 'issues')
g.commits.insert(0, commit('c'))
same((g.week(), g.comments), ('updated', ['New since last time: Alpha.']), 'another change')
g.tags = ('v2', 'v1')
same((g.week(), g.comments[-1]), ('updated', 'New since last time: Big.'), 'a download')
g.tags, g.commits = ('v1',), None
same((g.week(), g.issues[0]['state']), ('nothing to do', 'open'), 'when it could not look')
g.commits = [commit('a')]
same((g.week(), g.issues[0]['state']), ('closed', 'closed'), 'all is in')
g.commits = [commit('d'), commit('e')]
same(g.week(), 'opened', 'a change after that')
assert '2 or more changes' in g.issues[1]['body'], 'ours is not in the list'

# both changed the same line: ours stays and there is no branch
g = GitHub([commit('b'), commit('a')])
g.theirs = BASE.replace(b'two', b'theirs')
g.week()
assert 'by hand' in g.issues[0]['body'] and not g.branches, g.issues[0]['body']

src = json.loads((ROOT / 'tools/upstream.json').read_text(encoding='utf-8'))
for name, a in src['addons'].items():
    assert (ROOT / a['ours']).is_dir(), f'{name}: no {a["ours"]}'
    same(len(a['seen']), 40, name)
OURS = {'displays/shopprices', 'displays/limbus', 'displays/hunt', 'displays/points'}  # made for AutoPilot, so there is no other author
missing = {'displays/' + d.name for d in (ROOT / 'displays').iterdir() if d.is_dir()} - {a['ours'] for a in src['addons'].values()} - OURS
assert not missing, f'nobody looks for updates to {missing}'
print('The weekly look at the addons works.')
