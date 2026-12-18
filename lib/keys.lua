-- Two keys you can choose: one starts and stops Auto, one opens the editor. They start as none.
local keys = {}

-- {what Windower calls it, what a person calls it}. None of these are used by the game, GearSwap or AutoGear.
keys.CHOICES = {{'', 'No key'}, {'^numpad+', 'Ctrl + Numpad +'}, {'^numpad-', 'Ctrl + Numpad -'}, {'^numpad*', 'Ctrl + Numpad *'},
    {'^f7', 'Ctrl + F7'}, {'^f8', 'Ctrl + F8'}, {'!f7', 'Alt + F7'}, {'!f8', 'Alt + F8'}}
local DOES = {auto_key = 'ap toggle', ui_key = 'ap ui'}
local bound = {}

local function known(key)
    for _, c in ipairs(keys.CHOICES) do if c[1] == key then return key ~= '' end end
    return false
end

-- Makes the keys what the settings say. Call it at the start, after logging in and after a change.
function keys.sync(settings)
    for what, key in pairs(bound) do
        if settings[what] ~= key then
            windower.send_command('unbind ' .. key)
            bound[what] = nil
        end
    end
    for what, does in pairs(DOES) do
        local key = settings[what]
        if known(key) and bound[what] ~= key then
            windower.send_command('bind ' .. key .. ' ' .. does)
            bound[what] = key
        end
    end
end

function keys.stop()
    for what, key in pairs(bound) do
        windower.send_command('unbind ' .. key)
        bound[what] = nil
    end
end

return keys
