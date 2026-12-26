-- Suggested reactions: the moves worth answering, from the ones enemies have used.
local suggest = require('lib/suggest')

local function moves(list)
    local out = {}
    for i, x in ipairs(list) do out[i] = {who = x[1], name = x[2], spell = x[3]} end
    return out
end

test('it suggests gazes to turn from and moves to stun, once each, and leaves the rest', function()
    local got = suggest.pick(moves({{'Temenos Cockatrice', 'Baleful Gaze'}, {'Temenos Goblin', 'Sleepga', true}, {'Temenos Goblin', 'Goblin Rush'},
        {'Nostos Goblin', 'Sleepga', true}}), {}, 30)
    same(#got, 2, 'how many')
    same(got[1].name, 'Baleful Gaze', 'the gaze')
    same(got[1].act, 'turn', 'what to do about a gaze')
    same(got[1].why, 'Gaze: Petrify', 'why')
    same(got[2].name, 'Sleepga', 'the sleep spell')
    same(got[2].act, 'stun', 'what to do about a sleep')
    same(got[2].who, 'Temenos Goblin', 'the first enemy seen using it')
end)

test('a move on your list already is not suggested again', function()
    local seen = moves({{'Temenos Goblin', 'Sleepga', true}, {'Ahriman', 'Mortal Ray'}, {'Bomb', 'Self-Destruct'}})
    local got = suggest.pick(seen, {{move = 'sleepga', act = 'stun', on = true}, {move = 'Mortal Ray', enemy = 'Ahriman', act = 'turn', on = false},
        {move = 'Self-Destruct', enemy = 'Other Bomb', act = 'stun', on = true}}, 30)
    same(#got, 1, 'how many')
    same(got[1].name, 'Self-Destruct', 'a rule for another enemy only still leaves it to suggest')
    same(#suggest.pick(seen, {}, 2), 2, 'no more than asked for')
end)

test('the page is told the suggestions with the moves seen', function()
    start_addon()
    become('BLM', 'WHM')
    local track = require('lib/track')
    track.learn('Temenos Aern', 'Sleepga', true, 1)
    track.learn('Temenos Aern', 'Cure IV', true, 1)
    play(1)
    local code, text = browse('GET', '/state')
    same(code, 200, 'the page')
    check(text:find('\nsuggest\tTemenos Aern\tSleepga\tstun\tSleep on everyone near'), 'Sleepga is not suggested')
    check(not text:find('\nsuggest\t[^\n]*Cure IV'), 'Cure IV is suggested')
    check(text:find('\nseen\tTemenos Aern\tCure IV'), 'the moves seen are still sent')
end)
