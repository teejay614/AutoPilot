-- Which assaults are finished, from the quest log the game sends when you change zones.
start_addon()
local json = require('lib/json')
local function log(kind, done)
    local set = {}
    for _, n in ipairs(done) do set[math.floor(n / 8)] = (set[math.floor(n / 8)] or 0) + 2 ^ (n % 8) end
    local data = bytes(0, 4) .. ('\255'):rep(16) -- finished quests, which are something else
    for i = 0, 15 do data = data .. string.char(set[i] or 0) end
    fire('incoming chunk', 0x056, data .. bytes(kind, 4), '', false, false)
    play(3)
end
local function state() return json.decode(select(2, browse('GET', '/duties'))).assaults end

test('it says to change zones first', function()
    ap('assault')
    check(said('Change zones once'), 'no hint')
    same(state().known, false, 'known')
end)

test('another part of the quest log is not about assaults', function()
    log(0x00B0, {1, 2, 3})
    same(state().known, false, 'known')
end)

test('it knows what is done, by area and rank', function()
    log(0x00C0, {1, 8, 21, 50, 51})
    check(not said('Assault finished'), 'the first time is not news')
    local s = state()
    same(s.done, 4, 'done, without Nyzul Isle') same(s.total, 50, 'all')
    same(s.areas[1].list[1].done, true, 'Leujaoam Cleansing')
    same(s.areas[1].list[2].done, false, 'Orichalcum Survey')
    same(s.areas[1].list[8].name, 'Imperial Code', 'the eighth') same(s.areas[1].list[8].done, true, 'the eighth')
    same(s.areas[1].list[8].rank, 'Chief Sergeant', 'its rank')
    same(s.areas[3].list[1].name, 'Excavation Duty', 'the first in Lebros') same(s.areas[3].list[1].done, true, 'the first in Lebros')
    same(s.areas[5].list[10].done, true, "Bellerophon's Bliss")
end)

test('a new one is said once', function()
    log(0x00C0, {1, 2, 8, 21, 50})
    check(said('Assault finished: Orichalcum Survey%. 45 to go'), 'not said')
    clear()
    log(0x00C0, {1, 2, 8, 21, 50})
    check(not said('Assault finished'), 'said again')
end)

test('//ap assault lists what is left', function()
    ap('assault')
    check(said('Assaults: 5 of 50 done'), 'no total')
    check(said('Leujaoam Sanctum: to do: Escort Professor Chanoix'), 'not what is left')
    clear()
    ap('assault lebros')
    check(said('done  Excavation Duty %(Private Second Class%)') and said('TO DO  Lebros Supplies'), 'not the area')
    clear()
    ap('assault nowhere')
    check(said('There is no area like nowhere'), 'no answer')
end)

test('each character has its own, also when the game says who you are late', function()
    game.logged_in = false
    log(0x00C0, {1})
    game.player.name = 'Second'
    game.logged_in = true
    play(6)
    same(state().done, 1, 'done by the second one')
    game.player.name = 'Tester'
    same(state().done, 5, 'done by the first one')
end)
