-- Magic for the enemy: debuffs and magic bursts. It only decides. AutoPilot.lua reads the game and casts.
-- s.foe = the enemy you or your party are fighting: {id, name, target = '<t>' or '<bt>', far, hpp, status = {[buff id] = true}, chain}
-- s.speed[skill] = how much of the listed casting time you really need, learned from your own casts.
local spells = require('lib/spells')
local magic = require('lib/magic')
local attack = {}

attack.BURST_TIME = 10 -- seconds after a skillchain in which a spell of the right element must land
local SPARE = 1 -- seconds for the game to start the spell, and for lag
local SLEEP = {2, 19, 193}

local LIGHT, DARK = {Light = true, Fire = true, Wind = true, Thunder = true}, {Dark = true, Earth = true, Ice = true, Water = true}
attack.ELEMENTS = {
    Light = LIGHT, Radiance = LIGHT, Darkness = DARK, Umbra = DARK,
    Fusion = {Light = true, Fire = true}, Fragmentation = {Wind = true, Thunder = true},
    Gravitation = {Dark = true, Earth = true}, Distortion = {Ice = true, Water = true},
    Transfixion = {Light = true}, Liquefaction = {Fire = true}, Detonation = {Wind = true}, Impaction = {Thunder = true},
    Scission = {Earth = true}, Reverberation = {Water = true}, Induration = {Ice = true}, Compression = {Dark = true},
}

local debuffs, nukes = {}, {}
for _, d in ipairs(spells.debuffs) do debuffs[d.name] = d end
for _, n in ipairs(spells.nukes) do nukes[n.name] = n end

-- How long a spell really takes. For a skill you haven't cast with yet, go by the slowest of the others. Cures have their own gear.
local HEALING = 33
local function takes(s, name)
    local sp, speed = s.spells[name], s.speed or {}
    local known, slowest = speed[sp.skill], nil
    for skill, v in pairs(speed) do if skill ~= HEALING then slowest = math.max(slowest or 0, v) end end
    return sp.time * (known or slowest or 1)
end

-- The enemy, if your spells can reach it and the game isn't refusing them.
local function reachable(s)
    local f = s.foe
    return f and f.far <= magic.REACH and magic.ready(s, '#enemy') and f or nil
end

local function cast(name, f, key, more)
    local a = {kind = 'spell', name = name, target = f.target, who = f.name, key = key, enemy = true}
    for k, v in pairs(more) do a[k] = v end
    return a
end

-- fits: only spells that pass this test, for a burst. level: only these.
function attack.debuff(s, p, fits, level)
    local d, f = p.magic.debuffs, reachable(s)
    if not d.on or not f or f.hpp < d.hpp then return end
    if magic.has(f, SLEEP) then return nil, f.name .. ' is asleep, not waking it' end
    local immune = s.immune and s.immune[f.name] or {}
    local list = {}
    for _, l in ipairs(magic.LEVELS) do
        if d[l] ~= false and (not level or level == l) then for _, x in ipairs(d.list) do if (x.level or 'normal') == l then list[#list + 1] = x end end end
    end
    for _, x in ipairs(list) do
        local def = debuffs[x.name]
        local name, key = x.on and magic.best(s, def.spells), 'debuff:' .. f.id .. ':' .. x.name
        if name and not immune[x.name] and not magic.has(f, def.status) and magic.ready(s, key) and (not fits or fits(name)) then
            local why = magic.stopped(s)
            if why then return nil, "Can't cast " .. name .. ', ' .. why end
            if s.mpp < d.mpp and s.spells[name].cost > 0 then return nil, 'Saving MP, no debuffs' end
            if magic.usable(s, name) then return cast(name, f, key, {why = 'debuff', debuff = x.name, gives = def.status[1]}) end
        end
    end
end

-- The skillchain you can burst on right now.
function attack.window(s)
    local c = s.foe and s.foe.chain
    return c and c.made and s.now < c.burst_until and c or nil
end

-- Each burst has its own settings, profile.magic.burst.each[1 to 6]. mode says which spells it may pick:
-- list = the ones you switched on, in your order. any = every element that fits. first = one element before the others.
-- only = that element or nothing. chain = the element you picked for this kind of skillchain before the others.
local USUAL = {mode = 'list', within = attack.BURST_TIME, delay = 0, low = 0, high = 100}
local KIND = {Helix = 2, Drain = 3, Aspir = 3} -- the others are damage spells, 1
local KINDS = {nuke = {true}, helix = {false, true}, drain = {false, false, true}, any = {true, true, true}}
local SAME_AS = {Radiance = 'Light', Umbra = 'Darkness'}
local TIERS = {II = 2, III = 3, IV = 4, V = 5, VI = 6}
local WHITE = {Holy = true, Banish = true}
attack.BOOSTS = {['Elemental Seal'] = 79, Ebullience = 365}
local DARK_ARTS, ADDENDUM_BLACK = 359, 402
local JA_TIME = 1.8 -- seconds an ability takes away from the window

-- How good a choice this tier is, 0 is best. Nothing if you don't want it. rank: how many stronger ones you know.
local function tier_place(set, name, rank, single)
    if set.tier == 0 then return rank end
    if single then return 0 end -- Comet has no tiers
    local tier = TIERS[name:match(' ([IV]+)$') or ''] or 1
    if tier == set.tier then return 0 end
    if tier > set.tier then return set.up and tier - set.tier or nil end
    return set.down and 10 + set.tier - tier or nil
end

-- The spells this burst may use, best first. wanted = the element that goes first, or the only one.
function attack.choices(s, set, wanted)
    local out, kinds = {}, KINDS[set.type] or {}
    for i, n in ipairs(spells.nukes) do
        local kind, stronger = KIND[n.name] or 1, {}
        for _, name in ipairs(kinds[kind] and n.spells or {}) do
            if s.spells[name] then
                local element = spells.elements[name]
                local place = tier_place(set, name, stronger[element] or 0, #n.spells == 1)
                stronger[element] = (stronger[element] or 0) + 1
                if place and (set.mode ~= 'only' or element == wanted) then
                    out[#out + 1] = {name = name, group = n.name, key = (wanted and element ~= wanted and 1e6 or 0) + kind * 1e5 + place * 100 + i}
                end
            end
        end
    end
    table.sort(out, function(a, b) return a.key < b.key end)
    return out
end

-- An ability to use right before this spell, if there is time for both.
local function boost(s, set, name, group, left, time)
    if s.no_ja or takes(s, name) + JA_TIME > left or JA_TIME > time then return end
    local function can(ja) return s.have[ja] and not s.buffs[attack.BOOSTS[ja]] and magic.ready(s, ja) end
    if set.seal and not WHITE[group] and can('Elemental Seal') and (s.recast['Elemental Seal'] or 0) <= 0 then return 'Elemental Seal' end
    if set.ebullience and group and not WHITE[group] and (s.buffs[DARK_ARTS] or s.buffs[ADDENDUM_BLACK]) and can('Ebullience') and (s.charges or 0) > 0 then return 'Ebullience' end
end

-- One burst after another while the window lasts. A burst with nothing to cast is passed over for the next one.
-- The third result is true while it waits on purpose, so nothing slow should start.
function attack.burst(s, p)
    local b = p.magic.burst
    local c = b.on and attack.window(s)
    if not c or (c.bursts or 0) >= b.count then return end
    local f = reachable(s)
    if not f then return end
    local left, elements = c.burst_until - s.now - SPARE, attack.ELEMENTS[c.made] or {}
    local made_at = c.burst_until - attack.BURST_TIME
    local age, saving = s.now - made_at, nil
    local function fits(name)
        return elements[spells.elements[name]] and magic.usable(s, name) and takes(s, name) <= left
    end
    local function free(name) return fits(name) and magic.ready(s, 'burst:' .. f.id .. ':' .. name) end
    for slot = (c.bursts or 0) + 1, b.count do
        local set = b.each and b.each[slot] or USUAL
        if age <= set.within and f.hpp >= set.low and f.hpp <= set.high then
            if s.now < (c.burst_at or made_at) + set.delay then return nil, ('Waiting a moment before burst %d'):format(slot), true end
            local found, group
            if set.mode == 'list' then
                if b.debuffs then found = attack.debuff(s, p, fits) end
                for _, x in ipairs(b.list) do
                    if found then break end
                    local skip = {}
                    for _, n in ipairs(x.skip) do skip[n] = true end
                    for _, name in ipairs(x.on and nukes[x.name].spells or {}) do
                        if not skip[name] and free(name) then found, group = cast(name, f, 'burst:' .. f.id .. ':' .. name, {}), x.name break end
                    end
                end
            else
                local wanted
                if set.mode == 'chain' then wanted = b.by and b.by[SAME_AS[c.made] or c.made] elseif set.mode ~= 'any' then wanted = set.element end
                if set.type == 'debuff' then
                    if wanted then found = attack.debuff(s, p, function(name) return spells.elements[name] == wanted and fits(name) end) end
                    if not found and set.mode ~= 'only' then found = attack.debuff(s, p, fits) end
                else
                    for _, x in ipairs(attack.choices(s, set, wanted)) do
                        if free(x.name) then found, group = cast(x.name, f, 'burst:' .. f.id .. ':' .. x.name, {}), x.group break end
                    end
                end
            end
            if found then
                local why = magic.stopped(s)
                if why then return nil, "Can't burst, " .. why end
                if s.mpp >= (set.mpp or b.mpp) then
                    found.burst, found.slot, found.why = c, slot, ('burst %d on %s'):format(slot, c.made)
                    found.boost = boost(s, set, found.name, group, left, set.within - age)
                    found.boost_buff = found.boost and attack.BOOSTS[found.boost]
                    return found
                end
                saving = true
            end
        end
    end
    if saving then return nil, 'Saving MP, no magic burst' end
end

return attack
