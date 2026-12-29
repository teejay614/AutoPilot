// Tries what the Zone page makes of BG Wiki's text. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/\/\/ <zone>[^\n]*\n([\s\S]*?)\/\/ <\/zone>/);
assert(part, 'The reading of zones is not between // <zone> and // </zone>');
class DOMParser { parseFromString(t) { return {body: {textContent: t.replace(/<[^>]*>/g, '')}}; } } // enough of the browser's own for this
const {readZone, nmList, nmNow} = new Function('DOMParser', part[1] + '; return {readZone, nmList, nmNow};')(DOMParser);

// An NM with a page of its own, written the way the wiki does it
const nm = (title, zone, notes, treasure, more = {}) => ({title, text: `{{Adversary Description 2
|Family= ${more.family || 'Slime'}
|Main Job=
|Adversary Description 2 Row=
{{Adversary Description 2 Row
|Fire=
}}
|Notes= 
${notes}
* Drops a Treasure Box that can be opened by the party, using an [[Orvail Box Key]].
* TP Moves: Something
}}
==Listings==
{{Adversary Table 2
|Adversary Row 2=
{{Adversary Row 2
|Zone= ${zone}
|Treasure= 
<div style="line-height:1.2;">
${treasure}
</div>
|Spawn Condition=${more.condition || ''}
|Level= 
|Aggro= ${more.aggro || ''}
|Detects= ${more.detects || ''}
}}
}}
[[Category:Orvail Box NM System]]`});
const page = `{{Zone NM Row 2
|NM.Name=Kurma
|NM.Aggressive=Y
|NM.Detects={{Sight}}
|NM.Position=(F-10)<br />Map 1
}}
{{Zone NM Row 2
|NM.Name=Known Already
|NM.Position=(H-9)
}}
{{Zone Adversaries Row 2
|Adversaries.Name=Sinewy Matamata
|Adversaries.Minimum_Level=102
|Adversaries.Maximum_Level=104
}}`;
const own = [
  nm('Ironhide Matamata', 'Morimar Basalt Fields', '* Spawns at E-7.\n* Lottery Spawn of [[Sinewy Matamata]]. PH ID 176. {{verification}}',
    '*{{ItemIcon|Olorun Mask|22}} {{imgpop|[[Olorun Mask]]|Olorun Mask description.png|link=}} {{rdrop}}\n*{{tooltip|text=[[File:Celestite (Regen) icon.png|22px|link=]] [[Celestite (Sustain)]]|tooltip=[[File:x.png]]}} {{rdrop}}',
    {family: 'Matamata', aggro: 'Yes', detects: 'Sound'}),
  nm('Spellward Ameretat', '[[Morimar Basalt Fields]]', '* Spawns at H-6/7', '*Personal Drop. Chance of:\n*{{Item Tooltip| Ruwa Leggings}} {{rdrop}}', {condition: '20 minute respawn time at (H-6/7)'}),
  nm('Known Already', 'Morimar Basalt Fields', '* Spawns at H-9', ''),
  nm('Stoneskin Slime', 'Rala Waterways', '* Spawns at (D-8/9)', ''),
  {title: 'Olorun Armor Set', text: 'No monster at all'}, {title: 'Orvail Box Key'}];
const z = readZone(page, '', 'Morimar Basalt Fields', own), boss = name => z.bosses.filter(b => b.name === name);

assert.deepStrictEqual(z.bosses.map(b => b.name).sort(), ['Ironhide Matamata', 'Known Already', 'Kurma', 'Spellward Ameretat'], "The zone's own NMs and the ones with a page of their own, each once");
const [iron] = boss('Ironhide Matamata'), [plant] = boss('Spellward Ameretat');
assert.strictEqual(iron.why, 'Spawns at E-7. Lottery Spawn of Sinewy Matamata. PH ID 176.');
assert.deepStrictEqual([iron.page, iron.family, iron.mood, iron.senses], ['Ironhide Matamata', 'Matamata', 'aggressive', ['sound']]);
assert.deepStrictEqual(iron.drops.map(d => [d.name, d.page]), [['Olorun Mask', 'Olorun Mask'], ['Celestite (Sustain)', 'Celestite (Sustain)']]);
assert.strictEqual(plant.why, 'Spawns at H-6/7. 20 minute respawn time at (H-6/7).');
assert.strictEqual(plant.mood, 'unknown');
assert.deepStrictEqual(plant.drops.map(d => [d.name, d.page]), [['Ruwa Leggings', 'Ruwa Leggings']]);
assert.strictEqual(boss('Known Already')[0].at, 'H-9', "The zone's own line is the one that stays");
assert.deepStrictEqual(boss('Kurma')[0].senses, ['sight']);
assert.deepStrictEqual(z.monsters.map(m => [m.name, m.level]), [['Sinewy Matamata', '102-104']]);
assert.strictEqual(readZone(page, '', 'Morimar Basalt Fields').bosses.length, 2, 'It still reads a zone without them');
// What is happening right now
const date = new Date(2026, 11, 28, 22, 0).getTime(), at = (...d) => new Date(...d).getTime() / 1000;
const now = {zone: 'Morimar Basalt Fields', hunt: true, hunting: true, near: {Kurma: 23}, killed: {Kurma: at(2026, 11, 28, 21, 38), 'Ironhide Matamata': at(2026, 11, 20, 9, 5)}, rows: [
  {name: 'Ironhide Matamata', at: 'E-7', placeholder: 'Sinewy Matamata', words: 'kill the placeholder', colour: 'due', missing: ['Olorun Mask', 'Celestite (Sustain)']},
  {name: 'Spellward Ameretat', at: 'H-5', words: 'back in about 6:10', colour: 'wait', missing: []},
  {name: 'Not On The Wiki', at: 'A-1', words: 'time not known', colour: 'wait'}]};
assert.deepStrictEqual(nmList(z.bosses, now).map(m => m.name), [...z.bosses.map(m => m.name), 'Not On The Wiki'], 'One the wiki leaves out is listed too, and no one twice');
assert.deepStrictEqual(nmList([], now).map(m => m.name), now.rows.map(r => r.name), "They are there when the wiki can't be read");
assert.deepStrictEqual(nmList(z.bosses, null), z.bosses, 'Without the game it is the list alone');
const one = nmNow(iron, now, date);
assert.deepStrictEqual([one.words, one.colour, one.lines.slice(0, 3)], ['kill the placeholder', 'due', ['Where: E-7', 'Placeholder: Sinewy Matamata', 'You still miss: Olorun Mask, Celestite (Sustain)']]);
assert(/^You last killed it on /.test(one.lines[3]), 'An older kill has its date');
assert(nmNow(plant, now, date).lines.includes('You have everything it gives'));
const kurma = nmNow(boss('Kurma')[0], now, date);
assert.deepStrictEqual([kurma.words, kurma.colour], ['near you, 23 yalms', 'near']);
assert(/^You last killed it today at /.test(kurma.lines[0]), 'A kill of today has its time');
assert.deepStrictEqual(nmNow(boss('Known Already')[0], now, date), {words: '', colour: '', lines: []}, 'It says nothing about one it knows nothing about');
assert.deepStrictEqual(nmNow(nmList([], now)[2], now, date).lines, ['Where: A-1'], 'What you miss waits for your bags');
assert.deepStrictEqual(nmNow(iron, null, date), {words: '', colour: '', lines: []});
const off = {...now, hunt: false, near: {'Ironhide Matamata': 9}, rows: now.rows.map(({name, at, placeholder}) => ({name, at, placeholder}))};
assert.strictEqual(nmNow(iron, off, date).words, 'near you, 9 yalms', 'With the hunt helper off it still says what is near');
console.log('The Zone page lists the monsters it should');
