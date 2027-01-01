-- Decides the next action. Plain Lua: takes a snapshot of the game, returns what to do and why.
local chain = require('lib/chain')
local support = require('lib/support')
local magic = require('lib/magic')
local attack = require('lib/attack')
local heal = require('lib/heal')
local react = require('lib/react')
local roles = require('lib/roles')
local area = require('lib/area')
local finish = require('lib/finish')
local breaks = require('lib/breaks')
local closing = require('lib/closing')
local sortie = require('lib/sortie')
local brain = {}

local JA_TIME = 1.2        -- seconds one job ability costs
local CLOSE_MARGIN = 1.6   -- a weaponskill takes over a second to land, so don't start one this close to the end

local WHILE_BLOCKED = {medicine = true, food = true, cures = true, curaga = true, topup = true, cura = true, blue = true, removal = true, removal_high = true, removal_low = true, raise = true, buffs = true, buffs_high = true, buffs_low = true, burst = true, debuffs = true, debuffs_high = true, debuffs_low = true, songs = true, geo = true, dispel = true}

local function find(list, name)
    for _, ws in ipairs(list) do if ws.name == name then return ws end end
end

local BEHIND, HIDE = {['Sneak Attack'] = true}, 76 -- only from behind, unless its own setting says otherwise. Hiding works from any side

local SPARE = 1      -- yalms to stay inside an ability's reach, as you both move
local FAR = 14       -- yalms: with at least this reach, like Provoke, it is worth keeping your buffs until it is used
local ONLY_CLOSE = {['Mijin Gakure'] = true} -- it reaches far, but you only get one

-- Whether an ability gets to the enemy from here. Next to it they all do. Once you attacked it, one with a longer reach does so on the way there too.
local function in_reach(a, s, p)
    if not a.enemy or s.in_range or a.name == 'Deploy' then return true end
    local yalms = s.engaged and s.target and not ONLY_CLOSE[a.name] and s.reaches[a.name]
    return yalms and s.distance - (s.target.model_size or 0) <= yalms - SPARE and support.may_reach(s, p, s.target)
end

-- Why an ability is or isn't usable right now: returns usable, text.
function brain.ability_state(a, s, p, ctx)
    if not a.on or p.priority.abilities == false then return false, 'off' end
    if not s.have[a.name] then return false, 'not available' end
    if a.buff and s.buffs[a.buff] then return false, 'active' end
    if a.name == 'Sublimation' and (s.buffs[188] or s.buffs[43]) then return false, 'not needed' end -- full already, or Refresh would end it
    for _, id in ipairs(a.blocked_by or {}) do
        if s.buffs[id] then return false, 'not needed' end
    end
    if s.out and s.out[a.name] then return false, s.out[a.name] end -- no tomahawks left, see lib/supplies.lua
    local recast = s.recast[a.name] or 0
    if recast > 0 then return false, ('%d:%02d'):format(math.floor(recast / 60), math.floor(recast % 60)) end
    if s.backoff[a.name] and s.backoff[a.name] > s.now then return false, 'retrying' end
    if a.when == 'calm' and (s.engaged or s.fighting) then return false, 'ready (out of combat)' end -- also while your party fights
    if a.when == 'calm' and s.buffs[magic.INVISIBLE] then return false, 'you are Invisible' end
    if a.when ~= 'always' and a.when ~= 'calm' and not s.engaged and not roles.ANYTIME[a.name] and not (roles.IN_FIGHTS[a.name] and s.fighting) then return false, 'ready (in combat)' end
    if a.hate and a.when ~= 'calm' and not s.lost_hate then return false, 'when you lose hate' end
    if a.tp and s.tp < a.tp then return false, 'at ' .. a.tp .. ' TP' end
    if a.max_tp and s.tp >= a.max_tp then return false, 'below ' .. a.max_tp .. ' TP' end
    local waits = roles.waits(a, s, p) or roles.saved(a, s)
    if waits then return false, waits end
    if not in_reach(a, s, p) then return false, 'out of range' end
    local behind = a.behind
    if behind == nil then behind = BEHIND[a.name] end
    if behind and not s.buffs[HIDE] and not support.behind(s) then return false, 'get behind it' end
    if ctx.sortie and ctx.sortie.low and sortie.hurts(a.name) then return false, 'waiting for a magic burst' end
    if a.fuel and ctx.long_chain and s.engaged and not ctx.live then return false, 'saved for chain' end
    return true, 'ready'
end

local function pick_ability(s, p, ctx, timing)
    for _, a in ipairs(p.abilities) do
        local calm = a.when == 'calm' -- there is no weaponskill or chain to go with then
        if (not calm and a.timing or 'any') == timing then
            local fits = calm or (not a.chain_only or (ctx.more_steps and s.tp >= 2000)) and not (ctx.area and timing == 'before_ws' and area.FOR_ONE[a.name])
            if fits and brain.ability_state(a, s, p, ctx) then return a end
        end
    end
end

local WORTH = 2 -- a skillchain of this level is worth leaving your own order for, like Fusion or Light

-- Whether somebody else had a part in this skillchain, or in opening one.
local function with_others(c, me)
    for _, h in ipairs(c.history or {}) do if h.who ~= me then return true end end
    return false
end

-- Follow the player's own weaponskill order. Returns false if there isn't one for this weapon.
-- skip: the breaks it doesn't need now, by name. Your order goes on without them.
local function plan_custom(s, ctx, c, opt, skip)
    local list = s.custom
    if not list or #list == 0 then return false end
    local full = chain.walk(list, opt)
    local function wanted(from)
        for i = from, from + #list - 1 do
            local at = (i - 1) % #list + 1
            if not skip[list[at].name] then return at end
        end
        return from
    end
    local start = wanted(1)
    local pos = s.custom_pos or 1
    if pos > #full then pos = 1 end
    pos = wanted(pos)
    if full[pos].result then
        -- This step needs a link. If the window is gone, start over.
        local result, level
        if c then result, level = chain.link_ws(c.props, list[pos], c.step, opt) end
        if result then
            full[pos].result, full[pos].level = result, level
            ctx.live = c
        else
            pos = start
        end
    end
    if pos == start and pos > 1 and not ctx.live then -- this one opens now, so see what the steps after it make
        local rest = {}
        for i = pos, #list do rest[#rest + 1] = list[i] end
        for i, step in ipairs(chain.walk(rest, opt)) do full[pos + i - 1] = step end
    end
    if c and not ctx.live and with_others(c, s.player.name) then
        -- Somebody else used one in between, and your next step doesn't go on it: close it with one that does.
        local path = closing.best(s, c, breaks.without(s.ws, skip), opt, WORTH)
        if path[1] then
            ctx.live, ctx.path, ctx.more_steps = c, path, false
            return true
        end
    end
    for i = pos, #full do ctx.path[#ctx.path + 1] = full[i] end
    ctx.custom = {full = full, pos = pos}
    ctx.more_steps = full[pos + 1] ~= nil and full[pos + 1].result ~= nil
    ctx.long_chain = pos == start and #full >= pos + 2 and full[pos + 1].result ~= nil and full[pos + 2].result ~= nil
    return true
end

-- Works out the weaponskill plan: what comes next, and whether a chain window is live.
function brain.plan(s, p)
    local mode = p.chain.off and p.chain.off[s.weapon_skill] and 'off' or p.chain.mode -- skillchains can be off for one weapon type
    local steps = tonumber(mode)
    local c = s.chain
    if c and (c.closed or s.now > c.close_at - CLOSE_MARGIN) then c = nil end
    local ctx = {mode = mode, steps = steps, long_chain = steps ~= nil and steps >= 3, path = {}}
    local skip = breaks.unneeded(s, p)
    local list, opt = breaks.without(s.ws, skip), {aeonic_from = s.aeonic_from, broken = s.broken}
    if mode == 'custom' then
        if plan_custom(s, ctx, c, opt, skip) then return ctx end
        mode = 'auto' -- no chain saved for this weapon
    end
    -- With skillchains off for this weapon, repeat the weaponskill picked for it.
    local spam = p.chain.off and p.chain.off[s.weapon_skill] and p.chain.spam and p.chain.spam[s.weapon_skill]
    if spam and find(s.all_ws, spam) then
        ctx.path, ctx.more_steps = {{name = spam}}, false
        return ctx
    end
    if #list == 0 then return ctx end

    if mode ~= 'off' and c then
        local remaining = steps and steps - c.step or 1
        if remaining > 0 then
            local path = remaining == 1 and closing.best(s, c, list, opt) or chain.continue(c.props, c.step, remaining, list, opt)
            if #path > 0 then
                ctx.live, ctx.path = c, path
                ctx.more_steps = #path > 1
                return ctx
            end
        end
    end

    if steps then
        ctx.path = chain.plan(steps, list, opt)
        ctx.more_steps = #ctx.path > 1
        -- The last chain is finished. Don't let a new opener tack onto it by accident.
        if c and ctx.path[1] and chain.link_ws(c.props, find(list, ctx.path[1].name), c.step, opt) then ctx.wait_for = c end
    else
        ctx.path = {{name = list[1].name}}
        ctx.more_steps = mode == 'auto'
    end
    return ctx
end

-- Returns action {kind='ja'|'ws', name, enemy} or nil, then a sentence saying what is going on.
-- Weaponskills, and the abilities that go right before one. Returns an action and why, or nil and what it is waiting for.
local function weaponskill(s, p, ctx, time_left, opens_in)
    local nxt, live = ctx.path[1], ctx.live
    if not p.ws.on then return nil, 'Fighting (weaponskills are off)' end
    if ctx.held.weaponskills then return nil, 'Holding weaponskills: ' .. ctx.held.weaponskills end
    if not nxt then return nil, 'Fighting (no weaponskill available)' end

    local label
    if live then
        label = ('step %d: %s for %s'):format(ctx.custom and ctx.custom.pos or live.step + 1, nxt.name, chain.title(nxt.result, nxt.level))
        if s.tp < 1000 then return nil, ('Need 1000 TP for %s (%.0fs left)'):format(label, math.max(0, time_left)) end
        if opens_in > 0 then return nil, ('Window opens in %.1fs, %s'):format(opens_in, label) end
        -- In your own chain a later step waits for its own TP too, but never so long that the chain is lost.
        local own = ctx.custom and p.ws.tp_by and p.ws.tp_by[nxt.name]
        if own then
            ctx.need = own
            if s.tp < math.min(own, s.tp_ceiling or own) and time_left > JA_TIME * 3 then
                return nil, ('Building TP to %d for %s (%.0fs left)'):format(own, label, time_left)
            end
        end
    else
        local own = p.ws.tp_by and p.ws.tp_by[nxt.name]
        local need = own or p.ws.tp -- its own TP, or the general one
        -- In your own chain, the TP you gave the first step is what it opens at.
        if ctx.long_chain and not (ctx.custom and own) then need = math.max(need, p.chain.start_tp) end
        ctx.need = need
        -- Don't wait for TP that never comes: some targets hold it at 1000.
        if s.tp_ceiling then need = math.min(need, s.tp_ceiling) end
        label = ctx.steps and (#ctx.path .. '-step chain, opening with ' .. nxt.name) or nxt.name
        if ctx.custom then label = ('your chain, step %d: %s'):format(ctx.custom.pos, nxt.name) end
        if ctx.area_why or ctx.finish then label = label .. ': ' .. (ctx.area_why or ctx.finish) end
        if s.tp < need then return nil, ('Building TP to %d for %s'):format(need, label) end
        if ctx.wait_for then return nil, 'Chain done, letting the window close' end
    end
    if not s.ws_range then return nil, (s.leaving and 'It is moving away, holding ' or 'Too far away for ') .. nxt.name end

    if not ctx.held.abilities and (not live or time_left > JA_TIME * 2) then
        local a = pick_ability(s, p, ctx, 'before_ws')
        if a then return {kind = 'ja', name = a.name, enemy = a.enemy}, ('Using %s before %s'):format(a.name, nxt.name) end
    end
    return {kind = 'ws', name = nxt.name, enemy = true}, 'Weaponskill, ' .. label
end

function brain.decide(s, p)
    local ctx = brain.plan(s, p)
    if not sortie.needs(s.target) then ctx = finish.plan(s, p, ctx) end
    if not sortie.close(s) then ctx = area.plan(s, p, ctx) end -- with several enemies close, one that hits them all
    ctx.held = support.holds(s, p)
    ctx.sortie = sortie.look(s, ctx.path[1] and ctx.path[1].name) -- it has to be magic burst before it dies
    if ctx.sortie then ctx.held.weaponskills = ctx.held.weaponskills or ctx.sortie.why end
    s.no_ja = s.blocked or ctx.held.abilities
    local function out(action, note) return action, note, ctx end

    if not s.on then
        local trust = s.calling_back and not (s.blocked or s.busy or s.moving or s.turn) and support.trust(s, p) -- the trusts it sent away come back with Auto off too
        if trust then return out(trust, 'Calling ' .. trust.name) end
        return out(nil, 'Auto is off')
    end
    if s.blocked and s.no_items and s.no_magic then return out(nil, 'Waiting: ' .. s.blocked) end
    -- Answering an enemy's move can't wait, so it goes before everything.
    local answer, away, why, still = react.choose(s, p, ctx.held)
    ctx.away = away
    if answer and not s.turn then return out(answer, why) end
    if away or still then
        ctx.hold = true
        return out(nil, why)
    end
    if ctx.sortie and ctx.sortie.turn and not s.turn then ctx.away = s.target end -- your swings stop, and the rest goes on
    if s.turn and s.turn.still then ctx.hold = true end
    if s.busy then return out(nil, s.turn and s.turn.text or s.busy) end

    local live = ctx.live
    local opens_in = live and live.open_at - s.now or 0
    local time_left = live and live.close_at - CLOSE_MARGIN - s.now or 0
    local linking = p.ws.on and not ctx.held.weaponskills and s.engaged and ctx.path[1] and live and s.tp >= 1000
    local cure = support.medicine(s, p)
    local waiting, calling -- calling: a trust comes before the next fight
    local geo_next -- geomancy is about to do its next step, so buffs and debuffs below it wait
    local arriving = false -- combat comes before what is left, and it is still running to the enemy
    local later -- what it will do once it gets there

    local running_in = support.on_the_way(s, p, s.path or {}, ctx.held)
    -- An ability from your list, and what to say. on_the_way: the enemy you use it on while you run there, see lib/acting.lua.
    local function ability(a)
        local action, text = {kind = 'ja', name = a.name, enemy = a.enemy}, 'Using ' .. a.name
        if a.enemy and s.engaged and not s.in_range and a.name ~= 'Deploy' and (running_in or s.moving) then
            text = a.name .. ' on the way to ' .. s.target.name
            action.on_the_way, action.text = s.target.id, text
        end
        return action, text
    end
    -- On the way to an enemy that isn't on you yet, what you use on it goes before what you use on yourself.
    -- Returns that and why, or nil, why and true when it is nearly in reach, so nothing else should start.
    local function pull_first()
        if ctx.held.abilities or not s.engaged or s.in_range or not (running_in or s.moving) or support.ours(s, s.target) then return end
        local soon
        for _, a in ipairs(p.abilities) do
            if a.enemy and a.name ~= 'Deploy' and (a.timing or 'any') == 'any' and not a.chain_only then
                local usable, why = brain.ability_state(a, s, p, ctx)
                if usable then return ability(a) end
                if why == 'out of range' and (s.reaches[a.name] or 0) >= FAR and not ONLY_CLOSE[a.name] then soon = soon or a.name end
            end
        end
        if soon and running_in and support.may_reach(s, p, s.target) then return nil, ('Running to %s, %s first'):format(s.target.name, soon), true end
    end

    -- Each returns an action and why, or nil. They are asked in the order set on the Priorities page.
    local groups = {}
    local function use(item)
        if not item then return end
        if arriving then later = later or ('Getting there first, then %s'):format(item.name) return end
        -- Medicine needs you to stand still. ctx.hold pauses our own running, but never yours.
        ctx.hold = true
        if not s.moving then return item, ('Using %s (%s)'):format(item.name, item.why) end
    end
    function groups.medicine() return use(cure) end
    function groups.food() return use(support.food(s, p)) end
    -- Casting needs you to stand still too. Our own running stops for it, but never yours.
    local function cast(action, why_not)
        waiting = waiting or why_not
        if not action then return end
        if arriving then later = later or ('Getting there first, then %s on %s'):format(action.name, action.who) return end
        ctx.hold = true
        if s.moving then waiting = ('Stand still to cast %s on %s'):format(action.name, action.who) return end
        if not s.blocked and not ctx.held.abilities then
            local first, text = magic.before(s, p, action)
            if first then return first, text end
        end
        return action, ('Casting %s on %s%s'):format(action.name, action.who, (action.buff or action.role or action.debuff and not action.burst) and '' or ' (' .. action.why .. ')')
    end
    local function waltz(action) return action, ('Using %s on %s (%s)'):format(action.name, action.who, action.why) end
    function groups.cures()
        if ctx.held.healing then return end
        if p.magic.cures.on then
            local martyr, text = magic.martyr(s, p)
            if martyr then return martyr, text end
        end
        local wake = magic.wake(s, p)
        if wake then return cast(wake) end
        return cast(magic.curaga(s, p, true) or magic.cure(s, p)) -- three in danger: Curaga, even when it comes later in the order
    end
    function groups.curaga()
        if ctx.held.healing then return end
        return cast(magic.wake(s, p) or magic.curaga(s, p))
    end
    function groups.topup() if not ctx.held.healing then return cast(magic.topup(s, p)) end end
    function groups.raise() if not ctx.held.healing then return cast(magic.raise(s, p)) end end
    for group, level in pairs({removal_high = 'high', removal = 'normal', removal_low = 'low'}) do
        groups[group] = function()
            if ctx.held.healing then return end
            local spell, why_not = magic.wake(s, p)
            if not spell then spell, why_not = magic.remove(s, p, level) end
            if spell then return cast(spell) end
            if linking and level ~= 'high' then waiting = waiting or why_not return end -- the TP is for the weaponskill that closes the skillchain
            local action, text = heal.cleanse(s, p, level)
            waiting = waiting or why_not or text
            if action then return waltz(action) end
        end
    end
    function groups.cura() if not ctx.held.healing then return cast(heal.choose(s, p, 'cura')) end end
    function groups.blue() if not ctx.held.healing then return cast(heal.choose(s, p, 'blue')) end end
    function groups.waltz() -- works while you move
        if ctx.held.healing then return end
        local action, why_not = heal.choose(s, p, 'waltz')
        waiting = waiting or why_not
        if action then return waltz(action) end
    end
    for group, level in pairs({buffs_high = 'high', buffs = 'normal', buffs_low = 'low'}) do
        groups[group] = function()
            if ctx.held.buffs or linking or geo_next then return end -- a long cast would make us miss the link
            return cast(magic.buff(s, p, level, nil, arriving or s.moving or s.blocked or ctx.held.abilities))
        end
    end
    -- Songs, rolls, geomancy and runes. An ability goes right away, a spell needs you to stand still.
    local function role(action, text)
        if not action then waiting = waiting or text return end
        if action.kind == 'ja' then
            if not ctx.held.abilities then return action, text end
            return
        end
        return cast(action)
    end
    function groups.songs() if not ctx.held.buffs and not linking then return role(roles.sing(s, p)) end end
    function groups.rolls()
        if ctx.held.abilities or linking and opens_in <= JA_TIME then return end
        if not ctx.held.buffs then
            local action, text = role(roles.roll(s, p))
            if action then return action, text end
        end
        if not ctx.held.attack and not (ctx.sortie and ctx.sortie.low) then return role(roles.shoot(s, p)) end
    end
    function groups.geo()
        if linking then return end
        local action, text, soon = roles.geomancy(s, p, ctx.held)
        geo_next = soon
        return role(action, text)
    end
    function groups.runes() if not ctx.held.abilities and not (linking and opens_in <= JA_TIME) then return role(roles.runes(s, p)) end end
    function groups.dispel() if not ctx.held.attack and not linking then return role(roles.dispel(s, p)) end end
    function groups.burst()
        if ctx.held.attack then return end
        return cast(attack.burst(s, p))
    end
    for group, level in pairs({debuffs_high = 'high', debuffs = 'normal', debuffs_low = 'low'}) do
        groups[group] = function()
            if ctx.held.attack or linking or geo_next then return end
            local c = p.magic.burst.on and attack.window(s)
            if c and (c.bursts or 0) < p.magic.burst.count then
                local burst, _, wait = attack.burst(s, p)
                if burst or wait then return end -- a burst comes first, even from lower in the order
            end
            return cast(attack.debuff(s, p, s.foe and sortie.needs(s.foe) and ctx.sortie and ctx.sortie.low and sortie.harmless or nil, level))
        end
    end
    function groups.trusts()
        if s.trusts_wait then return end -- somebody is joining: see lib/inviting.lua
        local trust, why_not, again = support.trust(s, p)
        waiting = waiting or why_not
        calling = again
        if not trust then return end
        if arriving then later = later or 'Getting there first, then calling ' .. trust.name return end
        calling = true
        if s.moving then waiting = 'Stand still to call ' .. trust.name return end
        return trust, 'Calling ' .. trust.name
    end
    function groups.abilities()
        -- Not when it would make us miss a link we can afford.
        if ctx.held.abilities or (linking and opens_in <= JA_TIME) then return end
        local helper, text = magic.upkeep(s, p)
        if helper then return helper, text end
        local a = pick_ability(s, p, ctx, 'any')
        if a then return ability(a) end
    end
    for _, name in ipairs({'abilities', 'runes', 'rolls'}) do -- what you use on yourself without standing still
        local usual = groups[name]
        groups[name] = function()
            local action, text, wait = pull_first()
            if wait then waiting = waiting or text return end
            if action then return action, text end
            return usual()
        end
    end
    function groups.weaponskills()
        if not s.engaged or s.town then return end
        local action, text = weaponskill(s, p, ctx, time_left, opens_in)
        if not action then waiting = text end
        return action, text
    end

    function groups.combat()
        if s.town then return end -- no fighting in town
        if s.paused and not s.fighting then
            waiting = s.paused
            return
        end
        arriving = support.on_the_way(s, p, s.path or {}, ctx.held)
        if calling or ctx.held.fights then return end -- a trust that goes first needs you out of combat
        local fight, why_not, soon = support.engage(s, p)
        waiting = waiting or why_not
        if soon then arriving, later = true, later or why_not end -- don't start a long cast below this in the pause before attacking
        if fight and fight.kind == 'approach' then arriving = true end
        if fight then return fight, fight.text or 'Attacking ' .. fight.name end
    end

    -- Something you pressed by hand: nothing new starts until that is done. Only a cure for somebody about to die may still go first.
    local function your_turn()
        if s.turn.cure and not ctx.held.healing then
            local cure = magic.curaga(s, p, true) -- only when three are in danger
            local save = cure ~= nil
            local function try(one)
                if not save and one and one.danger then cure, save = one, true end
            end
            try((magic.cure(s, p)))
            for _, kind in ipairs({'waltz', 'cura', 'blue'}) do if not save then try((heal.choose(s, p, kind))) end end
            local waltz = save and cure.kind == 'waltz'
            if save and (waltz and not s.no_ja or not waltz and not s.moving) then
                return out(cure, ('%s %s on %s (%s)'):format(waltz and 'Using' or 'Casting', cure.name, cure.who, cure.why))
            end
        end
        if s.turn.ready then return out({kind = 'yours', name = s.turn.name}, s.turn.text) end
        return out(nil, s.turn.text)
    end
    if s.turn then return your_turn() end

    -- Doom is always first. When abilities are blocked, medicine and magic still work.
    if cure and cure.why == 'Doom' then
        local action, text = groups.medicine()
        if action then return out(action, text) end
    end
    local bar_asked = ctx.held.buffs or linking
    for _, name in ipairs(p.priority.order) do
        if not s.blocked or WHILE_BLOCKED[name] then
            if not bar_asked and (name == 'cures' or name == 'curaga') then
                bar_asked = true
                local action, text = cast(magic.new_bar(s, p))
                if action then return out(action, text) end
            end
            local action, text = groups[name]()
            if action then return out(action, text) end
        end
    end
    waiting = later or waiting
    if s.blocked then return out(nil, waiting or 'Waiting: ' .. s.blocked) end
    if s.town then return out(nil, waiting or 'In town: buffs only, no fighting') end
    return out(nil, waiting or 'Waiting for you to attack something')
end

return brain
