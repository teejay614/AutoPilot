-- Who heals your party and alliance and who takes the damage, for the fight window: added up since the scoreboard started.
-- It counts from what the game sends, so it doesn't matter what your chat log leaves out. Regen and potions are not in it.
-- Nothing here calls the game. lib/scorebox.lua starts it again when the scoreboard starts again.
local heals = {}

-- A spell, ability or weaponskill gave HP back to the one it was used on. What an enemy gives back to itself has other numbers, or is no friend of yours.
local GAVE = {[7] = true, [24] = true, [102] = true, [103] = true, [238] = true, [263] = true, [306] = true, [318] = true, [367] = true, [651] = true}
local KINDS = {[3] = true, [4] = true, [6] = true, [11] = true, [13] = true, [14] = true, [15] = true} -- no swings, and no items

local total, taken = {}, {} -- HP by name: given back, and lost to enemies

function heals.clear() total, taken = {}, {} end

-- An enemy did something: the damage each of you got from it. outcome(target) is from lib/diary.lua
local function hurt(a, who, outcome)
    for _, t in ipairs(a.targets) do
        local to = who(t.id)
        local damage = to and to.ours and outcome(t).damage or 0
        if damage > 0 then taken[to.name] = (taken[to.name] or 0) + damage end
    end
end

local HITS = {[1] = true, [2] = true, [3] = true, [4] = true, [6] = true, [11] = true, [13] = true, [14] = true, [15] = true} -- what went off, not what only starts

-- Somebody did something. who(id) = {name, enemy, ours = you, your party or your alliance}
function heals.seen(a, who, outcome)
    local one = HITS[a.category] and who(a.actor_id)
    if one and one.enemy then return hurt(a, who, outcome) end
    if not KINDS[a.category] then return end
    local healer
    for _, t in ipairs(a.targets) do
        local hit = t.actions and t.actions[1]
        if hit and GAVE[hit.message] and hit.param > 0 then
            local to = who(t.id)
            if to and to.ours then
                healer = healer or who(a.actor_id)
                if not healer or healer.enemy then return end
                total[healer.name] = (total[healer.name] or 0) + hit.param
            end
        end
    end
end

-- Those who healed the most, or with hurt those who took the most: {{name, hp, a_second, me}}. me = your name, seconds = how long the scoreboard has counted.
function heals.top(count, me, seconds, hurt)
    local out = {}
    for name, hp in pairs(hurt and taken or total) do out[#out + 1] = {name = name, hp = hp, a_second = seconds > 0 and hp / seconds or nil, me = name == me} end
    table.sort(out, function(a, b)
        if a.hp ~= b.hp then return a.hp > b.hp end
        return a.name < b.name
    end)
    for i = #out, count + 1, -1 do out[i] = nil end
    return out
end

return heals
