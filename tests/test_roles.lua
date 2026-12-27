-- Songs, rolls, geomancy, runes and taking buffs off the enemy.
start_addon()
local v, p = game.player.vitals, game.player
local buddy, mob
local function on_screen(text) for _, b in pairs(boxes) do if b.shown ~= false and b.text and b.text:find(text) then return true end end return false end

local function begin(job, sub, what)
    become(job, sub)
    fire('zone change', 291, 291)
    game.party.p1, game.mobs[BUDDY], game.pet = nil, nil, nil
    buddy = add_friend('p1', BUDDY, 'Buddy')
    mob = add_mob({id = 5000, name = 'Test Crab'})
    v.mp, v.mpp, v.tp = 1000, 100, 0
    ap('on')
    for _, x in ipairs({'song', 'roll', 'geo', 'rune', 'dispel'}) do ap(x .. ' off') end
    ap(what .. ' on')
    play(6)
    clear()
end
local function cast_done(name, target, message, param)
    begin_cast(ME, name, target)
    play(1)
    end_cast(ME, name, target, message, param)
end

test('a Bard sings every song on the list, each once', function()
    begin('BRD', 'WHM', 'song')
    knows({'Victory March', 'Advancing March', 'Valor Minuet V'})
    ap('song list')
    local json = require('lib/json')
    local mine = json.decode(select(2, browse('GET', '/profile')))
    mine.magic.songs.list, mine.magic.songs.count, mine.magic.songs.nitro = json.list({'Victory March', 'Valor Minuet V'}), 2, false
    browse('POST', '/profile', json.encode(mine))
    local sung = {}
    for _ = 1, 2 do
        local name = check(wait_for('^/so?n?g?m?a? ', 12), 'it sings nothing'):match('"(.-)"')
        sung[name] = (sung[name] or 0) + 1
        cast_done(name, ME, 230, name == 'Victory March' and 214 or 198)
        p.buffs[#p.buffs + 1] = name == 'Victory March' and 214 or 198
    end
    same(sung['Victory March'], 1, 'Victory March')
    same(sung['Valor Minuet V'], 1, 'Valor Minuet V')
    same(wait_for('"', 15), nil, 'singing again')
end)

local function rolls(name, total) act(ME, 6, id_of('job_abilities', name), ME, {message = 420, param = total}) end
local function corsair()
    begin('COR', 'NIN', 'roll')
    game.abilities = ids_of('job_abilities', {'Phantom Roll', 'Chaos Roll', 'Samurai Roll', 'Double-Up'})
    ap('roll chaos > samurai')
    ap('roll upto 5')
    clear()
    check(check(wait_for('^/ja', 4), 'no roll'):find('"Chaos Roll"'), 'it starts with something else')
    p.buffs = {317, 308} -- Chaos Roll, and doubling up is possible
end

test('a Corsair doubles up a low roll', function()
    corsair()
    rolls('Chaos Roll', 2)
    check(check(wait_for('^/ja', 4), 'nothing'):find('Double%-Up'), 'it does not double up')
end)

test('a Corsair keeps a lucky roll, and goes on to the next', function()
    corsair()
    rolls('Chaos Roll', 4)
    check(check(wait_for('^/ja', 6), 'nothing'):find('Samurai Roll'), 'it doubles up a lucky roll')
end)

test("a Corsair leaves Bolter's Roll alone until they engage", function()
    corsair()
    rolls('Chaos Roll', 4)
    p.buffs = {330}
    play(4)
    clear()
    same(wait_for('^/ja', 6), nil, "rolling over Bolter's Roll")
    fight(mob)
    check(check(wait_for('^/ja', 6), 'no roll once engaged'):find('"Chaos Roll"'), 'it starts with something else')
end)

test("roll now goes over Bolter's Roll without engaging", function()
    corsair()
    rolls('Chaos Roll', 4)
    p.buffs = {330}
    play(4)
    clear()
    ap('roll now')
    check(check(wait_for('^/ja', 6), 'no roll'):find('"%a+ Roll"'), 'it does something else than roll')
end)

test("a Corsair with Bolter's Roll on the list still does the other one", function()
    corsair()
    ap('roll bolter > samurai')
    p.buffs = {330}
    clear()
    check(check(wait_for('^/ja', 6), 'no roll'):find('"Samurai Roll"'), 'it does something else')
end)

test('a Geomancer puts up Indi, and a luopan in a fight', function()
    begin('GEO', 'RDM', 'geo')
    knows({'Indi-Fury', 'Geo-Frailty'})
    ap('geo indi fury')
    ap('geo luopan frailty')
    clear()
    same(wait_for('^/ma', 4), '/ma "Indi-Fury" <me>', 'typed')
    cast_done('Indi-Fury', ME, 0, 0)
    p.buffs = {612}
    same(wait_for('^/ma', 5), nil, 'a luopan without a fight')
    fight(mob)
    same(wait_for('^/ma', 5), '/ma "Geo-Frailty" <t>', 'typed in a fight')
end)

test('geomancy can wait until you engage yourself', function()
    begin('GEO', 'RDM', 'geo')
    knows({'Indi-Fury', 'Geo-Frailty'})
    ap('geo indi off')
    ap('geo luopan frailty')
    ap('geo engaged on')
    clear()
    mob.claim_id, mob.status = BUDDY, 1
    same(wait_for('^/ma', 5), nil, 'a luopan while only your party fights')
    fight(mob)
    same(wait_for('^/ma', 5), '/ma "Geo-Frailty" <t>', 'typed once you engage')
    ap('geo engaged off')
end)

test('geomancy goes Indi, luopan, Entrust, and Blink waits for all of it', function()
    begin('GEO', 'RDM', 'geo')
    knows({'Indi-Fury', 'Indi-STR', 'Geo-Frailty', 'Blink'})
    game.abilities = ids_of('job_abilities', {'Entrust', 'Blaze of Glory'})
    local recast = require('resources').spells[id_of('spells', 'Indi-STR')].recast_id
    local entrust = require('resources').job_abilities[id_of('job_abilities', 'Entrust')].recast_id
    local blaze = require('resources').job_abilities[id_of('job_abilities', 'Blaze of Glory')].recast_id
    ap('geo indi fury')
    ap('geo luopan frailty')
    ap('geo entrust str > Buddy')
    ap('buff on')
    ap('buff blink on')
    p.buffs = {}
    fight(mob)
    clear()
    same(wait_for('^/', 5), '/ma "Indi-Fury" <me>', 'first')
    cast_done('Indi-Fury', ME, 0, 0)
    p.buffs = {612}
    clear()
    check(check(wait_for('^/', 8), 'nothing after Indi'):find('Blaze of Glory'), 'Blaze of Glory is not second')
    game.ability_recasts[blaze] = 600
    clear()
    play(1.5) -- its buff has not shown yet
    same(did('Blink'), nil, 'Blink before the luopan')
    p.buffs = {612, 569}
    same(wait_for('^/', 6), '/ma "Geo-Frailty" <t>', 'then')
    cast_done('Geo-Frailty', mob.id, 0, 0)
    p.buffs, game.pet = {612}, 6000
    add_mob({id = 6000, name = 'Luopan', hpp = 100, spawn_type = 2})
    game.spell_recasts[recast] = 3 * 60
    clear()
    play(4)
    same(did('Blink'), nil, 'Blink while Indi is nearly ready again')
    game.spell_recasts[recast] = 0
    check(check(wait_for('^/', 6), 'nothing after the luopan'):find('"Entrust"'), 'Entrust is not next')
    game.ability_recasts[entrust] = 600
    p.buffs = {612, 584}
    clear()
    check(check(wait_for('^/', 6), 'nothing after Entrust'):find('Indi%-STR'), 'Entrust is not used')
    cast_done('Indi-STR', BUDDY, 0, 0)
    p.buffs = {612}
    clear()
    check(wait_for('Blink', 10), 'Blink never comes')
    ap('buff blink off')
    ap('buff off')
    ap('geo entrust off')
    game.pet, p.buffs, game.abilities, game.ability_recasts, game.spell_recasts = nil, {}, {}, {}, {}
end)

local function bolster(back)
    begin('GEO', 'RDM', 'geo')
    knows({'Indi-Fury', 'Geo-Frailty'})
    game.abilities = ids_of('job_abilities', {'Bolster', 'Full Circle'})
    ap('geo indi fury')
    ap('geo luopan frailty')
    ap('ja bolster on')
    wait_for('^/ma', 4)
    cast_done('Indi-Fury', ME, 0, 0)
    p.buffs = {612}
    play(6)
    clear()
    same(wait_for('Bolster', 4), nil, 'Bolster without a fight')
end

test('Bolster goes before the luopan', function()
    bolster()
    fight(mob)
    same(wait_for('^/', 5), '/ja "Bolster" <me>', 'first')
    p.buffs = {612, 513}
    same(wait_for('^/ma', 6), '/ma "Geo-Frailty" <t>', 'then')
    ap('ja bolster off')
end)

test('Bolster is saved too when the enemy is below its HP limit', function()
    bolster()
    local json = require('lib/json')
    local mine = json.decode(select(2, browse('GET', '/profile')))
    for _, a in ipairs(mine.abilities) do if a.name == 'Bolster' then a.enemy_hpp = 40 end end
    browse('POST', '/profile', json.encode(mine))
    mob.hpp = 39
    fight(mob)
    same(wait_for('Bolster', 5), nil, 'at 39%')
    mob.hpp = 40
    same(wait_for('Bolster', 5), '/ja "Bolster" <me>', 'at 40%')
    mob.hpp = 100
    for _, a in ipairs(mine.abilities) do a.enemy_hpp = nil end
    browse('POST', '/profile', json.encode(mine))
    ap('ja bolster off')
end)

test('Bolster works when you stand back while your party fights', function()
    bolster()
    mob.claim_id, mob.status = BUDDY, 1
    same(wait_for('^/ja', 5), '/ja "Bolster" <me>', 'typed')
    ap('ja bolster off')
end)

test('a luopan from before Bolster is placed again, once', function()
    bolster()
    ap('ja bolster off')
    fight(mob)
    wait_for('^/ma', 5)
    cast_done('Geo-Frailty', mob.id, 0, 0)
    game.pet = 6000
    add_mob({id = 6000, name = 'Luopan', hpp = 83, spawn_type = 2})
    play(6)
    clear()
    p.buffs = {612, 513}
    check(check(wait_for('^/ja', 5), 'nothing'):find('Full Circle'), 'the old luopan stays')
    game.pet = nil
    same(wait_for('^/ma', 8), '/ma "Geo-Frailty" <t>', 'typed')
    cast_done('Geo-Frailty', mob.id, 0, 0)
    game.pet = 6000
    play(6)
    clear()
    same(wait_for('Full Circle', 8), nil, 'again')
    game.pet, p.buffs = nil, {}
end)

test('a luopan you cast by hand is placed again for Bolster too', function()
    bolster()
    ap('ja bolster off')
    ap('geo off')
    fight(mob)
    cast_done('Geo-Frailty', mob.id, 0, 0)
    game.pet = 6000
    add_mob({id = 6000, name = 'Luopan', hpp = 83, spawn_type = 2})
    play(6)
    ap('geo on')
    clear()
    same(wait_for('Full Circle', 5), nil, 'without Bolster')
    p.buffs = {612, 513}
    check(wait_for('Full Circle', 5), 'the one cast by hand stays')
    game.pet, p.buffs = nil, {}
end)

test('the geomancy box follows what you cast by hand', function()
    begin('GEO', 'RDM', 'geo')
    ap('geo off')
    ap('overlay geo on')
    cast_done('Indi-Haste', ME, 0, 0)
    p.buffs = {612}
    play(1)
    check(on_screen('Indi%-Haste.*Attack speed %+'), 'your Indi and what it does are not in the box')
    cast_done('Geo-Frailty', mob.id, 0, 0)
    game.pet = 6000
    add_mob({id = 6000, name = 'Luopan', hpp = 83, spawn_type = 2})
    play(1)
    check(on_screen('Geo%-Frailty.*Defense %-.*83%%.*on Test Crab'), 'your luopan is not in the box')
    cast_done('Indi-Fury', BUDDY, 0, 0)
    play(1)
    check(on_screen('Indi%-Fury.*Attack %+.*on Buddy'), 'the one from Entrust is not in the box')
    check(on_screen('Indi%-Haste'), 'Entrust took your own out of the box')
    p.buffs, game.pet = {}, nil
    play(8)
    check(not on_screen('Indi%-Haste') and not on_screen('Geo%-Frailty'), 'they are still in the box')
    play(200)
    check(not on_screen('Indi%-Fury'), 'the one from Entrust never ends')
end)

test('the timers box counts down your buffs and recasts', function()
    become('WAR', 'NIN')
    ap('overlay countdown on')
    local res, kinds, times = require('resources'), '', ''
    local ends = ((os.time() - 1009810800 + 90) * 60) % 2 ^ 32
    for i = 1, 32 do kinds, times = kinds .. bytes(i == 1 and 33 or 255, 2), times .. bytes(i == 1 and ends or 0, 4) end
    p.buffs = {33} -- Haste
    fire('incoming chunk', 0x063, bytes(0, 4) .. bytes(9, 2) .. bytes(0, 2) .. kinds .. times, '', false)
    game.ability_recasts[res.job_abilities[id_of('job_abilities', 'Berserk')].recast_id] = 200
    game.spell_recasts[res.spells[id_of('spells', 'Utsusemi: Ni')].recast_id] = 40 * 60
    play(1)
    check(on_screen('On you.*1:%d%d.*Haste'), 'the buff is not in the box')
    check(on_screen('Ready in.*Utsusemi: Ni.*3:20.*Berserk'), 'the recasts are not in the box, soonest first')
    ap('overlay countdown off')
    play(1)
    check(not on_screen('Ready in'), 'the box is still there')
    ap('overlay countdown on')
    p.buffs, game.ability_recasts, game.spell_recasts = {}, {}, {}
    play(1)
    check(not on_screen('Ready in') and not on_screen('On you'), 'an empty box stays')
end)

test('the geomancy box still knows your Indi after a reload', function()
    local function fresh() return assert(loadfile(windower.addon_path .. 'lib/colure.lua'))() end
    local function look(left) return {now = 100, player = {name = 'Reloader', main_job = 'GEO', sub_job = 'RDM'}, lasts = {[612] = left and {left}}, buffs = {[612] = true}, members = {}, have = {}, recast = {}} end
    local before = fresh()
    before.landed({en = 'Indi-Fury'}, ME, {me = true}, 94)
    before.list(look(170))
    same(fresh().list(look(170))[1].name, 'Indi-Fury', 'after a reload')
    same(fresh().list(look())[1].name, 'Indi-Fury', 'before the game says how long it has left')
    same(fresh().list(look(60))[1].name, 'Indi spell', 'one cast while AutoPilot was off')
end)

test('a Rune Fencer keeps the runes you picked', function()
    begin('RUN', 'WAR', 'rune')
    game.abilities = ids_of('job_abilities', {'Ignis', 'Lux'})
    ap('rune ignis ignis lux')
    clear()
    same(wait_for('^/ja', 3), nil, 'without a fight')
    fight(mob)
    same(wait_for('^/ja', 10), '/ja "Ignis" <me>', 'first')
    p.buffs = {523}
    same(wait_for('^/ja', 10), '/ja "Ignis" <me>', 'second')
    p.buffs = {523, 523}
    same(wait_for('^/ja', 10), '/ja "Lux" <me>', 'third')
    p.buffs = {523, 523, 529}
    play(1)
    clear()
    same(wait_for('^/ja', 10), nil, 'a fourth')
end)

test('Dispel when the enemy puts something up, and not before', function()
    begin('RDM', 'BLM', 'dispel')
    knows({'Dispel'})
    fight(mob)
    same(wait_for('^/ma', 3), nil, 'without anything to take off')
    act(mob.id, 11, id_of('monster_abilities', 'Scissor Guard'), mob.id, {message = 186, param = 93})
    same(wait_for('^/ma', 5), '/ma "Dispel" <t>', 'typed')
end)
