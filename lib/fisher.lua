--[[
Copyright 2019-2020 Seth VanHeulen
Copyright 2026 teejay614

This file is part of AutoPilot. It is a changed version of fisher.lua from the fisher addon, version 6.0.0.0
(https://svanheulen.gitlab.io/fisher/). Changed by teejay614 in December 2026: it is a library inside
AutoPilot instead of an addon, with one timer instead of coroutines, it looks in Wardrobes 5 to 8, and it
puts your rod on.

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <https://www.gnu.org/licenses/>.
--]]

-- Does the fishing: puts your rod and bait on, casts, works out what is biting, then reels it in or lets it go.
-- It never presses the arrows. It waits about as long as the fight would take, then tells the game the stamina is gone.
local bit = require('bit')
require('pack') -- adds string.pack and string.unpack
local data = require('lib/fishdata')
local fisher = {}

-- Seconds, unless it says otherwise.
local EQUIP, EQUIP_TRIES = 2, 3
local START = 1     -- GearSwap may still be changing your gear when you start
local CAST, CAST_TRIES = 3, 3
local RECAST, RELEASE = 3, 3
local CATCH_MIN, CATCH_TWEAK = 3, 15
local NO_BITES = 20 -- casts in a row
local HAND = 6      -- you are still fishing by hand this long after the last cast

local PENGUIN_RING, MMM_ROD, MMM_ZONE = 15556, 19319, 86 -- that rod only works in that one zone
local BEST = {19321, 17011, 19320, 17386} -- rods to look for first: Ebisu and Lu Shang's
local BAGS = {{0, 'inventory'}, {8, 'wardrobe'}, {10, 'wardrobe2'}, {11, 'wardrobe3'}, {12, 'wardrobe4'}, {13, 'wardrobe5'}, {14, 'wardrobe6'}, {15, 'wardrobe7'}, {16, 'wardrobe8'}}
local BAG = {}
for _, b in ipairs(BAGS) do BAG[b[1]] = b[2] end

-- The game's numbers for what you are doing: 56 to 62 are fishing, 57 is a bite, 58 and 61 a catch, 62 nothing.
local function at_it(status) return status >= 56 and status <= 62 end

-- tell(what, value) hears 'caught' for every catch, yours by hand too, 'stopped' with why, 'ended' when a cast is over, for the log,
-- and 'chat' with a line for the chat log and its colour: the same lines the fisher addon wrote.
local INFO, WARN = 207, 200
-- bar is whether the stamina bar goes down while it reels in, and numbers is the last bite: what came, and what the game got instead.
function fisher.new(tell)
    return {tell = tell, on = false, bar = true, caught = 0, note = '', now = 0, names = {}}
end

-- Writes down what happens, for finding out what went wrong. f.trace is an open file.
local function trace(f, text)
    if f.trace then f.trace:write(('%.2f %s\r\n'):format(f.now, text)) f.trace:flush() end
end

local function later(f, seconds, run) f.job = {at = f.now + seconds, run = run} end -- there is only ever one

function fisher.stop(f, why)
    if not f.on then return end
    why = why or 'you stopped it'
    f.on, f.job, f.hand, f.over = false, nil, nil, true
    f.note = 'Stopped: ' .. why
    trace(f, f.note)
    f.tell('stopped', why)
end

------------------------------------------------------------------ your rod, bait and bags

local function equipped(slot, items)
    local bag = items and items.equipment and items[BAG[items.equipment[slot .. '_bag']]]
    local item = bag and bag[items.equipment[slot]]
    return item and item.id
end

local function ring(items)
    return equipped('left_ring', items) == PENGUIN_RING or equipped('right_ring', items) == PENGUIN_RING
end

local function works(id)
    return data.rod_modifiers_by_id[id] and (id ~= MMM_ROD or windower.ffxi.get_info().zone == MMM_ZONE)
end

-- Returns the numbers of the rod you have on, or nil if it can't fish.
local function rod(items)
    local id = equipped('range', items)
    if works(id) and not ring(items) then return data.rod_modifiers_by_id[id], id end
end

-- Puts on the first item that fits, from your inventory and wardrobes. Returns whether you have one.
local function wear(f, items, slot, fits)
    for i, b in ipairs(BAGS) do
        if items[b[2]] and (i <= 3 or items['enabled_' .. b[2]]) then
            for n = 1, items['max_' .. b[2]] do
                local item = items[b[2]][n]
                if item and item.status == 0 and fits(item.id) then
                    trace(f, ('put on %d from %s'):format(item.id, b[2]))
                    windower.ffxi.set_equip(item.slot, slot, b[1])
                    return true
                end
            end
        end
    end
end

-- What you have of some items, sorted by name: {name, have, stored, bag}. have is what it can put on, so also what you have on already.
-- stored is in your satchel, sack or case, and bag is the first of those: it can't be put on from there. names = {[id] = name}.
function fisher.carried(items, names)
    local rows, by_id = {}, {}
    local function count(bag, key)
        for n = 1, items['max_' .. bag] or 0 do
            local item = items[bag][n]
            local name = item and names[item.id]
            if name and (key == 'stored' or item.status == 0 or item.status == 5) then -- 5 is on you. The others are in your bazaar
                local row = by_id[item.id]
                if not row then
                    row = {name = name, have = 0, stored = 0}
                    by_id[item.id], rows[#rows + 1] = row, row
                end
                row[key] = row[key] + item.count
                if key == 'stored' then row.bag = row.bag or bag end
            end
        end
    end
    for i, b in ipairs(BAGS) do
        if items[b[2]] and (i <= 3 or items['enabled_' .. b[2]]) then count(b[2], 'have') end
    end
    for _, bag in ipairs({'satchel', 'sack', 'case'}) do
        if items[bag] and items['enabled_' .. bag] then count(bag, 'stored') end
    end
    table.sort(rows, function(a, b) return a.name < b.name end)
    return rows
end

-- Like "Crayfish Ball: 63 left", for each bait you picked, while it fishes. Looks in your bags every other second.
function fisher.bait_left(f)
    if f.counted and f.now >= f.counted.at and f.now - f.counted.at < 2 then return f.counted.text end
    local items, names, out = windower.ffxi.get_items(), {}, {}
    if not items then return '' end
    for id in pairs(f.bait) do names[id] = f.names[id] or 'Bait' end
    for _, b in ipairs(fisher.carried(items, names)) do
        out[#out + 1] = ('%s: %d left'):format(b.name, b.have) .. (b.stored > 0 and (', %d in your %s'):format(b.stored, b.bag) or '')
    end
    if #out == 0 then for _, name in pairs(names) do out[#out + 1] = name .. ': 0 left' end table.sort(out) end
    f.counted = {at = f.now, text = table.concat(out, '. ', 1, math.min(3, #out))}
    return f.counted.text
end

local function wear_rod(f, items)
    for _, best in ipairs(BEST) do
        if wear(f, items, 2, function(id) return id == best end) then return true end
    end
    return wear(f, items, 2, works)
end

-- With a full inventory, your catches go in your satchel, sack or case. Returns whether there is room now.
local function room(f, items)
    if items.count_inventory < items.max_inventory then return true end
    local free = {}
    for _, b in ipairs({{5, 'satchel'}, {6, 'sack'}, {7, 'case'}}) do
        free[#free + 1] = {b[1], items['enabled_' .. b[2]] and items['max_' .. b[2]] - items['count_' .. b[2]] or 0}
    end
    local moved = false
    for slot = 1, items.max_inventory do
        local item = items.inventory[slot]
        if item and item.status == 0 and f.fish[item.id] then
            while free[1] and free[1][2] <= 0 do table.remove(free, 1) end
            if not free[1] then break end
            windower.ffxi.put_item(free[1][1], item.slot, item.count)
            free[1][2], moved = free[1][2] - 1, true
        end
    end
    return moved
end

-- rods and baits count how often each was put on for this cast.
local function cast(f, tries, rods, baits)
    local items = windower.ffxi.get_items()
    if ring(items) then return fisher.stop(f, 'take off your Penguin Ring first') end
    if not rod(items) then
        if rods >= EQUIP_TRIES then return fisher.stop(f, "your fishing rod won't stay on") end
        if not wear_rod(f, items) then return fisher.stop(f, 'no fishing rod in your inventory or wardrobes') end
        return later(f, EQUIP, function() cast(f, tries, rods + 1, baits) end)
    end
    if not f.bait[equipped('ammo', items)] then
        if baits >= EQUIP_TRIES then return fisher.stop(f, "the bait won't go on") end
        if not wear(f, items, 3, function(id) return f.bait[id] end) then return fisher.stop(f, 'no bait left') end
        return later(f, EQUIP, function() cast(f, tries, rods, baits + 1) end)
    end
    if not room(f, items) then return fisher.stop(f, 'your inventory is full') end
    if tries >= CAST_TRIES then return fisher.stop(f, "you can't fish here") end
    trace(f, 'cast')
    windower.send_command('input /fish')
    later(f, CAST, function() cast(f, tries + 1, 0, 0) end)
end

------------------------------------------------------------------ what is biting

-- What the game would send for this catch with this rod.
local function fingerprint(item, normal, legendary, rod_size)
    local stamina, duration, frequency, size = item.stamina, item.arrow_duration, item.arrow_frequency, item.size or 0
    if item.count then
        local more = 1 + 0.1 * (item.count - 1)
        stamina, duration, frequency = math.floor(stamina * more), math.floor(duration * more), math.floor(frequency * more)
    end
    if rod_size == 0 and size == 1 then duration, frequency = math.max(duration - 1, 1), frequency + 2
    elseif rod_size == 1 and size == 0 then duration, frequency = math.max(duration - 2, 1), math.max(frequency - 1, 1) end
    local depletion = item.stamina_depletion
    local by = item.legendary and (legendary or normal) or not item.legendary and normal
    if by then depletion = math.floor(depletion * by) end
    return table.concat({stamina, math.min(duration, 15), math.min(frequency, 15), depletion * 20, size}, ',')
end

local known = {} -- by rod, then by fingerprint

local function identify(p, modifiers, rod_id)
    if not known[rod_id] then
        known[rod_id] = {}
        for _, item in ipairs(data.item_fishing_parameters) do
            local key = fingerprint(item, unpack(modifiers, 1, 3))
            known[rod_id][key] = known[rod_id][key] or {}
            table.insert(known[rod_id][key], item)
        end
    end
    local continent = data.continent_by_zone[windower.ffxi.get_info().zone] or 1
    local found = {}
    for i = 95, 105 do -- the stamina varies by 5% either way
        if p[1] % i == 0 then
            for _, item in ipairs(known[rod_id][table.concat({p[1] / i, p[2], p[4], p[5], p[8] % 2}, ',')] or {}) do
                if not item.continent or bit.band(item.continent, continent) ~= 0 then found[#found + 1] = item end
            end
        end
    end
    if #found == 0 then found[1] = data.unknown_item end
    return found
end

-- About as long as the fight would take, but before the line snaps.
local function fight_time(p)
    local regen = (p[3] - 128) * 60 - p[1] / CATCH_TWEAK
    local wait = p[7] - 4
    if regen < 0 then wait = math.min(math.abs(p[1] / regen), wait) end
    return math.max(CATCH_MIN, wait)
end

-- The bite as the game gets it, so that its stamina bar runs out in that many seconds. Only the picture: the server never sees this.
-- The third number is how fast the stamina comes back: each one under 128 takes away 60 a second. The sixth is what the fish gets
-- back for each arrow you miss, and the bot misses them all.
local function draining(p, wait, packet)
    local speed = math.min(128, math.ceil(p[1] / (60 * wait)))
    local stamina = math.min(65535, math.floor(speed * 60 * wait + 0.5)) -- a little more than it has, to be empty right on time
    return packet:sub(1, 4) .. string.pack('HHHHHH', stamina, p[2], 128 - speed, p[4], p[5], 0) .. packet:sub(17)
end

local function reel(f, stamina, gold)
    local me = windower.ffxi.get_player()
    windower.packets.inject_outgoing(0x110, string.pack('IIIHHI', 0xB10, me.id, stamina, me.index, 3, gold))
end

local function name_of(f, item) return (f.names[item.id] or item.name) .. (item.count and ' x' .. item.count or '') end

-- Only says what it is, in chat and in the log: you are holding the rod yourself.
local function bite_by_hand(f, p)
    trace(f, 'bite by hand ' .. table.concat(p, ','))
    local modifiers, rod_id = rod(windower.ffxi.get_items())
    local names = {}
    for i, item in ipairs(modifiers and identify(p, modifiers, rod_id) or {}) do names[i] = name_of(f, item) end
    f.fight = {what = table.concat(names, ' or ')}
    f.tell('chat', 'Hooked: ' .. (names[1] and f.fight.what or "can't tell with this rod or ring"), WARN)
end

-- Returns the packet the game gets instead, if any.
local function bite(f, p, packet)
    f.numbers = table.concat(p, ',')
    trace(f, 'bite ' .. f.numbers)
    local modifiers, rod_id = rod(windower.ffxi.get_items())
    if not modifiers then return fisher.stop(f, 'your fishing rod came off') end
    local names, keep = {}, false
    for _, item in ipairs(identify(p, modifiers, rod_id)) do
        names[#names + 1] = name_of(f, item)
        f.tell('chat', 'Hooked: ' .. names[#names], WARN)
        keep = keep or f.fish[item.id]
    end
    f.fight = {what = table.concat(names, ' or '), skip = not keep}
    f.hooked = f.fight.what .. (keep and '' or ', let go')
    trace(f, f.hooked)
    if keep then
        local wait = fight_time(p)
        f.tell('chat', ('Catching in %d seconds'):format(wait), INFO)
        later(f, wait, function() reel(f, 0, p[9]) end)
        if f.bar then
            f.fight.bar = true
            local changed = draining(p, wait, packet)
            f.numbers = f.numbers .. ' to ' .. table.concat({string.unpack(changed, 'HHHHHHHHI', 5)}, ',')
            trace(f, 'bar ' .. f.numbers)
            return changed
        end
    else
        f.tell('chat', ('Letting it go in %d seconds'):format(RELEASE), INFO)
        later(f, RELEASE, function() reel(f, 200, 0) end)
    end
end

------------------------------------------------------------------ from AutoPilot

-- picks = {fish = {[id] = true}, bait = {[id] = true}, limit, names = {[id] = name}}. status is what the game says you are doing.
-- Returns nil, or why it can't start.
function fisher.start(f, picks, now, status)
    if f.on then return 'Already fishing' end
    if not next(picks.fish) then return 'Pick a fish first' end
    if not next(picks.bait) then return 'Pick your bait first' end
    if status ~= 0 then return 'Stand up and finish what you are doing first' end
    f.fish, f.bait, f.limit, f.names = picks.fish, picks.bait, picks.limit, picks.names
    f.now, f.on, f.status, f.caught, f.hooked, f.empty, f.over = now, true, status, 0, nil, 0, nil
    f.note = 'Fishing'
    trace(f, 'start')
    f.tell('chat', f.limit > 0 and ('Started fishing (stop after %d)'):format(f.limit) or 'Started fishing', WARN)
    later(f, START, function() cast(f, 0, 0, 0) end)
end

-- New picks while it is fishing. They count from the next bite or cast.
function fisher.pick(f, picks)
    if not f.on then return end
    f.fish, f.bait, f.limit, f.names = picks.fish, picks.bait, picks.limit, picks.names
    if not next(f.fish) then fisher.stop(f, 'no fish picked')
    elseif not next(f.bait) then fisher.stop(f, 'no bait picked')
    elseif f.limit > 0 and f.caught >= f.limit then fisher.stop(f, 'that was the number you wanted') end
end

-- For the log: what came of each cast. The game says why a fish got away around the same time, so this waits until the rod is in.
local ENDS = {[58] = 'caught', [59] = 'lost', [60] = 'lost', [61] = 'monster', [62] = 'lost'}
local WHY = {[59] = 'Rod broke', [60] = 'Line broke', [62] = 'Got away'}
local SAID = {{'lack of skill', 'Skill too low'}, {'too large', 'Too big for the rod'}, {'too big', 'Too big for the rod'}, {'too small', 'Too small for the rod'}}

local function keep_log(f, old, status)
    if status == 56 then
        f.fight, f.ended = nil, nil
        f.cast = {bait = equipped('ammo', windower.ffxi.get_items()), hand = not f.on}
    elseif ENDS[status] then
        local fight, kind = f.fight, ENDS[status]
        if status == 62 and fight and fight.skip then kind = 'skipped'
        elseif status == 62 and not fight and old ~= 57 then kind = 'nothing' end
        f.ended = {kind = kind, detail = kind == 'lost' and WHY[status] or nil}
    elseif f.ended then
        local e, c, fight = f.ended, f.cast or {}, f.fight or {}
        f.ended = nil
        if e.kind == 'lost' and e.detail == WHY[62] then e.detail = fight.why or e.detail end
        e.what, e.bait, e.hand = fight.what, c.bait, c.hand
        f.tell('ended', e)
    end
end

-- A line in the chat window.
function fisher.heard(f, text)
    if not f.fight then return end
    text = text:lower()
    for _, s in ipairs(SAID) do
        if text:find(s[1], 1, true) then f.fight.why = s[2] return end
    end
end

local function changed(f, old, status)
    trace(f, 'status ' .. status)
    keep_log(f, old, status)
    if status == 58 or status == 61 then
        f.tell('caught')
        f.caught = f.caught + 1
        if f.on and f.limit > 0 then
            if f.caught >= f.limit then fisher.stop(f, 'that was the number you wanted')
            else f.tell('chat', ('%d more to catch'):format(f.limit - f.caught), INFO) end
        end
    end
    if not f.on then return end
    if status == 0 then
        f.tell('chat', ('Casting in %d seconds'):format(RECAST), INFO)
        later(f, RECAST, function() cast(f, 0, 0, 0) end)
    elseif status == 56 then f.job = nil
    elseif status == 57 then f.empty = 0
    elseif status == 62 and old ~= 57 then
        f.empty = f.empty + 1
        if f.empty >= NO_BITES then fisher.stop(f, 'nothing was biting') end
    elseif status == 1 then fisher.stop(f, 'you are in a fight')
    elseif not at_it(status) then fisher.stop(f, 'you did something else') end
end

-- Call this often, fishing or not.
function fisher.update(f, now, status)
    f.now = now
    local old = f.status
    f.status = status
    if old and old ~= status then changed(f, old, status) end
    if status == 0 then f.over = nil
    elseif not at_it(status) then f.hand = nil
    elseif not f.on and not f.over then f.hand = now end
    if f.on and f.job and now >= f.job.at then
        local job = f.job
        f.job = nil
        job.run()
    end
end

-- Whether everything else has to wait: it is fishing, or you are, by hand.
function fisher.busy(f) return f.on or f.hand ~= nil and f.now - f.hand < HAND end

-- Returns the packet the game gets instead, if any.
function fisher.incoming(f, id, packet)
    if id == 0x115 then
        local p = {string.unpack(packet, 'HHHHHHHHI', 5)}
        if f.on then return bite(f, p, packet) end
        bite_by_hand(f, p)
    elseif not f.on then return
    elseif id == 0x00B then fisher.stop(f, packet:byte(5) == 1 and 'you logged out' or 'you zoned')
    elseif id == 0x017 and packet:byte(6) % 2 == 1 then fisher.stop(f, 'a GM sent you a message') end
end

function fisher.outgoing(f, id, packet, injected)
    if id == 0x01A then
        if f.on and packet:byte(11) ~= 14 then fisher.stop(f, 'you did something else') end
    elseif id == 0x110 then
        local _, stamina, _, kind = string.unpack(packet, 'IIHHI', 5)
        trace(f, ('sent stamina %d, kind %d%s'):format(stamina, kind, injected and '' or ', by the game'))
        if f.fight and kind == 3 and stamina == 200 and not injected then f.fight.skip = true end -- you let it go yourself
        if f.on and f.fight and f.fight.bar and kind == 3 and stamina == 0 and not injected then f.job = nil -- the bar was empty, and the game reeled it in
        elseif kind == 3 and stamina == 300 then fisher.stop(f, 'the fish got away')
        elseif kind == 3 and not injected then fisher.stop(f, 'you took over the rod') end
    end
end

function fisher.action(f, action)
    if not f.on then return end
    local me = windower.ffxi.get_player()
    for _, target in pairs(action.targets or {}) do
        if me and target.id == me.id then return fisher.stop(f, 'something was used on you') end
    end
end

-- One line for the page and the overlay.
function fisher.line(f)
    if not f.on then return f.note end
    return ('Fishing, %d caught%s'):format(f.caught, f.hooked and '. Last bite: ' .. f.hooked or '')
end

return fisher
