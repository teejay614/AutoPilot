"""Checks that the scripts in docs/index.html can be read by a browser, and that What's new has this version, newest first. Needs node."""
import os, re, subprocess, sys, tempfile

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
page = os.path.join(root, 'docs', 'index.html')
with open(page, encoding='utf-8') as f:
    scripts = re.findall(r'<script(?![^>]*\bsrc=)[^>]*>(.*?)</script>', f.read(), re.S)
if not scripts:
    sys.exit('There is no script in the page')
with open(os.path.join(root, 'AutoPilot.lua'), encoding='utf-8') as f:
    version = re.search(r"_addon\.version = '([^']+)'", f.read()).group(1)
newest = re.search(r"const NEWS = \[\s*\{version: '([^']+)'", '\n'.join(scripts))
if not newest or newest.group(1) != version:
    sys.exit(f"AutoPilot.lua is version {version}, so NEWS in docs/index.html has to start with what is new in it")
# Only ever up, each number once: a merge of two pull requests can mix them up.
news = re.search(r"const NEWS = \[\n(.*?)\n\];", '\n'.join(scripts), re.S).group(1)
numbers = [tuple(map(int, number.split('.'))) for number in re.findall(r"^  \{version: '([\d.]+)'", news, re.M)]
if numbers != sorted(set(numbers), reverse=True):
    sys.exit('The versions in NEWS in docs/index.html have to go from new to old, each one once')
for script in scripts:
    with tempfile.TemporaryDirectory() as folder:
        path = os.path.join(folder, 'page.js')
        with open(path, 'w', encoding='utf-8') as f:
            f.write(script)
        if subprocess.run(['node', '--check', path]).returncode:
            sys.exit(1)
with open(page, encoding='utf-8') as f:
    html = f.read()
inline = re.search(r'<svg[^>]*id="emblem".*?</svg>', html, re.S)
with open(os.path.join(root, 'docs', 'emblem.svg'), encoding='utf-8') as f:
    drawing = re.findall(r' d="([^"]+)"', f.read())
if not inline or not drawing or re.findall(r' d="([^"]+)"', inline.group()) != drawing:
    sys.exit('The emblem in docs/index.html has to be the same drawing as docs/emblem.svg')
if subprocess.run([sys.executable, os.path.join(root, 'tools', 'commands.py'), '--check']).returncode:  # the Commands page, from what //ap help says
    sys.exit(1)
# A card with choices from the game stays empty on a page that never asks the game for them.
asks = re.findall(r"'(\w+)'", re.search(r'const TOOL_PAGES = \[(.*?)\]', html).group(1))
for name, inside in re.findall(r'<div class="page" id="panel-(\w+)"(.*?)(?=<div class="page"|<script)', html, re.S):
    if re.search(r'id="tool-\w+"', inside) and name not in asks:
        sys.exit(f'The {name} page has choices from the game, so it has to be in TOOL_PAGES in docs/index.html')
if '<link rel="icon"' not in html:
    sys.exit('The page has no tab icon')
for test in ('search.js', 'runs.js', 'helpers.js', 'zone.js', 'folds.js', 'config.js', 'hunts.js', 'moves.js', 'clock.js', 'money.js', 'commands.js', 'notes.js', 'startlist.js'):
    if subprocess.run(['node', os.path.join(root, 'tests', test)]).returncode:
        sys.exit(1)
print('The page\'s script is fine')
