-- The need list: for the job you are on, the items that would raise what it does the most, section by section.
-- lib/gearfit.lua finds what each kind of set would gain (BestInSlot-Need.lua), in the background. This picks from that, keeps the last answer
-- for each job in data/needs/, a line for each set, and says it. How it picks:
--   A gain is in percent of what the set is for: damage, healing, casting time. 4% more healing still isn't the same as 4% more damage,
--   so the sections are never mixed in one ranking. Each has a list of its own, and the short list takes turns: a section that matters more to the job has more turns.
--   In a section an item counts for how many of the sets it raises, and by how much. Once an item is on the list, the next ones only count for what they add to it.
local json = require('lib/json')
local files = require('lib/files')
local needlist = {SHORT = 5, LONG = 10}

local FORMAT = 2 -- goes up when what is kept changes, so old answers are made again
local LEAST = 2  -- percent in at least one set. Less hardly helps
-- Seconds: after you change jobs, for your bags to stay the same, after it could not start, after it went wrong, and between looks whether your gear changed
local WAIT = {job = 20, same = 6, retry = 60, wrong = 600, check = 1800}
local BUDGET = .003 -- seconds of a frame, for what nobody waits for

needlist.SECTIONS = {
    {'melee', 'Hitting'}, {'ws', 'Weaponskills'}, {'ranged', 'Shooting'}, {'pet', 'Pet'}, {'healing', 'Healing'}, {'magic', 'Magic damage'}, {'enfeebling', 'Enfeebling'},
    {'enhancing', 'Enhancing'}, {'songs', 'Songs'}, {'geomancy', 'Geomancy'}, {'casting', 'Casting speed'}, {'alive', 'Tanking and staying alive'}, {'idle', 'Idle'},
}
local NAMES = {}
for i, s in ipairs(needlist.SECTIONS) do NAMES[s[1]] = {at = i, name = s[2]} end

-- What takes weeks and not an evening. By where a piece comes from, in BestInSlot-Gear.lua
local PROJECT = {['Odyssey'] = true, ['Dynamis Divergence'] = true, ['Abjuration, crafted'] = true, ['The Voracious Resurgence'] = true, ['Seekers of Adoulin'] = true, ['Sortie'] = true,
    ['Reforged armor'] = true, ['Omen'] = true, ['Master Trial'] = true}
local FROM = {Crafted = 'crafted', ['Abjuration, crafted'] = 'from an abjuration, crafted'}
local DOUBT = .6 -- for a piece whose place is taken by one that does something without a number
local OWNED = {rank = true, augments = true} -- you have it already, so buying it is no use
local STATS_ONLY = {alive = true, idle = true} -- a percent means nothing there

local function round(n) return math.floor(n * 10 + .5) / 10 end

------------------------------------------------------------------ picking

-- What nobody has to look for any more: skip[key] for things you don't want on this job, have[key] for what you say you have
local function left_out(x, no) return no.skip[x.key] or no.have[x.key] or no.have[tostring(x.id)] end

-- One section: its items, the best first. rows: the sets of this section
local function rank(rows, no, most)
    local out, got, listed, whole, top = {}, {}, {}, 0, 0
    for i, r in ipairs(rows) do
        got[i] = {}
        whole, top = whole + r.importance, math.max(top, r.importance)
        -- what you have in another bag goes on first, so an item to get has to beat that
        for _, x in ipairs(r.get) do if x.kind == 'away' and not no.have[x.key] then got[i][x.slot] = math.max(got[i][x.slot] or 0, x.gain) end end
    end
    while #out < most do
        local sum, best = {}, nil
        for i, r in ipairs(rows) do
            local seen = {} -- a ring can be there for both hands
            for _, x in ipairs(r.get) do
                local more = x.gain - (got[i][x.slot] or 0)
                if x.kind ~= 'away' and not listed[x.key] and not left_out(x, no) and more > 0 then
                    local s = sum[x.key] or {key = x.key, total = 0, peak = 0, sets = 0, slots = {}}
                    sum[x.key] = s
                    local before = seen[x.key] or 0
                    if more > before then
                        s.total = s.total + (more - before) * r.importance
                        if before == 0 then s.sets = s.sets + 1 end
                        seen[x.key], s.slots[i] = more, x.slot
                        if more * r.importance > s.peak then s.peak, s.x, s.row, s.more = more * r.importance, x, r, more end
                    end
                end
            end
        end
        for _, s in pairs(sum) do
            s.worth = (.5 * s.total / whole + .5 * s.peak / top) * (s.x.look and DOUBT or 1)
            if s.more >= LEAST and (not best or s.worth > best.worth or s.worth == best.worth and s.key < best.key) then best = s end
        end
        if not best then break end
        listed[best.key] = true
        for i, r in ipairs(rows) do
            for _, x in ipairs(r.get) do if x.key == best.key and best.slots[i] == x.slot then got[i][x.slot] = math.max(got[i][x.slot] or 0, x.gain) end end
        end
        -- the other pieces of one set that only need their rank are one job to do, not five
        local family = best.x.kind == 'rank' and best.x.name:match('^%S+')
        local first
        for _, o in ipairs(out) do if family and o.family == family then first = o end end
        if first then first.others[#first.others + 1] = best.x.name
        else
            local x = {}
            for k, v in pairs(best.x) do x[k] = v end
            x.gain, x.more, x.label, x.sets, x.worth, x.family, x.others = round(best.x.gain), best.more, best.row.label, best.sets, best.worth, family or nil, {}
            out[#out + 1] = x
        end
    end
    return out
end

-- The whole list of one job. found: what gearfit made. no: {skip, have}. worth(id): whether it sells, and for how much
function needlist.pick(found, no, worth)
    local rows, list = {}, {job = found.job, sections = {}, first = {}, away = {}, hidden = {}, weapons = found.weapons or {}, odd = found.odd or {}}
    local away, hidden = {}, {}
    for _, r in ipairs(found.rows or {}) do
        rows[r.section] = rows[r.section] or {}
        table.insert(rows[r.section], r)
        for _, x in ipairs(r.get) do
            local better = away[x.key]
            if x.kind == 'away' and x.gain >= LEAST and not no.have[x.key] and not no.skip[x.key] and not (better and better.gain >= x.gain) then
                away[x.key] = {id = x.id, key = x.key, name = x.name, where = x.away, gain = round(x.gain), label = r.label, now = x.now, stats = x.stats, section = NAMES[r.section].name, plain = STATS_ONLY[r.section]}
            end
        end
    end
    for _, x in pairs(away) do list.away[#list.away + 1] = x end
    table.sort(list.away, function(a, b) if a.gain ~= b.gain then return a.gain > b.gain end return a.name < b.name end)
    for key, share in pairs(found.sections or {}) do
        if rows[key] then
            local items = rank(rows[key], no, needlist.LONG)
            for _, x in ipairs(items) do
                x.section, x.plain = NAMES[key].name, STATS_ONLY[key]
                x.sells, x.price = worth(x.id)
                x.project = PROJECT[x.from or ''] and (not x.sells or OWNED[x.kind]) or nil
            end
            list.sections[#list.sections + 1] = {key = key, name = NAMES[key].name, share = share, items = items}
        end
    end
    table.sort(list.sections, function(a, b) if a.share ~= b.share then return a.share > b.share end return NAMES[a.key].at < NAMES[b.key].at end)
    -- The short list. Each section in turn, by its share, and no item twice: a second cape with other augments is in its section
    local at, taken, on = {}, {}, {}
    while #list.first < needlist.SHORT do
        local best, turn, most_worth -- as much right to a turn: the one that gains more
        for _, s in ipairs(list.sections) do
            local i = (at[s] or 0) + 1
            while s.items[i] and on[s.items[i].name] do i = i + 1 end
            at[s] = i - 1
            local mine, x = s.share / ((taken[s] or 0) + 1), s.items[i]
            if x and (not turn or mine > turn or mine == turn and x.worth > most_worth) then best, turn, most_worth = s, mine, x.worth end
        end
        if not best then break end
        at[best], taken[best] = at[best] + 1, (taken[best] or 0) + 1
        local x = best.items[at[best]]
        on[x.name] = true
        list.first[#list.first + 1] = x
    end
    for _, r in ipairs(found.rows or {}) do
        for _, x in ipairs(r.get) do
            if left_out(x, no) and not hidden[x.key] then
                hidden[x.key] = true
                list.hidden[#list.hidden + 1] = {key = x.key, name = x.name, why = no.skip[x.key] and 'skip' or 'have', augments = x.augments}
            end
        end
    end
    table.sort(list.hidden, function(a, b) return a.name .. a.key < b.name .. b.key end)
    return list
end

------------------------------------------------------------------ in words

-- What it does: "Savage Blade: about +4% over your Nyame Mail"
function needlist.reason(x)
    local over = x.now and x.now ~= x.name and ' over your ' .. x.now or x.now and ' over the one you have' or ''
    if x.plain then return ('%s: %s%s'):format(x.label, x.stats, over) end
    return ('%s: about +%s%%%s'):format(x.label, x.gain >= 10 and math.floor(x.gain + .5) or x.gain, over)
end

-- What it takes to get it
function needlist.how(x)
    local parts, bought = {}, 'can be bought' .. (x.price and (', about %s gil'):format(tostring(x.price):reverse():gsub('(%d%d%d)', '%1,'):reverse():gsub('^,', '')) or '')
    local function add(text) parts[#parts + 1] = text end
    if x.kind == 'rank' then add(('you have it at rank %d of %d'):format(x.rank or 0, x.max)) if x.others[1] then add('then ' .. table.concat(x.others, ', ')) end
    elseif x.kind == 'augments' then add('you have one, but not with ' .. (x.augments and table.concat(x.augments, ', ') or 'its best augments'))
    elseif x.kind == 'second' then add('a second one')
    elseif x.kind == 'upgrade' then add(x.sells and bought .. ', or made from your ' .. x.have or 'upgrade of your ' .. x.have) end
    if x.sells and x.kind ~= 'upgrade' and not OWNED[x.kind] then add(bought) end
    if x.from == 'Reforged armor' and x.sells and not OWNED[x.kind] then return parts[1]:sub(1, 1):upper() .. parts[1]:sub(2) end
    if x.from then add(x.one and 'one ring to choose from ' .. x.from or FROM[x.from] or 'from ' .. x.from) elseif not x.sells and x.kind ~= 'rank' and x.kind ~= 'augments' then add('where to get it is not known here') end
    if x.project then add('a long project') end
    local text = table.concat(parts, ', ')
    return text:sub(1, 1):upper() .. text:sub(2)
end
-- What the piece it replaces does that has no number
function needlist.doubt(x) return x.look and ('Look first: your %s has %s'):format(x.now, x.look) or nil
end

function needlist.few(list)
    local n = #list.first
    if n >= needlist.SHORT then return end
    return n == 0 and 'Nothing you can still get would help this job much. Your sets are about as good as they get'
        or ('Only %d %s would really help this job. The rest adds hardly anything, so it is left out'):format(n, n == 1 and 'item' or 'items')
end

-- One item on one line. whole: with the stats, for a file
local function line(i, x, section, whole)
    local text = ('%d. %s%s. %s%s. %s.'):format(i, x.name, section and ' (' .. x.section .. ')' or '', needlist.reason(x), whole and not x.plain and ' (' .. x.stats .. ')' or '', needlist.how(x)) .. (whole and x.look and ' ' .. needlist.doubt(x) .. '.' or '')
    return (text:gsub('%.%.', '.')) -- some names end with one
end

-- The lines for chat
function needlist.lines(list)
    local L = {('Need list for %s. All of it is on the Gear page: //ap ui'):format(list.job)}
    for i, x in ipairs(list.first) do L[#L + 1] = line(i, x, true) end
    L[#L + 1] = needlist.few(list)
    if list.away[1] then L[#L + 1] = ('You have this already, move it to a wardrobe: %s (%s)%s'):format(list.away[1].name, list.away[1].where, list.away[2] and (' and %d more'):format(#list.away - 1) or '') end
    return L
end

-- All of it, for a file
function needlist.text(list)
    local L = {'Need list for ' .. list.job .. ', made ' .. (list.made or '?'), '', 'The gains are estimates from the stats on the gear, at its top augments, and not a damage test.', '', '=== Go for these first ==='}
    for i, x in ipairs(list.first) do L[#L + 1] = line(i, x, true, true) end
    L[#L + 1] = needlist.few(list)
    for _, s in ipairs(list.sections) do
        L[#L + 1] = ''
        L[#L + 1] = '=== ' .. s.name .. ' ==='
        for i, x in ipairs(s.items) do L[#L + 1] = line(i, x, false, true) end
        if #s.items == 0 then L[#L + 1] = 'Nothing that would help much.' end
    end
    local function part(title, items) if items[1] then L[#L + 1] = '' L[#L + 1] = '=== ' .. title .. ' ===' for _, text in ipairs(items) do L[#L + 1] = text end end end
    local moves, hidden = {}, {}
    for i, x in ipairs(list.away) do moves[i] = ('%s, in your %s. %s'):format(x.name, x.where, needlist.reason(x)) end
    for i, x in ipairs(list.hidden) do hidden[i] = x.name .. (x.why == 'skip' and ', not interested' or ', you have it') end
    part('You have these already: move them to a wardrobe', moves)
    part("Weapons, shields and instruments your job file names and you don't have. These are not scored", list.weapons)
    part('Names in the job file that are not real items (typos?)', list.odd)
    part('Left out, as you asked', hidden)
    return table.concat(L, '\r\n') .. '\r\n'
end

------------------------------------------------------------------ keeping and making it

local given -- see setup
local kept = {} -- [job] = what was found, once it is read from its file
local wanted, making, made_for, problem, told = nil, nil, nil, {}, {} -- what to make next, {job, asked} that is being made, and for whom; told[job]: said this session
local steps = {} -- things to do a little at a time, one after the other: see slowly()

local function me() return windower.ffxi.get_player() end
local function folder() return windower.addon_path .. 'data/needs/' end
local function id_of(job) for id = 1, 22 do if require('resources').jobs[id].ens == job then return id end end end

-- Another character logged in: nothing of the last one counts
function needlist.forget(name) made_for, kept, told, problem, wanted, steps = name, {}, {}, {}, nil, {} end
local function whose()
    local name = me() and me().name
    if name ~= made_for then needlist.forget(name) end
    return name
end

local function choices(name)
    local t = files.read_json(folder() .. name .. '.json')
    t.skip, t.have = type(t.skip) == 'table' and t.skip or {}, type(t.have) == 'table' and t.have or {}
    return t
end
local function no_for(name, job)
    local t = choices(name)
    return {skip = type(t.skip[job]) == 'table' and t.skip[job] or {}, have = t.have}
end

-- Does f(pause) over a few frames. It has to call pause() often
local function slowly(f) steps[#steps + 1] = coroutine.create(function() f(coroutine.yield) end) end
local function step()
    local till, work = os.clock() + BUDGET, steps[1]
    repeat
        local ok, why = coroutine.resume(work)
        if not ok or coroutine.status(work) == 'dead' then
            if steps[1] == work then table.remove(steps, 1) end
            if not ok then given.say('Need list: ' .. tostring(why)) end
            return
        end
    until os.clock() >= till
end

-- Whether a file has what is needed of it. It may be damaged, or from an older version
local function sound(t)
    if type(t) ~= 'table' or t.format ~= FORMAT or type(t.rows) ~= 'table' or type(t.sections) ~= 'table' then return false end
    for _, r in ipairs(t.rows) do
        if type(r) ~= 'table' or not NAMES[r.section] or type(r.importance) ~= 'number' or type(r.label) ~= 'string' or type(r.get) ~= 'table' then return false end
        for _, x in ipairs(r.get) do if type(x) ~= 'table' or type(x.key) ~= 'string' or type(x.gain) ~= 'number' or type(x.name) ~= 'string' or type(x.slot) ~= 'string' or not x.id then return false end end
    end
    for key, share in pairs(t.sections) do if not NAMES[key] or type(share) ~= 'number' then return false end end
    return true
end

local function file_for(name, job) return folder() .. name .. '_' .. job .. '.jsonl' end
-- The first line is about all of it, and each line after that is a set, so it can be read a little at a time
local function read(path, pause)
    local text, t = files.read(path), nil
    for line in (text or ''):gmatch('[^\n]+') do
        local x = json.decode(line)
        if type(x) ~= 'table' then return false end
        if t then t.rows[#t.rows + 1] = x else t = x t.rows = {} end
        if pause then pause() end
    end
    return t and t.count == #t.rows and sound(t) and t or false
end
local function answer_for(job, pause)
    local name = whose()
    if name and kept[job] == nil then
        local t = read(file_for(name, job), pause)
        if whose() ~= name then return end -- it can take a few frames
        if kept[job] == nil then kept[job] = t end
    end
    return kept[job] or nil
end

function needlist.list(job)
    local found = answer_for(job)
    if not found then return end
    local list = needlist.pick(found, no_for(whose(), job), require('lib/gearfit').worth)
    list.made = found.made
    return list
end

local function keep(job, found, sign)
    found.format, found.sign, found.made = FORMAT, sign, os.date('%Y-%m-%d %H:%M')
    kept[job] = found
    for _, r in ipairs(found.rows) do
        r.get = json.list(r.get)
        for _, x in ipairs(r.get) do x.gain, x.augments = math.floor(x.gain * 100 + .5) / 100, x.augments and json.list(x.augments) or nil end
    end
    found.rows, found.weapons, found.odd = json.list(found.rows), json.list(found.weapons), json.list(found.odd)
    windower.create_dir(windower.addon_path .. 'data')
    windower.create_dir(folder())
    local path = file_for(made_for, job)
    slowly(function(pause)
        local lines = {}
        local function add(t) lines[#lines + 1] = json.encode(t):gsub('\n *', ' ') pause() end -- text has no line ends of its own in it
        local head = {count = #found.rows}
        for k, v in pairs(found) do if k ~= 'rows' then head[k] = v end end
        add(head)
        for _, r in ipairs(found.rows) do add(r) end
        files.write(path, table.concat(lines, '\n') .. '\n')
    end)
end

-- Also when you only stand by and heal: your party has a target then
local function fighting()
    local p = me()
    if not p then return false end
    local foe = windower.ffxi.get_mob_by_target('bt')
    return p.status == 1 or p.in_combat == true or foe ~= nil and (foe.hpp or 0) > 0
end

-- Says the short list, once for each job in a session
local function tell(job)
    local list = needlist.list(job)
    if not list then return end
    told[job] = true
    for _, line in ipairs(needlist.lines(list)) do given.say(line) end
end

-- Starts making the list of a job. asked: you wait for it, so it goes faster and also while you fight. Returns why not
local function make(job, asked, sign)
    local gearfit = require('lib/gearfit')
    local name, mine = whose(), {job = job, asked = asked or false}
    sign = sign or gearfit.sign(id_of(job))
    local function calm() return mine.asked or not fighting(), mine.asked end
    local function mine_now() return wanted and wanted.job == job and whose() == name end
    local why = gearfit.start(job, function(found)
        if making == mine then making = nil end
        if whose() ~= name then return end
        problem[job] = found.problem
        if found.problem then
            if mine_now() then wanted.from = given.now() + WAIT.wrong end
            return
        end
        keep(job, found, sign)
        if mine_now() then wanted.made, wanted.from = true, given.now() end
    end, function(what) -- it went wrong, or was stopped for something you asked for
        if making == mine then making = nil end
        if whose() ~= name then return end
        problem[job] = what
        if mine_now() then wanted.from = given.now() + (what and WAIT.wrong or WAIT.retry) end
    end, 'need', calm)
    if not why then making = mine end
    return why
end

-- setup: {say, now, on = whether the part that changes gear is on, loud = whether it comes by itself. loud(true) and loud(false) keep that}
function needlist.setup(with) given = with end

function needlist.stop() if making then require('lib/gearfit').stop() end end -- also when it is switched off

local next_look = 0
-- Whether the kept list is still right, and if not, makes it
local function look(mine, pause)
    local name, job = whose(), mine.job
    local sign = require('lib/gearfit').sign(id_of(job), pause)
    if not sign or wanted ~= mine or whose() ~= name then return end -- the bags are still loading, or you changed jobs meanwhile
    if mine.sign ~= sign then mine.sign, mine.from = sign, given.now() + WAIT.same return end -- they come in one by one
    local found = answer_for(job, pause)
    if wanted ~= mine or whose() ~= name then return end
    if found and found.sign == sign then mine.made, mine.from = true, given.now() elseif not making then make(job, false, sign) end
end
-- Called often. It does something at most once a second, and nothing while you fight. It sees by itself that you changed jobs or characters
function needlist.tick(now)
    if steps[1] then return step() end
    if now < next_look and next_look - now < 2 then return end
    next_look = now + 1
    local p = me()
    if not p or not whose() or making or not given.on() or fighting() then return end
    if not wanted or wanted.job ~= p.main_job then wanted = {job = p.main_job, from = now + WAIT.job} end
    if now < wanted.from then return end
    local job = wanted.job
    if not wanted.made then
        if not given.loud() then return end
        wanted.from = now + WAIT.retry
        local mine = wanted
        return slowly(function(pause) look(mine, pause) end)
    end
    if not wanted.said then
        wanted.said, wanted.from = true, now + WAIT.check
        if not told[job] and given.loud() then tell(job) end
    else wanted = {job = job, from = now} end -- look again whether your gear changed
end

------------------------------------------------------------------ what you ask for

local HELP = "Use //ap needs, //ap needs war, //ap needs full, or //ap needs on or off for the list when you change jobs"

-- //ap needs, //ap needs war, //ap needs full, //ap needs off
function needlist.command(args)
    local say, word, full = given.say, (args[2] or ''):lower(), false
    if word == 'on' or word == 'off' then
        given.loud(word == 'on')
        return say(word == 'on' and 'Need list: it says what to go for once after you change jobs' or 'Need list: it no longer comes by itself. //ap needs still shows it')
    end
    if not me() then return say('Log in first') end
    whose()
    if word == 'full' then full, word = true, (args[3] or ''):lower() end
    if (args[3] or ''):lower() == 'full' then full = true end
    local job = word == '' and me().main_job or word:upper()
    if not id_of(job) then return say(HELP) end
    local function show()
        local list = needlist.list(job)
        if not list then return say(('Could not make the need list for %s: %s'):format(job, problem[job] or 'it was stopped')) end
        if not full then return tell(job) end
        local file = me().name .. '_' .. job .. '_need_list.txt'
        if not require('lib/gearfit').write(file, needlist.text(list)) then return say('Could not write the file') end
        say('The whole need list is in AutoPilot/exports/' .. file)
    end
    local found = answer_for(job)
    if found and found.sign == require('lib/gearfit').sign(id_of(job)) then return show() end
    local why = needlist.ask(job, show)
    if why then return say(why) end
    say(('Making the need list for %s. It takes a minute or two, and you can go on playing'):format(job))
end

-- Makes it now, whether it is there or not. show() is called at the end. Returns why it can't
function needlist.ask(job, show)
    problem[job] = nil
    if making and making.job == job then making.asked = true
    else
        local why = make(job, true)
        if why then return why end
    end
    if not show then return end
    local function wait()
        if making and making.job == job then return coroutine.schedule(wait, .5) end
        if me() then show() end
    end
    coroutine.schedule(wait, .5)
end

-- The page: {job, skip = key, have = key, back = key, make = true, loud = true or false}. Returns its state, or nil and the problem
function needlist.page(ask)
    local name = whose()
    if not name then return nil, 'Log in first' end
    local job = tostring(ask.job or me().main_job)
    if not id_of(job) then return nil, 'No such job' end
    if type(ask.loud) == 'boolean' then given.loud(ask.loud) end
    local key = ask.skip or ask.have or ask.back
    if key ~= nil then
        if type(key) ~= 'string' or not key:match('^%d+') or #key > 80 then return nil, 'No such item' end
        local t = choices(name)
        if type(t.skip[job]) ~= 'table' then t.skip[job] = {} end
        t.skip[job][key], t.have[key] = ask.skip and true or nil, ask.have and true or nil
        if ask.back then t.have[key:match('^%d+')] = nil end
        windower.create_dir(windower.addon_path .. 'data')
        windower.create_dir(folder())
        if not files.write(folder() .. name .. '.json', json.encode(t)) then return nil, 'Could not save it' end
    end
    local why
    local found = answer_for(job)
    local old = found and not making and found.sign ~= require('lib/gearfit').sign(id_of(job)) or nil
    if ask.make or not found and not problem[job] and not (making and making.job == job) then why = needlist.ask(job) end
    local waiting = why and require('lib/gearfit').busy() or nil -- something else you asked for goes first. The page asks again
    local list = needlist.list(job)
    local out = {job = job, on = given.loud(), making = making and making.job, waiting = waiting, old = old, problem = not waiting and why or problem[job], few = list and needlist.few(list)}
    if list then
        out.made, out.weapons, out.odd, out.away, out.hidden = list.made, json.list(list.weapons), json.list(list.odd), json.list(list.away), json.list(list.hidden)
        local function row(x) return {key = x.key, id = x.id, name = x.name, section = x.section, slot = x.slot, reason = needlist.reason(x), stats = x.stats, how = needlist.how(x), look = needlist.doubt(x), with = x.with, sets = x.sets} end
        out.first, out.sections = json.list({}), json.list({})
        for i, x in ipairs(list.first) do out.first[i] = row(x) end
        for i, s in ipairs(list.sections) do
            out.sections[i] = {name = s.name, items = json.list({})}
            for k, x in ipairs(s.items) do out.sections[i].items[k] = row(x) end
        end
        for i, x in ipairs(list.away) do x.reason = needlist.reason(x) end
    end
    return out
end

return needlist
