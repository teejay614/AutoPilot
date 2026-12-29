-- The damage log, data/damage: what you did to enemies, and what you wore while you did it.
start_addon()
local json = require('lib/json')
local log, sums, outfits, overkill = require('lib/damagelog'), require('lib/damagesums'), require('lib/outfits'), require('lib/overkill')
local FOLDER = windower.addon_path .. 'data/damage/'
local PET = 7001
local next_id = 9000

local function read(file)
    local out, head = {}, nil
    for line in (read_file(file) or ''):gmatch('([^\n]*)\n') do
        local t = {}
        for x in (line .. '\t'):gmatch('([^\t]*)\t') do t[#t + 1] = x end
        if not head then head = t
        else
            local row = {}
            for i, name in ipairs(head) do row[name] = t[i] end
            out[#out + 1] = row
        end
    end
    return out
end
local function today() return log.path('Tester', os.date('%Y-%m-%d')) end
local function written(kind) -- the lines so far, or those of one kind
    play(9)
    local out = {}
    for _, r in ipairs(read(today())) do if not kind or r.kind == kind then out[#out + 1] = r end end
    return out
end
local function worn(id) -- an outfit by its id
    local found
    for _, r in ipairs(read(FOLDER .. 'Tester_outfits.tsv')) do
        if r.id == id then
            if found then error('outfit ' .. id .. ' is there twice') end
            found = r
        end
    end
    return found or error('no outfit ' .. tostring(id))
end
local function empty()
    log.stop()
    for _, f in ipairs(windower.dir_exists(FOLDER) and windower.get_dir(FOLDER) or {}) do os.remove(FOLDER .. f) end
    sums.forget()
    overkill.forget()
    game.player.buffs, game.pet = {}, nil
    game.player.vitals.tp = 0
    ap('off')
    play(4)
end
local function meet(name, hpp)
    next_id = next_id + 1
    local mob = add_mob({id = next_id, name = name or 'Test Crab', hpp = hpp})
    fight(mob)
    play(1)
    return mob
end
local function packet(way, id, data) fire(way .. ' chunk', id, data, data, way == 'outgoing', false) end
local function message(id, target, param) packet('incoming', 0x029, '\0\0\0\0' .. bytes(ME, 4) .. bytes(target.id, 4) .. bytes(param or 0, 4) .. bytes(0, 4) .. bytes(1, 2) .. bytes(target.index, 2) .. bytes(id, 2) .. '\0\0') end
local function dies(mob)
    mob.hpp = 0
    message(6, mob)
    game.mobs[mob.id] = nil
    stop_fighting()
end

-- Gear, the way the game does it: you ask for it, and a moment later it says that it is on.
local PLACE = {main = 0, head = 4, body = 5, back = 15}
local function put(at, name) game.items.wardrobe[at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
put(1, 'Brass Cap') put(2, 'Bronze Cap') put(3, 'Naegling') put(4, 'Bronze Harness')
local function ask(slot, at) packet('outgoing', 0x050, '\80\4\0\0' .. string.char(at, PLACE[slot], 8, 0)) end
local function ask_all(list) -- like {head = 1, body = 4}, all in one packet, the way GearSwap does it
    local n, text = 0, ''
    for slot, at in pairs(list) do n, text = n + 1, text .. string.char(at, PLACE[slot], 8, 0) end
    packet('outgoing', 0x051, '\81\36\0\0' .. string.char(n, 0, 0, 0) .. text .. ('\0'):rep(64 - #text))
end
local function is_on(slot, at)
    packet('incoming', 0x050, '\80\4\0\0' .. string.char(at, PLACE[slot], 8, 0))
    game.items.equipment[slot], game.items.equipment[slot .. '_bag'] = at, 8
end
local function put_on(slot, at) ask(slot, at) is_on(slot, at) end
local function use(category, id, mob) packet('outgoing', 0x01A, '\26\8\0\0' .. bytes(mob.id, 4) .. bytes(mob.index, 2) .. bytes(category, 2) .. bytes(id, 2) .. '\0\0') end
local SAVAGE, CIRCLE = id_of('weapon_skills', 'Savage Blade'), id_of('weapon_skills', 'Circle Blade')

test('a weaponskill has the gear of the moment you used it, not what is back on when the damage arrives', function()
    empty()
    put_on('head', 2)
    local mob = meet()
    game.player.vitals.tp = 1750
    ask_all({head = 1, body = 4})
    use(7, SAVAGE, mob)
    is_on('head', 1) is_on('body', 4)
    game.player.vitals.tp = 0
    ask('head', 2) is_on('head', 2) -- back to what you fight in
    end_ws(ME, 'Savage Blade', mob.id, {param = 12345})
    local l = written()
    same(#l, 1, 'lines')
    same(l[1].kind, 'weaponskill', 'kind') same(l[1].what, 'Savage Blade', 'what')
    same(l[1].damage, '12345', 'damage') same(l[1].tp, '1750', 'tp') same(l[1].uses, '1', 'uses') same(l[1].hits, '1', 'hits')
    same(l[1].enemy, 'Test Crab', 'enemy') same(l[1].job, 'COR99/NIN49', 'job') same(l[1].zone, 'Reisenjima', 'zone') same(l[1].hp, '100', 'hp')
    same(l[1].killed, '', 'killed')
    same(worn(l[1].outfit).head, 'Brass Cap', 'head') same(worn(l[1].outfit).body, 'Bronze Harness', 'body')
    act(ME, 1, 0, mob.id, {message = 1, param = 10})
    local swing = written('melee')[1]
    same(worn(swing.outfit).head, 'Bronze Cap', 'head for the swings after it')
end)

test('gear that is asked for but not on yet does not count for a swing', function()
    empty()
    put_on('head', 2)
    local mob = meet()
    ask('head', 1)
    act(ME, 1, 0, mob.id, {message = 1, param = 10})
    same(worn(written()[1].outfit).head, 'Bronze Cap', 'head')
end)

test('swings are one line for a few seconds, with hits, misses and critical hits', function()
    empty()
    local mob = meet()
    act(ME, 1, 0, mob.id, nil, {{message = 1, param = 100}, {message = 15}, {message = 67, param = 300}})
    play(1)
    act(ME, 1, 0, mob.id, nil, {{message = 1, param = 50}, {message = 31, param = 1}})
    local l = written()
    same(#l, 1, 'lines')
    local r = l[1]
    same(table.concat({r.kind, r.uses, r.hits, r.misses, r.crits, r.damage}, ' '), 'melee 2 3 2 1 450', 'the line')
    act(ME, 1, 0, mob.id, {message = 1, param = 1})
    play(6)
    act(ME, 1, 0, mob.id, {message = 1, param = 1})
    same(#written(), 3, 'a new line after a few seconds')
end)

test('another outfit, buff or effect on the enemy starts a new line', function()
    empty()
    put_on('head', 2)
    local mob = meet()
    local function swing() act(ME, 1, 0, mob.id, {message = 1, param = 10}) end
    swing()
    game.player.buffs = {56, 40, 214, 214} -- Berserk, Protect and two marches
    swing()
    put_on('head', 1)
    swing()
    end_cast(5555, 'Dia II', mob.id, 2, 5)
    swing()
    local l = written()
    same(#l, 4, 'lines')
    same(l[1].buffs, '', 'buffs at first') same(l[2].buffs, 'Berserk, March x2', 'buffs')
    check(l[1].outfit == l[2].outfit and l[2].outfit ~= l[3].outfit, 'the outfits')
    same(l[4]['on enemy'], 'Dia', 'on the enemy')
end)

test('a miss, and a debuff that is resisted', function()
    empty()
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id, {message = 188, param = 0})
    end_cast(ME, 'Slow', mob.id, 85)
    end_cast(ME, 'Fire', mob.id, 85)
    end_cast(ME, 'Fire', mob.id, 2, 700)
    end_cast(ME, 'Fire', mob.id, 252, 900)
    end_cast(ME, 'Cure', ME, 7, 100)
    local l = written()
    same(#l, 4, 'lines')
    same(table.concat({l[1].kind, l[1].hits, l[1].misses, l[1].damage}, ' '), 'weaponskill 0 1 0', 'the miss')
    same(table.concat({l[2].kind, l[2].what, l[2].hits, l[2].resists, l[2].damage}, ' '), 'spell Fire 0 1 0', 'the resist')
    same(l[3].damage, '700', 'the spell') same(l[4].kind, 'burst', 'the magic burst')
end)

test('one that hits several enemies has a line for each', function()
    empty()
    local a, b, c = meet('Test Crab'), meet('Test Toad'), meet('Test Bat')
    fire('action', {actor_id = ME, category = 3, param = CIRCLE, targets = {{id = a.id, actions = {{message = 185, param = 3000}}},
        {id = b.id, actions = {{message = 264, param = 2000}}}, {id = c.id, actions = {{message = 188, param = 0}}}}})
    local l = written()
    same(#l, 3, 'lines')
    for i, r in ipairs({{'Test Crab', '3000'}, {'Test Toad', '2000'}, {'Test Bat', '0'}}) do
        same(l[i].enemy, r[1], 'enemy') same(l[i].damage, r[2], 'damage') same(l[i].enemies, '3', 'enemies') same(l[i].place, tostring(i), 'place')
    end
    sums.catch_up('Tester')
    same(sums.state('Tester', 'COR').groups[1].rows[1].uses, 1, 'it counts as one use')
end)

test('a skillchain is a line of its own, and its damage is not in that of the weaponskill', function()
    empty()
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id, {param = 8000, has_add_effect = true, add_effect_message = 288, add_effect_param = 5000})
    local l = written()
    same(#l, 2, 'lines')
    same(l[1].damage, '8000', 'the weaponskill') same(l[2].kind, 'skillchain', 'kind') same(l[2].what, 'Light', 'what') same(l[2].damage, '5000', 'the skillchain')
end)

test('a kill, and how much of the damage was more than it had left', function()
    empty()
    ap('on') ap('fight off') ap('run off') ap('ws off')
    local mob = meet()
    act(ME, 1, 0, mob.id, {message = 1, param = 7000})
    mob.hpp = 30
    play(1)
    end_ws(ME, 'Savage Blade', mob.id, {param = 10000})
    dies(mob)
    local l = written('weaponskill')
    same(l[1].damage, '10000', 'damage') same(l[1].killed, '1', 'killed') same(l[1].over, '7000', 'over') same(l[1].hp, '30', 'hp')
    same(written('melee')[1].killed, '', 'the swing before it')
    mob = meet('Test Newt') -- one that nobody met
    act(ME, 1, 0, mob.id, {message = 1, param = 50})
    act(ME, 1, 0, mob.id, {message = 1, param = 60})
    dies(mob)
    local swings = written('melee')
    same(swings[2].killed, '1', 'killed with swings') same(swings[2].over, '', 'its HP is not known') same(swings[2].damage, '110', 'damage of the swings')
end)

test('somebody else had the last hit', function()
    empty()
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id, {param = 10000})
    act(5555, 1, 0, mob.id, {message = 1, param = 1})
    dies(mob)
    same(written('weaponskill')[1].killed, '', 'killed')
end)

test('a pet: its swings, its moves, and its name', function()
    empty()
    local mob = meet()
    add_mob({id = PET, name = 'Ifrit', spawn_type = 2})
    game.pet = PET
    play(1)
    act(PET, 1, 0, mob.id, {message = 1, param = 40})
    act(PET, 13, id_of('job_abilities', 'Flaming Crush'), mob.id, {message = 317, param = 9000})
    act(PET, 13, id_of('job_abilities', 'Flaming Crush'), mob.id, {message = 379, param = 9500})
    act(5556, 1, 0, mob.id, {message = 1, param = 40}) -- not yours
    local l = written()
    same(#l, 3, 'lines')
    same(l[1].kind, 'pet melee', 'kind') same(l[1].pet, 'Ifrit', 'pet')
    same(l[2].kind, 'pet move', 'kind') same(l[2].what, 'Flaming Crush', 'what') same(l[2].damage, '9000', 'damage')
    same(l[3].kind, 'pet burst', 'kind')
end)

test('shots, Quick Draw, Jumps, counters and weaponskills by others', function()
    empty()
    local mob = meet()
    act(ME, 2, 0, mob.id, {message = 352, param = 500})
    act(ME, 2, 0, mob.id, {message = 353, param = 900})
    act(ME, 2, 0, mob.id, {message = 354})
    act(ME, 6, id_of('job_abilities', 'Fire Shot'), mob.id, {message = 110, param = 800})
    act(ME, 3, 66, mob.id, {message = 110, param = 1900})
    act(mob.id, 1, 0, ME, {message = 1, param = 10, has_spike_effect = true, spike_effect_message = 33, spike_effect_param = 250})
    end_ws(5555, 'Savage Blade', mob.id)
    local l = written()
    same(#l, 4, 'lines')
    same(table.concat({l[1].kind, l[1].uses, l[1].hits, l[1].misses, l[1].crits, l[1].damage}, ' '), 'ranged 3 2 1 1 1400', 'shots')
    same(l[2].kind .. l[2].what, 'abilityFire Shot', 'Quick Draw') same(l[3].kind .. l[3].what, 'abilityJump', 'Jump')
    same(l[4].kind .. l[4].what .. l[4].damage, 'counterCounter250', 'counter')
end)

test('food and rolls by name, and the level of the enemy after /check', function()
    empty()
    local mob = meet()
    act(ME, 5, id_of('items', 'Sublime Sushi'), ME, {message = 28})
    act(BUDDY, 6, id_of('job_abilities', 'Chaos Roll'), ME, {message = 420, param = 11})
    game.player.buffs = {251, 317}
    message(174, mob, 125)
    end_ws(ME, 'Savage Blade', mob.id)
    local r = written()[1]
    same(r.buffs, 'Chaos Roll 11, Food: Sublime Sushi', 'buffs') same(r.level, '125', 'level')
end)

test('two copies of one item with other augments are two outfits, and who made it is not written', function()
    empty()
    local extdata, real = require('extdata'), nil
    real = extdata.decode
    extdata.decode = function(item)
        if item.slot == 5 then return {augments = {'STR+20', 'none'}, signature = 'Buddy'} end
        if item.slot == 6 then return {augments = {'DEX+20'}, path = 'A', rank = 15} end
        return real(item)
    end
    put(5, 'Camulus\'s Mantle') put(6, 'Camulus\'s Mantle')
    local mob = meet()
    local ids = {}
    for i, at in ipairs({5, 6, 5}) do
        put_on('back', at)
        end_ws(ME, 'Savage Blade', mob.id)
        play(1)
        ids[i] = at
    end
    local l = written()
    extdata.decode = real
    check(l[1].outfit ~= l[2].outfit and l[1].outfit == l[3].outfit, 'the outfits')
    same(worn(l[1].outfit).back, "Camulus's Mantle [STR+20]", 'the first') same(worn(l[2].outfit).back, "Camulus's Mantle [DEX+20, Path A, Rank 15]", 'the second')
    for _, f in ipairs(windower.get_dir(FOLDER)) do check(not read_file(FOLDER .. f):find('Buddy'), 'a name is in ' .. f) end
end)

test('the GearSwap set that is most like it', function()
    empty()
    local gearswap = require('lib/gearswap')
    local real = gearswap.sets
    local sets = {Idle = {head = 'Bronze Cap', body = 'Bronze Harness', main = 'Naegling'},
        WS = {head = 'Brass Cap', main = 'Naegling', body = 'Bronze Cap', back = 'Bronze Cap', ['Savage Blade'] = {head = 'Brass Cap', body = 'Bronze Harness', main = 'Naegling'}}}
    sets.Idle.again = sets -- one that has itself in it
    sets.Jig = {head = 'Bronze Cap', body = 'Bronze Harness', main = 'Naegling'} -- made from the idle set, with a shorter name
    sets.Aa = {['One For All'] = sets.Idle} -- the idle set itself, under another name
    gearswap.sets = function() return sets end
    put_on('main', 3) put_on('body', 4) put_on('head', 2) put_on('back', 7)
    local mob = meet()
    act(ME, 1, 0, mob.id, {message = 1, param = 10})
    put_on('head', 1)
    end_ws(ME, 'Savage Blade', mob.id)
    local l = written()
    gearswap.sets = real
    same(l[1].set, 'Idle', 'the swing') same(l[2].set, 'WS.Savage Blade', 'the weaponskill')
end)

test('an outfit is written once, also after a restart', function()
    empty()
    put_on('head', 1)
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id)
    local first = written()[1].outfit
    log.stop()
    play(2)
    end_ws(ME, 'Savage Blade', mob.id)
    same(written()[2].outfit, first, 'the id')
    worn(first)
end)

test('off writes nothing, and says so', function()
    empty()
    ap('damagelog off')
    check(said('Damage log OFF'), 'it does not say so')
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id)
    same(#written(), 0, 'lines')
    ap('damagelog on')
    ap('use fighting off')
    end_ws(ME, 'Savage Blade', mob.id)
    same(#written(), 0, 'lines with Fighting off')
    ap('use fighting on')
    end_ws(ME, 'Savage Blade', mob.id)
    same(#written(), 1, 'lines when it is on again')
end)

test('the switch on the Config page', function()
    empty()
    local function shown()
        play(1)
        return select(2, browse('GET', '/state')):match('\nuse\tdamagelog\t(%d)') == '1'
    end
    same(shown(), true, 'at first')
    same(browse('POST', '/parts', 'damagelog off'), 200, 'switching it off')
    same(shown(), false, 'after that') same(log.on(), false, 'the log')
    ap('damagelog on')
end)

test('all days together stay under the limit: the oldest goes first', function()
    empty()
    local most = log.MOST
    log.MOST = 2500
    windower.create_dir(FOLDER)
    for _, date in ipairs({'2020-01-01', '2020-01-02', '2020-01-03'}) do
        local f = io.open(log.path('Tester', date), 'wb') f:write(('x'):rep(1000)) f:close()
    end
    log.stop() -- it looks once a day
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id)
    written()
    log.MOST = most
    check(not read_file(log.path('Tester', '2020-01-01')) and read_file(log.path('Tester', '2020-01-02')), 'the wrong days are gone')
end)

------------------------------------------------------------------ comparing

local function many(mob, head, n, damage)
    put_on('head', head)
    for i = 1, n do
        end_ws(ME, 'Savage Blade', mob.id, {param = damage + (i % 2) * 200})
        if i % 20 == 0 then play(2) end
    end
end
local function page(job) return json.decode(select(2, browse('POST', '/damage', job or ''))) end

test('the averages by outfit, with a warning when there are too few', function()
    empty()
    put_on('body', 4)
    local mob = meet()
    many(mob, 1, 5, 10000) many(mob, 2, 5, 12000)
    written()
    play(2)
    local p = page()
    same(p.job, 'COR', 'job') same(p.on, true, 'on')
    local g = p.groups[1]
    same(g.title, 'Savage Blade', 'title') same(#g.rows, 2, 'outfits')
    same(g.rows[1].average, 12120, 'the best average') same(g.rows[1].uses, 5, 'uses')
    same(p.outfits[g.rows[1].outfit].head, 'Bronze Cap', 'what is in it')
    check(g.warn and g.says:find('Too few to compare'), 'no warning: ' .. g.says)
    many(mob, 1, 40, 10000) many(mob, 2, 40, 12000)
    written()
    play(2)
    g = page('COR').groups[1]
    check(not g.warn and g.says:find('did 20%% more than'), 'it does not say which is better: ' .. g.says)
    clear()
    ap('damagelog savage')
    check(said('Savage Blade on COR') and said('45 times') and said('20%% more'), 'not in chat')
    ap('damagelog')
    check(said('Damage log ON: 1 day'), 'not how much there is')
    ap('damagelog fell cleave')
    check(said('Nothing with fell cleave'), 'not that there is none')
    same(browse('POST', '/damage', 'nonsense'), 400, 'a job that is none')
end)

test('they are the same after a restart, also when the last save of them was lost', function()
    empty()
    local mob = meet()
    many(mob, 1, 10, 1000)
    written()
    play(2)
    sums.save()
    many(mob, 1, 10, 1000)
    written()
    sums.forget() -- a crash
    sums.catch_up('Tester')
    same(page().groups[1].rows[1].uses, 20, 'uses')
    sums.save() sums.forget() sums.catch_up('Tester')
    same(page().groups[1].rows[1].uses, 20, 'uses after another')
    local f = io.open(FOLDER .. 'Tester_totals.tsv', 'wb') f:write('read\tx\nCOR\tweaponskill\t\nrubbish') f:close()
    sums.forget() sums.catch_up('Tester')
    same(page().groups[1].rows[1].uses, 20, 'uses from a damaged file')
end)

test('two outfits that do about the same are too close to call', function()
    empty()
    local mob = meet()
    many(mob, 1, 40, 10000) many(mob, 2, 40, 10010)
    written()
    play(2)
    local g = page().groups[1]
    check(g.warn and g.says:find('too close to call'), g.says)
end)

------------------------------------------------------------------ what a review found

test('slow swings are together in one line too', function()
    empty()
    local mob = meet()
    for _ = 1, 9 do
        act(ME, 1, 0, mob.id, {message = 1, param = 10})
        play(2.4)
    end
    local l, uses = written(), 0
    for _, r in ipairs(l) do uses = uses + r.uses end
    same(uses, 9, 'rounds') same(#l, 3, 'lines')
end)

test('gear and levels from before it was off are not used', function()
    empty()
    put_on('head', 1)
    local mob = meet()
    message(174, mob, 125)
    end_ws(ME, 'Savage Blade', mob.id)
    ap('damagelog off')
    play(2)
    put(1, 'Bronze Cap') -- something else in that place of your bag
    ap('damagelog on')
    play(2)
    end_ws(ME, 'Savage Blade', mob.id)
    local l = written()
    put(1, 'Brass Cap')
    same(worn(l[1].outfit).head, 'Brass Cap', 'before') same(worn(l[2].outfit).head, 'Bronze Cap', 'after')
    same(l[1].level, '125', 'level before') same(l[2].level, '', 'level after')
end)

test('an enemy that comes back can have another level', function()
    empty()
    local mob = meet()
    message(174, mob, 125)
    end_ws(ME, 'Savage Blade', mob.id)
    dies(mob)
    local again = add_mob({id = mob.id, name = 'Test Crab', index = mob.index})
    fight(again)
    play(1)
    end_ws(ME, 'Savage Blade', again.id)
    local l = written()
    same(l[1].level, '125', 'the first') same(l[2].level, '', 'the second')
end)

test('one that is absorbed or does nothing is no miss, and not in the averages', function()
    empty()
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id, {message = 238, param = 500})
    end_ws(ME, 'Savage Blade', mob.id, {message = 189, param = 0})
    end_ws(ME, 'Savage Blade', mob.id, {message = 188, param = 0})
    end_ws(ME, 'Savage Blade', mob.id, {param = 1000})
    local l = written()
    same(l[1].misses .. l[2].misses .. l[3].misses, '001', 'misses')
    play(2)
    local r = page().groups[1].rows[1]
    same(r.uses, 2, 'uses') same(r.average, 500, 'average')
end)

test('a magic burst that drains, and the skillchains of Prime weapons', function()
    empty()
    local mob = meet()
    add_mob({id = PET, name = 'Diabolos', spawn_type = 2})
    game.pet = PET
    play(1)
    act(PET, 13, id_of('job_abilities', 'Flaming Crush'), mob.id, {message = 803, param = 900})
    end_ws(ME, 'Savage Blade', mob.id, {param = 8000, has_add_effect = true, add_effect_message = 732, add_effect_param = 5000})
    local l = written()
    same(l[1].kind .. l[1].damage, 'pet burst900', 'the burst') same(l[3].kind .. l[3].what .. l[3].damage, 'skillchainUniversal Enlightenment5000', 'the skillchain')
end)

test('another TP is not a fair comparison, and swings say that speed is not in it', function()
    empty()
    local mob = meet()
    for i, tp in ipairs({2500, 1200}) do
        put_on('head', i)
        for k = 1, 35 do
            game.player.vitals.tp = tp
            use(7, SAVAGE, mob)
            end_ws(ME, 'Savage Blade', mob.id, {param = tp * 10 + k % 2})
            if k % 20 == 0 then play(2) end
        end
        play(2)
    end
    written()
    play(2)
    local g = page().groups[1]
    check(g.warn and g.says:find('2,500 TP') and g.says:find('1,200'), g.says)
    local rounds = sums.ROUNDS
    sums.ROUNDS = 5
    for i = 1, 2 do
        put_on('head', i)
        for _ = 1, 6 do act(ME, 1, 0, mob.id, {message = 1, param = 100 * i}) play(6) end
    end
    written()
    play(2)
    g = page().groups[2]
    sums.ROUNDS = rounds
    check(g.says:find('100%% more') and g.says:find('how fast you swing'), g.says)
    clear()
    ap('damagelog savage')
    check(said('see this as a hint'), 'no caution in chat')
end)

test('it does not open all the old days again and again', function()
    empty()
    windower.create_dir(FOLDER)
    for d = 10, 29 do local f = io.open(log.path('Tester', '2020-01-' .. d), 'wb') f:write(log.HEAD) f:close() end
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id)
    written()
    play(25)
    local real, n = io.open, 0
    io.open = function(name, ...) if name:find('2020-01', 1, true) then n = n + 1 end return real(name, ...) end
    for _ = 1, 5 do end_ws(ME, 'Savage Blade', mob.id) play(3) end
    io.open = real
    same(n, 0, 'old days opened')
    same(page().groups[1].rows[1].uses, 6, 'uses')
end)

test('a day that you make shorter or delete is not counted twice', function()
    empty()
    local mob = meet()
    many(mob, 1, 10, 1000)
    written()
    play(2)
    local text = read_file(today())
    local f = io.open(today(), 'wb') f:write((text:gsub('[^\n]*\n[^\n]*\n[^\n]*\n$', ''))) f:close()
    end_ws(ME, 'Savage Blade', mob.id)
    written()
    play(2)
    check(page().groups[1].rows[1].uses <= 11, 'counted twice: ' .. page().groups[1].rows[1].uses)
    local before = page().groups[1].rows[1].uses
    os.remove(today())
    many(mob, 1, 3, 1000)
    written()
    play(2)
    same(page().groups[1].rows[1].uses, before + 3, 'uses with a new file')
end)

test('totals with nonsense in them are left out', function()
    empty()
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id)
    written()
    play(2)
    sums.save()
    local file = FOLDER .. 'Tester_totals.tsv'
    local text = read_file(file)
    local row = '\tx\taaaaaaa\t\t2026-01-01'
    local f = io.open(file, 'wb')
    f:write(text, 'COR\tnothing', row, ('\t1'):rep(9), '\n', 'COR\tspell', row, ('\t0'):rep(9), '\n', 'COR\tspell', row, ('\tnan'):rep(9), '\n')
    f:close()
    sums.forget()
    local status = browse('POST', '/damage', '')
    same(status, 200, 'the page')
    same(#page().groups, 1, 'what is left')
end)

test('nothing went wrong in it', function()
    for _, l in ipairs(json.decode(select(2, browse('POST', '/logbook', '{}'))).lines) do if l.kind == 'damage' then error(l.text) end end
end)

test('nothing is written for each hit, and stopping writes what is left', function()
    empty()
    local mob = meet()
    end_ws(ME, 'Savage Blade', mob.id)
    same(read_file(today()), nil, 'right away')
    fire('unload')
    same(#read(today()), 1, 'lines after it stopped')
end)
