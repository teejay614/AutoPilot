-- Everything besides weaponskills and abilities: calling trusts, using medicine, picking a fight and where to stand.
-- These only decide. AutoPilot.lua reads the game and does what they say.
local items = require('lib/items')
local support = {}

support.MAX_PARTY = 6
support.TRUST_TRIES = 2 -- refused this many times in a row, trusts are probably not allowed here: fight without them
local INVISIBLE = 69
local cos, sin, atan2, pi = math.cos, math.sin, math.atan2, math.pi

local function ready(s, name) return s.now >= (s.backoff[name] or 0) end

------------------------------------------------------------------ trusts

-- s.party = {count, leader, alliance, names = {[party name] = true}}, s.trusts[name] = {party_name, recast, known}
function support.trust_state(name, s)
    local t = s.trusts and s.trusts[name]
    if not t or not t.known then return 'not learned' end
    if s.party.names[t.party_name] then return 'here' end
    if t.recast > 0 then return ('ready in %ds'):format(math.ceil(t.recast)) end
    if not ready(s, name) or not ready(s, '#trust') then return 'refused, trying again soon' end
    return 'ready'
end

-- Which trusts to call, and whether to: s.trust_party from lib/trustpresets.lua, or else the list in the profile.
local function wanted(s, p) return s.trust_party or p.trusts end

-- The next trust to call, or nil and why not. True third: one was just refused and is called again soon, so don't start a fight yet.
function support.trust(s, p)
    if not wanted(s, p).on or s.drawn or s.town or not s.party then return end
    local nxt, again
    for _, name in ipairs(wanted(s, p).list) do
        local state = support.trust_state(name, s)
        if state == 'ready' then nxt = name break end
        if state:sub(1, 7) == 'refused' and (s.trust_fails or 0) < support.TRUST_TRIES then again = again or name end
    end
    if not (nxt or again) or s.party.count >= support.MAX_PARTY or s.party.alliance or not s.party.leader then return end
    if s.threats[1] then return nil, 'Enemies are on you, trusts have to wait' end
    if s.buffs[6] or s.buffs[29] then return nil, "Silenced, can't call trusts" end
    if s.buffs[INVISIBLE] then return nil, 'Invisible, so not calling trusts' end
    if not nxt then return nil, 'Calling ' .. again .. ' again soon, before fighting', true end
    return {kind = 'trust', name = nxt}
end

-- What trusts are waiting for, for the page. Empty when they are off or none are picked.
function support.trust_note(s, p)
    local party = wanted(s, p)
    if not party.on or #party.list == 0 then return '' end
    local missing, can = 0, 0
    for _, name in ipairs(party.list) do
        local state = support.trust_state(name, s)
        if state ~= 'here' then missing = missing + 1 end
        if state == 'ready' then can = can + 1 end
    end
    if missing == 0 then return 'Everyone is out.' end
    if not s.on then return 'Waiting: Auto is off. Turn it on to call them.' end
    if s.blocked then return 'Waiting: you are ' .. s.blocked .. '.' end
    if s.town then return "Waiting: the game doesn't allow calling trusts in town." end
    if s.drawn then return "Waiting: you are fighting. The game doesn't allow calling trusts in combat." end
    if s.party.alliance then return "Waiting: trusts can't be called in an alliance." end
    if not s.party.leader then
        local others = s.party.others or {}
        return 'Waiting: only the party leader can call trusts' .. (s.party.led_by and ', and that is ' .. s.party.led_by
            or #others > 0 and '. In your party: ' .. table.concat(others, ', ') or '') .. '.'
    end
    if s.party.count >= support.MAX_PARTY then return 'Your party is full.' end
    if can == 0 then return 'Waiting for the trusts below.' end
    local trust, why = support.trust(s, p)
    if not trust then return why and why .. '.' or '' end
    return s.moving and 'Waiting: stand still.' or 'Calling ' .. trust.name .. '.'
end

------------------------------------------------------------------ medicine

-- Why this medicine is needed right now, or nil.
function support.needs(rule, s)
    if rule.fight and not s.engaged then return end
    for _, effect in ipairs(rule.cures or {}) do
        for _, id in ipairs(items.status[effect] or {}) do
            if s.buffs[id] then return effect end
        end
    end
    if rule.hpp and s.hpp > 0 and s.hpp < rule.hpp then return 'HP ' .. s.hpp .. '%' end
    if rule.mpp and s.mpp < rule.mpp then return 'MP ' .. s.mpp .. '%' end
    if rule.tp and s.tp < rule.tp then return 'TP ' .. s.tp end
    if rule.pet and s.pet_hpp and s.pet_hpp < rule.pet then return 'pet HP ' .. s.pet_hpp .. '%' end
    local gives = (items.options[rule.item] or {}).gives -- drinks, tonics and reraise: used while you don't have it
    if gives then
        for _, id in ipairs(items.gives[gives]) do if s.buffs[id] then return end end
        return 'no ' .. gives
    end
    if rule.food and not s.buffs[251] then return 'no food' end
end

-- Doom first, then the order they are listed in.
local function pick_item(s, p, food)
    if s.no_items then return end
    local pick
    for _, r in ipairs(p.medicine.rules) do
        if (r.food or false) == food and r.on and (s.items[r.item] or 0) > 0 and ready(s, r.item) then
            local why = support.needs(r, s)
            if why and (why == 'Doom' or not pick and not s.buffs[INVISIBLE]) then
                pick = {kind = 'item', name = r.item, why = why, rule = r, again = why == 'Doom' or (why:find('^[HM]P ') or why:find('^pet HP ')) ~= nil}
                if why == 'Doom' then break end
            end
        end
    end
    return pick
end
function support.medicine(s, p) if p.medicine.on then return pick_item(s, p, false) end end
-- Food has its own switch and its own place in the order.
function support.food(s, p) if p.medicine.food then return pick_item(s, p, true) end end

------------------------------------------------------------------ holding back

-- What to hold back right now: {weaponskills = 'Doom', ...}
function support.holds(s, p)
    local held = {}
    if p.priority.abilities == false then held.abilities = 'switched off' end
    if p.priority.combat == false then held.fights, held.moving = 'switched off', 'switched off' end
    for _, h in ipairs(p.priority.hold) do
        local why
        if h.when == 'HP' then why = s.hpp > 0 and s.hpp < h.hpp and 'HP below ' .. h.hpp .. '%'
        else
            for _, id in ipairs(items.status[h.when] or {}) do if s.buffs[id] then why = h.when end end
        end
        if why then for _, x in ipairs(h.stop) do held[x] = held[x] or why end end
    end
    return held
end

------------------------------------------------------------------ picking a fight

-- Where an enemy is on your list, and whether you never want to fight it. An entry is a name, a full ID, or the short ID of this zone.
function support.listed(m, list)
    local rank, never
    for i, e in ipairs(list) do
        local id = e.mob:match('^%d+$') and tonumber(e.mob)
        if id and (id == m.id or id == m.index) or e.mob:lower() == m.name:lower() then
            if e.never then never = true else rank = rank or i end
        end
    end
    return rank, never
end

local function far_from(camp, m) return math.sqrt((m.x - camp.x) ^ 2 + (m.y - camp.y) ^ 2) end

-- Whether an enemy is further than you want to go: from your camp, or from the route you walk (lib/route.lua). more: yalms on top of that.
local function strays(s, p, m, more)
    if s.route then
        for _, point in ipairs(s.route.near) do if far_from(point, m) <= p.move.range + more then return false end end
        return true
    end
    return s.camp and far_from(s.camp, m) > p.move.camp_range + more or false
end

local SAME_WALL = 4   -- yalms: enemies this close to one that can't be reached are probably behind the same wall
local SAME_ENEMY = 10 -- yalms: how far that one can wander and still be left alone
-- Whether an enemy is where you couldn't get to, and when it may be tried again.
local function walled(s, m)
    local till
    for _, u in ipairs(s.unreachable or {}) do
        if far_from(u, m) < (u.id == m.id and SAME_ENEMY or SAME_WALL) then till = math.max(till or 0, u.till) end
    end
    return till ~= nil, till
end

-- Whether an enemy is fighting you or your party already.
function support.ours(s, m)
    if m.claim_id ~= 0 then return s.party.ids[m.claim_id] == true end
    for _, e in ipairs(s.enemies or {}) do if e.id == m.id then return e.hitting_us == true end end
    return false
end

-- Whether to use something from afar on the enemy you attacked: not when somebody else has it, or it is where you couldn't get to.
function support.may_reach(s, p, m)
    if m.claim_id ~= 0 and not s.party.ids[m.claim_id] then return false end
    return not ((p.move.engage == 'list' or p.move.engage == 'any') and walled(s, m))
end

------------------------------------------------------------------ pulling

support.PULL_WAIT = 12 -- seconds to wait for a pulled enemy to come to you before going to it
support.PULL_TRIES = 5 -- a pull or an attack the game ignores is tried this many times right away, before a rest. So is an ability on the way to an enemy
support.SEE_TRIES = 8 -- so is targeting an enemy. The game can ignore that for some seconds after a kill, whichever enemy it is
-- What the game says when it refuses a pull, by the number of its message
support.PULL_REASONS = {[4] = 'too far away', [78] = 'too far away', [154] = 'too far away', [198] = 'too far away', [313] = 'too far away', [328] = 'too far away',
    [5] = "you can't see it", [217] = "you can't see it", [72] = "it can't be used on this enemy", [155] = "it can't be used on this enemy",
    [71] = "you can't do that now", [94] = 'it was too soon', [446] = "you can't attack it", [12] = 'somebody else has it',
    [87] = "you can't use abilities now", [88] = "you can't use abilities now", [17] = "you can't cast now", [18] = "you can't cast now", [49] = "you can't cast now"}
-- Says why a pull didn't work. pull = {name, enemy, far = yalms when it was sent, message = the game's reason, if it gave one}
function support.pull_failed(pull)
    return ("%s didn't pull %s from %.1f yalms: %s"):format(pull.name, pull.enemy, pull.far, support.PULL_REASONS[pull.message] or "the game didn't say why")
end
support.PULL_CLOSER = 3 -- yalms: how near to run after an ability didn't pull it
local ARRIVED = 4      -- yalms from its edge to yours: close enough to start hitting it

-- Whether to pull before attacking. Only in the modes that start fights.
function support.pulls(p)
    local v = p.move
    return v.pull.on and #v.pull.with > 0 and (v.engage == 'target' or v.engage == 'list' or v.engage == 'any')
end

-- Pull t to you, or wait for it to come. s.pull_moves[name] = {ready, known, recharging, yalms} for each move on your list.
-- s.pulled = {id, at} once you have pulled something, s.bringing while you walk back to camp with it.
-- Returns an action, or nil and why it waits (true third: wait without starting anything long). Nothing at all: just attack.
function support.pull(s, p, t, ours)
    local gap = s.distance - (t.model_size or 0)
    if s.pulled and s.pulled.id == t.id then
        if s.bringing then return nil, 'Bringing ' .. t.name .. ' back to camp', true end
        if gap - (s.me.model_size or 0) > ARRIVED and s.now - s.pulled.at < support.PULL_WAIT then return nil, 'Waiting for ' .. t.name .. ' to come', true end
        return
    end
    if ours then return end -- it is fighting you already
    if not ready(s, '#pull' .. t.id) then return nil, (s.pull_why and s.pull_why.id == t.id and s.pull_why.text or "Couldn't pull " .. t.name) .. ', trying again soon', true end
    local closest, waiting, next_up
    for _, name in ipairs(p.move.pull.with) do
        local m = s.pull_moves[name]
        if m and m.known then
            if m.ready then
                if gap <= m.yalms - 1 then return {kind = 'pull', name = name, how = m.kind, mob = t, text = ('Pulling %s with %s'):format(t.name, name)} end
                closest = closest or m
            else
                waiting = waiting or name
                if m.recharging then next_up = next_up or m end
            end
        end
    end
    -- Run there while it recharges, so it can go off at once. Not with a camp: you walk back there first.
    if not closest and next_up and not s.camp and gap > next_up.yalms - 1 then closest = next_up end
    if closest then return {kind = 'approach', name = t.name, mob = t, yalms = closest.yalms - 1, text = 'Getting in range to pull ' .. t.name}, nil end
    if waiting then return nil, ('Waiting for %s to pull %s'):format(waiting, t.name), true end
    -- None of them can be used with these jobs: fight it the usual way.
end

-- Attack your target, or pick one. s.enemies are the living enemies around you, nearest first.
-- It leaves alone what others have claimed, what is on your never list, and the one you stopped fighting.
-- Returns an action, or nil and why not.
function support.engage(s, p)
    local v, t = p.move, s.target
    local mode = v.engage
    if mode == 'off' or s.drawn then return end
    local picks = mode == 'list' or mode == 'any'
    if picks and s.left then return nil, 'You stopped fighting. Target another enemy to go on' end
    if mode == 'assist' and not s.assist then return nil, v.assist == '' and 'Choose who to assist' or 'Waiting for ' .. v.assist .. ' to fight' end

    local near_camp = s.camp and (', or too far from your camp') or ''
    local hitting = {} -- enemies hitting you or your party that nobody has claimed yet
    for _, m in ipairs(s.enemies or {}) do if m.hitting_us then hitting[m.id] = true end end
    local skipped -- the enemy it would have picked but leaves alone for now, {name, why, till}: the one to be tried again first
    local function skip(m, why, till) if not skipped or till < skipped.till then skipped = {name = m.name, why = why, till = till} end end
    local function ours(m) return s.party.ids[m.claim_id] or m.claim_id == 0 and hitting[m.id] end
    local function wanted(m, distance)
        local rank, never = support.listed(m, v.enemies)
        if never or distance > v.range or m.id == s.left then return end
        local fair = ours(m) or m.claim_id == 0 and (mode ~= 'list' or rank) -- one it may pick
        local rest = math.max(s.backoff['#' .. m.id] or 0, s.backoff['#see' .. m.id] or 0)
        if s.now < rest then
            if picks and fair then skip(m, "the game didn't let you attack it", rest) end
            return
        end
        -- Stay near your camp, unless it is already hitting you.
        if (s.camp or s.route) and not (ours(m) and distance < 6) and strays(s, p, m, 0) then return end
        if s.route and s.route.rest and not ours(m) then return end -- no new fights until your HP is back
        if picks and not (ours(m) and distance <= 3 + (m.model_size or 0) + (s.me.model_size or 0)) then -- unless it came to you
            local wall, till = walled(s, m)
            if wall then
                if fair then skip(m, "couldn't get to it", till) end
                return
            end
        end
        if mode == 'assist' then return m.id == s.assist end
        if mode == 'party' then return ours(m) end
        if ours(m) then return true, rank end -- it is fighting you: on your list or not, you fight back
        return m.claim_id == 0 and (mode ~= 'list' or rank), rank
    end
    if t and wanted(t, s.distance) then
        s.picked = true -- so a route waits here
        local left = (v.wait or 0) - (s.now - (s.target_at or 0))
        if left > 0 then return nil, ('Attacking %s in %.0fs'):format(t.name, math.ceil(left)), true end
        if support.pulls(p) then
            local action, why, soon = support.pull(s, p, t, ours(t))
            if action or why then return action, why, soon end
        end
        return {kind = 'engage', name = t.name, mob = t}
    end
    if mode == 'target' then return end

    -- What is already fighting you comes first, then the order of your list, then the nearest.
    local best, best_score
    for i, m in ipairs(s.enemies) do
        local yes, rank = wanted(m, math.sqrt(m.distance))
        if yes and (not t or t.id ~= m.id) then
            local score = (ours(m) and 0 or 1e6) + (rank or 999) * 1000 + i
            if not best or score < best_score then best, best_score = m, score end
        end
    end
    if best then s.picked = true end
    -- Straight in, as Silmaril does, unless you asked for a pause after targeting or it is pulled first.
    if best and (v.wait or 0) <= 0 and not support.pulls(p) then return {kind = 'engage', name = best.name, mob = best} end
    if best then return {kind = 'target', name = best.name, mob = best} end
    if skipped and picks then return nil, ('Skipping %s: %s, trying again in %.0fs'):format(skipped.name, skipped.why, math.ceil(skipped.till - s.now)) end
    if mode == 'list' then return nil, #v.enemies == 0 and 'Your enemy list is empty' or ('Nothing on your list within %g yalms'):format(v.range) .. near_camp end
    if mode == 'any' then return nil, ('No enemy within %g yalms'):format(v.range) .. near_camp end
end

------------------------------------------------------------------ where to stand

local function wrap(a) return (a + pi) % (2 * pi) - pi end
local SIDE = {front = 0, left = pi / 2, behind = pi, right = -pi / 2}
-- Whether you are behind your target, as Sneak Attack needs. The same angle as standing behind it on the Combat page.
function support.behind(s)
    local t, me = s.target, s.me
    if not t or not t.x or not me then return false end
    return math.abs(wrap(pi - (atan2(me.y - t.y, me.x - t.x) + (t.heading or t.facing or 0)))) <= math.rad(40)
end
local NEAR_IT, SPREAD = 20, 0.35 -- yalms: who counts as standing at this enemy. And how much they have to be on one side of it, from 0 to 1
-- The way from your target that is opposite to where your party stands, so a cone at you misses them. nil when they are all around it or not there.
function support.opposite(s)
    local t, x, y, n = s.target, 0, 0, 0
    for _, m in ipairs(s.members or {}) do
        if not m.me and not m.dead and not m.ally and m.x and m.y then
            local dx, dy = m.x - t.x, m.y - t.y
            local far = math.sqrt(dx * dx + dy * dy)
            if far > 0.1 and far <= NEAR_IT then x, y, n = x + dx / far, y + dy / far, n + 1 end
        end
    end
    if n == 0 or math.sqrt(x * x + y * y) / n < SPREAD then return end
    return atan2(-y, -x)
end
local HIT = 1.5 -- yalms from its edge to yours. Attacks and weaponskills reach about 3, so this leaves room for it to move
local LOOSE, TIGHT = math.rad(40), math.rad(15) -- start moving when this far off your side, stop when this close
local GIVE_UP, REST = 6, 15 -- seconds
local STUCK, AROUND, ASIDE, LONGEST = 1.5, math.rad(80), {1, 2.5, 4.5}, 15 -- no closer for this long: go left, right, then further left, for so many seconds
local CHASE, HOME = 5, 2 -- yalms: how far past your camp or route to follow an enemy, and how close counts as back

-- Run to something, stepping around what is in the way. Windower doesn't know where walls are: all we can see is that running
-- gets us no closer. w is remembered between calls. Returns a step and a message worth logging, or nil, nil, true when it gives up.
local function approach(s, w, gap, to)
    local toward = atan2(to.y - s.me.y, to.x - s.me.x)
    if not w.closest or gap < w.closest - 1 then w.closest, w.tries, w.first = gap, 0, nil end
    if w.first and s.now - w.first > LONGEST then return nil, nil, true end
    if w.around and s.now >= w.around_until then w.around, w.since = nil, nil end
    if not w.around then
        if not w.since or gap < w.best - 0.3 then w.since, w.best, w.x, w.y = s.now, gap, to.x, to.y end
        local it_moved = math.abs(to.x - w.x) + math.abs(to.y - w.y) > 1 -- then it may just be walking away
        if s.now - w.since <= (it_moved and GIVE_UP or STUCK) then return {run = -toward} end
        w.tries, w.first = w.tries + 1, w.first or s.now
        if w.tries > #ASIDE then return nil, nil, true end
        w.around, w.around_until = w.tries % 2 == 1 and AROUND or -AROUND, s.now + ASIDE[w.tries]
        return {run = -(toward + w.around), sideways = true}, w.first == s.now and 'Something is in the way, going around it' or nil
    end
    return {run = -(toward + w.around), sideways = true}
end
support.approach = approach

local NO_CLOSER = 10 -- seconds
-- Run straight at an enemy, as Silmaril did: no stepping aside. w is remembered between calls.
-- Returns a step, or nil, nil, true when it has got no closer for NO_CLOSER seconds.
local function straight(s, w, gap, to)
    if not w.since or gap < w.best - 0.3 then w.since, w.best = s.now, gap end
    if s.now - w.since > NO_CLOSER then return nil, nil, true end
    return {run = -atan2(to.y - s.me.y, to.x - s.me.x)}
end
support.straight = straight

-- Walk back to your camp after a fight. w is nil when there is no need to. The third result means it is done, there or not.
function support.go_home(s, p, w)
    if not s.on or not s.camp or not p.move.camp_back or s.engaged then return nil, nil, true end
    if s.blocked or s.hold or s.ctx.held.moving then w.since = nil return end
    local gap = far_from(s.camp, s.me)
    if gap <= HOME then return nil, nil, true end
    local go, text, stuck = approach(s, w, gap, s.camp)
    return go, text or stuck and "Can't get back to your camp" or nil, stuck
end

-- Get within reach of an enemy to pull it. w = {id, yalms} plus what approach remembers. The third result means it is done, there or not.
function support.go_pull(s, w)
    if not s.on or s.engaged or s.blocked or s.hold or s.ctx.held.moving then return nil, nil, true end
    local t = s.target
    if not t or t.id ~= w.id then return nil, nil, true end
    if t.claim_id ~= 0 and not s.party.ids[t.claim_id] then return nil, nil, true end -- somebody else has it now
    local gap = s.distance - (t.model_size or 0)
    if gap <= w.yalms then return nil, nil, true end
    local go, text, stuck = straight(s, w, gap, t)
    return go, text or stuck and "Can't get in range to pull " .. t.name or nil, stuck
end

-- Whether it still has some running to do: on its way already, or too far from the enemy. m is what support.move remembers.
function support.on_the_way(s, p, m, held)
    if held.moving or s.blocked then return false end
    if s.running then return true end
    if not p.move.run or not (s.engaged or s.engaging) or s.now < (m.rest and m.rest.close or 0) then return false end
    local t, far = s.target, p.move.close and HIT or p.move.far
    if s.distance > math.max(20, p.move.range) + 5 or strays(s, p, t, CHASE) then return false end
    return s.distance - s.body > far + 0.5
end

-- s.engaging: the attack was just sent and the game hasn't said so yet. It runs in already.
-- m is remembered between calls. Returns {run = angle} or {turn = angle}, or nil to stand still, then a message worth logging,
-- and whether it has given up on reaching this enemy.
-- Angles are the game's: 0 is east and they go clockwise.
function support.move(s, p, m)
    local v, t, me = p.move, s.target, s.me
    if not s.on or not (s.engaged or s.engaging) or s.blocked or s.hold or s.ctx.held.moving then
        m.why = nil
        if m.path then m.path.since = nil end
        return
    end
    if m.target ~= t.id then
        for k in pairs(m) do m[k] = nil end
        m.target = t.id
    end
    local dx, dy = t.x - me.x, t.y - me.y
    local toward = atan2(dy, dx)
    local gap = s.distance - s.body -- from its edge to yours
    local far, near = v.far, v.near
    if v.close then far, near = HIT, 0 end
    local why, angle
    m.rest = m.rest or {} -- when to try each kind of move again
    local function may(kind) return s.now >= (m.rest[kind] or 0) end
    local away = s.distance > math.max(20, v.range) + 5
    local left_camp = gap > far and strays(s, p, t, CHASE)
    if away or left_camp then
        m.why, m.path = nil, nil
        if not v.run or not may('close') then return end
        m.rest.close = s.now + REST
        return nil, t.name .. (away and ' got away' or ' is too far from your ' .. (s.route and 'route' or 'camp')), true
    end
    local slack = m.why == 'close' and 0.5 or 0
    if v.run and gap > far - slack and may('close') then
        why, angle = 'close', toward
    elseif v.run and near > 0 and may('back') and gap < near + (m.why == 'back' and 0.3 or 0) then
        why, angle = 'back', toward + pi
    elseif (SIDE[v.side] or v.side == 'opposite') and gap <= far + 0.5 and may('side') then
        local bearing = atan2(-dy, -dx) -- from the enemy to you
        -- Opposite your party is one place for each enemy, and you go there once: who follows you would keep you running around it.
        if v.side == 'opposite' and not m.spot then m.spot = support.opposite(s) end
        local across = v.side == 'opposite' and (not m.there and m.spot or bearing)
        local off = wrap(across and across - bearing or SIDE[v.side] - (bearing + (t.heading or 0)))
        if math.abs(off) > (m.why == 'side' and TIGHT or LOOSE) then
            -- Go around it in short hops, not through it, at the distance you started from.
            if m.why ~= 'side' then m.gap = math.max(near + 0.3, math.min(gap, far - 0.5)) end
            local hop = math.max(-0.5, math.min(0.5, off))
            local to, r = bearing + hop, (s.body + m.gap) / cos(hop)
            why, angle = 'side', atan2(t.y + r * sin(to) - me.y, t.x + r * cos(to) - me.x)
        elseif m.spot then m.there = true end
    end

    if why ~= m.why then m.since, m.best = s.now, gap end
    m.why = why
    if why == 'close' then
        m.path = m.path or {}
        local go, text, stuck = straight(s, m.path, gap, t)
        if stuck then m.why, m.path, m.rest.close = nil, nil, s.now + REST end
        return go, text or stuck and "Can't reach " .. t.name or nil, stuck
    end
    m.path = nil
    if why then
        -- Stop trying when it isn't working: a wall in the way, or an enemy that keeps turning to face you.
        if why == 'back' and gap > m.best + 0.3 then m.since, m.best = s.now, gap end
        if s.now - m.since > GIVE_UP then
            m.why, m.rest[why] = nil, s.now + REST
            if why == 'side' and v.side == 'opposite' then m.there = true return nil, "Can't get opposite your party, staying here for this one" end
            return nil, why == 'side' and ("Can't stay " .. (v.side == 'behind' and 'behind it' or v.side == 'front' and 'in front of it' or 'on its ' .. v.side) .. ', trying again soon')
                or 'Something is in the way, trying again soon'
        end
        return {run = -angle, sideways = true}
    end
    if (v.face or v.run) and not s.moving and s.now - (m.turned or 0) > 0.5 and math.abs(wrap(-toward - (me.heading or me.facing or 0))) > 0.35 then
        m.turned = s.now
        return {turn = wrap(-toward)}
    end
end

return support
