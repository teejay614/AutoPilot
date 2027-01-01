-- The fight window: one box with what you do, what your enemy does, the debuffs on it and on your party, and the skillchain with what can go on from it.
-- The Fight window tick in lib/mainbox.lua puts it in place of what the main box shows, and of the boxes with debuffs, enemy moves and party debuffs.
-- It comes in three shapes: a wide strip of eight lines, for on top of your chat, a tall box, and a small one that is in lib/smallbox.lua.
-- look() gathers it from the snapshot, text() writes it. Neither calls the game. lib/landed.lua and lib/movelog.lua tell it what enemies did.
local aggro = require('lib/aggro')
local attack = require('lib/attack')
local chain = require('lib/chain')
local history = require('lib/history')
local track = require('lib/track')
local fightbox = {}

local PAST = 5                  -- lines of what you and your enemy did
local FITS = 6                  -- lines under a heading
-- Letters in a line: how long ago, what, and what came of it. Then in each column. gap goes between them.
local TALL = {age = 5, name = 16, result = 9, you = 30, foe = 30, debuff = 13, left = 7, gap = '  |  '}
local WIDE = {age = 5, name = 14, short = 13, result = 8, you = 27, foe = 26, debuff = 12, left = 7} -- short: the name of an enemy's move
local SCORES, CHAIN, GEAR = 21, 29, 18 -- and in the scoreboard, and the skillchain and your gear in the wide one
local PARTY, NAME = 21, 8       -- and the debuffs on your party in the wide one, with the letters of a name in it
local ACROSS = 90               -- the whole tall one
-- The wide one with everything in it: seven gaps, see lib/strip.lua
fightbox.LETTERS = WIDE.you + WIDE.foe + WIDE.debuff + WIDE.left + PARTY + 2 * SCORES + CHAIN + GEAR + 7 * 2.5
-- And of each column, for lib/arrange.lua. supplies is the box of what you are low on.
fightbox.BUFFS = 25
fightbox.ACROSS = {you = WIDE.you, foe = WIDE.foe, debuffs = WIDE.debuff + WIDE.left, party = PARTY, damage = SCORES, taken = SCORES, chain = CHAIN, points = SCORES, gear = GEAR, buffs = fightbox.BUFFS, supplies = SCORES}
-- With every card the same size: letters across, which fits eight beside each other at 1920, and lines.
fightbox.SAME, fightbox.DEEP = 25, 8
local NARROW = {age = 4, result = 8, you = 25, foe = 25, debuff = 12, left = 7, tight = true} -- and then the name gets what the result leaves
-- The same as ACROSS, for when they are. What you are low on is not one of them.
function fightbox.across(same)
    if not same then return fightbox.ACROSS end
    local out = {}
    for key, n in pairs(fightbox.ACROSS) do out[key] = key == 'supplies' and n or fightbox.SAME end
    return out
end
fightbox.DEALT, fightbox.HURT, fightbox.HEALED = 5, 3, 2 -- names with the most damage, damage taken and healed. The tall one has three for damage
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
    if first.id ~= a.actor_id then row.result = cut((who(first.id) or {}).name or '', TALL.result) end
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
            if (r.damage or 0) < x.max / 10 then r.result, r.kind = cut(first, more ~= '' and TALL.result - 1 or TALL.result) .. (more ~= '' and '+' or ''), 'hurt' end -- a big hit says more than the debuff
            return
        end
    end
end

-- An enemy died, so what it did is no use any more. The game can give the next one the same id.
function fightbox.died(id)
    for i = #rows, 1, -1 do if rows[i].id == id then table.remove(rows, i) end end
    if latest and latest.id == id then latest = nil end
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
    if c.made and s.now < c.burst_until then out.magic = c.burst_until - s.now end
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

-- s = the snapshot, ctx = what brain.decide found, note = what AutoPilot is doing, in words. ills = the debuffs on your party, from track.ills.
function fightbox.look(s, ctx, note, ills)
    local now, t = s.now, s.target
    local d = {tp = s.tp, mpp = (s.player.vitals.max_mp or 0) > 0 and s.mpp or nil, note = note, acts = history.recent(PAST), now = now, moves = {}, debuffs = {}, more = 0, party = ills}
    if t and (t.hpp or 0) > 0 then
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
    for i, p in ipairs(line) do out[i] = p[1]:find('%S') and '\\cs(' .. (COLOR[p[2] or 'white'] or p[2]) .. ')' .. p[1] .. '\\cr' or p[1] end
    return (table.concat(out))
end

local function ago(seconds)
    if seconds < 100 then return ('%ds'):format(math.max(0, seconds)) end
    return seconds < 6000 and ('%dm'):format(seconds / 60) or '>1h'
end
local function clock(left) return left >= 60 and ('%d:%02d'):format(math.floor(left / 60), math.floor(left % 60)) or ('%d'):format(math.floor(left)) end

local function left(text, room) return ('%-' .. room .. 's'):format(cut(text, room)) end
local function right(text, room) return ('%' .. room .. 's'):format(cut(text, room)) end

local function past(size, age, name, result, color, grey, letters)
    if size.tight then
        local what = cut(result, size.result)
        local room = size.you - size.age - #what
        return {{('%3s '):format(ago(age)), 'dim'}, {left(cut(name, what ~= '' and room - 1 or room), room), grey and 'dim' or 'white'}, {what, grey and 'dim' or color}}
    end
    return {{('%3s  '):format(ago(age)), 'dim'}, {left(name, letters or size.name), grey and 'dim' or 'white'}, {right(result, size.result), grey and 'dim' or color}}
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

local function you(d, size)
    local L = {{{'YOU', 'head'}, {'  TP ' .. commas(d.tp)}, {d.mpp and ('  MP %d%%'):format(d.mpp) or ''}}}
    for i, words in ipairs(wrap(brief(d.note or ''), size.you - size.age)) do L[#L + 1] = {{left(i == 1 and 'Now' or '', size.age), 'good'}, {words, 'good'}} end
    for _, a in ipairs(d.acts) do
        if #L <= FITS then L[#L + 1] = past(size, d.now - a.at, a.name, short(a.result), a.bad and 'bad' or 'white') end
    end
    return L
end

local function foe(d, size)
    local there = d.hpp ~= nil
    local about = there and ('  %d%%'):format(d.hpp) or ''
    local more = d.more > 0 and '  +' .. d.more or ''
    local name = not d.foe and 'NO ENEMY' or (there and '' or 'LAST: ') .. d.foe:upper()
    local L = {{{cut(name, size.foe - #about - #more), there and 'head' or 'dim'}, {about}, {more, 'dim'}}, {}}
    if d.doing then
        if size.tight then L[2] = past(size, 0, d.doing.name, d.doing.on, 'act') L[2][1], L[2][2][2] = {'Now ', 'act'}, 'act'
        else L[2] = {{'Now  ', 'act'}, {left(d.doing.name, size.short or size.name), 'act'}, {right(d.doing.on, size.result), 'act'}} end
    end
    for _, m in ipairs(d.moves) do L[#L + 1] = past(size, d.now - m.at, m.name, m.result, m.kind == 'hurt' and 'bad' or m.kind or 'dim', not there, size.short) end
    return L
end

-- A ~ is a guess, as the game only tells when your own wear off.
local function debuffs(d, size)
    local L = {{{'DEBUFFS', 'head'}}}
    for i, b in ipairs(d.debuffs) do
        if i == FITS and #d.debuffs > FITS then L[#L + 1] = {{('+%d more'):format(#d.debuffs - i + 1), 'dim'}} break end
        local time = not b.left and '?' or b.left <= 0 and 'soon' or (b.mine and '' or '~') .. clock(b.left)
        local soon = b.left and b.left < 10
        L[#L + 1] = {{left(b.name, size.debuff)}, {right((soon and '! ' or '') .. time, size.left), soon and 'bad' or b.left and b.left < 30 and 'gold' or b.left and 'white' or 'dim'}}
    end
    if not L[2] then L[2] = {{'-', 'dim'}} end
    return L
end

-- The names of somebody's debuffs as parts of a line, as many as fit: {{'Silence', 'bad'}, {', Bio*', 'gold'}, {' +2', 'dim'}}
-- Red stops them from acting, yellow is something you can remove, and a * is from an enemy's aura.
local function ills(effects, room)
    local out = {}
    for i, e in ipairs(effects) do
        local name = (i > 1 and ', ' or '') .. e.name .. (e.aura and '*' or '')
        local rest = #effects - i
        local more = rest > 0 and #(' +' .. rest) or 0
        if i == 1 then name = cut(name, room - more)
        elseif #name + more > room then
            out[i] = {' +' .. rest + 1, 'dim'}
            break
        end
        out[i], room = {name, e.danger and 'bad' or e.cure and 'gold' or 'dim'}, room - #name
    end
    return out
end

-- The debuffs on your party, a line for each who has any. There are never more than six of you.
local function party(d)
    local L = {{{'PARTY DEBUFFS', 'head'}}}
    for _, m in ipairs(d.party or {}) do
        if #L <= FITS then
            L[#L + 1] = {{left(m.name, NAME) .. ' '}}
            for _, p in ipairs(ills(m.effects, PARTY - NAME - 1)) do table.insert(L[#L], p) end
        end
    end
    if not L[2] then L[2] = {{'-', 'dim'}} end
    return L
end

-- The same for a box on its own, which grows: every debuff of each person, on as many lines as that takes, up to EACH. And MOST in all.
local EACH, MOST = 4, 20
-- How many letters the names take on a card of its own: as many as the longest, so two that start alike are not the same.
local function longest(list)
    local most = NAME
    for _, m in ipairs(list) do most = math.max(most, #m.name) end
    return most
end
local function party_all(d, wide)
    local PARTY, NAME = wide or PARTY, longest(d.party or {})
    local L, list = {{{'PARTY DEBUFFS', 'head'}}}, d.party or {}
    for n, m in ipairs(list) do
        local mine = {{{left(m.name, NAME) .. ' '}}}
        for i, e in ipairs(m.effects) do
            local rest = #m.effects - i
            local name, line = cut(e.name .. (e.aura and '*' or ''), PARTY - 3) .. (rest > 0 and ',' or ''), mine[#mine]
            local color = e.danger and 'bad' or e.cure and 'gold' or 'dim'
            local after = #line > 1 and ' ' or ''
            local more = #mine == EACH and rest > 0 and #' +99' or 0 -- then there has to be room to say how many more there are
            if width(line) + #after + #name + more <= PARTY then line[#line + 1] = {after .. name, color}
            elseif #mine < EACH then mine[#mine + 1] = {{'  '}, {name, color}}
            else line[#line + 1] = {after .. '+' .. rest + 1, 'dim'} break end
        end
        if #L + #mine > MOST then L[#L + 1] = {{('  +%d more'):format(#list - n + 1), 'dim'}} break end
        for _, line in ipairs(mine) do L[#L + 1] = line end
    end
    if not L[2] then L[2] = {{'-', 'dim'}} end
    return L
end

-- Your party's buffs: what most of you have, two on a line, green when it is all of you, and under a line who misses one. b: from lib/partybuffs.lua
-- Returns the lines, and after which of them that line goes.
local function buffs_column(b, room)
    local L, NAME, half = {{{'PARTY BUFFS', 'head'}}}, longest(b.list), math.ceil(room / 2)
    local fits = 8 -- buffs, two on a line
    for i, x in ipairs(b.all) do
        local more = i == fits and #b.all > fits -- the last place says how many more there are
        local one = more and {'+' .. #b.all - i + 1 .. ' more', 'dim'} or {x[1], x.some and 'gold' or 'good'}
        if i % 2 == 1 then L[#L + 1] = {{b.all[i + 1] and left(one[1], half) or one[1], one[2]}} else L[#L][2] = one end
        if more then break end
    end
    if not L[2] then return {L[1], {{'-', 'dim'}}} end
    local cuts = b.list[1] and {#L} or nil
    for _, m in ipairs(b.list) do
        local one = {{left(m.name, NAME) .. ' '}, {'no ', 'dim'}}
        for i, name in ipairs(m.missing) do
            local text, rest = (i > 1 and ', ' or '') .. name, #m.missing - i
            local more = rest > 0 and #(' +' .. rest) or 0
            if i == 1 then text = cut(text, room - width(one) - more)
            elseif width(one) + #text + more > room then one[#one + 1] = {' +' .. rest + 1, 'dim'} break end
            one[#one + 1] = {text, 'bad'}
        end
        L[#L + 1] = one
    end
    return L, cuts
end

-- Your points in a box on its own: how many an hour, and under it how long to the next level. points: from lib/points.lua
local function points_column(points)
    local L = {{{left('POINTS', SCORES - 9), 'head'}, {right('an hour', 9), 'dim'}}}
    for _, p in ipairs(points) do
        local name, speed = p[1]:match('^(%S+) (%S+)/hr$')
        L[#L + 1] = {{left(name or p[1], SCORES - 9)}, {right(speed or '', 9)}}
        if p[2] ~= '' then L[#L + 1] = {{cut(' ' .. p[2], SCORES), 'head'}} end
    end
    return L
end

-- The same in the tall one: two lines, one person after the other. Always two, so the window doesn't jump.
local function party_lines(d)
    local L = {{{'PARTY DEBUFFS', 'head'}}, {{' '}}}
    local n, list = 1, d.party or {}
    if not list[1] then table.insert(L[1], {'  -', 'dim'}) end
    for i, m in ipairs(list) do
        local one = {{'  ' .. cut(m.name, NAME) .. ' '}}
        for _, p in ipairs(ills(m.effects, 18)) do one[#one + 1] = p end
        local keep = i < #list and #'  +9 more' or 0 -- room to say how many more there are
        if n == 1 and width(L[1]) + width(one) > ACROSS then n, L[2] = 2, {} end
        if n == 2 and width(L[2]) + width(one) + keep > ACROSS then
            table.insert(L[2], {('  +%d more'):format(#list - i + 1), 'dim'})
            break
        end
        for _, p in ipairs(one) do table.insert(L[n], p) end
    end
    return L
end

-- A list of names with how much a second and how much in all: {{name, a_second, total, me}}. Always count lines and a heading, so nothing jumps.
local function names(L, title, rate, list, count)
    L[#L + 1] = {{left(title, 9) .. right(rate, 5) .. right('Total', 7), 'head'}}
    for i = 1, count do
        local p = (list or {})[i]
        L[#L + 1] = p and {{left(p.name, 9) .. right(p.a_second or '-', 5) .. right(p.total, 7), p.me and 'good' or 'white'}} or i == 1 and {{'-', 'dim'}} or {}
    end
    return L
end

-- What you are running low on, at the bottom of the card with the damage, which grows when there is no room. low: from supplies.short. high: lines of the card
local SHORT = 3 -- of them, and then how many more
local function add_low(L, low, high, wide)
    if not low or not low[1] then return L end
    while L[2] and not (L[#L] and L[#L][1]) do L[#L] = nil end -- the empty lines
    local under = {{{'RUNNING LOW', 'head'}}}
    for i = 1, math.min(#low, SHORT) do
        local count, last = low[i].count == 0 and 'out' or tostring(low[i].count), i == SHORT and #low > SHORT and ' +' .. #low - SHORT or ''
        under[#under + 1] = {{right(count, 3) .. ' ', low[i].count == 0 and 'bad' or 'gold'}, {cut(low[i].name, wide - 4 - #last)}, {last, 'dim'}}
    end
    for i = #L + 1, high - #under do L[i] = {} end
    for _, line in ipairs(under) do L[#L + 1] = line end
    return L
end

-- The same width as the tall one has under its debuffs: damage and heals together. Without heals there is room for more damage.
local function scores(d)
    local L = names({}, 'DAMAGE', 'DPS', d.scores, d.heals == false and fightbox.DEALT or 3)
    return d.heals == false and L or names(L, 'HEALS', 'HPS', d.heals, fightbox.HEALED)
end

-- Who took the most damage and who healed the most, or nothing if you want neither.
local function others(d)
    local L = {}
    if d.hurt ~= false then names(L, 'TAKEN', '/s', d.hurt, fightbox.HURT) end
    if d.heals ~= false then names(L, 'HEALS', 'HPS', d.heals, fightbox.HEALED) end
    return L[1] and L or nil
end

-- Your modes and stats, from lib/gearswap.lua: {weapon, modes = {{name, value}}, stats = {lines with colors, as BestInSlot made them}}
-- It takes what it knows out of those lines, as there is less room here: "PDT 50%  MDT 50%", "Haste 38% 29% 10%" and so on.
-- It is in sections, each with a border around it: your weapon and modes, what keeps you going, and your attacks.
-- Returns the lines, and after which of them a section ends.
local function gear_column(g, wide)
    local GEAR = wide or GEAR
    local kind = g.kind and (' (%s)'):format(g.kind) or ''
    local head = #g.weapon + #kind + 5 <= GEAR and 'GEAR ' or '' -- the weapon says enough by itself
    local L = {{{head, 'head'}, {cut(g.weapon, GEAR - #head - #kind), 'gold'}, {kind, 'dim'}}, {}}
    for _, m in ipairs(g.modes) do
        local one = {{(L[2][1] and ' ' or '') .. (m[1] ~= 'Gear' and m[1] .. ' ' or ''), 'dim'}, {m[2], 'gold'}}
        if width(L[#L]) + width(one) > GEAR then L[#L + 1] = {} one[1][1] = one[1][1]:gsub('^ ', '') end
        one[2][1] = cut(one[2][1], math.max(2, GEAR - #one[1][1]))
        for _, p in ipairs(one) do table.insert(L[#L], p) end
    end
    local function row(...)
        local line = {}
        for _, x in ipairs({...}) do -- {what it is called here, the line it is in, what is before it there}
            for _, text in ipairs(g.stats) do
                local plain = text:gsub('\\cs%b()', ''):gsub('\\cr', '')
                if plain:find('^' .. x[2]) then
                    local color, value = text:match((x[3] or x[2]) .. '%s*[\\cr]*%s*\\cs%((%d+,%d+,%d+)%)%s*([%+%-]?[%d%.]*%%?)')
                    if value and value ~= '' then
                        line[#line + 1] = {(line[1] and ' ' or '') .. x[1], 'dim'}
                        line[#line + 1] = {value, color}
                    end
                    break
                end
            end
        end
        if line[1] and width(line) <= GEAR and #L <= FITS + 1 then L[#L + 1] = line end
    end
    local ends = {#L}
    row({'PDT ', 'DT', 'PDT'}, {'MDT ', 'DT', 'MDT'})
    row({'Haste ', 'Haste', 'Equip'}, {'', 'Haste', 'Spell'}, {'', 'Haste', 'JA'})
    row({'HP', 'Per tick', 'HP'}, {'MP', 'Per tick', 'MP'}, {'TP', 'Per tick', 'TP'})
    ends[2] = #L
    row({'Hit ', 'Hit', 'Hit'}, {'Crit ', 'Crit', 'Crit'})
    row({'DA ', 'Double', 'Double'}, {'TA ', 'Double', 'Triple'})
    row({'Acc ', 'Hit', 'Acc'}, {'Att ', 'Hit', 'Att'})
    for i = #L, FITS + 3, -1 do L[i] = nil end
    local cuts = {}
    for _, n in ipairs(ends) do if n < #L and n ~= cuts[#cuts] then cuts[#cuts + 1] = n end end
    return L, cuts
end

-- The four skillchains that matter most get a colour of their own.
local BIG = {Light = '255,240,130', Radiance = '255,240,130', Darkness = '205,150,255', Umbra = '205,150,255'}
function fightbox.big(name) return BIG[name] end

-- What is on the enemy now, in capitals when it is one of those four. Before the second weaponskill it is only what the first one has.
function fightbox.made(c, room)
    local color = c.step ~= 1 and BIG[c.name]
    return {color and c.name:upper() or cut(c.name, room), color or nil}
end

local function using(d, w) return brief(d.note or ''):find('Using ' .. w.name, 1, true) and 'USING' or 'NEXT' end

-- The elements to burst, on as many lines as they need when the box can grow. Each line after the first starts below the first element.
local function elements(text, room, grows)
    if not grows then return {cut(text, room)} end
    return wrap(text, room)
end

-- The skillchain as a column of the wide one. What can be magic burst is at the bottom, for who casts. grows: it is a box on its own.
local function chain_column(d, grows, wide)
    local c, CHAIN = d.chain, wide or CHAIN
    if not c then return {{{'SKILLCHAIN', 'head'}}, {{'-', 'dim'}}} end
    if c.burst then
        local L = {{{'MAGIC BURST  ', 'head'}, {('%.1fs'):format(c.burst), 'good'}}, {fightbox.made(c, CHAIN)}}
        for _, words in ipairs(elements(c.elements, CHAIN, grows)) do L[#L + 1] = {{words, 'info'}} end
        return L
    end
    local L = {{{(wide and 'CHAIN step ' or 'SKILLCHAIN step ') .. c.step .. (wide and '  ' or ' '), 'head'}, c.wait and {('WAIT %.1fs'):format(c.wait), 'bad'} or {('GO %.1fs'):format(c.go), 'good'}}, {fightbox.made(c, CHAIN)}}
    local fits = c.magic and FITS - 2 or FITS - 1
    for i, w in ipairs(c.links) do
        if i == fits and #c.links > fits then L[#L + 1] = {{('  +%d more'):format(#c.links - i + 1), 'dim'}} break end
        local makes = ('%d %s'):format(w.level, w.result)
        local name = 14
        if wide then makes = cut(w.result, 11) name = CHAIN - 3 - #makes end -- there the colour says how good it is
        L[#L + 1] = {{(w.next and '> ' or '  ') .. left(w.name, name) .. ' ', w.next and 'good' or 'white'}, {cut(makes, CHAIN - 3 - name), BIG[w.result] or w.next and 'good' or 'white'}}
    end
    if #c.links == 0 then L[3] = {{'  nothing of yours goes on', 'dim'}} end
    if c.magic then
        for i = #L + 1, FITS do L[i] = {} end
        for i, words in ipairs(elements(c.elements, CHAIN - 7, grows)) do
            L[FITS + i] = {{i == 1 and ('MB %.0fs '):format(c.magic) or (' '):rep(#('MB %.0fs '):format(c.magic)), 'head'}, {words, 'info'}}
        end
    end
    return L
end

-- The same below the tall one. Always as many lines, so the window doesn't jump.
local function skillchain(d, LINKS)
    local c, L = d.chain, {}
    if not c then L[1] = {{'SKILLCHAIN  ', 'head'}, {'-', 'dim'}}
    elseif c.burst then L[1] = {{'SKILLCHAIN  ', 'head'}, {('BURST %.1fs'):format(c.burst), 'good'}, {'   ' .. c.name}, {'   ' .. c.elements, 'info'}}
    else
        L[1] = {{'SKILLCHAIN  ', 'head'}, c.wait and {('WAIT %.1fs'):format(c.wait), 'bad'} or {('GO %.1fs'):format(c.go), 'good'}, {'   ' .. cut(c.name, 30)}, {'   step ' .. c.step, 'dim'}}
        for i = 1, math.min(LINKS, #c.links) do
            local w = c.links[i]
            local line = {{(w.next and ' >  ' or '    ') .. ('%-19s'):format(cut(w.name, 18)), w.next and 'good' or 'white'}, {('Lv.%d %s'):format(w.level, w.result), BIG[w.result]}}
            if w.next then line[3] = {'   ' .. using(d, w), 'good'} end
            if i == LINKS and #c.links > LINKS then line[#line + 1] = {('   +%d more'):format(#c.links - LINKS), 'dim'} end
            L[#L + 1] = line
        end
        if #c.links == 0 then L[2] = {{'    nothing of yours goes on from this', 'dim'}} end
    end
    for i = #L + 1, LINKS + 1 do L[i] = {{' '}} end
    return L
end

-- Columns beside each other, each {lines, letters}.
local function beside(columns, gap, count, L)
    for i = 1, count do
        local line = {}
        for n, c in ipairs(columns) do
            local part = c[1][i] or {}
            for _, p in ipairs(part) do line[#line + 1] = p end
            if n < #columns then
                line[#line + 1] = {(' '):rep(c[2] - width(part))}
                line[#line + 1] = {gap, 'dim'}
            end
        end
        L[#L + 1] = paint(line)
    end
end

-- For the small one.
fightbox.words = {width = width, paint = paint, left = left, right = right, cut = cut, ago = ago, commas = commas, ills = ills}

-- The first line. top.up: with Auto off your cards are still there, so the rest of the line is too. room: letters there are for it. points: {{'Exemplar 88.2k/hr', 'ML 24 in 2h 10m'}}, of which as many of the last ones are shown as fit
-- note: what you are doing, in front of those. It always takes as much room, so they don't move each time it changes.
local NOTE = 30
local function top_line(top, points, room, note)
    local first = {{'AutoPilot ', 'gold'}, top.on and {'ON', 'good'} or {'OFF', 'bad'}, {'  ' .. top.job, 'info'}}
    if not top.on and not top.up then
        first[4] = {'      //ap on to start', 'dim'}
        return paint(first)
    end
    if (top.setup or '') ~= '' then first[#first + 1] = {'  ' .. top.setup, 'info'} end
    if (top.hunter or '') ~= '' then first[#first + 1] = {'  TH ' .. top.hunter, 'gold'} end
    if note and not top.on then first[#first + 1] = {'         ' .. left('//ap on to start', NOTE), 'dim'}
    elseif note then
        first[#first + 1] = {'     Now ', 'good'}
        first[#first + 1] = {(points and points[1] and left or cut)(brief(note), NOTE), 'good'}
    end
    room = room - width(first)
    local from, parts = #(points or {}) + 1, {}
    for i = from - 1, 1, -1 do
        local p = points[i]
        parts[i] = {{'     ' .. p[1]}, {p[2] ~= '' and '  ' .. p[2] or '', 'head'}}
        room = room - width(parts[i])
        if room < 0 then break end
        from = i
    end
    for i = from, #(points or {}) do for _, part in ipairs(parts[i]) do first[#first + 1] = part end end
    return paint(first)
end

-- The tall one as one text. top = {on, job, setup, hunter}, what the first line says. d = from look(), with scores and
-- heals = {{name, a_second, total, me}} if the scoreboard is on, and points.
function fightbox.text(top, d)
    local L, size = {top_line(top, d.points, ACROSS)}, TALL
    if not top.on then return L[1] end
    beside({{you(d, size), size.you}, {foe(d, size), size.foe}, {debuffs(d, size), size.debuff + size.left}}, size.gap, FITS + 1, L)
    L[#L + 1] = ' '
    for _, line in ipairs(party_lines(d)) do L[#L + 1] = paint(line) end
    L[#L + 1] = ' '
    if d.scores then beside({{skillchain(d, FITS - 1), size.you + #size.gap + size.foe}, {scores(d), SCORES}}, size.gap, FITS + 1, L)
    else beside({{skillchain(d, 3), 0}}, '', 4, L) end
    return table.concat(L, '\n')
end

-- A card with nothing in it: only its heading, or a dash under it.
local function empty(key, L, d)
    if key == 'you' or key == 'gear' then return false end
    if key == 'foe' then return not d.foe and not d.doing end
    if key == 'taken' then return not (d.hurt and d.hurt[1] or d.heals and d.heals[1]) end
    for i = 2, #L do
        for _, p in ipairs(L[i]) do if p[1]:find('[^%s%-]') then return false end end
    end
    return true
end

-- The wide one, for lib/strip.lua: {first, columns = {{key, text, letters}}}. The same d, with hurt = who took the most damage, and gear = your modes and stats.
-- hurt or heals is false when you don't want to see it.
-- apart: each is a box on its own. Then your points have one too, and those of your party and the skillchain grow. lines: how many are in it.
-- The one for the skillchain is only there while there is one then. example: you are placing the boxes, so it has to be there to drag.
-- Your gear starts on the first line, as nothing else goes that far right there.
local EXAMPLE = {chain = {name = 'Fusion', step = 1, go = 6.5, links = {{name = "King's Justice", result = 'Light', level = 3, next = true}, {name = "Ukko's Fury", result = 'Light', level = 3}}}}
-- same: every card as wide and as high, only for when each is on its own. With d.note_first, what you are doing is on the first line then,
-- and there is no card of your own.
function fightbox.strip(top, d, apart, example, same)
    same = same and apart
    local size = same and NARROW or WIDE
    local list = {{you(d, size), WIDE.you, 'you'}, {foe(d, size), WIDE.foe, 'foe'}, {debuffs(d, WIDE), WIDE.debuff + WIDE.left, 'debuffs'}, {apart and party_all(d, same and fightbox.SAME) or party(d), PARTY, 'party'}}
    if d.scores then
        list[#list + 1] = {add_low(names({}, 'DAMAGE', 'DPS', d.scores, fightbox.DEALT), apart and d.low, same and fightbox.DEEP or FITS + 1, same and fightbox.SAME or SCORES), SCORES, 'damage'}
        local more = others(d)
        if more then list[#list + 1] = {more, SCORES, 'taken'} end
    end
    if d.chain or not apart or example then list[#list + 1] = {chain_column(not d.chain and example and EXAMPLE or d, apart, same and fightbox.SAME), CHAIN, 'chain'} end
    local room = 0
    for _, c in ipairs(list) do room = room + c[2] + 2 end
    local out = {first = top_line(top, (not apart or d.points_first) and d.points or nil, math.max(room, 90), apart and d.note_first and (d.note or '') or nil), columns = {}}
    if not top.on and not (top.up and apart) then return out end
    if apart and d.buffs then
        local lines, cuts = buffs_column(d.buffs, fightbox.BUFFS)
        list[#list + 1] = {lines, fightbox.BUFFS, 'buffs', nil, cuts}
    end
    if apart and not d.points_first and d.points and d.points[1] then list[#list + 1] = {points_column(d.points), SCORES, 'points'} end
    if d.gear then
        local lines, cuts = gear_column(d.gear, same and fightbox.SAME)
        list[#list + 1] = {lines, GEAR, 'gear', true, cuts}
    end
    if apart and d.note_first then table.remove(list, 1) end
    if apart and not example then -- you don't see the empty ones, until there is something in them
        local some = {}
        for _, c in ipairs(list) do if not empty(c[3], c[1], d) then some[#some + 1] = c end end
        list = some
    end
    for n, c in ipairs(list) do
        local L, last = {}, c[3] == 'points' and #c[1] or math.max(#c[1], FITS + (c[4] and 2 or 1))
        if same then last = math.max(#c[1], fightbox.DEEP) end
        for i = c[4] and 1 or 0, last do
            local line = {}
            for _, p in ipairs(c[1][i] or {}) do line[#line + 1] = p end
            L[#L + 1] = line[1] and paint(line) or ' '
        end
        out.columns[n] = {key = c[3], text = table.concat(L, '\n'), letters = same and fightbox.SAME or c[2], plain = c[1], top = c[4], lines = last, cuts = c[5]}
    end
    return out
end

return fightbox
