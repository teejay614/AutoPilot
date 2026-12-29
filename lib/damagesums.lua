-- The averages of the damage log (lib/damagelog.lua) for each job, weaponskill and outfit. For //ap damagelog and the Weaponskills page.
-- They are read from the log itself, a piece at a time, so they can't say anything else than it does. How far it got and the totals so far are in
-- data/damage/NAME_totals.tsv. Days that are thrown away to save room still count. If you make a day shorter, what it counted before stays.
local files = require('lib/files')
local outfits = require('lib/outfits')
local sums = {ENOUGH = 30, ROUNDS = 200, MOST = 4000, TP = 200} -- uses, or rounds of swings and shots, before an outfit can be compared, how many totals to keep,
-- and how much two outfits can differ in TP on average and still be compared

local PIECE = 65536  -- bytes of the log to read at a time
local WAIT = 1       -- seconds between two pieces
local SAVE = 60      -- seconds between two saves
local LEFT_OUT = {counter = true, skillchain = true, ['pet skillchain'] = true} -- what you didn't wear a set for
local ROUNDS = {melee = true, ranged = true, ['pet melee'] = true, ['pet ranged'] = true}
local ORDER = {weaponskill = 1, melee = 2, ranged = 3, ability = 4, spell = 5, burst = 6,
    ['pet move'] = 7, ['pet burst'] = 8, ['pet melee'] = 9, ['pet ranged'] = 10}
-- Of each total. lines and square: the lines, and the sum of (damage of a line)^2 / its uses, to work out how much it goes up and down
local NUMBERS = {'uses', 'hits', 'misses', 'crits', 'damage', 'lines', 'square', 'tp', 'tps'}

local owner, totals, count = nil, {}, 0 -- totals[job, kind, what and outfit with tabs between] = {job, kind, what, outfit, set, last, and NUMBERS}
local day, at = '', 0                   -- how far it has read: the day, and how many bytes of it
local dates = {}                        -- the days there are, the oldest first
local behind, looked, saved, changed = true, 0, 0, false

local function path(name) return windower.addon_path .. 'data/damage/' .. name .. '_totals.tsv' end
local function split(text)
    local t = {}
    for x in (text .. '\t'):gmatch('([^\t]*)\t') do t[#t + 1] = x end
    return t
end

function sums.save()
    if not owner or not changed then return end
    local out = {('read\t%s\t%d\n'):format(day, at)}
    for _, s in pairs(totals) do
        local t = {s.job, s.kind, s.what, s.outfit, s.set, s.last}
        for _, n in ipairs(NUMBERS) do t[#t + 1] = ('%.0f'):format(s[n]) end
        out[#out + 1] = table.concat(t, '\t') .. '\n'
    end
    changed = not files.write(path(owner), table.concat(out))
end

local function put(s)
    local key = s.job .. '\t' .. s.kind .. '\t' .. s.what .. '\t' .. s.outfit
    if not totals[key] then count = count + 1 end
    totals[key] = s
end

-- A total from the file, if it makes sense: you may have changed it.
local function good(s)
    if not ORDER[s.kind] or LEFT_OUT[s.kind] or not s.job:match('^%u%u%u$') then return false end
    for _, n in ipairs(NUMBERS) do if not s[n] or not (s[n] >= 0 and s[n] < 1e18) then return false end end
    return s.uses >= 1
end

local function open(name)
    if owner == name then return end
    sums.save()
    owner, totals, count, day, at, behind, changed, dates = name, {}, 0, '', 0, true, false, {}
    for i, d in ipairs(require('lib/damagelog').days(name)) do dates[i] = d.date end
    for line in (files.read(path(name)) or ''):gmatch('([^\n]*)\n') do
        local t = split(line)
        if t[1] == 'read' and (t[2] or ''):match('^%d%d%d%d%-%d%d%-%d%d$') and (t[3] or ''):match('^%d+$') then day, at = t[2], tonumber(t[3])
        elseif #t == 6 + #NUMBERS then
            local s = {job = t[1], kind = t[2], what = t[3], outfit = t[4], set = t[5], last = t[6]}
            for i, n in ipairs(NUMBERS) do s[n] = tonumber(t[6 + i]) end
            if good(s) then put(s) end
        end
    end
end

-- Forgets it all, as if the addon only just started.
function sums.forget() owner, totals, count, behind, changed = nil, {}, 0, true, false end

-- There is something new in the log of this one. fresh: it is the start of the file of that day.
function sums.news(name, date, fresh)
    if fresh then
        open(name)
        if date == day then -- you deleted the file, and this is a new one
            at, changed = 0, true
            sums.save()
        end
    end
    if name ~= owner then return end
    behind = true
    for _, d in ipairs(dates) do if d == date then return end end
    dates[#dates + 1] = date
    table.sort(dates)
end

-- Too many: the ones you have not used for the longest time go.
local function trim()
    if count <= sums.MOST then return end
    local keys = {}
    for key in pairs(totals) do keys[#keys + 1] = key end
    table.sort(keys, function(a, b) return totals[a].last < totals[b].last end)
    for i = 1, count - math.floor(sums.MOST * 0.9) do totals[keys[i]], count = nil, count - 1 end
end

local function add(line, column)
    local t = split(line)
    local function text(name) return t[column[name] or 0] or '' end
    local function n(name) return tonumber(text(name)) or 0 end
    local kind, uses = text('kind'), n('uses')
    if not ORDER[kind] or LEFT_OUT[kind] or uses < 1 or n('place') ~= 1 or text('outfit') == '' then return end
    if n('hits') + n('misses') + n('resists') == 0 then return end -- absorbed, or no effect
    local job = text('job'):match('^%u%u%u')
    if not job then return end
    local s = totals[table.concat({job, kind, text('what'), text('outfit')}, '\t')]
    if not s then
        s = {job = job, kind = kind, what = text('what'), outfit = text('outfit')}
        for _, name in ipairs(NUMBERS) do s[name] = 0 end
        put(s)
    end
    local damage = n('damage')
    s.set, s.last = text('set'), text('time')
    s.uses, s.hits, s.misses = s.uses + uses, s.hits + n('hits'), s.misses + n('misses') + n('resists')
    s.crits, s.damage, s.lines, s.square = s.crits + n('crits'), s.damage + damage, s.lines + 1, s.square + damage * damage / uses
    if text('tp') ~= '' then s.tp, s.tps = s.tp + n('tp'), s.tps + 1 end
    changed = true
end

-- Reads the next piece of the log. Returns whether there may be more.
local function read_on()
    local log = require('lib/damagelog')
    for _, date in ipairs(dates) do
        local f = date >= day and io.open(log.path(owner, date), 'rb')
        local size = f and f:seek('end') or 0
        if f and date > day then day, at = date, 0 end
        if f and size < at then at, changed = size, true end -- you made it shorter
        if size > at then
            f:seek('set', 0)
            local column = {}
            for i, name in ipairs(split((f:read('*l') or ''):gsub('\r$', ''))) do column[name] = i end
            f:seek('set', at)
            local text = f:read(PIECE) or ''
            f:close()
            local whole = text:match('^.*\n')
            if not whole then
                if #text == PIECE then at = at + PIECE return true end -- no line is this long, so it is damaged
                return false
            end
            for line in whole:gmatch('([^\n]*)\n') do add(line, column) end
            at, changed = at + #whole, true
            trim()
            return true
        end
        if f then f:close() end
    end
    return false
end

-- Call this often: it reads a little when there is something new.
function sums.look(name, now)
    if now - looked < WAIT and now >= looked then return end
    looked = now
    open(name)
    if behind then behind = read_on() end
    if changed and (now - saved >= SAVE or now < saved) then
        saved = now
        sums.save()
    end
end

-- Reads what is new right away, for when you ask. After a long time away that is only the start of it.
function sums.catch_up(name)
    open(name)
    for _ = 1, 20 do
        behind = read_on()
        if not behind then return end
    end
end

------------------------------------------------------------------ comparing

local function enough(s) return s.uses >= (ROUNDS[s.kind] and sums.ROUNDS or sums.ENOUGH) end
local function average(s) return s.damage / s.uses end
-- How far off the average can be by luck, squared
local function luck(s)
    if s.lines < 2 then return math.huge end
    return math.max(0, s.square - s.uses * average(s) ^ 2) / (s.lines - 1) / s.uses
end
local function commas(n)
    local text, k = ('%.0f'):format(n), nil
    repeat text, k = text:gsub('^(-?%d+)(%d%d%d)', '%1,%2') until k == 0
    return text
end
local function called(s) return (s.set ~= '' and s.set or 'Outfit') .. ' [' .. s.outfit .. ']' end

-- What can be said about these outfits, the best first. Returns the text, and whether it is a warning.
local function verdict(list)
    local good = {}
    for _, s in ipairs(list) do if enough(s) then good[#good + 1] = s end end
    local uses = ('%d %s'):format(ROUNDS[list[1].kind] and sums.ROUNDS or sums.ENOUGH, ROUNDS[list[1].kind] and 'rounds' or 'uses')
    if #list == 1 then
        return (good[1] and 'Only one outfit so far, so there is nothing to compare it with.' or 'Too few to go by: it needs at least ' .. uses .. '.'), true
    end
    if #good < 2 then return 'Too few to compare: two outfits need at least ' .. uses .. ' each.', true end
    local a, b = good[1], good[2]
    local more, unsure = average(a) - average(b), 2 * math.sqrt(luck(a) + luck(b))
    if more <= unsure or average(b) <= 0 then return ('%s and %s are too close to call. That may be luck.'):format(called(a), called(b)), true end
    local text = ('%s did %.0f%% more than %s'):format(called(a), more / average(b) * 100, called(b))
    if ROUNDS[a.kind] then return text .. ' for each round. That leaves out how fast you swing or shoot, so more haste can still win.', false end
    if a.tps > 0 and b.tps > 0 and math.abs(a.tp / a.tps - b.tp / b.tps) > sums.TP then
        return ('%s, but at %s TP on average and not %s, so it is not a fair comparison.'):format(text, commas(a.tp / a.tps), commas(b.tp / b.tps)), true
    end
    return text .. '.', false
end

-- What this character did on one job: {{kind, what, list = its totals, the best first}...}
local function groups_of(job)
    local by, out = {}, {}
    for _, s in pairs(totals) do
        if s.job == job then
            local key = s.kind .. '\t' .. s.what
            if not by[key] then
                by[key] = {kind = s.kind, what = s.what, list = {}, uses = 0}
                out[#out + 1] = by[key]
            end
            table.insert(by[key].list, s)
            by[key].uses = by[key].uses + s.uses
        end
    end
    for _, g in ipairs(out) do
        table.sort(g.list, function(a, b)
            if enough(a) ~= enough(b) then return enough(a) end
            if average(a) ~= average(b) then return average(a) > average(b) end
            return a.outfit < b.outfit
        end)
    end
    table.sort(out, function(a, b)
        if a.kind ~= b.kind then return ORDER[a.kind] < ORDER[b.kind] end
        if a.uses ~= b.uses then return a.uses > b.uses end
        return a.what < b.what
    end)
    return out
end

local TITLES = {melee = 'Swings', ranged = 'Shots', burst = 'Magic burst: %s', ['pet move'] = 'Pet: %s', ['pet burst'] = 'Pet, magic burst: %s',
    ['pet melee'] = "Pet's swings", ['pet ranged'] = "Pet's shots"}
local function title(g) return ((TITLES[g.kind] or '%s'):gsub('%%s', (g.what:gsub('%%', '%%%%')))) end

local ROWS = 12 -- outfits of each to show
-- For the page: the averages of one job, what is in the outfits, and the jobs there are.
function sums.state(name, job)
    local json = require('lib/json')
    open(name)
    local out = {job = job, jobs = json.list({}), groups = json.list({}), outfits = {}, behind = behind}
    local seen = {}
    for _, s in pairs(totals) do if not seen[s.job] then seen[s.job], out.jobs[#out.jobs + 1] = true, s.job end end
    table.sort(out.jobs)
    for i, g in ipairs(groups_of(job)) do
        local rows = json.list({})
        for k, s in ipairs(g.list) do
            if k > ROWS then break end
            local tries = s.hits + s.misses
            rows[k] = {outfit = s.outfit, set = s.set, uses = s.uses, average = math.floor(average(s) + 0.5), enough = enough(s), last = s.last:sub(1, 10),
                hit = tries > 0 and math.floor(s.hits * 100 / tries + 0.5) or nil,
                crit = ROUNDS[g.kind] and s.hits > 0 and math.floor(s.crits * 100 / s.hits + 0.5) or nil,
                tp = s.tps > 0 and math.floor(s.tp / s.tps + 0.5) or nil}
            out.outfits[s.outfit] = outfits.of(name, s.outfit)
        end
        local text, warn = verdict(g.list)
        out.groups[i] = {title = title(g), kind = g.kind, rounds = ROUNDS[g.kind] or false, rows = rows, more = math.max(0, #g.list - ROWS),
            says = text, warn = warn}
    end
    return out
end

-- In chat: word is part of the name of a weaponskill or spell, or nothing for the ones used most.
function sums.tell(name, job, word, say)
    open(name)
    local found = {}
    for _, g in ipairs(groups_of(job)) do
        if not word or title(g):lower():find(word:lower(), 1, true) then found[#found + 1] = g end
    end
    if #found == 0 and word then return say(('Nothing with %s in it on %s yet'):format(word, job)) end
    if #found == 0 then return say(('Nothing on %s yet. It fills up as you fight'):format(job)) end
    local function times(s) return commas(s.uses) .. (ROUNDS[s.kind] and ' rounds' or s.uses == 1 and ' time' or ' times') end
    for i = 1, math.min(#found, word and 3 or 5) do
        local g = found[i]
        local best = g.list[1]
        if word then
            say(title(g) .. ' on ' .. job .. ':')
            for k = 1, math.min(#g.list, 4) do
                local s = g.list[k]
                say(('  %s: %s on average, %s%s'):format(called(s), commas(average(s)), times(s), s.tps > 0 and (' at %s TP'):format(commas(s.tp / s.tps)) or ''))
            end
            say('  ' .. (verdict(g.list)))
        else
            say(('%s: %s on average with %s, %s. %d %s in all'):format(title(g), commas(average(best)), called(best), times(best),
                #g.list, #g.list == 1 and 'outfit' or 'outfits'))
        end
    end
    if word then say('Enemies, food and buffs were not the same each time, so see this as a hint') end
    if not word then say('//ap damagelog and a name, like //ap damagelog savage blade, compares the outfits') end
end

return sums
