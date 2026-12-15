-- Turns a shared profile file into a safe profile, and a profile back into a file.
-- Anything the game doesn't know is dropped, so a stranger's file can only pick real abilities and weaponskills.
local json = require('lib/json')
local profile = {}

local TIMING = {before_ws = true}
local MODES = {off = true, auto = true, custom = true, ['2'] = true, ['3'] = true, ['4'] = true, ['5'] = true, ['6'] = true}

local function number(v, low, high, default)
    if type(v) ~= 'number' or v ~= v then return default end
    return math.max(low, math.min(high, math.floor(v)))
end

local function each(t) return ipairs(type(t) == 'table' and t or {}) end

-- names: {abilities = {[name] = true}, weaponskills = {[name] = true}, skills = {[name] = true}}
-- Returns a full profile and a list of names that were dropped, or nil and a message.
function profile.clean(raw, names)
    if type(raw) ~= 'table' or raw.app ~= 'AutoPilot' then return nil, 'This is not an AutoPilot profile' end
    local dropped = {}
    local p = {job = tostring(raw.job or ''):match('^%u%u%u$'), sub = tostring(raw.sub or ''):match('^%u%u%u$'), abilities = {}}

    local seen = {}
    for i, a in each(raw.abilities) do
        if i > 100 then break end
        if type(a) == 'table' and names.abilities[a.name] and not seen[a.name] then
            seen[a.name] = true
            local blocked = {}
            for _, id in each(a.blocked_by) do blocked[#blocked + 1] = number(id, 0, 2000) end
            p.abilities[#p.abilities + 1] = {name = a.name, on = a.on == true, buff = number(a.buff, 0, 2000),
                tp = number(a.tp, 0, 3000), max_tp = number(a.max_tp, 0, 3001), when = a.when == 'always' and 'always' or nil,
                timing = TIMING[a.timing] and a.timing or nil, chain_only = a.chain_only == true or nil, fuel = a.fuel == true or nil,
                enemy = a.enemy == true or nil, blocked_by = #blocked > 0 and blocked or nil}
        elseif type(a) == 'table' then
            dropped[#dropped + 1] = tostring(a.name)
        end
    end

    local function ws_list(t, max)
        local out = {}
        for _, n in each(t) do
            if #out >= max then break end
            if names.weaponskills[n] then out[#out + 1] = n else dropped[#dropped + 1] = tostring(n) end
        end
        return json.list(out)
    end
    local function by_key(t, max, allowed)
        local out = {}
        for k, v in pairs(type(t) == 'table' and t or {}) do
            if type(k) == 'string' and (not allowed or allowed[k]) then out[k] = ws_list(v, max) end
        end
        return out
    end

    local ws = type(raw.ws) == 'table' and raw.ws or {}
    p.ws = {on = ws.on ~= false, tp = number(ws.tp, 1000, 3000, 1000), prefer = by_key(ws.prefer, 30, names.skills),
        prefer_by_mode = by_key(ws.prefer_by_mode, 30), avoid = ws_list(ws.avoid, 100), tp_by = {}}
    for k, v in pairs(type(ws.tp_by) == 'table' and ws.tp_by or {}) do
        if names.weaponskills[k] then p.ws.tp_by[k] = number(v, 1000, 3000) end
    end
    local c = type(raw.chain) == 'table' and raw.chain or {}
    p.chain = {mode = MODES[tostring(c.mode)] and tostring(c.mode) or 'auto', start_tp = number(c.start_tp, 1000, 3000, 2000),
        custom = by_key(c.custom, 12, names.skills), aeonic = {}, off = {}, spam = {}}
    for k, v in pairs(type(c.off) == 'table' and c.off or {}) do
        if names.skills[k] and v == true then p.chain.off[k] = true end
    end
    for k, v in pairs(type(c.spam) == 'table' and c.spam or {}) do
        if names.skills[k] and names.weaponskills[v] then p.chain.spam[k] = v end
    end
    -- Only for the web page: which weapon types to preview with an aeonic weapon.
    for k, v in pairs(type(c.aeonic) == 'table' and c.aeonic or {}) do
        if names.skills[k] and type(v) == 'boolean' then p.chain.aeonic[k] = v end
    end
    local l = type(raw.low_hp) == 'table' and raw.low_hp or {}
    p.low_hp = {on = l.on == true, hpp = number(l.hpp, 1, 99, 50), restore = number(l.restore, 2, 100, 80),
        mode = tostring(l.mode or 'DT'):match('^[%w _-]+$') or 'DT'}
    p.chase = raw.chase == true
    p.zone_off = raw.zone_off ~= false
    return p, dropped
end

-- The text of a profile file. Never includes the character's name.
function profile.encode(p, job, sub)
    return json.encode({app = 'AutoPilot', version = 1, job = job, sub = sub, abilities = json.list(p.abilities),
        ws = p.ws, chain = p.chain, low_hp = p.low_hp, chase = p.chase == true, zone_off = p.zone_off ~= false}) .. '\n'
end

return profile
