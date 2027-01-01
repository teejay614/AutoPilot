-- Keeping Auto on through //lua reload autopilot: only for who wants it, and only in the same place.
local again = require('lib/again')
local WHO = {name = 'Tester', job = 'WAR/SAM', zone = 100}
local function other(key, value) local t = {} for k, v in pairs(WHO) do t[k] = v end t[key] = value return t end

test('it goes on once, with the camp, for the same character, job and zone', function()
    again.leave(WHO, {x = 1.5, y = -2}, 1000)
    check(again.start('Tester', 1003), 'nothing to go on with')
    local goes, camp = again.back(WHO)
    same(goes, true, 'goes on') same(camp.x, 1.5, 'x') same(camp.y, -2, 'y')
    same(again.back(WHO), false, 'a second time')
    same(again.start('Tester', 1004), false, 'after another reload without it')
    for key, value in pairs({name = 'Buddy', job = 'WHM/SCH', zone = 101}) do
        again.leave(WHO, nil, 1000) again.start('Tester', 1003)
        same(again.back(other(key, value)), false, 'another ' .. key)
    end
    again.leave(WHO, nil, 1000)
    same(again.start('Buddy', 1003), false, 'the one of another character')
    again.start('Tester', 1003)
    local on, none = again.back(WHO)
    same(on, true, 'without a camp') same(none, nil, 'a camp')
end)

test('not when it was long ago, was damaged, or you turned Auto on or off meanwhile', function()
    again.leave(WHO, nil, 1000)
    same(again.start('Tester', 1031), false, 'too long ago')
    local f = io.open(windower.addon_path .. 'data/again_Tester.json', 'wb') f:write('{"at": 10') f:close()
    same(again.start('Tester', 11), false, 'damaged')
    again.leave(WHO, nil, 1000) again.start('Tester', 1003) again.forget()
    same(again.back(WHO), false, 'you chose yourself')
end)

start_addon()
local function state() return select(2, browse('GET', '/state')) end
local every = require('lib/everyjob')
local name = windower.addon_path .. 'data/again_' .. game.player.name .. '.json'

test('the addon leaves it only with the setting and Auto on', function()
    same(every.on('stayon'), false, 'on for somebody who never asked')
    ap('on') play(1) fire('unload')
    check(not windower.file_exists(name), 'left without the setting')
    ap('use stayon on') ap('off') play(1) fire('unload')
    check(not windower.file_exists(name), 'left with Auto off')
    ap('on') ap('camp here') play(1) fire('unload')
    check(windower.file_exists(name), 'not left')
end)

test('and goes on after it starts again, in its own camp', function()
    local me, x = game.mobs[ME], game.mobs[ME].x
    me.x = x + 9 -- pulling, say
    ap('off') play(1) -- it starts off, as after any reload
    fire('load') play(1)
    check(not state():find('Auto ON (as before the reload)', 1, true), 'on before GearSwap is there')
    play(4)
    check(state():find('Auto ON (as before the reload)', 1, true), 'Auto is not on')
    same(state():match('\ncamp\t(%d+)'), '9', 'yalms from the camp')
    check(not windower.file_exists(name), 'the file is still there')
    me.x = x
end)
