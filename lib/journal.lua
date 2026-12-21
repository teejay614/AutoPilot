-- Which missions and quests you finished. The game sends its quest log in parts every time you change zones, and a part again when it changes, so this only listens.
-- Kept for each character in data/quest_log.json, because it isn't sent again when you only load AutoPilot.
-- How each storyline is read was learned from Chronicle by jintawk (BSD licence, see lib/journaldata.lua).
local json = require('lib/json')
local journal = {}

-- Which part has what: {current, completed}. Quests are one bit each.
local QUESTS = {
    {key = 'sandoria', name = "San d'Oria", 0x0050, 0x0090}, {key = 'bastok', name = 'Bastok', 0x0058, 0x0098}, {key = 'windurst', name = 'Windurst', 0x0060, 0x00A0},
    {key = 'jeuno', name = 'Jeuno', 0x0068, 0x00A8}, {key = 'other', name = 'Other areas', 0x0070, 0x00B0}, {key = 'outlands', name = 'Outlands', 0x0078, 0x00B8},
    {key = 'toau', name = 'Aht Urhgan', 0x0080, 0x00C0}, {key = 'wotg', name = 'Crystal War', 0x0088, 0x00C8}, {key = 'abyssea', name = 'Abyssea', 0x00E0, 0x00E8},
    {key = 'adoulin', name = 'Adoulin', 0x00F0, 0x00F8}, {key = 'coalition', name = 'Coalition assignments', 0x0100, 0x0108},
}
-- Missions with a bit for each say where those bits begin (done), and where the number of the one you are on is (now).
-- The others only have that number (line): all before it are done.
local MISSIONS = {
    {key = 'sandoria', name = "San d'Oria", nation = 0, done = {0x00D0, 0x04}, now = {0xFFFF, 0x08}},
    {key = 'bastok', name = 'Bastok', nation = 1, done = {0x00D0, 0x0C}, now = {0xFFFF, 0x08}},
    {key = 'windurst', name = 'Windurst', nation = 2, done = {0x00D0, 0x14}, now = {0xFFFF, 0x08}},
    {key = 'zilart', name = 'Rise of the Zilart', done = {0x00D0, 0x1C}, now = {0xFFFF, 0x0C}},
    {key = 'cop', name = 'Chains of Promathia', line = {0xFFFF, 0x10}},
    {key = 'toau', name = 'Treasures of Aht Urhgan', done = {0x00D8, 0x04}, now = {0x0080, 0x18}},
    {key = 'wotg', name = 'Wings of the Goddess', done = {0x00D8, 0x0C}, now = {0x0080, 0x1C}},
    {key = 'acp', name = 'A Crystalline Prophecy', line = {0xFFFF, 0x18, 1}},
    {key = 'mkd', name = "A Moogle Kupo d'Etat", line = {0xFFFF, 0x18, 16}},
    {key = 'asa', name = 'A Shantotto Ascension', line = {0xFFFF, 0x19, 1}},
    {key = 'adoulin', name = 'Seekers of Adoulin', line = {0xFFFF, 0x1C}},
    {key = 'rov', name = "Rhapsodies of Vana'diel", line = {0xFFFF, 0x20}},
    {key = 'tvr', name = 'The Voracious Resurgence', line = {0xFFFE, 0x04}},
    {key = 'campaign', name = 'Campaign operations', done = {0x0030, 0x04}, more = 0x0038},
}
local PARTS = {[0x0038] = true, [0xFFFF] = true, [0xFFFE] = true, [0x0030] = true, [0x00D0] = true, [0x00D8] = true}
for _, a in ipairs(QUESTS) do PARTS[a[1]], PARTS[a[2]] = true, true end

local function set(...)
    local t = {}
    for _, n in ipairs({...}) do t[n] = true end
    return t
end
local function range(from, to) local t = {} for n = from, to do t[n] = true end return t end

-- Numbers that are not one of their own: placeholders, steps inside another mission, and the other way to do the same quest.
local HIDDEN = {
    quests = {sandoria = set(76), jeuno = set(122, 125, 126, 127), windurst = set(22, 54, 55, 56, 57, 58, 59, 99), coalition = set(47), other = set(10), wotg = set(70, 71)},
    missions = {sandoria = range(6, 9), bastok = range(6, 9), windurst = range(6, 9), zilart = set(2), adoulin = set(999),
        cop = set(101, 137, 257, 330, 331, 335, 339, 340, 341, 345, 349, 367, 447, 542, 543, 546, 549, 552, 553, 556, 559, 562, 564, 568, 577, 647, 758)},
}
-- Doing one of these counts for the first.
local SAME = {quests = {sandoria = {[75] = {76}}, other = {[24] = {10}}, wotg = {[69] = {70, 71}}},
    missions = {sandoria = {[5] = {6, 7, 8, 9}}, bastok = {[5] = {6, 7, 8, 9}}, windurst = {[5] = {6, 7, 8, 9}}}}
-- Nobody can finish these any more.
local GONE = {jeuno = range(33, 40), outlands = set(128), coalition = range(16, 20), wotg = set(31)}
-- The last ones, which stay in your log for good. Having them means you are done.
local LAST = {quests = {wotg = 98, abyssea = 186}, missions = {cop = 850, toau = 47, wotg = 53, acp = 11, mkd = 14, asa = 14, adoulin = 368, rov = 334, tvr = 642}}
-- The three paths of Promathia 5-3 can be done in any order. Where each begins and ends, and which digit of the game's progress number is its step.
local PATHS = {[540] = {549, 2}, [550] = {559, 3}, [560] = {568, 4}}
local MOG_GARDEN = 1000 -- quests from here on are listed under Other areas, but the game has them with Adoulin's

------------------------------------------------------------------ keeping it

local rev = os.time() -- another number after each start, so an open page never takes old news for new
local known, waiting -- [character][part, as text] = its 32 bytes in hexadecimal
local function path() return windower.addon_path .. 'data/quest_log.json' end
local function me()
    local p = windower.ffxi.get_player()
    return p and p.name and p.name .. ' ' .. tostring(windower.ffxi.get_info().server)
end
local function read_all()
    local f = io.open(path(), 'rb')
    local t = f and json.decode(f:read('*a'))
    if f then f:close() end
    return type(t) == 'table' and t or {}
end
local function all()
    known = known or read_all()
    return known
end

local function keep(who, parts)
    local changed = false
    local mine = all()[who] or {}
    for part, hex in pairs(parts) do if mine[part] ~= hex then mine[part], changed = hex, true end end
    if not changed then return end
    known = read_all() -- your other characters may have written since
    known[who], rev = mine, rev + 1
    local f = io.open(path(), 'wb')
    if not f then return end
    f:write(json.encode(known))
    f:close()
end

-- For every packet 0x056.
function journal.incoming(data)
    if #data < 0x26 then return end
    local part = data:byte(0x25) + data:byte(0x26) * 256
    if not PARTS[part] then return end
    local first = not waiting
    waiting = waiting or {}
    waiting[('%04X'):format(part)] = data:sub(5, 36):gsub('.', function(c) return ('%02X'):format(c:byte()) end)
    if not first then return end
    local tries = 0
    local function settle() -- they come many at a time, and while you zone the game may not know your name yet
        local who = me()
        tries = tries + 1
        if not who and tries < 30 then return coroutine.schedule(settle, 2) end
        local parts = waiting
        waiting = nil
        if who then keep(who, parts) end
    end
    coroutine.schedule(settle, 2)
end

------------------------------------------------------------------ reading it

-- at: the place in the packet, as in Windower's own list of packets.
local function byte(log, part, at)
    local hex = log[('%04X'):format(part)]
    return hex and tonumber(hex:sub((at - 4) * 2 + 1, (at - 4) * 2 + 2), 16)
end
local function number(log, part, at)
    if not byte(log, part, at) then return end
    return byte(log, part, at) + byte(log, part, at + 1) * 256 + byte(log, part, at + 2) * 65536 + byte(log, part, at + 3) * 16777216
end
local function flag(log, part, at, n)
    local b = byte(log, part, at + math.floor(n / 8))
    return b ~= nil and math.floor(b / 2 ^ (n % 8)) % 2 == 1
end

local function sorted(names)
    local ids = {}
    for id in pairs(names) do ids[#ids + 1] = id end
    table.sort(ids)
    return ids
end

-- Goes through one area. done(id) and now(id) say what the log has for a number. Returns {key, name, done, total, list}, with {name, state} in the list.
local function area_of(kind, a, names, done, now)
    local hidden, same, last = HIDDEN[kind][a.key] or {}, (SAME[kind] or {})[a.key] or {}, LAST[kind][a.key]
    local gone = kind == 'quests' and GONE[a.key] or {}
    local out = {key = a.key, name = a.name, done = 0, total = 0, list = {}}
    for _, id in ipairs(sorted(names)) do
        if not hidden[id] then
            local is_done, is_now = done(id), now(id)
            for _, other in ipairs(same[id] or {}) do is_done, is_now = is_done or done(other), is_now or now(other) end
            if id == last and is_now then is_done = true end
            local state = is_done and 'done' or gone[id] and 'gone' or is_now and 'now' or 'todo'
            if state == 'done' then out.done = out.done + 1 end
            if state ~= 'gone' then out.total = out.total + 1 end
            out.list[#out.list + 1] = {names[id], state}
        end
    end
    return out
end

local function quests(log, a, names)
    local function has(which) return function(id)
        if id >= MOG_GARDEN then return flag(log, which == 1 and 0x00F0 or 0x00F8, 4, id - MOG_GARDEN) end
        return flag(log, a[which], 4, id)
    end end
    return area_of('quests', a, names, has(2), has(1))
end

local function bit_missions(log, a, names)
    local at = a.now and (not a.nation or byte(log, 0xFFFF, 4) == a.nation) and number(log, a.now[1], a.now[2]) -- the nation's number is about your own
    local promathia = number(log, 0xFFFF, 0x10) or 0
    return area_of('missions', a, names, function(id)
        if a.more and id >= 256 then return flag(log, a.more, 4, id - 256) end
        if a.key == 'zilart' and id == 31 and promathia >= 850 then return true end -- The Last Verse ends both stories
        return flag(log, a.done[1], a.done[2], id)
    end, function(id) return at == id end)
end

-- The number in the log is that of the one you are on, or a bit more.
local function line_missions(log, a, names)
    local value, idle
    if a.line[3] then value = math.floor(byte(log, a.line[1], a.line[2]) / a.line[3]) % 16
    else value = number(log, a.line[1], a.line[2]) or 0 end
    if a.key == 'tvr' then -- the highest bit: you are between two, and this is the next. 999: all done
        idle = value >= 2147483648
        value = value % 65536
        value = value - math.floor(value / 4096) % 2 * 4096
    end
    local all_done, on = a.key == 'tvr' and value == 999, nil
    if value > 0 and not all_done then
        for _, id in ipairs(sorted(names)) do if id <= value then on = id end end
    end
    local function path(id) -- 'done', 'now' or 'todo', or nil when it isn't one of the three
        local p = a.key == 'cop' and PATHS[id]
        if not p then return end
        if value >= 578 then return 'done' end
        if value >= 530 and value < 540 then
            local step = math.min(math.floor((number(log, 0xFFFF, 0x14) or 0) / 16 ^ p[2]) % 16, 9)
            return id + step >= p[1] and 'done' or 'now'
        end
        return value >= id and value <= p[1] and 'now' or 'todo'
    end
    return area_of('missions', a, names, function(id)
        if path(id) then return path(id) == 'done' end
        return all_done or on ~= nil and id < on
    end, function(id)
        if path(id) then return path(id) == 'now' end
        return id == on and not idle
    end)
end

local seen = {} -- the last answer, as nothing changes most of the time

-- {rev, known, missions = {...}, quests = {...}}. Without `known` you have to change zones first.
function journal.state()
    local who = me()
    local id = tostring(who) .. ' ' .. rev
    if seen.rev == id then return seen end
    local log = who and all()[who]
    seen = {rev = id, known = log ~= nil and log['FFFF'] ~= nil and log['FFFE'] ~= nil and log['00D0'] ~= nil and log['0090'] ~= nil}
    if not seen.known then return seen end
    local names = require('lib/journaldata')
    seen.missions, seen.quests = json.list({}), json.list({})
    for i, a in ipairs(MISSIONS) do seen.missions[i] = (a.line and line_missions or bit_missions)(log, a, names.missions[a.key]) end
    for i, a in ipairs(QUESTS) do seen.quests[i] = quests(log, a, names.quests[a.key]) end
    return seen
end

-- For the page. It says which answer it has, so the long list is only sent when something changed.
function journal.page(has)
    local s = journal.state()
    if s.rev == has then return '{"same":true}' end
    s.text = nil
    s.text = json.encode(s)
    return s.text
end

-- //ap missions and //ap quests, with an area for what is left there.
function journal.command(kind, word, say)
    local s = journal.state()
    if not s.known then return say('I don\'t know your ' .. kind .. ' yet. Change zones once, then the game tells me') end
    if not word or word == '' then
        for _, a in ipairs(s[kind]) do say(('%s: %d of %d done'):format(a.name, a.done, a.total)) end
        return say(('For what is left in one: //ap %s <area>, like //ap %s bastok'):format(kind, kind))
    end
    local found
    for _, a in ipairs(s[kind]) do if a.key == word then found = a end end
    for _, a in ipairs(s[kind]) do if not found and a.name:lower():find(word, 1, true) then found = a end end
    if not found then return say('There is no area like ' .. word .. '. //ap ' .. kind .. ' lists them') end
    say(('%s: %d of %d done'):format(found.name, found.done, found.total))
    for _, part in ipairs({{'now', 'Doing now: '}, {'todo', 'To do: '}}) do
        local line
        for _, x in ipairs(found.list) do
            if x[2] == part[1] then
                if line and #line + #x[1] > 110 then say(line) line = nil end -- a line of chat isn't longer
                line = line and line .. ', ' .. x[1] or part[2] .. x[1]
            end
        end
        if line then say(line) end
    end
end

return journal
