-- Which barspell fits what the enemy casts: Baraera against Aeroja, Barsilencera against Silence.
-- bars.seen() hears each action in battle, and bars.want() says which one you need. lib/magic.lua casts it in the place of the one you picked.
local bars = {}

local BEGIN, CASTS = 24931, 8 -- what the game sends when somebody starts to cast
local ELEMENTAL, ENFEEBLING, NINJUTSU = 36, 35, 39 -- skills
bars.HOLD = 30    -- seconds the one you have on stays the right one after a spell it helps against, so two elements in turn don't make you cast all the time
bars.FORGET = 180 -- seconds after its last spell until the one you picked counts again

local ELEMENTS = {[0] = 'Barfira', 'Barblizzara', 'Baraera', 'Barstonra', 'Barthundra', 'Barwatera'} -- light and dark have none
-- By how the name starts, as the game's list doesn't give the effect of each spell. The -ga ones start the same.
local EFFECTS = {{'Sleep', 'Barsleepra'}, {'Poison', 'Barpoisonra'}, {'Paraly', 'Barparalyzra'}, {'Blind', 'Barblindra'}, {'Silence', 'Barsilencera'},
    {'Break', 'Barpetra'}, {'Virus', 'Barvira'}, {'Kurayami', 'Barblindra'}, {'Jubaku', 'Barparalyzra'}, {'Dokumori', 'Barpoisonra'}}

local heard = {} -- heard[group] = {last = the barspell for its last spell, before = for the one before that, at = {[barspell] = when it was last needed}}

function bars.clear() heard = {} end
function bars.heard() return heard end

-- The barspell against this spell, and its group: 'element' or 'status'. Nil when there is none.
function bars.against(spell)
    for _, x in ipairs((spell.skill == ENFEEBLING or spell.skill == NINJUTSU) and EFFECTS or {}) do
        if spell.en:sub(1, #x[1]) == x[1] then return x[2], 'status' end
    end
    if spell.skill == ELEMENTAL or spell.skill == NINJUTSU and spell.en:match('^%a+ton:') then -- Katon, Hyoton and the others
        local name = ELEMENTS[spell.element]
        if name then return name, 'element' end
    end
end

-- Somebody did something. Only enemies your side is fighting count, from the moment they start to cast.
function bars.seen(a, now, res, who)
    if a.category ~= CASTS or a.param ~= BEGIN or not a.targets or not a.targets[1] then return end
    local hit = a.targets[1].actions and a.targets[1].actions[1]
    local spell = hit and hit.message ~= 0 and res.spells[hit.param]
    if not spell or not spell.en then return end
    local name, group = bars.against(spell)
    if not name then return end
    local actor = who(a.actor_id)
    if not actor or not actor.enemy or not actor.watch then return end
    local h = heard[group] or {at = {}}
    heard[group] = h
    h.last, h.before, h.at[name] = name, h.last, now
end

-- The barspell of this group you need now, or nil when nothing was cast lately. list: from bars.heard(). on: the one you have on now, if any.
function bars.want(list, group, now, on)
    local h = list and list[group]
    if not h or now - h.at[h.last] > bars.FORGET then return end
    if on and on ~= h.last and h.before ~= h.last and h.at[on] and now - h.at[on] <= bars.HOLD then return on end
    return h.last
end

return bars
