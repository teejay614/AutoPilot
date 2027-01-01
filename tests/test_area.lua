-- Area weaponskills: one that hits them all when several enemies are on you, and never one that wakes or pulls something.
start_addon()
local json = require('lib/json')
local v = game.player.vitals
local mob
local FELL, UPHEAVAL = '/ws "Fell Cleave" <t>', '/ws "Upheaval" <t>'

-- Enemies 5000 to 5000 + n - 1, all on you. The first one is your target.
local function begin(n)
    become('WAR', 'SAM')
    require('lib/area').clear()
    wear('main', 'Bravura')
    for id in pairs(game.mobs) do if id ~= ME then game.mobs[id] = nil end end
    game.party.p1, game.party.party1_count, game.pet = nil, 1, nil
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval', 'Fell Cleave', "Ukko's Fury"})
    v.tp = 0
    health(nil, 100)
    mob = add_mob({id = 5000, name = 'Test Crab'})
    for i = 1, n - 1 do add_mob({id = 5000 + i, name = 'Crab ' .. i, y = i, claim_id = ME, status = 1}) end
    for _, line in ipairs({'on', 'fight off', 'run off', 'camp off', 'enemy clear', 'sc auto', 'ja on', 'combat on', 'ws on', 'ws tp 1000', 'area 3', 'area on', 'overlay full'}) do ap(line) end
    fight(mob)
    play(6)
    clear()
end
local function uses(wanted, what)
    play(0.7) -- it looks around twice a second
    v.tp = 1000
    same(wait_for('^/ws', 4), wanted, what)
    v.tp = 0
    play(4)
end
local function shown(text) for _, b in pairs(boxes) do if b.text and b.text:find(text, 1, true) then return true end end end
local function says(text) -- in the box, while it waits for TP
    v.tp = 0
    for _ = 1, 20 do -- it can still be busy with the last weaponskill
        play(0.2)
        if shown(text) then return end
    end
    local all = {}
    for _, b in pairs(boxes) do all[#all + 1] = b.text end
    error('the box does not say "' .. text .. '": ' .. table.concat(all, '\n'), 2)
end

test('the first time it says how to stop it, and only then', function()
    begin(3)
    uses(FELL, 'typed')
    check(said('Several enemies on you: Fell Cleave hits them all. //ap area off to stop that'), 'did not say it')
    clear()
    uses(FELL, 'again')
    check(not said('Several enemies on you'), 'said it twice')
end)

test('three enemies on you: Fell Cleave, though the starter says never to use it', function()
    begin(3)
    local listed
    for _, n in ipairs(json.decode(select(2, browse('GET', '/profile'))).ws.avoid) do listed = listed or n == 'Fell Cleave' end
    check(listed, 'Fell Cleave is not on the list')
    says('Fell Cleave: 3 enemies close, nobody asleep')
    uses(FELL, 'typed')
end)

test('off, it does what it always did', function()
    begin(5)
    ap('area off')
    uses(UPHEAVAL, 'typed')
end)

test('one enemy, and fewer than you chose', function()
    begin(1)
    uses(UPHEAVAL, 'with one')
    begin(2)
    uses(UPHEAVAL, 'with two')
    ap('area 2')
    uses(FELL, 'with two, from two')
end)

test('enemies too far from your target do not count', function()
    begin(3)
    game.mobs[5002].y = 4.5 -- 4 yalms at 1000 TP
    uses(UPHEAVAL, 'at 4.5 yalms')
    game.mobs[5002].y = 3.9
    uses(FELL, 'at 3.9 yalms')
    game.mobs[5002].hpp = 0
    uses(UPHEAVAL, 'with one of them dead')
end)

test('your target out of reach', function()
    begin(3)
    for i = 5000, 5002 do game.mobs[i].x, game.mobs[i].distance = 10, 100 end
    uses(nil, 'from 10 yalms')
end)

test('one that came for you counts before anyone has hit it', function()
    begin(3)
    game.mobs[5002].claim_id = 0
    uses(UPHEAVAL, 'before it did anything')
    act(5002, 1, 0, ME, {message = 1, param = 10})
    play(1)
    uses(FELL, 'after it hit you')
end)

test('an enemy that is not in the fight is not pulled', function()
    begin(3)
    local idle = add_mob({id = 5010, name = 'Idle Crab', x = 8, distance = 64})
    play(1)
    says('Upheaval: Idle Crab is close and not in the fight')
    uses(UPHEAVAL, 'with an idle one close')
    idle.x, idle.distance = 15, 225
    play(1)
    uses(FELL, 'once it is far away')
    idle.x, idle.distance, idle.claim_id = 8, 64, BUDDY
    play(1)
    uses(FELL, 'when somebody else has it')
end)

test('not while one of them is asleep, until it wakes up', function()
    begin(4)
    add_friend('p1', BUDDY, 'Buddy')
    end_cast(BUDDY, 'Sleep II', 5002, 236, 2)
    play(6)
    says('Upheaval: an enemy is asleep')
    uses(UPHEAVAL, 'asleep')
    fire('incoming chunk', 0x029, '\41' .. bytes(0, 3) .. bytes(5002, 4) .. bytes(5002, 4) .. bytes(2, 4) .. bytes(0, 4) .. bytes(0, 4) .. bytes(204, 2) .. bytes(0, 2), '', false, false)
    play(1)
    uses(FELL, 'after it wore off')
end)

test('any way of falling asleep counts, also far longer than the spell says', function()
    local ways = {
        song = function() end_cast(BUDDY, 'Horde Lullaby', 5002, 237, 193) end,
        blue = function() end_cast(BUDDY, 'Dream Flower', 5002, 236, 2) end,
        bolt = function() act(BUDDY, 2, 0, 5002, {message = 352, param = 5, has_add_effect = true, add_effect_message = 160, add_effect_param = 2}) end,
        shockwave = function() end_ws(BUDDY, 'Shockwave', 5002) end,
        ['another effect number'] = function() end_cast(BUDDY, 'Sleepga', 5002, 236, 19) end,
    }
    for name, way in pairs(ways) do
        begin(4)
        add_friend('p1', BUDDY, 'Buddy')
        way()
        play(150, 'closely')
        uses(UPHEAVAL, name)
        act(5002, 1, 0, ME, {message = 1, param = 10})
        uses(FELL, name .. ', once the enemy hits you again')
    end
end)

test('a hit wakes it, and a dead one does not matter', function()
    begin(5)
    add_friend('p1', BUDDY, 'Buddy')
    end_cast(BUDDY, 'Sleep', 5002, 236, 2)
    play(6)
    act(BUDDY, 1, 0, 5002, {message = 1, param = 50})
    uses(FELL, 'after a hit')
    end_cast(BUDDY, 'Sleep', 5003, 236, 2)
    play(6)
    uses(UPHEAVAL, 'the next one')
    game.mobs[5003].hpp = 0
    play(1)
    uses(FELL, 'once it is dead')
end)

test('one asleep far away does not matter', function()
    begin(3)
    add_friend('p1', BUDDY, 'Buddy')
    add_mob({id = 5011, name = 'Far Crab', x = 18, distance = 324, claim_id = BUDDY, status = 1})
    end_cast(BUDDY, 'Sleep', 5011, 236, 2)
    play(6)
    uses(FELL, 'typed')
end)

test('not while anyone casts sleep, or just did', function()
    for _, spell in ipairs({'Sleepga II', 'Foe Lullaby II', 'Sheep Song', 'Soporific', 'Repose'}) do
        begin(3)
        add_mob({id = PAL, name = 'Stranger', far = 5, spawn_type = 1, is_npc = false}) -- not in your party
        begin_cast(PAL, spell, 5001)
        says('Upheaval: someone is casting ' .. spell)
        v.tp = 1000
        same(wait_for('^/ws', 2), UPHEAVAL, 'during ' .. spell)
        v.tp = 0
        end_cast(PAL, spell, 5001, 85, 2) -- resisted
        says('Upheaval: someone is casting ' .. spell)
        play(8)
        uses(FELL, 'after ' .. spell .. ' was resisted')
    end
end)

test('a sleep spell that is interrupted, far away, or from an enemy', function()
    begin(3)
    add_friend('p1', BUDDY, 'Buddy')
    begin_cast(BUDDY, 'Sleepga', 5001)
    act(BUDDY, 8, 28787, 5001, {message = 0})
    says('Fell Cleave: 3 enemies close')
    add_mob({id = 5011, name = 'Far Crab', x = 40, distance = 1600, claim_id = BUDDY, status = 1})
    play(1)
    begin_cast(BUDDY, 'Sleepga', 5011)
    says('Fell Cleave: 3 enemies close')
    begin_cast(5001, 'Sleepga', ME)
    says('Fell Cleave: 3 enemies close')
    begin_cast(BUDDY, 'Cure', ME)
    says('Fell Cleave: 3 enemies close')
end)

test('a pet that puts them to sleep', function()
    begin(3)
    add_mob({id = 5020, name = 'Diabolos', far = 4, spawn_type = 2})
    act(5020, 7, 24931, 5001, {message = 43, param = id_of('job_abilities', 'Nightmare')})
    says('Upheaval: someone is casting Nightmare')
    act(5020, 13, id_of('job_abilities', 'Nightmare'), 5001, {message = 242, param = 2})
    play(8)
    says('Upheaval: an enemy is asleep')
end)

test('a skillchain under way is finished first', function()
    begin(3)
    add_friend('p1', BUDDY, 'Buddy')
    end_ws(BUDDY, 'Upheaval', mob.id)
    v.tp = 1000
    same(wait_for('^/ws', 8), '/ws "Ukko\'s Fury" <t>', 'the closer')
    end_ws(ME, "Ukko's Fury", mob.id, {has_add_effect = true, add_effect_message = 288, add_effect_param = 500})
    v.tp = 0
    play(12)
    uses(FELL, 'after the chain')
end)

test('one area weaponskill after another is not a chain to finish', function()
    begin(3)
    for i = 1, 3 do
        v.tp = 1000
        same(wait_for('^/ws', 6), FELL, 'number ' .. i)
        end_ws(ME, 'Fell Cleave', mob.id)
        v.tp = 0
        play(3)
    end
end)

test('your own chain and a planned one wait until there are fewer enemies', function()
    begin(3)
    ap("chain Upheaval > Ukko's Fury")
    ap('sc custom')
    uses(FELL, 'your own chain')
    game.mobs[5002].hpp = 0
    play(1)
    uses(UPHEAVAL, 'step 1 with two enemies')
    game.mobs[5002].hpp = 100
    ap('chain clear')
    ap('sc 3')
    ap('sc tp 2000')
    uses(FELL, 'a planned one, without saving TP')
    ap('sc auto')
end)

test('halfway your own chain it goes on', function()
    begin(2)
    ap("chain Upheaval > Ukko's Fury")
    ap('sc custom')
    v.tp = 1000
    same(wait_for('^/ws', 4), UPHEAVAL, 'step 1')
    end_ws(ME, 'Upheaval', mob.id)
    add_mob({id = 5002, name = 'Late Crab', y = 2, claim_id = ME, status = 1})
    same(wait_for('^/ws', 8), '/ws "Ukko\'s Fury" <t>', 'step 2')
    ap('chain clear')
    ap('sc auto')
end)

test('its own TP', function()
    begin(3)
    ap('ws tp 1500 fell cleave')
    uses(nil, 'at 1000 TP')
    v.tp = 1500
    same(wait_for('^/ws', 4), FELL, 'at 1500 TP')
    ap('ws tp 0 fell cleave')
end)

test('Sneak Attack is kept for one enemy', function()
    begin(3)
    game.player.buffs = {65}
    says('Upheaval: Sneak Attack is for one enemy')
    uses(UPHEAVAL, 'with Sneak Attack up')
    game.player.buffs = {}
    uses(FELL, 'without')
end)

test('a weapon without one, and one you have not learned', function()
    begin(3)
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval'})
    uses(UPHEAVAL, 'without Fell Cleave')
    wear('main', 'Kaja Katana')
    game.weapon_skills = ids_of('weapon_skills', {'Blade: Shun'})
    uses('/ws "Blade: Shun" <t>', 'with a katana')
end)

test('the choice for each weapon', function()
    local area = require('lib/area')
    local all = {{name = 'Cyclone'}, {name = 'Aeolian Edge'}}
    same(area.pick(area.settings(), 'Dagger', all).name, 'Aeolian Edge', 'the usual one')
    same(area.pick(area.settings({pick = {Dagger = 'Cyclone'}}), 'Dagger', all).name, 'Cyclone', 'yours')
    same(area.pick(area.settings({pick = {Dagger = 'Cyclone'}}), 'Dagger', {all[2]}).name, 'Aeolian Edge', 'yours is not there')
    same(next(area.settings({pick = {Dagger = 'Fell Cleave', Sword = 5}}).pick), nil, 'nonsense')
    for skill, list in pairs(area.LIST) do
        for _, w in ipairs(list) do
            local r = require('resources').weapon_skills[id_of('weapon_skills', w.name)]
            same(require('resources').skills[r.skill].en, skill, w.name)
        end
    end
end)

------------------------------------------------------------------ only when it is better

local overkill = require('lib/overkill')
-- n enemies with this much HP and HP%, and what the two weaponskills do. nil for what is not known.
local function numbers(n, hp, fell, upheaval, hpp)
    os.remove(windower.addon_path .. 'data/Tester_overkill.json')
    overkill.forget()
    begin(n)
    for i = 0, n - 1 do
        local m = game.mobs[5000 + i]
        m.name = 'Crab ' .. n -- the same kind
        if hp then -- half of it is gone, and then it is healed or hurt to hpp by nobody
            m.hpp = 100 play(0.7)
            act(5555, 1, 0, m.id, {message = 1, param = hp / 2})
            m.hpp = 50
        end
    end
    play(0.7)
    if hp and hpp then for i = 0, n - 1 do game.mobs[5000 + i].hpp = hpp end end
    -- What they do is learned from hits on another kind, so it changes no HP here.
    add_mob({id = 5900, name = 'Dummy', far = 30})
    play(0.7)
    if fell then end_ws(ME, 'Fell Cleave', 5900, {param = fell}) end
    if upheaval then end_ws(ME, 'Upheaval', 5900, {param = upheaval}) end
    game.mobs[5900] = nil
    play(6)
    clear()
end

test('weak enemies get the one that hits them all, tough ones your usual one', function()
    numbers(4, 18000, 3700, 40000) -- 9,000 left each
    says('Fell Cleave: 4 enemies, about 14,800 against 9,000')
    uses(FELL, '4 weak ones')
    numbers(3, 200000, 3700, 18000)
    says('Upheaval: 3 enemies, but about 18,000 against 11,100')
    uses(UPHEAVAL, '3 tough ones')
end)

test('two enemies: it depends on what your target has left', function()
    numbers(2, 9000, 3700, 40000) -- 4,500 left each
    ap('area 2')
    says('Fell Cleave: 2 enemies, about 7,400 against 4,500')
    numbers(2, 18000, 3700, 40000)
    ap('area 2')
    says('Upheaval: 2 enemies, but about 9,000 against 7,400')
end)

test('as good as your usual one is not better', function()
    numbers(3, 200000, 1000, 3000)
    says('Upheaval: 3 enemies, but about 3,000 against 3,000')
end)

test('without all the numbers it goes by how many there are', function()
    numbers(3, nil, 3700, 18000)
    says('Fell Cleave: 3 enemies close, nobody asleep')
    numbers(3, 200000, nil, 18000)
    says('Fell Cleave: 3 enemies close, nobody asleep')
    numbers(3, 200000, 3700, nil)
    says('Fell Cleave: 3 enemies close, nobody asleep')
end)

test('better or not, a sleeping enemy stops it', function()
    numbers(4, 18000, 3700, 40000)
    act(5555, 4, id_of('spells', 'Sleep'), 5003, {message = 236, param = 2})
    says('Upheaval: an enemy is asleep')
end)

test('it is on by itself, also where it was off before it could compare. After that, off stays off', function()
    local area = require('lib/area')
    same(area.settings().on, true, 'somebody new')
    local old = area.settings({on = false, count = 4, pick = {Dagger = 'Cyclone'}})
    same(old.on, true, 'from before') same(old.count, 4, 'the number') same(old.pick.Dagger, 'Cyclone', 'the choice')
    same(area.settings({on = false, auto = true}).on, false, 'switched off since')
    same(area.settings(area.settings({on = false, auto = true})).on, false, 'read twice')
    begin(1)
    ap('area off')
    ap('area 5')
    check(said('Area weaponskills OFF, from 5 enemies'), 'the number switched it on')
    become('THF', 'NIN')
    become('WAR', 'SAM')
    ap('area use cyclone')
    clear()
    ap('area 3')
    check(said('Area weaponskills OFF, from 3 enemies'), 'on again after loading')
end)

test('it starts at 3, and your choices are still there after loading again', function()
    local function saved() return json.decode(select(2, browse('GET', '/profile'))).area end
    local fresh = require('lib/profile').clean({app = 'AutoPilot'}, {abilities = {}, weaponskills = {}, skills = {}, trusts = {}, items = {}})
    same(fresh.area.on, true, 'at first') same(fresh.area.count, 3, 'enemies at first')
    begin(1)
    ap('area 4')
    ap('area use cyc')
    check(said('With several enemies: Cyclone for Dagger'), 'no answer')
    become('THF', 'NIN') -- another job has its own
    same(saved().count, 3, 'on Thief')
    become('WAR', 'SAM')
    local x = saved()
    same(x.on, true, 'on') same(x.count, 4, 'enemies') same(x.pick.Dagger, 'Cyclone', 'dagger')
    local mine = json.decode(select(2, browse('GET', '/profile'))) -- and from the page
    mine.area = {on = true, count = 99, pick = {Staff = 'Earth Crusher'}}
    same(browse('POST', '/profile', json.encode(mine)), 200, 'saving')
    become('WAR', 'SAM')
    x = saved()
    same(x.on, true, 'on') same(x.count, 10, 'enemies') same(x.pick.Staff, 'Earth Crusher', 'staff') same(x.pick.Dagger, nil, 'dagger')
end)

test('//ap area says what it does', function()
    begin(1)
    ap('area')
    check(said('Area weaponskills OFF, from 3 enemies'), 'not off')
    ap('area on')
    check(said('Area weaponskills ON, from 3 enemies'), 'not on')
    ap('area use nothing')
    check(said('It can be one of these: Aeolian Edge'), 'no list')
    ap('area use')
    ap('area what')
    check(said('Use //ap area on, off'), 'no help')
end)
