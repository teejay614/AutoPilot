-- What enemies' moves and spells do to you, written down so the ones worth stunning stand out: data/enemy_moves.tsv, one line each time one reaches you
-- and one when one is stopped. It starts over at 1 MB, keeping the last one as enemy_moves.tsv.old. It has no names of other players.
-- lib/landed.lua and AutoPilot.lua tell it what happens, lib/suggest.lua asks what it learned. The columns, with nothing in one that is not known:
--   result       landed, missed (shadows and parries too) or stopped
--   max hp       yours just before
--   gave you     the debuffs you had right after it and not before. A move that comes with them seldom says so itself
--   took off     how many of your good effects were gone right after it
--   stopped by   what you had just used that can stun. Empty when somebody else may have done it
--   enemy id     the game's own number of the enemy, as several can have the same name
local res = require('resources')
local diary = require('lib/diary')
local react = require('lib/react')
local track = require('lib/track')
local movelog = {HEAD = 'time\tzone\tjob\tenemy\tmove\tkind\tresult\tdamage\tmax hp\tgave you\ttook off\tstopped by\tenemy id\n', MOST = 1e6}

local SETTLE = 1.5 -- seconds after a move until the game has told which effects it left on you
local JUST = 2     -- seconds in which something you used can be what stopped it
local BIG = 25     -- % of your HP in one go that makes a move worth stopping
local STRIPS = 3   -- good effects gone at once. One or two can have run out by themselves

local function names(...)
    local t = {}
    for _, id in ipairs({...}) do if track.NAMES[id] then t[track.NAMES[id]] = true end end
    return t
end
local HELPLESS = names(2, 7, 14, 15, 16, 17, 18, 19, 28, 193) -- sleep, petrify, charm, doom, amnesia, terror and lullaby. Not stun: that is over too soon
local MUTE = names(6, 29)                                      -- only worth it for who casts

local sums               -- sums[enemy and move] = {landed, missed, stopped, most = damage, share = % of your HP, gave = {[debuff] = times}, took}, nil until it is read
local begun = {}         -- begun[enemy id] = {m = lib/track.lua's own move, place = where and as what}
local waiting = {}       -- what landed on you and has to settle: {at, before = your effects, line}
local titled             -- whether a file from an older version has got its new first line
local used               -- the last thing you used that can stun: {name, on = enemy id, at}

function movelog.path() return windower.addon_path .. 'data/enemy_moves.tsv' end

local function count(x) -- one line, as it is in the file, into the sums
    local key = x.enemy .. '\n' .. x.move
    local s = sums[key] or {landed = 0, missed = 0, stopped = 0, most = 0, share = 0, gave = {}, took = 0}
    sums[key] = s
    if not s[x.result] or type(s[x.result]) ~= 'number' then return end
    s[x.result] = s[x.result] + 1
    s.most = math.max(s.most, x.damage)
    if x.max > 0 then s.share = math.max(s.share, x.damage / x.max * 100) end
    s.took = math.max(s.took, x.took)
    for name in x.gave:gmatch('[^,]+') do
        name = name:match('^%s*(.-)%s*$')
        s.gave[name] = (s.gave[name] or 0) + 1
    end
end

local RESULTS = {landed = true, missed = true, stopped = true}
local function read(path)
    local f = io.open(path, 'rb')
    for line in f and f:lines() or function() end do
        local c = {}
        for v in (line:gsub('\r$', '') .. '\t'):gmatch('([^\t]*)\t') do c[#c + 1] = v end
        if #c >= 11 and RESULTS[c[7]] then
            count({enemy = c[4], move = c[5], result = c[7], damage = tonumber(c[8]) or 0, max = tonumber(c[9]) or 0, gave = c[10], took = tonumber(c[11]) or 0})
        end
    end
    if f then f:close() end
end
local function open()
    if sums then return end
    sums = {}
    read(movelog.path() .. '.old')
    read(movelog.path())
end
-- Starts again from what is in the file.
function movelog.forget() sums, begun, waiting, used, titled = nil, {}, {}, nil, nil end

local function write(x)
    open()
    count(x)
    local path = movelog.path()
    if not titled then require('lib/files').retitle(path, movelog.HEAD) end
    titled = true
    local f = io.open(path, 'ab')
    if not f then return end
    local size = f:seek('end')
    if size > movelog.MOST then
        f:close()
        os.remove(path .. '.old')
        os.rename(path, path .. '.old')
        f, size = io.open(path, 'ab'), 0
        if not f then return end
    end
    if size == 0 then f:write(movelog.HEAD) end
    local fields = {x.zone, x.job, x.enemy, x.move, x.kind, x.result, x.result == 'landed' and x.damage or '', x.max > 0 and x.max or '', x.gave, x.took > 0 and x.took or '', x.by or '', x.id or ''}
    for i, v in ipairs(fields) do fields[i] = (tostring(v):gsub('[\t\r\n]', ' ')) end
    f:write(os.date('%Y-%m-%d %H:%M:%S'), '\t', table.concat(fields, '\t'), '\n')
    f:close()
end

-- What an action was that can stun, by name, or nil.
local function stunner(a)
    local x
    if a.category == 4 then x = res.spells[a.param]
    elseif a.category == 6 or a.category == 14 or a.category == 3 and diary.is_ability(a) then x = res.job_abilities[a.param]
    elseif a.category == 3 then x = res.weapon_skills[a.param] end
    local name = x and x.en
    if name == react.SPELL or react.WEAPONSKILLS[name or ''] then return name end
    for _, bash in ipairs(react.BASHES) do if name == bash then return name end end
end

-- Something happened in battle, after lib/track.lua heard it. me: from the game. place() gives your zone and job.
function movelog.seen(a, me, now, who, place)
    if a.actor_id == me.id then
        local name = stunner(a)
        if name then used = {name = name, on = a.targets[1].id, at = now} end
        return
    end
    local c = a.category
    if c ~= 3 and c ~= 4 and c ~= 7 and c ~= 8 and c ~= 11 then return end
    local actor = who(a.actor_id)
    if not actor or not actor.enemy then return end
    if c == 7 or c == 8 then
        local m = track.doing(a.actor_id)
        if m and not m.state and (not begun[a.actor_id] or begun[a.actor_id].m ~= m) then
            local zone, job = place()
            begun[a.actor_id] = {m = m, zone = zone, job = job}
        end
        return
    end
    local it = c == 4 and res.spells[a.param] or c ~= 4 and (a.param <= 256 and res.weapon_skills[a.param] or res.monster_abilities[a.param])
    if not it or not it.en then return end
    for _, t in ipairs(a.targets) do
        if t.id == me.id then
            local o, zone, job = diary.outcome(t), place()
            local x = {id = a.actor_id, zone = zone, job = job, enemy = actor.name, move = it.en, kind = c == 4 and 'spell' or 'move', damage = o.damage, max = me.max_hp or 0, gave = '', took = 0,
                result = o.hits == 0 and o.misses > 0 and 'missed' or 'landed'}
            local before = {}
            for _, id in ipairs(me.buffs or {}) do before[id] = (before[id] or 0) + 1 end
            if x.result == 'missed' then write(x) else waiting[#waiting + 1] = {at = now, before = before, line = x} end
        end
    end
end

-- Which debuffs are new since then, and how many good effects are gone.
local function changes(before, buffs)
    local after, gave, took, seen = {}, {}, 0, {}
    for _, id in ipairs(buffs) do after[id] = (after[id] or 0) + 1 end
    for id in pairs(after) do
        local name = track.NAMES[id]
        if name and not before[id] and not seen[name] then gave[#gave + 1], seen[name] = name, true end
    end
    for id, n in pairs(before) do if not track.NAMES[id] then took = took + math.max(0, n - (after[id] or 0)) end end
    table.sort(gave)
    return table.concat(gave, ', '), took
end

-- Writes down what has settled, and the moves that were stopped. buffs: yours now, or nil when the game doesn't know.
-- stopped(line): called for each that was stopped, with by = what you stunned it with, if it was you.
function movelog.tick(now, buffs, stopped)
    while waiting[1] and now - waiting[1].at >= SETTLE do
        local w = table.remove(waiting, 1)
        if buffs then w.line.gave, w.line.took = changes(w.before, buffs) end
        write(w.line)
        require('lib/fightbox').heard(w.line, now)
    end
    for id, b in pairs(begun) do
        if b.m.state == 'stopped' then
            local mine = used and used.on == id and used.at >= b.m.at and now - used.at <= JUST and used.name or nil
            local line = {id = id, zone = b.zone, job = b.job, enemy = b.m.who, move = b.m.name, kind = b.m.spell and 'spell' or 'move', result = 'stopped', damage = 0, max = 0, gave = '', took = 0, by = mine}
            write(line)
            require('lib/fightbox').heard(line, now)
            if stopped then stopped(line) end
        end
        if b.m.state or now > b.m.till then begun[id] = nil end
    end
end

-- You zoned: your effects change by themselves then, so what had not settled says nothing.
function movelog.clear() begun, waiting, used = {}, {}, nil end

------------------------------------------------------------------ what it learned

local function commas(n) return (('%d'):format(n):reverse():gsub('(%d%d%d)', '%1,'):reverse():gsub('^,', '')) end
local function hurt(s) return ('%s damage%s'):format(commas(s.most), s.share >= 1 and (', %d%% of your HP'):format(s.share) or '') end
local function given(s, only)
    local list = {}
    for name in pairs(s.gave) do if not only or only[name] then list[#list + 1] = name end end
    table.sort(list)
    return #list > 0 and table.concat(list, ', ') or nil
end
local function times(n) return n == 1 and 'once' or n .. ' times' end

-- What this move from this enemy did to you so far, in a few words, or nil when it never reached you.
function movelog.words(enemy, move)
    open()
    local s = sums[enemy .. '\n' .. move]
    if not s then return end
    local parts = {}
    if s.landed > 0 then
        parts[1] = 'hit you ' .. times(s.landed)
        if s.most > 0 then parts[#parts + 1] = 'up to ' .. hurt(s) end
        local list = given(s)
        if list then parts[#parts + 1] = 'gave you ' .. list end
        if s.took >= STRIPS then parts[#parts + 1] = ('took off %d of your buffs'):format(s.took) end
    end
    if s.missed > 0 then parts[#parts + 1] = 'missed ' .. times(s.missed) end
    if s.stopped > 0 then parts[#parts + 1] = 'was stopped ' .. times(s.stopped) end
    return #parts > 0 and table.concat(parts, ', ') or nil
end

-- Why this move from this enemy is worth stopping, going by what it did to you, or nil. casts: whether you have MP, so silence matters.
function movelog.worth(enemy, move, casts)
    open()
    local s = sums[enemy .. '\n' .. move]
    if not s then return end
    local list = given(s, HELPLESS) or casts and given(s, MUTE) or nil
    if list then return 'Gave you ' .. list end
    if s.share >= BIG then return 'Did up to ' .. hurt(s) end
    if s.took >= STRIPS then return ('Took off %d of your buffs'):format(s.took) end
end

return movelog
