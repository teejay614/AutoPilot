-- What the card with your party's buffs says: what most of you have, and who misses one of those.
-- The game lists the buffs of players. Of trusts it says nothing, so they don't count.
local FIGHTERS = require('lib/asking').FIGHTERS
local partybuffs = {}

-- What somebody casts on all of you, in the order it is shown, with short names.
local CAST = {
    {'Haste', 33, 580}, {'Protect', 40}, {'Shell', 41}, {'Regen', 42, 539}, {'Refresh', 43, 541}, {'Phalanx', 116}, {'Embrava', 228}, {'Mighty Guard', 604},
    {'March', 214}, {'Minuet', 198}, {'Madrigal', 199}, {'Ballad', 196}, {'Minne', 197}, {'Scherzo', 222}, {'Aria', 213}, {'Prelude', 200}, {'Etude', 215},
    {'Carol', 216}, {'Paeon', 195}, {'Mambo', 201}, {'Mazurka', 219}, {'Hymnus', 218}, {'Dirge', 221}, {'Sirvente', 220},
    {'Samurai', 321}, {'Chaos', 317}, {'Fighter', 310}, {'Hunter', 320}, {'Rogue', 315}, {'Tactician', 334}, {'Monk', 311}, {'Allies', 335}, {'Miser', 336}, {'Wizard', 313},
    {'Warlock', 314}, {'Caster', 331}, {'Magus', 325}, {'Gallant', 316}, {'Healer', 312}, {'Evoker', 324}, {'Choral', 319}, {'Ninja', 322}, {'Dancer', 328}, {'Scholar', 329},
    {'Corsair', 326}, {'Bolter', 330}, {'Courser', 332}, {'Blitzer', 333}, {'Avenger', 338}, {'Naturalist', 339}, {'Runeist', 600}, {'Beast', 318}, {'Drachen', 323},
    {'Puppet', 327}, {'Companion', 337},
    -- geomancy by the name of its spell: the game has numbers of its own for it
    {'Fury', 549}, {'Precision', 553}, {'Barrier', 550}, {'Acumen', 551}, {'Focus', 555}, {'Fend', 552}, {'Voidance', 554}, {'Attunement', 556},
    {'Att+', 91}, {'Acc+', 90}, {'STR+', 80, 119, 542}, {'DEX+', 81, 120, 543}, {'VIT+', 82, 121, 544}, {'AGI+', 83, 122, 545}, {'INT+', 84, 123, 546},
    {'MND+', 85, 124, 547}, {'CHR+', 86, 125, 548}, {'MAtt+', 190}, {'Def+', 93}, {'MDef+', 191}, {'Eva+', 92}, {'MEva+', 611},
    {'Warcry', 68}, {'Blood Rage', 460}, {'Haste Samba', 370}, {'Drain Samba', 368}, {'Aspir Samba', 369}, {'Regain', 170}, {'Auspice', 275}, {'Valiance', 535}, {'Rampart', 623},
    {'Barfire', 100}, {'Barblizzard', 101}, {'Baraero', 102}, {'Barstone', 103}, {'Barthunder', 104}, {'Barwater', 105}, {'Barsleep', 106}, {'Barpoison', 107},
    {'Barparalyze', 108}, {'Barblind', 109}, {'Barsilence', 110}, {'Barpetrify', 111}, {'Barvirus', 112}, {'Baramnesia', 286},
}
-- These only give MP, so a job that fights with its weapon doesn't miss them. A Dark Knight does, like in lib/asking.lua.
local FOR_MP = {Refresh = true, Ballad = true}
local function no_use(job, name) return FOR_MP[name] and job ~= 'DRK' and FIGHTERS[job or ''] or false end
local function has(status, b)
    for i = 2, #b do if status and status[b[i]] then return true end end
    return false
end

-- members: as in the snapshot. known(id): whether the game lists the buffs of this one.
-- Returns {all = {{name, some = not all of you}, ...}, list = {{name, missing = {names}}, ...}, sure = how many it knows the buffs of}
function partybuffs.look(members, known)
    local here = {}
    for _, m in ipairs(members or {}) do
        if not m.ally and (m.hpp or 0) > 0 and (m.me or known(m.id)) then here[#here + 1] = {name = m.me and 'You' or m.name, job = m.job, status = m.status, missing = {}} end
    end
    local out = {all = {}, list = {}, sure = #here}
    for _, b in ipairs(CAST) do
        local without, count = {}, 0 -- count: how many it is of use to
        for _, one in ipairs(here) do
            if not no_use(one.job, b[1]) then
                count = count + 1
                if not has(one.status, b) then without[#without + 1] = one end
            end
        end
        if #without < count / 2 then
            out.all[#out.all + 1] = {b[1], some = without[1] ~= nil}
            for _, one in ipairs(without) do one.missing[#one.missing + 1] = b[1] end
        end
    end
    for _, one in ipairs(here) do if one.missing[1] then out.list[#out.list + 1] = {name = one.name, missing = one.missing} end end
    return out
end

return partybuffs
