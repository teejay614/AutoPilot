-- How long enemies last: abilities with a long wait are saved on the ones that die fast.
start_addon()
local json = require('lib/json')
local lasts = require('lib/lasts')
local file = windower.addon_path .. 'data/Tester_lasts.json'
local next_id = 5000

local function setting(seconds) -- set on the page
    local mine = json.decode(select(2, browse('GET', '/profile')))
    for _, a in ipairs(mine.abilities) do if a.name == 'Berserk' then a.lasts = seconds end end
    same(browse('POST', '/profile', json.encode(mine)), 200, 'saving')
end
local function begin(seconds)
    become('WAR', 'SAM')
    wear('main', 'Bravura')
    game.player.vitals.tp = 1000 -- it goes right before a weaponskill
    for id in pairs(game.mobs) do if id >= 5000 and id < 6000 then game.mobs[id] = nil end end
    for _, line in ipairs({'on', 'fight off', 'run off', 'camp off', 'enemy clear', 'ja on', 'ja berserk on'}) do ap(line) end
    play(1)
    setting(seconds)
end
local function meet(name, hpp)
    next_id = next_id + 1
    local mob = add_mob({id = next_id, name = name, hpp = hpp})
    fight(mob)
    return mob
end
local function dies(mob)
    mob.hpp = 0
    local data = '\0\0\0\0' .. bytes(ME, 4) .. bytes(mob.id, 4) .. ('\0'):rep(12) .. bytes(6, 2) .. '\0\0'
    fire('incoming chunk', 0x029, data, data, false, false)
    game.mobs[mob.id] = nil
    stop_fighting()
    play(1)
end
local function kill(name, seconds, hpp) -- fights one for this long, with abilities out of the way
    game.abilities = {}
    local mob = meet(name, hpp)
    play(1)
    mob.hpp = mob.hpp - 5
    play(seconds)
    dies(mob)
end
local function row(name) for _, r in ipairs(json.decode(select(2, browse('GET', '/lasts'))).rows) do if r.name == name then return r end end end
local function berserk(seconds) -- whether it is used on what you fight now
    game.abilities = ids_of('job_abilities', {'Berserk'})
    clear()
    return wait_for('^/ja "Berserk"', seconds or 3) ~= nil
end
local function shown(text) for _, b in pairs(boxes) do if b.text and b.text:find(text, 1, true) then return true end end end
local function near(got, wanted, what) check(got and math.abs(got - wanted) <= 0.6, ('%s: got %s, wanted about %s'):format(what, tostring(got), wanted)) end

test('it learns how long an enemy lasts, from the first HP it loses', function()
    begin(nil)
    kill('Quick Crab', 4)
    near(row('Quick Crab').seconds, 4, 'seconds')
    same(row('Quick Crab').fights, 1, 'fights')
    kill('Half Crab', 5, 50) -- others did half of it
    near(row('Half Crab').seconds, 10, 'one that was half dead')
    kill('Scrap Crab', 5, 15)
    same(row('Scrap Crab'), nil, 'one that was nearly dead')
end)

test('without the setting, a fast enemy gets the ability like always', function()
    begin(nil)
    meet('Quick Crab')
    check(berserk(), 'Berserk was held')
end)

test('with it, the ability is held on a fast enemy, and the box and the page say why', function()
    begin(15)
    meet('Quick Crab')
    check(not berserk(5), 'Berserk was used')
    check(shown('Berserk: Quick Crab dies fast'), 'the box does not say why')
    check(select(2, browse('GET', '/state')):find('ja\tBerserk\t1\tQuick Crab dies fast'), 'the page does not say why')
end)

test('an enemy that lasts gets it, and so does one it does not know', function()
    begin(15)
    kill('Tough Crab', 20)
    meet('Tough Crab')
    check(berserk(), 'held on one that lasts')
    begin(15)
    meet('Strange Crab')
    check(berserk(), 'held on one it does not know')
end)

test('the weaponskill goes at once when the abilities before it are held', function()
    begin(15)
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval'})
    meet('Quick Crab')
    game.abilities = ids_of('job_abilities', {'Berserk'})
    clear()
    same(wait_for('^/', 3), '/ws "Upheaval" <t>', 'the first thing typed')
end)

test('one that takes longer than usual gets it after all, unless it is half dead', function()
    begin(15)
    local mob = meet('Quick Crab')
    play(1)
    mob.hpp = 80
    check(not berserk(10), 'used too early')
    check(berserk(8), 'still held after 15 seconds')
    begin(15)
    mob = meet('Quick Crab')
    play(1)
    mob.hpp = 40
    check(not berserk(20), 'used on one that is half dead')
end)

test('several quick ones at once are worth it', function()
    begin(15)
    meet('Quick Crab')
    local function more(id, far) add_mob({id = id, name = 'Quick Crab', claim_id = ME, status = 1, far = far}) end
    more(5901, 4) more(5902, 40) more(5903, 40) more(5904, 40)
    play(1)
    check(not berserk(), 'used for two, with the others far away')
    more(5902, 5) more(5903, 6)
    check(berserk(), 'held with four on you')
    stop_fighting()
end)

test('it stays held while you run to a fast enemy', function()
    begin(15)
    ap('run on')
    local mob = meet('Quick Crab')
    mob.claim_id = 0 -- attacked, but nobody has hit it yet
    for _, yalms in ipairs({22, 15, 2}) do
        mob.x, mob.distance = yalms, yalms * yalms
        check(not berserk(2), 'used at ' .. yalms .. ' yalms')
    end
    ap('run off')
end)

test('your own choice for an enemy goes first', function()
    begin(15)
    ap('lasts quick crab long')
    check(said('Quick Crab: lasts about 4 s. You always use abilities on it'), 'no answer')
    meet('Quick Crab')
    check(berserk(), 'held, but you said long')
    begin(15)
    same(browse('POST', '/lasts', 'save\tTough Crab'), 200, 'choosing on the page')
    meet('Tough Crab')
    check(not berserk(), 'used, but you said to save it')
    check(shown('Berserk: you save it on Tough Crab'), 'the box does not say why')
    ap('lasts auto') -- the one you target
    check(berserk(), 'held after going back to auto')
    ap('lasts quick crab auto')
    same(row('Quick Crab').choice, 'auto', 'choice')
    same(browse('POST', '/lasts', 'maybe\tTough Crab'), 400, 'nonsense')
end)

test('the setting and what it learned are still there after a reload', function()
    begin(15)
    ap('lasts new crab short')
    fire('logout')
    local text = read_file(file)
    check(text and text:find('Quick Crab') and text:find('New Crab', 1, true) == nil and text:find('new crab'), 'it is not saved')
    lasts.look({player = {name = 'Somebody'}, now = 0}) -- another character has none of it
    same(#lasts.state().rows, 0, 'enemies of another character')
    become('WAR', 'SAM')
    play(1)
    near(row('Quick Crab').seconds, 4, 'seconds')
    same(row('new crab').choice, 'save', 'choice')
    ap('on')
    for _, a in ipairs(json.decode(select(2, browse('GET', '/profile'))).abilities) do
        if a.name == 'Berserk' then same(a.lasts, 15, 'the setting after loading') end
    end
    meet('Quick Crab')
    check(not berserk(), 'used on a fast enemy after a reload')
end)

test('the latest fights count, and one odd one does not', function()
    begin(nil)
    kill('Quick Crab', 40)
    near(row('Quick Crab').seconds, 22, 'the middle of two')
    kill('Quick Crab', 4)
    near(row('Quick Crab').seconds, 4, 'after one odd fight')
    for _ = 1, 3 do kill('Quick Crab', 20) end
    near(row('Quick Crab').seconds, 20, 'after three slower ones')
    same(row('Quick Crab').fights, 5, 'fights that count')
end)

test('a damaged file is kept, and does not stop anything', function()
    local f = io.open(windower.addon_path .. 'data/Broken_lasts.json', 'wb')
    f:write('[{"name": 5}, oops')
    f:close()
    lasts.look({player = {name = 'Broken'}, now = 0})
    same(#lasts.state().rows, 0, 'enemies')
    check(read_file(windower.addon_path .. 'data/Broken_lasts.json.damaged'), 'the damaged one is gone')
end)
