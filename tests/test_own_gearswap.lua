-- Your own GearSwap job files: the built-in GearSwap can't read them, so it leaves your gear to your GearSwap addon.
local folder = windower.addon_path .. '../GearSwap/'
windower.create_dir(folder .. 'data/Tester')
local function put(path) local f = io.open(path, 'wb') f:write('-- theirs') f:close() end
put(folder .. 'gearswap.lua')
put(folder .. 'data/Tester_COR.lua') put(folder .. 'data/BLU.lua') put(folder .. 'data/Tester/WHM.lua')
put(folder .. 'data/Someone_WAR.lua') put(folder .. 'data/notes.txt') -- another character's, and not a job file
local gearswap

test('the built-in GearSwap stays off, and it says which files it found', function()
    start_addon()
    gearswap = require('lib/gearswap')
    play(5)
    same(gearswap.state(), 'off', 'state')
    check(said('Tester_COR.lua'), 'it does not say it found your files')
    check(not said('GearSwap is built in and on now'), 'it says the built-in one is on')
    check(not ordered('lua unload gearswap'), 'your GearSwap addon was turned off')
    check(ordered('lua load gearswap'), 'your GearSwap addon was not loaded')
    check(read_file(windower.addon_path .. 'data/switches.xml'):find('<gearswap>false'), 'it is not remembered')
end)

test('it finds your job files, and not another character\'s', function()
    same(table.concat(gearswap.own_files('Tester'), ','), 'BLU.lua,Tester/WHM.lua,Tester_COR.lua', 'files')
    same(#gearswap.own_files('Nobody'), 1, 'files of a character with only the shared BLU.lua')
end)

test('you can still choose the built-in one, and then it stays', function()
    ap('gearswap on')
    play(5)
    same(gearswap.state(), 'on', 'state')
    check(read_file(windower.addon_path .. 'data/switches.xml'):find('<gearswap_chosen>true'), 'your choice is not remembered')
end)
