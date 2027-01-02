-- Runs GearSwap, the part that changes your gear, inside AutoPilot, so you don't need it as a separate addon.
-- GearSwap is by Byrth: see gearswap/engine. It gets a world of its own, with its own copy of every library that remembers
-- things, so it can't get in the way of AutoPilot. Your job files are in gearswap/data.
local yours = require('lib/yours')
local gm = require('lib/gm')
local curtain = require('lib/curtain')
local gearswap = {}

local BASE = {'functions', 'tables', 'strings', 'lists', 'sets', 'queues', 'maths'} -- these only add functions
local OWN = {files = true, config = true, texts = true, images = true, xml = true, json = true, logger = true, luau = true} -- these remember whose they are
local folder = windower.addon_path .. 'gearswap/'
local OLD = windower.addon_path .. '../GearSwap/gearswap.lua'

local on            -- the world it runs in, while it runs
local waiting       -- when the separate addon has had time to leave
local check_at      -- when to see if //gs reaches us
local heard         -- it did
local problem       -- why it didn't start. Try again only when asked

local function tell_it(...) for _, fn in ipairs(on.own['addon command'] or {}) do fn(...) end end

local function world()
    local stop = error
    for _, name in ipairs(BASE) do require(name) end
    _G.error = stop -- some libraries change it to one that only writes in chat

    local env = {_addon = {}, error = error}
    local w = {env = env, events = {}, own = {}}
    local function running() return on == w or w.starting end
    local function only_while_on(fn) return function(...) if running() then return fn(...) end end end

    setmetatable(env, {__index = _G})
    env._G = env
    env._raw = setmetatable({error = error}, {__index = _raw})
    env._libs = setmetatable({}, {__index = _libs})
    env._meta = setmetatable({Text = {}, Image = {}}, {__index = _meta}) -- or AutoPilot's own boxes would use its texts library
    env.string = setmetatable({}, {__index = string})
    env.coroutine = setmetatable({schedule = function(fn, ...) return coroutine.schedule(only_while_on(fn), ...) end}, {__index = coroutine})

    env.windower = setmetatable({
        addon_path = folder,
        -- Lets AutoGear give way with AutoPilot: see lib/yours.lua
        autopilot_use = function(name, done) return gm.say_why() and 'no' or yours.use(name, os.clock(), done) end,
        autopilot_using = yours.using,
        autopilot_type = function(text) if not gm.say_why() then yours.type(text, os.clock()) end end,
        autopilot_stops = gm.stops, -- a GM wrote to you: then it uses no items
        autopilot_stopped = gm.locked,
        autopilot_has_box = function() return gearswap.in_strip or require('lib/displays').hidden() end, -- then the box with your modes and stats stays away
        autopilot_log = function(text) require('lib/logbook').write(1, 'gear', text) end, -- for lines that would be noise in chat
        text = setmetatable({}, {__index = windower.text}),
        prim = setmetatable({}, {__index = windower.prim}),
        packets = setmetatable({inject_outgoing = gm.gear}, {__index = windower.packets}),
        register_event = function(...)
            local names = {...}
            local fn = table.remove(names)
            local id
            for _, name in ipairs(names) do
                if name == 'load' or name == 'unload' or name == 'addon command' then -- these are about GearSwap, not AutoPilot
                    w.own[name] = w.own[name] or {}
                    table.insert(w.own[name], fn)
                else
                    local hears = fn
                    if name == 'outgoing text' then -- not what AutoPilot just held back, or it would be used twice
                        hears = function(original, ...) if yours.held then return true end return gm.by_hand(fn, original, ...) end
                    end
                    id = windower.register_event(name, only_while_on(hears))
                    w.events[id] = true
                end
            end
            return id
        end,
        unregister_event = function(id)
            w.events[id] = nil
            return windower.unregister_event(id)
        end,
        -- It starts its own functions with "lua i gearswap <function>". There is no such addon now.
        -- And the job files ask for other gear with "gs c ...", when you start to run for one. That goes straight to it:
        -- by way of Windower it may not come back, and then nothing changes by itself.
        send_command = function(command)
            local line, after = command:match('^@?%s*gs%s+([^;"]+);?$'), 0
            if not line then after, line = command:match('^@?%s*wait ([%d.]+);%s*gs%s+([^;"]+);?$') end
            if line then
                local list = {}
                for word in line:gmatch('%S+') do list[#list + 1] = word end
                return coroutine.schedule(only_while_on(function() tell_it((unpack or table.unpack)(list)) end), tonumber(after))
            end
            local name, args = command:match('^@?%s*lua i [Gg]ear[Ss]wap (%S+)%s*([^;]*);?$')
            local seconds = 0
            if not name then
                seconds, name, args = command:match('^@?%s*wait ([%d.]+);%s*lua i [Gg]ear[Ss]wap ([%w_]+)%s*([^;]*);?$')
            end
            if not name then return windower.send_command(command) end
            coroutine.schedule(only_while_on(function()
                local list = {}
                for arg in args:gmatch('%S+') do list[#list + 1] = arg end
                env[name]((unpack or table.unpack)(list))
            end), tonumber(seconds))
        end,
    }, {__index = windower})

    -- A text box or image with settings asks the config library to put it back in place at every login and logout,
    -- and destroying it doesn't stop that. GearSwap destroys the job file's boxes each time it loads the file again,
    -- and then the next login or logout broke on a box that was gone. So destroying one now also stops the asking.
    local refresh = setmetatable({}, {__mode = 'k'})
    local function forgets_when_gone(lib)
        local new, destroy = lib.new, lib.destroy
        lib.new = function(...)
            local config = env._libs.config
            if not config then return new(...) end
            local register, settings, key = config.register
            config.register = function(s, ...)
                settings, key = s, register(s, ...)
                return key
            end
            local ok, box = pcall(new, ...)
            config.register = register
            if not ok then error(box, 0) end
            if key then refresh[box] = {config, settings, key} end
            return box
        end
        lib.destroy = function(box, ...)
            local r = refresh[box]
            refresh[box] = nil
            if r then r[1].unregister(r[2], r[3]) end
            return destroy(box, ...)
        end
    end

    local loaded = {}
    env.require = function(name)
        if loaded[name] ~= nil then return loaded[name] end
        local path = folder .. 'engine/' .. name .. '.lua'
        if not windower.file_exists(path) then
            if not OWN[name] then return require(name) end
            path = windower.windower_path .. 'addons/libs/' .. name .. '.lua'
        end
        loaded[name] = true -- in case they need each other
        local real_config = name == 'logger' and env.require('config') -- job files need it too
        if name == 'logger' then loaded.config = {load = function(_, defaults) return defaults end} end -- its settings are next to the addon, not here
        local result = setfenv(assert(loadfile(path)), env)(name)
        if name == 'logger' then
            loaded.config = real_config
            env.notice = function() end -- only says when there is a new settings file
        end
        if result ~= nil then loaded[name] = result end
        if name == 'texts' or name == 'images' then
            forgets_when_gone(loaded[name])
            loaded[name] = curtain.over(loaded[name], {owner = w}) -- its boxes go away with the others while a game window is open
        end
        return loaded[name]
    end
    env.package = {loaded = setmetatable({}, {__index = function(_, name) return loaded[name] or package.loaded[name] end})}
    return w
end

local function stop(w)
    for _, fn in ipairs(w.own.unload or {}) do pcall(fn) end
    local raw = w.env.__raw -- the boxes it made
    for _, kind in ipairs(raw and {'text', 'prim'} or {}) do
        for name in pairs(raw[kind].registry) do pcall(raw[kind].delete, name) end
    end
    curtain.drop(w)
    if on == w then on = nil end
    for id in pairs(w.events) do windower.unregister_event(id) end
end

-- Returns nil, or why it didn't work.
local function start()
    local w
    local ok, err = pcall(function()
        w = world()
        w.starting = true
        w.env.require('gearswap')
        on = w
        for _, fn in ipairs(w.own.load or {}) do fn() end
        w.starting = nil
    end)
    if ok then return end
    if w then
        w.starting = nil
        stop(w)
    end
    return tostring(err)
end

local function old_one_back()
    if windower.file_exists(OLD) then windower.send_command('lua load gearswap') end
end

-- Starts and stops it to match your choice. Call this often, while you are logged in. tell(text) is for when it doesn't work.
function gearswap.sync(wanted, now, tell)
    if not wanted then
        if on or waiting then
            if on then stop(on) end
            old_one_back()
        end
        waiting, check_at, problem = nil, nil, nil
    elseif on then
        if check_at and now > check_at then
            check_at = nil
            if not heard then
                problem = 'Windower did not pass on //gs commands'
                stop(on)
                old_one_back()
                tell('The built-in GearSwap stopped: ' .. problem)
            end
        end
    elseif problem then return
    elseif not waiting then
        require('lib/replaced').unload('gearswap') -- two of them would fight over your gear
        waiting = now + 2
    elseif now > waiting then
        waiting, heard = nil, false
        problem = start()
        if problem then
            old_one_back()
            return tell('The built-in GearSwap did not start: ' .. problem)
        end
        check_at = now + 10
        windower.send_command('gs c autopilot') -- to see if it gets here, and to learn your modes
    end
end

-- Drops what it still had to send on for something AutoPilot did.
function gearswap.let_go()
    for _, x in pairs(on and on.env.command_registry or {}) do if type(x) == 'table' then x.proposed_packet = nil end end
end

function gearswap.stop()
    if on then stop(on) end
    waiting, check_at = nil, nil
end

-- //gs and //gearswap keep working. Returns true if it was for GearSwap.
function gearswap.command(name, ...)
    name = name:lower()
    if not on or name ~= 'gs' and name ~= 'gearswap' then return end
    heard = true
    gm.asking(tell_it, ...)
    return true
end

-- Your own job files for the separate GearSwap addon, like Tester_WAR.lua, WAR.lua or Tester/WAR.lua. The built-in one never reads them,
-- because it looks in AutoPilot's gearswap/data first. Returns their names, like {'Tester_WAR.lua'}.
local JOBS = {WAR = true, MNK = true, WHM = true, BLM = true, RDM = true, THF = true, PLD = true, DRK = true, BST = true, BRD = true, RNG = true,
    SAM = true, NIN = true, DRG = true, SMN = true, BLU = true, COR = true, PUP = true, DNC = true, SCH = true, GEO = true, RUN = true}
local THEIRS = {windower.addon_path .. '../GearSwap/data/', (os.getenv('APPDATA') or '') .. '/Windower/GearSwap/'}

function gearswap.own_files(name)
    local found, mine = {}, name:lower()
    local function look(dir, prefix, any)
        if not windower.dir_exists(dir) then return end
        for _, file in ipairs(windower.get_dir(dir) or {}) do
            local base = file:lower():match('^(.+)%.lua$')
            if base and (any or JOBS[base:upper()] or base == mine or base:sub(1, #mine + 1):match('^' .. mine:gsub('%W', '%%%0') .. '[_%-]$')) then
                found[#found + 1] = prefix .. file
            end
        end
    end
    for _, dir in ipairs(THEIRS) do
        look(dir, '', false)
        look(dir .. name .. '/', name .. '/', true)
    end
    table.sort(found)
    return found
end

-- The separate addon again, if Windower doesn't load it by itself. startup is replaced.startup().
function gearswap.give_back(startup)
    if not startup.gearswap then old_one_back() end
end

-- The sets of the job file that is loaded, so a test can give it one
function gearswap.sets() return on and on.env.user_env and on.env.user_env.sets end
-- What the loaded job file knows about your gear, if it includes BestInSlot
function gearswap.bis() return on and on.env.user_env and on.env.user_env.BIS end

local KINDS = {'H2H', 'Dagger', 'Sword', 'GSWORD', 'Axe', 'GAXE', 'Scythe', 'Polearm', 'Katana', 'GKT', 'Club', 'Staff'} -- by the number of their skill
local weapons = {} -- by name: {name, kind}, or false. Looking one up goes through every item, so only once

-- The weapon of a weapon mode, as its name and what it is: 'Naegling', 'Sword'. Two modes with the same weapon keep their own names.
local function weapon_of(mode, sets)
    local function main(set)
        local m = type(set) == 'table' and set.main
        return type(m) == 'table' and m.name or type(m) == 'string' and m or nil
    end
    local name = main(sets and sets[mode])
    if not name then return mode end
    local shown = name
    for other, set in pairs(sets) do if other ~= mode and main(set) == name then shown = mode end end
    if weapons[name] == nil then
        local res = require('resources')
        local item = res.items:with('en', name) or res.items:with('enl', name)
        weapons[name] = item and KINDS[item.skill] or false
    end
    return shown, weapons[name] or nil
end

-- kind is what the weapon is, like GAXE.
-- Your modes and stats for the fight window: {weapon, modes = {{name, value}}, stats = {lines}}. Nothing with a job file that doesn't use AutoGear.
function gearswap.look()
    local env = on and on.env.user_env
    if not env or type(env.gear_modes) ~= 'function' then return end
    local out = {weapon = '', modes = {}, stats = env.BIS and env.BIS.stat_lines and env.BIS.stat_lines() or {}}
    for _, m in ipairs(env.gear_modes()) do
        if m[1] == 'Weapon' then out.weapon, out.kind = weapon_of(m[2], env.sets and env.sets.Weapons) else out.modes[#out.modes + 1] = m end
    end
    return out
end

function gearswap.state() return on and 'on' or problem or waiting and 'starting' or 'off' end
function gearswap.retry() problem = nil end
gearswap.folder = folder

return gearswap
