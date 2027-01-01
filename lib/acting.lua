-- Doing what was decided: types the command, casts the spell, aims at the enemy. Then it checks whether that worked, and waits before trying again.
-- setup() gives what it needs from AutoPilot.lua. The profile changes, so that is asked for each time.
local packets = require('packets')
local magic = require('lib/magic')
local spells = require('lib/spells')
local support = require('lib/support')
local yours = require('lib/yours')
local acting = {}

-- shared: the table AutoPilot.lua describes where it makes it. pulling too.
local given, shared, note, pulling, CASTS, ja_by_name, trust_by_name
function acting.setup(g)
    given, shared, note, pulling = g, g.shared, g.note, g.pulling
    CASTS, ja_by_name, trust_by_name = g.casts, g.ja_by_name, g.trust_by_name
end

function acting.stop_running()
    if shared.running then
        windower.ffxi.run(false)
        shared.running = false
    end
end

local START_TIME = 2 -- seconds for the game to accept a spell, lag and gear swaps included

local asked = {}    -- the enemies it sent an attack for, by id: {id, name, at, last, tries, why}
local FORGET = 60   -- seconds after which earlier tries say nothing about this one

-- Forget what went wrong with an enemy that died: the next one that appears there gets its number.
function acting.died(id)
    for _, what in ipairs({'#', '#see', '#pull'}) do
        local key = what .. id
        shared.fails[key], shared.backoff[key] = nil, nil
    end
    -- A pull that killed it still worked, and check_attempt sends you back to camp for that.
    if shared.attempt and shared.attempt.attack and shared.attempt.attack.id == id then shared.attempt = nil end
    asked[id] = nil
end

-- You are fighting what you attacked: the refused tries are over. check_attempt may be too late to see that,
-- when you use something else first or the enemy is dead within 2 seconds.
local function attack_worked(s)
    local x = s.engaged and s.target and asked[s.target.id]
    if not x then return end
    asked[x.id] = nil
    if shared.attempt and shared.attempt.attack == x then shared.attempt = nil end
    shared.fails['#' .. x.id], shared.backoff['#' .. x.id] = nil, nil
    if x.tries > 1 and s.now - x.last <= FORGET then require('lib/diary').late(x.name, x.tries, s.now - x.at, x.why) end
end

-- Wait before trying the same spell on the same person again, longer each time.
function acting.rest(key, now, first, most)
    shared.fails[key] = (shared.fails[key] or 0) + 1
    shared.backoff[key] = now + math.min(most, first * shared.fails[key])
end

-- A spell that never started was refused: out of sight, too far, or not allowed here.
function acting.check_cast(now)
    if not shared.casting then return end
    if not shared.casting.started and now - shared.casting.at > START_TIME then
        local cure = shared.casting.action.cures
        if cure then acting.rest(shared.casting.key, now, 1, 6) else acting.rest(shared.casting.key, now, 3, 60) end -- somebody else who is hurt goes first
        shared.refused_casts = shared.refused_casts + 1
        if shared.casting.action.charmed then -- only about this person, so the rest goes on
        elseif shared.casting.action.enemy then shared.backoff['#enemy'] = now + math.min(30, 2 * shared.refused_casts) -- cures can go on
        elseif shared.refused_casts > 1 then -- probably not about this person
            shared.backoff['#magic'] = now + math.min(30, 3 * shared.refused_casts)
            if cure and shared.refused_casts > 3 then shared.backoff['#cure'] = now + math.min(6, shared.refused_casts - 2) end -- never long: people die
        end
        if shared.fails[shared.casting.key] == 1 then note(('The game refused %s on %s'):format(shared.casting.name, shared.casting.action.who)) end
        shared.casting = nil
    elseif shared.casting.started and now - shared.casting.at > shared.casting.time + START_TIME + 3 then
        acting.rest(shared.casting.key, now, 3, 60)
        shared.casting = nil
    end
end

-- The game says why your spell didn't start. Nothing is wrong with the spell or the person, so go again right away.
local HELD = {[29] = 'You were paralyzed', [84] = 'You were paralyzed', [106] = 'You were intimidated'}
function acting.cast_held(message, now)
    if not shared.casting or shared.casting.started or not HELD[message] then return end
    note(('%s, %s did not go off'):format(HELD[message], shared.casting.name))
    shared.busy_until, shared.busy_text, shared.hold_until = now + 1, HELD[message], now
    shared.casting = nil
end

-- Who a spell reaches: one person, or your party.
local function reaches(action, buffs)
    local name = action.name
    if name:match('^Curaga') or name:match('^Protectra') or name:match('^Shellra') or name:match('^Bar%a+ra$') or name:match('^Boost%-') or name == 'Auspice' then return 'your party' end
    if buffs[366] and spells.accession[name] then return 'your party' end
    return action.who
end

-- Does what lib/brain.lua decided. s: what lib/snapshot.lua saw.
function acting.act(action, s)
    local profile = given.profile()
    if action.stops then -- it needs you to see the enemy
        acting.stop_running()
        for _, m in ipairs(s.acting) do if m.who == action.who and m.name == action.stops then windower.ffxi.turn(-math.atan2(m.y - s.me.y, m.x - s.me.x)) break end end
    end
    if action.kind == 'yours' then return yours.send(s.now) end -- what you pressed by hand
    if shared.turn then shared.turn.cured = true end -- a cure went before it
    if action.kind == 'ws' then
        shared.ws_try = {name = action.name, id = s.target.id, tp = s.tp, at = s.now}
        -- A weaponskill needs you to see the enemy, so stop going around it and turn back first.
        if shared.running or profile.move.face or profile.move.run then
            acting.stop_running()
            shared.hold_until = s.now + 1
            windower.ffxi.turn(-math.atan2(s.target.y - s.me.y, s.target.x - s.me.x))
        end
        windower.chat.input('/ws "' .. action.name .. '" <t>')
        shared.busy_until, shared.busy_text = s.now + 3, 'Using ' .. action.name
        if action.stops then return note(action.name .. ' (to stop ' .. action.stops .. ')') end
        local n, mine = s.ctx.path[1], s.ctx.custom
        if mine then shared.custom_pos = mine.pos end
        local step = mine and mine.pos or s.ctx.live and s.ctx.live.step + 1 or 1
        note(action.name .. ((n.result or mine) and ('  (step ' .. step .. (n.result and ', ' .. n.result or '') .. ')') or ''))
    elseif action.kind == 'trust' then
        local wait = trust_by_name[action.name].cast_time + 3
        windower.chat.input('/ma "' .. action.name .. '" <me>')
        shared.busy_until, shared.busy_text, shared.hold_until = s.now + wait, 'Calling ' .. action.name, s.now + wait
        shared.attempt = {name = action.name, at = s.now, wait = wait - 0.2, trust = true, worked = function(x)
            local state = support.trust_state(action.name, x)
            return state == 'here' or state:sub(1, 8) == 'ready in'
        end}
        note('Called ' .. action.name)
    elseif action.kind == 'spell' then
        local sp = CASTS[action.name]
        windower.chat.input((sp.prefix and sp.prefix ~= '/magic' and sp.prefix or '/ma') .. ' "' .. action.name .. '" ' .. action.target)
        -- The game says when it starts casting. Until then, give it a moment.
        shared.casting = {name = action.name, id = sp.id, key = action.key, at = s.now, action = action, reaches = reaches(action, s.buffs), boost = s.buffs[78] and sp.type ~= 'BlueMagic' and 2 or 1, time = sp.cast_time * (s.buffs[366] and 2 or 1)}
        shared.busy_until, shared.busy_text, shared.hold_until = s.now + START_TIME + 0.2, ('Casting %s on %s'):format(action.name, shared.casting.reaches), s.now + START_TIME
        note(('%s on %s (%s)'):format(action.name, shared.casting.reaches, action.why))
    elseif action.kind == 'waltz' then
        windower.chat.input('/ja "' .. action.name .. '" ' .. action.target)
        shared.busy_until, shared.busy_text = s.now + 1.2, ('Using %s on %s'):format(action.name, action.who)
        magic.heal.tried, magic.heal.boost = action, s.buffs[582] and 2 or 1
        shared.attempt = {name = action.name, key = action.key, waltz = action, at = s.now, worked = function(x)
            local w = x.waltzes[action.name]
            if not w or w.recast <= 0 then return false end
            if action.had then magic.heal.cleansed(action, x.now) end
            if action.removes then shared.backoff[action.key] = x.now + 3 end -- give the game a moment to show they are awake
            return true
        end}
        note(('%s on %s (%s)'):format(action.name, action.who, action.why))
    elseif action.kind == 'item' then
        local had = s.items[action.name]
        windower.chat.input('/item "' .. action.name .. '" <me>')
        shared.busy_until, shared.busy_text, shared.hold_until = s.now + 3.5, 'Using ' .. action.name, s.now + 2.5
        shared.attempt = {name = action.name, at = s.now, wait = 3.3, worked = function(x)
            -- Used up but didn't help: wait longer each time, so one bad rule can't empty your bag.
            -- Doom, HP and MP can fairly take several.
            return (x.items[action.name] or 0) < had and (action.again or not support.needs(action.rule, x))
        end}
        note(action.name .. ' (' .. action.why .. ')')
    elseif action.kind == 'target' then
        local m = windower.ffxi.get_mob_by_id(action.mob.id) -- the list is up to half a second old, so it may have just died, or somebody else claimed it
        if not m or not m.valid_target or m.hpp == 0 or m.claim_id ~= action.mob.claim_id and m.claim_id ~= 0 and not s.party.ids[m.claim_id] then
            shared.looked_at = 0
            return
        end
        -- Only moves your own cursor, like pressing Tab.
        packets.inject(packets.new('incoming', 0x058, {['Player'] = s.player.id, ['Target'] = action.mob.id, ['Player Index'] = s.player.index}))
        shared.busy_until, shared.busy_text = s.now + 0.6, 'Targeting ' .. action.name
        shared.attempt = {name = '#see' .. action.mob.id, at = s.now, wait = 0.5, worked = function(x) return x.target and x.target.id == action.mob.id end}
    elseif action.kind == 'approach' then
        if not pulling.to or pulling.to.id ~= action.mob.id then
            pulling.to = {id = action.mob.id, yalms = action.yalms}
            shared.homeward = nil -- the next enemy comes before going back
            note(action.text)
        end
        pulling.to.yalms = pulling.to.closer or action.yalms
    elseif action.kind == 'pull' then
        local x = pulling.moves[action.name]
        -- An ability works while you run. After one that did nothing it keeps going closer, and tries again on the way.
        local on_the_run = x.kind == 'ja' and pulling.to and pulling.to.id == action.mob.id and pulling.to.closer
        if not on_the_run then
            acting.stop_running()
            pulling.to = nil
        end
        local wait = x.kind == 'spell' and x.sp.cast_time + 1.5 or x.kind == 'ra' and 4 or 1.5
        if x.kind == 'ra' then windower.chat.input('/ra <t>')
        else windower.chat.input((x.kind == 'spell' and '/ma' or '/ja') .. ' "' .. action.name .. '" <t>') end
        shared.busy_until, shared.busy_text, shared.hold_until = s.now + wait, action.text, on_the_run and shared.hold_until or s.now + wait
        local id = action.mob.id
        pulling.pulled = {id = id, at = s.now + wait} -- until we know, so it doesn't run in and attack
        shared.attempt = {name = '#pull' .. id, at = s.now, wait = wait, pull = {id = id, kind = x.kind, name = action.name, enemy = action.mob.name, far = s.distance}, worked = function(y)
            local m = windower.ffxi.get_mob_by_id(id)
            local ok = m and y.party.ids[m.claim_id]
            if ok then pulling.to = nil end -- it comes to you now
            if ok and y.camp and given.profile().move.camp_back then shared.homeward = {}
            elseif not ok then pulling.pulled = nil end
            return ok
        end}
        note(action.text)
    elseif action.kind == 'engage' then
        -- One order with the enemy's id, as Silmaril sends it: no waiting for your cursor to get there first.
        local m = windower.ffxi.get_mob_by_id(action.mob.id) -- the list is up to half a second old
        if not m or not m.valid_target or m.hpp == 0 or m.claim_id ~= 0 and m.claim_id ~= action.mob.claim_id and not s.party.ids[m.claim_id] then
            shared.looked_at = 0
            return
        end
        if not s.target or s.target.id ~= m.id then -- your cursor goes there too, so it can run in at once
            packets.inject(packets.new('incoming', 0x058, {['Player'] = s.player.id, ['Target'] = m.id, ['Player Index'] = s.player.index}))
        end
        packets.inject(packets.new('outgoing', 0x01A, {['Target'] = m.id, ['Target Index'] = m.index, ['Category'] = 2}))
        shared.busy_until, shared.busy_text = s.now + 2, 'Attacking ' .. action.name
        pulling.engaging = {id = m.id, at = s.now}
        local x = asked[m.id]
        if not x or s.now - x.last > FORGET then x = {id = m.id, name = action.name, at = s.now, tries = 0} end
        x.tries, x.last, asked[m.id] = x.tries + 1, s.now, x
        shared.attempt = {name = '#' .. action.mob.id, at = s.now, wait = 1.9, attack = x, worked = function(x) return x.engaged end}
        note('Attacking ' .. action.name)
    else
        local how = ja_by_name[action.name] and ja_by_name[action.name].prefix == '/pet' and '/pet' or '/ja' -- pet commands and maneuvers
        windower.chat.input(how .. ' "' .. action.name .. '" ' .. (action.target or action.enemy and '<t>' or '<me>'))
        shared.busy_until, shared.busy_text = s.now + 1.2, action.text or 'Using ' .. action.name
        shared.attempt = {name = action.name, at = s.now, on_the_way = action.on_the_way}
        if action.on_the_way and action.on_the_way ~= shared.ran_to then -- another enemy: what went wrong with the last one says nothing
            shared.ran_to, shared.fails[action.name] = action.on_the_way, nil
        end
        if action.helper then -- it worked if its effect shows up. Stratagems share a timer, so that says nothing
            shared.attempt.wait, shared.busy_until = 1.7, s.now + 1.8
            shared.attempt.worked = function(x) return x.buffs[action.buff] or action.name ~= 'Addendum: White' and action.name ~= 'Accession' and (x.recast[action.name] or 0) > 0 end
        end
        note((action.text or action.name) .. (action.stops and ' (to stop ' .. action.stops .. ')' or ''))
    end
end

local SOON_TRIES = 3   -- "Unable to cast spells at this time" this often before one fight, and it counts as refused
local SOON_REST = 2    -- seconds until it calls again after that
local FULL_REST, FULL_MOST = 30, 180 -- while the game says you have the most trusts: longer after each time, as every try holds up a fight

-- The game refused a trust for something that passes by itself. That says nothing about the trust or the area, so neither counts as refused.
-- Too soon after a fight: the next fight waits while it calls again. No place yet: it fights on, and tries between fights.
local function trust_passes(n, now, passes)
    if not passes then return false end
    if passes == 'soon' then
        shared.trust_soon = shared.trust_soon + 1
        if shared.trust_soon > SOON_TRIES then return false end
    end
    if passes == 'full' then shared.trust_full = shared.trust_full + 1 end
    shared.trust_fails = passes == 'full' and support.TRUST_TRIES or 0
    local till = now + (passes == 'full' and math.min(FULL_MOST, FULL_REST * shared.trust_full) or SOON_REST)
    shared.backoff[n], shared.backoff['#trust'] = till, till
    return true
end

-- If an ability never went on recast, the game refused it. Wait longer each time before retrying.
-- Trusts, items and attacking bring their own check in attempt.worked.
function acting.check_attempt(s)
    attack_worked(s)
    if s.fighting then shared.trust_soon = 0 end
    if not shared.attempt or s.now - shared.attempt.at < (shared.attempt.wait or 1) then return end
    local n = shared.attempt.name
    local worked
    if shared.attempt.worked then worked = shared.attempt.worked(s) else worked = (s.recast[n] or 0) > 0 end
    if worked then
        shared.fails[n] = nil
        if shared.attempt.key then shared.fails[shared.attempt.key] = nil end
        if shared.attempt.waltz then magic.heal.reached(shared.attempt.waltz) end
        if trust_by_name[n] then shared.trust_fails, shared.trust_full = 0, 0 require('lib/trustwhy').came(n) end
    elseif shared.attempt.waltz and magic.heal.refuse(shared.attempt.waltz, s.now, shared.attempt.told) then -- left out until they come closer
        note(("%s can't reach %s, waiting for them to come closer"):format(n, shared.attempt.waltz.who))
    elseif trust_by_name[n] and trust_passes(n, s.now, require('lib/trustwhy').passes(shared.attempt.why or '')) then
        local why, new = require('lib/trustwhy').refused(shared.attempt)
        if new then
            require('lib/diary').no_trust(n, why)
            note(('Couldn\'t call %s: %s'):format(n, why))
        end
        s.backoff = shared.backoff
    elseif shared.attempt.key then acting.rest(shared.attempt.key, s.now, 2, 10) -- a waltz: somebody else goes first
    else
        shared.fails[n] = (shared.fails[n] or 0) + 1
        if shared.attempt.pull then
            pulling.why = {id = shared.attempt.pull.id, text = support.pull_failed(shared.attempt.pull)}
            note(pulling.why.text)
            if shared.attempt.pull.kind == 'ja' and not (pulling.to and pulling.to.id == shared.attempt.pull.id) then
                pulling.to = {id = shared.attempt.pull.id, yalms = support.PULL_CLOSER, closer = support.PULL_CLOSER}
            end
            require('lib/logbook').write(1, 'pull', pulling.why.text)
        end
        -- Attacking or pulling may just have been too soon. The game can ignore both for some seconds after an enemy appears.
        local seeing = n:sub(1, 4) == '#see'
        local quick = (shared.attempt.pull or shared.attempt.attack) and support.PULL_TRIES - 1 or seeing and support.SEE_TRIES - 1 or n:sub(1, 1) == '#' and 1 or 0
        if shared.attempt.on_the_way and (s.in_range or shared.fails[n] < support.PULL_TRIES) then -- you are closer now, so go again right away
            shared.backoff[n] = nil
            if s.in_range then shared.fails[n] = nil end
        elseif shared.attempt.on_the_way then shared.fails[n], shared.backoff[n] = nil, s.now + 5
        elseif seeing and shared.fails[n] <= quick then shared.backoff[n] = nil -- no rest, or it would go to an enemy further away meanwhile
        else shared.backoff[n] = s.now + (shared.fails[n] <= quick and 0.5 or math.min(60, 5 * (shared.fails[n] - math.max(0, quick - 1)))) end
        if trust_by_name[n] then -- probably not allowed here, so give the others a rest too
            shared.trust_fails = shared.trust_fails + 1
            shared.backoff['#trust'] = s.now + math.min(60, 5 * shared.trust_fails)
            local why, new = require('lib/trustwhy').refused(shared.attempt)
            if new then require('lib/diary').no_trust(n, why) end
            if new or shared.trust_fails == 1 then note(('Couldn\'t call %s: %s'):format(n, why)) end
        end
        s.backoff = shared.backoff
    end
    shared.attempt = nil
end

return acting
