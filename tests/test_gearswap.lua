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
    local folder = windower.addon_path .. '../gearswap/'
    windower.create_dir(folder)
    local f = io.open(folder .. 'gearswap.lua', 'wb') f:write('-- theirs') f:close()
    ap('gearswap on')
    play(1)
    os.remove(folder .. 'gearswap.lua')
    check(ordered('lua unload gearswap'), 'the separate one stays')
    play(3)
    same(gearswap.state(), 'on', 'state')
end)

test('it takes //gs', function() same(command('gs c autopilot'), true, '//gs') end)
test('it tells its other modes too', function() command('gs c autopilot') check(ordered('ap gsmore th=TH='), 'no Treasure Hunter mode') end)

test('it puts on what the job file says', function()
    clear()
    command('gs c update auto')
    play(3)
    local put_on = {}
    for _, x in ipairs(packets_sent) do if x.id == 0x050 or x.id == 0x051 then put_on[#put_on + 1] = x.id end end
    check(put_on[1], 'it sent no equipment to the game')
end)

test('idle: running gear goes on while you move, and your idle gear comes back', function()
    ap('gearswap off')
    play(1)
    local function put(bag, at, name) game.items[bag][at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
    put('wardrobe6', 4, 'Shneddick Ring') put('wardrobe', 7, 'Stikini Ring +1') put('wardrobe2', 7, 'Stikini Ring +1')
    become('WHM', 'SCH')
    ap('gearswap on')
    play(6)
    local function ring() -- what went on your right hand: its place in the bag, and the bag
        for i = #packets_sent, 1, -1 do
            local p = packets_sent[i]
            if p.id == 0x050 and p.data:byte(6) == 14 then return p.data:byte(5), p.data:byte(7) end
        end
    end
    clear()
    for _ = 1, 10 do
        game.mobs[ME].x = game.mobs[ME].x + 0.6
        play(0.1)
    end
    local at, bag = ring()
    check(at == 4 and bag == 14, 'the Shneddick Ring does not go on when you run')
    clear()
    play(2)
    at, bag = ring()
    check(at == 7 and bag == 10, 'your idle ring does not come back when you stop')
end)

test('a Warp Ring you put on comes off by itself after a minute, and right after you warp', function()
    local function ring()
        for i = #packets_sent, 1, -1 do
            local p = packets_sent[i]
            if p.id == 0x050 and p.data:byte(6) == 14 then return p.data:byte(5), p.data:byte(7) end
        end
    end
    local function server_says(at, bag) -- what is on your right hand now
        local packet = string.char(0x50, 4, 0, 0, at, 14, bag, 0)
        fire('incoming chunk', 0x050, packet, packet, false, false)
    end
    ap('gearswap off')
    play(1)
    carry(80, 'Warp Ring')
    ap('gearswap on')
    play(6)
    local function put_on_warp_ring()
        clear()
        server_says(7, 10) -- the ring it put on before
        server_says(80, 0)
        command('gs c update auto')
        play(0.5)
        check(said('Leaving Warp Ring on'), 'it does not stay on')
        clear()
    end
    put_on_warp_ring()
    play(50)
    same(ring(), nil, 'the ring within the minute')
    play(15)
    same(ring(), 7, 'the ring after the minute, while you stand still')
    server_says(7, 10)
    command('gs c update auto')
    play(1)
    put_on_warp_ring()
    fire('zone change', 1, 2)
    play(8)
    same(ring(), 7, 'the ring after you warp')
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
