-- The lists of three tools, for the browser page: what SellNPC sells, who AutoJoin lets invite you, and (in lib/treasure.lua) Treasury's.
-- It changes the same lists as //sellnpc and //aj, and saves them in the same files.
local json = require('lib/json')
local lists = {}

local FOUND = 40 -- search results at once

local function env(displays, key)
    local d = displays.find(key)
    return d and d.on and d.env or nil
end

local function row(item, count)
    local flags = item.flags or {}
    return {id = item.id, name = item.en, full = item.enl or item.en, count = count, rare = flags['Rare'] and true or false, ex = flags['Exclusive'] and true or false}
end

local function sells(item) return item and item.en and item.en ~= '.' and not (item.flags and item.flags['No NPC Sale']) end

local function by_name(t)
    table.sort(t, function(a, b) if a.name:lower() ~= b.name:lower() then return a.name:lower() < b.name:lower() end return a.id < b.id end)
    return json.list(t)
end

local function sell(displays, items, bag)
    local e = env(displays, 'sellnpc')
    local s = e and e.settings
    if not s then return {on = false} end
    local list, have, carried = {}, {}, {}
    for id in pairs(s.auto_list or {}) do
        local item = items[tonumber(id)]
        if item then list[#list + 1] = row(item) end
    end
    for _, slot in ipairs(bag or {}) do -- status 0: not worn and not in your bazaar, the same as SellNPC checks
        if type(slot) == 'table' and slot.id and slot.id > 0 and slot.status == 0 and sells(items[slot.id]) then have[slot.id] = (have[slot.id] or 0) + slot.count end
    end
    for id, count in pairs(have) do carried[#carried + 1] = row(items[id], count) end
    return {on = true, auto = s.auto == true, list = by_name(list), bag = by_name(carried)}
end

local function names(set)
    local t = {}
    for name in pairs(set or {}) do if name ~= '' then t[#t + 1] = name end end
    table.sort(t)
    return json.list(t)
end

local function join(displays)
    local e = env(displays, 'autojoin')
    local s = e and e.settings
    if not s then return {on = false} end
    return {on = true, mode = s.mode, whitelist = names(s.whitelist), blacklist = names(s.blacklist), decline = s.autodecline == true}
end

-- Everything the three pages show. bag is your inventory.
function lists.state(displays, items, bag) return {sell = sell(displays, items, bag), join = join(displays), treasure = require('lib/treasure').state(items, bag, row)} end

local index
-- Items with every word of text in their name. all_items: also the ones no shop would take.
function lists.search(items, text, all_items)
    if not index then
        index = {}
        for _, item in pairs(items) do
            if type(item) == 'table' and item.en and item.en ~= '.' then index[#index + 1] = {item, (item.en .. ' ' .. (item.enl or '')):lower(), sells(item)} end
        end
    end
    local words, found = {}, {}
    for w in text:lower():gmatch('%S+') do words[#words + 1] = w end
    if #words == 0 then return json.list({}) end
    for _, x in ipairs(index) do
        local all = all_items or x[3]
        for _, w in ipairs(all and words or {}) do if not x[2]:find(w, 1, true) then all = false break end end
        if all then found[#found + 1] = x[1] end
    end
    local start = words[1]
    local function first(item) return item.en:lower():sub(1, #start) == start and 0 or 1 end
    table.sort(found, function(a, b)
        if first(a) ~= first(b) then return first(a) < first(b) end
        if a.en ~= b.en then return a.en < b.en end
        return a.id < b.id
    end)
    local t = {}
    for i = 1, math.min(#found, FOUND) do t[i] = row(found[i]) end
    return json.list(t)
end

-- change: {auto = true or false, add = item number, remove = item number}, any of them. Returns why it didn't work, or nil.
function lists.sell(displays, items, change)
    local e = env(displays, 'sellnpc')
    local s = e and e.settings
    if not s or not e.settings_file then return 'SellNPC is off' end
    local list = s.auto_list or {}
    if change.add ~= nil then
        local item = items[tonumber(change.add)]
        if not sells(item) then return "Shops don't buy that" end
        list[tostring(item.id)] = {id = item.id, name = item.en}
    end
    if change.remove ~= nil then list[tostring(change.remove)] = nil end
    s.auto_list = list
    if type(change.auto) == 'boolean' then s.auto = change.auto end
    e.write_json_to_file(e.settings_file, s)
end

-- change: {mode, decline, list = 'whitelist' or 'blacklist', add = name, remove = name}
function lists.join(displays, change)
    local e = env(displays, 'autojoin')
    local s = e and e.settings
    if not s then return 'AutoJoin is off' end
    if change.mode ~= nil then
        if change.mode ~= 'whitelist' and change.mode ~= 'blacklist' then return 'No such choice' end
        s.mode = change.mode
    end
    if type(change.decline) == 'boolean' then s.autodecline = change.decline end
    local name = change.add or change.remove
    if name ~= nil then
        if change.list ~= 'whitelist' and change.list ~= 'blacklist' then return 'No such list' end
        if type(name) ~= 'string' or not name:match('^%a+$') or #name < 3 or #name > 15 then return 'A character name has 3 to 15 letters' end
        name = name:sub(1, 1):upper() .. name:sub(2):lower()
        s[change.list][name] = change.add and true or nil
    end
    s:save()
end

return lists
