-- What happens in battle, from the game's action event: whether your spells and weaponskills worked, what others do, and the skillchains that makes.
-- landed.action(a) hears each one. It keeps what lib/snapshot.lua and the rest look at up to date, on the table they all share.
-- setup() gives what it needs from AutoPilot.lua. The profile changes, so that is asked for each time.
local res = require('resources')
local attack = require('lib/attack')
local chain = require('lib/chain')
local fisher = require('lib/fisher')
local magic = require('lib/magic')
local react = require('lib/react')
local snapshot = require('lib/snapshot')
local spells = require('lib/spells')
local status = require('lib/status')
local track = require('lib/track')
local landed = {}

-- shared: the table AutoPilot.lua describes where it makes it.
local given, shared, note, rest, rod, who, CASTS, spell_by_name, trust_by_name
function landed.setup(g)
    given, shared, note, rest, rod, who = g, g.shared, g.note, g.rest, g.rod, g.who
    CASTS, spell_by_name, trust_by_name = g.casts, g.spell_by_name, g.trust_by_name
    local diary = require('lib/diary')
    require('lib/history').setup({res = res, who = who, is_ability = diary.is_ability, outcome = diary.outcome})
    require('lib/fightbox').setup({res = res, outcome = diary.outcome})
end

local function set(list)
    local t = {}
    for _, v in ipairs(list) do t[v] = true end
    return t
end

local SC = {'Light', 'Darkness', 'Gravitation', 'Fragmentation', 'Distortion', 'Fusion', 'Compression', 'Liquefaction',
    'Induration', 'Reverberation', 'Transfixion', 'Scission', 'Detonation', 'Impaction'}
local SC_MESSAGE = {[767] = 'Radiance', [768] = 'Umbra', [769] = 'Radiance', [770] = 'Umbra'}
for i, name in ipairs(SC) do SC_MESSAGE[287 + i] = name; SC_MESSAGE[384 + i] = name end
local WS_LANDED = set({185, 187, 802})

local RAISE_WAIT = 120 -- seconds before raising the same person again
local AFTER_CAST = 2.6 -- seconds after a spell before the game takes the next one

local RESISTED, IMMUNOBREAK, IMMUNE, NOTHING = set({85, 284}), set({653, 654}), set({655, 656}), set({75, 283})
local BURSTED = set({252, 265, 268, 269, 271, 272, 274, 275, 650})
-- A debuff or a magic burst. A resisted debuff is tried again, unless this kind of enemy can't get it at all.
local function enemy_landed(a, c, now)
    local mine, hit = c.action, a.targets[1].actions and a.targets[1].actions[1] or {}
    local who, message = mine.who, hit.message
    if mine.burst then
        mine.burst.bursts, mine.burst.burst_at = mine.slot or (mine.burst.bursts or 0) + 1, now
        note(BURSTED[message] and ('Magic burst: %s%s'):format(c.name, mine.debuff and '' or ', ' .. (hit.param or 0)) or c.name .. ' did not burst')
    end
    if mine.charmed then -- lib/area.lua hears whether they fell asleep
        if RESISTED[message] or IMMUNE[message] or NOTHING[message] then
            note(who .. ' resisted ' .. c.name)
            rest(c.key, now, 2, 15)
        else shared.fails[c.key], shared.backoff[c.key] = nil, now + 2 end
        return
    end
    if mine.stops then
        if IMMUNE[message] then
            shared.immune[who] = shared.immune[who] or {}
            shared.immune[who][react.SPELL] = true
            note(who .. " can't be stunned, leaving it out")
        else note(RESISTED[message] and who .. ' resisted ' .. c.name or NOTHING[message] and c.name .. ' had no effect on ' .. who or 'Stunned ' .. who .. ', stopping ' .. mine.stops) end
        return
    end
    if mine.buff then -- it takes something from the enemy for you, like Absorb-STR. Not again right away, even if no buff shows
        if RESISTED[message] then rest(c.key, now, 5, 60)
        else shared.fails[c.key], shared.backoff[c.key] = nil, now + 60 end
        return
    end
    if not mine.debuff then return end
    local id = a.targets[1].id
    if IMMUNE[message] then
        shared.immune[who] = shared.immune[who] or {}
        shared.immune[who][mine.debuff] = true
        note(who .. ' is immune to ' .. mine.debuff .. ', leaving it out')
    elseif RESISTED[message] then rest(c.key, now, 5, 60)
    elseif IMMUNOBREAK[message] then shared.fails[c.key], shared.backoff[c.key] = nil, now + 1 -- it resists less now
    elseif NOTHING[message] then shared.backoff[c.key] = now + 60 -- something as good is already on
    else
        shared.fails[c.key], shared.backoff[c.key] = nil, now + 2
        status.heard(id, mine.gives, now + (CASTS[c.name].duration or 60))
    end
end

-- What your spell did to each target: learn how strong your cures are, and don't repeat what didn't help.
local function spell_landed(a, now, player)
    local c, mine = shared.casting, shared.casting.action
    shared.casting, shared.refused_casts = nil, 0
    if mine.cures then shared.fails[c.key] = nil end
    local skill = CASTS[c.name].skill
    if c.began and c.time >= (shared.speed[skill] and 2 or 1) then -- learn how fast you really cast with it. Short ones say less
        local took = math.max(0.2, math.min(1, (now - c.began) / c.time))
        shared.speed[skill] = shared.speed[skill] and (shared.speed[skill] + took) / 2 or took
    end
    if mine.role then
        local hit = a.targets[1].actions and a.targets[1].actions[1] or {}
        shared.fails[c.key] = nil
        if mine.dispel and NOTHING[hit.message] then -- nothing on it that can be taken off
            for b in pairs(status.of(a.targets[1].id, now)) do if magic.roles.takes_off(b) then status.message(a.targets[1].id, 206, b, now) end end
        end
        return magic.roles.landed(mine, c.name, now, shared.backoff, RESISTED[hit.message])
    end
    if mine.enemy then return enemy_landed(a, c, now) end
    local learned
    for _, t in ipairs(a.targets) do
        local hit = t.actions and t.actions[1] or {}
        local nothing = hit.message == status.NO_EFFECT
        if mine.raises then shared.fails[c.key], shared.backoff[c.key] = nil, now + RAISE_WAIT -- they still have to accept it
        elseif mine.cures then
            local amount, room = hit.param or 0, 0
            if mine.cures[t.id] and amount > 0 and not learned then
                learned = true
                for _, m in ipairs(snapshot.read_members(player, windower.ffxi.get_mob_by_target('me') or {}, {}, now)) do if m.id == t.id then room = m.missing end end
                magic.learn(shared.powers, magic.seen, c.name, amount / c.boost, room / c.boost, spells.cures[c.name] or spells.curagas[c.name] or magic.heal.normal(c.name))
            end
        elseif mine.buff then
            -- Give the game a moment to show it. No effect means something as good is already on.
            shared.backoff['buff:' .. t.id .. ':' .. mine.buff] = now + (nothing and 120 or 5)
        elseif mine.removes then
            if nothing then for _, b in ipairs(mine.removes) do status.message(t.id, 206, b, now) end end
            if t.id == a.targets[1].id then
                if status.REMOVED[hit.message] then shared.fails[c.key], shared.backoff[c.key] = nil, now + 2
                elseif mine.quick then shared.backoff[c.key] = now + 1 -- Doom: keep trying
                else rest(c.key, now, nothing and 10 or 4, 60) end
            end
        end
    end
end

-- The name of a weaponskill, or of what the game reports like one, such as Jump.
local function move_name(a)
    local x = require('lib/diary').is_ability(a) and res.job_abilities[a.param] or res.weapon_skills[a.param]
    return x and x.en or 'a weaponskill'
end

-- The game only says so when Treasure Hunter goes up: 603 from a hit, 608 from an ability. What your gear starts it at stays unknown.
local function hunted(a)
    for _, t in ipairs(a.targets or {}) do
        for _, hit in ipairs(t.actions or {}) do
            if hit.message == 603 or hit.message == 608 then shared.hunter[t.id] = hit.param end
            if hit.add_effect_message == 603 or hit.add_effect_message == 608 then shared.hunter[t.id] = hit.add_effect_param end
        end
    end
end

-- Somebody did something: you, your party, an enemy or anyone near.
function landed.action(a)
    local profile = given.profile()
    fisher.action(rod, a)
    hunted(a)
    local player = windower.ffxi.get_player()
    if not player or not a.targets or not a.targets[1] then return end
    require('lib/damagelog').seen(a, player, os.clock()) -- before overkill, which then counts this hit
    require('lib/partylog').seen(a, os.clock())
    require('lib/overkill').seen(a, player.id)
    require('lib/pact').seen(a, player.id)
    require('lib/skillup').seen(a, player.id)
    require('lib/yours').seen(a, player.id, os.clock())
    require('lib/history').seen(a, player.id, os.time(), os.clock())
    require('lib/aggro').seen(a, os.clock())
    track.action(a, os.clock(), res, who)
    require('lib/fightbox').seen(a, player.id, os.clock(), who)
    require('lib/heals').seen(a, who, require('lib/diary').outcome)
    require('lib/movelog').seen(a, {id = player.id, buffs = player.buffs, max_hp = player.vitals.max_hp}, os.clock(), who, function()
        local zone = res.zones[windower.ffxi.get_info().zone]
        return zone and zone.en or '', player.main_job .. '/' .. (player.sub_job or '')
    end)
    require('lib/area').seen(a, os.clock(), res, who)
    require('lib/sortie').seen(a, who)
    require('lib/bars').seen(a, os.clock(), res, who)
    require('lib/auras').action(a, os.clock(), who)
    if (a.category == 7 or a.category == 8) and profile and profile.react.on and a.actor_id ~= player.id then shared.last_tick = 0 end -- answer it right away
    local lasts = a.category == 4 and res.spells[a.param] and res.spells[a.param].duration
    if a.category == 4 or a.category == 3 or a.category == 11 or a.category == 1 or a.category == 6 or a.category == 14 or a.category == 5 then
        status.action(a, os.clock(), lasts)
        local sp = a.category == 4 and res.spells[a.param]
        for _, t in ipairs(sp and sp.status and a.targets or {}) do
            local hit = t.actions and t.actions[1]
            if hit then status.lingers(t.id, hit.message, sp.status, os.clock() + (lasts or 60)) end
        end
    end
    -- Someone else is raising them, or just did: don't waste yours.
    if a.actor_id ~= player.id and (a.category == 8 and a.param == 24931 or a.category == 4) then
        local t = a.targets[1]
        local id = a.category == 4 and a.param or t.actions and t.actions[1] and t.actions[1].param
        for _, name in ipairs(spells.raises) do
            if id == spell_by_name[name].id then
                local key = 'raise:' .. t.id
                shared.backoff[key] = math.max(shared.backoff[key] or 0, os.clock() + (a.category == 4 and RAISE_WAIT or 20))
            end
        end
    end
    local tried = magic.heal.tried
    track.healed(a, player, a.category == 4 and shared.casting and a.param == shared.casting.id or a.category ~= 4 and tried and res.job_abilities[a.param] and res.job_abilities[a.param].en == tried.name)
    if a.actor_id == player.id then
        local now = os.clock()
        if a.category == 8 and a.param == 24931 then -- started casting, by us or by you: stand still until it is done
            local hit = a.targets[1].actions and a.targets[1].actions[1]
            local sp = hit and res.spells[hit.param]
            if shared.casting and sp and sp.id == shared.casting.id then shared.casting.started, shared.casting.began = true, shared.casting.began or now end
            local slow = 1 -- Accession doubles the casting time
            for _, b in ipairs(player.buffs) do if b == 366 then slow = 2 end end
            local done = now + (sp and sp.cast_time or 3) * slow + 1
            shared.busy_until, shared.hold_until = math.max(shared.busy_until, done), math.max(shared.hold_until, done)
            shared.busy_text = 'Casting ' .. (sp and sp.en or 'a spell') .. (shared.casting and shared.casting.started and ' on ' .. shared.casting.reaches or '')
        elseif a.category == 8 and a.param == 28787 then
            shared.busy_until, shared.busy_text, shared.hold_until = now + AFTER_CAST, 'Casting was interrupted', now
            if shared.casting then
                note(shared.casting.name .. ' was interrupted')
                rest(shared.casting.key, now, 1, 10)
                shared.casting = nil
            elseif shared.attempt and trust_by_name[shared.attempt.name] then -- you moved or were hit. The game didn't refuse it, so no rest
                note(shared.attempt.name .. ' was interrupted')
                shared.attempt = nil
            end
        elseif a.category == 4 and shared.casting and a.param == shared.casting.id then
            local text = 'Casting ' .. shared.casting.name .. ' on ' .. shared.casting.reaches
            spell_landed(a, now, player)
            shared.busy_until, shared.busy_text, shared.hold_until = now + AFTER_CAST, text, now
        elseif a.category == 3 then
            shared.busy_until, shared.busy_text = os.clock() + 1.8, 'Using ' .. move_name(a)
        elseif a.category == 6 or a.category == 14 or a.category == 15 then
            local tried, ja = magic.heal.tried, res.job_abilities[a.param]
            local name, text = ja and ja.en or 'an ability', now < shared.busy_until and shared.busy_text or ''
            -- What we sent says more, like "Using Curing Waltz on Buddy" or "Pulling Test Crab with Provoke"
            if text:sub(-#name) ~= name and not text:find(name .. ' on ', 1, true) then shared.busy_text = 'Using ' .. name end
            shared.busy_until = now + 0.9
            local roll = a.category == 6 and ja and ja.type == 'CorsairRoll' and magic.roles.rolling(a.param, a.targets[1].actions and a.targets[1].actions[1] and a.targets[1].actions[1].param or 0, now)
            if roll then note(roll.total > 11 and roll.name .. ' went bust' or ('%s is at %d%s'):format(roll.name, roll.total, (roll.total == 11 or spells.rolls[roll.name].lucky == roll.total) and ', lucky' or '')) end
            if tried and ja and ja.en == tried.name then
                magic.heal.landed(a, tried, shared.powers, magic.heal.boost)
                magic.heal.tried = nil
            end
        elseif a.category == 4 then
            shared.busy_until, shared.busy_text = math.max(shared.busy_until, os.clock() + 2), 'Casting ' .. (res.spells[a.param] and res.spells[a.param].en or 'a spell')
            magic.roles.by_hand(res.spells[a.param], a.targets[1] and a.targets[1].id, now)
        end
    end
    if a.category ~= 3 and a.category ~= 4 and a.category ~= 11 and a.category ~= 13 then return end

    local target = a.targets[1]
    local hit = target.actions and target.actions[1]
    local mob = windower.ffxi.get_mob_by_id(target.id)
    if not hit or not mob or mob.spawn_type ~= 16 then return end

    local skill
    if WS_LANDED[hit.message] and (a.category == 3 or a.category == 11) then
        if a.param <= 256 then skill = res.weapon_skills[a.param] else skill = res.monster_abilities[a.param] end
    end
    if skill and a.category == 3 then require('lib/breaks').landed(target.id, skill.en, os.clock()) end
    local made = hit.has_add_effect and SC_MESSAGE[hit.add_effect_message]
    local props = skill and snapshot.properties(skill) or {}
    local actor = windower.ffxi.get_mob_by_id(a.actor_id)
    local entry = {name = skill and skill.en or 'Magic or ability', who = actor and actor.name or '?', result = made or nil}
    local old, now = shared.chains[target.id], os.clock()
    if old and now > old.close_at + 2 then old = nil end

    local mine = a.actor_id == player.id and a.category == 3 and skill
    if mine and profile then
        -- Move along your own chain when the weaponskill it was waiting for lands.
        local weapon, weapon_skill = snapshot.main_weapon()
        local a = snapshot.AEONIC[weapon]
        local used = {props = props, aeonic = a and a[1] == skill.en and a[2] or nil}
        local order = profile.chain.custom[weapon_skill] or {}
        if order[shared.custom_pos] == skill.en then shared.custom_pos = shared.custom_pos % #order + 1
        else shared.custom_pos = order[1] == skill.en and #order > 1 and 2 or 1 end
        -- Learn which links this game doesn't make, instead of trying them forever.
        if old and not old.closed and now > old.open_at + 0.3 and now < old.close_at - 0.5 then
            local expected, level, pair = chain.link_ws(old.props, used, old.step,
                {broken = shared.refused, aeonic_from = snapshot.aeonic_from(player, weapon)})
            if expected and made then
                -- false: it has worked, so it is never given up. A miss after that is bad timing, or somebody who came in between.
                if made == expected then shared.refusals[pair] = false
                elseif shared.refusals[pair] then shared.refusals[pair] = nil end
            elseif expected and shared.refusals[pair] == false then
                note(('No %s from %s this time (%s)'):format(chain.title(expected, level), skill.en, pair))
            elseif expected then
                shared.refusals[pair] = (shared.refusals[pair] or 0) + 1
                note(('No %s from %s (%s, game message %s)'):format(chain.title(expected, level), skill.en, pair, tostring(hit.has_add_effect and hit.add_effect_message or 'none')))
                if shared.refusals[pair] >= 2 then
                    shared.refused[pair] = true
                    note(pair .. ' never links here, so it will pick something else')
                end
            end
        end
    end

    local c
    if made then
        local step = (old and old.step or 1) + 1
        local predicted, level
        if old then predicted, level = chain.link(old.props, props) end
        local double = predicted == made and level == 4 -- nothing can follow a level 4
        c = {props = {made}, step = step, closed = double or hit.add_effect_message >= 767 or step >= chain.MAX_STEPS,
            history = old and old.history or {{name = '?', who = '?'}}}
        note(('Skillchain: %s, step %d by %s'):format(chain.title(made, double and 4), step, entry.who))
    elseif #props > 0 then
        local weapon = snapshot.main_weapon()
        local a = snapshot.AEONIC[weapon]
        if mine and a and a[1] == skill.en then props[#props + 1] = a[2] end
        c = {props = props, step = 1, history = {}}
    else
        return
    end
    c.history[#c.history + 1] = entry
    c.open_at = now + chain.OPEN_DELAY
    c.close_at = c.open_at + chain.window(c.step)
    c.made, c.burst_until = made or nil, now + attack.BURST_TIME
    shared.chains[target.id] = c
end

return landed
