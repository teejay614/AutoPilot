-- Waltzes, blue magic cures and Cura. Picks sizes the same way as lib/magic.lua does for Cure and Curaga. Plain Lua.
-- s.waltzes[name] = {cost = TP, recast} for every waltz you have.
local magic = require('lib/magic')
local spells = require('lib/spells')
local defaults = require('lib/defaults')
local auras = require('lib/auras')
local heal = {KINDS = defaults.HEALS}
magic.heal = heal

local SABER, TRANCE, CONTRA, MISERY, SEAL = 410, 376, 582, 418, 78
local AREA_KEY = 'cure:area:'
local CLEANSE = 'Healing Waltz' -- takes off one status effect

-- How much one of these restores, until we have seen yours.
function heal.normal(name)
    for _, kind in pairs(heal.KINDS) do
        local n = kind.single and kind.single[name] or kind.area[name]
        if n then return n end
    end
end
function heal.names(kind)
    local out = {}
    for _, list in ipairs({heal.KINDS[kind].single or {}, heal.KINDS[kind].area}) do for n in pairs(list) do out[#out + 1] = n end end
    table.sort(out)
    return out
end
-- Which of them you can use now, by kind.
function heal.have(s)
    local out = {}
    for kind, K in pairs(heal.KINDS) do
        out[kind] = {}
        for _, name in ipairs(heal.names(kind)) do if (K.ja and s.waltzes or s.spells)[name] then out[kind][#out[kind] + 1] = name end end
    end
    return out
end
-- The waltzes you have, with what they cost now.
function heal.waltzes(s, recasts, abilities)
    local out = {}
    local names = heal.names('waltz')
    names[#names + 1] = CLEANSE
    for _, name in ipairs(names) do
        local ja = s.have[name] and abilities[name]
        if ja then out[name] = {cost = s.buffs[TRANCE] and 0 or ja.tp_cost or 0, recast = recasts[ja.recast_id] or 0} end
    end
    return out
end

-- The same snapshot, with TP in place of MP for waltzes. Divine Seal only helps healing magic, and Contradance does the same for a waltz.
local function seen_as(s, kind)
    if kind == 'cura' then return s end
    if kind == 'blue' then return setmetatable({buffs = {}}, {__index = s}) end
    return setmetatable({spells = s.waltzes or {}, mp = s.tp, mpp = 100, buffs = {[SEAL] = s.buffs[CONTRA]}}, {__index = s})
end
local function have_any(x, list)
    for name in pairs(list or {}) do if x.spells[name] then return true end end
    return false
end

-- People a waltz could not reach: too far, or behind a wall. They are left out until they come closer, or for a while.
local HOLD, CLOSER = 20, 1 -- seconds, yalms
local refused = {} -- [id] = {times, at, far, held}
-- The game refused a waltz. told: it said they are too far or out of sight. Once can be bad luck, so without that it takes two.
function heal.refuse(action, now, told)
    if not action.id then return false end
    local r = refused[action.id]
    if not r or now - r.at > HOLD + 15 then r = {times = 0} refused[action.id] = r end
    r.times, r.at, r.far = r.times + 1, now, action.far
    r.held = told or r.times > 1
    return r.held
end
function heal.reached(action) if action.id then refused[action.id] = nil end end
local function held(s, m)
    local r = refused[m.id]
    return r and r.held and s.now - r.at < HOLD and m.far > r.far - CLOSER or false
end

local function act(K, name, m, who, key, more)
    local a = {kind = K.ja and 'waltz' or 'spell', name = name, target = m.target, who = who, key = key}
    if K.ja and not m.me then a.id, a.far = m.id, m.far end
    for k, v in pairs(more) do a[k] = v end
    return a
end

-- Why no waltz can go now, or nil.
local function no_waltz(s, urgent)
    if s.blocked then return 'you are ' .. s.blocked end
    if s.buffs[SABER] then return 'Saber Dance stops waltzes' end
    if s.buffs[magic.INVISIBLE] and not urgent and not s.fighting then return 'you are Invisible' end
end

-- What to heal with this kind, or nil and what it is waiting for.
function heal.choose(s, p, kind)
    local K, c, cures = heal.KINDS[kind], p.magic[kind], p.magic.cures
    local alone = kind == 'cura' and not c.on and cures.on and s.alone and magic.misery_alone(p) -- Misery for when you are alone brings Cura with it
    if not c.on and not alone or kind == 'cura' and (c.misery or alone) and not s.buffs[MISERY] then return end
    local x = seen_as(s, kind)
    if not have_any(x, K.single) and not have_any(x, K.area) then return end
    local limits = {hpp = c.hpp or cures.hpp, danger = c.danger or cures.danger, ally_hpp = math.min(cures.ally_hpp, c.hpp or cures.hpp), first = cures.first, first_hpp = cures.first_hpp}
    local others, away = s, nil
    if K.ja then
        others = setmetatable({members = {}}, {__index = s})
        for _, m in ipairs(s.members) do
            if not held(s, m) then others.members[#others.members + 1] = m
            elseif m.hpp > 0 and m.hpp < limits.hpp then away = m end
        end
    end
    local all, worst, in_danger = magic.hurt(others, {magic = {cures = limits, who = p.magic.who}})
    local danger = worst and magic.how_bad(limits, worst) or false

    local me
    for _, m in ipairs(s.members) do if m.me then me = m end end
    if not me then return end
    local function near(m) return not m.ally and magic.apart(me, m) <= magic.AREA end
    local function skips(m) -- some blue magic only works on yourself
        if m.me or not K.me then return c.skip end
        local out = {}
        for _, list in ipairs({c.skip, K.me}) do for _, n in ipairs(list) do out[#out + 1] = n end end
        return out
    end
    local function why_not(urgent)
        if K.ja then return no_waltz(s, urgent) end
        return magic.stopped(s, urgent, '#cure')
    end

    -- Asleep, and nobody in danger: any of these wakes them.
    if K.single and in_danger == 0 and not why_not() then
        local asleep, close, missing = {}, 0, 0
        for _, m in ipairs(all) do
            if not m.me and magic.has(m, magic.SLEEP) and magic.ready(s, 'remove:' .. m.id .. ':Sleep') then
                asleep[#asleep + 1] = m
                if near(m) then close, missing = close + 1, missing + m.missing end
            end
        end
        if close > 1 and c.group then
            local name = magic.pick(x, K.area, c.skip, missing / close, c.group_over) or magic.smallest(x, K.area, c.skip)
            if name then return act(K, name, me, 'your party', 'remove:' .. asleep[1].id .. ':Sleep', {why = close .. ' asleep', removes = magic.SLEEP}) end
        end
        local m = asleep[1]
        for _, a in ipairs(asleep) do if a.hpp < m.hpp then m = a end end
        local name = m and (magic.pick(x, K.single, skips(m), m.missing, c.over) or magic.smallest(x, K.single, skips(m)))
        if name then return act(K, name, m, m.name, 'remove:' .. m.id .. ':Sleep', {why = 'Sleep', removes = magic.SLEEP}) end
    end

    local single, strong, soon
    if worst and K.single then single, strong, soon = magic.pick(x, K.single, skips(worst), worst.missing, c.over, danger) end
    -- Several hurt and close to you.
    if not K.single or c.group then
        local count, total, missing, reached = 0, 0, {}, {}
        for _, m in ipairs(all) do
            if near(m) and m.hpp < c.group_hpp then count, total, missing[m.id] = count + 1, total + m.missing, m.missing end
            reached[m.id] = near(m)
        end
        local name, power
        if count >= c.group_count and magic.ready(s, AREA_KEY .. kind) and not why_not(in_danger > 0) then name, power = magic.pick(x, K.area, c.skip, total / count, c.group_over, danger) end
        if name and danger then -- someone in danger comes first when this would miss them or do too little
            if not K.single then
                if cures.on and magic.pick(s, magic.CURES, cures.skip, worst.missing, cures.over, danger) then return end -- Curaga and Cure do that better
            elseif single and (in_danger < 2 or not reached[worst.id] or power < worst.missing and power < strong) then name = nil end
        end
        if name then return act(K, name, me, 'your party', AREA_KEY .. kind, {why = count .. ' hurt', cures = missing}) end
    end
    if not worst and away then return nil, ("Waltzes can't reach %s (%.0f yalms), waiting for them to come closer"):format(away.name, away.far) end
    if not worst or not K.single or not have_any(x, K.single) then return end
    local who = worst.me and 'you' or worst.name
    local why = why_not(in_danger > 0)
    if why then return nil, "Can't heal " .. who .. ', ' .. why end
    -- With little TP only a small one is left. In a fight the right one is a few hits away.
    if single and K.ja and s.engaged and not danger and strong < worst.missing / 2 then
        for name, power in pairs(K.single) do
            local w = x.spells[name]
            if w and w.cost > s.tp and power > strong then return nil, ('Building TP for a waltz on %s'):format(who) end
        end
    end
    if single then return act(K, single, worst, who, 'cure:' .. worst.id, {why = 'HP ' .. worst.hpp .. '%', cures = {[worst.id] = worst.missing}, danger = danger}) end
    if soon then return nil, 'Waiting for the right one for ' .. who end
    return nil, K.ja and ('No waltz ready for %s (TP %d)'):format(who, s.tp) or ('No blue cure ready for %s (MP %d)'):format(who, s.mp)
end

local cleansed = {} -- the last Healing Waltz on somebody that didn't help yet: [id] = {at, had = how many it could take off, tries}
-- One went off. It takes off one effect, and the game picks which.
function heal.cleansed(action, now)
    local last = cleansed[action.on]
    cleansed[action.on] = {at = now, had = action.had, tries = last and last.tries + 1 or 1}
end

-- Healing Waltz for a status effect of this level that you want removed, or nil and what it is waiting for. For when no spell of yours does it.
function heal.cleanse(s, p, level)
    local r, w = p.magic.removal, s.waltzes and s.waltzes[CLEANSE]
    if not w or not r.on or not r.waltz or r[level] == false then return end
    local rules, had = {}, {}
    for _, rule in ipairs(spells.removals) do rules[rule.name] = rule.waltz end
    local ill = {}
    for _, m in ipairs(magic.patients(s, p.magic.who)) do
        local n, on = 0, {} -- on = what can come off for good. One from an aura is back in a moment
        for _, list in pairs(rules) do
            for _, b in ipairs(list) do if m.status[b] and not auras.has(m.id, b, s.now) then n, on[b] = n + 1, true end end
        end
        local last = cleansed[m.id]
        if last and (n < last.had or s.now - last.at > 120) then last, cleansed[m.id] = nil, nil end
        local wait = last and s.now - last.at < math.min(60, 8 * last.tries) -- it took nothing off, so give it longer each time
        if n > 0 and not m.ally and not wait and not held(s, m) then ill[#ill + 1], had[m] = m, {n = n, status = on} end
    end
    for _, row in ipairs(r.list) do
        local rule = row.on and (row.level or 'normal') == level and rules[row.name]
        for _, m in ipairs(rule and ill or {}) do
            local key = 'remove:' .. m.id .. ':waltz' -- one for all their effects, as the game picks which comes off
            if magic.has(had[m], rule) and magic.ready(s, key) and magic.ready(s, 'remove:' .. m.id .. ':' .. row.name) then
                local who = m.me and 'you' or m.name
                local why = no_waltz(s)
                if why then return nil, ("Can't remove %s from %s, %s"):format(row.name, who, why) end
                if w.cost > s.tp then return nil, ('Building TP for Healing Waltz on %s'):format(who) end
                if w.recast > 0 then return end
                return act({ja = true}, CLEANSE, m, s.buffs[CONTRA] and 'your party' or who, key, {why = row.name, on = m.id, had = had[m].n})
            end
        end
    end
end

-- A waltz of ours went off: learn how much it heals. tried = the action.
function heal.landed(a, tried, powers, boost)
    for _, t in ipairs(a.targets or {}) do
        local hit = t.actions and t.actions[1] or {}
        local room, amount = tried.cures and tried.cures[t.id], hit.param or 0
        if room and amount > 0 then return magic.learn(powers, magic.seen, tried.name, amount / boost, room / boost, heal.normal(tried.name)) end
    end
end

return heal
