-- Asks in party chat for the buffs you go without in a fight, when a player who can give them is in your party:
-- Refresh, Haste and Ballad, and on a job that fights with its weapon Haste, songs, rolls and the others that help it.
-- It only decides what to say and when. AutoPilot.lua sends it. Off until you switch it on.
local asking = {}

asking.FIGHT = 60 -- seconds your party has to be fighting first
asking.GAP = 15 -- seconds between two enemies that still count as the same fight
asking.PATIENCE = 20 -- seconds you have to be without it first, as they may be about to cast it again
asking.WAIT = 60 -- seconds between two lines, until you have it
asking.TIMES = 3 -- times it asks for one marked few, until you have had it: they may not have it, or chose to do something else
asking.HOLD = 300 -- seconds Sublimation waits for a Red Mage, as Refresh does nothing while it is on

local SUB_ON, SUB_FULL = 187, 188
-- The game's own auto-translate words, so everyone reads them in their language: their number is in Windower's res/auto_translates.lua.
function asking.word(id) return string.char(0xFD, 2, 2, math.floor(id / 256), id % 256, 0xFD) end
local word = asking.word
asking.MAY, asking.PLEASE = word(4609), word(4618) .. '?' -- {Can I have it?} goes first and {please}? last
-- The line for these words, like {Can I have it?} {Haste} + {Phantom Roll} {please}?
function asking.line(words) return asking.MAY .. ' ' .. table.concat(words, ' + ') .. ' ' .. asking.PLEASE end
-- The jobs that fight with their weapon and have no use for MP. A Dark Knight has: it asks for Refresh and Ballad as well.
asking.FIGHTERS = {WAR = true, MNK = true, THF = true, DRK = true, BST = true, SAM = true, NIN = true, DRG = true, DNC = true, PUP = true}
-- own: when you can cast one of these yourself, you don't need to ask. A White Mage has Haste, but a Red Mage's is better.
-- jobs: who gives it, the best one first. backup: who else gives it to a fighter. mp: no use to a fighter. fighter: only for one.
-- status: any one of these will do. A Bard with March on you chose that over Minuet, so it isn't asked for more.
asking.THINGS = {
    {name = 'Refresh', jobs = {'RDM'}, mp = true, status = {43}, word = word(6966), own = {'Refresh', 'Refresh II', 'Refresh III'}},
    {name = 'Haste', jobs = {'RDM'}, backup = 'WHM', status = {33, 580}, word = word(6917), own = {'Haste II'}},
    {name = 'Ballad', jobs = {'BRD'}, mp = true, status = {196}, word = word(7182), own = {"Mage's Ballad", "Mage's Ballad II", "Mage's Ballad III"}},
    -- Minuet, Madrigal, Aria and March
    {name = 'Songs', jobs = {'BRD'}, fighter = true, few = true, status = {198, 199, 213, 214}, word = word(2072), own = {}},
    -- Fighter's, Monk's, Rogue's, Chaos, Hunter's, Samurai, Blitzer's, Tactician's, Allies' and Miser's
    {name = 'Rolls', jobs = {'COR'}, fighter = true, few = true, status = {310, 311, 315, 317, 320, 321, 333, 334, 335, 336}, word = word(8006), own = {}},
    -- STR, Fury, Precision and Haste. One that weakens the enemy instead can't be seen on you.
    {name = 'Geomancy', jobs = {'GEO'}, fighter = true, few = true, status = {542, 549, 553, 580}, word = word(6184), own = {}},
    {name = 'Boost-STR', jobs = {'WHM'}, fighter = true, few = true, status = {119}, word = word(7095), own = {'Boost-STR', 'Gain-STR'}},
    {name = 'Protect', jobs = {'WHM', 'RDM', 'SCH', 'PLD', 'RUN'}, fighter = true, few = true, status = {40}, word = word(6913), own = {'Protect'}},
    {name = 'Shell', jobs = {'WHM', 'RDM', 'SCH', 'PLD', 'RUN'}, fighter = true, few = true, status = {41}, word = word(7014), own = {'Shell'}},
}

-- state[name]. since: without it since when. who: could give it. gave_up: Sublimation waited long enough. asked: times, until you have it.
local state, fight, said = {}, nil, nil

local function has(s, x)
    for _, id in ipairs(x.status) do if s.buffs[id] then return true end end
    return false
end
-- Do you keep this up on yourself, by your own Buffs page? Not when you leave buffs to a job that does them better.
local function own_buff(p, name)
    local b = p.magic.buffs
    if b.leave ~= false then return false end
    for _, x in ipairs(b.on and b.list or {}) do if x.name == name and x.on and x.me and b[x.level or 'normal'] ~= false then return true end end
    return false
end
local function my_job(s)
    for _, m in ipairs(s.members) do if m.me then return m.job end end
end
-- Another player of this job in your party, on their feet.
local function player(s, job)
    for _, m in ipairs(s.members) do
        if not m.me and not m.trust and not m.ally and m.hpp > 0 and m.job == job then return m end
    end
end
-- The player in your party who could give you this, or nil when you have it, cast it yourself, or nobody can.
local function giver(s, p, x)
    if has(s, x) or own_buff(p, x.name) then return end
    local job = my_job(s)
    local fighter = asking.FIGHTERS[job]
    if x.fighter and not fighter or x.mp and fighter and job ~= 'DRK' then return end
    for _, n in ipairs(x.own) do if s.spells[n] then return end end
    for _, from in ipairs(x.jobs) do
        local m = player(s, from)
        if m then return m end
    end
    if fighter and x.backup and not s.spells[x.name] then return player(s, x.backup) end
end

local function wanted(s, p) return p.magic.buffs.ask and s.on and not s.town and s.hpp > 0 end

-- Should Sublimation wait? Yes for up to HOLD seconds while a Red Mage may still cast Refresh on you.
function asking.holds(s, p)
    local x = asking.THINGS[1]
    if not wanted(s, p) or not giver(s, p, x) then return false end
    local st = state[x.name]
    return not (st and st.gave_up)
end

-- What to say in party chat now, or nil. One line for all you are missing.
function asking.step(s, p)
    if s.fighting then
        if not fight or s.now < fight.last or s.now - fight.last > asking.GAP then fight = {since = s.now} end
        fight.last = s.now
    end
    if not wanted(s, p) then
        for _, st in pairs(state) do st.since = nil end
        return
    end
    if said and s.now < said then said = nil end -- the clock started again
    local time = s.fighting and s.now - fight.since >= asking.FIGHT and (not said or s.now - said >= asking.WAIT)
    local words = {}
    for _, x in ipairs(asking.THINGS) do
        local st = state[x.name] or {}
        state[x.name] = st
        local m = giver(s, p, x)
        if has(s, x) or m and st.who ~= m.id then st.gave_up, st.asked = nil, nil end
        if m then st.who = m.id end
        if not m or x.name == 'Refresh' and (s.buffs[SUB_ON] or s.buffs[SUB_FULL]) then st.since = nil
        else
            st.since = st.since and st.since <= s.now and st.since or s.now
            if s.now - st.since >= asking.HOLD then st.gave_up = true end
            if time and s.now - st.since >= asking.PATIENCE and not (x.few and (st.asked or 0) >= asking.TIMES) then
                words[#words + 1] = x.word
                st.asked = (st.asked or 0) + 1
            end
        end
    end
    if #words > 0 then
        said = s.now
        return asking.line(words)
    end
end

function asking.clear() state, fight, said = {}, nil, nil end

return asking
