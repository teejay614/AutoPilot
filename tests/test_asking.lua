-- Asking in party chat for the buffs you go without: lib/asking.lua. 43 is Refresh, 33 Haste, 196 Ballad, 187 Sublimation storing, 188 full.
start_addon()
local asking = require('lib/asking')
local magic = require('lib/magic')
local REFRESH, HASTE, BALLAD = asking.THINGS[1].word, asking.THINGS[2].word, asking.THINGS[3].word
local PLEASE = ' ' .. asking.PLEASE

test('asking: every word is one the game translates, and none has the sign for a new line in it', function()
    local list = {asking.PLEASE}
    for _, x in ipairs(asking.THINGS) do list[#list + 1] = x.word end
    for i, w in ipairs(list) do
        same(#w, 6, 'length of ' .. i)
        check(not w:find('[\r\n%z]'), 'a sign that cuts the line in ' .. i)
    end
    same(asking.PLEASE, string.char(0xFD, 2, 2, 0x12, 0x01, 0xFD), 'Can I have it?')
end)

-- You have Haste here unless a test takes it off, so most of them are about Refresh.
local function party(...)
    asking.clear()
    local s = {now = 1000, on = true, fighting = true, hpp = 100, mpp = 60, buffs = {[33] = true}, spells = {}, backoff = {}, have = {Sublimation = true}, recast = {}, stored = 0,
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

test('asking: after a minute of fighting, then every minute until you have it', function()
    local s, p = party('WAR', 'RDM')
    same(#hear(s, p, asking.FIGHT), 0, 'not in the first minute')
    same(hear(s, p, 1)[1], REFRESH .. PLEASE, 'after a minute')
    same(#hear(s, p, 59), 0, 'not sooner than a minute later')
    same(#hear(s, p, 181), 4, 'every minute')
    s.buffs[43] = true
    same(#hear(s, p, 200), 0, 'you have it')
    s.buffs[43] = nil
    same(#hear(s, p, asking.PATIENCE), 0, 'it just wore off')
    same(#hear(s, p, 5), 1, 'still not back')
end)

test('asking: Refresh and Haste from a Red Mage, Ballad from a Bard, in one line', function()
    local s, p = party('BRD', 'RDM')
    s.buffs = {}
    local said = hear(s, p, 70)
    same(#said, 1, 'lines') same(said[1], REFRESH .. ' + ' .. HASTE .. ' + ' .. BALLAD .. PLEASE, 'all of them')
    s, p = party('BRD')
    s.buffs = {}
    same(hear(s, p, 70)[1], BALLAD .. PLEASE, 'only a Bard')
    s, p = party('RDM')
    s.buffs, s.spells = {[43] = true}, {Haste = {cost = 40, recast = 0}}
    same(hear(s, p, 70)[1], HASTE .. PLEASE, 'a White Mage still asks for Haste')
    s.buffs[580] = true
    same(#hear(s, p, 200), 0, 'the other Haste counts too')
    s, p = party('RDM')
    s.buffs, p.magic.buffs.list = {[43] = true}, {{name = 'Haste', on = true, me = true}}
    same(#hear(s, p, 70), 1, 'you would cast it, but leave it to the Red Mage')
    s, p = party('RDM')
    s.buffs, p.magic.buffs.list, p.magic.buffs.leave = {[43] = true}, {{name = 'Haste', on = true, me = true}}, false
    same(#hear(s, p, 200), 0, 'you keep Haste up yourself')
end)

test('asking: only in a fight, and the next enemy is the same fight', function()
    local s, p = party('RDM')
    s.fighting = false
    same(#hear(s, p, 300), 0, 'no fight')
    s, p = party('RDM')
    local n = 0
    for _ = 1, 2 do
        s.fighting = true n = n + #hear(s, p, 20)
        s.fighting = false n = n + #hear(s, p, 10)
    end
    same(n, 0, 'between enemies')
    s.fighting = true
    same(#hear(s, p, 5), 1, 'three enemies close after each other')
    s, p = party('RDM')
    hear(s, p, 50)
    s.fighting = false
    hear(s, p, asking.GAP + 5)
    s.fighting = true
    same(#hear(s, p, 50), 0, 'a new fight starts the minute again')
end)

test('asking: nobody to ask, or no need', function()
    local s, p = party('WAR', 'PLD')
    same(#hear(s, p, 200), 0, 'neither job')
    s, p = party('RDM')
    s.members[2].trust = true
    same(#hear(s, p, 200), 0, 'a trust')
    s, p = party('RDM')
    s.members[2].ally = true
    same(#hear(s, p, 200), 0, 'another party')
    s, p = party('RDM')
    s.spells.Refresh = {cost = 40, recast = 0}
    same(#hear(s, p, 200), 0, 'you cast it yourself')
    for _, x in ipairs({{'on', false}, {'town', true}, {'hpp', 0}}) do
        s, p = party('RDM')
        s[x[1]] = x[2]
        same(#hear(s, p, 200), 0, x[1])
    end
    s, p = party('RDM')
    p.magic.buffs.ask = false
    same(#hear(s, p, 200), 0, 'switched off')
end)

test('asking: two Red Mages coming and going do not make it ask sooner', function()
    local s, p = party('RDM', 'RDM')
    local n = 0
    for i = 1, 6 do
        s.members[2].hpp = i % 2 * 100
        n = n + #hear(s, p, 25)
    end
    same(n, 2, 'times in 150 seconds')
end)

test('asking: Sublimation waits a while for the Red Mage, and no Refresh is asked while it is on', function()
    local s, p = party('RDM')
    s.fighting = false
    same(magic.upkeep(s, p), nil, 'before the first fight')
    hear(s, p, asking.HOLD - 5)
    same(magic.upkeep(s, p), nil, 'still waiting')
    hear(s, p, 10)
    same((magic.upkeep(s, p) or {}).name, 'Sublimation', 'no Refresh came')
    s.buffs[187] = true
    hear(s, p, 100)
    s.buffs[187] = nil
    hear(s, p, 5)
    same((magic.upkeep(s, p) or {}).name, 'Sublimation', 'and it does not wait again')
    s.buffs[43] = true
    hear(s, p, 5)
    s.buffs[43] = nil
    same(magic.upkeep(s, p), nil, 'until Refresh came after all')
    s, p = party('RDM', 'BRD')
    s.buffs[187] = true
    local said = hear(s, p, 70)
    same(#said, 1, 'lines') same(said[1], BALLAD .. PLEASE, 'Refresh would do nothing')
    s, p = party('WAR')
    same((magic.upkeep(s, p) or {}).name, 'Sublimation', 'no Red Mage')
    s, p = party('RDM')
    p.magic.buffs.ask = false
    same((magic.upkeep(s, p) or {}).name, 'Sublimation', 'switched off')
end)

-- The same party, with you as a fighter who has nothing on.
local function fighter(job, ...)
    local s, p = party(...)
    s.members[1].job, s.buffs = job, {}
    return s, p
end
local function word(name) for _, x in ipairs(asking.THINGS) do if x.name == name then return x.word end end end

test('asking: a Warrior asks for what helps its hits, and not for MP', function()
    local s, p = fighter('WAR', 'RDM', 'BRD', 'COR', 'GEO', 'WHM')
    local all = {}
    for i, n in ipairs({'Haste', 'Songs', 'Rolls', 'Geomancy', 'Boost-STR', 'Protect', 'Shell'}) do all[i] = word(n) end
    same(hear(s, p, 70)[1], table.concat(all, ' + ') .. PLEASE, 'all of them')
    s, p = fighter('WAR', 'BRD', 'COR')
    s.buffs = {[196] = true, [312] = true}
    same(hear(s, p, 70)[1], word('Songs') .. ' + ' .. word('Rolls') .. PLEASE, "Ballad and Healer's Roll are no use")
    s.buffs = {[214] = true, [321] = true}
    same(#hear(s, p, 200), 0, 'March and Samurai Roll are')
    s, p = fighter('WAR', 'WHM')
    s.buffs = {[40] = true, [41] = true, [119] = true}
    same(hear(s, p, 70)[1], HASTE .. PLEASE, 'Haste from a White Mage when there is no Red Mage')
    s, p = fighter('DRK', 'BRD')
    same(hear(s, p, 70)[1], BALLAD .. ' + ' .. word('Songs') .. PLEASE, 'a Dark Knight uses MP too')
    s, p = fighter('WHM', 'COR', 'GEO')
    same(#hear(s, p, 200), 0, 'a mage does not ask for them')
end)

test('asking: songs and rolls three times at most, until you have had them', function()
    local s, p = fighter('WAR', 'COR')
    same(#hear(s, p, 600), asking.TIMES, 'times')
    s.buffs[317] = true
    same(#hear(s, p, 10), 0, 'you have one')
    s.buffs[317] = nil
    same(#hear(s, p, 600), asking.TIMES, 'and it wore off')
end)

test('asking: the command, and the line in party chat', function()
    become('WHM', 'SCH')
    game.party.p1 = nil
    local friend = add_friend('p1', BUDDY, 'Buddy')
    friend.mob.is_npc = false
    fire('incoming chunk', 0x0DD, bytes(0xDD, 4) .. bytes(BUDDY, 4) .. ('\0'):rep(0x22 - 8) .. bytes(5, 1), '', false) -- 5 is RDM
    game.player.buffs = {}
    ap('on')
    ap('helper off')
    local mob = add_mob({id = 5000, name = 'Test Crab'})
    fight(mob)
    local function asked()
        local n = 0
        for _, l in ipairs(typed) do if l == '/p ' .. REFRESH .. ' + ' .. HASTE .. PLEASE then n = n + 1 end end
        return n
    end
    play(70)
    same(asked(), 0, 'off until you switch it on')
    ap('buff ask on')
    check(said('Asking in party chat'), 'it says so')
    play(30)
    same(asked(), 1, 'in party chat')
    ap('buff ask off')
end)
