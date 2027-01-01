// Tries the list of commands a profile starts with, as the page cleans it. tests/page.py runs it. tests/test_startlist.lua has the same lines for the addon.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/\/\/ <startlist>[^\n]*\n([\s\S]*?)\/\/ <\/startlist>/);
assert(part, 'The start list is not between // <startlist> and // </startlist>');
const {startLines, startHint} = new Function(part[1] + '; return {startLines, startHint};')();

assert.deepStrictEqual(startLines(['//ap use fishing off', '  overlay   on ', '/console ap on', '', '//', 5, 'weapon "Black Halo";', 'AP ws tp 1500', 'a\tb']),
  ['use fishing off', 'overlay on', 'on', 'weapon Black Halo', 'ws tp 1500', 'a b']);
assert.strictEqual(startLines(Array(30).fill('on')).length, 20);
assert.strictEqual(startLines(['x'.repeat(300)])[0].length, 100);
assert.deepStrictEqual(startLines('on'), []);

const groups = [{commands: [{name: 'on / off', kind: 'switch', also: ['toggle']}, {name: 'zoneoff', kind: 'switch', also: []}, {name: 'gear', kind: 'action', also: []}]}];
assert.strictEqual(startHint(['on', 'zoneoff on', 'gear DT'], groups), '');
assert(startHint(['zoneoff'], groups).includes('on or off after zoneoff'));
assert(startHint(['toggle'], groups).includes('instead of toggle'));
assert(startHint(['//ap profile sortie'], groups).includes("can't be in this list"));
assert(startHint(Array(21).fill('on'), groups).includes('first 20'));
console.log('The commands a profile starts with are cleaned as they should be');
