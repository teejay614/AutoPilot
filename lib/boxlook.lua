-- Gives the box of a display by somebody else the look of AutoPilot's own boxes: the same font, size and background.
-- Somebody new starts with it. Settings you had already are changed once for each character, and only what was still as the display came.
local boxlook = {}

local FONT, SIZE, SOLID, PADDING = 'Consolas', 10, 150, 4 -- the same as box in AutoPilot.lua

-- Loads a display's settings like config.load(path, defaults). name is where its box is in them.
-- Returns them, and what to give config.unregister when the display stops.
function boxlook.load(config, path, defaults, name)
    local box = defaults[name]
    local font, size, solid, padding = box.text.font:lower(), box.text.size, box.bg.alpha, box.padding or 0 -- how it came
    box.text.font, box.text.size, box.bg.alpha, box.padding = FONT, SIZE, SOLID, PADDING
    defaults.took_look = false

    local s = config.load(path, defaults)
    local function take()
        -- Settings are kept per character, so without one there is nothing to change yet
        if s.took_look or not windower.ffxi.get_info().logged_in or not windower.ffxi.get_player() then return end
        local b = s[name]
        if tostring(b.text.font):lower() == font then b.text.font = FONT end
        if b.text.size == size then b.text.size = SIZE end
        if b.bg.alpha == solid then b.bg.alpha = SOLID end
        if b.padding == padding then b.padding = PADDING end
        s.took_look = true
        config.save(s)
        return true
    end
    take()
    -- Another character logs in: Windower puts their settings back. The box may have got the old look just before this, so once more.
    return s, config.register(s, function() if take() then config.reload(s) end end)
end

return boxlook
