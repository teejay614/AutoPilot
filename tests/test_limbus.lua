-- The Limbus finder: which floor you are on, what is near you, and what it remembers.
start_addon()
local displays, json = require('lib/displays'), require('lib/json')
local me = game.mobs[ME]
local FILE = windower.addon_path .. 'data/limbus.tsv'
local function go(zone, x, y, z)
    if game.zone ~= zone then
        game.zone = zone
        fire('zone change', zone, 0)
    end
    me.x, me.y, me.z = x, y, z or 0
    play(1.2)
end
local function box() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('^Limbus: ') then return b.text end end end
local function near(id, name, dx, dy, more)
    local m = {id = id, name = name, x = me.x + dx, y = me.y + dy, z = me.z}
    for k, v in pairs(more or {}) do m[k] = v end
    return add_mob(m)
end
local function bar(text) -- the bars the game draws
    local data = bytes(0, 0x24) .. bytes(2, 4) .. bytes(50, 4) .. text .. ('\0'):rep(16 - #text)
    fire('incoming chunk', 0x075, data .. ('\0'):rep(0xAC - #data), '', false, false)
end
local function state() return json.decode(select(2, browse('GET', '/duties'))).limbus end

test('it starts on, and stays quiet outside Limbus', function()
    same(displays.find('limbus').on, true, 'on')
    near(0x1026001, '???', 5, 0, {spawn_type = 2})
    play(3)
    check(not said('Limbus'), 'it said something')
    same(box(), nil, 'the box')
    game.mobs[0x1026001] = nil
end)

test('it knows every floor of Temenos, where you arrive and in the middle', function()
    local rows = {North = {376, {380, 180, 60, -140, -260, -460, -580}, {340, 220, 20, -100, -300, -420, -620}}, West = {96, {380, 180, 60, -140, -260, -460, -580}, {340, 220, 20, -100, -300, -420, -620}},
        East = {-184, {380, 180, 60, -140, -260, -460, -580}, {340, 220, 20, -100, -300, -420, -620}}, Central = {-520, {580, 260, 20, -296}, {540, 300, -20, -264}}}
    for tower, r in pairs(rows) do
        for i = 1, #r[2] do
            for _, x in ipairs({r[2][i], r[3][i]}) do
                go(37, x, r[1])
                check(box() and box():find('^Limbus: Temenos ' .. tower .. ' ' .. i .. '\n'), tower .. ' ' .. i .. ' is ' .. tostring(box()))
            end
        end
    end
    go(37, 580, 86)
    check(box():find('Temenos Entrance'), 'the entrance is ' .. box())
end)

test('it knows every floor of Apollyon where you arrive, and stays on it while you walk', function()
    local west = {N = {{-440, -88}, {-534, 171}, {-294, 171}, {-628, 497}, {-388, 498}}, S = {{-468, -625}, {-576, -428}, {-428, -385}, {-176, -628}}}
    go(38, 608, -600)
    check(box():find('Apollyon Entrance'), 'the entrance is ' .. box())
    for ns, floors in pairs(west) do
        for i, f in ipairs(floors) do
            for side, sign in pairs({W = 1, E = -1}) do
                go(38, 0, 5000) -- far from all of them
                go(38, f[1] * sign, f[2])
                check(box():find('^Limbus: Apollyon ' .. ns .. side .. ' ' .. i .. '\n'), ns .. side .. ' ' .. i .. ' is ' .. box())
            end
        end
    end
    go(38, -628, 497)
    for y = 480, 360, -40 do go(38, -600, y) end -- closer to the floor below on the map
    check(box():find('NW 4'), 'after walking it is ' .. box())
end)

test('what the game writes on the screen goes first, until you are moved', function()
    bar('NE_Floor_#5')
    play(1.2)
    check(box():find('NE 5'), 'it is ' .. box())
    play(12)
    go(38, -468, -625)
    check(box():find('SW 1'), 'after a jump it is ' .. box())
end)

test('a ??? near you is said once, with the floor and the way', function()
    go(37, -140, 376)
    clear()
    near(0x1025010, '???', 0, 20, {spawn_type = 2})
    play(5)
    check(said('Limbus: %?%?%? at Temenos North 4, 20 yalms N%.'), 'not said')
    local n = 0
    for _, line in ipairs(chat) do if line:find('Limbus') then n = n + 1 end end
    same(n, 1, 'times it was said')
    check(box():find('%?%?%?  North 4  20 yalms N'), 'the box: ' .. box())
end)

test('things that are far away, hidden or ordinary are left out', function()
    clear()
    near(0x1025011, '???', 60, 0, {spawn_type = 2})
    near(0x1025012, '???', 10, 0, {spawn_type = 2, valid_target = false})
    near(0x1025013, 'Temenos Orc', 10, 0)
    near(0x1025014, 'Orion', 10, 0) -- that one is from Apollyon
    play(3)
    check(not said('Limbus'), 'it said something')
    for id = 0x1025011, 0x1025014 do game.mobs[id] = nil end
end)

test('an NM is there with its job, and off the list when it dies', function()
    clear()
    local nm = near(0x1025020, 'Agoge', 10, 0)
    play(2)
    check(said('Agoge %(WAR%) at Temenos North 4, 10 yalms E'), 'not said')
    nm.hpp, nm.status = 0, 3
    play(2)
    check(said('Agoge %(WAR%) is dead'), 'its death is not said')
    check(not box():find('Agoge'), 'it is still in the box')
end)

test('the list is there on another floor, in a town, in the page and for Discord', function()
    go(37, 380, 96)
    check(box():find('%?%?%?  North 4  just now'), 'the box: ' .. box())
    go(291, 0, 0)
    same(box(), nil, 'the box outside Limbus')
    clear()
    command('limbus')
    play(0.5)
    check(said('%?%?%? at Temenos North 4, just now'), 'not in the list')
    same(state().finds[1].spot, 'North 4', 'on the page')
    local copied
    windower.copy_to_clipboard = function(text) copied = text end
    command('limbus copy')
    play(0.5)
    check(copied and copied:find('%?%?%? at Temenos North 4 %(just now%)'), 'copied: ' .. tostring(copied))
end)

test('it is still known after a restart, and what another window found is added', function()
    check(read_file(FILE):find('North 4'), 'not saved')
    ap('show limbus off')
    play(1)
    ap('show limbus on')
    play(1)
    same(#state().finds, 1, 'finds after a restart')
    local f = io.open(FILE, 'a')
    local now = os.time()
    f:write(('%d\t%d\t38\tNW 2\t???\t1.0\t2.0\t0.0\t%d\t%d\t0\t%d\n'):format(0x1026055, windower.ffxi.get_info().server, now, now, now))
    f:write(('%d\t%d\t38\tNW 3\t???\t1.0\t2.0\t0.0\t%d\t%d\t0\t%d\n'):format(0x1026056, windower.ffxi.get_info().server, 1000, 1000, 1000)) -- years old
    f:write(('%d\t%d\t38\tNW 4\t???\t1.0\t2.0\t0.0\t%d\t%d\t0\t%d\n'):format(0x1026057, 9999, now, now, now)) -- another server
    f:close()
    play(3)
    same(#state().finds, 2, 'finds with the one of the other window')
end)

test('a ??? that is gone when you come back is taken off', function()
    game.mobs[0x1025010] = nil
    go(37, -140, 376)
    clear()
    play(6)
    check(not said('is gone'), 'too soon: things take a moment to appear')
    play(8)
    check(said('The %?%?%? at Temenos North 4 is gone'), 'not said')
    same(#state().finds, 1, 'finds')
end)

test('the box and the chat lines can be turned off', function()
    command('limbus box')
    command('limbus tell')
    play(2)
    same(box(), nil, 'the box')
    clear()
    near(0x1025030, '???', 5, 0, {spawn_type = 2})
    play(3)
    check(not said('%?%?%?'), 'it is said')
    same(#state().finds, 2, 'finds')
end)

-- What other players reported, from Vana Portal
local portal = {}
local function report(server, more)
    local r = {area = 'temenos', tower = 'northern', floor = 4, server = server, spawnType = 'question', status = 'active', expired = false, enemyDisplay = '???', minutesSinceUpdate = 90.5}
    for k, v in pairs(more or {}) do r[k] = v end
    return r
end
local function asked_portal()
    local n = 0
    for _, a in ipairs(asked) do if a.path:find('^vana%-portal') then n = n + 1 portal.text = a.text end end
    return n
end
ffxiah = function(path) if path == 'vana-portal/api/v1/reports' then return portal.answer end end
local OK = 'HTTP/1.1 200 OK\r\nContent-Type: application/json\r\n\r\n'

test('what other players found is only read while the page is open, and shows your server', function()
    local mine = require('resources').servers[windower.ffxi.get_info().server].en
    portal.answer = OK .. json.encode({success = true, data = json.list({report(mine), report('Elsewhere', {floor = 1}),
        report(mine, {area = 'apollyon', tower = 'se', floor = 2, spawnType = 'nm', enemyDisplay = 'Foire', job = 'PUP', minutesSinceUpdate = 5}),
        report(mine, {status = 'killed', floor = 5}), report(mine, {expired = true, floor = 6}), report(mine, {tower = 'basement'}), 'nonsense'})})
    asked = {}
    play(400) -- long after what the tests above asked for
    same(asked_portal(), 0, 'times it asked with the page closed')
    check(not state().others.known, 'it has them before it asked')
    play(10)
    local o = state().others
    same(asked_portal(), 1, 'times it asked')
    same(o.server, mine, 'the server')
    same(#o.list, 2, 'reports')
    same(o.list[1].name .. ' ' .. o.list[1].area .. ' ' .. o.list[1].spot .. ' ' .. o.list[1].ago, 'Foire (PUP) Apollyon SE 2 5m ago', 'the newest')
    same(o.list[2].name .. ' ' .. o.list[2].spot .. ' ' .. o.list[2].ago, '??? North 4 1h 30m ago', 'the other')
    check(not portal.text:find(mine) and not portal.text:find('Tester') and not portal.text:find('Cookie'), 'it tells the site about you: ' .. portal.text)
end)

test('it waits five minutes, and keeps the old reports when the site has trouble', function()
    play(60)
    state()
    play(5)
    same(asked_portal(), 1, 'times it asked within five minutes')
    for i, bad in ipairs({'HTTP/1.1 503 Busy\r\n\r\n', OK .. '<html>', OK .. '{"data":5}'}) do
        portal.answer = bad
        play(310)
        state()
        play(10)
        local o = state().others
        same(asked_portal(), i + 1, 'times it asked')
        same(#o.list, 2, 'reports after ' .. bad)
        check(o.problem, 'no problem after ' .. bad)
    end
end)

test('it can be turned off', function()
    displays.find('limbus').env.settings.others = false
    asked = {}
    play(310)
    same(state().others, nil, 'reports')
    play(5)
    same(asked_portal(), 0, 'times it asked')
end)
