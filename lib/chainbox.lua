-- The box of Skillchains stays on screen when there is no skillchain, and says so. Without this it comes and goes.
-- displays/skillchains/skillchains.lua asks idle() for it, so that file stays nearly as its author made it.
local chainbox = {}

chainbox.ADDED = {stay = true} -- a setting of ours: whether it stays
chainbox.CHANGED = {}

local NONE = 'No skillchain open'
local EVENT = 4 -- your status in a cutscene, or while you talk to somebody

-- Whether a box may be on the screen now: not in a cutscene, while zoning or when you are logged out.
local function in_play()
    local player = windower.ffxi.get_player()
    return windower.ffxi.get_info().logged_in and player and player.status ~= EVENT and windower.ffxi.get_mob_by_target('me') ~= nil
end

-- Gives the display its idle(none). env is the world lib/displays.lua made for it.
-- none: there is no skillchain. Returns true if the box stays, and gives it back its own lines when it doesn't.
function chainbox.setup(env)
    local ours = false -- the box says our line
    function env.idle(none)
        local box = env.skill_props
        if none and env.settings.stay and in_play() then
            if box:text() ~= NONE then box:clear() box:append(NONE) end
            if not box:visible() then box:show() end
            ours = true
            return true
        end
        if ours then env.initialize(box, env.settings) end
        ours = false
        return false
    end
end

return chainbox
