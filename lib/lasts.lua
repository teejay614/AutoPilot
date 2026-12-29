-- How long each kind of enemy lasts against you, so an ability with a long wait isn't spent on one that dies in a few seconds.
-- Kept for each character in data/NAME_lasts.json. lib/snapshot.lua tells it what you fight, and lib/roles.lua asks lasts.saved.
local json = require('lib/json')
local files = require('lib/files')
local every = require('lib/everyjob')
local lasts = {MOST = 500, FIGHTS = 5} -- kinds of enemy to keep, and the latest fights of each that count, so new gear or another party shows soon

local WAIT = 30  -- seconds between two saves
local LATE = 20  -- HP% it had left when you joined in: with less than this, the fight says too little about it
local NEAR = 20  -- yalms: an enemy that your party fights further away than this is not part of your fight
local GAP = 1    -- seconds between two looks. After more than this you were away, and that time doesn't count
local CHOICES = {use = true, save = true}
local WORDS = {long = 'use', short = 'save', auto = 'auto'} -- what you type
local owner, list, known = nil, {}, {} -- list: {name, times = the latest last, choice = 'use', 'save' or nil, last = when}. known[lower case name] = that one
local fights, aim = {}, {}             -- fights[enemy id] = {name, from = its HP% when you joined in, spent = seconds since then}. aim = {id, at} at the last look
local changed, saved = false, 0

local function path(name) return windower.addon_path .. 'data/' .. name .. '_lasts.json' end

function lasts.save()
    if not owner or not changed then return end
    changed = not files.write(path(owner), json.encode(json.list(list)))
end

local function open(name)
    lasts.save()
    owner, list, known, fights, aim, changed = name, {}, {}, {}, {}, false
    for _, r in ipairs(files.read_json(path(name))) do
        if type(r) == 'table' and type(r.name) == 'string' and not known[r.name:lower()] then
            local row = {name = r.name, times = json.list({}), choice = CHOICES[r.choice] and r.choice or nil, last = tonumber(r.last) or 0}
            for _, n in ipairs(type(r.times) == 'table' and r.times or {}) do
                if type(n) == 'number' and n >= 0 and #row.times < lasts.FIGHTS then row.times[#row.times + 1] = n end
            end
            list[#list + 1], known[r.name:lower()] = row, row
        end
    end
end

-- The line of this enemy, a new one if there is none yet. It then lets go of the one you fought longest ago, but never of your own choices.
local function line(name)
    local row = known[name:lower()]
    if row then return row end
    if #list >= lasts.MOST then
        local oldest
        for i, r in ipairs(list) do if not r.choice and (not oldest or r.last < list[oldest].last) then oldest = i end end
        if oldest then
            known[list[oldest].name:lower()] = nil
            table.remove(list, oldest)
        end
    end
    row = {name = name, times = json.list({}), last = 0}
    list[#list + 1], known[name:lower()] = row, row
    return row
end

-- How many seconds it usually lasts, or nil. The middle one of the latest fights, so one odd fight changes nothing.
local function usual(row)
    if not row or #row.times == 0 or not every.on('records') then return end
    local t = {}
    for i, n in ipairs(row.times) do t[i] = n end
    table.sort(t)
    return (t[math.ceil(#t / 2)] + t[math.floor(#t / 2) + 1]) / 2
end

------------------------------------------------------------------ learning

-- Call this with each snapshot. Only the time you fight it yourself counts, from the first HP it loses. So running up to it doesn't,
-- and neither does an enemy that waits its turn.
function lasts.look(s)
    if s.player.name ~= owner then open(s.player.name) end
    if not every.on('records') then fights, aim = {}, {} end
    local t = every.on('records') and s.engaged and s.target
    if t then
        local f = fights[t.id]
        if not f or t.hpp >= f.from then
            f = {name = t.name, from = t.hpp, spent = 0} -- it has lost nothing yet, or got it all back
            fights[t.id] = f
        elseif aim.id == t.id and s.now > aim.at and s.now - aim.at <= GAP then f.spent = f.spent + s.now - aim.at end
        aim = {id = t.id, at = s.now}
    end
    if changed and (s.now - saved >= WAIT or s.now < saved) then
        saved = s.now
        lasts.save()
    end
end

-- Something died. If others had started on it, the time is made longer to match.
function lasts.died(id, date)
    local f = fights[id]
    fights[id] = nil -- its number is used again
    if not owner or not f or f.from < LATE then return end
    local row = line(f.name)
    row.name, row.last, changed = f.name, date, true
    table.insert(row.times, 1, math.floor(f.spent * 1000 / f.from + 0.5) / 10)
    row.times[lasts.FIGHTS + 1] = nil
end

-- You zoned: the numbers are for other enemies there.
function lasts.clear() fights, aim = {}, {} end

------------------------------------------------------------------ deciding

-- Why this ability waits for another enemy, or nothing. foe: the enemy you fight.
-- An enemy it doesn't know yet gets the ability: it may be a tough one, and one kill later it knows.
function lasts.saved(a, s, foe)
    local row = a.lasts and foe and foe.name and known[foe.name:lower()]
    if not row or row.choice == 'use' then return end
    if row.choice == 'save' then return 'you save it on ' .. row.name end
    local total = usual(row)
    if not total then return end
    local f = fights[foe.id]
    if f and f.spent >= a.lasts and foe.hpp >= 50 then return end -- this one takes longer than usual, and has half to go
    for _, m in ipairs(s.enemies or {}) do -- several quick ones in a row are worth it too
        if m.id ~= foe.id and (s.party.ids[m.claim_id] or m.hitting_us) and m.distance <= NEAR * NEAR then
            local other = known[m.name:lower()]
            local more = other and other.choice ~= 'use' and (other.choice == 'save' and 0 or usual(other))
            if not more then return end -- one that lasts, or that it doesn't know
            total = total + more
        end
    end
    if total < a.lasts then return row.name .. ' dies fast' end
end

------------------------------------------------------------------ your choices

-- choice: 'use' always, 'save' always, or 'auto' to go by what it learned. Returns whether that worked.
function lasts.choose(name, choice)
    if not owner or name == '' or #name > 40 or not (CHOICES[choice] or choice == 'auto') then return false end
    if choice == 'auto' and not known[name:lower()] then return true end
    line(name).choice, changed = CHOICES[choice] and choice or nil, true
    lasts.save()
    return true
end

-- For the page: your own choices first, then the latest.
function lasts.state()
    local rows = json.list({})
    for i, r in ipairs(list) do rows[i] = {name = r.name, seconds = usual(r), fights = #r.times, choice = r.choice or 'auto', last = r.last} end
    table.sort(rows, function(a, b)
        if (a.choice ~= 'auto') ~= (b.choice ~= 'auto') then return a.choice ~= 'auto' end
        if a.last ~= b.last then return a.last > b.last end
        return a.name < b.name
    end)
    return {rows = rows}
end

-- //ap lasts. target: the name of the enemy you target, or nil.
function lasts.command(args, target, say)
    local function tell(r)
        local time = r.seconds and ('lasts about %.0f s'):format(r.seconds) or 'not fought yet'
        say(('%s: %s%s'):format(r.name, time, r.choice == 'use' and '. You always use abilities on it' or r.choice == 'save' and '. You save abilities on it' or ''))
    end
    local word = args[2] and WORDS[args[#args]:lower()]
    local name = word and table.concat(args, ' ', 2, #args - 1) or table.concat(args, ' ', 2)
    if name == '' and word then name = target or '' end
    if word then
        if not lasts.choose(name, word) then return say('Target an enemy, or type its name: //ap lasts <enemy> long, short or auto') end
        if not known[name:lower()] then return say(name .. ': goes by how long it lasts') end
    end
    local n = 0
    for _, r in ipairs(lasts.state().rows) do
        if n < 10 and (word and r.name:lower() == name:lower() or not word and r.name:lower():find(name:lower(), 1, true)) then
            n = n + 1
            tell(r)
        end
    end
    if n == 0 then say(name == '' and 'Nothing yet. It learns from each enemy you kill' or 'Never fought ' .. name) end
end

return lasts
