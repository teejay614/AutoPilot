-- The fight window: lib/fightbox.lua, and its tick in lib/mainbox.lua.
local fightbox = require('lib/fightbox')
start_addon()
require('lib/everyjob').set('offhides', false) -- so what comes back with Auto off can be seen. tests/test_displays.lua has it on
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
local strip = require('lib/strip')
-- What a strip says: its first line, and its columns beside each other, here with | between them.
local function joined(what)
    local L, at = {plain(what.first)}, 1
    for n, c in ipairs(what.columns) do
        local i = 0
        for line in (plain(c.text) .. '\n'):gmatch('(.-)\n') do
            i = i + 1
            if i == 1 then at = math.max(at, #L[1]) end
            if line ~= ' ' or i > 1 then
                check(#line <= c.letters or line == ' ', 'too wide: ' .. line)
                if i == 1 then L[1] = L[1] .. ' | ' .. line else L[i] = (L[i] and L[i] .. ' | ' or '') .. ('%-' .. c.letters .. 's'):format(line) end
            end
        end
    end
    return table.concat(L, '\n')
end
local function window()
    if strip.now() then return joined(strip.now()) end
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

test('when an enemy dies, what it did goes away', function()
    begin('WAR', 'SAM')
    lands('Big Scissors', ME, {message = 185, param = 339}) play(1) has('Big Scissors')
    mob.hpp = 0
    fire('incoming chunk', 0x029, string.char(0x29, 0, 0, 0) .. bytes(ME, 4) .. bytes(mob.id, 4) .. bytes(0, 12) .. bytes(6, 2) .. bytes(0, 2), '', false, false)
    play(1) hasnt('Big Scissors')
    stop_fighting() game.target = nil play(1) has('NO ENEMY') hasnt('Big Scissors')
    mob.hpp = 100 fight(mob) play(1) has('TEST CRAB') hasnt('Big Scissors') -- another one with the same id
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
    has('DAMAGE     DPS  Total') check(window():find('Tester +%S+  2%.20M'), window()) check(not its_own(), 'the scoreboard is there twice')
    same(#lines(window()), 19, 'lines of the tall one')
    ap('overlay fight wide') play(1)
    end_ws(BUDDY, 'Upheaval', mob.id) play(1)
    same(#lines(window()), 8, 'lines')
    check(window():find('SC %(Tes%) +%S+  1%.06M'), window()) has('SKILLCHAIN step 1 WAIT') has('| Fusion, Compression') has("King's Justice 3 Light")
    local count = 0
    for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('AutoPilot ', 1, true) then count = count + 1 end end
    same(count, 1, 'windows')
    check(select(2, browse('GET', '/state')):find('\noverlay\t[^\n]*\t0\t1\t1\t1\t1\twide\t5\t0\t0\n'), 'the page')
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
    has('DAMAGE') has('Fourth') has('TAKEN       /s  Total') has('HEALS      HPS  Total')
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
    check(window():find('MB %d+s Fire, Wind, Thunder'), window())
    begin('WHM', 'SCH') ap('overlay fight wide')
    end_ws(BUDDY, 'Upheaval', mob.id) play(4)
    act(BUDDY, 3, id_of('weapon_skills', "King's Justice"), mob.id, {message = 185, param = 1, has_add_effect = true, add_effect_message = 288, add_effect_param = 1}) play(1)
    check(window():find('MAGIC BURST  %d%.%ds'), window()) has('Fire, Wind, Thunder, Light')
    local at = strip.start({ui_x_res = 1920, ui_y_res = 1080}, fightbox.LETTERS, true)
    check(at.x >= 128 and at.x + fightbox.LETTERS * 7.55 + 8 + 128 <= 1780 and at.y + 8 * 16 + 4 < 930, 'it covers the menu, the party or the chat: ' .. at.x .. ', ' .. at.y)
    same(strip.start({ui_x_res = 800, ui_y_res = 600}, fightbox.LETTERS, true).x, 4, 'on a small screen')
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
        check(window():find(shape == 'wide' and 'Buddy +Silence %+1' or 'Buddy +Silence, Poison'), window()) check(not its_party(), 'its own box is there too')
        same(#lines(window()), count, 'lines, or it jumps')
    end
    ap('off') play(1)
    check(its_party(), 'its own box is not there with Auto off')
    ap('on') play(1) check(not its_party(), 'still there with Auto on')
    ap('overlay fight off') play(1)
    check(its_party(), 'its own box did not come back')
    ap('overlay party off') ill({})
end)

test('who takes the damage: from enemies only', function()
    begin('WAR', 'SAM') board({Tester = 9000}) ap('overlay fight wide')
    displays.find('scoreboard').env.dps_clock.clock = 100
    lands('Big Scissors', ME, {message = 185, param = 1500}) lands('Big Scissors', BUDDY, {message = 185, param = 400})
    end_ws(ME, 'Upheaval', mob.id, {param = 99999}) play(1)
    check(window():find('Tester +1%d +1500'), window()) check(window():find('Buddy +%d +400'), window())
    ap('scoreboard reset') play(1) check(not window():find('Buddy +%d +400'), 'it did not start again')
    ap('show scoreboard off') play(1)
end)

local small = require('lib/smallbox')
test('the small one: only how you keep up, your party and the enemy, always as wide and as high', function()
    begin('WAR', 'SAM') board({Tester = 9000, Buddy = 10000, ['Skillchain(Tes)'] = 50000}) ap('overlay fight small') play(1)
    displays.find('scoreboard').env.dps_clock.clock = 10 play(1)
    local function says(words) check(plain(small.now().text):find(words), 'no "' .. words .. '" in:\n' .. plain(small.now().text)) end
    local function size()
        local L = lines(plain(small.now().text))
        same(#L, 5, 'lines') same(#L[5], 51, 'letters across, with the dot')
        for _, l in ipairs(L) do check(#l <= 51, 'too wide: ' .. l) end
    end
    says('DAMAGE  %d+ a second  2nd of 2  top [%d,]+\n') says('PARTY   fine') says('ENEMY   %-') size()
    check(window() == '', 'another one is there too:\n' .. window())
    for _, name in ipairs({'Big Scissors', 'Metallic Body', 'Bubble Shower', 'Big Scissors'}) do lands(name, ME, {message = 185, param = 339}) play(1) end
    says('ENEMY   Big Scissors +339 +%ds\n +Bubble Shower +339 +%ds\n +Metallic Body') size()
    starts('Bubble Shower') play(0.5) says('ENEMY   Bubble Shower +on you +now\n +Big Scissors') size()
    board({Tester = 100, Buddy = 10000}) play(1) check(small.now().text:find('\\cs%(255,200,90%)%d+ a second'), 'not yellow when you fall behind')
    board({Tester = 90000, Buddy = 10000}) play(1) says('1st of 2  you lead')
    local d = {moves = {}, party = {}, now = 0}
    for i = 1, 6 do d.party[i] = {name = 'Averyverylongname', effects = {{name = 'Magic Attack Down'}, {name = i == 4 and 'Petrification' or 'Poison', danger = i == 4, cure = true}}} end
    d.party[4].name, d.mine = 'Stuck', {a_second = 99999, place = 18, of = 18, top = 99999}
    for i, l in ipairs(lines(plain(table.concat(small.parts({on = true, job = 'WAR/SAM'}, d), '\n')))) do check(#l <= 51, 'too wide: ' .. l) if i == 2 then check(l:find('^PARTY   Stuck Petrif'), l) check(l:find('more$'), l) end end
    ap('off') play(1) says('^AutoPilot OFF') same(small.now().pop, nil, 'the pop-up with Auto off')
    ap('on') ap('overlay fight wide') play(1) same(small.now(), nil, 'gone with the wide one') has('TEST CRAB')
    ap('show scoreboard off') play(1)
end)

test('the skillchain comes up with the small one, and goes a few seconds after it is over', function()
    begin('WAR', 'SAM') ap('overlay fight small') play(1)
    same(small.now().pop, nil, 'there is none')
    end_ws(BUDDY, 'Upheaval', mob.id) play(0.5)
    check(plain(small.now().pop):find('^SKILLCHAIN step 1  WAIT %d%.%d\nFusion'), small.now().pop) check(plain(small.now().pop):find("Next +King's Justice +Light"), small.now().pop)
    check(shown('SKILLCHAIN step 1'), 'not on the screen')
    local waited = 0
    while not small.now().pop:find('over', 1, true) and waited < 30 do play(0.5) waited = waited + 0.5 end
    check(waited < 30, 'it is never over')
    play(3.5) check(small.now().pop, 'gone too soon') play(2.5) same(small.now().pop, nil, 'after 5 seconds') check(not shown('SKILLCHAIN step 1'), 'still on the screen')
    ap('overlay popup 0') check(said('stays 0 seconds')) same(small.stays(), 0, 'seconds') ap('overlay popup 99') same(small.stays(), 60, 'seconds') play(1)
    check(select(2, browse('GET', '/state')):find('\noverlay\t[^\n]*\tsmall\t60\t0\t0\n'), 'the page')
    same(browse('POST', '/overlay', 'popup 5'), 200, 'from the page') same(small.stays(), 5, 'seconds')
    ap('overlay move') play(0.5) check(small.now().pop, 'no example to drag') ap('overlay move') play(0.5) same(small.now().pop, nil, 'the example stays')
    for _, screen in ipairs({{1920, 1080}, {2560, 1440}, {800, 600}}) do
        for _, at in ipairs({small.start({ui_x_res = screen[1], ui_y_res = screen[2]}), small.start_chain({ui_x_res = screen[1], ui_y_res = screen[2]})}) do
            check(at.x >= 0 and at.x < screen[1] - 250 and at.y >= 0 and at.y < screen[2] - 150, screen[1] .. ': ' .. at.x .. ', ' .. at.y)
        end
    end
    ap('overlay fight wide')
end)

test('damage taken and heals can each be left out', function()
    begin('WAR', 'SAM') board({Tester = 9000}) ap('overlay fight wide') play(1)
    local columns = #strip.now().columns
    has('TAKEN') has('HEALS')
    ap('overlay fight taken') play(1) hasnt('TAKEN') has('HEALS') has('DAMAGE') same(#strip.now().columns, columns, 'columns with heals')
    ap('overlay fight heals') play(1) hasnt('TAKEN') hasnt('HEALS') has('DAMAGE') same(#strip.now().columns, columns - 1, 'columns without both')
    check(select(2, browse('GET', '/state')):find('\noverlay\t[^\n]*\t0\t0\twide\t5\t0\t0\n'), 'the page')
    ap('overlay fight tall') play(1) has('DAMAGE') hasnt('HEALS')
    ap('overlay fight heals') play(1) has('HEALS')
    ap('overlay fight wide') ap('overlay fight taken') play(1) has('TAKEN') has('HEALS')
    ap('show scoreboard off') play(1)
end)

test('your gear and equipment are in the wide one, and their own boxes come back without it', function()
    local gearswap, real = require('lib/gearswap'), nil
    real, gearswap.look = gearswap.look, function() return {weapon = 'Chango', modes = {{'TH', 'None'}, {'Gear', 'DT'}}, stats = {
        '\\cs(150,150,150)DT         \\crPDT \\cs(130,190,255)50%\\cr  MDT \\cs(255,255,255)41.5%\\cr',
        '\\cs(150,150,150)Haste      \\cr\\cs(150,150,150)Equip \\cr\\cs(255,160,60)38%\\cr\\cs(150,150,150)  Spell \\cr\\cs(255,255,255)29%\\cr\\cs(150,150,150)  JA \\cr\\cs(255,255,255)10%\\cr',
        '\\cs(150,150,150)Per tick   \\cr\\cs(150,150,150)HP \\cr\\cs(255,255,255)+10\\cr  \\cs(150,150,150)MP \\cr\\cs(150,150,150)+0\\cr  \\cs(150,150,150)TP \\cr\\cs(255,255,255)+5\\cr',
        '\\cs(150,150,150)Hit        \\cr\\cs(130,190,255)95%   \\cr\\cs(150,150,150)Acc \\cr\\cs(255,255,255)1597  \\cr\\cs(150,150,150)Att \\cr\\cs(255,255,255)3666\\cr',
        '\\cs(150,150,150)Crit       \\cr\\cs(255,255,255)50%\\cr',
        '\\cs(150,150,150)Double     \\cr\\cs(255,255,255)93%   \\cr\\cs(150,150,150)Triple \\cr\\cs(255,255,255)4%\\cr'}} end
    begin('WAR', 'SAM') ap('show gear on') play(3) ap('overlay fight wide') play(1)
    for _, words in ipairs({'GEAR Chango', 'TH None DT', 'PDT 50% MDT 41.5%', 'Haste 38% 29% 10%', 'HP+10 MP+0 TP+5', 'Hit 95% Crit 50%', 'DA 93% TA 4%', 'Acc 1597 Att 3666'}) do has(words) end
    check(strip.now().columns[#strip.now().columns].text:find('\\cs(255,160,60)38%', 1, true), 'without its colour')
    same(#lines(window()), 8, 'lines')
    check(gearswap.in_strip, 'its own box is there too')
    local function sections() -- a line between them, in the box and in order
        local n = #strip.now().columns
        local box = strip.boxes()[n]
        same(table.concat(strip.now().columns[n].cuts, ' '), '2 5', 'the lines after which a section ends')
        same(#box.cuts, 2, 'lines across it') check(box.y < box.cuts[1] and box.cuts[1] < box.cuts[2] and box.cuts[2] < box.y + box.high, 'they are outside it')
        for i = 1, n - 1 do same(#strip.boxes()[i].cuts, 0, 'a line across another box') end
    end
    sections() ap('overlay fight apart') play(1) sections() ap('overlay fight apart') play(1)
    local env = displays.find('gear').env
    check(env.place().x > 1000 and env.place() ~= env.settings.pos, 'the equipment is not in it')
    ap('overlay fight equipment') play(1) check(env.place() == env.settings.pos, 'the equipment did not go back')
    ap('overlay fight equipment') ap('overlay fight gear') play(1) hasnt('GEAR') check(not gearswap.in_strip, 'its own box did not come back')
    ap('overlay fight gear') ap('off') play(1)
    check(not gearswap.in_strip and env.place() == env.settings.pos, 'with Auto off')
    ap('on') ap('overlay fight tall') play(1)
    check(not gearswap.in_strip and env.place() == env.settings.pos, 'with the tall one')
    gearswap.look = real ap('show gear off') play(1)
end)

test('every line of a column starts at the same place, and it is always as wide', function()
    begin('WAR', 'SAM') ap('overlay fight wide') play(1)
    local function look()
        local across = strip.letters(strip.now().columns)
        for n, c in ipairs(strip.now().columns) do
            local i = 0
            for line in (plain(c.text) .. '\n'):gmatch('(.-)\n') do i = i + 1 check(not line:find('|', 1, true), 'a | in column ' .. n .. ' line ' .. i) end
            same(i, 8, 'lines of column ' .. n)
        end
        return across
    end
    local before = look()
    end_ws(BUDDY, 'Upheaval', mob.id) play(1) has('SKILLCHAIN step 1')
    same(look(), before, 'letters across, with a skillchain')
end)

-- Every box is apart from the others: none over another, and none that touch.
local function apart(list)
    for i, a in ipairs(list) do
        check(a.wide > 20 and a.high > 10, 'box ' .. i .. ' is ' .. a.wide .. ' by ' .. a.high)
        for n = i + 1, #list do
            local b = list[n]
            check(a.x + a.wide < b.x or b.x + b.wide < a.x or a.y + a.high < b.y or b.y + b.high < a.y, 'box ' .. i .. ' touches box ' .. n)
        end
    end
end

test('the wide one has a box around each column and its first line, and they go with it', function()
    begin('WAR', 'SAM') ap('overlay fight wide') play(1)
    local list = strip.boxes()
    same(#list, #strip.now().columns + 1, 'boxes') apart(list)
    local first, left = list[#list], list[1]
    same(first.x, left.x, 'left edge')
    for i, c in ipairs(strip.now().columns) do -- your gear goes beside the first line, and the others below it
        same(list[i].y, c.top and first.y or left.y, 'top of column ' .. i)
        check(math.abs(list[i].y + list[i].high - left.y - left.high) <= 1, 'bottom of column ' .. i)
        if not c.top then check(list[i].x + list[i].wide <= first.x + first.wide + 1, 'column ' .. i .. ' goes past the first line') end
    end
    ap('off') play(1) same(#strip.boxes(), 1, 'boxes with Auto off')
    ap('on') ap('overlay fight tall') play(1) same(#strip.boxes(), 0, 'boxes with the tall one') ap('overlay fight wide') play(1)
end)

test('each box of the wide one on its own: you drag one, and the others stay', function()
    begin('WAR', 'SAM') ap('overlay fight wide') play(1)
    local function at(key) -- where its box is
        for i, c in ipairs(strip.now().columns) do if c.key == key then return strip.boxes()[i] end end
    end
    local together = at('foe').x .. ' ' .. at('foe').y
    ap('overlay fight apart') play(1)
    apart(strip.boxes())
    same(at('foe').x .. ' ' .. at('foe').y, together, 'where it starts')
    check(select(2, browse('GET', '/state')):find('\noverlay\t[^\n]*\twide\t5\t1\t0\n'), 'the page')
    -- the pretend game knows where a text is now, so the mouse can take one
    local text, spots = windower.text, {}
    local set, get, size = text.set_location, text.get_location, text.get_extents
    text.set_location = function(name, x, y) spots[name] = {x, y} return set(name, x, y) end
    text.get_location = function(name) return unpack(spots[name] or {-999, -999}) end
    text.get_extents = function() return 100, 20 end
    play(1)
    local first, you = strip.boxes()[#strip.boxes()], at('you').x .. ' ' .. at('you').y
    local x, y = at('foe').x + 10, at('foe').y + 10
    fire('mouse', 1, x, y, 0, false) fire('mouse', 0, x - 50, y - 300, 0, false) fire('mouse', 2, x - 50, y - 300, 0, false)
    text.set_location, text.get_location, text.get_extents = set, get, size
    play(1)
    local now = (x - 60) .. ' ' .. (y - 310)
    same(at('foe').x .. ' ' .. at('foe').y, now, 'after you dragged it')
    same(at('you').x .. ' ' .. at('you').y, you, 'another one')
    same(strip.boxes()[#strip.boxes()].y, first.y, 'the first line')
    ap('overlay fight apart') play(1) same(at('foe').x .. ' ' .. at('foe').y, together, 'together again') apart(strip.boxes())
    require('lib/everyjob').set('offhides', true)
    ap('overlay fight apart') ap('off') play(1) same(#strip.boxes(), 1, 'boxes with Auto off')
    require('lib/everyjob').set('offhides', false)
    ap('on') play(1) same(at('foe').x .. ' ' .. at('foe').y, now, 'the next time')
    ap('overlay fight apart') play(1)
end)

test('on their own, your points have a small box and the first line is short', function()
    local function gain(id, n) local p = '\0\0\0\0' .. bytes(ME, 4) .. bytes(0, 8) .. bytes(n, 4) .. bytes(0, 4) .. bytes(id, 2) .. '\0\0' fire('incoming chunk', 0x02D, p, p, false, false) end
    local function at(key) for i, c in ipairs(strip.now().columns) do if c.key == key then return c, strip.boxes()[i] end end end
    begin('WAR', 'SAM') ap('overlay fight wide') ap('show points on') play(3) gain(809, 500) gain(371, 100) play(2)
    check(not at('points'), 'a box of their own in the strip') check(plain(strip.now().first):find('/hr'), 'not on the first line')
    ap('overlay fight apart') play(2)
    local c, box = at('points')
    check(c, 'no box') check(not plain(strip.now().first):find('/hr'), 'still on the first line')
    check(c.text:find('POINTS') and c.text:find('Exemplar') and c.text:find('Limit'), c.text)
    same(select(2, c.text:gsub('\n', '')), c.lines, 'lines') -- with the empty one beside the first line
    check(box.wide < 200, 'it is ' .. box.wide .. ' wide')
    apart(strip.boxes())
    ap('show points off') play(1) check(not at('points'), 'points are off') apart(strip.boxes())
    ap('overlay fight apart') play(1)
end)

test('arranging the boxes: a row above the chat, the rest at the left edge, and back again', function()
    begin('WAR', 'SAM') ap('overlay fight wide') play(1)
    local function places() local out = {} for i, c in ipairs(strip.now().columns) do local b = strip.boxes()[i] out[c.key] = b.x .. ' ' .. b.y end return out end
    local function at(key) for i, c in ipairs(strip.now().columns) do if c.key == key then return strip.boxes()[i] end end end
    local function page(n) return select(2, browse('GET', '/state')):find('\noverlay\t[^\n]*\t' .. n .. '\n') end
    ap('overlay move on') play(1) -- shows the empty ones too
    local was = places()
    check(page(0), 'there is something to go back to')
    ap('overlay arrange') play(1)
    check(page(1), 'the page has no way back')
    apart(strip.boxes())
    same(at('you').y, at('foe').y, 'one row') same(at('foe').y, at('debuffs').y, 'one row')
    check(at('you').x < at('foe').x and at('foe').x < at('debuffs').x, 'the order of the row')
    check(at('party').x > at('debuffs').x and at('party').y == at('you').y, 'party debuffs are not at the end of the row')
    ap('overlay arrange') play(1) -- twice doesn't lose the first places
    ap('overlay arrange back') play(1)
    local now = places()
    for key, p in pairs(was) do same(now[key], p, key .. ' after going back') end
    ap('overlay move off') play(1)
    clear() ap('overlay arrange back') check(said('nothing to go back to'), 'it does not say so')
end)

test('a box that grows goes up at the bottom of the screen, and stays put when you drag it', function()
    local lines = 7
    local function show() strip.show({first = 'AutoPilot', columns = {{key = 'party', text = ('PARTY\n'):rep(lines - 1) .. 'x', letters = 21, lines = lines}}}) return strip.boxes()[1] end
    begin('WAR', 'SAM') ap('overlay fight wide') play(1) ap('overlay arrange') play(1)
    local usual = show()
    lines = 15
    local more = show()
    same(more.y + more.high, usual.y + usual.high, 'its bottom edge') check(more.high > usual.high + 100, 'it did not grow')
    lines = 7 same(show().y, usual.y, 'after it got smaller again')
    strip.move('party', 300, 100, {pos = function() return 0, 0 end})
    usual = show() lines = 15 more = show()
    same(more.y, usual.y, 'its top edge at the top of the screen')
    ap('overlay arrange back') play(1)
end)

test('the Gear card names your weapon and what it is, as far as that fits', function()
    local function first(weapon, kind, same)
        local d = {tp = 0, now = 0, acts = {}, moves = {}, debuffs = {}, more = 0, gear = {weapon = weapon, kind = kind, modes = {{'TH', 'None'}}, stats = {}}}
        for _, c in ipairs(fightbox.strip({on = true, job = 'WAR/SAM'}, d, true, false, same).columns) do if c.key == 'gear' then return (plain(c.text):match('^[^\n]*')) end end
    end
    same(first('Chango', 'GAXE'), 'GEAR Chango (GAXE)', 'one that fits')
    same(first('Naegling', 'Sword'), 'Naegling (Sword)', 'without the word GEAR')
    same(first('Naegling', 'Sword', true), 'GEAR Naegling (Sword)', 'on a wide card')
    check(#first('Loxotic Mace +1', 'Club') <= 18 and first('Loxotic Mace +1', 'Club'):find('%(Club%)$'), first('Loxotic Mace +1', 'Club'))
    same(first('Unlocked'), 'GEAR Unlocked', 'without a weapon')
end)

test('what you are low on goes at the bottom of the Damage card', function()
    local function card(low, same, apart)
        local d = {tp = 0, now = 0, acts = {}, moves = {}, debuffs = {}, more = 0, scores = {{name = 'Tester', total = '10k', me = true}}, heals = false, hurt = false, low = low}
        for _, c in ipairs(fightbox.strip({on = true, job = 'WAR/SAM'}, d, apart ~= false, false, same).columns) do if c.key == 'damage' then return lines(plain(c.text)), c end end
    end
    local function item(name, count) return {name = name, count = count} end
    local L, c = card({item('Grape Daifuku', 0)}, true) -- the first line goes beside the first line of the strip, and is empty
    same(c.lines, 8, 'as high as the others') same(L[#L], 'out Grape Daifuku', 'the last line') same(L[#L - 1], 'RUNNING LOW', 'above it') check(L[3]:find('Tester'), 'no damage')
    L, c = card({item('A very long name of an item', 0), item('Two', 5), item('Three', 12), item('Four', 1), item('Five', 2)})
    same(L[#L], ' 12 Three +2', 'more than fit') for _, line in ipairs(L) do check(#line <= 21, 'too wide: ' .. line) end
    L, c = card({}) check(not table.concat(L):find('LOW'), 'with plenty of everything') same(c.lines, 7, 'lines')
    check(not table.concat((card({item('Grape Daifuku', 0)}, false, false))):find('LOW'), 'in the strip')
end)

test('the four biggest skillchains have a colour of their own, and the card says step', function()
    local function card(c)
        local d = {tp = 0, now = 0, acts = {}, moves = {}, debuffs = {}, more = 0, chain = c}
        for _, x in ipairs(fightbox.strip({on = true, job = 'WAR/SAM'}, d, true, false, true).columns) do if x.key == 'chain' then return x.text end end
    end
    local links = {{name = 'Upheaval', level = 4, result = 'Radiance', next = true}, {name = 'Full Break', level = 2, result = 'Distortion'}}
    local text = card({name = 'Light', step = 2, wait = 2.8, links = links})
    same(lines(plain(text))[2], 'CHAIN step 2  WAIT 2.8s', 'the first line') check(#lines(plain(text))[2] <= fightbox.SAME, 'too wide')
    check(text:find('\\cs%(255,240,130%)LIGHT'), text) check(text:find('\\cs%(255,240,130%)Radiance'), text)
    local d = {tp = 3000, mpp = 100, now = 50, note = 'x', more = 0, debuffs = {}, hpp = 50, foe = 'A Crab', acts = {{name = "King's Justice", result = '10,667', at = 35}, {name = 'Full Break', result = '', at = 1}},
        moves = {{name = 'Bubble Shower', result = 'STR Down', at = 30}, {name = 'Big Scissors', result = '466', at = 30}}, doing = {name = 'Mega Scissors', on = 'on You'}}
    local seen = ''
    for _, x in ipairs(fightbox.strip({on = true, job = 'WAR/SAM'}, d, true, false, true).columns) do
        for _, line in ipairs(lines(plain(x.text))) do check(#line <= fightbox.SAME, x.key .. ' is too wide: ' .. line) seen = seen .. line .. '\n' end
    end
    for _, what in ipairs({"15s King's Justice 10,667", 'Bubble Sho.* STR Down', '20s Big Scissors +466', 'Now Mega Scissors +on You'}) do check(seen:find(what), what .. ' is not in\n' .. seen) end
    check(card({name = 'Umbra', step = 4, go = 2, links = {}}):find('\\cs%(205,150,255%)UMBRA'), 'Umbra')
    check(card({name = 'Darkness', step = 3, burst = 5, elements = 'Ice'}):find('\\cs%(205,150,255%)DARKNESS'), 'the burst')
    check(not card({name = 'Light', step = 1, go = 2, links = {}}):find('LIGHT'), 'only what the first weaponskill has')
    local pop = require('lib/smallbox').chain({name = 'Darkness', step = 2, go = 3, links = {{name = 'Upheaval', result = 'Umbra', next = true}}})
    check(pop:find('205,150,255%)DARKNESS') and pop:find('205,150,255%)Umbra') and plain(pop):find('^SKILLCHAIN step 2'), pop)
end)

test('the card with the buffs of your party', function()
    local buffs = require('lib/partybuffs')
    local function member(name, id, ids, more) local m = {name = name, id = id, hpp = 100, status = {}} for _, b in ipairs(ids) do m.status[b] = true end for k, v in pairs(more or {}) do m[k] = v end return m end
    local function known(id) return id < 10 end
    local party = {member('Tester', 1, {33, 40, 41, 56}, {me = true}), member('Voido', 2, {580, 40, 41}), member('Frodobald', 3, {40, 41, 214}), member('Sylvie', 20, {40}), member('Far', 4, {33}, {ally = true}), member('Dead', 5, {}, {hpp = 0})}
    local b = buffs.look(party, known)
    local have = {} for i, x in ipairs(b.all) do have[i] = x[1] .. (x.some and '?' or '') end
    same(table.concat(have, ','), 'Haste?,Protect,Shell', 'what most have, and not all') same(b.sure, 3, 'who it knows')
    same(#b.list .. b.list[1].name .. table.concat(b.list[1].missing, ','), '1FrodobaldHaste', 'who misses one')
    local function card(x, extra)
        local d = {tp = 0, now = 0, acts = {}, moves = {}, debuffs = {}, more = 0, buffs = x, points = {{'Exemplar 24.9k/hr', 'ML 48 in 56h 26m'}, {'Limit 619.5k/hr', '75/75 merits'}}, points_first = extra}
        local out, got = fightbox.strip({on = true, job = 'WAR/SAM'}, d, true, false, true), {}
        for _, c in ipairs(out.columns) do got[c.key] = lines(plain(c.text)) end
        return got, plain(out.first)
    end
    local got, first = card(b)
    local text = table.concat(got.buffs, '|')
    check(text:find('PARTY BUFFS|Haste        Protect|Shell|Frodobald no Haste', 1, true), text)
    check(table.concat(card(buffs.look({party[1], party[2]}, known)).buffs, '|'):find('Haste        Protect|Shell| |', 1, true), 'nobody misses one')
    check(got.points and not first:find('Exemplar'), 'points not on their card')
    got, first = card(nil, true)
    check(not got.points and not got.buffs and first:find('ON  WAR/SAM +Exemplar 24.9k/hr  ML 48 in 56h 26m +Limit 619.5k/hr  75/75 merits'), first)
    local every = {} for id = 1, 640 do every[#every + 1] = id end
    party = {} for i = 1, 6 do party[i] = member('Averylongname', i, i == 6 and {} or i == 5 and {33} or every) end
    for _, line in ipairs(card(buffs.look(party, known)).buffs) do check(#line <= fightbox.SAME, 'too wide: ' .. line) end
    check(#card(buffs.look(party, known)).buffs <= 9, 'too high') check(table.concat(card(buffs.look(party, known)).buffs, '|'):find(' +%+%d+ more|'), 'how many more')
    check(table.concat(card(buffs.look({member('Tester', 1, {33}, {me = true})}, known)).buffs, '|'):find('|Haste| ', 1, true), 'alone')
end)

test('the card with the buffs: a job without MP does not miss Refresh', function()
    local function look(...)
        local party = {}
        for i, x in ipairs({...}) do party[i] = {name = x[1], id = i, job = x[1], hpp = 100, me = i == 1, status = x[2] and {[x[2]] = true} or {}} end
        local b, out = require('lib/partybuffs').look(party, function() return true end), {}
        for _, x in ipairs(b.all) do out[#out + 1] = x[1] .. (x.some and '?' or '') end
        for _, m in ipairs(b.list) do out[#out + 1] = m.name .. ' no ' .. table.concat(m.missing, ',') end
        return table.concat(out, ' ')
    end
    same(look({'WAR'}, {'WHM', 43}, {'RDM', 43}), 'Refresh', 'a Warrior')
    same(look({'WAR'}, {'SAM'}, {'THF'}, {'WHM', 43}), 'Refresh', 'one mage among fighters')
    same(look({'WAR', 196}, {'SAM', 196}), '', 'nobody with a use for it')
    same(look({'BLM'}, {'WHM', 43}, {'RDM', 43}), 'Refresh? You no Refresh', 'a Black Mage')
    same(look({'DRK'}, {'WHM', 196}, {'RDM', 196}), 'Ballad? You no Ballad', 'a Dark Knight')
    same(look({'WAR'}, {'WHM', 33}, {'RDM', 33}), 'Haste? You no Haste', 'what a Warrior does want')
    same(look({'WAR', 549}, {'GEO', 549}), 'Fury', 'geomancy')
    same(look({'WAR', 91}, {'GEO', 91}), 'Att+', 'the same from something else')
    for id, name in pairs({[550] = 'Barrier', [551] = 'Acumen', [552] = 'Fend', [553] = 'Precision', [554] = 'Voidance', [555] = 'Focus', [556] = 'Attunement', [580] = 'Haste'}) do
        same(look({'WAR', id}, {'GEO', id}), name, 'number ' .. id)
    end
end)

test('the two party cards have the full names', function()
    local function cards(one, two, same)
        local ills = {{name = one, effects = {{name = 'Slow'}}}, {name = two, effects = {{name = 'Magic Def. Down'}, {name = 'Poison'}}}}
        local d = {tp = 0, now = 0, acts = {}, moves = {}, debuffs = {}, more = 0, party = ills,
            buffs = {sure = 5, all = {{'Haste', some = true}}, list = {{name = one, missing = {'Refresh', 'March', 'Ballad'}}, {name = two, missing = {'Haste'}}}}}
        local text = ''
        for _, c in ipairs(fightbox.strip({on = true, job = 'WAR/SAM'}, d, true, false, same).columns) do
            if c.key == 'party' or c.key == 'buffs' then
                for _, line in ipairs(lines(plain(c.text))) do check(#line <= c.letters, 'too wide: ' .. line) text = text .. line .. '|' end
            end
        end
        return text
    end
    for _, same in ipairs({true, false}) do
        local text = cards('Frodobald', 'Frodobard', same)
        for _, what in ipairs({'Frodobald Slow', 'Frodobard ', 'Frodobald no Refresh', 'Frodobard no Haste'}) do check(text:find(what), what .. ' is not in ' .. text) end
        text = cards('Fifteenletterss', 'Tom', same)
        check(text:find('Fifteenletterss') and text:find('Tom'), text)
    end
end)

test('the points and the buffs are switched on with a command', function()
    begin() ap('overlay fight buffs') ap('overlay fight points') ap('overlay move on') play(2)
    local there for _, c in ipairs(require('lib/strip').now().columns) do there = there or c.key == 'buffs' end
    check(there, 'no card with buffs') check(select(2, browse('GET', '/state')):find('\ncards\t%d\t%d\t1\t1\t0\n'), 'the page')
    ap('overlay move off') ap('overlay fight buffs') ap('overlay fight points') ap('overlay fight apart') play(1)
end)

test('your points go in the order you get them, with your merits first', function()
    local points = require('lib/points')
    local was, now = points.source, 1000
    local function kind() return {total = 5, first = 0, log = {}, list = {}} end
    local state = {kinds = {['limit points'] = kind(), ['capacity points'] = kind(), ['exemplar points'] = kind()}, know = {merits = 75, most_merits = 75, job_points = 500, master = 47, ep = 1, ep_need = 1000}}
    local speed = points.speed
    points.source, points.speed = function() return state end, function() return 1000 end
    local out = {}
    for i, p in ipairs(points.brief(now)) do out[i] = p[1]:match('^%S+') end
    points.source, points.speed = was, speed
    same(table.concat(out, ' '), 'Merits Limit Capacity Exemplar', 'the order')
end)

test('what you are doing can go on the first line, in place of your card', function()
    local function strip_of(note, apart, points)
        local d = {tp = 0, now = 0, acts = {}, moves = {}, debuffs = {}, more = 0, party = {}, note = note, note_first = true, points_first = true, points = points, foe = 'Test Crab', hpp = 100, scores = {}}
        local out = fightbox.strip({on = true, job = 'WAR/SAM'}, d, apart, false, true)
        return plain(out.first), out.columns[1].key
    end
    local points = {{'Merits 75/75', ''}, {'Limit 909.5k/hr', ''}, {'Exemplar 36.6k/hr', 'ML 48 in 37h 42m'}}
    local first, key = strip_of('Building TP to 2000 for your chain, step 1: Full Break', true, points)
    check(first:find('ON  WAR/SAM     Now Building TP to 2000 +Merits 75/75 .*Exemplar 36.6k/hr  ML 48'), first) same(key, 'foe', 'the first card')
    local long = strip_of(('Very long words '):rep(9), true, points)
    same(#long, #first, 'your points moved') check(long:find('%.%. +Merits'), long)
    check(strip_of('Resting', true):find('Now Resting$'), 'without points')
    first, key = strip_of('Resting', false) check(not first:find('Now')) same(key, 'you', 'in one strip')
    begin('WAR', 'SAM') ap('overlay fight now') play(2)
    for _, c in ipairs(strip.now().columns) do check(c.key ~= 'you', 'your card is still there') end
    check(plain(strip.now().first):find('     Now '), strip.now().first) check(select(2, browse('GET', '/state')):find('\ncards\t%d\t%d\t%d\t%d\t1\n'), 'the page')
    ap('overlay fight now') ap('overlay fight apart') play(1)
end)

test('the cards stay with Auto off, when you keep your boxes then', function()
    local every = require('lib/everyjob')
    begin('WAR', 'SAM') ap('overlay fight wide') ap('overlay fight apart') ap('overlay fight now') play(2)
    local function cards() local t, n = {}, 0 for _, c in ipairs(strip.now().columns) do t[c.key], n = true, n + 1 end return t, n end
    local _, usual = cards()
    check(usual > 1, 'no cards with Auto on')
    ap('off') play(2)
    local t, n = cards()
    same(n, usual, 'how many with Auto off') check(t.foe and t.gear and not t.you, 'which ones')
    check(plain(strip.now().first):find('^AutoPilot OFF  WAR/SAM +//ap on to start'), strip.now().first)
    every.set('offhides', true) play(1)
    _, n = cards() same(n, 0, 'when your boxes go away with Auto off')
    every.set('offhides', false) ap('on') play(1) _, n = cards() same(n, usual, 'with Auto on again')
    ap('overlay fight now') ap('overlay fight apart') ap('off') play(1) _, n = cards() same(n, 0, 'in one strip it is one line')
    ap('on') play(1)
end)

test('all the cards the same size', function()
    begin('WAR', 'SAM') ap('overlay fight wide') play(1)
    ap('overlay move on') ap('overlay fight same') ap('overlay arrange') play(1) -- it puts each on its own too
    end_ws(BUDDY, 'Upheaval', mob.id) play(0.5)
    local list, chain = strip.boxes(), false
    check(#list > 5, 'not on their own') apart(list)
    for i, c in ipairs(strip.now().columns) do
        same(list[i].wide .. 'x' .. list[i].high, list[1].wide .. 'x' .. list[1].high, 'the size of ' .. c.key)
        chain = chain or c.key == 'chain'
        for line in (c.text .. '\n'):gmatch('(.-)\n') do check(#plain(line) <= fightbox.SAME, c.key .. ' is too wide: ' .. plain(line)) end
    end
    check(chain, 'no skillchain') check(8 * (fightbox.SAME * 7.55 + 12 + 3) <= 1650, 'eight do not fit beside each other')
    check(select(2, browse('GET', '/state')):find('\ncards\t1\t0\t0\t0\t0\n'), 'the page')
    ap('overlay fight same') play(1) check(strip.boxes()[1].wide ~= strip.boxes()[3].wide, 'still the same size')
    ap('overlay move off') ap('overlay arrange back') play(1) ap('overlay fight apart') play(1)
end)

test('a card with nothing in it goes away, and comes back where it was', function()
    local function keys(d, apart, example)
        local out = {}
        for i, c in ipairs(fightbox.strip({on = true, job = 'WAR/SAM'}, d, apart, example, true).columns) do out[i] = c.key end
        return table.concat(out, ' ')
    end
    local function nothing() return {tp = 0, now = 0, acts = {}, moves = {}, debuffs = {}, more = 0, party = {}, scores = {}, buffs = {all = {}, list = {}, sure = 1}} end
    same(keys(nothing(), true), 'you', 'nothing to show')
    same(keys(nothing(), true, true), 'you foe debuffs party damage taken chain buffs', 'while you place them')
    same(keys(nothing(), false), 'you foe debuffs party damage taken chain', 'in one strip, where a hole looks worse')
    local d = nothing()
    d.foe, d.hpp, d.party, d.low = 'Test Crab', 100, {{name = 'Tom', effects = {{name = 'Slow'}}}}, {{name = 'Shihei', count = 3}}
    same(keys(d, true), 'you foe party damage', 'with something in them')
    begin('WAR', 'SAM') ap('overlay fight wide') ap('overlay fight apart') play(1)
    local function at(key) for i, c in ipairs(strip.now().columns) do if c.key == key then return strip.boxes()[i].x .. ' ' .. strip.boxes()[i].y end end end
    local there = at('foe')
    check(there and not at('party'), 'the enemy, and no party debuffs') check(require('lib/strip').spots({pos = function() return 0, 0 end}):find('party='), 'its place is not known')
    stop_fighting() game.target = nil fire('zone change', 291, 291) ap('on') play(7) check(at('you') and not at('foe'), 'there without an enemy')
    fight(mob) play(1) same(at('foe'), there, 'its place')
    ap('overlay fight apart') play(1)
end)

test('the arranged boxes fit next to each other on every screen', function()
    local arrange, frames = require('lib/arrange'), require('lib/frames')
    for _, alike in ipairs({false, true}) do
    for _, size in ipairs({{1920, 1080}, {2560, 1440}, {3840, 2160}, {1600, 900}, {1366, 768}, {1280, 720}}) do
        local name, list = size[1] .. 'x' .. size[2], {}
        for key, p in pairs(arrange.places({ui_x_res = size[1], ui_y_res = size[2]}, 7.55, 15.5, fightbox.across(alike), alike)) do
            local wide = (key == 'first' and 24 or fightbox.across(alike)[key]) * 7.55
            list[#list + 1] = {key = key, x = p[1] - frames.BESIDE, y = p[2] - frames.ABOVE, right = p[1] + wide + frames.BESIDE, under = p[2] + arrange.tall(alike)[key] * 15.5 + frames.ABOVE}
        end
        same(#list, 12, 'boxes')
        for i, a in ipairs(list) do
            check(a.x >= 0 and a.y >= 0 and a.right <= size[1] - 130 and a.under <= size[2] - 140, a.key .. ' is off the screen or over the chat at ' .. name)
            for j = i + 1, #list do
                local b = list[j]
                check(a.right <= b.x or b.right <= a.x or a.under <= b.y + 1 or b.under <= a.y + 1, a.key .. ' is over ' .. b.key .. ' at ' .. name)
            end
        end
    end
    end
end)

test('on its own, the skillchain box is only there while there is one', function()
    local function at(key) for i, c in ipairs(strip.now().columns) do if c.key == key then return strip.boxes()[i] end end end
    begin('WAR', 'SAM') ap('overlay fight wide') play(1)
    check(at('chain'), 'gone from the strip') local there = at('chain').x .. ' ' .. at('chain').y
    ap('overlay fight apart') play(1)
    check(not at('chain'), 'there without a skillchain') check(at('damage') or at('you'), 'the others are gone too')
    end_ws(BUDDY, 'Upheaval', mob.id) play(0.5)
    check(at('chain'), 'not there with a skillchain') same(at('chain').x .. ' ' .. at('chain').y, there, 'its place')
    play(20) check(not at('chain'), 'still there after it')
    end_ws(BUDDY, 'Upheaval', mob.id) play(0.5)
    same(at('chain').x .. ' ' .. at('chain').y, there, 'its place the next time')
    play(20) ap('overlay move on') play(1) check(at('chain'), 'no example to drag')
    ap('overlay move off') play(1) check(not at('chain'), 'the example is still there')
    ap('overlay fight apart') play(1) check(at('chain'), 'not back in the strip')
end)

test('on their own, party debuffs and the elements to burst get the lines they need', function()
    local d = {tp = 0, acts = {}, moves = {}, debuffs = {}, more = 0, now = 0, note = '', party = {}, points = {{'Exemplar 88.2k/hr', 'ML 24 in 2h 10m'}, {'Exp .../hr', ''}},
        chain = {name = 'Radiance', step = 3, wait = 1, magic = 9, elements = 'Fire, Wind, Thunder, Light', links = {}}}
    local function column(key, apart) -- its lines, without the empty one
        for _, c in ipairs(fightbox.strip({on = true, job = 'WAR/SAM'}, d, apart).columns) do
            if c.key == key then
                local L = lines(plain(c.text)) table.remove(L, 1)
                same(#L, c.lines, 'lines of ' .. key)
                for _, line in ipairs(L) do check(#line <= c.letters, 'too wide: ' .. line) end
                return L, table.concat(L, '\n')
            end
        end
    end
    local breath = {'Silence', 'Paralysis', 'Poison', 'Blindness', 'Slow', 'Weight', 'Bio'}
    local function ill(n) local out = {} for i = 1, n do out[i] = {name = breath[(i - 1) % #breath + 1]} end return out end
    d.party = {{name = 'Buddy', effects = ill(7)}}
    local L, text = column('party', true)
    for _, name in ipairs(breath) do check(text:find(name, 1, true), 'no ' .. name .. ' in:\n' .. text) end
    same(#L, 7, 'as high as the others while it fits')
    L, text = column('party') check(text:find('Silence %+6'), text)
    for i = 1, 6 do d.party[i] = {name = 'Averylongname', effects = ill(7)} end
    L = column('party', true) check(#L > 15 and #L <= 21, #L .. ' lines')
    d.party = {{name = 'Buddy', effects = ill(32)}}
    L, text = column('party', true) check(text:find('%+%d+'), 'it does not say how many more:\n' .. text)
    L, text = column('chain', true) check(text:find('Light', 1, true) and not text:find('..', 1, true), text) same(#L, 8, 'lines')
    L, text = column('chain') check(text:find('..', 1, true), text) same(#L, 7, 'lines in the strip')
    d.chain = {name = 'Radiance', step = 3, burst = 5, elements = 'Fire, Wind, Thunder, Light'}
    L, text = column('chain', true) check(text:find('Light', 1, true), text)
    L, text = column('points', true) same(#L, 4, text) check(text:find('ML 24 in 2h 10m'), text)
end)

test('the small one has three boxes, and one for the skillchain while there is one', function()
    begin('WAR', 'SAM') ap('overlay fight small') play(1)
    local list, pop = small.boxes()
    same(#list, 3, 'boxes') same(#pop, 0, 'for a skillchain') apart(list)
    for i = 2, 3 do same(list[i].x .. ' ' .. list[i].wide, list[1].x .. ' ' .. list[1].wide, 'box ' .. i) end
    end_ws(BUDDY, 'Upheaval', mob.id) play(0.5)
    list, pop = small.boxes() same(#pop, 1, 'for a skillchain') apart({list[1], list[2], list[3], pop[1]})
    ap('off') play(1) list, pop = small.boxes() same(#list .. ' ' .. #pop, '1 0', 'with Auto off')
    ap('on') ap('overlay fight wide') play(1) list, pop = small.boxes() same(#list .. ' ' .. #pop, '0 0', 'with the wide one')
end)

test('a box only tells the game what changed, and hides what it no longer needs', function()
    local told, seen = 0, {}
    local prim = setmetatable({set_visibility = function(name, there) seen[name] = there or nil end}, {__index = function() return function() told = told + 1 end end})
    local f = require('lib/frames').new(prim, 'test')
    local function count() local n = 0 for _ in pairs(seen) do n = n + 1 end return n end
    local black = {alpha = 170, red = 0, green = 0, blue = 0}
    f:draw({{100, 50, 200, 30}, {100, 100, 200, 30}}, black) same(count(), 10, 'a sheet and four edges each')
    same(f.list[1].x .. ' ' .. f.list[1].y .. ' ' .. f.list[1].wide .. ' ' .. f.list[1].high, '94 47 212 36', 'where')
    told = 0 f:draw({{100, 50, 200, 30}, {100, 100, 200, 30}}, black) same(told, 0, 'told again')
    f:draw({{100, 50, 200, 30}}, black) same(count(), 5, 'with one') f:hide() same(count(), 0, 'hidden')
    f:draw({{100, 50, 200, 30}}, black) same(count(), 5, 'back again')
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
    for i = 1, 5 do d.scores[i] = {name = 'Averyveryverylongname', a_second = '9.99M', total = '999.99M'} end
    d.heals = {}
    for i = 1, 3 do d.heals[i] = {name = 'Averyveryverylongname', a_second = '9.99M', total = '999.99M'} end
    d.points = {{'Merits 12/30', ''}, {'Exp 999.9k/hr', 'level 99 in 12h 10m'}, {'Limit 999.9k/hr', ''}, {'Capacity 999.9k/hr', '500 job points'}, {'Exemplar 88.2k/hr', 'ML 24 in 2h 10m'}}
    d.chain.magic, d.chain.elements = 9, 'Fire, Wind, Thunder, Light'
    d.hurt = d.heals
    d.gear = {weapon = 'A Very Long Weapon Name', modes = {{'TH', 'Full Time'}, {'Gear', 'TP'}, {'Dual Box', 'A long mode'}, {'More', 'Another one'}}, stats = {}}
    L = lines(joined(fightbox.strip({on = true, job = 'WAR/SAM'}, d)))
    same(#L, 8, 'lines of the wide one') check(L[1]:find('ML 24 in 2h 10m'), L[1])
    L = lines(plain(fightbox.text({on = true, job = 'WAR/SAM'}, d)))
    same(#L, 19, 'lines of the tall one with the scoreboard') check(L[1]:find('ML 24') and #L[1] <= WIDE, L[1])
    for i = 13, 19 do same(L[i]:sub(66, 70), '  |  ', 'line ' .. i) end
    d.scores = nil
    d.debuffs, d.moves, d.acts, d.chain, d.note, d.doing, d.party = {}, {}, {}, nil, '', nil, {}
    same(#lines(plain(fightbox.text({on = true, job = 'WAR/SAM'}, d))), 16, 'with nothing in it')
end)

test('layouts: the page moves a box, and you save, use and delete them by name', function()
    local json = require('lib/json')
    begin('WAR', 'SAM') ap('overlay fight wide') play(1)
    local function page() return json.decode(select(2, browse('GET', '/layouts')):match('\r\n\r\n(.*)$') or select(2, browse('GET', '/layouts'))) end
    local function box(key) for _, b in ipairs(page().boxes) do if b.key == key then return b end end end
    local function ask(text) local status, answer = browse('POST', '/layouts', text) return answer, status end
    same(page().ready, false, 'all in one strip') check(ask('move\tfoe\t10\t20'):find('on its own'), 'it moved one of the strip')
    ap('overlay arrange') play(1)
    local first = box('foe')
    check(page().ready and page().wide > 0 and box('first') and box('supplies') and first.here and not box('chain').here, 'the boxes')
    ask('save\tSolo') play(1)
    ask('move\tfoe\t300\t200') ask('move\tfirst\t40\t50') ask('move\tsupplies\t60\t400') play(1)
    same(box('foe').x .. ' ' .. box('foe').y, '300 200', 'moved on the page')
    for i, c in ipairs(strip.now().columns) do if c.key == 'foe' then same(strip.boxes()[i].x, 300 - 6, 'in the game') end end
    same(box('first').x .. ' ' .. box('supplies').y, '40 400', 'the other two')
    ap('overlay layout save big fight') play(1)
    same(table.concat(page().saved, ','), 'big fight,Solo', 'the names')
    ap('overlay layout solo') play(1) same(box('foe').x .. ' ' .. box('foe').y, first.x .. ' ' .. first.y, 'Solo')
    ask('use\tbig fight') play(1) same(box('foe').x, 300, 'big fight')
    ap('overlay arrange back') play(1) same(box('foe').x, 300, 'back to what you dragged, each still on its own')
    clear() ap('overlay layout') check(said('big fight, Solo'), 'the list')
    ask('delete\tSolo') same(table.concat(page().saved, ','), 'big fight', 'after deleting')
    check(ask('use\tSolo'):find('no layout called'), 'a deleted one') check(ask('save\t '):find('name'), 'no name')
    check(ask('save\t' .. ('a'):rep(25)):find('letters'), 'too long') check(ask('move\tnothing\t1\t1'):find('no card'), 'no such card')
    ap('overlay fight apart') play(1)
end)
