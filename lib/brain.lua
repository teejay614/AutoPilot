-- Decides the next action. Plain Lua: takes a snapshot of the game, returns what to do and why.
local chain = require('lib/chain')
local support = require('lib/support')
local brain = {}

local JA_TIME = 1.2        -- seconds one job ability costs
local CLOSE_MARGIN = 1.6   -- a weaponskill takes over a second to land, so don't start one this close to the end

local function find(list, name)
    for _, ws in ipairs(list) do if ws.name == name then return ws end end
end

-- Why an ability is or isn't usable right now: returns usable, text.
function brain.ability_state(a, s, p, ctx)
    if not a.on then return false, 'off' end
    if not s.have[a.name] then return false, 'not available' end
    if a.buff and s.buffs[a.buff] then return false, 'active' end
    for _, id in ipairs(a.blocked_by or {}) do
        if s.buffs[id] then return false, 'not needed' end
    end
    local recast = s.recast[a.name] or 0
    if recast > 0 then return false, ('%d:%02d'):format(math.floor(recast / 60), math.floor(recast % 60)) end
    if s.backoff[a.name] and s.backoff[a.name] > s.now then return false, 'retrying' end
    if a.when ~= 'always' and not s.engaged then return false, 'ready (in combat)' end
    if a.tp and s.tp < a.tp then return false, 'at ' .. a.tp .. ' TP' end
    if a.max_tp and s.tp >= a.max_tp then return false, 'below ' .. a.max_tp .. ' TP' end
    if a.enemy and not s.in_range then return false, 'out of range' end
    if a.fuel and ctx.long_chain and s.engaged and not ctx.live then return false, 'saved for chain' end
    return true, 'ready'
end

local function pick_ability(s, p, ctx, timing)
    for _, a in ipairs(p.abilities) do
        if (a.timing or 'any') == timing then
            local fits = not a.chain_only or (ctx.more_steps and s.tp >= 2000)
            if fits and brain.ability_state(a, s, p, ctx) then return a end
        end
    end
end

-- Follow the player's own weaponskill order. Returns false if there isn't one for this weapon.
local function plan_custom(s, ctx, c, opt)
    local list = s.custom
    if not list or #list == 0 then return false end
    local full = chain.walk(list, opt)
    local pos = s.custom_pos or 1
    if pos > #full then pos = 1 end
    if full[pos].result then
        -- This step needs a link. If the window is gone, start over.
        local result, level
        if c then result, level = chain.link_ws(c.props, list[pos], c.step, opt) end
        if result then
            full[pos].result, full[pos].level = result, level
            ctx.live = c
        else
            pos = 1
        end
    end
    for i = pos, #full do ctx.path[#ctx.path + 1] = full[i] end
    ctx.custom = {full = full, pos = pos}
    ctx.more_steps = full[pos + 1] ~= nil and full[pos + 1].result ~= nil
    ctx.long_chain = pos == 1 and #full >= 3 and full[2].result ~= nil and full[3].result ~= nil
    return true
end

-- Works out the weaponskill plan: what comes next, and whether a chain window is live.
function brain.plan(s, p)
    local mode = p.chain.off and p.chain.off[s.weapon_skill] and 'off' or p.chain.mode -- skillchains can be off for one weapon type
    local steps = tonumber(mode)
    local c = s.chain
    if c and (c.closed or s.now > c.close_at - CLOSE_MARGIN) then c = nil end
    local ctx = {mode = mode, steps = steps, long_chain = steps ~= nil and steps >= 3, path = {}}
    local list, opt = s.ws, {aeonic_from = s.aeonic_from, broken = s.broken}
    if mode == 'custom' then
        if plan_custom(s, ctx, c, opt) then return ctx end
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
            local path = chain.continue(c.props, c.step, remaining, list, opt)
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
function brain.decide(s, p)
    local ctx = brain.plan(s, p)
    local function out(action, note) return action, note, ctx end

    if not s.on then return out(nil, 'Auto is off') end
    if s.blocked and s.no_items then return out(nil, 'Waiting: ' .. s.blocked) end
    if s.busy then return out(nil, s.busy) end

    -- Medicine and trusts need you to stand still. ctx.hold pauses our own running, but never yours.
    local cure = support.medicine(s, p)
    ctx.hold = cure ~= nil
    if cure and not s.moving then return out(cure, ('Using %s (%s)'):format(cure.name, cure.why)) end
    if s.blocked then return out(nil, 'Waiting: ' .. s.blocked) end
    local trust, why_not = support.trust(s, p)
    if trust then
        if s.moving then return out(nil, 'Stand still to call ' .. trust.name) end
        return out(trust, 'Calling ' .. trust.name)
    end
    local fight = support.engage(s, p)
    if fight then return out(fight, 'Attacking ' .. fight.name) end

    local nxt, live = ctx.path[1], ctx.live
    local ws_ok = p.ws.on and s.engaged and nxt ~= nil
    local opens_in = live and live.open_at - s.now or 0
    local time_left = live and live.close_at - CLOSE_MARGIN - s.now or 0
    local linking = ws_ok and live and s.tp >= 1000

    -- 1. Job abilities, unless they would make us miss a link we can afford.
    if not linking or opens_in > JA_TIME then
        local a = pick_ability(s, p, ctx, 'any')
        if a then return out({kind = 'ja', name = a.name, enemy = a.enemy}, 'Using ' .. a.name) end
    end

    if not s.engaged then return out(nil, why_not or 'Ready. Engage something') end
    if not p.ws.on then return out(nil, 'Fighting (weaponskills are off)') end
    if not nxt then return out(nil, 'Fighting (no weaponskill available)') end

    -- 2. Is it time to weaponskill?
    local label
    if live then
        label = ('step %d: %s for %s'):format(ctx.custom and ctx.custom.pos or live.step + 1, nxt.name, chain.title(nxt.result, nxt.level))
        if s.tp < 1000 then return out(nil, ('Need 1000 TP for %s (%.0fs left)'):format(label, math.max(0, time_left))) end
        if opens_in > 0 then return out(nil, ('Window opens in %.1fs, %s'):format(opens_in, label)) end
    else
        local need = p.ws.tp_by and p.ws.tp_by[nxt.name] or p.ws.tp -- its own TP, or the general one
        if ctx.long_chain then need = math.max(need, p.chain.start_tp) end
        ctx.need = need
        -- Don't wait for TP that never comes: some targets hold it at 1000.
        if s.tp_ceiling then need = math.min(need, s.tp_ceiling) end
        label = ctx.steps and (#ctx.path .. '-step chain, opening with ' .. nxt.name) or nxt.name
        if ctx.custom then label = ('your chain, step %d: %s'):format(ctx.custom.pos, nxt.name) end
        if s.tp < need then return out(nil, ('Building TP to %d for %s'):format(need, label)) end
        if ctx.wait_for then return out(nil, 'Chain done, letting the window close') end
    end
    if not s.in_range then return out(nil, 'Too far away for ' .. nxt.name) end

    -- 3. Abilities that go right before a weaponskill.
    if not live or time_left > JA_TIME * 2 then
        local a = pick_ability(s, p, ctx, 'before_ws')
        if a then return out({kind = 'ja', name = a.name, enemy = a.enemy}, ('Using %s before %s'):format(a.name, nxt.name)) end
    end
    return out({kind = 'ws', name = nxt.name, enemy = true}, 'Weaponskill, ' .. label)
end

return brain
