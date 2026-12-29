-- The hunt helper: the NMs in the Adoulin areas that leave a Treasure Box or a Treasure Chest. When they can be back, which enemy is their placeholder,
-- what you still miss from them, and your keys. This only decides what to say: displays/hunt/hunt.lua reads the game and shows it.
-- The names and numbers are from the game's own files. The places, the times and what each one gives are what players wrote on wiki.ffo.jp.
local json = require('lib/json')
local hunt = {ADOULIN = 256, BOX_KEY = 1065, CHEST_KEY = 1066, CHEST = 180} -- where Shabi sells the keys, the keys, and seconds a box or chest stays

local AGAIN, SURE = 17 * 60, 20 * 60   -- a timed NM can be back after the first, and should be after the second
local PLACEHOLDER = 180                -- seconds until a placeholder is back
local FORGET = 3 * 3600                -- a timed NM that died longer ago: anything can have happened since
local SEEN = 30 * 60                   -- one you saw alive should still be up this long
local SAME = 60                        -- seconds in which a second message is about the same kill
local TIMES = 10                       -- kill times to keep for each NM. The count goes on
local BODY = 10                        -- seconds a dead one still lies there
local AWAY = 300                       -- out of sight this long, and it is worth saying again that it is here
local DAY = 24 * 60                    -- minutes in Vana'diel. Each takes 2.4 seconds

local STONES = {Regen = 30726, Refresh = 30727, Casting = 30728, ['Store TP'] = 30729, Counter = 30732, Inhibit = 30733, Velocity = 30734, Grit = 30737,
    Stalwart = 30738, Sustain = 30742, Fervor = 30745, Conceal = 30746, Might = 30747}

-- zone, its name, then its NMs: name, number in that zone, placeholder or false, where, two pieces, Celestite, and for some: minutes until its placeholder can
-- bring it again, and advice. The placeholder is one certain enemy: the one right before the NM in the game's list.
local AREAS = {
    {258, 'Rala Waterways', {'Stoneskin Slime', 0x025, false, 'D-8/D-9', 24317, 24327, 'Conceal'},
        {'Resilient Slug', 0x057, 'New Moon Bats', 'L-6/L-7', 24317, 24337, 'Inhibit', 30}},
    {268, 'Sih Gates', {'Bruteforce Lyngbakr', 0x01F, false, 'H-8', 24345, 24347, 'Conceal'},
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
        local nm = {zone = area[1], area = area[2], name = x[1], id = 0x1000000 + area[1] * 4096 + x[2], placeholder = x[3] or nil, at = x[4], pieces = {x[5], x[6]},
            stone = STONES[x[7]], wait = x[8], advice = x[9], chest = area[1] >= 260 and area[1] <= 267 and 'Treasure Box' or 'Treasure Chest'}
        hunt.LIST[#hunt.LIST + 1], who[nm.id] = nm, nm
        if nm.placeholder then who[nm.id - 1] = nm end
    end
end

------------------------------------------------------------------ what it remembers

-- From what was in the file, whatever that was. died and sold: [id] = date, had: [item id] = true, skip: [id] = true for the NMs you left out,
-- kills: [id] = {count, times = the last ones, the newest first} for the NMs you or your party killed.
-- seen is only kept until you reload.
function hunt.state(raw)
    raw = type(raw) == 'table' and raw or {}
    local s = {died = {}, sold = {}, had = {}, skip = {}, kills = {}, seen = {}}
    for _, part in ipairs({'died', 'sold', 'had'}) do
        for id, v in pairs(type(raw[part]) == 'table' and raw[part] or {}) do
            if type(id) == 'string' and tonumber(id) and type(v) == (part == 'had' and 'boolean' or 'number') then s[part][id] = v end
        end
    end
    for id, v in pairs(type(raw.skip) == 'table' and raw.skip or {}) do
        local nm = type(id) == 'string' and v == true and who[tonumber(id)]
        if nm and id == tostring(nm.id) then s.skip[id] = true end
    end
    for id, v in pairs(type(raw.kills) == 'table' and raw.kills or {}) do
        local nm, times = type(id) == 'string' and who[tonumber(id)], {}
        for _, t in ipairs(type(v) == 'table' and type(v.times) == 'table' and v.times or {}) do
            if type(t) == 'number' and #times < TIMES then times[#times + 1] = t end
        end
        if nm and id == tostring(nm.id) and #times > 0 then s.kills[id] = {count = math.max(type(v.count) == 'number' and v.count or 0, #times), times = times} end
    end
    return s
end

-- Whether you hunt an NM: all of them, until you leave one out.
local function hunted(nm, ctx) return not ctx.state.skip[tostring(nm.id)] end

-- Puts an NM in your hunt or leaves it out, or all of an area without a name. False if there is no such NM.
function hunt.choose(state, zone, name, on)
    local found = false
    for _, nm in ipairs(hunt.LIST) do
        if nm.zone == zone and (name == nil or nm.name == name) then state.skip[tostring(nm.id)], found = not on or nil, true end
    end
    return found
end

-- Whether it is one of the NMs, by its id.
function hunt.is(id) return who[id] ~= nil and who[id].id == id end

-- Something died. ours: you or your party killed it. True if it was one of the NMs or a placeholder.
function hunt.died(state, id, date, ours)
    local nm, key = who[id], tostring(id)
    if not nm then return false end
    if ours and id == nm.id then
        local k = state.kills[key] or {count = 0, times = {}}
        if not k.times[1] or math.abs(date - k.times[1]) >= SAME then
            k.count = k.count + 1
            table.insert(k.times, 1, date)
            k.times[TIMES + 1] = nil
            state.kills[key] = k
        end
    end
    state.died[tostring(id)] = date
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

local function yours(id, ctx) return ctx.have[id] or ctx.state.had[tostring(id)] end

-- The names of what you still miss from an NM.
function hunt.missing(nm, ctx)
    local list = {}
    for _, id in ipairs({nm.pieces[1], nm.pieces[2], nm.stone}) do if not yours(id, ctx) then list[#list + 1] = ctx.name(id) end end
    return list
end

------------------------------------------------------------------ where it is

local function clock(seconds) return ('%d:%02d'):format(math.floor(seconds / 60), seconds % 60) end
local function since(id, ctx) -- seconds since it died, or nil
    local died = ctx.state.died[tostring(id)]
    return died and math.max(0, ctx.date - died)
end
local function near(id, ctx) return (since(id, ctx) or BODY) >= BODY and ctx.near[id] or nil end

-- Notes the NMs that are near you now.
function hunt.look(ctx)
    for _, nm in ipairs(hunt.LIST) do if near(nm.id, ctx) then ctx.state.seen[tostring(nm.id)] = ctx.date end end
end

-- What to say about an NM, and its colour: 'near', 'due' or 'wait'.
function hunt.status(nm, ctx)
    local age, seen = since(nm.id, ctx), ctx.state.seen[tostring(nm.id)]
    if near(nm.id, ctx) then return 'here, ' .. near(nm.id, ctx), 'near' end
    if seen and ctx.date - seen < SEEN and seen > (ctx.state.died[tostring(nm.id)] or 0) then return 'should be up', 'due' end
    if nm.placeholder then
        if nm.wait and age and age < nm.wait * 60 then return 'can come again in ' .. clock(nm.wait * 60 - age), 'wait' end
        if near(nm.id - 1, ctx) then return 'placeholder here, ' .. near(nm.id - 1, ctx), 'near' end
        local gone = since(nm.id - 1, ctx)
        if gone and gone < PLACEHOLDER then return 'placeholder back in ' .. clock(PLACEHOLDER - gone), 'wait' end
        return 'kill the placeholder', 'due'
    end
    if not age or age >= FORGET then return 'time not known', 'wait' end
    if age < AGAIN then return 'back in about ' .. clock(AGAIN - age), 'wait' end
    return age < SURE and 'any time now' or 'should be up', 'due'
end

-- Seconds a box or chest is still there, or nil.
local function chest_left(nm, ctx)
    local age = nm.zone == ctx.zone and since(nm.id, ctx)
    return age and age < hunt.CHEST and hunt.CHEST - age or nil
end

------------------------------------------------------------------ what you see

local function key_line(ctx)
    local function key(id)
        if ctx.have[id] then return 'yes' end
        local left = (ctx.state.sold[tostring(id)] or 0) - ctx.date
        return left > 0 and ('no (sold again in %s)'):format(clock(left)) or 'no'
    end
    return ('Keys  Box %s, Chest %s'):format(key(hunt.BOX_KEY), key(hunt.CHEST_KEY))
end

-- Lines with the columns under each other. rows: {name, place, words, colour, more = a line under it}
local function columns(rows, out)
    local a, b = 0, 0
    for _, r in ipairs(rows) do a, b = math.max(a, #r[1]), math.max(b, #r[2]) end
    for _, r in ipairs(rows) do
        out[#out + 1] = {(' %-' .. a .. 's  %-' .. b .. 's  %s'):format(r[1], r[2], r[3]), r[4]}
        if r.more then out[#out + 1] = {'   ' .. r.more} end
    end
end

-- Seconds after its death that an NM stays under Elsewhere. The August ones with a placeholder have no wait, so there is nothing to count.
local function elsewhere_for(nm) return nm.wait and (nm.wait + 10) * 60 or nm.placeholder and 0 or 1800 end

-- The box as {text, colour} for each line, or nil when there is nothing to show.
function hunt.box(ctx)
    local chests, here, others, all = {}, {}, {}, 0
    for _, nm in ipairs(hunt.LIST) do
        local yes = hunted(nm, ctx)
        local left, missing, age = yes and chest_left(nm, ctx), yes and hunt.missing(nm, ctx) or {}, since(nm.id, ctx)
        if left then chests[#chests + 1] = {('%s  %s left'):format(nm.chest, clock(left)), 'due'} end
        if #missing > 0 then
            all = all + #missing
            local words, colour = hunt.status(nm, ctx)
            if nm.zone == ctx.zone then here[#here + 1] = {nm.name, nm.at, words, colour, more = table.concat(missing, ', ')}
            elseif ctx.elsewhere and age and age < elsewhere_for(nm) then others[#others + 1] = {nm.name, nm.area, words, colour} end
        end
    end
    if #chests + #here + #others == 0 and not (ctx.zone == hunt.ADOULIN and all > 0) then return end
    local out = {{'Hunt: ' .. ctx.area}}
    for _, line in ipairs(chests) do out[#out + 1] = line end
    columns(here, out)
    if #others > 0 then out[#out + 1] = {'Elsewhere'} end
    columns(others, out)
    out[#out + 1] = {key_line(ctx)}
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

-- The same with what the box says about each. missing is left out until your bags were read. One you are done with is there too.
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
    return rows
end

-- What is new, for chat. told is a table it keeps: here[id] = when you last had it near you, back[id] and chest[id] = the death it was about, used = when you last used a key.
function hunt.news(ctx, told)
    told.here, told.back, told.chest = told.here or {}, told.back or {}, told.chest or {}
    local lines = {}
    for _, nm in ipairs(hunt.LIST) do
        local id, age, wanted = nm.id, since(nm.id, ctx), hunted(nm, ctx) and #hunt.missing(nm, ctx) > 0
        local died = age and ctx.state.died[tostring(id)]
        if near(id, ctx) then
            local last = told.here[id]
            if wanted and (not last or ctx.date - last > AWAY or died and died >= last) then lines[#lines + 1] = ('%s is %s.'):format(nm.name, (hunt.status(nm, ctx))) end
            told.here[id] = ctx.date
        elseif wanted and died and not nm.placeholder and age >= AGAIN and age < SURE and told.back[id] ~= died and (told.here[id] or 0) <= died then
            told.back[id] = died
            lines[#lines + 1] = ('%s can be back any time now, in %s (%s).'):format(nm.name, nm.area, nm.at)
        end
        local left = hunted(nm, ctx) and chest_left(nm, ctx)
        if left and left <= 60 and told.chest[id] ~= died then
            told.chest[id] = died
            if (told.used or 0) < died then lines[#lines + 1] = ('the %s goes away in 1 minute.'):format(nm.chest) end
        end
    end
    return lines
end

-- The lines of //hunt: what you miss and where to get it, the area with the most first. Only what you hunt.
function hunt.list(ctx)
    local areas, by_area, pieces, stones, counted = {}, {}, 0, 0, {}
    local mine = {}
    for _, nm in ipairs(hunt.LIST) do if hunted(nm, ctx) then mine[#mine + 1] = nm end end
    local out_of = #hunt.LIST - #mine
    if #mine == 0 then return {('You left out all %d NMs. //hunt add <name> puts one back'):format(out_of)} end
    local rest = out_of > 0 and ('%d of the NMs %s not in your hunt. The Hunts page shows which.'):format(out_of, out_of == 1 and 'is' or 'are')
    for _, nm in ipairs(mine) do
        for _, id in ipairs({nm.pieces[1], nm.pieces[2], nm.stone}) do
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
    if #areas == 0 then return {'You have everything these NMs give.', rest or nil} end
    table.sort(areas, function(a, b)
        if a.count ~= b.count then return a.count > b.count end
        return a.order < b.order
    end)
    local out = {('You miss %d pieces and %d Celestites.'):format(pieces, stones)}
    for _, a in ipairs(areas) do for _, line in ipairs(a.lines) do out[#out + 1] = line end end
    out[#out + 1] = rest or nil
    return out
end

-- //hunt add and //hunt skip: an NM by its name or a part of it. Returns whether it was found, and what to say.
function hunt.pick(ctx, text, on)
    text = text:lower():match('^%s*(.-)%s*$')
    local found, names = {}, {}
    for _, nm in ipairs(hunt.LIST) do
        if nm.name:lower() == text then
            found = {nm}
            break
        end
        if text ~= '' and nm.name:lower():find(text, 1, true) then found[#found + 1] = nm end
    end
    if #found == 0 then return false, ('None of these NMs is called "%s". Check the name'):format(text) end
    if #found > 1 then
        for i, nm in ipairs(found) do names[i] = nm.name end
        return false, 'Which one? ' .. table.concat(names, ', ')
    end
    local nm = found[1]
    hunt.choose(ctx.state, nm.zone, nm.name, on)
    return true, ('%s in %s is %s your hunt'):format(nm.name, nm.area, on and 'in' or 'not in')
end

-- How an NM comes back, in words that go after "Comes back".
local function comes_back(nm)
    if not nm.placeholder then return ('about %d to %d minutes after it dies'):format(AGAIN / 60, SURE / 60) end
    return ('sometimes when you kill its placeholder, %s %03X%s'):format(nm.placeholder, (nm.id - 1) % 4096,
        nm.wait and (', but not in the first %d minutes after it died'):format(nm.wait) or '. Nobody knows how soon after it died')
end

-- When an NM can be back: the first and the last moment. Nothing when that isn't known, or no longer means anything.
-- One with a placeholder has only a first moment: after that it depends on the placeholder.
local function window(nm, ctx)
    local age, died = since(nm.id, ctx), ctx.state.died[tostring(nm.id)]
    if not age then return end
    if nm.wait then return age < nm.wait * 60 and died + nm.wait * 60 or nil end
    if not nm.placeholder and age < SURE then return died + AGAIN, died + SURE end
end

local function ago(seconds)
    local m = math.floor(math.max(0, seconds) / 60)
    if m < 60 then return m .. ' min ago' end
    if m < 1440 then return math.floor(m / 60) .. ' h ago' end
    return m < 2880 and '1 day ago' or math.floor(m / 1440) .. ' days ago'
end

-- The lines of //hunt kills: your kills of the NMs you hunt and when the last one was, the latest first.
function hunt.kills(ctx)
    local rows, out = {}, {}
    for i, nm in ipairs(hunt.LIST) do
        local k, died = ctx.state.kills[tostring(nm.id)], ctx.state.died[tostring(nm.id)]
        local last = k and k.times[1] or died
        if last and hunted(nm, ctx) then
            local words = k and ('%d %s, the last'):format(k.count, k.count == 1 and 'kill' or 'kills') or 'no kills. AutoPilot saw it die'
            rows[#rows + 1] = {last, i, ('%s: %s on %s (%s)'):format(nm.name, words, os.date('%d %b at %H:%M', last), ago(ctx.date - last))}
        end
    end
    if #rows == 0 then return {'You have killed none of the NMs you hunt since AutoPilot started counting'} end
    table.sort(rows, function(a, b)
        if a[1] ~= b[1] then return a[1] > b[1] end
        return a[2] < b[2]
    end)
    for i, r in ipairs(rows) do out[i] = r[3] end
    return out
end

-- For the Hunts page: every area with its NMs, what is known about them and whether you hunt them.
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
        local r = {name = nm.name, at = nm.at, back = comes_back(nm), advice = nm.advice, chest = nm.chest, on = hunted(nm, ctx), words = words, colour = colour,
            killed = ctx.state.died[tostring(nm.id)], count = 0, kills = json.list({}), gives = {}}
        r.from, r.till = window(nm, ctx)
        local k = ctx.state.kills[tostring(nm.id)]
        if k then
            r.count = k.count
            for i, t in ipairs(k.times) do r.kills[i] = t end
        end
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
