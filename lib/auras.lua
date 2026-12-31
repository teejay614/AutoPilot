-- Works out which debuffs on your party come from an aura. The game doesn't say: an aura's Bio is the same Bio as the spell's.
-- What gives it away is that an aura is silent. A debuff that turns up with no enemy move and no battle message to explain it is from one.
-- So it only works for you and the players in your party, whose effects the game lists, and not for trusts.
local auras = {}

local function set(list) local t = {} for _, v in ipairs(list) do t[v] = true end return t end
local ALWAYS = set({540, 557, 558, 559, 560, 561, 562, 563, 564, 565, 566, 567}) -- the game's own numbers for debuffs from geomancy and the like
-- The ones an aura can put on you. Weakness, stun, petrification and charm are left out: they often come without a message.
local CAN = set({2, 3, 4, 5, 6, 8, 9, 11, 12, 13, 15, 16, 20, 21, 29, 30, 31, 128, 129, 130, 131, 132, 133, 134, 135, 136, 137, 138, 139, 140, 141, 142,
    144, 145, 146, 147, 148, 149, 167, 168, 174, 175, 186, 189, 192, 194, 404, 630, 631})
local MOVES = set({3, 4, 6, 11, 13, 14}) -- a move or spell that went off. Plain hits say what they add
local BEFORE, AFTER = 3, 1 -- seconds between an enemy's move and the debuff turning up that still make it the move's doing

local on, since, hit = {}, {}, {} -- by character id: what they had last time, {[buff id] = when it came without a reason}, when an enemy last did something to them

function auras.clear() on, since, hit = {}, {}, {} end

-- An enemy did something to them, which explains a debuff that came just now or comes in a moment.
function auras.struck(id, now)
    hit[id] = now
    for buff, at in pairs(since[id] or {}) do if now - at <= AFTER then since[id][buff] = nil end end
end

-- Somebody did something. who(id) = {enemy}, or nil when we can't tell, which counts as an enemy.
function auras.action(a, now, who)
    if not MOVES[a.category] then return end
    local w = who(a.actor_id)
    if w and not w.enemy then return end
    for _, t in ipairs(a.targets) do auras.struck(t.id, now) end
end

-- A battle message says they got this debuff.
function auras.told(id, buff, now) if CAN[buff] then auras.struck(id, now) end end

-- What they have on them now, {[buff id] = true}. The first look, or a whole list at once after zoning, says nothing about where it came from.
function auras.note(id, buffs, now)
    local old, new, count = on[id], {}, 0
    for buff in pairs(buffs) do
        if not old or not old[buff] then new[#new + 1] = buff end
        count = count + 1
    end
    since[id] = since[id] or {}
    for buff in pairs(since[id]) do if not buffs[buff] then since[id][buff] = nil end end
    if old and (next(old) or count == 1) and not (hit[id] and now - hit[id] <= BEFORE) then
        for _, buff in ipairs(new) do if CAN[buff] then since[id][buff] = now end end
    end
    on[id] = {}
    for buff in pairs(buffs) do on[id][buff] = true end
end

-- Forget the players who are not in this list of ids, except you: they left, or are in another area.
function auras.only(ids, me)
    for id in pairs(on) do if not ids[id] and id ~= me then on[id], since[id] = nil, nil end end
end

-- Did it come without a reason so far? Also in the first moment, when has() doesn't know yet because the move may still be on its way.
function auras.silent(id, buff) return ALWAYS[buff] or since[id] ~= nil and since[id][buff] ~= nil end

-- Is this debuff on them from an aura?
function auras.has(id, buff, now)
    local at = since[id] and since[id][buff]
    return ALWAYS[buff] or at ~= nil and now - at > AFTER or false
end

return auras
