-- What you are really wearing, for the damage log (lib/damagelog.lua): each different outfit once, with a short id, in data/damage/NAME_outfits.tsv.
-- The game is told about gear before it is on, and what Windower reads from the game can be a moment behind. So there are two answers here:
--   outfits.now()    what the game said you have on. Right for swings, shots, spells and pets, as those count the gear at the moment they land.
--   outfits.asked()  the same with what was just asked for on top. Right for a weaponskill or ability at the moment it is sent,
--                    as its gear goes out just before it.
-- The id comes from what is in the outfit, so the same outfit has the same id on another PC.
-- Columns of the file: id, first worn, then one for each slot in the order of SLOTS: the item, and [its augments, path and rank].
local res = require('resources')
local extdata = require('extdata')
local outfits = {MOST = 5e6} -- bytes, then it starts over and keeps the last one as .old
outfits.SLOTS = {'main', 'sub', 'range', 'ammo', 'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist',
    'left_ear', 'right_ear', 'left_ring', 'right_ring', 'back'}
outfits.HEAD = 'id\tfirst worn\t' .. table.concat(outfits.SLOTS, '\t') .. '\n'

local QUIET = 2   -- seconds without a change before the game's own list is right again
local LOOK = 1    -- seconds between two looks at it
local COMES = 3   -- seconds in which gear that was asked for should be on
local OTHER_NAMES = {ranged = 'range', ear1 = 'left_ear', ear2 = 'right_ear', lear = 'left_ear', rear = 'right_ear', learring = 'left_ear',
    rearring = 'right_ear', ring1 = 'left_ring', ring2 = 'right_ring', lring = 'left_ring', rring = 'right_ring'}
local OTHER_SIDE = {left_ear = 'right_ear', right_ear = 'left_ear', left_ring = 'right_ring', right_ring = 'left_ring'}
local AT = {} -- AT[slot name] = its place in SLOTS. The game counts them from 0
for i, slot in ipairs(outfits.SLOTS) do AT[slot] = i end

local on, wanted = nil, {}     -- on[place] = where the item is, bag * 256 + its place there, or 0. wanted[place] = {where, when it was asked for}
local changed, looked = 0, nil -- when gear last changed, and when the game's own list was read
local read = {}                -- read[wheres] = what is there, until your bags change
local owner, known, pieces = nil, {}, {} -- known[id] = its text, pieces[id] = its items by place
local names, names_of = {}, nil          -- the set names worked out so far, and which sets those are from

function outfits.forget()
    on, wanted, read, changed, looked = nil, {}, {}, 0, nil
    owner, known, pieces, names, names_of = nil, {}, {}, {}, nil
end

------------------------------------------------------------------ what is on

local function from_game()
    local e = windower.ffxi.get_items('equipment')
    if not e or not e.main then return end
    local list = {}
    for i, slot in ipairs(outfits.SLOTS) do
        local at = e[slot] or 0
        list[i] = at > 0 and (e[slot .. '_bag'] or 0) * 256 + at or 0
    end
    return list
end

-- Call this often.
function outfits.look(now)
    if on and (looked and now - looked < LOOK and now >= looked or now - changed < QUIET and now >= changed) then return end
    looked = now
    on = from_game() or on
end

-- The game says what is on now, or that your bags changed.
function outfits.incoming(id, data, now)
    if id == 0x050 then
        local at, place, bag = data:byte(5), (data:byte(6) or 99) + 1, data:byte(7) or 0
        if not at or not outfits.SLOTS[place] then return end
        on = on or from_game() or {}
        on[place], changed = at > 0 and bag * 256 + at or 0, now
        return place, on[place]
    elseif id >= 0x01D and id <= 0x020 then read = {} end
end

-- Gear that is asked for, by GearSwap or by hand. heard(place, where) is told each piece.
function outfits.outgoing(id, data, now, heard)
    local function ask(at)
        local item, place, bag = data:byte(at), (data:byte(at + 1) or 99) + 1, data:byte(at + 2) or 0
        if item and outfits.SLOTS[place] then
            wanted[place], changed = {item > 0 and bag * 256 + item or 0, now}, now
            if heard then heard(place, wanted[place][1]) end
        end
    end
    if id == 0x050 then ask(5)
    elseif id == 0x051 then for i = 0, math.min(data:byte(5) or 0, 16) - 1 do ask(9 + i * 4) end end
end

local function copy(list)
    local t = {}
    for i = 1, 16 do t[i] = list and list[i] or 0 end
    return t
end
function outfits.now() return copy(on or from_game()) end
function outfits.asked(now)
    local t = outfits.now()
    for place, w in pairs(wanted) do if now - w[2] < COMES and now >= w[2] then t[place] = w[1] end end
    return t
end

------------------------------------------------------------------ writing them down

local function clean(text) return (tostring(text):gsub('[%c\127]', ' '):gsub('[\128-\255]', '?')) end

-- One item with what makes this copy different. Who made it is not written down, as that is a player's name.
local function piece(where)
    local item = where > 0 and windower.ffxi.get_items(math.floor(where / 256), where % 256)
    local r = item and res.items[item.id]
    if not r then return {text = ''} end
    local ok, more = pcall(extdata.decode, item)
    more = ok and type(more) == 'table' and more or {}
    local augments = {}
    for _, a in pairs(type(more.augments) == 'table' and more.augments or {}) do
        if type(a) == 'string' and a ~= 'none' and a ~= '' then augments[#augments + 1] = a end
    end
    table.sort(augments)
    local extra = table.concat(augments, ', ')
    if more.path and not extra:find('Path', 1, true) then extra = extra .. (extra ~= '' and ', ' or '') .. 'Path ' .. tostring(more.path) end
    if (tonumber(more.rank) or 0) > 0 then extra = extra .. (extra ~= '' and ', ' or '') .. 'Rank ' .. more.rank end
    return {name = r.en:lower(), long = r.enl and r.enl:lower(), augments = more.augments, text = clean(r.en .. (extra ~= '' and ' [' .. extra .. ']' or ''))}
end

-- The name of the item at a place in your bags, with its augments. For the gear log (lib/gearlog.lua).
function outfits.name(where) return piece(where).text end

local LETTERS = '0123456789abcdefghijklmnopqrstuvwxyz'
local function short(text) -- the same text always gives the same 7 letters
    local n, out = 7, ''
    for i = 1, #text do n = (n * 65599 + text:byte(i)) % 4294967291 end
    for _ = 1, 7 do
        local d = n % 36
        out, n = LETTERS:sub(d + 1, d + 1) .. out, (n - d) / 36
    end
    return out
end

local function path(name) return windower.addon_path .. 'data/damage/' .. name .. '_outfits.tsv' end
local function add(line)
    local id, text = line:match('^(%w+)\t[^\t]*\t(.*)$')
    if not id or id == 'id' then return end
    known[id] = text
end
local function open(name)
    if owner ~= name then
        owner, known, pieces, names, read = name, {}, {}, {}, {}
        for _, file in ipairs({path(name) .. '.old', path(name)}) do
            local f = io.open(file, 'rb')
            if f then
                for line in ((f:read('*a') or '')):gmatch('([^\n]*)\n') do add(line) end
                f:close()
            end
        end
    end
end

local function write(name, id, text)
    windower.create_dir(windower.addon_path .. 'data/damage')
    local f = io.open(path(name), 'ab')
    if not f then return end
    local size = f:seek('end')
    if size > outfits.MOST then
        f:close()
        os.remove(path(name) .. '.old')
        os.rename(path(name), path(name) .. '.old')
        known = {[id] = text} -- the others are written again when you wear them again
        f, size = io.open(path(name), 'ab'), 0
        if not f then return end
    end
    if size == 0 then f:write(outfits.HEAD) end
    f:write(id, '\t', os.date('%Y-%m-%d %H:%M:%S'), '\t', text, '\n')
    f:close()
    return true
end

-- The id of what now() or asked() gave. It writes down an outfit it has not seen before.
function outfits.id(name, list)
    open(name)
    local key = table.concat(list, ',')
    if read[key] and known[read[key]] then return read[key] end
    local items, texts = {}, {}
    for i = 1, 16 do items[i] = piece(list[i]) texts[i] = items[i].text end
    local text = table.concat(texts, '\t')
    local id = short(text)
    while known[id] and known[id] ~= text do id = short(id .. text) end
    if not known[id] then
        if write(name, id, text) then known[id] = text end
    end
    read[key], pieces[id] = id, items
    return id
end

-- What is in the outfit with this id, by slot: for the page. Or nil.
function outfits.of(name, id)
    open(name)
    if not known[id] then return end
    local out, i = {}, 0
    for text in (known[id] .. '\t'):gmatch('([^\t]*)\t') do i = i + 1 if outfits.SLOTS[i] and text ~= '' then out[outfits.SLOTS[i]] = text end end
    return out
end

------------------------------------------------------------------ the name of the GearSwap set

local function slot_of(key) return type(key) == 'string' and (AT[key] and key or OTHER_NAMES[key]) or nil end

local function is_on(entry, p)
    local name = type(entry) == 'table' and entry.name or entry
    if type(name) ~= 'string' then return false end
    name = name:lower()
    if name == 'empty' then return not p.name end
    if name ~= p.name and name ~= p.long then return false end
    local wants = type(entry) == 'table' and (entry.augments or entry.augment and {entry.augment})
    if not wants or #wants == 0 then return true end
    local ok, fits = pcall(extdata.compare_augments, wants, p.augments)
    if ok and fits then return true end
    for _, w in ipairs(wants) do if not tostring(w):lower():find('^path') then return false end end -- a path is not one of the augments of the item
    return ok
end

-- How many pieces of this set are in the outfit, and how many are not.
local function count(set, items)
    local yes, no = 0, 0
    for key, entry in pairs(set) do
        local slot = slot_of(key)
        if slot then
            local other = OTHER_SIDE[slot]
            if is_on(entry, items[AT[slot]]) or other and is_on(entry, items[AT[other]]) then yes = yes + 1 else no = no + 1 end
        end
    end
    return yes, no
end

-- Of two sets with the same gear in them, the one to name. Job files make others from the idle and fighting sets, so those two go first.
local function better_name(a, b)
    local base_a, base_b = a:find('^Idle') or a:find('^OffenseMode'), b:find('^Idle') or b:find('^OffenseMode')
    if not base_a ~= not base_b then return base_a ~= nil end
    if #a ~= #b then return #a < #b end
    return a < b
end

-- The set of the job file that is most like this outfit, like 'WS.Savage Blade' or 'WS.Savage Blade (2 other)', or ''.
-- GearSwap lays several sets on top of each other and doesn't say which, so this is worked out. what and first say what you did: the
-- weaponskill or spell, and the kind of set for it, like WS.
function outfits.set_name(id, what, first, sets)
    local items = pieces[id]
    if type(sets) ~= 'table' or not items then return '' end
    if names_of ~= sets then names, names_of = {}, sets end
    local key = id .. what .. '\t' .. first
    if names[key] then return names[key] end
    local best, score, others = '', nil, 0
    local inside = {}
    local function look(set, at, depth)
        if inside[set] or depth > 6 then return end
        inside[set] = true
        local yes, no = 0, 0
        if at ~= '' then yes, no = count(set, items) end
        if yes >= 3 and no <= 2 then
            local s = yes - 3 * no + (what ~= '' and at:lower():find(what:lower(), 1, true) and 4 or 0) + (at:sub(1, #first) == first and 4 or 0)
            if not score or s > score or s == score and better_name(at, best) then best, score, others = at, s, no end
        end
        for k, v in pairs(set) do
            if type(k) == 'string' and type(v) == 'table' and not slot_of(k) and k ~= 'goals' then look(v, at == '' and k or at .. '.' .. k, depth + 1) end
        end
        inside[set] = nil
    end
    look(sets, '', 0)
    names[key] = clean(others > 0 and ('%s (%d other)'):format(best, others) or best)
    return names[key]
end

return outfits
