-- Skillchain rules and planner. Plain Lua, no game calls, so it can be tested on its own.
local chain = {}

-- links[what is on the enemy][what the next weaponskill has] = {result, level}
chain.links = {
    Transfixion   = {Compression = {'Compression', 1}, Scission = {'Distortion', 2}, Reverberation = {'Reverberation', 1}},
    Compression   = {Transfixion = {'Transfixion', 1}, Detonation = {'Detonation', 1}},
    Liquefaction  = {Scission = {'Scission', 1}, Impaction = {'Fusion', 2}},
    Scission      = {Liquefaction = {'Liquefaction', 1}, Reverberation = {'Reverberation', 1}, Detonation = {'Detonation', 1}},
    Reverberation = {Induration = {'Induration', 1}, Impaction = {'Impaction', 1}},
    Detonation    = {Scission = {'Scission', 1}, Compression = {'Gravitation', 2}},
    Induration    = {Reverberation = {'Fragmentation', 2}, Compression = {'Compression', 1}, Impaction = {'Impaction', 1}},
    Impaction     = {Liquefaction = {'Liquefaction', 1}, Detonation = {'Detonation', 1}},
    Gravitation   = {Distortion = {'Darkness', 3}, Fragmentation = {'Fragmentation', 2}},
    Distortion    = {Gravitation = {'Darkness', 3}, Fusion = {'Fusion', 2}},
    Fusion        = {Fragmentation = {'Light', 3}, Gravitation = {'Gravitation', 2}},
    Fragmentation = {Fusion = {'Light', 3}, Distortion = {'Distortion', 2}},
    Light         = {Light = {'Light', 4}},
    Darkness      = {Darkness = {'Darkness', 4}},
}

chain.ULTIMATE = {Light = 'Radiance', Darkness = 'Umbra'}
chain.MAX_STEPS = 6
chain.OPEN_DELAY = 3       -- seconds after a weaponskill before the next one can link

-- How long the window stays open after it opens. It shrinks with every step.
function chain.window(step)
    return 8 - step
end

-- `broken` holds links the game has refused before, like 'Light>Light'. A link onto a finished skillchain
-- (step 2 or later) is remembered apart from the same link onto a plain weaponskill, and so is one made with
-- aeonic aftermath (aftermath = true), which turns Double Light into Radiance and Double Darkness into Umbra.
function chain.link(active, props, broken, step, aftermath)
    for _, a in ipairs(active) do
        for _, b in ipairs(props) do
            local r = chain.links[a] and chain.links[a][b]
            local pair = (aftermath and 'aeonic ' or '') .. ((step or 1) > 1 and 'chain ' or '') .. a .. '>' .. b
            if r and not (broken and broken[pair]) then
                return aftermath and r[2] == 4 and chain.ULTIMATE[r[1]] or r[1], r[2], pair
            end
        end
    end
end

-- What to show for a result: level 4 Light is called Double Light.
function chain.title(result, level)
    return (level == 4 and chain.ULTIMATE[result] and 'Double ' or '') .. result
end

-- Aeonic aftermath level 1 counts from step 3 on the enemy, level 2 from step 2, level 3 always.
local function has_aftermath(step, opt)
    return opt.aeonic_from ~= nil and step >= opt.aeonic_from
end

-- A weaponskill's properties at a given step (an aeonic weapon with aftermath adds one).
local function props_at(ws, step, opt)
    if ws.aeonic and has_aftermath(step, opt) then
        local t = {}
        for _, p in ipairs(ws.props) do t[#t + 1] = p end
        t[#t + 1] = ws.aeonic
        return t
    end
    return ws.props
end

-- Link a weaponskill onto what is on the enemy, aftermath included. Same results as chain.link.
function chain.link_ws(active, ws, step, opt)
    return chain.link(active, props_at(ws, step, opt), opt.broken, step, has_aftermath(step, opt))
end

local NOTHING = {len = 0, score = 0, path = {}}

local function better(a, b)
    return not b or a.len > b.len or (a.len == b.len and a.score > b.score)
end

local function prepend(item, rest)
    local path = {item}
    for _, p in ipairs(rest) do path[#path + 1] = p end
    return path
end

-- Best way to add up to `remaining` links on top of `active`. Longest first, then strongest.
local function extend(active, step, remaining, list, opt, memo)
    if remaining <= 0 then return NOTHING end
    local key = table.concat(active, '+') .. '|' .. step .. '|' .. remaining
    if memo[key] then return memo[key] end
    local best = NOTHING
    for _, ws in ipairs(list) do
        local result, level = chain.link_ws(active, ws, step, opt)
        if result then
            local rest = level >= 4 and NOTHING or extend({result}, step + 1, remaining - 1, list, opt, memo)
            local score = level * level * 10 + (ws.bonus or 0) + rest.score
            if rest.len == 0 then score = score + level * 30 end
            local option = {len = 1 + rest.len, score = score}
            if better(option, best) then
                option.path = prepend({name = ws.name, result = result, level = level}, rest.path)
                best = option
            end
        end
    end
    memo[key] = best
    return best
end

-- Continue a chain that is already on the enemy.
function chain.continue(active, step, remaining, list, opt)
    return extend(active, step, remaining, list, opt or {}, {}).path
end

-- Follow a fixed order of weaponskills and work out what each step makes (nothing if it doesn't link).
function chain.walk(list, opt)
    opt = {broken = opt and opt.broken, aeonic_from = opt and opt.aeonic_from}
    local path, active, step = {}, nil, 0
    for _, ws in ipairs(list) do
        local result, level
        if active then result, level = chain.link_ws(active, ws, step, opt) end
        step = result and step + 1 or 1
        active = result and {result} or props_at(ws, 1, opt)
        -- Using an aeonic weapon's own weaponskill gives at least level 1 aftermath for the steps after it.
        if ws.aeonic then opt.aeonic_from = math.min(opt.aeonic_from or 3, 3) end
        if level == 4 or step >= chain.MAX_STEPS then active = nil end
        path[#path + 1] = {name = ws.name, result = result, level = level}
    end
    return path
end

-- Plan a whole chain of `steps` weaponskills. The first one only opens it.
function chain.plan(steps, list, opt)
    opt = opt or {}
    local memo, best = {}, nil
    for _, ws in ipairs(list) do
        local rest = extend(props_at(ws, 1, opt), 1, steps - 1, list, opt, memo)
        local option = {len = 1 + rest.len, score = rest.score + (ws.bonus or 0)}
        if better(option, best) then
            option.path = prepend({name = ws.name}, rest.path)
            best = option
        end
    end
    return best and best.path or {}
end

return chain
