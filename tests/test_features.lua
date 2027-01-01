-- The single features in lib/parts.lua: each has one switch, and one that is off does nothing.
local parts = require('lib/parts')
local displays = require('lib/displays')
local KEYS = {'fighting', 'gear', 'boxes', 'fishing', 'crafting', 'prices', 'bags', 'world', 'party'}

------------------------------------------------------------------ the list and the rules, without a game

local file, settings, saves, stopped, started
local function fresh(off)
    file, settings, saves, stopped, started = {parts_off = off}, {show = {gear = true, shopprices = true, omen = false}}, 0, {}, {}
    parts.setup({file = function() return file end, settings = settings, save = function() saves = saves + 1 end,
        stop = {fishing = function() stopped[#stopped + 1] = 'fishing' end, boxes = function() stopped[#stopped + 1] = 'boxes' end},
        started = function(key) started[#started + 1] = key end})
end

test('every feature is in a part, with a name and a key of its own', function()
    local had, inside = {}, {}
    for _, p in ipairs(parts.LIST) do had[p.key], had[p.name:lower()], inside[p.key] = true, true, 0 end
    for _, f in ipairs(parts.FEATURES) do
        check(inside[f.part], f.key .. ' is in no part')
        inside[f.part] = inside[f.part] + 1
        check(f.key:match('^%l+$'), f.key .. ' is not one plain word')
        check(not had[f.key], f.key .. ' is there twice')
        had[f.key] = true
        check(f.name:lower() == f.key or not had[f.name:lower()], f.name .. ' is there twice')
        had[f.name:lower()] = true
    end
    for _, key in ipairs(KEYS) do check(inside[key] > 0, key .. ' has nothing in it') end
    local shown = {}
    for _, f in ipairs(parts.FEATURES) do if f.show then shown[f.show] = f.part end end
    for _, p in ipairs(parts.LIST) do for _, d in ipairs(p.displays or {}) do same(shown[d], p.key, d .. ', as a feature') end end
end)

test('a feature is on until you switch it off', function()
    for _, off in ipairs({'none', '', 'nonsense', 'BESIEGED', 12, true, {}}) do
        fresh()
        file.features_off = off ~= 'none' and off or nil
        for _, key in ipairs({'besieged', 'clock', 'autofish', 'trends', 'worn'}) do same(parts.uses(key), true, key .. ' with ' .. tostring(off)) end
    end
    fresh()
    file.features_off = 'nonsense,besieged, clock'
    same(parts.uses('besieged'), false, 'besieged') same(parts.uses('clock'), false, 'clock') same(parts.uses('journal'), true, 'journal')
end)

test('one feature on and off, by its key or its name', function()
    fresh()
    same(parts.change('besieged off'), 'Besieged is off.', 'off')
    same(parts.uses('besieged'), false, 'besieged') same(parts.on('world'), true, 'its part')
    same(file.features_off, 'besieged', 'what is saved') same(saves, 1, 'times it saved')
    same(parts.change('missions and quests off'), 'Missions and quests are off.', 'by its name')
    same(parts.uses('journal'), false, 'journal')
    same(parts.change("vana'diel clock off"), "Vana'diel clock is off.", 'a name with a mark in it')
    same(parts.change('journal on'), 'Missions and quests are on.', 'by its key')
    same(parts.uses('journal'), true, 'journal, on again') same(parts.uses('clock'), false, 'the clock stays off')
    same(parts.change('world off'), 'World is off.', 'its part')
    same(parts.uses('journal'), false, 'with its part off') same(parts.own('journal'), true, 'its own switch')
    same(parts.change('besieged on'), 'Besieged is on, but World is off. Type //ap use world on', 'on, in a part that is off')
    same(parts.own('besieged'), true, 'that is kept') same(parts.uses('besieged'), false, 'but it does not run')
end)

test('a feature with a switch of its own keeps that one', function()
    fresh()
    same(parts.change('omen on'), 'Omen is on.', 'on')
    same(settings.show.omen, true, 'the switch of the display')
    parts.change('equipment off')
    same(settings.show.gear, false, 'Equipment is the display called gear') same(parts.on('gear'), true, 'and not Changing my gear')
    same(file.features_off or '', '', 'a second switch for it')
end)

test('Everything leaves the features you switched off, and says how many', function()
    fresh('world')
    for _, f in ipairs(parts.FEATURES) do if f.show then settings.show[f.show] = true end end
    settings.gearswap, settings.callout, settings.sortie = true, true, true
    parts.change('clock off')
    settings.show.omen = false
    same(parts.change('everything'), 'Every part is on. 2 features inside stay off: //ap use says which.', 'what it says')
    same(parts.uses('clock'), false, 'the clock')
end)

test('the update: Shop prices off also stopped the watch list and the trends, so they start off', function()
    local watch = require('lib/watch')
    fresh()
    settings.show.shopprices = false
    parts.upgrade()
    same(parts.uses('watch'), false, 'the watch list') same(parts.uses('trends'), false, 'the trends') same(parts.uses('fishmarket'), true, 'the fish market')
    parts.change('watch list on') parts.change('trends on')
    parts.upgrade()
    same(parts.uses('watch') and parts.uses('trends'), true, 'it only does that once')
    fresh()
    parts.upgrade()
    same(parts.uses('watch') and parts.uses('trends'), true, 'with Shop prices on')
    parts.change('shop prices off')
    parts.upgrade()
    same(parts.uses('watch'), true, 'after you switched Shop prices off yourself')
    watch.switch(true)
end)

------------------------------------------------------------------ in the game

game.server = 28
ffxiah = function() return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [{"price":500}];</script><span class=\'sales-rate\'>1</span>' end
local json, me = require('lib/json'), game.mobs[ME]
start_addon()
local gearswap = require('lib/gearswap')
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

test('Besieged off, by itself or with World: no news, and nothing is read', function()
    local function map(level) -- the first army at this level
        fire('incoming chunk', 0x05E, bytes(0, 160) .. bytes(level * 16 + 2 ^ 25, 4) .. bytes(level * 2 ^ 11, 4) .. bytes(0, 12), '', false, false)
        play(3)
    end
    begin()
    map(3) map(4)
    check(said('Mamool Ja'), 'no news to begin with')
    ap('use world off')
    clear()
    map(5)
    same(said('Mamool Ja'), nil, 'news')
    ap('use world on')
    same(read('/besieged').armies[1].level, 4, 'what it remembers')
    map(3)
    ap('use besieged off')
    clear()
    map(4)
    same(said('Mamool Ja'), nil, 'news with only Besieged off')
    same(browse('POST', '/besieged', 'on'), 400, 'the page')
    ap('besieged')
    check(said('^%[AutoPilot%] Besieged is off%. Type //ap use besieged on$'), 'the command says nothing')
    ap('use besieged on')
    same(read('/besieged').armies[1].level, 3, 'what it kept')
    map(5)
    check(said('Mamool Ja'), 'no news once it is on again')
end)

test('Missions, quests and assaults off: the game is not read, and what was known stays', function()
    begin()
    local journal, assault = require('lib/journal'), require('lib/assault')
    local n, real, real_assault = 0, journal.incoming, assault.incoming
    journal.incoming = function() n = n + 1 end
    assault.incoming = function() n = n + 10 end
    local function news() n = 0 fire('incoming chunk', 0x056, bytes(0, 40), '', false, false) return n end
    same(news(), 11, 'read, with both on')
    ap('use missions and quests off')
    same(news(), 10, 'read, without the missions')
    ap('use assaults off')
    same(news(), 0, 'read, without either')
    journal.incoming, assault.incoming = real, real_assault
    for _, x in ipairs({{'missions', 'Missions and quests are off'}, {'quests', 'Missions and quests are off'}, {'assault', 'Assaults are off'}}) do
        clear()
        ap(x[1])
        check(said(x[2]), '//ap ' .. x[1] .. ' says nothing')
    end
    same(browse('POST', '/journal', ''), 400, 'the page')
    ap('use journal on') ap('use assaults on')
    same(browse('POST', '/journal', ''), 200, 'the page, on again')
end)

test('Fishing for you off: it stops, and what you catch yourself is still in the log', function()
    begin()
    carry(1, 'Halcyon Rod') carry(2, 'Insect Ball', 12)
    command('fisher remove moat carp')
    ap('fish add moat carp') ap('fish bait insect ball')
    ap('fish on')
    play(1)
    ap('use fishing for you off')
    check(said('Fishing stopped'), 'it goes on')
    clear()
    ap('fish on')
    check(said('Fishing for you is off%. Type //ap use fishing for you on'), 'it says nothing')
    same(browse('POST', '/fish', 'on'), 400, 'the page')
    command('fisher start')
    play(5)
    same(ordered('input /fish'), nil, 'a cast')
    clear()
    ap('fish log') -- another feature
    same(said('is off'), nil, 'the log')
    ap('use fishing log off')
    ap('fish log')
    check(said('Fishing log is off'), 'the log says nothing')
    ap('use fishing for you on') ap('use fishing log on')
end)

test('Fishing log off: a catch is not written down, and still counts for the day', function()
    begin()
    local fishing, n = require('lib/fishing'), 0
    local real = fishing.log.add
    fishing.log.add = function() n = n + 1 end
    ap('fish log')
    ap('use fishing log off')
    fishing.keep({kind = 'fish', what = 'Moat Carp'}, {by_id = {}}, require('resources'))
    same(n, 0, 'lines')
    ap('use fishing log on')
    fishing.keep({kind = 'fish', what = 'Moat Carp'}, {by_id = {}}, require('resources'))
    same(n, 1, 'lines, on again')
    fishing.log.add = real
end)

test('the switches that were there already are the same ones', function()
    begin()
    ap('fish contest off')
    same(parts.uses('contest'), false, 'the reminder')
    ap('use fish ranking reminder on')
    same(require('lib/contest').known.quiet or false, false, 'its own switch')
    ap('use contest off')
    ap('fish contest on')
    same(parts.uses('contest'), true, 'the command that was there')
    ap('watch off')
    same(parts.uses('watch'), false, 'the watch list')
    clear()
    ap('watch')
    check(said('Watch list is off%. Type //ap use watch list on'), 'the watch list says nothing')
    ap('watch on')
    same(parts.uses('watch'), true, '//ap watch on')
    ap('callout on')
    same(parts.uses('callout'), true, 'ailments')
    ap('use ailments in party chat off')
    same(parts.uses('callout'), false, 'ailments, off')
    ap('use omen on')
    play(1)
    same(displays.find('omen').on, true, 'Omen')
    ap('show omen off')
    same(parts.uses('omen'), false, '//ap show')
    clear()
    ap('omen hide')
    check(said('Omen is off%. Type //ap use omen on'), 'Omen says nothing')
    ap('use debuffs on your target off')
    play(1)
    check(state():find('\nshow\tgear\t') and saved():find('<foe>false'), 'a box of our own')
    ap('use debuffs on your target on')
end)

test('GearSwap by //ap use is the same switch, and is only said once', function()
    begin()
    ap('use gearswap off')
    play(2)
    same(gearswap.state(), 'off', 'state')
    local n = 0
    for _, l in ipairs(chat) do if tostring(l):find('GearSwap') then n = n + 1 end end
    check(n <= 1, 'it says it ' .. n .. ' times')
    ap('use gearswap on')
    play(5)
    same(gearswap.state(), 'on', 'state, on again')
end)

test('Crafting for you, Best sets, and the markets off', function()
    begin()
    ap('use crafting for you off') ap('use best sets off') ap('use fish market off') ap('use craft market off') ap('use market trends off')
    clear()
    ap('craft copper ingot')
    check(said('Crafting for you is off'), 'craft')
    ap('fit')
    check(said('Best sets are off'), 'fit')
    same(browse('POST', '/craft', '1 1'), 400, 'craft, on the page') same(browse('POST', '/fit', 'all'), 400, 'fit, on the page')
    same(browse('POST', '/fishmarket', 'read'), 400, 'the fish market') same(browse('POST', '/craftmarket', 'cooking 1 read'), 400, 'the craft market')
    check(read('/trends').problem, 'the trends')
    for _, x in ipairs({'crafting for you', 'best sets', 'fish market', 'craft market', 'market trends'}) do ap('use ' .. x .. ' on') end
    same(browse('POST', '/fishmarket', ''), 200, 'the fish market, on again')
end)

test('a market you switch off reads no more prices', function()
    begin()
    for _, x in ipairs({{'fish market', '/fishmarket', 'read'}, {'craft market', '/craftmarket', 'cooking 1 read'}, {'fishing', '/fishmarket', 'read'}, {'crafting', '/craftmarket', 'cooking 1 read'}}) do
        read(x[2], x[3])
        play(3)
        ap('use ' .. x[1] .. ' off')
        play(3) -- the page it had asked for already
        local n = #asked
        play(20)
        same(#asked, n, 'pages after ' .. x[1] .. ' off')
        ap('use ' .. x[1] .. ' on')
    end
end)

test('Fishing for you off: the fish you keep on another page are still saved', function()
    begin('fishing for you off')
    same(browse('POST', '/fishing', '{"fish": ["Moat Carp"], "bait": [], "limit": 0}'), 200, 'saving them')
    same(read('/fishing').choices.fish[1], 'Moat Carp', 'the fish')
    ap('use fishing for you on')
end)

test('the watch list hears it from your other game window', function()
    begin()
    local watch, files = require('lib/watch'), require('lib/files')
    local path = windower.addon_path .. 'data/watch.json'
    watch.switch(false)
    play(1)
    files.write(path, '{"servers": {}}') -- switched on over there
    play(40)
    same(parts.uses('watch'), true, 'on')
    files.write(path, '{"servers": {}, "off": true}')
    play(40)
    same(parts.uses('watch'), false, 'off')
    watch.switch(true)
end)

test('the damage log: its own switch, and the same one', function()
    begin()
    local log = require('lib/damagelog')
    same(parts.uses('damagelog'), true, 'on to begin with')
    ap('use damage log off')
    same(log.on(), false, 'off')
    play(1)
    check(state():find('\nuse\tdamagelog\t0\n'), 'the page does not hear it')
    ap('damagelog on')
    same(parts.uses('damagelog'), true, 'the command that was there')
end)

test('your turn: its own switch, and the same one', function()
    begin()
    same(parts.uses('yourturn'), true, 'on to begin with')
    ap('use your turn off')
    same(parts.uses('yourturn'), false, 'off')
    play(1)
    check(state():find('\nuse\tyourturn\t0\n'), 'the page does not hear it')
    ap('yourturn on')
    same(parts.uses('yourturn'), true, 'the command')
end)

test('//ap use says what is off inside, and the page hears it too', function()
    begin()
    ap('use clock off')
    clear()
    ap('use')
    check(said("Switched off inside: .*Vana'diel clock"), 'it is not in the list')
    play(1)
    local s = state()
    check(s:find('\nuse\tclock\t0\n') and s:find('\nuse\tjournal\t1\n'), 'the features are not in the news')
    same(browse('POST', '/parts', 'clock on'), 200, 'the page switches it')
    play(1)
    check(state():find('\nuse\tclock\t1\n'), 'it stays off')
    check(saved():find('<features_off'), 'it is not saved')
end)

test('the watch list goes on without the box of Shop prices', function()
    begin()
    read('/watch', 'add\tCopper Ore\t\t1000')
    read('/watch', 'every\t15')
    ap('use shop prices off')
    play(5)
    local n = #asked
    play(60 * 16)
    check(#asked > n, 'it looks at nothing')
    ap('use watch list off')
    play(5)
    n = #asked
    play(60 * 16)
    same(#asked, n, 'pages, with the watch list off')
    same(browse('POST', '/watch', ''), 400, 'the page')
    ap('use watch list on') ap('use shop prices on')
    same(#read('/watch', '').items, 1, 'your list')
end)
