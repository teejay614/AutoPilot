-- Your last 50 weaponskills: how much HP the enemy had, and what a killing one wasted.
start_addon()
local json = require('lib/json')
local overkill = require('lib/overkill')
local file = windower.addon_path .. 'data/Tester_overkill.json'
local next_id = 6000

local function state() return json.decode(select(2, browse('GET', '/overkill'))) end
local function meet(name, hpp)
    next_id = next_id + 1
    local mob = add_mob({id = next_id, name = name, hpp = hpp})
    fight(mob)
    play(1)
    return mob
end
local function hit(mob, damage, hpp, who) -- a normal hit, and what it leaves the enemy at
    act(who or ME, 1, 0, mob.id, {message = 1, param = damage})
    mob.hpp = hpp or mob.hpp
    play(1)
end
local function ws(mob, damage, extra) end_ws(ME, 'Savage Blade', mob.id, {param = damage, has_add_effect = extra and true or false, add_effect_message = extra and 288 or 0, add_effect_param = extra or 0}) end
local function dies(mob)
    mob.hpp = 0
    local data = '\0\0\0\0' .. bytes(ME, 4) .. bytes(mob.id, 4) .. ('\0'):rep(12) .. bytes(6, 2) .. '\0\0'
    fire('incoming chunk', 0x029, data, data, false, false)
    local result = overkill.died(mob.id)
    game.mobs[mob.id] = nil
    stop_fighting()
    play(1)
    return result
end
local function empty() -- as a character without a file
    os.remove(file)
    overkill.forget()
    ap('on') ap('fight off') ap('run off') ap('ws off')
    play(1)
end

test('the average HP% of the enemies you used one on', function()
    empty()
    same(state().count, 0, 'weaponskills at the start')
    local mob = meet('Test Crab', 80)
    ws(mob, 100)
    mob.hpp = 20 play(1)
    ws(mob, 100)
    same(state().count, 2, 'weaponskills')
    same(state().hpp, 50, 'average')
    same(state().kills, 0, 'kills')
    same(state().wasted, nil, 'wasted without a kill')
end)

test('what a killing one wasted, from the damage so far and the HP% it took', function()
    empty()
    local mob = meet('Test Crab')
    hit(mob, 7000, 30)
    same(math.floor(overkill.left(mob.id) + .5), 3000, 'HP left')
    ws(mob, 10000)
    local r = dies(mob)
    same(r.name, 'Savage Blade', 'which one')
    same(math.floor(r.left + .5), 3000, 'left') same(math.floor(r.wasted + .5), 7000, 'wasted')
    same(state().kills, 1, 'kills') same(state().wasted, 70, '% wasted')
end)

test('the skillchain it closed counts as well', function()
    empty()
    local mob = meet('Test Crab')
    hit(mob, 7000, 30)
    ws(mob, 2000, 4000)
    same(math.floor(dies(mob).wasted + .5), 3000, 'wasted')
end)

test('one that did just what was needed wasted nothing', function()
    empty()
    local mob = meet('Test Crab')
    hit(mob, 7000, 30)
    ws(mob, 2900)
    same(dies(mob).wasted, 0, 'wasted')
    same(state().wasted, 0, '% wasted')
end)

test('damage by trusts and others counts, and so does Retaliation', function()
    empty()
    local mob = meet('Test Crab')
    act(5555, 1, 0, mob.id, {message = 1, param = 3000})
    act(mob.id, 1, 0, ME, {message = 1, param = 10, has_spike_effect = true, spike_effect_message = 536, spike_effect_param = 1000})
    hit(mob, 1000, 50)
    same(math.floor(overkill.left(mob.id) + .5), 5000, 'HP left')
    dies(mob)
end)

test('one that others began counts from the HP% it had', function()
    empty()
    local mob = meet('Test Crab', 50)
    hit(mob, 2000, 30)
    same(math.floor(overkill.left(mob.id) + .5), 3000, 'HP left')
    dies(mob)
end)

test('an HP% that comes late does not lose the damage', function()
    empty()
    local mob = meet('Test Crab')
    hit(mob, 3000) -- still at 100%
    hit(mob, 4000, 30)
    same(math.floor(overkill.left(mob.id) + .5), 3000, 'HP left')
    mob.hpp = 100 play(1) -- it got everything back
    same(overkill.left(mob.id), nil, 'HP left after a rest')
    hit(mob, 5000, 50)
    same(math.floor(overkill.left(mob.id) + .5), 5000, 'HP left in the new fight')
    dies(mob)
end)

test('killed from full HP: unknown the first time, and known once one of them took longer', function()
    empty()
    local mob = meet('Test Crab')
    ws(mob, 15000)
    same(dies(mob), nil, 'a guess without anything to go by')
    same(state().kills, 1, 'kills') same(state().wasted, nil, 'wasted')
    mob = meet('Test Crab')
    hit(mob, 9000, 10)
    hit(mob, 1000)
    same(dies(mob), nil, 'killed by a normal hit')
    mob = meet('Test Crab')
    ws(mob, 15000)
    same(math.floor(dies(mob).wasted + .5), 5000, 'wasted')
end)

test('Jump comes in like a weaponskill, but is not one', function()
    empty()
    local mob = meet('Test Crab')
    act(ME, 3, 66, mob.id, {message = 110, param = 1900})
    same(state().count, 0, 'weaponskills')
    act(5555, 3, id_of('weapon_skills', 'Savage Blade'), mob.id, {message = 185, param = 1900})
    same(state().count, 0, "someone else's")
    act(ME, 3, id_of('weapon_skills', 'Savage Blade'), mob.id, {message = 188, param = 0})
    same(state().count, 1, 'one that missed')
    dies(mob)
    same(state().kills, 0, 'a miss killed nothing')
end)

test('only the last 50 count, and they are still there after a restart', function()
    empty()
    local mob = meet('Test Crab', 100)
    for _ = 1, 10 do ws(mob, 1) end
    mob.hpp = 40 play(1)
    for _ = 1, 50 do ws(mob, 1) end
    same(state().count, 50, 'weaponskills') same(state().hpp, 40, 'average')
    overkill.save()
    overkill.forget()
    play(1)
    same(state().count, 50, 'after a restart') same(state().hpp, 40, 'average after a restart')
end)

test('a damaged file starts empty', function()
    for _, text in ipairs({'{"used": 3, "kinds": "x"}', '[1, 2]', '{"used": [{"hpp": "a"}, 5, {"hpp": 50}], "kinds": [{"name": 4}, {"name": "Crab", "times": 4}]}', 'broken'}) do
        empty()
        local f = io.open(file, 'wb') f:write(text) f:close()
        overkill.forget()
        play(1)
        check(state().count <= 1, 'weaponskills from ' .. text)
    end
    if #errors > 0 then error(errors[1]) end
end)

------------------------------------------------------------------ what a weaponskill does, for lib/area.lua

local function round(n) return n and math.floor(n + 0.5) end
local function circle(hits) -- one that hits several: {enemy, damage}, ...
    local targets = {}
    for i, h in ipairs(hits) do targets[i] = {id = h[1].id, actions = {{message = h[2] > 0 and (i == 1 and 185 or 264) or 188, param = h[2]}}} end
    fire('action', {actor_id = ME, category = 3, param = id_of('weapon_skills', 'Circle Blade'), targets = targets})
end

test('what a weaponskill does is the middle of its last 5', function()
    empty()
    same(overkill.does('Savage Blade', 'Test Crab'), nil, 'never used')
    local mob = meet('Test Crab')
    for _, n in ipairs({9999, 100, 900, 200, 300, 250}) do ws(mob, n) end
    same(overkill.does('Savage Blade', 'Test Crab'), 250, 'the middle')
    same(overkill.does('Savage Blade', 'Test Toad'), 250, 'on a kind it has not met')
    same(overkill.does('Circle Blade', 'Test Crab'), nil, 'another weaponskill')
    local toad = meet('Test Toad')
    ws(toad, 5000, 3000) -- the skillchain is left out
    same(overkill.does('Savage Blade', 'Test Toad'), 5000, 'on toads')
    same(overkill.does('Savage Blade', 'Test Crab'), 250, 'on crabs still')
    dies(mob) dies(toad)
end)

test('each enemy an area weaponskill hits is remembered, also after a restart', function()
    empty()
    local a, b, c = meet('Test Crab'), meet('Test Crab'), meet('Test Toad')
    circle({{a, 3000}, {b, 4000}, {c, 1000}})
    same(overkill.does('Circle Blade', 'Test Crab'), 3500, 'on crabs')
    same(overkill.does('Circle Blade', 'Test Toad'), 1000, 'on toads')
    same(state().count, 1, 'it still counts as one weaponskill')
    circle({{a, 3000}, {b, 0}})
    same(overkill.does('Circle Blade', 'Test Crab'), 3000, 'one miss')
    overkill.save() overkill.forget() play(1)
    same(overkill.does('Circle Blade', 'Test Crab'), 3000, 'after a restart')
    same(overkill.does('Circle Blade', 'Test Bat'), 3000, 'on any, after a restart')
    dies(a) dies(b) dies(c)
end)

test('how much of it an enemy would really lose', function()
    empty()
    local a, b = meet('Test Crab'), meet('Test Crab')
    same(overkill.takes(a.id, 'Test Crab', 18000), nil, 'nothing known')
    hit(a, 4500, 50)
    same(round(overkill.takes(a.id, 'Test Crab', 18000)), 4500, 'at 50%')
    same(overkill.takes(a.id, 'Test Crab', 1000), 1000, 'a small one')
    same(round(overkill.takes(b.id, 'Test Crab', 18000)), 9000, 'one like it that nobody hit')
    same(overkill.takes(b.id, 'Test Toad', 18000), nil, 'another kind')
    hit(a, 1) -- the last hit can do more than was left, so it is not counted
    dies(a) dies(b)
    local c = meet('Test Crab', 50)
    same(round(overkill.takes(c.id, 'Test Crab', 18000)), 4500, 'from earlier kills')
    dies(c)
end)

test('a tough enemy hardly loses any HP%, and that says enough', function()
    empty()
    local a, b = meet('Test Dragon'), meet('Test Dragon')
    hit(a, 100)
    same(overkill.takes(a.id, 'Test Dragon', 18000), nil, 'after a scratch')
    hit(a, 18000, 88)
    same(overkill.takes(a.id, 'Test Dragon', 18000), 18000, 'all of it')
    same(overkill.takes(b.id, 'Test Dragon', 18000), 18000, 'the other one too')
    same(overkill.takes(a.id, 'Test Dragon', 500000), nil, 'more than it can tell')
    dies(a) dies(b)
end)

test('odd numbers in the file are left out', function()
    empty()
    local f = io.open(file, 'wb')
    f:write('{"used": [], "kinds": [{"name": "Test Crab", "hp": [9000], "ws": {"Savage Blade": [100, "x", -5, 300], "Circle Blade": 7}}, {"name": "Old Crab", "hp": [50]}], "ws": 3}')
    f:close()
    overkill.forget() play(1)
    same(overkill.does('Savage Blade', 'Test Crab'), 200, 'the good ones')
    same(overkill.does('Circle Blade', 'Test Crab'), nil, 'not a list')
    same(overkill.does('Savage Blade', 'Old Crab'), nil, 'from an older file')
end)
