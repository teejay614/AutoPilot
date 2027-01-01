-- Healing and buffs: who needs what, and which spell to cast. It only decides. AutoPilot.lua reads the game and casts.
-- s.members = you, your party and your alliance (ally = true): {target = '<p1>', id, name, job, me, trust, hpp, missing, status = {[buff id] = true}, x, y, far}
-- s.spells[name] = {cost, recast, time} for every spell you can cast with these jobs. s.mp, s.no_magic, s.fighting, s.powers.
local asking = require('lib/asking')
local bars = require('lib/bars')
local spells = require('lib/spells')
local auras = require('lib/auras')
local magic = {}

magic.REACH, magic.AREA = 20, 10 -- yalms: how far a spell goes, and how far it spreads
local INVISIBLE = 69
local SEAL, SUB_ON, SUB_FULL, REFRESHING = 78, 187, 188, 43
local ACCESSION = spells.helpers.Accession
local LIGHT, DARK, ADDENDUM_BLACK, MISERY = 358, 359, 402, 418
local LOW_MP = 30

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
-- How much a cure restores now.
local function strength(s, powers, name) return (s.powers[name] or powers[name]) * (s.buffs[SEAL] and 2 or 1) end
-- Which cure to use. In danger: the smallest that fills them up, with some to spare when it is 'deep', or else the strongest.
-- Otherwise the smallest that fills them up without being more than over % too big, or else the biggest below that. spread: only what Accession works on, at its price.
local function pick(s, powers, skip, missing, over, danger, spread)
    local off = {}
    for _, name in ipairs(skip or {}) do off[name] = true end
    local need, limit = missing * (danger == 'deep' and s.fighting and (s.mpp or 100) >= LOW_MP and 1.25 or 1), missing * (1 + over / 100)
    local enough, strong, fits, least, soon
    for name in pairs(powers) do
        if s.spells[name] and not off[name] and (not spread or spells.accession[name]) then
            local power = strength(s, powers, name)
            local function better(old, bigger) return not old or (power > strength(s, powers, old)) == bigger end
            if usable(s, name, spread and 2) then
                if power >= need and better(enough, false) then enough = name end
                if better(strong, true) then strong = name end
                if power <= limit then
                    local full = fits and strength(s, powers, fits) >= missing
                    if power >= missing and (not full or better(fits, false)) or not full and better(fits, true) then fits = name end
                end
                if power > limit and better(least, false) then least = name end
            elseif power <= limit and power >= missing / 2 and s.mp >= s.spells[name].cost then soon = true end
        end
    end
    local name
    if danger then name = enough or strong
    elseif fits and strength(s, powers, fits) >= missing / 2 then name = fits
    elseif soon then return nil, nil, true -- the right one is back in a moment, don't waste a huge one
    else name = least and (not fits or strength(s, powers, least) <= missing * 2) and least or fits end
    return name, name and strength(s, powers, name)
end

-- What stops all casting right now, or nil. urgent is for Doom and people in danger.
local function stopped(s, urgent, key) -- key: cures have their own pause, so nothing else holds them up
    if s.no_magic then return s.no_magic end
    if not ready(s, key or '#magic') then return 'spells are being refused' end
    if s.buffs[INVISIBLE] and not urgent and not s.fighting then return 'you are Invisible' end
end

magic.ready, magic.has, magic.usable, magic.best, magic.stopped = ready, has, usable, best, stopped -- for lib/attack.lua and lib/heal.lua
magic.pick, magic.apart, magic.INVISIBLE, magic.CURES, magic.SLEEP = pick, apart, INVISIBLE, spells.cures, removal.Sleep.status

-- Living people you look after and can reach.
local function patients(s, who)
    local out = {}
    for _, m in ipairs(s.members) do
        local wanted = m.ally and who.alliance or not m.ally and (m.me and who.me or m.trust and who.trusts or not m.me and not m.trust and who.players)
        if wanted and m.hpp > 0 and m.far <= magic.REACH then out[#out + 1] = m end
    end
    return out
end

magic.patients = patients

-- Below which HP% someone is cured, and whether they are one of the people you want cured first.
local function limit_for(c, m)
    for _, n in ipairs(c.first or {}) do if n:lower() == m.name:lower() then return c.first_hpp, true end end
    return m.ally and c.ally_hpp or c.hpp, false
end
-- Who needs a cure most: people in danger, the ones you put first, your own party before the alliance, then the lowest HP.
local function first(a, b, c)
    if not b then return true end
    local x, y = a.hpp < c.danger, b.hpp < c.danger
    if x ~= y then return x end
    local _, i = limit_for(c, a)
    local _, j = limit_for(c, b)
    if i ~= j then return i end
    if (a.ally or false) ~= (b.ally or false) then return not a.ally end
    return a.hpp < b.hpp
end

local function cast(name, m, key, more)
    local a = {kind = 'spell', name = name, target = m.target, who = m.me and 'you' or m.name, key = key}
    for k, v in pairs(more or {}) do a[k] = v end
    return a
end

-- Whether you have this ability and nothing stops you. It may still be recharging.
function magic.can_use(s, name) return not s.no_ja and s.have[name] and ready(s, name) end
-- Did you choose Afflatus Misery for when no other player is with you? It takes the place of Solace, so that one has to be picked.
function magic.misery_alone(p)
    local h = p.magic.helpers
    if not h.on or not h.misery then return false end
    for _, n in ipairs(h.list) do if n == 'Afflatus Solace' then return true end end
    return false
end
-- Whether you picked this ability and can use it now.
local function helps(s, p, name)
    local on
    for _, n in ipairs(p.magic.helpers.on and p.magic.helpers.list or {}) do if n == name then on = true end end
    if not on or not magic.can_use(s, name) then return false end
    if name == 'Addendum: White' or name == 'Accession' then return (s.charges or 0) > 0 end -- they share a timer with the other stratagems
    return (s.recast[name] or 0) <= 0
end
-- Accession spreads your next white spell. It needs Light Arts or its addendum.
local function can_spread(s, p)
    return s.buffs[ACCESSION] or (s.buffs[LIGHT] or s.buffs[spells.helpers['Addendum: White']]) and helps(s, p, 'Accession')
end
-- Whether you could spread with one more stratagem, so waiting for it makes sense.
local function will_spread(s, p)
    if not (s.buffs[LIGHT] or s.buffs[spells.helpers['Addendum: White']]) or not p.magic.helpers.on or not magic.can_use(s, 'Accession') then return false end
    for _, n in ipairs(p.magic.helpers.list) do if n == 'Accession' then return true end end
    return false
end

------------------------------------------------------------------ cures

local DEEP = 40 -- below this HP% someone in danger gets a bit more than they are missing
local function how_bad(c, m) return m.hpp < c.danger and (m.hpp < DEEP and 'deep' or true) or false end
-- Everyone you look after, who needs a cure most, and how many are in danger.
local function hurt(s, p)
    local c, worst, in_danger = p.magic.cures, nil, 0
    local all = patients(s, p.magic.who)
    for _, m in ipairs(all) do
        if (m.hpp < limit_for(c, m) or m.hpp < c.danger) and ready(s, 'cure:' .. m.id) and first(m, worst, c) then worst = m end
        if m.hpp < c.danger then in_danger = in_danger + 1 end
    end
    return all, worst, in_danger
end

magic.hurt, magic.how_bad = hurt, how_bad

-- Cures for one person. Returns a spell to cast, or nil and what it is waiting for.
function magic.cure(s, p)
    local c = p.magic.cures
    if not c.on then return end
    local _, worst, in_danger = hurt(s, p)
    if not worst then return end
    local why = stopped(s, in_danger > 0, '#cure')
    if why then return nil, "Can't cure, " .. why end
    local danger, who = how_bad(c, worst), worst.me and 'you' or worst.name
    local name, _, soon = pick(s, spells.cures, c.skip, worst.missing, c.over, danger)
    if name then return cast(name, worst, 'cure:' .. worst.id, {why = 'HP ' .. worst.hpp .. '%', cures = {[worst.id] = worst.missing}, danger = danger}) end
    if soon then return nil, 'Waiting for the right cure for ' .. who end
    if next(s.spells) and best(s, {'Cure VI', 'Cure V', 'Cure IV', 'Cure III', 'Cure II', 'Cure'}) then
        return nil, ('No cure ready for %s (MP %d)'):format(who, s.mp)
    end
    return nil, "Your jobs can't cast Cure"
end

local CRISIS = 3 -- this many in danger together: one Curaga does more than a cure for the worst of them
-- Several hurt and close together: the spot that reaches the most of them. Curaga only works on your own party.
-- only_crisis: nothing unless CRISIS or more of those it reaches are in danger.
function magic.curaga(s, p, only_crisis)
    local c = p.magic.cures
    if not c.on or not c.group then return end
    local all, worst, in_danger = hurt(s, p)
    local middle, reached, total = nil, {}, 0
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
    if not middle or stopped(s, in_danger > 0, '#cure') then return end -- magic.cure says why
    local danger, each = worst and how_bad(c, worst), total / #reached
    local low = 0
    for _, m in ipairs(reached) do if m.hpp < c.danger then low = low + 1 end end
    local crisis = low >= CRISIS
    if only_crisis and not crisis then return end
    -- Only one of them in danger: a cure for that one, then a Curaga that fits the others.
    if danger and in_danger < 2 and pick(s, spells.cures, c.skip, worst.missing, c.over, danger) then return end
    local name, power = pick(s, spells.curagas, c.skip, each, c.group_over, danger)
    local spread = (s.buffs[ACCESSION] or not name) and can_spread(s, p)
    if spread then
        local other, strong = pick(s, spells.cures, c.skip, each, c.group_over, danger, true)
        if other then name, power = other, strong else spread = nil end
    end
    if not name then return end
    if danger then -- someone in danger comes first when Curaga would miss them or do too little
        local single, strong = pick(s, spells.cures, c.skip, worst.missing, c.over, danger)
        -- In a crisis Curaga goes anyway, unless it is so weak that the worst one needs the cure more.
        local enough = crisis and power >= strong / 2
        if single and not enough and (not reached[worst.id] or power < worst.missing and power < strong) then return end
    end
    local missing = {}
    for _, m in ipairs(reached) do missing[m.id] = m.missing end
    return cast(name, middle, 'cure:' .. middle.id, {why = #reached .. ' hurt', cures = missing, danger = danger, spread = spread and true or nil})
end

-- Keeps your own party near full with small cures, while you have the MP for it. Never more than fits.
function magic.topup(s, p)
    local c, worst = p.magic.cures, nil
    if not c.on or not c.top or s.mpp < c.top_mpp or stopped(s, false, '#cure') then return end
    for _, m in ipairs(patients(s, p.magic.who)) do
        if not m.ally and m.hpp < c.top_hpp and ready(s, 'cure:' .. m.id) and (not worst or m.hpp < worst.hpp) then
            local name, power = pick(s, spells.cures, c.skip, m.missing, c.over)
            if name and power <= m.missing * (1 + c.over / 100) then worst = m end
        end
    end
    if not worst then return end
    return cast(pick(s, spells.cures, c.skip, worst.missing, c.over), worst, 'cure:' .. worst.id, {why = 'HP ' .. worst.hpp .. '%', cures = {[worst.id] = worst.missing}})
end

-- A cure wakes people up. Curaga when two or more are asleep close together, like after Sleepga, or else Cure. The size that fits what they are missing.
local function smallest(s, powers, skip)
    local off, best_one = {}, nil
    for _, n in ipairs(skip) do off[n] = true end
    for n in pairs(powers) do if not off[n] and usable(s, n) and (not best_one or powers[n] < powers[best_one]) then best_one = n end end
    return best_one
end
magic.smallest = smallest
function magic.wake(s, p)
    local r, c, on = p.magic.removal, p.magic.cures, false
    for _, row in ipairs(r.list) do if row.name == 'Sleep' then on = row.on and r[row.level or 'normal'] ~= false end end
    if not r.on or not on then return end
    local asleep, danger = {}, false
    for _, m in ipairs(patients(s, p.magic.who)) do
        local out = has(m, removal.Sleep.status)
        if out and not m.me and ready(s, 'remove:' .. m.id .. ':Sleep') then asleep[#asleep + 1] = m end
        if m.hpp < c.danger and c.on then danger = true end
    end
    if not asleep[1] or danger or stopped(s) then return end -- people in danger are cured first, and that wakes them too
    local spot, near, missing = nil, 0, 0
    for _, a in ipairs(asleep) do
        local n, gap = 0, 0
        for _, b in ipairs(asleep) do if not a.ally and not b.ally and apart(a, b) <= magic.AREA then n, gap = n + 1, gap + b.missing end end
        if n > near then spot, near, missing = a, n, gap / n end
    end
    local name = near > 1 and (pick(s, spells.curagas, c.skip, missing, c.group_over) or smallest(s, spells.curagas, {})) or nil
    if not name then
        near = 1
        for _, a in ipairs(asleep) do if not spot or a.hpp < spot.hpp then spot = a end end
        name = pick(s, spells.cures, c.skip, spot.missing, c.over) or smallest(s, spells.cures, {})
    end
    if name then return cast(name, spot, 'remove:' .. spot.id .. ':Sleep', {why = near > 1 and near .. ' asleep' or 'Sleep', removes = removal.Sleep.status}) end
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

-- A charmed player fights for the enemy and can't be cured of it, so put them to sleep. Returns a spell, or nil and why not.
local function calm(s, p)
    local who, waiting = p.magic.who, nil
    for _, m in ipairs(s.charmed or {}) do
        local wanted = m.ally and who.alliance or not m.ally and who.players
        local key = 'remove:' .. m.id .. ':Charm'
        if wanted and not m.asleep and m.hpp > 0 and m.far <= magic.REACH and ready(s, key) then
            local why = stopped(s, true)
            if why then return nil, "Can't put " .. m.name .. ' to sleep, ' .. why end
            for _, name in ipairs(removal.Charm.spells) do
                if usable(s, name) then return cast(name, m, key, {why = 'charmed', enemy = true, charmed = true}) end
            end
            waiting = waiting or 'No sleep spell ready for ' .. m.name .. ', who is charmed'
        end
    end
    return nil, magic.best(s, removal.Charm.spells) and waiting or nil
end

-- Do they have one of these that is worth a spell? What an aura gives is back in a moment, for as long as the fight lasts.
-- Doom always is, as leaving it kills them.
local function worth_removing(s, m, rule)
    for _, id in ipairs(rule.status) do
        if m.status[id] and not (s.fighting and rule.name ~= 'Doom' and auras.silent(m.id, id)) then return true end
    end
    return false
end

function magic.remove(s, p, level) -- level: only these
    local r = p.magic.removal
    if not r.on or level and r[level] == false then return end
    local all = patients(s, p.magic.who)
    local waiting
    for _, row in ipairs(r.list) do
        local rule = removal[row.name]
        if row.name == 'Charm' and row.on and (not level or (row.level or 'normal') == level) then
            local action, why = calm(s, p)
            if action then return action end
            waiting = waiting or why
        end
        local asleep = row.name == 'Sleep' -- magic.wake does these, with the cures
        local ill = {}
        for _, m in ipairs(row.on and not asleep and row.name ~= 'Charm' and (not level or (row.level or 'normal') == level) and all or {}) do
            if worth_removing(s, m, rule) and not (m.ally and rule.spell == 'Erase') and ready(s, 'remove:' .. m.id .. ':' .. row.name) then ill[#ill + 1] = m end
        end
        local m, spell = ill[1], rule.spell
        if m then
            local why = stopped(s, row.name == 'Doom')
            if why then waiting = waiting or "Can't remove " .. row.name .. ', ' .. why
            elseif usable(s, spell) then
                -- Two or more of your party with the same thing: one spell for all of them.
                local near = 1
                for _, x in ipairs(ill) do if x ~= m and not x.ally and not m.ally and apart(m, x) <= magic.AREA then near = near + 1 end end
                local spread = near > 1 and spells.accession[spell] and usable(s, spell, 2) and can_spread(s, p)
                return cast(spell, m, 'remove:' .. m.id .. ':' .. row.name, {why = row.name, removes = rule.status, quick = row.name == 'Doom' or nil,
                    caress = spell ~= 'Erase' and row.name ~= 'Doom', spread = spread and true or nil})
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

-- Someone in your party whose job does this buff better (spells.better), close enough to give it to m. You go ahead
-- when you have that job yourself, when they are gone, or when m has gone LEAVE_FOR seconds without it, as they may not cast it at all.
magic.LEAVE_FOR = 45
-- Haste is theirs for as long as a player with that job is up, wherever they are in the area. One you cast yourself is weaker, and casting it on everyone takes long.
magic.THEIRS = {[':Haste'] = true}
local left = {} -- [member id .. buff] = when we started leaving it to them
local function leave_to(s, jobs, m, key)
    local who
    for _, o in ipairs(jobs and s.members or {}) do
        if o.me and jobs[o.job] then who = nil break end
        if magic.THEIRS[key] and not o.me and not o.ally and not o.trust and o.hpp > 0 and jobs[o.job] then return o end
        if not who and not o.me and not o.ally and o.hpp > 0 and jobs[o.job] and (o.id == m.id or apart(o, m) <= magic.REACH) then who = o end
    end
    local k = m.id .. key
    if not who then left[k] = nil return end
    left[k] = left[k] or s.now
    if s.now - left[k] < magic.LEAVE_FOR then return who end
end

-- Party-wide ones (Protectra, songs, rolls) wait until `gather` of your party are within `around` yalms of you,
-- or all of them when fewer are here, so the stragglers get it too. After GATHER_WAIT seconds it goes ahead anyway.
magic.GATHER_WAIT = 30
local gathering = {} -- [what] = {since, last}: when it started waiting, and when it last asked
function magic.gathered(s, p, what, around)
    local want, here, near = p.magic.buffs.gather or 3, 0, 0
    for _, m in ipairs(s.members) do
        if not m.ally and m.hpp > 0 then
            here = here + 1
            if m.far <= around then near = near + 1 end
        end
    end
    want = math.min(want, here)
    local g = gathering[what]
    if near >= want then gathering[what] = nil return true end
    if not g or s.now - g.last > 5 then g = {since = s.now} gathering[what] = g end
    g.last = s.now
    if s.now - g.since >= magic.GATHER_WAIT then return true end
    return false, ('Waiting for %d of your party to come close, %d are'):format(want, near)
end

magic.LEVELS = {'high', 'normal', 'low'}
-- Is somebody else near this person without the buff? Then Accession is worth a stratagem.
local function others_lack(s, m, def)
    for _, x in ipairs(s.members) do
        if x.id ~= m.id and x.hpp > 0 and not x.ally and apart(x, m) <= magic.AREA and not has(x, def.status) then return true end
    end
    return false
end
-- Your place for each buff you ticked Accession for: [name] = 1 for the first.
local function ranks(b)
    local out = {}
    for i, n in ipairs(b.accession or {}) do out[n] = i end
    return out
end
-- Puts the buffs with Accession in one step in the order you gave them. The others keep their places.
local function by_rank(list, rank)
    local at, ranked = {}, {}
    for i, x in ipairs(list) do if x.on and x.accession and rank[x.name] then at[#at + 1], ranked[#ranked + 1] = i, x end end
    table.sort(ranked, function(x, y) return rank[x.name] < rank[y.name] end)
    for i, x in ipairs(ranked) do list[at[i]] = x end
    return list
end
-- Is now the time for this buff? fight: only while fighting. rest: only while not fighting.
local function its_time(s, x) return s.fighting and not x.rest or not s.fighting and not x.fight end
-- Does a buff higher on your Accession list need the stratagem? Ones with a party-wide version, like Protectra, never do.
local function outranked(s, p, x, rank)
    local b = p.magic.buffs
    for _, y in ipairs(b.list) do
        local def = spells.buffs[y.name]
        local name = y.on and y.accession and rank[y.name] and rank[x.name] and rank[y.name] < rank[x.name] and b[y.level or 'normal'] ~= false
            and its_time(s, y) and not (def.area and best(s, def.area)) and best(s, def.spells)
        if name and spells.accession[name] and s.mp >= s.spells[name].cost * 2 then
            for _, m in ipairs(s.members) do
                if m.hpp > 0 and not m.ally and m.far <= magic.REACH and wants(y, def, m) and not has(m, def.status) and ready(s, 'buff:' .. m.id .. ':' .. y.name)
                    and others_lack(s, m, def) then return true end
            end
        end
    end
    return false
end
-- May this buff use a stratagem for Accession now?
local function may_spread(s, p, x, rank)
    if not can_spread(s, p) then return false end
    if s.buffs[ACCESSION] then return true end -- it is on already
    if p.magic.buffs.accession_keep and (s.charges or 0) < 2 then return false end -- the last one is for status effects and cures
    return not outranked(s, p, x, rank)
end
-- A buff for the party that you ticked Accession for waits for a stratagem, as going round one by one takes long and costs more MP.
-- After SPREAD_WAIT seconds it goes round anyway, like when cures keep taking the stratagems.
magic.SPREAD_WAIT = 180
local spreading = {} -- [buff] = {since, last}: when it started waiting, and when it last asked
local function wait_to_spread(s, p, name)
    if not will_spread(s, p) then return false end
    local w = spreading[name]
    if not w or s.now < w.last or s.now - w.last > 30 then w = {since = s.now} spreading[name] = w end
    w.last = s.now
    return s.now - w.since < magic.SPREAD_WAIT
end
-- Calls your party in before Accession spreads a buff, if you switched that on. Only for players who go without it and are too far from
-- the one it is cast on, but near enough to come. busy: Accession can't be used this moment, so there is nobody to call yet.
magic.CALL_WAIT, magic.CALL_GAP, magic.CALL_REACH = 6, 60, 30 -- seconds to wait for them, seconds between two lines, yalms
local call -- {name, at, line}: the last one, for which buff and when, and the line until AutoPilot.lua has said it
local function called(s, name) return call and call.name == name and s.now >= call.at and s.now - call.at < magic.CALL_WAIT end
local function wait_for_party(s, p, name, on, def, busy)
    if not p.magic.buffs.accession_gather or s.quiet or s.buffs[ACCESSION] or busy then return false end
    local away = false
    for _, m in ipairs(s.members) do
        if not m.me and not m.trust and not m.ally and m.hpp > 0 and m.far <= magic.CALL_REACH and apart(m, on) > magic.AREA and not has(m, def.status) then away = true end
    end
    if not away then return false end
    if call and s.now >= call.at and s.now - call.at < magic.CALL_GAP then return called(s, name) end
    call = {name = name, at = s.now, line = asking.word(4871) .. ' ' .. asking.word(8110)} -- "Gather together. Accession"
    return true
end
-- What to say in party chat now, once, or nil.
function magic.call_line()
    local line = call and call.line
    if line then call.line = nil end
    return line
end
-- A barspell you ticked, or in its place the one against what the enemy casts, if you can cast that.
local function fitting(s, b, x)
    local def = spells.buffs[x.name]
    if b.follow == false or not x.on or not s.enemy_casts or x.name:sub(1, 3) ~= 'Bar' or def.group ~= 'element' and def.group ~= 'status' then return x end
    local on
    for name, d in pairs(spells.buffs) do
        if d.group == def.group then for _, id in ipairs(d.status) do if s.buffs[id] then on = name end end end
    end
    local name = bars.want(s.enemy_casts, def.group, s.now, on)
    if not name or not best(s, spells.buffs[name].spells) then return x end
    return {name = name, on = true, fight = x.fight, rest = x.rest, level = x.level, pressing = bars.pressing(s.enemy_casts, def.group, s.now, name)}
end
-- level: only these. pressing: only a barspell against what an enemy casts now. busy: you can't use an ability this moment
function magic.buff(s, p, level, pressing, busy)
    local b = p.magic.buffs
    if not b.on then return end
    local foe = s.foe -- for the ones that take something from an enemy, like Absorb-STR
    if foe and (foe.far > magic.REACH or foe.hpp <= 0 or not ready(s, '#enemy') or has(foe, magic.SLEEP)) then foe = nil end
    local taken = {} -- taken: who already gets one of a kind, like Haste before Flurry
    local waiting -- one waiting for the party to gather, or for a stratagem. The others still go.
    local list, rank = {}, ranks(b)
    for _, l in ipairs(magic.LEVELS) do
        local step = {}
        if b[l] ~= false then for _, x in ipairs(b.list) do if (x.level or 'normal') == l then step[#step + 1] = x end end end
        for _, x in ipairs(by_rank(step, rank)) do
            x = fitting(s, b, x)
            if x.pressing or not pressing then list[#list + 1] = x end
        end
    end
    for _, x in ipairs(list) do
        local def = spells.buffs[x.name]
        local name, area = x.on and best(s, def.spells), x.on and def.area and best(s, def.area)
        if name and def.any and not usable(s, name) then -- a weaker one will do, like Utsusemi: Ichi
            for _, n in ipairs(def.spells) do if usable(s, n) then name = n break end end
        end
        if name and s.spells[name].out then name = nil end -- no ninjutsu tools left. Every version uses the same ones
        if name and its_time(s, x) and (foe or not def.enemy) then
            local key = ':' .. x.name
            local need, close = {}, {}
            for _, m in ipairs(s.members) do
                local kind = def.group and def.group .. m.id
                if m.hpp > 0 and not m.ally and wants(x, def, m) and not (kind and taken[kind]) then
                    if kind then taken[kind] = true end
                    local useless = x.name == 'Refresh' and (m.status[SUB_ON] or m.status[SUB_FULL])
                    if has(m, def.status) then left[m.id .. key] = nil -- on again, whoever gave it, so the wait starts over next time
                    elseif b.leave ~= false and leave_to(s, spells.better[x.name], m, key) then useless = true end
                    if m.far <= magic.REACH and not useless and not has(m, def.status) and ready(s, 'buff:' .. m.id .. key) then
                        need[#need + 1] = m
                        if m.far <= magic.AREA then close[#close + 1] = m end
                    end
                end
            end
            local now_too, together, wait = need[1] and (not level or level == (x.level or 'normal')), true, nil
            if now_too and area and not def.enemy then together, wait = magic.gathered(s, p, 'buff' .. key, magic.AREA) end
            if now_too and not together then waiting = waiting or wait .. ' for ' .. area
            elseif now_too then
                local why = stopped(s)
                if why then return nil, "Can't cast " .. name .. ', ' .. why end
                -- Refresh on yourself gives the MP back, so low MP is a reason to cast it, not to wait
                local own_refresh = x.name == 'Refresh' and need[1].me
                if s.mpp < b.mpp and s.spells[name].cost > 0 and not own_refresh then return nil, 'Saving MP for cures' end
                local more = {why = 'buff', buff = x.name, gives = def.status}
                if def.enemy then
                    more.enemy = true
                    if usable(s, name) then return cast(name, foe, 'buff:' .. need[1].id .. key, more) end
                elseif area and #close > 1 then
                    if usable(s, area) then return cast(area, s.members[1], 'buff:' .. s.members[1].id .. key, more) end
                elseif usable(s, name) then
                    local lacks, calling, hold = others_lack(s, need[1], def), false, nil
                    local spread = x.accession and spells.accession[name] and usable(s, name, 2) and (lacks or called(s, x.name)) -- called: they are on their way
                    if spread and may_spread(s, p, x, rank) then
                        more.spread, spreading[x.name] = lacks or nil, nil
                        calling = not x.pressing and wait_for_party(s, p, x.name, need[1], def, busy)
                    elseif spread and def.to ~= 'me' and not area then hold = wait_to_spread(s, p, x.name) end
                    if not hold and not calling then return cast(name, need[1], 'buff:' .. need[1].id .. key, more) end
                    waiting = waiting or (calling and 'Calling your party in to spread ' or 'Waiting for a stratagem to spread ') .. name
                end
            end
        end
    end
    return nil, waiting
end

-- A barspell from the high step you need now and don't have on. It goes before a cure, as it makes the next hits smaller,
-- but not while someone is in danger.
function magic.new_bar(s, p)
    if not s.fighting then return end
    local _, _, in_danger = hurt(s, p)
    if in_danger == 0 then return (magic.buff(s, p, 'high', true)) end
end

------------------------------------------------------------------ job abilities that help

local function use(name, text) return {kind = 'ja', name = name, buff = spells.helpers[name], helper = true}, text or 'Using ' .. name end

-- Whether you keep Refresh up on yourself. Refresh and Sublimation don't go together, and Refresh gives more,
-- so Sublimation is not started then, and a full one is used up so Refresh can go back on.
local function refreshes_self(s, p)
    local b = p.magic.buffs
    if not b.on or s.no_magic or not best(s, spells.buffs.Refresh.spells) then return false end
    for _, x in ipairs(b.list) do
        if x.name == 'Refresh' and x.on and x.me and b[x.level or 'normal'] ~= false then return true end
    end
    return false
end

local STORE_TIME = 120 -- seconds Sublimation has to have been storing before it is worth using early
-- Which Afflatus to use now, or nothing. A fight only changes the one that is on when a player joined or left in it.
local function afflatus(s, p)
    local solace, misery = s.buffs[spells.helpers['Afflatus Solace']], s.buffs[MISERY]
    if not magic.misery_alone(p) then
        if not solace and not misery and helps(s, p, 'Afflatus Solace') then return use('Afflatus Solace') end
        return
    end
    local want = s.alone and s.have['Afflatus Misery'] and 'Afflatus Misery' or 'Afflatus Solace'
    local on, other = solace, misery
    if want == 'Afflatus Misery' then on, other = misery, solace end
    if on or other and s.fighting and not s.company_changed then return end
    if not magic.can_use(s, want) or (s.recast[want] or 0) > 0 then return end
    if want == 'Afflatus Solace' then return use(want) end
    return {kind = 'ja', name = want, buff = MISERY, helper = true}, 'Using Afflatus Misery, as no other player is with you'
end
-- Ones to keep up, like Afflatus Solace.
function magic.upkeep(s, p)
    if s.buffs[INVISIBLE] and not s.fighting then return end
    local b = s.buffs
    local white, dark = b[LIGHT] or b[spells.helpers['Addendum: White']], b[DARK] or b[ADDENDUM_BLACK]
    local stance, text = afflatus(s, p)
    if stance then return stance, text end
    if not white and not dark and helps(s, p, 'Light Arts') then return use('Light Arts') end
    if b[LIGHT] and helps(s, p, 'Addendum: White') then return use('Addendum: White') end
    if helps(s, p, 'Sublimation') then
        local refresh = refreshes_self(s, p)
        if b[SUB_FULL] and (s.mpp < 50 or refresh and s.mpp < 100) or b[SUB_ON] and s.mpp < 20 and (s.stored or 0) >= STORE_TIME then return use('Sublimation', 'Using Sublimation for MP') end
        if not b[SUB_ON] and not b[SUB_FULL] and not b[REFRESHING] and not refresh and s.hpp > 60 and not asking.holds(s, p) then return use('Sublimation', 'Storing MP with Sublimation') end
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
    if not (m.cures.on or m.cura.on or m.blue.on or m.removal.on or m.buffs.on or m.raise.on or m.debuffs.on or m.burst.on or m.songs.on or m.geo.on or m.dispel.on) then return '' end
    local waltz = m.removal.on and m.removal.waltz and s.waltzes and s.waltzes['Healing Waltz']
    if not next(s.spells) then return waltz and '' or "Your jobs can't cast any of these spells right now." end
    if not s.on then return 'Waiting: Auto is off. Turn it on to start casting.' end
    if s.no_magic then return 'Waiting: ' .. s.no_magic .. '.' end
    if not ready(s, '#magic') then return 'The game is refusing spells, trying again soon.' end
    if s.buffs[INVISIBLE] and not s.fighting then return 'Waiting: you are Invisible.' end
    if (m.debuffs.on or m.burst.on) and not ready(s, '#enemy') then return 'The game is refusing spells on the enemy, trying again soon.' end
    for _, x in ipairs(m.buffs.on and m.buffs.list or {}) do
        local name = x.on and m.buffs[x.level or 'normal'] ~= false and best(s, spells.buffs[x.name].spells)
        if name and s.spells[name].out then return ("Can't cast %s: %s."):format(x.name, s.spells[name].out) end
    end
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
