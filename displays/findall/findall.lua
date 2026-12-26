--[[
Copyright © 2013-2015, Giuliano Riccio
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

* Redistributions of source code must retain the above copyright
notice, this list of conditions and the following disclaimer.
* Redistributions in binary form must reproduce the above copyright
notice, this list of conditions and the following disclaimer in the
documentation and/or other materials provided with the distribution.
* Neither the name of findAll nor the
names of its contributors may be used to endorse or promote products
derived from this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL Giuliano Riccio BE LIABLE FOR ANY
DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
]]

-- findAll: searches the bags of all your characters. Changed for AutoPilot: it runs inside it, see lib/displays.lua.
-- The lists of what everyone has are in AutoPilot's data/findall/, one file for each character.

_addon.name    = 'findAll'
_addon.author  = 'Zohno'
_addon.version = '1.20190514'

require('chat')
require('lists')
require('logger')
require('sets')
require('tables')
require('strings')
require('pack')

slips = require('slips')
config = require('config')
texts = require('texts')
res = require('resources')

local folder = autopilot.data .. 'findall/'

defaults = {}
defaults.Track = ''
defaults.Tracker = {}
defaults.KeyItemDisplay = true

settings = config.load('data/findall/settings.xml', defaults)

tracker = texts.new(settings.Track, settings.Tracker, settings)

do
    config.register(settings, function(settings)
        tracker:text(settings.Track)
        tracker:visible(settings.Track ~= '' and windower.ffxi.get_info().logged_in)
    end)

    local bag_ids = res.bags:rekey('english'):key_map(string.lower):map(table.get-{'id'})

    local variable_cache = S{}
    tracker:register_event('reload', function()
        for variable in tracker:it() do
            local bag_name, search = variable:match('(.*):(.*)')

            local bag = bag_name == 'all' and 'all' or bag_ids[bag_name:lower()]
            if not bag and bag_name ~= 'all' then
                warning('Unknown bag: %s':format(bag_name))
            else
                if not S{'$freespace', '$usedspace', '$maxspace'}:contains(search:lower()) then
                    local items = S(res.items:name(windower.wc_match-{search})) + S(res.items:name_log(windower.wc_match-{search}))
                    if items:empty() then
                        warning('No items matching "%s" found.':format(search))
                    else
                        variable_cache:add({
                            name = variable,
                            bag = bag,
                            type = 'item',
                            ids = items:map(table.get-{'id'}),
                            search = search,
                        })
                    end
                else
                    variable_cache:add({
                        name = variable,
                        bag = bag,
                        type = 'info',
                        search = search,
                    })
                end
            end
        end
    end)

    do
        local update = T{}

        local search_bag = function(bag, ids)
            return bag:filter(function(item)
                return type(item) == 'table' and ids:contains(item.id)
            end):reduce(function(acc, item)
                return type(item) == 'table' and item.count + acc or acc
            end, 0)
        end

        local last_check = 0

        windower.register_event('prerender', function()
            if os.clock() - last_check < 0.25 then
                return
            end
            last_check = os.clock()

            local items = T{}
            for variable in variable_cache:it() do
                if variable.type == 'info' then
                    local info
                    if variable.bag == 'all' then
                        info = {
                            max = 0,
                            count = 0
                        }
                        for bag_info in T(windower.ffxi.get_bag_info()):it() do
                            info.max = info.max + bag_info.max
                            info.count = info.count + bag_info.count
                        end
                    else
                        info = windower.ffxi.get_bag_info(variable.bag)
                    end

                    update[variable.name] =
                        variable.search == '$freespace' and (info.max - info.count)
                        or variable.search == '$usedspace' and info.count
                        or variable.search == '$maxspace' and info.max
                        or nil
                elseif variable.type == 'item' then
                    if variable.bag == 'all' then
                        for id in bag_ids:it() do
                            if not items[id] then
                                items[id] = T(windower.ffxi.get_items(id))
                            end
                        end
                    else
                        if not items[variable.bag] then
                            items[variable.bag] = T(windower.ffxi.get_items(variable.bag))
                        end
                    end

                    update[variable.name] = variable.bag ~= 'all' and search_bag(items[variable.bag], variable.ids) or items:reduce(function(acc, bag)
                        return acc + search_bag(bag, variable.ids)
                    end, 0)
                end
            end

            if not update:empty() then
                tracker:update(update)
            end
        end)
    end
end

local function query_escape(str)
    return (str:gsub('[()%.%+?-]', '%%%1'))
end

zone_search    = windower.ffxi.get_info().logged_in
item_names     = {}
key_item_names = {}

-- The order they are shown in. A bag that isn't named here comes after them.
local BAGS = L{'temporary', 'inventory', 'wardrobe', 'wardrobe2', 'wardrobe3', 'wardrobe4', 'wardrobe5', 'wardrobe6', 'wardrobe7', 'wardrobe8', 'safe', 'safe2', 'storage', 'locker', 'satchel', 'sack', 'case'}
for _, bag in pairs(res.bags) do
    local name = bag.english:gsub(' ', ''):lower()
    if not BAGS:contains(name) then BAGS:append(name) end
end
local ORDER = L{}
for _, name in ipairs(BAGS) do ORDER:append(name) end
for n in ipairs(slips.storages) do ORDER:append('slip ' .. tostring(n):lpad('0', 2)) end
ORDER:append('key items')

local function capital(name) return (name:lower():gsub('^%l', string.upper)) end

function search(query, export)
    local everyone = saved_storages()
    local now = update()
    if now then everyone[windower.ffxi.get_player().name] = now end

    local only, without, terms = S{}, S{}, ''
    for _, part in ipairs(query) do
        local how, name = part:match('^([:!])(%a+)$')
        if how == '!' then without:add(capital(name))
        elseif how then only:add(capital(name))
        else terms = part end
    end
    if only:empty() and terms == '' then return end

    local pattern = query_escape(terms):gsub('%a', function(char) return '[' .. char:lower() .. char:upper() .. ']' end)
    local function colored(text) return pattern == '' and text or (text:gsub('(' .. pattern .. ')', ('%1'):color(258))) end

    -- How to show this thing, or nothing if you didn't ask for it.
    local function found(id, key_item)
        local names = key_item and key_item_names or item_names
        if names[id] == nil then
            local x = res[key_item and 'key_items' or 'items'][tonumber(id)]
            names[id] = x and {name = x.name, long_name = not key_item and x.name_log or x.name} or false
        end
        local x = names[id]
        if not x or key_item and not settings.KeyItemDisplay then return end
        if x.name:find(pattern) then return x.name, colored(x.name) end
        if x.long_name:find(pattern) then return x.name, x.name .. ' [' .. colored(x.long_name) .. ']' end
    end

    log('Searching: ' .. query:concat(' '))

    local me = windower.ffxi.get_player()
    local names = {}
    for name in pairs(everyone) do
        if (only:empty() or only:contains(name)) and not without:contains(name) then names[#names + 1] = name end
    end
    table.sort(names, function(a, b) -- you first
        if me and (a == me.name) ~= (b == me.name) then return a == me.name end
        return a < b
    end)

    local file
    if export then
        file = io.open(folder .. export, 'w')
        if file then file:write('"char";"storage";"item";"quantity"\n')
        else error('The file "' .. export .. '" cannot be created.') end
    end

    local total, lines = 0, 0
    for _, name in ipairs(names) do
        for _, bag in ipairs(ORDER) do
            local results = {}
            for id, quantity in pairs(type(everyone[name][bag]) == 'table' and everyone[name][bag] or {}) do
                local plain, shown = found(id, bag == 'key items')
                if plain then
                    total = total + quantity
                    results[#results + 1] = (name .. '/' .. bag .. ':'):color(259) .. ' ' .. shown .. (quantity > 1 and ' ' .. ('(' .. quantity .. ')'):color(259) or '')
                    if file then file:write('"' .. name .. '";"' .. bag .. '";"' .. plain .. '";"' .. quantity .. '"\n') end
                end
            end
            table.sort(results)
            for _, line in ipairs(results) do log(line) end
            lines = lines + #results
        end
        coroutine.sleep(0.01) -- so the game doesn't stand still
    end

    if terms ~= '' and total > 0 then log('Total: ' .. total) end
    if file then
        file:close()
        log('The results have been saved to "data/findall/' .. export .. '"')
    end
    if lines == 0 then
        log((terms ~= '' and "You have no items that match '" .. terms .. "'" or 'You have no items') .. (only:empty() and without:empty() and '.' or ' on the specified characters.'))
    end
end

-- What you have now: {[bag] = {[item number as text] = how many}}. Nothing if the game doesn't know yet.
-- What you have now, or nil while the game is still filling in your bags: right after you log in they are all empty.
function get_local_storage()
    local items = windower.ffxi.get_items()
    if not items then return end
    local storages, some = {gil = items.gil}, false

    for _, bag in ipairs(BAGS) do
        local t = {}
        for _, item in ipairs(items[bag] or {}) do
            if type(item) == 'table' and item.id ~= 0 then
                local id = tostring(item.id)
                t[id] = (t[id] or 0) + item.count
                some = true
            end
        end
        storages[bag] = t
    end
    if not some then return end

    local stored = slips.get_player_items()
    for n, slip in ipairs(slips.storages) do
        local t = {}
        for _, id in ipairs(stored[slip]) do t[tostring(id)] = 1 end
        storages['slip ' .. tostring(n):lpad('0', 2)] = t
    end

    storages['key items'] = {}
    for _, id in ipairs(windower.ffxi.get_key_items()) do storages['key items'][tostring(id)] = 1 end
    return storages
end

local function as_text(storages)
    local out = {'return {'}
    for bag, items in pairs(storages) do
        if type(items) == 'table' then
            out[#out + 1] = '["' .. bag .. '"] = {'
            for id, count in pairs(items) do out[#out + 1] = '  ["' .. id .. '"] = ' .. count .. ',' end
            out[#out + 1] = '},'
        else out[#out + 1] = '["' .. bag .. '"] = ' .. tostring(items) .. ',' end
    end
    out[#out + 1] = '}'
    return table.concat(out, '\n') .. '\n'
end

-- Saves what you have now, for your other characters. Returns it, or nothing while you zone.
function update()
    local player = windower.ffxi.get_info().logged_in and windower.ffxi.get_player()
    if not player or not zone_search then
        notice('Your bags are still loading, so this is what you had before.')
        return
    end
    local storages = get_local_storage()
    if not storages then return end
    local file = io.open(folder .. player.name .. '.lua', 'w')
    if file then
        file:write(as_text(storages))
        file:close()
    end
    return storages
end

function saved_storages()
    local everyone = {}
    for _, f in pairs(windower.get_dir(folder) or {}) do
        local name = f:match('^(.+)%.lua$')
        if name then
            local ok, result = pcall(dofile, folder .. f)
            if ok and type(result) == 'table' then everyone[name] = result
            elseif not ok then warning('Unable to read what ' .. name .. ' has.') end
        end
    end
    return everyone
end

local function update_quietly()
    if zone_search and windower.ffxi.get_info().logged_in then update() end
end

windower.register_event('load', update_quietly)

windower.register_event('incoming chunk', function(id, original)
    if not (id == 0x00A or id == 0x00B or id == 0x01D or id == 0x01E or id == 0x01F or id == 0x020 or next_sequence) then return end
    local seq = original:unpack('H', 3)
    if next_sequence and seq == next_sequence and zone_search then
        next_sequence = nil
        update_quietly()
    end

    if id == 0x00B or id == 0x00A then -- the last packet of the old zone, and the first of the new one
        zone_search = false
    elseif id == 0x01D and not zone_search then
        -- The bags are copied over right after this packet, so wait a little.
        zone_search = true
        next_sequence = (seq + 22) % 0x10000 -- 128 packets is about 1 minute. 22 packets is about 10 seconds.
    elseif (id == 0x01E or id == 0x01F or id == 0x020) and zone_search then
        -- Something in your bags changed. Each change starts the wait again, so a fight with much gear changing doesn't save all the time.
        next_sequence = (seq + 22) % 0x10000
    end
end)

windower.register_event('ipc message', function(str)
    if str == 'findAll update' then update_quietly() end
end)

windower.register_event('addon command', function(...)
    local params, query, export = L{...}, L{}
    for i, word in ipairs(params) do params[i] = windower.from_shift_jis(word) end
    if params[1] == ':me' then params[1] = ':' .. windower.ffxi.get_player().name end -- that is //find

    while params:length() > 0 and params[1]:match('^[:!]%a+$') do query:append(params:remove(1)) end

    if params:length() > 0 then
        local last = params[params:length()]
        export = last:match('^%-%-export=(.+)$') or last:match('^%-e(.+)$')
        if export then
            export = export:gsub('%.csv$', '') .. '.csv'
            params:remove(params:length())
            if export:find('[\\/:*?"<>|]') then
                export = nil
                error('The filename cannot contain any of the following characters: \\ / : * ? " < > |')
            end
        end
        query:append(params:concat(' '))
    end

    windower.send_ipc_message('findAll update') -- your characters in other windows save what they have now
    coroutine.sleep(0.1)
    search(query, export)
end)
