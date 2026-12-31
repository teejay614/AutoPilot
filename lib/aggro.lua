-- Which enemies are hitting you or your party. The game only shows an enemy as claimed once someone has hit it,
-- so one that comes for you first looks free. This remembers what each one did, and to whom.
local aggro = {}

aggro.FOR = 30 -- seconds an enemy still counts as fighting you after its last move on you

-- Attacks, ranged attacks, spells, and enemy moves as they start and as they land.
local HOSTILE = {[1] = true, [2] = true, [4] = true, [7] = true, [8] = true, [11] = true}
local seen, count = {}, 0 -- seen[actor id] = {at = time, on = {[target id] = true}}

-- Note an action from the action event. now is the clock.
function aggro.seen(a, now)
    if not HOSTILE[a.category] or not a.actor_id or not a.targets then return end
    local on = {}
    for _, t in ipairs(a.targets) do if t.id ~= a.actor_id then on[t.id] = true end end
    if not next(on) then return end
    if not seen[a.actor_id] then count = count + 1 end
    seen[a.actor_id] = {at = now, on = on}
    if count > 200 then -- forget the old ones now and then
        count = 0
        for id, x in pairs(seen) do
            if now - x.at > aggro.FOR then seen[id] = nil else count = count + 1 end
        end
    end
end

-- Whether enemy id did something to anyone in ids (party ids, pet included) in the last half minute.
function aggro.on(id, ids, now)
    local x = seen[id]
    if not x or now - x.at > aggro.FOR or now < x.at then return false end
    for target in pairs(x.on) do if ids[target] then return true end end
    return false
end

aggro.LOST = 8 -- seconds a swing at somebody else tells who it is after

-- Whether enemy id is after somebody else in your party: the last thing it did was to them and not to you.
function aggro.lost(id, me, ids, now)
    local x = seen[id]
    if not x or now - x.at > aggro.LOST or now < x.at or x.on[me] then return false end
    for target in pairs(x.on) do if ids[target] then return true end end
    return false
end

-- Forget everything, as on zoning.
function aggro.clear() seen, count = {}, 0 end

return aggro
