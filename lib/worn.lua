-- "What you are wearing" on the Gear page: BIS.worn() of the job file (gearswap/data/BestInSlot-Stats.lua), with names and caps for the page.
local json = require('lib/json')
local worn = {}

-- {group, {stat, name, unit}...}, in the order of the page. unit: '%', 'tick' (each 3 seconds), or nothing for a plain number.
-- A third '-' is for what makes something less, like damage taken, so more of it is better.
local GROUPS = {
    {'Per tick', {'regen', 'Regen', 'tick'}, {'refresh', 'Refresh', 'tick'}, {'regain', 'Regain', 'tick'}},
    {'Melee', {'haste', 'Haste', '%'}, {'acc', 'Accuracy'}, {'att', 'Attack'}, {'stp', 'Store TP'}, {'da', 'Double Attack', '%'}, {'ta', 'Triple Attack', '%'},
        {'qa', 'Quadruple Attack', '%'}, {'crit', 'Critical hit rate', '%'}, {'critdmg', 'Critical hit damage', '%'}, {'wsd', 'Weapon skill damage', '%'},
        {'pdl', 'Physical damage limit', '%'}, {'tpb', 'TP Bonus'}, {'scb', 'Skillchain Bonus'}, {'dw', 'Dual Wield', '%'}, {'ma', 'Martial Arts'},
        {'zanshin', 'Zanshin', '%'}, {'sb', 'Subtle Blow'}, {'sb2', 'Subtle Blow II'}},
    {'Ranged', {'racc', 'Ranged accuracy'}, {'ratt', 'Ranged attack'}, {'snap', 'Snapshot', '%'}, {'rapid', 'Rapid Shot', '%'}, {'dshot', 'Double Shot', '%'},
        {'tshot', 'Triple Shot', '%'}},
    {'Magic', {'fc', 'Fast Cast', '%'}, {'macc', 'Magic accuracy'}, {'mab', 'Magic attack bonus'}, {'mdmg', 'Magic damage'}, {'mbd', 'Magic burst damage', '%'},
        {'mbd2', 'Magic burst damage II', '%'}, {'cure', 'Cure Potency', '%'}, {'cure2', 'Cure Potency II', '%'}, {'curecast', 'Cure casting time', '%', '-'},
        {'sird', 'Spell interruption', '%', '-'}, {'cmp', 'Conserve MP'}, {'healskill', 'Healing magic skill'}, {'enhskill', 'Enhancing magic skill'},
        {'enhdur', 'Enhancing magic duration', '%'}, {'regenpot', 'Regen potency'}, {'cursna', 'Cursna'}, {'enfskill', 'Enfeebling magic skill'},
        {'enfdur', 'Enfeebling magic duration', '%'}, {'enfeff', 'Enfeebling magic effect'}, {'elemskill', 'Elemental magic skill'},
        {'darkskill', 'Dark magic skill'}, {'drain', 'Drain and Aspir potency'}, {'divskill', 'Divine magic skill'}, {'blueskill', 'Blue magic skill'},
        {'sumskill', 'Summoning magic skill'}, {'bpd', 'Blood Pact delay', nil, '-'}, {'bpd2', 'Blood Pact delay II', nil, '-'}, {'ninskill', 'Ninjutsu skill'},
        {'singskill', 'Singing skill'}, {'strskill', 'String instrument skill'}, {'windskill', 'Wind instrument skill'}, {'songs', 'All songs'},
        {'songdur', 'Song duration', '%'}, {'geo', 'Geomancy'}, {'geoskill', 'Geomancy skill'}, {'bellskill', 'Handbell skill'}},
    {'Defence', {'pdt', 'Physical damage taken', '%', '-'}, {'mdt', 'Magic damage taken', '%', '-'}, {'def', 'Defence'}, {'eva', 'Evasion'},
        {'meva', 'Magic evasion'}, {'mdb', 'Magic defence bonus'}, {'counter', 'Counter'}, {'curerecv', 'Cures received', '%'}, {'cursnarecv', 'Cursna received', '%'}},
    {'Other', {'th', 'Treasure Hunter'}, {'move', 'Movement speed', '%'}, {'enmity', 'Enmity'}, {'waltz', 'Waltz potency', '%'}},
    {'Attributes', {'hp', 'HP'}, {'hppct', 'HP in percent', '%'}, {'mp', 'MP'}, {'mppct', 'MP in percent', '%'}, {'str', 'STR'}, {'dex', 'DEX'}, {'vit', 'VIT'}, {'agi', 'AGI'}, {'int', 'INT'}, {'mnd', 'MND'}, {'chr', 'CHR'}},
}
local PLAIN_DT = 'dt' -- counts in both kinds of damage taken, so it has no line of its own but for a pet

function worn.names()
    local out = {[PLAIN_DT] = 'Damage taken'}
    for _, group in ipairs(GROUPS) do for i = 2, #group do out[group[i][1]] = group[i][2] end end
    return out
end

local function round(n) return math.floor(n * 10 + 0.5) / 10 end
local function state(total, cap)
    if not cap then return 'none' end
    return total > cap + 0.05 and 'over' or total >= cap - 0.05 and 'at' or 'under'
end

-- What the page shows: {stats, named, sometimes}, or {problem = what to do}. bis: gearswap.bis(). gear: gearswap.state().
function worn.state(bis, gear)
    if gear == 'starting' then return {problem = 'GearSwap is starting. One moment.'} end
    if gear ~= 'on' then return {problem = 'Your gear is only read while GearSwap is on. Switch it on under Changing my gear in Config.'} end
    if not bis or not bis.worn then return {problem = "This job file doesn't read your gear. Add include('BestInSlot') as its last line."} end
    local w, stats = bis.worn(), json.list({})
    local function add(key, name, group, unit, sign, from)
        local rows, total = json.list({}), 0
        for _, stat in ipairs(from or {key}) do
            for _, r in ipairs(w.rows[stat] or {}) do rows[#rows + 1] = {name = r[1], value = round(r[2]), kind = r[3], least = r[4]} end
            total = total + (w.total[stat] or 0)
        end
        local cap, own = bis.stat_cap(key, w.total)
        if #rows == 0 then return end
        if own and own ~= 0 then
            rows[#rows + 1] = {name = 'Your job', value = round(own), kind = 'trait'}
            total = total + own
        end
        stats[#stats + 1] = {key = key, name = name, group = group, unit = unit or '', sign = sign, total = round(total), cap = cap, state = state(total, cap), rows = rows}
    end
    for _, group in ipairs(GROUPS) do
        for i = 2, #group do
            local s = group[i]
            add(s[1], s[2], group[1], s[3], s[4], (s[1] == 'pdt' or s[1] == 'mdt') and {PLAIN_DT, s[1]} or nil)
        end
    end
    add('pet_' .. PLAIN_DT, 'Damage taken', 'Pet', '%', '-')
    for _, group in ipairs(GROUPS) do for i = 2, #group do local s = group[i] add('pet_' .. s[1], s[2], 'Pet', s[3], s[4]) end end
    local other = json.list({})
    for i, x in ipairs(w.sometimes) do other[i] = {name = x[1], text = x[2]} end
    return {stats = stats, named = json.list(w.named), sometimes = other}
end

return worn
