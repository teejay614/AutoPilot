-- Answers an enemy's move the moment it starts: stuns it, or turns you away from it. It only decides. AutoPilot.lua reads the game and acts.
-- s.acting = moves going on right now: {id, who, name, lands = when a spell goes off, target = '<t>', '<bt>' or nil, ours = your side is fighting it, far, seen = lib/track.lua's own copy}
-- p.react = {on, ws = also use weaponskills, rules = {{move, enemy = only from this one, act = 'stun', 'turn' or 'either', on}}}
local magic = require('lib/magic')
local react = {}

react.SPELL = 'Stun'
react.BASHES = {'Violent Flourish', 'Weapon Bash', 'Shield Bash'}
react.WEAPONSKILLS = {['Shoulder Tackle'] = true, ['Flat Blade'] = true, ['Smash Axe'] = true, ['Leg Sweep'] = true, ['Tachi: Hobaku'] = true, Brainshaker = true}
local FINISHING = {381, 382, 383, 384, 385, 588}
local SEES = 40 -- yalms: further away than this, a gaze doesn't matter
local LAG = 0.6 -- seconds until the game has started what we ask for

-- The rule for this move. One for this very enemy goes before one for any enemy.
function react.rule(r, who, move)
    local found
    who, move = who:lower(), move:lower()
    for _, x in ipairs(r.rules) do
        if x.move:lower() == move then
            if x.enemy and x.enemy:lower() == who then return x.on and x or nil end -- switched off for this one: leave it alone
            if not x.enemy and x.on then found = found or x end
        end
    end
    return found
end

-- Something that stuns it and can be used now, or nil and true when only your moving is in the way.
local function stun(s, p, m, held)
    if not m.target or not m.ours or (s.immune and s.immune[m.who] or {})[react.SPELL] then return end
    local left = m.lands and m.lands - s.now or math.huge
    local function action(kind, name, more)
        local a = {kind = kind, name = name, enemy = true, target = m.target, who = m.who, stops = m.name}
        for k, v in pairs(more or {}) do a[k] = v end
        return a
    end
    local key, moving = 'stun:' .. m.id, false
    if magic.usable(s, react.SPELL) and not held.attack and not magic.stopped(s) and m.far <= magic.REACH
        and magic.ready(s, '#enemy') and magic.ready(s, key) and left > LAG + s.spells[react.SPELL].time then
        if not s.moving then return action('spell', react.SPELL, {key = key, why = 'to stop ' .. m.name}) end
        moving = true
    end
    if m.target ~= '<t>' or left <= LAG then return nil, moving end
    if not s.no_ja and p.priority.abilities and s.in_range then
        for _, name in ipairs(react.BASHES) do
            local ok = s.have[name] and (s.recast[name] or 0) <= 0 and magic.ready(s, name)
            if ok and name == 'Violent Flourish' then
                ok = false
                for _, b in ipairs(FINISHING) do ok = ok or s.buffs[b] end
            end
            if ok then return action('ja', name) end
        end
    end
    if p.react.ws and s.engaged and s.tp >= 1000 and s.ws_range and not s.blocked and not s.town and not held.weaponskills then
        for _, w in ipairs(s.all_ws) do if react.WEAPONSKILLS[w.name] then return action('ws', w.name) end end
    end
    return nil, moving
end

-- Returns an action, the enemy to turn away from, a sentence, and whether to stand still for it.
function react.choose(s, p, held)
    if not p.react or not p.react.on then return end
    for _, m in ipairs(s.acting or {}) do
        local rule = react.rule(p.react, m.who, m.name)
        if rule then
            local still
            if rule.act ~= 'turn' and not m.seen.turned then -- once turned away, stay that way until it is over
                local action
                if not s.busy then action, still = stun(s, p, m, held) end
                if action then return action, nil, ('%s to stop %s'):format(action.name, m.name) end
                if still then return nil, nil, 'Stand still to stun ' .. m.who, true end
            end
            if rule.act ~= 'stun' and m.far <= SEES then
                m.seen.turned = true
                return nil, m, ('Turned away from %s (%s)'):format(m.who, m.name)
            end
        end
    end
end

return react
