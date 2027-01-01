// Tries how the Hunts page reads, finds and groups the NMs. tests/page.py runs it.
const fs = require('fs'), path = require('path'), assert = require('assert');
const html = fs.readFileSync(path.join(__dirname, '..', 'docs', 'index.html'), 'utf8');
const part = html.match(/\/\/ <hunts>[^\n]*\n([\s\S]*?)\/\/ <\/hunts>/);
assert(part, 'The reading of NMs is not between // <hunts> and // </hunts>');
const {HUNT_KINDS, readHunts, findHunts, groupHunts, huntSpan, huntFacts} =
  new Function(part[1] + '; return {HUNT_KINDS, readHunts, findHunts, groupHunts, huntSpan, huntFacts};')();

const zones = readHunts(`@103|Valkurm Dunes|Zulkheim|Original areas
Valkurm Emperor|holder|17199438|E/F-8/9|60-60|Damselfly|1A2 1A3|||Empress Hairpin
Hippomaritimus|own|17199566||60-90||||s|Channeling Robe
@130|Ru'Aun Gardens|Tu'Lia|Rise of the Zilart
Genbu|item|17309980|F-7|||| Gem of the North||Genbu's Kabuto
@20|Somewhere||Original areas
Mystery||||||||o|
`);
const names = list => list.flatMap(z => z.nms.map(m => m.name)).join(', ');

assert.equal(zones.length, 3);
assert.deepEqual(zones.map(z => z.zone), [103, 130, 20]);
const [emperor, hippo] = zones[0].nms, genbu = zones[1].nms[0], mystery = zones[2].nms[0];
assert.equal(emperor.key, '103/Valkurm Emperor');
assert.deepEqual(emperor.holders, ['1A2', '1A3']);
assert(hippo.shared && !hippo.ours && mystery.ours);
assert.equal(mystery.kind, 'unknown');
for (const m of zones.flatMap(z => z.nms)) assert(HUNT_KINDS[m.kind], m.kind);

// a word for an NM shows that one, a word for a zone, region or expansion shows all of it
assert.equal(names(findHunts(zones, 'emperor', '')), 'Valkurm Emperor');
assert.equal(names(findHunts(zones, 'valkurm', '')), 'Valkurm Emperor, Hippomaritimus');
assert.equal(names(findHunts(zones, ' ZULKHEIM ', '')), 'Valkurm Emperor, Hippomaritimus');
assert.equal(names(findHunts(zones, 'zilart', '')), 'Genbu');
assert.equal(names(findHunts(zones, 'ruaun', '')), 'Genbu'); // without the apostrophe too
assert.equal(names(findHunts(zones, '', 'own')), 'Hippomaritimus');
assert.equal(names(findHunts(zones, 'valkurm', 'holder')), 'Valkurm Emperor');
assert.deepEqual(findHunts(zones, 'nothing like it', ''), []);
assert.equal(names(findHunts(zones, '', '')), names(zones));

const groups = groupHunts(zones);
assert.deepEqual(groups.map(x => x[0]), ['Original areas', 'Rise of the Zilart']);
assert.deepEqual(groups[0][1].map(x => x[0]), ['Zulkheim', '']); // one without a region sits right under its expansion

assert.equal(huntSpan(17, 20), '17 to 20 minutes');
assert.equal(huntSpan(60, 60), '60 minutes');
assert.equal(huntSpan(60, 180), '1 to 3 hours');
assert.equal(huntSpan(1260, 1440), '21 to 24 hours');
assert.equal(huntSpan(4320, 7200), '3 to 5 days');

// where nobody knows it, it says so and never makes up a time
assert.deepEqual(huntFacts(mystery), ['Where: not known', 'How it appears: not known', 'Drops: not known']);
assert(huntFacts(emperor).includes('Placeholder: Damselfly (1A2, 1A3)'));
assert(huntFacts(emperor).includes('Comes again: not in the first 60 minutes after it died'));
assert(huntFacts(hippo).includes('Comes back about 60 to 90 minutes after it dies, but it has no timer'));
assert(huntFacts({...emperor, ids: ['1', '2']}).some(x => x.endsWith('There are several, so it has no timer')));
assert(huntFacts({...emperor, from: 18, till: 18, about: true}).includes('Comes again: about 18 minutes after it died, some players say. It has no timer'));
assert(huntFacts(hippo).some(x => x.startsWith('It shares its place')));
assert(huntFacts({...hippo, from: 0, till: NaN}).includes('Comes back: time not known'));
assert(huntFacts({...emperor, holder: '', holders: [], from: 0}).includes('Placeholder: not known which'));
console.log('The Hunts page reads, finds and groups right');
