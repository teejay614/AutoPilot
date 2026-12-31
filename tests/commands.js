// Tries the search of the Commands page with its real list. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const docs = path.join(__dirname, '..', 'docs'), html = fs.readFileSync(path.join(docs, 'index.html'), 'utf8');
const part = html.match(/\/\/ <commands>[^\n]*\n([\s\S]*?)\/\/ <\/commands>/);
assert(part, 'The search of the commands is not between // <commands> and // </commands>');
const {commandFits} = new Function(part[1] + '; return {commandFits};')();
const COMMANDS = new Function(fs.readFileSync(path.join(docs, 'commands.js'), 'utf8') + '; return COMMANDS;')();

const all = COMMANDS.flatMap(g => g.commands), named = typed => all.filter(c => commandFits(c, typed) === 2).map(c => c.name).join(', ');
const means = {'//ap cure': 'cure', heal: 'cure', '//ap ws tp': 'ws', '//sb': 'scoreboard', '//ap sb reset': 'scoreboard', '//sc': 'sc, skillchains', '//gs': 'gearswap', '//find': 'findall', '//fisher': 'fish', '//ap toggle': 'on / off', '//tr lot': 'treasury'};
for (const [typed, wants] of Object.entries(means)) assert.strictEqual(named(typed), wants, `"${typed}" has to be ${wants}`);
assert(all.some(c => c.name === 'burst' && commandFits(c, 'skillchain') === 1), 'It looks in what a command does too');
assert(all.every(c => commandFits(c, '  ') === 1), 'Nothing typed shows them all');
assert(!all.some(c => commandFits(c, 'zzz')), 'Nonsense finds nothing');
console.log('The Commands page finds what it should');
