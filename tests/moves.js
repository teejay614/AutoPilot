// Tries which enemy moves the Reactions page suggests, from BG Wiki and from what they did to you. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8').replace(/\r\n/g, '\n');
const part = html.match(/\/\/ <moves>[^\n]*\n([\s\S]*?)\/\/ <\/moves>/);
assert(part, 'The suggestions are not between // <moves> and // </moves>');
const wiki = {Craklaw: {moves: [{name: 'Sundering Snip', effect: 'Deals 60% of Max HP, and applies Magic Defense Down.'}, {name: 'Rending Deluge', effect: 'Water damage, and Dispels 2-3 status enhancements'}]},
  Snapweed: {moves: [{name: 'Infaunal Flop', effect: 'HP Down (-50%), MP Down (-50%), Slow (-50%)'}, {name: 'Stink Bomb', effect: 'Damage, Blind (-50), and Paralyze'}]},
  Bugard: {moves: [{name: 'Awful Eye', gaze: true, effect: 'Inflicts STR Down'}]}};
const load = (profile, game) => new Function('profile', 'game', 'familyOf', 'keptMoves', `${part[1]}; return {worthAnswering, suggestions, whyAnswer, moveNotes};`)(profile, game, name => name.split(' ').pop(), f => wiki[f]);
const none = {react: {rules: []}};

// What BG Wiki's words are worth.
const {worthAnswering} = load(none, {}), act = effect => worthAnswering({effect})?.act;
for (const effect of ['Inflicts Charm.', 'Doom (30 sec).', 'Deals 60% of Max HP', 'Deals 50% of targets max HP and Enmity reset.', 'HP Down (-50%), MP Down (-50%)', 'Damage, Full Dispel, Knockback', 'Inflicts Amnesia.'])
  assert.strictEqual(act(effect), 'stun', effect);
for (const effect of ['Damage, Blind (-50), and Paralyze', 'Damage, Max HP Down (-25% HP).', 'Damage, Bio, Max HP Down (-10%).', 'MP Down (-50%)', 'Damage and Dispel', '']) assert.strictEqual(act(effect), undefined, effect);
assert.strictEqual(worthAnswering({gaze: true, effect: 'Sleep'}).act, 'turn');

// What did much to you comes first and only for that enemy, then BG Wiki's, each move once.
const seen = [['Ironshell Craklaw', 'Sundering Snip', 'hit you once, up to 932 damage, 34% of your HP'], ['Ironshell Craklaw', 'Rending Deluge', ''], ['Ravenous Snapweed', 'Infaunal Flop', 'hit you 2 times, up to 80 damage, 2% of your HP'],
  ['Ravenous Snapweed', 'Stink Bomb', ''], ['Snapweed', 'Infaunal Flop', '']].map(([enemy, move, did]) => ({enemy, move, did}));
const log = [{enemy: 'Ironshell Craklaw', move: 'Sundering Snip', act: 'stun', why: 'Did up to 932 damage, 34% of your HP', log: true}];
let page = load(none, {suggest: log}), got = page.suggestions(seen);
assert.deepStrictEqual(got.map(m => [m.enemy, m.move, m.act, !!m.log]), [['Ironshell Craklaw', 'Sundering Snip', 'stun', true], ['Ravenous Snapweed', 'Infaunal Flop', 'stun', false]]);
assert.strictEqual(page.whyAnswer(got[0]), 'Did up to 932 damage, 34% of your HP. Seen from Ironshell Craklaw. BG Wiki: Deals 60% of Max HP, and applies Magic Defense Down.');
assert.strictEqual(page.whyAnswer(got[1]), 'HP Down (-50%), MP Down (-50%), Slow (-50%). Seen from Ravenous Snapweed. From BG Wiki. So far it hit you 2 times, up to 80 damage, 2% of your HP.');
assert.strictEqual(page.whyAnswer({why: 'Gaze: Doom', enemy: 'Ahriman'}), 'Gaze: Doom. Seen from Ahriman.');

// A gaze that hurt you is still one to turn away from, and one on your list isn't suggested again.
assert.strictEqual(load(none, {suggest: [{enemy: 'Bull Bugard', move: 'Awful Eye', act: 'stun', why: 'x', log: true}]}).suggestions([])[0].act, 'turn');
page = load({react: {rules: [{move: 'sundering snip', enemy: 'ironshell craklaw'}, {move: 'Infaunal Flop'}]}}, {suggest: log});
assert.deepStrictEqual(page.suggestions(seen), []);

// The words for the box in game: one line for each move, also when BG Wiki has one for each job.
assert.deepStrictEqual(load(none, {}).moveNotes([{name: 'Groundburst (NM only)', about: 'AoE', effect: 'Deals fire damage.'}, {name: 'Firespit (BLU, THF)', about: '1P \u00b7 physical', effect: '3-hit damage.'},
  {name: 'Firespit (BLM)', about: '1P \u00b7 magical', effect: 'Deals fire damage.'}, {name: 'Awful Eye', gaze: true, about: '', effect: 'Inflicts STR Down'}, {name: 'Unknown', about: '', effect: ''}]),
  [{name: 'Groundburst', note: 'Deals fire damage, area'}, {name: 'Firespit', note: '3-hit damage, one person, physical / Deals fire damage, one person, magical'}, {name: 'Awful Eye', note: 'Gaze: Inflicts STR Down'}]);
console.log('The suggested moves are right');
