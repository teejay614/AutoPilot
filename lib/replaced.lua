-- The addons AutoPilot does the work of. If Windower still loads one when the game starts, this turns it off, so two don't do the same job.
-- It only reads Windower's lists, and never changes them or deletes anything.
local replaced = {}

local LIST = {
    {addon = 'Silmaril', part = 'fighting'},
    {addon = 'Debuffed', box = 'foe'}, {addon = 'dbTracker', box = 'foe'}, {addon = 'tTracker', box = 'moves'}, -- only while our box for it is on
    {addon = 'equipviewer', display = 'gear'}, {addon = 'Skillchains', display = 'skillchains'}, {addon = 'scoreboard', display = 'scoreboard'},
    {addon = 'DistancePlus', display = 'distance'}, {addon = 'TParty', display = 'tparty'}, {addon = 'PetTP', display = 'pettp'},
    {addon = 'PointWatch', display = 'points'},
    {addon = 'battlemod', display = 'battlemod', once = 'took_battlemod'}, -- came later, so it has its own one time
    {addon = 'Omen', display = 'omen', once = 'took_tools'}, {addon = 'autojoin', display = 'autojoin', once = 'took_tools'}, -- and so do the tools
    {addon = 'AutoRA', display = 'autora', once = 'took_tools'}, {addon = 'rolltracker', display = 'rolltracker', once = 'took_tools'},
    {addon = 'instaLS', display = 'instals', once = 'took_tools'}, {addon = 'SellNPC', display = 'sellnpc', once = 'took_tools'},
    {addon = 'dupefind', display = 'dupefind', once = 'took_tools'}, {addon = 'findAll', display = 'findall', once = 'took_tools'}, {addon = 'Pouches', display = 'pouches', once = 'took_tools'},
    {addon = 'SpellCheck', display = 'spellcheck', once = 'took_tools'},
    {addon = 'Treasury', display = 'treasury', once = 'took_treasury'}, -- came after the other tools
    {addon = 'whereisdi', display = 'whereisdi'}, -- starts on anyway
    {addon = 'GearSwap', gearswap = true, part = 'gear'}, -- only with the built-in one on: lib/gearswap.lua turns it off
}
local SCRIPTS = {'scripts/init.txt', 'scripts/autoload/autoload.txt'}
local WAIT = 5 -- seconds in the game first, so the others have loaded

local function read(path)
    local f = io.open(windower.windower_path .. path, 'rb')
    if not f then return '' end
    local text = f:read('*a')
    f:close()
    return text
end

-- Turns off a separate addon, if it is on this PC at all: Windower complains in chat about one it can't find. Returns whether it is.
function replaced.unload(name)
    if not windower.file_exists(windower.addon_path .. '../' .. name .. '/' .. name .. '.lua') then return false end
    windower.send_command('lua unload ' .. name)
    return true
end

-- The addons Windower loads by itself: the ones ticked in its launcher, and "lua load" in its scripts. {[name in small letters] = true}
function replaced.startup()
    local found = {}
    for name in read('settings.xml'):gmatch('<addon>%s*([^<]-)%s*</addon>') do found[name:lower()] = true end
    for _, path in ipairs(SCRIPTS) do
        for line in read(path):gmatch('[^\r\n]+') do
            line = line:match('^(.-)//') or line -- the rest is a comment
            for command in line:gmatch('[^;]+') do
                local name = command:lower():match('^%s*lua%s+l%a*%s+"?([^%s"]+)')
                if name then found[name] = true end
            end
        end
    end
    return found
end

-- The part of AutoPilot that does the work of an addon in the list. It is left alone while that part is off.
local function part_of(r) return r.part or require('lib/parts').of(r.display or r.box) end
function replaced.part(name) for _, r in ipairs(LIST) do if r.addon == name then return part_of(r) end end end

local since, done
local again = {} -- parts that were switched on since then: {[part] = true}

-- A part was switched on, so its separate addons have to go too.
function replaced.again(part) again[part] = true end

-- The setting that turns all this on is the same for all your characters. It starts as what the first one to log in has.
-- file: data/switches.xml. here: whether somebody is logged in. Returns true when the file has to be saved.
function replaced.keep(file, settings, here)
    local new = file.replace_addons ~= 'on' and file.replace_addons ~= 'off'
    if new and not here then return false end
    if new then file.replace_addons = settings.replace_addons and 'on' or 'off' end
    settings.replace_addons = file.replace_addons == 'on'
    return new
end

-- Call this often, while you are logged in. Returns what it turned off, once, or nil.
-- The first time on a character, a display you had as an addon is switched on here, so you don't lose it.
function replaced.sync(settings, now, save)
    if done and not next(again) or not settings.replace_addons then return end
    since = since or now
    if now - since < WAIT then return end
    local first, only, parts = not done, again, require('lib/parts')
    done, again = true, {}
    local found, off = replaced.startup(), {}
    local took = {}
    for _, r in ipairs(first and LIST or {}) do
        local once = r.once or 'took_displays'
        if r.display and not settings[once] then
            if found[r.addon:lower()] then settings.show[r.display] = true end
            took[once] = true
        end
    end
    for once in pairs(took) do settings[once] = true end
    if next(took) then save() end
    for _, r in ipairs(LIST) do
        local theirs = r.display and require('lib/displays').picked_original(settings, r.display) -- you picked that one
        local ours = not theirs and (not (r.display or r.box) and not r.gearswap or settings.show[r.display or r.box] or r.gearswap and settings.gearswap)
        ours = ours and parts.on(part_of(r)) and (first or only[part_of(r)])
        if ours and found[r.addon:lower()] and replaced.unload(r.addon) then off[#off + 1] = r.addon end
    end
    return #off > 0 and off or nil
end

return replaced
