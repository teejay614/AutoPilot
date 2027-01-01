-- What the scoreboard's box says: the names with the most damage, as Name, DPS, Pct and Total, and nothing else unless you switch it on.
-- It takes the place of the box in displays/scoreboard/display.lua, so that file stays as its author made it.
local heals = require('lib/heals')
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
local asked          -- when the fight window asked for the names last. It stays away then too
local AWAY = 1       -- seconds after that
local hidden = false

local function away() return joined or asked ~= nil and os.clock() - asked < AWAY end

-- Puts it in the scoreboard. env is the world lib/displays.lua made for it.
function scorebox.setup(env)
    world, box = env, nil
    heals.clear()
    local Display = env.require('display')
    function Display:update()
        box = self
        if away() then
            self.text:hide()
            hidden = true
        elseif self.visible then
            self.text:text(scorebox.text(self, env.dps_clock))
            if hidden then self.text:show() end
            hidden = false
        end
    end
    local visibility = Display.visibility
    function Display:visibility(v)
        box = self
        visibility(self, v)
        if away() then
            self.text:hide()
            hidden = true
        end
    end
    function Display:reset() -- //sb reset asks for this, just before it forgets the damage
        heals.clear()
        self:update()
    end
end

local function short(n) return n >= 1e6 and ('%.2fM'):format(n / 1e6) or n >= 1e4 and ('%.1fk'):format(n / 1e3) or ('%.0f'):format(n) end

-- The names with the most damage, for the fight window: {{name, a_second, total, me}}. me = your name. Nothing while the scoreboard is off.
function scorebox.top(count, me, now)
    local display = require('lib/displays').find('scoreboard').on and box
    if not display then return end
    asked = now
    local rows = display:get_sorted_player_damage()
    local out, seconds = {}, world.dps_clock.clock
    for i = 1, math.min(#rows, count) do
        local name, damage = rows[i][1], rows[i][2]
        out[i] = {name = (name:gsub('^Skillchain', 'SC')), a_second = seconds > 0 and short(damage / seconds) or nil, total = short(damage), me = name == me}
    end
    return out
end

-- How you do, for the small fight window: {a_second, place, of = how many did damage, top = the most of anyone a second}. A skillchain counts for nobody.
function scorebox.mine(me, now)
    local display = require('lib/displays').find('scoreboard').on and box
    if not display then return end
    asked = now
    local seconds, out = world.dps_clock.clock, {a_second = 0, of = 0, top = 0}
    for _, r in ipairs((display:get_sorted_player_damage())) do
        if not r[1]:find('^Skillchain') then
            out.of = out.of + 1
            local each = seconds > 0 and r[2] / seconds or 0
            if out.of == 1 then out.top = each end
            if r[1] == me then out.place, out.a_second = out.of, each end
        end
    end
    return out
end

-- The names who healed the most, or with hurt who took the most damage, in the same way. Nothing while the scoreboard is off.
function scorebox.healers(count, me, hurt)
    if not (require('lib/displays').find('scoreboard').on and box) then return end
    local out = heals.top(count, me, world.dps_clock.clock, hurt)
    for i, p in ipairs(out) do out[i] = {name = p.name, a_second = p.a_second and short(p.a_second), total = short(p.hp), me = p.me} end
    return out
end

-- For the box of displays/points. on: whether that one says it from now on. Returns the text, or nil while the scoreboard is off or hidden.
function scorebox.join(on)
    local display = require('lib/displays').find('scoreboard').on and box
    if on ~= joined then
        joined = on
        if display then display:update() end
    end
    return on and display and display.visible and scorebox.text(display, world.dps_clock) or nil
end

return scorebox
