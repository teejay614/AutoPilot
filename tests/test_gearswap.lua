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

test('with the Shneddick Ring your feet stay in their damage taken gear when you run', function()
    ap('gearswap off')
    play(1)
    local function put(bag, at, name) game.items[bag][at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
    put('wardrobe6', 5, 'Geo. Sandals +4')
    put('wardrobe6', 6, 'Azimuth Gaiters +2')
    local at -- what is on your feet (8): its place in the bag. Nothing is sent when it is on already
    local function runs_in()
        become('GEO', 'NIN')
        clear()
        ap('gearswap on')
        play(8)
        for _ = 1, 6 do
            game.mobs[ME].x = game.mobs[ME].x + 0.6
            play(0.1)
        end
        for _, p in ipairs(packets_sent) do
            if p.id == 0x050 and p.data:byte(6) == 8 then at = p.data:byte(5) end
            if p.id == 0x051 then for k = 9, #p.data - 3, 4 do if p.data:byte(k) > 0 and p.data:byte(k + 1) == 8 then at = p.data:byte(k) end end end
        end
        ap('gearswap off')
        play(1)
        return at
    end
    same(runs_in(), 5, 'without the ring it runs in the sandals')
    put('wardrobe6', 4, 'Shneddick Ring')
    local with = runs_in()
    for at = 4, 6 do game.items.wardrobe6[at] = {id = 0, count = 0, status = 0, slot = at, bazaar = 0} end
    same(with, 6, 'with the ring')
end)

test('the Shneddick Ring is on while you do not fight, on every job, and your own ring goes on when you do', function()
    ap('gearswap off')
    play(1)
    local function put(bag, at, name) game.items[bag][at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
    put('wardrobe6', 4, 'Shneddick Ring')
    local put_on, hand = {}, 14 -- what is on that hand (14 is right, 13 is left): its place in the bag, and the bag
    local function look()
        for _, p in ipairs(packets_sent) do
            if p.id == 0x050 and p.data:byte(6) == hand then put_on = {p.data:byte(5), p.data:byte(7)} end
            if p.id == 0x051 then
                for k = 9, #p.data - 3, 4 do
                    if p.data:byte(k) > 0 and p.data:byte(k + 1) == hand then put_on = {p.data:byte(k), p.data:byte(k + 2)} end
                end
            end
        end
        clear()
        return put_on[1] == 4 and put_on[2] == 14
    end
    for _, job in ipairs({'WAR', 'MNK', 'WHM', 'BLM', 'RDM', 'THF', 'PLD', 'DRK', 'BST', 'BRD', 'RNG', 'SAM', 'NIN', 'DRG', 'SMN', 'BLU', 'COR', 'PUP', 'DNC', 'SCH',
        'GEO', 'RUN'}) do
        become(job, job == 'NIN' and 'WAR' or 'NIN')
        put_on, hand = {}, (job == 'NIN' or job == 'PUP') and 13 or 14
        clear()
        ap('gearswap on')
        play(8)
        check(look(), job .. ' stands without the Shneddick Ring')
        for _ = 1, 6 do
            game.mobs[ME].x = game.mobs[ME].x + 0.6
            play(0.1)
        end
        check(look(), job .. ' takes it off that hand to run')
        ap('gearswap off')
        play(1)
    end
    put('wardrobe', 7, "Lehko's Ring") -- what the Warrior's DT set fights in
    put('wardrobe', 8, 'Moonlight Ring')
    put_on, hand = {}, 14
    become('WAR', 'SAM')
    ap('gearswap on')
    play(8)
    check(look(), 'it is not on before the fight')
    local function status(new, old)
        game.player.status, game.mobs[ME].status = new, new
        fire('status change', new, old)
        play(1)
    end
    status(1, 0)
    check(not look(), 'it stays on in a fight')
    status(0, 1)
    check(look(), 'it does not come back after the fight')
    status(1, 0)
    check(not look(), 'it stays on in the second fight')
    clear()
    command('gs c kite')
    play(1)
    check(look(), 'kiting in a fight does not put it on')
    status(0, 1)
    status(1, 0)
    check(look(), 'kiting stops at the next fight')
    command('gs c kite off')
    play(1)
    check(not look(), 'your fighting ring does not come back after kiting')
    command('gs c kite on')
    play(1)
    check(look(), 'kiting does not go on again')
    command('gs c auto')
    play(1)
    check(not look(), 'automatic does not stop kiting')
    status(0, 1)
end)

test('kiting wears your DT gear, also in another gear mode', function()
    local function body() -- where the last body piece came from
        for i = #packets_sent, 1, -1 do
            local p = packets_sent[i]
            if p.id == 0x050 and p.data:byte(6) == 5 then return p.data:byte(5) end
            if p.id == 0x051 then
                for at = 9, #p.data - 3, 4 do if p.data:byte(at) > 0 and p.data:byte(at + 1) == 5 then return p.data:byte(at) end end
            end
        end
    end
    ap('gearswap off')
    play(1)
    carry(60, "Sakpata's Plate") carry(61, 'Hjarrandi Breast.')
    become('WAR', 'SAM')
    ap('gearswap on')
    play(8)
    command('gs c gear TP')
    game.player.status, game.mobs[ME].status = 1, 1
    fire('status change', 1, 0)
    play(1)
    same(body(), 61, 'the body you fight in')
    clear()
    command('gs c kite')
    play(1)
    same(body(), 60, 'the body you kite in')
    command('gs c kite')
    play(1)
    same(body(), 61, 'the body after kiting')
    game.player.status, game.mobs[ME].status = 0, 0
    fire('status change', 0, 1)
    ap('gearswap off')
    play(1)
end)

test('a Warp Ring you put on by hand comes off by itself after a minute, and right after you warp', function()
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
    become('WHM', 'SCH')
    game.items.wardrobe6[4] = {id = 0, count = 0, status = 0, slot = 4, bazaar = 0} -- no Shneddick Ring, so its idle ring is on
    game.items.wardrobe2[7] = {id = id_of('items', 'Vengeful Ring'), count = 1, status = 0, slot = 7, bazaar = 0}
    carry(80, 'Warp Ring')
    ap('gearswap on')
    play(6)
    local function put_on_warp_ring()
        clear()
        server_says(7, 10) -- the ring it put on before
        server_says(80, 0) -- you put it on by hand, and stand still
        play(0.5)
        check(said('Leaving Warp Ring on'), 'it does not notice the ring')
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

-- A game that answers: what is on your left hand, and it hears nothing while you change zones.
local function left_hand(own_at, bag)
    local hand = {deaf = false, on = own_at}
    local heard = #packets_sent
    function hand.says(at)
        hand.on = at
        game.items.equipment.left_ring, game.items.equipment.left_ring_bag = at, bag
        local packet = string.char(0x50, 4, 0, 0, at, 13, bag, 0)
        fire('incoming chunk', 0x050, packet, packet, false, false)
    end
    function hand.play(seconds) -- time goes by, and it answers what GearSwap sends
        for _ = 1, seconds * 10 do
            play(0.1)
            if heard > #packets_sent then heard = 0 end -- after clear()
            for i = heard + 1, #packets_sent do
                local p, at = packets_sent[i]
                if p.id == 0x050 and p.data:byte(6) == 13 then at = p.data:byte(5) end
                if p.id == 0x051 then
                    for k = 9, 9 + 4 * (p.data:byte(5) - 1), 4 do if p.data:byte(k + 1) == 13 then at = p.data:byte(k) end end
                end
                if at and not hand.deaf then hand.says(at) end
            end
            heard = #packets_sent
        end
    end
    return hand
end

local function ready_to_warp()
    ap('gearswap off')
    play(1)
    become('WAR', 'DRG')
    game.items.inventory[80] = {id = 0, count = 0, status = 0, slot = 80, bazaar = 0} -- the ring of the test before this
    local bag = game.items.wardrobe6
    for at, name in pairs({[20] = 'Warp Ring', [21] = 'Moonlight Ring', [22] = 'Vengeful Ring', [23] = 'Dim. Ring (Holla)'}) do
        bag[at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0}
    end
    ap('gearswap on')
    local hand = left_hand(21, 14)
    hand.play(6)
    hand.says(21)
    hand.play(1)
    return hand
end

test('//gs c warp: your own ring comes back, also when the game misses it while you warp', function()
    local hand = ready_to_warp()
    command('gs c warp')
    hand.play(2)
    same(hand.on, 20, 'the ring when you ask to warp')
    hand.play(10)
    same(hand.on, 20, 'the ring while you use it')
    hand.deaf = true -- the ring is used, and you are on your way
    hand.play(12)
    fire('zone change', 1, 2)
    hand.play(8)
    hand.deaf = false
    hand.says(20) -- there, the game tells what you wear
    hand.play(15)
    same(hand.on, 21, 'your own ring after the warp')
end)

test('//gs c warp with Auto on: the ring stays on until it is used, once, however often you press it, and nothing else is done', function()
    local hand = ready_to_warp()
    ap('on')
    for _ = 1, 3 do
        command('gs c warp')
        hand.play(1)
    end
    same(hand.on, 20, 'the ring when you ask to warp')
    hand.play(5)
    same(did('Warp Ring'), nil, 'used before it is ready')
    check(wait_for('Warp Ring', 6), 'it is not used')
    local uses = 0
    for _, line in ipairs(typed) do if line == '/item "Warp Ring" <me>' then uses = uses + 1 end end
    same(uses, 1, 'times it is used')
    local item = id_of('items', 'Warp Ring')
    act(ME, 9, 24931, ME, {message = 28, param = item})
    hand.play(7)
    same(hand.on, 20, 'the ring while you use it')
    act(ME, 5, item, ME, {message = 0})
    hand.play(8)
    same(hand.on, 21, 'your own ring once it is used')
    ap('off')
end)

test('//gs c warp and then //gs c holla: the second ring is put on, and used', function()
    local hand = ready_to_warp()
    ap('on')
    command('gs c warp')
    hand.play(2)
    same(hand.on, 20, 'the first ring')
    command('gs c holla')
    hand.play(3)
    same(hand.on, 23, 'the second ring')
    check(wait_for('Dim. Ring', 12), 'it is not used')
    same(did('Warp Ring'), nil, 'the first one is used')
    local item = id_of('items', 'Dim. Ring (Holla)')
    act(ME, 9, 24931, ME, {message = 28, param = item})
    hand.play(3)
    act(ME, 5, item, ME, {message = 0})
    hand.play(8)
    same(hand.on, 21, 'your own ring once it is used')
    ap('off')
end)

test('a ring you use by hand stays on for as long as AutoPilot waits for it, also after its minute', function()
    local hand = ready_to_warp()
    hand.says(20)
    hand.play(50) -- 55 seconds: the pretend clock takes steps of 0.11
    ap('on')
    windower.chat.input('/ma "Cure" <me>') -- it is on something of its own
    same(press('/item "Warp Ring" <me>'), nil, 'the ring while it is busy')
    hand.play(3)
    act(ME, 9, 24931, ME, {message = 28, param = id_of('items', 'Warp Ring')})
    hand.play(6)
    same(hand.on, 20, 'the ring after its minute, while you use it')
    act(ME, 5, id_of('items', 'Warp Ring'), ME, {message = 0})
    hand.play(8)
    same(hand.on, 21, 'your own ring after that')
    ap('off')
end)

test('a Warp Ring put on by hand comes off, also when the game misses it while you change zones', function()
    local hand = ready_to_warp()
    hand.says(20)
    hand.play(20)
    same(hand.on, 20, 'the ring within the minute')
    fire('zone change', 1, 2)
    hand.deaf = true
    hand.play(8)
    hand.deaf = false
    hand.says(20)
    hand.play(15)
    same(hand.on, 21, 'your own ring after the warp')
    clear()
    hand.play(60)
    local again = 0
    for _, p in ipairs(packets_sent) do if p.id == 0x050 and p.data:byte(6) == 13 then again = again + 1 end end
    same(again, 0, 'times it puts your ring on again after that')
    hand.says(20) -- and you put it on once more
    hand.play(50)
    same(hand.on, 20, 'the ring you put on again, within its minute')
    hand.play(20)
    same(hand.on, 21, 'your own ring after that minute')
end)

test('your fishing rod and lure stay on until you fight, on any job', function()
    local function place(slot) -- where the last thing put in this slot came from: 0 is nothing
        for i = #packets_sent, 1, -1 do
            local p = packets_sent[i]
            if p.id == 0x050 and p.data:byte(6) == slot then return p.data:byte(5) end
            if p.id == 0x051 then -- many pieces at once
                for at = 9, 9 + 4 * (p.data:byte(5) - 1), 4 do
                    if p.data:byte(at + 1) == slot then return p.data:byte(at) end
                end
            end
        end
    end
    local function server_says(slot, at)
        game.items.equipment[slot == 2 and 'range' or 'ammo'], game.items.equipment[(slot == 2 and 'range' or 'ammo') .. '_bag'] = at, 0
        local packet = string.char(0x50, 4, 0, 0, at, slot, 0, 0)
        fire('incoming chunk', 0x050, packet, packet, false, false)
    end
    ap('gearswap off')
    play(1)
    become('WAR', 'SAM')
    carry(70, "Lu Shang's F. Rod") carry(71, 'Minnow') carry(72, 'Halcyon Rod') carry(73, 'Crepuscular Pebble') carry(74, 'Lu Sh. F. Rod +1')
    ap('gearswap on')
    play(6)

    clear()
    command('gs c fish')
    play(1)
    same(place(2), 74, 'the best rod')
    command('gs c rod halcyon')
    check(said('every job: Halcyon Rod'), 'it does not take part of a name')
    command('gs c rod something')
    check(said('no fishing rod called something'), 'it takes any name')

    server_says(2, 74) server_says(3, 71)
    clear()
    command('gs c update auto')
    play(1)
    check(said('Leaving Lu Sh. F. Rod'), 'it does not say so')
    same(place(2), nil, 'the rod while you stand there')
    same(place(3), nil, 'the lure while you stand there')

    clear()
    command('gs c fish')
    play(1)
    same(place(2), 0, 'the rod when you ask')
    check(place(3) and place(3) ~= 71, 'the lure stays on')

    server_says(2, 0) server_says(3, 0)
    play(4)
    clear()
    command('gs c fish')
    play(1)
    same(place(2), 72, 'the rod you picked')

    server_says(2, 72) server_says(3, 71)
    game.player.status, game.mobs[ME].status = 1, 1
    fire('status change', 1, 0)
    play(1)
    clear()
    command('gs c fish') -- in a fight this only takes it off
    play(1)
    same(place(2), 0, 'the rod in a fight')
    server_says(2, 0) server_says(3, 0)
    clear()
    command('gs c fish')
    play(1)
    check(said('Finish the fight first'), 'it goes on in a fight')
    stop_fighting()
    fire('status change', 0, 1)
    command('gs c rod best')
    for at = 70, 74 do game.items.inventory[at] = nil end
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

test('your lockstyle set goes on when the job file loads, and again when only your support job changes', function()
    ap('gearswap off')
    play(1)
    become('WAR', 'SAM')
    ap('gearswap on')
    play(12)
    check(ordered('input /lockstyleset 1$'), 'not when it loads')
    clear()
    local p = game.player
    p.sub_job, p.sub_job_id = 'NIN', 13
    local packet = string.char(0x61, 0x38, 0, 0) .. ('\0'):rep(8) .. string.char(p.main_job_id, 99, 13, 49) .. ('\0'):rep(96)
    fire('incoming chunk', 0x061, packet, packet, false, false)
    play(3)
    check(not ordered('lockstyleset'), 'too early: the game refuses it')
    play(4)
    check(ordered('input /lockstyleset 1$'), 'not after the support job')
    if #errors > 0 then error(errors[1]) end
end)

test('the weapon mode follows your support job, and one you pick yourself stays until you change it', function()
    local function support(job, id, level) -- as the game tells it, in the character packet
        local p = game.player
        p.sub_job, p.sub_job_id = job, id
        clear()
        local packet = string.char(0x61, 0x38, 0, 0) .. ('\0'):rep(8) .. string.char(p.main_job_id, 99, id, level) .. ('\0'):rep(96)
        fire('incoming chunk', 0x061, packet, packet, false, false)
        play(3)
    end
    ap('gearswap off')
    play(1)
    become('WAR', 'DRG')
    ap('gearswap on')
    play(6)
    check(ordered('ap gs DT,Naegling$'), 'Dragoon does not start on Naegling')
    support('SAM', 12, 49)
    check(ordered('ap gs DT,Chango$'), 'Samurai does not go back to the weapon of the job file')
    support('DRG', 14, 49)
    check(ordered('ap gs DT,Naegling$'), 'not Naegling after a change to Dragoon')
    local function shown() local g = require('lib/gearswap').look() return g.weapon .. ' ' .. tostring(g.kind) end
    same(shown(), 'Naegling Sword', 'the weapon for the Gear card')
    for name, both in pairs({["Ikenga's Axe"] = "Ikenga's Axe Axe", Chango = 'Chango GAXE', ["Agwu's Claymore"] = "Agwu's Claymore GSWORD", Drepanum = 'Drepanum Scythe', ['Kaja Staff'] = 'Kaja Staff Staff',
        Karambit = 'Karambit H2H', ['Ternion Dagger'] = 'Ternion Dagger +1 Dagger', Dolichenus = 'Dolichenus Axe', ['Shining One'] = 'Shining One Polearm', Unlocked = 'Unlocked nil'}) do
        command('gs c weapon ' .. name)
        play(1)
        same(shown(), both, 'the weapon of ' .. name)
    end
    command('gs c weapon Loxotic Mace')
    play(1)
    check(ordered('ap gs DT,Loxotic Mace$'), 'you can not pick another')
    support('NONE', 0, 0)
    check(not ordered('ap gs DT,'), 'a place without support jobs changes your weapon')
    support('DRG', 14, 49)
    check(not ordered('ap gs DT,'), 'the same support job back again changes your weapon')
    support('SAM', 12, 49)
    check(ordered('ap gs DT,Chango$'), 'your own pick stays on with another support job')
    if #errors > 0 then error(errors[1]) end
end)

test('the line about your gear, on the Logs page and not in chat: nothing for an empty set, and "set JA.Berserk <me>" for the one named after it', function()
    ap('gearswap off')
    play(1)
    become('WAR', 'SAM')
    game.abilities = ids_of('job_abilities', {'Berserk', 'Retaliation'})
    ap('gearswap on')
    play(6)
    local function use(name) -- with your id, as the game sends it after <me>
        clear()
        local line = '/ja "' .. name .. '" ' .. ME
        fire('outgoing text', line, line)
        play(1)
    end
    use('Retaliation') -- sets.JA["Retaliation"] = {}
    check(not said('JA.Retaliation'), 'it tells an empty set')
    use('Berserk')
    check(not said('JA%.Berserk'), 'it is in chat, though you did not ask for that')
    local logged = false
    for _, l in ipairs(require('lib/logbook').page('{}').lines) do logged = logged or l.kind == 'gear' and l.text == 'set JA.Berserk <me>' end
    check(logged, 'not "set JA.Berserk <me>" on the Logs page')
    command('gs c info')
    play(1)
    use('Berserk')
    check(said('set JA%.Berserk <me>'), 'not in chat after //gs c info')
    command('gs c info')
    play(1)
    if #errors > 0 then error(errors[1]) end
end)

test('Warrior: Berserk and Blood Rage are used in the gear that makes them last longer', function()
    ap('gearswap off')
    play(1)
    become('WAR', 'SAM')
    game.abilities = ids_of('job_abilities', {'Berserk', 'Blood Rage'})
    local old = game.items.wardrobe3
    game.items.wardrobe3 = {}
    for at, name in ipairs({'Pumm. Lorica +4', 'Agoge Calligae +3', 'Boii Lorica +2'}) do
        game.items.wardrobe3[at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0}
    end
    ap('gearswap on')
    play(6)
    local function put_on(name) -- what goes on before the ability is sent: {[slot] = place in the wardrobe}
        play(3)
        clear()
        local line, on = '/ja "' .. name .. '" ' .. ME, {}
        fire('outgoing text', line, line, false)
        play(1)
        for _, p in ipairs(packets_sent) do
            if p.id == 0x01A then return on end
            if p.id == 0x050 then on[p.data:byte(6)] = p.data:byte(5) end
            if p.id == 0x051 then for at = 9, 9 + 4 * (p.data:byte(5) - 1), 4 do on[p.data:byte(at + 1)] = p.data:byte(at) end end
        end
        error(name .. ' was not sent')
    end
    local berserk = put_on('Berserk')
    same(berserk[5], 1, 'the body for Berserk')
    same(berserk[8], 2, 'the feet for Berserk')
    same(put_on('Blood Rage')[5], 3, 'the body for Blood Rage')
    local sets = require('lib/gearswap').sets()
    local cape, strong = sets.JA.Berserk.back, sets.WS.back -- the pretend game has no augments, so only its name and augments
    check(cape, 'no cape for Berserk')
    same(cape.name .. ' ' .. table.concat(cape.augments, ', ') .. ' ' .. cape.bag,
        strong.name .. ' ' .. table.concat(strong.augments, ', ') .. ' ' .. strong.bag, 'the cape for Berserk')
    game.items.wardrobe3 = old
    if #errors > 0 then error(errors[1]) end
end)

test('a Jump is a hit, so it is done in your fighting gear, on every job without a set of its own for it', function()
    local function told(job, support, name, status)
        ap('gearswap off')
        play(1)
        become(job, support)
        game.abilities = ids_of('job_abilities', {name})
        game.player.status, game.mobs[ME].status = status, status
        ap('gearswap on')
        play(6)
        local page = require('lib/logbook')
        page.page('{"clear": true}')
        local line = '/ja "' .. name .. '" ' .. ME
        fire('outgoing text', line, line)
        play(1)
        for _, l in ipairs(page.page('{}').lines) do if l.kind == 'gear' then return l.text end end
    end
    local function mode(job) return read_file(windower.addon_path .. 'gearswap/data/' .. job .. '.lua'):match("\n%s*state%.OffenseMode:set%('(%w+)'") or 'TP' end
    for _, status in ipairs({0, 1}) do -- the first hit from a distance, and in the fight
        same(told('WAR', 'DRG', 'Jump', status), 'set OffenseMode.' .. mode('WAR') .. ' <me> (Jump)', 'Warrior')
        same(told('SAM', 'DRG', 'High Jump', status), 'set OffenseMode.' .. mode('SAM') .. ' <me> (High Jump)', 'Samurai')
        same(told('DRG', 'SAM', 'Jump', status), 'set JA.Jump <me>', 'Dragoon')
    end
    same(told('WAR', 'DRG', 'Super Jump', 1), nil, 'Super Jump does no damage')
    game.player.status, game.mobs[ME].status = 0, 0
    if #errors > 0 then error(errors[1]) end
end)

test('Corsair: Damage 1 holds both weak daggers, in every job mode', function()
    ap('gearswap off')
    play(1)
    for at, name in pairs({[31] = 'Qutrub Knife', [32] = 'Ethereal Dagger', [33] = "Gleti's Knife", [34] = 'Naegling'}) do carry(at, name) end
    become('COR', 'NIN')
    local real = windower.ffxi.get_abilities
    windower.ffxi.get_abilities = function() local all = real() all.job_traits = {18} return all end -- Dual Wield
    local function place(slot) -- where the last thing put in this hand came from
        for i = #packets_sent, 1, -1 do
            local p = packets_sent[i]
            if p.id == 0x050 and p.data:byte(6) == slot then return p.data:byte(5) end
            if p.id == 0x051 then
                for at = 9, 9 + 4 * (p.data:byte(5) - 1), 4 do
                    if p.data:byte(at + 1) == slot then return p.data:byte(at) end
                end
            end
        end
    end
    ap('gearswap on')
    play(6)
    for _, mode in ipairs({'Standard', 'Melee', 'Subtle Blow'}) do
        command('gs c weapon savage blade')
        command('gs c jobmode ' .. mode)
        play(2)
        clear()
        command('gs c weapon damage 1')
        play(2)
        same(place(0), 31, 'main hand in ' .. mode)
        same(place(1), 32, 'off hand in ' .. mode)
    end
    windower.ffxi.get_abilities = real
    if #errors > 0 then error(errors[1]) end
end)

test('Red Mage: Naked takes your armor off and keeps the Damage 1 dagger, and DT dresses you again', function()
    ap('gearswap off')
    play(1)
    for at, name in pairs({[31] = 'Qutrub Knife', [32] = 'Ethereal Dagger', [35] = 'Atrophy Tabard +3', [36] = 'Sacro Bulwark'}) do carry(at, name) end
    become('RDM', 'BLM')
    local function place(slot) -- where the last thing put in this slot came from: 0 is nothing
        for i = #packets_sent, 1, -1 do
            local p = packets_sent[i]
            if p.id == 0x050 and p.data:byte(6) == slot then return p.data:byte(5) end
            if p.id == 0x051 then
                for at = 9, 9 + 4 * (p.data:byte(5) - 1), 4 do
                    if p.data:byte(at + 1) == slot then return p.data:byte(at) end
                end
            end
        end
    end
    local NAMES = {[0] = 'main', [1] = 'sub', [5] = 'body'}
    local function server_says(slot, at)
        game.items.equipment[NAMES[slot]], game.items.equipment[NAMES[slot] .. '_bag'] = at, 0
        local packet = string.char(0x50, 4, 0, 0, at, slot, 0, 0)
        fire('incoming chunk', 0x050, packet, packet, false, false)
    end
    ap('gearswap on')
    play(6)
    server_says(5, 35) server_says(1, 36)
    clear()
    command('gs c weapon damage 1')
    command('gs c gear naked')
    play(2)
    same(place(0), 31, 'main hand')
    same(place(1), 0, 'the shield')
    same(place(5), 0, 'the body')
    server_says(0, 31) server_says(1, 0) server_says(5, 0)
    clear()
    command('gs c update auto')
    play(1)
    same(place(5), nil, 'the body while you stay naked')
    command('gs c gear dt')
    play(2)
    same(place(5), 35, 'the body in DT')
    same(place(0), nil, 'the dagger in DT')
    if #errors > 0 then error(errors[1]) end
end)

test('goals: gear a set is waiting for goes on once you own it', function()
    ap('gearswap off')
    play(1)
    game.items.inventory[35] = nil -- the body the set has now
    for at = 1, 25 do game.items.wardrobe3[at] = {id = id_of('items', 'Bronze Cap'), count = 1, status = 0, slot = at, bazaar = 0} end -- with less than 20 pieces it fills in nothing
    game.items.wardrobe3[30] = {id = id_of('items', 'Lethargy Sayon +3'), count = 1, status = 0, slot = 30, bazaar = 0}
    become('RDM', 'BLM')
    clear()
    ap('gearswap on')
    play(6)
    command('gs c gear dt')
    play(2)
    local body
    for _, p in ipairs(packets_sent) do
        if p.id == 0x050 and p.data:byte(6) == 5 then body = p.data:byte(5) end
        if p.id == 0x051 then for at = 9, 9 + 4 * (p.data:byte(5) - 1), 4 do if p.data:byte(at + 1) == 5 then body = p.data:byte(at) end end end
    end
    same(body, 30, 'the body you were waiting for')
    game.items.wardrobe3 = {}
    if #errors > 0 then error(errors[1]) end
end)

test('the gear box shows your DT and haste, and with //gs c stats all your gear stats and the accuracy the game tells, not in your chat', function()
    ap('gearswap off')
    play(1)
    become('WAR', 'SAM')
    carry(41, 'Defending Ring') carry(42, 'Nyame Helm') -- Damage taken -10%, and -7% with Haste +6%
    carry(43, 'Chango') carry(44, 'Nefarious Collar') -- Critical hit rate +3%, and magic critical hit rate, which is not it
    local e = game.items.equipment
    e.left_ring, e.left_ring_bag, e.head, e.head_bag, e.main, e.main_bag = 41, 0, 42, 0, 43, 0
    e.neck, e.neck_bag = 44, 0
    game.player.buffs = {353} -- Hasso, which counts with a two-handed weapon
    ap('gearswap on')
    play(4)
    local function box_with(word)
        for _, b in pairs(boxes) do if b.text and b.text:find(word, 1, true) then return b.text:gsub('\\c[sr]%b()', ''):gsub('\\cr', '') end end
    end
    local text = box_with('DT        ') or ''
    check(text:find('DT        PDT 17%  MDT 17%', 1, true), 'DT in the box: ' .. text)
    check(text:find('Haste     Equip 6%  Spell 0%', 1, true), 'haste in the box, gear and spells apart: ' .. text)
    check(text:find('Hit       -', 1, true) and text:find('Crit      -\nDouble    -', 1, true), 'hit, crit and double before the first swing: ' .. text)
    check(not text:find('Gear %d'), 'what your gear adds to crit or double, in the short box: ' .. text)
    check(text:find('JA 10%', 1, true), 'Hasso with a great axe: ' .. text)
    local coloured = ''
    for _, b in pairs(boxes) do if b.text and b.text:find('DT        ', 1, true) then coloured = b.text end end
    check(coloured:find('PDT \\cs(255,255,255)17%', 1, true), 'under the cap is white, as in the game: ' .. coloured)
    check(not text:find('from DT', 1, true), 'what the DT is made of, in the short box: ' .. text)
    check(not text:find('M.Acc', 1, true) and not text:find('Accuracy', 1, true), 'the short box has more: ' .. text)
    local function asked()
        for _, x in ipairs(packets_sent) do
            if x.id == 0x0DD and x.data:byte(13) == 2 and x.data:sub(5, 8) == bytes(ME, 4) then return true end
        end
    end
    for _ = 1, 40 do if asked() then break end play(0.25) end -- the game answers right away, so this does too
    check(asked(), 'it did not ask the game for your accuracy and attack, for the hit line')
    same(#typed, 0, 'things typed')
    local function answer(message, acc, att)
        local packet = string.char(0x29, 14, 0, 0) .. bytes(ME, 4) .. bytes(ME, 4) .. bytes(acc, 4) .. bytes(att, 4) .. bytes(0, 4) .. bytes(message, 2) .. bytes(0, 2)
        return fire('incoming chunk', 0x029, packet, packet, false, false)
    end
    local hidden = answer(712, 1234, 1456)
    check(hidden[1] == true, 'the answer it asked for still shows in your chat')
    check(answer(733, 0, 0)[1] == true, 'the line with your name shows in your chat')
    check(answer(731, 119, 0)[1] == true, '"Average item level" shows in your chat')
    answer(713, 0, 0)
    answer(715, 1100, 1552)
    play(2)
    text = box_with('DT        ') or ''
    check(text:find('Hit       -     Acc 1234  Att 1456', 1, true), 'accuracy and attack on the hit line of the short box: ' .. text)
    check(not text:find('Accuracy', 1, true), 'the short box has the accuracy line: ' .. text)
    local function asks()
        local n = 0
        for _, x in ipairs(packets_sent) do if x.id == 0x0DD and x.data:byte(13) == 2 then n = n + 1 end end
        return n
    end
    local before = asks()
    game.player.buffs = {353, 33} -- Haste comes on: only a buff, so it doesn't ask again
    play(15)
    same(asks(), before, '/checkparam asks after a buff alone')
    check(answer(731, 119, 0)[1] == nil, 'your own /checkparam is hidden too')
    e.neck, e.neck_bag = 0, 0 -- a gear change asks again, once it settles
    play(6)
    same(asks(), before + 1, '/checkparam asks after a gear change')
    answer(712, 1230, 1450)
    e.neck, e.neck_bag = 44, 0
    for _ = 1, 60 do if asks() > before + 1 then break end play(0.25) end
    answer(712, 1234, 1456)
    answer(715, 1100, 1552)
    command('gs c stats all')
    play(2)
    text = box_with('DT        ') or ''
    check(text:find('DT 17', 1, true), 'what the DT is made of: ' .. text)
    check(text:find('M.Acc     +', 1, true) and text:find('M.Defence evasion 123', 1, true), 'magic stats from gear: ' .. text)
    check(text:find('Melee     [^\n]*Crit 3'), 'critical hit rate from gear, with all: ' .. text)
    check(not text:find('Gear %d'), 'what your gear adds to crit or double, said twice: ' .. text)
    check(text:find('Accuracy  1234', 1, true) and text:find('Attack    1456', 1, true), 'accuracy and attack in the box: ' .. text)
    check(not text:find('off-hand', 1, true), 'an empty off hand in the box: ' .. text)
    check(text:find('Defence   1552', 1, true) and text:find('evasion 1100', 1, true), 'defence and evasion in the box: ' .. text)
    command('gs c stats')
    play(2)
    check(not box_with('DT        '), 'the lines stay after //gs c stats')
    command('gs c stats')
    command('gs c stats all')
    play(2)
    check(not (box_with('DT        ') or ''):find('Accuracy', 1, true), 'back to the short box')
    game.player.buffs = {}
    if #errors > 0 then error(errors[1]) end
end)

test('a Red Mage sees the magic accuracy of the debuff set with //gs c stats all, and the hit rate alone', function()
    ap('gearswap off')
    play(1)
    become('RDM', 'BLM')
    game.player.buffs = {}
    ap('gearswap on')
    play(4)
    local function box_with(word)
        for _, b in pairs(boxes) do if b.text and b.text:find(word, 1, true) then return b.text:gsub('\\c[sr]%b()', ''):gsub('\\cr', '') end end
    end
    local text = box_with('DT        ') or ''
    check(not text:find('M.Acc', 1, true), 'magic accuracy in the short box: ' .. text)
    check(not text:find('JA ', 1, true), 'ability haste with none on: ' .. text)
    command('gs c stats all')
    play(2)
    text = box_with('DT        ') or ''
    command('gs c stats all')
    check(text:find('M%.Acc     %+%d+ in your debuff set'), 'magic accuracy of the debuff set: ' .. text)
    check(not text:find('M.Acc     +0 ', 1, true), 'the debuff set adds up to nothing: ' .. text)
    local MOB = 0x200001
    end_cast(ME, 'Slow', MOB, 236, 13)
    end_cast(ME, 'Paralyze', MOB, 85)
    for i = 1, 12 do act(ME, 1, 0, MOB, {message = i <= 3 and 15 or i <= 5 and 67 or 1}) end -- 9 of 12 swings hit, 2 of them critical
    play(2)
    text = box_with('DT        ') or ''
    check(not text:find('Debuffs', 1, true), 'a line about your debuffs: ' .. text)
    check(text:find('Hit       75%', 1, true) and not text:find('Acc ', 1, true) and not text:find('swings', 1, true), 'only the hit rate: ' .. text)
    local coloured = ''
    for _, b in pairs(boxes) do if b.text and b.text:find('DT        ', 1, true) then coloured = b.text end end
    check(coloured:find('\\cs(255,255,255)75%', 1, true), 'a hit rate under the cap is white: ' .. coloured)
    check(text:find('Crit      22%\n', 1, true), 'critical hits of your hits: ' .. text)
    check(text:find('Double    0%', 1, true) and not text:find('Triple', 1, true) and not text:find('Gear %d'), 'no double attacks yet: ' .. text)
    for i = 1, 9 do act(ME, 1, 0, MOB, {message = 1}, {{message = 1}, {message = 15}}) end
    act(ME, 1, 0, 0x200002, {message = 1}, {{message = 1}, {message = 1}, {message = 1}}) -- a triple, on another monster
    act(ME, 1, 0, MOB, {message = 15}, {{message = 15}, {message = 1}}) -- Zanshin after a miss
    play(2)
    text = box_with('DT        ') or ''
    check(text:find('Double    47%   Triple 5%', 1, true), '9 of 19 attacks were double: ' .. text)
    check(not text:find('Gear %d'), 'what your gear adds to crit or double: ' .. text)
    if #errors > 0 then error(errors[1]) end
end)

test('with //gs c stats all a stat with a cap is coloured, counting what the job has without gear: Fast Cast on a Red Mage', function()
    ap('gearswap off')
    play(1)
    become('RDM', 'BLM')
    game.player.buffs = {}
    carry(45, 'Loquac. Earring') -- Fast Cast +2%
    local e = game.items.equipment
    e.left_ear, e.left_ear_bag = 45, 0
    ap('gearswap on')
    play(4)
    command('gs c stats all')
    play(2)
    local coloured = ''
    for _, b in pairs(boxes) do if b.text and b.text:find('DT        ', 1, true) then coloured = b.text end end
    command('gs c stats all')
    check(coloured:find('Casting', 1, true), 'a Casting line: ' .. coloured)
    check(coloured:find('FC \\cr\\cs(255,255,255)40', 1, true), 'FC 40 in white, the 38 a Red Mage has and the earring: ' .. coloured)
    e.left_ear = 0
    if #errors > 0 then error(errors[1]) end
end)

test('Treasure Hunter in the box counts what a Thief has without gear, as a main or sub job', function()
    ap('gearswap off')
    play(1)
    become('THF', 'NIN')
    game.player.buffs = {}
    carry(46, 'Chaac Belt') -- Treasure Hunter +1
    local e = game.items.equipment
    e.waist, e.waist_bag = 46, 0
    ap('gearswap on')
    play(4)
    command('gs c stats all')
    play(2)
    local function coloured()
        for _, b in pairs(boxes) do if b.text and b.text:find('DT        ', 1, true) then return b.text end end
        return ''
    end
    check(coloured():find('TH \\cr\\cs(255,255,255)4', 1, true), 'TH 4 in white on a Thief, 3 of its own and the belt: ' .. coloured())
    command('gs c stats all')
    ap('gearswap off')
    play(1)
    become('WAR', 'THF')
    ap('gearswap on')
    play(4)
    command('gs c stats all')
    play(2)
    check(coloured():find('TH \\cr\\cs(255,255,255)3', 1, true), 'TH 3 on WAR/THF, 2 from the sub job and the belt: ' .. coloured())
    command('gs c stats all')
    e.waist = 0
    if #errors > 0 then error(errors[1]) end
end)

test('the F11 line shows the Treasure Hunter on your target: a guess first, then what the game says', function()
    ap('gearswap off')
    play(1)
    become('THF', 'NIN')
    game.player.buffs = {}
    ap('gearswap on')
    play(4)
    local function line()
        for _, b in pairs(boxes) do
            local found = b.text and b.text:match('F11[^\n]*')
            if found then return found end
        end
        return ''
    end
    local mob = add_mob({id = 17000801, name = 'Apex Toad', far = 3})
    local other = add_mob({id = 17000802, name = 'Apex Crab', far = 5})
    fight(mob)
    play(1)
    check(line() ~= '' and not line():find('TH%d'), 'before your first hit: ' .. line())
    act(ME, 1, 0, mob.id, {message = 1, param = 100})
    play(1)
    check(line():find('TH3?', 1, true), 'no guess of 3, what a Thief has without gear: ' .. line())
    act(ME, 1, 0, mob.id, {message = 1, param = 100, add_effect_message = 603, add_effect_param = 9})
    play(1)
    check(line():find('TH9', 1, true) and not line():find('TH9?', 1, true), 'not TH9: ' .. line())
    game.target = other.id
    play(1)
    check(not line():find('TH%d'), 'it shows on an enemy you did not hit: ' .. line())
    game.target = mob.id
    play(1)
    check(line():find('TH9', 1, true), 'gone when you target it again: ' .. line())
    fire('action message', ME, mob.id, 0, 0, 6, 0, 0)
    play(1)
    check(not line():find('TH%d'), 'still there after it died: ' .. line())
    if #errors > 0 then error(errors[1]) end
end)

test('a Summoner sees Blood Pact delay against its caps, and spell interruption counts the merits', function()
    ap('gearswap off')
    play(1)
    become('SMN', 'RDM')
    game.player.buffs = {}
    game.player.merits = {spell_interruption_rate = 5} -- 10%
    carry(47, 'Glyphic Bracers +3') carry(48, 'Epitaph') carry(49, 'Rumination Sash') -- delay -8, delay II -5, interruption 10%
    local e = game.items.equipment
    e.hands, e.hands_bag, e.ammo, e.ammo_bag, e.waist, e.waist_bag = 47, 0, 48, 0, 49, 0
    ap('gearswap on')
    play(4)
    command('gs c stats all')
    play(2)
    local coloured = ''
    for _, b in pairs(boxes) do if b.text and b.text:find('DT        ', 1, true) then coloured = b.text end end
    command('gs c stats all')
    check(coloured:find('BP delay \\cr\\cs(255,255,255)8', 1, true), 'Blood Pact delay 8 in white: ' .. coloured)
    check(coloured:find('BP delay II \\cr\\cs(255,255,255)5', 1, true), 'Blood Pact delay II 5 in white: ' .. coloured)
    check(coloured:find('SIRD \\cr\\cs(255,255,255)20', 1, true), 'SIRD 20, the sash and the merits: ' .. coloured)
    e.hands, e.ammo, e.waist = 0, 0, 0
    game.player.merits = {}
    if #errors > 0 then error(errors[1]) end
end)

test('a Blood Pact wears sets.Precast.BP as it is used, for the delay gear, and not the Fast Cast set', function()
    ap('gearswap off')
    play(1)
    become('SMN', 'RDM')
    game.player.buffs = {}
    game.abilities = ids_of('job_abilities', {'Searing Light'})
    carry(35, 'Glyphic Bracers +3') -- in the gap an earlier test left: GearSwap stops at the first, which the game never has
    ap('gearswap on')
    play(4)
    local sets = require('lib/gearswap').sets()
    check(sets, 'the job file has no sets')
    sets.Precast.BP = {hands = 'Glyphic Bracers +3'}
    clear()
    local line = '/pet "Searing Light" ' .. ME -- as the game sends it, once <me> is you
    fire('outgoing text', line, line, false)
    play(1)
    local hands, pact
    for i, p in ipairs(packets_sent) do
        if p.id == 0x01A then pact = pact or i end
        if p.id == 0x050 and p.data:byte(6) == 6 and not hands then hands = {p.data:byte(5), i} end
        if p.id == 0x051 and not hands then
            for at = 9, 9 + 4 * (p.data:byte(5) - 1), 4 do if p.data:byte(at + 1) == 6 then hands = {p.data:byte(at), i} end end
        end
    end
    same(hands and hands[1], 35, 'the hands put on')
    check(pact and hands[2] < pact, 'the delay gear goes on before the pact is sent')
    sets.Precast.BP = nil
    game.items.inventory[35] = nil
    if #errors > 0 then error(errors[1]) end
end)

test('gear in a wardrobe that comes in late after you log in is not taken out of your sets', function()
    ap('gearswap off')
    play(1)
    become('WHM', 'SCH')
    game.player.buffs = {}
    local was = {}
    for name, bag in pairs(game.items) do
        if type(bag) == 'table' and name ~= 'equipment' and name ~= 'treasure' then
            was[name], game.items[name] = bag, {max = 80, count = 0, enabled = true}
            for i = 1, 80 do game.items[name][i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
        end
    end
    local IDS = {wardrobe = 8, wardrobe5 = 13, wardrobe8 = 16}
    local function put(bag, at, name) -- and the game says so
        game.items[bag][at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0}
        local data = '\31\8\0\0' .. bytes(1, 4) .. bytes(id_of('items', name), 2) .. string.char(IDS[bag], at, 0, 0, 0, 0)
        fire('incoming chunk', 0x01F, data, data, false, false)
    end
    for i, name in ipairs({'Daybreak', 'Maxentius', 'C. Palug Hammer', 'Gada', 'Bolelabunga', "Archduke's Shield", 'Ammurapi Shield', 'Crepuscular Pebble', 'Staunch Tathlum +1',
        "Oshasha's Treatise", 'Hydrocera', 'Nyame Helm', 'Null Masque', 'Befouled Crown', 'Inyanga Tiara +2', 'Ebers Cap +2', 'Null Loop', 'Loricate Torque +1', "Cleric's Torque",
        'Rep. Plat. Medal', 'Elite Royal Collar', 'Impatiens', 'Vadose Rod', "Bunzi's Rod"}) do put('wardrobe', i, name) end
    ap('gearswap on')
    play(8)
    local function named(entry) return type(entry) == 'table' and entry.name or entry end
    local function body() return named(require('lib/gearswap').sets().OffenseMode.DT.body) end
    same(body(), nil, 'the body before that wardrobe is in')
    same(named(require('lib/gearswap').sets().OffenseMode.DT.head), 'Nyame Helm', 'the head')
    clear()
    put('wardrobe5', 1, 'Nyame Mail')
    play(6)
    same(body(), 'Nyame Mail', 'the body once it is')
    put('wardrobe8', 1, 'Nyame Flanchard')
    play(6)
    same(named(require('lib/gearswap').sets().OffenseMode.DT.legs), 'Nyame Flanchard', 'the legs, from a wardrobe that is later still')
    same(body(), 'Nyame Mail', 'the body after that')
    local on = false
    for _, p in ipairs(packets_sent) do
        if p.id == 0x050 and p.data:byte(6) == 5 then on = true end
        if p.id == 0x051 then for k = 9, #p.data - 3, 4 do if p.data:byte(k) > 0 and p.data:byte(k + 1) == 5 then on = true end end end
    end
    ap('gearswap off')
    play(1)
    for name, bag in pairs(was) do game.items[name] = bag end
    check(on, 'the body is not put on')
    if #errors > 0 then error(errors[1]) end
end)

test('off again: it is gone, and //gs is not ours', function()
    ap('gearswap off')
    play(1)
    same(gearswap.state(), 'off', 'state')
    same(command('gs c autopilot'), false, '//gs')
end)
