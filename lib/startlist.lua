-- The commands a profile runs when it goes on: after you log in, change to its job or switch to it. Each is what you would type after //ap.
-- They run once. Saving the profile on the page, renaming it or reading it again does not run them again.
local startlist = {}

local given -- profile(), run(args) does one command, say(text), gear = what GearSwap told: see `gear` in AutoPilot.lua
function startlist.setup(g) given = g end

local NOT_HERE = {profile = true, profiles = true, reload = true, import = true} -- these load a profile, so two lists could go round for ever
local WAIT, LONGEST, APART = 1, 5, 0.3 -- seconds: before the first one, at most when GearSwap has not told its modes yet, and between two
local due -- what still has to run: {since = when the waiting began, list, next = which one, at = when}

local function commands() return require('lib/profile').commands((given.profile() or {}).start) end

-- A profile was loaded: its commands run in a moment.
function startlist.loaded() due = {} end

-- What had not run yet never does.
function startlist.stop() due = nil end

-- Loads the same profile again: what had not run yet still does, and the rest does not start over.
function startlist.saving(load)
    local was = due
    load()
    due = was
end

local function one(line)
    local args = {}
    for word in line:gmatch('%S+') do args[#args + 1] = word end
    if NOT_HERE[args[1]:lower():gsub('^[-/]+', '')] then return given.say(("//ap %s can't be one of the commands a profile starts with"):format(line)) end
    local ok, problem = pcall(given.run, args)
    if not ok then given.say(('//ap %s did not work: %s'):format(line, tostring(problem))) end
end

-- Each moment you are in the game.
function startlist.step(now)
    if not due then return end
    if not due.since then due.since = now end
    if not due.list then
        if now - due.since < (given.gear.linked and WAIT or LONGEST) then return end
        due.list, due.next, due.at = commands(), 1, now
        if #due.list > 0 then given.say('This profile starts with: ' .. table.concat(due.list, ', ')) end
    end
    if now < due.at then return end
    local line = due.list[due.next]
    if not line then due = nil return end
    due.next, due.at = due.next + 1, now + APART
    one(line)
end

-- //ap profile start, and //ap profile start now
function startlist.command(text)
    local list = commands()
    if #list == 0 then return given.say('This profile starts with no commands. Write them under Profiles on the page: //ap ui') end
    if text:lower() == 'now' then due = {since = -math.huge} return end
    given.say('This profile starts with: ' .. table.concat(list, ', ') .. '. Type //ap profile start now to run them')
end

-- A profile somebody gave you: its text without the commands, and what those were, or nil if it has none.
function startlist.leave_out(text)
    local json = require('lib/json')
    local raw = json.decode(text)
    local list = type(raw) == 'table' and require('lib/profile').commands(raw.start) or {}
    if #list == 0 then return text end
    raw.start = json.list({})
    return json.encode(raw), table.concat(list, ', ')
end

return startlist
