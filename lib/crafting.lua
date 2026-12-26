-- The Crafting page: how many of each thing you can make from what is in your bags, and what runs out first.
-- It only gets tables, so the tests can hand it any bags. Nothing here moves or uses an item: that is lib/crafter.lua.
local json = require('lib/json')
local market = require('lib/craftmarket')
local crafting = {MOST = 60} -- lines in one answer

-- Each step adds bags to the one before: what you carry, what you can get at anywhere, and what is in your Mog House.
crafting.PLACES = {{'inventory'}, {'satchel', 'sack', 'case'}, {'safe', 'safe2', 'storage', 'locker'}}
local CLUSTER = 8 -- a cluster's number is this much above its crystal's

-- How many of each item are in reach, a list for each of PLACES. What you wear or have in your bazaar can't be used, so it doesn't count.
function crafting.count(items)
    local out, before = {}, {}
    for i, bags in ipairs(crafting.PLACES) do
        local have = {}
        for id, n in pairs(before) do have[id] = n end
        for _, bag in ipairs(bags) do
            for _, x in ipairs(items and items[bag] or {}) do
                if type(x) == 'table' and x.id and x.id > 0 and (x.status or 0) == 0 then have[x.id] = (have[x.id] or 0) + x.count end
            end
        end
        out[i], before = have, have
    end
    return out
end

-- How many times you can do a recipe with that, and the ingredient that stops you from doing more.
function crafting.times(recipe, have)
    local most, first
    for _, p in ipairs(recipe.parts) do -- the crystal is the first part
        local n = math.floor((have[p[1]] or 0) / p[2])
        if not most or n < most then most, first = n, p[1] end
    end
    return most or 0, first
end

-- Whether your skill, in every craft it needs, and your key items are enough.
function crafting.able(recipe, skills, has)
    for _, l in ipairs(recipe.levels) do if (skills[l[1]] or 0) < l[2] then return false end end
    return recipe.key_item == 0 or has[recipe.key_item] == true
end

local function row(recipe, counts, times, skills, has, res)
    local parts = json.list({})
    for _, p in ipairs(recipe.parts) do
        local item = res.items[p[1]]
        parts[#parts + 1] = {name = item and item.en or '?', need = p[2], have = json.list({counts[1][p[1]] or 0, counts[2][p[1]] or 0, counts[3][p[1]] or 0})}
    end
    local _, first = crafting.times(recipe, counts[1])
    local key, better = res.key_items[recipe.key_item], recipe.better[1] ~= recipe.made[1] and res.items[recipe.better[1]]
    local crystal = recipe.parts[1][1]
    return {at = recipe.at, id = recipe.made[1], name = res.items[recipe.made[1]].en, makes = recipe.made[2], better = better and better.en or nil, levels = recipe.levels, parts = parts,
        times = json.list(times), first = res.items[first] and res.items[first].en or '?', clusters = first == crystal and counts[1][crystal + CLUSTER] or nil,
        key = recipe.key_item > 0 and (key and key.en or 'a key item') or nil, has_key = has[recipe.key_item], able = crafting.able(recipe, skills, has)}
end

-- What the page shows. text: part of a name to look for, or '' for everything you have the ingredients of.
function crafting.state(text, player, key_items, items, res)
    if not player or not items then return {problem = 'Log in to a character first.'} end
    local skills, has, found = json.list({}), {}, {}
    for i, c in ipairs(market.CRAFTS) do skills[i] = player.skills and player.skills[c] or 0 end
    for _, id in ipairs(key_items or {}) do has[id] = true end
    local counts, look = crafting.count(items), (text or ''):lower():match('^%s*(.-)%s*$')
    for i, r in ipairs(market.recipes()) do
        local made, better = res.items[r.made[1]], res.items[r.better[1]]
        local wanted = made and (look == '' or made.en:lower():find(look, 1, true) or better and better.en:lower():find(look, 1, true))
        if wanted then
            local times = {}
            for place, have in ipairs(counts) do times[place] = crafting.times(r, have) end
            if look ~= '' or times[3] > 0 then found[#found + 1] = {recipe = r, times = times, able = crafting.able(r, skills, has), name = made.en, at = i} end
        end
    end
    table.sort(found, function(a, b) -- what you can do now, then what needs a walk to your Mog House
        if a.able ~= b.able then return a.able end
        for place = 1, 3 do if (a.times[place] > 0) ~= (b.times[place] > 0) then return a.times[place] > 0 end end
        if a.name ~= b.name then return a.name < b.name end
        return a.at < b.at
    end)
    local rows = json.list({})
    for i = 1, math.min(#found, crafting.MOST) do rows[i] = row(found[i].recipe, counts, found[i].times, skills, has, res) end
    return {rows = rows, more = #found - #rows, skills = skills}
end

return crafting
