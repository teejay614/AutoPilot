// Tries the ferries and airships of the Vana'diel clock page. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/const V_DAY = [\s\S]*?(?=\/\/ The contest goes on)/);
assert(part, "The Vana'diel clock is not in the page");
const {FERRIES, AIRSHIPS, boatNow, vanaAt, vHour} = new Function(part[0] + '; return {FERRIES, AIRSHIPS, boatNow, vanaAt, vHour};')();
const ride = (list, from, to) => list.find(b => b[0] === from && b[1] === to);

assert.strictEqual(FERRIES.length, 6); assert.strictEqual(AIRSHIPS.length, 8);
for (const list of [FERRIES, AIRSHIPS]) for (const [from, to] of list) assert(ride(list, to, from), `There is no way back from ${to} to ${from}`);
const leaves = (b, hour) => { const s = boatNow(b, vanaAt(50000, hour)); return [vHour(s.hour), s.aboard]; };
for (const b of [ride(FERRIES, 'Mhaura', 'Whitegate'), ride(FERRIES, 'Whitegate', 'Mhaura')]) assert.deepStrictEqual(leaves(b, 3), ['04:00', true]);
assert.deepStrictEqual(leaves(ride(FERRIES, 'Selbina', 'Mhaura'), 3), ['08:00', false]);
assert.deepStrictEqual(leaves(ride(AIRSHIPS, 'Jeuno', 'Bastok'), 3), ['04:10', false]);
assert.deepStrictEqual(leaves(ride(AIRSHIPS, 'Bastok', 'Jeuno'), 3), ['07:10', false]);
console.log('The ferries and airships leave when they should');
