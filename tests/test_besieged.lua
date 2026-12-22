-- Besieged: levels, what each army does and the log of changes, from the region map the game sends.
start_addon()
local json = require('lib/json')
local function map(orb, armies)
    local over, rest = orb, ''
    for i, a in ipairs(armies) do
        over = over + a[1] * 2 ^ (i * 4) + a[2] * 2 ^ (13 + i * 3)
        rest = rest .. bytes(a[2] + a[3] * 8 + a[1] * 2 ^ 11 + a[4] * 2 ^ 15, 4)
    end
    return bytes(0, 160) .. bytes(over + 2 ^ 25, 4) .. rest .. bytes(12345, 4)
end
local function get(...) fire('incoming chunk', 0x05E, map(...), '', false, false) play(3) end
local function state() return json.decode(select(2, browse('GET', '/besieged'))) end

test('it says to change zones first', function()
    ap('besieged')
    check(said('Change zones once'), 'no hint')
    same(state().known, false, 'known')
end)

test('a short or an empty packet is left alone', function()
    fire('incoming chunk', 0x05E, bytes(0, 100), '', false, false)
    fire('incoming chunk', 0x05E, bytes(0, 180), '', false, false)
    play(3)
    same(state().known, false, 'known')
end)

test('it reads every army', function()
    clear()
    get(0, {{3, 5, 130, 4}, {0, 0, 72, 2}, {8, 5, 200, 7}})
    check(not said('Besieged'), 'the first time is not news')
    local s = state()
    same(s.safe, true, 'Al Zahbi has it')
    same(s.armies[1].name, 'Mamool Ja Savages', 'name') same(s.armies[1].level, 3, 'level') same(s.armies[1].doing, 'preparing', 'doing') same(s.armies[1].forces, 130, 'forces') same(s.armies[1].mirrors, 4, 'mirrors')
    same(s.armies[2].level, 0, 'Troll level') same(s.armies[2].doing, 'training', 'Trolls') same(s.armies[2].forces, 72, 'Troll forces')
    same(s.armies[3].level, 8, 'Undead level') same(s.armies[3].doing, 'preparing', 'Undead') same(s.armies[3].forces, 200, 'Undead forces') same(s.armies[3].mirrors, 7, 'Undead mirrors')
    same(#s.log, 3, 'the log starts with each army')
end)

test('a new level is said once and kept in the log', function()
    clear()
    get(0, {{4, 5, 140, 4}, {0, 0, 72, 2}, {8, 5, 200, 7}})
    check(said('Mamool Ja Savages: level 4 %(was 3%), preparing, forces 140'), 'not said')
    check(not said('Troll'), 'the Trolls did not change')
    same(#state().log, 4, 'lines in the log')
    clear()
    get(0, {{4, 5, 143, 4}, {0, 0, 75, 2}, {8, 5, 200, 7}})
    check(not said('Besieged'), 'forces alone are not news')
    same(state().armies[1].forces, 143, 'but the page has them')
    same(#state().log, 4, 'lines in the log')
end)

test('an attack and a lost Astral Candescence are said', function()
    clear()
    get(0, {{4, 5, 143, 4}, {0, 0, 75, 2}, {8, 1, 200, 7}})
    check(said('Undead Swarm: level 8, marching on Al Zahbi'), 'no warning')
    get(3, {{4, 5, 143, 4}, {0, 0, 75, 2}, {8, 4, 200, 7}})
    check(said('The Undead Swarm took the Astral Candescence to Arrapago Reef'), 'not said')
    same(state().safe, false, 'safe')
end)

test('//ap besieged and its log', function()
    clear()
    ap('besieged')
    check(said('Undead Swarm: level 8, defending, forces 200, 7 mirrors'), 'no levels')
    clear()
    ap('besieged log')
    check(said('level 4 %(was 3%)'), 'no log')
    clear()
    ap('besieged what')
    check(said('Use //ap besieged'), 'no answer')
end)

test('off keeps chat quiet, but the log goes on', function()
    ap('besieged off')
    local lines = #state().log
    clear()
    get(0, {{5, 5, 150, 4}, {0, 0, 75, 2}, {0, 0, 40, 7}})
    check(not said('Besieged:'), 'said it anyway')
    check(#state().log > lines, 'the log stopped')
    same(state().quiet, true, 'quiet')
    browse('POST', '/besieged', 'on')
    same(state().quiet, false, 'quiet')
end)

test('each server has its own', function()
    game.server = 28
    same(state().known, false, 'known on another server')
    game.server = nil
    same(state().known, true, 'known')
end)

test('the log does not grow forever', function()
    require('lib/besieged').MOST = 5
    for i = 1, 8 do get(0, {{i, 5, 150, 4}, {0, 0, 75, 2}, {0, 0, 40, 7}}) end
    same(#state().log, 5, 'lines')
end)
