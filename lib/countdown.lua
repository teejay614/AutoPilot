-- What the timers box shows: how long everything on you still lasts, and when your abilities and spells are ready again.
-- It counts what you use by hand too. Nothing here decides what AutoPilot does.
local countdown = {}

local SHORT = 15 -- a spell with a recast shorter than this, in seconds, would only flash by
local MOST = 15  -- rows of each kind

local spell_names -- [recast id] = name
local function names(res)
    if spell_names then return spell_names end
    spell_names = {}
    local from = {}
    for id, sp in pairs(res.spells) do
        if type(sp) == 'table' and sp.en and sp.type ~= 'Trust' and (sp.recast or 0) >= SHORT and (not from[sp.recast_id] or id < from[sp.recast_id]) then
            from[sp.recast_id], spell_names[sp.recast_id] = id, sp.en
        end
    end
    return spell_names
end

local function sorted(list) -- what ends first goes first
    table.sort(list, function(a, b)
        if a.left ~= b.left then return a.left < b.left end
        return a.name < b.name
    end)
    for i = #list, MOST + 1, -1 do list[i] = nil end
    return list
end

-- s = the snapshot, with s.lasts from roles.look. abilities are in seconds, magic in sixtieths, like the game has them.
-- Returns {buffs = {{name, left}}, recasts = the same}.
function countdown.list(s, res, abilities, magic)
    local buffs, recasts = {}, {}
    for id, all in pairs(s.lasts) do
        local buff = res.buffs[id]
        for _, left in ipairs(all) do
            if buff and left > 0 then buffs[#buffs + 1] = {name = buff.en, left = left} end
        end
    end
    for id, left in pairs(abilities or {}) do
        local a = res.ability_recasts[id]
        if a and left > 0 then recasts[#recasts + 1] = {name = a.en, left = left} end
    end
    local spell = names(res)
    for id, left in pairs(magic or {}) do
        if spell[id] and left > 0 then recasts[#recasts + 1] = {name = spell[id], left = left / 60} end
    end
    return {buffs = sorted(buffs), recasts = sorted(recasts)}
end

return countdown
