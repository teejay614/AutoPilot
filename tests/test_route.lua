-- A route: recording it by walking, and walking it again. Here running really moves you, and walls stop you.
start_addon()
local json = require('lib/json')
local FILE = windower.addon_path .. 'data/Tester_routes.json'
local MORIMAR, OTHER = 291, 126 -- numbers of two zones that are no towns
local SPEED = 6 -- yalms a second
local me = game.mobs[ME]
local walls = {} -- {x1, y1, x2, y2}: ground you can't go on

local function blocked(x, y)
    for _, w in ipairs(walls) do if x > w[1] and x < w[3] and y > w[2] and y < w[4] then return true end end
end
local function place(x, y) -- you are here now
    me.x, me.y = x, y
    for id, m in pairs(game.mobs) do if id ~= ME then m.distance = (m.x - x) ^ 2 + (m.y - y) ^ 2 end end
end
local seen -- where you were each moment
-- Lets time go by with you running where AutoPilot says, until done() is true.
local function live(seconds, done)
    local till = game.clock + seconds
    while game.clock < till do
        local before = game.clock
        play(0.1)
        if type(running) == 'number' then
            local far = SPEED * (game.clock - before)
            local x, y = me.x + math.cos(running) * far, me.y - math.sin(running) * far
            if not blocked(x, y) then place(x, y) end
        end
        for _, p in ipairs(packets_sent) do if p.incoming and p.id == 0x058 and game.mobs[5000] then game.target = 5000 end end -- your cursor
        seen[#seen + 1] = {x = me.x, y = me.y}
        if done and done() then return true end
    end
    return false
end
-- You walk through these places yourself.
local function walk(...)
    for _, p in ipairs({...}) do
        while math.abs(me.x - p[1]) + math.abs(me.y - p[2]) > 0.01 do
            local dx, dy = p[1] - me.x, p[2] - me.y
            local d = math.sqrt(dx * dx + dy * dy)
            local f = math.min(1, 0.6 / d)
            place(me.x + dx * f, me.y + dy * f)
            play(0.1)
        end
    end
end
local function near(x, y, yalms) return function() return (me.x - x) ^ 2 + (me.y - y) ^ 2 < (yalms or 3) ^ 2 end end
local function been(x, y, yalms) for _, p in ipairs(seen) do if (p.x - x) ^ 2 + (p.y - y) ^ 2 < (yalms or 3) ^ 2 then return true end end return false end
local function box() return browse('GET', '/state') and select(2, browse('GET', '/state')) end
local function saved() return json.decode(read_file(FILE)) end
local function walking() return box():find('\nroute\twalk\t') ~= nil end

local function begin()
    game.zone, game.player.status, me.status, me.z = MORIMAR, 0, 0, 0
    become('WAR', 'SAM')
    game.spells, game.party.p1, game.mobs[BUDDY], game.mobs[5000], game.mobs[5001] = {}, nil, nil, nil, nil
    game.party.party1_count = 1
    stop_fighting()
    health(nil, 100)
    walls, seen, running = {}, {}, false
    place(0, 0)
    for _, l in ipairs({'on', 'off', 'follow off', 'fight any', 'range 20', 'run on', 'camp off', 'pull off', 'trust off', 'enemy clear', 'combat on', 'ws off', 'ja off'}) do ap(l) end
    play(6)
    for _, r in ipairs(json.decode(select(2, browse('GET', '/routes'))).routes) do ap('route delete ' .. r.name) end
    clear()
end
local function record(name, ...)
    ap('route record ' .. name)
    walk(...)
    ap('route stop')
end
local function loop() record('Square', {40, 0}, {40, 40}, {0, 40}, {0, 0}) end
local function enemy(x, y, more)
    local m = add_mob({id = 5000, name = 'Test Crab', far = 1})
    m.x, m.y = x, y
    for k, v in pairs(more or {}) do m[k] = v end
    place(me.x, me.y)
    return m
end
local function attacked() -- an attack sent since the last clear()
    for _, p in ipairs(packets_sent) do if not p.incoming and p.id == 0x01A and p.data:byte(11) == 2 then return true end end
    return false
end

test('you record a route with Auto off, and it is kept in a file', function()
    begin()
    loop()
    check(said('Saved Square: 1%d%d yalms, a loop'), 'it does not say it was saved')
    local r = saved().routes[1]
    same(r.name, 'Square', 'name')
    same(r.zone, MORIMAR, 'zone')
    same(r.loop, true, 'loop')
    check(#r.points > 40 and #r.points < 60, #r.points .. ' points')
    ap('route')
    check(said('Routes here: Square'), 'it is not in the list')
    same(running, false, 'it runs')
end)

test('it walks a loop again and again, with Auto on, and says where it is', function()
    begin()
    loop()
    ap('route start square')
    check(said('Auto ON'), 'Auto is not on')
    check(live(12, near(40, 20)), 'it does not walk')
    check(box():find('Route: point %d+ of %d+, looking for enemies'), 'the box does not say so')
    check(live(30, near(0, 20)), 'it does not go round')
    check(live(30, near(40, 20)), 'it stops after one round')
    check(not been(20, 20, 10), 'it cuts through the middle')
    ap('route stop')
    play(0.5)
    same(running, false, 'still running')
    check(said('Route Square stopped'), 'it does not say it stopped')
end)

test('a path that does not end where it started is walked there and back', function()
    begin()
    record('Path', {40, 0}, {40, 40})
    check(said('there and back'), 'it takes it for a loop')
    place(38, 38)
    play(1)
    ap('route start Path')
    check(live(10, near(40, 40)), 'it does not go to the end')
    seen = {}
    check(live(30, near(0, 0)), 'it does not walk back')
    check(been(40, 2), 'it cuts the corner')
    check(live(30, near(40, 40)), 'it does not go again')
end)

test('it fights what is near, and goes back the way it came to where it left', function()
    begin()
    loop()
    local m = enemy(20, -15)
    ap('route start')
    check(live(10, attacked), 'it does not attack')
    local left = {x = me.x, y = me.y}
    fight(m)
    check(live(10, function() return math.sqrt(m.distance) < 4 end), 'it does not run to it')
    check(not box():find('looking for enemies'), 'the box talks of the route in a fight')
    place(35, -15) -- the fight moved, with a wall between here and the path
    for x = 21, 35, 1 do place(x, -15) play(0.1) end
    walls = {{24, -13, 60, -2}}
    game.mobs[5000] = nil
    stop_fighting()
    seen = {}
    check(live(20, function() return box():find('going back to the path') end), 'it does not say it goes back')
    check(live(25, near(left.x, left.y, 2.5)), 'it does not go back to where it left')
    check(live(30, near(40, 20)), 'it does not carry on')
    check(walking(), 'it stopped')
end)

test('it leaves alone what others claimed, and what is far from the path', function()
    begin()
    loop()
    local m = enemy(20, -10, {claim_id = 0x100999, status = 1})
    ap('route start')
    check(live(12, near(40, 20)), 'it does not walk on')
    check(not attacked(), 'it attacks an enemy somebody else has')
    ap('route stop')
    begin()
    loop()
    m = enemy(20, -10)
    ap('range 15')
    ap('route start')
    check(live(10, attacked), 'it does not attack')
    fight(m)
    live(1)
    m.x, m.y = 20, -45 -- it ran off
    place(20, -25)
    clear()
    live(3)
    check(did('^/attack off'), 'it runs after it')
end)

test('a route rests when your HP is low, without starting fights, and goes on when it is back', function()
    begin()
    loop()
    ap('route start')
    live(2)
    health(nil, 60)
    enemy(me.x + 8, 5)
    clear()
    live(1)
    local x = me.x
    live(5)
    same(me.x, x, 'it walks on')
    check(not attacked(), 'it starts a fight')
    check(box():find('waiting for HP, 60%%'), 'it does not say why')
    health(nil, 80)
    live(2)
    same(me.x, x, 'it does not wait until your HP is back')
    game.mobs[5000] = nil
    health(nil, 95)
    check(live(20, near(40, 20)), 'it does not go on')
end)

test('a route stops for good when HP is very low, or does not come back', function()
    begin()
    loop()
    ap('route start')
    live(2)
    health(nil, 20)
    live(1)
    check(said('Route Square stopped: your HP is at 20%%'), 'it goes on')
    health(nil, 100)
    live(2)
    same(running, false, 'it starts again by itself')
    ap('route start')
    live(1)
    health(nil, 50)
    live(200)
    check(said('your HP did not come back'), 'it waits for ever')
end)

test('a route stops when you are knocked out, and stays stopped after a raise', function()
    begin()
    loop()
    ap('route start')
    live(2)
    game.player.status = 2
    health(nil, 0)
    live(1)
    check(said('Route Square stopped: you are knocked out'), 'it does not stop')
    game.player.status = 0
    health(nil, 100)
    live(5)
    same(running, false, 'it runs after a raise')
    check(not walking(), 'the route goes on')
end)

test('a route stops when you zone, also with Auto staying on', function()
    begin()
    loop()
    ap('zone off')
    ap('route start')
    live(2)
    game.zone = OTHER
    fire('zone change', OTHER, MORIMAR)
    check(said('Route Square stopped: you zoned'), 'it does not stop')
    live(8)
    same(running, false, 'it runs in the next zone')
    clear()
    ap('route start Square')
    check(said('Square is a route in .+, and you are in'), 'it starts a route from another zone')
    same(running, false, 'it runs')
    ap('zone on')
end)

test('a route stops when Auto goes off, and when something breaks', function()
    begin()
    loop()
    ap('route start')
    live(2)
    ap('off')
    same(running, false, 'it runs with Auto off')
    check(said('Route Square stopped: Auto is off'), 'it does not say so')
    ap('on')
    live(2)
    same(running, false, 'it goes on when Auto is back on')
    ap('route start')
    live(1)
    check(type(running) == 'number', 'it does not run')
    local get = windower.ffxi.get_mob_array
    windower.ffxi.get_mob_array = function() error('broken') end
    pcall(play, 1)
    windower.ffxi.get_mob_array = get
    for i = #errors, 1, -1 do errors[i] = nil end -- this one was on purpose
    same(running, false, 'it runs on when something broke')
    play(1)
    check(not walking(), 'the route goes on')
end)

test('a route stops when it is stuck', function()
    begin()
    loop()
    walls = {{20, -30, 25, 30}}
    ap('route start')
    check(live(30, function() return said('stopped: stuck') end), 'it never gives up')
    check(been(19.5, 0, 1.5), 'it did not get to the wall')
    live(1)
    same(running, false, 'still running')
end)

test('something small in the way is walked around', function()
    begin()
    loop()
    walls = {{20, -2, 21, 1}}
    ap('route start')
    check(live(30, near(40, 20)), 'it does not get past')
end)

test('it will not start on Passive, without enemies on your list, in a town, too far away or while you follow somebody', function()
    begin()
    loop()
    local function no(what, line)
        clear()
        ap('route start')
        check(said(line), what .. ': it does not say why')
        check(not walking(), what .. ': it starts')
        play(0.3)
        same(running, false, what .. ': it runs')
    end
    ap('fight party')
    no('Passive', 'Attack is on Passive')
    ap('fight list')
    no('empty list', 'no enemy on your list')
    ap('enemy never Test Crab')
    no('only never', 'no enemy on your list')
    ap('fight any')
    ap('run off')
    no('not running', 'Run to the enemy')
    ap('run on')
    place(-40, 0)
    no('far away', '40 yalms away. Walk to it first')
    place(0, 0)
    me.z = 20
    no('another level', 'not on this level')
    me.z = 0
    ap('follow Buddy')
    no('following', 'You are following Buddy')
    ap('follow off')
    play(1)
    ap('route start')
    live(1)
    check(walking(), 'it does not start when all is well')
    ap('fight party')
    live(1)
    check(not walking(), 'it goes on when you switch to Passive')
end)

test('a route waits while trusts can be called', function()
    begin()
    loop()
    game.spells[id_of('spells', 'Joachim')] = true
    ap('trust add Joachim')
    ap('trust on')
    ap('route start')
    local called = live(6, function() return did('^/ma "Joachim"') end)
    check(called, 'it does not call')
    check(me.x < 1, 'it walked off first')
    add_friend('p1', BUDDY, 'Joachim').mob.is_npc = true
    check(live(20, near(40, 0)), 'it does not go on')
    ap('trust clear')
end)

test('your camp is left alone on a route, and is where you stop', function()
    begin()
    loop()
    ap('camp 5')
    ap('camp on')
    ap('route start')
    live(8, near(40, 5))
    enemy(40, 15)
    clear()
    check(live(5, attacked), 'the camp keeps it from fighting along the route')
    game.mobs[5000] = nil
    ap('route stop')
    play(1)
    check(box():find('\ncamp\t0'), 'the camp is somewhere else')
    ap('camp off')
end)

test('recording ends when you zone, and leaves off what is close to the zone line', function()
    begin()
    ap('route record Way out')
    walk({80, 0})
    fire('zone change', OTHER, MORIMAR)
    check(said('Recording stopped, you zoned'), 'it does not say so')
    local points = saved().routes[1].points
    check(points[#points][1] < 50.5 and points[#points][1] > 44, 'the last point is at ' .. points[#points][1])
    begin()
    ap('route record Short')
    walk({25, 0})
    fire('zone change', OTHER, MORIMAR)
    check(said('Short is too short, so it is not saved'), 'it keeps a few steps next to a zone line')
end)

test('recording ends where the game moves you somewhere else', function()
    begin()
    ap('route record Warped')
    walk({40, 0})
    place(400, 300)
    play(1)
    check(said('Recording stopped, as the game moved you'), 'it goes on')
    local points = saved().routes[1].points
    check(points[#points][1] < 41, 'the place you were moved to is on it')
end)

test('routes are renamed and deleted, and names are not used twice', function()
    begin()
    loop()
    clear()
    ap('route record square')
    check(said('You have a route called square here already'), 'two with one name')
    ap('route rename Square to Matamata loop')
    same(saved().routes[1].name, 'Matamata loop', 'name')
    ap('route delete matamata loop')
    same(#saved().routes, 0, 'routes left')
end)

test('a damaged file is put aside, and one bad route does not take the others with it', function()
    begin()
    loop()
    local good = saved().routes[1]
    fire('logout')
    local f = io.open(FILE, 'wb')
    f:write('{"routes": [{"na')
    f:close()
    clear()
    play(1)
    ap('route')
    check(said('could not be read'), 'it does not say so')
    check(said('Routes here: none'), 'it made something of it')
    check(read_file(FILE .. '.damaged'), 'the old file is gone')
    fire('logout')
    f = io.open(FILE, 'wb')
    f:write(json.encode({routes = {{name = 'Bad', zone = MORIMAR, points = {{0, 0, 0}, {500, 0, 0}}}, {name = 'Worse', zone = MORIMAR, points = 'x'}, good}}))
    f:close()
    clear()
    play(1)
    ap('route')
    check(said('2 of your routes could not be read'), 'it does not say two are bad')
    check(said('Routes here: Square'), 'the good one is gone')
end)

test('the page records, starts, renames, stops and deletes', function()
    begin()
    same(browse('POST', '/route', 'record\tFrom the page'), 200, 'record')
    walk({30, 0})
    check(box():find('\nroute\trecord\tFrom the page\t'), 'the page does not hear it records')
    same(browse('POST', '/route', 'stop'), 200, 'stop')
    local r = json.decode(select(2, browse('GET', '/routes'))).routes[1]
    same(r.name, 'From the page', 'name')
    same(r.here, true, 'here')
    same(browse('POST', '/route', 'rename\tFrom the page\tPath'), 200, 'rename')
    same(browse('POST', '/route', 'start\tNo such'), 400, 'start one that is not there')
    same(browse('POST', '/route', 'start\tPath'), 200, 'start')
    live(1)
    check(walking(), 'it does not walk')
    same(browse('POST', '/route', 'delete\tPath'), 400, 'delete while walking')
    same(browse('POST', '/route', 'stop'), 200, 'stop walking')
    same(browse('POST', '/route', 'delete\tPath'), 200, 'delete')
end)
