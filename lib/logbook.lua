-- The Logs page and //ap logs: what happened, on four levels. The higher the level, the closer to the game itself.
-- It is kept in memory and only written to a file when you ask. What people say is never in it, only how long it was.
local json = require('lib/json')
local res = require('resources')
local logbook = {LEVELS = {'AutoPilot', 'Commands', 'Game events', 'Packets'}}

local MOST = 4000   -- lines it keeps
local AT_ONCE = 500 -- lines in one answer to the page
local BYTES = 48    -- of each packet
-- Chat, tells, bazaar and linkshell messages, the delivery box, and logging in or changing zones, which has addresses in it
local PRIVATE = {['in'] = {[0x00A] = true, [0x00B] = true, [0x017] = true, [0x04B] = true, [0x0CA] = true, [0x0CC] = true},
    out = {[0x00A] = true, [0x04D] = true, [0x0B5] = true, [0x0B6] = true, [0x0DC] = true, [0x0E2] = true}}
-- Where everyone stands. There are so many of these that nothing else would be left, so they are only counted
local PLACES = {['in'] = {[0x00D] = true, [0x00E] = true}, out = {[0x015] = true}}

local level = 1
local lines, first, last = {}, 1, 0 -- lines[first] to lines[last]
local started = os.time()
local counted, count_from = 0, os.clock()

local function clean(text) -- no color codes, and nothing a text file or the page can't show
    return (tostring(text):gsub('[\30\31].', ''):gsub('[%c\127]', ' '):gsub('[\128-\255]', '?'))
end

function logbook.write(at, kind, text)
    if at > level then return end
    last = last + 1
    lines[last] = {id = last, time = os.date('%H:%M:%S'), level = at, kind = kind, text = clean(text)}
    if last - first >= MOST then lines[first], first = nil, first + 1 end
end
local write = logbook.write

function logbook.level(n)
    if n and logbook.LEVELS[n] and n ~= level then
        level = n
        counted, count_from = 0, os.clock()
        write(1, 'log', ('Writes down level %d now: %s'):format(n, logbook.LEVELS[n]))
    end
    return level
end

-- Writes exports/NAME_log.txt. Returns what to say.
function logbook.save()
    local me = windower.ffxi.get_player()
    local name = (me and me.name or 'AutoPilot') .. '_log.txt'
    windower.create_dir(windower.addon_path .. 'exports')
    local f = io.open(windower.addon_path .. 'exports/' .. name, 'wb')
    if not f then return nil, 'Could not write the file' end
    f:write(('AutoPilot %s, %s. Level %d: %s\r\n'):format(_addon.version, os.date('%Y-%m-%d %H:%M'), level, logbook.LEVELS[level]))
    for i = first, last do
        local l = lines[i]
        f:write(('%s  %d  %-9s %s\r\n'):format(l.time, l.level, l.kind, l.text))
    end
    f:close()
    return ('Saved %d lines in AutoPilot/exports/%s'):format(last - first + 1, name)
end

-- For the page: what came after the line it has. body: {after = , started = , level = , save = true, clear = true}
function logbook.page(body)
    local ask = json.decode(body)
    if type(ask) ~= 'table' then return nil, 'Not a question' end
    if ask.level ~= nil then
        if not logbook.LEVELS[ask.level] then return nil, 'Levels are 1 to ' .. #logbook.LEVELS end
        logbook.level(ask.level)
    end
    if ask.clear then lines, first = {}, last + 1 end
    local note, problem
    if ask.save then
        note, problem = logbook.save()
        if not note then return nil, problem end
    end
    local from = ask.started == started and type(ask.after) == 'number' and ask.after + 1 or first
    local out = json.list({})
    for i = math.max(from, first, last - AT_ONCE + 1), last do out[#out + 1] = lines[i] end
    return {started = started, level = level, levels = logbook.LEVELS, first = first, last = last, lines = out, note = note}
end

-- //ap logs, //ap logs 3 and //ap logs save
function logbook.command(what, say)
    if what == 'save' then
        local text, problem = logbook.save()
        return say(text or problem)
    end
    local n = tonumber(what)
    if n and logbook.LEVELS[n] then logbook.level(n)
    elseif what then return say('Use //ap logs, //ap logs <1-4> or //ap logs save') end
    say(('Logs are at level %d: %s. See the Logs page in //ap ui. //ap logs save writes a file'):format(level, logbook.LEVELS[level]))
end

------------------------------------------------------------------ where the lines come from

-- Everything AutoPilot, its displays and its GearSwap say in chat or ask of the game goes through these two
local say, send = windower.add_to_chat, windower.send_command
windower.add_to_chat = function(color, text, ...)
    write(1, 'chat', text)
    return say(color, text, ...)
end
windower.send_command = function(text, ...)
    write(2, 'send', text)
    return send(text, ...)
end

local function on(name, fn)
    windower.register_event(name, function(...)
        pcall(fn, ...) -- a log must never stop anything, and returns nothing to the game
    end)
end
local function named(list, id) return ('%s (%s)'):format(res[list][id] and res[list][id].en or '?', tostring(id)) end
local function who(id)
    local mob = windower.ffxi.get_mob_by_id(id)
    return ('%s (%s)'):format(mob and mob.name or '?', tostring(id))
end

on('addon command', function(...) write(2, 'typed', '//ap ' .. table.concat({...}, ' ')) end)
on('login', function() write(3, 'login', 'Logged in') end)
on('logout', function() write(3, 'logout', 'Logged out') end)
on('zone change', function(new, old) write(3, 'zone', named('zones', new) .. ' from ' .. named('zones', old)) end)
on('job change', function(main, main_level, sub, sub_level) write(3, 'job', ('%s %s / %s %s'):format(named('jobs', main), tostring(main_level), named('jobs', sub), tostring(sub_level))) end)
on('status change', function(new, old) write(3, 'status', named('statuses', new) .. ' from ' .. named('statuses', old)) end)
on('gain buff', function(id) write(3, 'buff on', named('buffs', id)) end)
on('lose buff', function(id) write(3, 'buff off', named('buffs', id)) end)
on('target change', function(index)
    if level < 3 then return end
    local mob = index and index > 0 and windower.ffxi.get_mob_by_index(index)
    write(3, 'target', mob and ('%s (%d), %.1f yalms'):format(mob.name, mob.id, math.sqrt(mob.distance or 0)) or 'none')
end)
on('action', function(a)
    if level < 3 then return end
    local t = a.targets and a.targets[1]
    local first_ = t and t.actions and t.actions[1] or {}
    write(3, 'action', ('%s category %s param %s on %s%s: message %s param %s, animation %s'):format(who(a.actor_id), tostring(a.category), tostring(a.param),
        t and who(t.id) or 'nobody', a.targets and #a.targets > 1 and (' and %d more'):format(#a.targets - 1) or '', tostring(first_.message), tostring(first_.param), tostring(first_.animation)))
end)

local names
local function packet(way, id, data, injected)
    if level < 4 then return end
    if PLACES[way][id] then
        counted = counted + 1
        if os.clock() - count_from >= 10 then
            write(4, 'packets', counted .. ' about where everyone stands, not written down')
            counted, count_from = 0, os.clock()
        end
        return
    end
    if not names then
        local ok, all = pcall(require, 'packets/data')
        names = ok and {['in'] = all.incoming, out = all.outgoing} or {['in'] = {}, out = {}}
    end
    local about = names[way] and names[way][id]
    local hex = PRIVATE[way][id] and 'not shown, private' or data:sub(1, BYTES):gsub('.', function(c) return ('%02X '):format(c:byte()) end) .. (#data > BYTES and '...' or '')
    write(4, way == 'in' and 'packet in' or 'packet out', ('0x%03X %s, %d bytes%s: %s'):format(id, about and about.name or 'Unknown', #data, injected and ', by an addon' or '', hex))
end
on('incoming chunk', function(id, data, _, injected) packet('in', id, data, injected) end)
on('outgoing chunk', function(id, data, _, injected) packet('out', id, data, injected) end)

return logbook
