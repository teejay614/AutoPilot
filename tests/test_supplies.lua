-- Running low on tomahawks, ninjutsu tools and food (lib/supplies.lua).
start_addon()
local json = require('lib/json')
local TOMAHAWK, SHIHEI, SHIKA = 'Thr. Tomahawk', 'Shihei', 'Shikanofuda'
local LOW, OUT = 'Low on Throwing Tomahawks: 25 left', "Out of Throwing Tomahawks, can't use Tomahawk"

local function empty(bag) for i = 1, 80 do game.items[bag][i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end end
local function said(text)
    local n = 0
    for _, line in ipairs(chat) do if line:find(text, 1, true) then n = n + 1 end end
    return n
end
local function supplies_said() return said('Low on') + said('Out of') end
local function profile(change)
    local mine = json.decode(select(2, browse('GET', '/profile')))
    change(mine)
    same(browse('POST', '/profile', json.encode(mine)), 200, 'saving')
end
local function state(name) return (select(2, browse('GET', '/state')):match('ja\t' .. name .. '\t%d\t([^\n]*)')) end
local function zone_starts() fire('incoming chunk', 0x00A, ('\0'):rep(256), '', false) end
local function bags_sent(all) fire('incoming chunk', 0x01D, '\0\0\0\0' .. string.char(all and 1 or 0) .. ('\0'):rep(7), '', false) end

-- A fight as Warrior with Tomahawk on, and this many of them. Restocked first, so nothing is left from the test before.
local function begin(count, off)
    ap('off')
    empty('inventory') empty('wardrobe')
    become('WAR', 'SAM')
    ap('fight off') ap('run off')
    carry(1, 'Holy Water', 1)
    carry(2, TOMAHAWK, 99)
    game.abilities = ids_of('job_abilities', {'Tomahawk'})
    profile(function(p) p.abilities = json.list({{name = 'Tomahawk', on = not off, enemy = true}}) end)
    play(2)
    if count then carry(2, TOMAHAWK, count) else empty('inventory') carry(1, 'Holy Water', 1) end
    play(1.5) -- it counts once a second
    fight(add_mob({id = 5000, name = 'Test Crab'}))
    clear()
    ap('on')
    clear()
end
-- As Ninja, or with it as support job, with Utsusemi on.
local function ninja(main, sub, items, off)
    ap('off')
    empty('inventory')
    become(main, sub)
    knows({'Utsusemi: Ichi', 'Migawari: Ichi'})
    carry(1, 'Holy Water', 1)
    carry(2, SHIHEI, 99) carry(3, SHIKA, 99) carry(4, 'Mokujin', 99)
    profile(function(p)
        p.abilities, p.magic.buffs.on = json.list({}), not off
        p.magic.buffs.list = json.list({{name = 'Utsusemi', on = true}, {name = 'Migawari', on = true}})
    end)
    play(2)
    empty('inventory')
    carry(1, 'Holy Water', 1)
    local at = 1
    for name, count in pairs(items) do at = at + 1 carry(at, name, count) end
    play(1.5)
    ap('on')
    clear()
end

test('low on tomahawks is said once, in chat and in the log', function()
    begin(26)
    play(3)
    same(supplies_said(), 0, 'said at 26')
    carry(2, TOMAHAWK, 25)
    play(3)
    same(said(LOW), 1, 'said at 25')
    check(select(2, browse('GET', '/state')):find(LOW, 1, true), 'not in the log')
    carry(2, TOMAHAWK, 24)
    play(5)
    same(supplies_said(), 1, 'said again')
end)

test('out of tomahawks is said once, and it is not tried any more', function()
    begin(1)
    check(wait_for('"Tomahawk"', 3), 'not used with one left')
    empty('inventory') carry(1, 'Holy Water', 1)
    play(2)
    clear()
    play(70, 'closely')
    same(said(OUT), 0, 'said again')
    same(wait_for('Tomahawk', 3), nil, 'tried')
    same(state('Tomahawk'), 'out of Throwing Tomahawks', 'its state')
end)

test('none when Auto starts is said once, and nothing before that', function()
    begin()
    ap('off')
    clear()
    play(3)
    begin()
    play(5)
    same(said(OUT), 1, 'out')
    same(said('Low on'), 0, 'low')
end)

test('after more than 25 it is said again, and Tomahawk is used again', function()
    begin()
    play(3)
    carry(2, TOMAHAWK, 10)
    check(wait_for('"Tomahawk"', 3), 'not used with ten')
    same(supplies_said(), 1, 'said with ten')
    empty('inventory') carry(1, 'Holy Water', 1)
    play(3)
    same(supplies_said(), 1, 'said without having had more than 25')
    carry(2, TOMAHAWK, 99)
    play(3)
    carry(2, TOMAHAWK, 25)
    play(3)
    same(said(LOW), 1, 'said after restocking')
end)

test('switched off, or another job: nothing is said', function()
    begin(nil, true)
    play(3)
    same(supplies_said(), 0, 'said while it is off')
    begin()
    game.abilities = {}
    play(3)
    clear()
    carry(2, TOMAHAWK, 99)
    play(2)
    empty('inventory') carry(1, 'Holy Water', 1)
    play(3)
    same(supplies_said(), 0, 'said on a job without it')
end)

test('worn or in a wardrobe counts, in your bazaar or your satchel does not', function()
    begin()
    game.items.wardrobe[1] = {id = id_of('items', TOMAHAWK), count = 60, status = 0, slot = 1, bazaar = 0}
    check(wait_for('"Tomahawk"', 3), 'not used from the wardrobe')
    empty('wardrobe')
    carry(2, TOMAHAWK, 60, 5)
    play(2)
    clear()
    play(2)
    same(supplies_said(), 0, 'said while they are on you')
    carry(2, TOMAHAWK, 60, 25)
    game.items.satchel[1] = {id = id_of('items', TOMAHAWK), count = 60, status = 0, slot = 1, bazaar = 0}
    play(2)
    same(said(OUT), 1, 'out')
    empty('satchel')
end)

test('while zoning, your bags are not believed until the game sent them all', function()
    begin(60)
    play(2)
    zone_starts()
    empty('inventory')
    play(3)
    carry(1, 'Holy Water', 1)
    bags_sent(false)
    play(5)
    same(supplies_said(), 0, 'said while loading')
    carry(2, TOMAHAWK, 60)
    bags_sent(true)
    play(3)
    same(supplies_said(), 0, 'said after loading')
    zone_starts()
    empty('inventory') carry(1, 'Holy Water', 1)
    bags_sent(true)
    play(3)
    same(said(OUT), 1, 'said when they really are gone')
end)

test('an empty inventory is one the game did not send yet', function()
    begin(60)
    empty('inventory')
    play(5)
    same(supplies_said(), 0, 'said')
end)

test('shadows need Shihei, and Shikanofuda does not help with Ninja as support job', function()
    ninja('WAR', 'NIN', {[SHIKA] = 99})
    play(5)
    same(said("Out of Shihei, can't cast Utsusemi"), 1, 'out')
    same(#typed, 0, 'typed')
    check(select(2, browse('GET', '/state')):find("Can't cast Utsusemi: out of Shihei.", 1, true), 'not on the page')
    carry(5, SHIHEI, 20)
    check(wait_for('Utsusemi: Ichi', 3), 'not cast with Shihei')
end)

test('a Ninja uses Shikanofuda too, and several ninjutsu share one warning', function()
    ninja('NIN', 'WAR', {[SHIKA] = 60})
    check(wait_for('Utsusemi: Ichi', 4), 'not cast')
    same(supplies_said(), 0, 'said at 60')
    carry(2, SHIKA, 25)
    play(3)
    same(said('Low on Shikanofuda: 25 left'), 1, 'low')
    same(supplies_said(), 1, 'said in all')
    empty('inventory') carry(1, 'Holy Water', 1)
    play(3)
    same(said("Out of Shihei and Shikanofuda, can't cast Utsusemi"), 1, 'out')
    same(said("Out of Mokujin and Shikanofuda, can't cast Migawari"), 1, 'out of the other')
end)

test('with buffs switched off, nothing is said about tools', function()
    ninja('NIN', 'WAR', {}, true)
    play(4)
    same(supplies_said(), 0, 'said')
end)

-- Auto on with these foods in the list, {name, on}, and this many of each in the bag. Restocked first, like the others.
local function eater(list, bag, off)
    ap('off')
    empty('inventory')
    become('WAR', 'SAM')
    ap('fight off') ap('run off')
    carry(1, 'Holy Water', 1)
    local rules = {}
    for i, x in ipairs(list) do
        rules[i] = {item = x[1], food = true, on = x[2]}
        carry(i + 1, x[1], 12)
    end
    profile(function(p) p.abilities, p.medicine = json.list({}), {on = false, food = not off, rules = json.list(rules)} end)
    game.player.buffs = {251} -- you have eaten
    play(2)
    empty('inventory')
    carry(1, 'Holy Water', 1)
    for i, x in ipairs(list) do if bag[x[1]] then carry(i + 1, x[1], bag[x[1]]) end end
    play(1.5)
    clear()
    ap('on')
    clear()
end
local GRAPE, CREPE = 'Grape Daifuku', 'Pear Crepe'
local LOW_FOOD, NO_FOOD = 'Low on food: 2 Grape Daifuku left', 'Out of food: no more Grape Daifuku'

test('low on food is said once at 2, and out of food once at none', function()
    eater({{GRAPE, true}}, {[GRAPE] = 3})
    play(3)
    same(supplies_said(), 0, 'said at 3')
    carry(2, GRAPE, 2)
    play(3)
    same(said(LOW_FOOD), 1, 'said at 2')
    carry(2, GRAPE, 1)
    play(3)
    same(supplies_said(), 1, 'said again at 1')
    empty('inventory') carry(1, 'Holy Water', 1)
    play(5)
    same(said(NO_FOOD), 1, 'said at none')
    same(supplies_said(), 2, 'said in all')
    carry(2, GRAPE, 12)
    play(3)
    carry(2, GRAPE, 2)
    play(3)
    same(said(LOW_FOOD), 2, 'said after restocking')
end)

test('all the food that is on counts together, and what is off does not', function()
    eater({{GRAPE, true}, {CREPE, true}}, {[CREPE] = 12})
    play(3)
    same(supplies_said(), 0, 'said with other food left')
    eater({{GRAPE, true}, {CREPE, true}}, {[GRAPE] = 1, [CREPE] = 1})
    play(3)
    same(said('Low on food: 1 Grape Daifuku and 1 Pear Crepe left'), 1, 'one of each')
    eater({{GRAPE, true}, {CREPE, false}}, {[CREPE] = 12})
    play(3)
    same(said(NO_FOOD), 1, 'only food that is off')
end)

test('nothing about food with food off, Auto off, an empty list, or while zoning', function()
    eater({{GRAPE, true}}, {}, true)
    play(3)
    same(supplies_said(), 0, 'said with food off')
    eater({}, {})
    play(3)
    same(supplies_said(), 0, 'said with an empty list')
    eater({{GRAPE, true}}, {[GRAPE] = 12})
    ap('off')
    empty('inventory') carry(1, 'Holy Water', 1)
    clear()
    play(3)
    same(supplies_said(), 0, 'said with Auto off')
    eater({{GRAPE, true}}, {[GRAPE] = 12})
    play(2)
    zone_starts()
    empty('inventory') carry(1, 'Holy Water', 1)
    play(3)
    same(supplies_said(), 0, 'said while loading')
    carry(2, GRAPE, 12)
    bags_sent(true)
    play(3)
    same(supplies_said(), 0, 'said after loading')
end)

------------------------------------------------------------------ the box

-- The lines of the Running low box as plain words, or nil when it is not there.
local function low_box(list, p)
    local supplies, view = require('lib/supplies'), require('lib/view')
    local text = view.supplies(supplies.short(list, p))
    return text and text:gsub('\\cs%b()', ''):gsub('\\cr', ''):gsub('%s+', ' ') or nil
end
local function bags(items, more)
    local s = {items = items, stock = items, supplies = {}}
    for k, v in pairs(more or {}) do s[k] = v end
    return s
end
local function rules(med, food, ...)
    local list = {}
    for i, x in ipairs({...}) do list[i] = {item = x[1], food = x[2] or nil, on = x[3] ~= false} end
    return {medicine = {on = med, food = food, rules = list}}
end

test('the box: out first, then low, and nothing with plenty', function()
    local p = rules(true, true, {'Echo Drops'}, {'Holy Water'}, {GRAPE, true})
    same(low_box(bags({['Echo Drops'] = 12, ['Holy Water'] = 3, [GRAPE] = 3}), p), nil, 'with plenty')
    same(low_box(bags({['Echo Drops'] = 2, [GRAPE] = 1}), p), 'Running low out Holy Water 2 Echo Drops 1 Grape Daifuku', 'the box')
    local tomahawk = {name = 'Tomahawk', item = {id = 1, name = 'Throwing Tomahawks'}, count = 0, others = 0}
    same(low_box(bags({['Echo Drops'] = 12, ['Holy Water'] = 12, [GRAPE] = 12}, {supplies = {tomahawk}}), p), 'Running low out Throwing Tomahawks', 'tomahawks')
    tomahawk.count = 26
    same(low_box(bags({['Echo Drops'] = 12, ['Holy Water'] = 12, [GRAPE] = 12}, {supplies = {tomahawk}}), p), nil, '26 tomahawks')
end)

test('the box leaves out what is off, and medicine you only get in a battlefield', function()
    same(low_box(bags({}), rules(false, false, {'Echo Drops'}, {GRAPE, true})), nil, 'both switches off')
    same(low_box(bags({}), rules(true, true, {'Echo Drops', nil, false}, {GRAPE, true, false})), nil, 'both items off')
    same(low_box(bags({}), rules(true, true, {'Lucid Potion I'}, {"Monarch's Drink"}, {'Poison Buffer'}, {'Healing Salve I'})), nil, 'temporary items')
    same(low_box(bags({['Hi-Elixir'] = 1}), rules(true, true, {'Hi-Elixir'})), nil, 'one elixir')
    same(low_box(bags({}), rules(true, true, {'Hi-Elixir'})), 'Running low out Hi-Elixir', 'no elixir')
    local empty_bags = {items = {}, supplies = {}}
    same(low_box(empty_bags, rules(true, true, {'Echo Drops'})), nil, 'bags that are not there yet')
end)

test('the box: one food left of several is enough, and with none it names them all', function()
    local p = rules(true, true, {GRAPE, true}, {CREPE, true})
    same(low_box(bags({[CREPE] = 12}), p), nil, 'plenty of the other')
    same(low_box(bags({[CREPE] = 1}), p), 'Running low 1 Pear Crepe', 'one left')
    same(low_box(bags({}), p), 'Running low out Grape Daifuku out Pear Crepe', 'none')
end)

local function on_screen(text) for _, b in pairs(boxes) do if b.shown ~= false and b.text and b.text:find(text) then return true end end return false end
test('with that switched on it is on the Damage card, and its own box is away', function()
    eater({{GRAPE, true}}, {})
    ap('show scoreboard on') ap('overlay fight wide') ap('overlay fight low') play(3)
    local function card() for _, c in ipairs(require('lib/strip').now().columns) do if c.key == 'damage' then return c.text end end return '' end
    check(card():find('RUNNING LOW.*Grape Daifuku'), 'not on the card: ' .. card()) check(not on_screen('Running low'), 'its own box is there too')
    ap('off') play(3) check(not on_screen('Running low'), 'its own box is there with Auto off') ap('on') play(3)
    ap('overlay fight low') play(3)
    check(on_screen('Running low'), 'its own box did not come back') check(not card():find('RUNNING LOW'), 'still on the card')
    ap('overlay fight apart') ap('overlay fight off') ap('show scoreboard off') play(1)
end)

test('the box is on your screen until you switch it off or have enough again', function()
    eater({{GRAPE, true}}, {})
    play(2)
    check(on_screen('Running low.*out.*Grape Daifuku'), 'not on the screen')
    ap('overlay supplies off')
    play(1)
    check(not on_screen('Running low'), 'still there')
    ap('overlay supplies on')
    play(1)
    check(on_screen('Running low'), 'not back')
    carry(2, GRAPE, 12)
    play(3)
    check(not on_screen('Running low'), 'there with plenty')
end)
