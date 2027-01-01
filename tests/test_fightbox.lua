-- The fight window: lib/fightbox.lua, and its tick in lib/mainbox.lua.
local fightbox = require('lib/fightbox')
start_addon()
local v = game.player.vitals
local mob
local function begin(main, sub)
    become(main, sub)
    fire('zone change', 291, 291)
    game.party.p1, game.mobs[BUDDY] = nil, nil
    add_friend('p1', BUDDY, 'Buddy')
    mob = add_mob({id = 5000, name = 'Test Crab'})
    require('lib/history').clear()
    wear('main', 'Bravura')
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval', "King's Justice", 'Full Break'})
    v.tp, game.player.buffs = 0, {}
    ap('on') ap('overlay full') ap('overlay fight on') ap('sc auto')
    for _, x in ipairs({'cure', 'status', 'raise', 'buff', 'waltz', 'helper', 'run', 'face'}) do ap(x .. ' off') end
    fight(mob)
    play(7) clear()
end
local function plain(text) return (text:gsub('\\cs%b()', ''):gsub('\\cr', '')) end
local function window()
    for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('AutoPilot ', 1, true) then return plain(b.text), b.text end end
    return ''
end
local function lines(text) local L = {} for line in (text .. '\n'):gmatch('(.-)\n') do L[#L + 1] = line end return L end
local function shown(words) for _, b in pairs(boxes) do if b.shown and b.text and plain(b.text):find(words, 1, true) then return true end end return false end
local function has(words) check(window():find(words, 1, true), 'no "' .. words .. '" in:\n' .. window()) end
local function hasnt(words) check(not window():find(words, 1, true), '"' .. words .. '" in:\n' .. window()) end
local function starts(name, on) act(mob.id, 7, 24931, on or ME, {message = 43, param = id_of('monster_abilities', name)}) end
local function lands(name, on, hit) act(mob.id, 11, id_of('monster_abilities', name), on or ME, hit) end

test('it goes in place of the main box, with your moves and the priorities gone', function()
    begin('WAR', 'SAM')
    has('AutoPilot ON  WAR/SAM') has('YOU  TP 0') has('TEST CRAB  100%') has('DEBUFFS') has('SKILLCHAIN  -')
    hasnt('Weaponskills')
    end_ws(ME, 'Full Break', mob.id, {param = 7293})
    play(3)
    check(window():find('%ds  Full Break +7,293'), window())
    ap('overlay fight off') play(1)
    hasnt('SKILLCHAIN') has('Weaponskills')
end)

test('what the enemy does now, and what came of it', function()
    begin('WAR', 'SAM')
    starts('Big Scissors') play(0.5)
    check(window():find('Now  Big Scissors +on you'), window())
    lands('Big Scissors', ME, {message = 185, param = 339}) play(1)
    check(not window():find('Now  Big Scissors'), 'still going on') check(window():find('%ds  Big Scissors +339'), window())
    starts('Bubble Shower') lands('Bubble Shower', ME, {message = 185, param = 4})
    game.player.buffs = {136} play(2.5)
    check(window():find('Bubble Shower +STR Down'), window())
    lands('Big Scissors', BUDDY, {message = 185, param = 200}) play(1)
    check(window():find('Big Scissors +Buddy'), window())
    starts('Metallic Body') act(mob.id, 7, 28787, ME, {message = 0, param = 0}) play(1)
    check(window():find('Metallic Body +stopped'), window())
end)

test('the skillchain, with what can go on from it', function()
    begin('WAR', 'SAM')
    end_ws(BUDDY, 'Upheaval', mob.id) play(1)
    check(window():find('SKILLCHAIN  WAIT %d%.%ds   Fusion, Compression   step 1'), window())
    check(window():find("King's Justice +Lv%.3 Light"), window())
    check(not window():find('Full Break +Lv'), 'Full Break makes nothing here')
    play(3)
    check(window():find('SKILLCHAIN  GO %d%.%ds'), window())
    check(window():find(" >  King's Justice +Lv%.3 Light   NEXT"), window())
    has('Now  Need 1000 TP ')
    v.tp = 1200 play(0.5)
    check(window():find("Now  Using King's Justice"), window())
    play(9) has('SKILLCHAIN  -')
    v.tp = 0 play(4) v.tp = 1200
    end_ws(BUDDY, 'Upheaval', mob.id) play(1)
    has('Now  Waiting for the chain ')
end)

test('a mage gets the elements to burst', function()
    begin('WHM', 'SCH')
    end_ws(BUDDY, 'Upheaval', mob.id) play(4)
    act(BUDDY, 3, id_of('weapon_skills', "King's Justice"), mob.id, {message = 185, param = 1, has_add_effect = true, add_effect_message = 288, add_effect_param = 1}) play(1)
    check(window():find('SKILLCHAIN  BURST %d%.%ds   Light   Fire, Wind, Thunder, Light'), window())
    has('MP ')
end)

test('between fights the last enemy is grey, and off is one line', function()
    begin('WAR', 'SAM')
    lands('Big Scissors', ME, {message = 185, param = 339}) play(1)
    stop_fighting() game.target = nil mob.hpp = 0 play(1)
    has('LAST: TEST CRAB') has('Big Scissors') hasnt('other mob')
    ap('off') play(1)
    same(#lines(window()), 1, 'lines') has('AutoPilot OFF  WAR/SAM')
    fire('zone change', 291, 291) ap('on') play(7)
    has('NO ENEMY') hasnt('Big Scissors')
end)

test('the boxes it has the same things as stay away, and the Skillchains box is turned off', function()
    begin('WAR', 'SAM')
    ap('overlay foe on') ap('overlay moves on')
    end_cast(BUDDY, 'Dia II', mob.id, 2, 10) starts('Big Scissors') play(1)
    check(window():find('Dia II +~%d'), window())
    check(not shown('Test Crab 100%') and not shown('Test Crab  Big Scissors'), 'the other boxes are there')
    ap('overlay fight off') play(1)
    check(shown('Test Crab 100%'), 'they did not come back')
    ap('show skillchains on') ap('overlay fight on') play(1)
    check(said('Turned off the Skillchains box'), 'it did not say so')
    check(select(2, browse('GET', '/state')):find('\nshow\tskillchains\t0'), 'it is still on')
end)

local WIDE = 90
test('the columns stay straight and it never grows, however much there is', function()
    local many, acts, moves, links = {}, {}, {}, {}
    for i = 1, 9 do
        many[i] = {name = 'A very long debuff', left = i * 700}
        links[i] = {name = 'Tachi: Something Long', level = 3, result = 'Fragmentation', next = i == 1}
    end
    for i = 1, 5 do
        acts[i] = {name = 'A very long weaponskill', result = 'A Long Enemy Name 99,999 HP', at = 0}
        moves[i] = {name = 'Nectarous Deluge of Doom', result = '123,456', kind = 'hurt', at = -90000}
    end
    local d = {tp = 3000, mpp = 100, now = 50, note = ('waiting for something long '):rep(5), acts = acts, moves = moves, debuffs = many, more = 12, hpp = 100,
        foe = 'An Enemy With A Very Long Name Indeed', doing = {name = 'Nectarous Deluge of Doom', on = 'on Somebody'}, chain = {name = 'Fusion', step = 2, go = 4.2, links = links}}
    local L = lines(plain(fightbox.text({on = true, job = 'WAR/SAM'}, d)))
    same(#L, 13, 'lines')
    for i = 2, 8 do
        check(#L[i] <= WIDE, 'too wide: ' .. L[i])
        same(L[i]:sub(31, 35) .. L[i]:sub(66, 70), '  |    |  ', 'line ' .. i)
    end
    check(L[2]:find('100%%  %+12'), L[2]) check(L[8]:find('%+4 more'), L[8]) check(L[13]:find('%+6 more'), L[13])
    d.debuffs, d.moves, d.acts, d.chain, d.note, d.doing = {}, {}, {}, nil, '', nil
    same(#lines(plain(fightbox.text({on = true, job = 'WAR/SAM'}, d))), 13, 'with nothing in it')
end)
