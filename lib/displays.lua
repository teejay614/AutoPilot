-- Runs the displays and tools AutoPilot comes with. They are addons by other people, in displays/, so you need fewer addons.
-- Each one gets a world of its own: its globals, settings, events and boxes can't get in the way of AutoPilot
-- or of each other, and all of it goes away when you turn the display off.
local yours = require('lib/yours')
local displays = {}

displays.LIST = {
    {key = 'gear', name = 'Equipment', addon = 'equipviewer', commands = {ev = true, equipviewer = true}},
    {key = 'skillchains', name = 'Skillchains', addon = 'skillchains', commands = {sc = true, skillchains = true}, look = 'display', lines = 'lib/chainbox'},
    {key = 'scoreboard', name = 'Scoreboard', addon = 'scoreboard', commands = {sb = true, scoreboard = true}, look = 'display', lines = 'lib/scorebox'},
    {key = 'distance', name = 'Distance', addon = 'distanceplus', commands = {dp = true, distance = true, distanceplus = true}},
    {key = 'tparty', name = 'Party TP', addon = 'tparty', commands = {tparty = true}},
    {key = 'pettp', name = 'Pet', addon = 'pettp', commands = {pettp = true, ptp = true}},
    {key = 'points', name = 'Points an hour', addon = 'points', commands = {pw = true, points = true}}, -- AutoPilot's own, after PointWatch: see lib/points.lua
    {key = 'battlemod', name = 'Battlemod', addon = 'battlemod', commands = {bm = true, battlemod = true}, folder = {'', 'filters/'}, files = '%.xml$', chat = true}, -- rewrites the chat log
    -- The tools: they do one small thing each, mostly when you type their command. "All displays" leaves them alone.
    {key = 'omen', name = 'Omen', addon = 'omen', commands = {omen = true}, tool = true},
    {key = 'autojoin', name = 'AutoJoin', addon = 'autojoin', commands = {aj = true, autojoin = true}, tool = true},
    {key = 'autora', name = 'AutoRA', addon = 'autora', commands = {ara = true, autora = true}, tool = true},
    {key = 'rolltracker', name = 'RollTracker', addon = 'rolltracker', commands = {rt = true, rolltracker = true}, tool = true},
    {key = 'instals', name = 'instaLS', addon = 'instals', commands = {instals = true}, tool = true},
    {key = 'sellnpc', name = 'SellNPC', addon = 'sellnpc', commands = {sellnpc = true}, folder = {''}, files = '%.json$', extra = 'profiles.lua', tool = true},
    {key = 'dupefind', name = 'dupefind', addon = 'dupefind', commands = {df = true, dupe = true, dupefind = true}, tool = true},
    {key = 'findall', name = 'findAll', addon = 'findall', commands = {findall = true, find = ':me'}, folder = {''}, files = '%.[lx]%a+$', tool = true}, -- //find is //findall for only you
    {key = 'pouches', name = 'Pouches', addon = 'pouches', commands = {pouches = true}, tool = true},
    {key = 'treasury', name = 'Treasury', addon = 'treasury', commands = {tr = true, treasury = true}, tool = true}, -- lots, passes, drops and stacks
    {key = 'spellcheck', name = 'SpellCheck', addon = 'spellcheck', commands = {spellcheck = true}, tool = true},
    {key = 'whereisdi', name = 'Whereisdi', addon = 'whereisdi', commands = {di = true, whereisdi = true}, tool = true}, -- asks whereisdi.com, and tells it what you see
    {key = 'shopprices', name = 'Shop prices', addon = 'shopprices', commands = {shop = true, shopprices = true}, tool = true}, -- AutoPilot's own: asks ffxiah.com what things in a shop go for
    {key = 'limbus', name = 'Limbus', addon = 'limbus', commands = {limbus = true}, tool = true}, -- AutoPilot's own: where the ??? and the NMs are
    {key = 'hunt', name = 'Hunt helper', addon = 'hunt', commands = {hunt = true}, tool = true}, -- AutoPilot's own: the Adoulin NMs, see lib/hunt.lua
}

displays.KEYS = {}
for i, d in ipairs(displays.LIST) do displays.KEYS[i] = d.key end

-- Windower's libraries, loaded the first time a display needs them.
local function libraries()
    if displays.libs then return displays.libs end
    local real = error
    require('luau')
    require('actions')
    displays.libs = {config = require('config'), texts = require('texts'), images = require('images'), error = error}
    _G.error = real -- luau's error only writes in chat. AutoPilot needs the one that stops.
    return displays.libs
end

-- With //ap off the boxes on your screen go away until Auto is on again. They keep running, so what they count goes on.
-- The chat log and the tools are left alone.
local away = false
local function put_away(d) return away and not d.chat and not d.tool end

-- Lets a box be hidden without it knowing: what it wants itself is remembered in b.wanted, for when it may come back.
local function hideable(d, lib, box)
    local b = {lib, box, wanted = lib.visible(box)}
    local function shown(v)
        b.wanted = v
        lib.visible(box, v and not put_away(d))
    end
    rawset(box, 'show', function() shown(true) end)
    rawset(box, 'hide', function() shown(false) end)
    rawset(box, 'visible', function(_, v) if v == nil then return lib.visible(box) end shown(v and true or false) end)
    if put_away(d) then lib.visible(box, false) end
    return b
end

-- Hides them all, or brings them back.
function displays.hide(v)
    if away == v then return end
    away = v
    for _, d in ipairs(displays.LIST) do
        for _, b in ipairs(not d.chat and not d.tool and d.boxes or {}) do pcall(b[1].visible, b[2], b.wanted and not away) end -- it may have removed some itself
    end
end
function displays.hidden() return away end

local function settings_path(d) return 'data/' .. d.addon .. '.xml' end

-- The first time: take over the positions and choices from the addon itself, if you had it.
local function take_over(d)
    if d.folder then -- it has more than one file
        local old, new = windower.addon_path .. '../' .. d.addon .. '/data/', windower.addon_path .. 'data/' .. d.addon .. '/'
        if windower.dir_exists(new) then return end
        local function copy(a, b)
            local from = io.open(a, 'rb')
            local to = from and io.open(b, 'wb')
            if to then to:write(from:read('*a')) to:close() end
            if from then from:close() end
        end
        for _, sub in ipairs(d.folder) do
            windower.create_dir(new .. sub)
            for _, name in ipairs(windower.dir_exists(old .. sub) and windower.get_dir(old .. sub) or {}) do
                if name:lower():match(d.files) then copy(old .. sub .. name, new .. sub .. name) end
            end
        end
        if d.extra then copy(old .. '../' .. d.extra, new .. d.extra) end
        return
    end
    local path = windower.addon_path .. settings_path(d)
    if windower.file_exists(path) then return end
    local from = io.open(windower.addon_path .. '../' .. d.addon .. '/data/settings.xml', 'rb')
    if not from then return end
    local text = from:read('*a')
    from:close()
    local to = io.open(path, 'wb')
    if not to then return end
    if d.key == 'scoreboard' then text = text:gsub('(\n        <visible>)false', '%1true') end -- the addon writes this when it loads before you log in
    to:write(text)
    to:close()
end

-- For the tools that do things by themselves: whether they may now. stops: what autopilot.stops() said when it began, as it is over when a GM wrote since.
local function may(stops)
    local gm = require('lib/gm')
    return not gm.locked() and (stops == nil or stops == gm.stops())
end
local ACTS = {autojoin = true, autora = true, sellnpc = true, pouches = true, treasury = true}

local function world(d)
    local libs = libraries()
    local folder = windower.addon_path .. 'displays/' .. d.addon .. '/'
    local env = setmetatable({_addon = {}, error = libs.error}, {__index = _G})
    env._G = env
    d.env = env -- lib/lists.lua reads the tools' lists from it
    d.events, d.own, d.boxes, d.refresh, d.settings = {}, {}, {}, {}, {}

    local this = {} -- so what is left of an earlier time doesn't wake up when you turn it on again
    d.run = this
    local function running() return d.on and d.run == this end
    local function only_while_on(fn) return function(...) if running() then return fn(...) end end end
    d.later = function(fn, ...) coroutine.schedule(only_while_on(fn):prepare(...), 0) end -- some of them have to wait for things, which pcall can't
    env.autopilot = {data = windower.addon_path .. 'data/', running = running, parts = require('lib/parts'),
        may = function(stops) return running() and may(stops) end, stops = require('lib/gm').stops}

    env.windower = setmetatable({addon_path = folder, register_event = function(...)
        local names = {...}
        local fn = table.remove(names)
        local id
        for _, name in ipairs(names) do
            if name == 'load' or name == 'unload' or name == 'addon command' then -- these are about this display, not AutoPilot
                d.own[name] = d.own[name] or {}
                table.insert(d.own[name], fn)
            else
                local hears = fn
                if name == 'outgoing text' then hears = function(original, modified, ...) -- see lib/yours.lua
                    if yours.held then return end
                    local answer = fn(original, modified, ...)
                    if answer == '' or answer == true then yours.stopped(modified, os.clock()) end
                    return answer
                end end
                id = windower.register_event(name, only_while_on(hears))
                d.events[#d.events + 1] = id
            end
        end
        return id
    end}, {__index = windower})

    env.ActionPacket = setmetatable({open_listener = function(fn)
        local id = ActionPacket.open_listener(only_while_on(fn))
        d.events[#d.events + 1] = id
        return id
    end}, {__index = ActionPacket})

    env.config = setmetatable({load = function(path, defaults)
        if type(path) ~= 'string' then path, defaults = settings_path(d), path end
        local s, key
        if d.look then -- its box looks like AutoPilot's own: see lib/boxlook.lua
            s, key = require('lib/boxlook').load(libs.config, path, defaults, d.look, d.lines and require(d.lines))
            d.refresh[#d.refresh + 1] = {s, key}
        else s = libs.config.load(path, defaults) end
        d.settings[#d.settings + 1] = s
        return s
    end, register = function(settings, fn, ...)
        local key = libs.config.register(settings, fn, ...)
        d.refresh[#d.refresh + 1] = {settings, key}
        return key
    end}, {__index = libs.config})

    -- A box is remembered so it can be removed. One with settings also asks the config library to refresh it.
    local function boxes(lib)
        return setmetatable({new = function(...)
            local register = libs.config.register
            libs.config.register = function(settings, fn, ...)
                local key = register(settings, fn, ...)
                d.refresh[#d.refresh + 1] = {settings, key}
                return key
            end
            local ok, box = pcall(lib.new, ...)
            libs.config.register = register
            if not ok then error(box, 0) end
            d.boxes[#d.boxes + 1] = hideable(d, lib, box)
            return box
        end}, {__index = lib})
    end
    local mine = {config = env.config, texts = boxes(libs.texts), images = boxes(libs.images)}

    local loaded = {}
    env.require = function(name)
        if mine[name] then return mine[name] end
        if loaded[name] == nil and windower.file_exists(folder .. name .. '.lua') then
            local chunk = assert(loadfile(folder .. name .. '.lua'))
            loaded[name] = setfenv(chunk, env)() or true
        end
        if loaded[name] ~= nil then return loaded[name] end
        return require(name)
    end
    return env
end

local function stop(d)
    for _, fn in ipairs(d.own and d.own.unload or {}) do pcall(fn) end
    d.on = false
    for _, id in ipairs(d.events or {}) do windower.unregister_event(id) end
    for _, r in ipairs(d.refresh or {}) do displays.libs.config.unregister(r[1], r[2]) end
    for _, b in ipairs(d.boxes or {}) do pcall(b[1].destroy, b[2]) end -- it may have removed some itself
    d.events, d.own, d.boxes, d.refresh, d.settings, d.run, d.later, d.env = nil
end

-- Returns nil, or why it didn't work.
local function start(d)
    require('lib/replaced').unload(d.addon) -- two of the same would draw over each other
    libraries()
    local notice = _G.notice
    _G.notice = function() end -- Windower's libraries say it in chat when they make a settings file
    local ok, err = pcall(function()
        take_over(d)
        world(d).require(d.addon)
        if d.lines then require(d.lines).setup(d.env) end -- we write what its box says
        d.on = true
        for _, s in ipairs(d.settings) do displays.libs.config.reload(s) end -- what happens when an addon loads
    end)
    _G.notice = notice
    if not ok then
        stop(d)
        return tostring(err)
    end
    for _, fn in ipairs(d.own.load or {}) do d.later(fn) end
end

-- Windower's own version of one, from its launcher or from its author, if you have that too. AutoPilot's is used unless you picked the other.
function displays.has_original(d) return windower.file_exists(windower.addon_path .. '../' .. d.addon .. '/' .. d.addon .. '.lua') end
function displays.picked_original(settings, key) return (',' .. settings.original .. ','):find(',' .. key .. ',', 1, true) ~= nil end

-- Returns nil, or why it can't. Call displays.sync after it.
function displays.pick_original(settings, d, original)
    if original and not displays.has_original(d) then return d.name .. " is not on this PC as a separate addon. Tick it in Windower's launcher, or put its folder in Windower/addons" end
    local list = {}
    for key in settings.original:gmatch('[^,]+') do if key ~= d.key then list[#list + 1] = key end end
    if original then list[#list + 1] = d.key end
    settings.original = table.concat(list, ',')
end

-- The separate addon instead of ours. Returns false if it is not there (any more).
local function outside(d, wanted)
    if wanted and not d.outside then
        if not displays.has_original(d) then return false end
        if d.on then stop(d) end
        windower.send_command('lua unload ' .. d.addon .. ';lua load ' .. d.addon) -- Windower may have loaded it already
    elseif not wanted and d.outside then require('lib/replaced').unload(d.addon) end
    d.outside = wanted
    return true
end

-- Turns displays on and off until they match your choices. Call this often, while you are logged in.
-- tell(text) is for when one doesn't work.
function displays.sync(settings, tell)
    local parts = require('lib/parts') -- a display needs its part of AutoPilot on, too
    for _, d in ipairs(displays.LIST) do
        local original = parts.runs(d.key) and displays.picked_original(settings, d.key)
        local held = original and ACTS[d.key] and require('lib/gm').locked() -- a GM wrote to you: the separate addon would go on
        local other = outside(d, original and not held) and d.outside
        if not parts.loaded(d.key) or other or held then
            if d.on then stop(d) end
            d.failed = false
        elseif not d.on and not d.failed then
            local equipment = windower.ffxi.get_items('equipment')
            if equipment and equipment.main and windower.ffxi.get_info().logged_in then
                local problem = start(d)
                if problem then
                    d.failed = true
                    tell(d.name .. " didn't start: " .. problem)
                end
            end
        end
    end
end

function displays.stop_all()
    for _, d in ipairs(displays.LIST) do
        if d.on then stop(d) end
        outside(d, false)
        d.failed = false
    end
end

-- //ev, //sc, //sb, //dp, //bm, //aj and the others keep working. Returns true if it was for one of these.
function displays.command(name, ...)
    for _, d in ipairs(displays.LIST) do
        if d.on and d.commands[name:lower()] and require('lib/parts').runs(d.key) then
            if require('lib/gm').refuses_tool(name, (...)) then return true end
            local first = d.commands[name:lower()]
            for _, fn in ipairs(d.own['addon command'] or {}) do
                if first == true then d.later(fn, ...) else d.later(fn, first, ...) end
            end
            return true
        end
    end
end

-- By its name here, its addon's name or its command.
function displays.find(text)
    for _, d in ipairs(displays.LIST) do
        if d.key == text or d.commands[text] or d.name:lower() == text then return d end
    end
end

return displays
