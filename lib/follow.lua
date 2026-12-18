-- Following another player, the way Silmaril does: run after them, stop close by, and after them through zone lines.
-- Your characters in other game windows tell each other over Windower's IPC when they walk into a zone line.
local support = require('lib/support')
local follow = {}

local atan2, sqrt = math.atan2, math.sqrt
local TOO_FAR = 50    -- yalms: further than this it waits for them to come back
local ZONE_REACH = 25 -- yalms from where your leader zoned that you can still run there
local ZONE_RUN = 8    -- seconds to keep running at a zone line
local REST = 3        -- seconds to wait after giving up getting around something
local FREE = {[0] = true, [5] = true, [85] = true} -- standing, on a chocobo, on a mount
local IPC = 'autopilot'

local f = {name = nil, last = nil, path = {}, rest = 0, said = nil, zone_to = nil, chasing = false, at = nil}
follow.state = f

local function fix(name) return name:sub(1, 1):upper() .. name:sub(2):lower() end

-- The name of a party member that starts like this, or the name written properly.
local function who(text)
    text = text:lower()
    local party = windower.ffxi.get_party() or {}
    for _, key in ipairs({'p1', 'p2', 'p3', 'p4', 'p5', 'a10', 'a11', 'a12', 'a13', 'a14', 'a15', 'a20', 'a21', 'a22', 'a23', 'a24', 'a25'}) do
        local m = party[key]
        if m and m.name and m.name:lower():sub(1, #text) == text then return m.name end
    end
    return fix(text)
end

function follow.following() return f.name end

function follow.start(name)
    f.name, f.last, f.path, f.rest, f.said, f.zone_to, f.chasing = name, name, {}, 0, nil, nil, false
end

function follow.stop()
    local was = f.name
    f.name, f.path, f.said, f.zone_to, f.chasing = nil, {}, nil, nil, false
    return was
end

local function once(text)
    if f.said == text then return end
    f.said = text
    return text
end

-- Where you are, for when you walk into a zone line yourself.
function follow.track(me) f.at = {x = me.x, y = me.y, zone = windower.ffxi.get_info().zone} end

-- Where to run, as {run = angle} for move(), or nil to stand still. Then a message worth logging.
-- s is AutoPilot's snapshot, gap the distance to stop at.
function follow.step(s, gap)
    local me = s.me
    if not f.name then return end
    local z = f.zone_to
    if z then
        if s.now > z.till then f.zone_to = nil
        else
            local d = sqrt((z.x - me.x) ^ 2 + (z.y - me.y) ^ 2)
            if d > 1 or not z.angle then z.angle = -atan2(z.y - me.y, z.x - me.x) end -- past the spot, keep going the same way
            return {run = z.angle, sideways = true}
        end
    end
    if s.engaged or not FREE[s.player.status] or s.ctx and s.ctx.held and s.ctx.held.moving then f.chasing = false return end
    local t = windower.ffxi.get_mob_by_name(f.name)
    if not t or not t.x then f.chasing = false return nil, once("Can't see " .. f.name .. ', waiting for them') end
    if t.status == 2 or t.status == 3 then f.chasing = false return nil, once(f.name .. ' is knocked out, staying here') end
    local d = sqrt((t.x - me.x) ^ 2 + (t.y - me.y) ^ 2)
    if d > TOO_FAR then f.chasing = false return nil, once(f.name .. ' is too far away, waiting for them') end
    f.said = nil
    if s.now < f.rest then return end
    f.chasing = d > gap + 1 or f.chasing and d > gap
    if not f.chasing then f.path = {} return end
    local go, text, stuck = support.approach(s, f.path, d, t)
    if stuck then
        f.path, f.rest, f.chasing = {}, s.now + REST, false
        return nil, "Can't get to " .. f.name .. ', trying again soon'
    end
    if go then go.sideways = true end
    return go, text
end

-- You walk into a zone line: tell your other characters, so the ones following you come along.
function follow.outgoing(id)
    if id ~= 0x05E or not f.at then return end
    local p = windower.ffxi.get_player()
    if not p then return end
    windower.send_ipc_message(('%s zoned %s %d %.2f %.2f'):format(IPC, p.name, f.at.zone or 0, f.at.x, f.at.y))
end

-- What your other characters say. Returns a line to show, if any.
function follow.ipc(msg, now)
    local words = {}
    for w in tostring(msg):gmatch('%S+') do words[#words + 1] = w end
    if words[1] ~= IPC then return end
    if words[2] == 'zoned' and f.name and words[3] == f.name then
        local zone, x, y = tonumber(words[4]), tonumber(words[5]), tonumber(words[6])
        local me, info = windower.ffxi.get_mob_by_target('me'), windower.ffxi.get_info()
        if not (zone and x and y and me) or zone ~= info.zone then return end
        if sqrt((x - me.x) ^ 2 + (y - me.y) ^ 2) > ZONE_REACH then return f.name .. ' zoned too far away to follow' end
        f.zone_to = {x = x, y = y, till = now + ZONE_RUN}
        return 'Following ' .. f.name .. ' into the next zone'
    elseif words[2] == 'follow' and words[3] then
        local p = windower.ffxi.get_player()
        if words[3] == 'off' then return follow.stop() and 'Stopped following' end
        if p and words[3] == p.name then return end
        follow.start(words[3])
        return 'Following ' .. words[3]
    end
end

function follow.zoned()
    f.zone_to, f.path, f.chasing, f.at = nil, {}, false, nil
end

-- //ap follow ... Returns what to say. settings.follow_gap is the distance, save() keeps it.
function follow.command(args, settings, save)
    local a2 = args[2] and args[2]:lower()
    local gap = settings.follow_gap or 2
    local function status()
        return (f.name and 'Following ' .. f.name or 'Not following anyone') .. (', stopping %s yalms away'):format(gap)
    end
    if not a2 then return status() .. '. //ap follow <name> to start' end
    if a2 == 'off' then
        follow.stop()
        return 'Stopped following'
    elseif a2 == 'on' then
        if not f.last then return 'Use //ap follow <name> first' end
        follow.start(f.last)
    elseif a2 == 'me' then
        local p = windower.ffxi.get_player()
        if not p then return 'Log in first' end
        local off = args[3] and args[3]:lower() == 'off'
        windower.send_ipc_message(IPC .. ' follow ' .. (off and 'off' or p.name))
        return off and 'Told your other characters to stop following' or 'Told your other characters to follow you'
    elseif tonumber(a2) then
        local n = tonumber(a2)
        if n < 1 or n > 20 then return 'Use //ap follow <1-20>, the yalms to stop at' end
        settings.follow_gap = n
        save()
        gap = n
    elseif a2 == 't' or a2 == '<t>' then
        local t = windower.ffxi.get_mob_by_target('t')
        if not t or t.spawn_type == 16 or t.is_npc then return 'Target a player first' end
        follow.start(t.name)
    elseif a2:match('^%a+$') and #a2 >= 3 then
        local me = windower.ffxi.get_player()
        local name = who(a2)
        if me and name == me.name then return "You can't follow yourself" end
        follow.start(name)
    else
        return 'Use //ap follow <name>, t, on, off, me or <1-20>'
    end
    return status()
end

return follow
