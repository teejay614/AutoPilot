-- What the scoreboard's box says: the names with the most damage, as Name, DPS, Pct and Total, and nothing else unless you switch it on.
-- It takes the place of the box in displays/scoreboard/display.lua, so that file stays as its author made it.
local scorebox = {}

scorebox.ADDED = {showstatus = false, showmobs = false} -- settings of ours: the "DPS: Active" line, and the "Mobs" line also without a filter
scorebox.CHANGED = {numplayers = 5, showallidps = false} -- its own settings, that start another way here

local ROW = '%-17s%9s%8s%10s'

-- The lines above the names. What is counted is always there while a filter is on, or the numbers would look wrong.
local function heading(display, clock)
    local s, lines = display.settings, {}
    if s.showstatus then
        lines[1] = 'DPS: ' .. (clock:is_active() and 'Active' or 'Paused') .. (clock.clock > 1 and ' (' .. clock:to_string() .. ')' or '')
    end
    local mobs = {}
    for i, name in ipairs(display.db:get_filters()) do mobs[i] = name:gsub('%%(%p)', '%1') end
    if s.showmobs or mobs[1] then lines[#lines + 1] = 'Mobs: ' .. (mobs[1] and table.concat(mobs, ', ') or 'All') end
    lines[#lines + 1] = ROW:format('Name', 'DPS', 'Pct', 'Total')
    return lines
end

-- The whole text of the box.
function scorebox.text(display, clock)
    local lines = heading(display, clock)
    if display.db:empty() then
        lines[#lines + 1] = 'Waiting for results...'
        return table.concat(lines, '\n')
    end
    local rows, total = display:get_sorted_player_damage()
    local function per_second(damage) return clock.clock > 0 and ('%.2f'):format(damage / clock.clock) or 'N/A' end
    for i = 1, math.min(#rows, display.settings.numplayers) do
        local name, damage = rows[i][1], rows[i][2]
        lines[#lines + 1] = ROW:format(name:sub(1, 17), per_second(damage), ('%.1f%%'):format(total > 0 and 100 * damage / total or 0), ('%.0f'):format(damage))
    end
    if display.settings.showallidps and clock.clock > 0 then lines[#lines + 1] = 'Alli DPS: ' .. ('%.1f'):format(total / clock.clock) end
    return table.concat(lines, '\n')
end

local world, box     -- what setup() got, and the scoreboard's box, once it drew itself
local joined = false -- whether the box of displays/points says it, so this one stays away

-- Puts it in the scoreboard. env is the world lib/displays.lua made for it.
function scorebox.setup(env)
    world, box = env, nil
    local Display = env.require('display')
    function Display:update()
        box = self
        if joined then self.text:hide() elseif self.visible then self.text:text(scorebox.text(self, env.dps_clock)) end
    end
    local visibility = Display.visibility
    function Display:visibility(v)
        box = self
        visibility(self, v)
        if joined then self.text:hide() end
    end
    Display.reset = Display.update -- //sb reset asks for this, just before it forgets the damage
end

-- For the box of displays/points. on: whether that one says it from now on. Returns the text, or nil while the scoreboard is off or hidden.
function scorebox.join(on)
    local display = require('lib/displays').find('scoreboard').on and box
    if on ~= joined then
        joined = on
        if display and display.visible and not on then
            display:update()
            display.text:show()
        elseif display then display.text:hide() end
    end
    return on and display and display.visible and scorebox.text(display, world.dps_clock) or nil
end

return scorebox
