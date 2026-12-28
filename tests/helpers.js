// Tries the switches that the Abilities and Healing pages share. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/\/\/ <helpers>[^\n]*\n([\s\S]*?)\/\/ <\/helpers>/);
assert(part, 'The shared switches are not between // <helpers> and // </helpers>');
const {healingUses, switchHelper} = new Function(part[1] + '; return {healingUses, switchHelper};')();
const shown = ['Afflatus Solace', 'Divine Caress', 'Light Arts'];

let h = {on: true, list: ['Divine Caress', 'Light Arts']}, own = [{name: 'Divine Caress', on: true}, {name: 'Asylum', on: true}];
assert(healingUses(h, 'Light Arts') && !healingUses(h, 'Afflatus Solace'));
switchHelper(h, own, 'Afflatus Solace', true, shown);
assert.deepStrictEqual(h.list, ['Afflatus Solace', 'Divine Caress', 'Light Arts']);
switchHelper(h, own, 'Divine Caress', false, shown);
assert(!healingUses(h, 'Divine Caress'), 'Off has to be off for healing');
assert.deepStrictEqual(own.map(a => a.on), [false, true], 'Off has to stop it being used by itself too, and leave the others');

h = {on: false, list: ['Light Arts', 'Sublimation']};
assert(!healingUses(h, 'Light Arts'), 'Nothing is used while that part of healing is off');
switchHelper(h, [], 'Afflatus Solace', true, shown);
assert.deepStrictEqual(h, {on: true, list: ['Afflatus Solace', 'Sublimation']}, 'Only the one you switched on may come on for your jobs');
console.log('The shared ability switches do what they should');
