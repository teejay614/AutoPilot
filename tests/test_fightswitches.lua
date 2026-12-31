-- The switches of the features in Fighting: weaponskills, magic, trusts and so on. Off means it isn't done on any job, and your profile stays as it is.
local parts = require('lib/parts')
local json, me, v = require('lib/json'), game.mobs[ME], game.player.vitals
local NEW = {'weaponskills', 'areaws', 'skillchains', 'abilities', 'react', 'combat', 'pulling', 'camp', 'routes', 'following',
    'healing', 'buffs', 'bursts', 'debuffs', 'songs', 'rolls', 'geo', 'runes', 'pacts', 'skillups', 'trusts', 'medicine', 'food'}

------------------------------------------------------------------ the copy that decides, without a game

local file
local function fresh(off, away)
    file = {features_off = off, parts_off = away}
    parts.setup({file = function() return file end, settings = {show = {}}, save = function() end, stop = {}, started = function() end})
end
local function busy() -- a profile with everything on
    return {ws = {on = true, tp = 1000}, area = {on = true}, chain = {mode = '3', off = {}}, abilities = {{name = 'Berserk', on = true}},
        react = {on = true, ws = true, rules = {}}, priority = {abilities = true, combat = true, order = {}, hold = {}},
        move = {engage = 'any', run = true, face = true, side = 'behind', camp = true, camp_back = true, pull = {on = true, with = {'Provoke'}}, enemies = {}},
        trusts = {on = true, list = {'Valaineral'}}, medicine = {on = true, food = true, rules = {}},
        magic = {cures = {on = true}, raise = {on = true}, removal = {on = true}, cura = {on = true}, waltz = {on = true}, blue = {on = true}, helpers = {on = true, list = {'Divine Seal', 'Light Arts', 'Accession'}},
            buffs = {on = true}, burst = {on = true, debuffs = true}, debuffs = {on = true}, dispel = {on = true}, songs = {on = true}, rolls = {on = true}, geo = {on = true}, runes = {on = true}, who = {me = true}}}
end

test('each one is a feature of Fighting', function()
    fresh()
    local inside = {}
    for _, f in ipairs(parts.FEATURES) do if f.part == 'fighting' then inside[f.key] = true end end
    for _, key in ipairs(NEW) do check(inside[key], key .. ' has no switch') end
end)

test('nothing off: the profile itself decides, and nothing is copied', function()
    fresh()
    local p = busy()
    check(parts.profile(p) == p, 'it made a copy')
    same(parts.profile(nil), nil, 'no profile yet')
end)

test('one off: only that is off in the copy, and your profile is never changed', function()
    local OFF = {weaponskills = {'ws.on', 'react.ws'}, areaws = {'area.on'}, react = {'react.on'}, pulling = {'move.pull.on'}, camp = {'move.camp', 'move.camp_back'},
        healing = {'magic.cures.on', 'magic.raise.on', 'magic.removal.on', 'magic.cura.on', 'magic.waltz.on', 'magic.blue.on'},
        buffs = {'magic.buffs.on'}, bursts = {'magic.burst.on'}, debuffs = {'magic.debuffs.on', 'magic.dispel.on', 'magic.burst.debuffs'},
        songs = {'magic.songs.on'}, rolls = {'magic.rolls.on'}, geo = {'magic.geo.on'}, runes = {'magic.runes.on'},
        trusts = {'trusts.on'}, medicine = {'medicine.on'}, food = {'medicine.food'}}
    local function at(t, path) for word in path:gmatch('[^.]+') do t = t[word] end return t end
    for key, paths in pairs(OFF) do
        fresh(key)
        local p, was = busy(), json.encode(busy())
        local copy = parts.profile(p)
        for _, path in ipairs(paths) do same(at(copy, path), false, path .. ' with ' .. key .. ' off') end
        same(json.encode(p), was, 'your profile, with ' .. key .. ' off')
        for other, others in pairs(OFF) do if other ~= key then for _, path in ipairs(others) do same(at(copy, path), true, path .. ' with only ' .. key .. ' off') end end end
    end
    fresh('skillchains')
    same(parts.profile(busy()).chain.mode, 'off', 'skillchains')
    fresh('abilities')
    local copy = parts.profile(busy())
    same(#copy.abilities, 0, 'abilities') same(copy.priority.abilities, true, 'rolls and runes are abilities too, and stay')
    fresh('combat')
    copy = parts.profile(busy())
    same(copy.move.engage, 'off', 'attacking') same(copy.move.run, false, 'running') same(copy.move.face, false, 'facing') same(copy.move.side, 'any', 'the side')
    same(copy.priority.combat, true, 'following is held by this one, so it stays')
    same(copy.move.camp or copy.move.pull.on, false, 'camp and pulling go with it')
    fresh('healing')
    copy = parts.profile(busy())
    same(table.concat(copy.magic.helpers.list, ', '), 'Light Arts, Accession', 'the abilities that help your buffs stay') same(copy.magic.helpers.on, true, 'and work')
    fresh('healing,buffs,bursts,debuffs')
    same(parts.profile(busy()).magic.helpers.on, false, 'with nothing left to help')
    fresh('combat')
    local held = busy()
    held.priority.combat = false
    same(parts.profile(held).priority.combat, true, 'a job with combat off can still follow') same(held.priority.combat, false, 'its own switch')
    fresh('trusts')
    same(parts.profile(busy()).trusts.from, 'own', 'nor the ones of a preset')
end)

test('Fighting off: all of it is off in the copy', function()
    fresh(nil, 'fighting')
    local copy = parts.profile(busy())
    same(copy.ws.on or copy.magic.cures.on or copy.trusts.on or copy.medicine.food or copy.react.on, false, 'something is on')
end)

test('Pulling, Camp and Routes need Starting fights and moving', function()
    fresh('combat')
    for _, key in ipairs({'pulling', 'camp', 'routes'}) do
        same(parts.uses(key), false, key) same(parts.own(key), true, 'its own switch')
        same(parts.refuse(key), 'Starting fights and moving is off. Type //ap use starting fights and moving on', key)
    end
    same(parts.uses('following'), true, 'following')
    same(parts.change('camp on'), 'Camp is on, but Starting fights and moving is off. Type //ap use starting fights and moving on', 'camp on')
end)

test('names people type', function()
    fresh()
    for name, key in pairs({['weaponskills'] = 'weaponskills', ['skillchains'] = 'skillchains', ['summoning skill-ups'] = 'skillups', ['magic bursts'] = 'bursts',
        ['geomancy'] = 'geo', ['geo'] = 'geo', ['debuffs'] = 'debuffs', ['starting fights and moving'] = 'combat', ['blood pacts'] = 'pacts'}) do
        parts.change(name .. ' off')
        same(file.features_off, key, name)
        parts.change(name .. ' on')
    end
end)

test('a command says which feature is off, and the general ones still work', function()
    local WORDS = {weaponskills = 'ws spam', areaws = 'area', skillchains = 'sc chain', abilities = 'ja', react = 'react reactions', combat = 'combat run chase back side face fight range enemy enemies',
        pulling = 'pull', camp = 'camp', routes = 'route routes', following = 'follow', healing = 'cure cures heal status removal raise helper helpers cura waltz blue', buffs = 'buff buffs',
        bursts = 'burst bursts mb', debuffs = 'debuff debuffs dispel', songs = 'song songs sing', rolls = 'roll rolls', geo = 'geo geomancy', runes = 'rune runes', pacts = 'pact bp',
        skillups = 'skillup skill', trusts = 'trust trusts', medicine = 'med medicine', food = 'food'}
    local names = {}
    for _, f in ipairs(parts.FEATURES) do names[f.key] = f.name:lower() end
    fresh(table.concat(NEW, ','))
    local had = {}
    for key, words in pairs(WORDS) do for word in words:gmatch('%S+') do
        had[word] = true
        check((parts.blocked({word}) or ''):find('Type //ap use ' .. names[key] .. ' on', 1, true), '//ap ' .. word .. ' says ' .. tostring(parts.blocked({word})))
    end end
    for word in ('on off toggle order hold lasts default defaults damagelog yourturn'):gmatch('%S+') do same(parts.blocked({word}), nil, '//ap ' .. word) had[word] = true end
    for word in pairs(parts.LIST[1].commands) do check(had[word], '//ap ' .. word .. ' is a command of no feature') end
    for word in pairs(require('lib/magiccommands').commands) do check(had[word], '//ap ' .. word .. ' is a command of no feature') end
end)

------------------------------------------------------------------ in the game

start_addon()
local mob
local function state() return select(2, browse('GET', '/state')) end
local function mine() return json.decode(select(2, browse('GET', '/profile'))) end
local function begin(main, sub)
    ap('off')
    file = nil
    for _, key in ipairs(NEW) do ap('use ' .. key .. ' on') end
    become(main or 'WAR', sub or 'SAM')
    wear('main', 'Bravura')
    stop_fighting()
    game.mobs[5000], game.party.p1, game.mobs[BUDDY], game.target = nil, nil, nil, nil
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval', "Ukko's Fury"})
    v.tp, v.mp, me.x = 0, 1000, 0
    health(nil, 100)
    mob = add_mob({id = 5000, name = 'Test Crab'})
    play(1)
    for _, line in ipairs({'on', 'fight off', 'run off', 'camp off', 'sc auto', 'ja on', 'combat on', 'ws on'}) do ap(line) end
    play(6)
    clear()
end

test('Weaponskills off: none on any job, and the switch of the job stays', function()
    begin()
    ap('use weaponskills off')
    check(said('^%[AutoPilot%] Weaponskills are off%.$'), 'it does not say so')
    fight(mob)
    v.tp = 3000
    same(wait_for('^/ws', 4), nil, 'a weaponskill')
    same(mine().ws.on, true, 'the switch of this job')
    ap('ws 1500')
    check(said('Weaponskills are off%. Type //ap use weaponskills on'), 'the command says nothing')
    check(state():find('\nuse\tweaponskills\t0\n'), 'the page does not hear it')
    ap('use weaponskills on')
    check(wait_for('^/ws', 4), 'no weaponskill once it is on again')
end)

test('Abilities off: none from your list', function()
    begin()
    game.abilities = ids_of('job_abilities', {'Berserk'})
    ap('ja berserk on')
    ap('use abilities off')
    fight(mob)
    v.tp = 1000
    same(wait_for('^/ja', 4), nil, 'an ability')
    ap('use abilities on')
    check(wait_for('^/ja', 4), 'no ability once it is on again')
end)

test('Starting fights and moving off: it attacks nothing, and still follows', function()
    begin()
    ap('fight any') ap('run on')
    ap('use combat off')
    mob.x, mob.distance = 8, 64
    same(wait_for('^/attack', 4), nil, 'an attack')
    local buddy = add_friend('p1', BUDDY, 'Buddy')
    buddy.mob.x, buddy.mob.distance = 12, 144
    ap('follow buddy')
    play(1)
    check(type(running) == 'number', 'it does not follow')
    ap('use following off')
    play(1)
    same(running, false, 'running with Following off')
    fire('ipc message', 'autopilot follow Buddy')
    play(1)
    same(running, false, 'running when another character asks')
    same(mine().move.engage, 'any', 'what this job attacks')
    ap('use combat on') ap('use following on')
    ap('fight off') ap('run off')
end)

test('Starting fights off: a refused weaponskill is tried again, as it cannot get closer', function()
    begin()
    ap('run on')
    ap('use combat off')
    fight(mob)
    v.tp = 3000
    play(30)
    local n = 0
    for _, x in ipairs(typed) do if x:find('^/ws') then n = n + 1 end end
    check(n > 3, 'it only tried ' .. n .. ' times')
    ap('use combat on') ap('run off')
end)

test('Pulling or Starting fights off just after a pull: it does not run there', function()
    for _, key in ipairs({'pulling', 'combat'}) do
        begin()
        game.abilities, game.mobs[5000] = ids_of('job_abilities', {'Provoke'}), nil
        add_mob({id = 5001, name = 'Pull Crab', far = 14})
        ap('fight any') ap('range 25') ap('pull add provoke')
        clear()
        play(1)
        game.target = 5001 -- the game does what the packet says
        check(wait_for('^/ja "Provoke"', 6), 'no pull with ' .. key)
        ap('use ' .. key .. ' off')
        for _ = 1, 40 do play(0.1) check(type(running) ~= 'number', 'it runs with ' .. key .. ' off') end
        ap('use ' .. key .. ' on')
        ap('pull clear') ap('pull off') ap('fight off')
        game.mobs[5001] = nil
    end
end)

test('Camp off: it lets go of the camp', function()
    begin()
    ap('fight any') ap('camp on')
    play(1)
    check(state():find('\ncamp\t%d') or state():find('camp'), 'no camp to begin with')
    ap('use camp off')
    same(browse('POST', '/camp', ''), 400, 'the button on the page')
    same(mine().move.camp, true, 'the switch of this job')
    ap('use camp on')
    ap('camp off') ap('fight off')
end)

test('Routes off, or Starting fights: the one you walk stops, and a recording is kept', function()
    begin()
    local function go(x) for _ = 1, 40 do me.x = me.x + (x > me.x and 1 or -1) play(0.1) if me.x == x then return end end end
    ap('route record Path')
    go(30)
    ap('use routes off')
    ap('use routes on')
    same(#json.decode(select(2, browse('GET', '/routes'))).routes, 1, 'routes that were kept')
    ap('fight any') ap('run on')
    for _, key in ipairs({'routes', 'combat'}) do
        go(0)
        ap('route start Path')
        play(1)
        check(state():find('\nroute\twalk\t'), 'it does not walk')
        ap('use ' .. key .. ' off')
        play(1)
        check(not state():find('\nroute\twalk\t'), 'it still walks with ' .. key .. ' off')
        same(browse('POST', '/route', 'start\tPath'), 400, 'the page')
        ap('use ' .. key .. ' on')
    end
    ap('route delete Path') ap('fight off') ap('run off')
end)

test('Healing off: no cures', function()
    begin('WHM', 'SCH')
    knows({'Cure', 'Cure II', 'Cure III'})
    ap('cure on')
    ap('use healing off')
    health(nil, 40)
    same(wait_for('^/ma "Cure', 4), nil, 'a cure')
    same(mine().magic.cures.on, true, 'the switch of this job')
    ap('use healing on')
    check(wait_for('^/ma "Cure', 5), 'no cure once it is on again')
    ap('cure off')
    health(nil, 100)
end)

test('Buffs, Trusts and Food off', function()
    begin('WHM', 'SCH')
    knows({'Haste', 'Valaineral'})
    ap('buff on') ap('buff haste on')
    ap('trust add valaineral') ap('trust on')
    ap('use buffs off') ap('use trusts off')
    same(wait_for('^/ma', 5), nil, 'a spell')
    same(browse('POST', '/trusts', '{}'), 400, 'the presets')
    ap('use trusts on')
    check(wait_for('^/ma "Valaineral"', 6), 'no trust once it is on again')
    ap('trust remove valaineral') ap('trust off')
    ap('use buffs on')
    check(wait_for('^/ma "Haste"', 12), 'no buff once it is on again')
    ap('buff haste off') ap('buff off')
end)

test('Blood pacts and skill-ups off: they stop', function()
    begin('SMN', 'RDM')
    knows({'Carbuncle', 'Ifrit', 'Ramuh'})
    ap('skillup')
    ap('use summoning skill-ups off')
    check(said('Skill%-ups stopped'), 'it does not say so')
    game.target = mob.id
    ap('use blood pacts on')
    ap('pact volt strike')
    ap('use blood pacts off')
    play(1)
    clear()
    play(10)
    same(did('^/'), nil, 'something typed')
    ap('pact volt strike')
    check(said('Blood pacts are off'), 'the command says nothing')
    ap('use blood pacts on') ap('use skillups on')
end)

test('the boxes only list what is used', function()
    begin()
    ap('use priority list on')
    play(1)
    local function box(text) for _, b in pairs(boxes) do if b.shown and b.text and b.text:find(text) then return true end end end
    check(box('%d%. Weaponskills') and box('%d%. Abilities') and box('%d%. Combat'), 'not in the list to begin with')
    for _, key in ipairs({'weaponskills', 'abilities', 'combat'}) do ap('use ' .. key .. ' off') end
    play(1)
    check(not (box('%d%. Weaponskills') or box('%d%. Abilities') or box('%d%. Combat')), 'still in the list')
    ap('use priority list off')
end)

local NINE = {'Berserk', 'Aggressor', 'Warcry', 'Retaliation', 'Restraint', 'Blood Rage', 'Provoke', 'Jump', 'High Jump'}
local function main_box() -- without the colours
    for _, b in pairs(boxes) do if b.shown and b.text and b.text:find('AutoPilot ') then return (b.text:gsub('\\cs%b()', ''):gsub('\\cr', '')) end end
    return ''
end
-- The lines of names under Abilities, and what its own row says.
local function named()
    local row, said, names = nil, nil, {}
    for line in main_box():gmatch('[^\n]+') do
        if line:find('^%s*%d+  ') then row = line:match('^%s*%d+  Abilities%s*(.*)') 
            said = row or said
        elseif row and line:find('^    ') then names[#names + 1] = line end
    end
    return names, said
end

test('the main box names the abilities that are on, on short lines', function()
    for _, x in ipairs({'fighting on', 'abilities on', 'priority list off'}) do ap('use ' .. x) end
    become('WAR', 'DRG')
    game.abilities = ids_of('job_abilities', NINE)
    ap('on') ap('overlay full')
    for _, name in ipairs(NINE) do ap('ja ' .. name:lower() .. ' on') end
    play(1)
    local lines, row = named()
    same(row, '9 on', 'the row')
    local all = ', ' .. table.concat(lines, ' '):gsub('%s+', ' '):gsub('^ ', '') .. ','
    for _, name in ipairs(NINE) do check(all:find(', ' .. name .. ',', 1, true), name .. ' is not named in' .. all) end
    check(#lines >= 2 and #lines <= 4, #lines .. ' lines')
    for _, line in ipairs(lines) do check(#line <= 44, 'too wide: ' .. line) end

    ap('ja jump off') -- one you switch off leaves the box, and High Jump stays
    game.abilities = ids_of('job_abilities', {'Berserk', 'Jump', 'High Jump'}) -- and so do the ones you can't use on this job
    play(1)
    lines, row = named()
    same(row, '2 on', 'the row with two')
    same(lines[2], nil, 'a second line')
    check(lines[1] == '    Berserk, High Jump' or lines[1] == '    High Jump, Berserk', 'it says ' .. tostring(lines[1]))

    ap('overlay timers') play(1) -- lists them all with their timers already
    same(named()[1], nil, 'named twice with timers')
    ap('overlay small') play(1)
    check(not main_box():find('High Jump'), 'named in the small box')
    ap('overlay full') ap('overlay names off') play(1)
    lines, row = named()
    same(row, '2 on', 'the list without names') same(lines[1], nil, 'a name')
    ap('overlay names on') ap('overlay list off') play(1)
    check(main_box():find('AutoPilot') and not main_box():find('Abilities') and not main_box():find('High Jump'), 'the list is still there: ' .. main_box())
    ap('overlay full')
end)

test('the main box names the abilities that help your magic too, and none that Config has off', function()
    become('WAR', 'WHM')
    game.abilities = ids_of('job_abilities', {'Berserk', 'Divine Seal', 'Afflatus Solace'})
    ap('on') ap('overlay full') ap('ja berserk on')
    ap('helper on') ap('helper divine seal on') ap('helper afflatus solace on')
    play(1)
    local all = table.concat((named()), ' ')
    for _, name in ipairs({'Berserk', 'Divine Seal', 'Afflatus Solace'}) do check(all:find(name, 1, true), name .. ' is not named in ' .. all) end
    same(select(2, named()), '3 on', 'the row')
    ap('overlay timers') play(1) -- the timers don't have these two
    all = table.concat((named()), ' ')
    check(all:find('Divine Seal') and all:find('Afflatus Solace') and not all:find('Berserk'), 'with timers it says ' .. all)
    ap('overlay full')
    ap('use abilities off') play(1)
    all = table.concat((named()), ' ')
    check(not all:find('Berserk'), 'Berserk is named with Abilities off')
    same(select(2, named()), '2 on', 'the row with Abilities off')
    ap('use abilities on') ap('helper off')
end)

test('Fighting off: it no longer works out what it would do', function()
    begin()
    local brain = require('lib/brain')
    local real, n = brain.decide, 0
    brain.decide = function(...) n = n + 1 return real(...) end
    play(1)
    check(n > 0, 'it is not asked with Fighting on')
    ap('use fighting off')
    n = 0
    play(2)
    brain.decide = real
    same(n, 0, 'times it was asked')
    check(state():find('\nstate\t0'), 'the page still hears from the game')
    ap('use fighting on')
end)
