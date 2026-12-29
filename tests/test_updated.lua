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
