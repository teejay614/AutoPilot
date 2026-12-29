-- For the need list (lib/needlist.lua): which pieces you don't have would raise a set, by how much, and what that is in the game.
-- BestInSlot.lua gives it what it needs to score a set. Nothing in here runs by itself.
--
-- A score is a sum of points, and a point is not worth the same in each kind of set: a cure set reaches 300 points and a set to hit in 900.
-- So each kind says here how much more of what it is for one point gives, in percent. That is what makes a gain mean the same thing everywhere.
--   hitting       tools/weights.py: 1 Store TP is 1 point, and .34% to .43% more damage
--   weapon skills 1% weapon skill damage is 3 points, and about .77% more on a set that has 30% already
--   nukes         1 Magic Attack is 1 point, and about .3%
--   cures, songs, buffs   1% more on top of the 50% or so you have is .67%. That is 4 points for Cure Potency, and 3 for song duration
--   Fast Cast, Snapshot   1% of the time is 5 points
--   landing a spell       1 Magic Accuracy is 1 point and half a percent more hits, while you still miss
-- For staying alive and standing around there is no such number, so those only say which stats you win. Theirs are judgement calls.
local N = {}

-- By the label of the kind of set: {section, percent for one point, how much it counts in its section if that is less than 1}
N.kinds = {
    ['TP'] = {'melee', .35}, ['TP accuracy'] = {'melee', .35, .5}, ['TP attack'] = {'melee', .35}, ['TP attack capped'] = {'melee', .35}, ['TP critical'] = {'melee', .35, .5},
    ['TP Subtle Blow'] = {'melee', .35, .3},
    ['Weapon skill'] = {'ws', .26}, ['Critical weapon skill'] = {'ws', .23}, ['Magic weapon skill'] = {'ws', .22}, ['Ranged weapon skill'] = {'ws', .26}, ['WS attack capped'] = {'ws', .26},
    ['Ranged attack'] = {'ranged', .35}, ['Ranged accuracy'] = {'ranged', .35}, ['Snapshot'] = {'ranged', .2}, ['Quick Draw'] = {'ranged', .3},
    ['Pet'] = {'pet', .35}, ['Blood Pact delay'] = {'pet', .35}, ['Summoning skill'] = {'pet', .3},
    ['Cure'] = {'healing', .17}, ['Cursna'] = {'healing', .3, .4}, ['Regen'] = {'healing', .2, .4}, ['Waltz'] = {'healing', .17, .2},
    ['Nuke'] = {'magic', .3}, ['Magic burst'] = {'magic', .3}, ['Drain and Aspir'] = {'magic', .2, .3}, ['Dark magic'] = {'magic', .2, .2}, ['Blue magic skill'] = {'magic', .2},
    ['Enfeebling'] = {'enfeebling', .3}, ['Enfeebling accuracy'] = {'enfeebling', .3}, ['Enfeebling potency'] = {'enfeebling', .3}, ['Enfeebling duration'] = {'enfeebling', .3},
    ['Stun'] = {'enfeebling', .3, .3},
    ['Enhancing'] = {'enhancing', .15}, ['Enhancing skill'] = {'enhancing', .15}, ['Songs'] = {'songs', .2}, ['Geomancy'] = {'geomancy', .4},
    ['Fast Cast'] = {'casting', .2}, ['Interruption'] = {'casting', .25},
    ['Enmity'] = {'alive', .2}, ['TP defensive'] = {'alive', .35}, ['TP magic evasion'] = {'alive', .2}, ['Idle magic evasion'] = {'alive', .2}, ['Idle'] = {'idle', .5},
}
-- What each job is there for, and how much of the short list it gets
N.jobs = {
    WAR = {ws = 3, melee = 3, alive = 1, idle = 1}, MNK = {ws = 3, melee = 3, alive = 1, idle = 1}, SAM = {ws = 3, melee = 3, alive = 1, idle = 1},
    DRG = {ws = 3, melee = 3, alive = 1, idle = 1}, THF = {ws = 3, melee = 3, alive = 1, idle = 1}, DRK = {ws = 3, melee = 3, magic = 1, alive = 1, idle = 1},
    NIN = {ws = 3, melee = 3, magic = 1, alive = 1, idle = 1}, DNC = {ws = 3, melee = 3, healing = 1, alive = 1, idle = 1},
    BLU = {ws = 3, melee = 3, magic = 2, casting = 1, healing = 1, alive = 1, idle = 1}, BST = {pet = 3, ws = 3, melee = 2, alive = 1, idle = 1},
    PUP = {pet = 3, ws = 2, melee = 3, alive = 1, idle = 1}, RNG = {ranged = 3, ws = 3, melee = 1, alive = 1, idle = 1}, COR = {ranged = 3, ws = 3, melee = 2, alive = 1, idle = 1},
    PLD = {alive = 3, casting = 2, ws = 2, melee = 1, healing = 1, idle = 2}, RUN = {alive = 3, casting = 2, ws = 2, melee = 2, enhancing = 1, idle = 2},
    WHM = {healing = 3, casting = 2, enhancing = 2, enfeebling = 1, ws = 1, melee = 1, idle = 1}, BLM = {magic = 4, casting = 2, enfeebling = 1, idle = 1},
    RDM = {enfeebling = 3, enhancing = 3, magic = 2, casting = 2, ws = 2, melee = 2, healing = 1, idle = 1},
    BRD = {songs = 4, casting = 2, ws = 2, melee = 2, enhancing = 1, healing = 1, idle = 1}, GEO = {geomancy = 3, magic = 3, casting = 2, enfeebling = 1, healing = 1, idle = 2},
    SCH = {magic = 3, healing = 2, enhancing = 2, casting = 2, enfeebling = 1, idle = 1}, SMN = {pet = 4, casting = 1, healing = 1, idle = 2},
}
local TANK = {PLD = true, RUN = true, NIN = true, WAR = true}
-- The weapon skills players of the job really use. The job files have sets for every weapon, and the others only count when it has none of these
local USED = {
    WAR = {"Upheaval", "Savage Blade", "Ukko's Fury", "King's Justice", "Impulse Drive", "Resolution", "Judgment", "Fell Cleave", "Disaster"},
    MNK = {"Victory Smite", "Howling Fist", "Raging Fists", "Tornado Kick", "Shijin Spiral", "Ascetic's Fury", "Maru Kala"},
    WHM = {"Black Halo", "Mystic Boon", "Realmrazer", "Hexa Strike", "Judgment", "Dagan"},
    RDM = {"Savage Blade", "Chant du Cygne", "Seraph Blade", "Sanguine Blade", "Red Lotus Blade", "Black Halo", "Death Blossom", "Aeolian Edge", "Evisceration", "Requiescat"},
    THF = {"Rudra's Storm", "Evisceration", "Exenterator", "Mandalic Stab", "Shark Bite", "Aeolian Edge", "Savage Blade", "Ruthless Stroke"},
    PLD = {"Savage Blade", "Chant du Cygne", "Atonement", "Requiescat", "Swift Blade", "Aeolian Edge", "Imperator"},
    DRK = {"Torcleaver", "Resolution", "Cross Reaper", "Insurgency", "Entropy", "Catastrophe", "Quietus", "Judgment", "Fimbulvetr", "Origin"},
    BST = {"Decimation", "Ruinator", "Calamity", "Mistral Axe", "Primal Rend", "Cloudsplitter", "Savage Blade", "Blitz"},
    BRD = {"Savage Blade", "Rudra's Storm", "Mordant Rime", "Evisceration", "Exenterator", "Aeolian Edge"},
    RNG = {"Last Stand", "Trueflight", "Jishnu's Radiance", "Coronach", "Namas Arrow", "Apex Arrow", "Wildfire", "Empyreal Arrow", "Hot Shot", "Savage Blade"},
    SAM = {"Tachi: Fudo", "Tachi: Kasha", "Tachi: Shoha", "Tachi: Jinpu", "Tachi: Rana", "Tachi: Kaiten", "Tachi: Mumei", "Impulse Drive", "Stardiver"},
    NIN = {"Blade: Ten", "Blade: Shun", "Blade: Metsu", "Blade: Hi", "Blade: Kamui", "Blade: Chi", "Blade: To", "Blade: Teki", "Savage Blade", "Zesho Meppo"},
    DRG = {"Stardiver", "Camlann's Torment", "Impulse Drive", "Drakesbane", "Geirskogul", "Savage Blade", "Diarmuid"},
    BLU = {"Savage Blade", "Expiacion", "Chant du Cygne", "Requiescat", "Sanguine Blade", "Black Halo", "Judgment"},
    COR = {"Leaden Salute", "Savage Blade", "Last Stand", "Wildfire", "Hot Shot", "Aeolian Edge", "Terminus"},
    PUP = {"Victory Smite", "Stringing Pummel", "Howling Fist", "Shijin Spiral", "Raging Fists"},
    DNC = {"Rudra's Storm", "Pyrrhic Kleos", "Evisceration", "Exenterator", "Shark Bite", "Aeolian Edge", "Ruthless Stroke"},
    RUN = {"Dimidiation", "Resolution", "Savage Blade", "Upheaval", "Shockwave", "Herculean Slash", "Fimbulvetr"},
}
-- The weapon skills of the mythic weapons, which only one job can ever use
local ONE_JOB = {["King's Justice"] = 'WAR', ["Ascetic's Fury"] = 'MNK', ["Mystic Boon"] = 'WHM', ["Vidohunir"] = 'BLM', ["Death Blossom"] = 'RDM', ["Mandalic Stab"] = 'THF',
    ["Atonement"] = 'PLD', ["Insurgency"] = 'DRK', ["Primal Rend"] = 'BST', ["Mordant Rime"] = 'BRD', ["Trueflight"] = 'RNG', ["Tachi: Rana"] = 'SAM', ["Blade: Kamui"] = 'NIN',
    ["Drakesbane"] = 'DRG', ["Garland of Bliss"] = 'SMN', ["Expiacion"] = 'BLU', ["Leaden Salute"] = 'COR', ["Stringing Pummel"] = 'PUP', ["Pyrrhic Kleos"] = 'DNC',
    ["Omniscience"] = 'SCH', ["Exudation"] = 'GEO', ["Dimidiation"] = 'RUN'}
for _, names in pairs(USED) do for i, name in ipairs(names) do names[i], names[name] = nil, true end end
N.least = 1 -- percent. Less than this is not worth looking at

-- The section of a kind of set on this job, the percent for a point, how much it counts, and whether it is a weapon skill few people use on it.
-- Nothing if the job has no use for it.
-- skills: the types of weapon the job file names, {[skill] = true}. ws: the name and the type of weapon, if the row is for one weapon skill
function N.wants(job, label, ws, skill, skills)
    label = label:match('^[^:]+')
    local kind = N.kinds[label]
    if not kind or not (N.jobs[job] or {})[kind[1]] then return end
    if label == 'Enmity' and not TANK[job] or label == 'Interruption' and not (job == 'PLD' or job == 'RUN') then return end
    if label == 'Stun' and job ~= 'BLM' or label == 'Ranged weapon skill' and not N.jobs[job].ranged then return end
    if ws and (next(skills) and not skills[skill] or ONE_JOB[ws] and ONE_JOB[ws] ~= job) then return end
    return kind[1], kind[2], kind[3] or 1, ws and USED[job] and not USED[job][ws] or nil
end

-- The pieces that raise this set, by slot: the best few for each, so there is a next one when you don't want the first.
-- t: what BestInSlot.lua lends it. goals: by slot number, what there is to get. kept: a slot that is not free
function N.look(t, goals, worn, slots, sc, unit, kept, pause)
    local out, choices = {}, nil
    local have, had = t.score_set(worn, sc)
    local pdt, mdt, haste = t.goals_of(had, sc)
    local function try() -- the score of what is on now, or nil if it lost some of what has to be capped
        local score, total = t.score_set(worn, sc)
        local a, b, c = t.goals_of(total, sc)
        return score, a > pdt - .01 and b > mdt - .01 and c > haste - .01
    end
    for _, slot in ipairs(slots) do
        local mine, other = worn[slot], worn[t.pairs[slot]]
        local by_key, list = {}, {}
        for _, copy in ipairs(slot ~= kept and goals[t.slot_id[slot]] or {}) do
            local twin = other and (other.id == copy.id and t.rare(copy.id) or t.one_of[copy.name] and t.one_of[other.name] == t.one_of[copy.name])
            if t.fits(copy, slot) and not twin and (not sc.need or copy.stats[sc.need]) then
                worn[slot] = copy
                local score = try()
                local key = t.key(copy)
                if (score - have) * unit >= N.least and not (by_key[key] and by_key[key].score >= score) then by_key[key] = {copy = copy, key = key, score = score} end
            end
        end
        worn[slot] = mine
        for _, x in pairs(by_key) do list[#list + 1] = x end
        table.sort(list, function(a, b) if a.score ~= b.score then return a.score > b.score end return a.key < b.key end)
        pause()
        local kept_now = 0
        for i = 1, math.min(#list, 8) do
            local x = list[i]
            worn[slot] = x.copy
            local score, whole = try()
            local with
            if not whole then -- it costs damage taken or haste. Can one other piece you own make up for it?
                choices = choices or t.choices_for(slots, sc)
                local best, alone
                for _, at in ipairs(slots) do
                    local was = worn[at]
                    if at ~= slot and at ~= kept then
                        for _, copy in ipairs(choices[at] or {}) do
                            if copy ~= was and copy ~= worn[t.pairs[at]] then
                                worn[at] = copy
                                local s, holds = try()
                                if holds and (not best or s > best) then
                                    worn[slot] = mine
                                    local without, fine = try() -- what the other piece does by itself is not this one's work
                                    worn[slot] = x.copy
                                    best, with, alone = s, copy.name, fine and math.max(0, without - have) or 0
                                end
                            end
                        end
                        worn[at] = was
                    end
                    pause()
                end
                score = best and best - alone or have
            end
            worn[slot] = mine
            local gain = (score - have) * unit
            if gain >= N.least and kept_now < 4 then
                local found = t.describe(x.copy, x.key, slot, mine, other, sc, gain, with)
                if found then kept_now, out[#out + 1] = kept_now + 1, found end
            end
            pause()
        end
        worn[slot] = mine
    end
    return out
end

return N
