-- The Diary page: what you do, a file for each day.
start_addon()
local folder = windower.addon_path .. 'data/diary/'
local today = os.date('%Y-%m-%d')
local function ask(body) return select(2, browse('POST', '/diary', body or '')) end
local function has(pattern) return ask():find(pattern) end
local function wrote(pattern, why) if not has(pattern) then error((why or 'not in the diary') .. ': ' .. pattern .. '\n' .. ask(), 2) end end
local function packet(id, data) fire('incoming chunk', id, data, data, false, false) end
local function message(id, actor, target, param, param2) packet(0x029, '\0\0\0\0' .. bytes(actor, 4) .. bytes(target, 4) .. bytes(param or 0, 4) .. bytes(param2 or 0, 4) .. bytes(0, 4) .. bytes(id, 2) .. '\0\0') end
local function gains(id, param, param2) packet(0x02D, '\0\0\0\0' .. bytes(ME, 4) .. bytes(0, 4) .. bytes(0, 4) .. bytes(param, 4) .. bytes(param2 or 0, 4) .. bytes(id, 2) .. '\0\0') end
local function asks(id, data) data = '\0\0\0\0' .. (data or ('\0'):rep(20)) fire('outgoing chunk', id, data, data, false, false) end
local function put(bag, slot, name, count)
    game.items[bag][slot] = {id = count > 0 and id_of('items', name) or 0, count = count, status = 0, slot = slot, bazaar = 0}
end
local function news() packet(0x01D, '\0\0\0\0\0\0\0\0') play(2) end -- the game says your bags changed
local function healthy()
    if #errors > 0 then error(errors[1]) end
    local lines = require('lib/json').decode(select(2, browse('POST', '/logbook', '{}'))).lines
    for _, l in ipairs(lines) do if l.kind == 'diary' then error(l.text) end end
end

test('bags the game has not sent yet are not empty, and filling them is not loot', function()
    play(4)
    put('inventory', 70, 'Bronze Cap', 1) game.items.gil = 100
    news()
    check(not has('Bronze Cap') and not has('gil'), 'it counts as something you got')
    healthy()
end)

test('it starts with your job, and says when Auto goes on and off', function()
    wrote('session\t[^\t]*\tDiary started')
    wrote('session\t[^\t]*\tPlaying COR/NIN')
    ap('on') play(1) ap('off') play(1)
    wrote('Auto on') wrote('Auto off')
    healthy()
end)

test('double attacks: each hand apart, without kicks, throws and what follows a miss', function()
    local mob = add_mob({id = 17000902, name = 'Apex Crab', far = 3})
    local function round(...) -- each is {hand, message}
        local swings = {}
        for i, x in ipairs({...}) do swings[i] = {animation = x[1], message = x[2], param = 10} end
        act(ME, 1, 0, mob.id, swings[1], swings)
    end
    round({0, 1})
    round({0, 1}, {0, 67})
    round({0, 1}, {0, 15}, {1, 1})         -- the main hand twice, the off hand once
    round({0, 1}, {0, 1}, {0, 1})          -- a triple attack
    round({0, 15}, {0, 1})                 -- Zanshin
    round({0, 1}, {2, 1}, {4, 1}, {4, 1})  -- a kick and two throws
    message(6, ME, mob.id)
    play(5)
    wrote('Defeated Apex Crab.*double attack 2 of 6')
    healthy()
end)

test('a fight is one line, with your damage, hits and weaponskills and what it did to you', function()
    local mob = add_mob({id = 17000901, name = 'Apex Toad', far = 3})
    act(ME, 1, 0, mob.id, {message = 1, param = 100})
    act(ME, 1, 0, mob.id, {message = 15, param = 0})
    act(mob.id, 1, 0, ME, {message = 1, param = 70})
    play(5)
    act(ME, 3, id_of('weapon_skills', 'Savage Blade'), mob.id, {message = 185, param = 5000, has_add_effect = true, add_effect_message = 288, add_effect_param = 2000})
    wrote('weaponskill\t[^\t]*\tUsed Savage Blade on Apex Toad at 100%% HP: 5,000 damage%. Skillchain Light: 2,000 damage\t7000\t')
    message(6, ME, mob.id)
    act(ME, 1, 0, mob.id, {message = 1, param = 100}) -- the last swing at a body
    gains(718, 300) gains(8, 500)
    play(5)
    wrote('kill\t[^\t]*\tDefeated Apex Toad in 5 s%. You: 7,100 damage, 1 of 2 hits, double attack 0 of 1, 1 weaponskill%. It did 70 damage to you\t7100\t')
    wrote('points\t[^\t]*\tGot 300 capacity points, 500 experience points\t\t%+300 capacity points;%+500 experience points')
    play(35)
    check(not has('Fought Apex Toad'), 'a dead enemy is a new fight')
    healthy()
end)

test('exemplar points in a chain are the points, not the number of the chain', function()
    gains(809, 448)
    play(5)
    wrote('points\t[^\t]*\tGot 448 exemplar points\t\t%+448 exemplar points')
    gains(810, 537, 6)
    play(5)
    wrote('points\t[^\t]*\tGot 537 exemplar points\t\t%+537 exemplar points')
    healthy()
end)

test('a weaponskill says how much HP the enemy had, and the kill what was wasted', function()
    local sword = id_of('weapon_skills', 'Savage Blade')
    ap('on') ap('fight off') ap('run off')
    local mob = add_mob({id = 17000905, name = 'Apex Newt', far = 3})
    play(1)
    act(ME, 1, 0, mob.id, {message = 1, param = 7000})
    act(ME, 3, 66, mob.id, {message = 110, param = 5}) -- Jump
    check(not has('on Apex Newt at'), 'a jump says it too')
    mob.hpp = 30
    play(1)
    act(ME, 3, sword, mob.id, {message = 185, param = 10000})
    wrote('Used Savage Blade on Apex Newt at 30%% HP: 10,000 damage\t10000\t')
    message(6, ME, mob.id)
    wrote('Defeated Apex Newt in [^\t]*%. It had about 3,00%d HP left before Savage Blade, 6,99%d wasted\t17005\t')
    mob = add_mob({id = 17000906, name = 'Apex Eft', far = 3})
    play(1)
    act(ME, 3, sword, mob.id, {message = 185, param = 10000})
    message(6, ME, mob.id)
    wrote('Used Savage Blade on Apex Eft at 100%% HP')
    wrote('Defeated Apex Eft in 0 s%. You: 10,000 damage, 1 weaponskill\t')
    ap('off') play(1)
    healthy()
end)

test('Jumps are abilities with their own name, not axe weaponskills', function()
    local mob = add_mob({id = 17000903, name = 'Apex Bat', far = 3})
    local function use(name, hit, all) act(ME, 3, id_of('job_abilities', name), mob.id, hit, all) end
    use('Jump', {message = 110, param = 900})
    wrote('ability\t[^\t]*\tUsed Jump on Apex Bat: 900 damage\t900\t')
    use('High Jump', {message = 317, param = 1200})
    wrote('ability\t[^\t]*\tUsed High Jump on Apex Bat: 1,200 damage\t1200\t')
    use('Super Jump', {message = 100})
    wrote('ability\t[^\t]*\tUsed Super Jump on Apex Bat\t0\t')
    use('Jump', {message = 324})
    wrote('ability\t[^\t]*\tUsed Jump on Apex Bat: missed\t0\t')
    use('Weapon Bash', {message = 522, param = 55})
    wrote('ability\t[^\t]*\tUsed Weapon Bash on Apex Bat: 55 damage\t55\t')
    -- The first swing went into a shadow, and only the second one says what it was
    use('High Jump', nil, {{message = 31, param = 1}, {message = 110, param = 700}})
    wrote('ability\t[^\t]*\tUsed High Jump on Apex Bat: 700 damage\t700\t')
    -- Every swing went into shadows, so nothing says what it was, but you hold no axe
    use('Super Jump', {message = 31, param = 1})
    check(select(2, ask():gsub('Used Super Jump on Apex Bat', '')) == 2, 'a Jump into shadows is not a Jump')
    check(not has('Gale Axe') and not has('Avalanche Axe') and not has('Spinning Axe') and not has('Ruinator'), 'a Jump has the name of a weaponskill')
    message(6, ME, mob.id)
    play(5)
    wrote('Defeated Apex Bat in %d+ s%. You: 2,855 damage\t')
    healthy()
end)

test('axe weaponskills with the numbers of Jumps are still weaponskills', function()
    local mob = add_mob({id = 17000904, name = 'Apex Raptor', far = 3})
    local function use(name, hit) act(ME, 3, id_of('weapon_skills', name), mob.id, hit) end
    use('Gale Axe', {message = 185, param = 800})
    wrote('weaponskill\t[^\t]*\tUsed Gale Axe on Apex Raptor at 100%% HP: 800 damage\t800\t')
    use('Avalanche Axe', {message = 188})
    wrote('weaponskill\t[^\t]*\tUsed Avalanche Axe on Apex Raptor at 100%% HP: missed\t0\t')
    message(6, ME, mob.id)
    play(5)
    wrote('Defeated Apex Raptor in %d+ s%. You: 800 damage, 2 weaponskills')
    healthy()
end)

test('an enemy you left, and one that beats you', function()
    local mob = add_mob({id = 17000902, name = 'Apex Crab', far = 3})
    act(ME, 1, 0, mob.id, {message = 1, param = 40})
    play(33)
    wrote('fight\t[^\t]*\tFought Apex Crab in 0 s%. You: 40 damage')
    act(mob.id, 11, 0, ME, {message = 185, param = 900})
    message(97, mob.id, ME)
    wrote('down\t[^\t]*\tYou were defeated by Apex Crab')
    healthy()
end)

test('what you buy, sell and are given, with the gil and the reason', function()
    game.items.gil = 5000
    news()
    play(15)
    asks(0x083)
    put('inventory', 60, 'Echo Drops', 12) game.items.gil = 3800
    news()
    wrote('trade\t[^\t]*\tBought 12 Echo Drops%. %-1,200 gil %(shop%)\t\t%+12 Echo Drops;%-1200 gil')
    asks(0x085)
    put('inventory', 60, 'Echo Drops', 0) game.items.gil = 4000
    news()
    wrote('Sold 12 Echo Drops%. %+200 gil %(shop%)\t\t%-12 Echo Drops;%+200 gil')
    play(15)
    put('inventory', 61, 'Copper Ore', 3)
    news()
    wrote('item\t[^\t]*\tGot 3 Copper Ore\t\t%+3 Copper Ore')
    healthy()
end)

test('moving something to another bag is not a change, and arrows are one line', function()
    put('inventory', 61, 'Copper Ore', 0) put('satchel', 61, 'Copper Ore', 3)
    news()
    check(not has('%-3 Copper Ore'), 'moving counts as losing')
    put('inventory', 62, 'Bronze Bullet', 99)
    news()
    for i = 1, 5 do put('inventory', 62, 'Bronze Bullet', 99 - i) news() end
    check(not has('Used up'), 'a line for each shot')
    play(32)
    wrote('Used up 5 Bronze Bullet\t\t%-5 Bronze Bullet')
    healthy()
end)

test('all your bags at once, as after zoning, is not something you got', function()
    for i = 1, 30 do game.items.safe[i] = {id = 4096 + i, count = 1, status = 0, slot = i, bazaar = 0} end
    news()
    check(not has('%+1 [^\t\n]*;%+1 [^\t\n]*;%+1'), 'it wrote them all down')
    healthy()
end)

test('walks and zones', function()
    for _ = 1, 20 do game.mobs[ME].x = game.mobs[ME].x + 3 play(0.6) end
    play(6)
    wrote('travel\t[^\t]*\tWalked %d+ yalms in %d+ s')
    game.mobs[ME].x = game.mobs[ME].x + 500 -- a warp
    play(6)
    check(not has('Walked 5%d%d yalms'), 'a warp counts as walking')
    game.zone = 230
    play(2)
    wrote("Went to Southern San d'Oria from Reisenjima")
    game.zone = 291
    play(2)
    healthy()
end)

test('your gil: what you have now, and what came in and went out today', function()
    local function gil() return require('lib/json').decode(select(2, browse('POST', '/gil', ''))).days end
    game.items.gil = 10000 news() play(12) -- it may just have zoned
    local before = gil()[1]
    same(before.date, today, 'the day') same(before.gil, 10000, 'gil now')
    game.items.gil = 12500 news()
    game.items.gil = 12000 news()
    local d = gil()[1]
    same(d.gil, 12000, 'gil now') same(d.got - before.got, 2500, 'in') same(d.spent - before.spent, 500, 'out')
    play(12)
    local f = assert(io.open(windower.addon_path .. 'data/Tester_gil.json', 'rb'), 'no file')
    check(f:read('*a'):find('12000'), 'not in the file') f:close()
    require('lib/purse').saw('Tester', '2999-01-01', 13000, 1000)
    local list = gil()
    same(list[1].gil .. ' ' .. list[1].got .. ' ' .. list[2].gil, '13000 1000 12000', 'a new day')
    require('lib/purse').clear('Tester', '2999-01-01')
    same(gil()[1].date, today, 'after clearing that day')
    healthy()
end)

test('the page gets only what is new, and the size of each day', function()
    local text = ask()
    local name, date, from, to, on, days = text:match('^(%a+)\t([%d-]+)\t(%d+)\t(%d+)\t(%a+)\t([^\n]*)\n')
    same(name, 'Tester', 'name') same(date, today, 'day') same(from, '0', 'start') same(on, 'on', 'on')
    same(days, today .. ':' .. to, 'the days and their size')
    ap('on') play(1) ap('off') play(1)
    local more = ask(today .. '\t' .. to)
    same(more:match('^%a+\t[%d-]+\t(%d+)'), to, 'where it goes on')
    check(more:find('Auto on') and not more:find('Diary started'), 'not only the new lines: ' .. more)
end)

test('older days can be read, and cleared one by one or all at once, but only your own', function()
    local function make(file) local f = assert(io.open(folder .. file, 'wb')) f:write('10:00:00\tkill\tZone\tDefeated Old Crab in 5 s\t10\t\n') f:close() end
    make('Tester_2020-01-01.tsv') make('Tester_2020-01-02.tsv') make('Other_2020-01-01.tsv')
    check(ask('2020-01-01\t0'):find('Old Crab'), 'not the day it asked for')
    same(browse('POST', '/diary', 'clear 2020-01-01'), 200, 'clearing a day')
    check(not ask():find('2020%-01%-01') and ask():find('2020%-01%-02:%d+'), 'the wrong day is gone')
    same(browse('POST', '/diary', 'clear 2020-01-01'), 400, 'clearing it again')
    same(browse('POST', '/diary', 'clear ../settings'), 400, 'something that is not a day')
    same(browse('POST', '/diary', 'clear all'), 200, 'clearing all')
    check(not ask():find('Tester_') and not ask():find('Diary started') and not ask():find('2020'), 'something is left')
    check(windower.dir_exists(folder) and io.open(folder .. 'Other_2020-01-01.tsv', 'rb'), "another character's diary is gone")
end)

test('off writes nothing, and on goes on', function()
    same(browse('POST', '/diary', 'off'), 200, 'off')
    check(ask():find('^%a+\t[%d-]+\t%d+\t%d+\toff'), 'it does not say it is off')
    play(2)
    local before = ask()
    act(ME, 3, id_of('weapon_skills', 'Savage Blade'), 17000902, {message = 185, param = 5000})
    play(15)
    same(ask(), before, 'the diary while it is off')
    ap('diary on')
    play(2)
    wrote('Diary started')
    healthy()
end)
