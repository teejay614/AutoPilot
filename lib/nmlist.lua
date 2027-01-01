-- The notorious monsters of every zone, out of lib/nms.lua. A zone is only taken apart when it is asked for, as the list has over 2000 of them.
local nmlist = {}

local FIRST = 0x1000000 -- full numbers start here: this, then 4096 for each zone, then the short number
local parts, order      -- [zone] = its lines, and the zones in the order of the list. nil until the first question
local zones = {}        -- [zone] = its NMs
local by_id = {}        -- [zone] = {[full number] = NM}

-- Starts over with this text, or with the real list. The tests give their own.
function nmlist.read(text)
    text = text or require('lib/nms')
    parts, order, zones, by_id = {}, {}, {}, {}
    for zone, rest in text:gmatch('@(%d+)|([^@]*)') do
        parts[tonumber(zone)] = rest
        order[#order + 1] = tonumber(zone)
    end
end

local function split(line)
    local out = {}
    for x in (line .. '|'):gmatch('([^|]*)|') do out[#out + 1] = x end
    return out
end

local function numbers(text, zone)
    local out = {}
    for x in text:gmatch('%x+') do out[#out + 1] = FIRST + zone * 4096 + tonumber(x, 16) end
    return out
end

-- The NMs of a zone. key: what it is remembered by, so a new number after a game update loses nothing. from and till: seconds after its death, or nil.
-- kind: own (it appears by itself), holder (from a placeholder), item, quest, other or nil when nobody wrote it down.
-- drops: their names, with a comma between them. ours: lib/hunt.lua has its own details of it. shared: another NM can come in its place, so its own death says little.
-- about: its time is only what some players saw.
function nmlist.zone(zone)
    if not parts then nmlist.read() end
    if zones[zone] or not parts[zone] then return zones[zone] or {} end
    local list, ids, name = {}, {}, parts[zone]:match('^([^|]*)')
    local first = true
    for line in parts[zone]:gmatch('[^\n]+') do
        if not first then
            local x = split(line)
            local from, till = x[5]:match('^(%d+)%-(%d+)$')
            local nm = {name = x[1], key = zone .. '/' .. x[1], zone = zone, area = name, kind = x[2] ~= '' and x[2] or nil, ids = numbers(x[3], zone), at = x[4],
                from = from and tonumber(from) * 60, till = till and tonumber(till) * 60, placeholder = x[6] ~= '' and x[6] or nil,
                holders = numbers(x[7], zone), detail = x[8], drops = x[10] or '', ours = x[9]:find('o', 1, true) ~= nil,
                shared = x[9]:find('s', 1, true) ~= nil, about = x[9]:find('a', 1, true) ~= nil}
            list[#list + 1] = nm
            for _, id in ipairs(nm.ids) do ids[id] = nm end
        end
        first = false
    end
    zones[zone], by_id[zone] = list, ids
    return list
end

-- The NM with this full number, or nil.
function nmlist.by_id(id)
    local zone = math.floor((id - FIRST) / 4096)
    nmlist.zone(zone)
    return by_id[zone] and by_id[zone][id]
end

-- The NM that is remembered as this, or nil.
function nmlist.get(key)
    for _, nm in ipairs(nmlist.zone(tonumber(key:match('^(%d+)/')))) do if nm.key == key then return nm end end
end

-- The numbers of all zones, in the order of the list.
function nmlist.zones()
    if not parts then nmlist.read() end
    return order
end

return nmlist
