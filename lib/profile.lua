-- Turns a shared profile file into a safe profile, and a profile back into a file.
-- Anything the game doesn't know is dropped, so a stranger's file can only pick real abilities and weaponskills.
local json = require('lib/json')
local items = require('lib/items')
local spells = require('lib/spells')
local profile = {MAX_TRUSTS = 5, MAX_ENEMIES = 50, MAX_NAMES = 10}

local TIMING = {before_ws = true}
local MODES = {off = true, auto = true, custom = true, ['2'] = true, ['3'] = true, ['4'] = true, ['5'] = true, ['6'] = true}

local function number(v, low, high, default)
    if type(v) ~= 'number' or v ~= v then return default end
    return math.max(low, math.min(high, math.floor(v + 0.5)))
end

local function each(t) return ipairs(type(t) == 'table' and t or {}) end

local SIDES = {any = true, front = true, behind = true, left = true, right = true}
local ENGAGE = {off = true, target = true, party = true, assist = true, list = true, any = true}
local function yalms(v, low, high, default) -- keeps one decimal
    if type(v) ~= 'number' or v ~= v then return default end
    return math.max(low, math.min(high, math.floor(v * 10 + 0.5) / 10))
end
-- The enemies to attack or leave alone, by name or by ID. They are only ever compared with what the game says.
local function mob_text(v)
    if type(v) == 'number' and v == math.floor(v) and v > 0 and v < 2^32 then v = ('%d'):format(v) end
    v = type(v) == 'string' and v:match('^%s*(.-)%s*$') or ''
    return #v <= 40 and v:match("^[%w_ '.,!&#:()-]+$") or nil
end
local function enemies(raw)
    local out, seen = json.list({}), {}
    for _, e in each(raw) do
        local mob = type(e) == 'table' and mob_text(e.mob)
        if #out < profile.MAX_ENEMIES and mob and not seen[mob:lower()] then
            seen[mob:lower()] = true
            out[#out + 1] = {mob = mob, name = mob:match('^%d+$') and mob_text(e.name) or nil, never = e.never == true or nil}
        end
    end
    return out
end
local function optional(v, low, high) if type(v) == 'number' then return number(v, low, high) end end

-- What goes first, and what to hold back while something is wrong.
profile.GROUPS = {'cures', 'removal', 'raise', 'medicine', 'trusts', 'abilities', 'weaponskills', 'buffs', 'combat'}
profile.STOPS = {'weaponskills', 'abilities', 'healing', 'buffs', 'fights', 'moving'}
function profile.priority(raw)
    raw = type(raw) == 'table' and raw or {}
    local wanted, order = {}, {}
    local raises = false
    for _, g in each(raw.order) do
        wanted[#wanted + 1] = g
        if g == 'raise' then raises = true end
    end
    local old = true -- orders from before version 0.5 have no magic in them: healing goes first
    for _, g in ipairs(wanted) do if g == 'cures' or g == 'removal' or g == 'buffs' then old = false end end
    if old then
        table.insert(wanted, 1, 'cures')
        table.insert(wanted, 2, 'removal')
    end
    for _, g in ipairs(profile.GROUPS) do wanted[#wanted + 1] = g end -- anything left out goes last, as combat did before it was in the list
    for _, g in ipairs(wanted) do
        local known, used = false, false
        for _, k in ipairs(profile.GROUPS) do if k == g then known = true end end
        for _, k in ipairs(order) do if k == g then used = true end end
        if known and not used then order[#order + 1] = g end
    end
    if not raises then -- an order from before it could raise: right after removing status effects
        local at
        for i, g in ipairs(order) do if g == 'raise' then at = i end end
        table.remove(order, at)
        for i, g in ipairs(order) do if g == 'removal' then at = i + 1 end end
        table.insert(order, at, 'raise')
    end
    local hold, seen = json.list({}), {}
    for _, h in each(type(raw.hold) == 'table' and raw.hold or {{when = 'Doom', stop = {'weaponskills'}}}) do
        if type(h) == 'table' and type(h.when) == 'string' and (h.when == 'HP' or items.status[h.when]) and not seen[h.when] then
            seen[h.when] = true
            local asked, stop = {}, json.list({})
            for _, x in each(h.stop) do if type(x) == 'string' then asked[x] = true end end
            for _, x in ipairs(profile.STOPS) do if asked[x] then stop[#stop + 1] = x end end
            hold[#hold + 1] = {when = h.when, hpp = h.when == 'HP' and number(h.hpp, 1, 99, 30) or nil, stop = stop}
        end
    end
    -- The others have their own switch: profile.magic.cures.on and so on.
    return {order = order, hold = hold, abilities = raw.abilities ~= false, combat = raw.combat ~= false}
end

-- A player's or trust's name, to choose who gets a buff.
local function who_text(v)
    v = type(v) == 'string' and v:match('^%s*(.-)%s*$') or ''
    return #v <= 20 and v:match("^%a[%w_' -]*$") or nil
end

-- Healing and buffs. Everything is off until you switch it on.
function profile.magic(raw, dropped)
    local function part(t, key) return type(t) == 'table' and type(t[key]) == 'table' and t[key] or {} end
    local c, w, r, b, h, up = part(raw, 'cures'), part(raw, 'who'), part(raw, 'removal'), part(raw, 'buffs'), part(raw, 'helpers'), part(raw, 'raise')
    local function people(list)
        local names, used = json.list({}), {}
        for _, n in each(list) do
            n = who_text(n)
            if n and not used[n:lower()] and #names < profile.MAX_NAMES then
                used[n:lower()] = true
                names[#names + 1] = n
            end
        end
        return names
    end
    local hpp = number(c.hpp, 1, 99, 75)
    local out = {
        cures = {on = c.on == true, hpp = hpp, danger = math.min(hpp, number(c.danger, 1, 99, 40)),
            group = c.group ~= false, group_hpp = number(c.group_hpp, 1, 99, 80), group_count = number(c.group_count, 2, 6, 3)},
        who = {me = w.me ~= false, players = w.players ~= false, trusts = w.trusts ~= false, alliance = w.alliance ~= false},
        removal = {on = r.on == true, list = json.list({})},
        buffs = {on = b.on == true, mpp = number(b.mpp, 0, 99, 30), list = json.list({})},
        helpers = {on = h.on == true, list = json.list({}), martyr = number(h.martyr, 1, 99, 30), devotion = number(h.devotion, 1, 99, 30), devotion_to = people(h.devotion_to)},
        raise = {on = up.on == true, mpp = number(up.mpp, 0, 99, 30), fight = up.fight ~= false, players = up.players ~= false, alliance = up.alliance ~= false, list = json.list({})},
    }
    local picked = type(up.list) ~= 'table' and spells.raises or up.list
    for _, n in ipairs(spells.raises) do
        for _, x in each(picked) do if x == n then out.raise.list[#out.raise.list + 1] = n break end end
    end
    local known, seen = {}, {}
    for _, x in ipairs(spells.removals) do known[x.name] = true end
    for _, x in each(r.list) do
        if type(x) == 'table' and known[x.name] and not seen[x.name] then
            seen[x.name] = true
            out.removal.list[#out.removal.list + 1] = {name = x.name, on = x.on ~= false}
        end
    end
    for _, x in ipairs(spells.removals) do -- anything left out goes last
        if not seen[x.name] then out.removal.list[#out.removal.list + 1] = {name = x.name, on = true} end
    end
    seen = {}
    for _, x in each(b.list) do
        local def = type(x) == 'table' and type(x.name) == 'string' and spells.buffs[x.name]
        if def and not seen[x.name] then
            seen[x.name] = true
            local entry = {name = x.name, on = x.on == true, fight = x.fight == true or nil, accession = def.accession and x.accession == true or nil}
            if def.to == 'one' then
                entry.me, entry.everyone, entry.names = x.me ~= false, x.everyone == true, people(x.names)
            end
            out.buffs.list[#out.buffs.list + 1] = entry
        elseif not def and dropped then
            dropped[#dropped + 1] = tostring(type(x) == 'table' and x.name or x)
        end
    end
    local asked, names = {}, {}
    for _, n in each(h.list) do if type(n) == 'string' then asked[n] = true end end
    for n in pairs(spells.helpers) do if asked[n] then names[#names + 1] = n end end
    table.sort(names)
    for _, n in ipairs(names) do out.helpers.list[#out.helpers.list + 1] = n end
    return out
end

-- Trusts, medicine, movement and magic, for any profile: missing parts get safe defaults.
function profile.extras(raw, names, dropped)
    dropped = dropped or {}
    local function part(key) return type(raw[key]) == 'table' and raw[key] or {} end
    local t, m, v = part('trusts'), part('medicine'), part('move')

    local trusts, seen = {on = t.on == true, list = json.list({})}, {}
    for _, n in each(t.list) do
        if #trusts.list >= profile.MAX_TRUSTS then break end
        if type(n) == 'string' and names.trusts[n] then
            if not seen[n] then trusts.list[#trusts.list + 1] = n end
            seen[n] = true
        else
            dropped[#dropped + 1] = tostring(n)
        end
    end

    local medicine = {on = m.on == true, rules = json.list({})}
    seen = {}
    for i, r in each(m.rules) do
        if i > 40 then break end
        if type(r) == 'table' and type(r.item) == 'string' and names.items[r.item] then
            if not seen[r.item] then
                -- Only what this item can do: Echo Drops for Silence, potions for HP, food for having no food.
                local can, wanted, cures, below = items.options[r.item] or {}, {}, {}, {}
                for _, c in each(r.cures) do if type(c) == 'string' then wanted[c] = true end end
                for _, c in ipairs(can.cures or {}) do
                    if wanted[c] or #can.cures == 1 then cures[#cures + 1] = c end
                end
                for _, k in ipairs(can.below or {}) do below[k] = optional(r[k], 1, k == 'tp' and 3000 or 99) end
                medicine.rules[#medicine.rules + 1] = {item = r.item, on = r.on == true, cures = #cures > 0 and cures or nil,
                    hpp = below.hpp, mpp = below.mpp, tp = below.tp, food = not items.options[r.item] or nil, fight = r.fight == true or nil}
            end
            seen[r.item] = true
        else
            dropped[#dropped + 1] = tostring(type(r) == 'table' and r.item or r)
        end
    end

    local run = raw.chase == true -- what older profiles called it
    if type(v.run) == 'boolean' then run = v.run end
    local far = yalms(v.far, 1, 18, 2.5)
    local near = math.min(far - 1, yalms(v.near, 0, 17, 0))
    local close = far == 2.5 and near == 0 -- older profiles: on, unless you had set your own distance
    if type(v.close) == 'boolean' then close = v.close end
    local move = {run = run, close = close, far = far, near = near, face = v.face == true,
        side = SIDES[v.side] and v.side or 'any', engage = ENGAGE[v.engage] and v.engage or 'off',
        range = yalms(v.range, 1, 30, 20), assist = type(v.assist) == 'string' and #v.assist <= 15 and v.assist:match('^%a+$') or '',
        camp = v.camp == true, camp_range = yalms(v.camp_range, 5, 50, 25), camp_back = v.camp_back ~= false,
        enemies = enemies(v.enemies)}
    return {trusts = trusts, medicine = medicine, move = move, magic = profile.magic(raw.magic, dropped), priority = profile.priority(raw.priority)}
end

-- names: the abilities, weaponskills, skills, trusts and items a profile may mention, each {[name] = true}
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
    for k, v in pairs(profile.extras(raw, names, dropped)) do p[k] = v end
    if raw.magic == nil then p.magic = nil end -- so the built-in choices for this job can be used
    p.zone_off = raw.zone_off ~= false
    return p, dropped
end

-- The text of a profile file. Never includes the character's name.
function profile.encode(p, job, sub)
    return json.encode({app = 'AutoPilot', version = 1, job = job, sub = sub, abilities = json.list(p.abilities),
        ws = p.ws, chain = p.chain, low_hp = p.low_hp, trusts = p.trusts, medicine = p.medicine, move = p.move, magic = p.magic, priority = p.priority,
        zone_off = p.zone_off ~= false}) .. '\n'
end

return profile
