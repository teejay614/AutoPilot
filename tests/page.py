"""Checks that the scripts in docs/index.html can be read by a browser, and that What's new has this version. Needs node."""
import os, re, subprocess, sys, tempfile

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
page = os.path.join(root, 'docs', 'index.html')
with open(page, encoding='utf-8') as f:
    scripts = re.findall(r'<script(?![^>]*\bsrc=)[^>]*>(.*?)</script>', f.read(), re.S)
if not scripts:
    sys.exit('There is no script in the page')
for script in scripts:
    with tempfile.TemporaryDirectory() as folder:
        path = os.path.join(folder, 'page.js')
        with open(path, 'w', encoding='utf-8') as f:
            f.write(script)
        if subprocess.run(['node', '--check', path]).returncode:
            sys.exit(1)
with open(os.path.join(root, 'AutoPilot.lua'), encoding='utf-8') as f:
    version = re.search(r"_addon\.version = '([^']+)'", f.read()).group(1)
newest = re.search(r"const NEWS = \[\s*\{version: '([^']+)'", '\n'.join(scripts))
if not newest or newest.group(1) != version:
    sys.exit(f"AutoPilot.lua is version {version}, so NEWS in docs/index.html has to start with what is new in it")
print('The page\'s script is fine')
