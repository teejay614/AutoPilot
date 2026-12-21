-- Fish Ranking: what Chenon in Selbina says is remembered, for the Vana'diel clock page and //ap fish contest.
start_addon()
local json = require('lib/json')
local CHENON, OTHER = 17793088, 17793089
local tuna, carp = id_of('items', 'Gugru Tuna'), id_of('items', 'Moat Carp')
local function state() return json.decode(select(2, browse('GET', '/contest'))) end
local function numbers(n)
    local out = ''
    for i = 1, 8 do out = out .. bytes(n[i] or 0, 4) end
    return out
end
local function talk(npc, n) fire('incoming chunk', 0x034, bytes(0, 4) .. bytes(npc, 4) .. numbers(n) .. bytes(0, 12), '', false, false) end
local function more(n) fire('incoming chunk', 0x05C, bytes(0, 4) .. numbers(n), '', false, false) end

game.zone = 248
add_mob({id = CHENON, name = 'Chenon'})
add_mob({id = OTHER, name = 'Humilitie'})

test('it says to ask Chenon first', function()
    clear()
    ap('fish contest')
    check(said('Talk to Chenon'), 'no hint')
    same(state().contest, nil, 'a contest')
end)

test('it reminds you once each time you come to Selbina', function()
    game.zone = 100
    clear() play(11)
    check(not said('Chenon'), 'you never asked, so it says nothing elsewhere')
    game.zone = 248
    play(6)
    check(said('Talk to Chenon here'), 'no reminder in Selbina')
    clear() play(11)
    check(not said('Chenon'), 'it says it again')
end)

test('other people do not start a contest', function()
    talk(OTHER, {2, tuna, 1, 0})
    more({2, tuna, 1, 0, 0, 5, 3, 20})
    same(state().contest, nil, 'a contest')
end)

test('it remembers the fish, what wins and the time left', function()
    clear()
    talk(CHENON, {2, tuna, 1, 0})
    same(state().contest.ends, nil, 'the end, before Chenon said it')
    more({0, 0, 0, 0, 0, 1}) -- your awards, which is something else
    more({2, tuna, 1, 0, 0, 5, 3, 20})
    local c = state().contest
    same(c.name, 'Gugru Tuna', 'fish') same(c.by, 1, 'weight') same(c.smallest, false, 'greatest') same(c.status, 2, 'open')
    same(c.ends - c.read, 5 * 86400 + 3 * 3600 + 20 * 60, 'time left')
    check(said('Gugru Tuna, the greatest weight wins'), 'nothing in chat')
    more({2, tuna, 1, 0, 0, 1, 1, 1}) -- your own entry: not the time left any more
    same(state().contest.ends, c.ends, 'the end')
    talk(CHENON, {2, tuna, 1, 0})
    same(state().contest.ends, c.ends, 'the end, when you ask again')
end)

test('it reminds you when a new contest should have begun, unless you switch that off', function()
    local c = require('lib/contest').known['4']
    local ends, away = c.ends, 100
    local function wait(zone) game.zone = zone clear() play(6) end
    wait(away)
    check(not said('Chenon'), 'the contest is still on')
    c.ends = os.time() - 1211000
    wait(away)
    check(not said('Chenon'), 'the results are still up')
    c.ends = os.time() - 1212000
    ap('fish contest off')
    wait(away)
    check(not said('Chenon'), 'it is switched off')
    ap('fish contest on')
    wait(away)
    check(said('A new Fish Ranking contest should be on'), 'no reminder')
    wait(away)
    check(not said('Chenon'), 'it says it again')
    wait(248)
    check(said('Talk to Chenon here'), 'no reminder in Selbina')
    c.ends = ends
end)

test('it is in a file, for this server only', function()
    local saved = json.decode(read_file(windower.addon_path .. 'data/fish_contest.json'))
    same(saved['4'].name, 'Gugru Tuna', 'fish')
    game.server = 28
    same(state().contest, nil, 'a contest on another server')
    game.server = nil
end)

test('it finds your fish for it, and knows which were entered before', function()
    local function fish(slot, name, size, weight, used)
        carry(slot, name)
        game.items.inventory[slot].extdata = bytes(size, 2) .. bytes(weight, 2) .. string.char(used and 1 or 0) .. bytes(0, 19)
    end
    fish(1, 'Gugru Tuna', 120, 3400)
    fish(2, 'Gugru Tuna', 130, 3500, true)
    fish(3, 'Moat Carp', 10, 20)
    fish(4, 'Gugru Tuna', 0, 0) -- not caught by anyone, so it has no size
    local mine = state().fish
    same(#mine, 2, 'fish')
    same(mine[1].size, 120, 'size') same(mine[1].weight, 3400, 'weight') same(mine[1].used, false, 'entered') same(mine[1].bag, 'Inventory', 'bag')
    same(mine[2].used, true, 'entered before')
end)

test('a new fish takes the place of the old one', function()
    talk(CHENON, {4, carp, 2, 1})
    local c = state().contest
    same(c.name, 'Moat Carp', 'fish') same(c.smallest, true, 'smallest') same(c.ends, nil, 'the end of the old one')
end)

test('numbers that make no sense are left alone', function()
    talk(CHENON, {2, carp, 9, 0})
    talk(CHENON, {2, 65000000, 1, 0})
    fire('incoming chunk', 0x034, bytes(0, 4) .. bytes(CHENON, 4), '', false, false)
    same(state().contest.status, 4, 'the last good answer')
end)
