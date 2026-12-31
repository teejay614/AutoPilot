// Tries the sums behind the Currencies page on made-up days. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/\/\/ <money>[^\n]*\n([\s\S]*?)\/\/ <\/money>/);
assert(part, 'The sums of the currencies are not between // <money> and // </money>');
const {dayNumber, dayDate, changeIn, everyDay, quietTimes, moneyBars, lastEarned} = new Function(part[1] + '; return {dayNumber, dayDate, changeIn, everyDay, quietTimes, moneyBars, lastEarned};')();

// 1000 to start with on 1 March, 500 earned on the 3rd, 200 spent and 50 earned on the 20th, over a month's end
const days = [['2026-03-01', 1000, 0, 0], ['2026-03-03', 1500, 500, 0], ['2026-03-20', 1350, 50, 200]], on = date => dayNumber(date);
assert.strictEqual(dayDate(on('2026-03-01') - 1), '2026-02-28');
assert.deepStrictEqual([1, 7, 30].map(n => changeIn(days, on('2026-03-20'), n)), [-150, -150, 350]);
assert.deepStrictEqual([1, 7, 30].map(n => changeIn(days, on('2026-03-29'), n)), [0, 0, 350]);
assert.strictEqual(changeIn([['2026-03-01', 1000, 300, 0]], on('2026-03-01'), 30), 300, 'only the first day');
assert.strictEqual(lastEarned(days), on('2026-03-20')); assert.strictEqual(lastEarned(days.slice(0, 1)), null);

// Every day has its place, and none from before it counted
const all = everyDay(days, on('2026-03-29'), 0);
assert.deepStrictEqual([all.length, all[0].had, all[1].had, all[2].had, all[2].earned, all.at(-1).had], [29, 1000, 1000, 1500, 500, 1350]);
assert.strictEqual(everyDay(days, on('2026-03-29'), 90).length, 29);
const week = everyDay(days, on('2026-03-29'), 7);
assert.deepStrictEqual([week.length, week[0].had, week[0].earned], [7, 1350, 0]);
assert.strictEqual(everyDay(days.slice(0, 1), on('2026-02-28'), 30).length, 1, 'a clock that was put back');

// The weeks without any: the 4th to the 19th and the 21st to the 29th. Two days at the start are too short.
assert.deepStrictEqual(quietTimes(all).map(q => [dayDate(q.from), dayDate(q.to)]), [['2026-03-04', '2026-03-19'], ['2026-03-21', '2026-03-29']]);
assert.deepStrictEqual(quietTimes([]), []);

// A bar a day, or a week when there are many. Nothing gets lost.
assert.strictEqual(moneyBars(all).length, 29);
const weeks = moneyBars(all, 10);
assert.strictEqual(weeks.length, 5); assert.strictEqual(weeks.at(-1).to, on('2026-03-29')); assert.strictEqual(weeks[0].from, on('2026-03-01'));
assert.deepStrictEqual([weeks.reduce((n, b) => n + b.earned, 0), weeks.reduce((n, b) => n + b.spent, 0), weeks.at(-1).had], [550, 200, 1350]);
console.log('The sums of the Currencies page are fine');
