-- Who heals your party and alliance, for the fight window: the HP each of them gave back, added up since the scoreboard started.
-- It counts from what the game sends, so it doesn't matter what your chat log leaves out. Regen and potions are not in it.
-- Nothing here calls the game. lib/scorebox.lua starts it again when the scoreboard starts again.
local heals = {}

-- A spell, ability or weaponskill gave HP back to the one it was used on. What an enemy gives back to itself has other numbers, or is no friend of yours.
local GAVE = {[7] = true, [24] = true, [102] = true, [103] = true, [238] = true, [263] = true, [306] = true, [318] = true, [367] = true, [651] = true}
local KINDS = {[3] = true, [4] = true, [6] = true, [11] = true, [13] = true, [14] = true, [15] = true} -- no swings, and no items

local total = {} -- HP by name

function heals.clear() total = {} end

-- Somebody did something. who(id) = {name, enemy, ours = you, your party or your alliance}
function heals.seen(a, who)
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

-- Those who healed the most: {{name, hp, a_second, me}}. me = your name, seconds = how long the scoreboard has counted.
function heals.top(count, me, seconds)
    local out = {}
    for name, hp in pairs(total) do out[#out + 1] = {name = name, hp = hp, a_second = seconds > 0 and hp / seconds or nil, me = name == me} end
    table.sort(out, function(a, b)
        if a.hp ~= b.hp then return a.hp > b.hp end
        return a.name < b.name
    end)
    for i = #out, count + 1, -1 do out[i] = nil end
    return out
end

return heals
