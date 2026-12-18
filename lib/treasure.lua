-- The Treasure page: Treasury's lists, its switches and what is in the pool now. It changes the same lists as //tr.
local json = require('lib/json')
local treasure = {}

local LISTS = {lot = 'Lot', pass = 'Pass', drop = 'Drop'}
local GROUPS = {pool = true, crystals = true, seals = true, currency = true, geodes = true, avatarites = true, detritus = true, heroism = true, moldy = true, dynad = true, papers = true}
local SWITCHES = {always = 'AlwaysLot', drops = 'AutoDrop', stack = 'AutoStack'}

local function env()
    local d = require('lib/displays').find('treasury')
    return d.on and d.env or nil
end

local function by_name(t)
    table.sort(t, function(a, b)
        if a.name:lower() ~= b.name:lower() then return a.name:lower() < b.name:lower() end
        return (a.id or 0) < (b.id or 0)
    end)
    return json.list(t)
end

-- The pool, oldest first. state: 'lot' with the number, 'pass', or 'open' while you haven't chosen.
local function pool(items)
    local party, out = windower.ffxi.get_party(), {}
    local lots = party and party.p0 and party.p0.lots or {}
    for slot, x in pairs(windower.ffxi.get_items('treasure') or {}) do
        local item = type(x) == 'table' and items[x.item_id]
        if type(slot) == 'number' and item then
            local mine = lots[slot]
            local lot = type(mine) == 'number' and mine or nil
            out[#out + 1] = {slot = slot, id = item.id, name = item.en, at = x.timestamp or 0, state = lot and 'lot' or mine ~= nil and 'pass' or 'open', lot = lot}
        end
    end
    table.sort(out, function(a, b) if a.at ~= b.at then return a.at < b.at end return a.slot < b.slot end)
    return json.list(out)
end

-- row(item, count) is how lib/lists.lua shows an item, bag is your inventory.
function treasure.state(items, bag, row)
    local e = env()
    if not e then return {on = false} end
    local s, out = e.settings, {on = true}
    for key, name in pairs(LISTS) do
        local t = {}
        for what in pairs(s[name]) do
            local ids = e.all_ids[what:lower()]
            local item = ids and items[next(ids)]
            local x = item and row(item) or {}
            x.name = what
            t[#t + 1] = x
        end
        out[key] = by_name(t)
    end
    for key, name in pairs(SWITCHES) do out[key] = s[name] == true end
    out.delay, out.pool = s.Delay, pool(items)
    local have, carried = {}, {}
    for _, x in ipairs(bag or {}) do
        if type(x) == 'table' and x.id and x.id > 0 and x.status == 0 and items[x.id] then have[x.id] = (have[x.id] or 0) + x.count end
    end
    for id, count in pairs(have) do carried[#carried + 1] = row(items[id], count) end
    out.bag = by_name(carried)
    return out
end

local function change_list(e, items, change)
    local list = LISTS[change.list]
    if not list then return 'No such list' end
    if change.add ~= nil then
        local item = items[tonumber(change.add)]
        if not item or not item.name then return 'No such item' end
        e.set_list(list, e.all_ids[item.name:lower()])
    elseif change.group ~= nil then
        if not GROUPS[change.group] then return 'No such group' end
        local ids = e.find_id(change.group):filter(function(id) return items[id] ~= nil end)
        if ids:empty() then return change.group == 'pool' and 'The pool is empty' or 'Nothing in that group' end
        e.set_list(list, ids)
    elseif type(change.remove) == 'string' then e.take_off(list, change.remove)
    elseif change.clear == true then e.take_off(list)
    else return 'Nothing to change' end
end

-- change, any of: {list = 'lot', 'pass' or 'drop', with add = item number, group = name, remove = name or clear = true},
-- {always, drops, stack = true or false}, {delay = seconds}, {pool = 'lotall' or 'passall'}, {pool = 'lot' or 'pass', slot, id}.
-- Returns why it didn't work, or nil.
function treasure.change(items, change)
    local e = env()
    if not e then return 'Treasury is off' end
    if change.delay ~= nil and (type(change.delay) ~= 'number' or not (change.delay >= 0 and change.delay <= 60)) then return 'The delay goes from 0 to 60 seconds' end
    if change.list ~= nil then
        local problem = change_list(e, items, change)
        if problem then return problem end
    end
    local save = change.delay ~= nil
    if save then e.settings.Delay = change.delay end
    for key, name in pairs(SWITCHES) do
        if type(change[key]) == 'boolean' then e.settings[name], save = change[key], true end
    end
    if save then e.settings:save() end
    if change.always == true or change.drops == true then e.force_check() end
    if change.pool == 'lotall' or change.pool == 'passall' then require('lib/displays').command('treasury', change.pool)
    elseif change.pool == 'lot' or change.pool == 'pass' then
        local x = type(change.slot) == 'number' and (windower.ffxi.get_items('treasure') or {})[change.slot]
        if not x or x.item_id ~= change.id then return 'That is gone' end -- something else may be in its place now
        windower.ffxi[change.pool .. '_item'](change.slot)
    elseif change.pool ~= nil then return 'No such choice' end
end

return treasure
