-- The GearSwap inside AutoPilot: does it start with every job file, and step aside again?
start_addon()
local gearswap = require('lib/gearswap')

test('it starts by itself, once, and says so', function()
    play(5)
    same(gearswap.state(), 'on', 'state')
    local saved = read_file(windower.addon_path .. 'data/settings.xml')
    check(saved:find('<gearswap>true') and saved:find('<gearswap_first>true'), 'it is not remembered')
    ap('gearswap off')
    play(5)
    same(gearswap.state(), 'off', 'state after you turned it off')
end)

test('it starts when you ask, and the separate one is told to leave first', function()
    become('WAR', 'SAM')
    carry(1, 'Chango') carry(2, 'Utu Grip') -- it only looks in your bags when it starts
    ap('gearswap on')
    play(1)
    check(ordered('lua unload gearswap'), 'the separate one stays')
    play(3)
    same(gearswap.state(), 'on', 'state')
end)

test('it takes //gs', function() same(command('gs c autopilot'), true, '//gs') end)

test('it puts on what the job file says', function()
    clear()
    command('gs c update auto')
    play(3)
    local put_on = {}
    for _, x in ipairs(packets_sent) do if x.id == 0x050 or x.id == 0x051 then put_on[#put_on + 1] = x.id end end
    check(put_on[1], 'it sent no equipment to the game')
end)

test('every job file loads', function()
    local old, printed = print, {}
    print = function(...) printed[#printed + 1] = table.concat({...}, ' ') end
    for _, j in pairs(require('resources').jobs) do
        if type(j) == 'table' and py.isfile(windower.addon_path .. 'gearswap/data/' .. j.ens .. '.lua') then
            ap('gearswap off')
            play(1)
            become(j.ens, j.ens == 'WAR' and 'SAM' or 'WAR')
            for i = #printed, 1, -1 do printed[i] = nil end
            ap('gearswap on')
            play(4)
            local text = table.concat(printed, ' | ')
            same(gearswap.state(), 'on', j.ens)
            check(text:find('Loaded your ' .. j.ens .. '.lua'), j.ens .. ' was not loaded: ' .. text)
            check(not text:find('problem') and not said('[Ee]rror') and not said('failed'), j.ens .. ' has a problem: ' .. text)
            if #errors > 0 then error(j.ens .. ': ' .. errors[1]) end
        end
    end
    print = old
end)

test('off again: it is gone, and //gs is not ours', function()
    ap('gearswap off')
    play(1)
    same(gearswap.state(), 'off', 'state')
    same(command('gs c autopilot'), false, '//gs')
end)
