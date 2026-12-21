-- What the geomancy box shows: your Indi spell, your luopan, and who has the Indi you gave away with Entrust.
-- It follows every cast of yours, by AutoPilot or by hand. Nothing here decides what AutoPilot does.
local colure = {}

local COLURE = 612     -- "Colure Active", on anyone with an Indi spell of their own or from Entrust
local USUAL = 180      -- seconds an Indi spell lasts without gear
local SETTLE = 5       -- seconds the game gets to show a new one

-- What each one does. + helps you and your party, - weakens enemies. How strong it is depends on your skill and gear, which the game doesn't tell.
local DOES = {Regen = 'HP over time +', Refresh = 'MP over time +', Haste = 'Attack speed +', STR = 'STR +', DEX = 'DEX +', VIT = 'VIT +', AGI = 'AGI +', INT = 'INT +', MND = 'MND +', CHR = 'CHR +',
    Fury = 'Attack +', Barrier = 'Defense +', Acumen = 'Magic attack +', Fend = 'Magic defense +', Precision = 'Accuracy +', Voidance = 'Evasion +', Focus = 'Magic accuracy +', Attunement = 'Magic evasion +',
    Poison = 'HP over time -', Wilt = 'Attack -', Frailty = 'Defense -', Fade = 'Magic attack -', Malaise = 'Magic defense -', Slip = 'Accuracy -', Torpor = 'Evasion -', Vex = 'Magic accuracy -',
    Languor = 'Magic evasion -', Slow = 'Attack speed -', Paralysis = 'Can lose turns', Gravity = 'Move speed -'}

local indi, luopan, given, length = nil, nil, {}, nil -- given[id] = {name, who, at, till, seen = the game listed it on them}. length = how long your own really lasts

-- The game says that an Indi spell is on you, not which one. So the last one you cast is written down with the time it ends, for after a reload.
local looked = false -- in the file, once
local function file(s) return windower.addon_path .. 'data/' .. s.player.name .. '_indi.txt' end
local function remember(s, left)
    local f = io.open(file(s), 'w')
    if f then f:write(('%d %s\n'):format(os.time() + left, indi.name)) f:close() end
end
local function recall(s)
    looked = true
    local f = io.open(file(s), 'r')
    if not f then return end
    local ends, name = (f:read('*l') or ''):match('^(%d+) (.+)$')
    f:close()
    ends = tonumber(ends)
    if ends and ends > os.time() then indi = {name = name, at = s.now - SETTLE - 1, ends = ends, timed = true} end
end

-- Zoning takes the luopan. Your own Indi goes when its buff does.
function colure.clear() luopan, given = nil, {} end

-- A spell of yours went off. sp = the spell, target = {name, me} from who() in AutoPilot.lua.
function colure.landed(sp, id, target, now)
    local kind = sp.en:match('^(%a+)%-')
    if kind == 'Geo' then luopan = {name = sp.en, on = target and (target.me and 'you' or target.name) or '?', at = now}
    elseif kind == 'Indi' and (not target or target.me) then indi = {name = sp.en, at = now}
    elseif kind == 'Indi' then given[id] = {name = sp.en, who = target.name, at = now, till = now + (length or USUAL)} end
end

-- What is up now: rows of {kind, name, does = the stat it changes, on, left, about = the time is a guess, hpp, far}. A row without a name is one you don't have up. nil = nothing to show.
function colure.list(s)
    local now, main = s.now, s.player.main_job == 'GEO'
    if not main and s.player.sub_job ~= 'GEO' then indi, luopan, given = nil, nil, {} return end
    local out = {}

    local left
    for _, x in ipairs(s.lasts[COLURE] or {}) do left = math.max(left or 0, x) end
    if not indi and not looked and s.buffs[COLURE] then recall(s) end
    if indi and indi.ends and left then -- the one from the file: another end means you cast a different one since
        if math.abs(indi.ends - os.time() - left) > SETTLE then indi = nil else indi.ends = nil end
    end
    if indi then -- your buffs can be gone for a moment, like when you zone
        indi.gone = not s.buffs[COLURE] and (indi.gone or now) or nil
        if indi.gone and now - indi.gone > SETTLE then indi = nil end
    end
    if indi and left and not indi.timed and now - indi.at > SETTLE then indi.timed, length = true, left + now - indi.at remember(s, left) end
    if indi or s.buffs[COLURE] then out[1] = {kind = 'Indi', name = indi and indi.name or 'Indi spell', on = 'you', left = left}
    elseif main then out[1] = {kind = 'Indi'} end

    if luopan and not s.pet and now - luopan.at > SETTLE then luopan = nil end
    if s.pet and (luopan or s.pet.name == 'Luopan') then
        out[#out + 1] = {kind = 'Luopan', name = luopan and luopan.name or 'Luopan', on = luopan and luopan.on, hpp = s.pet.hpp, far = s.pet.far}
    elseif main then out[#out + 1] = {kind = 'Luopan'} end

    local members, any = {}, false
    for _, m in ipairs(s.members) do members[m.id] = m end
    local ids = {}
    for id, g in pairs(given) do
        local m = members[id]
        local has = m and m.status[COLURE]
        if has and now - g.at > SETTLE then g.seen = true end
        -- The game lists the buffs of players in your party, so there it is known when it ends. For anyone else the time has to do.
        if m and m.hpp == 0 or g.seen and m and not has or not has and now > g.till then given[id] = nil else ids[#ids + 1] = id end
    end
    table.sort(ids, function(a, b) return given[a].at < given[b].at end)
    for _, id in ipairs(ids) do
        any = true
        out[#out + 1] = {kind = 'Entrust', name = given[id].name, on = given[id].who, left = given[id].till - now, about = true}
    end
    if not any and s.have.Entrust then out[#out + 1] = {kind = 'Entrust', ready = math.max(0, s.recast.Entrust or 0)} end
    for _, g in ipairs(out) do g.does = g.name and DOES[g.name:match('^%a+%-(.+)$') or ''] end
    return #out > 0 and out or nil
end

return colure
