-- Healing and buffs: who needs what, and which spell to cast. It only decides. AutoPilot.lua reads the game and casts.
-- s.members = you, your party and your alliance (ally = true): {target = '<p1>', id, name, me, trust, hpp, missing, status = {[buff id] = true}, x, y, far}
-- s.spells[name] = {cost, recast, time} for every spell you can cast with these jobs. s.mp, s.no_magic, s.fighting, s.powers.
local spells = require('lib/spells')
local magic = {}

magic.REACH, magic.AREA = 20, 10 -- yalms: how far a spell goes, and how far it spreads
local INVISIBLE = 69
local SEAL, SUB_ON, SUB_FULL, REFRESHING = 78, 187, 188, 43
local ACCESSION = spells.helpers.Accession
local LIGHT, DARK, ADDENDUM_BLACK, MISERY = 358, 359, 402, 418
local ENOUGH = 0.85 -- a cure that fills this much of what is missing will do, while you save MP
local LOW_MP, PLENTY = 30, 60
-- How big a cure has to be, times what is missing. In a fight people keep losing HP while you cast.
local function margin(s, danger)
    local mpp = s.mpp or 100
    if danger then return s.fighting and mpp >= LOW_MP and 1.25 or 1 end
    return s.fighting and mpp >= PLENTY and 1 or ENOUGH
end
local TOO_MUCH = 1.8 -- don't use a cure this many times too big on someone who isn't in danger, if a smaller one does half the job

-- Learns how much your cure restores. It only shows what was still missing, and others may have healed them while you cast.
-- So a bigger number counts right away, and a smaller one only when they still had room for more (room) and it keeps happening.
local KEEP, SURE = 6, 3
magic.seen = {} -- the last smaller amounts of each cure
function magic.learn(powers, seen, name, amount, room, normal)
    local old = powers[name] or normal
    if amount >= old then
        powers[name], seen[name] = amount, nil
    elseif amount >= normal * 0.3 and amount < room * 0.9 then
        local list = seen[name] or {}
        seen[name] = list
        list[#list + 1] = amount
        if #list > KEEP then table.remove(list, 1) end
        if #list >= SURE then powers[name] = math.max(unpack(list)) end
    end
end

local removal = {}
for _, r in ipairs(spells.removals) do removal[r.name] = r end

local function ready(s, key) return s.now >= (s.backoff[key] or 0) end
local function has(m, ids)
    for _, id in ipairs(ids) do if m.status[id] then return true end end
    return false
end
local function apart(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2) end

local function usable(s, name, times)
    local sp = s.spells[name]
    return sp and sp.recast <= 0 and s.mp >= sp.cost * (times or 1)
end
-- The best version you have of something like Regen, strongest first.
local function best(s, list)
    for _, name in ipairs(list) do if s.spells[name] then return name end end
end
-- The smallest one that does the job and can be cast now, or else the strongest.
local function pick(s, powers, need, spread, danger) -- spread: only what Accession works on, at its price
    local small, strong, below
    local function power(name) return (s.powers[name] or powers[name]) * (s.buffs[SEAL] and 2 or 1) end
    for name in pairs(powers) do
        if (not spread or spells.accession[name]) and usable(s, name, spread and 2) then
            if power(name) >= need and (not small or power(name) < power(small)) then small = name end
            if power(name) < need and (not below or power(name) > power(below)) then below = name end
            if not strong or power(name) > power(strong) then strong = name end
        end
    end
    if small and below and not danger and power(small) > need * TOO_MUCH and power(below) >= need / 2 then small = below end
    local name = small or strong
    return name, name and power(name)
end

-- What stops all casting right now, or nil. urgent is for Doom and people in danger.
local function stopped(s, urgent, key) -- key: cures have their own pause, so nothing else holds them up
    if s.no_magic then return s.no_magic end
    if not ready(s, key or '#magic') then return 'spells are being refused' end
    if s.buffs[INVISIBLE] and not urgent and not s.fighting then return 'you are Invisible' end
end

magic.ready, magic.has, magic.usable, magic.best, magic.stopped = ready, has, usable, best, stopped -- for lib/attack.lua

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

-- Whether you picked this ability and can use it now.
local function helps(s, p, name)
    local on
    for _, n in ipairs(p.magic.helpers.on and p.magic.helpers.list or {}) do if n == name then on = true end end
    if not on or s.no_ja or not s.have[name] or not ready(s, name) then return false end
    if name == 'Addendum: White' or name == 'Accession' then return (s.charges or 0) > 0 end -- they share a timer with the other stratagems
    return (s.recast[name] or 0) <= 0
end
-- Accession spreads your next white spell. It needs Light Arts or its addendum.
local function can_spread(s, p)
    return s.buffs[ACCESSION] or (s.buffs[LIGHT] or s.buffs[spells.helpers['Addendum: White']]) and helps(s, p, 'Accession')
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
    local why = stopped(s, in_danger, '#cure')
    if why then return nil, "Can't cure, " .. why end

    local danger = worst and worst.hpp < c.danger
    local single, strength
    if worst then single, strength = pick(s, spells.cures, worst.missing * margin(s, danger), nil, danger) end
    if middle then
        local name, power = pick(s, spells.curagas, total / #reached * margin(s, danger), nil, danger)
        local spread = (s.buffs[ACCESSION] or not name) and can_spread(s, p)
        if spread then
            local other, strong = pick(s, spells.cures, total / #reached * margin(s, danger), true, danger)
            if other then name, power = other, strong else spread = nil end
        end
        -- Someone in danger comes first when Curaga would miss them or do too little.
        if name and not (danger and single and (not reached[worst.id] or power < worst.missing and power < strength)) then
            local missing = {}
            for _, m in ipairs(reached) do missing[m.id] = m.missing end
            return cast(name, middle, 'cure:' .. middle.id, {why = #reached .. ' hurt', cures = missing, danger = danger, spread = spread and true or nil})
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

-- Martyr heals at once, so it works while you move, are silenced or have no MP.
function magic.martyr(s, p)
    if s.hpp < 60 or s.buffs[INVISIBLE] or not helps(s, p, 'Martyr') then return end
    local worst
    for _, m in ipairs(patients(s, p.magic.who)) do
        if not m.me and not m.ally and m.hpp < p.magic.helpers.martyr and (not worst or m.hpp < worst.hpp) then worst = m end
    end
    if worst then return {kind = 'ja', name = 'Martyr', target = worst.target}, ('Using Martyr on %s (HP %d%%)'):format(worst.name, worst.hpp) end
end

------------------------------------------------------------------ raising

-- Your own party first, then whoever is nearest, with the strongest raise you picked.
function magic.raise(s, p)
    local r = p.magic.raise
    if not r.on then return end
    local who
    for _, m in ipairs(s.members) do
        local wanted = m.dead and not m.me and not m.trust and (m.ally and r.alliance or not m.ally and r.players)
        if wanted and m.far <= magic.REACH and ready(s, 'raise:' .. m.id)
            and (not who or who.ally and not m.ally or (who.ally or false) == (m.ally or false) and m.far < who.far) then who = m end
    end
    if not who then return end
    local best_one = best(s, r.list)
    if not best_one then return nil, "Can't raise " .. who.name .. ' with what you picked' end
    if s.fighting and not r.fight then return nil, 'Raising ' .. who.name .. ' after the fight' end
    local why = stopped(s)
    if why then return nil, "Can't raise " .. who.name .. ', ' .. why end
    if s.fighting and s.mpp < r.mpp then return nil, 'Saving MP, not raising ' .. who.name .. ' yet' end
    for _, name in ipairs(r.list) do
        if usable(s, name) then return cast(name, who, 'raise:' .. who.id, {why = 'knocked out', raises = true}) end
    end
    return nil, ('No raise ready for %s (MP %d)'):format(who.name, s.mp)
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
                -- Two or more of your party with the same thing: one spell for all of them.
                local near = 1
                for _, x in ipairs(ill) do if x ~= m and not x.ally and not m.ally and apart(m, x) <= magic.AREA then near = near + 1 end end
                local spread = near > 1 and not asleep and spells.accession[spell] and usable(s, spell, 2) and can_spread(s, p)
                return cast(spell, m, 'remove:' .. m.id .. ':' .. row.name, {why = row.name, removes = rule.status, quick = row.name == 'Doom' or nil,
                    caress = not asleep and spell ~= 'Erase' and row.name ~= 'Doom', spread = spread and true or nil})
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
                    if x.accession and spells.accession[name] and usable(s, name, 2) and can_spread(s, p) then
                        for _, m in ipairs(s.members) do -- is there anyone near who would get it too?
                            if m.id ~= need[1].id and m.hpp > 0 and not m.ally and apart(m, need[1]) <= magic.AREA and not has(m, def.status) then more.spread = true end
                        end
                    end
                    return cast(name, need[1], 'buff:' .. need[1].id .. key, more)
                end
            end
        end
    end
end

------------------------------------------------------------------ job abilities that help

local function use(name, text) return {kind = 'ja', name = name, buff = spells.helpers[name], helper = true}, text or 'Using ' .. name end

local STORE_TIME = 120 -- seconds Sublimation has to have been storing before it is worth using early
-- Ones to keep up, like Afflatus Solace.
function magic.upkeep(s, p)
    if s.buffs[INVISIBLE] and not s.fighting then return end
    local b = s.buffs
    local white, dark = b[LIGHT] or b[spells.helpers['Addendum: White']], b[DARK] or b[ADDENDUM_BLACK]
    if not b[spells.helpers['Afflatus Solace']] and not b[MISERY] and helps(s, p, 'Afflatus Solace') then return use('Afflatus Solace') end
    if not white and not dark and helps(s, p, 'Light Arts') then return use('Light Arts') end
    if b[LIGHT] and helps(s, p, 'Addendum: White') then return use('Addendum: White') end
    if helps(s, p, 'Sublimation') then
        if b[SUB_FULL] and s.mpp < 50 or b[SUB_ON] and s.mpp < 20 and (s.stored or 0) >= STORE_TIME then return use('Sublimation', 'Using Sublimation for MP') end
        if not b[SUB_ON] and not b[SUB_FULL] and not b[REFRESHING] and s.hpp > 60 then return use('Sublimation', 'Storing MP with Sublimation') end
    end
    if s.hpp > 70 and helps(s, p, 'Devotion') then
        local h, best_for = p.magic.helpers, nil
        for _, m in ipairs(s.members) do
            local wanted = #h.devotion_to == 0
            for _, n in ipairs(h.devotion_to) do if n:lower() == m.name:lower() then wanted = true end end
            -- No MP at all is a job without any. Players go before trusts.
            if wanted and not m.me and not m.ally and m.hpp > 0 and m.mpp > 0 and m.mpp < h.devotion and m.far <= magic.AREA
                and (not best_for or best_for.trust and not m.trust or (best_for.trust or false) == (m.trust or false) and m.mpp < best_for.mpp) then best_for = m end
        end
        if best_for then return {kind = 'ja', name = 'Devotion', target = best_for.target}, ('Using Devotion on %s (MP %d%%)'):format(best_for.name, best_for.mpp) end
    end
end

-- One to use right before this spell.
function magic.before(s, p, action)
    if action.boost then return {kind = 'ja', name = action.boost, buff = action.boost_buff, helper = true}, ('Using %s before %s'):format(action.boost, action.name) end
    if action.spread and not s.buffs[ACCESSION] then return use('Accession', 'Using Accession before ' .. action.name) end
    if action.cures and action.danger and not s.buffs[SEAL] and helps(s, p, 'Divine Seal') then return use('Divine Seal', 'Using Divine Seal before ' .. action.name) end
    if action.caress and not s.buffs[spells.helpers['Divine Caress']] and helps(s, p, 'Divine Caress') then
        return use('Divine Caress', 'Using Divine Caress before ' .. action.name)
    end
end

------------------------------------------------------------------ for the page

-- Why magic isn't doing anything, if it is on. Empty when there is nothing to say.
function magic.note(s, p)
    local m = p.magic
    if not (m.cures.on or m.removal.on or m.buffs.on or m.raise.on or m.debuffs.on or m.burst.on) then return '' end
    if not next(s.spells) then return "Your jobs can't cast any of these spells right now." end
    if not s.on then return 'Waiting: Auto is off. Turn it on to start casting.' end
    if s.no_magic then return 'Waiting: ' .. s.no_magic .. '.' end
    if not ready(s, '#magic') then return 'The game is refusing spells, trying again soon.' end
    if s.buffs[INVISIBLE] and not s.fighting then return 'Waiting: you are Invisible.' end
    if (m.debuffs.on or m.burst.on) and not ready(s, '#enemy') then return 'The game is refusing spells on the enemy, trying again soon.' end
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
