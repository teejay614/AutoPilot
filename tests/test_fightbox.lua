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
    ap('on') ap('overlay full') ap('overlay fight tall') ap('sc auto')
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

-- The scoreboard, with names and damage in it.
local displays = require('lib/displays')
local function board(list)
    ap('show scoreboard on') play(3)
    local env = displays.find('scoreboard').env
    env.dps_db:reset()
    for name, damage in pairs(list) do env.dps_db:add_damage('Test Crab', name, damage) end
    play(2)
end
local function its_own() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('Name +DPS') then return true end end return false end

test('the wide strip: everything in eight lines, with the scoreboard, in a box of its own', function()
    begin('WAR', 'SAM')
    board({Tester = 2197000, ['Skillchain (Tes)'] = 1064000, Buddy = 9500})
    has('DAMAGE') has('Tester     67%  2.20M') check(not its_own(), 'the scoreboard is there twice')
    same(#lines(window()), 19, 'lines of the tall one')
    ap('overlay fight wide') play(1)
    end_ws(BUDDY, 'Upheaval', mob.id) play(1)
    same(#lines(window()), 8, 'lines')
    has('SC (Tes)   33%  1.06M') has('SKILLCHAIN 1  WAIT') has('| Fusion, Compression') has("King's Justice Lv.3 Light")
    local count = 0
    for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('AutoPilot ', 1, true) then count = count + 1 end end
    same(count, 1, 'windows')
    check(select(2, browse('GET', '/state')):find('\noverlay\t[^\n]*\t0\n'), 'the page')
    same(browse('POST', '/overlay', 'fight tall'), 200, 'from the page') play(1)
    has('YOU  TP') same(#lines(window()), 19, 'tall again')
    ap('overlay fight off') play(3)
    check(its_own(), 'the scoreboard did not come back')
    ap('overlay fight wide') play(2)
    check(not its_own(), 'twice again')
    ap('off') play(3)
    check(its_own(), 'not there with Auto off')
    ap('on') ap('show scoreboard off') play(2)
    hasnt('DAMAGE') hasnt('HEALS') has('SKILLCHAIN')
end)

test('who heals, under the damage', function()
    begin('WAR', 'SAM')
    board({Tester = 9000, Buddy = 8000, Third = 7000, Fourth = 6000})
    ap('overlay fight wide') play(1)
    has('DAMAGE') has('Third') hasnt('Fourth') has('HEALS')
    local env, count = displays.find('scoreboard').env, #lines(window())
    add_mob({id = 7001, name = 'Passerby', spawn_type = 1, is_npc = false})
    local function cures(from, to, hp, message) end_cast(from, 'Cure IV', to, message or 7, hp) end
    env.dps_clock.clock = 100
    cures(BUDDY, ME, 12000) cures(ME, BUDDY, 500) play(1)
    check(window():find('Buddy +%d+  12%.0k'), window()) check(window():find('Tester +%d+ +500'), window())
    cures(BUDDY, 7001, 90000) cures(mob.id, mob.id, 90000) cures(BUDDY, ME, 90000, 2) -- a stranger, the enemy itself, and a spell that is no heal
    act(BUDDY, 5, 4112, BUDDY, {message = 24, param = 90000}) play(1) -- a potion
    check(window():find('Buddy +%d+  12%.0k'), 'it counted too much: ' .. window())
    cures(7001, ME, 30000) play(1) -- somebody passing by who heals you
    check(window():find('Passerby +%d+  30%.0k'), window()) check(not window():find('Tester +%d+ +500'), 'more than two')
    same(#lines(window()), count, 'lines, or it jumps')
    ap('overlay fight tall') play(1)
    check(window():find('Passerby +%d+  30%.0k'), window())
    ap('scoreboard reset') play(1)
    has('HEALS') hasnt('Passerby')
    ap('show scoreboard off') play(1)
end)

test('the wide strip says what to burst, and starts on top of the chat', function()
    begin('WAR', 'SAM') ap('overlay fight wide')
    end_ws(BUDDY, 'Upheaval', mob.id) play(4)
    act(BUDDY, 3, id_of('weapon_skills', "King's Justice"), mob.id, {message = 185, param = 1, has_add_effect = true, add_effect_message = 288, add_effect_param = 1}) play(1)
    check(window():find('MB %d+s Fire, Wind, Thunder, Light'), window())
    begin('WHM', 'SCH') ap('overlay fight wide')
    end_ws(BUDDY, 'Upheaval', mob.id) play(4)
    act(BUDDY, 3, id_of('weapon_skills', "King's Justice"), mob.id, {message = 185, param = 1, has_add_effect = true, add_effect_message = 288, add_effect_param = 1}) play(1)
    check(window():find('MAGIC BURST  %d%.%ds'), window()) has('Fire, Wind, Thunder, Light')
    local at = fightbox.place({ui_x_res = 1920, ui_y_res = 1080})
    check(at.x > 130 and at.x + fightbox.LETTERS * 7.55 + 4 < 1558 and at.y + 8 * 16 + 4 < 930, 'it covers the menu, the equipment or the chat: ' .. at.x .. ', ' .. at.y)
    same(fightbox.place({ui_x_res = 800, ui_y_res = 600}).x, 4, 'on a small screen')
end)

test('the points an hour are on the first line, and not in a box of their own', function()
    local function gain(id, n) local p = '\0\0\0\0' .. bytes(ME, 4) .. bytes(0, 8) .. bytes(n, 4) .. bytes(0, 4) .. bytes(id, 2) .. '\0\0' fire('incoming chunk', 0x02D, p, p, false, false) end
    local function own() for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('^Points ') then return true end end return false end
    begin('WAR', 'SAM') ap('overlay fight wide') ap('show points on') play(3)
    hasnt('/hr')
    gain(809, 500) gain(371, 100) play(2)
    has('Exemplar .../hr') has('Limit .../hr') hasnt('Capacity')
    for _ = 1, 10 do play(12) gain(809, 100) end
    play(1)
    check(lines(window())[1]:find('WAR/SAM     Exemplar %d+%.%dk/hr'), window()) check(not own(), 'its own box is there too')
    ap('overlay fight off') play(3)
    check(own(), 'its own box did not come back')
    ap('overlay fight tall') play(3)
    has('Exemplar ') check(not own(), 'its own box with the tall one')
    ap('show points off') play(1) hasnt('/hr')
end)

-- What Buddy has on them, packet 0x076.
local function ill(buffs)
    local low = {}
    for i = 1, 32 do low[i] = string.char(buffs[i] or 255) end
    local out = string.char(0x76, 0, 0, 0) .. bytes(BUDDY, 4) .. bytes(BUDDY, 4) .. ('\0'):rep(8) .. table.concat(low)
    fire('incoming chunk', 0x076, out .. ('\0'):rep(0xF4 - #out), '', false)
end
local function its_party() for _, b in pairs(boxes) do if b.shown and b.text and plain(b.text):find('^Party debuffs') then return true end end return false end

test('the debuffs on your party, in both shapes, and not in a box of their own', function()
    begin('WAR', 'SAM') ap('overlay party on')
    ill({}) play(1)
    for _, shape in ipairs({'wide', 'tall'}) do
        ap('overlay fight ' .. shape) ill({}) play(1)
        local count = #lines(window())
        has('PARTY DEBUFFS') hasnt('Silence')
        ill({6, 3}) play(1)
        check(window():find('Buddy +Silence, Poison'), window()) check(not its_party(), 'its own box is there too')
        same(#lines(window()), count, 'lines, or it jumps')
    end
    ap('off') play(1)
    check(its_party(), 'its own box is not there with Auto off')
    ap('on') play(1) check(not its_party(), 'still there with Auto on')
    ap('overlay fight off') play(1)
    check(its_party(), 'its own box did not come back')
    ap('overlay party off') ill({})
end)

test('the wide one moves left once for the party, unless you dragged it', function()
    local screen = {ui_x_res = 1920, ui_y_res = 1080}
    local new = fightbox.place(screen).x
    local s = {strip_box = {pos = {x = 481, y = 792}}}
    same(fightbox.widen(s, screen), new, 'where it started before') check(new < 481, 'not to the left')
    same(fightbox.widen(s, screen), nil, 'only once')
    same(fightbox.widen({strip_box = {pos = {x = 300, y = 792}}}, screen), nil, 'you dragged it')
    same(fightbox.widen({strip_box = {pos = {x = new, y = 792}}}, screen), nil, 'somebody new')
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
    d.party = {}
    for i = 1, 6 do d.party[i] = {name = 'Averylongname', effects = {{name = 'Magic Atk. Down', danger = true}, {name = 'Magic Def. Down', cure = true, aura = true}, {name = 'Poison'}}} end
    local L = lines(plain(fightbox.text({on = true, job = 'WAR/SAM'}, d)))
    same(#L, 16, 'lines')
    for i = 10, 11 do check(#L[i] <= WIDE, 'too wide: ' .. L[i]) end
    check(L[11]:find('%+%d more$'), L[11])
    for i = 2, 8 do
        check(#L[i] <= WIDE, 'too wide: ' .. L[i])
        same(L[i]:sub(31, 35) .. L[i]:sub(66, 70), '  |    |  ', 'line ' .. i)
    end
    check(L[2]:find('100%%  %+12'), L[2]) check(L[8]:find('%+4 more'), L[8]) check(L[16]:find('%+6 more'), L[16])
    d.scores = {}
    for i = 1, 5 do d.scores[i] = {name = 'Averyveryverylongname', share = 100, total = '999.99M'} end
    d.heals = {}
    for i = 1, 3 do d.heals[i] = {name = 'Averyveryverylongname', a_second = '999.9k', total = '999.99M'} end
    d.points = {{'Exemplar 88.2k/hr', 'ML 24 in 2h 10m'}, {'Capacity 999.9k/hr', '500 job points'}, {'Limit 999.9k/hr', '12/30 merits'}, {'Exp 999.9k/hr', 'level 99 in 12h 10m'}}
    d.chain.magic, d.chain.elements = 9, 'Fire, Wind, Thunder, Light'
    L = lines(plain(fightbox.text({on = true, job = 'WAR/SAM'}, d, true)))
    same(#L, 8, 'lines of the wide one')
    check(L[1]:find('ML 24 in 2h 10m') and #L[1] <= fightbox.LETTERS, L[1])
    for i = 2, 8 do
        check(#L[i] <= fightbox.LETTERS, 'too wide: ' .. L[i])
        for _, at in ipairs({29, 60, 82, 112, 136}) do same(L[i]:sub(at, at + 2), ' | ', 'line ' .. i .. ', letter ' .. at .. ': ' .. L[i]) end
    end
    L = lines(plain(fightbox.text({on = true, job = 'WAR/SAM'}, d)))
    same(#L, 19, 'lines of the tall one with the scoreboard') check(L[1]:find('ML 24') and #L[1] <= WIDE, L[1])
    for i = 13, 19 do same(L[i]:sub(66, 70), '  |  ', 'line ' .. i) end
    d.scores = nil
    d.debuffs, d.moves, d.acts, d.chain, d.note, d.doing, d.party = {}, {}, {}, nil, '', nil, {}
    same(#lines(plain(fightbox.text({on = true, job = 'WAR/SAM'}, d))), 16, 'with nothing in it')
end)
