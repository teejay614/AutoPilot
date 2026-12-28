-- Debuffs from an aura (lib/auras.lua): told apart from the ones an enemy's move or spell gave you.
start_addon()
local view = require('lib/view')
local buddy, mob
local BIO, HASTE = 135, 33
local real, shown = view.party, nil
view.party = function(list) shown = real(list) return shown end

local function effects(buffs) -- what Buddy has on them, packet 0x076
    local low = {}
    for i = 1, 32 do low[i] = string.char(buffs[i] or 255) end
    local out = string.char(0x76, 0, 0, 0) .. bytes(BUDDY, 4) .. bytes(BUDDY, 4) .. ('\0'):rep(8) .. table.concat(low)
    fire('incoming chunk', 0x076, out .. ('\0'):rep(0xF4 - #out), '', false)
end
local function begin()
    become('WHM', 'SCH')
    game.party.p1, game.mobs[BUDDY] = nil, nil
    buddy = add_friend('p1', BUDDY, 'Buddy')
    fire('zone change', 291, 291)
    mob = add_mob({id = 5000, name = 'Haupia'})
    health(nil, 100)
    ap('overlay party on')
    effects({HASTE})
    play(7)
end
local function box(text, want)
    play(1.5)
    local found = shown and shown:find(text, 1, true) ~= nil or false
    check(found == want, (want and 'it does not show ' or 'it shows ') .. text .. ' in: ' .. tostring(shown))
end

test('a Bio that comes out of nowhere is from an aura', function()
    begin()
    effects({HASTE, BIO})
    box('Bio (aura)', true)
    effects({HASTE})
    box('Bio', false)
    effects({HASTE, BIO}) -- erased, and it came straight back
    box('Bio (aura)', true)
end)

test('a Bio an enemy cast is not, whether the list or the spell comes first', function()
    begin()
    end_cast(mob.id, 'Bio II', BUDDY, 2, 50)
    effects({HASTE, BIO})
    box('Bio', true)
    box('(aura)', false)
    begin()
    effects({HASTE, BIO})
    play(0.2)
    end_cast(mob.id, 'Bio II', BUDDY, 2, 50)
    box('Bio', true)
    box('(aura)', false)
end)

test('your own healing does not hide an aura', function()
    begin()
    end_cast(ME, 'Cure IV', BUDDY, 7, 500)
    effects({HASTE, BIO})
    box('Bio (aura)', true)
end)

test('a debuff they had when you first saw them could be from anything', function()
    begin()
    fire('zone change', 291, 291)
    effects({HASTE, BIO})
    play(7)
    box('Bio', true)
    box('(aura)', false)
end)

test('it works for you too', function()
    begin()
    game.player.buffs = {HASTE}
    play(1)
    game.player.buffs = {HASTE, BIO}
    box('Bio (aura)', true)
    game.player.buffs = {}
end)

test('one with two numbers is shown once, and geomancy is always an aura', function()
    local track = require('lib/track')
    local list = track.party({[13] = true, [565] = true}, {[13] = true}, function(b) return require('lib/auras').has(1, b, 0) end)
    same(#list, 1, 'how many')
    check(list[1].cure and list[1].aura, 'it lost something')
end)
