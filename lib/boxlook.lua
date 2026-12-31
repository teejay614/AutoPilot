-- Gives the box of a display by somebody else the look of AutoPilot's own boxes: the same font, size and background.
-- Somebody new starts with it. Settings you had already are changed once for each character, and only what was still as the display came.
local boxlook = {}

local FONT, SIZE, SOLID, PADDING = 'Consolas', 10, 150, 4 -- the same as box in AutoPilot.lua

-- Loads a display's settings like config.load(path, defaults). name is where its box is in them.
-- lines: the module that writes what the box says, if we do that. Its CHANGED settings start another way, its ADDED ones are new.
-- Returns them, and what to give config.unregister when the display stops.
function boxlook.load(config, path, defaults, name, lines)
    local box = defaults[name]
    local font, size, solid, padding = box.text.font:lower(), box.text.size, box.bg.alpha or 255, box.padding or 0 -- how it came. A box is solid if it says nothing
    box.text.font, box.text.size, box.bg.alpha, box.padding = FONT, SIZE, SOLID, PADDING
    defaults.took_look = false
    local came = {}
    if lines then
        for key, v in pairs(lines.ADDED) do defaults[key] = v end
        for key, v in pairs(lines.CHANGED) do came[key], defaults[key] = defaults[key], v end
        defaults.took_lines = false
    end

    local s = config.load(path, defaults)
    local function take()
        -- Settings are kept per character, so without one there is nothing to change yet
        local look, text = not s.took_look, lines and not s.took_lines
        if not (look or text) or not windower.ffxi.get_info().logged_in or not windower.ffxi.get_player() then return end
        if look then
            local b = s[name]
            if tostring(b.text.font):lower() == font then b.text.font = FONT end
            if b.text.size == size then b.text.size = SIZE end
            if b.bg.alpha == solid then b.bg.alpha = SOLID end
            if b.padding == padding then b.padding = PADDING end
            s.took_look = true
        end
        if text then
            for key, v in pairs(lines.CHANGED) do if s[key] == came[key] then s[key] = v end end
            s.took_lines = true
        end
        config.save(s)
        return true
    end
    take()
    -- Another character logs in: Windower puts their settings back. The box may have got the old look just before this, so once more.
    return s, config.register(s, function() if take() then config.reload(s) end end)
end

return boxlook
