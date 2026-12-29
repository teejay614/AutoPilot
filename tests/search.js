// Tries the search of the editor page: what people type has to lead to the right thing. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/\/\/ <search>[^\n]*\n([\s\S]*?)\/\/ <\/search>/);
assert(part, 'The search is not between // <search> and // </search>');
const {ALSO, searchRank} = new Function(part[1] + '; return {ALSO, searchRank};')();

for (const key of Object.keys(ALSO)) assert(html.includes(`id="panel-${key}"`) || html.includes(`id="${key}"`), `ALSO has "${key}", which is not a page or an id`);

const page = (text, key) => ({text, where: 'Page', also: ALSO[key], late: -.5});
const things = [
  page('Healing', 'healing'), page('Skillchain', 'chain'), page('Weaponskills', 'ws'), page('Magic bursts', 'bursts'), page('Selling', 'selling'), page('Treasure', 'treasure'), page('Party invites', 'invites'),
  page('Medicine', 'medicine'), page("Vana'diel clock", 'clock'), page('Rolls', 'rolls'), page('Settings', 'settings'),
  {text: 'Cures', where: 'Healing'}, {text: 'Camp', where: 'Combat', also: ALSO['camp-card'], late: .4}, {text: 'Stay near my camp', where: 'Combat, Camp', late: .4},
  {text: 'Keys', where: 'Settings', also: ALSO['keys-card'], late: .4}, {text: 'Scoreboard', where: 'Settings, Displays in the game', also: html.match(/key: 'scoreboard'.*words: '([^']+)'/)[1], more: 'Damage for everyone in your alliance'},
  {text: 'Heal your alliance below HP %', where: 'Healing, Who to look after'}, {text: 'Auto', where: 'The big button on the left', also: ALSO.auto, late: -1.5}, {text: 'Sushi', where: 'Food', late: .6},
];
const first = {heal: 'Healing', cure: 'Cures', 'where do I change cures?': 'Cures', camp: 'Camp', hotkey: 'Keys', keybinds: 'Keys', dps: 'Scoreboard', sc: 'Skillchain', ws: 'Weaponskills', 'weapon skill': 'Weaponskills', mb: 'Magic bursts',
  'auto sell': 'Selling', loot: 'Treasure', lot: 'Treasure', 'party invite': 'Party invites', 'echo drops': 'Medicine', boat: "Vana'diel clock", vanadiel: "Vana'diel clock", 'cor rolls': 'Rolls', stop: 'Auto', SUSHI: 'Sushi', 'camp zzz': 'Camp'};
for (const [typed, wants] of Object.entries(first)) assert.strictEqual(searchRank(typed, things)[0]?.text, wants, `"${typed}" has to find ${wants} first`);
assert.deepStrictEqual(searchRank('zzz', things), []);
assert.deepStrictEqual(searchRank('  ?', things), []);
console.log('The search finds what it should');
