-- Points an hour: reads the game for lib/points.lua, draws the box and answers //pw. Runs inside AutoPilot, see lib/displays.lua.
-- It only listens to what the game tells you anyway.
config = require('config')
texts = require('texts')
local points = require('lib/points')
local scorebox = require('lib/scorebox')
local res = require('resources')

_addon.name = 'Points'
_addon.author = 'AutoPilot'
_addon.commands = {'pw', 'points'}

settings = config.load({
    show = true,   -- the box
    damage = true, -- the scoreboard under it, if that is on, and no box of its own for it
    box = {pos = {x = 560, y = 520}, text = {font = 'Consolas', size = 10}, bg = {alpha = 150}, padding = 4, flags = {draggable = true}},
})
box = texts.new('', settings.box, settings)

local owner, state = nil, points.new()
local zoning = false
local looked = 0

local function say(text) windower.add_to_chat(207, 'Points: ' .. text) end

-- Starts again, and keeps what it knows about your levels.
local function reset()
    local know = state.know
    state = points.new()
    state.know = know
end

-- Whether you are logged in. Another character starts from nothing.
local function ready()
    local player = windower.ffxi.get_player()
    if not player then return false end
    if player.name ~= owner then
        owner, state = player.name, points.new()
        for _, id in ipairs({0x061, 0x063}) do -- what the game said before this was on
            local data = windower.packets.last_incoming(id)
            if data then points.learn(state, id, data, player.id) end
        end
    end
    local job = player.job_points and res.jobs[player.main_job_id] and player.job_points[res.jobs[player.main_job_id].ens:lower()]
    state.know.job_points = job and job.jp
    return true
end

points.source = function() return not zoning and ready() and state or nil end

function redraw()
    if points.away(os.clock()) then return box:hide() end -- the fight window says it
    local damage = scorebox.join(settings.show and settings.damage)
    if not settings.show or zoning or not ready() then return box:hide() end
    local text = points.box(state, os.clock())
    if not text and not damage then return box:hide() end
    box:text((text or '') .. (text and damage and '\n\n' or '') .. (damage or ''))
    box:show()
end

windower.register_event('prerender', function()
    local now = os.clock()
    if now - looked < 1 then return end
    looked = now
    redraw()
end)

windower.register_event('incoming chunk', function(id, data, _, injected)
    if injected then return end
    if id == 0x00B then zoning = true
    elseif id == 0x00A then zoning = false
    elseif id == 0x061 or id == 0x063 or id == 0x029 or id == 0x02D then
        local player = windower.ffxi.get_player()
        if not player or player.name ~= owner and not ready() then return end
        points.learn(state, id, data, player.id)
        local kind, n = points.got(id, data, player.id)
        if kind then points.add(state, kind, n, os.clock()) end
    end
end)

windower.register_event('logout', function() box:hide() end)
windower.register_event('unload', function()
    points.source = nil
    scorebox.join(false)
end)

windower.register_event('addon command', function(what)
    what = what and what:lower()
    if not what then
        local lines = ready() and points.list(state, os.clock()) or {}
        for _, line in ipairs(lines) do say(line) end
        if #lines == 0 then say('you have not got any yet. It starts to count with the first ones') end
    elseif what == 'reset' then
        reset()
        redraw()
        say('it starts again with the next ones you get')
    elseif what == 'box' then
        settings.show = not settings.show
        config.save(settings)
        redraw()
        say('the box is ' .. (settings.show and 'ON' or 'OFF'))
    elseif what == 'help' then
        say('//pw says what you got and how much that is an hour. //pw reset starts again. //pw box turns the box on or off')
    else say('there is no //pw ' .. what .. '. Try //pw help') end
end)
