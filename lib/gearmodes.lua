-- The gear mode and weapon mode that go with a profile, like TP and Black Halo. Empty: leave it as it is.
-- They are put on once, when the profile is loaded. What you pick yourself after that stays.
local gearmodes = {}

local given -- profile(), save(), say(text), note(text), gear = what GearSwap told: see `gear` in AutoPilot.lua
function gearmodes.setup(g) given = g end

local KINDS = {
    gear = {command = 'offensemode', now = 'offense', list = 'offense_modes'},
    weapon = {command = 'weaponmode', now = 'weapon', list = 'weapon_modes'},
}
local ORDER = {'gear', 'weapon'}
local due = {} -- what still has to be put on: {[kind] = {name, was = the mode you were in when it had to wait}}

local function chosen(kind) return ((given.profile() or {}).gear_modes or {})[kind] or '' end

-- The mode as GearSwap writes it, whatever capitals you typed. nil if there is none.
local function find(kind, name)
    for mode in given.gear[KINDS[kind].list]:gmatch('[^,]+') do if mode:lower() == name:lower() then return mode end end
end

local function ask_for(kind) due[kind] = chosen(kind) ~= '' and {name = chosen(kind)} or nil end

-- A profile was loaded: its modes go on as soon as GearSwap has told which there are.
function gearmodes.loaded()
    for _, kind in ipairs(ORDER) do ask_for(kind) end
end

-- The page saved the profile you are on: only a choice that is new in it goes on.
function gearmodes.saving(load)
    local was, waited = {gear = chosen('gear'), weapon = chosen('weapon')}, due
    due = {}
    load()
    for _, kind in ipairs(ORDER) do if chosen(kind) == was[kind] then due[kind] = waited[kind] end end
end

local function put_on(kind, mode, auto)
    local gear, k = given.gear, KINDS[kind]
    if kind == 'gear' and gear.before_low then
        if auto then gear.before_low = mode return end -- the low HP gear is on. This one comes after it
        gear.before_low = nil
    end
    if gear[k.now] == mode then return end
    if kind == 'gear' then gear.offense = mode end -- so low HP gear that comes right now goes back to this one
    windower.send_command('gs c ' .. k.command .. ' ' .. mode)
    given.note(('Profile: %s mode %s'):format(kind, mode))
end

-- Each moment. auto: whether Auto is on, as only then low HP gear goes back by itself. busy: casting or fishing.
function gearmodes.step(s, auto, busy)
    if not given.gear.linked then return end
    for _, kind in ipairs(ORDER) do
        local d = due[kind]
        if d and given.gear[KINDS[kind].list] ~= '' then
            local mode, now = find(kind, d.name), given.gear[KINDS[kind].now]
            local fight = s.engaged or s.fighting
            if not mode then
                due[kind] = nil
                given.say(('This profile wants the %s mode %s, but your job file has none of that name'):format(kind, d.name))
            elseif d.was and d.was ~= now then due[kind] = nil -- you picked one yourself
            elseif kind == 'weapon' and now ~= mode and (fight or busy or s.player.status ~= 0) then -- another weapon empties your TP
                if fight and not d.was then given.say(('Weapon mode %s comes after this fight, to keep your TP'):format(mode)) end
                d.was = now
            else
                due[kind] = nil
                put_on(kind, mode, auto)
            end
        end
    end
end

-- Changes it in the profile and puts it on. '' leaves it as it is from now on. Returns why it didn't work, or nil.
function gearmodes.choose(kind, name)
    local wanted = require('lib/profile').mode_name(name)
    if name ~= '' and wanted == '' then return 'That is not the name of a mode' end
    local list = given.gear.linked and given.gear[KINDS[kind].list] or ''
    if wanted ~= '' and list ~= '' then
        wanted = find(kind, wanted)
        if not wanted then return ('There is no %s mode called %s. There are: %s'):format(kind, name, (list:gsub(',', ', '))) end
    end
    given.profile().gear_modes[kind] = wanted
    given.save()
    ask_for(kind)
end

-- //ap profile gear TP, //ap profile weapon Black Halo, or off
function gearmodes.command(kind, text)
    if text ~= '' then
        local problem = gearmodes.choose(kind, text:lower() == 'off' and '' or text)
        if problem then return given.say(problem) end
    end
    local now = chosen(kind)
    given.say((now == '' and 'This profile leaves your %s mode as it is' or 'This profile puts you in %s mode ' .. now):format(kind)
        .. (text == '' and ('. Type //ap profile %s and a mode, or off'):format(kind) or ''))
end

-- For the Gear page: the choices, and what is picked. Nothing if there is nothing to choose.
function gearmodes.choices(kind)
    local now, list, there = chosen(kind), {{'', 'Leave it as it is'}}, false
    for mode in given.gear[KINDS[kind].list]:gmatch('[^,]+') do
        list[#list + 1] = {mode, mode}
        there = there or mode:lower() == now:lower()
    end
    if now ~= '' and not there then list[#list + 1] = {now, now .. ' (not in your job file)'} end
    return #list > 1 and list or nil, now
end

return gearmodes
