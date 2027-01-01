-- The displays by other people, while something happens: do they show it, and do they all survive a fight?
start_addon()
local displays = require('lib/displays')
become('WAR', 'SAM')
wear('main', 'Bravura')
game.weapon_skills = ids_of('weapon_skills', {'Upheaval', "Ukko's Fury", 'Full Break', 'Steel Cyclone'})
add_friend('p1', BUDDY, 'Buddy')
local mob = add_mob({id = 5000, name = 'Test Crab'})
for _, key in ipairs(displays.KEYS) do ap('show ' .. key .. ' on') end
play(5)
local function on_screen(text) for _, b in pairs(boxes) do if b.shown ~= false and b.text and b.text:find(text) then return true end end return false end

test('all of them are on', function()
    for _, key in ipairs(displays.KEYS) do same(displays.find(key).on, true, key) end
end)

test('Skillchains shows what you can do next', function()
    fight(mob)
    end_ws(BUDDY, 'Upheaval', mob.id)
    play(0.5)
    check(on_screen('Wait') or on_screen('Go!'), 'there is no countdown')
    check(on_screen('Ukko\'s Fury.*Light'), "it does not offer Ukko's Fury for Light")
end)

test('the skillchain box stays on screen when there is no skillchain', function()
    local NONE = 'No skillchain open'
    local function pick(value) same(browse('POST', '/tool', require('lib/json').encode({key = 'skillchains', id = 'stay', value = value})), 200, 'stay') play(0.5) end
    check(not on_screen(NONE), 'it says there is none while there is one')
    play(15) -- its time is up
    check(on_screen(NONE), 'the box is gone')
    check(not on_screen('Step:'), 'the old chain is still there')
    end_ws(BUDDY, 'Upheaval', mob.id)
    play(0.5)
    check(on_screen('Step: 1.*Upheaval'), 'the next chain is not shown')
    check(not on_screen(NONE), 'it still says there is none')
    pick(false)
    check(on_screen('Step: 1.*Upheaval'), 'without staying it does not show a chain')
    play(15)
    check(not on_screen(NONE) and not on_screen('Step:'), 'it stays while that is off')
    command('sc move') -- the box to drag, with its own words
    play(0.5)
    check(on_screen('Click and drag'), 'it cannot be moved')
    command('sc move')
    pick(true)
    check(on_screen(NONE), 'it does not come back')
end)

test('the skillchain box hides in cutscenes, while zoning and when you log out', function()
    local NONE = 'No skillchain open'
    local function gone(why) play(0.5) check(not on_screen(NONE), 'it is there ' .. why) end
    local function back(why) play(0.5) check(on_screen(NONE), 'it is not back after ' .. why) end
    local status = game.player.status
    game.player.status = 4
    gone('in a cutscene')
    game.player.status = status
    back('a cutscene')
    local me = game.mobs[ME]
    game.mobs[ME] = nil
    gone('while zoning')
    game.mobs[ME] = me
    back('zoning')
    game.logged_in = false
    gone('when logged out')
    game.logged_in = true
    back('logging in')
end)

test('Scoreboard counts damage', function()
    for _ = 1, 3 do act(ME, 1, 0, mob.id, {message = 1, param = 500, reaction = 8, stagger = 2}) end
    act(BUDDY, 1, 0, mob.id, {message = 1, param = 250, reaction = 8, stagger = 2})
    play(3)
    check(on_screen('Tester.*%d'), 'you are not on it')
    check(on_screen('Buddy'), 'the other one is not on it')
end)

test('the equipment box can be dragged with the mouse', function()
    local s = displays.find('gear').env.settings
    local x, y = s.pos.x, s.pos.y
    fire('mouse', 1, x + 5, y + 5, 0, false)
    fire('mouse', 0, x + 105, y + 55, 0, false)
    fire('mouse', 2, x + 105, y + 55, 0, false)
    same(s.pos.x, x + 100, 'x')
    same(s.pos.y, y + 50, 'y')
    fire('mouse', 0, x + 300, y + 300, 0, false)
    same(s.pos.x, x + 100, 'it still moves after you let go')
    fire('mouse', 1, x - 50, y - 50, 0, false) -- beside it
    fire('mouse', 0, x + 300, y + 300, 0, false)
    fire('mouse', 2, x + 300, y + 300, 0, false)
    same(s.pos.x, x + 100, 'a click beside it takes hold')
    for _, e in ipairs(errors) do check(not e:find('equipviewer'), e) end
end)

test('everything that can happen in a fight goes by without an error', function()
    local hits = {
        {ME, 1, 0, mob.id, {message = 1, param = 300, reaction = 8, stagger = 2}}, {ME, 1, 0, mob.id, {message = 67, param = 600}}, {ME, 1, 0, mob.id, {message = 15, param = 0, reaction = 1}},
        {mob.id, 1, 0, ME, {message = 1, param = 80}}, {ME, 2, 0, mob.id, {message = 352, param = 100}}, {ME, 3, id_of('weapon_skills', 'Full Break'), mob.id, {message = 188, param = 0}},
        {ME, 4, id_of('spells', 'Cure IV'), BUDDY, {message = 7, param = 500}}, {ME, 4, id_of('spells', 'Fire IV'), mob.id, {message = 2, param = 900}},
        {ME, 4, id_of('spells', 'Fire IV'), mob.id, {message = 252, param = 1900}}, {ME, 4, id_of('spells', 'Slow'), mob.id, {message = 85, param = 13}},
        {ME, 6, id_of('job_abilities', 'Berserk'), ME, {message = 100, param = 56}}, {mob.id, 7, 24931, ME, {message = 43, param = id_of('monster_abilities', 'Big Scissors')}},
        {mob.id, 11, id_of('monster_abilities', 'Big Scissors'), ME, {message = 185, param = 300}}, {ME, 8, 24931, BUDDY, {message = 327, param = id_of('spells', 'Cure IV')}},
        {ME, 8, 28787, BUDDY, {message = 0, param = id_of('spells', 'Cure IV')}}, {ME, 5, id_of('items', 'Potion'), ME, {message = 24, param = 50}},
    }
    for _, h in ipairs(hits) do
        act(unpack(h))
        play(0.3)
        if #errors > 0 then error(('category %d, message %d: %s'):format(h[2], h[5].message, errors[1])) end
    end
    game.pet = 6000
    add_mob({id = 6000, name = 'Test Pet', hpp = 80, spawn_type = 2})
    play(2)
    fire('zone change', 100, 291)
    play(2)
    fire('logout')
    play(1)
end)

test('SellNPC and the others say what they know', function()
    play(5)
    for _, line in ipairs({'sellnpc auto list', 'sellnpc auto add fire crystal', 'sellnpc auto remove fire crystal', 'sellnpc auto add nothing like this', 'sellnpc powder', 'sellnpc mine', 'aj whitelist', 'aj mode blacklist',
        'aj whitelist remove goodfriend', 'aj decline true', 'ara help', 'ara haltontp', 'rt help', 'spellcheck whm', 'dupe findall', 'findall crystal', 'find nothing like this', 'omen'}) do
        clear()
        check(command(line), '//' .. line .. ' was not taken')
        play(0.5)
        if #errors > 0 then error('//' .. line .. ': ' .. errors[1]) end
        check(#chat > 0 or line == 'omen', '//' .. line .. ' says nothing')
    end
end)

-- The boxes on the screen now that are not the main one or a tool's.
local function mine()
    local n = 0
    for _, key in ipairs({'skillchains', 'scoreboard', 'distance', 'tparty', 'pettp', 'points', 'gear'}) do
        for _, b in ipairs(displays.find(key).boxes or {}) do if b[1].visible(b[2]) then n = n + 1 end end
    end
    return n
end
local function away(why) play(2) same(mine(), 0, 'boxes ' .. why) check(not on_screen('Silence'), 'the party debuffs ' .. why) end
local function there(why) play(2) check(mine() > 3, 'only ' .. mine() .. ' boxes ' .. why) end

test('//ap off hides your boxes, and //ap on brings back the ones you had', function()
    ap('show all on') ap('on')
    there('with Auto on')
    local before = mine()
    ap('off') away('after //ap off')
    check(displays.find('points').on and displays.find('scoreboard').on, 'they stopped, so they lost what they counted')
    fight(mob) away('while you fight by hand')
    ap('on') there('after //ap on') same(mine(), before, 'as many as before')
    same(browse('POST', '/auto', 'off'), 200, 'the page') away('after the button on the page')
    ap('show points on') there('after asking for one')
    ap('off') away('again, with Auto already off')
    ap('on') there('at the end')
end)

test('the boxes stay when Auto turns off by itself, or when you want them to', function()
    ap('on') ap('zone on') fire('zone change', 100, 101)
    there('after zoning')
    require('lib/everyjob').set('offhides', false)
    ap('on') ap('off') there('with that switched off')
    require('lib/everyjob').set('offhides', true)
end)
