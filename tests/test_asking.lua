-- Asking in party chat for Refresh and Ballad: lib/asking.lua. 43 is Refresh, 196 Ballad, 187 Sublimation storing, 188 full.
start_addon()
local asking = require('lib/asking')
local magic = require('lib/magic')
local REFRESH, BALLAD = asking.THINGS[1].word, asking.THINGS[2].word

local function party(...)
    asking.clear()
    local s = {now = 1000, on = true, hpp = 100, mpp = 60, buffs = {}, spells = {}, backoff = {}, have = {Sublimation = true}, recast = {}, stored = 0,
        members = {{me = true, id = 1, job = 'WHM', hpp = 100, status = {}}}}
    for i, job in ipairs({...}) do s.members[i + 1] = {id = i + 1, job = job, hpp = 100, status = {}} end
    return s, {magic = {helpers = {on = true, list = {'Sublimation'}}, buffs = {on = true, ask = true, list = {}}}}
end
-- Everything it says from now until this many seconds later.
local function hear(s, p, seconds)
    local said, stop = {}, s.now + seconds
    while s.now < stop do said[#said + 1] = asking.step(s, p) s.now = s.now + 1 end
    return said
end

test('asking: Refresh from a Red Mage, Ballad from a Bard, and both in one line', function()
    local s, p = party('WAR', 'RDM')
    same(#hear(s, p, asking.PATIENCE), 0, 'not at once')
    same(hear(s, p, 5)[1], REFRESH .. ' please', 'a Red Mage')
    s, p = party('BRD')
    same(hear(s, p, 30)[1], BALLAD .. ' please', 'a Bard')
    s, p = party('BRD', 'RDM')
    local said = hear(s, p, 30)
    same(#said, 1, 'lines') same(said[1], REFRESH .. ' + ' .. BALLAD .. ' please', 'both')
    s, p = party('BRD', 'RDM')
    s.buffs[196] = true
    same(hear(s, p, 30)[1], REFRESH .. ' please', 'you have Ballad')
end)

test('asking: nobody to ask, or no need', function()
    local s, p = party('WAR', 'PLD')
    same(#hear(s, p, 60), 0, 'neither job')
    s, p = party('RDM')
    s.members[2].trust = true
    same(#hear(s, p, 60), 0, 'a trust')
    s, p = party('RDM')
    s.members[2].ally = true
    same(#hear(s, p, 60), 0, 'another party')
    s, p = party('RDM')
    s.spells.Refresh = {cost = 40, recast = 0}
    same(#hear(s, p, 60), 0, 'you cast it yourself')
    for _, x in ipairs({{'on', false}, {'town', true}, {'hpp', 0}}) do
        s, p = party('RDM')
        s[x[1]] = x[2]
        same(#hear(s, p, 60), 0, x[1])
    end
    s, p = party('RDM')
    p.magic.buffs.ask = false
    same(#hear(s, p, 60), 0, 'switched off')
end)

test('asking: twice at most, and again once you had it', function()
    local s, p = party('RDM')
    same(#hear(s, p, asking.WAIT), 1, 'the first time')
    same(#hear(s, p, 2000), 1, 'once more, and then no more')
    s.buffs[43] = true
    hear(s, p, 100)
    s.buffs[43] = nil
    same(#hear(s, p, 60), 1, 'it wore off')
end)

test('asking: two Red Mages coming and going do not make it ask sooner', function()
    local s, p = party('RDM', 'RDM')
    local n = 0
    for i = 1, 6 do
        s.members[2].hpp = i % 2 * 100
        n = n + #hear(s, p, 25)
    end
    same(n, 1, 'times in 150 seconds')
end)

test('asking: Sublimation waits a while for the answer, and no Refresh is asked while it is on', function()
    local s, p = party('RDM')
    same(magic.upkeep(s, p), nil, 'held at first')
    hear(s, p, 40)
    same(magic.upkeep(s, p), nil, 'just asked')
    hear(s, p, asking.HOLD)
    same((magic.upkeep(s, p) or {}).name, 'Sublimation', 'no answer')
    s, p = party('RDM', 'BRD')
    s.buffs[187] = true
    local said = hear(s, p, 60)
    same(#said, 1, 'lines') same(said[1], BALLAD .. ' please', 'Refresh would do nothing')
    s, p = party('WAR')
    same((magic.upkeep(s, p) or {}).name, 'Sublimation', 'no Red Mage')
    s, p = party('RDM')
    p.magic.buffs.ask = false
    same((magic.upkeep(s, p) or {}).name, 'Sublimation', 'switched off')
end)

test('asking: the command, and the line in party chat', function()
    become('WHM', 'SCH')
    game.party.p1 = nil
    local friend = add_friend('p1', BUDDY, 'Buddy')
    friend.mob.is_npc = false
    fire('incoming chunk', 0x0DD, bytes(0xDD, 4) .. bytes(BUDDY, 4) .. ('\0'):rep(0x22 - 8) .. bytes(5, 1), '', false) -- 5 is RDM
    ap('on')
    local function asked()
        local n = 0
        for _, l in ipairs(typed) do if l == '/p ' .. REFRESH .. ' please' then n = n + 1 end end
        return n
    end
    play(30)
    same(asked(), 0, 'off until you switch it on')
    ap('buff ask on')
    check(said('Asking in party chat'), 'it says so')
    play(30)
    same(asked(), 1, 'in party chat')
    ap('buff ask off')
end)
