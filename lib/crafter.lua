--[[
How a synthesis is asked of the game (build and check below) is after the craft addon, version 1.1.4:

Copyright © 2017 Mojo
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

* Redistributions of source code must retain the above copyright
notice, this list of conditions and the following disclaimer.
* Redistributions in binary form must reproduce the above copyright
notice, this list of conditions and the following disclaimer in the
documentation and/or other materials provided with the distribution.
* Neither the name of craft nor the names of its contributors may be
used to endorse or promote products derived from this software without
specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL Mojo BE LIABLE FOR ANY
DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
]]

-- Makes a recipe as often as you asked, one after the other, and stops with the reason when it can't go on.
-- Auto waits meanwhile, and GearSwap leaves your crafting gear on.
local packets = require('packets')
local res = require('resources')
local market = require('lib/craftmarket')
local crafter = {}

local GAP = 24      -- seconds from one synthesis to the next, as long as the craft addon waits
local AFTER = 3     -- and at least this long after the result
local ANSWER = 40   -- seconds to wait for a result
local FETCH, FETCH_TRIES = 2, 3 -- seconds for things to come out of another bag
local MOVED = 1     -- yalms you can be from where you started
local BAGS = {{5, 'satchel'}, {6, 'sack'}, {7, 'case'}}
local CANCELLED = {[2] = 'it was interrupted', [3] = 'the game says there is no such recipe', [4] = 'the game cancelled it', [5] = 'it was interrupted, and the crystal is lost',
    [6] = 'your skill is too low', [7] = 'you can only have one of these'}

local job       -- {recipe, name, want, made, high, broke, at = next step, sent = when, fetched, x, y}
local lines = {} -- to say in chat

function crafter.busy() return job ~= nil end

local function tally(j)
    return ('%d made%s%s'):format(j.made, j.high > 0 and (', %d high quality'):format(j.high) or '', j.broke > 0 and (', %d broke'):format(j.broke) or '')
end

function crafter.stop(why)
    if not job then return end
    lines[#lines + 1] = ('Crafting %s stopped: %s. %s'):format(job.name, why or 'you stopped it', tally(job))
    crafter.last = lines[#lines]
    job = nil
    windower.send_command('gs enable all')
end

-- What one takes, the lowest item number first: the order the game wants them in. The crystal isn't in it.
local function ingredients(recipe)
    local out = {}
    for i = 2, #recipe.parts do for _ = 1, recipe.parts[i][2] do out[#out + 1] = recipe.parts[i][1] end end
    table.sort(out)
    return out
end

local function free(x, id) return type(x) == 'table' and x.id == id and (x.status or 0) == 0 end

-- Where each thing for one is in your inventory: the crystal's place, and a list for the rest. Or nil and the item that is missing.
local function places(recipe, items)
    local used = {}
    local function take(id)
        for n = 1, items.max_inventory or 80 do
            local x = items.inventory[n]
            if free(x, id) and x.count > (used[n] or 0) then
                used[n] = (used[n] or 0) + 1
                return x.slot or n
            end
        end
    end
    local crystal, list = take(recipe.parts[1][1]), {}
    if not crystal then return nil, recipe.parts[1][1] end
    for i, id in ipairs(ingredients(recipe)) do
        list[i] = take(id)
        if not list[i] then return nil, id end
    end
    return crystal, list
end

-- The number the game checks a synthesis with.
local function check(crystal, first, count)
    local c = crystal % 6506 % 4238 % 4096
    return ((c + 1) * 6 + 77) * first + (c + 1) * 42 + 31 + (8 * c + 26 + (first - 1) * (c + 35)) * (count - 1)
end

local function build(recipe, crystal, list)
    local ids = ingredients(recipe)
    local p = packets.new('outgoing', 0x096)
    p['Crystal'], p['Crystal Index'], p['Ingredient count'] = recipe.parts[1][1], crystal, #ids
    for i, id in ipairs(ids) do p['Ingredient ' .. i], p['Ingredient Index ' .. i] = id, list[i] end
    p['_unknown1'] = check(recipe.parts[1][1], ids[1], #ids) % 127
    return p
end

-- Takes a stack of it out of your satchel, sack or case. Returns whether there was one.
local function fetch(items, id)
    for _, b in ipairs(BAGS) do
        for n = 1, items['enabled_' .. b[2]] and items['max_' .. b[2]] or 0 do
            local x = items[b[2]][n]
            if free(x, id) then
                windower.ffxi.get_item(b[1], x.slot or n, x.count)
                return true
            end
        end
    end
end

local function name_of(id) return res.items[id] and res.items[id].en or 'something' end

-- at: which of market.recipes(). want: how many times. me: where you stand. Returns why it can't, or nil.
function crafter.start(at, want, now, player, me, key_items)
    local recipe = market.recipes()[at]
    if not recipe then return 'No such recipe' end
    if job then return 'Already crafting. Stop that first' end
    if not player or not me then return 'Log in first' end
    if player.status ~= 0 then return 'Stand up and finish what you are doing first' end
    if not want or want < 1 or want % 1 ~= 0 then return 'Say how many' end
    if recipe.key_item > 0 then
        local has = false
        for _, id in ipairs(key_items or {}) do has = has or id == recipe.key_item end
        if not has then return 'You need the key item ' .. (res.key_items[recipe.key_item] and res.key_items[recipe.key_item].en or 'for it') end
    end
    job = {recipe = recipe, name = name_of(recipe.made[1]), want = want, made = 0, high = 0, broke = 0, at = now + 1, fetched = 0, x = me.x, y = me.y}
    crafter.last = nil
    windower.send_command('gs disable all') -- or it takes your crafting gear off after each one
end

local function next_one(j, now)
    local items = windower.ffxi.get_items()
    if not items then return end
    local used = 0
    for n = 1, items.max_inventory or 80 do local x = items.inventory[n] if type(x) == 'table' and x.id and x.id > 0 then used = used + 1 end end
    if used >= (items.max_inventory or 80) then return crafter.stop('your inventory is full') end
    local crystal, list = places(j.recipe, items)
    if not crystal then
        if j.fetched >= FETCH_TRIES or not fetch(items, list) then return crafter.stop('no ' .. name_of(list) .. ' left') end
        j.fetched, j.at = j.fetched + 1, now + FETCH
        return
    end
    packets.inject(build(j.recipe, crystal, list))
    j.fetched, j.sent, j.at = 0, now, now + GAP
end

-- Stops once the synthesis that is going on is over.
function crafter.finish(why)
    if job and job.sent then job.ending = why else crafter.stop(why) end
end

-- Call this often. Returns what it is doing while it is, and a line for the chat when there is one.
function crafter.step(now, player, me)
    local j = job
    if j then
        if not player or not me then crafter.stop('you logged out')
        elseif player.status ~= 0 and player.status ~= 44 then crafter.stop('you did something else') -- 44 is crafting
        elseif (me.x - j.x) ^ 2 + (me.y - j.y) ^ 2 > MOVED ^ 2 then crafter.stop('you moved')
        elseif j.sent then
            if now - j.sent > ANSWER then crafter.stop('the game did not answer') end
        elseif j.ending then crafter.stop(j.ending)
        elseif j.made + j.broke >= j.want then crafter.stop('that was the number you wanted')
        elseif now >= j.at and player.status == 0 then next_one(j, now)
        elseif now - j.at > ANSWER then crafter.stop('you are still busy with the last one') end
    end
    local text = job and ('Crafting %s, %d of %d'):format(job.name, math.min(job.made + job.broke + 1, job.want), job.want) or nil
    return text, table.remove(lines, 1)
end

-- The result of your own synthesis.
function crafter.incoming(id, data, now)
    if id ~= 0x06F or not job or not job.sent then return end
    local result, quality = data:byte(5), data:byte(6)
    job.sent, job.at = nil, math.max(job.at, now + AFTER)
    if result == 0 then
        job.made = job.made + 1
        if quality >= 1 and quality <= 3 then job.high = job.high + 1 end
    elseif result == 1 then job.broke = job.broke + 1
    else crafter.stop(CANCELLED[result] or 'the game refused it') end
end

-- For the page.
function crafter.state()
    if not job then return {on = false, line = crafter.last} end
    return {on = true, line = ('Crafting %s, %d of %d. %s'):format(job.name, math.min(job.made + job.broke + 1, job.want), job.want, tally(job))}
end

-- The page's button: 'stop', or which recipe and how many times.
function crafter.press(body, now, player, me, key_items)
    if body == 'stop' then return crafter.stop() end
    local at, want = body:match('^(%d+) (%d+)$')
    if not at then return 'Not a recipe' end
    return crafter.start(tonumber(at), tonumber(want), now, player, me, key_items)
end

-- //ap craft <name> [how many], //ap craft stop and //ap craft
function crafter.command(args, now, player, me, key_items, say)
    local words = {}
    for i = 2, #args do words[#words + 1] = args[i] end
    if #words == 0 then return say(crafter.state().line or 'Not crafting. Type //ap craft <name> <how many>, or see the Crafting page in //ap ui') end
    if #words == 1 and (words[1]:lower() == 'stop' or words[1]:lower() == 'off') then
        if not job then say('Not crafting') end
        return crafter.stop()
    end
    local want = #words > 1 and tonumber(words[#words]) or nil
    if want then words[#words] = nil end
    local crafting, name = require('lib/crafting'), table.concat(words, ' '):lower()
    local have, best, most = crafting.count(windower.ffxi.get_items())[2], nil, -1
    for i, r in ipairs(market.recipes()) do -- there can be more ways to make it: the one you can do most often
        if name_of(r.made[1]):lower() == name then
            local times = crafting.times(r, have)
            if times > most then best, most = i, times end
        end
    end
    if not best then return say('No recipe called ' .. name .. '. The Crafting page in //ap ui finds them by part of the name') end
    if most == 0 then
        local _, first = crafting.times(market.recipes()[best], have)
        return say(('You need more %s for that'):format(name_of(first)))
    end
    local problem = crafter.start(best, math.min(want or 1, most), now, player, me, key_items)
    say(problem or ('Crafting %s, %d time%s'):format(job.name, job.want, job.want == 1 and '' or 's'))
end

return crafter
