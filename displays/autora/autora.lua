_addon.author = 'Banggugyangu'
_addon.version = '3.0.0'
_addon.commands = {'autora', 'ara'}

-- Runs inside AutoPilot, see lib/displays.lua. Changes: it looks at the distance, waits while you walk, tries again after a shot
-- that was interrupted, can start by itself in a fight, puts a bullet on when a Corsair has none on, and remembers haltontp.

local config = require('config')
local res = require('resources')

local defaults = {
    HaltOnTp = true,
    Delay = 1.5,
    Range = 'any', -- where to shoot from: any, good (Square Shot) or best (True Shot)
    AutoStart = false,
}

local settings = config.load(defaults)

-- Yalms between the edges of you and the enemy, the same numbers DistancePlus colors by: good from, best from, best to, good to.
local SPOTS = {
    Bow = {4.62, 6.02, 9.5199, 14.5199},
    Crossbow = {3.6199, 5.0007, 8.3999, 11.7199},
    Gun = {2.2219, 3.0209, 4.3189, 6.8199},
}
SPOTS.Cannon = SPOTS.Gun
local FARTHEST = 25
local RANGES = {any = 'from anywhere in range', good = 'from Square Shot distance', best = 'from True Shot distance'}
local RETRY = 2 -- seconds to wait for a shot to begin before trying again
local LONGEST = 12 -- seconds a shot may take, in case its end is never seen

local auto = false -- you started it
local held = false -- you stopped it, so it doesn't start by itself again in this fight
local ready_at = 0 -- when the next shot may go
local looked_at, told_at, loaded_at = 0, -100, -100
local told, last_x, last_y

windower.send_command('bind ^d ap autora start')
windower.send_command('bind !d ap autora stop')

local say = function(text) windower.add_to_chat(17, text) end

local shoot = function()
    ready_at = os.clock() + RETRY
    windower.send_command('input /shoot <t>')
end

-- The weapon in your ranged slot, or nil.
local weapon = function()
    local worn = windower.ffxi.get_items('equipment')
    if not worn or not worn.range or worn.range == 0 then return end
    local item = windower.ffxi.get_items(worn.range_bag, worn.range)
    return item and res.items[item.id]
end

-- A Corsair with a gun and an empty ammo slot: puts on the highest level bullet you carry. Returns true if it did.
-- Bullets that don't stack, like Animikii and Hauksbok, are for wearing: a shot would use them up.
local BAGS = {0, 8, 10, 11, 12, 13, 14, 15, 16} -- the inventory and the wardrobes
local load_bullet = function()
    local player, worn = windower.ffxi.get_player(), windower.ffxi.get_items('equipment')
    if not player or player.main_job ~= 'COR' or not worn or worn.ammo ~= 0 or os.clock() - loaded_at < 10 then return false end
    local gun = weapon()
    if not gun or gun.range_type ~= 'Gun' then return false end

    local best, best_slot, best_bag
    local function better(item)
        if not best then return true end
        for _, what in ipairs({'level', 'item_level', 'damage'}) do
            local a, b = item[what] or 0, best[what] or 0
            if a ~= b then return a > b end
        end
        return false
    end
    for _, bag in ipairs(BAGS) do
        local items = windower.ffxi.get_items(bag)
        for slot, held_item in ipairs(items and items.enabled ~= false and items or {}) do
            local item = held_item.id and held_item.id > 0 and held_item.status == 0 and res.items[held_item.id]
            if item and item.ammo_type == 'Bullet' and (item.stack or 1) > 1 and item.jobs[player.main_job_id] and item.level <= player.main_job_level
                and (item.superior_level or 0) <= (player.superior_level or 0) and better(item) then
                best, best_slot, best_bag = item, slot, bag
            end
        end
    end
    if not best then return false end
    loaded_at = os.clock()
    windower.ffxi.set_equip(best_slot, 3, best_bag) -- 3 is the ammo slot
    say('AutoRA: your ammo slot was empty. Putting on ' .. best.en)
    return true
end

-- Can you shoot from here? If not, also says what to do about it.
local in_spot = function(target, me)
    local far = math.sqrt(target.distance)
    local low, high = 0, FARTHEST
    local held_weapon = settings.Range ~= 'any' and weapon()
    local spot = held_weapon and SPOTS[held_weapon.range_type]
    if spot then -- anything else, like a throwing weapon, has no best distance
        local bodies = (me.model_size or 0) + (target.model_size or 0) + ((target.model_size or 0) > 1.6 and 0.1 or 0)
        local best = settings.Range == 'best'
        low, high = bodies + spot[best and 2 or 1], math.min(FARTHEST, bodies + spot[best and 3 or 4])
    end
    if far < low then return false, 'back', ('AutoRA: too close at %.1f. Shoots from %.1f to %.1f yalms'):format(far, low, high) end
    if far > high then return false, 'closer', ('AutoRA: too far at %.1f. Shoots from %.1f to %.1f yalms'):format(far, low, high) end
    return true
end

-- Says why it waits, once, and not over and over while you walk around the edge.
local tell_wait = function(why, text)
    if why == told or os.clock() - told_at < 5 then return end
    told, told_at = why, os.clock()
    say(text)
end

local start = function()
    auto, held, told, told_at = true, false, nil, -100
    say('AutoRA  STARTING~~~~~~~~~~~~~~')

    local target, me = windower.ffxi.get_mob_by_target('t'), windower.ffxi.get_mob_by_target('me')
    if target and me then
        local ok, why, text = in_spot(target, me)
        if not ok then return tell_wait(why, text) end
    end
    if load_bullet() then -- it takes a moment to be on
        ready_at = os.clock() + RETRY
        coroutine.schedule(function() if auto and autopilot.may() then shoot() end end, 1)
        return
    end
    shoot()
end

local stop = function()
    auto, held = false, true
    say('AutoRA  STOPPING ~~~~~~~~~~~~~~')
end

local haltontp = function()
    settings.HaltOnTp = not settings.HaltOnTp
    config.save(settings)

    if settings.HaltOnTp then
        say('AutoRA will halt upon reaching 1000 TP')
    else
        say('AutoRA will no longer halt upon reaching 1000 TP')
    end
end

local autostart = function()
    settings.AutoStart = not settings.AutoStart
    held = false
    config.save(settings)
    say(settings.AutoStart and 'AutoRA will start by itself when you fight in range' or 'AutoRA will only start when you tell it to')
end

local range = function(where)
    where = where and where:lower()
    if RANGES[where] then
        settings.Range = where
        config.save(settings)
        told = nil
    elseif where then
        return say('AutoRA: //ara range any, good (Square Shot) or best (True Shot)')
    end
    say('AutoRA shoots ' .. (RANGES[settings.Range] or RANGES.any))
end

local check = function()
    local player = windower.ffxi.get_player()
    if not player then return end
    if not autopilot.may() then -- a GM wrote to you: it is over, also in this fight
        auto, held = false, true
        return
    end
    if player.status ~= 1 then
        held, told = false, nil
        return
    end
    if not auto and (held or not settings.AutoStart) then return end

    if player.vitals.tp >= 1000 and settings.HaltOnTp then -- one that starts by itself goes on when the TP is used
        if auto then
            auto = false
            say('AutoRA  HALTING AT 1000 TP ~~~~~~~~~~~~~~')
        end
        return
    end

    local target, me = windower.ffxi.get_mob_by_target('t'), windower.ffxi.get_mob_by_target('me')
    if not target or not me or target.spawn_type ~= 16 or target.hpp == 0 then return end
    local walking = last_x and (math.abs(me.x - last_x) > 0.05 or math.abs(me.y - last_y) > 0.05)
    last_x, last_y = me.x, me.y
    if walking or os.clock() < ready_at then return end -- walking interrupts a shot
    if not auto and not weapon() then return end

    local ok, why, text = in_spot(target, me)
    if not ok then return tell_wait(why, text) end
    told = nil
    if load_bullet() then
        ready_at = os.clock() + 1
        return
    end
    shoot()
end

windower.register_event('prerender', function()
    local now = os.clock()
    if not (auto or held or settings.AutoStart) or now - looked_at < 0.2 then return end
    looked_at = now
    check()
end)

windower.register_event('action', function(action)
    local player = windower.ffxi.get_player()
    if not player or action.actor_id ~= player.id then return end
    if action.category == 2 then -- a shot went off
        ready_at = os.clock() + settings.Delay
    elseif action.category == 12 then -- one begins, or (28787) was interrupted
        ready_at = os.clock() + (action.param == 28787 and settings.Delay or LONGEST)
    end
end)

windower.register_event('addon command', function(command, ...)
    command = command and command:lower() or 'help'

    if command == 'start' then
        start()
    elseif command == 'stop' then
        stop()
    elseif command == 'shoot' then
        shoot()
    elseif command == 'reload' then
        config.reload(settings)
    elseif command == 'haltontp' then
        haltontp()
    elseif command == 'range' then
        range(...)
    elseif command == 'autostart' then
        autostart()
    elseif command == 'help' then
        say('AutoRA  v' .. _addon.version .. ' commands:')
        say('//ara [options]')
        say('    start      - Starts auto attack with ranged weapon')
        say('    stop       - Stops auto attack with ranged weapon')
        say('    haltontp   - Toggles automatic halt upon reaching 1000 TP')
        say('    range any, good or best - Where to shoot from: anywhere, Square Shot or True Shot distance')
        say('    autostart  - Toggles starting by itself when you fight in range')
        say('    help       - Displays this help text')
        say(' ')
        say('AutoRA will only automate ranged attacks if your status is "Engaged".  Otherwise it will always fire a single ranged attack.')
        say('To start auto ranged attacks without commands use the key:  Ctrl+D')
        say('To stop auto ranged attacks in the same manner:  Alt+D')
    end
end)

windower.register_event('unload', function() -- AutoPilot: give the keys back
    auto = false
    windower.send_command('unbind ^d')
    windower.send_command('unbind !d')
end)

--Copyright © 2013, Banggugyangu
--All rights reserved.

--Redistribution and use in source and binary forms, with or without
--modification, are permitted provided that the following conditions are met:

--    * Redistributions of source code must retain the above copyright
--      notice, this list of conditions and the following disclaimer.
--    * Redistributions in binary form must reproduce the above copyright
--      notice, this list of conditions and the following disclaimer in the
--      documentation and/or other materials provided with the distribution.
--    * Neither the name of <addon name> nor the
--      names of its contributors may be used to endorse or promote products
--      derived from this software without specific prior written permission.

--THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
--ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
--WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
--DISCLAIMED. IN NO EVENT SHALL <your name> BE LIABLE FOR ANY
--DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
--(INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
--LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND
--ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
--(INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
--SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
