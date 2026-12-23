-- Summoning Magic skill-ups with //ap skillup: each summon in turn, released at once, resting when MP runs low.
start_addon()
local PET = 6000
local function begin()
    become('SMN', 'RDM')
    game.pet, game.mobs[PET] = nil, nil
    knows({'Carbuncle', 'Fire Spirit', 'Ifrit'})
    game.player.vitals.mp, game.player.vitals.max_mp = 1000, 1000
    game.player.skills.summoning_magic = 300
    ap('skillup stop')
    play(3)
    clear()
end
local function comes_out(name)
    act(ME, 4, id_of('spells', name), ME, {message = 0})
    add_mob({id = PET, name = name, spawn_type = 2})
    game.pet = PET
end
local function gone() game.pet, game.mobs[PET] = nil, nil end

test('it calls a summon, releases it and calls the next one', function()
    begin()
    ap('skillup nowards')
    check(wait_for('^/ma "', 2), 'it calls nothing')
    local first = typed[#typed]:match('^/ma "(.-)"')
    comes_out(first)
    check(wait_for('^/pet "Release" <me>$', 3), 'it keeps ' .. first .. ' out')
    gone()
    clear()
    check(wait_for('^/ma "', 4), 'no second call')
    check(not typed[#typed]:find(first, 1, true), 'the same one twice in a row')
    ap('skillup stop')
    check(said('Summoning Magic 300'), 'it does not tell how far it got')
end)

test('it rests when MP runs low and gets up when it is full', function()
    begin()
    game.player.vitals.mp = 2
    ap('skillup')
    check(wait_for('^/heal on$', 2), 'it does not rest')
    game.player.status, game.mobs[ME].status = 33, 33
    play(3)
    check(not did('/heal off'), 'it got up too soon')
    game.player.vitals.mp = 1000
    check(wait_for('^/heal off$', 2), 'it does not get up')
    game.player.status, game.mobs[ME].status = 0, 0
    check(wait_for('^/ma "', 4), 'it does not go on')
    ap('skillup stop')
end)

test('it stops at the skill you asked for', function()
    begin()
    ap('skillup 301')
    check(wait_for('^/ma "', 2), 'it calls nothing')
    game.player.skills.summoning_magic = 301
    play(2)
    check(said('reached 301'), 'it does not stop')
    clear()
    play(10)
    same(#typed, 0, 'commands after it stopped')
end)

test('it gives up when nothing comes out, as in a town', function()
    begin()
    ap('skillup')
    play(120)
    check(said("can't be called in towns"), 'it keeps trying')
end)

test('it says what is missing instead of trying', function()
    become('WAR', 'SAM')
    ap('skillup')
    check(said('need Summoner'), 'no word about Summoner')
    become('SMN', 'RDM')
    ap('skillup')
    check(said("don't know any"), 'no word about knowing no summons')
end)

test('it says so in a town', function()
    begin()
    local was = game.zone
    game.zone = id_of('zones', 'Upper Jeuno')
    ap('skillup')
    game.zone = was
    check(said('in towns'), 'no word about the town')
    play(3)
    check(not did('^/ma'), 'it called one anyway')
end)

test('with the Ward timer ready it does a ward on you before the release', function()
    begin()
    knows({'Garuda'})
    game.spells[id_of('spells', 'Carbuncle')], game.spells[id_of('spells', 'Fire Spirit')], game.spells[id_of('spells', 'Ifrit')] = nil, nil, nil
    ap('skillup')
    check(wait_for('^/ma "Garuda" <me>$', 2), 'it does not call Garuda')
    comes_out('Garuda')
    check(wait_for('^/pet ".-" <me>$', 4), 'no ward')
    local ward = typed[#typed]:match('^/pet "(.-)"')
    check(ward ~= 'Release', 'it released Garuda before a ward')
    act(ME, 6, id_of('job_abilities', ward), ME, {message = 0})
    game.ability_recasts[174] = 60
    check(wait_for('^/pet "Release" <me>$', 5), 'no release after the ward')
    ap('skillup stop')
    check(said('1 wards'), 'it does not count the ward')
end)

test('skillup nowards leaves the wards out', function()
    begin()
    knows({'Garuda'})
    game.spells[id_of('spells', 'Carbuncle')], game.spells[id_of('spells', 'Fire Spirit')], game.spells[id_of('spells', 'Ifrit')] = nil, nil, nil
    ap('skillup nowards')
    check(wait_for('^/ma "Garuda" <me>$', 2), 'it does not call Garuda')
    comes_out('Garuda')
    check(wait_for('^/pet ".-" <me>$', 4), 'nothing after the call')
    same(typed[#typed], '/pet "Release" <me>', 'the first pet command')
    ap('skillup stop')
end)
