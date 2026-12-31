-- Everything in the game's two currency menus, and your gil: how much you have, and what came in and went out each day, for the Currencies page.
-- It asks the game for them the way the menu itself does, now and then, and also reads along when you open that menu.
-- Each character has its own, in data/NAME_currencies.json. Gil is in lib/purse.lua, which the diary counts too.
local json = require('lib/json')
local files = require('lib/files')
local purse = require('lib/purse')
local currencies = {KEEP = 400} -- days on which one changed

local MENUS = {{ask = 0x10F, answer = 0x113}, {ask = 0x115, answer = 0x118}} -- the two currency menus
local EVERY = 600  -- seconds between two times it asks by itself
local SOON = 60    -- never sooner than this, also when the page is open or you zone all the time
local SETTLE = 15  -- seconds after you log in or zone before it asks
local APART = 3    -- seconds between the two menus
local EVENT = 4    -- your status while you talk to somebody or watch a cutscene. It asks nothing then
local SIZE = {['signed int'] = 4, ['unsigned int'] = 4, ['signed short'] = 2, ['unsigned short'] = 2, ['signed char'] = 1, ['unsigned char'] = 1, char = 1}

-- Where each one is on the page: the first group with a word that is in its name. What fits none is in OTHER.
local OTHER = 'Points and rewards'
local GROUPS = {
    {'Endgame', 'Gallimaufry', 'Mog Segments', 'Temenos Units', 'Apollyon Units', 'Domain Points', 'Hallmarks', 'Badges of Gallantry', 'Escha', 'Potpourri', 'Rems Tale'},
    {'Abyssea and Voidwatch', 'Cruor', 'Resistance Credits', 'Dominion Notes', 'Traverser Stones', 'Voidstones'},
    {'Seals and crests', 'Seals', 'Crests', 'Beastcoins'},
    {'Assault and Nyzul', 'Assault Points', 'Imperial', 'Nyzul', 'Therion Ichor', 'Zeni', 'Echelon'},
    {'Guilds and crafting', 'Guild Points', 'Crafter Points', 'Fewell', 'Cinders'},
    {'Crystals and spheres', 'Crystals', ' Set$'},
    {'Adoulin', 'Bayld', 'Kinetic Units', 'Imprimaturs', 'Canteens', 'Obsidian', 'Wings Stored', 'Plasm', 'Stones ', 'Research Marks', 'Reclamation'},
}
local function group_of(name)
    for _, g in ipairs(GROUPS) do for i = 2, #g do if name:find(g[i]) then return g[1] end end end
    return OTHER
end

local owner, mine          -- whose they are, and {since, at = {when each menu came}, days = {[name] = {{date, have, got, spent}, the oldest first}}}
local asked, second_at     -- when it last asked for the first menu, and when to ask for the second
local settled, place = 0, nil
local wanted = false       -- the page is open and would like newer numbers
local gil                  -- {name, how much} at the last look, while the diary is not counting it

local function path(name) return windower.addon_path .. 'data/' .. name .. '_currencies.json' end
local function good(d) return type(d) == 'table' and type(d[1]) == 'string' and type(d[2]) == 'number' and type(d[3]) == 'number' and type(d[4]) == 'number' end
local function load(name)
    if name == owner then return mine end
    local saved = files.read_json(path(name))
    owner, mine = name, {since = type(saved.since) == 'string' and saved.since or nil, at = {}, days = {}}
    for i = 1, #MENUS do mine.at[i] = type(saved.at) == 'table' and tonumber(saved.at[i]) or 0 end
    for key, list in pairs(type(saved.days) == 'table' and saved.days or {}) do
        local days = json.list({})
        for _, d in ipairs(type(list) == 'table' and list or {}) do if good(d) then days[#days + 1] = json.list(d) end end
        if #days > 0 then mine.days[key] = days end
    end
    return mine
end

-- The names and numbers in one of the two answers, in the order of the menu. Windower's own list of packets says where each one is.
local function read(id, data)
    local out, at = {}, 5
    for _, field in ipairs(require('packets').raw_fields.incoming[id] or {}) do
        local size = SIZE[field.ctype] or tonumber(field.ctype:match('^data%[(%w+)%]$'))
        if not size or at + size - 1 > #data then break end -- nobody knows where the next one is, or the game didn't send it
        if SIZE[field.ctype] and field.label:sub(1, 1) ~= '_' then
            local n = 0
            for i = at + size - 1, at, -1 do n = n * 256 + data:byte(i) end
            if field.ctype:find('^signed') and n >= 256 ^ size / 2 then n = n - 256 ^ size end
            out[#out + 1] = {field.label, n}
        end
        at = at + size
    end
    return out
end

-- One of the two menus came. time is the time of day in seconds.
function currencies.incoming(id, data, name, time)
    local menu = id == MENUS[1].answer and 1 or id == MENUS[2].answer and 2
    if not menu then return end
    local list = read(id, data)
    if #list == 0 then return end
    local all, today, news = load(name), os.date('%Y-%m-%d', time), false
    for _, x in ipairs(list) do
        local key, n = x[1], x[2]
        local days = all.days[key]
        local last = days and days[#days]
        if not days then -- the first look: what you had already was not earned today
            all.days[key], news = json.list({json.list({today, n, 0, 0})}), true
        elseif last[2] ~= n then
            local more = n - last[2]
            if last[1] ~= today then
                last = json.list({today, 0, 0, 0})
                days[#days + 1] = last
                if #days > currencies.KEEP then table.remove(days, 1) end
            end
            last[2], news = n, true
            if more > 0 then last[3] = last[3] + more else last[4] = last[4] - more end
        end
    end
    all.since, all.at[menu] = all.since or today, time
    if news then files.write(path(name), json.encode({since = all.since, at = json.list(all.at), days = all.days})) end
end

-- Your gil, when the diary is off. With the diary on that one counts it, and sees each time it changes.
local function count_gil(name)
    if require('lib/everyjob').on('diary') then gil = nil return end
    local bags = windower.ffxi.get_items()
    if not bags or type(bags.gil) ~= 'number' then return end
    purse.saw(name, os.date('%Y-%m-%d'), bags.gil, gil and gil[1] == name and bags.gil - gil[2] or 0)
    purse.save()
    gil = {name, bags.gil}
end

local function ask(menu) windower.packets.inject_outgoing(MENUS[menu].ask, string.char(MENUS[menu].ask % 256, 3, 0, 0)) end -- 3: four bytes long, and the 1 of 0x1..

-- Call this often. me: you, zone: where you are.
function currencies.step(now, me, zone)
    local here = me.name .. ' ' .. tostring(zone)
    if here ~= place then
        if not place or place:match('^%S+') ~= me.name then asked = nil end -- somebody else: ask as soon as you are in
        place, settled, second_at = here, now + SETTLE, nil
        if asked then wanted = true end -- you may have just left a place that pays
    end
    if now < settled or me.status == EVENT then return end
    if second_at then
        if now >= second_at then second_at = nil ask(2) end
        return
    end
    if asked and now - asked < (wanted and SOON or EVERY) then return end
    asked, second_at, wanted = now, now + APART, false
    count_gil(me.name)
    ask(1)
end

-- Gil the way the others are kept. What changed while AutoPilot wasn't there counts on the day it saw it.
local function gil_days(name)
    local list, out = purse.state(name).days, json.list({})
    for i = #list, 1, -1 do
        local d, last = list[i], out[#out]
        local missed = last and d.gil - last[2] - d.got + d.spent or 0
        out[#out + 1] = json.list({d.date, d.gil, d.got + math.max(0, missed), d.spent + math.max(0, -missed)})
    end
    return out
end

-- For the Currencies page.
function currencies.state(name)
    wanted = true
    local all, rows, had = load(name), json.list({}), {}
    local function add(key, group, days)
        rows[#rows + 1] = {name = (key:gsub('^Rems ', "Rem's ")), group = group, days = days}
    end
    local mine_gil = gil_days(name)
    if #mine_gil > 0 then add('Gil', 'Gil', mine_gil) end
    for _, menu in ipairs(MENUS) do
        for _, field in ipairs(require('packets').raw_fields.incoming[menu.answer] or {}) do
            local days = all.days[field.label]
            if days and not had[field.label] then
                had[field.label] = true
                add(field.label, group_of(field.label), days)
            end
        end
    end
    local at = math.min(unpack(all.at))
    return {name = name, today = os.date('%Y-%m-%d'), since = all.since, at = at > 0 and at or nil, rows = rows}
end

return currencies
