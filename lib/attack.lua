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

-- fits: only spells that pass this test, for a burst.
function attack.debuff(s, p, fits)
    local d, f = p.magic.debuffs, reachable(s)
    if not d.on or not f or f.hpp < d.hpp then return end
    if magic.has(f, SLEEP) then return nil, f.name .. ' is asleep, not waking it' end
    local immune = s.immune and s.immune[f.name] or {}
    for _, x in ipairs(d.list) do
        local def = debuffs[x.name]
        local name, key = x.on and magic.best(s, def.spells), 'debuff:' .. f.id .. ':' .. x.name
        if name and not immune[x.name] and not magic.has(f, def.status) and magic.ready(s, key) and (not fits or fits(name)) then
            local why = magic.stopped(s)
            if why then return nil, "Can't cast " .. name .. ', ' .. why end
            if s.mpp < d.mpp then return nil, 'Saving MP, no debuffs' end
            if magic.usable(s, name) then return cast(name, f, key, {why = 'debuff', debuff = x.name, gives = def.status[1]}) end
        end
    end
end

-- The skillchain you can burst on right now.
function attack.window(s)
    local c = s.foe and s.foe.chain
    return c and c.made and s.now < c.burst_until and c or nil
end

-- One burst after another while the window lasts: the first on your list that fits, its strongest version that still lands in time.
function attack.burst(s, p)
    local b = p.magic.burst
    local c = b.on and attack.window(s)
    if not c or (c.bursts or 0) >= b.count then return end
    local f = reachable(s)
    if not f then return end
    local left, elements = c.burst_until - s.now - SPARE, attack.ELEMENTS[c.made] or {}
    local function fits(name)
        return elements[spells.elements[name]] and magic.usable(s, name) and takes(s, name) <= left
    end
    local found
    if b.debuffs then found = attack.debuff(s, p, fits) end
    for _, x in ipairs(b.list) do
        if found then break end
        local skip = {}
        for _, n in ipairs(x.skip) do skip[n] = true end
        for _, name in ipairs(x.on and nukes[x.name].spells or {}) do
            local key = 'burst:' .. f.id .. ':' .. name
            if not skip[name] and fits(name) and magic.ready(s, key) then found = cast(name, f, key, {}) break end
        end
    end
    if not found then return end
    local why = magic.stopped(s)
    if why then return nil, "Can't burst, " .. why end
    if s.mpp < b.mpp then return nil, 'Saving MP, no magic burst' end
    found.burst, found.why = c, ('burst %d on %s'):format((c.bursts or 0) + 1, c.made)
    return found
end

return attack
