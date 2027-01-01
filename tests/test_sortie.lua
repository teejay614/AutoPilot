-- Sortie, Sector C: a Cachaemic enemy is left alive until somebody magic bursts on it. See lib/sortie.lua.
start_addon()
local sortie, overkill = require('lib/sortie'), require('lib/overkill')
local v, ONE, TWO = game.player.vitals, 5100, 5101
local function on_screen(text) for _, b in pairs(boxes) do if b.shown ~= false and b.text and b.text:find(text) then return true end end return false end
local left, does = overkill.left, overkill.does
local one, two
local function begin(name)
    become('WAR', 'SAM')
    fire('zone change', 291, 291)
    play(7)
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval'})
    one = add_mob({id = ONE, name = name or 'Cachaemic Corse'})
    two = nil
    game.mobs[TWO] = nil
    overkill.left, overkill.does = function() end, function() end
    add_friend('p1', BUDDY, 'Buddy')
    game.party.party1_count = 2
    v.tp = 0
    ap('sortie on') ap('on') ap('ja off') ap('sc off') ap('ws on') ap('ws tp 1000')
    fight(one)
    play(1)
    clear()
end
local function bursts(target, message, actor) end_cast(actor or BUDDY, 'Thunder', target, message or 252, 500) play(0.3) end
local function goes(what) v.tp = 1500 same(wait_for('^/ws', 3), '/ws "Upheaval" <t>', what) v.tp = 0 play(5) clear() end
local function waits(what) v.tp = 1500 same(wait_for('^/ws', 3), nil, what) v.tp = 0 end
local function line() return (sortie.line(one, nil)) end
local function count() return select(2, sortie.line(one, nil)) end

test('only a spell that bursts on that enemy counts, and each enemy once', function()
    begin()
    same(line(), 'BURST FIRST', 'at first')
    bursts(ONE, 2)
    bursts(ONE, 85)
    act(BUDDY, 13, 1, ONE, {message = 379, param = 900})
    same(line(), 'BURST FIRST', 'no burst, a resisted one and a blood pact')
    two = add_mob({id = TWO, name = 'Cachaemic Ghost', far = 6})
    bursts(TWO)
    same(line(), 'BURST FIRST', 'a burst on another one')
    bursts(ONE)
    bursts(ONE)
    same(line(), 'OK TO KILL', 'a burst on it')
    same(count(), '2 of 6', 'the count')
end)

test('an area spell counts for the ones it burst on', function()
    begin()
    two = add_mob({id = TWO, name = 'Cachaemic Ghost', far = 6})
    local function t(id, message) return {id = id, actions = {{message = message, param = 1}}} end
    sortie.seen({category = 4, targets = {t(ONE, 85), t(TWO, 268)}}, function(id) return game.mobs[id] end)
    same(sortie.needs(one), true, 'resisted') same(sortie.needs(two), false, 'asleep')
end)

test('after six nothing is held back, and zoning or reset starts again', function()
    begin()
    for i = 1, 6 do
        add_mob({id = 5200 + i, name = 'Cachaemic Ghost'})
        bursts(5200 + i)
    end
    same(line(), 'OK TO KILL', 'six are done') same(count(), '6 of 6', 'the count')
    ap('sortie reset')
    same(line(), 'BURST FIRST', 'reset')
    bursts(ONE)
    fire('zone change', 291, 291)
    same(count(), '0 of 6', 'zoned')
    for i = 1, 6 do game.mobs[5200 + i] = nil end
end)

test('one that died is forgotten, as its number is used again', function()
    begin()
    bursts(ONE)
    sortie.died(ONE)
    same(line(), 'BURST FIRST', 'the next one')
    same(count(), '1 of 6', 'the count stays')
end)

test('a weaponskill waits only when it could kill', function()
    begin()
    overkill.does = function() return 20000 end
    overkill.left = function() return 50000 end
    one.hpp = 25
    goes('it has far more than twice the damage left')
    overkill.left = function() return 40000 end
    waits('twice the damage is what it has left')
    bursts(ONE)
    goes('after the burst')
end)

test('without numbers it goes by HP', function()
    begin()
    one.hpp = 31
    goes('at 31%')
    one.hpp = 29
    waits('at 29%')
    ap('sortie kill')
    goes('you let it go')
end)

test('another enemy, or switched off, is fought as usual', function()
    begin('Abject Corse')
    one.hpp = 10
    same(sortie.line(one), nil, 'no box')
    goes('another enemy')
    begin()
    one.hpp = 10
    ap('sortie off')
    goes('switched off')
end)

test('after a skillchain it waits for the burst, and goes on when that is over', function()
    begin()
    end_ws(BUDDY, 'Tachi: Fudo', ONE)
    play(4)
    end_ws(BUDDY, 'Tachi: Kasha', ONE, {has_add_effect = true, add_effect_message = 288, add_effect_param = 100})
    clear()
    v.tp = 1500
    same(wait_for('^/ws', 7), nil, 'during the time to burst')
    same(wait_for('^/ws', 8), '/ws "Upheaval" <t>', 'after it')
    v.tp = 0
    play(15)
    clear()
    end_ws(BUDDY, 'Tachi: Kasha', ONE, {has_add_effect = true, add_effect_message = 288, add_effect_param = 100})
    play(1)
    bursts(ONE)
    goes('right after the burst')
end)

test('nearly dead it turns you away, still cures, and turns you back after the burst', function()
    begin()
    local turned = {}
    local turn = windower.ffxi.turn
    windower.ffxi.turn = function(way) turned[#turned + 1] = way game.mobs[ME].facing, game.mobs[ME].heading = way, way end
    one.hpp = 16
    play(2)
    same(#turned, 0, 'at 16%')
    one.hpp = 14
    play(2)
    check(#turned > 0 and math.abs(math.abs(turned[#turned]) - math.pi) < 0.3, 'not turned away: ' .. tostring(turned[#turned]))
    waits('turned away')
    same(#turned, 1, 'it turns once')
    bursts(ONE)
    play(1)
    check(math.abs(turned[#turned]) < 0.3, 'not turned back: ' .. tostring(turned[#turned]))
    goes('after the burst')
    begin()
    one.hpp = 14
    play(2)
    ap('sortie off')
    play(1)
    check(math.abs(turned[#turned]) < 0.3, 'not turned back when switched off')
    windower.ffxi.turn = turn
end)

test('healing goes on while you are turned away, and damage waits', function()
    begin()
    become('WHM', 'SCH')
    knows({'Cure IV', 'Dia II', 'Paralyze'})
    v.mp, v.mpp, v.max_mp = 1000, 100, 1000
    ap('on') ap('cure on') ap('debuff on') ap('debuff dia on') ap('debuff paralyze on')
    one.hpp = 14
    fight(one)
    health(game.party.p1, 40)
    clear()
    check(wait_for('^/ma "Cure', 6), 'no cure')
    health(game.party.p1, 100)
    play(6)
    check(not did('Dia'), 'Dia went')
    same(sortie.harmless('Paralyze'), true, 'Paralyze') same(sortie.harmless('Dia II'), false, 'Dia II')
    same(sortie.hurts('High Jump'), true, 'High Jump') same(sortie.hurts('Berserk'), false, 'Berserk')
end)

test('what you press by hand still goes, facing the enemy', function()
    begin()
    one.hpp = 14
    v.tp = 1500
    play(2)
    local turned
    local turn = windower.ffxi.turn
    windower.ffxi.turn = function(way) turned = way game.mobs[ME].facing, game.mobs[ME].heading = way, way end
    play(2)
    same(press('/ws "Upheaval" <t>'), nil, 'it waits until you face it')
    check(wait_for('^/ws "Upheaval"', 3), 'it did not go')
    check(turned and math.abs(turned) < 0.3, 'it went while you were turned away')
    windower.ffxi.turn = turn
    v.tp = 0
end)

test('no area weaponskill while one close to you needs its burst', function()
    begin()
    bursts(ONE)
    same(sortie.close({target = one, enemies = {}}), false, 'nobody else')
    two = add_mob({id = TWO, name = 'Cachaemic Ghost', far = 6})
    same(sortie.close({target = one, enemies = {two}}), true, 'one is close')
    two.distance = 21 * 21
    same(sortie.close({target = one, enemies = {two}}), false, 'it is far')
end)

test('the box shows with Auto off, and the choices are on the page', function()
    begin()
    ap('off')
    play(1)
    check(on_screen('BURST FIRST'), 'no box')
    ap('on')
    one.hpp = 14
    play(1)
    check(on_screen('HOLDING') and on_screen('turned away'), 'it does not say why')
    bursts(ONE)
    play(1)
    check(on_screen('OK TO KILL'), 'it does not say it may die')
    local options = require('lib/options')
    same(options.change({key = 'sortie', id = 'low', value = 40}), nil, 'changing it')
    check(options.change({key = 'sortie', id = 'low', value = 40.5}), 'half a percent')
    one.hpp = 100
    ap('sortie off')
    play(1)
    check(not on_screen('OK TO KILL'), 'the box stays')
    overkill.left, overkill.does = left, does
end)
