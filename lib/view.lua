-- Turns the current state into text: the in-game overlay and the messages for the desktop app.
local chain = require('lib/chain')
local view = {}
local unpack = unpack or table.unpack

local COLOR = {good = '120,230,140', bad = '240,110,110', dim = '150,150,150', head = '255,200,90', info = '130,200,255'}
local function paint(c, text) return '\\cs(' .. COLOR[c] .. ')' .. text .. '\\cr' end

-- Steps already done on this enemy followed by the ones still planned.
function view.steps(d)
    local rows = {}
    if d.ctx and d.ctx.custom then
        for i, n in ipairs(d.ctx.custom.full) do
            local pos = d.ctx.custom.pos
            rows[i] = {name = n.name, result = n.result and chain.title(n.result, n.level) or (i == 1 and 'opener' or 'no link'),
                who = '', state = i < pos and 'done' or i == pos and 'next' or 'planned'}
        end
        return rows
    end
    if d.ctx and d.ctx.live then
        for _, h in ipairs(d.ctx.live.history) do
            rows[#rows + 1] = {name = h.name, result = h.result or 'opener', who = h.who, state = 'done'}
        end
    end
    for i, n in ipairs(d.ctx and d.ctx.path or {}) do
        rows[#rows + 1] = {name = n.name, result = n.result and chain.title(n.result, n.level) or 'opener', who = '', state = i == 1 and 'next' or 'planned'}
    end
    return rows
end

function view.chain_label(mode)
    if mode == 'off' then return 'off' elseif mode == 'auto' then return 'auto (close any chain)' end
    if mode == 'custom' then return 'my chain' end
    return mode .. ' steps'
end

local GROUPS = {cures = 'Cures', removal = 'Removing status effects', raise = 'Raising', medicine = 'Medicine and food', trusts = 'Calling trusts',
    abilities = 'Job abilities', burst = 'Magic bursts', weaponskills = 'Weaponskills', debuffs = 'Debuffs', buffs = 'Casting buffs', combat = 'Combat'}

-- What the game box shows: 'small' is the first two lines, 'full' adds what is on in your order and the chain, 'timers' adds job abilities.
function view.overlay(d, size)
    local L = {paint('head', 'AutoPilot ') .. (d.on and paint('good', 'ON') or paint('bad', 'OFF')) .. ((d.hunter or '') ~= '' and paint('head', '  TH ' .. d.hunter) or '')}
    if d.fishing and d.fishing.on then L[#L + 1] = paint('info', d.fishing.line)
    elseif d.on then L[#L + 1] = paint('info', d.note) end
    if size == 'small' then return table.concat(L, '\n') end
    local fishing, chains = d.fishing and d.fishing.on, false
    if fishing then L[#L + 1] = paint('good', ' >  Fishing') .. paint('info', '  ' .. (d.fishing.about or '')) end
    for i, w in ipairs(d.working or {}) do
        local name, about = GROUPS[w[1]], w[2] and '  ' .. w[2] or ''
        chains = chains or w[1] == 'weaponskills'
        if fishing then L[#L + 1] = paint('dim', (' %d  %s  waits'):format(i, name)) -- nothing else may act while you fish
        else L[#L + 1] = paint('dim', (' %d  '):format(i)) .. name .. paint('info', about) end
    end
    if not chains then L[#L + 1] = 'Auto skillchain ' .. (d.mode == 'off' and paint('dim', 'OFF') or paint('good', 'ON')) end
    local steps = view.steps(d)
    if d.on and steps[1] and steps[1].state == 'done' then -- only while a chain is going
        for i, r in ipairs(steps) do
            local line = r.name .. (i > 1 and '  ' .. r.result or '')
            if r.state == 'done' then L[#L + 1] = paint('good', ' Done  ' .. line)
            elseif r.state == 'next' then L[#L + 1] = paint('head', ' Next  ' .. line)
            else L[#L + 1] = paint('dim', ' Then  ' .. line) end
        end
    end
    if size == 'timers' then
        for _, a in ipairs(d.abilities) do
            if a.known and a.on then
                local c = a.state == 'active' and 'good' or a.state == 'ready' and 'info' or 'dim'
                L[#L + 1] = paint(c, (' %-17s %s'):format(a.name, a.state))
            end
        end
    end
    return table.concat(L, '\n')
end

local function clean(v) return (tostring(v):gsub('[\t\r\n]', ' ')) end
local function row(...)
    local t = {...}
    for i = 1, #t do t[i] = clean(t[i]) end
    return table.concat(t, '\t')
end

-- One message per update: tab separated rows.
function view.message(d)
    local L = {'AUTOPILOT1'}
    L[#L + 1] = row('char', d.name, d.job)
    L[#L + 1] = row('state', d.on and 1 or 0, d.tp, d.hpp, d.engaged and 1 or 0, d.target, d.target_hpp, d.note)
    L[#L + 1] = row('gear', d.weapon, d.gear, d.gear_weapon, d.gear_linked and 1 or 0, d.weapon_skill)
    L[#L + 1] = row('ws', d.ws_on and 1 or 0, d.ws_tp)
    L[#L + 1] = row('chain', d.mode, d.start_tp, d.window, d.custom_note)
    L[#L + 1] = row('trustnote', d.trust_note)
    L[#L + 1] = row('magicnote', d.magic_note)
    L[#L + 1] = row('castable', unpack(d.castable)) -- buffs these jobs can cast right now
    for _, m in ipairs(d.members) do -- who you can pick for a buff, without you
        if not m.me and not m.ally then L[#L + 1] = row('member', m.name, m.trust and 'trust' or 'player') end
    end
    for _, t in ipairs(d.trusts) do L[#L + 1] = row('trust', t.name, t.state) end
    for _, m in ipairs(d.medicine) do L[#L + 1] = row('item', m.name, m.count, m.state) end
    for _, n in ipairs(d.party) do L[#L + 1] = row('party', n) end -- trusts that are out right now
    L[#L + 1] = row('fishing', d.fishing.on and 1 or 0, d.fishing.line, d.fishing.today, d.fishing.rev)
    for _, key in ipairs({'gear', 'skillchains', 'scoreboard'}) do L[#L + 1] = row('show', key, d.show[key] and 1 or 0) end -- see lib/displays.lua
    L[#L + 1] = row('hunter', d.hunter or '') -- Treasure Hunter on your target, once the game has said it
    L[#L + 1] = row('zone', d.zone or '')
    L[#L + 1] = row('camp', d.camp) -- yalms from your camp, if there is one
    for _, m in ipairs(d.near) do L[#L + 1] = row('near', m.id, m.name, m.yalms) end -- enemies around you, to pick from
    L[#L + 1] = row('rev', d.rev) -- goes up whenever the profile changes, so the page knows to read it again
    L[#L + 1] = row('opts', d.chase and 1 or 0, d.low_hp and 1 or 0, d.low_hp_at)
    for _, r in ipairs(view.steps(d)) do L[#L + 1] = row('step', r.name, r.result, r.who or '', r.state) end
    for _, a in ipairs(d.abilities) do
        if a.known then L[#L + 1] = row('ja', a.name, a.on and 1 or 0, a.state) end
    end
    L[#L + 1] = row('have', unpack(d.have)) -- every ability this character can use right now, merits included
    for _, w in ipairs(d.weaponskills) do L[#L + 1] = row('skill', w.name, w.on and 1 or 0, w.props) end
    L[#L + 1] = row('modes', 'offense', d.offense_modes)
    L[#L + 1] = row('modes', 'weapon', d.weapon_modes)
    for _, l in ipairs(d.log) do L[#L + 1] = row('log', l.id, l.time, l.text) end
    return table.concat(L, '\n')
end

return view
