// Tries the Release notes page with its real history: the order, the pages and the search. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const docs = path.join(__dirname, '..', 'docs'), html = fs.readFileSync(path.join(docs, 'index.html'), 'utf8');
const part = html.match(/\/\/ <notes>[^\n]*\n([\s\S]*?)\/\/ <\/notes>/);
assert(part, 'The Release notes are not between // <notes> and // </notes>');
const {allVersions, findNotes, notesPage, newer} = new Function(part[1] + '; return {allVersions, findNotes, notesPage, newer};')();
const HISTORY = new Function(fs.readFileSync(path.join(docs, 'history.js'), 'utf8') + '; return HISTORY;')();

assert(newer('0.10', '0.9') && newer('0.14.1', '0.14.0') && newer('1.0.0', '0.99.9') && !newer('0.13', '0.13.0') && !newer('0.9', '0.10'));

// The page can be a little newer than the history, or the other way around.
const all = allVersions([{version: '99.0.0', items: ['Brand new.']}, {version: '0.13', items: ['Double']}], HISTORY);
assert.strictEqual(all.length, HISTORY.length + 1);
assert.deepStrictEqual(all[0], {version: '99.0.0', items: ['Brand new.'], prs: []});
assert.strictEqual(all.filter(v => v.version === '0.13').length, 1);
assert(all.every((v, i) => !i || newer(all[i - 1].version, v.version)), 'Newest first');

const versions = typed => findNotes(all, typed).map(v => v.version);
assert.strictEqual(findNotes(all, '  ').length, all.length, 'Nothing typed shows them all');
assert.deepStrictEqual(versions('v0.45.0'), ['0.45.0']);
assert(versions('0.19').length > 3 && versions('0.19').every(v => v.startsWith('0.19')), 'The start of a number finds all of them');
assert.deepStrictEqual(versions('#292'), ['0.45.0'], 'A pull request is found by its number');
const found = findNotes(all, 'COMMANDS page');
assert(found.some(v => v.version === '0.45.0') && found.every(v => v.items.length + v.prs.length), 'Words are found in the notes');
assert(found.every(v => [...v.items, ...v.prs.map(p => p[1])].every(line => /commands/i.test(line) && /page/i.test(line))), 'Only the lines that fit are left');
assert.deepStrictEqual(versions('zzzz'), []);

const twelve = Array.from({length: 12}, (_, i) => i);
assert.deepStrictEqual(notesPage(twelve, 0, 5), {at: 0, pages: 3, list: [0, 1, 2, 3, 4]});
assert.deepStrictEqual(notesPage(twelve, 9, 5), {at: 2, pages: 3, list: [10, 11]}, 'It stops at the last page');
assert.deepStrictEqual(notesPage([], 3, 5), {at: 0, pages: 1, list: []});
console.log('The Release notes find what they should');
