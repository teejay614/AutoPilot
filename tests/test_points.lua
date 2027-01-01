-- Points an hour: what you get after each fight, how much that is an hour, and how far it is to the next level.
start_addon()
local points, displays = require('lib/points'), require('lib/displays')
local function box() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('^Points ') then return b.text end end end
local function packet(id, data) fire('incoming chunk', id, data, data, false, false) end
local function gains(id, one, two, who) packet(0x02D, '\0\0\0\0' .. bytes(who or ME, 4) .. bytes(0, 8) .. bytes(one, 4) .. bytes(two or 0, 4) .. bytes(id, 2) .. '\0\0') end
local function says(id, one, two) packet(0x029, '\0\0\0\0' .. bytes(ME, 4) .. bytes(ME, 4) .. bytes(one, 4) .. bytes(two or 0, 4) .. bytes(0, 4) .. bytes(id, 2) .. '\0\0') end
local function levels(level, exp, need, master, ep, ep_need)
    packet(0x061, ('\0'):rep(0x0D) .. bytes(level, 1) .. '\0\0' .. bytes(exp, 2) .. bytes(need, 2) .. ('\0'):rep(0x65 - 0x14) .. bytes(master, 1) .. '\0\0' .. bytes(ep, 4) .. bytes(ep_need, 4))
end
local function line(name) return (box() or ''):match('\n(' .. name .. '[^\n]*)') end

test('it starts on, and the box waits for the first points', function()
    same(displays.find('points').on, true, 'on')
    play(2)
    same(box(), nil, 'the box')
    gains(809, 500, 0, ME + 1)
    gains(692, 100) -- sparks are something else
    play(2)
    same(box(), nil, 'points of somebody else, and sparks')
end)

test('a line for each kind, with chains counted right, and no speed in the first minute', function()
    gains(810, 400, 6) gains(735, 3, 900) gains(371, 5000)
    play(2)
    check(line('Exemplar'):find('%.%.%.%s+400$'), box())
    check(line('Capacity'):find('%.%.%.%s+900'), box())
    check(line('Limit'):find('%.%.%.%s+5,000'), box())
    same(line('Exp'), nil, 'exp')
end)

test('Abyssea tells it in another way', function()
    says(8, 250) says(253, 300, 4)
    play(2)
    check(line('Exp'):find('550'), box())
end)

test('your merits and how long it is to the next master level', function()
    ap('points reset')
    play(1)
    same(box(), nil, 'after a reset')
    levels(99, 0, 0, 23, 1000, 11000)
    packet(0x063, '\0\0\0\0' .. bytes(2, 2) .. '\0\0' .. bytes(5000, 2) .. bytes(128 + 12, 2) .. bytes(30, 1) .. ('\0'):rep(3))
    gains(809, 100) gains(371, 100)
    play(2)
    check(line('Exemplar'):find('10,000 to ML 24$'), box())
    check(line('Limit'):find('12/30 merits$'), box())
    says(50, 13)
    for _ = 1, 10 do play(12) gains(809, 100) end
    play(1.1)
    check(line('Exemplar'):find('ML 24 in 20m$') or line('Exemplar'):find('ML 24 in 21m$'), box())
    check(line('Limit'):find('13/30 merits$'), box())
    fire('unhandled command', 'pw')
    play(0.2)
    check(said('1,100 exemplar points in'), 'it is not in chat')
end)

test('the speed is that of the last ten minutes, and a long break starts it again', function()
    local s, E = points.new(), 'exemplar points'
    points.add(s, E, 100, 0)
    same(points.speed(s, E, 59), nil, 'too early')
    for t = 60, 1200, 60 do points.add(s, E, 100, t) end
    same(points.speed(s, E, 1200), 6000, '100 a minute')
    for t = 1260, 1800, 60 do points.add(s, E, 200, t) end
    same(points.speed(s, E, 1800), 12000, 'twice as fast for ten minutes')
    same(points.speed(s, E, 2400), 0, 'after ten minutes without any')
    points.add(s, E, 100, 4000)
    same(points.speed(s, E, 4010), nil, 'it starts again')
    points.add(s, E, 100, 4060)
    same(points.speed(s, E, 4060), 6000, 'the break does not count')
    same(s.kinds[E].total, 100 + 2000 + 2000 + 200, 'the total goes on')
    same(points.short(950) .. ' ' .. points.short(45230) .. ' ' .. points.short(999960) .. ' ' .. points.short(1250000), '950 45.2k 1.00m 1.25m')
end)

test('the box goes away while you zone, and with its own command', function()
    check(box(), 'it was there')
    packet(0x00B, ('\0'):rep(28))
    play(1.1)
    same(box(), nil, 'while zoning')
    packet(0x00A, ('\0'):rep(0x104))
    play(1.1)
    check(box(), 'it is back')
    ap('points box') play(1.1)
    same(box(), nil, 'after //pw box')
    ap('points box') play(1.1)
    check(box(), 'on again')
end)

test('the scoreboard is in the same box, and gets its own back', function()
    local json = require('lib/json')
    local function pick(value) same(browse('POST', '/tool', json.encode({key = 'points', id = 'damage', value = value})), 200, 'damage') play(1.1) end
    local function own() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('^Name +DPS') then return b.text end end end
    add_mob({id = 5000, name = 'Test Crab'})
    ap('show scoreboard on') play(3)
    local env = displays.find('scoreboard').env
    env.dps_db:add_damage('Test Crab', 'Tester', 9000)
    env.dps_clock.clock = 10
    play(1.1)
    check(box():find('\n\nName +DPS +Pct +Total\nTester +900%.00'), box())
    same(own(), nil, 'its own box')
    command('pw reset') play(1.1)
    check(own() and not box(), 'only the damage before the first points')
    local n = 0
    for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('Name +DPS') then n = n + 1 end end
    same(n, 1, 'boxes with the damage')
    gains(809, 100) play(1.1)
    pick(false)
    check(own() and box() and not box():find('DPS'), 'two boxes')
    pick(true)
    check(not own() and box():find('DPS'), 'one again')
    local get_player = windower.ffxi.get_player
    windower.ffxi.get_player = function() end
    displays.find('points').env.redraw()
    windower.ffxi.get_player = get_player
    check(not own() and not box(), 'without a character')
    play(1.1)
    check(box():find('DPS'), 'back in the game')
    command('sb visible') play(1.1)
    check(not own() and not box():find('DPS'), 'hidden with //sb visible')
    command('sb visible') play(1.1)
    check(not own() and box():find('DPS'), 'and back')
    ap('show points off') play(1.1)
    check(own() and not box(), 'points off')
    ap('show points on') play(3)
    check(own(), 'the damage, before new points')
    ap('show scoreboard off') play(1.1)
    same(own(), nil, 'the scoreboard off')
end)
