-- Which weaponskill closes a skillchain that is on the enemy, by the damage of both together.
-- A stronger weaponskill with a smaller skillchain can do more: Upheaval with Fusion beats Ukko's Fury with Light.
local chain = require('lib/chain')
local overkill = require('lib/overkill')
local closing = {}

-- What a skillchain of each level adds, as a part of the weaponskill's damage. From the damage log: Fusion about half, Light about the same again,
-- Radiance about twice. Level 1 is a guess. 4 is Double Light and Radiance.
local ADDS = {0.4, 0.5, 1, 2}

-- Like chain.continue for one step. least: the lowest level worth it, or nil for any. Without numbers for the one it picks by level, that one it is.
function closing.best(s, c, list, opt, least)
    local path = chain.continue(c.props, c.step, 1, list, opt)
    if not path[1] or path[1].level < (least or 1) then return {} end
    local function both(name, level)
        local does = s.target and overkill.does(name, s.target.name)
        if level == 4 and c.step == 1 then level = 3 end -- two with Light only make Light. Double Light needs a skillchain that is there already
        return does and does * (1 + ADDS[level])
    end
    local most = both(path[1].name, path[1].level)
    if not most then return path end
    for _, w in ipairs(list) do
        local result, level = chain.link_ws(c.props, w, c.step, opt)
        local damage = result and level >= (least or 1) and both(w.name, level)
        if damage and damage > most then most, path = damage, {{name = w.name, result = result, level = level}} end
    end
    return path
end

return closing
