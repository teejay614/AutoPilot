-- Sortie, Sector C: a Cachaemic enemy has to be magic burst before it dies, 3 for one chest and 3 more for another.
-- This remembers who was burst on, and says what Auto has to leave until then. It only decides: lib/brain.lua asks look(),
-- lib/landed.lua tells it what happens, and the box in the game shows line(). See design/2027-01-01-sortie-burst-first.md.
local overkill = require('lib/overkill')
local sortie = {MOST = 6}

local WHO = '^Cachaemic '
local ROOM = 2    -- a weaponskill could kill when this many times its damage is what the enemy has left: the skillchain hurts too
local NEAR = 20   -- yalms: an area weaponskill could hit one this close
-- What does damage by itself. Jumps are found by their name.
local ABILITIES = {['Mijin Gakure'] = true, ['Chi Blast'] = true, ['Eagle Eye Shot'] = true, ['Shield Bash'] = true, ['Weapon Bash'] = true,
    Swipe = true, Lunge = true, Tomahawk = true}
local DEBUFFS = {'^Dia', '^Bio', '^Poison', '^Foe Requiem', 'helix', '^Burn$', '^Frost$', '^Choke$', '^Rasp$', '^Shock$', '^Drown$'}

local given
local burst, let, count = {}, {}, 0 -- burst[id] = somebody burst on it. let[id] = you said it may die

function sortie.setup(g) given = g end
function sortie.clear() burst, let, count = {}, {}, 0 end
function sortie.died(id) burst[id], let[id] = nil, nil end -- the next one to appear can have the same number

local function one_of_them(m) return m ~= nil and given ~= nil and given.on() and type(m.name) == 'string' and m.name:find(WHO) ~= nil end

-- Whether this enemy still needs its burst before it may die.
function sortie.needs(m) return one_of_them(m) and count < sortie.MOST and not burst[m.id] and not let[m.id] end

-- Every action in battle, by anyone. who(id) says who somebody is. Only spells count: a blood pact doesn't.
function sortie.seen(a, who)
    if a.category ~= 4 or not given or not given.on() then return end
    for _, t in ipairs(a.targets or {}) do
        for _, hit in ipairs(t.actions or {}) do
            local message = given.messages[hit.message]
            if message and message.en:find('Magic Burst', 1, true) then
                local m = who(t.id)
                if m and sortie.needs({id = t.id, name = m.name}) then burst[t.id], count = true, count + 1 end
            end
        end
    end
end

function sortie.hurts(ability) return ABILITIES[ability] or ability:find('Jump', 1, true) ~= nil and ability ~= 'Super Jump' end
function sortie.harmless(spell)
    for _, name in ipairs(DEBUFFS) do if spell:find(name) then return false end end
    return true
end

-- Whether an area weaponskill could hit one that needs its burst.
function sortie.close(s)
    if sortie.needs(s.target) then return true end
    for _, m in ipairs(s.enemies or {}) do if sortie.needs(m) and m.distance <= NEAR * NEAR then return true end end -- the game gives it squared
    return false
end

-- What has to wait for your target, or nil when nothing does. ws: the weaponskill that is next.
-- why = weaponskills wait, and the reason. low = other damage waits too. turn = turn away from it.
function sortie.look(s, ws)
    local t = s.target
    if not s.engaged or not sortie.needs(t) then return end
    local out = {low = t.hpp < given.settings.sortie_low, turn = t.hpp < given.settings.sortie_turn}
    local c = s.chain
    if out.turn then out.why = 'turned away'
    elseif c and c.made and s.now < c.burst_until then out.why = 'time to burst'
    elseif ws then
        local left, does = overkill.left(t.id), overkill.does(ws, t.name)
        if left and does then out.why = does * ROOM >= left and ws .. ' could kill it' or nil
        elseif out.low then out.why = 'low on HP' end
    end
    return out
end

-- The box, as its word, the count and the reason: nil when your target isn't one of them. held: why weaponskills wait, if they do.
function sortie.line(target, held)
    if not one_of_them(target) then return end
    local word = not sortie.needs(target) and 'OK TO KILL' or held and 'HOLDING' or 'BURST FIRST'
    return word, ('%d of %d'):format(count, sortie.MOST), word == 'HOLDING' and held or nil
end

-- //ap sortie. target: who you have targeted.
function sortie.command(word, target, say, save)
    if word == 'kill' then
        if not sortie.needs(target) then return say('Your target does not need a burst') end
        let[target.id] = true
        return say(target.name .. ' may die now')
    elseif word == 'reset' then
        sortie.clear()
        return say('The bursts are counted from 0 again')
    elseif word and word ~= 'on' and word ~= 'off' then return say('Use //ap sortie on, off, kill or reset') end
    if word == 'on' or word == 'off' then given.settings.sortie = word == 'on' save()
    elseif not word then given.settings.sortie = not given.settings.sortie save() end
    say('Sortie, burst first ' .. (given.settings.sortie and 'ON: Auto leaves Cachaemic enemies alive until somebody magic bursts on them' or 'OFF'))
end

return sortie
