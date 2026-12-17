"""Checks that the scripts in docs/index.html can be read by a browser. Needs node."""
import os, re, subprocess, sys, tempfile

page = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'docs', 'index.html')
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
print('The page\'s script is fine')
