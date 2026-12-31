// Tries the guild shops, ferries and airships of the Vana'diel clock page. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/const V_DAY = [\s\S]*?(?=\/\/ The contest goes on)/);
assert(part, "The Vana'diel clock is not in the page");
const {GUILDS, guildNow, FERRIES, AIRSHIPS, boatNow, vanaAt, vHour} = new Function(part[0] + '; return {GUILDS, guildNow, FERRIES, AIRSHIPS, boatNow, vanaAt, vHour};')();
const ride = (list, from, to) => list.find(b => b[0] === from && b[1] === to);

assert.strictEqual(FERRIES.length, 6); assert.strictEqual(AIRSHIPS.length, 8);
for (const list of [FERRIES, AIRSHIPS]) for (const [from, to] of list) assert(ride(list, to, from), `There is no way back from ${to} to ${from}`);
const leaves = (b, hour) => { const s = boatNow(b, vanaAt(50000, hour)); return [vHour(s.hour), s.aboard]; };
for (const b of [ride(FERRIES, 'Mhaura', 'Whitegate'), ride(FERRIES, 'Whitegate', 'Mhaura')]) assert.deepStrictEqual(leaves(b, 3), ['04:00', true]);
assert.deepStrictEqual(leaves(ride(FERRIES, 'Selbina', 'Mhaura'), 3), ['08:00', false]);
assert.deepStrictEqual(leaves(ride(AIRSHIPS, 'Jeuno', 'Bastok'), 3), ['04:10', false]);
assert.deepStrictEqual(leaves(ride(AIRSHIPS, 'Bastok', 'Jeuno'), 3), ['07:10', false]);
console.log('The ferries and airships leave when they should');

const shop = (name, where) => { const found = GUILDS.filter(g => g[0] === name && g[1].split(', ').includes(where)); assert.strictEqual(found.length, 1, `${name} in ${where}`); return found[0]; };
for (const [name, where, opens, closes] of [['Alchemy', 'Whitegate', 8, 23], ['Fishing', 'Port Windurst', 3, 18], ['Fishing', 'Whitegate', 1, 18], ['Fishing', 'Bibiki Bay', 1, 18],
  ['Fishing', 'On the ferries', 1, 23], ['Clothcraft', 'Al Zahbi', 6, 21], ['Goldsmithing', 'Al Zahbi', 8, 23], ['Smithing', 'Al Zahbi', 8, 23], ['Woodworking', 'Al Zahbi', 6, 21],
  ['Woodworking', "Carpenters' Landing", 5, 22], ['Tenshodo', 'Nashmau', 1, 23], ['Tenshodo', 'Norg', 9, 23]]) {
  const g = shop(name, where);
  // No shop has a closed day any more, so every day of the week is the same
  for (let day = 50000; day < 50008; day++) {
    assert.deepStrictEqual(guildNow(g, vanaAt(day, opens) - 1000), {open: false, at: vanaAt(day, opens)});
    assert.deepStrictEqual(guildNow(g, vanaAt(day, opens)), {open: true, at: vanaAt(day, closes)});
    assert.deepStrictEqual(guildNow(g, vanaAt(day, closes) - 1000), {open: true, at: vanaAt(day, closes)});
    assert.deepStrictEqual(guildNow(g, vanaAt(day, closes)), {open: false, at: vanaAt(day + 1, opens)});
  }
}
console.log('The guild shops open and close when they should');
