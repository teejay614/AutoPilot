-- The small addons that run inside AutoPilot: do their own commands, and what they did, still work?
start_addon()
local displays = require('lib/displays')
for _, key in ipairs(displays.KEYS) do ap('show ' .. key .. (displays.find(key).tool and ' on' or ' off')) end
play(3)

local function box(pattern) for _, b in pairs(boxes) do if b.text and b.text:find(pattern) then return b.text end end end
local function roll(name, n) act(ME, 6, id_of('job_abilities', name), ME, {message = 420, param = n}) play(0.5) end

test('AutoJoin: a friend gets in, a stranger does not', function()
    fire('party invite', 'Stranger', 99)
    play(3)
    same(did('/join'), nil, 'joining a stranger')
    fire('party invite', 'Goodfriend', 98)
    play(3)
    check(did('/join') or ordered('/join'), 'it did not join a friend')
end)

test('AutoJoin: //aj still changes the lists', function()
    check(command('aj whitelist add newpal'), '//aj was not taken')
    play(0.5)
    check(read_file(windower.addon_path .. 'data/autojoin.xml'):lower():find('newpal'), 'the name was not saved')
    command('aj status')
    play(0.5)
    check(#chat > 0, '//aj status says nothing')
end)

test('AutoRA: shoots again after a shot, and stops at 1000 TP', function()
    local function shot()
        clear()
        act(ME, 2, 0, ME, {message = 352, param = 10})
        play(3)
        return ordered('/shoot')
    end
    fight(add_mob({id = 5000, name = 'Dummy'}))
    game.player.vitals.tp = 100
    check(command('ara start'), '//ara was not taken')
    play(3)
    check(ordered('/shoot'), 'it did not start shooting')
    check(shot(), 'it did not shoot again')
    game.player.vitals.tp = 1200
    same(shot(), nil, 'shooting above 1000 TP')
    check(said('HALTING'), 'it does not say why it stopped')
    command('ara start')
    play(3)
    command('ara stop')
    game.player.vitals.tp = 100
    same(shot(), nil, 'shooting after //ara stop')
    stop_fighting()
    game.player.vitals.tp = 0
end)

local function shots(seconds) -- does it shoot in this time?
    clear()
    play(seconds or 4)
    return ordered('/shoot') and true or false
end
local function stand(mob, far) game.mobs[mob.id].x, game.mobs[mob.id].distance = far, far * far end

test('AutoRA: waits for the distance you picked, and goes on when you are there', function()
    local mob = add_mob({id = 5001, name = 'Dummy', far = 15})
    wear('range', 'Fomalhaut') -- with these bodies: good from 3.2 to 7.8, best from 4.0 to 5.3
    fight(mob)
    command('ara range best')
    play(0.5)
    clear()
    command('ara start')
    play(3)
    same(ordered('/shoot'), nil, 'shooting from too far')
    check(said('too far'), 'it does not say you are too far')
    stand(mob, 4.5)
    same(shots(), true, 'at True Shot distance')
    stand(mob, 7)
    same(shots(), false, 'at Square Shot distance')
    command('ara range good')
    same(shots(), true, 'at Square Shot distance, when that is fine')
    stand(mob, 2)
    clear()
    play(6)
    same(ordered('/shoot'), nil, 'shooting from too close')
    check(said('too close'), 'it does not say you are too close')
    command('ara range any')
    same(shots(), true, 'from anywhere')
    stand(mob, 26)
    same(shots(), false, 'out of range')
    command('ara range nonsense')
    play(0.5)
    check(said('any, good'), 'it does not say what you can pick')
    command('ara stop')
    play(0.5)
    stop_fighting()
end)

test('AutoRA: one shot at a time, and again after an interrupted one', function()
    fight(add_mob({id = 5002, name = 'Dummy'}))
    command('ara start')
    play(0.5)
    act(ME, 12, 0, ME, {message = 0, param = 0})
    same(shots(5), false, 'another shot while one is on its way')
    act(ME, 2, 0, ME, {message = 352, param = 10})
    same(shots(), true, 'after the shot')
    act(ME, 12, 0, ME, {message = 0, param = 0})
    act(ME, 12, 28787, ME, {message = 0, param = 0})
    same(shots(), true, 'after an interrupted shot')
    command('ara stop')
    play(0.5)
    stop_fighting()
end)

test('AutoRA: starts by itself only when you want that', function()
    local mob = add_mob({id = 5003, name = 'Dummy'})
    wear('range', 'Fomalhaut')
    fight(mob)
    same(shots(), false, 'without asking')
    command('ara autostart')
    same(shots(), true, 'by itself')
    game.player.vitals.tp = 1200
    same(shots(), false, 'above 1000 TP')
    game.player.vitals.tp = 100
    same(shots(), true, 'after the TP is used')
    command('ara stop')
    play(0.5)
    same(shots(), false, 'after //ara stop')
    stop_fighting()
    same(shots(), false, 'without a fight')
    fight(mob)
    same(shots(), true, 'in the next fight')
    command('ara autostart')
    play(0.5)
    same(shots(), false, 'after turning it off')
    stop_fighting()
    game.player.vitals.tp = 0
    game.items.equipment.range, game.items.equipment.range_bag = 0, 0
end)

test('AutoRA: a Corsair without a bullet on gets the best one that may be shot', function()
    become('COR', 'NIN')
    play(3)
    wear('range', 'Fomalhaut')
    game.items.equipment.ammo, game.items.equipment.ammo_bag = 0, 0
    carry(41, 'Bronze Bullet', 99) carry(42, 'Living Bullet', 99) carry(43, 'Bullet', 99)
    carry(44, 'Hauksbok Bullet') -- one of a kind
    carry(45, 'Eradicating Bullet', 99) -- only for Rangers
    fight(add_mob({id = 5004, name = 'Dummy'}))
    clear()
    command('ara start')
    play(3)
    same(game.items.equipment.ammo, 42, 'the bullet')
    check(said('Living Bullet'), 'it does not say what it puts on')
    check(ordered('/shoot'), 'it does not shoot after that')
    command('ara stop')
    play(12)
    game.items.equipment.ammo = 43
    command('ara start')
    play(3)
    same(game.items.equipment.ammo, 43, 'a bullet you had on')
    command('ara stop')
    play(0.5)
    stop_fighting()
    for i = 41, 45 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
    for _, slot in ipairs({'range', 'ammo'}) do game.items.equipment[slot], game.items.equipment[slot .. '_bag'] = 0, 0 end
end)

test('RollTracker: says the roll in chat, and which numbers are lucky', function()
    roll('Chaos Roll', 2)
    check(said('Chaos.*4.*8') or said('Chaos.*Lucky.*4'), 'it does not say which numbers are lucky: ' .. table.concat(chat, ' | '))
    clear()
    roll('Chaos Roll', 4)
    local line = check(said('Chaos'), 'nothing about the roll in chat')
    check(said('Lucky roll!') and line:find('%(Lucky!%)'), 'it does not say it is lucky: ' .. line)
end)

test('RollTracker: says the lucky numbers once for each new roll, not every other time', function()
    local function told(name, n) clear() roll(name, n) return said('Lucky #') and true or false end
    same(told('Samurai Roll', 3), true, 'a new roll')
    same(told('Samurai Roll', 5), false, 'the first Double-Up')
    same(told('Samurai Roll', 8), false, 'the second Double-Up')
    same(told('Samurai Roll', 4), true, 'the same roll again from the start')
    same(told('Chaos Roll', 3), true, 'another roll')
    clear()
    roll('Chaos Roll', 12)
    check(said('Bust!'), 'it says nothing about a bust')
    roll('Chaos Roll', 4)
end)

test('RollTracker: stops a Double-Up on a lucky roll once, then lets you', function()
    local line = '/ja "Double-Up" <me>'
    same(fire('outgoing text', line, line)[1], '', 'the first Double-Up')
    same(fire('outgoing text', line, line)[1], nil, 'the second Double-Up')
end)

test('RollTracker: other lines in chat stay as they are', function()
    same(#fire('incoming text', 'hello', 'hello', 1, 1, false), 0, 'answers to a normal line')
end)

test('Omen: keeps the goals in its box', function()
    game.zone = 292
    fire('zone change', 292, 291)
    play(1)
    for _, t in ipairs({'You have 600 seconds remaining.', '3: Vanquish 5 foes.', '3: You have vanquished 2 foes.', 'You have obtained 4 omens.'}) do fire('incoming text', t, t, 161, 161, false) end
    play(0.5)
    check(box('2') and box('5') and (box('[Oo]men') or box('Bonus')), 'the goals are not in a box')
    game.zone = 291
    fire('zone change', 291, 292)
end)

test('SellNPC: sells what is on your list when a shop opens, and nothing else', function()
    carry(1, 'Bat Wing', 12) carry(2, 'Fire Crystal', 4) carry(3, 'Bat Fang', 3, 5) -- that one is in your bazaar
    fire('incoming chunk', 0x03C, ('x'):rep(40), ('x'):rep(40), false)
    play(3)
    local asked, sold = 0, 0
    for _, p in ipairs(packets_sent) do
        if p.id == 0x084 then asked = asked + 1 elseif p.id == 0x085 then sold = sold + 1 end
    end
    same(asked, 1, 'things offered')
    same(sold, 1, 'things sold')
    check(said('12'), 'it does not say what it sold')
end)

test('SellNPC: what you take off the list is off it', function()
    local function listed(name) return read_file(windower.addon_path .. 'data/sellnpc/Tester.json'):find(name) ~= nil end
    command('sellnpc auto add fire crystal')
    play(0.5)
    same(listed('Fire Crystal'), true, 'after add')
    command('sellnpc auto remove fire crystal')
    play(0.5)
    same(listed('Fire Crystal'), false, 'after remove')
    same(listed('Bat Wing'), true, 'the other one')
end)

test('SellNPC: sells nothing with auto off', function()
    command('sellnpc auto off')
    play(0.5)
    clear()
    fire('incoming chunk', 0x03C, ('x'):rep(40), ('x'):rep(40), false)
    play(3)
    same(#packets_sent, 0, 'packets')
end)

test('dupefind: finds the same thing in two bags', function()
    for i = 1, 9 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i} end
    carry(4, 'Fire Crystal', 3)
    game.items.safe[2] = {id = id_of('items', 'Fire Crystal'), count = 5, status = 0, slot = 2}
    check(command('dupe'), '//dupe was not taken')
    play(1)
    check(said('[Ff]ire [Cc]rystal'), 'it did not find it')
end)

test('dupefind: finds furniture, also twice in the same bag', function()
    for i = 1, 9 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i} end
    game.items.safe[3] = {id = id_of('items', 'Oak Bed'), count = 1, status = 0, slot = 3}
    game.items.safe[4] = {id = id_of('items', 'Oak Bed'), count = 1, status = 0, slot = 4}
    game.items.safe[5] = {id = id_of('items', 'Bronze Bed'), count = 1, status = 0, slot = 5}
    clear()
    command('dupe')
    play(1)
    check(said('Oak Bed'), 'it did not find it')
    same(said('Bronze Bed'), nil, 'one bed')
    local function page(what)
        local found = {}
        for _, x in ipairs(require('lib/finder').ask({what = what}, require('resources')).rows) do found[x.name] = x.places[1].count end
        return found
    end
    same(page('dupes')['Oak Bed'], nil, 'furniture among the rest on the page')
    same(page('furniture')['Oak Bed'], 2, 'on the page')
    same(page('furniture')['Bronze Bed'], nil, 'one bed on the page')
    for i = 3, 5 do game.items.safe[i] = {id = 0, count = 0, status = 0, slot = i} end
end)

test('findAll: //find looks in your own bags, //findall on all your characters', function()
    for i = 1, 9 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i} end
    carry(4, 'Potion', 3)
    game.items.wardrobe6[2] = {id = id_of('items', 'Potion'), count = 2, status = 0, slot = 2}
    check(command('find potion'), '//find was not taken')
    play(1)
    check(said('Tester/inventory.*[Pp]otion.*%(3%)') and said('Tester/wardrobe6.*[Pp]otion.*%(2%)'), 'it did not find yours')
    check(said('Total: 5'), 'the total is wrong')
    same(said('Other'), nil, 'another character with //find')
    clear()
    check(command('findall potion'), '//findall was not taken')
    play(1)
    check(said('Tester/inventory') and said('Other/safe.*[Pp]otion.*%(5%)'), 'it did not find everyone\'s')
    check(said('Total: 10'), 'the total is wrong')
    clear()
    command('findall :other potion')
    play(1)
    check(said('Other/safe') and not said('Tester/'), 'it does not look at only one character')
    clear()
    command('findall !other nothing like this')
    play(1)
    check(said('no items that match'), 'it does not say there is nothing')
end)

test('findAll: saves what you have, and a search if you ask', function()
    check(read_file(windower.addon_path .. 'data/findall/Tester.lua'):find('"' .. id_of('items', 'Potion') .. '"'), 'your bags are not saved')
    ap('gearswap off') -- it reads more of these packets than is in them here
    play(0.5)
    carry(5, 'Echo Drops', 7)
    local function packet(id, n) local p = '\0\0' .. bytes(n, 2) .. ('\0'):rep(8) fire('incoming chunk', id, p, p, false, false) end
    packet(0x020, 100)
    packet(0x00E, 122)
    play(0.5)
    check(read_file(windower.addon_path .. 'data/findall/Tester.lua'):find('"' .. id_of('items', 'Echo Drops') .. '"'), 'a change in your bags is not saved')
    packet(0x00B, 130)
    command('find potion')
    play(1)
    check(said('still loading') and said('Tester/inventory'), 'while you zone it does not show what you had')
    packet(0x01D, 140)
    command('findall potion --export=mine')
    play(1)
    check(read_file(windower.addon_path .. 'data/findall/mine.csv'):find('"Tester";"inventory";"Potion";"3"'), 'the search is not saved')
end)

test('Pouches: uses them one after the other', function()
    for i = 1, 9 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i} end
    carry(1, 'Potion', 2)
    check(command('pouches potion'), '//pouches was not taken')
    play(20)
    local n = 0
    for _, t in ipairs(typed) do if t:lower():find('/item "potion"') then n = n + 1 end end
    for _, t in ipairs(sent) do if t:lower():find('/item "potion"') then n = n + 1 end end
    same(n, 2, 'times used')
end)

-- What Treasury did: 'lot_item 2', 'drop_item 3 5'. 0x0D2 tells what dropped, with its place in the pool.
local treasure = {}
for _, what in ipairs({'lot_item', 'pass_item', 'drop_item'}) do
    windower.ffxi[what] = function(...) treasure[#treasure + 1] = table.concat({what, ...}, ' ') end
end
local function falls(name)
    treasure = {}
    local p = '\210' .. ('\0'):rep(15) .. bytes(id_of('items', name), 2) .. '\0\0' .. bytes(2, 1) .. ('\0'):rep(39)
    fire('incoming chunk', 0x0D2, p, p, false, false)
end
local function find(name)
    falls(name)
    play(4)
    return table.concat(treasure, ', ')
end
local function tr(line)
    check(command('tr ' .. line), '//tr was not taken')
    play(0.5)
end

test('Treasury: passes and lots by your lists, and leaves the rest alone', function()
    for i = 1, 9 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i} end
    game.items.inventory.count = 0
    local real = windower.wc_match
    windower.wc_match = function(text, pattern) return text:lower() == pattern:lower() end
    same(find('Bat Wing'), 'pass_item 2', 'on the pass list you had')
    same(find('Potion'), '', 'on no list')
    tr('lot add potion')
    same(find('Potion'), 'lot_item 2', 'on the lot list')
    check(read_file(windower.addon_path .. 'data/treasury.xml'):find('Potion'), 'the list was not saved')
    game.items.inventory.count = 80
    same(find('Potion'), '', 'with a full bag')
    game.items.inventory.count = 0
    tr('lot remove potion')
    same(find('Potion'), '', 'off the list again')
    tr('alwayslot on')
    same(find('Potion'), 'lot_item 2', 'with alwayslot')
    same(find('Bat Wing'), 'pass_item 2', 'on the pass list, with alwayslot')
    tr('alwayslot off')
    windower.wc_match = real
end)

test('Treasury: drops only with autodrop, and never what took its place', function()
    local real = windower.wc_match
    windower.wc_match = function(text, pattern) return text:lower() == pattern:lower() end
    carry(3, 'Fire Crystal', 5)
    treasure = {}
    tr('drop add fire crystal')
    play(4)
    same(table.concat(treasure, ', '), '', 'without autodrop')
    tr('autodrop on')
    tr('drop add fire crystal')
    play(4)
    same(table.concat(treasure, ', '), 'drop_item 3 5', 'with autodrop')
    treasure = {}
    tr('drop add fire crystal')
    carry(3, 'Potion', 1)
    play(4)
    same(table.concat(treasure, ', '), '', 'after something else took its place')
    tr('autodrop off')
    windower.wc_match = real
end)

test('Treasury: does nothing more once it is off', function()
    tr('alwayslot on')
    same(find('Potion'), 'lot_item 2', 'while it is on')
    falls('Potion')
    ap('show treasury off')
    play(4)
    same(#treasure, 0, 'lots')
    same(command('tr help'), false, '//tr')
    ap('show treasury on')
    play(1)
    tr('alwayslot off')
end)

test('SpellCheck: says which spells you miss', function()
    check(command('spellcheck'), '//spellcheck was not taken')
    play(1)
    check(#chat > 0, 'it says nothing')
end)

test('a command of a tool that is off is not taken', function()
    ap('show spellcheck off')
    play(0.5)
    same(command('spellcheck'), false, '//spellcheck')
    same(command('somethingelse'), false, '//somethingelse')
end)

test('//ap <tool> works too, and //ap tools and help tell about them', function()
    ap('sellnpc off')
    play(0.5)
    same(displays.find('sellnpc').on or false, false, 'SellNPC')
    clear()
    ap('tools')
    check(said('RollTracker'), 'no list of tools')
    clear()
    ap('help tools')
    check(#chat > 0, 'no help')
end)

test('Whereisdi: //di asks the site, and a DI sighting in Unity chat is sent to it', function()
    clear()
    ap('show whereisdi off')
    play(0.5)
    ap('show whereisdi on')
    play(1)
    check(displays.find('whereisdi').on, 'Whereisdi is not on: ' .. table.concat(chat, ' | '))
    play(6) -- it signs up five seconds after it starts
    local signed
    for _, r in ipairs(web) do if r.url:find('/users$') then signed = r end end
    check(signed and not signed.body:find('Tester'), 'no sign-up, or it has your name in it')
    clear()
    di_at = 'Escha - Zi\'Tah in progress'
    check(command('di'), '//di was not taken')
    play(0.5)
    check(said("Zi'Tah"), 'it does not say where DI is: ' .. table.concat(chat, ' | '))
    check(web[#web].url:find('filter%[server%]%[_eq%]=4$'), 'it did not ask about your server')
    local before = #web
    fire('chat message', ('x'):rep(17) .. '0000002f,00000121,00000001,00000001', 'Ygnas', 33, false)
    play(0.5)
    local sent_it = web[before + 1]
    check(sent_it and sent_it.method == 'POST' and sent_it.url:find('di_location$'), 'the sighting was not sent')
    check(sent_it.body:find('0000002f000001210000000100000001') and not sent_it.body:find('Tester'), 'what it sent: ' .. tostring(sent_it.body))
    fire('chat message', 'just people talking in Unity, nothing about DI here', 'Someone', 33, false)
    play(0.5)
    same(#web, before + 1, 'requests after ordinary Unity chat')
end)

test('Whereisdi: //di chat says it once each time it moves', function()
    local function minute() fire('time change', 25, 24) play(0.5) end
    clear()
    minute()
    check(not said('Domain Invasion:'), 'it is off at first')
    command('di chat')
    di_at = 'Reisenjima in progress'
    minute()
    check(said('Domain Invasion: Reisenjima'), 'not said: ' .. table.concat(chat, ' | '))
    clear()
    minute()
    check(not said('Domain Invasion:'), 'said again')
    di_at = "Escha - Ru'Aun in progress"
    minute()
    check(said("Domain Invasion: Escha %- Ru'Aun"), 'the new place is not said')
    command('di chat')
    clear()
    di_at = 'Reisenjima in progress'
    minute()
    check(not said('Domain Invasion:'), 'said while it is off')
end)

test('Whereisdi: a site that never answers does not hold up the game, and is given up', function()
    local there = di_at
    di_at = nil
    clear()
    local before = #web
    command('di')
    same(#web, before, 'requests made on the spot')
    play(5)
    same(#web, before + 1, 'requests while it waits')
    check(not said('Unable'), 'it gives up too soon')
    fire('time change', 25, 24)
    play(12)
    same(#web, before + 1, 'the minute check does not pile up')
    check(said('Unable to contact'), 'it does not say so: ' .. table.concat(chat, ' | '))
    di_at = there
    command('di')
    play(1)
    check(said(there), 'it does not work again after that')
end)

test('Whereisdi: //di send stops the sending', function()
    command('di send')
    play(0.5)
    local before = #web
    fire('chat message', ('x'):rep(17) .. '0000002f,00000121,00000001,00000001', 'Ygnas', 33, false)
    play(0.5)
    same(#web, before, 'requests with sending off')
    command('di send')
    play(0.5)
end)

-- What the game does when you get an ailment, or lose them all.
local function ailment(id) game.player.buffs = {id} fire('gain buff', id) end
local word = require('lib/asking').word
local function typed_has(text) for _, t in ipairs(typed) do if t:find(text, 1, true) then return true end end return false end
-- {spell} {please}: why, the way it goes to the game
local function polite(spell, why) return '/p ' .. word(spell) .. ' ' .. word(4618) .. ': ' .. why end
local function said_p(pattern) for _, t in ipairs(typed) do if t:find('^/p ' .. pattern) then return true end end return false end
local function job_of(id, main, sub) -- packet 0x0DD, by job number: 3 = WHM, 5 = RDM, 1 = WAR
    fire('incoming chunk', 0x0DD, bytes(0xDD, 4) .. bytes(id, 4) .. ('\0'):rep(0x22 - 8) .. bytes(main, 1) .. bytes(99, 1) .. bytes(sub, 1) .. bytes(49, 1), '', false)
end

test('Ailments in party chat: only with players to read it, once in a while, and only those on the list', function()
    ap('callout on')
    clear()
    ailment(2) -- sleep, with nobody but you
    play(6)
    check(not said_p(''), 'it said it with nobody to read it')
    add_friend('p1', 7001, 'Pal')
    ailment(2)
    play(4)
    check(not said_p(''), 'it did not give them time to help first')
    play(2)
    check(typed_has(polite(6951, word(2142))), 'it did not say you are asleep')
    clear()
    ailment(19) -- sleep again, the other kind
    play(6)
    check(not said_p(''), 'it said it again right away')
    play(31)
    ailment(19)
    play(6)
    check(typed_has(polite(6951, word(2142))), 'it did not say it again after a while')
    clear()
    ailment(6) -- silence, and somebody helps in time
    play(3)
    game.player.buffs = {}
    play(4)
    check(not said_p(''), 'it asked for help that had come already')
    ailment(15)
    play(0.5) check(typed_has(polite(7013, 'Doomed!')), 'doom has to be said right away')
    clear() ailment(14) play(4) check(not said_p(''), 'charm gets its 5 seconds')
    play(2) check(typed_has(polite(7012, word(2146))), 'it did not say charm')
    clear() ailment(28) play(6) check(typed_has('/p One moment ' .. word(4618) .. ': Terror'), 'terror')
    clear() ailment(16) play(6) check(typed_has('/p One moment ' .. word(4618) .. ': Amnesia, no ' .. word(2080)), 'amnesia')
    clear()
    ailment(4) -- paralysis is not on the list at first
    play(6)
    check(not said_p(''), 'it said paralysis, which is not on the list')
    ap('callout add paralysis')
    ailment(4)
    play(6)
    check(typed_has(polite(6949, word(2144))), 'it did not say paralysis once added')
    ap('callout off')
    play(31)
    clear()
    ailment(2)
    play(6)
    check(not said_p(''), 'it still says things when switched off')
    ap('callout reset')
end)

test('Ailments in party chat: asks for Erase, if somebody there can do it', function()
    add_friend('p1', 7001, 'Pal')
    ap('callout on') ap('callout add erase')
    job_of(7001, 1, 1)
    clear()
    ailment(13)
    play(6)
    check(not said_p(''), 'a warrior can not Erase')
    job_of(7001, 1, 3)
    ailment(13)
    play(4)
    check(not said_p(''), 'it did not wait')
    play(2)
    check(typed_has(polite(7024, word(6918))), 'it did not ask')
    play(31) clear() ailment(136) play(6) check(typed_has(polite(7024, word(2194) .. ' ' .. word(3592))), 'STR Down')
    play(31) clear() ailment(137) play(6) check(typed_has(polite(7024, 'DEX ' .. word(3592))), 'DEX Down')
    ap('callout off') ap('callout reset')
end)


test('Ailments in party chat: thanks the player whose Erase took something off you', function()
    add_friend('p1', 7001, 'Pal') job_of(7001, 3, 5)
    local function erased(message, on) end_cast(7001, 'Erase', on or game.player.id, message or 341, 13) play(3) end
    local line = '/p ' .. word(268) .. ' Pal'
    ap('callout on') play(31) clear() erased() check(not typed_has(line), 'before it is on the list')
    ap('callout add thanks') clear() erased() check(typed_has(line), 'no thank you')
    clear() erased() check(not typed_has(line), 'again right away')
    play(31) clear() erased(75) check(not typed_has(line), 'one that did nothing')
    erased(341, 7001) check(not typed_has(line), 'one on somebody else')
    end_cast(7001, 'Protect', game.player.id, 230, 40) play(3) check(not typed_has(line), 'another spell')
    ap('posts off') erased() check(not typed_has(line), 'with all posts off')
    ap('posts on') erased() check(typed_has(line), 'on again')
    play(31) clear() game.party.p1.mob.is_npc = true erased() check(not typed_has(line), 'a trust can not read it')
    game.party.p1.mob.is_npc = false
    ap('callout off') ap('callout reset') ap('buff ask off')
end)

test('Ailments in party chat: asks for Stun when the enemy starts a move you picked', function()
    local mob = add_mob({id = 17000957, name = 'Test Ghost Crab', far = 3})
    local other = add_mob({id = 17000958, name = 'Other Crab', far = 6})
    local function begins(who, move, param) act(who.id, 7, param or 24931, game.player.id, {message = 43, param = id_of('monster_abilities', move)}) play(0.3) end
    local function asked(move) return typed_has('/p ' .. word(7003) .. ' ' .. word(4618) .. ' Test Ghost Crab: ' .. move) end
    add_friend('p1', 7001, 'Pal') job_of(7001, 4, 3)
    fight(mob) ap('callout on') clear()
    begins(mob, 'Big Scissors') check(not said_p(''), 'it asked for a move you did not pick')
    ap('callout stun add nonsense') check(said('No enemy move called nonsense'), 'a move that is not there')
    ap('callout stun add big scissors') check(said('Asks for Stun on: Big Scissors'), 'it does not say what is on the list')
    begins(mob, 'Bubble Shower') begins(other, 'Big Scissors') check(not said_p(''), 'another move, or another enemy')
    begins(mob, 'Big Scissors', 28787) check(not said_p(''), 'one that was stopped')
    begins(mob, 'Big Scissors') check(asked('Big Scissors'), 'it did not ask right away')
    clear() begins(mob, 'Big Scissors') check(not said_p(''), 'it asked again right away')
    play(31) job_of(7001, 1, 1) begins(mob, 'Big Scissors') check(not said_p(''), 'nobody there can stun')
    job_of(7001, 3, 4) begins(mob, 'Big Scissors') check(asked('Big Scissors'), 'not the time after that, with Black Mage as support job')
    play(31) clear() ap('callout stun remove big scissors') begins(mob, 'Big Scissors') check(not said_p(''), 'it still asks for one you took off')
    ap('callout off') ap('callout stun add big scissors') play(31) clear() begins(mob, 'Big Scissors') check(not said_p(''), 'it asks while it is off')
    stop_fighting() ap('callout stun remove big scissors')
end)

test('Ailments in party chat: says it when your own weaponskill stunned a move you picked', function()
    local mob = add_mob({id = 17000959, name = 'Test Ghost Crab', far = 3})
    local function move(name, param) act(mob.id, 7, param or 24931, game.player.id, {message = param and 0 or 43, param = id_of('monster_abilities', name)}) play(0.3) end
    local function told() return typed_has('/p Used ' .. word(8496) .. ' on Test Ghost Crab: ' .. word(7003) .. ' Big Scissors') end
    add_friend('p1', 7001, 'Pal') job_of(7001, 1, 1)
    fight(mob) ap('callout on') ap('callout stun add big scissors') play(1) clear()
    move('Big Scissors') end_ws(game.player.id, 'Smash Axe', mob.id) play(0.3) check(not said_p(''), 'before it was stopped')
    move('Big Scissors', 28787) check(told(), 'it did not say so')
    play(31) clear() move('Big Scissors') move('Big Scissors', 28787) check(not said_p(''), 'somebody else stopped it')
    move('Bubble Shower') end_ws(game.player.id, 'Smash Axe', mob.id) move('Bubble Shower', 28787) check(not said_p(''), 'a move you did not pick')
    move('Big Scissors') end_ws(game.player.id, 'Upheaval', mob.id) move('Big Scissors', 28787) check(not said_p(''), 'a weaponskill that can not stun')
    stop_fighting() ap('callout stun remove big scissors') ap('callout off')
end)

test('posts off holds back everything in party chat, and posts on switches it all on', function()
    add_friend('p1', 7001, 'Pal') ap('posts on') play(1)
    check(said('posts ON'), 'it does not say so') clear()
    ailment(15) play(6) check(typed_has(polite(7013, 'Doomed!')), 'on')
    clear() ap('callout list') for _, what in ipairs({'dispel', 'erase', 'sleep'}) do check(said(what), what .. ' is not on the list') end
    clear() ap('buff list') ap('posts') check(said('Dispel and Stun ON, asking for buffs on this job ON'), 'how it is')
    ap('posts off') play(31) clear() ailment(15) play(6) check(not said_p(''), 'off')
    ap('callout on') check(said('all party posts are off'), 'it does not say why it stays quiet')
    ailment(7) ap('posts on') play(6) check(not typed_has(word(2149)), 'one from while it was off')
    ap('posts maybe') check(said('on or off'), 'another word')
    ap('callout off') ap('callout reset') ap('buff ask off')
end)

test('Party chat log: your own lines in party chat, and which of them AutoPilot posted', function()
    local log = require('lib/saylog')
    local function file() local f = io.open(log.path(), 'rb') local t = f and f:read('*a') or '' if f then f:close() end return t end
    local function speak(mode, text) fire('outgoing chunk', 0x0B5, '\0\0\0\0' .. string.char(mode, 0) .. text .. '\0\0', '', false) end
    os.remove(log.path())
    speak(4, 'before it is on') same(file(), '', 'it is off at first')
    ap('chatlog on')
    speak(0, 'in say') speak(4, 'hello ' .. word(6917) .. ' please')
    check(file():find('\tyou\thello {Haste} please\n', 1, true), file()) check(not file():find('in say', 1, true), 'only party chat')
    add_friend('p1', 7001, 'Pal') ap('posts on') play(31) clear() ailment(15) play(0.5)
    local post for _, t in ipairs(typed) do post = post or t:match('^/p (.*)$') end
    speak(4, post) check(file():find('\tAutoPilot\t{Cursna} {please}: Doomed!\n', 1, true), file())
    speak(4, post) check(file():find('\tyou\t{Cursna} {please}: Doomed!\n', 1, true), 'the same one, typed by you')
    local was = file() ap('chatlog off') speak(4, 'after') same(file(), was, 'off again')
    ap('callout off') ap('callout reset') ap('buff ask off') os.remove(log.path())
end)

test('Ailments in party chat: asks for Dispel when a buff stays on the enemy you fight', function()
    local mob = add_mob({id = 17000955, name = 'Test Ghost Crab', far = 3})
    local other = add_mob({id = 17000956, name = 'Other Crab', far = 6})
    local function uses(who, move, buff, seconds) act(who.id, 11, id_of('monster_abilities', move), who.id, {message = 186, param = buff}) play(seconds or 6) end
    add_friend('p1', 7001, 'Pal')
    job_of(7001, 5, 3)
    fight(mob)
    ap('callout on')
    clear()
    uses(mob, 'Metallic Body', 37)
    check(not said_p(''), 'it asked before it was put on the list')
    ap('callout add dispel')
    uses(mob, 'Metallic Body', 37, 0.5)
    check(typed_has('/p ' .. word(7023) .. ' ' .. word(4618) .. ' Test Ghost Crab used ' .. word(9731) .. ': ' .. word(6954)), 'it did not ask right away')
    clear()
    uses(mob, 'Metallic Body', 37)
    check(not said_p(''), 'it asked again right away')
    uses(other, 'Scissor Guard', 93)
    check(not said_p(''), 'it asked for an enemy you are not fighting')
    uses(mob, 'Scissor Guard', 93)
    check(typed_has(' Test Ghost Crab used Scissor Guard: ' .. word(8218)), 'another buff has to wait for the first')
    play(31) clear() act(mob.id, 4, id_of('spells', 'Stoneskin'), mob.id, {message = 230, param = 37}) play(0.5)
    check(typed_has(word(4618) .. ' Test Ghost Crab used ' .. word(6954)) and not typed_has(word(6954) .. ':'), 'a spell with the name of its buff')
    play(31)
    clear()
    job_of(7001, 1, 1)
    uses(mob, 'Scissor Guard', 93)
    check(not said_p(''), 'nobody there can Dispel')
    job_of(7001, 5, 3)
    mob.hpp = 5
    uses(mob, 'Metallic Body', 37)
    check(not said_p(''), 'it asked for one that is nearly dead')
    stop_fighting()
    ap('callout off') ap('callout reset')
end)
