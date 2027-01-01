-- The fight window: one box with what you do, what your enemy does, the debuffs on it, and the skillchain with what can go on from it.
-- The Fight window tick in lib/mainbox.lua puts it in place of what the main box shows, and of the boxes with debuffs and enemy moves.
-- look() gathers it from the snapshot, text() writes it. Neither calls the game. lib/landed.lua and lib/movelog.lua tell it what enemies did.
local aggro = require('lib/aggro')
local attack = require('lib/attack')
local chain = require('lib/chain')
local history = require('lib/history')
local track = require('lib/track')
local fightbox = {}

local PAST = 5                  -- lines of what you and your enemy did
local FITS = 6                  -- lines under a heading
local LINKS = 3                 -- weaponskills under a skillchain
local YOU, FOE, DEBUFFS = 30, 30, 20 -- letters in each column
local AGE, NAME, RESULT = 5, 16, 9   -- letters in a line: how long ago, what, and what came of it
local KEPT = 60                 -- moves of enemies to remember
local ELEMENTS = {'Fire', 'Ice', 'Wind', 'Earth', 'Thunder', 'Water', 'Light', 'Dark'}
local MAGES = {WHM = true, BLM = true, RDM = true, SCH = true, GEO = true, SMN = true, BRD = true} -- these get what to magic burst, before the weaponskills

local given              -- res = the game's lists, outcome(target) = the damage and so on, from lib/diary.lua
local rows = {}          -- what enemies did: {id, name, result, kind = 'hurt', 'good' or nil, at}, the newest last
local latest             -- {id, name} of the enemy you had last
function fightbox.setup(g) given = g end
function fightbox.clear() rows, latest = {}, nil end

local function commas(n) return (('%d'):format(n):reverse():gsub('(%d%d%d)', '%1,'):reverse():gsub('^,', '')) end
local function cut(text, most) return #text > most and text:sub(1, most - 2) .. '..' or text end

------------------------------------------------------------------ what enemies did

local function add(row)
    rows[#rows + 1] = row
    if #rows > KEPT then table.remove(rows, 1) end
end

-- An enemy's move or spell went off. me = your id, who(id) = {name, enemy}
function fightbox.seen(a, me, now, who)
    local c = a.category
    if c ~= 3 and c ~= 4 and c ~= 11 or not a.targets[1] then return end
    local actor = who(a.actor_id)
    if not actor or not actor.enemy then return end
    local res = given.res
    local it = c == 4 and res.spells[a.param] or c ~= 4 and (a.param <= 256 and res.weapon_skills[a.param] or res.monster_abilities[a.param])
    if not it or not it.en then return end
    local row = {id = a.actor_id, name = it.en, result = '', at = now}
    local first = a.targets[1]
    if first.id ~= a.actor_id then row.result = cut((who(first.id) or {}).name or '', RESULT) end
    for _, t in ipairs(a.targets) do
        if t.id == me then
            local o = given.outcome(t)
            if o.hits == 0 and o.misses > 0 then row.result, row.kind = 'missed', nil
            elseif o.damage > 0 then row.result, row.kind, row.damage = commas(o.damage), 'hurt', o.damage
            else row.result = 'on you' end
        end
    end
    add(row)
end

-- lib/movelog.lua wrote down what one did to you, a moment later: which debuffs it gave you, or that it was stopped.
function fightbox.heard(x, now)
    if x.result == 'stopped' then return add({id = x.id, name = x.move, result = 'stopped', kind = 'good', at = now}) end
    if x.gave == '' then return end
    for i = #rows, 1, -1 do
        local r = rows[i]
        if r.id == x.id and r.name == x.move then
            local first, more = x.gave:match('^([^,]+)(,?)')
            if (r.damage or 0) < x.max / 10 then r.result, r.kind = cut(first, more ~= '' and RESULT - 1 or RESULT) .. (more ~= '' and '+' or ''), 'hurt' end -- a big hit says more than the debuff
            return
        end
    end
end

------------------------------------------------------------------ what there is to show

-- What an enemy is starting now: your target's, or else another one's that is aimed at you.
local function doing(target, now) -- target = {id}, or the one you had last
    local m = target and track.doing(target.id)
    if m and not m.state and now <= m.till then return {name = m.name, on = m.on and 'on ' .. m.on or '', left = m.left} end
    for _, o in ipairs(track.moves(now)) do
        if o.me and not o.state and not (target and o.id == target.id) then return {name = o.name, on = 'other mob'} end
    end
end

-- The open skillchain: {name, step, wait or go or burst = seconds, elements, links = {{name, level, result, next}}, more}
local function link(s, ctx)
    local c = s.chain
    if not c then return end
    local out = {name = c.made or table.concat(c.props, ', '), step = c.step}
    if c.made then
        local list = {}
        for _, e in ipairs(ELEMENTS) do if attack.ELEMENTS[c.made] and attack.ELEMENTS[c.made][e] then list[#list + 1] = e end end
        out.elements = table.concat(list, ', ')
    end
    local over = c.closed or s.now >= c.close_at
    if c.made and s.now < c.burst_until and (over or MAGES[s.player.main_job]) then
        out.burst = c.burst_until - s.now
        return out
    end
    if over then return end
    if s.now < c.open_at then out.wait = c.open_at - s.now else out.go = c.close_at - s.now end
    local pick = ctx.live and ctx.path[1] and ctx.path[1].name
    out.links = {}
    for i, w in ipairs(s.all_ws) do
        local result, level = chain.link_ws(c.props, w, c.step, {broken = s.broken, aeonic_from = s.aeonic_from})
        if result then out.links[#out.links + 1] = {name = w.name, result = result, level = level, next = w.name == pick, i = i} end
    end
    table.sort(out.links, function(a, b)
        if a.next ~= b.next then return a.next end
        if a.level ~= b.level then return a.level > b.level end
        return a.i < b.i
    end)
    return out
end

-- s = the snapshot, ctx = what brain.decide found, note = what AutoPilot is doing, in words.
function fightbox.look(s, ctx, note)
    local now, t = s.now, s.target
    local d = {tp = s.tp, mpp = (s.player.vitals.max_mp or 0) > 0 and s.mpp or nil, note = note, acts = history.recent(PAST), now = now, moves = {}, debuffs = {}, more = 0}
    if t then
        latest = {id = t.id, name = t.name}
        d.hpp, d.debuffs = t.hpp, track.foe(t.id, now)
        for _, m in ipairs(s.enemies) do if m.id ~= t.id and aggro.on(m.id, s.party.ids, now) then d.more = d.more + 1 end end
    end
    d.foe, d.doing = latest and latest.name, doing(latest, now)
    for i = #rows, 1, -1 do
        if latest and rows[i].id == latest.id and #d.moves < PAST then d.moves[#d.moves + 1] = rows[i] end
    end
    d.chain = t and link(s, ctx) or nil
    return d
end

------------------------------------------------------------------ in words

local COLOR = {good = '120,230,140', bad = '255,135,135', dim = '170,170,170', gold = '255,200,90', info = '130,200,255', head = '185,200,210', white = '255,255,255',
    act = '255,140,255'} -- only for what an enemy is doing now

-- A line is a list of {words, color}, so its length is known without the colors in it.
local function width(line) local n = 0 for _, p in ipairs(line) do n = n + #p[1] end return n end
local function paint(line)
    local out = {}
    for i, p in ipairs(line) do out[i] = p[1]:find('%S') and '\\cs(' .. COLOR[p[2] or 'white'] .. ')' .. p[1] .. '\\cr' or p[1] end
    return (table.concat(out))
end

local function ago(seconds)
    if seconds < 100 then return ('%ds'):format(math.max(0, seconds)) end
    return seconds < 6000 and ('%dm'):format(seconds / 60) or '>1h'
end
local function clock(left) return left >= 60 and ('%d:%02d'):format(math.floor(left / 60), math.floor(left % 60)) or ('%d'):format(math.floor(left)) end

local function past(age, name, result, color, grey)
    return {{('%3s  '):format(ago(age)), 'dim'}, {('%-' .. NAME .. 's'):format(cut(name, NAME)), grey and 'dim' or 'white'}, {('%' .. RESULT .. 's'):format(cut(result, RESULT)), grey and 'dim' or color}}
end

-- One text on at most two lines, as what AutoPilot waits for can be long.
local function wrap(text, most)
    if #text <= most then return {text} end
    local first = text:sub(1, most + 1):match('^(.+)%s') or text:sub(1, most)
    return {first, cut((text:sub(#first + 1):gsub('^%s+', '')), most)}
end

-- What AutoPilot is doing, without what the skillchain lines say already. The words it starts from are in lib/brain.lua.
local function brief(note)
    local ws = note:match('^Weaponskill, (.+)$')
    if ws then return 'Using ' .. (ws:match('step %d+: (.-) for ') or ws:match('step %d+: ([^:]+)') or ws:match('opening with ([^:]+)') or ws:match('^[^:]+')) end
    if note:find('^Window opens in') then return 'Waiting for the chain' end
    return note:match('^Need 1000 TP') or note:match('^Building TP to %d+') or note
end

-- What came of something you did, in the few letters there is room for: the damage, the HP, or who it was on.
local function short(result) return result:match('[%d,]+ HP$') or result:match('^([%d,]+) on %d+$') or result end

local function you(d)
    local L = {{{'YOU', 'head'}, {'  TP ' .. commas(d.tp)}, {d.mpp and ('  MP %d%%'):format(d.mpp) or ''}}}
    for i, words in ipairs(wrap(brief(d.note or ''), YOU - AGE)) do L[#L + 1] = {{i == 1 and 'Now  ' or '     ', 'good'}, {words, 'good'}} end
    for _, a in ipairs(d.acts) do
        if #L <= FITS then L[#L + 1] = past(d.now - a.at, a.name, short(a.result), a.bad and 'bad' or 'white') end
    end
    return L
end

local function foe(d)
    local there = d.hpp ~= nil
    local about = there and ('  %d%%'):format(d.hpp) or ''
    local more = d.more > 0 and '  +' .. d.more or ''
    local name = not d.foe and 'NO ENEMY' or (there and '' or 'LAST: ') .. d.foe:upper()
    local L = {{{cut(name, FOE - #about - #more), there and 'head' or 'dim'}, {about}, {more, 'dim'}}, {}}
    if d.doing then
        L[2] = {{'Now  ', 'act'}, {('%-' .. NAME .. 's'):format(cut(d.doing.name, NAME)), 'act'}, {('%' .. RESULT .. 's'):format(cut(d.doing.on, RESULT)), 'act'}}
    end
    for _, m in ipairs(d.moves) do L[#L + 1] = past(d.now - m.at, m.name, m.result, m.kind == 'hurt' and 'bad' or m.kind or 'dim', not there) end
    return L
end

-- A ~ is a guess, as the game only tells when your own wear off.
local function debuffs(d)
    local L = {{{'DEBUFFS', 'head'}}}
    for i, b in ipairs(d.debuffs) do
        if i == FITS and #d.debuffs > FITS then L[#L + 1] = {{('+%d more'):format(#d.debuffs - i + 1), 'dim'}} break end
        local left = not b.left and '?' or b.left <= 0 and 'soon' or (b.mine and '' or '~') .. clock(b.left)
        local soon = b.left and b.left < 10
        L[#L + 1] = {{('%-13s'):format(cut(b.name, 13))}, {('%7s'):format((soon and '! ' or '') .. left), soon and 'bad' or b.left and b.left < 30 and 'gold' or b.left and 'white' or 'dim'}}
    end
    if not L[2] then L[2] = {{'-', 'dim'}} end
    return L
end

-- Always as many lines, so the window doesn't jump.
local function skillchain(d)
    local c, L = d.chain, {}
    if not c then L[1] = {{'SKILLCHAIN  ', 'head'}, {'-', 'dim'}}
    elseif c.burst then L[1] = {{'SKILLCHAIN  ', 'head'}, {('BURST %.1fs'):format(c.burst), 'good'}, {'   ' .. c.name}, {'   ' .. c.elements, 'info'}}
    else
        L[1] = {{'SKILLCHAIN  ', 'head'}, c.wait and {('WAIT %.1fs'):format(c.wait), 'bad'} or {('GO %.1fs'):format(c.go), 'good'}, {'   ' .. c.name}, {'   step ' .. c.step, 'dim'}}
        for i = 1, math.min(LINKS, #c.links) do
            local w = c.links[i]
            local line = {{(w.next and ' >  ' or '    ') .. ('%-19s'):format(cut(w.name, 18)), w.next and 'good' or 'white'}, {('Lv.%d %s'):format(w.level, w.result)}}
            if w.next then line[3] = {brief(d.note or ''):find('Using ' .. w.name, 1, true) and '   USING' or '   NEXT', 'good'} end
            if i == LINKS and #c.links > LINKS then line[#line + 1] = {('   +%d more'):format(#c.links - LINKS), 'dim'} end
            L[#L + 1] = line
        end
        if #c.links == 0 then L[2] = {{'    nothing of yours goes on from this', 'dim'}} end
    end
    for i = #L + 1, LINKS + 1 do L[i] = {{' '}} end
    return L
end

-- top = {on, job, setup, hunter}, what the first line says. d = from look().
function fightbox.text(top, d)
    local first = {{'AutoPilot ', 'gold'}, top.on and {'ON', 'good'} or {'OFF', 'bad'}, {'  ' .. top.job, 'info'}}
    if not top.on then
        first[4] = {'      //ap on to start', 'dim'}
        return paint(first)
    end
    if (top.setup or '') ~= '' then first[#first + 1] = {'  ' .. top.setup, 'info'} end
    if (top.hunter or '') ~= '' then first[#first + 1] = {'  TH ' .. top.hunter, 'gold'} end
    local L, columns = {paint(first)}, {{you(d), YOU}, {foe(d), FOE}, {debuffs(d), DEBUFFS}}
    for i = 1, FITS + 1 do
        local line = {}
        for n, c in ipairs(columns) do
            local part = c[1][i] or {}
            for _, p in ipairs(part) do line[#line + 1] = p end
            if n < #columns then
                line[#line + 1] = {(' '):rep(c[2] - width(part))}
                line[#line + 1] = {'  |  ', 'dim'}
            end
        end
        L[#L + 1] = paint(line)
    end
    L[#L + 1] = ' '
    for _, line in ipairs(skillchain(d)) do L[#L + 1] = paint(line) end
    return table.concat(L, '\n')
end

return fightbox
