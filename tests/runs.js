// Tries the farming runs of the Diary page on made-up days. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/\/\/ <runs>[^\n]*\n([\s\S]*?)\/\/ <\/runs>/);
assert(part, 'The farming runs are not between // <runs> and // </runs>');
const {diaryRows, farmRuns, runGil, anHour} = new Function(part[1] + '; return {diaryRows, farmRuns, runGil, anHour};')();

const day = lines => farmRuns(diaryRows(lines.map(l => l.join('\t') + '\n').join('')));
const kill = (time, zone, long = '10 s') => [time, 'kill', zone, `Defeated Test Crab in ${long}. You: 900 damage, 2 of 2 hits`, '900', ''];
const lp = (time, zone, n) => [time, 'points', zone, `Got ${n} limit points`, '', `+${n} limit points`];
const went = (time, zone) => [time, 'travel', zone, `Went to ${zone} from somewhere`, '', ''];
const got = (time, zone, ...gets) => [time, 'item', zone, 'Got something (treasure)', '', gets.join(';')];
const buys = (time, item, gil) => [time, 'trade', 'Town', `Got 1 ${item}. -${gil} gil (Shopkeeper)`, '', `+1 ${item};-${gil} gil`];
const opens = (time, zone, key, item) => [time, 'trade', zone, `Got 1 ${item}. Gave 1 ${key} (Treasure Box)`, '', `-1 ${key};+1 ${item}`];

// Two runs in a day, a key bought before each, and one more opened with a key nobody knows the cost of
const two = day([
  buys('09:50:00', 'Test Key', 10000), went('09:55:00', 'Field'),
  kill('10:00:10', 'Field'), lp('10:00:13', 'Field', 1000), kill('10:00:15', 'Field'), kill('10:03:10', 'Field'), lp('10:03:13', 'Field', 2000), got('10:03:14', 'Field', '+2 Shell', '+50 gil'),
  kill('10:06:00', 'Field', '1 min 0 s'), opens('10:06:20', 'Field', 'Test Key', 'Shell'), went('10:07:00', 'Town'),
  ['10:08:00', 'trade', 'Town', 'Put up 3 Shell. -30 gil (auction house)', '', '-3 Shell;-30 gil'], buys('10:20:00', 'Test Key', 12000), went('10:25:00', 'Cave'),
  kill('10:30:10', 'Cave'), kill('10:30:40', 'Cave'), kill('10:31:00', 'Cave'), opens('10:31:30', 'Cave', 'Old Key', 'Oil'), went('10:32:00', 'Town'),
]);
assert.strictEqual(two.runs.length, 2);
const [field, cave] = two.runs;
assert.deepStrictEqual([field.zone, field.kills, field.length, field.fighting, field.waiting], ['Field', 4, 360, 85, 275]); // two at once count once
assert.deepStrictEqual(field.waits, [165, 110]);
assert.deepStrictEqual(field.points, {'limit points': 3000});
assert.strictEqual(anHour(field.kills, field), 40);
assert.deepStrictEqual(field.items, [['Shell', 3]]);
assert.deepStrictEqual(field.used.map(u => [u.name, u.n, u.paid, u.unknown]), [['Test Key', 1, 10000, 0]]);
let gil = runGil(field, {Shell: {price: 2000}});
assert.deepStrictEqual([gil.got, gil.spent, gil.total, gil.noPrice, gil.noCost], [6050, 10000, -3950, [], []]);
// no price: named, not counted as nothing
gil = runGil(field, {});
assert.deepStrictEqual([gil.total, gil.noPrice, gil.counted], [50 - 10000, ['Shell'], true]);
gil = runGil(cave, {Oil: {never: true}, 'Old Key': {never: true}});
assert.deepStrictEqual([gil.counted, gil.noPrice, gil.never, gil.noCost], [false, [], ['Oil'], ['Old Key']]);
// the key bought at 10:20 was never used, so no run pays for it
assert.deepStrictEqual(two.loose, [{time: '10:20:00', zone: '', name: 'Test Key', used: false}]);

// A long break makes two runs, a shorter one does not, and leaving the zone always does. Two enemies are not a run.
const at = (zone, ...times) => times.map(t => kill(t, zone));
assert.strictEqual(day(at('Field', '10:00:00', '10:01:00', '10:02:00', '10:11:00', '10:12:00', '10:13:00')).runs.length, 1);
assert.strictEqual(day(at('Field', '10:00:00', '10:01:00', '10:02:00', '10:13:00', '10:14:00', '10:15:00')).runs.length, 2);
assert.strictEqual(day([...at('Field', '10:00:00', '10:01:00', '10:02:00'), went('10:03:00', 'Town'), went('10:03:30', 'Field'), ...at('Field', '10:04:00', '10:05:00', '10:06:00')]).runs.length, 2);
assert.strictEqual(day(at('Field', '10:00:00', '10:01:00')).runs.length, 0);

// A key used in a zone without a run belongs to no run, and a later run doesn't get its cost
const visit = day([buys('09:00:00', 'Test Key', 10000), went('09:10:00', 'Field'), opens('09:12:00', 'Field', 'Test Key', 'Shell'), went('09:13:00', 'Cave'), ...at('Cave', '09:20:00', '09:21:00', '09:22:00'), opens('09:22:30', 'Cave', 'Test Key', 'Oil')]);
assert.deepStrictEqual(visit.loose, [{time: '09:12:00', zone: 'Field', name: 'Test Key', used: true}]);
assert.deepStrictEqual([visit.runs[0].used[0].paid, visit.runs[0].used[0].unknown, visit.runs[0].used[0].price.each], [0, 1, 10000]);

// What you got and used up again in the run costs nothing, and a fight you left ended before its line was written
const again = day([got('09:59:55', 'Field', '+9 Shell'), kill('10:00:00', 'Field'), got('10:00:05', 'Field', '+3 Shell'), kill('10:01:00', 'Field'), ['10:01:10', 'item', 'Field', 'Used up 5 Shell', '', '-5 Shell'], kill('10:02:00', 'Field'),
  ['10:03:00', 'fight', 'Field', 'Fought Test Crab in 5 s. You: 5 damage', '5', '']]);
assert.deepStrictEqual([again.runs[0].kills, again.runs[0].length, again.runs[0].items], [3, 160, [['Shell', 7]]]);
assert.deepStrictEqual(again.runs[0].used, []);

// An old diary file: no double attacks, help from others, and a line that was cut off
const old = farmRuns(diaryRows(['10:00:00\tkill\tField\tDefeated Test Crab in 3 s\t0\t', '10:01:00\tkill\tField\tDefeated with help: Test Crab in 1 min 2 s. You: 1 damage. It did 5 damage to you\t1\t',
  '10:02:00\tkill\tField\tDefeated Test Crab in 0 s. You: 1 damage, 1 of 1 hits, double attack 0 of 1\t1\t', '10:02:30\tkill\tFie'].join('\n')));
assert.deepStrictEqual([old.runs.length, old.runs[0].kills, old.runs[0].length, old.runs[0].fighting], [1, 3, 123, 63]);
assert.deepStrictEqual(day([]), {runs: [], loose: []});
console.log('The farming runs add up');
