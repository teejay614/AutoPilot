-- The "Find items" page: where you keep things, what you have twice, using all of something, and the spells you miss.
-- It asks the tools findAll, dupefind, Pouches and SpellCheck, and gives the page what they would have said in chat.
local json = require('lib/json')
local finder = {}

local MOST = 300 -- rows at once

local function env(key)
    local d = require('lib/displays').find(key)
    if d.on and d.env then return d.env end
    return nil, d.name .. ' is off'
end

local function by(...)
    local keys = {...}
    return function(a, b)
        for _, k in ipairs(keys) do if a[k] ~= b[k] then return a[k] < b[k] end end
        return false
    end
end

-- Each place that has something with all these words in its name, you first.
local function find(res, text)
    local e, problem = env('findall')
    if not e then return nil, problem end
    local words = {}
    for w in tostring(text or ''):lower():gmatch('%S+') do words[#words + 1] = w end
    if #words == 0 then return {rows = json.list({}), total = 0, more = 0} end
    local me = windower.ffxi.get_player()
    local everyone = e.saved_storages()
    local now = me and e.zone_search and e.get_local_storage() -- not while you zone: your bags are empty then
    if now then everyone[me.name] = now end
    local known, rows, total = {items = {}, key_items = {}}, {}, 0
    local function name_of(list, id)
        local name = known[list][id]
        if name == nil then
            local x = res[list][tonumber(id)]
            name = x and x.name or false
            if name then
                local all = (name .. ' ' .. (list == 'items' and x.name_log or '')):lower()
                for _, w in ipairs(words) do if not all:find(w, 1, true) then name = false break end end
            end
            known[list][id] = name
        end
        return name
    end
    for who, bags in pairs(everyone) do
        for bag, items in pairs(bags) do
            local list = bag == 'key items' and 'key_items' or 'items'
            if type(items) == 'table' and (list == 'items' or e.settings.KeyItemDisplay) then
                for id, count in pairs(items) do
                    local name = name_of(list, id)
                    if name then
                        rows[#rows + 1] = {first = me and who == me.name and 0 or 1, who = who, bag = bag, name = name, count = count}
                        total = total + count
                    end
                end
            end
        end
    end
    table.sort(rows, by('first', 'who', 'name', 'bag'))
    local some = {}
    for i = 1, math.min(#rows, MOST) do some[i] = rows[i] end
    return {rows = json.list(some), total = total, more = #rows - #some}
end

-- The same on all your characters, by dupefind's rules: not what is fine to have twice, nor Exclusive things the other one can't be sent.
local function everyone_dupes(res, e, all)
    local f, problem = env('findall')
    if not f then return nil, problem end
    local me, places, together = windower.ffxi.get_player(), {}, {}
    local everyone = f.saved_storages()
    local now = me and f.zone_search and f.get_local_storage()
    if now then everyone[me.name] = now end
    for _, names in ipairs(require('lib/options').accounts()) do
        local group, mine = {}, false
        for name in names:gmatch('[^,%s]+') do group[name] = true mine = mine or me and name == me.name end
        if mine then together = group end
    end
    for who, bags in pairs(everyone) do
        local other = not me or who ~= me.name
        for bag, items in pairs(e.ignore_players:contains(who) and {} or bags) do
            if e.bags:contains(bag) and type(items) == 'table' then
                for id, count in pairs(items) do
                    id = tonumber(id)
                    if id and res.items[id] and not e.ignore_ids:contains(id) and not e.IsRare(id) and (all or e.IsStackable(id) or e.IsFurniture(id))
                        and not (other and (e.ignore_across_ids:contains(id) or e.IsExclusive(id) and not (e.CanSendPol(id) and together[who]))) then
                        places[id] = places[id] or {}
                        places[id][who .. ', ' .. bag] = count
                    end
                end
            end
        end
    end
    return places
end

-- The same thing in more than one of your bags, and furniture you have two of anywhere. all: also what doesn't stack, like gear. everyone: on all your characters.
local function dupes(res, all, everyone)
    local e, problem = env('dupefind')
    if not e then return nil, problem end
    local bags, places = windower.ffxi.get_items(), {}
    if everyone then
        places, problem = everyone_dupes(res, e, all)
        if not places then return nil, problem end
    end
    for bag in pairs(everyone and {} or e.bags) do
        for _, x in ipairs(bags and bags[bag] or {}) do
            if type(x) == 'table' and x.id and x.id > 0 and res.items[x.id] and not e.ignore_ids:contains(x.id) and not e.IsRare(x.id) and (all or e.IsStackable(x.id) or e.IsFurniture(x.id)) then
                places[x.id] = places[x.id] or {}
                places[x.id][bag] = (places[x.id][bag] or 0) + x.count
            end
        end
    end
    local rows = {}
    for id, where in pairs(places) do
        local list, have = {}, 0
        for bag, count in pairs(where) do
            list[#list + 1] = {bag = bag, count = count}
            have = have + count
        end
        if #list > 1 or have > 1 and e.IsFurniture(id) then
            table.sort(list, by('bag'))
            rows[#rows + 1] = {name = res.items[id].name, places = list}
        end
    end
    table.sort(rows, by('name'))
    local some = {}
    for i = 1, math.min(#rows, MOST) do some[i] = rows[i] end
    return {rows = json.list(some), more = #rows - #some}
end

local function can_use(item) return item and item.category == 'Usable' and type(item.cast_time) == 'number' and item.targets and item.targets.Self end

-- What in your inventory Pouches can use, and what it is using now.
local function usable(res)
    local e, problem = env('pouches')
    if not e then return nil, problem end
    local counts, rows = {}, {}
    for _, x in ipairs(windower.ffxi.get_items(0) or {}) do
        if type(x) == 'table' and x.id and x.id > 0 and x.status == 0 and can_use(res.items[x.id]) then counts[x.id] = (counts[x.id] or 0) + x.count end
    end
    for id, count in pairs(counts) do rows[#rows + 1] = {id = id, name = res.items[id].en, count = count} end
    table.sort(rows, by('name', 'id'))
    local left = e.item.count or 0
    return {rows = json.list(rows), using = left > 0 and e.item.name or nil, left = left}
end

local function spells(res, kind)
    local e, problem = env('spellcheck')
    if not e then return nil, problem end
    local kind_name = type(kind) == 'string' and e.spell_type[kind]
    if not kind_name then return nil, 'No such kind of magic' end
    local have, rows, all = windower.ffxi.get_spells(), {}, 0
    for id, x in pairs(res.spells) do
        if type(x) == 'table' and x.type == kind_name then
            local counts
            if kind == 'tru' then counts = not x.name:find('%(UC%)$') else counts = next(x.levels) ~= nil and not e.spell_exceptions[id] end
            if counts then
                all = all + 1
                if not have[id] then rows[#rows + 1] = x.name end
            end
        end
    end
    table.sort(rows)
    return {rows = json.list(rows), all = all}
end

-- ask: {what = 'find', 'dupes', 'usable' or 'spells', text, all}. Returns the answer, or nil and why not.
function finder.ask(ask, res)
    if ask.what == 'find' then return find(res, ask.text)
    elseif ask.what == 'dupes' then return dupes(res, ask.all == true, ask.everyone == true)
    elseif ask.what == 'usable' then return usable(res)
    elseif ask.what == 'spells' then return spells(res, ask.text) end
    return nil, 'No such question'
end

-- change: {item = number} uses every one of it, {stop = true} stops. Returns why it didn't work, or nil.
function finder.use(change, res)
    local e, problem = env('pouches')
    if not e then return problem end
    if change.stop then
        e.item.count = 0
        return
    end
    if (e.item.count or 0) > 0 then return 'Still using ' .. e.item.name .. '. Stop that first' end
    local item = res.items[tonumber(change.item)]
    if not can_use(item) then return "That can't be used on yourself" end
    require('lib/displays').command('pouches', item.en)
end

return finder
