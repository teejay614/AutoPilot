-- Giving way to you: what you press by hand waits for what AutoPilot is on, goes through once, and then AutoPilot carries on.
-- The game here refuses what the real one does: anything while you cast, and a ring that is not on long enough.
local got = {}           -- what the game took: {text, at}
local refused = {}       -- and what it did not
local locked = 0         -- until then you can't do anything else
local ring_on            -- since when you wear the Warp Ring
local loop = true        -- what AutoPilot types is heard as typed too, as in the game
local res = require('resources')

local function game_gets(text)
    local what, name = text:match('^(/%a+) "([^"]+)"')
    local function no(why) refused[#refused + 1] = {text = text, at = game.clock, why = why} end
    if not what then return end
    if game.clock < locked then return no('busy') end
    local function yes() got[#got + 1] = {text = text, at = game.clock, name = name} end
    if what == '/ma' then
        local id = id_of('spells', name)
        if game.spell_recasts[res.spells[id].recast_id] then return no('recast') end
        yes()
        local time = res.spells[id].cast_time
        locked = game.clock + time + 1.8
        coroutine.schedule(function() begin_cast(ME, name, ME) end, 0.3)
        coroutine.schedule(function()
            end_cast(ME, name, ME, 230)
            if res.spells[id].type == 'Trust' and not game.party['p5'] then
                for i = 1, 5 do if not game.party['p' .. i] then add_friend('p' .. i, 0x200000 + i, res.spells[id].party_name or name) break end end
            end
        end, time)
    elseif what == '/item' then
        if name == 'Warp Ring' and not (ring_on and game.clock - ring_on >= 8) then return no('not ready') end
        yes()
        local item = id_of('items', name)
        local time = res.items[item].cast_time
        locked = game.clock + time + 1
        coroutine.schedule(function() act(ME, 9, 24931, ME, {message = 28, param = item}) end, 0.2)
        coroutine.schedule(function() act(ME, 5, item, ME, {message = 0}) end, time)
    else
        yes()
        locked = game.clock + 0.8
        local id = what == '/ws' and id_of('weapon_skills', name) or id_of('job_abilities', name)
        coroutine.schedule(function() act(ME, what == '/ws' and 3 or 6, id, ME, {message = what == '/ws' and 185 or 100}) end, 0.2)
    end
end
windower.chat.input = function(text)
    typed[#typed + 1] = text
    if not loop then return end
    local left = press(text)
    if left then game_gets(left) end
end
local function you(text) -- you press a macro
    local left = press(text)
    if left then game_gets(left) end
    return left ~= nil
end

start_addon()
ap('gearswap off')
play(6)
local TRUSTS = {'Cornelia', 'Ulmia', 'Joachim', 'Koru-Moru', 'Monberaux'}
local RING = '/item "Warp Ring" <me>'

local function ring_goes_on()
    carry(80, 'Warp Ring', 1, 5)
    game.items.equipment.left_ring, game.items.equipment.left_ring_bag = 80, 0
    ring_on = game.clock
    fire('incoming chunk', 0x050, '\80\4\0\0' .. string.char(80, 13, 0, 0), '', false, false)
end
local function fresh(job, sub)
    ap('off')
    play(12)
    become(job or 'WAR', sub or 'SAM')
    for id in pairs(game.mobs) do if id ~= ME then game.mobs[id] = nil end end -- the last test's crab and friends
    stop_fighting()
    game.player.buffs = {}
    game.ability_recasts, game.spell_recasts, loop = {}, {}, true
    for i = 1, 5 do game.party['p' .. i] = nil end
    game.party.party1_count = 1
    game.items.equipment.left_ring, ring_on, locked = 0, nil, 0
    carry(80, 'Warp Ring')
    play(1)
    got, refused = {}, {}
    clear()
end
local function box() for _, b in pairs(boxes) do if b.text and b.text:find('AutoPilot', 1, true) then return b.text end end return '' end
local function with_trusts(already)
    if not already then fresh() end
    knows(TRUSTS)
    for _, t in ipairs(TRUSTS) do ap('trust add ' .. t) end
    ap('trust on')
    ap('on')
    play(0.2)
    check(box():find('ON', 1, true), 'Auto is off: ' .. box())
    clear()
end
local function names(list) local t = {} for i, g in ipairs(list) do t[i] = g.name end return table.concat(t, ', ') end
local function count(name) local n = 0 for _, g in ipairs(got) do if g.name == name then n = n + 1 end end return n end
local function till(fn, seconds, what)
    local last = game.clock + seconds
    while game.clock < last do
        if fn() then return true end
        play(0.1)
    end
    check(fn(), what)
end


local function second_trust() till(function() return #got == 2 and game.clock < locked - 1 end, 30, 'the second trust is not called ' .. box()) end

test('the ring, pressed three times while the second of five trusts is cast, goes next and only once. Then come the others', function()
    fresh()
    ring_goes_on()
    play(12)
    with_trusts(true)
    second_trust()
    for _ = 1, 3 do
        same(you(RING), false, 'the ring reaches the game during a cast')
        play(0.4)
    end
    check(box():find('Your turn: Warp Ring', 1, true), 'the box does not say it: ' .. box())
    till(function() return #got == 3 end, 12, 'nothing went on')
    same(got[3].name, 'Warp Ring', 'what went after the second trust')
    play(3)
    check(box():find('Your turn: Warp Ring', 1, true), 'the box does not say it while the ring is used')
    till(function() return #got == 6 end, 60, 'the other trusts are not called')
    same(count('Warp Ring'), 1, 'times the ring was used')
    same(names(got):find('Warp Ring, ', 1, true) ~= nil, true, 'trusts after the ring')
    same(#refused, 0, 'things the game refused')
end)

test('a ring you only just put on: AutoPilot waits for it, and starts no trust in between', function()
    with_trusts()
    second_trust()
    same(you('/equip ring1 "Warp Ring"'), true, 'putting it on')
    ring_goes_on()
    for _ = 1, 3 do you(RING) play(0.5) end
    till(function() return #got == 3 end, 20, 'the ring is not used')
    same(got[3].name, 'Warp Ring', 'what went after the second trust')
    same(#refused, 0, 'things the game refused')
end)

test('putting the ring on by hand already stops the next trust, and AutoPilot goes on when you do nothing with it', function()
    with_trusts()
    second_trust()
    you('/equip ring1 "Warp Ring"')
    ring_goes_on()
    play(9)
    same(#got, 2, 'trusts called while the ring gets ready')
    till(function() return #got == 3 end, 15, 'it never goes on')
end)

test('a ring that is not on: it says so once and goes on', function()
    with_trusts()
    second_trust()
    for _ = 1, 6 do you(RING) play(0.4) end
    till(function() return #got == 3 end, 15, 'it does not go on')
    check(got[3].name ~= 'Warp Ring', 'the ring was used')
    local told = 0
    for _, line in ipairs(chat) do if line:find('Warp Ring', 1, true) then told = told + 1 end end
    same(told, 1, 'times it says why')
end)

test('a ring that is charging: it says how long, and does not wait for that', function()
    with_trusts()
    ring_goes_on()
    local left = os.time() + 300 - 1009810800
    game.items.inventory[80].extdata = '\1\1\0\0' .. bytes(left, 4) .. bytes(0, 4) .. ('\0'):rep(12)
    second_trust()
    you(RING)
    play(0.3)
    check(said('Warp Ring.*not ready for [45]:'), 'it does not say why')
    till(function() return #got == 3 end, 8, 'it does not go on')
    same(count('Warp Ring'), 0, 'times it was used')
end)

test('another command takes the place of the one that waits', function()
    with_trusts()
    ring_goes_on()
    second_trust()
    you(RING)
    play(0.3)
    you('/ja "Berserk" <me>')
    till(function() return #got == 3 end, 12, 'nothing went on')
    same(got[3].name, 'Berserk', 'what went after the second trust')
    play(20)
    same(count('Warp Ring'), 0, 'times the first one still went')
    same(count('Berserk'), 1, 'times the second one went')
end)

test('two different commands: the second waits until the first is over', function()
    with_trusts()
    carry(40, 'Remedy', 3)
    second_trust()
    you('/item "Remedy" <me>')
    till(function() return #got == 3 end, 12, 'the first did not go')
    play(0.3)
    you('/ja "Berserk" <me>')
    till(function() return #got == 4 end, 8, 'the second did not go')
    same(names({got[3], got[4]}), 'Remedy, Berserk', 'in this order')
    same(#refused, 0, 'things the game refused')
end)

test('a spell by hand in a fight waits for AutoPilot, and goes through once', function()
    fresh('RDM', 'WHM')
    knows({'Cure', 'Haste', 'Dia II'})
    fight(add_mob({id = 0x1000F0, name = 'Test Crab'}))
    ap('on')
    play(1)
    clear()
    got = {}
    ap('ja on')
    windower.chat.input('/ma "Haste" <me>') -- something it does by itself
    play(0.6)
    same(#got, 1, 'its own spell')
    for _ = 1, 4 do you('/ma "Dia II" <t>') play(0.3) end
    till(function() return count('Dia II') == 1 end, 10, 'your spell is not cast')
    play(12)
    same(count('Dia II'), 1, 'times it was cast')
    same(#refused, 0, 'things the game refused')
    stop_fighting()
end)

test('with nothing going on your command goes to the game at once, and pressing it again does not cast it twice', function()
    fresh('RDM', 'WHM')
    knows({'Haste'})
    ap('on')
    play(1)
    same(you('/ma "Haste" <me>'), true, 'the first press')
    play(1)
    same(you('/ma "Haste" <me>'), false, 'the second press')
    play(12)
    same(count('Haste'), 1, 'times it was cast')
    same(you('/ma "Haste" <me>'), true, 'the same later on')
    play(8)
end)

test('commands that can not work: it says why once and carries on', function()
    with_trusts()
    knows({'Haste'})
    second_trust()
    game.player.buffs = {6}
    you('/ma "Haste" <me>') play(0.2) you('/ma "Haste" <me>') play(0.2)
    check(said('Haste.*silenced'), 'it does not say you are silenced')
    same(#chat, 1, 'lines in chat')
    game.player.buffs = {}
    clear()
    you('/ws "Savage Blade" <t>') play(0.2)
    check(said('Savage Blade.*TP'), 'it does not say you have no TP')
    game.ability_recasts[res.job_abilities[id_of('job_abilities', 'Berserk')].recast_id] = 200
    you('/ja "Berserk" <me>') play(0.2)
    check(said('Berserk.*not ready for 3:20'), 'it does not say how long')
    you('/item "Remedy" <me>') play(0.2)
    game.items.inventory[40] = {id = 0, count = 0, status = 0, slot = 40, bazaar = 0}
    you('/item "Echo Drops" <me>') play(0.2)
    check(said('Echo Drops: you carry none'), 'it does not say you have none')
    game.ability_recasts = {}
    till(function() return #got == 3 end, 15, 'it does not go on')
end)

test('one the game does not take is not sent again, and does not hold it up', function()
    with_trusts()
    second_trust()
    you('/ja "Provoke" <t>')
    local sent_it = 0
    till(function()
        if not did('Provoke') then return false end
        return true
    end, 12, 'it is not sent')
    play(15)
    for _, t in ipairs(typed) do if t:find('Provoke', 1, true) then sent_it = sent_it + 1 end end
    same(sent_it, 1, 'times it was sent')
    check(#got >= 4, 'it does not go on')
end)

test('nothing answers: it says so and carries on', function()
    with_trusts()
    second_trust()
    you('/ja "Warcry" <me>')
    loop = false -- the game hears nothing of it
    till(function() return did('Warcry') end, 12, 'it is not sent')
    play(4)
    loop = true
    check(said("Warcry.*did not"), 'it does not say so')
    till(function() return #got >= 3 end, 30, 'it does not go on')
    same(count('Warcry'), 0, 'times it was sent again')
end)

test('changing zones forgets what waits', function()
    with_trusts()
    second_trust()
    you('/ja "Berserk" <me>')
    play(0.3)
    fire('zone change', 1, 2)
    ap('on')
    play(25)
    same(count('Berserk'), 0, 'times it still went')
end)

test('Auto off: nothing is held, and what waited is dropped', function()
    with_trusts()
    second_trust()
    you('/ja "Berserk" <me>')
    ap('off')
    check(said('Berserk'), 'it does not say your command was dropped')
    same(you('/ja "Warcry" <me>'), true, 'a command with Auto off')
    play(15)
    same(count('Berserk'), 0, 'times it still went')
end)

test('the switch: with it off nothing is held', function()
    with_trusts()
    ap('yourturn off')
    second_trust()
    same(you('/ja "Berserk" <me>'), true, 'a command with the switch off')
    ap('yourturn on')
    same(you('/ja "Berserk" <me>'), false, 'a command with the switch on')
end)

test('what AutoPilot, its GearSwap and its tools type is never yours', function()
    with_trusts()
    play(1)
    for _ = 1, 60 do
        play(0.5)
        check(not box():find('Your turn', 1, true), 'its own command counts as yours')
    end
    same(#got, 5, 'trusts called')
    windower.send_command('input /item "Remedy" <me>') -- the way a tool or a job file does it
    same(you('/item "Remedy" <me>'), true, 'what a tool sent')
end)

test('chat, targeting, moving and menus go straight through', function()
    with_trusts()
    second_trust()
    for _, text in ipairs({'/p hello',
        '/ta <t>', '/check', '/heal', '/lockon', 'hello', '/follow <t>', '/echo "/ma"', '/equip head "Remedy"'}) do same(you(text), true, text) end
    play(0.3)
    check(not box():find('Your turn', 1, true), 'one of them counts as a command')
end)

test('somebody about to die is cured first, once, and then it is your turn', function()
    fresh('WHM', 'SCH')
    knows({'Cure IV', 'Cure III', 'Haste'})
    local pal = add_friend('p1', PAL, 'Pal', 100)
    ap('cure on')
    ap('on')
    play(1)
    windower.chat.input('/ma "Haste" <me>')
    play(0.6)
    you('/ja "Light Arts" <me>')
    health(pal, 15)
    till(function() return #got >= 3 end, 25, 'nothing went on')
    check(got[2].name:find('^Cure'), 'first came ' .. got[2].name)
    same(got[3].name, 'Light Arts', 'and then')
end)

test('somebody a little hurt waits for you', function()
    fresh('WHM', 'SCH')
    knows({'Cure IV', 'Cure III', 'Haste'})
    local pal = add_friend('p1', PAL, 'Pal', 100)
    ap('cure on')
    ap('on')
    play(1)
    windower.chat.input('/ma "Haste" <me>')
    play(0.6)
    you('/ja "Light Arts" <me>')
    health(pal, 60)
    till(function() return #got >= 3 end, 25, 'nothing went on')
    same(got[2].name, 'Light Arts', 'what went first')
    check(got[3].name:find('^Cure'), 'and then')
end)

test('the built-in GearSwap never sees a command that waits', function()
    with_trusts()
    ap('gearswap on')
    play(6)
    loop = false
    windower.chat.input('/ma "Cornelia" <me>')
    clear()
    same(you('/ja "Berserk" <me>'), false, 'a command during a cast')
    play(0.05)
    for _, p in ipairs(packets_sent) do check(p.id ~= 0x01A, 'GearSwap sent it to the game') end
    ap('gearswap off')
    loop = true
end)

test('a command another addon already stopped or changed is not used twice', function()
    with_trusts()
    second_trust()
    press('/ja "Berserk" <me>', '')
    play(0.3)
    check(not box():find('Your turn', 1, true), 'one that was stopped waits')
    same(press('/ja "Warcry" <me>', '/ja "Defender" <me>'), nil, 'one that was changed')
    till(function() return count('Defender') == 1 end, 12, 'the changed one is not used')
    play(6)
    same(count('Berserk') + count('Warcry'), 0, 'times the old ones went')
end)

test('a command that can not work does not take the place of a good one', function()
    with_trusts()
    second_trust()
    you('/ja "Berserk" <me>') play(0.2)
    you('/ws "Savage Blade" <t>') play(0.2)
    check(said('Savage Blade.*TP'), 'it does not say why')
    till(function() return count('Berserk') == 1 end, 12, 'the good one is lost')
end)

test('while you pick a target, a spell of its own that lands does not end your turn', function()
    fresh('RDM', 'WHM')
    knows({'Cure', 'Haste', 'Cornelia', 'Ulmia'})
    with_trusts(true)
    till(function() return #got == 1 and game.clock < locked - 3 end, 30, 'the first trust is not called')
    same(you('/ma "Cure" <stpc>'), true, 'picking a target')
    till(function() return game.clock > locked - 1.5 end, 12, 'the trust does not land')
    check(box():find('Your turn: Cure', 1, true), 'your turn is over: ' .. box())
end)

test('RollTracker stops the first Fold and asks for a second one, which goes through', function()
    fresh('COR', 'WAR')
    ap('on')
    ap('show rolltracker on')
    play(2)
    same(you('/ja "Fold" <me>'), false, 'the first press, which RollTracker stops')
    play(0.5)
    same(you('/ja "Fold" <me>'), true, 'the second press')
    ap('show rolltracker off')
end)

test('gear that GearSwap puts on for you is let go once, also when its turn never comes', function()
    local yours, freed = require('lib/yours'), {}
    local function let_go(name) return function() freed[name] = (freed[name] or 0) + 1 end end
    with_trusts()
    ring_goes_on()
    play(12)
    carry(40, 'Remedy', 3)
    till(function() return game.clock > locked end, 12, 'it is never free')
    you('/item "Remedy" <me>')
    till(function() return count('Remedy') == 1 end, 12, 'the first did not go')
    same(yours.use('Warp Ring', game.clock, let_go('ring')), 'yes', 'the ring in line')
    you('/ja "Berserk" <me>')
    same(freed.ring, 1, 'times the ring is let go when another takes its place')
    same(yours.use('Warp Ring', game.clock, let_go('second')), 'yes', 'the ring in line again')
    ap('off')
    same(freed.second, 1, 'times it is let go when Auto goes off')
    same(freed.ring, 1, 'and the first one again')
end)

test('a second ring is not put on over the one you are using', function()
    local yours = require('lib/yours')
    fresh()
    ring_goes_on()
    carry(81, 'Dim. Ring (Holla)', 1, 5)
    play(12)
    ap('on')
    play(0.5)
    same(you(RING), true, 'the ring')
    play(1)
    same(yours.use('Dim. Ring (Holla)', game.clock, function() end), 'no', 'the other ring')
    check(said('Dim. Ring.*again'), 'it does not say so')
    play(12)
end)
