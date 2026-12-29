-- The need list: what to go for on your job. lib/needlist.lua picks and says it, lib/gearfit.lua makes it with gearswap/data/BestInSlot-Need.lua.
start_addon()
local json = require('lib/json')
local needlist = require('lib/needlist')
local fit = require('lib/gearfit')
local needs = windower.addon_path .. 'data/needs/'

------------------------------------------------------------------ picking, with made-up gains

local function piece(name, slot, gain, more) -- its key is the name, so a test can say what it left out
    local x = {id = 1, key = name, name = name, slot = slot, gain = gain, kind = 'get', stats = 'STR+1', now = 'Old ' .. slot}
    for k, v in pairs(more or {}) do x[k] = v end
    return x
end
local function set(section, label, importance, ...) return {section = section, label = label, importance = importance, get = {...}} end
local function no_price() return false end
local function pick(sections, rows, no) return needlist.pick({job = 'WAR', sections = sections, rows = rows}, {skip = (no or {}).skip or {}, have = (no or {}).have or {}}, no_price) end
local function names(items) local out = {} for i, x in ipairs(items) do out[i] = x.name end return table.concat(out, ' ') end

test('the short list takes turns by section, so one section with big numbers does not fill it', function()
    local list = pick({healing = 3, casting = 1, idle = 1}, {
        set('casting', 'Fast Cast', 1, piece('A', 'head', 30), piece('B', 'body', 29), piece('C', 'legs', 28), piece('D', 'feet', 27)),
        set('healing', 'Cure', 1, piece('H1', 'head', 6), piece('H2', 'body', 5), piece('H3', 'legs', 4)),
        set('idle', 'Idle', 1, piece('I', 'neck', 3))})
    same(names(list.first), 'H1 H2 A H3 I', 'the short list')
    same(list.sections[1].name, 'Healing', 'what matters most to the job is first')
    same(#list.sections[2].items, 4, 'the section itself has all of them')
    same(needlist.few(list), nil, 'it says there are few')
end)

test('fewer than 5 worth getting: it says so, and leaves out what hardly helps', function()
    local rows = {set('melee', 'TP', 3, piece('Good', 'head', 5), piece('Hardly', 'body', 1.5))}
    local list = pick({melee = 3}, rows)
    same(names(list.first), 'Good', 'the short list')
    check(needlist.few(list):find('^Only 1 item would'), 'it says: ' .. needlist.few(list))
    list = pick({melee = 3}, rows, {skip = {Good = true}})
    same(#list.first, 0, 'items')
    check(needlist.few(list):find('^Nothing'), 'it says: ' .. needlist.few(list))
end)

test('not interested, or you have it: the next best for that place comes up', function()
    local rows = {set('melee', 'TP', 3, piece('Best', 'head', 9), piece('Next', 'head', 6), piece('Last', 'head', 4))}
    same(names(pick({melee = 1}, rows).first), 'Best', 'one for each place: the next adds nothing to the best')
    same(names(pick({melee = 1}, rows, {skip = {Best = true}}).first), 'Next', 'not interested')
    same(names(pick({melee = 1}, rows, {have = {Best = true}}).first), 'Next', 'you have it')
    local list = pick({melee = 1}, rows, {skip = {Best = true}, have = {Next = true}})
    same(names(list.first), 'Last', 'both')
    same(#list.hidden, 2, 'left out')
    same(list.hidden[1].why .. ' ' .. list.hidden[2].why, 'skip have', 'why')
end)

test('an item that helps many sets goes before one that helps one of them as much', function()
    local list = pick({ws = 1}, {set('ws', 'Upheaval', 3, piece('One', 'head', 6), piece('All', 'body', 6)), set('ws', 'Savage Blade', 3, piece('All', 'body', 6)), set('ws', 'Judgment', 3, piece('All', 'body', 6))})
    same(names(list.first), 'All One', 'the short list')
end)

test('what you have in another bag is named apart, and an item to get has to beat it', function()
    local rows = {set('melee', 'TP', 3, piece('Mine', 'head', 5, {kind = 'away', away = 'Safe 2'}), piece('Hardly better', 'head', 6), piece('Other', 'body', 4))}
    local list = pick({melee = 1}, rows)
    same(names(list.first), 'Other', 'the short list')
    same(list.away[1].name .. ', ' .. list.away[1].where, 'Mine, Safe 2', 'to move')
    check(table.concat(needlist.lines(list), '\n'):find('move it to a wardrobe: Mine (Safe 2)', 1, true), 'it does not say so')
end)

test('each item says what it gains, and what it takes to get it', function()
    local function how(more) more.others = more.others or {} return needlist.how(piece('X', 'head', 4, more)) end
    same(needlist.reason(piece('X', 'head', 4.2, {label = 'Savage Blade', now = 'Nyame Mail'})), 'Savage Blade: about +4.2% over your Nyame Mail', 'a gain')
    same(needlist.reason(piece('X', 'head', 14.2, {label = 'Cure', now = 'X'})), 'Cure: about +14% over the one you have', 'the same piece')
    same(needlist.reason(piece('X', 'head', 4, {label = 'Idle', plain = true, stats = 'Refresh+1'})), 'Idle: Refresh+1 over your Old head', 'no percent where it means nothing')
    same(how({}), 'Where to get it is not known here', 'not known')
    same(how({from = 'Limbus'}), 'From Limbus', 'known')
    same(how({from = 'Sortie', project = true}), 'From Sortie, a long project', 'a long project')
    same(how({from = 'Crafted', sells = true, price = 1250000}), 'Can be bought, about 1,250,000 gil, crafted', 'for sale')
    same(how({kind = 'upgrade', have = 'Boii Mask +2', from = 'Reforged armor'}), 'Upgrade of your Boii Mask +2, from Reforged armor', 'an upgrade')
    same(how({kind = 'upgrade', have = "Cleric's Torque", sells = true}), "Can be bought, or made from your Cleric's Torque", 'an upgrade you can buy')
    same(how({kind = 'rank', rank = 8, max = 30, others = {'Nyame Helm'}}), 'You have it at rank 8 of 30, then Nyame Helm', 'a rank')
    same(how({kind = 'augments', augments = {'DEX+30'}}), 'You have one, but not with DEX+30', 'other augments')
    same(needlist.doubt(piece('X', 'head', 4, {look = 'Occ. attacks twice'})), 'Look first: your Old head has Occ. attacks twice', 'a doubt')
end)

------------------------------------------------------------------ what gearfit finds

local Need = loadstring(read_file(windower.addon_path .. 'gearswap/data/BestInSlot-Need.lua'), 'BestInSlot-Need')()

test('a section a job has no use for is not there, and neither are weapon skills of another job or weapon', function()
    local sword, dagger = {[3] = true}, 2
    same(Need.wants('WHM', 'Ranged attack', nil, nil, {}), nil, 'WHM shoots')
    same(Need.wants('WAR', 'Cure', nil, nil, {}), nil, 'WAR cures')
    same(Need.wants('RDM', 'Weapon skill', 'Mordant Rime', 3, sword), nil, 'the Bard weapon skill')
    same(Need.wants('RDM', 'Weapon skill', 'Evisceration', dagger, sword), nil, 'no dagger in the job file')
    same(Need.wants('RDM', 'Weapon skill', 'Savage Blade', 3, sword), 'ws', 'a sword')
    same(select(4, Need.wants('RDM', 'Weapon skill', 'Swift Blade', 3, sword)), true, 'one few people use')
end)

test('the rewards you can only have one of are under the names the game uses, or it asks for a second one', function()
    local text = read_file(windower.addon_path .. 'gearswap/data/BestInSlot-Data.lua'):match('D%.one_of = {}(.-)D%.one_of%[name%]')
    local real, n = {}, 0
    for _, item in pairs(require('resources').items) do if type(item) == 'table' and item.en then real[item.en] = true end end
    local function look(name)
        if not name:find(' Ring') then return end
        n = n + 1
        check(real[name], 'no such item: ' .. name)
    end
    for _, quote in ipairs({'"', "'"}) do
        text = text:gsub(quote .. '([^' .. quote .. ']+)' .. quote, function(name) look(name) return '' end)
    end
    check(n > 25, 'only ' .. n .. ' names read')
end)

-- A little world: each piece has points, and dt that must stay at 50
local function look(goals, worn, choices)
    local tools = {pairs = {}, slot_id = {head = 4, body = 5, ring = 13}, one_of = {}, rare = function() return true end, fits = function() return true end, key = function(c) return c.name end,
        choices_for = function() return choices or {} end,
        score_set = function(set) local points, dt = 0, 0 for _, c in pairs(set) do points, dt = points + c.points, dt + (c.dt or 0) end return points, dt end,
        goals_of = function(dt) return math.min(50, dt), 50, 25 end,
        describe = function(c, _, slot, _, _, _, gain, with) return {name = c.name, slot = slot, gain = gain, with = with} end}
    local by_slot = {}
    for slot, list in pairs(goals) do by_slot[tools.slot_id[slot]] = list for _, c in ipairs(list) do c.stats = {} end end
    return Need.look(tools, by_slot, worn, {'head', 'body', 'ring'}, {}, 1, nil, function() end)
end

test('an item only counts for what it still gives once damage taken is at its cap', function()
    local worn = {head = {name = 'a', points = 10, dt = 25}, body = {name = 'b', points = 10, dt = 25}, ring = {name = 'c', points = 10}}
    same(#look({head = {{name = 'More dt', points = 10, dt = 40}}}, worn), 0, 'more damage taken than the cap')
    same(#look({head = {{name = 'No dt', points = 20}}}, worn), 0, 'it loses the cap, and nothing makes up for it')
    local spare = {name = 'DT ring', points = 6, dt = 25}
    local got = look({head = {{name = 'No dt', points = 20}}}, worn, {ring = {spare}})
    same(#got, 1, 'with a ring that makes up for it')
    same(got[1].gain .. ' ' .. got[1].with, '6 DT ring', 'its gain, with what the ring costs taken off')
end)

test('what the other piece does by itself is not counted for the new one', function()
    local worn = {head = {name = 'a', points = 10, dt = 25}, body = {name = 'b', points = 10, dt = 25}, ring = {name = 'c', points = 10}}
    local got = look({head = {{name = 'No dt', points = 20}}}, worn, {ring = {{name = 'Good ring', points = 13, dt = 25}}})
    same(got[1].gain, 10, 'gain')
end)

------------------------------------------------------------------ in the game

local function put(bag, at, name) game.items[bag][at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
for i, name in ipairs({'Chango', 'Utu Grip', 'Knobkierrie', 'Nyame Helm', 'Nyame Mail', 'Nyame Gauntlets', 'Nyame Flanchard', 'Nyame Sollerets', "Sakpata's Helm", "Sakpata's Plate",
    "Sakpata's Gauntlets", "Sakpata's Cuisses", "Sakpata's Leggings", 'War. Beads +2', 'Sailfi Belt +1', 'Moonshade Earring', 'Thrud Earring', 'Niqmaddu Ring', 'Regal Ring', 'Null Shawl',
    'Loricate Torque +1', 'Defending Ring', 'Boii Mufflers +2'}) do put('wardrobe', i, name) end
put('safe', 1, 'Boii Calligae +3')
put('safe', 2, 'Pumm. Calligae +3') -- not one of the best pieces, and without augments
put('safe', 3, "Cichol's Mantle") -- a cape with nothing on it yet

local function lists() local n = 0 for _, line in ipairs(chat) do if line:find('Need list for', 1, true) then n = n + 1 end end return n end
local function in_file(job) -- the first line is about all of it, and each set has its own
    local out
    for line in read_file(needs .. 'Tester_' .. job .. '.jsonl'):gmatch('[^\n]+') do
        if out then table.insert(out.rows, json.decode(line)) else out = json.decode(line) out.rows = {} end
    end
    return out
end
local function page(ask) local code, text = browse('POST', '/needs', json.encode(ask)) return code == 200 and json.decode(text) or nil, text end

test('it waits while you fight, and says nothing', function()
    become('WAR', 'SAM')
    game.player.status = 1
    play(120)
    same(lists(), 0, 'lists in a fight')
    check(not windower.file_exists(needs .. 'Tester_WAR.jsonl'), 'it was made in a fight')
    game.player.status = 0
end)

test('some time after you change jobs it says 5 items to go for, each with its section and a reason', function()
    play(90)
    same(lists(), 1, 'lists')
    for i = 1, 5 do check(said('%] ' .. i .. '%. .+ %(.+%)%. .+: .+%.'), 'no item ' .. i) end
    check(not said('%] 6%. '), 'more than 5')
    local found = in_file('WAR')
    for _, r in ipairs(found.rows) do
        for _, x in ipairs(r.get) do
            local item = require('resources').items[x.id]
            check(item.jobs[1] and item.level <= 99, x.name .. ' is not for WAR')
            check(not (x.kind ~= 'away' and x.name == 'Boii Calligae +3'), 'to get, and it is in the safe')
        end
    end
end)

test('it says that once in a session for each job', function()
    clear()
    become('WHM', 'SCH')
    play(10)
    become('WAR', 'SAM')
    play(200)
    same(lists(), 0, 'lists')
end)

test('your gear changed: the list is made again, without a word', function()
    local before = in_file('WAR').sign
    put('wardrobe2', 1, 'Boii Mufflers +3')
    clear()
    play(2000)
    check(in_file('WAR').sign ~= before, 'still the old list')
    same(lists(), 0, 'lists')
    for _, r in ipairs(in_file('WAR').rows) do for _, x in ipairs(r.get) do check(x.name ~= 'Boii Mufflers +3', 'it asks for what you have') end end
end)

test('//ap needs says it again, and //ap needs full writes all of it down', function()
    clear()
    ap('needs')
    same(lists(), 1, 'lists')
    ap('needs full')
    local text = read_file(windower.addon_path .. 'exports/Tester_WAR_need_list.txt')
    check(text:find('=== Weaponskills ===', 1, true) and text:find('=== Hitting ===', 1, true), 'no sections')
    check(not text:find('=== Healing', 1, true), 'healing on WAR')
    check(text:find('Boii Calligae +3, in your Safe', 1, true), 'not what is in the safe')
    clear()
    ap('needs xyz')
    check(said('Use //ap needs'), 'no help')
end)

test('the page: the list by section, not interested, you have it, and back again', function()
    local all = page({job = 'WAR'})
    same(all.job, 'WAR', 'job')
    same(#all.first, 5, 'the short list')
    check(#all.sections >= 4 and all.sections[1].items[1].reason and all.sections[1].items[1].how, 'a section')
    local gone = all.first[1]
    local after = page({job = 'WAR', skip = gone.key})
    same(#after.first, 5, 'the next best comes up')
    for _, x in ipairs(after.first) do check(x.key ~= gone.key, 'still there') end
    same(after.hidden[1].name, gone.name, 'left out')
    same(page({job = 'WAR', back = gone.key}).first[1].key, gone.key, 'put back')
    after = page({job = 'WAR', have = gone.key})
    check(after.first[1].key ~= gone.key, 'you have it')
    page({job = 'WAR', back = gone.key})
    local bad, why = page({job = 'WAR', skip = '../x'})
    same(bad, nil, 'a key that is no key')
    same(why, 'No such item', 'why')
    same(page({job = 'XXX'}), nil, 'no such job')
end)

test('a damaged file is made again', function()
    for _, text in ipairs({'{"format": ', '{"format": 2, "sections": {}, "count": 1}\n{"section": "melee", "get": 5}', '{"format": 2, "sections": {}, "count": 3}\n', '[]', ''}) do
        fire('logout')
        game.player.name = 'Tester'
        local f = io.open(needs .. 'Tester_WAR.jsonl', 'wb')
        f:write(text)
        f:close()
        needlist.forget()
        clear()
        ap('needs')
        check(said('Making the need list for WAR'), 'it took ' .. text)
        play(60)
        same(lists(), 1, 'lists')
    end
end)

test('switched off it no longer comes by itself, but it is there when you ask', function()
    needlist.forget()
    os.remove(needs .. 'Tester_WAR.jsonl')
    ap('needs off')
    clear()
    play(300)
    same(lists(), 0, 'lists')
    check(not windower.file_exists(needs .. 'Tester_WAR.jsonl'), 'it made one')
    same(page({job = 'WAR'}).on, false, 'the switch on the page')
    fit.stop()
    ap('needs')
    play(60)
    same(lists(), 1, 'when you ask')
    same(page({job = 'WAR', loud = true}).on, true, 'on again, from the page')
end)

test('the part that changes your gear is off: no need list', function()
    needlist.forget()
    ap('use gear off')
    clear()
    play(300)
    same(lists(), 0, 'lists')
    ap('needs')
    check(said('Changing my gear is off'), 'no word about the part')
    same(page({job = 'WAR'}), nil, 'the page')
    ap('use gear on')
end)

------------------------------------------------------------------ when something is in the way

local gearfit = require('lib/gearfit')
local function fresh(job) -- like after you log in: nothing said, nothing kept
    if needlist.stop then needlist.stop() else fit.stop() end
    stop_fighting()
    needlist.forget()
    for _, j in ipairs({'WAR', 'WHM'}) do os.remove(needs .. 'Tester_' .. j .. '.json') os.remove(needs .. 'Tester_' .. j .. '.jsonl') end
    become(job or 'WAR', 'SAM')
    clear()
end
-- Something in place of the work itself, which takes long
local function instead(start, f)
    local was = gearfit.start
    gearfit.start = function(job, done, ...) return start(job, function(r) coroutine.schedule(function() done(r) end, 1) end, ...) end
    local ok, why = pcall(f)
    gearfit.start = was
    if not ok then error(why, 0) end
end
local function found() return {job = 'WAR', rows = {{section = 'ws', label = 'Upheaval', importance = 1, get = {{key = '1', id = 1, slot = 'head', name = 'One', gain = 9, stats = 'STR+9', kind = 'get'}}}},
    sections = {ws = 1}, weapons = {}, odd = {}} end

local function slow_pc(f) -- each look at the clock takes time, so the work takes many frames as in the game
    local clock, late = os.clock, 0
    os.clock = function() late = late + .002 return clock() + late end
    local ok, why = pcall(f)
    os.clock = clock
    if not ok then error(why, 0) end
end

test('asking for another job goes before the list it makes by itself', function()
    fresh()
    slow_pc(function()
        for i = 1, 600 do play(.1) if gearfit.busy() then break end end
        check(gearfit.busy(), 'it is not making WAR by itself')
        ap('needs whm')
    end)
    check(not said('still checking'), 'it says it is busy')
    check(said('Making the need list for WHM'), 'it does not make the one you asked for')
end)

test('the page: another job waits for the one you asked for, and says so', function()
    fresh()
    local a
    slow_pc(function()
        same(page({job = 'WAR'}).making, 'WAR', 'the first')
        a = page({job = 'WHM', make = true})
    end)
    same(a.problem, nil, 'no problem')
    same(a.waiting, true, 'it waits')
    same(a.making, 'WAR', 'for this one')
end)

test('a run that went wrong is tried again later, and the list is still said', function()
    fresh()
    local runs = 0
    instead(function(_, done) runs = runs + 1 done(runs == 1 and {problem = 'something'} or found()) end, function()
        play(60)
        same(runs, 1, 'runs')
        same(lists(), 0, 'lists')
        play(700)
        same(runs, 2, 'runs later')
        same(lists(), 1, 'lists later')
    end)
end)

test('it is a fight too when you stand back: in combat, or your party has a target', function()
    for _, how in ipairs({'in combat', 'a battle target'}) do
        fresh()
        instead(function(_, done) done(found()) end, function()
            if how == 'in combat' then game.player.in_combat = true
            else game.battle_target = add_mob({id = 17000900, name = 'Tiny Mandragora', hpp = 80}).id end
            play(120)
            same(lists(), 0, how)
            stop_fighting()
            play(60)
            same(lists(), 1, 'after it, ' .. how)
        end)
    end
end)

test('after you log out and in again it says the list once more', function()
    fresh()
    instead(function(_, done) done(found()) end, function()
        play(60)
        same(lists(), 1, 'the first time')
        clear()
        fire('logout')
        play(60)
        same(lists(), 1, 'after logging in again')
    end)
end)

test('the look at your bags and at the kept list is spread out', function()
    fresh()
    local parts = 0
    local all = gearfit.sign(1)
    same(gearfit.sign(1, function() parts = parts + 1 end), all, 'the same in steps')
    check(parts > 10, 'steps: ' .. parts)
    local big = found()
    for i = 2, 60 do big.rows[i] = found().rows[1] for k = 2, 12 do big.rows[i].get[k] = big.rows[i].get[1] end end
    instead(function(_, done) done(big) end, function() play(60) end)
    needlist.forget()
    local longest, decode, encode = 0, json.decode, json.encode
    json.decode = function(text) longest = math.max(longest, #text) return decode(text) end
    clear()
    play(60)
    json.decode = decode
    same(lists(), 1, 'read back')
    check(longest < 6000, 'it read this much at once: ' .. longest)
end)

test('moving gear about in a bag does not count as other gear, an update of AutoPilot does', function()
    fresh()
    local bag, before = game.items.wardrobe, gearfit.sign(1)
    bag[4], bag[5] = bag[5], bag[4]
    same(gearfit.sign(1), before, 'after moving')
    bag[4], bag[5] = bag[5], bag[4]
    local file = windower.addon_path .. 'gearswap/data/BestInSlot-Need.lua'
    local text = read_file(file)
    local function write(t) local f = io.open(file, 'wb') f:write(t) f:close() end
    write((text:gsub('%d', function(n) return n == '9' and '0' or tostring(n + 1) end, 1)))
    gearfit.new_files()
    local after = gearfit.sign(1)
    write(text)
    gearfit.new_files()
    check(after ~= before, 'the same after an update')
end)

test('a piece you have is not one you can buy', function()
    local how = needlist.how({kind = 'rank', rank = 0, max = 25, sells = true, from = 'Dynamis Divergence', project = true, others = {}})
    same(how, 'You have it at rank 0 of 25, from Dynamis Divergence, a long project', 'rank')
    check(not needlist.how({kind = 'augments', sells = true, others = {}}):find('bought'), 'augments')
    check(needlist.how({kind = 'get', sells = true, others = {}}):find('bought'), 'something you do not have')
end)

test('its own switch: off, it does nothing', function()
    fresh()
    instead(function(_, done) done(found()) end, function()
        ap('use need list off')
        check(said('Need list is off'), 'the switch')
        clear()
        play(120)
        same(lists(), 0, 'lists')
        ap('needs')
        check(said('Need list is off'), 'the command')
        local bad, why = page({job = 'WAR'})
        check(not bad and why:find('Need list is off'), 'the page')
        ap('use need list on')
        play(60)
        same(lists(), 1, 'on again')
    end)
end)
