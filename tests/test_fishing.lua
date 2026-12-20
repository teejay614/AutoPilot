-- Fishing: your choices, casting, keeping and letting go, and every reason to stop.
start_addon()
local fishing = require('lib/fishing')
local catches = fishing.catalog(require('lib/fishdata'), require('resources').items)

local function empty(slot) game.items.inventory[slot] = {id = 0, count = 0, status = 0, slot = slot, bazaar = 0} end
local function begin(limit)
    ap('fish off')
    game.player.status = 0
    play(8)
    for i = 1, 80 do empty(i) end
    game.items.equipment.range, game.items.equipment.ammo = 0, 0
    carry(1, 'Halcyon Rod')
    carry(2, 'Insect Ball', 12)
    ap('fish clear')
    ap('fish add moat carp')
    ap('fish bait insect ball')
    ap('fish limit ' .. (limit or 0))
    clear()
end
local function status(n)
    game.player.status = n
    play(0.5)
end
-- Something bites, packet 0x115.
local function bite(stamina, duration, frequency, depletion)
    local out = ''
    for _, n in ipairs({stamina, duration or 5, 128, frequency or 5, depletion or 100, 0, 30, 0}) do out = out .. string.char(n % 256, math.floor(n / 256)) end
    fire('incoming chunk', 0x115, '\0\0\0\0' .. out .. string.char(7, 0, 0, 0), '', false)
end

test('the list of fish has names the game knows', function()
    check(#catches.fish > 100, 'only ' .. #catches.fish .. ' fish')
    same(fishing.find(catches, 'fish', 'moat c'), 'Moat Carp', 'the start of a name')
    same(fishing.find(catches, 'bait', 'moat carp'), nil, 'a fish as bait')
end)

test('it puts your rod and bait on, then casts', function()
    begin()
    ap('fish on')
    play(8)
    same(game.items.equipment.range, 1, 'rod')
    same(game.items.equipment.ammo, 2, 'bait')
    check(ordered('input /fish'), 'it does not cast')
end)

test('it counts what you catch, and stops at your limit', function()
    begin(2)
    ap('fish on')
    for _ = 1, 2 do
        play(8)
        for _, n in ipairs({56, 57, 58, 0}) do status(n) end
    end
    check(said('the number you wanted'), 'it goes on')
    local saved = require('lib/json').decode(read_file(windower.addon_path .. 'data/Tester_fishing.json'))
    same(saved.caught, 2, 'caught today')
end)

test('a fish you did not pick is let go', function()
    begin()
    ap('fish on')
    play(8)
    status(56)
    status(57)
    bite(707)
    play(5)
    local p = check(packets_sent[#packets_sent], 'it sends nothing')
    same(p.id, 0x110, 'packet')
    same(p.data:byte(9), 200, 'stamina, 200 lets go')
end)

test('the fish you picked is reeled in', function()
    begin()
    ap('fish on')
    play(8)
    status(56)
    status(57)
    bite(2300, 12, 10, 320) -- what a Moat Carp is like on this rod
    play(40)
    local p = check(packets_sent[#packets_sent], 'it sends nothing')
    same(p.id, 0x110, 'packet')
    same(p.data:byte(9), 0, 'stamina, 0 is a catch')
    same(p.data:byte(17), 7, 'the number that came with the bite')
end)

test('it says in chat what it is doing, like the fisher addon', function()
    begin(3)
    ap('fish on')
    check(said('Started fishing %(stop after 3%)'), 'no start line')
    check(said('Fishing fatigue %d+/200, resets in %d+h%d+m'), 'no fatigue at the start')
    play(8)
    status(56)
    status(57)
    bite(707)
    check(said('Hooked: '), 'no hooked line')
    check(said('Letting it go in 3 seconds'), 'no letting go line')
    bite(2300, 12, 10, 320)
    check(said('Hooked: Moat Carp'), 'it does not name the fish')
    check(said('Catching in %d+ seconds'), 'no catching line')
    clear()
    for _, n in ipairs({58, 0}) do status(n) end
    check(said('2 more to catch'), 'no count down')
    check(said('Fishing fatigue %d+/200'), 'no fatigue after a catch')
    check(said('Casting in 3 seconds'), 'no casting line')
end)

local function rod_on() play(0.5) return tostring(select(2, browse('GET', '/state'))):match('\nfishing\t1\t') ~= nil end
test('the fisher addon commands still work', function()
    begin()
    check(command('fisher add yellow globe'), 'AutoPilot does not answer //fisher')
    check(said('Keep: .*Yellow Globe'), 'add a fish')
    command('fisher add insect ball')
    check(said('Insect Ball is already on your bait list'), 'add a bait twice takes it off')
    command('fisher start 5')
    check(said('Stop after 5'), 'the limit')
    check(rod_on(), 'it does not start')
    check(not said('Not fishing'), 'its own fisher stop stopped it')
    play(3)
    check(rod_on(), 'something stopped it')
    command('fisher fatigue')
    check(said('Fishing fatigue %d+/200'), 'fatigue')
    command('fisher stop')
    check(not rod_on(), 'it does not stop')
    command('fisher')
    check(said('Fishing is part of AutoPilot now'), 'help')
end)

-- A line of the battle log, packet 0x029, like "Tester's fishing skill rises 0.2 points".
local function message(id, skill, amount, about)
    about = about or ME
    fire('incoming chunk', 0x029, bytes(0, 4) .. bytes(about, 4) .. bytes(about, 4) .. bytes(skill, 4) .. bytes(amount, 4) .. bytes(1, 2) .. bytes(1, 2) .. bytes(id, 2) .. bytes(0, 2), '', false)
end
local function page_rows() return select(2, browse('GET', '/state')) end

test('it lists your skill-ups', function()
    begin()
    game.player.skills.fishing = 44
    ap('fish skill')
    check(said('Skill 44, no skill%-ups yet'), 'it does not say there are none')
    ap('fish on')
    play(8)
    status(56)
    status(57)
    bite(2300, 12, 10, 320)
    message(38, 48, 2)
    message(38, 49, 5) -- woodworking
    message(38, 48, 5, BUDDY) -- somebody else
    message(38, 48, 1)
    message(53, 48, 45)
    clear()
    ap('fish skill')
    check(said('%+0%.2  .*Moat Carp'), 'the first one is not listed with its fish')
    check(said('Skill 45, up 0%.3 in 2 skill%-ups'), 'the total is wrong')
    check(page_rows():find('skillup\t[%d:]+\t0%.1\t[^\n]*\nskillup\t[%d:]+\t0%.2\t'), 'the page does not get them, newest first')
    local shown
    for _, b in pairs(boxes) do shown = shown or b.text and b.text:find('up 0%.3 in 2') end
    check(shown, 'the box in the game does not show it')
    clear()
    ap('fish off')
    check(said('up 0%.3 in 2'), 'it does not say so when it stops')
end)

test('skill-ups by hand count too, and logging out starts again', function()
    message(38, 48, 1)
    clear()
    ap('fish skill')
    check(said('up 0%.4 in 3'), 'by hand does not count')
    fire('logout')
    fire('login', 'Tester')
    play(1)
    clear()
    ap('fish skill')
    check(said('no skill%-ups yet'), 'they are still there')
end)

test('the page gets the bait you have with you', function()
    begin()
    local function put(bag, slot, name, count, status) game.items[bag][slot] = {id = id_of('items', name), count = count, status = status or 0, slot = slot, bazaar = 0} end
    local function rows()
        local out = {}
        for _, b in ipairs(require('lib/json').decode(select(2, browse('GET', '/bait')))) do out[b.name] = b end
        return out
    end
    local satchel, wardrobe, was = game.items.satchel[1], game.items.wardrobe[1], game.items.satchel.enabled
    game.items.satchel.enabled = true
    carry(3, 'Insect Ball', 5, 5) -- on you
    carry(4, 'Insect Ball', 7, 25) -- in your bazaar
    put('wardrobe', 1, 'Minnow', 1)
    put('satchel', 1, 'Sardine Ball', 9)
    local got = rows()
    same(got['Insect Ball'].have, 17, 'two stacks, without the bazaar')
    same(got['Minnow'].have, 1, 'from a wardrobe')
    same(got['Sardine Ball'].have, 0, 'the satchel counts as ready')
    same(got['Sardine Ball'].stored, 9, 'in the satchel')
    same(got['Sardine Ball'].bag, 'satchel', 'which bag')
    same(got['Halcyon Rod'], nil, 'a rod as bait')
    game.items.satchel.enabled = false
    same(rows()['Sardine Ball'], nil, 'a satchel you cannot open')
    game.items.satchel[1], game.items.wardrobe[1], game.items.satchel.enabled = satchel, wardrobe, was
    for i = 1, 4 do empty(i) end
    same(select(2, browse('GET', '/bait')), '[]', 'no bait at all')
end)

test('it stops when something else happens', function()
    for what, how in pairs({
        ['you are in a fight'] = function() status(1) end,
        ['you zoned'] = function() fire('zone change', 291, 100) end,
        ['you changed job'] = function() fire('job change') end,
        ['something was used on you'] = function() act(5000, 1, 0, ME, {message = 1, param = 10}) end}) do
        begin()
        ap('fish on')
        play(5)
        how()
        play(0.5)
        check(said(what), 'it does not stop: ' .. what)
    end
end)

test('it stops without a rod or bait, and after casting for nothing', function()
    for slot, why in ipairs({'no fishing rod', 'no bait'}) do
        begin()
        empty(slot)
        ap('fish on')
        play(12)
        check(said(why), 'it does not say ' .. why)
    end
    begin()
    ap('fish on')
    play(30) -- the game never starts fishing
    check(said("you can't fish here"), 'it keeps trying')
end)

test('it does not start without a fish picked', function()
    begin()
    ap('fish clear')
    clear()
    ap('fish on')
    play(5)
    check(said('Pick a fish'), 'it does not say so')
    same(ordered('input /fish'), nil, 'casting')
end)
