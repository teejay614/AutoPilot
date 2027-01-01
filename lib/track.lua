-- What the overlay boxes show: the debuffs on an enemy with the time they have left, and the moves and spells enemies are starting.
-- It only remembers what goes by in battle. Nothing here decides what AutoPilot does.
-- res = Windower's resources. who(id) = {name, enemy, watch = show its moves, me, ours = you or your party}, or nil.
local status = require('lib/status')
local track = {colure = require('lib/colure')} -- your geomancy

-- Status effects worth showing, by the game's number.
track.NAMES = {
    [1] = 'Weakness', [2] = 'Sleep', [3] = 'Poison', [4] = 'Paralysis', [5] = 'Blindness', [6] = 'Silence', [7] = 'Petrification', [8] = 'Disease', [9] = 'Curse',
    [10] = 'Stun', [11] = 'Bind', [12] = 'Weight', [13] = 'Slow', [14] = 'Charm', [15] = 'Doom', [16] = 'Amnesia', [17] = 'Charm', [18] = 'Slow petrify',
    [19] = 'Sleep', [20] = 'Curse', [21] = 'Addle', [22] = 'Intimidated', [23] = 'Kaustra', [28] = 'Terror', [29] = 'Mute', [30] = 'Bane', [31] = 'Plague',
    [128] = 'Burn', [129] = 'Frost', [130] = 'Choke', [131] = 'Rasp', [132] = 'Shock', [133] = 'Drown', [134] = 'Dia', [135] = 'Bio',
    [136] = 'STR Down', [137] = 'DEX Down', [138] = 'VIT Down', [139] = 'AGI Down', [140] = 'INT Down', [141] = 'MND Down', [142] = 'CHR Down',
    [144] = 'Max HP Down', [145] = 'Max MP Down', [146] = 'Accuracy Down', [147] = 'Attack Down', [148] = 'Evasion Down', [149] = 'Defense Down',
    [156] = 'Flash', [167] = 'Magic Def. Down', [168] = 'Inhibit TP', [174] = 'Magic Acc. Down', [175] = 'Magic Atk. Down', [177] = 'Encumbrance',
    [186] = 'Helix', [189] = 'Max TP Down', [192] = 'Requiem', [193] = 'Lullaby', [194] = 'Elegy', [217] = 'Threnody', [223] = 'Nocturne',
    [404] = 'Magic Eva. Down', [473] = 'Muddle', [540] = 'Poison', [557] = 'Attack Down', [558] = 'Defense Down', [559] = 'Magic Atk. Down', [560] = 'Magic Def. Down',
    [561] = 'Accuracy Down', [562] = 'Evasion Down', [563] = 'Magic Acc. Down', [564] = 'Magic Eva. Down', [565] = 'Slow', [566] = 'Paralysis', [567] = 'Weight',
    [597] = 'Inundation', [630] = 'Taint', [631] = 'Haunt',
}
-- The ones that stop someone from acting, or kill them.
track.DANGER = {[2] = true, [6] = true, [7] = true, [10] = true, [14] = true, [15] = true, [16] = true, [17] = true, [18] = true, [19] = true, [28] = true, [29] = true, [193] = true}

local function set(list) local t = {} for _, v in ipairs(list) do t[v] = true end return t end
local DAMAGE = set({2, 252, 264, 265}) -- Dia, Bio and Helix only say how much damage they did
-- A debuff that didn't land, for the log. A complete resist means it is immune: lib/magic.lua stops casting that one on it.
local MISSED = {[85] = 'resisted', [284] = 'resisted', [653] = 'resisted', [654] = 'resisted', [655] = 'completely resisted', [656] = 'completely resisted',
    [75] = 'no effect', [283] = 'no effect'}
local DIED = set({6, 20, 97, 113, 406, 605, 646})
function track.died(message) return DIED[message] end -- for lib/area.lua
local STEPS = {[519] = {386, 'Quickstep'}, [520] = {391, 'Box Step'}, [521] = {396, 'Stutter Step'}, [591] = {448, 'Feather Step'}}
local BEGIN, STOPPED = 24931, 28787
local LINGER = 15     -- seconds to keep showing one of yours that should have worn off, in case it lasts longer
local FORGET = 180    -- seconds to keep one we know no time for
local AFTER = 2.5     -- seconds to keep showing a move that went off or was interrupted
local KEEP = 300      -- seconds to keep an enemy's last move in the box, if it doesn't start another
local MOST = 5        -- moves to show at once
local ELEMENTS = {[0] = 'Fire', 'Ice', 'Wind', 'Earth', 'Thunder', 'Water', 'Light', 'Dark'}

local STOPS = set({2, 7, 10, 19, 28, 193}) -- asleep, petrified, stunned or terrorized: whatever it was doing is over
local REMEMBER = 1000 -- moves to remember, to pick from on the page

local seen, known = {}, {} -- moves enemies have used, {who, name, spell, at = when, if it was since the addon was loaded}, the latest last. known[who and name] = that one
local last = {} -- last[id] = the latest move of that enemy, the same table as in moves, for the box
local foes, moves = {}, {} -- foes[id][buff] = {name, till, at, spell, mine, by = who cast it}, moves[id] = {who, name, spell, at, till, state, element, on}

-- For the debuff log: what happened to one, how long it had been on, and how long it was expected to last.
function track.log(event, id, buff, d, lasted) end -- AutoPilot.lua replaces this

function track.clear() foes, moves, last = {}, {}, {} track.colure.clear() end
function track.seen() return seen end
function track.learned(who, name, spell) end -- a new one. AutoPilot.lua replaces this to write it down

-- Remember that this enemy has this move. now is left out for ones from an earlier day.
function track.learn(who, name, spell, now)
    local key = who .. '\n' .. name
    local m = known[key]
    if m then
        if now then m.at = now end
        return
    end
    if #seen >= REMEMBER then known[seen[1].who .. '\n' .. seen[1].name] = nil table.remove(seen, 1) end
    m = {who = who, name = name, spell = spell, at = now}
    seen[#seen + 1], known[key] = m, m
    if now then track.learned(who, name, spell) end
end

-- The moves to pick from: enemies in near = {[name] = true} and the ones used lately first, then the rest. At most most.
function track.pick(near, most)
    local out = {}
    for i, m in ipairs(seen) do out[i] = {m = m, i = i, near = near[m.who] and 1 or 0, at = m.at or 0} end
    table.sort(out, function(a, b)
        if a.near ~= b.near then return a.near > b.near end
        if a.at ~= b.at then return a.at > b.at end
        return a.i > b.i
    end)
    for i = #out, 1, -1 do out[i] = i <= most and out[i].m or nil end
    return out
end
function track.forget(id, now)
    for buff, d in pairs(foes[id] or {}) do if now then track.log('died', id, buff, d, now - d.at) end end
    foes[id], moves[id], last[id] = nil, nil, nil
end

local function listed(t, v)
    for _, x in ipairs(t or {}) do if x == v then return true end end
    return false
end

-- Past its time, so it isn't shown any more. The game only says when your own wear off, so one of someone else's goes when its time is up.
local function gone(d, now) return d.till and now > d.till + (d.mine and LINGER or 0) or not d.till and now > d.at + FORGET end

local function finish(id, state, now)
    local m = moves[id]
    if m and not m.state then m.state, m.till = state, now + AFTER end
end

-- A stronger one stays, and a weaker one is replaced, like Dia II and Bio II.
local function put(res, id, buff, name, now, lasts, spell, actor)
    local on = foes[id] or {}
    foes[id] = on
    if spell then
        for b, old in pairs(on) do
            if old.spell and res.spells[old.spell] and listed(res.spells[old.spell].overwrites, spell) and now < (old.till or 0) then return end
        end
        for b, old in pairs(on) do
            if old.spell and listed(res.spells[spell].overwrites, old.spell) then track.log('replaced', id, b, old, now - old.at) on[b] = nil end
        end
    end
    if on[buff] then track.log('cast again', id, buff, on[buff], now - on[buff].at) end
    on[buff] = {name = name, at = now, till = lasts and now + lasts or nil, spell = spell, mine = actor and actor.me, by = actor and actor.name}
    track.log('landed', id, buff, on[buff])
    if STOPS[buff] then finish(id, 'stopped', now) end
end

local function starts(a, now, res, actor, who)
    local t = a.targets[1]
    local hit = t.actions and t.actions[1] or {}
    if a.param == STOPPED or hit.message == 0 then return finish(a.actor_id, 'stopped', now) end
    if a.param ~= BEGIN or not actor.watch then return end
    local casts = a.category == 8
    local it = casts and res.spells[hit.param] or not casts and (res.monster_abilities[hit.param] or res.weapon_skills[hit.param])
    if not it or not it.en or it.en:lower():sub(1, 4) == 'auto' or it.en:sub(1, 1) == '.' then return end
    track.learn(actor.name, it.en, casts, now)
    local on = t.id ~= a.actor_id and who(t.id) or nil
    moves[a.actor_id] = {id = a.actor_id, who = actor.name, name = it.en, spell = casts, at = now, till = now + (casts and (it.cast_time or 4) + 4 or 12), lands = casts and it.cast_time and now + it.cast_time or nil,
        element = casts and ELEMENTS[it.element] or nil, on = on and (on.me and 'you' or on.name) or nil, me = on and on.me}
    last[a.actor_id] = moves[a.actor_id]
end

-- What this enemy is doing, or just did: its line in moves. For lib/movelog.lua
function track.doing(id) return moves[id] end

-- One action in battle, as Windower's action event gives it.
function track.action(a, now, res, who)
    local actor = who(a.actor_id)
    if not actor or not a.targets or not a.targets[1] then return end
    if actor.enemy then
        if a.category == 7 or a.category == 8 then return starts(a, now, res, actor, who) end
        if a.category == 11 or a.category == 3 or a.category == 4 then finish(a.actor_id, 'done', now) end
        return
    end
    local cat = a.category
    if cat ~= 1 and cat ~= 2 and cat ~= 3 and cat ~= 4 and cat ~= 6 and cat ~= 11 and cat ~= 13 and cat ~= 14 then return end
    local spell = cat == 4 and res.spells[a.param] or nil
    if spell and spell.type == 'Geomancy' and actor.me then track.colure.landed(spell, a.targets[1].id, who(a.targets[1].id), now) end
    local ability = (cat == 6 or cat == 14) and res.job_abilities[a.param] or nil
    for _, t in ipairs(a.targets) do
        local target = who(t.id)
        for _, hit in ipairs(target and target.enemy and t.actions or {}) do
            if status.woke(hit.message, hit.param) and foes[t.id] then -- it is awake again
                for _, b in ipairs(status.SLEEP) do
                    local d = foes[t.id][b]
                    if d then track.log('woken', t.id, b, d, now - d.at) foes[t.id][b] = nil end
                end
            end
            local missed = spell and spell.status and MISSED[hit.message]
            if missed then track.log(missed, t.id, spell.status, {name = spell.en, spell = spell.id, at = now, mine = actor.me, by = actor.name}) end
            local step = STEPS[hit.message]
            if step then -- a minute, and half a minute more for each one after it, up to two
                local old = foes[t.id] and foes[t.id][step[1]]
                local left = old and old.till and math.max(0, old.till - now) or 0
                put(res, t.id, step[1], step[2] .. ' ' .. (hit.param or ''), now, left > 0 and math.min(120, left + 30) or 60, nil, actor)
            elseif spell and DAMAGE[hit.message] and track.NAMES[spell.status] then
                put(res, t.id, spell.status, spell.en, now, spell.duration, spell.id, actor)
            elseif status.gains(hit.message) and track.NAMES[hit.param] then
                local same = spell and spell.status == hit.param
                put(res, t.id, hit.param, same and spell.en or track.NAMES[hit.param], now, spell and spell.duration or ability and ability.duration, same and spell.id or nil, actor)
            end
            if hit.has_add_effect and status.extra(hit.add_effect_message) and track.NAMES[hit.add_effect_param] then
                put(res, t.id, hit.add_effect_param, track.NAMES[hit.add_effect_param], now, nil, nil, actor)
            end
        end
    end
end

-- One line of a battle message: it died, or an effect came or went.
function track.message(id, message, param, now, res, who)
    if DIED[message] then return track.forget(id, now) end
    if status.loses(message) then
        if foes[id] then
            for _, s in pairs(STEPS) do if param > s[1] and param <= s[1] + 4 then param = s[1] end end -- its number goes up with each step
            local d = foes[id][param]
            if d then track.log('wore off', id, param, d, now - d.at) end
            foes[id][param] = nil
        end
    elseif status.gains(message) and track.NAMES[param] then
        local t = who(id)
        local old = foes[id] and foes[id][param]
        if t and t.enemy and (not old or gone(old, now)) then put(res, id, param, track.NAMES[param], now) end
    end
end

-- Lets go of someone else's debuffs whose time is up, as the game won't say they wore off. Yours are kept until it does.
function track.sweep(now)
    for id, on in pairs(foes) do
        for buff, d in pairs(on) do
            if not d.mine and gone(d, now) then track.log('ran out', id, buff, d, now - d.at) on[buff] = nil end
        end
    end
end

-- The debuffs on this enemy, the one that wears off first at the top: {name, left = seconds or nil, mine, by = who cast it, if we saw}.
-- left is only a guess for one that isn't yours: from how long the spell lasts, not from the game.
function track.foe(id, now)
    local out = {}
    for buff, d in pairs(foes[id] or {}) do
        if gone(d, now) then -- don't show it. One of yours is kept until we hear it wore off, for the log
        else out[#out + 1] = {name = d.name, left = d.till and math.max(0, d.till - now) or nil, mine = d.mine, by = d.by} end
    end
    table.sort(out, function(a, b)
        local x, y = a.left or 1e6, b.left or 1e6
        if x ~= y then return x < y end
        return a.name < b.name
    end)
    return out
end

-- What enemies are doing right now, newest first: {who, name, spell, state = nil, 'done' or 'stopped', left, element, on, me}
function track.moves(now)
    local out = {}
    for id, m in pairs(moves) do
        if now > m.till then moves[id] = nil
        else
            m.left = m.lands and not m.state and m.lands > now and m.lands - now or nil
            out[#out + 1] = m
        end
    end
    table.sort(out, function(a, b) if a.at ~= b.at then return a.at > b.at end return a.who < b.who end)
    for i = #out, MOST + 1, -1 do out[i] = nil end
    return out
end

-- For the box: the last move of each enemy, which stays until it starts another or dies. What is going on now comes first, then the newest.
-- {who, name, spell, state, element, on, me, left, over = it isn't doing it any more}
function track.box(now)
    track.moves(now) -- lets go of the ones that are over, and works out the time left
    local out = {}
    for id, m in pairs(last) do
        if now - m.at > KEEP then last[id] = nil
        else
            local over = m.state ~= nil or moves[id] ~= m
            out[#out + 1] = {who = m.who, name = m.name, spell = m.spell, state = m.state, element = m.element, on = m.on, me = m.me, at = m.at, left = not over and m.left or nil, over = over}
        end
    end
    table.sort(out, function(a, b)
        if a.over ~= b.over then return b.over end
        if a.at ~= b.at then return a.at > b.at end
        return a.who < b.who
    end)
    for i = #out, MOST + 1, -1 do out[i] = nil end
    return out
end

-- The debuffs in a list of effects, the dangerous ones first: {name, danger, cure = you can remove it, aura = it comes from an aura}
-- from_aura(buff) says if it does.
function track.party(effects, cures, from_aura)
    local out, seen = {}, {}
    for buff in pairs(effects) do
        local name = track.NAMES[buff]
        if name then
            local e = seen[name]
            if not e then
                e = {name = name}
                seen[name], out[#out + 1] = e, e
            end
            e.danger, e.cure = e.danger or track.DANGER[buff], e.cure or cures[buff] -- some have two numbers, like Slow
            e.aura = e.aura or from_aura and from_aura(buff)
        end
    end
    table.sort(out, function(a, b)
        if (a.danger or false) ~= (b.danger or false) then return a.danger or false end
        if (a.cure or false) ~= (b.cure or false) then return a.cure or false end
        return a.name < b.name
    end)
    return out
end

-- Who in your party has debuffs: {{name, effects = from track.party}}. s = the snapshot, waltz = whether Healing Waltz may remove them.
function track.ills(s, waltz)
    local auras, cures, out = require('lib/auras'), {}, {}
    waltz = waltz and s.waltzes and s.waltzes['Healing Waltz']
    for _, r in ipairs(require('lib/spells').removals) do
        for _, b in ipairs(s.spells[r.spell] and r.status or waltz and r.waltz or {}) do cures[b] = true end
    end
    for _, m in ipairs(s.members) do
        if not m.ally and m.hpp > 0 then
            local effects = track.party(m.status, cures, function(b) return auras.has(m.id, b, s.now) end)
            if effects[1] then out[#out + 1] = {name = m.me and 'You' or m.name, effects = effects} end
        end
    end
    return out
end

return track
