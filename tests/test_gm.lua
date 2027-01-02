-- A GM writes to you: everything that acts by itself stops, and stays stopped until //ap gm ok.
local acts = {}          -- what it asked the game itself to do, like 'lot_item 2'
local real = {}          -- Windower as it was before AutoPilot put anything in between, for a reload
for _, name in ipairs({'lot_item', 'pass_item', 'drop_item', 'put_item', 'get_item', 'set_blue_magic_spell', 'cancel_buff', 'follow'}) do
    windower.ffxi[name] = function(...) acts[#acts + 1] = table.concat({name, ...}, ' ') end
end
for _, part in ipairs({'', 'chat', 'packets', 'ffxi'}) do
    local from = part == '' and windower or windower[part]
    real[part] = {}
    for k, v in pairs(from) do real[part][k] = v end
end
start_addon()
local json = require('lib/json')
local displays = require('lib/displays')
local FILE = windower.addon_path .. 'data/gm_Tester.json'
local LINE = 'A GM wrote to you at %d%d:%d%d%. AutoPilot has stopped everything%. Read your chat and answer yourself%. Type //ap gm ok when you want to use it again%.'
local mob

-- A line in chat, packet 0x017. mark is the byte that says a GM wrote it.
local function chatted(mode, mark, name, text, injected)
    name = name or 'Somebody'
    fire('incoming chunk', 0x017, '\23\0\0\0' .. string.char(mode, mark, 0, 0) .. name .. ('\0'):rep(15 - #name) .. (text or 'Hello') .. '\0', '', injected or false, false)
end
local function gm_writes() chatted(3, 1) end
local function state() return select(2, browse('GET', '/state')) or '' end
local function auto_on() return state():find('\nstate\t1\t') ~= nil end
local function box() -- the red box. The main box has a few words about it too
    for _, b in pairs(boxes) do if b.shown and b.text and b.text:gsub('\n', ' '):find('has stopped everything', 1, true) then return b.text end end
end
local function locked() clear() ap('gm') return said('has stopped everything') ~= nil end
local function wipe() clear() for i = #acts, 1, -1 do acts[i] = nil end end
local ASKED = {[0xDD] = true, [0x10F] = true, [0x115] = true} -- your stats and currencies: only looking
-- Nothing typed, sent or run. free: after gm ok, when it may look at those again. Only GearSwap's own commands, which change gear, may still go out.
local function nothing(what, free)
    same(#typed, 0, what .. ': typed ' .. tostring(typed[1]))
    for _, line in ipairs(sent) do check(line:match('^gs ') or line:match('^wait %d+;gs ') or line:match('^u?n?bind '), what .. ': sent ' .. line) end
    for _, p in ipairs(packets_sent) do check(p.incoming or p.id == 0x50 or p.id == 0x51 or free and ASKED[p.id], ('%s: packet 0x%03X'):format(what, p.id)) end
    same(#acts, 0, what .. ': ' .. tostring(acts[1]))
    check(type(running) ~= 'number', what .. ': it runs')
end
-- The addon loaded again, like //lua reload autopilot: a new world for it, and the files it left.
local function reload(between)
    fire('unload')
    for id = 1, 20000 do windower.unregister_event(id) end
    for name in pairs(package.loaded) do if name:find('^lib/') or name:find('^displays/') then package.loaded[name] = nil end end
    for part, was in pairs(real) do for k, v in pairs(was) do (part == '' and windower or windower[part])[k] = v end end
    for name in pairs(boxes) do boxes[name] = nil end
    if between then between() end
    start_addon()
    displays = require('lib/displays')
end
local function begin(main, sub)
    ap('gm ok')
    become(main or 'WAR', sub or 'SAM')
    wear('main', 'Bravura')
    for i = 0, 4 do game.mobs[5000 + i] = nil end
    game.party.p1, game.mobs[BUDDY], game.party.party1_count = nil, nil, 1
    game.weapon_skills = ids_of('weapon_skills', {'Upheaval'})
    game.player.vitals.tp, game.player.status = 0, 0
    health(nil, 100)
    for _, line in ipairs({'on', 'fight any', 'run on', 'camp off', 'trust off', 'pull off', 'follow off', 'enemy clear', 'combat on', 'ja off', 'sc auto', 'invite off'}) do ap(line) end
    play(6)
    wipe()
end
-- A GM writes in the middle of it, and for a minute nothing happens. Nor does anything after //ap gm ok.
local function stops(what, go_on)
    wipe()
    gm_writes()
    nothing(what .. ', right away')
    for _ = 1, 20 do
        if go_on then go_on() end
        play(3)
    end
    nothing(what)
    same(#errors, 0, 'errors')
    ap('gm ok')
    play(15)
    nothing(what .. ', after gm ok', true)
end

------------------------------------------------------------------ what counts as a GM

test('a line with the GM mark locks it, in every kind of chat, and one without does not', function()
    for _, mode in ipairs({0, 1, 3, 4, 5, 6, 7, 8, 26, 27, 33, 34, 35}) do
        ap('gm ok')
        for _, mark in ipairs({0, 8}) do -- 8 is a text the game looks up itself, and no GM
            chatted(mode, mark)
            same(locked(), false, ('mode %d with %d'):format(mode, mark))
        end
        for _, mark in ipairs({1, 9}) do
            ap('gm ok')
            chatted(mode, mark)
            same(locked(), true, ('mode %d with mark %d'):format(mode, mark))
        end
    end
    ap('gm ok')
    chatted(12, 0)
    same(locked(), true, 'the GM prompt, also without the mark')
    ap('gm ok')
end)

test('names with GM in them, talk about GMs and packets made by an addon do not count', function()
    chatted(3, 0, 'Gmfoo', 'inv')
    chatted(3, 0, 'Agm', 'I am a GM, answer me')
    chatted(6, 0, 'GM', 'A GM will contact you')
    chatted(3, 1, 'Somebody', 'Hello', true)
    chatted(12, 1, 'Somebody', 'Hello', true)
    same(locked(), false, 'locked')
end)

test('the box and one line in chat say what happened, and a second line of the GM adds nothing', function()
    begin()
    ap('use offhides on')
    ap('overlay off')
    play(2)
    wipe()
    gm_writes()
    play(1)
    check((box() or ''):gsub('\n', ' '):find(LINE), 'the box says: ' .. (box() or 'nothing'))
    gm_writes() chatted(0, 1)
    play(5)
    local n = 0
    for _, line in ipairs(chat) do if line:find('A GM wrote to you') then n = n + 1 end end
    same(n, 1, 'lines in chat')
    check(said(LINE), 'the line in chat')
    ap('overlay full')
    ap('gm ok')
    play(1)
    same(box(), nil, 'the box after gm ok')
end)

------------------------------------------------------------------ in the middle of something

test('in a fight: no weaponskill, no attack, no running', function()
    begin()
    mob = add_mob({id = 5000, name = 'Test Crab'})
    fight(mob)
    game.player.vitals.tp = 3000
    check(wait_for('^/ws', 5), 'it does not fight to begin with')
    same(auto_on(), true, 'Auto before')
    stops('a fight')
    same(auto_on(), false, 'Auto after gm ok')
end)

test('an enemy to attack, and a pull', function()
    begin()
    game.abilities = ids_of('job_abilities', {'Provoke'})
    mob = add_mob({id = 5000, name = 'Test Crab', far = 12})
    for _, line in ipairs({'range 25', 'pull clear', 'pull add provoke', 'camp here'}) do ap(line) end
    for _ = 1, 20 do if #packets_sent == 0 then play(0.1) end end
    game.target = 5000 -- the game does what the packet says
    check(wait_for('Provoke', 8), 'it does not pull')
    stops('a pull')
    ap('pull off') ap('pull remove provoke')
end)

test('following a friend', function()
    begin()
    local buddy = add_friend('p1', BUDDY, 'Buddy')
    buddy.mob.x, buddy.mob.distance = 12, 144
    ap('follow buddy')
    play(1)
    check(type(running) == 'number', 'it does not run')
    stops('following')
end)

test('walking a route', function()
    begin()
    local me = game.mobs[ME]
    local function go(x, y) me.x, me.y = x, y play(0.2) end
    ap('off') ap('route record Line')
    for x = 0, 40 do go(x, 0) end
    for x = 40, 0, -1 do go(x, 1) end
    ap('route stop')
    ap('route start Line')
    play(2)
    check(type(running) == 'number', 'it does not walk')
    stops('a route')
    me.x, me.y = 0, 0
end)

test('crafting', function()
    begin()
    ap('off')
    game.player.skills.goldsmithing, game.player.skills.smithing = 110, 110
    for i = 1, 79 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
    carry(1, 'Fire Crystal', 12) carry(2, 'Copper Ore', 12) carry(3, 'Copper Ore', 12)
    ap('craft copper ingot 5')
    play(3)
    local began
    for _, p in ipairs(packets_sent) do began = began or p.id == 0x096 end
    check(began, 'it does not craft')
    stops('crafting')
    for i = 1, 3 do game.items.inventory[i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
end)

test('a fish on the line', function()
    begin()
    ap('off')
    carry(1, 'Halcyon Rod') carry(2, 'Insect Ball', 12)
    for _, line in ipairs({'fish clear', 'fish add moat carp', 'fish bait insect ball', 'fish on'}) do ap(line) end
    play(8)
    check(ordered('input /fish'), 'it does not cast')
    game.player.status = 56
    play(1)
    fire('incoming chunk', 0x115, '\0\0\0\0' .. ('\100\0\5\0\128\0\5\0\100\0\0\0\30\0\0\0') .. string.char(7, 0, 0, 0), '', false)
    stops('fishing')
    game.player.status = 0
    ap('fish clear')
end)

test('a blood pact and skill-ups', function()
    begin('SMN', 'RDM')
    knows({'Ramuh', 'Carbuncle', 'Ifrit'})
    mob = add_mob({id = 5000, name = 'Test Crab'})
    game.target = mob.id
    ap('off') play(2)
    ap('pact volt strike')
    check(wait_for('Ramuh', 3), 'no pact')
    stops('a pact')
    game.target, game.mobs[5000] = nil, nil
    game.player.skills.summoning_magic = 300
    ap('skillup')
    check(wait_for('^/ma', 4), 'no skill-ups')
    stops('skill-ups')
end)

test('inviting somebody who asked in a tell', function()
    begin()
    for _, line in ipairs({'invite on', 'invite add Goodfriend', 'invite word inv'}) do ap(line) end
    add_friend('p1', 0x200009, 'Kupipi').mob.is_npc = true
    play(2)
    wipe()
    chatted(3, 0, 'Goodfriend', 'inv please')
    check(wait_for('^/t Goodfriend', 6), 'no answer')
    stops('inviting', function() chatted(3, 0, 'Goodfriend', 'inv') end)
end)

test('a tell with the GM mark never gets an answer, whoever sent it', function()
    begin()
    ap('invite on')
    chatted(3, 1, 'Goodfriend', 'inv')
    play(10)
    ap('gm ok')
    play(20)
    same(#typed, 0, 'typed')
    chatted(3, 0, 'Goodfriend', 'inv')
    check(wait_for('^/t Goodfriend', 6), 'and one without the mark is still answered')
    ap('invite stop') ap('invite off')
end)

------------------------------------------------------------------ the built-in tools and GearSwap

local function tools() for _, key in ipairs({'autojoin', 'autora', 'treasury', 'sellnpc', 'pouches', 'scoreboard'}) do ap('show ' .. key .. ' on') end play(3) wipe() end
local function dropped(name) -- something in the treasure pool
    local p = '\210' .. ('\0'):rep(15) .. bytes(id_of('items', name), 2) .. '\0\0' .. string.char(2) .. ('\0'):rep(39)
    fire('incoming chunk', 0x0D2, p, p, false, false)
end

test('AutoJoin, AutoRA, Treasury, SellNPC and Pouches do nothing', function()
    begin()
    tools()
    command('tr alwayslot on') play(1)
    carry(5, 'Bat Wing', 3)
    dropped('Potion') play(6)
    check(#acts > 0, 'Treasury does nothing to begin with')
    wipe()
    gm_writes()
    dropped('Potion')
    fire('party invite', 'Goodfriend', 98)
    command('sellnpc bat wing') play(0.5)
    fire('incoming chunk', 0x03C, ('x'):rep(40), ('x'):rep(40), false)
    command('pouches potion')
    play(10)
    nothing('the tools')
    same(said('Selling %d'), nil, 'it says it sold something')
    ap('gm ok')
    play(20)
    nothing('the tools, after gm ok', true)
    command('tr alwayslot off') play(1)
end)

test('a separate AutoJoin that you picked instead of ours is not left running either', function()
    begin()
    tools()
    local folder = windower.addon_path .. '../autojoin/'
    windower.create_dir(folder)
    local f = io.open(folder .. 'autojoin.lua', 'wb') f:write('-- theirs') f:close()
    ap('autojoin original') play(2)
    check(ordered('lua load autojoin'), 'it is not loaded')
    clear()
    gm_writes() play(2)
    check(ordered('lua unload autojoin'), 'it goes on')
    same(displays.find('autojoin').on or false, false, 'ours')
    clear()
    ap('gm ok') play(2)
    check(ordered('lua load autojoin'), 'it does not come back')
    ap('autojoin ours') play(2)
    os.remove(folder .. 'autojoin.lua')
end)

test('an invite that waited for the treasure pool is not accepted later', function()
    begin()
    tools()
    game.items.treasure = {[2] = {item_id = 4112}}
    fire('party invite', 'Goodfriend', 98)
    play(5)
    gm_writes() play(3) ap('gm ok')
    game.items.treasure = {}
    play(10)
    nothing('AutoJoin', true)
end)

test('AutoRA stops, and does not start again in the same fight', function()
    begin()
    tools()
    ap('off') ap('autora autostart') play(1)
    wear('range', 'Halcyon Rod')
    mob = add_mob({id = 5000, name = 'Test Crab', far = 8})
    fight(mob)
    play(20)
    check(ordered('/shoot'), 'it does not shoot')
    stops('AutoRA')
    ap('autora autostart') play(1)
    stop_fighting()
end)

test('lots and a ring that were about to go do not go after a quick gm ok', function()
    begin()
    tools()
    command('tr alwayslot on') play(1) command('tr delay 9') play(1)
    dropped('Potion')
    gm_writes() play(1) ap('gm ok')
    play(20)
    nothing('a lot', true)
    command('tr alwayslot off') play(1) command('tr delay 0') play(1)
end)

test('GearSwap still changes your gear for what you do, and uses no items', function()
    begin()
    play(6)
    same(require('lib/gearswap').state(), 'on', 'GearSwap')
    gm_writes()
    wipe()
    carry(6, 'Remedy', 3) carry(7, 'Warp Ring')
    play(1)
    fire('gain buff', 4) play(2)
    command('gs c warp') play(1) command('gs c food') play(1) command('gs c temps')
    play(20)
    nothing('GearSwap')
    check(said('//ap gm ok'), 'it does not say why')
    wipe()
    mob = add_mob({id = 5000, name = 'Test Crab'})
    fight(mob)
    game.player.vitals.tp = 2000
    local left = press('/ws "Upheaval" <t>')
    play(1)
    local went = left ~= nil
    for _, p in ipairs(packets_sent) do went = went or p.id == 0x1A end
    check(went, 'your own weaponskill did not go off')
    stop_fighting()
    ap('gm ok')
end)

------------------------------------------------------------------ it stays locked

test('it stays locked after zoning, a job change, a reload and a new login', function()
    begin()
    gm_writes()
    fire('zone change', 100, 291) play(8)
    same(locked(), true, 'after zoning')
    become('WHM', 'SCH') play(8)
    same(locked(), true, 'after a job change')
    reload()
    same(locked(), true, 'after a reload')
    check(box() and box():gsub('\n', ' '):find(LINE), 'the box after a reload')
    nothing('after a reload')
    game.logged_in = false
    fire('logout') play(3)
    same(box(), nil, 'the box while logged out')
    game.logged_in = true
    fire('login', 'Tester') play(8)
    same(locked(), true, 'after a new login')
    check(box(), 'no box after a new login')
    ap('gm ok')
    reload()
    same(locked(), false, 'after gm ok and a reload')
end)

local function login(name) -- another character, or the same one again
    game.logged_in = false
    fire('logout') play(1)
    game.player.name, game.party.p0.name, game.mobs[ME].name, game.logged_in = name, name, name, true
    fire('login', name) play(3)
end
test('each character has its own lock', function()
    gm_writes()
    login('Other')
    same(locked(), false, 'the other one')
    login('Tester')
    same(locked(), true, 'the first one')
    ap('gm ok')
end)

test('Auto does not go on by itself after a self-update', function()
    begin()
    ap('use stayon on')
    gm_writes()
    reload(function() require('lib/again').leave({name = 'Tester', job = 'WAR/SAM', zone = game.zone}, nil, os.time()) end)
    play(10)
    same(auto_on(), false, 'Auto')
    same(said('as before the reload'), nil, 'it says so')
    same(locked(), true, 'locked')
    ap('gm ok') ap('use stayon off')
end)

local function put(name, text) local f = io.open(FILE:gsub('Tester', name), 'wb') f:write(text) f:close() end
test('a damaged or empty file counts as locked', function()
    for i, text in ipairs({'{"locked": tr', '', '[]', 'true', '{"at": 5}'}) do
        local name = 'Tester' .. ('abcde'):sub(i, i)
        put(name, text)
        login(name)
        check(box(), 'no box with ' .. text)
        clear() ap('on') play(1)
        same(auto_on(), false, 'Auto with ' .. text)
        check(said('Not now'), 'no reason with ' .. text)
        ap('gm ok')
        same(windower.file_exists((FILE:gsub('Tester', name))), false, 'the file after gm ok')
    end
    put('Testerf', '{"locked":false}')
    login('Testerf')
    same(locked(), false, 'a file that says it is not')
    login('Tester')
    reload(function() put('Tester', 'no') end)
    same(locked(), true, 'after a reload')
    ap('gm ok')
end)

test('when it can not be saved it stays locked anyway, says so, and tries again', function()
    begin()
    local open = io.open
    io.open = function(path, mode) if path:find('gm_Tester', 1, true) and (mode or 'r'):find('[wa]') then return nil, 'no' end return open(path, mode) end
    gm_writes()
    play(5)
    check(said("couldn't be saved"), 'it does not say so')
    same(locked(), true, 'locked')
    io.open = open
    play(15)
    check(windower.file_exists(FILE), 'it did not try again')
    ap('gm ok')
    same(windower.file_exists(FILE), false, 'the file after gm ok')
end)

test('a stop that breaks does not keep the others from running', function()
    begin()
    local inviting, callout = require('lib/inviting'), require('lib/callout')
    local a, b = inviting.clear, callout.clear
    inviting.clear = function() error('broken') end
    callout.clear = function() error('broken too') end
    mob = add_mob({id = 5000, name = 'Test Crab'})
    fight(mob)
    game.player.vitals.tp = 3000
    play(2)
    gm_writes()
    wipe()
    play(20)
    inviting.clear, callout.clear = a, b
    nothing('a fight')
    check(windower.file_exists(FILE), 'not saved')
    check(box(), 'no box')
    same(auto_on(), false, 'Auto')
    ap('gm ok')
    stop_fighting()
end)

------------------------------------------------------------------ what it refuses

test('everything that starts something is refused, and says why', function()
    begin()
    tools()
    gm_writes()
    add_friend('p1', BUDDY, 'Buddy')
    for _, line in ipairs({'on', 'toggle', '-on', 'fish', 'fish on', 'fishing start', 'craft copper ingot', 'pact ramuh', 'bp volt strike', 'skillup', 'skill 400', 'follow buddy', 'follow t',
        'follow on', 'follow me', 'route start Line', 'route on Line', 'invite now Goodfriend', 'invite sync now', 'profile start now', 'autora start', 'ara shoot', 'tr lotall', 'tr passall',
        'tr done', 'pouches potion', 'sb report', 'scoreboard rs acc'}) do
        wipe()
        ap(line)
        check(said('Not now') and said('//ap gm ok'), 'no reason for //ap ' .. line)
        play(1)
        nothing('//ap ' .. line)
    end
    for _, line in ipairs({'ara start', 'tr lotall', 'pouches potion', 'sb report', 'fisher start'}) do
        wipe()
        command(line)
        check(said('Not now'), 'no reason for //' .. line)
        play(1)
        nothing('//' .. line)
    end
    same(auto_on(), false, 'Auto')
    same(#ipc, 0, 'told the other characters')
end)

test('looking, settings and stopping still work', function()
    for _, line in ipairs({'off', 'fish list', 'craft', 'craft stop', 'pact list', 'pact stop', 'skillup stop', 'follow', 'follow off', 'follow 3', 'follow me off', 'route list', 'invite',
        'profile start', 'ws tp 1200', 'autora range any', 'tr lot list', 'help gm'}) do
        clear()
        ap(line) play(0.5)
        same(said('Not now'), nil, 'refused: ' .. line)
    end
    ap('follow 2') ap('ws tp 1000')
end)

test('the page is refused too', function()
    local function no(path, body)
        local status, text = browse('POST', path, body)
        same(status, 400, path .. ' ' .. body)
        check(text:find('//ap gm ok', 1, true), path .. ' says: ' .. text)
    end
    wipe()
    no('/auto', 'on') no('/fish', 'on') no('/craft', '1 1') no('/route', 'start\tLine') no('/use', '{"item": 4112}')
    for _, x in ipairs({{'inviting', 'syncnow'}, {'follow', 'target'}, {'follow', 'me'}, {'autora', 'start'}, {'modes', 'warp'}}) do no('/tool-press', ('{"key": "%s", "id": "%s"}'):format(x[1], x[2])) end
    no('/tool', '{"key": "follow", "id": "who", "value": "Buddy"}')
    same(browse('POST', '/auto', 'off'), 200, 'off')
    same(browse('POST', '/fish', 'off'), 200, 'stop fishing')
    same(browse('POST', '/craft', 'stop'), 200, 'stop crafting')
    nothing('the page')
    check(state():find('GM'), 'the page does not say why nothing happens')
end)

test('"follow me" from another game window is refused, and "follow me off" is not', function()
    clear()
    fire('ipc message', 'autopilot follow Buddy') play(2)
    check(said('Not now'), 'no reason')
    same(require('lib/follow').following(), nil, 'following')
    clear()
    fire('ipc message', 'autopilot follow off') fire('ipc message', 'autopilot zoned Buddy 291 0 0') play(1)
    same(said('Not now'), nil, 'refused')
end)

test('what gets past everything else is stopped at the door', function()
    wipe()
    windower.chat.input('/p hello')
    windower.send_command('input /ma "Cure" <me>')
    windower.send_command('wait 1;input /item "Remedy" <me>')
    windower.send_command('gs c auto; input /p hello')
    windower.send_command('lua c autora start')
    windower.packets.inject_outgoing(0x01A, 'x')
    windower.ffxi.run(1) windower.ffxi.turn(1) windower.ffxi.lot_item(2) windower.ffxi.get_item(0, 1, 1) windower.ffxi.follow(3)
    nothing('the door') same(#sent, 0, 'sent') same(#turns, 0, 'turns')
    windower.send_command('bind ^x ap toggle')
    windower.chat.input('/echo hello')
    same(#sent, 1, 'a key') same(#typed, 1, 'an echo')
    windower.ffxi.run(false)
    same(running, false, 'standing still')
    ap('gm ok')
end)

test('//ap gm ok drops the commands a profile starts with', function()
    begin()
    gm_writes()
    require('lib/startlist').loaded()
    browse('POST', '/profile', '{"start": ["on"]}')
    require('lib/startlist').loaded()
    play(8)
    ap('gm ok')
    play(8)
    same(auto_on(), false, 'Auto')
end)

------------------------------------------------------------------ the command

test('//ap gm test does the real stop, and the box says it is a test', function()
    begin()
    clear()
    ap('gm')
    check(said('No GM'), 'what //ap gm says')
    ap('gm test')
    play(1)
    same(auto_on(), false, 'Auto')
    check(box() and box():find('TEST'), 'the box')
    check(said('TEST'), 'chat')
    clear()
    ap('on')
    check(said('Not now'), 'it can be turned on')
    reload()
    check(box() and box():find('TEST'), 'the box after a reload')
    gm_writes()
    play(1)
    check(box() and not box():find('TEST'), 'a real GM during a test')
    ap('gm test')
    play(1)
    check(box() and not box():find('TEST'), 'a test does not replace the real one')
    ap('gm ok')
    clear()
    ap('gm ok')
    check(said('No GM'), 'a second time')
    ap('on')
    play(1)
    same(auto_on(), true, 'Auto after gm ok')
end)
