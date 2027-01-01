-- Full Break, Armor Break, Weapon Break and Shield Break: they do little damage, and are used for what they leave on the enemy.
-- So once is enough. lib/brain.lua asks unneeded() which ones to leave out. lib/landed.lua and AutoPilot.lua tell it what happens.
local overkill = require('lib/overkill')
local breaks = {ONES = {['Full Break'] = true, ['Armor Break'] = true, ['Weapon Break'] = true, ['Shield Break'] = true}}

local LASTS = 120 -- seconds to count on. With more TP it lasts longer
local BLOWS = 4   -- with this many of your strongest weaponskill to go, or fewer, a break costs more than it brings

local on = {} -- on[enemy id][name] = when it landed, by anyone

function breaks.landed(id, name, now)
    if not breaks.ONES[name] then return end
    on[id] = on[id] or {}
    on[id][name] = now
end
function breaks.died(id) on[id] = nil end -- the next one to appear can have the same id
function breaks.clear() on = {} end

-- Whether the enemy won't live long enough for a break to pay. Without numbers for it: no.
local function nearly_dead(s)
    local left, most = overkill.left(s.target.id), 0
    if not left then return false end
    for _, w in ipairs(s.ws) do most = math.max(most, overkill.does(w.name, s.target.name) or 0) end
    return most > 0 and left <= most * BLOWS
end

-- The ones to leave out now: {[name] = true}
function breaks.unneeded(s, p)
    local out = {}
    if p.chain.breaks == false or not s.engaged or not s.target then return out end
    local dying, here = nearly_dead(s), on[s.target.id] or {}
    for name in pairs(breaks.ONES) do
        local at = here[name]
        if dying or at and s.now >= at and s.now - at < LASTS then out[name] = true end
    end
    return out
end

-- A list of weaponskills without those, or as it was if nothing would be left.
function breaks.without(list, skip)
    local out = {}
    for _, w in ipairs(list) do if not skip[w.name] then out[#out + 1] = w end end
    return #out > 0 and out or list
end

return breaks
