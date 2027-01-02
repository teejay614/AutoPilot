-- Turns the current state into text: the in-game overlay and the messages for the browser page.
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

local GROUPS = {songs = 'Songs', rolls = 'Rolls', geo = 'Geomancy', runes = 'Runes', dispel = 'Dispel', react = 'Reactions', curaga = 'Curaga', topup = 'Top up', buffs_high = 'Buffs high', buffs_low = 'Buffs low', cures = 'Cures', removal = 'Status normal', removal_high = 'Status high', removal_low = 'Status low', cura = 'Cura', waltz = 'Waltzes', blue = 'Blue cures', raise = 'Raise', medicine = 'Medicine', food = 'Food', trusts = 'Trusts',
    abilities = 'Abilities', burst = 'Magic bursts', weaponskills = 'Weaponskills', debuffs = 'Debuffs', debuffs_high = 'Debuffs high', debuffs_low = 'Debuffs low', buffs = 'Buffs', combat = 'Combat'}

-- The abilities that are on and that this job has, each once: yours in their order, then the ones that help your magic, like Light Arts.
-- p = the profile as it is used, have = the names of every ability you have now.
function view.abilities(p, have)
    local can, out = {}, {}
    for _, name in ipairs(have) do can[name] = true end
    local function add(name)
        if can[name] then out[#out + 1], can[name] = name, nil end
    end
    for _, a in ipairs(p.abilities) do if a.on then add(a.name) end end
    for _, name in ipairs(p.magic.helpers.on and p.magic.helpers.list or {}) do add(name) end
    return out
end

-- Names one after the other, on lines short enough to keep the box narrow.
local WIDE, INDENT = 44, '    '
local function lines_of(names)
    local L = {}
    for i, name in ipairs(names) do
        local word, line = name .. (names[i + 1] and ',' or ''), L[#L]
        if line and #line + 1 + #word <= WIDE then L[#L] = line .. ' ' .. word else L[#L + 1] = INDENT .. word end
    end
    return L
end

-- What the game box shows: always what it is doing, and what you ticked: shows = {list, names, chain, timers, history}, see lib/mainbox.lua.
function view.overlay(d, shows)
    local L = {paint('head', 'AutoPilot ') .. (d.gm and paint('bad', 'STOPPED') .. paint('dim', '  //ap gm ok after you answered') or d.fights == false and '' or d.on and paint('good', 'ON') or paint('bad', 'OFF') .. paint('dim', '  //ap on to start')) .. ((d.setup or '') ~= '' and paint('info', '  ' .. d.setup) or '') .. ((d.hunter or '') ~= '' and paint('head', '  TH ' .. d.hunter) or '')}
    if d.fishing and d.fishing.on then L[#L + 1] = paint('info', d.fishing.line)
    elseif d.on then L[#L + 1] = paint('info', d.note) end
    if d.fights == false and d.craft and d.craft.on then L[#L + 1] = paint('info', d.craft.line) end -- without Fighting the box is only there for this
    if d.route and d.route[1] == 'record' then L[#L + 1] = paint('info', ('Recording %s, %s'):format(d.route[2], d.route[3])) end
    for _, h in ipairs(shows.history and d.history or {}) do -- what you did, the newest at the bottom
        L[#L + 1] = paint('dim', h.time) .. ' ' .. paint('info', h.name) .. (h.result ~= '' and '  ' .. paint(h.bad and 'bad' or 'good', h.result) or '')
    end
    local fishing = d.fishing and d.fishing.on
    if fishing and shows.list then L[#L + 1] = paint('good', ' >  Fishing') .. paint('info', '  ' .. (d.fishing.about or '')) .. '\n    ' .. paint('info', d.fishing.bait or '') .. '\n    ' .. paint('dim', d.fishing.skill or '') end
    local timed = {} -- the ones that get a line of their own further down
    for _, a in ipairs(shows.timers and d.abilities or {}) do if a.known and a.on then timed[a.name] = true end end
    for i, w in ipairs(shows.list and d.working or {}) do -- {group, what it is up to, why it is held back, the names to put under it}
        local name = ('%2d  %-13s'):format(i, GROUPS[w[1]])
        if fishing then L[#L + 1] = paint('dim', name .. '  waits') -- nothing else may act while you fish
        elseif w[3] then L[#L + 1] = paint('bad', name .. '  held: ' .. w[3])
        else L[#L + 1] = paint('good', w[2] and name or name:match('^(.-)%s*$')) .. (w[2] and paint('dim', '  ' .. w[2]) or '')
            local names = {}
            for _, name in ipairs(shows.names and w[4] or {}) do if not timed[name] then names[#names + 1] = name end end
            for _, line in ipairs(lines_of(names)) do L[#L + 1] = paint('dim', line) end
        end
    end
    if shows.list and d.on and not fishing and d.working and #d.working == 0 and not (d.show and d.show.plan) then L[#L + 1] = paint('head', 'Nothing is switched on. Type //ap ui to choose') end
    local steps = view.steps(d)
    if shows.chain and d.on and steps[1] and steps[1].state == 'done' then -- only while a chain is going
        for i, r in ipairs(steps) do
            local line = r.name .. (i > 1 and '  ' .. r.result or '')
            if r.state == 'done' then L[#L + 1] = paint('good', ' Done  ' .. line)
            elseif r.state == 'next' then L[#L + 1] = paint('head', ' Next  ' .. line)
            else L[#L + 1] = paint('dim', ' Then  ' .. line) end
        end
    end
    if shows.timers then
        for _, a in ipairs(d.abilities) do
            if a.known and a.on then
                local c = a.state == 'active' and 'good' or a.state == 'ready' and 'info' or 'dim'
                L[#L + 1] = paint(c, (' %-17s %s'):format(a.name, a.state))
            end
        end
    end
    return table.concat(L, '\n')
end

-- The smaller boxes. Each returns its text, or nil when there is nothing to show.
local ELEMENT = {Fire = '255,110,90', Ice = '150,225,255', Wind = '110,235,140', Earth = '205,165,95', Thunder = '205,140,255', Water = '110,165,255', Light = '255,255,225', Dark = '175,145,205'}
local function tint(rgb, text) return '\\cs(' .. rgb .. ')' .. text .. '\\cr' end
local function clock(left) return left >= 60 and ('%d:%02d'):format(math.floor(left / 60), math.floor(left % 60)) or ('%d'):format(math.floor(left)) end

-- foe = {name, hpp, list}. Yours are white, others are grey with the name of who cast it, and the time turns red when it is nearly over.
-- A ~ before the time of someone else's is a guess: the game only tells you when your own wear off.
function view.foe(foe)
    if not foe or #foe.list == 0 then return end
    local L = {paint('head', foe.name) .. paint('dim', (' %d%%'):format(foe.hpp))}
    for _, d in ipairs(foe.list) do
        local left = d.left and (d.mine and '' or '~') .. clock(d.left)
        local time = not d.left and paint('dim', '    ?') or d.left <= 0 and paint('bad', ' soon') or paint(d.left < 10 and 'bad' or d.left < 30 and 'head' or 'good', ('%5s'):format(left))
        local name = ('%-16s'):format(d.name)
        L[#L + 1] = time .. '  ' .. (d.mine and name .. '  you' or paint('dim', name .. (d.by and '  ' .. d.by or '')))
    end
    return table.concat(L, '\n')
end

-- Whether your target may die yet, from sortie.line.
function view.sortie(word, count, why)
    if not word then return end
    return paint(word == 'OK TO KILL' and 'good' or word == 'HOLDING' and 'bad' or 'head', ('%-11s'):format(word)) .. '  ' .. count .. (why and paint('dim', '  ' .. why) or '')
end

-- list = from colure.list. A time with ~ is a guess: the game doesn't tell how long an Indi spell on someone else has left.
function view.geo(list)
    if not list then return end
    local L = {paint('head', 'Geomancy')}
    for _, g in ipairs(list) do
        local line = ('%-8s'):format(g.kind)
        if g.ready then L[#L + 1] = paint(g.ready > 0 and 'dim' or 'info', line .. (g.ready > 0 and 'ready in ' .. clock(g.ready) or 'ready'))
        elseif not g.name then L[#L + 1] = paint('dim', line .. 'none')
        else
            local n, state = g.hpp or g.left, ''
            if g.hpp then state = ('%d%% HP'):format(g.hpp)
            elseif n then state = n <= 0 and 'soon' or (g.about and '~' or '') .. clock(n) end
            local color = not n and 'dim' or g.hpp and (n < 25 and 'bad' or n < 50 and 'head' or 'good') or not g.hpp and (n < 15 and 'bad' or n < 45 and 'head' or 'good')
            L[#L + 1] = line .. ('%-16s '):format(g.name) .. paint('info', ('%-17s '):format(g.does or '')) .. paint(color, ('%-7s'):format(state)) .. (g.on and '  on ' .. g.on or '') .. (g.far and paint('dim', ('  %.0f yalms'):format(g.far)) or '')
        end
    end
    return table.concat(L, '\n')
end

-- c = from countdown.list. What is on you turns red when it is nearly over, a recast turns white when it is nearly ready.
function view.countdown(c)
    local L = {}
    local function part(title, list, color)
        if #list == 0 then return end
        L[#L + 1] = paint('head', title)
        for _, x in ipairs(list) do L[#L + 1] = paint(color(x.left), ('%6s'):format(clock(x.left))) .. '  ' .. x.name end
    end
    part('On you', c.buffs, function(left) return left < 15 and 'bad' or left < 45 and 'head' or 'good' end)
    part('Ready in', c.recasts, function(left) return left < 10 and 'info' or 'dim' end)
    return #L > 0 and table.concat(L, '\n') or nil
end

-- list = from supplies.short. Red is out, yellow is nearly out.
function view.supplies(list)
    if #list == 0 then return end
    local L = {paint('head', 'Running low')}
    for _, x in ipairs(list) do L[#L + 1] = paint(x.count == 0 and 'bad' or 'head', ('%5s'):format(x.count == 0 and 'out' or x.count)) .. '  ' .. x.name end
    return table.concat(L, '\n')
end

-- list = from track.box, with note = what a move does, in a few words.
function view.moves(list)
    if #list == 0 then return end
    local L = {}
    for _, m in ipairs(list) do
        if m.over then L[#L + 1] = paint('dim', m.who .. '  ' .. m.name .. (m.state == 'done' and ' went off' or m.state and ' was stopped' or ''))
        else
            L[#L + 1] = m.who .. '  ' .. tint(ELEMENT[m.element] or COLOR.head, m.name) .. (m.on and paint(m.me and 'bad' or 'dim', '  on ' .. m.on) or '') .. (m.left and paint('info', ('  %.0fs'):format(math.ceil(m.left))) or '')
        end
        if m.note then L[#L + 1] = paint(m.over and 'dim' or 'info', '   ' .. m.note) end
    end
    return table.concat(L, '\n')
end

-- list = {{name, effects = from track.party}}. Red stops them from acting, yellow is something you can remove.
function view.party(list)
    local L = {}
    for _, m in ipairs(list) do
        if #m.effects > 0 then
            local names = {}
            for _, e in ipairs(m.effects) do names[#names + 1] = paint(e.danger and 'bad' or e.cure and 'head' or 'dim', e.name .. (e.aura and ' (aura)' or '')) end
            L[#L + 1] = ('%-12s '):format(m.name:sub(1, 12)) .. table.concat(names, ', ')
        end
    end
    return #L > 0 and paint('info', 'Party debuffs') .. '\n' .. table.concat(L, '\n') or nil
end

-- What is switched on, in the order it goes in. held = what is being held back and why, from support.holds.
local FIGHTS = {off = 'you attack', target = 'your target', party = "party's fights", assist = 'assist', list = 'your list', any = 'any enemy'}
local function level(p, name, kind) -- is this level on, with something in it?
    local b = p.magic[kind or 'buffs']
    if not b.on or b[name] == false then return false end
    for _, x in ipairs(b.list) do if x.on and (x.level or 'normal') == name then return true end end
    return false
end
local PLAN = {
    curaga = {'Curaga', function(p) local c = p.magic.cures return c.on and c.group, c.group_count .. ' below ' .. c.group_hpp .. '%' end, 'healing'},
    topup = {'Top up', function(p) local c = p.magic.cures return c.on and c.top, 'below ' .. c.top_hpp .. '%, MP over ' .. c.top_mpp .. '%' end, 'healing'},
    buffs_high = {'Buffs high', function(p) return level(p, 'high') end, 'buffs'},
    buffs_low = {'Buffs low', function(p) return level(p, 'low') end, 'buffs'},
    cures = {'Cures', function(p) return p.magic.cures.on, 'below ' .. p.magic.cures.hpp .. '%' end, 'healing'},
    removal_high = {'Status high', function(p) return level(p, 'high', 'removal') end, 'healing'},
    removal = {'Status normal', function(p) return level(p, 'normal', 'removal') end, 'healing'},
    removal_low = {'Status low', function(p) return level(p, 'low', 'removal') end, 'healing'},
    cura = {'Cura', function(p)
        local c, alone = p.magic.cura, p.magic.cures.on and require('lib/magic').misery_alone(p)
        return c.on or alone, c.group_count .. ' below ' .. c.group_hpp .. '%' .. ((c.misery or not c.on) and ', with Misery' or '')
    end, 'healing'},
    waltz = {'Waltzes', function(p) return p.magic.waltz.on, 'below ' .. p.magic.waltz.hpp .. '%' end, 'healing'},
    blue = {'Blue cures', function(p) return p.magic.blue.on, 'below ' .. p.magic.blue.hpp .. '%' end, 'healing'},
    songs = {'Songs', function(p) return p.magic.songs.on, table.concat(p.magic.songs.list, ', ') end, 'buffs'},
    rolls = {'Rolls', function(p) return p.magic.rolls.on, (table.concat(p.magic.rolls.list, ', '):gsub(' Roll', '')) end, 'buffs'},
    geo = {'Geomancy', function(p) local g, t = p.magic.geo, {}
        if g.indi ~= '' then t[1] = 'Indi-' .. g.indi end
        if g.geo ~= '' then t[#t + 1] = 'Geo-' .. g.geo end
        if g.entrust ~= '' and g.entrust_to ~= '' then t[#t + 1] = g.entrust .. ' on ' .. g.entrust_to end
        return g.on, table.concat(t, ', ') end},
    runes = {'Runes', function(p) return p.magic.runes.on, table.concat(p.magic.runes.list, ', ') end, 'abilities'},
    dispel = {'Dispel', function(p) return p.magic.dispel.on end, 'attack'},
    raise = {'Raise', function(p) return p.magic.raise.on end, 'healing'},
    medicine = {'Medicine', function(p) return p.medicine.on end},
    food = {'Food', function(p) return p.medicine.food end},
    trusts = {'Trusts', function(p) return require('lib/trustpresets').on(p.trusts) end},
    abilities = {'Abilities', function(p) return p.priority.abilities and not (p.away and p.away.abilities) end, 'abilities'},
    burst = {'Magic bursts', function(p) return p.magic.burst.on, 'up to ' .. p.magic.burst.count end, 'attack'},
    weaponskills = {'Weaponskills', function(p) return p.ws.on, 'at ' .. p.ws.tp .. ' TP' end, 'weaponskills'},
    debuffs_high = {'Debuffs high', function(p) return level(p, 'high', 'debuffs') end, 'attack'},
    debuffs = {'Debuffs', function(p) return level(p, 'normal', 'debuffs') end, 'attack'},
    debuffs_low = {'Debuffs low', function(p) return level(p, 'low', 'debuffs') end, 'attack'},
    buffs = {'Buffs', function(p) return level(p, 'normal') end, 'buffs'},
    combat = {'Combat', function(p) return p.priority.combat and not (p.away and p.away.combat), FIGHTS[p.move.engage] .. (p.move.run and ', runs in' or '') end, 'fights'},
}
-- What to say about one of them, and why it is held back, if it is.
function view.about(p, g, held)
    local x = PLAN[g]
    local _, about = x[2](p)
    return about, x[3] and held and held[x[3]] or nil
end
function view.active(p, g) return (PLAN[g][2](p)) end
function view.plan(p, on, held)
    local L, n = {paint('head', 'What is on') .. (on and '' or paint('dim', '  Auto is off'))}, 0
    local rules = 0
    for _, r in ipairs(p.react and p.react.on and p.react.rules or {}) do if r.on then rules = rules + 1 end end
    if rules > 0 then L[#L + 1] = (on and paint('good', ' 0. Reactions    ') or ' 0. Reactions    ') .. paint('dim', ' ' .. rules .. (rules == 1 and ' move' or ' moves') .. ', before everything') end
    for _, g in ipairs(p.priority.order) do
        local x = PLAN[g]
        local active, about = x[2](p)
        if active then
            n = n + 1
            local why = x[3] and held and held[x[3]]
            local name = ('%2d. %-13s'):format(n, x[1])
            L[#L + 1] = why and paint('bad', name .. ' held: ' .. why) or (on and paint('good', name) or name) .. (about and paint('dim', ' ' .. about) or '')
        end
    end
    if n == 0 then L[#L + 1] = paint('dim', 'Nothing is switched on') end
    return table.concat(L, '\n')
end

-- What the boxes show while you are placing them. The priority box shows the real thing.
view.SAMPLES = {
    foe = view.foe({name = 'Target debuffs', hpp = 72, list = {{name = 'Paralyze II', left = 8, mine = true}, {name = 'Slow II', left = 95, mine = true}, {name = 'Dia III', left = 24, by = 'Joachim'}}}),
    moves = view.moves({{who = 'Enemy moves', name = 'Blizzard IV', element = 'Ice', on = 'you', me = true, left = 3}, {who = 'Goblin', name = 'Bomb Toss', note = 'Fire damage, area', over = true, state = 'done'}}),
    geo = view.geo({{kind = 'Indi', name = 'Indi-Fury', does = 'Attack +', on = 'you', left = 154}, {kind = 'Luopan', name = 'Geo-Frailty', does = 'Defense -', on = 'Test Crab', hpp = 72, far = 8}, {kind = 'Entrust', name = 'Indi-Haste', does = 'Attack speed +', on = 'Joachim', left = 41, about = true}}),
    countdown = view.countdown({buffs = {{name = 'Haste', left = 38}, {name = 'Protect', left = 1604}}, recasts = {{name = 'Provoke', left = 7}, {name = 'Berserk', left = 212}}}),
    sortie = view.sortie('HOLDING', '2 of 6', 'Upheaval could kill it'),
    supplies = view.supplies({{name = 'Throwing Tomahawks', count = 0}, {name = 'Echo Drops', count = 2}}),
    party = view.party({{name = 'You', effects = {{name = 'Silence', danger = true}, {name = 'Poison', cure = true}}}, {name = 'Joachim', effects = {{name = 'Bio', cure = true, aura = true}, {name = 'Defense Down'}}}}),
}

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
    if d.version then L[#L + 1] = row('version', d.version) end -- the one that runs, for the Release notes page
    L[#L + 1] = row('state', d.on and 1 or 0, d.tp, d.hpp, d.engaged and 1 or 0, d.target, d.target_hpp, d.note)
    if d.mpp then L[#L + 1] = row('mp', d.mpp) end
    L[#L + 1] = row('gear', d.weapon, d.gear, d.gear_weapon, d.gear_linked and 1 or 0, d.weapon_skill, d.ranged_skill)
    L[#L + 1] = row('ws', d.ws_on and 1 or 0, d.ws_tp)
    L[#L + 1] = row('chain', d.mode, d.start_tp, d.window, d.custom_note)
    L[#L + 1] = row('trustnote', d.trust_note)
    if d.trust_party then L[#L + 1] = row('trustfrom', d.trust_party.from, d.trust_party.on and 1 or 0, d.trust_party.name, d.trust_party.every and 1 or 0) end -- this job's own list, or the preset
    L[#L + 1] = row('magicnote', d.magic_note)
    L[#L + 1] = row('castable', unpack(d.castable)) -- buffs these jobs can cast right now
    for _, m in ipairs(d.members) do -- who you can pick for a buff, without you
        if not m.me and not m.ally then L[#L + 1] = row('member', m.name, m.trust and 'trust' or 'player') end
    end
    L[#L + 1] = row('leader', tostring(d.leader_id)) -- what the game says about your party, for finding problems
    for _, p in ipairs(d.slots or {}) do L[#L + 1] = row('slot', unpack(p)) end
    for _, t in ipairs(d.trusts) do L[#L + 1] = row('trust', t.name, t.state) end
    for _, m in ipairs(d.medicine) do L[#L + 1] = row('item', m.name, m.count, m.state) end
    for _, n in ipairs(d.party) do L[#L + 1] = row('party', n) end -- trusts that are out right now
    for _, m in ipairs(d.seen or {}) do L[#L + 1] = row('seen', m.who, m.name, m.spell and 'spell' or 'move', d.did and d.did(m.who, m.name) or '') end -- what enemies have used
    for _, m in ipairs(d.suggest or {}) do L[#L + 1] = row('suggest', m.who, m.name, m.act, m.why, m.log and 'log' or '') end -- from lib/suggest.lua
    for _, n in ipairs(d.no_move or {}) do L[#L + 1] = row('nomove', n) end -- rules for a move the game doesn't have
    L[#L + 1] = row('fishing', d.fishing.on and 1 or 0, d.fishing.line, d.fishing.today, d.fishing.rev, d.fishing.skill, d.fishing.log)
    for i = #d.fishing.ups, math.max(1, #d.fishing.ups - 49), -1 do -- newest first
        local up = d.fishing.ups[i]
        L[#L + 1] = row('skillup', up.time, ('%.1f'):format(up.amount / 10), up.what)
    end
    for _, key in ipairs(d.displays or {}) do L[#L + 1] = row('show', key, d.show[key] and 1 or 0) end -- see lib/displays.lua
    for _, f in ipairs(d.uses or {}) do L[#L + 1] = row('use', f[1], f[2] and 1 or 0) end -- the features in them
    for _, x in ipairs(d.every or {}) do L[#L + 1] = row('every', x[1], x[2] and 1 or 0, x[3] and 1 or 0) end -- see lib/everyjob.lua
    if d.every_low then L[#L + 1] = row('everylow', d.every_low.hpp, d.every_low.restore, d.every_low.mode) end
    for _, p in ipairs(d.parts or {}) do L[#L + 1] = row('part', p[1], p[2] and 1 or 0) end -- see lib/parts.lua. The switches above keep what you chose
    if d.chosen ~= nil then L[#L + 1] = row('chosen', d.chosen and 1 or 0) end -- 0: somebody new, who hasn't chosen what to use yet
    if d.replace ~= nil then L[#L + 1] = row('replace', d.replace and 1 or 0) end -- closes the separate addons it does the work of
    if d.gearswap ~= nil then L[#L + 1] = row('show', 'gearswap', d.gearswap and 1 or 0) end -- the built-in GearSwap
    if d.callout ~= nil then L[#L + 1] = row('show', 'callout', d.callout and 1 or 0) end -- ailments in party chat
    L[#L + 1] = row('hunter', d.hunter or '') -- Treasure Hunter on your target, once the game has said it
    L[#L + 1] = row('zone', d.zone or '')
    L[#L + 1] = row('camp', d.camp) -- yalms from your camp, if there is one
    L[#L + 1] = row('route', unpack(d.route or {})) -- the route you walk or record, see route.brief
    L[#L + 1] = row('pulls', unpack(d.pulls or {})) -- what you could pull with on these jobs
    for _, m in ipairs(d.near) do L[#L + 1] = row('near', m.id, m.name, m.yalms) end -- enemies around you, to pick from
    L[#L + 1] = row('features', 'config', 'each_burst', 'boxes', 'food', 'wait', 'elemental', 'react', 'movenotes', 'roles', 'lists', 'pull', 'route', 'tools', 'own', 'fit', 'best', 'bait', 'fishmarket', 'craftmarket', 'crafting', 'craft', 'met', 'nms', 'hunts', 'nmlist', 'mobid', 'lasts', 'overkill', 'damage', 'diary', 'gil', 'runprices', 'trends', 'pricehistory', 'auctions', 'currencies', 'contest', 'duties', 'journal', 'besieged', 'watch', 'logbook', 'worn', 'setups', 'startlist', 'trustpresets', 'needs', 'layouts') -- what this version can do, for the page
    L[#L + 1] = row('overlay', d.overlay, d.show.foe and 1 or 0, d.show.moves and 1 or 0, d.show.party and 1 or 0, d.placing and 1 or 0, d.show.plan and 1 or 0, d.show.geo and 1 or 0, d.show.countdown and 1 or 0, d.box_shows, d.box_history, d.fight_tall and 1 or 0, d.fight_gear and 1 or 0, d.fight_equipment and 1 or 0,
        d.fight_taken and 1 or 0, d.fight_heals and 1 or 0, d.fight_shape or 'wide', d.chain_stays or 5, d.fight_apart and 1 or 0, d.arranged and 1 or 0)
    L[#L + 1] = row('cards', d.fight_same and 1 or 0, d.fight_low and 1 or 0, d.fight_points and 1 or 0, d.fight_buffs and 1 or 0, d.fight_now and 1 or 0) -- whether the cards of the fight window are all the same size, have what you
        -- are low on, have your points on the first line, and have your party's buffs
    L[#L + 1] = row('setups', d.setup or '', unpack(d.setups or {})) -- the profile in use, '' for Main, and the others there are for this job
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
