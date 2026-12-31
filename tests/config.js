// Tries the parts on the Config page: the page and lib/parts.lua have to agree, and every page of the menu has its place. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const read = name => fs.readFileSync(path.join(__dirname, '..', ...name.split('/')), 'utf8').replace(/\r\n/g, '\n');
const html = read('docs/index.html'), lua = read('lib/parts.lua');
const part = html.match(/\/\/ <config>[^\n]*\n([\s\S]*?)\/\/ <\/config>/);
assert(part, 'The parts are not between // <config> and // </config>');
const names = 'PARTS, FEATURES, PICKS, ALWAYS, partOf, partIsOff, pageIsOff, pickOf, countOn, offOn, findFeatures, knowsAll, EVERY';
const {PARTS, FEATURES, PICKS, ALWAYS, partOf, partIsOff, pageIsOff, pickOf, countOn, offOn, findFeatures, knowsAll, EVERY} = new Function(`${part[1]}; return {${names}};`)();
const MENU = new Function(html.match(/\nconst MENU = \{[\s\S]*?\n\};/)[0] + '; return MENU;')();

// The same parts, names, switches and picks as the addon.
const rows = [...lua.match(/parts\.LIST = \{([\s\S]*?)\n\}/)[1].matchAll(/\{key = '(\w+)', name = '([^']+)'([\s\S]*?)(?=\n    \{key|$)/g)];
const theirs = rows.map(([, key, name, rest]) => ({key, name, shows: [...(rest.match(/displays = \{([^}]*)\}/)?.[1] || '').matchAll(/'(\w+)'/g)].map(x => x[1])}));
assert.strictEqual(theirs.length, 9, 'lib/parts.lua has another number of parts than this test can read');
assert.deepStrictEqual(Object.entries(PARTS).map(([key, p]) => [key, p.name]), theirs.map(p => [p.key, p.name]));
for (const p of theirs) assert.strictEqual(!!PARTS[p.key].are, rows.find(r => r[1] === p.key)[3].includes('are = true'), `is or are, for ${p.key}`);

// The same features in the same order, each with a line of its own.
const quoted = String.raw`(?:'([^']+)'|"([^"]+)")`;
const features = [...lua.match(/parts\.FEATURES = \{\n([\s\S]*?)\n\}/)[1].matchAll(new RegExp(String.raw`\{key = '(\w+)', name = ${quoted}, part = '(\w+)'(.*)\},`, 'g'))]
  .map(([, key, one, two, part, rest]) => ({key, name: one || two, part, are: rest.includes('are = true'), show: rest.match(/show = '(\w+)'/)?.[1] || (/where = '(gearswap|callout)'/.test(rest) ? key : undefined)}));
assert(features.length >= 70, 'lib/parts.lua has features this test can not read');
assert.deepStrictEqual(FEATURES.map(f => ({key: f.key, name: f.name, part: f.part, are: !!f.are, show: f.show})), features);
for (const p of theirs) for (const s of p.shows) assert(FEATURES.some(f => f.show === s && f.part === p.key), `no feature for the display ${s}`);
for (const f of FEATURES) {
  assert(f.line && f.line.length <= 72 && f.line.endsWith('.'), `the line of ${f.name}`);
  if (f.page) assert(Object.keys(Object.assign({}, ...Object.values(MENU))).includes(f.page), `the page of ${f.name}`);
  for (const id of f.at || []) assert(html.includes(`id="${id}"`), `${f.name} has a card ${id} that is not there`);
}
assert.strictEqual(new Set(FEATURES.map(f => f.line)).size, FEATURES.length, 'two features with the same line');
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
  assert(row.includes(`id="in-${key}"`), `there is no list for the features of ${key}`);
  if (p.opens) assert(p.pages.includes(p.opens) && row.includes(`data-go="${p.opens}"`), `Open of ${key}`);
}
assert.strictEqual((html.match(/id="show-/g) || []).length, 0, 'the switches of the features are made from the list');

// What goes away.
const on = keys => Object.fromEntries(Object.keys(PARTS).map(k => [k, keys.includes(k)]));
const fishing = on(['fishing']);
assert.deepStrictEqual(pages.filter(p => !pageIsOff(p, fishing)), ['start', 'fishing', 'fishlog', 'fishmarket', 'diary', 'config', 'settings', 'logbook', 'news']);
assert.deepStrictEqual(pages.filter(p => pageIsOff(p, on(Object.keys(PARTS)))), []);
assert.deepStrictEqual(pages.filter(p => pageIsOff(p, null)), [], 'without a game every page stays');
assert.strictEqual(partOf('ws'), 'fighting'); assert.strictEqual(partOf('config'), undefined);
assert(partIsOff('world', fishing) && !partIsOff('fishing', fishing) && !partIsOff('world', null) && !partIsOff(undefined, fishing));
assert.strictEqual(pickOf(fishing), 'just fishing'); assert.strictEqual(pickOf(on(['fishing', 'bags'])), undefined); assert.strictEqual(pickOf(null), undefined);
assert.strictEqual(countOn('bags', {findall: true, pouches: true, foe: true, treasury: false}), '2 of 7 on');

// A page whose feature is off says so. One with more on it only loses the card.
const all = on(Object.keys(PARTS)), uses = (...off) => Object.fromEntries(FEATURES.map(f => [f.key, !off.includes(f.key)]));
const off = (page, parts, u) => { const x = offOn(page, parts, u); return [x.part, x.off.map(f => f.key).join(' '), x.all]; };
assert.deepStrictEqual(off('watch', all, uses()), [undefined, '', false]);
assert.deepStrictEqual(off('watch', all, uses('watch')), [undefined, 'watch', true]);
assert.deepStrictEqual(off('watch', fishing, uses('watch')), ['prices', 'watch', true]);
assert.deepStrictEqual(off('watch', fishing, uses()), ['prices', '', true], 'only its part is off');
assert.deepStrictEqual(off('duties', all, uses('limbus')), [undefined, 'limbus', false]);
assert.deepStrictEqual(off('duties', all, uses('limbus', 'assaults')), [undefined, 'limbus assaults', false]);
assert.deepStrictEqual(off('duties', all, uses('limbus', 'assaults', 'gaol')), [undefined, 'limbus assaults gaol', true]);
assert.deepStrictEqual(off('config', fishing, uses('watch')), [undefined, '', false]);
assert.deepStrictEqual(off('hunts', all, uses('killtimers')), [undefined, 'killtimers', false], 'only its card is off');
assert.deepStrictEqual(off('hunts', all, uses('hunts')), [undefined, 'hunts', true], 'the whole page goes with Hunts');
assert.strictEqual(offOn('hunts', fishing, uses('hunts')).only, false, 'one button for World and Hunts');
assert.strictEqual(offOn('hunts', fishing, uses('killtimers')).only, true, 'World brings Hunts back');
assert.strictEqual(offOn('watch', fishing, uses('watch')).only, false); assert.strictEqual(offOn('watch', fishing, uses()).only, true);
for (const page of pages) assert(!offOn(page, null, null).all && !offOn(page, all, null).all, `${page} is off without a game, or with an older addon`);

// Find a feature: by its name, its line, or what else people call it.
const found = text => findFeatures(text)?.map(f => f.key).join(' ');
assert.strictEqual(findFeatures(''), null); assert.strictEqual(findFeatures('  ?'), null);
assert.deepStrictEqual(off('combat', all, uses('camp')), [undefined, 'camp', false]);
assert.deepStrictEqual(off('combat', all, uses('combat', 'pulling', 'camp', 'routes', 'following')).slice(2), [true]);
assert.deepStrictEqual(off('ws', all, uses('weaponskills', 'areaws')).slice(2), [false], 'Compare your outfits stays');
assert.deepStrictEqual(off('healing', all, uses('healing')), [undefined, 'healing', true]);
assert.deepStrictEqual(FEATURES.filter(f => f.head).map(f => f.head), ['Magic', 'Support'], 'the headings in Fighting');
assert.strictEqual(found('omen'), 'omen'); assert.strictEqual(found('alter ego'), 'trusts'); assert.strictEqual(found('smn'), 'pacts skillups'); assert.strictEqual(found('WATCH list'), 'watch'); assert.strictEqual(found('gs'), 'gearswap');

// The settings for every job are the same ones as in lib/everyjob.lua, and Find finds them too.
const everyLua = [...read('lib/everyjob.lua').match(/every\.LIST = \{([\s\S]*?)\n\}/)[1].matchAll(/\{key = '(\w+)', name = '([^']+)'(?:, per = '(\w+)')?\}/g)].map(([, key, name, per]) => ({key, name, per}));
assert.deepStrictEqual(EVERY.map(x => ({key: x.key, name: x.name, per: x.per})), everyLua);
for (const x of EVERY) { assert(x.line.length <= 72 && x.line.endsWith('.'), `the line of ${x.key}`); assert(!FEATURES.some(f => f.key === x.key || f.name === x.name), `${x.key} is a feature too`); }
assert.strictEqual(found('zoning'), 'zoneoff'); assert.strictEqual(found('healing log'), 'heallog');

// An addon from before one of these switches: then none of them counts, as a word may have meant something else.
const older = uses(); delete older.chainbox;
assert.strictEqual(knowsAll(older), null); assert.strictEqual(knowsAll({}), null); assert.deepStrictEqual(knowsAll(uses('omen')), uses('omen'));
assert.strictEqual(found("vana'diel"), 'clock'); assert.strictEqual(found('vanadiel'), 'clock'); assert.strictEqual(found('xyz'), '');
assert.strictEqual(found('ffxiah'), 'fishmarket craftmarket shopprices trends watch auctions'); assert.strictEqual(found('dps'), 'scoreboard');
console.log('The Config page and the addon agree about the parts and features');
