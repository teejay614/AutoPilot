// Tries the Commands page with its real list: the search, and what each row can say. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const docs = path.join(__dirname, '..', 'docs'), html = fs.readFileSync(path.join(docs, 'index.html'), 'utf8').replace(/\r\n/g, '\n');
const part = html.match(/\/\/ <commands>[^\n]*\n([\s\S]*?)\/\/ <\/commands>/);
assert(part, 'The search of the commands is not between // <commands> and // </commands>');
const {commandFits, commandMark, COMMAND_KINDS} = new Function(part[1] + '; return {commandFits, commandMark, COMMAND_KINDS};')();
const COMMANDS = new Function(fs.readFileSync(path.join(docs, 'commands.js'), 'utf8') + '; return COMMANDS;')();

const all = COMMANDS.flatMap(g => g.commands), named = typed => all.filter(c => commandFits(c, typed) === 2).map(c => c.name).join(', '), one = name => all.find(c => c.name === name);
const means = {'//ap cure': 'cure', heal: 'cure', '//ap ws tp': 'ws', '//sb': 'scoreboard', '//ap sb reset': 'scoreboard', '//sc': 'sc, skillchains', '//gs': 'gearswap', '//find': 'findall', '//fisher': 'fish', '//ap toggle': 'on / off', '//tr lot': 'treasury',
  DistancePlus: 'distance', GearSwap: 'gearswap', fisher: 'fish', AutoRA: 'autora', instaLS: 'instals'};
for (const [typed, wants] of Object.entries(means)) assert.strictEqual(named(typed), wants, `"${typed}" has to be ${wants}`);
assert(all.some(c => c.name === 'burst' && commandFits(c, 'skillchain') === 1), 'It looks in what a command does too');
assert(all.every(c => commandFits(c, '  ') === 1), 'Nothing typed shows them all');
assert(!all.some(c => commandFits(c, 'zzz')), 'Nonsense finds nothing');

// Each group says what is in it, and each row has a label, and a line for every word you fill in.
for (const g of COMMANDS) assert(g.about, `${g.name} has no description`);
for (const c of all) {
  assert(COMMAND_KINDS[c.kind], `//ap ${c.name} has no label`);
  for (const f of c.forms) assert(f.note || f.does, `//ap ${f.do} doesn't say what it does`);
  for (const f of c.forms) for (const [word] of (f.do || '').matchAll(/<[^>]+>|\[[^\]]+\]/g)) assert(c.words.some(w => w.word === word && w.means), `//ap ${f.do}: what is ${word}?`);
  for (const w of c.words) assert.strictEqual(w.needed, !w.word.startsWith('['), `${w.word} of //ap ${c.name}`);
}
assert.deepStrictEqual(one('area').words, [{word: '[on|off]', means: 'on or off. Without it, it changes to the other one', needed: false}, {word: '<2-10>', means: 'a number from 2 to 10', needed: true}, {word: '<name>', means: 'the name of a weaponskill', needed: true}]);

// An old command is with its //ap command: a mark on the row, the same example, and how the two differ.
assert.strictEqual(commandMark(one('scoreboard')), '//sb');
assert.deepStrictEqual(one('scoreboard').old.works, ['//sb reset', '//scoreboard reset']);
assert.strictEqual(one('scoreboard').old.differs, 'With nothing after it, //sb lists its commands, and //ap scoreboard turns it on or off.');
assert.strictEqual(commandMark(one('cure')), '');
assert.strictEqual(commandMark(one('instals')), '', 'it has no commands of its own');
assert(!one('findall').old.works.includes('//find remedy') && !one('findall').also.includes('find'), '//find looks only in your own bags');

// Without the list there is one message, and the rest is not there. That is also how the page is before its script runs.
const page = html.match(/<div class="page" id="panel-commands"[\s\S]*?\n    <\/div>\n/)[0];
assert(/<section class="card" id="command-missing">[\s\S]*\/\/lua reload AutoPilot/.test(page), 'it says what to type');
assert(page.includes('<div id="command-all" hidden>'), 'the search and the list are hidden until there is one');
assert(page.indexOf('command-missing') < page.indexOf('command-all') && page.indexOf('id="command-find"') > page.indexOf('command-all'), 'the search box goes with the list');
assert(!/<table|<li/.test(page), 'no empty headings or bullets');
console.log('The Commands page finds what it should');
