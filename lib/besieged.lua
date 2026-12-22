-- Besieged: the level of each beastman army, what it is doing and who has the Astral Candescence. The game sends that with its map
-- of the regions, so this only has to listen. One state and one log of changes for each server, in data/besieged.json.
local json = require('lib/json')
local besieged = {MOST = 200} -- lines in the log

local ARMIES = {'Mamool Ja Savages', 'Troll Mercenaries', 'Undead Swarm'}
local HOMES = {'Mamook', 'Halvung', 'Arrapago Reef'}
local DOING = {[0] = 'training', 'advancing', 'attacking', 'retreating', 'defending', 'preparing'}
local LOUD = {[1] = 'marching on Al Zahbi', [2] = 'attacking Al Zahbi'}
local AT = 0xA1 -- where it starts in the packet: the overview, then four bytes for each army

local waiting  -- what came while the game didn't say yet who you are
local seen = {} -- [server] = the last one this game window had, so each of your windows says what is new once

local function path() return windower.addon_path .. 'data/besieged.json' end
local function server()
    local id = windower.ffxi.get_player() and windower.ffxi.get_info().server
    return id and tostring(id)
end
local function read_all() -- every time, as your other characters write in it too
    local f = io.open(path(), 'rb')
    local t = f and json.decode(f:read('*a'))
    if f then f:close() end
    return type(t) == 'table' and t or {}
end
local function write(all)
    for _, s in pairs(all) do if type(s) == 'table' then s.armies, s.log = json.list(s.armies), json.list(s.log) end end
    local f = io.open(path(), 'wb')
    if not f then return end
    f:write(json.encode(all))
    f:close()
end

-- Some bits of a number, from the lowest.
local function bits(n, from, count) return math.floor(n / 2 ^ from) % 2 ^ count end
local function number(data, at)
    local a, b, c, d = data:byte(at, at + 3)
    return a + b * 256 + c * 65536 + d * 16777216
end

local function read(data)
    if #data < AT + 15 then return end
    local over = number(data, AT)
    local now, any = {orb = bits(over, 0, 2), armies = {}}, 0
    for i = 1, 3 do
        local n = number(data, AT + i * 4)
        any = any + n
        now.armies[i] = {level = bits(over, i * 4, 4), doing = bits(over, 13 + i * 3, 3), forces = bits(n, 3, 8), mirrors = bits(n, 15, 4)}
        if not DOING[now.armies[i].doing] then return end
    end
    if any > 0 then return now end -- all empty is a server that doesn't have it
end

local function holder(orb) return orb == 0 and 'Al Zahbi has the Astral Candescence' or ('The %s took the Astral Candescence to %s'):format(ARMIES[orb], HOMES[orb]) end

-- What is different: {army = 1 to 3, or 0 for the Astral Candescence, ...}
local function changes(old, now)
    local list = {}
    for i, a in ipairs(now.armies) do
        local b = old and old.armies[i]
        if not b or a.level ~= b.level or a.doing ~= b.doing then
            list[#list + 1] = {army = i, level = a.level, was = b and b.level or nil, doing = a.doing, forces = a.forces}
        end
    end
    if old and old.orb ~= now.orb then list[#list + 1] = {army = 0, orb = now.orb} end
    return list
end

local function line(c)
    if c.army == 0 then return holder(c.orb) end
    return ('%s: level %d%s, %s, forces %d'):format(ARMIES[c.army], c.level, c.was and c.was ~= c.level and ' (was ' .. c.was .. ')' or '', LOUD[c.doing] or DOING[c.doing], c.forces)
end

local function keep(who, now, say)
    local all = read_all()
    local old = all[who]
    local before = seen[who] or old
    seen[who] = now
    if before and not all.quiet then
        for _, c in ipairs(changes(before, now)) do say('Besieged: ' .. line(c)) end
    end
    local log = old and old.log or {}
    now.read = os.time()
    for _, c in ipairs(changes(old, now)) do
        c.time = now.read
        table.insert(log, 1, c)
    end
    for i = #log, besieged.MOST + 1, -1 do log[i] = nil end
    all[who] = {read = now.read, orb = now.orb, armies = now.armies, log = log}
    write(all)
end

-- For every packet 0x05E. say(text) writes in chat, a bit later.
function besieged.incoming(data, say)
    local now = read(data)
    if not now then return end
    local first = not waiting
    waiting = now
    if not first then return end
    local tries = 0
    local function settle() -- while you zone the game may not know your server yet
        local who = server()
        tries = tries + 1
        if not who and tries < 30 then return coroutine.schedule(settle, 2) end
        local new = waiting
        waiting = nil
        if who then keep(who, new, say) end
    end
    coroutine.schedule(settle, 2)
end

-- For the page.
function besieged.state()
    local all = read_all()
    local s = all[server() or '']
    if not s then return {known = false, quiet = all.quiet == true} end
    local armies, log = {}, {}
    for i, a in ipairs(s.armies) do armies[i] = {name = ARMIES[i], home = HOMES[i], level = a.level, doing = DOING[a.doing], loud = LOUD[a.doing] ~= nil, forces = a.forces, mirrors = a.mirrors} end
    for i, c in ipairs(s.log) do log[i] = {time = c.time, text = line(c)} end
    return {known = true, quiet = all.quiet == true, read = s.read, orb = holder(s.orb), safe = s.orb == 0, armies = json.list(armies), log = json.list(log)}
end

function besieged.quiet(on)
    local all = read_all()
    all.quiet = on or nil
    write(all)
end

-- //ap besieged, with log for the last changes, and on or off for the lines in chat.
function besieged.command(word, say)
    if word == 'on' or word == 'off' then
        besieged.quiet(word == 'off')
        return say(word == 'on' and 'I will say it in chat when something changes in Besieged' or 'No more Besieged lines in chat. The log goes on')
    elseif word and word ~= 'log' then return say('Use //ap besieged, //ap besieged log, or //ap besieged on or off') end
    local s = besieged.state()
    if not s.known then return say("I don't know about Besieged yet. Change zones once, then the game tells me") end
    if word == 'log' then
        for i = math.min(10, #s.log), 1, -1 do say(os.date('%b %d %H:%M', s.log[i].time) .. '  ' .. s.log[i].text) end
        return
    end
    say(('Besieged, as of %s. %s'):format(os.date('%b %d %H:%M', s.read), s.orb))
    for _, a in ipairs(s.armies) do say(('%s: level %d, %s, forces %d, %d mirrors'):format(a.name, a.level, a.doing, a.forces, a.mirrors)) end
end

return besieged
