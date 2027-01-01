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

------------------------------------------------------------------ what moves did to you, see lib/movelog.lua

local movelog = require('lib/movelog')
local v, mob = game.player.vitals, nil
local FILE = windower.addon_path .. 'data/enemy_moves.tsv'
local function meet(name, main, sub)
    become(main or 'WAR', sub or 'DRG')
    fire('zone change', 291, 291)
    game.player.vitals.max_hp, game.player.buffs = 2000, {}
    mob = add_mob({id = 5000, name = name})
    fight(mob)
    play(7)
end
local function id(move) return id_of('monster_abilities', move) end
local function starts(move) act(mob.id, 7, 24931, ME, {message = 43, param = id(move)}) end
local function lands(move, hit, target) act(mob.id, 11, id(move), target or ME, hit) end
local function last_line()
    local line
    for l in (read_file(FILE) or ''):gmatch('[^\n]+') do line = l end
    return line and line:gsub('^[^\t]*\t', '') or ''
end

test('a move that hits you is written down, with its damage, your HP and what it left on you', function()
    meet('Test Craklaw')
    game.player.buffs = {33, 40, 41, 4}
    lands('Sundering Snip', {message = 185, param = 932})
    game.player.buffs = {33, 4, 167}
    play(2)
    local zone = require('resources').zones[game.zone].en
    same(last_line(), zone .. '\tWAR/DRG\tTest Craklaw\tSundering Snip\tmove\tlanded\t932\t2000\tMagic Def. Down\t2\t\t5000', 'the line')
    same(movelog.words('Test Craklaw', 'Sundering Snip'), 'hit you once, up to 932 damage, 46% of your HP, gave you Magic Def. Down', 'the words')
    same(movelog.worth('Test Craklaw', 'Sundering Snip'), 'Did up to 932 damage, 46% of your HP', 'worth stopping')
end)

test('a small hit, a miss and one on somebody else are not worth stopping', function()
    meet('Test Snapweed')
    lands('Stink Bomb', {message = 185, param = 113})
    lands('Fluid Toss', {message = 188, param = 0})
    lands('Digest', {message = 185, param = 1500}, BUDDY)
    play(2)
    same(movelog.worth('Test Snapweed', 'Stink Bomb'), nil, 'small')
    same(movelog.words('Test Snapweed', 'Fluid Toss'), 'missed once', 'a miss')
    same(movelog.words('Test Snapweed', 'Digest'), nil, 'on somebody else')
end)

test('charm and the like are worth stopping, silence only when you have MP, and so are three buffs gone', function()
    meet('Test Rafflesia')
    lands('Soothing Aroma', {message = 185, param = 0})
    game.player.buffs = {14}
    play(2)
    same(movelog.worth('Test Rafflesia', 'Soothing Aroma'), 'Gave you Charm', 'charm')
    game.player.buffs = {}
    lands('Water Bomb', {message = 185, param = 5})
    game.player.buffs = {6}
    play(2)
    same(movelog.worth('Test Rafflesia', 'Water Bomb', false), nil, 'silence without MP')
    same(movelog.worth('Test Rafflesia', 'Water Bomb', true), 'Gave you Silence', 'silence with MP')
    game.player.buffs = {33, 40, 41}
    lands('Debilitating Spout', {message = 185, param = 5})
    game.player.buffs = {}
    play(2)
    same(movelog.worth('Test Rafflesia', 'Debilitating Spout'), 'Took off 3 of your buffs', 'buffs')
end)

test('a move that is stopped says so, and by what', function()
    meet('Test Matamata')
    starts('Scalding Breath')
    play(0.3)
    end_ws(ME, 'Flat Blade', mob.id)
    act(mob.id, 7, 28787, mob.id, {message = 0, param = 0})
    play(0.5)
    check(last_line():find('Test Matamata\tScalding Breath\tmove\tstopped\t\t\t\t\tFlat Blade\t5000$'), last_line())
    same(movelog.words('Test Matamata', 'Scalding Breath'), 'was stopped once', 'the words')
    play(5)
    starts('Scalding Breath')
    play(0.3)
    act(mob.id, 7, 28787, mob.id, {message = 0, param = 0})
    play(0.5)
    check(last_line():find('stopped\t\t\t\t\t\t5000$'), 'not by you: ' .. last_line())
end)

test('it is still known after a restart, also with a damaged line in the file', function()
    local f = io.open(FILE, 'ab')
    f:write('half a line\tof somethi')
    f:close()
    movelog.forget()
    check(movelog.worth('Test Craklaw', 'Sundering Snip'), 'forgotten')
    same(movelog.words('Test Matamata', 'Scalding Breath'), 'was stopped 2 times', 'the words')
end)

test('the page gets what a move did, and the suggestion for that enemy alone', function()
    local track = require('lib/track')
    track.learn('Test Craklaw', 'Sundering Snip', false, game.clock)
    track.learn('Other Craklaw', 'Sundering Snip', false, game.clock)
    play(1)
    local _, text = browse('GET', '/state')
    check(text:find('\nseen\tTest Craklaw\tSundering Snip\tmove\thit you once, up to 932 damage', 1, true), 'what it did')
    check(text:find('\nsuggest\tTest Craklaw\tSundering Snip\tstun\tDid up to 932 damage, 46%% of your HP\tlog'), 'the suggestion')
    check(not text:find('\nsuggest\tOther Craklaw'), 'another enemy that never used it on you')
end)
