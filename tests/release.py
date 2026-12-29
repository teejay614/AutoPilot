"""Checks what tools/release.py decides, without sending anything."""
import os, pathlib, subprocess, sys, tempfile

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(root, 'tools'))
import release

assert release.problem('0.14.1', '0.14.0') is None
assert release.problem('0.14.0', '0.13') is None
assert release.problem('0.10', '0.9') is None, '0.10 is higher than 0.9'
for mine, main in (('0.14.0', '0.14.0'), ('0.14.1', '0.15.0'), ('0.13', '0.13.0')):
    assert 'merge origin/main' in release.problem(mine, main), (mine, main)

page = '''const NEWS = [
  {version: '0.15.0', items: [
    "Say \\"hi\\" with //ap hi <name> [now].",
    "Two."]},
  {version: '0.14.1', items: [
    "Three."]},
  {version: '0.14.0', items: [
    "Old."]},
];'''
assert release.news(page)[0] == ('0.15.0', ['Say "hi" with //ap hi <name> [now].', 'Two.'])
only = release.text(page, '0.15.0', ['0.14.1', '0.14.0'])
assert 'Two.' in only and 'Three.' not in only and r'\<name>' in only and 'AutoPilot.zip' in only
assert 'Three.' in release.text(page, '0.15.0', ['0.14.0']), 'one that got no release is in the next one'
assert 'Two.' not in release.text(page, '0.14.1', ['0.14.0'])
assert release.text(release.read('docs/index.html'), release.version_in(release.read('AutoPilot.lua')), []), 'the real page can be read'

# The check must not cut off the history of a repository on a PC: --depth does that, for every worktree of it at once.
with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
    def git(where, *command):
        who = ('-c', 'user.name=Tester', '-c', 'user.email=tester@example.com')
        return subprocess.run(['git', *who, *command], cwd=where, check=True, stdout=subprocess.PIPE).stdout.decode().strip()
    github, whole, short = (os.path.join(folder, name) for name in ('github', 'whole', 'short'))
    os.mkdir(github)
    git(github, 'init', '-q', '-b', 'main')
    for version in ('0.1', '0.2'):
        pathlib.Path(github, 'AutoPilot.lua').write_text(f"_addon.version = '{version}'")
        git(github, 'add', '.')
        git(github, 'commit', '-q', '-m', version)
    git(folder, 'clone', '-q', pathlib.Path(github).as_uri(), whole)
    git(folder, 'clone', '-q', '--depth=1', pathlib.Path(github).as_uri(), short) # as on GitHub
    real = release.REPO
    for release.REPO in (whole, short):
        pathlib.Path(release.REPO, 'AutoPilot.lua').write_text("_addon.version = '0.3'")
        release.main('check')
    release.REPO = real
    assert git(whole, 'rev-parse', '--is-shallow-repository') == 'false', 'the check cut off the history'
    assert git(whole, 'rev-list', '--count', 'origin/main') == '2'
print('Releases are fine')
