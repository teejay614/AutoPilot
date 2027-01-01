-- Fighting as a Warrior: weaponskills, skillchains, abilities, medicine, picking enemies and running.
start_addon()
local v = game.player.vitals
local mob
local function begin(main, sub) -- Warrior/Samurai unless you say
    become(main or 'WAR', sub or 'SAM')
    wear('main', 'Bravura')
    game.mobs[5000], game.mobs[5001], game.mobs[5002], game.party.p1, game.mobs[BUDDY] = nil, nil, nil, nil, nil
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval', "Ukko's Fury", 'Full Break', 'Steel Cyclone'})
    v.tp = 0
    health(nil, 100)
    mob = add_mob({id = 5000, name = 'Test Crab'})
    require('lib/breaks').clear() -- each test has a new enemy, with the same number
    for _, line in ipairs({'on', 'fight off', 'run off', 'camp off', 'enemy clear', 'sc auto', 'ja on', 'combat on'}) do ap(line) end
    play(6) -- whatever was going on is over
    clear()
end
local function far(m, yalms) m.x, m.distance = yalms, yalms * yalms end
local function no_ws(seconds, what) same(wait_for('^/ws', seconds), nil, what) end

test('it waits for 1000 TP, then uses your favourite weaponskill', function()
    begin()
    fight(mob)
    v.tp = 900
    no_ws(3, 'a weaponskill at 900 TP')
    v.tp = 1000
    same(wait_for('^/ws', 2), '/ws "Upheaval" <t>', 'typed')
end)

test('it types nothing at all with Auto off', function()
    begin()
    ap('off')
    fight(mob)
    v.tp = 3000
    play(5)
    same(#typed, 0, 'things typed')
end)

test('temporary items: a drink in a fight without its buff, a salve for the pet', function()
    begin()
    local function temporary(name) game.items.temporary[1] = {id = id_of('items', name), count = 1, status = 0, slot = 1, bazaar = 0} end
    ap('med on')
    ap("med add Monarch's Drink")
    temporary("Monarch's Drink")
    same(wait_for('^/item', 3), nil, 'a drink outside a fight')
    fight(mob)
    game.player.buffs = {170}
    same(wait_for('^/item', 3), nil, 'a drink with Regain on')
    game.player.buffs = {}
    same(wait_for('^/item', 5), '/item "Monarch\'s Drink" <me>', 'typed')
    ap("med remove Monarch's Drink")
    ap('med add Healing Salve I')
    temporary('Healing Salve I')
    add_mob({id = 5003, name = 'Test Pet', hpp = 90})
    game.pet = 5003
    clear()
    same(wait_for('^/item', 3), nil, 'a salve for a healthy pet')
    game.mobs[5003].hpp = 30
    same(wait_for('^/item', 5), '/item "Healing Salve I" <me>', 'typed')
    ap('med remove Healing Salve I')
    ap('med off')
    game.pet, game.mobs[5003], game.items.temporary[1].id = nil, nil, 0
end)

test('//ap ws tp and //ap ws off', function()
    begin()
    ap('ws tp 2000')
    fight(mob)
    v.tp = 1500
    no_ws(3, 'a weaponskill at 1500 TP')
    v.tp = 2000
    check(wait_for('^/ws', 2), 'nothing at 2000 TP')
    ap('ws off')
    play(4)
    no_ws(3, 'a weaponskill after //ap ws off')
    ap('ws on')
    ap('ws tp 1000')
end)

test('not from too far away', function()
    begin()
    far(mob, 10)
    fight(mob)
    v.tp = 1500
    no_ws(3, 'a weaponskill from 10 yalms')
end)

test('it closes a skillchain somebody else opened, in the window', function()
    begin()
    add_friend('p1', BUDDY, 'Buddy')
    fight(mob)
    play(1)
    local opened = game.clock
    end_ws(BUDDY, 'Upheaval', mob.id)
    v.tp = 1000
    same(wait_for('^/ws', 10), '/ws "Ukko\'s Fury" <t>', 'typed')
    local after = game.clock - opened
    check(after >= 3 and after < 10, ('%.1f seconds after the opener'):format(after))
    v.tp = 0
    end_ws(ME, "Ukko's Fury", mob.id, {has_add_effect = true, add_effect_message = 288, add_effect_param = 500})
    check(select(2, browse('GET', '/state')):find('Light'), 'the page does not know about the skillchain')
end)

test('an order of your own with nothing in it closes them too, as the page says', function()
    begin()
    ap('sc custom')
    add_friend('p1', BUDDY, 'Buddy')
    fight(mob)
    play(1)
    local opened = game.clock
    end_ws(BUDDY, 'Upheaval', mob.id)
    v.tp = 1000
    same(wait_for('^/ws', 10), '/ws "Ukko\'s Fury" <t>', 'typed')
    local after = game.clock - opened
    check(after >= 3 and after < 10, ('%.1f seconds after the opener'):format(after))
    v.tp = 0
    end_ws(ME, "Ukko's Fury", mob.id, {has_add_effect = true, add_effect_message = 288, add_effect_param = 500})
    check(select(2, browse('GET', '/state')):find('Light'), 'the page does not know about the skillchain')
    ap('sc auto')
end)

test("a chain of your own closes off somebody else's weaponskill when your next step does not fit", function()
    begin()
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval', "King's Justice", 'Full Break'})
    ap("chain full break > upheaval > king's justice")
    ap('sc custom')
    ap('ja off')
    add_friend('p1', BUDDY, 'Buddy')
    fight(mob)
    clear()
    v.tp = 1000
    no_ws(2, 'your chain opens at 2000 TP')
    end_ws(BUDDY, "King's Justice", mob.id) -- Fragmentation: Upheaval makes Light, Full Break only Distortion
    same(wait_for('^/ws', 8), '/ws "Upheaval" <t>', 'closing Buddy')
    v.tp = 0
    play(15)
    clear()
    v.tp = 1000
    end_ws(BUDDY, 'Armor Break', mob.id) -- Impaction: nothing of yours goes on that
    no_ws(6, 'nothing fits on Armor Break')
    play(10)
    clear()
    end_ws(ME, "King's Justice", mob.id) -- your own by hand: your chain goes on as you made it
    v.tp = 2000
    same(wait_for('^/ws', 8), '/ws "Full Break" <t>', 'your order after your own')
    ap('chain clear') ap('sc auto') ap('ja on')
    stop_fighting()
    game.party.p1, game.mobs[BUDDY], game.party.party1_count = nil, nil, 1
end)

test('a chain of your own goes in your order', function()
    begin()
    ap("chain full break > upheaval > ukko's fury")
    ap('sc custom')
    ap('sc tp 1000')
    fight(mob)
    for _, name in ipairs({'Full Break', 'Upheaval', "Ukko's Fury"}) do
        v.tp = 1500
        same(wait_for('^/ws', 14), '/ws "' .. name .. '" <t>', 'typed')
        v.tp = 0
        end_ws(ME, name, mob.id)
    end
    ap('chain clear')
end)

test('each step of your own chain waits for its own TP, but not until the chain is lost', function()
    begin()
    ap("chain full break > upheaval > ukko's fury")
    ap('sc custom')
    ap('sc tp 2000')
    ap('ws tp 1300 full break')
    ap('ws tp 1500 upheaval')
    ap("ws tp 3000 ukko's fury")
    fight(mob)
    v.tp = 1200
    no_ws(3, 'the first step below its own TP')
    v.tp = 1300
    same(wait_for('^/ws', 3), '/ws "Full Break" <t>', 'the first step, at its own TP and not at 2000')
    v.tp = 1200
    end_ws(ME, 'Full Break', mob.id)
    no_ws(4.5, 'the second step below its own TP')
    v.tp = 1500
    same(wait_for('^/ws', 2), '/ws "Upheaval" <t>', 'the second step')
    v.tp = 1200
    end_ws(ME, 'Upheaval', mob.id)
    same(wait_for('^/ws', 12), '/ws "Ukko\'s Fury" <t>', 'the third step, before the window shuts')
    for _, name in ipairs({'full break', 'upheaval', "ukko's fury"}) do ap('ws tp 0 ' .. name) end
    ap('chain clear')
end)

test('a planned skillchain goes through with every step linking', function()
    begin()
    ap('sc 2')
    fight(mob)
    v.tp = 1500
    local first = check(wait_for('^/ws', 5), 'no opener'):match('"(.+)"')
    v.tp = 0
    end_ws(ME, first, mob.id)
    v.tp = 1500
    local second = check(wait_for('^/ws', 10), 'no second step'):match('"(.+)"')
    local chain, list = require('lib/chain'), require('resources').weapon_skills
    local function props(name)
        local w, t = list[id_of('weapon_skills', name)], {}
        for _, k in ipairs({'skillchain_a', 'skillchain_b', 'skillchain_c'}) do if w[k] and w[k] ~= '' then t[#t + 1] = w[k] end end
        return t
    end
    check(chain.link(props(first), props(second)), first .. ' and ' .. second .. ' do not link')
end)

test('abilities: used when ready, not again while they recharge or are active', function()
    begin()
    game.abilities = ids_of('job_abilities', {'Berserk', 'Aggressor'})
    fight(mob)
    v.tp = 1000
    same(wait_for('^/ja', 3), '/ja "Berserk" <me>', 'first')
    game.ability_recasts[require('resources').job_abilities[id_of('job_abilities', 'Berserk')].recast_id] = 300
    game.player.buffs = {56}
    same(wait_for('^/ja', 5), '/ja "Aggressor" <me>', 'second')
    game.player.buffs = {56, 58}
    same(wait_for('^/ja', 4), nil, 'third')
    ap('ja berserk off')
    game.player.buffs, game.ability_recasts = {58}, {}
    same(wait_for('^/ja "Berserk"', 4), nil, 'after switching it off')
    ap('ja berserk on')
end)

test('an ability with an enemy HP limit is saved for the next enemy', function()
    local json = require('lib/json')
    local function limit(at) -- set on the page, and read back from what was saved
        local mine = json.decode(select(2, browse('GET', '/profile')))
        for _, a in ipairs(mine.abilities) do if a.name == 'Berserk' then a.enemy_hpp, a.when = at, at and 'always' or nil end end
        same(browse('POST', '/profile', json.encode(mine)), 200, 'saving')
        become('WAR', 'SAM') -- loads it again
        play(1)
        for _, a in ipairs(json.decode(select(2, browse('GET', '/profile'))).abilities) do
            if a.name == 'Berserk' then return same(a.enemy_hpp, at, 'the limit after loading') end
        end
        error('no Berserk in the profile')
    end
    local function shown(text) for _, b in pairs(boxes) do if b.text and b.text:find(text, 1, true) then return true end end end
    begin()
    game.abilities = ids_of('job_abilities', {'Berserk'})
    v.tp = 1000
    mob.hpp = 5
    fight(mob)
    same(wait_for('^/ja', 3), '/ja "Berserk" <me>', 'with no limit')
    game.abilities = {}
    limit(30)
    ap('on') -- changing job turned it off
    game.abilities = ids_of('job_abilities', {'Berserk'})
    mob.hpp = 29
    fight(mob)
    clear()
    same(wait_for('^/ja', 4), nil, 'at 29%')
    check(select(2, browse('GET', '/state')):find('ja\tBerserk\t1\tenemy below 30%% HP'), 'the page does not say why')
    check(shown('Berserk: enemy below 30% HP'), 'the box does not say why')
    fight(add_mob({id = 5001, name = 'Next Crab'}))
    same(wait_for('^/ja', 3), '/ja "Berserk" <me>', 'on the next enemy')
    play(4)
    game.mobs[5001].hpp = 30
    clear()
    same(wait_for('^/ja', 6), '/ja "Berserk" <me>', 'at exactly 30%')
    game.mobs[5000], game.mobs[5001] = nil, nil
    stop_fighting()
    play(4)
    clear()
    same(wait_for('^/ja', 40), '/ja "Berserk" <me>', 'without an enemy, when it may go outside fights')
    limit(nil)
end)

test('the circles know their monsters by model, then by name', function()
    local families = require('lib/families')
    same(families.of({name = 'Test Crab'}), nil, 'a crab')
    same(families.of({name = 'Anything', models = {421}}), 'Dragon', 'the dragon model')
    same(families.of({name = 'Anything', models = {564}}), 'Undead', 'the skeleton model')
    same(families.of({name = 'Anything', models = {412}}), 'Arcana', 'the magic pot model')
    same(families.of({name = 'Anything', models = {1727}}), 'Demon', 'the imp model')
    same(families.of({name = 'Spiny Puk', models = {99999}}), 'Dragon', 'a puk the model list does not know')
    same(families.of({name = 'Wight Lord'}), 'Undead', 'a wight with no model')
    same(families.of({name = 'Dragon Rabbit', models = {268}}), nil, 'a rabbit model with a dragon name')
    same(families.of({name = 'Impish Bat'}), nil, 'only whole words count')
    same(families.waits('Ancient Circle', {target = {name = 'Test Crab'}}), 'only against dragons', 'waiting text')
    same(families.waits('Berserk', {target = {name = 'Test Crab'}}), nil, 'other abilities')
end)

test('Ancient Circle: only against a dragon, and not while it is on', function()
    begin('DRG', 'SAM')
    game.abilities = ids_of('job_abilities', {'Ancient Circle'})
    ap('ja ancient circle on')
    fight(mob)
    same(wait_for('^/ja', 4), nil, 'against a crab')
    local wyvern = add_mob({id = 5001, name = 'Test Wyvern', models = {318}})
    fight(wyvern)
    same(wait_for('^/ja', 3), '/ja "Ancient Circle" <me>', 'against a wyvern')
    game.player.buffs = {118}
    same(wait_for('^/ja', 4), nil, 'while it is on')
    game.player.buffs = {}
    game.ability_recasts[require('resources').job_abilities[id_of('job_abilities', 'Ancient Circle')].recast_id] = 300
    same(wait_for('^/ja', 4), nil, 'while it recharges')
    game.ability_recasts = {}
    ap('ja ancient circle off')
    same(wait_for('^/ja', 4), nil, 'switched off')
    stop_fighting()
end)

test('Holy Circle on a skeleton, Warding Circle on an imp', function()
    local bones, imp
    local function as(main, ability)
        begin(main, 'WAR')
        game.abilities = ids_of('job_abilities', {ability})
        ap('ja ' .. ability:lower() .. ' on')
        bones = add_mob({id = 5001, name = 'Test Bones', models = {564}})
        imp = add_mob({id = 5002, name = 'Test Imp', models = {1727}})
    end
    as('PLD', 'Holy Circle')
    fight(imp)
    same(wait_for('^/ja', 4), nil, 'Holy Circle against an imp')
    fight(bones)
    same(wait_for('^/ja', 3), '/ja "Holy Circle" <me>', 'against a skeleton')
    ap('ja holy circle off')
    as('SAM', 'Warding Circle')
    fight(bones)
    same(wait_for('^/ja', 4), nil, 'Warding Circle against a skeleton')
    fight(imp)
    same(wait_for('^/ja', 3), '/ja "Warding Circle" <me>', 'against an imp')
    ap('ja warding circle off')
    stop_fighting()
end)

test('amnesia, sleep, stun and towns stop it', function()
    for _, buff in ipairs({16, 2, 10}) do
        begin()
        fight(mob)
        game.player.buffs, v.tp = {buff}, 3000
        no_ws(3, 'a weaponskill with status ' .. buff)
    end
    begin()
    game.zone = id_of('zones', 'Lower Jeuno')
    fight(mob)
    v.tp = 3000
    no_ws(3, 'a weaponskill in town')
    game.zone = 291
end)

test('Doom: Holy Water at once, and no weaponskills', function()
    begin()
    carry(1, 'Holy Water', 3)
    ap('med on')
    fight(mob)
    game.player.buffs, v.tp = {15}, 3000
    same(wait_for('.', 3), '/item "Holy Water" <me>', 'typed first')
    no_ws(2, 'a weaponskill with Doom')
    ap('med off')
end)

-- Choosing a target is a packet to your own game, like pressing Tab.
local function targets() for _, p in ipairs(packets_sent) do if p.incoming and p.id == 0x058 then return true end end return false end

test('it picks the nearest free enemy and attacks it', function()
    begin()
    mob.claim_id, mob.status = 77, 1 -- somebody else's
    add_mob({id = 5001, name = 'Free Crab', far = 8})
    ap('fight aggressive') -- the Combat page's name for any
    same(wait_for_attack(3), 5001, 'attacked')
    same(wait_for('^/attack', 1), nil, 'typed /attack as well')
end)

test('with a pause set, it targets first and attacks after it', function()
    begin()
    mob.claim_id, mob.status = 77, 1
    add_mob({id = 5001, name = 'Free Crab', far = 8})
    ap('fight any')
    ap('fight wait 2')
    for _ = 1, 20 do if not targets() then play(0.1) end end
    check(targets(), 'it did not target anything')
    game.target = 5001 -- the game does what the packet says
    same(wait_for_attack(1), nil, 'attacked before the pause was over')
    same(wait_for_attack(3), 5001, 'attacked')
    ap('fight wait 0')
end)

-- One free enemy that the game won't let you attack yet
local function refused_setup()
    begin()
    game.mobs[5000] = nil
    local m = add_mob({id = 5002, name = 'New Crab', far = 8})
    ap('fight any')
    return m
end

test('an enemy that just appeared is attacked again right away when the game ignores the first tries', function()
    local m = refused_setup()
    for try = 1, 5 do same(wait_for_attack(3), 5002, 'try ' .. try .. ', attacked') end
    fight(m)
    play(2)
    local _, page = browse('POST', '/diary', '')
    check(page:find('Attacked New Crab at try 5, %d+ s after the first'), 'the diary does not say it took five tries')
end)

test('the diary says why the game refused an attack, and nothing when the first try works', function()
    local m = refused_setup()
    same(wait_for_attack(3), 5002, 'attacked')
    local message = '\0\0\0\0' .. bytes(ME, 4) .. bytes(m.id, 4) .. bytes(0, 8) .. bytes(0, 4) .. bytes(4, 2) .. '\0\0'
    fire('incoming chunk', 0x029, message, message, false, false)
    same(wait_for_attack(3), 5002, 'attacked again')
    fight(m)
    play(2)
    local _, page = browse('POST', '/diary', '')
    check(page:find('Attacked New Crab at try 2, %d+ s after the first: too far away'), 'the diary does not say why')

    m = refused_setup()
    m.name = 'Easy Crab'
    same(wait_for_attack(3), 5002, 'attacked')
    fight(m)
    play(2)
    _, page = browse('POST', '/diary', '')
    check(not page:find('Attacked Easy Crab'), 'it writes about an attack that just worked')
end)

test('refused attacks from earlier fights do not count, as a new enemy gets the number of the dead one', function()
    local m = refused_setup()
    game.abilities = ids_of('job_abilities', {'Provoke'})
    far(m, 3)
    for round = 1, 6 do -- each time the first attack is refused, the second works, and Provoke follows at once
        same(wait_for_attack(3), 5002, 'round ' .. round .. ', attacked')
        same(wait_for_attack(3), 5002, 'round ' .. round .. ', attacked again')
        fight(m)
        play(1)
        stop_fighting()
        m.hpp, m.claim_id, m.status = 0, 0, 0
        play(3)
        m.hpp = 100
    end
end)

test('the diary counts the tries for each enemy when two refuse at once', function()
    local m = refused_setup()
    m.name = 'Near Crab'
    local other = add_mob({id = 5001, name = 'Next Crab', far = 9})
    local tries = {[5001] = 0, [5002] = 0}
    for _ = 1, 4 do
        local id = wait_for_attack(3)
        tries[id] = tries[id] + 1
    end
    check(tries[5001] == 2 and tries[5002] == 2, 'it does not take turns')
    fight(other)
    play(2)
    local _, page = browse('POST', '/diary', '')
    check(page:find('Attacked Next Crab at try 2'), 'the diary does not say so')
end)

test('tries from long ago are not in the diary', function()
    local m = refused_setup()
    m.name = 'Old Crab'
    for _ = 1, 2 do same(wait_for_attack(3), 5002, 'attacked') end
    ap('fight off')
    play(70)
    fight(m)
    play(2)
    local _, page = browse('POST', '/diary', '')
    check(not page:find('Attacked Old Crab'), 'it counts them')
end)

test('an enemy that can not be attacked is left alone for a while', function()
    refused_setup()
    for _ = 1, 5 do wait_for_attack(3) end
    same(wait_for_attack(8), nil, 'still trying')
end)

test('it runs in as soon as it attacks, before the game shows you fighting', function()
    begin()
    game.mobs[5000] = nil
    local m = add_mob({id = 5001, name = 'Far Crab', far = 12})
    ap('run on')
    ap('fight any')
    same(wait_for_attack(3), 5001, 'attacked')
    game.target = m.id -- your cursor followed, but the game hasn't said you are fighting yet
    play(0.5)
    check(type(running) == 'number', 'it waits for the game before running')
    fight(m)
    play(0.5)
    check(type(running) == 'number', 'it stops running once the game says you are fighting')
end)

test("it leaves other people's enemies and your never list alone", function()
    begin()
    mob.claim_id, mob.status = 77, 1
    add_mob({id = 5001, name = 'Never Crab', far = 8})
    ap('enemy never Never Crab')
    ap('fight any')
    play(4)
    same(targets(), false, 'it targets something')
end)

test('from a list, only what is on it', function()
    begin()
    ap('enemy add Listed Crab')
    ap('fight selective') -- the Combat page's name for list
    play(3)
    same(targets(), false, 'it targets something else')
    add_mob({id = 5001, name = 'Listed Crab', far = 12})
    play(3)
    same(targets(), true, 'it targets what is on the list')
end)

test('from a list, it also fights back against what is not on it, and then goes on with the list', function()
    begin()
    mob.status = 1 -- Test Crab isn't on the list
    add_mob({id = 5001, name = 'Listed Crab', far = 12})
    ap('enemy add Listed Crab')
    act(5000, 1, 0, 9999, {message = 1, param = 40}) -- it hits a stranger: not your fight
    ap('fight selective')
    same(wait_for_attack(3), 5001, 'attacked while nothing was hitting you')

    begin()
    mob.status = 1
    add_mob({id = 5001, name = 'Listed Crab', far = 12})
    ap('enemy add Listed Crab')
    act(5000, 1, 0, ME, {message = 1, param = 40}) -- now it hits you
    ap('fight selective')
    same(wait_for_attack(3), 5000, 'attacked first')
    game.mobs[5000] = nil -- it died
    same(wait_for_attack(5), 5001, 'attacked next')
    play(35) -- long enough to forget who hit you, for the next test
end)

test('from a list, it leaves an enemy set to never alone even when it hits you', function()
    begin()
    mob.status = 1
    ap('enemy never Test Crab')
    act(5000, 1, 0, ME, {message = 1, param = 40})
    ap('fight selective')
    play(3)
    same(targets(), false, 'it targets something')
    play(35)
end)

test('only what fights you: an enemy hitting you before anyone has claimed it, but not one hitting a stranger', function()
    begin()
    mob.status = 1 -- awake and fighting, but nobody has hit it, so the game shows it as free
    ap('fight passive') -- the Combat page's name for party
    play(3)
    same(targets(), false, 'it attacks an enemy that is not fighting you')
    act(5000, 1, 0, 9999, {message = 1, param = 40}) -- it hits somebody outside your party
    play(3)
    same(targets(), false, 'it attacks an enemy hitting a stranger')
    act(5000, 1, 0, ME, {message = 1, param = 40}) -- now it hits you
    for _ = 1, 30 do if not targets() then play(0.1) end end
    check(targets(), 'it did not fight back')
    same(wait_for_attack(3), 5000, 'attacked')
end)

test('an enemy that hit you is forgotten after a while', function()
    begin()
    mob.status = 1
    act(5000, 11, 0, ME, {message = 185, param = 40}) -- one of its moves on you
    play(35)
    clear()
    ap('fight party')
    play(3)
    same(targets(), false, 'it still thinks the enemy is fighting you')
end)

test('it runs to your enemy, and stops when it is there', function()
    begin()
    far(mob, 12)
    ap('run on')
    fight(mob)
    play(1)
    check(type(running) == 'number', 'it does not run')
    far(mob, 2)
    play(1)
    same(running, false, 'running')
end)

test('it never runs while Auto is off or you are not fighting', function()
    begin()
    ap('run on')
    far(mob, 12)
    play(2)
    same(running, false, 'running without a fight')
    ap('off')
    fight(mob)
    play(2)
    same(running, false, 'running with Auto off')
end)

test('it runs straight at the enemy, and gives up when it gets no closer', function()
    begin()
    far(mob, 12)
    ap('run on')
    fight(mob)
    local ways, stood = {}, false
    for _ = 1, 400 do -- it runs, but gets nowhere
        play(0.1)
        if running then ways[('%.1f'):format(running)] = true else stood = true end
    end
    local n = 0
    for _ in pairs(ways) do n = n + 1 end
    same(n, 1, 'ways it ran')
    check(stood, 'it keeps running without a break')
    check(select(2, browse('GET', '/state')):find("Can't reach Test Crab"), 'it does not say so')
    ap('run off')
end)

test("the box says why it leaves an enemy it can't reach", function()
    begin()
    far(mob, 12)
    ap('run on')
    ap('fight any')
    fight(mob)
    local why
    for _ = 1, 400 do -- it runs, but gets nowhere
        play(0.1)
        for _, b in pairs(boxes) do why = why or b.text and b.text:find("Can't reach Test Crab, looking for another enemy", 1, true) end
    end
    check(did('^/attack off'), 'it does not leave it')
    check(why, 'the box does not say why')
    ap('fight off')
    ap('run off')
end)

-- Runs at Test Crab and gets nowhere, until it gives up. Then that one is gone.
local function cant_reach()
    mob = add_mob({id = 5000, name = 'Test Crab'})
    far(mob, 12)
    fight(mob)
    clear()
    check(wait_for('^/attack off', 30), 'it does not give up')
    stop_fighting()
    game.mobs[5000] = nil
    play(4)
end
local function box_says(text)
    for _, b in pairs(boxes) do if b.text and b.text:find(text) then return true end end
    return false
end
local function start_listed()
    begin()
    ap('run on')
    ap('fight list')
    ap('enemy add Test Crab')
end
local function end_listed()
    stop_fighting()
    game.mobs[5000], game.mobs[5001] = nil, nil
    for _, line in ipairs({'enemy clear', 'fight off', 'run off'}) do ap(line) end
    play(1)
end

test("a spot it can't get to is skipped for two minutes at most, however often it failed there", function()
    start_listed()
    for _ = 1, 2 do cant_reach() play(125, 'closely') end
    cant_reach()
    add_mob({id = 5001, name = 'Test Crab', far = 11})
    same(wait_for_attack(20), nil, 'attacked right after')
    check(box_says("Skipping Test Crab: couldn't get to it, trying again in %d+s"), 'the box does not say why')
    check(not box_says('Nothing on your list'), 'the box says there is nothing')
    same(wait_for_attack(125), 5001, 'attacked later')
    end_listed()
end)

test("an enemy a few yalms from one it can't get to is still attacked", function()
    start_listed()
    cant_reach() -- at 12 yalms
    add_mob({id = 5001, name = 'Test Crab', far = 5})
    same(wait_for_attack(5), 5001, 'attacked')
    end_listed()
end)

test('running to the enemy also keeps you facing it, and without either it leaves you be', function()
    local turned
    local turn = windower.ffxi.turn
    windower.ffxi.turn = function(to) turned = to end
    local function looking_away(run)
        begin()
        far(mob, 2)
        ap('face off')
        ap(run and 'run on' or 'run off')
        game.mobs[ME].heading, game.mobs[ME].facing = math.pi, math.pi -- the enemy is the other way
        fight(mob)
        turned = nil
        play(2)
        return turned
    end
    local with, without = looking_away(true), looking_away(false)
    windower.ffxi.turn = turn
    game.mobs[ME].heading, game.mobs[ME].facing = 0, 0
    ap('run off')
    check(with and math.abs(with) < 0.1, 'it does not turn to the enemy')
    same(without, nil, 'turned with both off')
end)

test('it goes behind the enemy when you ask', function()
    begin()
    far(mob, 2)
    ap('run on')
    ap('side behind') -- it looks at you, so you are in front
    fight(mob)
    play(1)
    check(type(running) == 'number', 'it stays in front')
    mob.heading, mob.facing = 0, 0 -- now it looks away
    play(2)
    same(running, false, 'running when it is behind it')
    ap('side any')
end)

test('it stands opposite your party when you ask, so a cone at you misses them', function()
    begin()
    local friends, me = {}, game.mobs[ME]
    for i = 1, 3 do friends[i] = add_friend('p' .. i, 7000 + i, 'Friend' .. i).mob friends[i].x, friends[i].y = -2, i - 2 end
    far(mob, 2)
    ap('run on') ap('side opposite')
    fight(mob)
    play(1)
    check(type(running) == 'number', 'it stays beside them')
    me.x = 4 -- through to the other side: the enemy is at 2, they are at -2
    play(2) same(running, false, 'running when it is opposite them')
    for i = 1, 3 do friends[i].x = 6 end -- they came after you
    play(2) same(running, false, 'running around it, away from who follows')
    for i = 1, 3 do friends[i].x = -2 end
    me.x = 0
    friends[1].x, friends[1].y, friends[2].x, friends[2].y, friends[3].x, friends[3].y = 2, 3, 4.6, -1.5, -0.6, -1.5 -- all around it
    play(20) same(running, false, 'running with them all around it')
    for i = 1, 3 do friends[i].x, friends[i].y = -60, 0 end
    play(20) same(running, false, 'running with them far away')
    me.x = 0 for i = 1, 3 do game.party['p' .. i], game.mobs[7000 + i] = nil, nil end
    game.party.party1_count = 1
    ap('side any')
end)

test('safer gear when your HP is low, and back', function()
    begin()
    fire('addon command', 'gs', 'Normal,,Normal|DT,')
    ap('lowhp on')
    play(1)
    health(nil, 30)
    play(2)
    check(ordered('offensemode DT'), 'it does not change to DT')
    clear()
    health(nil, 95)
    play(2)
    check(ordered('offensemode Normal'), 'it does not change back')
    ap('lowhp off')
end)

test('it calls your trusts out of combat, and not in a fight', function()
    begin()
    knows({'Kupipi'})
    ap('trust add Kupipi')
    ap('trust on')
    same(wait_for('^/ma', 4), '/ma "Kupipi" <me>', 'typed')
    add_friend('p1', 0x200009, 'Kupipi').mob.is_npc = true
    same(wait_for('^/ma', 12), nil, 'calling it again')
    game.party.p1 = nil
    fight(mob)
    play(3)
    clear()
    same(wait_for('^/ma', 5), nil, 'calling it in a fight')
    ap('trust off')
end)

test('a trust that did not come out is called again before it attacks', function()
    begin()
    knows({'Kupipi'})
    ap('trust add Kupipi')
    ap('order trusts combat')
    ap('trust on')
    ap('fight any')
    far(mob, 8)
    same(wait_for('^/ma', 4), '/ma "Kupipi" <me>', 'typed')
    -- You moved: it calls again right away, and that is not the game refusing it.
    begin_cast(ME, 'Kupipi', ME)
    play(0.5)
    act(ME, 8, 28787, ME, {message = 0, param = id_of('spells', 'Kupipi')})
    clear()
    for _ = 1, 60 do -- still walking when the call should have been done
        game.mobs[ME].x = game.mobs[ME].x + 0.1
        play(0.1)
    end
    same(#typed, 0, 'things typed while walking')
    same(wait_for('^/ma', 1), '/ma "Kupipi" <me>', 'typed after it was interrupted')
    -- Refused once: it waits and tries again, and leaves the enemy alone.
    same(wait_for_attack(9), nil, 'attacking before the trust is out')
    same(wait_for('^/ma', 3), '/ma "Kupipi" <me>', 'typed after it was refused')
    -- Refused again: trusts are probably not allowed here, so it fights without.
    same(wait_for_attack(12), 5000, 'attacked')
    game.mobs[ME].x = 0
    ap('trust off')
    ap('trust clear')
    ap('fight off')
end)

-- What the game said on 2027-01-01, when somebody in the party lost their connection.
test('a trust the game refuses for a moment is called again, and the fight waits for it', function()
    begin()
    knows({'Kupipi'})
    ap('trust add Kupipi')
    ap('order trusts combat')
    ap('trust on')
    ap('fight any')
    far(mob, 8)
    local function line(text) fire('incoming text', text, text, 123, 123, false) end
    -- The place isn't free yet: it goes on fighting, and doesn't stand around for it.
    check(wait_for('^/ma "Kupipi"', 4), 'it did not call')
    line('You have called forth your maximum number of alter egos.')
    same(wait_for_attack(9), 5000, 'attacked while the place is not free')
    -- After that fight it is too soon for a spell. That passes, so it calls again before it attacks.
    fight(mob)
    play(35)
    clear()
    stop_fighting()
    mob.claim_id, mob.status = 0, 0
    far(mob, 8)
    check(wait_for('^/ma "Kupipi"', 4), 'it did not call after the fight')
    line('Unable to cast spells at this time.')
    clear()
    same(wait_for_attack(6), nil, 'attacking before it called again')
    check(did('^/ma "Kupipi"') or wait_for('^/ma "Kupipi"', 3), 'it did not call again')
    -- Out at last
    add_friend('p1', 0x200009, 'Kupipi').mob.is_npc = true
    same(wait_for_attack(9), 5000, 'attacked once the trust is out')
    game.party.p1 = nil
    ap('trust off')
    ap('trust clear')
    ap('fight off')
end)

test('the diary says why a trust did not come out, in the words of the game', function()
    begin()
    knows({'Kupipi'})
    ap('diary on')
    ap('trust add Kupipi')
    ap('trust on')
    local function diary() local _, page = browse('POST', '/diary', '') return page end
    local function line(text, mode) fire('incoming text', text, text, mode, mode, false) end
    check(wait_for('^/ma "Kupipi"', 4), 'it did not call')
    line('Buddy : i cannot use my trust here', 13)
    line('Unable to see the target.', 123)
    line('You are unable to use Trust magic at this time.', 123)
    play(8)
    check(diary():find("Couldn't call Kupipi: You are unable to use Trust magic at this time.", 1, true), 'the reason is not in it')
    check(not diary():find('i cannot use my trust', 1, true), 'what somebody said is in it')
    check(wait_for('^/ma "Kupipi"', 15), 'it did not call again')
    play(8)
    check(diary():find("Couldn't call Kupipi: the game didn't say why", 1, true), 'no line when the game says nothing')
    ap('trust off')
    ap('trust clear')
end)

test('it does not wait for a trust when an enemy is on you', function()
    begin()
    knows({'Kupipi'})
    ap('trust add Kupipi')
    ap('order trusts combat')
    ap('trust on')
    ap('fight any')
    far(mob, 8)
    same(wait_for('^/ma', 4), '/ma "Kupipi" <me>', 'typed')
    play(5.5) -- refused
    mob.claim_id, mob.status = ME, 1
    same(wait_for_attack(3), 5000, 'attacked')
    ap('trust off')
    ap('trust clear')
    ap('fight off')
end)

test('Auto goes off when you zone, unless you want it to stay on', function()
    begin()
    fire('zone change', 100, 291)
    check(said('Auto OFF'), 'it stays on')
    ap('on')
    ap('zone off')
    clear()
    fire('zone change', 291, 100)
    same(said('Auto OFF'), nil, 'in chat after //ap zone off')
    ap('zone on')
end)

test('your choices are still there after changing jobs', function()
    begin()
    ap('ws tp 1700')
    ap('ja aggressor off')
    become('MNK', 'WAR')
    become('WAR', 'SAM')
    play(1)
    local p = require('lib/json').decode(select(2, browse('GET', '/profile')))
    same(p.ws.tp, 1700, 'TP')
    local found
    for _, a in ipairs(p.abilities) do if a.name == 'Aggressor' then found = a end end
    same(found and found.on, false, 'Aggressor')
end)

test('a nearly dead enemy gets your strongest weaponskill, not the start of a new chain', function()
    begin()
    local overkill = require('lib/overkill')
    local left, does, hp = overkill.left, overkill.does, 100000
    overkill.left = function() return hp end
    overkill.does = function(ws) return ({['Full Break'] = 4000, Upheaval = 25000, ["Ukko's Fury"] = 15000})[ws] end
    ap("chain full break > upheaval > ukko's fury")
    ap('sc custom')
    ap('ja off')
    ap('sc breaks off')
    ap('ws tp 1000')
    fight(mob)
    clear()
    v.tp = 1500
    no_ws(3, 'the chain waits for 2000 TP while it has a lot of HP')
    v.tp = 2000
    same(wait_for('^/ws', 3), '/ws "Full Break" <t>', 'typed with a lot of HP left')
    v.tp = 0
    play(15)
    clear()
    hp = 40000
    v.tp = 1000
    same(wait_for('^/ws', 3), '/ws "Upheaval" <t>', 'typed when it is nearly dead')
    v.tp = 0
    play(15)
    clear()
    ap('sc finish off')
    v.tp = 1500
    no_ws(3, 'switched off, the chain waits again')
    ap('sc finish on')
    overkill.does = function(ws) return ws == 'Upheaval' and 25000 or nil end
    no_ws(3, 'nothing is known about the first step yet')
    overkill.left, overkill.does = left, does
    ap('sc breaks on')
    ap('chain clear') ap('sc auto') ap('ja on')
    stop_fighting()
end)

test('closing a skillchain goes by the damage of the weaponskill and the skillchain together', function()
    local overkill = require('lib/overkill')
    local does = overkill.does
    for _, mode in ipairs({'custom', 'auto'}) do
        begin()
        game.weapon_skills = ids_of('weapon_skills', {'Upheaval', "Ukko's Fury", 'Full Break'})
        ap("chain full break > upheaval")
        ap('sc ' .. mode)
        ap('ja off')
        add_friend('p1', BUDDY, 'Buddy')
        fight(mob)
        local function closes(opener, upheaval, ukkos, wanted, what)
            overkill.does = function(ws) return ({Upheaval = upheaval, ["Ukko's Fury"] = ukkos})[ws] end
            v.tp = 0
            play(15)
            clear()
            end_ws(BUDDY, opener, mob.id)
            v.tp = 1000
            same(wait_for('^/ws', 8), '/ws "' .. wanted .. '" <t>', mode .. ', ' .. what)
        end
        closes('Tachi: Fudo', nil, nil, "Ukko's Fury", 'the highest level without numbers')
        closes('Tachi: Fudo', 27000, 17000, 'Upheaval', 'with Fusion it does more than the other with Light')
        closes('Tachi: Fudo', 20000, 17000, "Ukko's Fury", 'with Light it does more than the other with Fusion')
        closes('Tachi: Kaiten', 20000, 17000, 'Upheaval', 'both make Light')
        closes('Tachi: Kaiten', 27000, nil, "Ukko's Fury", 'nothing is known about the one with the highest level')
    end
    overkill.does = does
    ap('chain clear') ap('sc auto') ap('ja on')
    stop_fighting()
    game.party.p1, game.mobs[BUDDY], game.party.party1_count = nil, nil, 1
end)

test('Full Break once on each enemy, then your chain goes on without it', function()
    begin()
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval', "King's Justice", 'Full Break'})
    ap("chain full break > upheaval > king's justice > upheaval")
    ap('sc custom')
    ap('sc tp 1000')
    ap('ja off')
    fight(mob)
    clear()
    local function next_is(name, what)
        v.tp = 1500
        same(wait_for('^/ws', 14), '/ws "' .. name .. '" <t>', what)
        v.tp = 0
    end
    next_is('Full Break', 'the first step')
    end_ws(ME, 'Full Break', mob.id)
    play(15) -- the window is gone, so your order starts over
    clear()
    next_is('Upheaval', 'it has Full Break on it')
    end_ws(ME, 'Upheaval', mob.id)
    next_is("King's Justice", 'the step after it')
    play(15)
    clear()
    require('lib/breaks').died(mob.id)
    next_is('Full Break', 'a new enemy with the same number')
    add_friend('p1', BUDDY, 'Buddy')
    end_ws(BUDDY, 'Full Break', mob.id)
    play(15)
    clear()
    next_is('Upheaval', 'Full Break from Buddy')
    play(15)
    clear()
    ap('sc breaks off')
    next_is('Full Break', 'switched off')
    ap('sc breaks on')
    play(125, 'closely')
    clear()
    next_is('Full Break', 'after two minutes')
    play(15)
    clear()
    local overkill = require('lib/overkill')
    local left, does = overkill.left, overkill.does
    require('lib/breaks').died(mob.id)
    overkill.left = function() return 90000 end
    overkill.does = function(ws) return ws == 'Full Break' and 5000 or 25000 end
    next_is('Upheaval', 'it has too little HP left for Full Break')
    overkill.left, overkill.does = left, does
    ap('chain clear') ap('sc auto') ap('sc tp 2000') ap('ja on')
    stop_fighting()
    game.party.p1, game.mobs[BUDDY], game.party.party1_count = nil, nil, 1
end)

test('an ability kept for when you lose hate waits until the enemy turns on someone else', function()
    begin()
    game.abilities = ids_of('job_abilities', {'Provoke'})
    add_friend('p1', BUDDY, 'Buddy')
    ap('ja provoke on')
    ap('ja provoke hate')
    fight(mob)
    clear()
    local function swings(at) act(mob.id, 1, 0, at, {message = 1, param = 50}) end
    swings(ME)
    same(wait_for('^/ja "Provoke"', 3), nil, 'Provoke while it hits you')
    swings(7999)
    same(wait_for('^/ja "Provoke"', 3), nil, 'Provoke while it hits a stranger')
    swings(BUDDY)
    same(wait_for('^/ja "Provoke"', 2), '/ja "Provoke" <t>', 'typed when it turns on Buddy')
    play(3)
    clear()
    swings(BUDDY)
    swings(ME)
    same(wait_for('^/ja "Provoke"', 3), nil, 'Provoke once it is back on you')
    ap('ja provoke fight')
    check(wait_for('^/ja "Provoke"', 3), 'back to using it in any fight')
    stop_fighting()
    ap('ja provoke off')
    game.party.p1, game.mobs[BUDDY], game.party.party1_count = nil, nil, 1
end)

------------------------------------------------------------------ pulling

local function pull_setup(far_away)
    begin()
    game.abilities = ids_of('job_abilities', {'Provoke'})
    game.mobs[5000] = nil
    local m = add_mob({id = 5001, name = 'Pull Crab', far = far_away})
    ap('fight any')
    ap('range 25')
    ap('pull clear')
    ap('pull add provoke')
    clear()
    for _ = 1, 20 do if not targets() then play(0.1) end end
    game.target = 5001 -- the game does what the packet says
    return m
end
local function claim(m) m.claim_id, m.status = ME, 1 end

test('it pulls with Provoke instead of running in, and attacks once the enemy has come', function()
    local m = pull_setup(12)
    same(wait_for('^/', 3), '/ja "Provoke" <t>', 'typed first')
    claim(m)
    same(wait_for_attack(3), nil, 'attacking before the enemy came')
    far(m, 2)
    same(wait_for_attack(3), 5001, 'attacked')
end)

test('a pulled enemy that never comes is attacked after a while', function()
    local m = pull_setup(12)
    check(wait_for('^/ja "Provoke"', 3), 'it did not pull')
    claim(m)
    same(wait_for_attack(15), 5001, 'attacked')
end)

test('it walks back to camp when the pull kills the enemy', function()
    local m = pull_setup(12)
    for _, line in ipairs({'camp on', 'camp back on', 'run on', 'camp here'}) do ap(line) end
    check(wait_for('^/ja "Provoke"', 3), 'it did not pull')
    game.mobs[ME].x = -10 -- where it pulled from is away from camp
    claim(m)
    m.hpp = 0
    local dead = '\0\0\0\0' .. bytes(ME, 4) .. bytes(m.id, 4) .. bytes(0, 8) .. bytes(0, 4) .. bytes(6, 2) .. '\0\0'
    fire('incoming chunk', 0x029, dead, dead, false, false)
    play(2)
    local back = type(running) == 'number'
    game.mobs[ME].x = 0
    for _, line in ipairs({'camp off', 'run off', 'pull off'}) do ap(line) end
    check(back, 'it stays where it pulled from')
end)

test('an enemy that just appeared is pulled again right away when the game ignores the first tries', function()
    local m = pull_setup(12)
    for try = 1, 4 do -- Provoke never goes on recast: the game did nothing with it
        check(wait_for('^/ja "Provoke"', 3), 'it did not try again soon, try ' .. try)
        clear()
    end
    claim(m)
    far(m, 2)
    same(wait_for_attack(4), 5001, 'attacked once it worked')
end)

test('an enemy that can not be pulled is left alone for a while', function()
    pull_setup(12)
    for _ = 1, 5 do
        wait_for('^/ja "Provoke"', 3)
        clear()
    end
    same(wait_for('^/ja', 8), nil, 'still trying')
    ap('pull off')
end)

test('after a Provoke that did nothing it runs closer and tries again on the way', function()
    local m = pull_setup(14)
    check(wait_for('^/ja "Provoke"', 3), 'it did not pull')
    same(running, false, 'running at the first try')
    clear()
    play(1.8)
    check(type(running) == 'number', 'it does not run closer')
    far(m, 10)
    check(wait_for('^/ja "Provoke"', 2), 'it did not try again')
    play(0.5)
    check(type(running) == 'number', 'it stopped for the second try')
    claim(m)
    play(1.5)
    same(running, false, 'running once the enemy comes')
    ap('pull off')
end)

test('it stops running to an enemy somebody else claimed', function()
    local m = pull_setup(14)
    check(wait_for('^/ja "Provoke"', 3), 'it did not pull')
    play(1.8)
    check(type(running) == 'number', 'it does not run closer')
    m.claim_id, m.status = 9999, 1
    play(1)
    same(running, false, 'still running')
    ap('pull off')
end)

test('it says how far away you were and why a pull did not work', function()
    local json = require('lib/json')
    local function why()
        local lines = json.decode(select(2, browse('POST', '/logbook', '{"after":0}'))).lines
        for i = #lines, 1, -1 do if lines[i].kind == 'pull' then return lines[i].text end end
    end
    local function bytes(n, size)
        local out = ''
        for _ = 1, size do out, n = out .. string.char(n % 256), math.floor(n / 256) end
        return out
    end
    pull_setup(12)
    check(wait_for('^/ja "Provoke"', 3), 'it did not pull')
    fire('incoming chunk', 0x029, string.char(0x29, 0, 0, 0) .. bytes(ME, 4) .. bytes(5001, 4) .. bytes(0, 12) .. bytes(78, 2) .. bytes(0, 2), '', false, false)
    play(1.7)
    same(why(), "Provoke didn't pull Pull Crab from 12.0 yalms: too far away", 'said')
    check(wait_for('^/ja "Provoke"', 3), 'it did not try again')
    play(1.7)
    same(why(), "Provoke didn't pull Pull Crab from 12.0 yalms: the game didn't say why", 'said without a reason')
    ap('pull off')
end)

test('when the game ignores targeting for a moment after a kill, it keeps to the nearest enemy', function()
    local m = pull_setup(5)
    game.target, game.mobs[5001] = nil, nil
    play(8)
    m = add_mob({id = 5001, name = 'Pull Crab', far = 5})
    add_mob({id = 5002, name = 'Pull Crab', far = 9})
    clear()
    local function asked() -- the enemies it tried to target, in order
        local out = {}
        for _, p in ipairs(packets_sent) do if p.incoming and p.id == 0x058 then out[#out + 1] = p.data:byte(9) + p.data:byte(10) * 256 end end
        return out
    end
    play(3) -- the game does nothing with it
    check(#asked() >= 3, 'it did not try again')
    for _, id in ipairs(asked()) do same(id, 5001, 'targeted') end
    play(8)
    local other
    for _, id in ipairs(asked()) do other = other or id == 5002 end
    check(other, 'it never goes on to the next one when an enemy can not be targeted at all')
    ap('pull off')
    game.mobs[5002] = nil
end)

test('it runs until the enemy is in reach of the pull', function()
    local m = pull_setup(22)
    play(2.5) -- it waits a second after targeting, like before attacking
    check(type(running) == 'number', 'it does not run')
    same(wait_for('^/ja', 1), nil, 'pulled from too far')
    far(m, 12)
    same(wait_for('^/ja', 3), '/ja "Provoke" <t>', 'typed once in reach')
    same(running, false, 'still running while it pulls')
end)

test('it runs into reach while the pull recharges, and pulls once it is ready', function()
    local m = pull_setup(22)
    game.ability_recasts[5] = 20 -- Provoke, used on the last enemy
    play(2.5)
    check(type(running) == 'number', 'it stands still until the pull is ready')
    far(m, 12)
    same(wait_for('^/', 3), nil, 'typed while it recharges')
    same(running, false, 'still running once in reach')
    same(wait_for_attack(1), nil, 'attacked without pulling')
    game.ability_recasts[5] = 0
    same(wait_for('^/ja', 3), '/ja "Provoke" <t>', 'typed once ready')
    claim(m)
    ap('pull off')
end)

test('with a camp, it stays there while the pull recharges', function()
    local m = pull_setup(22)
    ap('camp on')
    ap('camp here')
    game.ability_recasts[5] = 20 -- Provoke
    play(2.5)
    same(running, false, 'it left the camp before it could pull')
    game.ability_recasts[5] = 0
    play(1)
    check(type(running) == 'number', 'it does not run once the pull is ready')
    claim(m)
    ap('camp off')
    ap('pull off')
end)

test('the next one on your list when the first is not ready', function()
    local m = pull_setup(12)
    game.ability_recasts[5] = 30 -- Provoke
    ap('pull add ranged')
    wear('range', 'Self Bow')
    same(wait_for('^/', 4), '/ra <t>', 'typed')
    game.ability_recasts[5] = 0
    claim(m)
    ap('pull off')
end)

test('//ap pull keeps an ordered list of what may be used', function()
    begin()
    ap('pull clear')
    ap('pull add provoke')
    ap('pull add dia')
    ap('pull first dia')
    ap('pull add nothing like this')
    local p = require('lib/json').decode(select(2, browse('GET', '/profile')))
    same(table.concat(p.move.pull.with, ','), 'Dia,Provoke', 'list')
    same(p.move.pull.on, true, 'switched on')
    ap('pull remove dia')
    ap('pull off')
    p = require('lib/json').decode(select(2, browse('GET', '/profile')))
    same(table.concat(p.move.pull.with, ','), 'Provoke', 'list after remove')
    same(p.move.pull.on, false, 'switched off')
    ap('pull clear')
end)

test('with a camp, it walks back there with the pulled enemy before attacking', function()
    local me = game.mobs[ME]
    local m = pull_setup(12)
    ap('camp on')
    ap('camp here') -- where you stand, x = 0
    me.x = 8 -- you went a little way to pull
    check(wait_for('^/ja "Provoke"', 3), 'it did not pull')
    claim(m)
    play(2)
    check(type(running) == 'number', 'it does not walk back to camp')
    same(wait_for_attack(2), nil, 'attacking on the way back')
    me.x = 0
    far(m, 2)
    same(wait_for_attack(3), 5001, 'attacked back at camp')
    ap('camp off')
end)

------------------------------------------------------------------ abilities on the way to an enemy

local function recharge(name, seconds) game.ability_recasts[require('resources').job_abilities[id_of('job_abilities', name)].recast_id] = seconds end
-- You attacked an enemy this far away and run to it, with these abilities on.
local function run_in(yalms, names, sub)
    begin('WAR', sub)
    local json = require('lib/json')
    local mine = json.decode(select(2, browse('GET', '/profile')))
    mine.abilities = json.list({})
    for i, name in ipairs(names) do
        local ja = require('resources').job_abilities[id_of('job_abilities', name)]
        mine.abilities[i] = {name = name, on = true, enemy = ja.targets.Enemy or nil, buff = ja.status}
    end
    same(browse('POST', '/profile', json.encode(mine)), 200, 'saving')
    game.abilities, game.ability_recasts = ids_of('job_abilities', names), {}
    ap('run on')
    far(mob, yalms)
    fight(mob)
    mob.claim_id = 0 -- attacked, but nobody has hit it yet
    clear()
end
local function box_says(text) for _, b in pairs(boxes) do if b.text and b.text:find(text, 1, true) then return true end end end

test('Provoke is used while running in, from 15 yalms but not from 25', function()
    run_in(25, {'Provoke'})
    same(wait_for('^/ja', 3), nil, 'typed at 25 yalms')
    check(type(running) == 'number', 'it does not run')
    far(mob, 15)
    same(wait_for('^/', 1), '/ja "Provoke" <t>', 'typed at 15 yalms')
    check(type(running) == 'number', 'it stopped running for it')
    play(0.3)
    check(box_says('Provoke on the way to Test Crab'), 'the box does not say so')
end)

test('a Provoke that worked on the way is not used again', function()
    run_in(15, {'Provoke'})
    check(wait_for('^/ja "Provoke"', 1), 'not used')
    recharge('Provoke', 30)
    mob.claim_id = ME
    same(wait_for('^/ja', 4), nil, 'typed again on the way')
    far(mob, 2)
    same(wait_for('^/ja', 4), nil, 'typed again next to it')
end)

test('a Provoke the game refuses on the way is tried again soon, but not faster than other abilities, and not without end', function()
    run_in(15, {'Provoke'})
    check(wait_for('^/ja "Provoke"', 1), 'not used')
    for try = 2, 5 do
        local at = game.clock
        check(wait_for('^/ja "Provoke"', 1.8), 'not tried again soon, try ' .. try)
        check(game.clock - at >= 1, 'tried again too fast')
    end
    far(mob, 13) -- a bit closer, so it doesn't give up on getting there
    same(wait_for('^/ja', 4), nil, 'typed after five tries')
    check(wait_for('^/ja "Provoke"', 4), 'no more tries after a rest')
    far(mob, 2)
    check(wait_for('^/ja "Provoke"', 1.8), 'not tried again on arriving')
end)

test('abilities with a short reach still wait until you are there', function()
    carry(78, 'Thr. Tomahawk', 99)
    run_in(15, {'Shield Bash', 'Tomahawk'})
    same(wait_for('^/ja', 2), nil, 'typed at 15 yalms')
    far(mob, 9)
    same(wait_for('^/ja', 1), '/ja "Tomahawk" <t>', 'typed at 9 yalms')
    recharge('Tomahawk', 180)
    far(mob, 5)
    same(wait_for('^/ja', 2), nil, 'typed at 5 yalms')
    far(mob, 2)
    same(wait_for('^/ja', 2), '/ja "Shield Bash" <t>', 'typed next to it')
end)

test('no Provoke on the way to an enemy somebody else claimed', function()
    run_in(15, {'Provoke'})
    mob.claim_id = 9999
    same(wait_for('^/ja', 3), nil, 'typed')
end)

test('no Provoke from afar on an enemy you have not attacked', function()
    run_in(15, {'Provoke'})
    stop_fighting()
    game.target = mob.id
    same(wait_for('^/ja', 3), nil, 'typed')
end)

test('on the way, Provoke goes before a buff on yourself, and the buff right after it', function()
    run_in(22, {'Berserk', 'Provoke'})
    same(wait_for('^/ja', 1.5), nil, 'typed before Provoke reaches')
    far(mob, 15)
    same(wait_for('^/ja', 1), '/ja "Provoke" <t>', 'first')
    recharge('Provoke', 30)
    mob.claim_id = ME
    same(wait_for('^/ja', 2), '/ja "Berserk" <me>', 'second')
end)

test('while Provoke recharges, or when the enemy is on you already, a buff does not wait for it', function()
    run_in(22, {'Berserk', 'Provoke'})
    recharge('Provoke', 20)
    same(wait_for('^/ja', 1.5), '/ja "Berserk" <me>', 'while it recharges')
    run_in(22, {'Berserk', 'Provoke'})
    mob.claim_id = ME
    same(wait_for('^/ja', 1.5), '/ja "Berserk" <me>', 'when it is on you')
    ap('run off')
end)

test('a ranged weaponskill in your main weapon list is used, and the page hears your ranged skill', function()
    local json = require('lib/json')
    begin()
    become('COR', 'DNC')
    wear('main', 'Bronze Dagger')
    carry(79, 'Anarchy', 1, 5)
    game.items.equipment.range, game.items.equipment.range_bag = 79, 0
    game.weapon_skills = ids_of('weapon_skills', {'Wasp Sting', 'Evisceration', 'Leaden Salute', 'Hot Shot'})
    local mine = json.decode(select(2, browse('GET', '/profile')))
    mine.ws.prefer = {Dagger = {'Leaden Salute', 'Evisceration'}}
    mine.ws.avoid = {}
    same(browse('POST', '/profile', json.encode(mine)), 200, 'saving')
    ap('on')
    play(2)
    local _, state = browse('GET', '/state')
    check(tostring(state):match('gear\t[^\n]*\tDagger\tMarksmanship'), 'the page is not told about the gun')
    fight(mob)
    v.tp = 1000
    same(wait_for('^/ws', 3), '/ws "Leaden Salute" <t>', 'typed')
    game.items.equipment.range = 0
    begin()
end)

test('when something breaks it stops running, turns Auto off and says so once', function()
    begin()
    ap('run on')
    far(mob, 15)
    fight(mob)
    play(1)
    check(type(running) == 'number', 'it does not run')
    clear()
    local brain = require('lib/brain')
    local decide = brain.decide
    brain.decide = function() error('pretend mistake') end
    play(3)
    same(running, false, 'running')
    check(said('Auto OFF %(something went wrong%)'), 'Auto is still on')
    local times = 0
    for _, line in ipairs(chat) do if line:find('pretend mistake') then times = times + 1 end end
    same(times, 1, 'times it said what broke')
    same(#errors, 1, 'errors in the console')
    brain.decide = decide
    clear() -- the error was meant to be there
    ap('on')
    play(1)
    check(type(running) == 'number', 'it does not go on after that')
    ap('run off')
end)

test('an ability can be only for out of combat', function()
    local json = require('lib/json')
    local function set(when) -- on the page, and read back from what was saved
        local mine = json.decode(select(2, browse('GET', '/profile')))
        for _, a in ipairs(mine.abilities) do if a.name == 'Berserk' then a.when, a.on, a.timing = when, true, when and 'before_ws' or nil end end -- "right before a weaponskill" can't be meant then
        same(browse('POST', '/profile', json.encode(mine)), 200, 'saving')
        become('WAR', 'SAM') -- loads it again
        play(1)
        ap('on')
        for _, a in ipairs(json.decode(select(2, browse('GET', '/profile'))).abilities) do if a.name == 'Berserk' then same(a.when, when, 'after loading') end end
        game.abilities, game.ability_recasts, game.player.buffs = ids_of('job_abilities', {'Berserk'}), {}, {}
        clear()
    end
    begin()
    set('calm')
    fight(mob)
    same(wait_for('^/ja', 4), nil, 'in a fight')
    check(select(2, browse('GET', '/state')):find('ja\tBerserk\t1\tready %(out of combat%)'), 'the page does not say what it waits for')
    stop_fighting()
    game.mobs[5000] = nil
    same(wait_for('^/ja', 4), '/ja "Berserk" <me>', 'after the fight')
    ap('ja berserk always')
    check(said('in or out of combat'), 'it does not say so')
    ap('ja berserk calm')
    check(said('only out of combat'), 'it does not say so')
    set(nil)
    game.ability_recasts = {}
    same(wait_for('^/ja', 4), nil, 'the usual way, with no fight')
end)

test('an ability for out of combat waits while your party still fights, also one that is used at any time', function()
    local roles, brain = require('lib/roles'), require('lib/brain')
    local function state(name, when, engaged, fighting)
        local s = {have = {[name] = true}, buffs = {}, recast = {}, backoff = {}, now = 100, tp = 0, engaged = engaged, fighting = fighting, reaches = {}, count = {}, player = {vitals = {}}, mpp = 5, hpp = 100}
        return (brain.ability_state({name = name, on = true, when = when}, s, {priority = {}, abilities = {}}, {}))
    end
    check(roles.ANYTIME.Convert, 'Convert is not one of those')
    same(state('Convert', 'calm', false, true), false, 'your party fights')
    same(state('Convert', 'calm', true, true), false, 'you fight')
    same(state('Convert', 'calm', false, false), true, 'nobody fights')
    same(state('Convert', nil, true, true), true, 'without the choice')
end)

test('an ability for out of combat waits while you are Invisible', function()
    begin()
    stop_fighting()
    game.mobs[5000] = nil
    game.abilities, game.ability_recasts, game.player.buffs = ids_of('job_abilities', {'Berserk'}), {}, {69}
    ap('ja berserk on')
    ap('ja berserk calm')
    clear()
    same(wait_for('^/ja', 4), nil, 'while Invisible')
    game.player.buffs = {}
    same(wait_for('^/ja', 4), '/ja "Berserk" <me>', 'after it')
    ap('ja berserk fight')
end)
