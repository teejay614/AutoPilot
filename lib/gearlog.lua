-- When your gear was changed and whether it really went on, for finding out why something stays on or off: data/damage/NAME_gear.tsv.
-- One line for each change, written once the game has answered. It is part of the damage log (lib/damagelog.lua) and has the same switch.
-- Columns of the file:
--   time        when it was asked for, by GearSwap or by hand
--   job, doing  like WHM99/SCH52, and Idle, Engaged...
--   asked       what was asked for: head Nyame Helm; body Nyame Mail
--   seconds     until the last of it was on
--   not on      what the game did not put on, and what was there instead: body Nyame Mail (still Ebers Bliaut +2)
--   too late    what was asked for something else before it was on, as in a quick cast
--   no gear for the slots your fighting set has nothing for, so they never change in a fight. Weapons and ammo are not counted
local outfits = require('lib/outfits')
local log = {MOST = 5e6, HEAD = 'time\tjob\tdoing\tasked\tseconds\tnot on\ttoo late\tno gear for\n'} -- bytes, then it starts over and keeps the last one as .old

local PATIENCE = 3 -- seconds the game has to put it on
local TOGETHER = 0.05 -- seconds between two things that were asked for at once
local ARMOR = {'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist', 'left_ear', 'right_ear', 'left_ring', 'right_ring', 'back'}
local OTHER_NAMES = {left_ear = {'ear1', 'lear', 'learring'}, right_ear = {'ear2', 'rear', 'rearring'}, left_ring = {'ring1', 'lring'}, right_ring = {'ring2', 'rring'}}

local changes = {} -- the ones without an answer yet, the oldest first: {at, time, job, doing, list = {{place, where, name, on, late}}}

function log.path(name) return windower.addon_path .. 'data/damage/' .. name .. '_gear.tsv' end
function log.forget() changes = {} end

-- The slots a fighting set leaves alone. sets: those of the job file, or nil. mode: the gear mode, like DT.
function log.gaps(sets, mode)
    local base = type(sets) == 'table' and sets.OffenseMode
    if type(base) ~= 'table' then return {} end
    local own, out = type(base[mode]) == 'table' and base[mode] or {}, {}
    for _, slot in ipairs(ARMOR) do
        local there = base[slot] or own[slot]
        for _, other in ipairs(OTHER_NAMES[slot] or {}) do there = there or base[other] or own[other] end
        if not there then out[#out + 1] = slot end
    end
    return out
end

-- Gear was asked for: place in outfits.SLOTS, and where the item is (0 takes it off).
function log.asked(place, where, now, player)
    for _, c in ipairs(changes) do
        for _, x in ipairs(c.list) do if x.place == place and not x.on then x.late = true end end
    end
    local c = changes[#changes]
    if not c or now - c.at > TOGETHER or now < c.at then
        c = {at = now, time = os.date('%Y-%m-%d %H:%M:%S'), doing = player.status == 1 and 'Engaged' or player.status == 0 and 'Idle' or 'Status ' .. tostring(player.status),
            job = ('%s%d/%s%d'):format(player.main_job, player.main_job_level or 0, player.sub_job or 'NONE', player.sub_job_level or 0), list = {}}
        changes[#changes + 1] = c
    end
    c.list[#c.list + 1] = {place = place, where = where, name = where > 0 and outfits.name(where) or 'nothing'}
end

-- The game says this is on now.
function log.on(place, where, now)
    for _, c in ipairs(changes) do
        for _, x in ipairs(c.list) do if x.place == place and x.where == where and not x.on and not x.late then x.on = now - c.at end end
    end
end

local function write(name, lines)
    windower.create_dir(windower.addon_path .. 'data/damage')
    local path = log.path(name)
    local f = io.open(path, 'ab')
    if not f then return end
    local size = f:seek('end')
    if size > log.MOST then
        f:close()
        os.remove(path .. '.old')
        os.rename(path, path .. '.old')
        f, size = io.open(path, 'ab'), 0
        if not f then return end
    end
    if size == 0 then f:write(log.HEAD) end
    f:write(table.concat(lines))
    f:close()
end

local function line(c, worn, gaps)
    local asked, missing, late, seconds = {}, {}, {}, 0
    for _, x in ipairs(c.list) do
        local text = outfits.SLOTS[x.place] .. ' ' .. x.name
        asked[#asked + 1] = text
        if x.on then seconds = math.max(seconds, x.on)
        elseif x.late then late[#late + 1] = text
        elseif worn[x.place] ~= x.where then
            local still = worn[x.place] > 0 and outfits.name(worn[x.place]) or 'nothing'
            missing[#missing + 1] = ('%s (still %s)'):format(text, still)
        end
    end
    return table.concat({c.time, c.job, c.doing, table.concat(asked, '; '), ('%.1f'):format(seconds), table.concat(missing, '; '), table.concat(late, '; '),
        table.concat(gaps, ', ')}, '\t') .. '\n'
end

-- Writes down the changes that have their answer, or have waited long enough. sets and mode: see log.gaps. all: do not wait for the rest.
function log.look(name, now, sets, mode, all)
    local lines, left, worn, gaps = {}, {}, nil, nil
    for _, c in ipairs(changes) do
        local done = all or now - c.at >= PATIENCE or now < c.at
        if not done and now - c.at > TOGETHER then
            done = true
            for _, x in ipairs(c.list) do if not x.on and not x.late then done = false end end
        end
        if done then
            worn, gaps = worn or outfits.now(), gaps or log.gaps(sets, mode)
            lines[#lines + 1] = line(c, worn, gaps)
        else left[#left + 1] = c end
    end
    if #lines == 0 then return end
    changes = left
    write(name, lines)
end

return log
