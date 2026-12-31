-- Which bosses of Sheol Gaol are beaten, from your key items, and the Vengeance level as far as the rank of your gear shows it.
start_addon()
local json = require('lib/json')
local function state() return json.decode(select(2, browse('GET', '/duties'))).gaol end
local function boss(name)
    for _, area in ipairs(state().areas) do for _, x in ipairs(area.list) do if x.name == name then return x end end end
end
local function key_items(...) -- by number, as from-to pairs
    local list = {}
    for i = 1, select('#', ...), 2 do for id = (select(i, ...)), (select(i + 1, ...)) do list[#list + 1] = id end end
    game.key_items = list
end
local function gear(bag, slot, id, rank) -- like the game has it, with a path and a rank
    game.items[bag][slot] = {id = id, count = 1, status = 0, slot = slot, bazaar = 0,
        extdata = string.char(2, 131, 0, 0, 1, 0, rank * 4) .. ('\0'):rep(17)}
end

test('it waits for your key items', function()
    game.key_items = {}
    ap('gaol')
    check(said('Try again in a moment'), 'no hint')
    same(state().known, false, 'known')
end)

test('the names and numbers are the game\'s own', function()
    local res = require('resources')
    game.key_items = {1}
    local id = 3237
    for _, area in ipairs(state().areas) do
        for _, x in ipairs(area.list) do
            same(res.key_items[id].en, 'information on ' .. x.name, 'key item ' .. id)
            id = id + 1
        end
    end
    same(id, 3254, 'all 17')
end)

test('a key item is a boss you have beaten', function()
    key_items(3234, 3240, 3244, 3244, 3247, 3253) -- 3234 to 3236 are something else
    local s = state()
    same(s.done, 12, 'beaten') same(s.total, 17, 'all')
    same(s.areas[1].done, 4, 'Atonement 1') same(s.areas[2].done, 1, 'Atonement 2') same(s.areas[4].done, 1, 'Atonement 4')
    same(boss('Raskovniche').done, true, 'Raskovniche') same(boss('Henwen').done, false, 'Henwen')
end)

test('it says what is next, and what that opens', function()
    clear()
    ap('gaol')
    check(said('Sheol Gaol: 12 of 17 beaten'), 'no total')
    check(said('Atonement 1: all beaten'), 'not the first')
    check(said('Atonement 2: to do: Aristaeus, Marmorkrebs, Gigelorum, Procne, Henwen'), 'not what is left')
    check(said('Next: Aristaeus.* you can open Atonement 3 and 4 as party leader'), 'not what is next')
    key_items(3237, 3239)
    check(state().next:find('Next: Gogmagog%. .*open Atonement 2 as'), 'not the first one left')
    key_items(3237, 3252)
    same(state().next, 'Next: Bumba.', 'the last')
    key_items(3237, 3253)
    check(state().next:find('beaten them all'), 'not done')
end)

test('gear any level allows says nothing about Vengeance', function()
    gear('wardrobe', 70, 23761, 15) -- Nyame Helm
    same(boss('Bumba').level, nil, 'level')
    clear()
    ap('gaol')
    check(not said('Vengeance: ') and said('ask the Pilgrim Moogle in Rabao'), 'it made something up')
end)

test('gear of a higher rank gives the least it can be', function()
    gear('wardrobe', 71, 23768, 16) -- Nyame Mail
    same(boss('Bumba').level, 15, 'rank 16') same(boss('Bumba').sure, false, 'only at least')
    gear('sack', 72, 23768, 20)
    same(boss('Bumba').level, 15, 'rank 20') same(boss('Bumba').rank, 20, 'the best one counts')
    gear('sack', 72, 23768, 21)
    same(boss('Bumba').level, 20, 'rank 21') same(boss('Bumba').sure, false, 'still at least')
    same(boss('Kalunga').level, nil, 'that is only about its own boss')
    clear()
    ap('gaol')
    check(said('Vengeance: Bumba at least V20'), 'not said')
end)

test('only V25 is known for sure, as there is nothing above it', function()
    gear('inventory', 73, 21431, 26) -- Coiste Bodhar
    same(boss('Gogmagog').level, 25, 'level') same(boss('Gogmagog').sure, true, 'sure')
    clear()
    ap('gaol 1')
    check(said('beaten  Gogmagog %(V25, as its gear is rank 26%)') and said('beaten  Sgili %(Vengeance level not known%)'), 'not the list')
    clear()
    ap('gaol 7')
    check(said('There is no Atonement 7'), 'no answer')
end)

test('each piece of gear belongs to the right boss', function()
    local res = require('resources')
    local whose = {Ikenga = 'Xevioso', Kunimitsu = 'Xevioso', Gleti = 'Ngai', Gekkei = 'Ngai', Sakpata = 'Kalunga', Agwu = 'Ongo', Bunzi = 'Mboze', Mpaca = 'Arebati', Nyame = 'Bumba',
        Hesperiidae = 'Dealan-dhe', Epitaph = 'Sgili', ['Neo Animator'] = 'U Bnai', ['Coiste Bodhar'] = 'Gogmagog', Acrontica = 'Aristaeus', Tsuru = 'Marmorkrebs',
        ['Schere Earring'] = 'Gigelorum', ['Beithir Ring'] = 'Raskovniche', ['Tellen Belt'] = 'Procne', ['Obstin. Sash'] = 'Henwen'}
    for _, t in pairs(game.items) do if type(t) == 'table' then for slot in pairs(t) do if type(slot) == 'number' and slot >= 70 and slot <= 73 then t[slot] = nil end end end end
    local seen = 0
    for id = 21000, 26999 do
        local name = res.items[id] and res.items[id].en
        local owner = name and (whose[name] or whose[name:match("^(%a+)'s ") or name:match('^(Nyame) ') or ''])
        if owner then
            gear('sack', 70, id, 16)
            same(boss(owner).level, 15, name)
            seen = seen + 1
        end
    end
    same(seen, 60, 'pieces')
    game.items.sack[70] = nil
end)

-- What the game's own menus send, as read from their scripts (December 2026).
local ORDER = {'Dealan-dhe', 'Sgili', 'U Bnai', 'Gogmagog', 'Aristaeus', 'Raskovniche', 'Marmorkrebs', 'Gigelorum', 'Procne', 'Henwen',
    'Xevioso', 'Ngai', 'Kalunga', 'Ongo', 'Mboze', 'Arebati', 'Bumba'}
local function ask(option, zone, menu, automatic)
    local data = bytes(0, 4) .. bytes(17789000, 4) .. bytes(option, 4) .. bytes(100, 2) .. bytes(automatic or 1, 2) .. bytes(zone or 247, 2) .. bytes(menu or 2001, 2)
    fire('outgoing chunk', 0x05B, data, data, false, false)
end
local function answer(numbers)
    local data = bytes(0, 4)
    for i = 1, 8 do data = data .. bytes(numbers[i] or 0, 4) end
    fire('incoming chunk', 0x05C, data, data, false, false)
end
local function moogle(levels, rp, zone, menu) -- all three parts of his report
    local all = {}
    for i, name in ipairs(ORDER) do all[i] = (levels[name] or 0) + 32 + (rp and rp[name] or 0) * 128 end -- 32 is a part we don't know
    for n, option in ipairs({8, 9, 10}) do
        ask(option, zone, menu)
        answer({unpack(all, n * 7 - 6, math.min(n * 7, 17))})
    end
end
local function pick(name, level)
    local boss
    for i, x in ipairs(ORDER) do if x == name then boss = i - 1 end end
    local data = bytes(0, 4) .. bytes(0, 12) .. bytes(17789000, 4) .. bytes(boss + level * 256 + 2 * 65536, 4) .. bytes(298, 2) .. bytes(1001, 2) .. bytes(100, 2) .. bytes(1, 2)
    fire('outgoing chunk', 0x05C, data, data, false, false)
end
local function dies(name)
    game.mobs[17800001] = {id = 17800001, index = 5, name = name, hpp = 0, status = 3, x = 0, y = 0, z = 0, spawn_type = 16}
    local data = bytes(0, 4) .. bytes(1, 4) .. bytes(17800001, 4) .. bytes(0, 8) .. bytes(1, 2) .. bytes(5, 2) .. bytes(6, 2) .. bytes(0, 2)
    fire('incoming chunk', 0x029, data, data, false, false)
    game.mobs[17800001] = nil
end

test('a fight you picked and won is the least your level can be, until the moogle told', function()
    key_items(3237, 3253)
    clear()
    pick('Sgili', 7)
    same(boss('Sgili').level, nil, 'not before you won')
    dies('Gogmagog')
    same(boss('Sgili').level, nil, 'something else died')
    dies('Sgili')
    same(boss('Sgili').level, 7, 'level') same(boss('Sgili').sure, false, 'you may have beaten a higher one before')
    check(said('Sgili beaten at V7'), 'not said')
end)

test('menus that are not the moogle\'s report change nothing', function()
    moogle({Ongo = 9}, nil, 246)
    moogle({Ongo = 9}, nil, 247, 2000)
    ask(8, 247, 2001, 0)
    answer({9, 9, 9, 9, 9, 9, 9})
    answer({9, 9, 9, 9, 9, 9, 9})
    same(boss('Ongo').level, nil, 'level') same(state().told, nil, 'told')
end)

test('half a report, or numbers that make no sense, are not saved', function()
    ask(9) answer({5, 5, 5, 5, 5, 5, 5})
    ask(10) answer({5, 5, 5})
    same(state().told, nil, 'half of it')
    moogle({Bumba = 31})
    same(state().told, nil, 'V31')
end)

test('the moogle tells all the levels and RP, by the right boss', function()
    clear()
    local levels, rp = {}, {}
    for i, name in ipairs(ORDER) do levels[name], rp[name] = i, i * 1000 end
    rp.Bumba = 50000
    moogle(levels, rp)
    check(said('Your Vengeance levels are saved'), 'not said')
    for i, name in ipairs(ORDER) do
        if name ~= 'Gogmagog' and name ~= 'Bumba' then same(boss(name).level, i, name) same(boss(name).sure, true, name .. ' sure') end
        same(boss(name).rp, rp[name], name .. ' RP')
    end
    check(state().told:find('^%d+ %a+ %d%d%d%d$'), 'the day: ' .. tostring(state().told))
    clear()
    ap('gaol 3')
    check(said('beaten  Xevioso %(V11%), 11000 RP'), 'not in chat')
    clear()
    moogle(levels, rp)
    check(not said('are saved'), 'the same again is no news')
end)

test('gear that shows a higher level than the saved one counts', function()
    gear('inventory', 73, 21431, 26) -- Coiste Bodhar
    same(boss('Gogmagog').level, 25, 'its gear is rank 26')
    same(boss('Gogmagog').rank, 26, 'and it says why')
end)

test('a higher win goes up, a lower one or one after zoning does not', function()
    clear()
    pick('Ngai', 15) dies('Ngai')
    same(boss('Ngai').level, 15, 'up') same(boss('Ngai').sure, true, 'sure') same(boss('Ngai').rp, 12000, 'the RP stays')
    check(said('Ngai beaten at V15'), 'not said')
    clear()
    pick('Ngai', 10) dies('Ngai')
    same(boss('Ngai').level, 15, 'never down') check(not said('beaten at'), 'no news')
    pick('Ngai', 20)
    fire('zone change', 247, 298)
    dies('Ngai')
    same(boss('Ngai').level, 15, 'you left')
end)

test('a boss you beat at V0 says so', function()
    moogle({})
    same(boss('Sgili').level, 0, 'level')
    clear()
    ap('gaol 1')
    check(said('beaten  Sgili %(V0%)'), 'not in chat')
end)
