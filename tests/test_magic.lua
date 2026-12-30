-- Magic on enemies, stuns and turning away, and what the boxes on the screen say about them.
start_addon()
local v = game.player.vitals
local mob
local NUKES = {'Stone', 'Water', 'Aero', 'Fire', 'Blizzard', 'Thunder', 'Fire IV', 'Blizzard IV', 'Thunder IV', 'Stone IV', 'Water IV', 'Aero IV'}

local function begin(spells)
    become('BLM', 'WAR')
    wear('main', 'Ash Staff')
    game.party.p1, game.mobs[BUDDY] = nil, nil
    add_friend('p1', BUDDY, 'Buddy')
    fire('zone change', 291, 291) -- forget the last fight
    mob = add_mob({id = 5000, name = 'Test Crab'})
    v.mp, v.mpp, v.tp = 1000, 100, 0
    knows(spells or {})
    ap('on')
    for _, x in ipairs({'burst', 'debuff', 'react', 'dispel', 'helper'}) do ap(x .. ' off') end
    fight(mob)
    play(7)
    clear()
end
local function uses(move) act(mob.id, 7, 24931, ME, {message = 43, param = id_of('monster_abilities', move)}) end
local function on_screen(text) for _, b in pairs(boxes) do if b.shown ~= false and b.text and b.text:find(text) then return true end end return false end
-- A line of the battle log that isn't part of an action, packet 0x029.
local function battle_message(actor, target, message, param)
    fire('incoming chunk', 0x029, bytes(0x29, 4) .. bytes(actor, 4) .. bytes(target, 4) .. bytes(param or 0, 4) .. bytes(0, 4) .. bytes(1, 2) .. bytes(1, 2) .. bytes(message, 2) .. bytes(0, 2), '', false)
end

test('a magic burst: the right element, and only after a skillchain', function()
    begin(NUKES)
    ap('burst on')
    ap('burst thunder on')
    ap('burst blizzard on')
    same(wait_for('^/ma', 3), nil, 'without a skillchain')
    end_ws(BUDDY, 'Upheaval', mob.id)
    play(4)
    end_ws(BUDDY, "Ukko's Fury", mob.id, {has_add_effect = true, add_effect_message = 288, add_effect_param = 500})
    same(wait_for('^/ma', 3), '/ma "Thunder IV" <t>', 'on Light')
end)

test('no burst with an element that does not fit', function()
    begin(NUKES)
    ap('burst on')
    ap('burst thunder on')
    ap('burst blizzard off')
    end_ws(BUDDY, 'Steel Cyclone', mob.id, {has_add_effect = true, add_effect_message = 289, add_effect_param = 500})
    same(wait_for('^/ma "Thunder', 5), nil, 'Thunder on Darkness')
end)

test('each burst has its own settings: one element only, or the best of all', function()
    local json = require('lib/json')
    for mode, wanted in pairs({only = 'Fire IV', any = ' IV'}) do
        begin(NUKES)
        local mine = json.decode(select(2, browse('GET', '/profile')))
        mine.magic.burst.on = true
        for _, b in ipairs(mine.magic.burst.each) do b.mode, b.element, b.type, b.tier, b.delay = mode, 'Fire', 'nuke', 0, 0 end
        browse('POST', '/profile', json.encode(mine))
        end_ws(BUDDY, 'Upheaval', mob.id)
        play(4)
        end_ws(BUDDY, "Ukko's Fury", mob.id, {has_add_effect = true, add_effect_message = 288, add_effect_param = 500})
        local spell = check(wait_for('^/ma', 3), 'no burst with ' .. mode)
        check(spell:find(wanted), mode .. ': ' .. spell)
    end
end)

test('debuffs: one that is missing, then not again while it is on', function()
    begin({'Blind'})
    ap('debuff blind on')
    ap('debuff on')
    same(wait_for('"Blind"', 8), '/ma "Blind" <t>', 'typed')
    begin_cast(ME, 'Blind', mob.id)
    play(2.5)
    end_cast(ME, 'Blind', mob.id, 236, 5)
    same(wait_for('"Blind"', 10), nil, 'Blind again')
end)

test('debuffs: high before normal, whatever the list says, and a step can be off', function()
    begin({'Blind', 'Bio'})
    for _, x in ipairs({'normal blind', 'high bio', 'first blind', 'on'}) do ap('debuff ' .. x) end
    same(wait_for('^/ma', 8), '/ma "Bio" <t>', 'first')
    begin({'Blind', 'Bio'})
    ap('debuff high off')
    ap('debuff on')
    same(wait_for('^/ma', 8), '/ma "Blind" <t>', 'with high off')
    ap('debuff high on')
end)

test('debuffs: they start in the groups Silmaril has them in, and old orders get the steps', function()
    local profiles = require('lib/profile')
    local at = {}
    for _, x in ipairs(profiles.magic({}).debuffs.list) do at[x.name] = x.level end
    for name, level in pairs({Slow = 'high', Dia = 'high', Frazzle = 'normal', Poison = 'low', Burn = 'low'}) do same(at[name], level, name) end
    local order = table.concat(profiles.priority({order = {'cures', 'debuffs', 'buffs', 'weaponskills'}}).order, ' ')
    check(order:find('debuffs_high debuffs debuffs_low', 1, true), order)
end)

test('debuffs: not on an enemy that is immune', function()
    begin({'Blind'})
    ap('debuff blind on')
    ap('debuff on')
    check(wait_for('"Blind"', 8), 'no Blind')
    begin_cast(ME, 'Blind', mob.id)
    play(2.5)
    end_cast(ME, 'Blind', mob.id, 655, 5)
    same(wait_for('"Blind"', 90), nil, 'Blind again')
end)

test('it stuns a move on your list at once, and no other', function()
    begin({'Stun'})
    ap('react on')
    ap('react stun Bubble Shower')
    uses('Big Scissors')
    same(wait_for('.', 2), nil, 'for another move')
    uses('Bubble Shower')
    same(wait_for('.', 1), '/ma "Stun" <t>', 'typed')
end)

test('a paralyzed stun is tried again right away', function()
    begin({'Stun'})
    ap('react on')
    ap('react stun Bubble Shower')
    uses('Bubble Shower')
    check(wait_for('Stun', 1), 'no Stun')
    battle_message(ME, ME, 29)
    check(wait_for('Stun', 2), 'no second Stun')
end)

test('it turns away from a move, and back when it is over', function()
    begin()
    ap('react on')
    ap('react turn Big Scissors')
    uses('Big Scissors')
    play(0.5)
    check(#turns > 0, 'it does not turn')
    check(math.abs(math.abs(turns[1]) - math.pi) < 0.1, 'it turns to ' .. tostring(turns[1]) .. ', with the enemy at 0')
    clear()
    game.mobs[ME].heading = math.pi
    act(mob.id, 11, id_of('monster_abilities', 'Big Scissors'), ME, {message = 185, param = 10})
    play(4)
    check(#turns > 0 and math.abs(turns[1]) < 0.1, 'it does not turn back')
    game.mobs[ME].heading = 0
end)

test('the boxes: debuffs on your target, and what it is doing', function()
    begin()
    ap('overlay foe on')
    ap('overlay moves on')
    end_cast(BUDDY, 'Slow', mob.id, 236, 13)
    play(1)
    check(on_screen('Slow'), 'Slow is not in a box')
    uses('Bubble Shower')
    play(0.5)
    check(on_screen('Bubble Shower'), 'the move is not in a box')
    local track = require('lib/track')
    same(#track.foe(mob.id, game.clock), 1, 'debuffs')
    battle_message(ME, mob.id, 6) -- it dies
    same(#track.foe(mob.id, game.clock), 0, 'debuffs on a dead enemy')
end)

test('the last move stays in the box until the next one, with what it does', function()
    local track, notes = require('lib/track'), require('lib/movenotes')
    track.clear()
    same(select(1, browse('POST', '/movenotes', '{"family":"Crab","moves":[{"name":"Bubble Shower","note":"Water damage, area"}]}')), 200, 'the notes are taken')
    uses('Bubble Shower')
    play(1)
    check(on_screen('Water damage, area'), 'no words under the move')
    play(60)
    check(on_screen('Bubble Shower'), 'the move is gone after a minute')
    check(on_screen('Water damage, area'), 'the words are gone after a minute')
    same(#track.moves(game.clock), 0, 'for Reactions it is over')
    uses('Big Scissors')
    play(1)
    check(on_screen('Big Scissors') and not on_screen('Bubble Shower'), 'the next one does not take its place')
    notes.forget()
    same(notes.of('Test Crab', 'Bubble Shower'), 'Water damage, area', 'after a restart')
    same(notes.of('Other Thing', 'Bubble Shower'), 'Water damage, area', 'from another family')
    battle_message(ME, mob.id, 6) -- it dies
    play(1)
    check(not on_screen('Big Scissors'), 'a dead enemy is still in the box')
    same(select(1, browse('POST', '/movenotes', '{"family":"Crab"}')), 400, 'nothing in it')
    same(notes.of('Test Crab', 'Bubble Shower'), 'Water damage, area', 'kept')
end)

test('moves that are not on the page of their family have words of their own', function()
    local notes = require('lib/movenotes')
    same(notes.line('Sextuple Razool Ja', 'Ward Breach'), 'Takes Shell off', 'Ward Breach')
    check(notes.line('Sextuple Razool Ja', 'Hurl Anathema'):find('Mute'), 'Hurl Anathema')
    same(notes.line('Sextuple Razool Ja', 'Shield Breach'), nil, 'nobody knows this one')
end)

test('moves it has seen are remembered for the page', function()
    check(read_file(windower.addon_path .. 'data/moves.tsv'):find('Test Crab\tBubble Shower\tmove'), 'the move is not in the file')
    check(select(2, browse('GET', '/state')):find('Bubble Shower'), 'the page does not get it')
end)

test('a stronger Dia takes the place of a weaker one, and not the other way round', function()
    local track, res = require('lib/track'), require('resources')
    local function who(id) return {name = id == 1 and 'Tester' or 'Test Crab', enemy = id ~= 1, me = id == 1} end
    local function dia(name, at) track.action({actor_id = 1, category = 4, param = id_of('spells', name), targets = {{id = 7, actions = {{message = 2, param = 10}}}}}, at, res, who) end
    dia('Dia', 10)
    dia('Dia II', 11)
    same(track.foe(7, 12)[1].name, 'Dia II', 'after Dia II')
    dia('Dia', 13)
    same(track.foe(7, 14)[1].name, 'Dia II', 'after Dia again')
    same(#track.foe(7, 14), 1, 'debuffs')
end)

test('Absorb goes on the enemy, and not again while you have its buff', function()
    begin()
    become('DRK', 'SAM')
    ap('on') -- changing jobs switches it off
    knows({'Absorb-STR'})
    ap('buff absorb-str on')
    ap('buff on')
    same(wait_for('Absorb', 5), nil, 'without an enemy')
    fight(mob)
    same(wait_for('Absorb', 10), '/ma "Absorb-STR" <t>', 'typed')
    begin_cast(ME, 'Absorb-STR', mob.id)
    play(1)
    end_cast(ME, 'Absorb-STR', mob.id, 329, 20)
    game.player.buffs = {119}
    clear()
    same(wait_for('Absorb', 80), nil, 'with the buff up')
    game.player.buffs = {}
    same(wait_for('Absorb', 10), '/ma "Absorb-STR" <t>', 'after it wore off')
end)

test('Absorb: a resisted one is tried again, and one that shows no buff waits a minute', function()
    begin()
    become('DRK', 'SAM')
    ap('on') -- changing jobs switches it off
    knows({'Absorb-ACC'})
    ap('buff absorb-acc on')
    ap('buff on')
    fight(mob)
    check(wait_for('Absorb', 10), 'no Absorb-ACC')
    begin_cast(ME, 'Absorb-ACC', mob.id)
    play(1)
    end_cast(ME, 'Absorb-ACC', mob.id, 85)
    clear()
    check(wait_for('Absorb', 15), 'not again after it was resisted')
    begin_cast(ME, 'Absorb-ACC', mob.id)
    play(1)
    end_cast(ME, 'Absorb-ACC', mob.id, 533, 20)
    clear()
    same(wait_for('Absorb', 40), nil, 'again too soon')
end)

-- The fight is over, and the enemy is nobody's any more. While it is still yours, you count as fighting.
local function fight_over()
    stop_fighting()
    mob.claim_id, mob.status = 0, 0
end
-- A WHM out of combat who keeps Blink up. word: the command for when, like 'rest'.
local function blinks(word)
    begin()
    become('WHM', 'SCH')
    fight_over()
    game.player.buffs = {}
    ap('on') -- changing jobs switches it off
    knows({'Blink'})
    ap('buff off')
    for _, x in ipairs({'accession blink off', 'blink on', 'fight blink off', 'rest blink off'}) do ap('buff ' .. x) end
    if word then ap('buff ' .. word .. ' blink on') end
    ap('buff on')
    clear()
end
local function blink_lands()
    begin_cast(ME, 'Blink', ME)
    play(1)
    end_cast(ME, 'Blink', ME, 230, 36)
    game.player.buffs = {36}
    clear()
end

test('a buff only while not fighting: before the fight, not in it, and again after it', function()
    blinks('rest')
    same(wait_for('"Blink"', 10), '/ma "Blink" <me>', 'before the fight')
    blink_lands()
    same(wait_for('"Blink"', 10), nil, 'while it is on')
    fight(mob)
    play(2)
    game.player.buffs = {} -- the enemy strips it
    clear()
    same(wait_for('"Blink"', 80), nil, 'in the fight')
    fight_over()
    same(wait_for('"Blink"', 80), '/ma "Blink" <me>', 'after the fight')
    game.player.buffs = {}
end)

test('a buff with neither choice is cast in a fight too, as before', function()
    blinks()
    fight(mob)
    same(wait_for('"Blink"', 10), '/ma "Blink" <me>', 'in the fight')
end)

test('only while fighting and only while not fighting: one switches the other off, and both are saved', function()
    local json, profiles = require('lib/json'), require('lib/profile')
    local function blink()
        for _, x in ipairs(json.decode(select(2, browse('GET', '/profile'))).magic.buffs.list) do if x.name == 'Blink' then return x end end
    end
    blinks()
    ap('buff rest blink on')
    same(blink().rest, true, 'rest')
    check(said('Blink low out of fights'), 'the chat does not say it')
    ap('buff fight blink on')
    same(blink().fight, true, 'fight, once it is on')
    same(blink().rest, nil, 'rest, once fight is on')
    ap('buff rest blink on')
    same(blink().rest, true, 'rest, once it is on')
    same(blink().fight, nil, 'fight, once rest is on')
    ap('buff rest blink off')
    same(blink().rest, nil, 'rest, once it is off')
    same(blink().fight, nil, 'fight, once rest is off')
    local both = profiles.magic({buffs = {list = {{name = 'Blink', on = true, fight = true, rest = true}}}}).buffs.list[1]
    same(both.fight, true, 'fight, with both in the file')
    same(both.rest, nil, 'rest, with both in the file')
end)

test('a buff that needs an enemy can not be for outside fights', function()
    begin()
    become('DRK', 'SAM')
    ap('buff rest absorb-str on')
    check(said('needs an enemy'), 'it does not say why')
end)

test('Drain for extra HP: the weaker one when the stronger is not ready', function()
    begin()
    become('DRK', 'SAM')
    ap('on') -- changing jobs switches it off
    knows({'Drain II', 'Drain III'})
    game.spell_recasts[id_of('spells', 'Drain III')] = 6000
    ap('buff drain on')
    ap('buff on')
    fight(mob)
    same(wait_for('Drain', 10), '/ma "Drain II" <t>', 'typed')
end)

test('a hit wakes a sleeping enemy: it leaves the box, and debuffs go on again', function()
    begin({'Blind'})
    mob.name = 'Sleepy Crab' -- the Test Crab is immune to Blind, since a test above
    ap('debuff blind on')
    local track = require('lib/track')
    end_cast(BUDDY, 'Horde Lullaby', mob.id, 236, 2)
    ap('debuff on')
    play(0.5)
    same(#track.foe(mob.id, game.clock), 1, 'debuffs while it sleeps')
    same(wait_for('"Blind"', 4), nil, 'Blind on a sleeping enemy')
    act(BUDDY, 1, 0, mob.id, {message = 1, param = 150}) -- Buddy hits it
    play(0.5)
    same(#track.foe(mob.id, game.clock), 0, 'debuffs once it is awake')
    same(wait_for('"Blind"', 8), '/ma "Blind" <t>', 'Blind once it is awake')
end)

test('the debuff log: a debuff that lands, one a hit ends, one that wears off, and resists', function()
    local path = windower.addon_path .. 'data/debuffs.tsv'
    begin()
    os.remove(path)
    ap('log on')
    end_cast(BUDDY, 'Horde Lullaby', mob.id, 236, 2)
    act(BUDDY, 1, 0, mob.id, {message = 1, param = 150})
    end_cast(ME, 'Blind', mob.id, 236, 5)
    play(1)
    battle_message(mob.id, mob.id, 206, 5) -- "The Test Crab's Blindness effect wears off"
    end_cast(BUDDY, 'Slow', mob.id, 85) -- "Test Crab resists the spell"
    end_cast(ME, 'Paralyze', mob.id, 656) -- "completely resists"
    end_cast(ME, 'Haste', ME, 230, 33) -- not on an enemy, so not in it
    play(0.5)
    local text = read_file(path) or ''
    check(text:find('\tresisted\tTest Crab\t%d+\tSlow\tSlow\tBuddy\t0\t\t\t'), 'no line for the resisted Slow: ' .. text)
    check(text:find('\tcompletely resisted\tTest Crab\t%d+\tParalyze\tParalyze\t[^\t]+\t1\t'), 'no line for the complete resist')
    check(not text:find('Haste'), 'Haste is in it')
    check(text:find('\tlanded\tTest Crab\t'), 'no line for one that landed')
    check(text:find('\twoken\tTest Crab\t'), 'no line for waking it up')
    check(text:find('\twore off\tTest Crab\t%d+\tBlind\tBlind\t'), 'no line for Blind wearing off')
end)

test("someone else's debuff: its time is a guess, and it goes when the time is up, as the game won't say it wore off", function()
    local path = windower.addon_path .. 'data/debuffs.tsv'
    local track, view = require('lib/track'), require('lib/view')
    begin()
    os.remove(path)
    ap('log on')
    end_cast(BUDDY, 'Flash', mob.id, 236, 156) -- Flash lasts 12 seconds
    play(1)
    local list = track.foe(mob.id, game.clock)
    same(#list, 1, 'in the box')
    check((view.foe({name = mob.name, hpp = 100, list = list}) or ''):find('~1[01]'), 'no ~ before the time of a guess')
    play(12)
    same(#track.foe(mob.id, game.clock), 0, 'still in the box once its time is up')
    local text = read_file(path) or ''
    check(text:find('\tran out\tTest Crab\t%d+\tFlash\tFlash\tBuddy\t0\t12\t1[23]%.%d\t'), 'no line for it running out: ' .. text)
    battle_message(mob.id, mob.id, 6, 0) -- it dies later on
    play(0.5)
    check(not read_file(path):find('\tdied\t'), 'a line for it dying, long after it ran out')
end)
