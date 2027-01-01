-- The reminder to reload after an update, see lib/updated.lua.
local updated = require('lib/updated')
local LINE = 'still runs the old one'

local disk -- a pretend folder: [path] = text
local function dir(path)
    local out, had = {}, {}
    for name in pairs(disk) do
        local rest = name:sub(1, #path) == path and name:sub(#path + 1):match('^[^/]+')
        if rest and not had[rest] then had[rest], out[#out + 1] = true, rest end
    end
    return out
end
local function begin()
    disk = {['ap/AutoPilot.lua'] = 'main', ['ap/lib/hunt.lua'] = 'hunt', ['ap/displays/omen/omen.lua'] = 'omen', ['ap/gearswap/engine/flow.lua'] = 'flow',
        ['ap/gearswap/data/WAR.lua'] = 'gear', ['ap/profiles/WAR.lua'] = 'profile', ['ap/README.md'] = 'words'}
    updated.start('ap/', dir, function(path) return disk[path] end)
end
-- Runs it from one time to another, and returns how often it said something.
local function run(from, to)
    local n = 0
    for now = from, to, 0.5 do if updated.step(now) then n = n + 1 end end
    return n
end

test('it says nothing while its files stay the same', function()
    begin()
    same(run(0, 4000), 0, 'lines')
end)

test('it says so when one of its files is new, and again after half an hour', function()
    for _, path in ipairs({'ap/AutoPilot.lua', 'ap/lib/hunt.lua', 'ap/displays/omen/omen.lua', 'ap/gearswap/engine/flow.lua'}) do
        begin()
        same(run(0, 60), 0, 'lines before the update')
        disk[path] = 'new'
        same(run(60.5, 68), 0, 'lines while the update may still be going on')
        same(run(68.5, 1800), 1, 'lines for ' .. path)
        same(run(1800.5, 2000), 1, 'lines half an hour later')
    end
end)

test('your job files, profiles and the README are not an update', function()
    begin()
    disk['ap/gearswap/data/WAR.lua'], disk['ap/profiles/WAR.lua'], disk['ap/README.md'] = 'mine', 'mine', 'mine'
    same(run(0, 4000), 0, 'lines')
end)

test('a file that is gone for a moment, or put back, is not an update', function()
    begin()
    disk['ap/lib/hunt.lua'] = nil
    same(run(0, 60), 0, 'lines while it is gone')
    disk['ap/lib/hunt.lua'] = 'new'
    run(60.5, 65)
    disk['ap/lib/hunt.lua'] = 'hunt'
    same(run(65.5, 4000), 0, 'lines after it was put back')
end)

test('the addon says it in chat', function()
    start_addon()
    play(80)
    check(not said(LINE), 'it says so without an update')
    local path = windower.addon_path .. 'lib/hunt.lua'
    local old = read_file(path)
    local f = io.open(path, 'wb') f:write(old .. '\n-- new') f:close()
    play(100)
    check(said(LINE), 'it does not say so')
    f = io.open(path, 'wb') f:write(old) f:close()
end)

------------------------------------------------------------------ reloading by itself

test('it reloads once, when the update is all there and nothing is going on', function()
    begin()
    same(updated.due(0, true), false, 'without an update')
    run(0, 60)
    disk['ap/lib/hunt.lua'] = 'new'
    run(60.5, 64)
    same(updated.due(64, true), false, 'while the update may still be going on')
    run(64.5, 100)
    same(updated.due(100, false), false, 'in a fight')
    same(updated.due(101, true), false, 'the fight is only just over')
    same(updated.due(101.5, false), false, 'the next one')
    same(updated.due(102.5, true), false, 'over again')
    same(updated.reloading(103), false, 'before it reloads')
    same(updated.due(103.6, true), true, 'between two fights')
    same(updated.reloading(104), true, 'while it reloads')
    same(updated.due(110, true), false, 'again right away')
end)

test('not when the update was put back', function()
    begin()
    disk['ap/lib/hunt.lua'] = 'new'
    run(0, 20)
    disk['ap/lib/hunt.lua'] = 'hunt'
    updated.due(20, true)
    same(updated.due(22, true), false, 'reloads')
end)

local RELOAD = 'lua reload autopilot'
local function with_update(what) -- puts a new file in the folder, and the old one back afterwards
    local path = windower.addon_path .. 'lib/hunt.lua'
    local old = read_file(path)
    local function put(text) local f = io.open(path, 'wb') f:write(text) f:close() end
    fire('load') play(5)
    clear()
    put(old .. '\n-- new')
    local ok, problem = pcall(what)
    put(old)
    if not ok then error(problem, 0) end
end

test('the addon only reloads itself with the switch on', function()
    ap('use newest off')
    with_update(function()
        play(120)
        check(not ordered(RELOAD), 'it reloads for somebody who never asked')
    end)
end)

test('it waits for the end of the fight, and Auto goes on without the other switch', function()
    local file = windower.addon_path .. 'data/again_' .. game.player.name .. '.json'
    ap('use stayon off') ap('use newest on') ap('on')
    with_update(function()
        game.player.status = 1
        play(120, 'closely')
        check(said('reloads by itself'), 'it does not say what it will do')
        check(not ordered(RELOAD), 'it reloads in a fight')
        game.player.status = 0
        play(5)
        check(ordered(RELOAD), 'it does not reload after it')
        fire('unload')
        check(windower.file_exists(file), 'Auto does not go on')
        os.remove(file)
    end)
    ap('off') ap('use newest off')
end)
