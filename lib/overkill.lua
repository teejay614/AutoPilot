-- How much HP the enemy had when you used a weaponskill, and what was wasted when it killed. For the diary and the Weaponskills page.
-- The game only gives an enemy's HP in %. How much 1% is comes from the damage everyone did and how far the HP% dropped.
-- Kept for each character in data/NAME_overkill.json. lib/landed.lua and lib/snapshot.lua tell it what happens.
local json = require('lib/json')
local files = require('lib/files')
local res = require('resources')
local overkill = {COUNT = 50, MOST = 500, KILLS = 5} -- weaponskills for the page, kinds of enemy to keep, and the latest kills of each that count

local ENOUGH = 20 -- HP% it has to lose before the damage says how much HP it has
local HEALED = 10 -- HP% it has to get back before the fight counts as a new one
local WAIT = 30   -- seconds between two saves
-- The game reports Jump and High Jump like weaponskills, with the numbers of Gale Axe and Avalanche Axe. Only the message is another one.
local WS = {[185] = true, [187] = true, [188] = true, [197] = true}
local BACK = {[33] = true, [44] = true, [536] = true} -- what an enemy gets for hitting someone: a counter, spikes and Retaliation

-- used: {hpp, damage, killed, wasted}, the newest last. kinds: {name, hp = the latest first}. known[lower case name] = that one
local owner, used, kinds, known = nil, {}, {}, {}
local seen = {}   -- seen[enemy id] = its HP% at the last look
local fights = {} -- fights[enemy id] = {name, from = its HP% when you first saw it hurt, low = the lowest since, dealt = damage since then,
                  -- blow = the damage of the last hit, last = your weaponskill if that was it}
local ended = {}  -- ended[enemy id] = what died() found, as more than one asks
local changed, saved = false, 0

local function path(name) return windower.addon_path .. 'data/' .. name .. '_overkill.json' end
local function percent(n) return type(n) == 'number' and n >= 0 and n <= 100 end
local function amount(n) return type(n) == 'number' and n >= 0 and n < 1e9 end

function overkill.save()
    if not owner or not changed then return end
    changed = not files.write(path(owner), json.encode({used = json.list(used), kinds = json.list(kinds)}))
end

-- You zoned: the numbers are for other enemies there.
function overkill.clear() seen, fights, ended = {}, {}, {} end

-- Starts again from what is in the file.
function overkill.forget()
    owner, used, kinds, known, changed = nil, {}, {}, {}, false
    overkill.clear()
end

local function open(name)
    overkill.save()
    overkill.forget()
    owner = name
    local t = files.read_json(path(name))
    for _, u in ipairs(type(t.used) == 'table' and t.used or {}) do
        if type(u) == 'table' and percent(u.hpp) and amount(u.damage) and #used < overkill.COUNT then
            used[#used + 1] = {hpp = u.hpp, damage = u.damage, killed = u.killed == true or nil, wasted = amount(u.wasted) and u.wasted or nil}
        end
    end
    for _, k in ipairs(type(t.kinds) == 'table' and t.kinds or {}) do
        if type(k) == 'table' and type(k.name) == 'string' and not known[k.name:lower()] and #kinds < overkill.MOST then
            local row = {name = k.name, hp = json.list({})}
            for _, n in ipairs(type(k.hp) == 'table' and k.hp or {}) do if amount(n) and #row.hp < overkill.KILLS then row.hp[#row.hp + 1] = n end end
            kinds[#kinds + 1], known[k.name:lower()] = row, row
        end
    end
end

-- The middle one of the latest kills, so one odd fight changes nothing.
local function usual(name)
    local row = known[name:lower()]
    if not row or #row.hp == 0 then return end
    local t = {}
    for i, n in ipairs(row.hp) do t[i] = n end
    table.sort(t)
    return (t[math.ceil(#t / 2)] + t[math.floor(#t / 2) + 1]) / 2
end

local function learn(name, hp)
    local row = known[name:lower()]
    if row then
        for i, k in ipairs(kinds) do if k == row then table.remove(kinds, i) break end end
    else row = {name = name, hp = json.list({})} end
    kinds[#kinds + 1], known[name:lower()], changed = row, row, true -- the one you fought longest ago is first
    table.insert(row.hp, 1, math.floor(hp + 0.5))
    row.hp[overkill.KILLS + 1] = nil
    if #kinds > overkill.MOST then known[table.remove(kinds, 1).name:lower()] = nil end
end

------------------------------------------------------------------ what happens

local function note(id, hpp)
    seen[id] = hpp
    local f = fights[id]
    if not f then return end
    if hpp > f.low + HEALED then fights[id] = nil -- it got HP back, so what was done before says nothing any more
    else f.low = math.min(f.low, hpp) end
end

-- Call this with each snapshot.
function overkill.look(s)
    if s.player.name ~= owner then open(s.player.name) end
    for _, m in ipairs(s.enemies or {}) do if not (s.target and s.target.id == m.id) then note(m.id, m.hpp) end end
    if s.target then note(s.target.id, s.target.hpp) end
    if changed and (s.now - saved >= WAIT or s.now < saved) then
        saved = s.now
        overkill.save()
    end
end

-- Its HP% at the last look, so just before what hits it now. Or nil.
function overkill.hpp(id) return seen[id] end

-- What it would have at 100%, from this fight. Or nil if it hasn't lost enough yet.
local function whole(id)
    local f = fights[id]
    local lost = f and seen[id] and f.from - seen[id] or 0
    return lost >= ENOUGH and f.dealt > 0 and f.dealt * 100 / lost or nil
end

-- About how much HP an enemy has left, or nil if nothing says so.
function overkill.left(id)
    local f = fights[id]
    local hp = whole(id) or f and usual(f.name)
    return hp and seen[id] and hp * seen[id] / 100 or nil
end

-- Whether this action is a weaponskill that ended, and not a jump.
function overkill.is_ws(a)
    local t = a.targets and a.targets[1]
    local hit = t and t.actions and t.actions[1]
    return a.category == 3 and hit ~= nil and WS[hit.message] == true
end

-- Somebody hurt an enemy. Returns its fight, or nil if it isn't an enemy.
local function hurt(id)
    local f = fights[id]
    if f then return f end
    local mob = windower.ffxi.get_mob_by_id(id)
    if not mob or mob.spawn_type ~= 16 or not mob.name or (mob.hpp or 0) == 0 then return end -- the last swings at a body are not a fight
    seen[id] = seen[id] and seen[id] > 0 and seen[id] or mob.hpp
    f = {name = mob.name, from = seen[id], low = seen[id], dealt = 0, blow = 0}
    fights[id], ended[id] = f, nil
    return f
end

-- Every action in battle, by anyone. me: your number.
function overkill.seen(a, me)
    local mine = a.actor_id == me and overkill.is_ws(a)
    local outcome = require('lib/diary').outcome
    for i, t in ipairs(a.targets or {}) do
        local o = outcome(t)
        local damage = o.damage + (o.chained or 0)
        local f = (damage > 0 or mine) and hurt(t.id)
        if f then
            local row
            if mine and i == 1 then -- an area one counts once, with the enemy you aimed at
                row = {hpp = seen[t.id], damage = damage}
                used[#used + 1], changed = row, true
                if #used > overkill.COUNT then table.remove(used, 1) end
            end
            if damage > 0 then
                local w = res.weapon_skills[a.param]
                f.last = mine and {name = w and w.en or 'Weaponskill', damage = damage, left = overkill.left(t.id), row = row} or nil
                f.dealt, f.blow = f.dealt + damage, damage
            end
        end
        for _, hit in ipairs(t.actions or {}) do
            if hit.has_spike_effect and BACK[hit.spike_effect_message] and (hit.spike_effect_param or 0) > 0 then
                local back = hurt(a.actor_id)
                if back then back.dealt, back.blow, back.last = back.dealt + hit.spike_effect_param, hit.spike_effect_param, nil end
            end
        end
    end
end

-- It died. Returns {name, left, wasted} if a weaponskill of yours killed it and its HP is known. The diary asks for the same one, so it keeps the answer.
function overkill.died(id)
    local f = fights[id]
    if not f then return ended[id] end
    local w, result = f.last, nil
    local lost = f.from - (seen[id] or f.from)
    if lost >= ENOUGH then
        local before = f.dealt - f.blow -- the last hit did more than it had left
        if before > 0 then learn(f.name, before * 100 / lost) end
    end
    if w then
        local wasted = w.left and math.max(0, w.damage - w.left)
        if w.left then result = {name = w.name, left = w.left, wasted = wasted} end
        if w.row then w.row.killed, w.row.wasted, changed = true, wasted and math.floor(wasted + 0.5), true end
    end
    fights[id], seen[id], ended[id] = nil, nil, result
    return result
end

------------------------------------------------------------------ for the page

-- hpp: the average HP% you used them at. wasted: how much of the damage of the killing ones was too much, in %.
function overkill.state()
    local hpp, kills, damage, wasted = 0, 0, 0, 0
    for _, u in ipairs(used) do
        hpp = hpp + u.hpp
        if u.killed then kills = kills + 1 end
        if u.wasted then damage, wasted = damage + u.damage, wasted + u.wasted end
    end
    return {count = #used, hpp = #used > 0 and math.floor(hpp / #used + 0.5) or nil, kills = kills,
        wasted = damage > 0 and math.floor(wasted * 100 / damage + 0.5) or nil}
end

return overkill
