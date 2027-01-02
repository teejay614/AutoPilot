-- The parts of AutoPilot, lib/parts.lua: what belongs to which, the ready-made picks, and that a part that is off does nothing.
local parts = require('lib/parts')
local displays = require('lib/displays')
local KEYS = {'fighting', 'gear', 'boxes', 'fishing', 'crafting', 'prices', 'bags', 'world', 'party'}
local BOXES = {'foe', 'moves', 'party', 'geo', 'countdown', 'supplies', 'plan'} -- AutoPilot's own

------------------------------------------------------------------ the list and the rules, without a game

local file, settings, saves, stopped, started
local function fresh(off)
    file, settings, saves, stopped, started = {parts_off = off}, {show = {gear = true, shopprices = true, omen = false}}, 0, {}, {}
    parts.setup({file = function() return file end, settings = settings, save = function() saves = saves + 1 end,
        stop = {fishing = function() stopped[#stopped + 1] = 'fishing' end, boxes = function() stopped[#stopped + 1] = 'boxes' end},
        started = function(key) started[#started + 1] = key end})
end
local function on() -- the parts that are on, like 'gear boxes'
    local out = {}
    for _, key in ipairs(KEYS) do if parts.on(key) then out[#out + 1] = key end end
    return table.concat(out, ' ')
end
local ALL = table.concat(KEYS, ' ')

test('the nine parts are there, in the order of the page', function()
    for i, p in ipairs(parts.LIST) do same(p.key, KEYS[i], 'part ' .. i) check(p.name and #p.name > 3, p.key .. ' has no name') end
    same(#parts.LIST, #KEYS, 'parts')
end)

test('every box, display and tool is in just one part', function()
    local where = {}
    for _, p in ipairs(parts.LIST) do
        for _, key in ipairs(p.displays or {}) do
            same(where[key], nil, key .. ', which is in two parts')
            where[key] = p.key
            same(parts.of(key), p.key, 'the part of ' .. key)
        end
    end
    for _, key in ipairs(displays.KEYS) do check(where[key], key .. ' is in no part') where[key] = nil end
    for _, key in ipairs(BOXES) do same(where[key], 'boxes', key) where[key] = nil end
    same(next(where), nil, 'something in a part that does not exist')
    same(parts.of('nonsense'), nil, 'something else')
end)

test('without a saved choice, everything is on', function()
    for _, off in ipairs({'none', '', 'nonsense', 'FISH ing,,;', 12, true, {}}) do
        if off == 'none' then off = nil end
        fresh(off)
        same(on(), ALL, 'with ' .. tostring(off))
    end
    fresh()
    same(on(), ALL, 'with nothing')
    fresh('nonsense,fishing, prices')
    same(on(), 'fighting gear boxes crafting bags world party', 'the words it knows still count')
end)

test('the ready-made picks', function()
    for _, x in ipairs({
        {'just fishing', 'fishing', 'Just fishing: Fishing is on, the other 8 are off.'},
        {'just farming', 'fighting gear boxes bags', 'Just farming: Fighting, Changing my gear, Boxes on screen and Bags and treasure are on, the other 5 are off.'},
        {'just prices', 'prices', 'Just prices: Prices are on, the other 8 are off.'},
        {'everything', ALL, 'Everything is on.', {}}}) do
        fresh('world')
        if x[4] then for _, f in ipairs(parts.FEATURES) do if f.show then settings.show[f.show] = true end end settings.gearswap, settings.callout, settings.sortie = true, true, true end
        same(parts.change(x[1]), x[3], 'what it says')
        same(on(), x[2], x[1])
        same(saves, 1, 'times it saved')
    end
end)

test('one part on and off', function()
    fresh()
    same(parts.change('fishing off'), 'Fishing is off.', 'off')
    same(on(), 'fighting gear boxes crafting prices bags world party', 'the rest')
    same(table.concat(stopped, ' '), 'fishing', 'what it stopped')
    same(parts.change('fishing off'), 'Fishing is off.', 'off again')
    same(#stopped, 1, 'times it stopped')
    same(parts.change('fishing on'), 'Fishing is on.', 'on')
    same(table.concat(started, ' '), 'fishing', 'what it started')
    same(on(), ALL, 'all')
    same(parts.change('boxes off'), 'Boxes on screen are off.', 'more than one')
    for _, bad in ipairs({'', 'fish off', 'fishing maybe', 'just', 'just dancing', 'fishing', 'fishing on on', 'FISHING OFF'}) do
        local said, why = parts.change(bad)
        same(said, nil, '"' .. bad .. '"')
        check(why, 'it does not say why "' .. bad .. '" is wrong')
    end
end)

test('two switches: the part and its own', function()
    fresh()
    same(parts.runs('gear'), true, 'on and on')
    same(parts.runs('omen'), false, 'its own is off')
    parts.change('boxes off')
    same(parts.runs('gear'), false, 'its part is off')
    same(settings.show.gear, true, 'its own switch')
    parts.change('boxes on')
    same(parts.runs('gear'), true, 'on again')
end)

test('prices are read while Fishing, Crafting or Prices is on', function()
    fresh()
    for _, key in ipairs({'fishing', 'crafting', 'prices'}) do
        parts.change('just fishing')
        parts.change('fishing off')
        same(parts.asks(), false, 'with those three off')
        parts.change(key .. ' on')
        same(parts.asks(), true, 'with ' .. key)
        same(parts.runs('shopprices'), key == 'prices', 'the box at a shop, with ' .. key)
        same(parts.loaded('shopprices'), true, 'the helper, with ' .. key)
    end
    parts.change('prices on')
    settings.show.shopprices = false
    same(parts.asks(), true, 'for the watch list, without the box')
    parts.change('watch off') parts.change('auctions off') parts.change('trends off') parts.change('crafting off')
    same(parts.asks(), false, 'with everything that reads them off')
    parts.change('watch on') parts.change('auctions on') parts.change('trends on') parts.change('crafting on') parts.change('prices off')
    same(parts.loaded('shopprices'), true, 'the helper with its box off')
    same(parts.runs('shopprices'), false, 'its box')
    parts.change('just fishing')
    parts.change('fishing off')
    same(parts.any(), false, 'any')
    same(parts.loaded('shopprices'), false, 'the helper with everything off')
end)

test('a command of a part that is off says so', function()
    fresh(ALL:gsub(' ', ','))
    local function says(line, key, name)
        local w = {}
        for x in line:gmatch('%S+') do w[#w + 1] = x end
        local said = parts.blocked(w)
        if not key then return same(said, nil, '//ap ' .. line) end
        same(said, ('%s off. Type //ap use %s on'):format(name, key), '//ap ' .. line)
    end
    for _, x in ipairs({'on', 'off', 'toggle', 'ws 1500', 'sc add', 'cure hp 50', 'waltz on', 'songs', 'song x', 'follow Someone', 'bp Shock Strike', 'skillup', 'route list', 'ara on', 'show autora on'}) do
        says(x, 'fighting', 'Fighting is')
    end
    for _, x in ipairs({'gear Acc', 'weapon', 'gs warp', 'gs', 'gearswap on', 'fit', 'best WAR'}) do says(x, 'gear', 'Changing my gear is') end
    for _, x in ipairs({'ev', 'skillchains on', 'show gear on', 'show all off', 'overlay foe on', 'overlay move', 'sb reset'}) do says(x, 'boxes', 'Boxes on screen are') end
    for _, x in ipairs({'fish', 'fishing on'}) do says(x, 'fishing', 'Fishing is') end
    says('craft stop', 'crafting', 'Crafting is')
    for _, x in ipairs({'watch', 'shop', 'show shopprices on'}) do says(x, 'prices', 'Prices are') end
    for _, x in ipairs({'sellnpc', 'tr list', 'find x', 'df'}) do says(x, 'bags', 'Bags and treasure are') end
    for _, x in ipairs({'missions', 'quest x', 'assaults', 'gaol', 'besieged on', 'omen', 'di', 'hunt', 'limbus'}) do says(x, 'world', 'World is') end
    for _, x in ipairs({'callout on', 'aj', 'rt', 'show instals on'}) do says(x, 'party', 'Party and chat is') end
    for _, x in ipairs({'gs Normal,Auto', 'gsmodes offense a b', 'gsmore a=b=c=d', 'overlay full', 'overlay off', 'show', 'show list', 'tools', 'help fish', 'ui', 'use fishing on', 'zone', 'lowhp', 'profile', 'export', 'nonsense', ''}) do says(x) end
    fresh()
    for _, x in ipairs({'on', 'gear Acc', 'ev', 'fish', 'craft', 'shop', 'omen', 'aj'}) do says(x) end
end)

test('every command is in a part, or always there', function()
    local ALWAYS = {}
    for w in ('chatlog diary export gm heallog help import log logs lowhp overlay partylog posts profile profiles reload show tool tools ui use zone gsmodes gsmore'):gmatch('%a+') do ALWAYS[w] = true end
    local names, source = {}, read_file(windower.addon_path .. 'AutoPilot.lua')
    for name in source:gmatch('\n    early%.(%a+) =') do names[name] = true end
    for name in source:gmatch('\n    commands%.(%a+) =') do names[name] = true end
    for name in pairs(require('lib/magiccommands').commands) do names[name] = true end
    for name in pairs(require('lib/defaults').HEALS) do names[name] = true end
    for name in pairs(require('lib/roles').COMMANDS) do names[name] = true end
    for _, d in ipairs(displays.LIST) do for name in pairs(d.commands) do names[name] = true end end
    fresh(ALL:gsub(' ', ','))
    local n = 0
    for name in pairs(names) do
        n = n + 1
        check((parts.blocked({name}) ~= nil) ~= (ALWAYS[name] == true), '//ap ' .. name .. ' is in no part, or is in one and always there too')
    end
    check(n > 80, 'only found ' .. n .. ' commands')
end)

------------------------------------------------------------------ in the game

local json, me = require('lib/json'), game.mobs[ME]
local gearswap
local there = {'Silmaril', 'Debuffed'} -- on this PC as separate addons, and Windower starts them
local function main(name) return windower.addon_path .. '../' .. name .. '/' .. name .. '.lua' end
local function put_addon(name)
    windower.create_dir(windower.addon_path .. '../' .. name)
    local f = io.open(main(name), 'wb') f:write('-- theirs') f:close()
end
local function shown(text) for _, b in pairs(boxes) do if b.shown and b.text and b.text:find(text) then return b.text end end end
local function state() return select(2, browse('GET', '/state')) end
local function saved() return read_file(windower.addon_path .. 'data/switches.xml') end
local function read(path, body) return json.decode(select(2, browse(body and 'POST' or 'GET', path, body))) end
local function begin(line) -- everything on, or what you ask for
    ap('off')
    ap('use everything')
    if line then ap('use ' .. line) end
    stop_fighting()
    play(3)
    clear()
end

test('everybody starts with everything on', function()
    for _, name in ipairs(there) do put_addon(name) end
    local init = windower.windower_path .. 'scripts/init.txt'
    local f = io.open(init, 'ab') f:write('\nlua load Debuffed\n') f:close()
    start_addon()
    gearswap = require('lib/gearswap')
    same(on(), ALL, 'on')
    for _, name in ipairs(there) do check(ordered('lua unload ' .. name), name .. ' is not turned off') end
    ap('use')
    check(said('On: Fighting %(fighting%), .*Party and chat %(party%)') and said('Off: nothing'), 'it does not say what is on')
    become('WAR', 'SAM')
    play(8)
end)

test('//ap use switches a part, keeps its own switches and is remembered', function()
    begin()
    local before = saved():match('<show>.-</show>')
    ap('use boxes off')
    ap('use world off')
    play(1)
    check(said('Boxes on screen are off%.') and said('World is off%.'), 'it does not say so')
    same(saved():match('<show>.-</show>'), before, 'the switches inside')
    check(saved():find('<parts_off>boxes,world</parts_off>'), 'it is not saved')
    for _, d in ipairs(displays.LIST) do
        if parts.of(d.key) == 'boxes' or parts.of(d.key) == 'world' then same(d.on or false, false, d.key) end
    end
    same(displays.find('findall').on, true, 'findAll, which is in another part')
    fire('login', 'Tester') -- another character has the same
    same(parts.on('boxes'), false, 'for all your characters')
    ap('use boxes')
    ap('use world on')
    play(2)
    for _, key in ipairs({'gear', 'distance', 'limbus', 'whereisdi'}) do same(displays.find(key).on, true, key .. ', back again') end
    ap('use nonsense on')
    check(said('Use one of: fighting, gear'), 'it does not say what there is')
end)

test('Fighting off: Auto stops, and cannot be started', function()
    begin()
    ap('on')
    play(1)
    check(state():find('\nstate\t1'), 'Auto is not on')
    ap('use fighting off')
    play(1)
    check(state():find('\nstate\t0') and said('Auto OFF'), 'Auto stays on')
    clear()
    ap('on')
    check(said('^%[AutoPilot%] Fighting is off%. Type //ap use fighting on$'), 'the command says nothing')
    same(browse('POST', '/auto', 'on'), 400, 'the page')
    check(state():find('\nstate\t0'), 'Auto started')
    same(ordered('sm stop'), nil, 'it stops Silmaril')
end)

test('Fighting off: it lets go of who you follow, and does not listen to your other characters', function()
    begin()
    local buddy = add_friend('p1', BUDDY, 'Buddy')
    buddy.mob.x, buddy.mob.distance = 12, 144
    ap('follow buddy')
    play(1)
    check(type(running) == 'number', 'it does not run')
    ap('use fighting off')
    play(1)
    same(running, false, 'running')
    fire('ipc message', 'autopilot follow Buddy')
    play(1)
    same(running, false, 'running when another character asks')
    ap('use fighting on')
    play(1)
    same(running, false, 'running once it is on again')
    game.party.p1, game.mobs[BUDDY], game.party.party1_count = nil, nil, 1
end)

test('Fighting off: a route you are recording is kept, and one you walk stops', function()
    begin()
    local function go(x) for _ = 1, 40 do me.x = me.x + (x > me.x and 1 or -1) play(0.1) if me.x == x then return end end end
    ap('route record Path')
    go(30)
    ap('use fighting off')
    same(#read('/routes').routes, 1, 'routes that were kept')
    begin()
    go(0)
    ap('fight any') ap('run on')
    ap('route start Path')
    play(1)
    check(state():find('\nroute\twalk\t'), 'it does not walk')
    ap('use fighting off')
    play(1)
    check(not state():find('\nroute\twalk\t'), 'it still walks')
    same(browse('POST', '/route', 'start\tPath'), 400, 'the page')
    same(browse('POST', '/camp', ''), 400, 'the camp button')
    same(running, false, 'running')
    ap('use fighting on')
    ap('route delete Path')
    ap('fight off') ap('run off')
    me.x = 0
end)

test('Fighting off: skill-ups and a blood pact stop', function()
    begin()
    become('SMN', 'RDM')
    knows({'Carbuncle', 'Ifrit', 'Ramuh'})
    game.player.vitals.mp = 1000
    play(3)
    ap('skillup')
    ap('use fighting off')
    check(said('Skill%-ups stopped'), 'it does not say so')
    clear()
    play(20)
    same(did('^/ma'), nil, 'a call')
    ap('use fighting on')
    game.target = add_mob({id = 5000, name = 'Test Crab'}).id
    ap('pact volt strike')
    ap('use fighting off')
    clear()
    play(10)
    same(did('^/'), nil, 'something typed')
    game.target, game.mobs[5000] = nil, nil
    become('WAR', 'SAM')
    play(8)
end)

test('the main box: with Fighting off it only shows while you fish or craft', function()
    begin()
    play(1)
    check(shown('AutoPilot'), 'it is not there with Fighting on')
    ap('use fighting off')
    play(1)
    same(shown('AutoPilot'), nil, 'the main box')
    carry(1, 'Halcyon Rod') carry(2, 'Insect Ball', 12)
    ap('fish add moat carp') ap('fish bait insect ball')
    ap('fish on')
    play(1)
    check(shown('Fishing') and shown('Insect Ball'), 'it does not show the fishing')
    same(shown('//ap on'), nil, 'it talks about Auto')
    ap('fish off')
    play(1)
    same(shown('AutoPilot'), nil, 'the main box after fishing')
end)

test('Fishing off: it stops fishing, and says nothing about it', function()
    begin()
    ap('fish on')
    play(4)
    ap('use fishing off')
    check(said('Fishing stopped'), 'it goes on')
    clear()
    play(10)
    same(ordered('input /fish'), nil, 'a cast')
    same(browse('POST', '/fish', 'on'), 400, 'the page')
    ap('fish on')
    command('fisher start')
    check(said('Fishing is off%. Type //ap use fishing on'), 'the commands say nothing')
    same(ordered('input /fish'), nil, 'a cast')
    game.player.status = 56 -- you fish by yourself: nothing waits for it
    play(3)
    same(running, false, 'running')
    game.player.status = 0
    local zone = game.zone
    game.zone = 248 -- Selbina, where it reminds you of the Fish Ranking
    clear()
    play(12)
    same(said('Chenon'), nil, 'a reminder')
    ap('use fishing on')
    play(12)
    check(said('Chenon'), 'no reminder with Fishing on')
    game.zone = zone
    play(6)
end)

local ORE, CRYSTAL = 'Copper Ore', 'Fire Crystal'
local function synths() local n = 0 for _, p in ipairs(packets_sent) do if p.id == 0x096 then n = n + 1 end end return n end
local function crafting(times)
    carry(3, CRYSTAL, 12) carry(4, ORE, 12) carry(5, ORE, 12)
    clear()
    ap('craft copper ingot ' .. times)
    play(3)
end

test('Crafting off: it stops after the craft it is on', function()
    begin()
    game.player.skills.goldsmithing, game.player.skills.smithing = 110, 110
    crafting(3)
    same(synths(), 1, 'the first')
    clear()
    ap('use crafting off')
    play(3)
    same(ordered('gs enable all'), nil, 'it lets your gear go in the middle of a craft')
    check(not said('stopped'), 'it stops in the middle of a craft')
    local data = '\0\0\0\0' .. string.char(0, 0, 1) .. ('\0'):rep(40)
    fire('incoming chunk', 0x06F, data, data, false, false)
    play(15)
    same(synths(), 0, 'another one')
    check(said('1 made') and ordered('gs enable all'), 'it does not say how it went')
    ap('craft copper ingot')
    check(said('Crafting is off%. Type //ap use crafting on'), 'the command says nothing')
    same(browse('POST', '/craft', '1 1'), 400, 'the page')
end)

test('Crafting off between two crafts, and the main box while you craft without Fighting', function()
    begin('fighting off')
    crafting(3)
    check(shown('Crafting Copper Ingot, 1 of 3'), 'the box does not show it')
    local data = '\0\0\0\0' .. string.char(0, 0, 1) .. ('\0'):rep(40)
    fire('incoming chunk', 0x06F, data, data, false, false)
    play(1)
    ap('use crafting off')
    play(15)
    same(synths(), 1, 'crafts')
    same(shown('AutoPilot'), nil, 'the box')
end)

test('Changing my gear off: the built-in GearSwap goes and yours comes back', function()
    begin()
    ap('gearswap on')
    play(5)
    same(gearswap.state(), 'on', 'before')
    put_addon('GearSwap')
    local f = io.open(windower.addon_path .. '../GearSwap/gearswap.lua', 'wb') f:write('-- theirs') f:close()
    ap('use gear off')
    play(3)
    same(gearswap.state(), 'off', 'state')
    check(ordered('lua load gearswap'), 'yours does not come back')
    check(saved():find('<gearswap>true'), 'its own switch changed')
    ap('use gear on')
    play(5)
    same(gearswap.state(), 'on', 'state, on again')
    check(ordered('lua unload gearswap'), 'yours stays')
    os.remove(windower.addon_path .. '../GearSwap/gearswap.lua')
end)

test('Boxes off: nothing of ours on the screen but the main box', function()
    begin('gear off') -- GearSwap has a box of its own
    ap('overlay move on')
    play(1)
    local n = 0
    for _, b in pairs(boxes) do if b.shown then n = n + 1 end end
    check(n > 5, 'only ' .. n .. ' boxes to begin with')
    ap('use boxes off')
    play(1)
    for _, b in pairs(boxes) do check(not b.shown or b.text:find('AutoPilot'), 'a box is left: ' .. tostring(b.text)) end
    ap('overlay move on')
    check(said('Boxes on screen are off'), 'it does not say so')
    same(browse('POST', '/overlay', 'foe on'), 400, 'the page')
    same(browse('POST', '/overlay', 'small'), 200, 'the main box is another thing')
    same(browse('POST', '/overlay', 'full'), 200, 'the main box is another thing')
    same(browse('POST', '/show', 'gear off'), 400, 'the page, a display')
    ap('use boxes on')
    play(2)
    same(shown('Poisona'), nil, 'you are still placing them')
end)

test('Party and chat off: no ailments in party chat', function()
    begin()
    add_friend('p1', 7001, 'Pal')
    ap('callout on')
    ap('use party off')
    clear()
    game.player.buffs = {2}
    fire('gain buff', 2)
    play(6)
    same(did('^/p '), nil, 'something in party chat')
    ap('use party on')
    game.player.buffs = {2}
    fire('gain buff', 2)
    play(6)
    check(did('^/p '), 'nothing in party chat')
    game.player.buffs = {}
    ap('callout off')
    game.party.p1, game.mobs[7001], game.party.party1_count = nil, nil, 1
end)

test('a separate addon is only closed while its part is on', function()
    begin('just fishing')
    local replaced = require('lib/replaced')
    for _, x in ipairs({{'fighting', 'Silmaril'}, {'boxes', 'Debuffed'}}) do
        for _, name in ipairs(there) do same(ordered('lua unload ' .. name), nil, name) end
        ap('use ' .. x[1] .. ' on')
        play(2)
        check(ordered('lua unload ' .. x[2]), x[2] .. ' is not closed when you switch its part on')
        clear()
    end
    same(replaced.part('Silmaril'), 'fighting', 'Silmaril') same(replaced.part('Debuffed'), 'boxes', 'Debuffed')
    same(replaced.part('GearSwap'), 'gear', 'GearSwap') same(replaced.part('Omen'), 'world', 'Omen')
    for _, name in ipairs(there) do os.remove(main(name)) end
end)

test('fishing leaves Silmaril alone when Fighting is off', function()
    begin('fighting off')
    ap('fish on')
    play(1)
    same(ordered('sm stop'), nil, 'sm stop')
    ap('use fighting on')
    ap('fish off')
    ap('fish on')
    check(ordered('sm stop'), 'it is not stopped with Fighting on')
    ap('fish off')
end)

------------------------------------------------------------------ prices

game.server = 28
ffxiah = function() return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [{"price":500}];</script><span class=\'sales-rate\'>1</span>' end
local function open_shop()
    local data = bytes(0, 4) .. bytes(0, 4) .. bytes(11, 4) .. bytes(id_of('items', ORE), 2) .. bytes(0, 2) .. bytes(0, 4)
    game.menu_open = true
    fire('incoming chunk', 0x03C, data, data, false)
    play(5)
end
local function leave_shop() game.menu_open = false play(3) end

test('with only Fishing on, the Fish market reads prices and a shop shows nothing', function()
    begin('just fishing')
    check(read('/fishmarket', 'read').left > 100, 'it reads nothing')
    play(5)
    check(#asked > 0, 'no pages')
    read('/fishmarket', 'stop')
    play(5)
    local n = #asked
    open_shop()
    same(shown('FFXIAH'), nil, 'a box')
    same(#asked, n, 'pages for the shop')
    same(command('shop'), false, '//shop is taken')
    leave_shop()
    ap('use prices on')
    open_shop()
    check(shown('FFXIAH'), 'no box with Prices on')
    ap('use prices off')
    play(0.5)
    same(shown('FFXIAH'), nil, 'the box, once Prices is off')
    leave_shop()
end)

test('with only Crafting on, the Craft market reads prices', function()
    begin('just fishing')
    ap('use crafting on') ap('use fishing off')
    check(read('/craftmarket', 'cooking 1 read').left > 10, 'it reads nothing')
    read('/craftmarket', 'cooking 1 stop')
end)

test('with all three off, the Diary shows the prices it has and asks for none', function()
    begin()
    read('/runprices', 'read\nCopper Ore')
    play(10)
    same(read('/runprices', '\nCopper Ore').items['Copper Ore'].price, 500, 'the price')
    read('/runprices', 'read\nFire Crystal\nBeeswax\nAntlion Trap\nHoney')
    ap('use just farming')
    play(3)
    local n = #asked
    local p = read('/runprices', 'read\nCopper Ore\nBeeswax')
    same(p.items['Copper Ore'].price, 500, 'the price it has')
    same(p.asks, false, 'asks') same(p.left, 0, 'left')
    play(15)
    same(#asked, n, 'pages')
    ap('use prices on')
    same(read('/runprices', '').asks, true, 'asks with Prices on')
end)

test('the watch list is quiet while Prices is off', function()
    begin()
    read('/watch', 'add\tCopper Ore\t\t1000')
    read('/watch', 'every\t15') -- the shortest there is
    play(5)
    ap('use prices off')
    play(5)
    local n = #asked
    clear()
    play(60 * 16)
    same(#asked, n, 'pages')
    same(browse('POST', '/watch', ''), 400, 'the page')
    begin()
end)

test('the page hears which parts are on, and switches them', function()
    begin()
    same(browse('POST', '/parts', 'just fishing'), 200, 'a pick')
    local s = state()
    check(s:find('\npart\tfishing\t1\n') and s:find('\npart\tfighting\t0\n'), 'the parts are not in the news')
    check(s:find('\nfeatures[^\n]*\tconfig\t'), 'the page does not know it can')
    check(s:find('\nshow\tgear\t1\n'), "the display's own switch is gone")
    local code, text = browse('POST', '/parts', 'nonsense')
    same(code, 400, 'nonsense') check(text:find('Use one of'), 'why: ' .. text)
    code, text = browse('POST', '/parts', 'everything')
    same(code, 200, 'everything') check(text:find('^Every'), 'what it says: ' .. text)
end)

test('the choices of a tool are only there while its part is on', function()
    begin()
    local function has(key) for _, t in ipairs(read('/tools')) do if t.key == key then return true end end return false end
    check(has('whereisdi') and has('shopprices'), 'not there to begin with')
    ap('use just fishing')
    play(1)
    same(has('whereisdi'), false, 'Whereisdi') same(has('shopprices'), false, 'Shop prices')
    same(browse('POST', '/tool', '{"key": "follow", "id": "who", "value": "Buddy"}'), 400, 'following')
    begin()
end)
