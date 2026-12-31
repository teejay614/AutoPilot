-- Asks in party chat for Refresh when a Red Mage is with you, and for Ballad when a Bard is, while you go without.
-- It only decides what to say and when. AutoPilot.lua sends it. Off until you switch it on.
local asking = {}

asking.PATIENCE = 20 -- seconds you have to be without it first, as they may be about to cast it again
asking.WAIT = 180 -- seconds before asking for the same thing again
asking.HOLD = 60 -- seconds Sublimation waits for an answer, as Refresh does nothing while it is on
asking.MOST = 2 -- how often it asks in a row when nothing comes. Getting it once starts the count again

local SUB_ON, SUB_FULL = 187, 188
-- The game's own auto-translate words, so everyone reads them in their language: their number is in Windower's res/auto_translates.lua.
local function word(id) return string.char(0xFD, 2, 2, math.floor(id / 256), id % 256, 0xFD) end
asking.THINGS = {
    {name = 'Refresh', job = 'RDM', status = 43, word = word(6966), own = {'Refresh', 'Refresh II', 'Refresh III'}},
    {name = 'Ballad', job = 'BRD', status = 196, word = word(7182), own = {"Mage's Ballad", "Mage's Ballad II", "Mage's Ballad III"}},
}

local state = {} -- [name] = {since, asked, times, who}: without it since when, last asked when, how often, and who could give it

-- The player in your party who could give you this, or nil when you have it, can cast it yourself, or nobody can.
local function giver(s, x)
    if s.buffs[x.status] then return end
    for _, n in ipairs(x.own) do if s.spells[n] then return end end
    for _, m in ipairs(s.members) do
        if not m.me and not m.trust and not m.ally and m.hpp > 0 and m.job == x.job then return m end
    end
end

local function wanted(s, p) return p.magic.buffs.ask and s.on and not s.town and s.hpp > 0 end

-- Should Sublimation wait? Yes for a short while when a Red Mage may still answer.
function asking.holds(s, p)
    local x = asking.THINGS[1]
    if not wanted(s, p) or not giver(s, x) then return false end
    local st = state[x.name]
    if not st or not st.since then return true end
    return st.times < asking.MOST and s.now - st.since < asking.PATIENCE + asking.HOLD
        or st.asked ~= nil and s.now >= st.asked and s.now - st.asked < asking.HOLD
end

-- What to say in party chat now, or nil. One line for both.
function asking.step(s, p)
    if not wanted(s, p) then
        for _, st in pairs(state) do st.since = nil end
        return
    end
    local words = {}
    for _, x in ipairs(asking.THINGS) do
        local st = state[x.name] or {times = 0}
        state[x.name] = st
        local m = giver(s, x)
        if s.buffs[x.status] then st.times, st.asked = 0, nil end
        if m and st.who ~= m.id then st.who, st.times, st.since = m.id, 0, nil end -- somebody new to ask, but still not sooner than WAIT
        if st.asked and s.now < st.asked then st.asked = nil end -- the clock started again
        local useless = x.name == 'Refresh' and (s.buffs[SUB_ON] or s.buffs[SUB_FULL])
        if not m or useless then st.since = nil
        else
            st.since = st.since and st.since <= s.now and st.since or s.now
            if s.now - st.since >= asking.PATIENCE and st.times < asking.MOST and (not st.asked or s.now - st.asked >= asking.WAIT) then
                words[#words + 1] = x.word
                st.asked, st.times = s.now, st.times + 1
            end
        end
    end
    if #words > 0 then return table.concat(words, ' + ') .. ' please' end
end

function asking.clear() state = {} end

return asking
