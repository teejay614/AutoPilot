-- What the main box in the game shows below what AutoPilot is doing: the ticks under Overlay on the Config page.
-- It never calls the game, so the tests can ask it anything.
local history = require('lib/history')
local mainbox = {}

-- what is on in your order, the abilities by name, the steps of a skillchain, ability timers, and the last things you did: lib/history.lua
-- fight goes in place of all of those: lib/fightbox.lua
mainbox.PARTS = {'list', 'names', 'chain', 'timers', 'history', 'fight'}
mainbox.NAMES = {list = 'List of priorities', names = 'Ability names', chain = 'Skillchain steps', timers = 'Ability timers', history = 'Recent actions', fight = 'Fight window'}
local PRESETS = {small = '', full = 'list,names,chain', timers = 'list,names,chain,timers'} -- //ap overlay small, and so on

-- What is ticked: {list = true, ...}. Until you tick something yourself, it goes by full, small or timers.
function mainbox.shows(settings)
    local text, out = settings.box_shows or '', {}
    if text == '' then text = PRESETS[settings.overlay] or PRESETS.full end
    for key in text:gmatch('%l+') do if mainbox.NAMES[key] then out[key] = true end end
    return out
end

-- The same as one text, for the page and the settings file. With nothing ticked it is 'none', as an empty one means you never chose.
function mainbox.text(settings)
    local shows, list = mainbox.shows(settings), {}
    for _, key in ipairs(mainbox.PARTS) do if shows[key] then list[#list + 1] = key end end
    return list[1] and table.concat(list, ',') or 'none'
end

-- One tick on or off.
function mainbox.turn(settings, key, on)
    local shows, list = mainbox.shows(settings), {}
    shows[key] = on or nil
    for _, k in ipairs(mainbox.PARTS) do if shows[k] then list[#list + 1] = k end end
    settings.box_shows = list[1] and table.concat(list, ',') or 'none'
end

-- How many recent actions it shows. With a number in text, like 8, that is the new choice, as near as it goes.
function mainbox.lines(settings, text)
    local n = tonumber(text or settings.box_history) or 5
    n = math.max(history.LEAST, math.min(history.MOST, math.floor(n)))
    if text then settings.box_history = n end
    return n
end

-- full, small or timers: sets all the ticks at once.
function mainbox.preset(settings, name) settings.overlay, settings.box_shows = name, '' end

return mainbox
