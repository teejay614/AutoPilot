-- The hunt helper: your favourite NMs, out of every NM in the game. When they can be back and which enemy is their placeholder. For the NMs in the Adoulin
-- areas that leave a Treasure Box or a Treasure Chest, the ones in this file, also what you still miss from them, and your keys.
-- All the others come from lib/nmlist.lua. This only decides what to say: displays/hunt/hunt.lua reads the game and shows it.
-- The names and numbers are from the game's own files. The places, the times and what each one gives are what players wrote on wiki.ffo.jp.
local json = require('lib/json')
local nmlist = require('lib/nmlist')
local hunt = {ADOULIN = 256, BOX_KEY = 1065, CHEST_KEY = 1066, CHEST = 180} -- where Shabi sells the keys, the keys, and seconds a box or chest stays

local AGAIN, SURE = 17 * 60, 20 * 60   -- a timed NM can be back after the first, and should be after the second
local PLACEHOLDER = 180                -- seconds until a placeholder is back
-- The August NMs with a placeholder: when it can bring them again, in seconds after they died. Nobody has measured it, and players say different times:
-- 20 to 30 minutes, 30, or an hour. So it is only told, never counted down.
local SAID, SAID_LAST = 20 * 60, 60 * 60
local FORGET = 3 * 3600                -- an NM without a sure time that died longer ago: anything can have happened since
local SEEN = 30 * 60                   -- one you saw alive should still be up this long
local SAME = 60                        -- seconds in which a second message is about the same kill
local TIMES = 10                       -- kill times to keep for each NM. The count goes on
local BODY = 10                        -- seconds a dead one still lies there
local AWAY = 300                       -- out of sight this long, and it is worth saying again that it is here
local SOON = 3600                      -- a timer of another area is shown from this long before it runs out
local SETTLE = 5                       -- seconds out of a square of the map before the box goes by your new one
local ALSO = 3                         -- due NMs that don't fit in the box, to name under it
local LINES = 10                       -- NMs of your area in the box. The rest is a number
local DROPS, ALL_DROPS = 12, 30        -- lines with drops for one NM, and for all of them together
local DETAIL = 80                      -- letters of what it takes to make one appear. The Hunts page has the rest
local DAY = 24 * 60                    -- minutes in Vana'diel. Each takes 2.4 seconds

local STONES = {Regen = 30726, Refresh = 30727, Casting = 30728, ['Store TP'] = 30729, Counter = 30732, Inhibit = 30733, Velocity = 30734, Grit = 30737,
    Stalwart = 30738, Sustain = 30742, Fervor = 30745, Conceal = 30746, Might = 30747}

-- zone, its name, then its NMs: name, number in that zone, placeholder or false, where, two pieces, Celestite, and for some: minutes until its placeholder can
-- bring it again, and advice. The placeholder is one certain enemy: the one right before the NM in the game's list.
local AREAS = {
    {258, 'Rala Waterways', {'Stoneskin Slime', 0x025, false, 'D-8/D-9', 24317, 24327, 'Conceal'},
        {'Resilient Slug', 0x057, 'New Moon Bats', 'L-6/L-7', 24317, 24337, 'Inhibit', 30}},
    {268, 'Sih Gates', {'Bruteforce Lyngbakr', 0x01F, false, 'H-8/I-8', 24345, 24347, 'Conceal'},
        {'Belligerent Acuex', 0x06D, 'Fulvous Jagil', 'I-11', 24347, 24314, 'Grit', 30}},
    {269, 'Moh Gates', {'Counterspell Leech', 0x016, false, 'I-8/I-9', 24315, 24343, 'Conceal'},
        {'Ethereal Umbril', 0x049, 'Disturbed Matamata', 'F-7/G-7', 24343, 24324, 'Casting', 30, 'It can doom you. Bring Holy Water or someone with Cursna.'}},
    {270, 'Cirdas Caverns', {'Swiftstrike Toad', 0x038, false, 'D-12/E-12', 24333, 24325, 'Conceal'},
        {'Everlasting Marolith', 0x05B, 'Tunnel Lizard', 'F-9', 24344, 24333, 'Refresh', 30, "It lies there as stones you can't target. Walk up to it."}},
    {272, 'Dho Gates', {'Runic Worm', 0x027, false, 'H-8/I-8', 24335, 24313, 'Conceal'},
        {'Bruiser Crab', 0x030, 'Firth Umbril', 'K-7', 24323, 24334, 'Stalwart', 30}},
    {273, 'Woh Gates', {'Evanescent Bat', 0x0E0, false, 'map 2, H-7', 24326, 24316, 'Conceal'},
        {'Duskblade Dullahan', 0x100, 'Bound Twitherym', 'map 2, G-8', 24346, 24336, 'Might', 45, 'Its attacks in front of it hit hard. Put Reraise on.'}},
    {260, 'Yahse Hunting Grounds', {'Jolly Twitherym', 0x028, false, 'J-6', 24310, 24342, 'Fervor'}},
    {261, 'Ceizak Battlegrounds', {'Feral Chapuli', 0x049, false, 'H-9', 24308, 24320, 'Fervor'}},
    {262, 'Foret de Hennetiel', {'Ironshell Craklaw', 0x03A, 'Hoary Craklaw', 'J-7', 24319, 24311, 'Regen'},
        {'Spellward Orobon', 0x0CE, false, 'G-11/H-11', 24311, 24330, 'Fervor'}},
    {263, 'Yorcia Weald', {'Ravenous Snapweed', 0x0A7, 'Snapweed', 'J-10', 24321, 24329, 'Store TP'},
        {'Voracious Rafflesia', 0x0DB, false, 'H-9', 24321, 24340, 'Fervor'}},
    {265, 'Morimar Basalt Fields', {'Ironhide Matamata', 0x177, 'Sinewy Matamata', 'E-7', 24318, 24331, 'Sustain'},
        {'Spellward Ameretat', 0x1BB, false, 'H-5', 24318, 24312, 'Fervor'}},
    {266, 'Marjami Ravine', {'Swiftwing Tulfaire', 0x026, 'Tulfaire', 'K-12/L-12', 24341, 24328, 'Velocity'},
        {'Elusive Stryx', 0x08A, false, 'G-8', 24322, 24328, 'Fervor'}},
    {267, 'Kamihr Drifts', {'Keenfang Raaz', 0x016, 'Cicatricose Raaz', 'I-11', 24309, 24339, 'Counter'},
        {'Fierce Yztarg', 0x08A, false, 'G-8/H-8', 24338, 24332, 'Fervor'}},
}

hunt.LIST = {}
hunt.AREAS = {} -- [zone] = true
local who = {}  -- [id] = the NM, by its own id and its placeholder's
for _, area in ipairs(AREAS) do
    hunt.AREAS[area[1]] = true
    for i = 3, #area do
        local x = area[i]
        local nm = {zone = area[1], area = area[2], name = x[1], id = 0x1000000 + area[1] * 4096 + x[2], key = tostring(0x1000000 + area[1] * 4096 + x[2]), placeholder = x[3] or nil, at = x[4], pieces = {x[5], x[6]},
            stone = STONES[x[7]], wait = x[8], advice = x[9], chest = area[1] >= 260 and area[1] <= 267 and 'Treasure Box' or 'Treasure Chest'}
        hunt.LIST[#hunt.LIST + 1], who[nm.id] = nm, nm
        if nm.placeholder then who[nm.id - 1] = nm end
    end
end

------------------------------------------------------------------ what it remembers

-- An NM is remembered by its key: its id for the ones in this file, and its zone and name for the others.
local function is_key(key)
    if type(key) ~= 'string' then return false end
    local nm = who[tonumber(key)]
    return nm ~= nil and nm.key == key or key:find('^%d+/.') ~= nil
end

-- From what was in the file, whatever that was. died: [key or a placeholder's id] = date, sold: [id] = date, had: [item id] = true,
-- fav: [key] = true for your favourites. Without a choice they are the NMs in this file, less the ones an older version had in skip.
-- kills: [key] = {count, times = the last ones, the newest first} for the NMs you or your party killed.
-- seen and last (the id that died last, by key) are only kept until you reload.
function hunt.state(raw)
    raw = type(raw) == 'table' and raw or {}
    local s = {died = {}, sold = {}, had = {}, fav = {}, kills = {}, seen = {}, last = {}}
    for _, part in ipairs({'died', 'sold', 'had'}) do
        for id, v in pairs(type(raw[part]) == 'table' and raw[part] or {}) do
            if type(id) == 'string' and (tonumber(id) or part == 'died' and is_key(id)) and type(v) == (part == 'had' and 'boolean' or 'number') then s[part][id] = v end
        end
    end
    if type(raw.fav) == 'table' then
        for key, v in pairs(raw.fav) do if v == true and is_key(key) then s.fav[key] = true end end
    else
        local skip = type(raw.skip) == 'table' and raw.skip or {}
        for _, nm in ipairs(hunt.LIST) do if skip[nm.key] ~= true then s.fav[nm.key] = true end end
    end
    for id, v in pairs(type(raw.kills) == 'table' and raw.kills or {}) do
        local times = {}
        for _, t in ipairs(type(v) == 'table' and type(v.times) == 'table' and v.times or {}) do
            if type(t) == 'number' and #times < TIMES then times[#times + 1] = t end
        end
        if is_key(id) and #times > 0 then s.kills[id] = {count = math.max(type(v.count) == 'number' and v.count or 0, #times), times = times} end
    end
    return s
end

local function hunted(nm, ctx) return ctx.state.fav[nm.key] == true end

-- Every NM of a zone: the ones in this file, and the rest of the list.
local function of_zone(zone)
    local list = {}
    for _, nm in ipairs(hunt.LIST) do if nm.zone == zone then list[#list + 1] = nm end end
    for _, nm in ipairs(nmlist.zone(zone)) do if not nm.ours then list[#list + 1] = nm end end
    return list
end

-- Your favourites: the ones in this file first, then by zone in the order of the list. Kept until you choose again, as this is asked every second.
local function mine(state)
    if state.mine then return state.mine end
    local list, zones = {}, {}
    for _, nm in ipairs(hunt.LIST) do if state.fav[nm.key] then list[#list + 1] = nm end end
    for key in pairs(state.fav) do
        local zone = key:match('^(%d+)/')
        if zone then zones[tonumber(zone)] = true end
    end
    for _, zone in ipairs(nmlist.zones()) do
        for _, nm in ipairs(zones[zone] and nmlist.zone(zone) or {}) do if state.fav[nm.key] then list[#list + 1] = nm end end
    end
    state.mine = list
    return list
end

-- The keys of your favourites, for the Hunts page.
function hunt.favourites(state)
    local keys = {}
    for i, nm in ipairs(mine(state)) do keys[i] = nm.key end
    return keys
end

-- The NMs to look for in a zone: your favourites, and the ones in this file, so their timers are right when you add them again.
function hunt.watched(state, zone)
    local list = {}
    for _, nm in ipairs(hunt.LIST) do if nm.zone == zone then list[#list + 1] = nm end end
    for _, nm in ipairs(mine(state)) do if nm.zone == zone and nm.ids then list[#list + 1] = nm end end
    return list
end

-- Makes an NM a favourite or takes it out, or all of an area without a name. Without an area it takes them all out. False if there is no such NM.
function hunt.choose(state, zone, name, on)
    local found = false
    if zone == nil and name == nil and not on then
        state.fav, found = {}, true
    else
        for _, nm in ipairs(type(zone) == 'number' and of_zone(zone) or {}) do
            if name == nil or nm.name == name then state.fav[nm.key], found = on or nil, true end
        end
    end
    state.mine = nil
    return found
end

-- An NM by its full number, or nil. The second is true when it is the placeholder of one in this file.
local function by_id(id)
    local nm = who[id]
    if nm then return nm, nm.id ~= id end
    nm = nmlist.by_id(id)
    return nm and not nm.ours and nm or nil, false
end

-- Whether it is one of the NMs, by its id.
function hunt.is(id)
    local nm, placeholder = by_id(id)
    return nm ~= nil and not placeholder
end

-- Something died. ours: you or your party killed it. name: what the game calls it, if it still knows. True if it was one of the NMs or a placeholder.
-- Another name than ours means that number is something else now, since a game update.
function hunt.died(state, id, date, ours, name)
    local nm, placeholder = by_id(id)
    if not nm or name and name ~= (placeholder and nm.placeholder or nm.name) then return false end
    if placeholder then
        state.died[tostring(id)] = date
        return true
    end
    if ours then
        local k = state.kills[nm.key] or {count = 0, times = {}}
        if not k.times[1] or math.abs(date - k.times[1]) >= SAME or (state.last[nm.key] or id) ~= id then
            k.count = k.count + 1
            table.insert(k.times, 1, date)
            k.times[TIMES + 1] = nil
            state.kills[nm.key] = k
        end
        state.last[nm.key] = id
    end
    state.died[nm.key] = date
    return true
end

-- Your bags were read. before: what was in them the last time, or nil. minute: of the day in Vana'diel.
-- Returns whether there is something to save, and whether you used a key.
function hunt.bags(ctx, before, minute)
    local changed, used = false, false
    for _, id in pairs(STONES) do
        if ctx.have[id] and not ctx.state.had[tostring(id)] then ctx.state.had[tostring(id)], changed = true, true end
    end
    for _, key in ipairs({hunt.BOX_KEY, hunt.CHEST_KEY}) do
        if before and ctx.have[key] and not before[key] and ctx.zone == hunt.ADOULIN then
            ctx.state.sold[tostring(key)], changed = ctx.date + math.ceil((DAY - minute) * 2.4), true
        end
        if before and before[key] and not ctx.have[key] and hunt.AREAS[ctx.zone] then used = true end
    end
    return changed, used
end

-- From the names of what is in your bags to {[name] = true}, in small letters. An upgraded piece counts for the ones below it too.
function hunt.names(list)
    local set = {}
    for _, name in ipairs(list) do
        name = name:lower()
        local plain, plus = name:match('^(.-) %+(%d+)$')
        set[name] = true
        for i = 1, tonumber(plus) or 0 do set[plain .. ' +' .. i] = true end
        if plain then set[plain] = true end
    end
    return set
end

local function yours(id, ctx) return ctx.have[id] or ctx.state.had[tostring(id)] or ctx.names and ctx.names[ctx.name(id):lower()] or false end

-- The names of what you still miss from an NM. Nothing for one that isn't in this file: there is no list of what you want from it.
function hunt.missing(nm, ctx)
    local list = {}
    if not nm.pieces then return list end
    for _, id in ipairs({nm.pieces[1], nm.pieces[2], nm.stone}) do if not yours(id, ctx) then list[#list + 1] = ctx.name(id) end end
    return list
end

-- Whether there is still something for you in it.
local function wanted(nm, ctx) return not nm.pieces or #hunt.missing(nm, ctx) > 0 end

-- Everything an NM drops: {{name, whether you have it}}. For the ones in this file first what is in their box or chest.
local function drops(nm, ctx)
    local list, seen = {}, {}
    for _, id in ipairs(nm.pieces and {nm.pieces[1], nm.pieces[2], nm.stone} or {}) do
        list[#list + 1] = {ctx.name(id), yours(id, ctx)}
        seen[ctx.name(id)] = true
    end
    local more = nm.pieces and nmlist.by_id(nm.id) or nm
    for name in (more.drops or ''):gmatch('[^,]+') do
        name = name:match('^%s*(.-)%s*$')
        if not seen[name] then list[#list + 1] = {name, ctx.names ~= nil and ctx.names[name:lower()] == true} end
        seen[name] = true
    end
    return list
end

------------------------------------------------------------------ where it is

local function clock(seconds)
    if seconds >= 3600 then return ('%d h %02d min'):format(math.floor(seconds / 3600), math.floor(seconds % 3600 / 60)) end
    return ('%d:%02d'):format(math.floor(seconds / 60), seconds % 60)
end
local function ago(seconds)
    local m = math.floor(math.max(0, seconds) / 60)
    if m < 60 then return m .. ' min ago' end
    if m < 1440 then return math.floor(m / 60) .. ' h ago' end
    return m < 2880 and '1 day ago' or math.floor(m / 1440) .. ' days ago'
end
-- Whether the kill timers are off: then it is as if nothing ever died. What is saved stays.
local function untimed(ctx) return ctx.timers == false end
local function since(key, ctx) -- seconds since it died, or nil
    if untimed(ctx) then return end
    local died = ctx.state.died[tostring(key)]
    return died and math.max(0, ctx.date - died)
end
-- Where it is when it is near you, or nil. Some have several numbers. Just after its death it is its body.
local function near(nm, ctx)
    if (since(nm.key, ctx) or BODY) < BODY then return end
    if nm.id then return ctx.near[nm.id] end
    for _, id in ipairs(nm.ids) do if ctx.near[id] then return ctx.near[id] end end
end
local function placeholder_near(nm, ctx)
    if nm.id then return (since(nm.id - 1, ctx) or BODY) >= BODY and ctx.near[nm.id - 1] or nil end
    for _, id in ipairs(nm.holders) do if ctx.near[id] then return ctx.near[id] end end
end

-- Notes the NMs that are near you now.
function hunt.look(ctx)
    if untimed(ctx) then ctx.state.seen = {} return end -- it could have died since, so this is no use later
    for _, nm in ipairs(hunt.watched(ctx.state, ctx.zone)) do if near(nm, ctx) then ctx.state.seen[nm.key] = ctx.date end end
end

-- Whether its death says when it is back: not when there are several of it, or when another NM can come in its place.
local function alone(nm) return #nm.ids <= 1 and not nm.shared end

-- When a timed NM can be back: seconds after its death, the first and the last. nil when nobody knows.
local function back(nm)
    if nm.id then
        if nm.placeholder then return end
        return AGAIN, SURE, FORGET
    end
    if nm.kind == 'own' and nm.from and alone(nm) then return nm.from, math.max(nm.till, nm.from + SURE - AGAIN), nm.till + FORGET end
end
-- Seconds after its death that its placeholder can't bring it, or nil. Not when it is only what some players saw: that is told, and never counted down.
local function wait(nm)
    if nm.id then return nm.wait and nm.wait * 60 end
    return nm.kind == 'holder' and alone(nm) and not nm.about and nm.from or nil
end

local NEEDS = {item = 'you make it appear', quest = 'for a quest or mission'}

-- Two times in seconds, in the unit that reads best: '17 to 20 minutes'.
local function span(from, till)
    local size, unit = 60, 'minutes'
    if from >= 2 * 86400 then size, unit = 86400, 'days' elseif from >= 2 * 3600 then size, unit = 3600, 'hours' end
    local function n(x) return ('%g'):format(math.floor(x / size * 10 + 0.5) / 10) end
    return (n(from) == n(till) and n(from) or n(from) .. ' to ' .. n(till)) .. ' ' .. unit
end

-- How an NM comes back, in one or two short lines, also when nobody has seen it die yet.
-- A placeholder's NM whose own wait nobody wrote down gets no line about that, or for the August ones what players say.
-- short: leave out how long it takes, so there may be no line at all.
function hunt.how(nm, short)
    local detail = nm.detail and nm.detail ~= '' and nm.detail or nil
    if detail and #detail > DETAIL then detail = detail:sub(1, DETAIL):match('^(.*)%s') .. ' ...' end
    if nm.id and not nm.placeholder then return short and {} or {'Respawn: ' .. span(AGAIN, SURE)} end
    if nm.id or nm.kind == 'holder' then
        local numbers, from = {}, nm.id and nm.wait and nm.wait * 60 or nm.kind and nm.from
        for i, id in ipairs(nm.id and {nm.id - 1} or nm.holders) do if i <= 3 then numbers[i] = (' %03X'):format(id % 4096) end end
        local which = nm.placeholder and nm.placeholder .. table.concat(numbers) .. (#(nm.holders or {}) > 3 and ' and more' or '') or 'Unknown'
        if short then return {'Placeholder: ' .. which} end
        return {'Placeholder: ' .. which .. (nm.id and '  Respawn: ' .. span(PLACEHOLDER, PLACEHOLDER) or ''),
            from and (nm.about and 'Players say it can pop again about %s after its ToD' or 'Can pop again %s after its ToD'):format(span(from, from))
                or nm.id and ('Players say it can pop again %s after its ToD'):format(span(SAID, SAID_LAST)) or nil}
    end
    if nm.kind == 'own' then
        if not nm.from then return {('pops on its own%s, how soon isn\'t known'):format(detail and ' ' .. detail or '')} end
        if short then return {} end
        return {('Respawn: %s%s%s'):format(span(nm.from, nm.till), detail and ', ' .. detail or '',
            #nm.ids > 1 and ', there are ' .. #nm.ids or nm.shared and ', shared with another NM' or '')}
    end
    if nm.kind == 'item' then return {detail and 'it takes ' .. detail or "what it takes isn't known"} end
    if nm.kind == 'quest' then return {detail and 'quest or mission: ' .. detail or "which quest or mission isn't known"} end
    return {detail or "how it appears isn't known"}
end

-- How far a square of the map is from the nearest one where an NM comes, like F-9 for 'map 2, E/F-8/9': 0 in it, 1 next to it. Squared, as it is only compared.
-- nil when either isn't known. The game says which square you are in but not which map by the numbers in this list, so in a zone with several maps
-- it goes by the square alone.
local function squares_away(nm, square)
    local column, row = (square or ''):match('^(%u)%-(%d+)$')
    if not column then return end
    local best
    for letters, numbers in nm.at:gmatch('([A-P][A-P/]*)%-(%d[%d/]*)') do
        for letter in letters:gmatch('%a') do
            for number in numbers:gmatch('%d+') do
                local far = (letter:byte() - column:byte()) ^ 2 + (tonumber(number) - tonumber(row)) ^ 2
                if not best or far < best then best = far end
            end
        end
    end
    return best
end

-- The square the order of the box goes by: yours, once you have been out of the last one for a few seconds. So a fight on a border doesn't shuffle the lines.
local function settled(ctx)
    local at = ctx.state.place
    if not at or at.zone ~= ctx.zone or not at.square then
        at = {zone = ctx.zone, square = ctx.square}
        ctx.state.place = at
    elseif at.square == ctx.square then at.left = nil
    elseif not at.left then at.left = ctx.date
    elseif ctx.date - at.left >= SETTLE then at.square, at.left = ctx.square, nil end
    return at.square
end

-- What its placeholder is doing, and its colour: 'here, 9 yalms S' or 'back in 1:20'. nil when there is nothing to say.
local function holder_now(nm, ctx)
    if not nm.placeholder and nm.kind ~= 'holder' then return end
    local there, gone = placeholder_near(nm, ctx), nm.id and since(nm.id - 1, ctx)
    if there then return 'here, ' .. there, 'near' end
    if gone and gone < PLACEHOLDER then return 'back in ' .. clock(PLACEHOLDER - gone), 'wait' end
end

-- What to say about an NM, and its colour: 'near', 'due' or 'wait'.
function hunt.status(nm, ctx)
    local age, seen, here = since(nm.key, ctx), not untimed(ctx) and ctx.state.seen[nm.key], near(nm, ctx)
    if here then return 'here, ' .. here, 'near' end
    if seen and ctx.date - seen < SEEN and seen > (ctx.state.died[nm.key] or 0) then return 'should be up', 'due' end
    if nm.placeholder or nm.kind == 'holder' then
        local long, words, colour = wait(nm), holder_now(nm, ctx)
        if long and age and age < long then return 'can come again in ' .. clock(long - age), 'wait' end
        if words then return 'placeholder ' .. words, colour end
        return 'kill the placeholder', 'due'
    end
    if NEEDS[nm.kind] then return NEEDS[nm.kind], 'wait' end
    if untimed(ctx) then return 'not near you', 'wait' end
    local from, till, forget = back(nm)
    if not age or age >= (forget or FORGET) then return 'time not known', 'wait' end
    if not from then return 'died ' .. ago(age), 'wait' end
    if age < from then return 'back in about ' .. clock(from - age), 'wait' end
    return age < till and 'any time now' or 'should be up', 'due'
end

-- Seconds a box or chest is still there, or nil.
local function chest_left(nm, ctx)
    local age = nm.chest and nm.zone == ctx.zone and since(nm.key, ctx)
    return age and age < hunt.CHEST and hunt.CHEST - age or nil
end

------------------------------------------------------------------ what you see

local UNDER = '      ' -- in front of the lines under an NM and under Keys

-- Your two keys, each on its own line: green when you have it, or else grey with when the next one is sold.
local function add_keys(out, ctx)
    out[#out + 1] = {'Keys'}
    for _, id in ipairs({hunt.BOX_KEY, hunt.CHEST_KEY}) do
        local left = (ctx.state.sold[tostring(id)] or 0) - ctx.date
        out[#out + 1] = {UNDER .. ctx.name(id) .. (not ctx.have[id] and left > 0 and '  sold again in ' .. clock(left) or ''), ctx.have[id] and 'have' or 'miss'}
    end
end

-- Lines with the columns under each other. rows: {name, place, words, colour, more = the lines under it: {text, colour}, square = you are in its square}
-- mark: the first and last letter of the place, to show it in green.
local function columns(rows, out)
    local a, b = 0, 0
    for _, r in ipairs(rows) do a, b = math.max(a, #r[1]), math.max(b, #r[2]) end
    for _, r in ipairs(rows) do
        local line = (' %-' .. a .. 's  %-' .. b .. 's  %s'):format(r[1], r[2], r[3]):gsub('%s+$', '')
        out[#out + 1] = {line, r[4], mark = r.square and {a + 4, a + 3 + #r[2]} or nil}
        for _, l in ipairs(r.more or {}) do out[#out + 1] = {UNDER .. l[1], l[2]} end
    end
end

-- Whether it comes from a placeholder and nobody knows for sure how soon after its death: then there is nothing to count down to, only its ToD.
local function unsure(nm) return (nm.placeholder ~= nil or nm.kind == 'holder') and not wait(nm) end

-- Whether a timer of another area is worth a line: only while it means something. One without a sure wait stays for as long as you may be hunting it.
local function elsewhere(nm, ctx)
    local age = since(nm.key, ctx)
    if not age then return false end
    if unsure(nm) then return age < FORGET end
    if nm.id then return age < (nm.wait and (nm.wait + 10) * 60 or 1800) end
    local from, till = back(nm)
    if from then return age >= from - SOON and age < till + 600 end
    return wait(nm) ~= nil and age >= wait(nm) - SOON and age < wait(nm) + 600
end

local RANK = {near = 1, due = 2, wait = 3}

-- What the line of an NM of your area says after its place: about the NM itself. Its placeholder has a line of its own under it.
-- ToD is what players call the time it was defeated. It runs by the second for a day.
local function headline(nm, ctx, words)
    if words == NEEDS.item then return 'needs an item' end -- the line under it says which
    if not words:find('placeholder', 1, true) and words ~= 'time not known' and not words:find('^died ') then return words end
    if untimed(ctx) then return '' end
    local age = since(nm.key, ctx)
    if not age then return 'ToD: Unknown' end
    if age < 3600 then return 'ToD: ' .. clock(age) .. ' ago' end
    if age >= 86400 then return 'ToD: ' .. ago(age) end
    return ('ToD: %d:%02d:%02d ago'):format(math.floor(age / 3600), math.floor(age % 3600 / 60), age % 60)
end

-- Adds the drops of an NM to its lines. room: how many lines are left for all of them. Returns how many are left then.
local function add_drops(more, list, room)
    local show = #list > DROPS and DROPS or #list
    if show > room then show = 0 end
    local left, mine = #list - show, 0
    for i, d in ipairs(list) do
        if i <= show then more[#more + 1] = {d[1], d[2] and 'have' or 'miss'}
        elseif d[2] then mine = mine + 1 end
    end
    if left > 0 then
        more[#more + 1] = {(show > 0 and 'and %d more' or '%d drops'):format(left) .. (mine > 0 and (', %d of them yours'):format(mine) or ''), 'miss'}
    end
    return room - show
end

-- The lines under the NMs of your area: how each one comes back, and what it drops.
-- ctx.respawn: also how long each one takes. ctx.drops: 'all', 'none', or else only for the ones you are close to, and the ones you have everything from.
-- When you aren't close to any, it is the nearest one that is due, or else the nearest. One with a placeholder is always yellow, so that only
-- counts as due here once you saw it die, or when it isn't known how far away they are.
local function explain(here, ctx)
    local first, close, room = here[1], false, ALL_DROPS
    for _, r in ipairs(here) do
        close = close or r.close
        local guess = r[4] == 'due' and (r.nm.placeholder or r.nm.kind == 'holder') and not since(r.nm.key, ctx) and here[1].far ~= math.huge
        if not guess and RANK[r[4]] < RANK[first[4]] then first = r end
    end
    for _, r in ipairs(here) do
        r.more = {}
        for i, line in ipairs(hunt.how(r.nm, not ctx.respawn)) do r.more[i] = {line} end
        local now, colour = holder_now(r.nm, ctx)
        if now and r.more[1] then r.more[1] = {r.more[1][1] .. '  ' .. now, colour == 'near' and 'near' or nil} end
        local done = r.nm.pieces and #hunt.missing(r.nm, ctx) == 0
        if ctx.drops ~= 'none' and (ctx.drops == 'all' or r.close or done or not close and r == first) then
            room = add_drops(r.more, drops(r.nm, ctx), room)
        elseif done then r.more[#r.more + 1] = {'you have all its drops', 'have'} end
    end
end

-- Puts the NMs of your area in order: what the game sees near you first, an NM before a placeholder. Then the nearest by the squares of the map.
-- Without a known distance they keep the order of the list, at the end, except that the due ones go first there when not all of them fit.
local function arrange(here, square, ctx)
    local full = #here > LINES
    for i, r in ipairs(here) do
        r.order, r.far = i, squares_away(r.nm, square) or math.huge
        r.sight = near(r.nm, ctx) and 1 or r[4] == 'near' and 2 or 3
    end
    table.sort(here, function(a, b)
        if a.sight ~= b.sight then return a.sight < b.sight end
        if a.far ~= b.far then return a.far < b.far end
        if full and a.far == math.huge and a[4] ~= b[4] then return RANK[a[4]] < RANK[b[4]] end
        return a.order < b.order
    end)
end

-- Takes out what doesn't fit, and returns the lines that say so: how many, and by name the due ones you saw alive or saw die.
-- One from a placeholder is also yellow when nothing is known about it, so those are only counted.
local function cut(here, ctx)
    if #here <= LINES then return {} end
    local rest, due, names = #here - LINES, 0, {}
    for i = LINES + 1, #here do
        local r = here[i]
        if r[4] == 'due' then
            local age = since(r.nm.key, ctx)
            due = due + 1
            if hunt.status(r.nm, ctx) == 'should be up' or age and age < (wait(r.nm) or 0) + FORGET then
                names[#names + 1] = r[1] .. (r[2] ~= '' and ' ' .. r[2] or '')
            end
        end
        here[i] = nil
    end
    local lines = {{(' and %d more'):format(rest) .. (due > 0 and (', %d of them due'):format(due) or '')}}
    for i, name in ipairs(names) do
        if i <= ALSO then lines[#lines + 1] = {UNDER .. name, 'due'} end
    end
    if #names > ALSO then lines[#lines + 1] = {UNDER .. ('and %d more that died or were seen'):format(#names - ALSO), 'due'} end
    return lines
end

-- The box as {text, colour, mark} for each line, or nil when there is nothing to show. Only your favourites are in it, and in your area all of them:
-- one that has nothing left for you stays until you take it out. The colours: near, due, wait, have and miss.
function hunt.box(ctx)
    local chests, here, others, all = {}, {}, {}, 0
    local square_now = settled(ctx) -- also in a zone without favourites, so it forgets the last one
    local keys = ctx.zone == hunt.ADOULIN or hunt.AREAS[ctx.zone] -- whether your keys matter here
    for _, nm in ipairs(mine(ctx.state)) do
        local left, missing = chest_left(nm, ctx), hunt.missing(nm, ctx)
        if left then chests[#chests + 1] = {('%s  %s left'):format(nm.chest, clock(left)), 'due'} end
        all = all + #missing
        if nm.zone == ctx.zone then
            local words, colour = hunt.status(nm, ctx)
            local square = squares_away(nm, ctx.square) == 0
            here[#here + 1] = {nm.name, nm.at, headline(nm, ctx, words), colour, nm = nm, square = square, close = colour == 'near' or square}
        elseif ctx.elsewhere and wanted(nm, ctx) and elsewhere(nm, ctx) then
            local words, colour = hunt.status(nm, ctx)
            local line = unsure(nm) and headline(nm, ctx, words) or words
            if line ~= words then words, colour = line, 'wait' end -- its placeholder is no use to you here
            others[#others + 1] = {nm.name, nm.area, words, colour}
            keys = keys or nm.id
        end
    end
    if #chests + #here + #others == 0 and not (ctx.zone == hunt.ADOULIN and all > 0) then return end
    arrange(here, square_now, ctx)
    local out, rest = {{'Hunt: ' .. ctx.area}}, cut(here, ctx)
    for _, line in ipairs(chests) do out[#out + 1] = line end
    if #here > 0 then explain(here, ctx) end
    for i, r in ipairs(here) do r[1] = i .. '. ' .. r[1] end
    columns(here, out)
    for _, line in ipairs(rest) do out[#out + 1] = line end
    if #others > 0 then out[#out + 1] = {'Elsewhere'} end
    columns(others, out)
    if keys then add_keys(out, ctx) end
    return out
end

-- The NMs of an area for the Zone page, without anything about right now: for when the hunt helper is off.
function hunt.places(zone)
    local rows = {}
    for _, nm in ipairs(hunt.LIST) do
        if nm.zone == zone then rows[#rows + 1] = {name = nm.name, at = nm.at, placeholder = nm.placeholder} end
    end
    return rows
end

-- The same with what the box says about each, and your other favourites there. missing is left out until your bags were read. One you are done with is there too.
function hunt.here(ctx)
    local rows = hunt.places(ctx.zone)
    local by_name = {}
    for _, r in ipairs(rows) do by_name[r.name] = r end
    for _, nm in ipairs(hunt.LIST) do
        local r = nm.zone == ctx.zone and by_name[nm.name]
        if r then
            r.words, r.colour = hunt.status(nm, ctx)
            r.missing = ctx.have and hunt.missing(nm, ctx) or nil
        end
    end
    for _, nm in ipairs(mine(ctx.state)) do
        if nm.zone == ctx.zone and nm.ids then
            local words, colour = hunt.status(nm, ctx)
            rows[#rows + 1] = {name = nm.name, at = nm.at ~= '' and nm.at or nil, placeholder = nm.placeholder, words = words, colour = colour}
        end
    end
    return rows
end

-- What is new, for chat, and for Slack: {{text, ping}}. ctx.ours: [id] = true for what your party has the claim of.
-- told is a table it keeps: here[id] = when you last had it near you, back[id] and chest[id] = the death it was about, used = when you last used a key,
-- fight[id] = when you last had its claim, dead[id] = the last death it knows of.
function hunt.news(ctx, told)
    told.here, told.back, told.chest = told.here or {}, told.back or {}, told.chest or {}
    told.fight, told.dead = told.fight or {}, told.dead or {}
    local lines, posts = {}, {}
    local function post(text, ping) posts[#posts + 1] = {text = text, ping = ping} end
    local function claimed(nm)
        for _, id in ipairs(nm.ids or {nm.id}) do if ctx.near[id] and ctx.ours and ctx.ours[id] then return true end end
    end
    local function each(nm)
        local id, age, want = nm.key, since(nm.key, ctx), hunted(nm, ctx) and wanted(nm, ctx)
        local died, from, till = age and ctx.state.died[id], back(nm)
        local place = nm.area .. (nm.at and nm.at ~= '' and ' (' .. nm.at .. ')' or '')
        local before = told.dead[id]
        if before and died and died - before >= SAME and want then
            local k = ctx.state.kills[id]
            local ours = k and math.abs(died - k.times[1]) < SAME
            post(('%s %s, in %s.'):format(ours and 'You killed' or 'Somebody else killed', nm.name, place))
        end
        told.dead[id] = died or before or 0
        if near(nm, ctx) then
            local last = told.here[id]
            if want and (not last or ctx.date - last > AWAY or died and died >= last) then
                lines[#lines + 1] = ('%s is %s.'):format(nm.name, (hunt.status(nm, ctx)))
                post(('%s is up near you, %s, in %s.'):format(nm.name, near(nm, ctx), place), true)
            end
            told.here[id] = ctx.date
            if claimed(nm) then
                local fought = told.fight[id]
                if want and (not fought or ctx.date - fought > AWAY or died and died >= fought) then post(('You are fighting %s, in %s.'):format(nm.name, place)) end
                told.fight[id] = ctx.date
            end
        elseif want and died and from and age >= from and age < till and told.back[id] ~= died and (told.here[id] or 0) <= died then
            told.back[id] = died
            lines[#lines + 1] = ('%s can be back any time now, in %s%s.'):format(nm.name, nm.area, nm.at ~= '' and ' (' .. nm.at .. ')' or '')
            post(lines[#lines], true)
        end
        local left = hunted(nm, ctx) and chest_left(nm, ctx)
        if left and left <= 60 and told.chest[id] ~= died then
            told.chest[id] = died
            if (told.used or 0) < died then lines[#lines + 1] = ('the %s goes away in 1 minute.'):format(nm.chest) end
        end
    end
    for _, nm in ipairs(hunt.LIST) do each(nm) end
    for _, nm in ipairs(mine(ctx.state)) do if nm.ids then each(nm) end end
    return lines, posts
end

-- How an NM that isn't in this file appears, in a few words.
local function appears(nm)
    if nm.kind == 'holder' then
        local first = nm.holders[1]
        return 'from its placeholder' .. (nm.placeholder and ', ' .. nm.placeholder or '') .. (first and (' %03X'):format(first % 4096) or '')
    end
    local detail = nm.detail ~= '' and nm.detail or nil
    if nm.kind == 'own' then return 'it appears by itself' .. (detail and ' ' .. detail or '') end
    if nm.kind == 'item' then return 'you make it appear' .. (detail and ', with ' .. detail or '') end
    if nm.kind == 'quest' then return 'for a quest or mission' .. (detail and ', ' .. detail or '') end
    return detail or 'how it appears is not known'
end

-- The lines of //hunt: your favourites of this area, what you miss from the Adoulin ones and where to get it, the area with the most first,
-- and how many other favourites you have.
function hunt.list(ctx)
    local areas, by_area, pieces, stones, counted = {}, {}, 0, 0, {}
    local all, out, ours, elsewhere_too = mine(ctx.state), {}, 0, 0
    if #all == 0 then return {'You have no favourites. The Hunts page has every NM, or type //hunt add <name>'} end
    for _, nm in ipairs(all) do
        if nm.id then ours = ours + 1
        elseif nm.zone == ctx.zone then out[#out + 1] = ('%s: %s%s: %s.'):format(nm.area, nm.name, nm.at ~= '' and ' (' .. nm.at .. ')' or '', appears(nm))
        else elsewhere_too = elsewhere_too + 1 end
    end
    for _, nm in ipairs(all) do
        for _, id in ipairs(nm.pieces and {nm.pieces[1], nm.pieces[2], nm.stone} or {}) do
            if not yours(id, ctx) then
                local a = by_area[nm.zone]
                if not a then
                    a = {order = #areas, count = 0, had = {}, lines = {}}
                    areas[#areas + 1], by_area[nm.zone] = a, a
                end
                if not a.had[id] then a.had[id], a.count = true, a.count + 1 end
                if not counted[id] then
                    counted[id] = true
                    if id == nm.stone then stones = stones + 1 else pieces = pieces + 1 end
                end
            end
        end
        local missing = hunt.missing(nm, ctx)
        if #missing > 0 then
            local how = nm.placeholder and (', placeholder %s %03X'):format(nm.placeholder, (nm.id - 1) % 4096) or ''
            local lines = by_area[nm.zone].lines
            lines[#lines + 1] = ('%s: %s (%s%s): %s.%s'):format(nm.area, nm.name, nm.at, how, table.concat(missing, ', '), nm.advice and ' ' .. nm.advice or '')
        end
    end
    table.sort(areas, function(a, b)
        if a.count ~= b.count then return a.count > b.count end
        return a.order < b.order
    end)
    if #areas > 0 then
        out[#out + 1] = ('You miss %d pieces and %d Celestites.'):format(pieces, stones)
        for _, a in ipairs(areas) do for _, line in ipairs(a.lines) do out[#out + 1] = line end end
    elseif ours > 0 then out[#out + 1] = 'You have everything these NMs give.' end
    local left = #hunt.LIST - ours
    if ours > 0 and left > 0 then out[#out + 1] = ('%d of the %d Adoulin NMs %s not in your favourites'):format(left, #hunt.LIST, left == 1 and 'is' or 'are') end
    if elsewhere_too > 0 then out[#out + 1] = ('%d more of your favourites %s in other areas. The Hunts page has them all'):format(elsewhere_too, elsewhere_too == 1 and 'is' or 'are') end
    return out
end

-- The NMs of a list with this text in their name, or only the ones with exactly this name.
local function called(list, text)
    local found, exact = {}, {}
    for _, nm in ipairs(list) do
        local name = nm.name:lower()
        if name == text then exact[#exact + 1] = nm end
        if name:find(text, 1, true) then found[#found + 1] = nm end
    end
    return #exact > 0 and exact or found
end

-- //hunt add and //hunt skip: an NM by its name or a part of it. Returns whether it was found, and what to say.
-- To take one out it looks at your favourites, the ones of this area first. To add one: at this area, then at the ones in this file you had left out, then everywhere.
function hunt.pick(ctx, text, on)
    text = text:lower():match('^%s*(.-)%s*$')
    local found, names = {}, {}
    if text == '' then return false, 'Which NM? Give its name' end
    if on then
        local out = {}
        for _, nm in ipairs(hunt.LIST) do if not hunted(nm, ctx) then out[#out + 1] = nm end end
        found = called(of_zone(ctx.zone), text)
        if #found == 0 then found = called(out, text) end
        if #found == 0 then
            local every = {}
            for _, zone in ipairs(nmlist.zones()) do for _, nm in ipairs(of_zone(zone)) do every[#every + 1] = nm end end
            found = called(every, text)
        end
    else
        local near_you = {}
        for _, nm in ipairs(mine(ctx.state)) do if nm.zone == ctx.zone then near_you[#near_you + 1] = nm end end
        found = called(near_you, text)
        if #found == 0 then found = called(mine(ctx.state), text) end
        if #found == 0 then return false, ('None of your favourites is called "%s". Check the name'):format(text) end
    end
    if #found == 0 then return false, ('No NM is called "%s". Check the name'):format(text) end
    if #found > 1 then
        for i = 1, math.min(#found, 8) do names[i] = ('%s (%s)'):format(found[i].name, found[i].area) end
        return false, 'Which one? ' .. table.concat(names, ', ') .. (#found > 8 and (' and %d more'):format(#found - 8) or '')
            .. '. Type more of its name, or go to its area or the Hunts page'
    end
    local nm = found[1]
    hunt.choose(ctx.state, nm.zone, nm.name, on)
    return true, ('%s in %s is %s a favourite'):format(nm.name, nm.area, on and 'now' or 'no longer')
end

-- How an NM comes back, in words that go after "Comes back".
local function comes_back(nm)
    if not nm.placeholder then return ('about %d to %d minutes after it dies'):format(AGAIN / 60, SURE / 60) end
    return ('sometimes when you kill its placeholder, %s %03X%s'):format(nm.placeholder, (nm.id - 1) % 4096,
        nm.wait and (', but not in the first %d minutes after it died'):format(nm.wait) or ('. Nobody knows how soon after it died. Players say after %s'):format(span(SAID, SAID_LAST)))
end

-- When an NM can be back: the first and the last moment. Nothing when that isn't known, or no longer means anything.
-- One with a placeholder has only a first moment: after that it depends on the placeholder.
local function window(nm, ctx)
    local age, died = since(nm.key, ctx), ctx.state.died[nm.key]
    if not age then return end
    if wait(nm) then return age < wait(nm) and died + wait(nm) or nil end
    local from, till = back(nm)
    if from and age < till then return died + from, died + (nm.till or till) end
end

-- The lines of //hunt kills: your kills of your favourites and when the last one was, the latest first.
function hunt.kills(ctx)
    local rows, out = {}, {}
    for i, nm in ipairs(mine(ctx.state)) do
        local k, died = ctx.state.kills[nm.key], ctx.state.died[nm.key]
        local last = k and k.times[1] or died
        if last then
            local words = k and ('%d %s, the last'):format(k.count, k.count == 1 and 'kill' or 'kills') or 'no kills. AutoPilot saw it die'
            rows[#rows + 1] = {last, i, ('%s: %s on %s (%s)'):format(nm.name, words, os.date('%d %b at %H:%M', last), ago(ctx.date - last))}
        end
    end
    if #rows == 0 then return {'You have killed none of your favourites since AutoPilot started counting'} end
    table.sort(rows, function(a, b)
        if a[1] ~= b[1] then return a[1] > b[1] end
        return a[2] < b[2]
    end)
    for i, r in ipairs(rows) do out[i] = r[3] end
    return out
end

-- Your own kills in a row for the Hunts page.
local function add_kills(r, nm, ctx)
    local k = not untimed(ctx) and ctx.state.kills[nm.key]
    r.killed, r.count, r.kills = not untimed(ctx) and ctx.state.died[nm.key] or nil, k and k.count or 0, json.list({})
    for i, t in ipairs(k and k.times or {}) do r.kills[i] = t end
    r.from, r.till = window(nm, ctx)
    return r
end

-- For the Hunts page: the news of the NMs that aren't in this file. Only your favourites and the ones that died while you were near, as the page has the rest.
function hunt.others(ctx)
    local rows, have = {}, {}
    local function add(nm)
        if not nm or have[nm.key] then return end
        have[nm.key] = true
        local words, colour = hunt.status(nm, ctx)
        rows[#rows + 1] = add_kills({key = nm.key, words = words, colour = colour}, nm, ctx)
    end
    for _, nm in ipairs(mine(ctx.state)) do if nm.ids then add(nm) end end
    for key in pairs(untimed(ctx) and {} or ctx.state.died) do if key:find('/', 1, true) then add(nmlist.get(key)) end end
    return rows
end

-- For the Hunts page: every Adoulin area with its NMs, what is known about them and whether you hunt them.
-- gives has no have until your bags were read. killed: when it last died, whoever did it. count and kills: only your own.
function hunt.areas(ctx)
    local areas = {}
    for _, nm in ipairs(hunt.LIST) do
        local a = areas[#areas]
        if not a or a.zone ~= nm.zone then
            a = {zone = nm.zone, name = nm.area, nms = {}}
            areas[#areas + 1] = a
        end
        local words, colour = hunt.status(nm, ctx)
        local r = add_kills({key = nm.key, name = nm.name, at = nm.at, back = comes_back(nm), advice = nm.advice, chest = nm.chest, on = hunted(nm, ctx),
            words = words, colour = colour, gives = {}}, nm, ctx)
        for i, id in ipairs({nm.pieces[1], nm.pieces[2], nm.stone}) do
            r.gives[i] = {name = ctx.name(id)}
            if ctx.have then r.gives[i].have = yours(id, ctx) == true end
        end
        a.nms[#a.nms + 1] = r
    end
    return areas
end

-- //hunt got and //hunt miss, for what your bags can't tell. Returns whether something changed, and what to say.
function hunt.mark(ctx, text, got)
    text = text:lower():match('^%s*(.-)%s*$')
    local found, had = {}, {}
    for _, nm in ipairs(hunt.LIST) do
        for _, id in ipairs({nm.pieces[1], nm.pieces[2], nm.stone}) do
            local name = ctx.name(id):lower()
            if not had[id] and text ~= '' and name:find(text, 1, true) then
                had[id] = true
                if name == text or name == 'celestite (' .. text .. ')' then
                    found = {id}
                    break
                end
                found[#found + 1] = id
            end
        end
        if #found == 1 and (ctx.name(found[1]):lower() == text or ctx.name(found[1]):lower() == 'celestite (' .. text .. ')') then break end
    end
    if #found == 0 then return false, ('None of these NMs gives "%s". Check the name'):format(text) end
    if #found > 1 then
        local names = {}
        for i, id in ipairs(found) do names[i] = ctx.name(id) end
        return false, 'Which one? ' .. table.concat(names, ', ')
    end
    local id, name = found[1], ctx.name(found[1])
    if not got and ctx.have[id] then return false, name .. ' is in your bags' end
    ctx.state.had[tostring(id)] = got or nil
    return true, got and name .. ' counts as yours' or name .. ' counts as missing'
end

return hunt
