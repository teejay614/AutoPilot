-- A route you walk once, and AutoPilot walks again and again, looking for enemies along the way. For //ap route and the Combat page.
-- It only knows the ground you walked: Windower doesn't say where walls, drops and zone lines are. So it keeps to your path, and
-- after a fight it goes back the way it came. It walks with Windower's own run, like everything else here.
-- Kept for each character in data/NAME_routes.json.
local json = require('lib/json')
local files = require('lib/files')
local support = require('lib/support')
local route = {}

local atan2, sqrt, abs, pi = math.atan2, math.sqrt, math.abs, math.pi
local STEP = 3            -- yalms between the points of a route
local MOST = 3000         -- points in one route, about 9000 yalms
local ROUTES = 200        -- routes for one character
local SHORTEST = 20       -- yalms: less than this isn't a route
local CLOSED = 8          -- yalms: a path that ends this close to its start is a loop
local ZONE_CLEAR = 30     -- yalms around where you zoned that are left off
local NEAREST = 15        -- yalms: the route has to be this close when you start
local TALL = 8            -- yalms up or down: further than this you are on another level
local THERE = 2           -- yalms: close enough to a point to go on to the next
local AROUND = 20         -- points before and after yours that enemies are measured from
local REST, RESTED = 75, 90 -- % HP: below the first it waits, until it is at the second
local DANGER = 25         -- % HP: below this the route stops
local PATIENCE = 180      -- seconds to wait for HP, or for an enemy that is on you but doesn't come
local AFTER_PICK = 1      -- seconds to stand still after it picked an enemy
local NO_CLOSER, ASIDE, TRIES = 3, 0.6, 3 -- seconds without getting closer, seconds to step aside, and how often before it stops
local JUMP, FASTEST = 10, 25 -- yalms, and yalms a second: more than this is not walking, so the game moved you

local given = {}
local owner, list, chosen = nil, {}, {} -- list: {name, zone, loop, points = {{x, y, z}...}}. chosen[zone] = the one you started last there
local rec, run     -- the recording and the route going on, or nil
local at           -- where you were a moment ago: {x, y, z, now}
local rev = 0      -- goes up when the routes change, so the page reads them again

-- g: tell(text) for chat and the recent list, shared, profile(), turn_on() = turns Auto on, following() = who you follow,
-- zone() = number of the zone, zone_name(number), town(number)
function route.setup(g) given = g end

local function gap(a, b) return sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end
local function length(points)
    local sum = 0
    for i = 2, #points do sum = sum + gap(points[i - 1], points[i]) end
    return sum
end

------------------------------------------------------------------ the file

local function path(name) return windower.addon_path .. 'data/' .. name .. '_routes.json' end

local function number(x) return type(x) == 'number' and x == x and abs(x) < 1e5 end
-- One route out of the file, or nil if something is wrong with it.
local function good(r)
    if type(r) ~= 'table' or type(r.name) ~= 'string' or type(r.zone) ~= 'number' or type(r.points) ~= 'table' or #r.points < 2 or #r.points > MOST then return end
    local points = {}
    for i, p in ipairs(r.points) do
        if type(p) ~= 'table' or not (number(p[1]) and number(p[2]) and number(p[3])) then return end
        points[i] = {x = p[1], y = p[2], z = p[3]}
        if i > 1 and gap(points[i - 1], points[i]) > 2 * JUMP then return end -- nobody walked that
    end
    if #points < 2 then return end
    return {name = r.name, zone = r.zone, loop = r.loop == true and gap(points[1], points[#points]) <= CLOSED, points = points}
end

-- Reads the routes of this character, once.
local function open(name)
    if not name or name == owner then return end
    owner, list, chosen, rev = name, {}, {}, rev + 1
    local text = files.read(path(name))
    local t = files.read_json(path(name))
    local bad = 0
    for _, r in ipairs(type(t.routes) == 'table' and t.routes or {}) do
        local x = good(r)
        if x then list[#list + 1] = x else bad = bad + 1 end
    end
    for zone, x in pairs(type(t.chosen) == 'table' and t.chosen or {}) do
        if tonumber(zone) and type(x) == 'string' then chosen[tonumber(zone)] = x end
    end
    if bad > 0 then -- the next save leaves these out, so keep the file as it was
        files.write(path(name) .. '.damaged', text)
        given.tell(('%d of your routes could not be read. The file is kept as %s_routes.json.damaged'):format(bad, name))
    end
end

local function save()
    rev = rev + 1
    local routes, last = json.list({}), {}
    for i, r in ipairs(list) do
        local points = json.list({})
        for j, p in ipairs(r.points) do points[j] = json.list({math.floor(p.x * 10 + 0.5) / 10, math.floor(p.y * 10 + 0.5) / 10, math.floor(p.z * 10 + 0.5) / 10}) end
        routes[i] = {name = r.name, zone = r.zone, loop = r.loop, points = points}
    end
    for zone, name in pairs(chosen) do last[tostring(zone)] = name end
    if not files.write(path(owner), json.encode({routes = routes, chosen = last})) then given.tell("Couldn't save your routes in AutoPilot/data") end
end

-- The route in this zone with that name, and its place in the list.
local function find(name, zone)
    for i, r in ipairs(list) do if r.zone == zone and r.name:lower() == name:lower() then return r, i end end
end

-- A name that can be kept, or nil and what is wrong with it.
local function fit(name, zone)
    name = (name or ''):gsub('%c', ' '):match('^%s*(.-)%s*$')
    if name == '' then return nil, 'Give the route a name' end
    if #name > 30 then return nil, 'That name is too long' end
    if find(name, zone) then return nil, 'You have a route called ' .. name .. ' here already' end
    return name
end

------------------------------------------------------------------ recording

local function record(name)
    local zone = given.zone()
    if run then return 'Stop the route first: //ap route stop' end
    if rec then return 'Already recording ' .. rec.name .. '. //ap route stop when you are done' end
    if #list >= ROUTES then return 'You have ' .. ROUTES .. ' routes. Delete one first' end
    if (name or '') == '' then -- the first free number
        local n = 1
        while find('Route ' .. n, zone) do n = n + 1 end
        name = 'Route ' .. n
    end
    local fine, problem = fit(name, zone)
    if not fine then return problem end
    rec = {name = fine, zone = zone, points = {}}
    return 'Recording ' .. fine .. '. Walk your route, then type //ap route stop. End where you started for a loop'
end

-- The longest part of the path that stays clear of a place.
local function clear_of(points, place)
    local best, now = {}, {}
    for _, p in ipairs(points) do
        if gap(p, place) > ZONE_CLEAR then
            now[#now + 1] = p
            if #now > #best then best = now end
        else now = {} end
    end
    return best
end

-- Ends the recording and keeps it. why: what ended it, if it wasn't you. line: where you zoned.
local function finish(why, line)
    local r = rec
    rec = nil
    if not r then return end
    local points = r.points
    if not line and at and #points > 0 and gap(at, points[#points]) > 0.5 then points[#points + 1] = {x = at.x, y = at.y, z = at.z} end
    if line then points = clear_of(points, line) end
    local first, last = points[1], points[#points]
    local long, start = length(points), why and 'Recording stopped, ' .. why .. '. ' or ''
    if #points < 2 or long < SHORTEST then return start .. r.name .. ' is too short, so it is not saved' end
    r.points, r.loop = points, long > 3 * CLOSED and gap(first, last) <= CLOSED and abs(first.z - last.z) < TALL
    list[#list + 1], chosen[r.zone] = r, r.name
    save()
    return ('%sSaved %s: %.0f yalms, %s. //ap route start to walk it'):format(start, r.name, long, r.loop and 'a loop' or 'there and back')
end

------------------------------------------------------------------ walking it

-- Why a route can't go with these settings, or nil.
local function wrong(p)
    local v = p.move
    if v.engage ~= 'list' and v.engage ~= 'any' then
        local names = {off = 'Off', target = 'your target', party = 'Passive', assist = 'Assist'}
        return ('Attack is on %s, so it would only walk about. Set it to Selective or Aggressive: //ap fight list, or //ap fight any'):format(names[v.engage] or v.engage)
    end
    if v.engage == 'list' then
        local some
        for _, e in ipairs(v.enemies) do some = some or not e.never end
        if not some then return 'Attack is on Selective, but there is no enemy on your list. Add one first: //ap enemy add' end
    end
    if p.priority.combat == false then return 'Combat is switched off on the Priorities page' end
    if not v.run then return '"Run to the enemy" is off, so it could not get to them. Turn it on first: //ap run on' end
end

local function mark_near() -- the points close to yours on the route
    local near, points, n = {}, run.points, #run.points
    for i = run.i - AROUND, run.i + AROUND do
        local p = points[run.loop and (i - 1) % n + 1 or i]
        if p then near[#near + 1] = p end
    end
    run.near = near
end

-- Starts a route, the one you name or the last one here. me: where you are. Returns what to say, and whether it goes.
local function start(name, me, status, profile)
    local zone = given.zone()
    if rec then return 'You are still recording ' .. rec.name .. '. Type //ap route stop first' end
    if (name or '') == '' then
        local only, n = nil, 0
        for _, r in ipairs(list) do if r.zone == zone then only, n = r, n + 1 end end
        local last = chosen[zone] and find(chosen[zone], zone)
        if n == 0 then return 'No route here yet. //ap route record <name> to make one' end
        if not last and n > 1 then return 'Which one? //ap route start <name>' end
        name = (last or only).name
    end
    local r = find(name, zone)
    if not r then
        for _, x in ipairs(list) do
            if x.name:lower() == name:lower() then return ('%s is a route in %s, and you are in %s'):format(x.name, given.zone_name(x.zone), given.zone_name(zone)) end
        end
        return 'No route called ' .. name .. ' here'
    end
    if given.town(zone) then return 'Not in town' end
    if given.following() then return 'You are following ' .. given.following() .. '. Stop that first: //ap follow off' end
    if status == 2 or status == 3 then return 'You are knocked out' end
    if status ~= 0 and status ~= 1 then return 'Stand up, or get off your mount first' end
    local problem = wrong(profile)
    if problem then return problem end
    local best, far
    for i, p in ipairs(r.points) do
        local d = gap(p, me)
        if abs(p.z - me.z) <= TALL and (not far or d < far) then best, far = i, d end
    end
    if not best or far > NEAREST then
        return ('%s is %s. Walk to it first, within %d yalms'):format(r.name, best and ('%.0f yalms away'):format(far) or 'not on this level', NEAREST)
    end
    run = {name = r.name, zone = zone, loop = r.loop, points = r.points, i = best, way = 1, trail = {}, spot = {x = me.x, y = me.y, z = me.z}, w = {}}
    mark_near()
    if chosen[zone] ~= r.name then chosen[zone] = r.name save() end
    return ('Walking %s from point %d of %d. Stay at the keyboard. //ap route stop ends it'):format(r.name, best, #r.points), true
end

function route.on() return run ~= nil end
-- Whether it is the route that makes you run right now.
function route.walking() return run ~= nil and run.walking == true end

-- Ends the route, and says why.
function route.stop(why)
    if not run then return end
    local name = run.name
    run = nil
    given.shared.camp = nil -- if you use a camp, it is where you are now
    local text = 'Route ' .. name .. ' stopped' .. (why and ': ' .. why or '')
    given.tell(text)
    return text
end

-- For the snapshot: the part of the route you are at, and whether it is resting. Enemies are only picked near it.
function route.seen() return run and {near = run.near, rest = run.resting} or nil end

-- Remember the ground you covered since you left the path, to go back the same way. Going round in circles is left out.
local function leave_trail(me)
    local t = run.trail
    if #t == 0 then
        if gap(me, run.spot) < 1 then return end
        t[1] = run.spot
    end
    if gap(me, t[#t]) < STEP then return end
    for i, p in ipairs(t) do
        if gap(me, p) < STEP and abs(me.z - p.z) < TALL then
            for j = #t, i + 1, -1 do t[j] = nil end
            return
        end
    end
    t[#t + 1] = {x = me.x, y = me.y, z = me.z}
end

-- Call this every time, before anything moves you. It records, and it stops the route when something is wrong.
function route.look(s, profile)
    open(s.player.name)
    local me, before = s.me, at
    at = {x = me.x, y = me.y, z = me.z, now = s.now}
    if not rec and not run then return end
    local zone = given.zone()
    if zone ~= (rec or run).zone then at = before return route.zoned() end
    local jumped = before and gap(me, before) > JUMP + FASTEST * math.max(0, s.now - before.now)
        or rec and rec.points[1] and gap(me, rec.points[#rec.points]) > 2 * JUMP -- the game stood still, so nobody knows what is in between
    if rec then
        local points = rec.points
        local last = points[#points]
        if jumped then
            at = before
            given.tell(finish('as the game moved you'))
        elseif not last or gap(me, last) >= STEP then
            points[#points + 1] = {x = me.x, y = me.y, z = me.z}
            if #points >= MOST then given.tell(finish('as this is as long as a route can be')) end
        end
        return
    end
    local status = s.player.status
    local problem = not s.on and 'Auto is off' or (status == 2 or status == 3 or s.hpp <= 0) and 'you are knocked out' or jumped and 'the game moved you'
        or s.hpp < DANGER and ('your HP is at %d%%'):format(s.hpp) or given.following() and 'you are following ' .. given.following() or wrong(profile)
    if problem then return route.stop(problem) end
    if s.picked then run.picked = s.now end
    if s.hpp < REST then run.resting = true elseif s.hpp >= RESTED then run.resting = nil end
    if not run.walking then leave_trail(me) end
    run.walking, run.text = false, nil -- until route.step says so
end

-- Run to a point. Something in the way: a small step aside, left then right. Returns the angle, or nil when it gives up.
local function head_for(me, p, now)
    local w, d = run.w, gap(me, p)
    local toward = atan2(p.y - me.y, p.x - me.x)
    if w.p ~= p then w = {p = p, tries = 0} run.w = w end
    if w.aside and now >= w.till then w.aside, w.since = nil, nil end
    if not w.aside then
        if not w.since or d < w.best - 0.3 then w.since, w.best = now, d end
        if now - w.since <= NO_CLOSER then return -toward end
        w.tries = w.tries + 1
        if w.tries > TRIES then return end
        -- A little backwards too, to come loose from it.
        w.aside, w.till = (w.tries % 2 == 1 and 1 or -1) * pi / 1.8, now + ASIDE * w.tries
    end
    return -(toward + w.aside)
end

-- Where to run when nothing else moves you: {run = angle}, or nil to stand still.
function route.step(s, profile)
    if not run then return end
    local me, now, place = s.me, s.now, ('Route: point %d of %d, '):format(run.i, #run.points)
    local function wait(text) -- text: what for, if there is something to say
        run.text = text and place .. text
        run.w.since = nil
    end
    if s.engaged or s.engaging or run.picked and now - run.picked < AFTER_PICK then run.waiting = nil return wait() end
    if s.blocked or s.ctx.held.moving then return wait('waiting: ' .. (s.blocked or s.ctx.held.moving)) end
    if s.left then return wait('waiting, as you stopped fighting') end
    local why = run.resting and ('waiting for HP, %d%% now and on at %d%%'):format(s.hpp, RESTED) or s.threats[1] and 'waiting for ' .. s.threats[1].name
    if why then
        run.waiting = run.waiting or now
        if now - run.waiting > PATIENCE then
            route.stop(run.resting and 'your HP did not come back' or s.threats[1].name .. ' is on you, but does not come')
            return
        end
        return wait(why)
    end
    run.waiting = nil
    local trust, _, again = support.trust(s, profile)
    if trust or again then return wait('waiting to call your trusts') end
    if s.hold then return wait() end

    local trail = run.trail
    while trail[1] and gap(me, trail[#trail]) <= THERE do trail[#trail] = nil end
    local p, text = trail[#trail], 'going back to the path'
    if not p then
        text, p = 'looking for enemies', run.points[run.i]
        for _ = 1, 3 do -- at most a few at once: running fast, you can pass more than one
            if gap(me, p) > THERE then break end
            if abs(me.z - p.z) > TALL then
                route.stop('you are not on the path any more')
                return
            end
            if run.loop then run.i = run.i % #run.points + 1
            else
                if not run.points[run.i + run.way] then run.way = -run.way end
                run.i = run.i + run.way
            end
            p = run.points[run.i]
            mark_near()
        end
        run.spot = {x = me.x, y = me.y, z = me.z}
    end
    local angle = head_for(me, p, now)
    if not angle then
        route.stop('stuck, something is in the way')
        return
    end
    run.walking, run.text = true, ('Route: point %d of %d, %s'):format(run.i, #run.points, text)
    return {run = angle, sideways = true}
end

-- What the box says: the route, unless there is a fight or something else to tell.
function route.says(text, action, s)
    if run and run.text and not action and not s.busy then return run.text end
    return text
end

-- You zoned: a recording ends before the zone line, and a route stops, whatever your settings.
function route.zoned()
    if rec then given.tell(finish('you zoned', at or {x = 0, y = 0})) end
    if run then route.stop('you zoned') end
    at = nil
end

-- You log out, or the addon stops. Keeps what you recorded.
function route.close()
    if rec then given.tell(finish('as AutoPilot stopped')) end
    run, at, owner, list, chosen = nil, nil, nil, {}, {}
end

------------------------------------------------------------------ commands and the page

local function rename(name, new)
    local zone = given.zone()
    local r = find(name or '', zone)
    if not r then return 'No route called ' .. (name or '') .. ' here' end
    if run and run.name == r.name then return 'Stop the route first: //ap route stop' end
    local old, problem = r.name, nil
    if (new or ''):lower() ~= old:lower() then
        new, problem = fit(new, zone)
        if not new then return problem end
    end
    r.name = new
    if chosen[zone] == old then chosen[zone] = new end
    save()
    return old .. ' is called ' .. new .. ' now', true
end

local function delete(name)
    local zone = given.zone()
    local r, i = find(name or '', zone)
    if not r then return 'No route called ' .. (name or '') .. ' here' end
    if run and run.name == r.name then return 'Stop the route first: //ap route stop' end
    table.remove(list, i)
    if chosen[zone] == r.name then chosen[zone] = nil end
    save()
    return 'Deleted ' .. r.name, true
end

-- One thing you asked for: what to do, the name of the route, and its new name. Returns what to say, if there is anything, and whether it worked.
function route.ask(what, name, new)
    local player, me = windower.ffxi.get_player(), windower.ffxi.get_mob_by_target('me')
    if not player or not me then return 'Log in first' end
    open(player.name)
    if what == 'record' then
        local text = record(name)
        return text, rec ~= nil and text:find('^Recording') ~= nil
    elseif what == 'start' then
        if run then return 'Already walking ' .. run.name .. '. //ap route stop ends it' end
        local text, went = start(name, me, player.status, given.profile())
        if went then given.turn_on() end
        return text, went
    elseif what == 'stop' then
        if rec then return finish(), true end
        if not run then return 'No route is going' end
        route.stop()
        return nil, true
    elseif what == 'cancel' then
        if not rec then return 'You are not recording' end
        rec = nil
        return 'Recording thrown away', true
    elseif what == 'rename' then return rename(name, new)
    elseif what == 'delete' then return delete(name) end
    return 'Use //ap route record, stop, start, list, rename, delete or cancel'
end

-- //ap route ... Returns what to say, if there is anything.
function route.command(args)
    local player = windower.ffxi.get_player()
    if not player then return 'Log in first' end
    open(player.name)
    local what, rest = (args[2] or ''):lower(), table.concat(args, ' ', 3)
    if what == '' or what == 'list' then
        local zone, here, away = given.zone(), {}, 0
        for _, r in ipairs(list) do
            if r.zone ~= zone then away = away + 1
            else here[#here + 1] = ('%s (%.0f yalms, %s)'):format(r.name, length(r.points), r.loop and 'a loop' or 'there and back') end
        end
        return (rec and 'Recording ' .. rec.name .. '. ' or run and 'Walking ' .. run.name .. '. ' or '')
            .. 'Routes here: ' .. (#here > 0 and table.concat(here, ', ') or 'none. //ap route record <name> to make one')
            .. (away > 0 and ('. In other zones: %d'):format(away) or '')
    end
    local name, new = rest, nil
    if what == 'rename' then
        name, new = rest:match('^(.-)%s+[tT][oO]%s+(.+)$')
        if not name then return 'Use //ap route rename <old name> to <new name>' end
    end
    return (route.ask(what == 'off' and 'stop' or what == 'on' and 'start' or what, name, new))
end

-- For the page: every route, those of this zone first.
function route.state(name)
    open(name)
    local zone, rows = given.zone(), json.list({})
    for _, r in ipairs(list) do
        rows[#rows + 1] = {name = r.name, zone = given.zone_name(r.zone), here = r.zone == zone,
            loop = r.loop, yalms = math.floor(length(r.points) + 0.5), chosen = chosen[r.zone] == r.name}
    end
    table.sort(rows, function(a, b)
        if a.here ~= b.here then return a.here end
        if a.zone ~= b.zone then return a.zone < b.zone end
        return a.name:lower() < b.name:lower()
    end)
    return {routes = rows}
end
-- For the page, each time: 'record', 'walk' or nothing, the name, what to say, and a number that changes with the routes.
function route.brief()
    if rec then return {'record', rec.name, ('%.0f yalms so far'):format(length(rec.points)), rev} end
    return {run and 'walk' or '', run and run.name or '', run and run.text or '', rev}
end

return route
