-- Healing as a White Mage: who gets which spell, and when it has to wait.
start_addon()
local magic = require('lib/magic')
local v = game.player.vitals
local buddy, pal, mob
local CURES = {'Cure', 'Cure II', 'Cure III', 'Cure IV', 'Cure V', 'Cure VI', 'Curaga', 'Curaga II', 'Curaga III', 'Curaga IV'}
local OTHERS = {'Paralyna', 'Cursna', 'Silena', 'Erase', 'Poisona', 'Raise', 'Raise III', 'Arise', 'Haste', 'Protect V', 'Shell V', 'Protectra V', 'Shellra V', 'Regen IV'}

-- What the game says your party has on them, packet 0x076. effects = {[character id] = {buff numbers}}
local function party_effects(effects)
    local out = string.char(0x76, 0, 0, 0)
    for id, buffs in pairs(effects) do
        local masks, low = {0, 0, 0, 0, 0, 0, 0, 0}, {}
        for i = 1, 32 do
            local b, at = buffs[i] or 255, math.floor((i - 1) / 4) + 1
            low[i] = string.char(b % 256)
            masks[at] = masks[at] + math.floor(b / 256) * 4 ^ ((i - 1) % 4)
        end
        for i, m in ipairs(masks) do masks[i] = string.char(m) end
        out = out .. bytes(id, 4) .. bytes(id, 4) .. table.concat(masks) .. table.concat(low)
    end
    fire('incoming chunk', 0x076, out .. ('\0'):rep(0xF4 - #out), '', false)
end

local function begin()
    become('WHM', 'NIN')
    game.party.p1, game.party.p2 = nil, nil
    buddy, pal = add_friend('p1', BUDDY, 'Buddy'), add_friend('p2', PAL, 'Pal')
    mob = add_mob({id = 5000, name = 'Test Crab'})
    v.mp, v.mpp = 1000, 100
    health(nil, 100)
    knows(CURES)
    knows(OTHERS)
    party_effects({[BUDDY] = {}, [PAL] = {}})
    ap('on')
    for _, x in ipairs({'cure', 'status', 'raise', 'buff', 'helper'}) do ap(x .. ' off') end
    play(6)
    clear()
end

test('nobody is hurt, so it does nothing', function()
    begin()
    ap('cure on')
    ap('status on')
    ap('raise on')
    same(wait_for('.', 4), nil, 'typed')
end)

test('it cures whoever is hurt', function()
    begin()
    ap('cure on')
    health(buddy, 40)
    local line = check(wait_for('.', 2), 'it does nothing')
    check(line:match('^/ma "Cure [IV]+" <p1>$'), 'it typed ' .. line)
end)

test('it waits for the spell to finish before the next one', function()
    begin()
    ap('cure on')
    health(buddy, 40)
    health(pal, 45)
    local spell = check(wait_for('<p1>', 2), 'no cure'):match('"(.-)"')
    begin_cast(ME, spell, BUDDY)
    same(wait_for('^/ma', 1.5), nil, 'another spell while casting')
    health(buddy, 100)
    end_cast(ME, spell, BUDDY, 7, 600)
    check(check(wait_for('^/ma', 5), 'nobody else gets a cure'):find('<p2>'), 'somebody who is not hurt gets it')
end)

test('worst first', function()
    begin()
    ap('cure on')
    health(buddy, 60)
    health(pal, 20)
    check(check(wait_for('^/ma', 2), 'no cure'):find('<p2>'), 'the other one went first')
end)

test('in danger goes before the people you put first', function()
    begin()
    ap('cure on')
    ap('cure first Buddy')
    health(buddy, 50)
    health(pal, 45)
    check(check(wait_for('^/ma', 2), 'no cure'):find('<p1>'), 'Buddy does not go first')
    begin()
    ap('cure on')
    health(buddy, 50)
    health(pal, 30)
    check(check(wait_for('^/ma', 2), 'no cure'):find('<p2>'), 'the one in danger has to wait')
    ap('cure first none')
end)

test('yourself too', function()
    begin()
    ap('cure on')
    health(nil, 30)
    check(wait_for('^/ma "Cure.*<me>$', 2), 'no cure for yourself')
end)

test('three hurt and close together get a Curaga', function()
    begin()
    ap('cure on')
    ap('cure group on')
    health(nil, 55)
    health(buddy, 55)
    health(pal, 55)
    check(wait_for('^/ma "Curaga', 3), 'no Curaga')
end)

-- Three in danger, one of them nearly dead, as in the wipe to Zerde on 27 December 2026.
local function collapse(order)
    begin()
    ap('cure on')
    ap('cure group on')
    ap('order ' .. order)
    health(nil, 30)
    health(buddy, 3)
    health(pal, 25)
end

test('three in danger get a Curaga, even with one nearly dead and cures set to go first', function()
    for _, order in ipairs({'curaga cures', 'cures curaga'}) do
        collapse(order)
        local line = check(wait_for('^/ma', 3), 'it does nothing with ' .. order)
        check(line:find('"Curaga'), 'with ' .. order .. ' it typed ' .. line)
    end
end)

test('but a cure for the worst one when only two are in danger, Curaga is off, or only a weak one is there', function()
    collapse('cures curaga')
    health(nil, 60)
    check(check(wait_for('^/ma', 3), 'nothing with two in danger'):match('"Cure .*<p1>'), 'two in danger')
    collapse('cures curaga')
    ap('cure group off')
    check(check(wait_for('^/ma', 3), 'nothing with Curaga off'):match('"Cure .*<p1>'), 'Curaga off')
    ap('cure group on')
    collapse('cures curaga')
    for _, name in ipairs({'curaga ii', 'curaga iii', 'curaga iv'}) do ap('cure use ' .. name .. ' off') end
    check(check(wait_for('^/ma', 3), 'nothing with a weak Curaga'):match('"Cure .*<p1>'), 'only Curaga I')
    for _, name in ipairs({'curaga ii', 'curaga iii', 'curaga iv'}) do ap('cure use ' .. name .. ' on') end
    ap('order curaga cures')
end)

test('no cures when off, silenced, without MP, while you run, or too far away', function()
    begin()
    health(buddy, 40)
    same(wait_for('^/ma', 2), nil, 'with //ap cure off')
    ap('cure on')
    game.player.buffs = {6}
    play(0.2)
    clear()
    same(wait_for('^/ma', 2), nil, 'silenced')
    v.mp, v.mpp = 2, 0
    game.player.buffs = {}
    same(wait_for('^/ma', 2), nil, 'without MP')
    local me = game.mobs[ME]
    for i = 1, 20 do
        me.x = i / 2
        if i == 3 then v.mp, v.mpp = 1000, 100 end
        play(0.1)
    end
    same(did('^/ma'), nil, 'running')
    me.x, buddy.mob.distance = 0, 900
    same(wait_for('^/ma', 2), nil, '30 yalms away')
    buddy.mob.distance = 25
    check(wait_for('^/ma', 3), 'and not when all of that is over either')
end)

test('a spell the game refuses is tried again, but somebody else goes first', function()
    begin()
    ap('cure on')
    health(buddy, 40)
    health(pal, 42)
    check(wait_for('<p1>', 2), 'no cure') -- and the game says nothing
    check(wait_for('<p2>', 6), 'nobody else gets a turn')
end)

test('status effects: the right spell for each', function()
    for buff, spell in pairs({[4] = 'Paralyna', [6] = 'Silena', [15] = 'Cursna', [3] = 'Poisona', [13] = 'Erase'}) do
        begin()
        ap('status on')
        ap('status slow on')
        ap('status poison on')
        party_effects({[BUDDY] = {buff}, [PAL] = {}})
        same(wait_for('^/ma', 3), '/ma "' .. spell .. '" <p1>', 'for status ' .. buff)
    end
end)

test('a status effect above 255 is read right', function()
    begin()
    party_effects({[BUDDY] = {33, 562, 40}, [PAL] = {}})
    local on = require('lib/status').of(BUDDY, game.clock)
    same(on[562], true, '562')
    same(on[33], true, '33')
    same(on[50], nil, '50')
end)

test('it raises who is knocked out after the fight, once', function()
    begin()
    ap('raise on')
    ap('raise fight off')
    health(buddy, 0)
    fight(mob)
    same(wait_for('^/ma', 3), nil, 'in the fight')
    stop_fighting()
    mob.status, mob.claim_id = 0, 0
    local line = check(wait_for('^/ma', 4), 'no raise')
    check(line:find('[Rr]aise') or line:find('Arise'), 'it typed ' .. line)
    check(line:find('<p1>'), 'it typed ' .. line)
    local spell = line:match('"(.-)"')
    begin_cast(ME, spell, BUDDY)
    play(3)
    end_cast(ME, spell, BUDDY, 42)
    same(wait_for('^/ma', 20), nil, 'raising again while they accept it')
end)

test('it does not raise whom somebody else is raising', function()
    begin()
    ap('raise on')
    health(buddy, 0)
    begin_cast(PAL, 'Raise', BUDDY)
    same(wait_for('^/ma', 5), nil, 'typed')
end)

test('buffs: puts them up, and not again while they last', function()
    begin()
    ap('buff haste on')
    ap('buff on')
    same(wait_for('"Haste"', 30), '/ma "Haste" <me>', 'typed')
    begin_cast(ME, 'Haste', ME)
    play(2)
    end_cast(ME, 'Haste', ME, 230, 33)
    game.player.buffs = {33}
    same(wait_for('"Haste" <me>', 10), nil, 'Haste again')
end)

-- What the game says about one party member, packet 0x0DD: here only their main job (7 = PLD, 5 = RDM).
local function party_job(id, job)
    fire('incoming chunk', 0x0DD, string.char(0xDD, 0, 0, 0) .. bytes(id, 4) .. ('\0'):rep(0x22 - 8) .. string.char(job) .. ('\0'):rep(5) .. 'Buddy\0', '', false)
end

test('buffs: Haste is left to a Red Mage in the party for as long as they are there', function()
    begin()
    buddy.mob.is_npc = false
    party_job(BUDDY, 5)
    ap('buff haste on')
    ap('buff who haste Buddy')
    ap('buff who haste me') -- not on you, only on Buddy
    ap('buff on')
    same(wait_for('"Haste" <p1>', 90), nil, 'Haste on Buddy while a Red Mage is there')
    party_job(BUDDY, 1) -- now a Warrior
    same(wait_for('"Haste" <p1>', 30), '/ma "Haste" <p1>', 'Haste without a Red Mage')
end)

test('buffs: who keeps Haste from you: a Red Mage who is up and a player, also far away', function()
    local function cast(change)
        local function member(id, me, job) return {me = me, id = id, name = 'M' .. id, job = job, target = me and '<me>' or '<p' .. id - 1 .. '>', hpp = 100, far = 0, x = 0, y = 0, status = {}} end
        local s = {now = 5000, backoff = {}, buffs = {}, members = {member(1, true, 'WHM'), member(2, nil, 'WAR'), member(3, nil, 'RDM')}, mp = 900, mpp = 90, hpp = 100,
            have = {}, recast = {}, spells = {Haste = {cost = 40, recast = 0, time = 3}}}
        change(s.members[3], s)
        local p = {magic = {helpers = {on = false, list = {}}, buffs = {on = true, mpp = 30, list = {{name = 'Haste', on = true, level = 'normal', me = true, everyone = true, names = {}}}}}}
        magic.buff(s, p)
        s.now = 5000 + magic.LEAVE_FOR + 1
        return (magic.buff(s, p) or {}).name
    end
    same(cast(function() end), nil, 'a Red Mage')
    same(cast(function(m) m.x, m.far = 45, 45 end), nil, 'far away')
    same(cast(function(m) m.hpp = 0 end), 'Haste', 'knocked out')
    same(cast(function(m) m.job = 'BLM' end), 'Haste', 'none')
    same(cast(function(m) m.trust = true end), 'Haste', 'a trust that never casts it')
    same(cast(function(_, s) s.members[1].job = 'RDM' end), 'Haste', 'you are the Red Mage')
end)

test('buffs: buff leave off casts it anyway, and a job that does nothing better changes nothing', function()
    begin()
    party_job(BUDDY, 5)
    ap('buff haste on') -- still only on Buddy, from the test before: buff who switches a name on and off
    ap('buff leave off')
    ap('buff on')
    same(wait_for('"Haste" <p1>', 20), '/ma "Haste" <p1>', 'with leave off')
    begin()
    party_job(BUDDY, 1) -- a Warrior
    ap('buff leave on')
    ap('buff protect on')
    ap('buff who protect Buddy')
    ap('buff who protect me')
    ap('buff on')
    check(wait_for('"Protect V" <p1>', 20), 'Protect on Buddy the Warrior')
end)

test('buffs: Protectra waits until the party is close, then goes on all of them', function()
    begin()
    game.player.buffs = {}
    local json = require('lib/json')
    local mine = json.decode(select(2, browse('GET', '/profile')))
    mine.magic.buffs.on, mine.magic.buffs.gather, mine.magic.buffs.leave = true, 3, false
    mine.magic.buffs.list = json.list({{name = 'Protect', on = true, me = true, everyone = true}})
    browse('POST', '/profile', json.encode(mine))
    pal.mob.x, pal.mob.distance = 15, 225 -- in reach, but too far for Protectra
    same(wait_for('^/ma', 10), nil, 'a buff while Pal is still on the way')
    pal.mob.x, pal.mob.distance = 5, 25
    local line = check(wait_for('^/ma', 10), 'nothing once Pal is close')
    check(line:find('"Protectra V"'), 'it typed ' .. line)
end)

test('it learns how much your cures heal', function()
    local powers, seen = {}, {}
    for _ = 1, 5 do magic.learn(powers, seen, 'Cure IV', 800, 2000, 400) end
    check(powers['Cure IV'] > 700, 'it thinks Cure IV heals ' .. tostring(powers['Cure IV']))
end)

test('a Dancer heals with waltzes', function()
    become('DNC', 'WAR')
    game.abilities = ids_of('job_abilities', {'Curing Waltz', 'Curing Waltz II', 'Curing Waltz III'})
    v.tp = 2000
    ap('on')
    ap('waltz on')
    play(6)
    clear()
    health(buddy, 40)
    local line = check(wait_for('^/ja', 3), 'no waltz')
    check(line:find('"Curing Waltz.*<p1>'), 'it typed ' .. line)
    v.tp = 0
end)

-- A Dancer with a hurt friend `far` yalms away. In these tests no waltz goes on recast, so the game refuses them all.
local function far_friend(far)
    health(buddy, 100)
    health(pal, 100)
    v.tp = 2000
    play(40)
    clear()
    buddy.mob.x, buddy.mob.distance = far, far * far
    health(buddy, 40)
end
local function waltzes_typed()
    local n = 0
    for _, line in ipairs(typed) do if line:find('Waltz') then n = n + 1 end end
    return n
end

test('a waltz that does not reach someone is not spammed', function()
    far_friend(18)
    play(15)
    same(waltzes_typed(), 2, 'waltzes')
    clear()
    buddy.mob.x, buddy.mob.distance = 10, 100
    check(wait_for('Waltz.*<p1>', 3), 'no waltz after they came closer')
end)

test('when the game says they are too far, one waltz is enough, and others still get theirs', function()
    far_friend(18)
    check(wait_for('Waltz.*<p1>', 3), 'no waltz')
    fire('incoming chunk', 0x029, string.char(0x29, 0, 0, 0) .. bytes(ME, 4) .. bytes(BUDDY, 4) .. bytes(0, 12) .. bytes(78, 2) .. bytes(0, 2), '', false, false)
    clear()
    play(8)
    same(waltzes_typed(), 0, 'waltzes')
    health(pal, 50)
    check(wait_for('Waltz.*<p2>', 3), 'the other one gets no waltz')
    buddy.mob.x, buddy.mob.distance = 5, 25
    health(buddy, 100)
    health(pal, 100)
    v.tp = 0
end)

test('it remembers which spells you can cast, and still notices a new one', function()
    begin()
    local real, asked_for = game.spells, 0
    local cure = id_of('spells', 'Cure')
    game.spells = setmetatable({}, {__index = function(_, id)
        if id == cure then asked_for = asked_for + 1 end
        return real[id]
    end})
    play(5) -- about 45 looks around
    check(asked_for > 0 and asked_for <= 10, 'it worked it out ' .. asked_for .. ' times')
    local haste = id_of('spells', 'Haste')
    real[haste] = nil
    play(2)
    check(not magic.castable_now.list.Haste, 'a spell you do not have')
    real[haste] = true
    play(1.5)
    check(magic.castable_now.list.Haste, 'a spell you just learned')
    game.spells = real
end)

test('Addendum counts at once', function()
    become('SCH', 'BLM')
    game.spells = {[id_of('spells', 'Paralyna')] = true}
    play(1.5)
    check(not magic.castable_now.list.Paralyna, 'Paralyna without Addendum: White')
    game.player.buffs = {401}
    play(0.2)
    check(magic.castable_now.list.Paralyna, 'Paralyna with Addendum: White')
    game.player.buffs = {}
    play(0.2)
    check(not magic.castable_now.list.Paralyna, 'Paralyna when it is gone')
end)

test('buffs go up in town too, so you can buff before you head out', function()
    game.zone = id_of('zones', 'Lower Jeuno') -- first, so the party is in town with you
    begin()
    ap('buff haste on')
    ap('buff on')
    check(wait_for('^/ma "', 30), 'a buff in town') -- Haste, or Protect if the tests before left that on
    game.zone = 291
end)

-- A Red Mage keeps Refresh up on themself. Sublimation (187 storing, 188 full) and Refresh (43) don't go together.
local function red_mage(buffs, mpp)
    local me = {me = true, id = ME, name = 'Me', target = '<me>', hpp = 100, far = 0, x = 0, y = 0, status = buffs}
    local s = {now = 100, backoff = {}, buffs = buffs, members = {me}, mp = 300, mpp = mpp, hpp = 100, fighting = true,
        have = {Sublimation = true}, recast = {}, charges = 0, stored = 0,
        spells = {['Refresh III'] = {cost = 60, recast = 0, time = 3}}}
    local p = {magic = {helpers = {on = true, list = {'Sublimation'}},
        buffs = {on = true, mpp = 30, list = {{name = 'Refresh', on = true, me = true, names = {}}}}}}
    return s, p
end

test('Refresh: a Red Mage refreshes themself instead of starting Sublimation', function()
    local s, p = red_mage({}, 60)
    same(magic.upkeep(s, p), nil, 'Sublimation started')
    same((magic.buff(s, p)).name, 'Refresh III', 'cast')
    p.magic.buffs.list[1].on = false
    same((magic.upkeep(s, p)).name, 'Sublimation', 'without Refresh it still stores MP')
end)

test('Refresh: low MP is no reason to wait with Refresh on yourself', function()
    local s, p = red_mage({}, 10)
    local a, why = magic.buff(s, p)
    check(a and a.name == 'Refresh III', 'it said ' .. tostring(why))
end)

test('Refresh: a full Sublimation is used up so Refresh can go back on', function()
    local s, p = red_mage({[188] = true}, 80)
    same(magic.buff(s, p), nil, 'Refresh over a full Sublimation')
    local a, text = magic.upkeep(s, p)
    same(a and a.name, 'Sublimation', 'used')
    same(text, 'Using Sublimation for MP', 'said')
end)

test('status effects: the low ones are the same as in Silmaril, also in a profile saved before they were split', function()
    local profiles = require('lib/profile')
    local at = {}
    for _, x in ipairs(profiles.magic({removal = {list = {{name = 'Dia, Bio and other damage', level = 'normal'}}}}).removal.list) do at[x.name] = x.level end
    for _, name in ipairs({'Flash', 'Burn, Frost and the like', 'Requiem', 'Nocturne', 'Lowered stats'}) do same(at[name], 'low', name) end
    for _, name in ipairs({'Dia, Bio and other damage', 'Bind and Weight', 'Max MP and TP Down'}) do same(at[name], 'normal', name) end
end)

test('status effects: Dia before Burn, and Burn waits when low is off', function()
    begin()
    party_effects({[BUDDY] = {128}, [PAL] = {134}}) -- Burn on Buddy, Dia on Pal
    ap('status on')
    same(wait_for('^/ma', 3), '/ma "Erase" <p2>', 'first')
    begin()
    party_effects({[BUDDY] = {128}, [PAL] = {}})
    ap('status low off')
    ap('status on')
    local line = wait_for('^/ma', 3)
    ap('status low on')
    same(line, nil, 'with low off')
    same(wait_for('^/ma', 3), '/ma "Erase" <p1>', 'with low on')
end)

test('status effects: what an aura puts on you is left alone in a fight, as it comes straight back', function()
    local auras = require('lib/auras')
    local SLOW, PARALYSIS, DOOM, DIA = 13, 4, 15, 134
    -- What is cast on Buddy, who has all of these. silent = these came without an enemy doing something. after = seconds since then.
    local function cast(effects, silent, fighting, after)
        auras.clear()
        local on = {[33] = true}
        auras.note(BUDDY, on, 100)
        for _, b in ipairs(effects) do on[b] = true end
        if #silent < #effects then
            auras.struck(BUDDY, 110)
            auras.note(BUDDY, on, 110)
            for _, b in ipairs(silent) do on[b] = nil end
            auras.note(BUDDY, on, 111)
            for _, b in ipairs(silent) do on[b] = true end
        end
        auras.note(BUDDY, on, 120)
        local p = {magic = require('lib/profile').magic({removal = {on = true}})}
        for _, row in ipairs(p.magic.removal.list) do row.on = true end
        local spells = {}
        for _, name in ipairs({'Erase', 'Paralyna', 'Cursna'}) do spells[name] = {cost = 20, recast = 0, time = 2} end
        local s = {now = 120 + (after or 5), backoff = {}, buffs = {}, have = {}, mp = 900, mpp = 90, hpp = 100, spells = spells, fighting = fighting, members = {
            {me = true, id = ME, name = 'Tester', target = '<me>', hpp = 100, far = 0, x = 0, y = 0, status = {}},
            {id = BUDDY, name = 'Buddy', target = '<p1>', hpp = 100, far = 0, x = 0, y = 0, status = on}}}
        return (magic.remove(s, p) or {}).name
    end
    same(cast({SLOW}, {SLOW}, true), nil, 'Slow from an aura')
    same(cast({SLOW}, {SLOW}, true, 0.3), nil, 'just now, when it could still be a move')
    same(cast({PARALYSIS}, {PARALYSIS}, true), nil, 'Paralysis from an aura')
    same(cast({SLOW}, {}, true), 'Erase', 'Slow from a move')
    same(cast({SLOW, DIA}, {SLOW}, true), 'Erase', 'Dia from a spell, next to an aura')
    same(cast({SLOW}, {SLOW}, false), 'Erase', 'still there after the fight')
    same(cast({DOOM}, {DOOM}, true), 'Cursna', 'Doom is never left')
    auras.clear()
end)

test('charm: a charmed player is put to sleep, left alone while asleep, and woken once it is over', function()
    begin()
    knows({'Cure', 'Sleep', 'Repose', 'Paralyna'})
    ap('cure on')
    ap('status on')
    buddy.mob.charmed = true
    health(buddy, 30)
    party_effects({[BUDDY] = {14, 4}, [PAL] = {}})
    same(wait_for('^/ma', 3), '/ma "Repose" <p1>', 'on a charmed player')
    begin_cast(ME, 'Repose', BUDDY)
    play(3)
    end_cast(ME, 'Repose', BUDDY, 236, 2)
    same(wait_for('^/ma', 12), nil, 'while asleep')
    act(BUDDY, 1, 0, ME, {message = 1, param = 50}) -- awake again, and hits you
    check(check(wait_for('^/ma', 5), 'nothing once awake'):find('<p1>'), 'somebody else')
    play(5)
    buddy.mob.charmed = false
    party_effects({[BUDDY] = {2}, [PAL] = {}})
    check(check(wait_for('"Cure', 20), 'not woken'):find('<p1>'), 'somebody else is woken')
end)

test('charm: not when it is switched off, and a resist is tried again', function()
    begin()
    knows({'Repose'})
    ap('status on')
    ap('status charm off')
    buddy.mob.charmed = true
    party_effects({[BUDDY] = {17}, [PAL] = {}})
    same(wait_for('^/ma', 4), nil, 'with charm off')
    ap('status charm on')
    same(wait_for('^/ma', 3), '/ma "Repose" <p1>', 'with charm on')
    begin_cast(ME, 'Repose', BUDDY)
    play(2.5)
    end_cast(ME, 'Repose', BUDDY, 85, 2)
    same(wait_for('^/ma', 8), '/ma "Repose" <p1>', 'after a resist')
    buddy.mob.charmed = false
end)

-- A Scholar's Accession: which buffs get the stratagems first. 366 is Accession, 358 Light Arts, 42 Regen, 37 Stoneskin.
local function scholar(order, charges)
    local function member(id, me) return {me = me, id = id, name = 'M' .. id, target = me and '<me>' or '<p1>', hpp = 100, far = 0, x = 0, y = 0, status = {}} end
    local s = {now = 100, backoff = {}, buffs = {[358] = true}, members = {member(1, true), member(2)}, mp = 900, mpp = 90, hpp = 100, fighting = true,
        have = {Accession = true}, recast = {}, charges = charges, powers = {},
        spells = {['Regen IV'] = {cost = 80, recast = 0, time = 2}, Stoneskin = {cost = 30, recast = 0, time = 5}}}
    local p = {magic = {helpers = {on = true, list = {'Accession'}}, buffs = {on = true, mpp = 30, accession = order, list = {
        {name = 'Stoneskin', on = true, accession = true, level = 'normal'},
        {name = 'Regen', on = true, accession = true, level = 'normal', me = true, everyone = true, names = {}}}}}}
    return s, p
end

test('Accession: the first on your list gets the stratagem', function()
    local s, p = scholar({'Regen', 'Stoneskin'}, 2)
    local a = magic.buff(s, p)
    same(a.name, 'Regen IV', 'cast') same(a.spread, true, 'spread')
    s, p = scholar({'Stoneskin', 'Regen'}, 2)
    a = magic.buff(s, p)
    same(a.name, 'Stoneskin', 'cast') same(a.spread, true, 'spread')
end)

test('Accession: one lower on the list goes without while a higher one is needed, even from an earlier step', function()
    local s, p = scholar({'Regen', 'Stoneskin'}, 2)
    p.magic.buffs.list[2].level = 'low'
    local a = magic.buff(s, p)
    same(a.name, 'Stoneskin', 'cast') same(a.spread, nil, 'spread while Regen needs it')
    for _, m in ipairs(s.members) do m.status[42] = true end
    a = magic.buff(s, p)
    same(a.name, 'Stoneskin', 'cast') same(a.spread, true, 'spread once Regen is up')
end)

test('Accession: the last stratagem is kept when you ask for that', function()
    local s, p = scholar({'Regen', 'Stoneskin'}, 1)
    same(magic.buff(s, p).spread, true, 'the last one, without it')
    p.magic.buffs.accession_keep = true
    same(magic.buff(s, p).spread, nil, 'the last one')
    s.charges = 2
    same(magic.buff(s, p).spread, true, 'with two')
end)

test('Accession: a buff for the party waits for a stratagem, and does not go round one at a time', function()
    local s, p = scholar({'Regen'}, 0)
    p.magic.buffs.list = {p.magic.buffs.list[2]}
    local a, why = magic.buff(s, p)
    same(a, nil, 'cast without a stratagem') same(why, 'Waiting for a stratagem to spread Regen IV', 'why')
    s.now, s.charges = 180, 1
    same(magic.buff(s, p).spread, true, 'spread once one is back')
    s.charges, p.magic.buffs.accession_keep = 1, true
    same(magic.buff(s, p), nil, 'the kept one does not count')
    s.members[2].status[42] = true
    same(magic.buff(s, p).name, 'Regen IV', 'only you need it')
end)

test('Accession: it only waits when a stratagem can come, and not for ever', function()
    local function lone(charges)
        local s, p = scholar({'Regen'}, charges)
        p.magic.buffs.list = {p.magic.buffs.list[2]}
        return s, p
    end
    local s, p = lone(0)
    s.buffs = {}
    same(magic.buff(s, p).name, 'Regen IV', 'without Light Arts')
    s, p = lone(0)
    p.magic.helpers.list = {}
    same(magic.buff(s, p).name, 'Regen IV', 'with Accession switched off')
    s, p = lone(0)
    s.mp = 100
    same(magic.buff(s, p).name, 'Regen IV', 'without the MP to spread it')
    s, p = lone(0)
    s.now = 1000
    same(magic.buff(s, p), nil, 'waits')
    for t = 1010, 1000 + magic.SPREAD_WAIT - 10, 10 do s.now = t same(magic.buff(s, p), nil, 'still waits') end
    s.now = 1000 + magic.SPREAD_WAIT
    local a = magic.buff(s, p)
    same(a.name, 'Regen IV', 'goes ahead') same(a.spread, nil, 'on one person')
end)

test('Accession: buffs you only cast on yourself, and the other buffs, do not wait', function()
    local s, p = scholar({'Regen', 'Stoneskin'}, 0)
    p.magic.buffs.list = {p.magic.buffs.list[2], p.magic.buffs.list[1]}
    local a = magic.buff(s, p)
    same(a.name, 'Stoneskin', 'goes on while Regen waits') same(a.spread, nil, 'on you')
end)

-- Three players: M2 is close to you and M3 is not, unless you say how far. Only Regen is kept up, and calling them in is on.
local clock = 10000 -- it remembers its last line, so each test starts much later
local function spread_out(far)
    local s, p = scholar({'Regen'}, 2)
    clock = clock + 1000
    s.now, p.magic.buffs.accession_gather, p.magic.buffs.list = clock, true, {p.magic.buffs.list[2]}
    s.members[3] = {id = 3, name = 'M3', target = '<p2>', hpp = 100, far = far or 15, x = far or 15, y = 0, status = {}}
    return s, p, s.members[3]
end
local GATHER = string.char(0xFD, 2, 2, 0x13, 0x07, 0xFD) .. ' ' .. string.char(0xFD, 2, 2, 0x1F, 0xAE, 0xFD) -- "Gather together." and "Accession"

test('Accession: calls the party in once, waits a few seconds, and then spreads it anyway', function()
    local s, p = spread_out()
    local a, why = magic.buff(s, p)
    same(a, nil, 'cast at once') same(why, 'Calling your party in to spread Regen IV', 'why')
    same(magic.call_line(), GATHER, 'the line') same(magic.call_line(), nil, 'the line again')
    s.now = clock + magic.CALL_WAIT - 1
    same(magic.buff(s, p), nil, 'still waits')
    s.now = clock + magic.CALL_WAIT
    same(magic.buff(s, p).spread, true, 'nobody came')
    s.now = clock + magic.CALL_GAP - 1
    same(magic.buff(s, p).spread, true, 'within the minute') same(magic.call_line(), nil, 'a second line within the minute')
    s.now = clock + magic.CALL_GAP
    same(magic.buff(s, p), nil, 'a minute later') same(magic.call_line(), GATHER, 'a minute later')
end)

test('Accession: as soon as they are close, it goes', function()
    local s, p, m = spread_out()
    magic.buff(s, p) magic.call_line()
    s.members[2].x, s.members[2].far, s.now = 11, 11, clock + 1
    same(magic.buff(s, p), nil, 'the close one steps away meanwhile')
    s.members[2].x, s.members[2].far, m.x, m.far = 0, 0, 5, 5
    same(magic.buff(s, p).spread, true, 'all close')
end)

test('Accession: nobody is called when there is no need or no use', function()
    local function quiet(what, change, far, busy)
        local s, p, m = spread_out(far)
        if change then change(s, p, m) end
        local a = magic.buff(s, p, nil, nil, busy)
        same(magic.call_line(), nil, what)
        return a
    end
    same(quiet('switched off', function(_, p) p.magic.buffs.accession_gather = false end).spread, true, 'switched off')
    same(quiet('all close', nil, 10).spread, true, 'all close')
    same(quiet('it is a trust', function(_, _, m) m.trust = true end).spread, true, 'a trust')
    same(quiet('another party', function(_, _, m) m.ally = true end).spread, true, 'another party')
    same(quiet('they have it', function(_, _, m) m.status[42] = true end).spread, true, 'they have it')
    same(quiet('knocked out', function(_, _, m) m.hpp = 0 end).spread, true, 'knocked out')
    same(quiet('much too far to come', nil, 45).spread, true, 'much too far to come')
    same(quiet('Accession is on already', function(s) s.buffs[366] = true end).spread, true, 'Accession is on already')
    same(quiet('you are running', nil, nil, true).name, 'Regen IV', 'you are running')
    same(quiet('no stratagem', function(s) s.charges, s.recast.Accession = 0, 60 end), nil, 'no stratagem')
    same(quiet('the last stratagem is kept', function(s, p) s.charges, p.magic.buffs.accession_keep = 1, true end), nil, 'the last stratagem is kept')
    same(quiet('not ticked for Accession', function(_, p) p.magic.buffs.list[1].accession = nil end).spread, nil, 'not ticked')
end)

test('Accession: other buffs go on while it waits for the party', function()
    local s, p = spread_out()
    p.magic.buffs.list[2] = {name = 'Stoneskin', on = true, level = 'normal'}
    same(magic.buff(s, p).name, 'Stoneskin', 'cast meanwhile')
    same(magic.call_line(), GATHER, 'the line')
end)

test('Accession: cures and removals that spread never call anybody', function()
    local s, p = spread_out()
    p.magic.buffs.list = {}
    p.magic.cures = {on = true, hpp = 75, danger = 40, over = 30, group = true, group_hpp = 80, group_count = 2, group_over = 200, ally_hpp = 75, first = {}, first_hpp = 85, skip = {}}
    p.magic.who = {me = true, players = true, trusts = true, alliance = true}
    s.spells = {['Cure IV'] = {cost = 88, recast = 0, time = 2}}
    for _, m in ipairs(s.members) do m.hpp, m.missing = 50, 700 end
    local a = magic.curaga(s, p) or magic.cure(s, p)
    same(a.name, 'Cure IV', 'cure') same(magic.call_line(), nil, 'for a cure')
end)

test('Accession: the command, the line in party chat, and then Accession', function()
    begin()
    become('WHM', 'SCH')
    party_effects({[BUDDY] = {}, [PAL] = {}})
    game.player.buffs = {358}
    game.abilities = ids_of('job_abilities', {'Light Arts', 'Accession'})
    knows({'Regen'})
    pal.mob.x, pal.mob.distance = 15, 225
    for _, x in ipairs({'on', 'cure off', 'status off', 'raise off', 'helper on', 'helper accession on', 'buff off', 'buff regen on', 'buff fight regen off', 'buff accession regen on'}) do ap(x) end
    ap('buff accession gather on')
    check(said('"Gather together. Accession" in party chat'), 'it says so')
    clear()
    ap('buff on')
    same(wait_for('^/', 5), '/p ' .. GATHER, 'first')
    same(wait_for('^/', magic.CALL_WAIT - 2), nil, 'while they come')
    same(wait_for('^/', 5), '/ja "Accession" <me>', 'then')
    for _, x in ipairs({'buff off', 'buff accession gather off', 'buff accession regen off', 'buff fight regen on', 'buff regen off', 'helper accession off', 'helper off'}) do ap(x) end
    game.player.buffs = {}
end)

test('Accession: the order is saved, only holds what is ticked, and new ones go last', function()
    local tidy = require('lib/profile').magic
    local function buffs(order) return tidy({buffs = {accession = order, accession_keep = true, accession_gather = true, list = {
        {name = 'Haste', on = true, accession = true}, {name = 'Blink', on = true, accession = true}, {name = 'Regen', on = true, accession = true}, {name = 'Protect', on = true}}}}).buffs end
    local b = buffs({'Regen', 'Protect', 'Regen', 'Nonsense', 5})
    same(table.concat(b.accession, ' '), 'Regen Blink', 'order')
    same(b.accession_keep, true, 'kept') same(b.accession_gather, true, 'calling them in')
    same(tidy({}).buffs.accession_gather, false, 'off until you switch it on')
    begin()
    ap('buff accession blink on')
    ap('buff accession first regen')
    check(said('Accession, first to last: Regen > Blink'), 'it does not show the order')
    ap('buff accession keep on')
    check(said('last stratagem is kept'), 'keep')
    ap('buff accession keep off')
    ap('buff accession blink off')
    ap('buff accession regen off')
    ap('buff accession list')
    check(said('nothing picked yet'), 'list')
end)

-- A Dancer with Healing Waltz, and Buddy with these status effects
local function dancer(effects, abilities, aura)
    begin()
    become('DNC', 'WAR')
    game.abilities = ids_of('job_abilities', abilities or {'Healing Waltz'})
    game.ability_recasts, game.player.buffs = {}, {}
    v.tp = 1000
    ap('on')
    ap('waltz off')
    ap('status on')
    ap('status slow on')
    play(6)
    if not aura then require('lib/auras').struck(BUDDY, game.clock) end -- an enemy's move did it. Out of nowhere, it would be an aura
    party_effects({[BUDDY] = effects, [PAL] = {}})
    clear()
end
local HEALING = require('resources').job_abilities[id_of('job_abilities', 'Healing Waltz')].recast_id

test('Healing Waltz: a Dancer takes off what it can, and leaves what it can not', function()
    for _, buff in ipairs({3, 4, 5, 6, 8, 9, 13, 31}) do
        dancer({buff})
        same(wait_for('^/ja', 3), '/ja "Healing Waltz" <p1>', 'for status ' .. buff)
    end
    for _, buff in ipairs({15, 7, 194, 192, 186}) do -- doom, petrification, songs, helix
        dancer({buff})
        same(wait_for('^/ja', 4), nil, 'for status ' .. buff)
    end
end)

test('Healing Waltz: not with too little TP, in Saber Dance, or when you switch it off', function()
    dancer({4})
    v.tp = 199
    clear()
    same(wait_for('^/ja', 4), nil, 'at 199 TP')
    v.tp = 200
    game.player.buffs = {410}
    same(wait_for('^/ja', 4), nil, 'in Saber Dance')
    game.player.buffs = {}
    ap('status waltz off')
    same(wait_for('^/ja', 4), nil, 'switched off')
    ap('status waltz on')
    same(wait_for('^/ja', 4), '/ja "Healing Waltz" <p1>', 'on again')
    dancer({4})
    ap('status paralysis off')
    same(wait_for('^/ja', 4), nil, 'an effect you leave alone')
    ap('status paralysis on')
end)

test('Healing Waltz: one that takes nothing off waits longer before each new try', function()
    dancer({4})
    v.tp = 3000
    local times = {}
    for _ = 1, 3 do
        game.ability_recasts = {}
        check(wait_for('Healing Waltz', 60), 'no more tries')
        times[#times + 1] = game.clock
        game.ability_recasts[HEALING] = 8
        play(1.5)
    end
    check(times[3] - times[2] > times[2] - times[1] + 5, ('waits: %.0f, then %.0f'):format(times[2] - times[1], times[3] - times[2]))
    -- something else came off: it helped, so the next one goes at once
    dancer({4, 3})
    v.tp = 3000
    check(wait_for('Healing Waltz', 4), 'no waltz')
    game.ability_recasts[HEALING] = 8
    play(1.5)
    party_effects({[BUDDY] = {4}, [PAL] = {}})
    game.ability_recasts = {}
    clear()
    check(wait_for('Healing Waltz', 5), 'it waits though the first one helped')
end)

test('Healing Waltz: with a spell for it, the spell goes', function()
    begin()
    game.abilities = ids_of('job_abilities', {'Healing Waltz'})
    v.tp = 1000
    ap('status on')
    party_effects({[BUDDY] = {4}, [PAL] = {}})
    clear()
    same(wait_for('^/%a+ "[HP]', 4), '/ma "Paralyna" <p1>', 'typed')
end)

test('Healing Waltz: one from an aura is left alone, as it comes straight back', function()
    dancer({3}, nil, true)
    play(1.5) -- it takes a moment to tell
    game.ability_recasts = {}
    clear()
    same(wait_for('Healing Waltz', 6), nil, 'for an aura')
    require('lib/auras').struck(BUDDY, game.clock)
    party_effects({[BUDDY] = {3, 4}, [PAL] = {}})
    check(wait_for('Healing Waltz', 6), 'something else they have is not taken off')
end)

test('Healing Waltz: refused on yourself, it waits and does not go round your effects', function()
    dancer({})
    game.player.buffs = {3, 4, 5, 13}
    game.ability_recasts = {}
    clear()
    local n = 0
    for _ = 1, 60 do
        play(.5)
        for _, line in ipairs(typed) do if line:find('Healing Waltz') then n = n + 1 end end
        clear()
    end
    check(n >= 1 and n <= 8, n .. ' tries in 30 seconds')
    game.player.buffs = {}
end)

test('Healing Waltz: the page does not say these jobs can do nothing', function()
    dancer({})
    play(1)
    local note = select(2, browse('GET', '/state')):match('\nmagicnote\t?([^\n]*)')
    check(not note:find("can't cast"), note)
    ap('status waltz off')
    play(1)
    note = select(2, browse('GET', '/state')):match('\nmagicnote\t?([^\n]*)')
    ap('status waltz on')
    check(note:find("can't cast"), 'it does not say so with the waltz off')
end)

test('Healing Waltz: it keeps the TP for a skillchain that is open, but not when it is urgent', function()
    local function chance(buff)
        dancer({})
        wear('main', 'Tauret')
        game.weapon_skills = ids_of('weapon_skills', {'Shark Bite', 'Evisceration', "Rudra's Storm"})
        fight(mob)
        v.tp = 0
        play(1)
        end_ws(BUDDY, 'Evisceration', mob.id)
        play(3)
        require('lib/auras').struck(BUDDY, game.clock)
        party_effects({[BUDDY] = {buff}, [PAL] = {}})
        v.tp = 1100
        clear()
        local first = wait_for('^/', 6)
        stop_fighting()
        return first
    end
    check((chance(4) or ''):find('^/ws'), 'Paralysis goes before the skillchain')
    check((chance(9) or ''):find('Healing Waltz'), 'Curse waits for the skillchain')
end)

-- Barspells follow what the enemy casts. 100 is Barfire, 102 Baraero, 105 Barwater, 110 Barsilence.
local bars = require('lib/bars')
local function barmage(casts) -- casts: {spell, when, false for an enemy of somebody else, the enemy's id}, by an enemy you are fighting
    bars.clear()
    for _, c in ipairs(casts) do
        bars.seen({actor_id = c[4] or 9, category = 8, param = 24931, targets = {{id = 1, actions = {{message = 327, param = id_of('spells', c[1])}}}}}, c[2], require('resources'),
            function() return {name = 'Mob', enemy = true, watch = c[3] ~= false} end)
    end
    local s = {now = 100, backoff = {}, buffs = {}, members = {{me = true, id = 1, name = 'Me', target = '<me>', hpp = 100, far = 0, x = 0, y = 0, status = {}}}, mp = 900, mpp = 90, hpp = 100,
        fighting = true, have = {}, recast = {}, charges = 0, powers = {}, spells = {}, enemy_casts = bars.heard()}
    for _, n in ipairs({'Barfira', 'Baraera', 'Barwatera', 'Barsleepra', 'Barsilencera'}) do s.spells[n] = {cost = 12, recast = 0, time = 2} end
    local p = {magic = {helpers = {on = false, list = {}}, buffs = {on = true, mpp = 30, list = {{name = 'Barfira', on = true, level = 'low'}}}}}
    return s, p
end
local function wearing(s, id) s.buffs, s.members[1].status = {[id] = true}, {[id] = true} end

test('barspells: the one you ticked until the enemy casts, then the one against its spells', function()
    local s, p = barmage({})
    same(magic.buff(s, p).name, 'Barfira', 'nothing cast')
    s, p = barmage({{'Aeroja', 90}})
    wearing(s, 100)
    local a = magic.buff(s, p, 'low')
    same(a.name, 'Baraera', 'against Aeroja') same(a.buff, 'Baraera')
    wearing(s, 102)
    same(magic.buff(s, p), nil, 'it is on')
    p.magic.buffs.follow = false
    same(magic.buff(s, p).name, 'Barfira', 'switched off')
end)

test('barspells: two elements in turn do not make you cast all the time', function()
    local s, p = barmage({{'Waterga IV', 80}, {'Aero V', 95}})
    wearing(s, 105)
    same(magic.buff(s, p), nil, 'one Aero, and water was just now')
    s, p = barmage({{'Waterga IV', 80}, {'Aero V', 95}, {'Aeroja', 99}})
    wearing(s, 105)
    same(magic.buff(s, p).name, 'Baraera', 'two in a row')
    s, p = barmage({{'Waterga IV', 60}, {'Aero V', 95}})
    wearing(s, 105)
    same(magic.buff(s, p).name, 'Baraera', 'water is long ago')
end)

test('barspells: a dead enemy does not keep its barspell on, but still counts when nobody else cast', function()
    local s, p = barmage({{'Waterga IV', 80, true, 7}, {'Aeroja', 95, true, 8}})
    wearing(s, 105)
    same(magic.buff(s, p), nil, 'both alive, and water was just now')
    bars.died(7)
    same(magic.buff(s, p).name, 'Baraera', 'the one with water is dead')
    wearing(s, 102)
    bars.died(8)
    same(magic.buff(s, p), nil, 'both dead: keep what is on until the next one casts')
    s, p = barmage({{'Waterga IV', 90, true, 7}, {'Aeroja', 95, true, 8}})
    bars.died(8)
    same(magic.buff(s, p).name, 'Barwatera', 'the one still alive counts')
end)

test('barspells: status effects too, and only what counts', function()
    local s, p = barmage({{'Silence', 95}})
    same(magic.buff(s, p).name, 'Barfira', 'Silence says nothing about elements')
    p.magic.buffs.list[1].name = 'Barsleepra'
    same(magic.buff(s, p).name, 'Barsilencera', 'against Silence')
    s, p = barmage({{'Aeroja', 95, false}})
    same(magic.buff(s, p).name, 'Barfira', 'an enemy of somebody else')
    s, p = barmage({{'Aeroja', 95}})
    s.now = 95 + bars.FORGET + 1
    same(magic.buff(s, p).name, 'Barfira', 'long ago')
    s, p = barmage({{'Blizzard V', 95}})
    same(magic.buff(s, p).name, 'Barfira', 'you do not know Barblizzara')
    bars.clear()
end)

test('Accession: with the ability switched off Regen is still cast, on one person at a time', function()
    local s, p = scholar({'Regen'}, 0)
    p.magic.buffs.list, p.magic.helpers.list = {p.magic.buffs.list[2]}, {}
    local a = magic.buff(s, p)
    same(a.name, 'Regen IV') same(a.spread, nil, 'spread') same(a.target, '<me>')
    s.members[1].status[42] = true
    same(magic.buff(s, p).target, '<p1>', 'then the next one')
end)

test('barspells: a new one in the high step goes before a cure, unless someone is in danger', function()
    local function hurt_by_wind(step, hpp, wearing)
        begin()
        bars.clear()
        knows({'Barfira', 'Baraera'})
        game.player.buffs = wearing and {wearing} or {}
        play(3) -- it looks which spells you know every now and then
        ap('buff normal off') -- what the tests before left on
        ap('buff ' .. step .. ' barfira')
        ap('buff on')
        ap('cure on')
        fight(mob)
        health(buddy, hpp)
        begin_cast(mob.id, 'Aero V', ME)
        return wait_for('^/ma', 10) or 'nothing'
    end
    same(hurt_by_wind('high', 60), '/ma "Baraera" <me>', 'Buddy at 60%')
    check(hurt_by_wind('high', 30):find('"Cure'), 'Buddy at 30% has to wait')
    check(hurt_by_wind('high', 60, 102):find('"Cure'), 'Baraera is on already')
    check(hurt_by_wind('low', 60):find('"Cure'), 'in the low step it waits its turn')
    begin()
    bars.clear()
    game.player.buffs = {}
    ap('buff high barfira')
    ap('buff on')
    ap('cure on')
    fight(mob)
    health(buddy, 60)
    check((wait_for('^/ma', 10) or 'nothing'):find('"Cure'), 'nothing was cast, so the cure goes first')
    ap('buff normal on')
    ap('buff off')
    ap('cure off')
end)

test('barspells: heard in the game, forgotten when you zone, and the switch is saved', function()
    begin()
    knows({'Barfira', 'Baraera'})
    fight(mob)
    begin_cast(mob.id, 'Aero V', ME)
    ap('buff normal off') -- what the tests before left on
    ap('buff low barfira')
    ap('buff on')
    same(wait_for('^/ma "Bar', 10), '/ma "Baraera" <me>', 'cast')
    ap('buff normal on')
    ap('buff off')
    local other = add_mob({id = 5001, name = 'Test Bat'})
    fight(other)
    begin_cast(other.id, 'Water V', ME)
    same(bars.want(bars.heard(), 'element', os.clock(), 'Baraera'), 'Baraera', 'the crab is alive')
    fire('incoming chunk', 0x029, bytes(0, 4) .. bytes(ME, 4) .. bytes(mob.id, 4) .. bytes(0, 12) .. bytes(6, 2) .. bytes(0, 2), '', false, false) -- it died
    same(bars.want(bars.heard(), 'element', os.clock(), 'Baraera'), 'Barwatera', 'the crab died')
    fire('zone change', 1, 2)
    same(bars.want(bars.heard(), 'element', os.clock()), nil, 'after zoning')
    local tidy = require('lib/profile').magic
    same(tidy({buffs = {}}).buffs.follow, true, 'on by itself')
    same(tidy({buffs = {follow = false}}).buffs.follow, false, 'off stays off')
    ap('buff follow off')
    check(said('always get the one you ticked'), 'it does not say so')
end)

-- A White Mage with only trusts, who has both stances and the option for Misery on.
local SOLACE, MISERY = 417, 418
local function with_trusts()
    begin()
    fire('zone change', 291, 291)
    game.abilities = ids_of('job_abilities', {'Afflatus Solace', 'Afflatus Misery'})
    knows({'Cura', 'Cura II', 'Cura III'})
    buddy.mob.is_npc, pal.mob.is_npc = true, true
    for id, m in pairs(game.mobs) do if m.spawn_type == 16 and m ~= mob then game.mobs[id] = nil end end -- enemies of earlier tests
    game.player.buffs = {}
    for _, x in ipairs({'on', 'helper on', 'helper afflatus solace on', 'helper misery off', 'cura off', 'order cura curaga cures'}) do ap(x) end
    clear()
end
local function stance(buff) game.player.buffs = {buff} play(1) clear() end

test('Misery alone with trusts: only with the option on, and Solace again once a player joins', function()
    with_trusts()
    same(wait_for('Afflatus', 5), '/ja "Afflatus Solace" <me>', 'with the option off')
    stance(SOLACE)
    same(wait_for('Afflatus', 5), nil, 'with Solace on and the option off')
    ap('helper misery on')
    same(wait_for('Afflatus', 65), '/ja "Afflatus Misery" <me>', 'with the option on')
    stance(MISERY)
    same(wait_for('Afflatus', 65), nil, 'with Misery on')
    pal.mob.is_npc = false
    same(wait_for('Afflatus', 65), '/ja "Afflatus Solace" <me>', 'with a player in the party')
    game.party.p2.mob, game.party.p2.zone = nil, 100
    stance(MISERY)
    same(wait_for('Afflatus', 65), '/ja "Afflatus Solace" <me>', 'with a player in another area')
    game.party.p2 = nil
    stance(SOLACE)
    same(wait_for('Afflatus', 65), '/ja "Afflatus Misery" <me>', 'after the player left')
    add_friend('a10', 7777, 'Stranger')
    stance(MISERY)
    same(wait_for('Afflatus', 65), '/ja "Afflatus Solace" <me>', 'with a player in the alliance')
    game.party.a10 = nil
    ap('helper misery off')
end)

test('Misery alone with trusts: in a fight it only changes when the party did, and waits for the recast', function()
    with_trusts()
    stance(SOLACE)
    fight(mob)
    play(1)
    ap('helper misery on')
    clear()
    same(wait_for('Afflatus', 65), nil, 'changing in the fight')
    stop_fighting()
    mob.claim_id, mob.status = 0, 0
    local recast = require('resources').job_abilities[id_of('job_abilities', 'Afflatus Misery')].recast_id
    game.ability_recasts[recast] = 40
    same(wait_for('Afflatus', 5), nil, 'while it recharges')
    game.ability_recasts[recast] = 0
    same(wait_for('Afflatus', 65), '/ja "Afflatus Misery" <me>', 'after the fight')
    stance(MISERY)
    fight(mob)
    play(1)
    pal.mob.is_npc = false
    same(wait_for('Afflatus', 65), '/ja "Afflatus Solace" <me>', 'when a player joins in the fight')
    stop_fighting()
    mob.claim_id, mob.status = 0, 0
    ap('helper misery off')
end)

test('Misery alone with trusts: Cura for several, Cure for someone in danger, and no Cura with a player', function()
    local function several(danger)
        with_trusts()
        ap('cure on') ap('cure group off') ap('helper misery on')
        stance(MISERY)
        health(nil, 70) health(buddy, danger or 70) health(pal, 70)
    end
    several()
    local line = check(wait_for('^/ma', 5), 'nothing with several hurt')
    check(line:find('"Cura[ I]*"'), 'it typed ' .. line)
    several(15)
    line = check(wait_for('^/ma', 5), 'nothing with one in danger')
    check(line:find('"Cure .*<p1>'), 'it typed ' .. line)
    several()
    pal.mob.is_npc = false
    line = check(wait_for('^/ma', 5), 'nothing with a player there')
    check(line:find('"Cure '), 'it typed ' .. line)
    several()
    ap('helper misery off')
    line = check(wait_for('^/ma', 5), 'nothing with the option off')
    check(line:find('"Cure '), 'it typed ' .. line)
    ap('cure group on')
    game.player.buffs = {}
end)

test('the option for Misery is off to begin with, is saved, and brings Solace with it', function()
    local profiles, json = require('lib/profile'), require('lib/json')
    same(profiles.magic({}).helpers.misery, false, 'to begin with')
    begin()
    ap('helper afflatus solace off')
    ap('helper misery on')
    local h = json.decode(select(2, browse('GET', '/profile'))).magic.helpers
    same(h.misery, true, 'saved')
    check(table.concat(h.list, ' '):find('Afflatus Solace'), 'Solace is not picked')
    ap('helper misery off')
end)
