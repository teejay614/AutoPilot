-- Everything besides weaponskills and abilities: calling trusts, using medicine, picking a fight and where to stand.
-- These only decide. AutoPilot.lua reads the game and does what they say.
local items = require('lib/items')
local support = {}

support.MAX_PARTY = 6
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

-- The next trust to call, or nil and why not.
function support.trust(s, p)
    if not p.trusts.on or s.drawn or not s.party then return end
    local nxt
    for _, name in ipairs(p.trusts.list) do
        if support.trust_state(name, s) == 'ready' then nxt = name break end
    end
    if not nxt or s.party.count >= support.MAX_PARTY or s.party.alliance or not s.party.leader then return end
    if s.threats[1] then return nil, 'Enemies are on you, trusts have to wait' end
    if s.buffs[6] or s.buffs[29] then return nil, "Silenced, can't call trusts" end
    if s.buffs[INVISIBLE] then return nil, 'Invisible, so not calling trusts' end
    return {kind = 'trust', name = nxt}
end

-- What trusts are waiting for, for the page. Empty when they are off or none are picked.
function support.trust_note(s, p)
    if not p.trusts.on or #p.trusts.list == 0 then return '' end
    local missing, can = 0, 0
    for _, name in ipairs(p.trusts.list) do
        local state = support.trust_state(name, s)
        if state ~= 'here' then missing = missing + 1 end
        if state == 'ready' then can = can + 1 end
    end
    if missing == 0 then return 'Everyone is out.' end
    if not s.on then return 'Waiting: Auto is off. Turn it on to call them.' end
    if s.blocked then return 'Waiting: you are ' .. s.blocked .. '.' end
    if s.drawn then return "Waiting: you are fighting. The game doesn't allow calling trusts in combat." end
    if s.party.alliance then return "Waiting: trusts can't be called in an alliance." end
    if not s.party.leader then return 'Waiting: only the party leader can call trusts.' end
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
    if rule.food and not s.buffs[251] then return 'no food' end
end

-- Doom first, then the order they are listed in.
function support.medicine(s, p)
    if not p.medicine.on or s.no_items then return end
    local pick
    for _, r in ipairs(p.medicine.rules) do
        if r.on and (s.items[r.item] or 0) > 0 and ready(s, r.item) then
            local why = support.needs(r, s)
            if why and (why == 'Doom' or not pick and not s.buffs[INVISIBLE]) then
                pick = {kind = 'item', name = r.item, why = why, rule = r, again = why == 'Doom' or why:find('^[HM]P ') ~= nil}
                if why == 'Doom' then break end
            end
        end
    end
    return pick
end

------------------------------------------------------------------ holding back

-- What to hold back right now: {weaponskills = 'Doom', ...}
function support.holds(s, p)
    local held = {}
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

    local function ours(m) return s.party.ids[m.claim_id] end
    local function wanted(m, distance)
        local rank, never = support.listed(m, v.enemies)
        if never or distance > v.range or m.id == s.left or not ready(s, '#' .. m.id) or not ready(s, '#see' .. m.id) then return end
        if mode == 'assist' then return m.id == s.assist end
        if mode == 'party' then return ours(m) end
        return (m.claim_id == 0 or ours(m)) and (mode ~= 'list' or rank), rank
    end
    if t and wanted(t, s.distance) then return {kind = 'engage', name = t.name, mob = t} end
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
    if best then return {kind = 'target', name = best.name, mob = best} end
    if mode == 'list' then return nil, #v.enemies == 0 and 'Your enemy list is empty' or ('Nothing on your list within %g yalms'):format(v.range) end
    if mode == 'any' then return nil, ('No enemy within %g yalms'):format(v.range) end
end

------------------------------------------------------------------ where to stand

local function wrap(a) return (a + pi) % (2 * pi) - pi end
local SIDE = {front = 0, left = pi / 2, behind = pi, right = -pi / 2}
local LOOSE, TIGHT = math.rad(40), math.rad(15) -- start moving when this far off your side, stop when this close
local GIVE_UP, REST = 6, 15 -- seconds

-- m is remembered between calls. Returns {run = angle} or {turn = angle}, or nil to stand still, and a message worth logging.
-- Angles are the game's: 0 is east and they go clockwise.
function support.move(s, p, m)
    local v, t, me = p.move, s.target, s.me
    if not s.on or not s.engaged or s.blocked or s.hold or s.ctx.held.moving then m.why = nil return end
    if m.target ~= t.id then
        for k in pairs(m) do m[k] = nil end
        m.target = t.id
    end
    local dx, dy = t.x - me.x, t.y - me.y
    local toward = atan2(dy, dx)
    local gap = s.distance - s.body -- from its edge to yours
    if s.distance > math.max(20, v.range) + 5 then -- it got away
        m.why = nil return end

    local why, angle
    m.rest = m.rest or {} -- when to try each kind of move again
    local function may(kind) return s.now >= (m.rest[kind] or 0) end
    local slack = m.why == 'close' and 0.5 or 0
    if v.run and gap > v.far - slack and may('close') then
        why, angle = 'close', toward
    elseif v.run and v.near > 0 and may('back') and gap < v.near + (m.why == 'back' and 0.3 or 0) then
        why, angle = 'back', toward + pi
    elseif SIDE[v.side] and gap <= v.far + 0.5 and may('side') then
        local bearing = atan2(-dy, -dx) -- from the enemy to you
        local off = wrap(SIDE[v.side] - (bearing + (t.heading or 0)))
        if math.abs(off) > (m.why == 'side' and TIGHT or LOOSE) then
            -- Go around it in short hops, not through it, at the distance you started from.
            if m.why ~= 'side' then m.gap = math.max(v.near + 0.3, math.min(gap, v.far - 0.5)) end
            local hop = math.max(-0.5, math.min(0.5, off))
            local to, r = bearing + hop, (s.body + m.gap) / cos(hop)
            why, angle = 'side', atan2(t.y + r * sin(to) - me.y, t.x + r * cos(to) - me.x)
        end
    end

    if why ~= m.why then m.since, m.best = s.now, gap end
    m.why = why
    if why then
        -- Stop trying when it isn't working: a wall in the way, or an enemy that keeps turning to face you.
        if why == 'close' and gap < m.best - 0.3 then m.since, m.best = s.now, gap end
        if why == 'back' and gap > m.best + 0.3 then m.since, m.best = s.now, gap end
        if s.now - m.since > GIVE_UP then
            m.why, m.rest[why] = nil, s.now + REST
            return nil, why == 'side' and ("Can't stay " .. (v.side == 'behind' and 'behind it' or v.side == 'front' and 'in front of it' or 'on its ' .. v.side) .. ', trying again soon')
                or 'Something is in the way, trying again soon'
        end
        return {run = -angle, sideways = why ~= 'close'}
    end
    if v.face and not s.moving and s.now - (m.turned or 0) > 0.5 and math.abs(wrap(-toward - (me.heading or me.facing or 0))) > 0.35 then
        m.turned = s.now
        return {turn = wrap(-toward)}
    end
end

return support
