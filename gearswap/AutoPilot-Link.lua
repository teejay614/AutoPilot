-- Tells the AutoPilot addon which gear mode and weapon mode GearSwap is in.
-- Include this on the LAST line of a job file:  include('AutoPilot-Link')

local last_report
local show_modes = display_box_update
local job_command = self_command_custom

local function options(mode)
    local t = {}
    for i = 1, #mode do t[i] = tostring(mode[i]) end
    return table.concat(t, ',')
end

local function report(everything)
    local line = 'ap gs ' .. tostring(state.OffenseMode.value) .. ',' .. tostring(state.WeaponMode.value)
    if line ~= last_report or everything then
        last_report = line
        windower.send_command(line)
    end
    if everything then
        windower.send_command('ap gsmodes offense ' .. options(state.OffenseMode))
        windower.send_command('ap gsmodes weapon ' .. options(state.WeaponMode))
    end
end

-- Runs every time a mode changes.
function display_box_update()
    show_modes()
    report()
end

-- AutoPilot asks with "gs c autopilot" when it loads.
function self_command_custom(command)
    if command == 'autopilot' then return report(true) end
    if job_command then return job_command(command) end
end

report(true)
