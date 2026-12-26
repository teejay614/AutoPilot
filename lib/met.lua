-- The enemies you met: targeted, claimed by your side, or killed. For Met before under the Enemy list, to add them when they aren't around.
-- Kept for each character in data/NAME_enemies.json, one line for each enemy in each zone.
local json = require('lib/json')
local met = {MOST = 500} -- enemies to keep, the latest

local WAIT = 30 -- seconds between two saves
local owner, list, known = nil, {}, {} -- list: {name, zone, id = the last one, targeted, claimed, killed, last = when}. known[zone and name] = that one
local claimed, dead, target = {}, {}, nil -- claimed[id] = its line, until it dies. dead[id] = when it did. target is the id of your last one
local BODY = 10 -- seconds a dead one still lies there, and is not a new one
local changed, saved = false, 0

local function path(name) return windower.addon_path .. 'data/' .. name .. '_enemies.json' end
local function key(name, zone) return zone .. '\n' .. name end

function met.save()
    if not owner or not changed then return end
    local f = io.open(path(owner), 'wb')
    if not f then return end
    f:write(json.encode(json.list(list)))
    f:close()
    changed = false
end

local function open(name)
    met.save()
    owner, list, known, claimed, dead, target, changed = name, {}, {}, {}, {}, nil, false
    local f = io.open(path(name), 'rb')
    if not f then return end
    local ok, rows = pcall(json.decode, f:read('*a'))
    f:close()
    for _, r in ipairs(ok and type(rows) == 'table' and rows or {}) do
        if type(r) == 'table' and type(r.name) == 'string' and type(r.zone) == 'string' and type(r.id) == 'number' then
            local line = {name = r.name, zone = r.zone, id = r.id, targeted = tonumber(r.targeted) or 0, claimed = tonumber(r.claimed) or 0, killed = tonumber(r.killed) or 0,
                last = tonumber(r.last) or 0}
            list[#list + 1], known[key(line.name, line.zone)] = line, line
        end
    end
end

local function add(m, zone, what, date)
    local line = known[key(m.name, zone)]
    if not line then
        if #list >= met.MOST then -- let go of the one you met longest ago
            local oldest = 1
            for i, l in ipairs(list) do if l.last < list[oldest].last then oldest = i end end
            known[key(list[oldest].name, list[oldest].zone)] = nil
            table.remove(list, oldest)
        end
        line = {name = m.name, zone = zone, targeted = 0, claimed = 0, killed = 0}
        list[#list + 1], known[key(m.name, zone)] = line, line
    end
    line.id, line.last, line[what], changed = m.id, date, line[what] + 1, true
    return line
end

-- Call this now and then. enemies: those around you. aim: what you have targeted, or nil. ids: {[id] = true} for your party. date: os.time().
function met.look(now, name, zone, enemies, aim, ids, date)
    if name ~= owner then open(name) end
    local function alive(m) return m.hpp > 0 and date - (dead[m.id] or 0) >= BODY end
    for _, m in ipairs(enemies) do
        if alive(m) and m.claim_id ~= 0 and ids[m.claim_id] and not claimed[m.id] then claimed[m.id] = add(m, zone, 'claimed', date) end
    end
    local id = aim and aim.spawn_type == 16 and alive(aim) and aim.id or nil
    if id and id ~= target then add(aim, zone, 'targeted', date) end
    target = id or target
    if changed and (now - saved >= WAIT or now < saved) then
        saved = now
        met.save()
    end
end

-- Something died. It counts as killed when your side had claimed it.
function met.died(id, date)
    local line = claimed[id]
    if target == id then target = nil end -- the next one there has the same number
    if not line then return end
    claimed[id], dead[id] = nil, date
    line.killed, line.last, changed = line.killed + 1, date, true
end

-- The ones in this zone first, then the latest.
function met.state(zone)
    local rows = json.list({})
    for i, l in ipairs(list) do rows[i] = l end
    table.sort(rows, function(a, b)
        if (a.zone == zone) ~= (b.zone == zone) then return a.zone == zone end
        if a.last ~= b.last then return a.last > b.last end
        return key(a.name, a.zone) < key(b.name, b.zone)
    end)
    return {rows = rows}
end

return met
