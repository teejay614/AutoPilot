-- What the card with your party's buffs says: what most of you have on one line, then for each of you what is missing and what is extra.
-- The game lists the buffs of players. Of trusts it says nothing, so for those it is what lib/status.lua heard, and nothing counts as missing.
local partybuffs = {}

-- In the order they are shown, with short names. First what somebody casts on all of you.
local CAST = {
    {'Haste', 33, 580}, {'Protect', 40}, {'Shell', 41}, {'Regen', 42, 539}, {'Refresh', 43, 541}, {'Phalanx', 116}, {'Embrava', 228}, {'Mighty Guard', 604},
    {'March', 214}, {'Minuet', 198}, {'Madrigal', 199}, {'Ballad', 196}, {'Minne', 197}, {'Scherzo', 222}, {'Aria', 213}, {'Prelude', 200}, {'Etude', 215},
    {'Carol', 216}, {'Paeon', 195}, {'Mambo', 201}, {'Mazurka', 219}, {'Hymnus', 218}, {'Dirge', 221}, {'Sirvente', 220},
    {'Samurai', 321}, {'Chaos', 317}, {'Fighter', 310}, {'Hunter', 320}, {'Rogue', 315}, {'Tactician', 334}, {'Monk', 311}, {'Allies', 335}, {'Miser', 336}, {'Wizard', 313},
    {'Warlock', 314}, {'Caster', 331}, {'Magus', 325}, {'Gallant', 316}, {'Healer', 312}, {'Evoker', 324}, {'Choral', 319}, {'Ninja', 322}, {'Dancer', 328}, {'Scholar', 329},
    {'Corsair', 326}, {'Bolter', 330}, {'Courser', 332}, {'Blitzer', 333}, {'Avenger', 338}, {'Naturalist', 339}, {'Runeist', 600}, {'Beast', 318}, {'Drachen', 323},
    {'Puppet', 327}, {'Companion', 337},
    {'Att+', 91, 549}, {'Acc+', 90, 553}, {'STR+', 80, 119, 542}, {'DEX+', 81, 120, 543}, {'VIT+', 82, 121, 544}, {'AGI+', 83, 122, 545}, {'INT+', 84, 123, 546},
    {'MND+', 85, 124, 547}, {'CHR+', 86, 125, 548}, {'MAtt+', 190, 551}, {'MAcc+', 555}, {'Def+', 93, 550}, {'MDef+', 191, 552}, {'Eva+', 92, 554}, {'MEva+', 556, 611},
    {'Warcry', 68}, {'Blood Rage', 460}, {'Haste Samba', 370}, {'Drain Samba', 368}, {'Aspir Samba', 369}, {'Regain', 170}, {'Auspice', 275}, {'Valiance', 535}, {'Rampart', 623},
    {'Barfire', 100}, {'Barblizzard', 101}, {'Baraero', 102}, {'Barstone', 103}, {'Barthunder', 104}, {'Barwater', 105}, {'Barsleep', 106}, {'Barpoison', 107},
    {'Barparalyze', 108}, {'Barblind', 109}, {'Barsilence', 110}, {'Barpetrify', 111}, {'Barvirus', 112}, {'Baramnesia', 286},
}
-- And what you only have yourself, which nobody misses.
local OWN = {
    {'AM3', 272}, {'AM2', 271}, {'AM1', 270}, {'Berserk', 56}, {'Aggressor', 58}, {'Hasso', 353}, {'Seigan', 354}, {'Last Resort', 64}, {'Defender', 57}, {'Retaliation', 405},
    {'Restraint', 435}, {'Impetus', 461}, {'Composure', 419}, {'Majesty', 621}, {'Vallation', 531}, {'Flurry', 265, 581}, {'Shadows', 66, 444, 445, 446}, {'Stoneskin', 37},
    {'Blink', 36}, {'Aquaveil', 39}, {'Reraise', 113}, {'Firestorm', 178, 589}, {'Hailstorm', 179, 590}, {'Windstorm', 180, 591}, {'Sandstorm', 181, 592},
    {'Thunderstorm', 182, 593}, {'Rainstorm', 183, 594}, {'Aurorastorm', 184, 595}, {'Voidstorm', 185, 596}, {'Enlight', 274}, {'Endark', 288}, {'Sneak', 71}, {'Invisible', 69},
}

local function has(status, b)
    for i = 2, #b do if status and status[b[i]] then return true end end
    return false
end

-- members: as in the snapshot. known(id): whether the game lists the buffs of this one.
-- Returns {all = {names most of you have}, list = {{name, missing = {names}, extra = {names}}, ...}}, with only who has something to say about.
function partybuffs.look(members, known)
    local here, sure = {}, 0
    for _, m in ipairs(members or {}) do
        if not m.ally and (m.hpp or 0) > 0 then
            local one = {name = m.me and 'You' or m.name, status = m.status, sure = m.me or known(m.id), missing = {}, extra = {}}
            here[#here + 1] = one
            if one.sure then sure = sure + 1 end
        end
    end
    local out = {all = {}, list = {}}
    for _, b in ipairs(CAST) do
        local count = 0
        for _, one in ipairs(here) do if one.sure and has(one.status, b) then count = count + 1 end end
        local most = count >= 2 and count > sure / 2
        if most then out.all[#out.all + 1] = b[1] end
        for _, one in ipairs(here) do
            local there = has(one.status, b)
            if most and one.sure and not there then one.missing[#one.missing + 1] = b[1]
            elseif there and not most then one.extra[#one.extra + 1] = b[1] end
        end
    end
    for _, b in ipairs(OWN) do
        for _, one in ipairs(here) do if has(one.status, b) then one.extra[#one.extra + 1] = b[1] end end
    end
    for _, one in ipairs(here) do
        if one.missing[1] or one.extra[1] then out.list[#out.list + 1] = {name = one.name, missing = one.missing, extra = one.extra} end
    end
    return out
end

return partybuffs
