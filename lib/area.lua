-- Weaponskills that hit every enemy close together, for when you fight several at once. Nothing here calls the game.
-- brain asks area.choose for one. AutoPilot.lua tells area.seen and area.message what happens in battle, to know who is asleep.
local status = require('lib/status')
local track = require('lib/track')
local magic = require('lib/magic')
local overkill = require('lib/overkill')
local area = {}

-- All of these spread from the enemy you use them on, in a circle.
-- sure: yalms from it that are hit at any TP, so an enemy that close counts. most: as far as it might go, so an enemy that close can stop it.
-- From BG Wiki's page of each weaponskill (Fell Cleave, Circle Blade and Spinning Attack: 4, and 5 from 2334 TP. Spinning Scythe: 4 to 6. Cyclone: 8).
-- The wiki gives no sure number for the other three. The LandSandBoat server says 10 for them, and that all of them spread from the target.
-- Left out: Shockwave puts enemies to sleep, and nobody is sure of the shape of Sonic Thrust.
area.LIST = {
    ['Hand-to-Hand'] = {{name = 'Spinning Attack', sure = 4, most = 5}},
    Dagger = {{name = 'Aeolian Edge', sure = 8, most = 10}, {name = 'Cyclone', sure = 8, most = 10}},
    Sword = {{name = 'Circle Blade', sure = 4, most = 5}},
    ['Great Axe'] = {{name = 'Fell Cleave', sure = 4, most = 5}},
    Scythe = {{name = 'Spinning Scythe', sure = 4, most = 6}},
    Staff = {{name = 'Cataclysm', sure = 8, most = 10}, {name = 'Earth Crusher', sure = 8, most = 10}},
}
area.COUNT = 3 -- from this many it compares. With two, a strong weaponskill on one mostly does about as much
local ROOM = 1 -- yalms more to stay clear of an enemy it must not hit: they move, and where they are is up to half a second old
local NEAR = 20 -- yalms: a sleep spell on an enemy further away than this has nothing to do with your fight
local AFTER = 4 -- seconds to wait after a sleep spell went off, as whoever cast it may still be at it
local SLEPT = 300 -- seconds to believe an enemy is asleep when nothing says it woke up. Gear makes sleep last far longer than usual
local BEGIN, STOPPED, SHOCKWAVE = 24931, 28787, 52
area.FOR_ONE = {['Sneak Attack'] = 65, ['Trick Attack'] = 87} -- these only make the hit on one enemy stronger

local NAMES, OWN = {}, {} -- NAMES[lower case] = {name, skill}, OWN[name] = true
for skill, list in pairs(area.LIST) do
    for _, w in ipairs(list) do NAMES[w.name:lower()], OWN[w.name] = {name = w.name, skill = skill}, true end
end
local SLEEP = {}
for _, b in ipairs(status.SLEEP) do SLEEP[b] = true end

------------------------------------------------------------------ your choices

-- On until you switch it off. pick[weapon type] = the one to use, when there is more than one.
-- auto: saved since it compares the two and starts on by itself. Without it, off may only mean that nobody ever touched it, so it goes on once.
function area.settings(raw)
    raw = type(raw) == 'table' and raw or {}
    local n = type(raw.count) == 'number' and raw.count == raw.count and math.floor(raw.count + 0.5) or area.COUNT
    local out = {on = raw.on ~= false or raw.auto ~= true, auto = true, count = math.max(2, math.min(10, n)), pick = {}}
    for skill, name in pairs(type(raw.pick) == 'table' and raw.pick or {}) do
        local w = type(name) == 'string' and NAMES[name:lower()]
        if w and w.skill == skill then out.pick[skill] = w.name end
    end
    return out
end

-- //ap area. Returns true if something changed.
function area.command(args, p, say)
    local c, what = p.area, args[2] and args[2]:lower()
    local function tell() say(('Area weaponskills %s, from %d enemies'):format(c.on and 'ON' or 'OFF', c.count)) end
    if tonumber(what) then
        p.area = area.settings({on = c.on, auto = true, count = tonumber(what), pick = c.pick})
        c = p.area
    elseif what == 'use' then
        local typed = table.concat(args, ' ', 3):lower()
        local w = NAMES[typed]
        for name, x in pairs(NAMES) do if not w and typed ~= '' and name:find(typed, 1, true) == 1 then w = x end end
        if not w then
            local names = {}
            for _, x in pairs(NAMES) do names[#names + 1] = x.name end
            table.sort(names)
            say('It can be one of these: ' .. table.concat(names, ', '))
            return false
        end
        c.pick[w.skill] = w.name
        say(('With several enemies: %s for %s'):format(w.name, w.skill))
        if c.on then return true end
    elseif what == 'on' or what == 'off' then c.on = what == 'on'
    elseif what then
        say('Use //ap area on, off, a number of enemies, or use <weaponskill>')
        return false
    else c.on = not c.on end
    tell()
    return true
end

------------------------------------------------------------------ who is asleep, and who is casting sleep

local asleep, casting = {}, {} -- asleep[enemy id] = since when, casting[who] = {on = enemy id, till, name = the spell}

function area.clear() asleep, casting = {}, {} end

-- Whether a spell or a pet's move puts enemies to sleep. The game's list has no effect for some, so those go by name.
local BY_NAME = {Soporific = true, ['Sheep Song'] = true, Nightmare = true, Yawn = true, Repose = true, ['Dream Flower'] = true}
local function sleeps(x) return x and x.en and (SLEEP[x.status] or BY_NAME[x.en] or x.en:find('^Sleep') or x.en:find('Lullaby')) and true or false end

local ACTS = {[1] = true, [2] = true, [3] = true, [4] = true, [7] = true, [8] = true, [11] = true}

-- One action in battle. who(id) = {enemy = true or false}, or nil.
function area.seen(a, now, res, who)
    local first = a.targets and a.targets[1]
    if not first then return end
    if ACTS[a.category] and asleep[a.actor_id] and a.param ~= STOPPED then asleep[a.actor_id] = nil end -- it does something, so it is awake
    if a.category == 7 or a.category == 8 then
        if a.param == STOPPED then casting[a.actor_id] = nil return end
        local id = first.actions and first.actions[1] and first.actions[1].param
        local it = a.category == 8 and res.spells[id] or nil
        if a.category == 7 then -- a weaponskill, or a pet's move
            it = id == SHOCKWAVE and res.weapon_skills[id] or sleeps(res.job_abilities[id]) and res.job_abilities[id] or res.monster_abilities[id]
        end
        if a.param ~= BEGIN or not it or not (sleeps(it) or a.category == 7 and id == SHOCKWAVE) then return end
        local on, by = who(first.id), who(a.actor_id)
        if on and on.enemy and not (by and by.enemy) then
            casting[a.actor_id] = {on = first.id, till = now + (it.cast_time or 3) + AFTER, name = it.en}
        end
        return
    end
    local c = casting[a.actor_id]
    if c and a.category ~= 1 then c.till = now + AFTER end
    local shock = a.category == 3 and a.param == SHOCKWAVE
    if a.category == 4 and not c and sleeps(res.spells[a.param]) then -- we missed the start
        local on, by = who(first.id), who(a.actor_id)
        if on and on.enemy and not (by and by.enemy) then casting[a.actor_id] = {on = first.id, till = now + AFTER, name = res.spells[a.param].en} end
    end
    for _, t in ipairs(a.targets) do
        for _, hit in ipairs(t.actions or {}) do
            if status.woke(hit.message, hit.param) then asleep[t.id] = shock and now or nil end -- the game doesn't mention Shockwave's sleep
            if status.gains(hit.message) and SLEEP[hit.param] then asleep[t.id] = now end
            if hit.has_add_effect and status.extra(hit.add_effect_message) and SLEEP[hit.add_effect_param] then asleep[t.id] = now end
        end
    end
end

-- One line of a battle message: an effect came or went, or it died.
function area.message(id, message, param, now)
    if track.died(message) or status.loses(message) and SLEEP[param] then asleep[id] = nil
    elseif status.gains(message) and SLEEP[param] then asleep[id] = now end
end

local function sleeping(id, now)
    if asleep[id] and now - asleep[id] > SLEPT then asleep[id] = nil end
    return asleep[id] ~= nil
end
area.sleeping = sleeping

------------------------------------------------------------------ choosing

-- The one for the weapon you hold: your choice if you can use it, or else the first you can. Your "never use" list doesn't matter here.
function area.pick(c, skill, all)
    local have, first = {}, nil
    for _, w in ipairs(all or {}) do have[w.name] = true end
    for _, w in ipairs(area.LIST[skill] or {}) do
        if have[w.name] then
            if c.pick[skill] == w.name then return w end
            first = first or w
        end
    end
    return first
end

-- Whether what is on the enemy was left there by an area weaponskill of yours. That isn't a skillchain you are in the middle of.
local function left_by_area(chain, s)
    local last = chain.history and chain.history[#chain.history]
    return last and OWN[last.name] and last.who == s.me.name or false
end

local function about(n)
    local text, k = tostring(n < 1000 and math.floor(n + 0.5) or math.floor(n / 100 + 0.5) * 100), nil
    repeat text, k = text:gsub('^(%d+)(%d%d%d)', '%1,%2') until k == 0
    return text
end

-- How much HP the area one takes off these enemies together, and how much your usual one takes off your target. Nil when a number is missing.
local function compare(name, usual, t, hit)
    local sum = 0
    for _, m in ipairs(hit) do
        local does = overkill.does(name, m.name)
        local loses = does and overkill.takes(m.id, m.name, does)
        if not loses then return end
        sum = sum + loses
    end
    local does = overkill.does(usual, t.name)
    local loses = does and overkill.takes(t.id, t.name, does)
    if loses then return sum, loses end
end

-- Which area weaponskill to use, and why. Or nil, and why not when there are enough enemies for one.
function area.choose(s, p, ctx)
    local c, t = p.area, s.target
    if not c or not c.on or not s.engaged or not t then return end
    local w = area.pick(c, s.weapon_skill, s.all_ws)
    if not w then return end
    local hit, slept, stranger = {}, false, false
    for _, m in ipairs(s.enemies or {}) do
        local now_on = m.id == t.id and t or m -- your target is read again each time, the others twice a second
        local gap, high = magic.apart(t, now_on), (t.z or 0) - (now_on.z or 0)
        local fights = m.id == t.id or s.party.ids[m.claim_id] or m.hitting_us
        if fights and math.sqrt(gap * gap + high * high) <= w.sure then hit[#hit + 1] = now_on end
        -- To be safe, what it must not hit is measured from the edge of the bodies, and from you as well.
        local far = math.min(gap - (t.model_size or 0), magic.apart(s.me, now_on) - (s.me.model_size or 0)) - (now_on.model_size or 0)
        if far <= w.most + ROOM and not s.party.ids[m.id] then
            if sleeping(m.id, s.now) then slept = true end
            if not fights and (m.claim_id or 0) == 0 then stranger = stranger or m.name end -- one that others fight can't be pulled
        end
    end
    if #hit < c.count then return end
    for name, buff in pairs(area.FOR_ONE) do if s.buffs[buff] then return nil, name .. ' is for one enemy' end end
    if ctx.live and not left_by_area(ctx.live, s) then return nil, 'finishing the skillchain first' end
    if slept then return nil, 'an enemy is asleep' end
    for id, x in pairs(casting) do
        if s.now > x.till then casting[id] = nil
        else
            for _, m in ipairs(s.enemies) do
                if m.id == x.on and magic.apart(s.me, m) <= NEAR then return nil, 'someone is casting ' .. x.name end
            end
        end
    end
    if stranger then return nil, stranger .. ' is close and not in the fight' end
    local all, one = nil, nil
    if ctx.path[1] then all, one = compare(w.name, ctx.path[1].name, t, hit) end
    if not all then return w.name, #hit .. ' enemies close, nobody asleep' end
    if all <= one then return nil, ('%d enemies, but about %s against %s'):format(#hit, about(one), about(all)) end
    return w.name, ('%d enemies, about %s against %s'):format(#hit, about(all), about(one))
end

-- Puts it in the plan brain made, in place of the weaponskill there. A plan of its own starts again after it.
function area.plan(s, p, ctx)
    local name, why = area.choose(s, p, ctx)
    ctx.area_why = why
    if not name then return ctx end
    local wait = ctx.wait_for and not left_by_area(ctx.wait_for, s) and ctx.wait_for or nil -- a finished skillchain is still left to close
    return {mode = ctx.mode, path = {{name = name}}, more_steps = false, long_chain = false, wait_for = wait, area = name, area_why = why}
end

return area
