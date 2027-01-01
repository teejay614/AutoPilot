-- What the scoreboard's box says: the names with the most damage, as Name, DPS, Pct and Total, and nothing else unless you switch it on.
-- It takes the place of the box in displays/scoreboard/display.lua, so that file stays as its author made it.
local scorebox = {}

scorebox.ADDED = {showstatus = false, showmobs = false} -- settings of ours: the "DPS: Active" line, and the "Mobs" line also without a filter
scorebox.CHANGED = {numplayers = 5, showallidps = false} -- its own settings, that start another way here

local AWAY = 1  -- seconds its own box stays away after the fight window asked for the names
local now_on, asked -- the scoreboard that runs, and when the fight window asked last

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

local function short(n) return n >= 1e6 and ('%.2fM'):format(n / 1e6) or n >= 1e4 and ('%.1fk'):format(n / 1e3) or ('%.0f'):format(n) end

-- The names with the most damage, for the fight window: {{name, share in %, total, me}}. me = your name. Nothing while the scoreboard is off.
-- Its own box stays away as long as this is asked for.
function scorebox.top(count, me, now)
    if not now_on or not require('lib/displays').find('scoreboard').on then return end
    asked = now
    local rows, total = now_on:get_sorted_player_damage()
    local out = {}
    for i = 1, math.min(#rows, count) do
        local name, damage = rows[i][1], rows[i][2]
        out[i] = {name = (name:gsub('^Skillchain', 'SC')), share = total > 0 and 100 * damage / total or 0, total = short(damage), me = name == me}
    end
    return out
end

-- Puts it in the scoreboard. env is the world lib/displays.lua made for it.
function scorebox.setup(env)
    local Display = env.require('display')
    local hidden = false
    now_on, asked = nil, nil
    function Display:update()
        now_on = self
        local away = asked ~= nil and os.clock() - asked < AWAY
        if self.visible and away ~= hidden then
            hidden = away
            if away then self.text:hide() else self.text:show() end
        end
        if self.visible and not away then self.text:text(scorebox.text(self, env.dps_clock)) end
    end
    Display.reset = Display.update -- //sb reset asks for this, just before it forgets the damage
end

return scorebox
