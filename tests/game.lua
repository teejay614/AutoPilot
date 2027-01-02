-- A pretend game and a pretend Windower: just enough for AutoPilot to run in.
-- Tests change `game`, let time go by with play(), and look at what AutoPilot typed, said and drew.
ran = {} -- [file][line a function starts on] = true, for --coverage

------------------------------------------------------------------ plain Lua instead of Windower's

local plain_loadstring = loadstring
local error = error -- a library puts one in its place that only writes in chat
function loadfile(path)
    local f = py.load(path)
    if not f then return nil, 'cannot open ' .. path end
    local chunk = plain_loadstring(f.text, '@' .. f.name)
    if chunk then return chunk end
    return plain_loadstring(f.plain(), '@' .. f.name)
end
function dofile(path) return assert(loadfile(path))() end
package.path = ROOT .. '/addons/AutoPilot/?.lua;' .. ROOT .. '/addons/libs/?.lua;' .. ROOT .. '/addons/libs/?/init.lua'
package.loaders[2] = function(name)
    for pattern in package.path:gmatch('[^;]+') do
        local path = pattern:gsub('%?', (name:gsub('%.', '/')))
        if py.isfile(path) then return assert(loadfile(path)) end
    end
    return '\n\tno file for ' .. name
end
local open = io.open
function io.open(path, mode)
    if path:find('%.DAT$') then return {seek = function() end, read = function(_, n) return ('\0'):rep(n) end, close = function() end} end -- the game's own files: empty pictures
    return open(py.real(path), mode)
end
bit = py.bits
for _, name in ipairs({'sqlite3', 'mime.core', 'socket.core'}) do package.preload[name] = function() return {} end end -- come with Windower
package.preload.bit = function() return bit end

-- Packing numbers for packets. What the game does with a packet can't be tested here, so only whole numbers work.
package.preload.pack = function()
    local SIZE = {b = 1, B = 1, c = 1, C = 1, h = 2, H = 2, i = 4, I = 4, l = 4, L = 4, f = 4}
    function string.pack(format, ...)
        local out, args, n = {}, {...}, 0
        for kind in format:gmatch('%a') do
            n = n + 1
            local v, size = args[n], SIZE[kind]
            if not size then out[#out + 1] = tostring(v or '')
            else
                v = math.floor(tonumber(v) or 0) % 256 ^ size
                for _ = 1, size do
                    out[#out + 1] = string.char(v % 256)
                    v = math.floor(v / 256)
                end
            end
        end
        return table.concat(out)
    end
    function string.unpack(data, format, at)
        local out = {}
        at = at or 1
        for kind in format:gmatch('%a') do
            local size, v = SIZE[kind] or 1, 0
            for i = size - 1, 0, -1 do v = v * 256 + (data:byte(at + i) or 0) end
            at = at + size
            out[#out + 1] = v
        end
        return unpack(out)
    end
    return true
end

------------------------------------------------------------------ what comes out

chat, sent, typed, packets_sent, errors, turns, ipc = {}, {}, {}, {}, {}, {}, {} -- ipc: what it told AutoPilot in other game windows
boxes = {}      -- what the boxes on the screen say, by their name
sheets = {}     -- whether each picture and sheet of colour is on the screen, by its name
running = false -- the way it runs, or false
local OUT = {chat, sent, typed, packets_sent, errors, turns, ipc}
function clear() for _, t in ipairs(OUT) do for i = #t, 1, -1 do t[i] = nil end end end

------------------------------------------------------------------ the game

local BAGS = {[0] = 'inventory', 'safe', 'storage', 'temporary', 'locker', 'satchel', 'sack', 'case', 'wardrobe', 'safe2', 'wardrobe2', 'wardrobe3', 'wardrobe4',
    'wardrobe5', 'wardrobe6', 'wardrobe7', 'wardrobe8', 'recycle'}
local SLOTS = {'main', 'sub', 'range', 'ammo', 'head', 'neck', 'left_ear', 'right_ear', 'body', 'hands', 'left_ring', 'right_ring', 'back', 'waist', 'legs', 'feet'}

ME, BUDDY, PAL = 0x100001, 0x100002, 0x100003 -- ids like the game's: small ones would look like places in a list
game = {
    clock = 100, zone = 291, logged_in = true, -- Reisenjima, so not a town
    player = {id = ME, index = 1, name = 'Tester', nation = 0, superior_level = 5, jobs = {}, status = 0, main_job = 'COR', main_job_id = 17, main_job_level = 99, sub_job = 'NIN', sub_job_id = 13, sub_job_level = 49,
        buffs = {}, vitals = {tp = 0, hp = 1000, max_hp = 1000, hpp = 100, mp = 1000, max_mp = 1000, mpp = 100}, job_points = {}, merits = {}, skills = {}},
    mobs = {}, -- everyone and everything, by id
    target = nil, battle_target = nil, pet = nil, -- ids
    party = {p0 = {name = 'Tester', zone = 291, hp = 1000, hpp = 100, mp = 1000, mpp = 100, tp = 0}, party1_count = 1},
    items = {treasure = {}, equipment = {}, gil = 0},
    spells = {}, abilities = {}, pet_commands = {}, weapon_skills = {}, -- what you can use
    ability_recasts = {}, spell_recasts = {},
}
for _, bag in pairs(BAGS) do
    game.items[bag] = {max = 80, count = 0, enabled = true}
    for i = 1, 80 do game.items[bag][i] = {id = 0, count = 0, status = 0, slot = i, bazaar = 0} end
end
for _, slot in ipairs(SLOTS) do game.items.equipment[slot], game.items.equipment[slot .. '_bag'] = 0, 0 end
for j in ('WAR MNK WHM BLM RDM THF PLD DRK BST BRD RNG SAM NIN DRG SMN BLU COR PUP DNC SCH GEO RUN'):gmatch('%a+') do game.player.jobs[j] = 99 end
game.mobs[ME] = {id = ME, race = 1, index = 1, name = 'Tester', x = 0, y = 0, z = 0, facing = 0, heading = 0, hpp = 100, distance = 0, status = 0, spawn_type = 13,
    valid_target = true, in_party = true, model_size = 0.5, movement_speed = 5, claim_id = 0, is_npc = false}

-- Puts an enemy (or anything else) in the world, `far` yalms in front of you.
function add_mob(m)
    local far = m.far or 3
    local mob = {id = m.id, index = m.id % 4096, name = m.name, x = far, y = 0, z = 0, facing = math.pi, heading = math.pi, hpp = 100, distance = far * far, status = 0, spawn_type = 16,
        valid_target = true, model_size = 0.5, movement_speed = 5, claim_id = 0, is_npc = true, charmed = false}
    for k, v in pairs(m) do if k ~= 'far' then mob[k] = v end end
    game.mobs[m.id] = mob
    return mob
end

-- Puts somebody in your party. place is like 'p1'.
function add_friend(place, id, name, hpp)
    hpp = hpp or 100
    local mob = add_mob({id = id, name = name, far = 5, spawn_type = 1, is_npc = false, in_party = true, hpp = hpp})
    game.party[place] = {name = name, zone = game.zone, hp = hpp * 10, hpp = hpp, mp = 100, mpp = 100, tp = 0, mob = mob}
    game.party.party1_count = game.party.party1_count + 1
    return game.party[place]
end

function health(who, hpp) -- who: what add_friend returned, or nil for you
    if who then who.hp, who.hpp, who.mob.hpp = hpp * 10, hpp, hpp
    else game.player.vitals.hp, game.player.vitals.hpp = hpp * 10, hpp end
end

function fight(mob)
    game.target, game.battle_target = mob.id, mob.id
    mob.claim_id, mob.status = ME, 1
    game.player.status, game.mobs[ME].status, game.player.target_index = 1, 1, mob.index
    game.player.in_combat = true
end
function stop_fighting()
    game.target, game.battle_target = nil, nil
    game.player.status, game.mobs[ME].status, game.player.target_index = 0, 0, nil
    game.player.in_combat = false
end

local function noop() end
local function copy(x) -- Windower gives out a new table each time, so nobody can change the game's
    if type(x) ~= 'table' then return x end
    local t = {}
    for k, v in pairs(x) do t[k] = copy(v) end
    return t
end
local function quiet(t) return setmetatable(t, {__index = function() return noop end}) end
local events, scheduled, next_event = {}, {}, 0
function listening() return #events end

windower = quiet({
    addon_path = ROOT .. '/addons/AutoPilot/', windower_path = ROOT .. '/', pol_path = ROOT .. '/', ffxi_path = ROOT .. '/',
    register_event = function(...)
        local names = {...}
        local fn = table.remove(names)
        next_event = next_event + 1
        for _, name in ipairs(names) do events[#events + 1] = {id = next_event, name = name, fn = fn} end
        return next_event
    end,
    unregister_event = function(id) for i = #events, 1, -1 do if events[i].id == id then table.remove(events, i) end end end,
    add_to_chat = function(_, text) chat[#chat + 1] = tostring(text) end,
    send_ipc_message = function(text) ipc[#ipc + 1] = text end,
    send_command = function(text)
        sent[#sent + 1] = text
        local seconds, line = text:match('^wait (%d+);(gs .*)$')
        line = line or text:match('^gs .*$')
        if line then coroutine.schedule(function() command(line) end, tonumber(seconds) or 0) end -- no addon is called gs, so Windower asks the others
    end,
    file_exists = function(path) return py.isfile(path) end,
    dir_exists = function(path) return py.isdir(path) end,
    create_dir = function(path) return py.mkdir(path) end,
    get_dir = function(path) return py.dir(path) end,
    convert_auto_trans = function(s) return s end, to_shift_jis = function(s) return s end, from_shift_jis = function(s) return s end,
    get_windower_settings = function() return {x_res = 1920, y_res = 1080, ui_x_res = 1920, ui_y_res = 1080} end,
    wc_match = function() return false end,
    text = quiet({
        set_text = function(name, text)
            boxes[name] = boxes[name] or {}
            boxes[name].text = text
        end,
        set_visibility = function(name, shown)
            boxes[name] = boxes[name] or {}
            boxes[name].shown = shown
        end,
        set_font = function(name, font) boxes[name] = boxes[name] or {} boxes[name].font = font end, -- how it looks
        set_font_size = function(name, size) boxes[name] = boxes[name] or {} boxes[name].size = size end,
        set_bg_color = function(name, alpha) boxes[name] = boxes[name] or {} boxes[name].solid = alpha end,
        set_bg_border_size = function(name, padding) boxes[name] = boxes[name] or {} boxes[name].padding = padding end,
        delete = function(name) boxes[name] = nil end,
        get_location = function() return 0, 0 end, -- for the mouse: where a box is and how big
        get_extents = function() return 100, 20 end,
    }),
    prim = quiet({set_visibility = function(name, shown) sheets[name] = shown end, delete = function(name) sheets[name] = nil end}),
    chat = quiet({input = function(text) typed[#typed + 1] = text end}),
    packets = quiet({
        inject_outgoing = function(id, data) packets_sent[#packets_sent + 1] = {id = id, data = data} end,
        inject_incoming = function(id, data) packets_sent[#packets_sent + 1] = {id = id, data = data, incoming = true} end,
        last_incoming = function() end,
        parse_action = function(data) return actions_by_packet[data] end,
    }),
    ffxi = quiet({
        get_info = function()
            return {logged_in = game.logged_in, language = 'English', zone = game.zone, server = game.server or 4, mog_house = false, menu_open = game.menu_open == true, target_arrow = {x = 0, y = 0, z = 0}, time = 600, day = 0, weather = 0, moon = 50}
        end,
        get_player = function() return game.logged_in and copy(game.player) or nil end,
        get_items = function(bag, slot)
            if not bag then -- with the numbers of each bag next to it
                for _, name in pairs(BAGS) do
                    local t, used = game.items[name], 0
                    for _, x in ipairs(t) do if x.id > 0 then used = used + 1 end end
                    game.items['max_' .. name], game.items['count_' .. name], game.items['enabled_' .. name] = t.max, used, t.enabled
                end
                return copy(game.items)
            end
            local t = game.items[BAGS[bag] or bag]
            if slot then return t[slot] or {id = 0, count = 0, status = 0, slot = slot} end
            return t
        end,
        get_spells = function() return game.spells end,
        get_abilities = function() return {weapon_skills = game.weapon_skills, job_abilities = game.abilities, job_traits = {}, pet_commands = game.pet_commands} end,
        get_ability_recasts = function() return game.ability_recasts end,
        get_spell_recasts = function() return game.spell_recasts end,
        get_bag_info = function(bag)
            local all = {}
            for _, name in pairs(BAGS) do all[name] = {max = game.items[name].max, count = 0, enabled = game.items[name].enabled} end
            return bag and all[BAGS[bag] or bag] or all
        end,
        get_mjob_data = function() return {} end, get_sjob_data = function() return {} end,
        get_key_items = function() return game.key_items or {} end,
        get_party = function()
            game.party.p0.mob = game.mobs[ME]
            return copy(game.party)
        end,
        get_party_info = function() return {party1_count = game.party.party1_count, party2_count = 0, party3_count = 0, alliance_leader = 0, party1_leader = game.party.party1_leader} end,
        get_mob_array = function() return copy(game.mobs) end,
        get_mob_by_id = function(id) return copy(game.mobs[id]) end,
        get_mob_by_index = function(index) for _, m in pairs(game.mobs) do if m.index == index then return copy(m) end end end,
        get_mob_by_name = function(name) for _, m in pairs(game.mobs) do if m.name == name then return copy(m) end end end,
        get_mob_by_target = function(...) -- the first of these there is
            for _, what in ipairs({...}) do
                local id = what == 'me' and ME or what == 't' and game.target or what == 'bt' and game.battle_target or what == 'pet' and game.pet
                if id and game.mobs[id] then return copy(game.mobs[id]) end
            end
        end,
        set_equip = function(slot, where, bag)
            local name = SLOTS[where + 1]
            game.items.equipment[name], game.items.equipment[name .. '_bag'] = slot, bag
            game.items[BAGS[bag]][slot].status = 5
        end,
        run = function(way) running = way end,
        turn = function(way) turns[#turns + 1] = way end,
    }),
})

------------------------------------------------------------------ the network: the browser page

local waiting -- a connection to the page's server
package.preload.socket = function()
    return quiet({tcp = function()
        return quiet({connect = function() return nil, 'timeout' end, bind = function() return 1 end, listen = function() return 1 end, accept = function()
            local c = waiting
            waiting = nil
            return c
        end})
    end, select = function(_, w) return {}, w end})
end

-- FFXIAH: every page it is asked for is kept in `asked`, and `ffxiah(path, cookie)` gives the answer, or nil for none. It comes in pieces.
asked, ffxiah = {}, function() end
-- whereisdi.com: every request is kept in `web`, and the site says DI is at `di_at`, or nothing at all when that is nil.
web, di_at = {}, 'Reisenjima in progress'
-- Slack: every post is kept in `slacked`, and it answers `slack_says`, or nothing at all when that is nil.
slacked, slack_says = {}, '200 OK'
local function whereisdi(request)
    local method, path = request:match('^(%u+) (%S+)')
    web[#web + 1] = {url = 'https://api.whereisdi.com' .. path, method = method, body = request:match('\r\n\r\n(.*)$'), text = request}
    if method == 'POST' then return 'HTTP/1.1 204 No Content\r\nConnection: close\r\n\r\n' end
    return di_at and 'HTTP/1.1 200 OK\r\nContent-Type: application/json\r\n\r\n{"data":[{"date_created":"' .. os.date('!%Y-%m-%dT%H:%M:%S') .. '.000Z","location":{"en_us":"' .. di_at .. '","max_age":86400}}]}'
end
package.preload.ssl = function()
    return {wrap = function()
        local shaken, request, answer = false, '', nil
        return quiet({
            dohandshake = function()
                if shaken then return true end
                shaken = true
                return nil, 'wantread'
            end,
            send = function(_, data, from)
                request = request .. data:sub(from or 1)
                return #data
            end,
            receive = function(_, n)
                if not answer and request:find('\r\nHost: api%.whereisdi%.com\r\n') then
                    if answer == nil then answer = whereisdi(request) or false end
                    if not answer then return nil, 'wantread', '' end
                    n = 1000
                elseif not answer and request:find('\r\nHost: hooks%.slack%.com\r\n') then
                    slacked[#slacked + 1] = {path = request:match('^POST (%S+)'), body = request:match('\r\n\r\n(.*)$')}
                    answer = slack_says and 'HTTP/1.1 ' .. slack_says .. '\r\n\r\nok' or false
                elseif not answer then
                    local path, site = request:match('^GET (%S+)'), request:match('Cookie: sid=(%d+)')
                    if request:find('\r\nHost: vana%-portal%.com\r\n') then path = 'vana-portal' .. path end
                    asked[#asked + 1] = {path = path, site = tonumber(site), text = request}
                    answer = ffxiah(path) or false
                end
                if not answer then return nil, 'wantread', '' end
                local part = answer:sub(1, n == 1000 and n or math.min(n, 40))
                answer = answer:sub(#part + 1)
                if answer == '' then return nil, 'closed', part end
                return nil, 'wantread', part
            end,
        })
    end}
end

-- Opens an address the way a browser does. Returns the status number and the text. fields = {Origin = false} leaves one out.
function browse(method, path, body, fields)
    body = body or ''
    local head = {Host = '127.0.0.1:2630', Origin = 'http://127.0.0.1:2630'}
    for k, v in pairs(fields or {}) do head[k] = v or nil end
    local text, answer = {method .. ' ' .. path .. ' HTTP/1.1'}, ''
    for k, v in pairs(head) do text[#text + 1] = k .. ': ' .. v end
    text[#text + 1] = 'Content-Length: ' .. #body
    local request = table.concat(text, '\r\n') .. '\r\n\r\n' .. body
    waiting = quiet({
        receive = function(_, n) -- in pieces, like a real connection
            local part = request:sub(1, n)
            request = request:sub(n + 1)
            if #part == n then return part end
            return nil, 'timeout', part
        end,
        send = function(_, data, from)
            local last = math.min(#data, from + 99999)
            answer = answer .. data:sub(from, last)
            return last
        end,
    })
    play(3)
    return tonumber(answer:match('^HTTP/1.1 (%d+)')), answer:match('\r\n\r\n(.*)$')
end

------------------------------------------------------------------ time

os.clock = function() return game.clock end
local function resume(co)
    local ok, wait = coroutine.resume(co)
    if not ok then errors[#errors + 1] = debug.traceback(co, tostring(wait))
    elseif coroutine.status(co) == 'suspended' then scheduled[#scheduled + 1] = {at = game.clock + math.max(tonumber(wait) or 0, 0.01), fn = co} end
end
local create = coroutine.create
if py.coverage then -- Lua watches each coroutine apart
    local function watch()
        local f = debug.getinfo(2, 'S')
        if not f or f.what == 'C' then return end
        local name = f.source:sub(2)
        ran[name] = ran[name] or {}
        ran[name][f.linedefined] = true
    end
    debug.sethook(watch, 'c')
    local real = coroutine.create
    create = function(fn)
        local co = real(fn)
        debug.sethook(co, watch, 'c')
        return co
    end
end
coroutine.schedule = function(fn, seconds)
    local co = type(fn) == 'thread' and fn or create(fn) -- what Windower gives back, to ask about or close
    scheduled[#scheduled + 1] = {at = game.clock + (seconds or 0), fn = co}
    return co
end
coroutine.sleep = function(seconds) if coroutine.running() then coroutine.yield(seconds) end end
coroutine.close = function(fn) for i = #scheduled, 1, -1 do if scheduled[i].fn == fn then table.remove(scheduled, i) end end end

local function due()
    while true do
        local first
        for i, e in ipairs(scheduled) do if e.at <= game.clock and (not first or e.at < scheduled[first].at) then first = i end end
        if not first then return end
        local fn = table.remove(scheduled, first).fn
        resume(type(fn) == 'thread' and fn or create(fn))
    end
end

-- Tells everyone who listens. Returns what they answered.
function fire(name, ...)
    local args, answers, all = {...}, {}, {}
    for i, e in ipairs(events) do all[i] = e end
    for _, e in ipairs(all) do
        if e.name == name then
            local ok, answer = xpcall(function() return e.fn(unpack(args)) end, debug.traceback)
            if not ok then errors[#errors + 1] = name .. ': ' .. tostring(answer)
            elseif answer ~= nil then answers[#answers + 1] = answer end
        end
    end
    due()
    return answers
end

-- What is pressed or typed in the game itself, like /item "Warp Ring" <me>. Everyone who listens can change it or stop it.
-- Returns what is left for the game, or nil when it was stopped. before: what an addon that loaded earlier made of it, '' when it stopped it.
function press(text, before)
    local all, now = {}, before or text
    for i, e in ipairs(events) do all[i] = e end
    for _, e in ipairs(all) do
        if e.name == 'outgoing text' then
            local ok, answer = xpcall(function() return e.fn(text, now, now == '') end, debug.traceback)
            if not ok then errors[#errors + 1] = 'outgoing text: ' .. tostring(answer)
            elseif answer == true then now = ''
            elseif type(answer) == 'string' then now = answer end
        end
    end
    return now ~= '' and now or nil
end

-- Lets time go by, in steps of 0.11 seconds. A wait of a minute or more takes steps of half a second, but not in its first and last five seconds:
-- so what comes right after the start, and what has happened or not at the end, is as exact as in a short wait.
-- closely: small steps all the way, for when something has to be seen quickly halfway too, as in a fight.
function play(seconds, closely)
    local from, till = game.clock, game.clock + seconds
    local long = seconds >= 60 and not closely
    repeat
        local big = long and game.clock > from + 5 and game.clock < till - 5.5
        game.clock = game.clock + (big and 0.5 or 0.11)
        due()
        fire('prerender')
    until game.clock >= till
end

-- Lets time go by until something is typed that matches. Returns it, or nil.
function wait_for(pattern, seconds)
    local from, till = #typed, game.clock + seconds
    while game.clock < till do
        play(0.1)
        for i = from + 1, #typed do if typed[i]:find(pattern) then return typed[i] end end
        from = #typed
    end
end

-- Plays until AutoPilot sends an attack (packet 0x01A, category 2), and returns the id of the enemy, or nil.
function wait_for_attack(seconds)
    local function number(data, at, size)
        local v = 0
        for i = size - 1, 0, -1 do v = v * 256 + (data:byte(at + i) or 0) end
        return v
    end
    local from, till = #packets_sent, game.clock + seconds
    while game.clock < till do
        play(0.1)
        for i = from + 1, #packets_sent do
            local p = packets_sent[i]
            if not p.incoming and p.id == 0x01A and number(p.data, 11, 2) == 2 then return number(p.data, 5, 4) end
        end
        from = #packets_sent
    end
end

------------------------------------------------------------------ helpers

actions_by_packet = {} -- what is in each 0x028 packet that act() made, so Windower can "read" it

local function words(line)
    local t = {}
    for w in line:gmatch('%S+') do t[#t + 1] = w end
    return unpack(t)
end
function ap(line) fire('addon command', words(line)) end                         -- //ap ...
function command(line) return #fire('unhandled command', words(line)) > 0 end    -- // anything else

-- The tests play as somebody who had AutoPilot already, so everything is on. start_addon(true) is somebody new.
function start_addon(new)
    local had = windower.addon_path .. 'data/settings.xml'
    if not new and not windower.file_exists(had) then
        local f = assert(io.open(had, 'wb'))
        f:write('<?xml version="1.1" ?>\n<settings>\n    <global>\n        <web_port>2630</web_port>\n    </global>\n</settings>\n')
        f:close()
    end
    _addon = {}
    assert(loadfile(windower.addon_path .. 'AutoPilot.lua'))()
    fire('load')
    play(8)
end

function id_of(list, name)
    for id, x in pairs(require('resources')[list]) do if type(x) == 'table' and x.en == name then return x.id or id end end
    error('The game has no ' .. name .. ' in ' .. list, 2)
end
function ids_of(list, names)
    local out = {}
    for i, name in ipairs(names) do out[i] = id_of(list, name) end
    return out
end
function knows(names) for _, name in ipairs(names) do game.spells[id_of('spells', name)] = true end end
function carry(at, name, count, status) game.items.inventory[at] = {id = id_of('items', name), count = count or 1, status = status or 0, slot = at, bazaar = 0} end
function wear(slot, name)
    carry(80, name, 1, 5)
    game.items.equipment[slot], game.items.equipment[slot .. '_bag'] = 80, 0
end

-- Changes your job, the way the game does it.
function become(main, sub)
    local p = game.player
    for id, j in pairs(require('resources').jobs) do
        if type(j) == 'table' and j.ens == main then p.main_job, p.main_job_id = main, id end
        if type(j) == 'table' and j.ens == sub then p.sub_job, p.sub_job_id = sub, id end
    end
    game.abilities, game.pet_commands, game.weapon_skills, game.spells = {}, {}, {}, {}
    game.ability_recasts, game.spell_recasts, p.buffs = {}, {}, {}
    stop_fighting()
    fire('job change')
    play(1)
    clear()
end

function bytes(x, size) -- a number the way packets have it
    local t = ''
    for _ = 1, size do t, x = t .. string.char(x % 256), math.floor(x / 256) end
    return t
end
-- Something somebody does in battle. hit is {message, param} and whatever else the game tells.
-- AutoPilot hears it as an event, the displays read it from the packet.
-- all: every swing of the attack, when there is more than one.
function act(actor, category, param, target, hit, all)
    local actions = {}
    for i, one in ipairs(all or {hit}) do
        local full = {reaction = 0, animation = 0, effect = 0, stagger = 0, knockback = 0, unknown = 0, has_add_effect = false, add_effect_animation = 0, add_effect_effect = 0, add_effect_param = 0, add_effect_message = 0,
            has_spike_effect = false, spike_effect_animation = 0, spike_effect_effect = 0, spike_effect_param = 0, spike_effect_message = 0}
        for k, v in pairs(one) do full[k] = v end
        actions[i] = full
    end
    local action = {actor_id = actor, category = category, param = param, recast = 0, unknown = 0, target_count = 1, targets = {{id = target, action_count = #actions, actions = actions}}}
    local packet = '\40' .. bytes(0, 3) .. '\0' .. bytes(game.clock * 100, 4)
    actions_by_packet[packet] = action
    fire('action', action)
    fire('incoming chunk', 0x028, packet, packet, false, false)
    actions_by_packet[packet] = nil
end
function begin_cast(actor, spell, target) act(actor, 8, 24931, target, {message = 327, param = id_of('spells', spell)}) end
function end_cast(actor, spell, target, message, param) act(actor, 4, id_of('spells', spell), target, {message = message, param = param or 0}) end
function end_ws(actor, ws, target, extra)
    local hit = {message = 185, param = 1000}
    for k, v in pairs(extra or {}) do hit[k] = v end
    act(actor, 3, id_of('weapon_skills', ws), target, hit)
end

local function has(list, pattern) for _, x in ipairs(list) do if x:find(pattern) then return x end end end
function said(pattern) return has(chat, pattern) end
function did(pattern) return has(typed, pattern) end
function ordered(pattern) return has(sent, pattern) end

function same(got, wanted, what)
    if got ~= wanted then error(('%s: got %s, wanted %s'):format(what or 'value', tostring(got), tostring(wanted)), 2) end
end
function check(ok, what)
    if ok then return ok end
    local function show(t) return #t == 0 and '-' or table.concat(t, ' | ', math.max(1, #t - 5)) end
    error(('%s\ntyped: %s\nchat: %s\ncommands: %s'):format(what, show(typed), show(chat), show(sent)), 2)
end
function read_file(path)
    local f = io.open(path, 'rb')
    if not f then return end
    local text = f:read('*a')
    f:close()
    return text
end

-- One test. It also fails when anything in the addon broke while it ran.
function test(name, fn)
    clear()
    local ok, problem = xpcall(fn, function(e) return debug.traceback(tostring(e), 2) end)
    if #errors > 0 then
        local seen, different = {}, {}
        for _, e in ipairs(errors) do
            local what = e:match('^[^\n]*')
            if not seen[what] then seen[what], different[#different + 1] = true, e end
        end
        problem = ('%sSomething broke, %d times: %s'):format(ok and '' or problem .. '\n', #errors, table.concat(different, '\n'))
        ok = false
    end
    report(name, not ok and problem or nil)
end
function run_tests(text, name) assert(plain_loadstring(text, '@' .. name))() end
