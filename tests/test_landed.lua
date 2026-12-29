-- What happens in battle (lib/landed.lua): what it makes of how your spells and weaponskills went.
start_addon()
local v = game.player.vitals
local mob
local function begin(main, sub, spells)
    become(main, sub)
    game.party.p1, game.mobs[BUDDY] = nil, nil
    add_friend('p1', BUDDY, 'Buddy')
    fire('zone change', 291, 291) -- forget the last fight
    mob = add_mob({id = 5000, name = 'Test Crab'})
    v.mp, v.mpp, v.tp = 1000, 100, 0
    health(nil, 100)
    knows(spells)
    ap('on')
    for _, x in ipairs({'cure', 'status', 'raise', 'buff', 'burst', 'debuff', 'react', 'dispel', 'helper'}) do ap(x .. ' off') end
    play(7)
    clear()
end
local function log() return select(2, browse('GET', '/state')) end
local function says(text) check(log():find(text, 1, true), 'it does not say: ' .. text) end
local function effects(buffs) -- what Buddy has on them, packet 0x076
    local low = {}
    for i = 1, 32 do low[i] = string.char(buffs[i] or 255) end
    local out = string.char(0x76, 0, 0, 0) .. bytes(BUDDY, 4) .. bytes(BUDDY, 4) .. ('\0'):rep(8) .. table.concat(low)
    fire('incoming chunk', 0x076, out .. ('\0'):rep(0xF4 - #out), '', false)
end

test('a magic burst is told apart from a spell that came too late', function()
    for message, text in pairs({[252] = 'Magic burst: Thunder IV, 1234', [2] = 'Thunder IV did not burst'}) do
        begin('BLM', 'WAR', {'Thunder IV'})
        fight(mob)
        ap('burst on')
        ap('burst thunder on')
        end_ws(BUDDY, 'Upheaval', mob.id)
        play(4)
        end_ws(BUDDY, "Ukko's Fury", mob.id, {has_add_effect = true, add_effect_message = 288, add_effect_param = 500})
        check(wait_for('"Thunder IV"', 4), 'no burst')
        begin_cast(ME, 'Thunder IV', mob.id)
        play(1)
        end_cast(ME, 'Thunder IV', mob.id, message, 1234)
        play(0.3)
        says(text)
    end
end)

test('an enemy that is immune to Stun is not stunned again', function()
    begin('BLM', 'WAR', {'Stun'})
    ap('react on')
    ap('react stun big scissors')
    fight(mob)
    play(1)
    local function uses() act(mob.id, 7, 24931, ME, {message = 43, param = id_of('monster_abilities', 'Big Scissors')}) end
    uses()
    check(wait_for('"Stun"', 1), 'no Stun')
    begin_cast(ME, 'Stun', mob.id)
    play(0.5)
    end_cast(ME, 'Stun', mob.id, 655, 10)
    play(0.3)
    says("Test Crab can't be stunned, leaving it out")
    play(60)
    uses()
    same(wait_for('"Stun"', 2), nil, 'Stun again')
    ap('react remove big scissors')
end)

test('a status effect that a spell took off is done, and one it did not help waits', function()
    for message, again in pairs({[83] = true, [75] = false}) do
        begin('WHM', 'NIN', {'Paralyna'})
        ap('status on')
        effects({4})
        check(wait_for('"Paralyna"', 3), 'no Paralyna')
        begin_cast(ME, 'Paralyna', BUDDY)
        play(1)
        end_cast(ME, 'Paralyna', BUDDY, message, 4)
        effects({})
        play(3)
        same(wait_for('"Paralyna"', 2), nil, 'Paralyna when nothing is on')
        effects({4}) -- it is back
        same(wait_for('"Paralyna"', 3) ~= nil, again, 'Paralyna again after message ' .. message)
    end
    effects({})
end)

test('a spell that was interrupted is cast again', function()
    begin('WHM', 'NIN', {'Cure IV'})
    ap('cure on')
    health(game.party.p1, 40)
    check(wait_for('"Cure IV"', 3), 'no cure')
    begin_cast(ME, 'Cure IV', BUDDY)
    play(1)
    act(ME, 8, 28787, BUDDY, {message = 0, param = 0})
    play(0.3)
    says('Cure IV was interrupted')
    check(wait_for('"Cure IV"', 5), 'no other try')
end)

test('a link the game does not make twice is not tried again', function()
    begin('WAR', 'SAM', {})
    wear('main', 'Bravura')
    fight(mob)
    ap('ws off')
    play(1)
    for _ = 1, 2 do
        end_ws(ME, 'Upheaval', mob.id)
        play(5)
        end_ws(ME, "Ukko's Fury", mob.id)
        play(12)
    end
    says('No Light from')
    says('never links here')
    ap('ws on')
end)

test('a waltz that lands shows how much it heals', function()
    begin('DNC', 'WAR', {})
    ap('waltz off')
    game.abilities = ids_of('job_abilities', {'Curing Waltz III'})
    v.tp = 3000
    ap('waltz on')
    health(game.party.p1, 40)
    local waltz = check(wait_for('Waltz.*<p1>', 4), 'no waltz'):match('"(.-)"')
    local magic = require('lib/magic')
    check(magic.heal.tried, 'it is not waiting for it')
    act(ME, 14, id_of('job_abilities', waltz), BUDDY, {message = 306, param = 300})
    same(magic.heal.tried, nil, 'still waiting for it')
    ap('waltz off')
end)

test('a Dispel that takes nothing off is not cast again', function()
    begin('RDM', 'BLM', {'Dispel'})
    ap('dispel on')
    fight(mob)
    act(mob.id, 11, id_of('monster_abilities', 'Scissor Guard'), mob.id, {message = 186, param = 93})
    check(wait_for('"Dispel"', 5), 'no Dispel')
    begin_cast(ME, 'Dispel', mob.id)
    play(1)
    end_cast(ME, 'Dispel', mob.id, 75, 0)
    same(wait_for('"Dispel"', 20), nil, 'Dispel again')
end)

local function main_box() for _, b in pairs(boxes) do if b.shown ~= false and b.text and b.text:find('AutoPilot ', 1, true) then return (b.text:gsub('\\cs%b()', ''):gsub('\\cr', '')) end end end
local function box_line() return main_box():match('\n([^\n]*)') end

test('the box has one line for what you are doing, by name, without the time or what came before', function()
    begin('WAR', 'SAM', {})
    fight(mob)
    end_ws(ME, 'Upheaval', mob.id)
    play(0.5)
    same(box_line(), 'Using Upheaval', 'just after the weaponskill')
    check(not main_box():find('Last', 1, true) and not main_box():find('%d:%d%d'), 'it still says what was last: ' .. main_box())
    play(4)
    check(not box_line():find('Upheaval', 1, true), 'it still says so when it is over')
end)

test('the box names a Jump and an ability you use by hand, not a weaponskill or what came before', function()
    begin('DRG', 'SAM', {})
    fight(mob)
    act(ME, 3, id_of('job_abilities', 'Jump'), mob.id, {message = 110, param = 500})
    play(0.3)
    same(box_line(), 'Using Jump')
    play(4)
    act(ME, 6, id_of('job_abilities', 'Hasso'), ME, {message = 100, param = 0})
    play(0.3)
    same(box_line(), 'Using Hasso')
end)

test('the box keeps the name of a spell until you can do the next thing', function()
    begin('WHM', 'BLM', {'Cure IV'})
    begin_cast(ME, 'Cure IV', BUDDY)
    play(0.5)
    same(box_line(), 'Casting Cure IV', 'while it is cast')
    end_cast(ME, 'Cure IV', BUDDY, 7, 400)
    play(0.5)
    same(box_line(), 'Casting Cure IV', 'just after')
end)

test('the box names the waltz you use now, not a stronger one from before', function()
    begin('DNC', 'WAR', {})
    act(ME, 6, id_of('job_abilities', 'Curing Waltz III'), BUDDY, {message = 306, param = 500})
    play(0.3)
    same(box_line(), 'Using Curing Waltz III')
    play(20)
    act(ME, 6, id_of('job_abilities', 'Curing Waltz'), ME, {message = 306, param = 100})
    play(0.3)
    same(box_line(), 'Using Curing Waltz')
end)
