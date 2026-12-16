-- Healing and buffs: who needs what, and which spell to cast. It only decides. AutoPilot.lua reads the game and casts.
-- s.members = you, your party and your alliance (ally = true): {target = '<p1>', id, name, me, trust, hpp, missing, status = {[buff id] = true}, x, y, far}
-- s.spells[name] = {cost, recast, time} for every spell you can cast with these jobs. s.mp, s.no_magic, s.fighting, s.powers.
local spells = require('lib/spells')
local magic = {}

magic.REACH, magic.AREA = 20, 10 -- yalms: how far a spell goes, and how far it spreads
local INVISIBLE = 69
local SEAL, SUB_ON, SUB_FULL, REFRESHING = 78, 187, 188, 43
local LIGHT, DARK, ADDENDUM_BLACK, MISERY = 358, 359, 402, 418
local ENOUGH = 0.85 -- a cure that fills this much of what is missing will do

local removal = {}
for _, r in ipairs(spells.removals) do removal[r.name] = r end

local function ready(s, key) return s.now >= (s.backoff[key] or 0) end
local function has(m, ids)
    for _, id in ipairs(ids) do if m.status[id] then return true end end
    return false
end
local function apart(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end

local function usable(s, name)
    local sp = s.spells[name]
    return sp and sp.recast <= 0 and s.mp >= sp.cost
end
-- The best version you have of something like Regen, strongest first.
local function best(s, list)
    for _, name in ipairs(list) do if s.spells[name] then return name end end
end
-- The smallest one that does the job and can be cast now, or else the strongest.
local function pick(s, powers, need)
    local small, strong
    local function power(name) return (s.powers[name] or powers[name]) * (s.buffs[SEAL] and 2 or 1) end
    for name in pairs(powers) do
        if usable(s, name) then
            if power(name) >= need and (not small or power(name) < power(small)) then small = name end
            if not strong or power(name) > power(strong) then strong = name end
        end
    end
    local name = small or strong
    return name, name and power(name)
end

-- What stops all casting right now, or nil. urgent is for Doom and people in danger.
local function stopped(s, urgent)
    if s.no_magic then return s.no_magic end
    if not ready(s, '#magic') then return 'spells are being refused' end
    if s.buffs[INVISIBLE] and not urgent and not s.fighting then return 'you are Invisible' end
end

-- Living people you look after and can reach.
local function patients(s, who)
    local out = {}
    for _, m in ipairs(s.members) do
        local wanted = m.ally and who.alliance or not m.ally and (m.me and who.me or m.trust and who.trusts or not m.me and not m.trust and who.players)
        if wanted and m.hpp > 0 and m.far <= magic.REACH then out[#out + 1] = m end
    end
    return out
end

-- Who needs a cure most: people in danger, then your own party before the alliance, then the lowest HP.
local function first(a, b, danger)
    if not b then return true end
    local x, y = a.hpp < danger, b.hpp < danger
    if x ~= y then return x end
    if (a.ally or false) ~= (b.ally or false) then return not a.ally end
    return a.hpp < b.hpp
end

local function cast(name, m, key, more)
    local a = {kind = 'spell', name = name, target = m.target, who = m.me and 'you' or m.name, key = key}
    for k, v in pairs(more or {}) do a[k] = v end
    return a
end

------------------------------------------------------------------ cures

-- Returns a spell to cast, or nil and what it is waiting for.
function magic.cure(s, p)
    local c = p.magic.cures
    if not c.on then return end
    local all, worst, in_danger = patients(s, p.magic.who), nil, false
    for _, m in ipairs(all) do
        if m.hpp < c.hpp and ready(s, 'cure:' .. m.id) and first(m, worst, c.danger) then worst = m end
        if m.hpp < c.danger then in_danger = true end
    end

    -- Several hurt and close together: the spot that reaches the most of them. Curaga only works on your own party.
    local middle, reached, total = nil, {}, 0
    if c.group then
        local own = {}
        for _, m in ipairs(all) do if not m.ally then own[#own + 1] = m end end
        for _, spot in ipairs(own) do
            local near, missing = {}, 0
            for _, m in ipairs(own) do
                if m.hpp < c.group_hpp and apart(spot, m) <= magic.AREA then
                    near[#near + 1], near[m.id], missing = m, true, missing + m.missing
                end
            end
            if ready(s, 'cure:' .. spot.id) and #near >= c.group_count and (#near > #reached or #near == #reached and missing > total) then
                middle, reached, total = spot, near, missing
            end
        end
    end
    if not worst and not middle then return end
    local why = stopped(s, in_danger)
    if why then return nil, "Can't cure, " .. why end

    local danger = worst and worst.hpp < c.danger
    local single, strength
    if worst then single, strength = pick(s, spells.cures, worst.missing * (danger and 1 or ENOUGH)) end
    if middle then
        local name, power = pick(s, spells.curagas, total / #reached * ENOUGH)
        -- Someone in danger comes first when Curaga would miss them or do too little.
        if name and not (danger and single and (not reached[worst.id] or power < worst.missing and power < strength)) then
            local missing = {}
            for _, m in ipairs(reached) do missing[m.id] = m.missing end
            return cast(name, middle, 'cure:' .. middle.id, {why = #reached .. ' hurt', cures = missing, danger = danger})
        end
    end
    if not worst then return end
    if single then
        return cast(single, worst, 'cure:' .. worst.id, {why = 'HP ' .. worst.hpp .. '%', cures = {[worst.id] = worst.missing}, danger = danger})
    end
    if next(s.spells) and best(s, {'Cure VI', 'Cure V', 'Cure IV', 'Cure III', 'Cure II', 'Cure'}) then
        return nil, ('No cure ready for %s (MP %d)'):format(worst.me and 'you' or worst.name, s.mp)
    end
    return nil, "Your jobs can't cast Cure"
end

------------------------------------------------------------------ status effects

function magic.remove(s, p)
    local r = p.magic.removal
    if not r.on then return end
    local all = patients(s, p.magic.who)
    local waiting
    for _, row in ipairs(r.list) do
        local rule = removal[row.name]
        local asleep = row.name == 'Sleep'
        local ill = {}
        for _, m in ipairs(row.on and all or {}) do
            if has(m, rule.status) and not (asleep and m.me) and not (m.ally and rule.spell == 'Erase') and ready(s, 'remove:' .. m.id .. ':' .. row.name) then ill[#ill + 1] = m end
        end
        local m, spell = ill[1], rule.spell
        if m and asleep and #ill > 1 and not m.ally and not ill[2].ally and apart(m, ill[2]) <= magic.AREA and usable(s, 'Curaga') then spell = 'Curaga' end
        if m then
            local why = stopped(s, row.name == 'Doom')
            if why then waiting = waiting or "Can't remove " .. row.name .. ', ' .. why
            elseif usable(s, spell) then
                return cast(spell, m, 'remove:' .. m.id .. ':' .. row.name, {why = row.name, removes = rule.status, quick = row.name == 'Doom' or nil,
                    caress = not asleep and spell ~= 'Erase' and row.name ~= 'Doom'})
            end
        end
    end
    return nil, waiting
end

------------------------------------------------------------------ buffs

local function wants(b, def, m)
    if def.to == 'me' then return m.me end
    if m.me then return b.me end
    if b.everyone then return true end
    for _, n in ipairs(b.names) do if n:lower() == m.name:lower() then return true end end
    return false
end

function magic.buff(s, p)
    local b = p.magic.buffs
    if not b.on then return end
    local taken = {} -- taken: who already gets one of a kind, like Haste before Flurry
    for _, x in ipairs(b.list) do
        local def = spells.buffs[x.name]
        local name, area = x.on and best(s, def.spells), x.on and def.area and best(s, def.area)
        if name and (s.fighting or not x.fight) then
            local key = ':' .. x.name
            local need, close = {}, {}
            for _, m in ipairs(s.members) do
                local kind = def.group and def.group .. m.id
                if m.hpp > 0 and not m.ally and wants(x, def, m) and not (kind and taken[kind]) then
                    if kind then taken[kind] = true end
                    local useless = x.name == 'Refresh' and (m.status[SUB_ON] or m.status[SUB_FULL])
                    if m.far <= magic.REACH and not useless and not has(m, def.status) and ready(s, 'buff:' .. m.id .. key) then
                        need[#need + 1] = m
                        if m.far <= magic.AREA then close[#close + 1] = m end
                    end
                end
            end
            if need[1] then
                local why = stopped(s)
                if why then return nil, "Can't cast " .. name .. ', ' .. why end
                if s.mpp < b.mpp then return nil, 'Saving MP for cures' end
                local more = {why = 'buff', buff = x.name, gives = def.status}
                if area and #close > 1 then
                    if usable(s, area) then return cast(area, s.members[1], 'buff:' .. s.members[1].id .. key, more) end
                elseif usable(s, name) then
                    return cast(name, need[1], 'buff:' .. need[1].id .. key, more)
                end
            end
        end
    end
end

------------------------------------------------------------------ job abilities that help

local function helps(s, p, name)
    local on
    for _, n in ipairs(p.magic.helpers.on and p.magic.helpers.list or {}) do if n == name then on = true end end
    if not on or not s.have[name] or not ready(s, name) then return false end
    if name == 'Addendum: White' then return (s.charges or 0) > 0 end -- it shares its timer with the other stratagems
    return (s.recast[name] or 0) <= 0
end
local function use(name, text) return {kind = 'ja', name = name, buff = spells.helpers[name], helper = true}, text or 'Using ' .. name end

-- Ones to keep up, like Afflatus Solace.
function magic.upkeep(s, p)
    if s.buffs[INVISIBLE] and not s.fighting then return end
    local b = s.buffs
    local white, dark = b[LIGHT] or b[spells.helpers['Addendum: White']], b[DARK] or b[ADDENDUM_BLACK]
    if not b[spells.helpers['Afflatus Solace']] and not b[MISERY] and helps(s, p, 'Afflatus Solace') then return use('Afflatus Solace') end
    if not white and not dark and helps(s, p, 'Light Arts') then return use('Light Arts') end
    if b[LIGHT] and helps(s, p, 'Addendum: White') then return use('Addendum: White') end
    if helps(s, p, 'Sublimation') then
        if b[SUB_FULL] and s.mpp < 50 or b[SUB_ON] and s.mpp < 20 then return use('Sublimation', 'Using Sublimation for MP') end
        if not b[SUB_ON] and not b[SUB_FULL] and not b[REFRESHING] and s.hpp > 60 then return use('Sublimation', 'Storing MP with Sublimation') end
    end
end

-- One to use right before this spell.
function magic.before(s, p, action)
    if action.cures and action.danger and not s.buffs[SEAL] and helps(s, p, 'Divine Seal') then return use('Divine Seal', 'Using Divine Seal before ' .. action.name) end
    if action.caress and not s.buffs[spells.helpers['Divine Caress']] and helps(s, p, 'Divine Caress') then
        return use('Divine Caress', 'Using Divine Caress before ' .. action.name)
    end
end

------------------------------------------------------------------ for the page

-- Why magic isn't doing anything, if it is on. Empty when there is nothing to say.
function magic.note(s, p)
    local m = p.magic
    if not (m.cures.on or m.removal.on or m.buffs.on) then return '' end
    if not next(s.spells) then return "Your jobs can't cast any of these spells right now." end
    if not s.on then return 'Waiting: Auto is off. Turn it on to start casting.' end
    if s.no_magic then return 'Waiting: ' .. s.no_magic .. '.' end
    if not ready(s, '#magic') then return 'The game is refusing spells, trying again soon.' end
    if s.buffs[INVISIBLE] and not s.fighting then return 'Waiting: you are Invisible.' end
    return ''
end

-- Buffs you can cast right now, by the name on the page.
function magic.castable(s)
    local out = {}
    for name, def in pairs(spells.buffs) do if best(s, def.spells) then out[#out + 1] = name end end
    table.sort(out)
    return out
end

return magic
