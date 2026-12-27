-- Doing what was decided (lib/acting.lua): how it goes about it, and what it does when that did not work.
start_addon()
local v = game.player.vitals
local mob
local function begin(main, sub, spells)
    become(main, sub)
    game.party.p1, game.mobs[BUDDY] = nil, nil
    add_friend('p1', BUDDY, 'Buddy')
    fire('zone change', 291, 291) -- forget the last fight
    mob = add_mob({id = 5000, name = 'Test Crab'})
    v.mp, v.mpp, v.tp = 1000, 100, 0
    knows(spells)
    ap('on')
    for _, x in ipairs({'cure', 'status', 'raise', 'buff', 'waltz', 'helper', 'run', 'face'}) do ap(x .. ' off') end
    play(7)
    clear()
end

test('before a weaponskill it stops running and turns to the enemy', function()
    begin('WAR', 'SAM', {})
    wear('main', 'Bravura')
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval'})
    ap('run on')
    game.mobs[ME].x, mob.x, mob.y = 0, 0, -3 -- beside you
    fight(mob)
    play(3)
    clear()
    v.tp = 1000
    check(wait_for('^/ws', 3), 'no weaponskill')
    same(running, false, 'running')
    check(#turns > 0, 'it did not turn')
    same(('%.2f'):format(turns[1]), ('%.2f'):format(math.pi / 2), 'the way it turned')
    ap('run off')
end)

test('a spell that starts and never ends is given up after a while', function()
    begin('WHM', 'NIN', {'Cure IV'})
    ap('cure on')
    health(game.party.p1, 40)
    check(wait_for('"Cure IV"', 3), 'no cure')
    begin_cast(ME, 'Cure IV', BUDDY)
    health(game.party.p1, 100) -- somebody else was faster, and the game never says how yours ended
    play(8)
    health(game.party.p1, 40)
    same(wait_for('"Cure IV"', 1.5), nil, 'the same again right away')
    check(wait_for('"Cure IV"', 5), 'no other try')
    ap('cure off')
end)

test('a waltz that worked gets a moment before the next one', function()
    begin('DNC', 'WAR', {})
    game.abilities = ids_of('job_abilities', {'Curing Waltz'})
    v.tp = 3000
    ap('waltz on')
    local on_them = '\2' .. ('\255'):rep(31) -- Buddy is asleep, packet 0x076
    local packet = string.char(0x76, 0, 0, 0) .. bytes(BUDDY, 4) .. bytes(BUDDY, 4) .. ('\0'):rep(8) .. on_them
    fire('incoming chunk', 0x076, packet .. ('\0'):rep(0xF4 - #packet), '', false)
    same(wait_for('Waltz', 4), '/ja "Curing Waltz" <p1>', 'typed')
    game.ability_recasts[require('resources').job_abilities[id_of('job_abilities', 'Curing Waltz')].recast_id] = 15
    play(1.2)
    game.ability_recasts = {}
    local at = game.clock
    check(wait_for('Curing Waltz', 10), 'never again')
    check(game.clock - at > 1.5, 'again after only ' .. game.clock - at)
end)
