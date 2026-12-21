-- Blood pacts with //ap pact: the avatar, Assault and the pact, with only the steps that are needed.
start_addon()
local PET, mob = 6000, nil
local function begin()
    become('SMN', 'RDM')
    game.pet, game.mobs[PET] = nil, nil
    knows({'Ramuh', 'Garuda', 'Ifrit'})
    game.player.vitals.mp = 1000
    mob = add_mob({id = 5000, name = 'Test Crab'})
    game.target = mob.id
    ap('pact stop')
    ap('pact assault on')
    play(6)
    clear()
end
local function appears(name)
    add_mob({id = PET, name = name, spawn_type = 2})
    game.pet = PET
end
local function used(name) act(ME, 6, id_of('job_abilities', name), mob.id, {message = 0}) end

test('it calls the avatar, sends it in and does the pact on the target', function()
    begin()
    ap('pact volt strike')
    check(wait_for('^/ma "Ramuh" <me>$', 2), 'it does not call Ramuh')
    play(4)
    check(not did('Volt Strike'), 'the pact came before the avatar')
    appears('Ramuh')
    game.target = nil -- looking away doesn't matter
    check(wait_for('^/pet "Assault" 5000$', 6), 'no Assault')
    check(wait_for('^/pet "Volt Strike" 5000$', 4), 'no Volt Strike')
    used('Volt Strike')
    clear()
    play(8)
    check(#typed == 0, 'it goes on after the pact')
end)

test('an avatar that is out and fighting only does the pact', function()
    begin()
    appears('Ramuh')
    game.mobs[PET].status = 1
    ap('pact volt')
    check(wait_for('Volt Strike', 2), 'no Volt Strike')
    same(#typed, 1, 'commands')
    game.ability_recasts[173] = 45
    play(8)
    same(#typed, 1, 'commands after its timer started')
    ap('pact volt')
    check(said('ready in 45 seconds'), 'it does not tell about the timer')
end)

test('another avatar is released first, and a ward goes on you without Assault', function()
    begin()
    appears('Ramuh')
    ap('bp hastega ii')
    check(wait_for('^/pet "Release" <me>$', 2), 'Ramuh stays')
    game.pet, game.mobs[PET] = nil, nil
    check(wait_for('^/ma "Garuda" <me>$', 4), 'it does not call Garuda')
    appears('Garuda')
    check(wait_for('^/pet "Hastega II" <me>$', 12), 'no Hastega II')
    check(not did('Assault'), 'Assault for a ward')
end)

test('a pact that never goes off is tried three times', function()
    begin()
    appears('Ramuh')
    ap('pact assault off')
    ap('pact volt strike')
    play(15)
    same(#typed, 3, 'tries')
    check(said("didn't go off"), 'it does not say so')
end)

test('it says what is missing instead of trying', function()
    begin()
    ap('pact inferno')
    check(said('Which one') or said('Astral Flow'), 'no word about Astral Flow')
    ap('pact flaming crush')
    ap('pact stop')
    clear()
    ap('pact rush')
    check(said("don't have Shiva"), 'it would call an avatar you do not have')
    game.target = nil
    ap('pact volt strike')
    check(said('Target an enemy'), 'it needs no target')
    ap('pact thunder')
    check(said('Which one'), 'it guesses between Thunder II, Thunder IV and Thunderstorm')
    ap('pact list ramuh')
    check(said('Volt Strike') and said('Ward: '), 'no list')
    become('WAR', 'SAM')
    ap('pact volt strike')
    check(said('need Summoner'), 'it works without Summoner')
end)
