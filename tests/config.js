// Tries the parts on the Config page: the page and lib/parts.lua have to agree, and every page of the menu has its place. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const read = name => fs.readFileSync(path.join(__dirname, '..', ...name.split('/')), 'utf8').replace(/\r\n/g, '\n');
const html = read('docs/index.html'), lua = read('lib/parts.lua');
const part = html.match(/\/\/ <config>[^\n]*\n([\s\S]*?)\/\/ <\/config>/);
assert(part, 'The parts are not between // <config> and // </config>');
const {PARTS, PICKS, ALWAYS, partOf, partIsOff, pageIsOff, pickOf, countOn} = new Function(part[1] + '; return {PARTS, PICKS, ALWAYS, partOf, partIsOff, pageIsOff, pickOf, countOn};')();
const MENU = new Function(html.match(/\nconst MENU = \{[\s\S]*?\n\};/)[0] + '; return MENU;')();

// The same parts, names, switches and picks as the addon.
const rows = [...lua.match(/parts\.LIST = \{([\s\S]*?)\n\}/)[1].matchAll(/\{key = '(\w+)', name = '([^']+)'([\s\S]*?)(?=\n    \{key|$)/g)];
const theirs = rows.map(([, key, name, rest]) => ({key, name, shows: [...(rest.match(/displays = \{([^}]*)\}/)?.[1] || '').matchAll(/'(\w+)'/g)].map(x => x[1])}));
assert.strictEqual(theirs.length, 9, 'lib/parts.lua has another number of parts than this test can read');
assert.deepStrictEqual(Object.entries(PARTS).map(([key, p]) => [key, p.name]), theirs.map(p => [p.key, p.name]));
const own = {gear: ['gearswap'], party: ['callout']}; // switched like a display on the page, but no display
for (const p of theirs) assert.deepStrictEqual([...PARTS[p.key].shows].sort(), [...p.shows, ...(own[p.key] || [])].sort(), `the switches of ${p.key}`);
const picks = Object.fromEntries([...lua.match(/parts\.PICKS = \{(.*)\}/)[1].matchAll(/(\w+) = \{([^}]*)\}/g)].map(([, name, list]) => ['just ' + name, [...list.matchAll(/'(\w+)'/g)].map(x => x[1])]));
assert.deepStrictEqual(Object.fromEntries(PICKS.filter(p => p[0] !== 'everything').map(([order, , keys]) => [order, keys])), picks);
assert.deepStrictEqual(PICKS[0], ['everything', 'Everything', Object.keys(PARTS)]);

// Every page of the menu is in one part, or always there.
const pages = Object.values(MENU).flatMap(Object.keys);
for (const page of pages) assert.strictEqual(Object.values(PARTS).filter(p => p.pages.includes(page)).length + ALWAYS.includes(page), 1, `the page ${page} has to be in one part, or in ALWAYS`);
for (const page of [...ALWAYS, ...Object.values(PARTS).flatMap(p => p.pages)]) assert(pages.includes(page), `${page} is not a page`);
assert.strictEqual(Object.keys(MENU.Setup)[0], 'config', 'Config comes first under Setup');

// Each switch is in the row of its part, and nowhere else.
for (const [key, p] of Object.entries(PARTS)) {
  const row = html.match(new RegExp(`<li class="part" id="part-${key}"[\\s\\S]*?<!-- /part -->`))?.[0];
  assert(row, `there is no row for ${key}`);
  assert(row.includes(`id="use-${key}"`) && row.includes(`> ${p.name}</label>`), `the switch of ${key}`);
  for (const s of p.shows) assert(row.includes(`id="show-${s}"`), `the switch show-${s} is not under ${key}`);
  assert.strictEqual((row.match(/id="show-/g) || []).length, p.shows.length, `switches under ${key}`);
  if (p.opens) assert(p.pages.includes(p.opens) && row.includes(`data-go="${p.opens}"`), `Open of ${key}`);
}
assert.strictEqual((html.match(/id="show-/g) || []).length, Object.values(PARTS).reduce((n, p) => n + p.shows.length, 0), 'a switch of a display outside Config');

// What goes away.
const on = keys => Object.fromEntries(Object.keys(PARTS).map(k => [k, keys.includes(k)]));
const fishing = on(['fishing']);
assert.deepStrictEqual(pages.filter(p => !pageIsOff(p, fishing)), ['start', 'fishing', 'fishlog', 'fishmarket', 'diary', 'config', 'settings', 'logbook', 'news']);
assert.deepStrictEqual(pages.filter(p => pageIsOff(p, on(Object.keys(PARTS)))), []);
assert.deepStrictEqual(pages.filter(p => pageIsOff(p, null)), [], 'without a game every page stays');
assert.strictEqual(partOf('ws'), 'fighting'); assert.strictEqual(partOf('config'), undefined);
assert(partIsOff('world', fishing) && !partIsOff('fishing', fishing) && !partIsOff('world', null) && !partIsOff(undefined, fishing));
assert.strictEqual(pickOf(fishing), 'just fishing'); assert.strictEqual(pickOf(on(['fishing', 'bags'])), undefined); assert.strictEqual(pickOf(null), undefined);
assert.strictEqual(countOn('bags', key => ['findall', 'pouches', 'foe'].includes(key)), '2 of 6 on');
console.log('The Config page and the addon agree about the parts');
