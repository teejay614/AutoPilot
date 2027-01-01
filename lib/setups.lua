-- Several profiles for one job and support job, for different content. Main is profiles/WAR_SAM.json, as it always was,
-- and the others are profiles/WAR_SAM@Name.json. One is in use, and that is remembered for each character and job.
local json, files = require('lib/json'), require('lib/files')
local setups = {}

local given -- say(text), load(same) reads the profile in use again, same: you were on it already, text() is that profile as a file, mode(kind, name) is for its gear and weapon mode
function setups.setup(g) given = g end
setups.loaded = nil -- the file the profile in use was read from, like WAR_SAM@Sortie. Another one if its own is damaged

local USAGE = 'Type //ap profile and a name to switch, or new, rename or delete and a name'
local TAKEN = {main = true, new = true, rename = true, delete = true, list = true, next = true, gear = true, weapon = true, start = true,
    con = true, prn = true, aux = true, nul = true} -- the last four are names Windows keeps for itself
local owner, chosen     -- whose choices these are, and the name in use for each job: {WAR_SAM = 'Sortie'}
local listed, found = nil, {} -- the job the names in `found` are for

local function me() return windower.ffxi.get_player() end
local function job_of(p) return p.main_job .. '_' .. (p.sub_job or 'NONE') end
local function folder() return windower.addon_path .. 'profiles/' end
local function path_of(p, name) return folder() .. job_of(p) .. (name and '@' .. name or '') .. '.json' end
local function memory(p) return windower.addon_path .. 'data/' .. p.name .. '_setups.json' end

-- The choices made in game with commands, kept apart from the profile until the page saves it.
function setups.changes(p, name) return windower.addon_path .. 'data/' .. p.name .. '_' .. job_of(p) .. (name and '@' .. name or '') .. '.lua' end

local function choices(p)
    if owner ~= p.name then owner, chosen = p.name, files.read_json(memory(p)) end
    return chosen
end

-- Looks in the folder again. Only when something may have changed, as this is asked for with each news the page gets.
local function look(p)
    listed, found = job_of(p), {}
    local start = listed .. '@'
    for _, file in ipairs(windower.get_dir(folder()) or {}) do
        local name = file:sub(1, #start) == start and file:match('^[^@]+@(.+)%.json$')
        if name then found[#found + 1] = name end
    end
    table.sort(found, function(a, b) return a:lower() < b:lower() end)
end

-- The names besides Main, for the job you are on.
function setups.list(p)
    if listed ~= job_of(p) then look(p) end
    return found
end

-- The name as it is written in the list, whatever capitals you typed. nil if there is none.
local function find(p, name)
    for _, n in ipairs(setups.list(p)) do if n:lower() == name:lower() then return n end end
end

-- The name of the one in use, or nil for Main.
function setups.current(p)
    local name = choices(p)[job_of(p)]
    return type(name) == 'string' and find(p, name) or nil
end

-- What its files are called: WAR_SAM, or WAR_SAM@Sortie.
function setups.file(p)
    local name = setups.current(p)
    return job_of(p) .. (name and '@' .. name or '')
end

-- Called before the profile is read: looks again, and says so if the one in use is gone.
function setups.check(p)
    look(p)
    local name = choices(p)[job_of(p)]
    if name == nil or setups.current(p) then return end
    chosen[job_of(p)] = nil
    files.write(memory(p), json.encode(chosen))
    given.say(('The profile %s is gone, so Main is used'):format(tostring(name)))
end

-- Looks again before a list or a change. If the one in use has gone, its settings must not end up in Main: that is loaded instead.
local function look_again(p)
    look(p)
    if choices(p)[job_of(p)] ~= nil and not setups.current(p) then given.load() end
end

-- Where a profile from the page goes: its file, that of its changes, and whether that is the one in use. '' is Main. nil if there is none of that name.
function setups.target(p, name)
    local now = setups.current(p)
    if type(name) ~= 'string' then return path_of(p, now), setups.changes(p, now), true end
    local there = name ~= '' and find(p, name) or nil
    if name ~= '' and not there then return end
    return path_of(p, there), setups.changes(p, there), there == now
end

local function switch(p, name, same)
    choices(p)[job_of(p)] = name
    look(p)
    files.write(memory(p), json.encode(chosen))
    given.load(same)
end

-- What is wrong with a new name, or nil.
local function wrong(p, name, instead_of)
    if name == '' then return 'Give it a name too, like //ap profile new Sortie' end
    if #name > 24 or name:find("[^%w %-']") then return "A name can have up to 24 letters, numbers, spaces, - and '" end
    if TAKEN[name:lower()] then return 'That name is taken. Pick another one' end
    local there = find(p, name)
    if there and there ~= instead_of then return 'There is a profile called ' .. there .. ' already' end
end

local act = {}

function act.use(p, name)
    local there = name ~= '' and name:lower() ~= 'main' and find(p, name) or nil
    if not there and name ~= '' and name:lower() ~= 'main' then return false, 'There is no profile called ' .. name .. ' for this job' end
    switch(p, there)
    return true, 'Profile: ' .. (there or 'Main')
end

function act.new(p, name)
    local problem = wrong(p, name)
    if problem then return false, problem end
    if not files.write(path_of(p, name), given.text()) then return false, 'Could not write the profile file' end
    os.remove(setups.changes(p, name)) -- of an older one with this name
    switch(p, name, true)
    return true, ('Profile: %s. It is a copy, and what you change now stays in it'):format(name)
end

function act.rename(p, name)
    local now = setups.current(p)
    if not now then return false, 'Main keeps its name. Use //ap profile new to make a copy of it' end
    local problem = wrong(p, name, now)
    if problem then return false, problem end
    local from, to = setups.changes(p, now), setups.changes(p, name)
    if not os.rename(path_of(p, now), path_of(p, name)) then return false, 'Could not rename the file' end
    if from:lower() ~= to:lower() then os.remove(to) end -- of an older one with this name
    os.rename(from, to) -- what you changed in game goes along. There may be none
    switch(p, name, true)
    return true, ('%s is called %s now'):format(now, name)
end

function act.delete(p, name)
    if name:lower() == 'main' then return false, 'Main always stays' end
    if name == '' then return false, 'Say which one, like //ap profile delete Sortie' end
    local there, now = find(p, name), setups.current(p)
    if not there then return false, 'There is no profile called ' .. name .. ' for this job' end
    local whole = there == now and setups.loaded == setups.file(p) -- not if it was damaged, as Main is loaded then
    if whole and not files.write(path_of(p, there), given.text()) then return false, 'Could not write the profile file' end
    local backup = windower.addon_path .. 'backup'
    windower.create_dir(backup)
    windower.create_dir(backup .. '/profiles')
    local kept = ('%s/profiles/%s@%s %s'):format(backup, job_of(p), there, os.date('%Y-%m-%d %H-%M-%S'))
    if not os.rename(path_of(p, there), kept .. '.json') then return false, 'Could not move the file' end
    if whole then os.remove(setups.changes(p, there)) -- they are in the file
    else os.rename(setups.changes(p, there), kept .. '.lua') end
    if there == now then switch(p, nil) else look(p) end
    return true, ('Deleted %s. A copy is in AutoPilot/backup/profiles'):format(there)
end

-- What the page asks: use, new, rename or delete, and a name. Returns whether it worked, and what to say.
function setups.ask(what, name)
    local p = me()
    if not p or not act[what] then return false, 'That did not work. Log in first' end
    look_again(p)
    return act[what](p, name:match('^%s*(.-)%s*$'))
end

-- //ap profile ...
function setups.command(args)
    local p = me()
    local what, rest = (args[2] or ''):lower(), table.concat(args, ' ', 3)
    look_again(p)
    if what == '' or what == 'list' then
        local now = setups.current(p)
        local names = {now and 'Main' or 'Main (in use)'}
        for _, n in ipairs(found) do names[#names + 1] = n == now and n .. ' (in use)' or n end
        given.say('Profiles: ' .. table.concat(names, ', '))
        return given.say(USAGE)
    end
    if (what == 'gear' or what == 'weapon') and not find(p, table.concat(args, ' ', 2)) then return given.mode(what, rest) end -- unless one has that name
    if what == 'start' and not find(p, table.concat(args, ' ', 2)) then return require('lib/startlist').command(rest) end
    local _, text
    if what == 'next' then
        local now, at = setups.current(p), 0
        for i, n in ipairs(found) do if n == now then at = i end end
        _, text = act.use(p, found[at + 1] or '')
    elseif act[what] and what ~= 'use' then _, text = act[what](p, rest)
    else _, text = act.use(p, table.concat(args, ' ', 2)) end
    given.say(text)
end

return setups
