// Tries how the page remembers what you folded, on the menu and the Zone page. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/\/\/ <folds>[^\n]*\n([\s\S]*?)\/\/ <\/folds>/);
assert(part, 'The folding is not between // <folds> and // </folds>');
const load = store => new Function('localStorage', part[1] + '; return {isOpen, foldBy};')(
  {getItem: k => store[k] ?? null, setItem: (k, v) => { if (store.full) throw new Error('full'); store[k] = v; }});
// The browser opens or shuts it just after the click.
const press = (page, key, details) => { page.foldBy(key, details.summary ??= {}).onclick({currentTarget: {parentElement: details}}); details.open = !details.open; };

const store = {folds: '{"World":true}'}, page = load(store);
assert(page.isOpen('World', false), 'What you opened before stays open');
assert(page.isOpen('zone:Fish', true) && !page.isOpen('zone:People', false), 'One you never pressed is as it starts');
const fish = {open: true}, people = {open: false};
press(page, 'zone:Fish', fish); press(page, 'zone:People', people);
assert(!page.isOpen('zone:Fish', true) && page.isOpen('zone:People', false), 'It stays so when the page is drawn again');
const later = load(store);
assert(!later.isOpen('zone:Fish', true) && later.isOpen('zone:People', false) && later.isOpen('World', false), 'And when you come back');
press(later, 'zone:Fish', fish);
assert(load(store).isOpen('zone:Fish', true), 'You can open it again');
for (const folds of ['null', '7', '{broken', undefined]) assert(load({folds}).isOpen('zone:Fish', true), 'Something odd in its memory does no harm');
const full = load({full: true});
press(full, 'zone:Fish', {open: true});
assert(!full.isOpen('zone:Fish', true), 'It folds too when the browser has no room to remember');

assert(/el\('details', \{open: isOpen\('zone:' \+ key, !shut\)\}, summary/.test(html), 'The sections of the Zone page start as you left them');
assert(/card\('NMs', [^\n]*, false, 'Bosses'\)/.test(html), 'NMs folds as you left it when it was called Bosses');
console.log('What you fold stays folded');
