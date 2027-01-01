-- Reading the game (lib/snapshot.lua): what it notices between one moment and the next.
start_addon()
local mob
local function begin(line)
    become('WAR', 'SAM')
    wear('main', 'Bravura')
    game.mobs[5000], game.mobs[5001], game.party.p1, game.mobs[BUDDY] = nil, nil, nil, nil
    game.mobs[ME].x = 0
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval', "Ukko's Fury"})
    game.player.vitals.tp = 0
    mob = add_mob({id = 5000, name = 'Test Crab'})
    for _, x in ipairs({'on', 'fight off', 'run off', 'camp off', 'enemy clear', 'ja off', 'combat on', line}) do ap(x) end
    clear()
end
local function log() return select(2, browse('GET', '/state')) end

test('an enemy you stopped fighting is left alone until it is dead, also without a target', function()
    begin('fight any')
    fight(mob)
    play(1)
    game.player.status, game.mobs[ME].status = 0, 0 -- you put your weapon away, still looking at it
    same(wait_for_attack(3), nil, 'attacks on it')
    stop_fighting()
    same(wait_for_attack(4), nil, 'attacks with no target')
    add_mob({id = 5001, name = 'Test Bat', far = 6})
    mob.hpp = 0
    same(wait_for_attack(4), 5001, 'attacked once it is dead')
end)

test('looking at another enemy is enough to go on', function()
    begin('fight any')
    fight(mob)
    play(1)
    game.player.status, game.mobs[ME].status = 0, 0
    play(1)
    add_mob({id = 5001, name = 'Test Bat', far = 6})
    game.target = 5001
    same(wait_for_attack(4), 5001, 'attacked')
end)

test('assist: only the enemy your friend is fighting', function()
    begin('fight assist buddy')
    local buddy = add_friend('p1', BUDDY, 'Buddy')
    local other = add_mob({id = 5001, name = 'Test Bat', far = 8})
    same(wait_for_attack(3), nil, 'attacks before Buddy fights')
    buddy.mob.status, buddy.mob.target_index, other.claim_id, other.status = 1, other.index, BUDDY, 1
    same(wait_for_attack(4), 5001, 'attacked')
end)

test('an enemy it can not get to is left alone, until you have gone somewhere else', function()
    begin('fight any')
    ap('run on')
    mob.x, mob.distance = 12, 144
    fight(mob)
    check(wait_for('^/attack off', 40), 'it never gave up')
    stop_fighting()
    mob.claim_id, mob.status = 0, 0
    same(wait_for_attack(20), nil, 'attacks in the next 20 seconds')
    game.mobs[ME].x, mob.x = 40, 52
    same(wait_for_attack(5), 5000, 'attacked from another place')
end)

test('aeonic aftermath: Upheaval with Chango makes Radiance of Light, and Double Light without it', function()
    begin('sc auto')
    wear('main', 'Chango')
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval'})
    add_friend('p1', BUDDY, 'Buddy')
    local function light()
        play(12) -- the chain before this is over
        fight(mob)
        end_ws(BUDDY, 'Upheaval', 5000)
        play(4)
        end_ws(BUDDY, "Ukko's Fury", 5000, {has_add_effect = true, add_effect_message = 288})
        game.player.vitals.tp = 1000
        local typed_it = wait_for('^/ws', 10)
        game.player.vitals.tp = 0
        play(3)
        return typed_it
    end
    check(light(), 'nothing without aftermath')
    check(not log():find('Radiance', 1, true), 'Radiance without aftermath')
    game.player.buffs = {272}
    check(light(), 'nothing with aftermath')
    check(log():find('step 3, Radiance', 1, true), 'no Radiance with aftermath\n' .. log():sub(1, 1500))
end)
