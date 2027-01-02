-- The GM stop: a GM wrote to you, so everything that acts by itself stops, and stays stopped until you type //ap gm ok.
-- AutoPilot never answers a GM and never starts again by itself. You read your chat and answer yourself.
--
-- The lock is shared.gm = {at = os.time(), test = true for //ap gm test, unread = its file could not be read, saved = it is in the file}, or nil.
-- It is kept for each character in data/gm_NAME.json, so a reload, a new login or another job doesn't take it away.
-- Three things keep it stopped: AutoPilot.lua decides nothing while gm.locked(), what starts something asks gm.refuses() or gm.why()
-- first, and the door at the end of this file lets nothing through that would reach the game, whoever sends it.
local json = require('lib/json')
local files = require('lib/files')
local gm = {}

local GM_PROMPT = 12   -- a kind of chat only GMs have, see res/chat.lua
local LOOK = 0.5       -- seconds between two looks at the box and the file
local RETRY = 5        -- seconds until it tries to save again
local SAY_AGAIN = 3    -- seconds before the same refusal is said again

local given            -- what AutoPilot.lua hands over, see gm.setup
local box
local who              -- the character the lock is about
local locks = {}       -- by name: the lock, or false when there is none
local nobodys          -- a lock from before we knew your name
local save_at, look_at, save_told = 0, 0, false
local stops = 0        -- how often it was locked, so what was on its way from before that can tell
local refused, refused_at -- the last refusal, and when it was said
-- These two are true only during one call, and every frame puts them back in case that broke.
local asked = false    -- you, or the page, asked for something just now: say why it doesn't come
local hand = false     -- GearSwap works on a line you typed yourself

function gm.locked() return given ~= nil and given.shared.gm ~= nil end
function gm.stops() return stops end
-- For the page and whoever else wants to show it: the lock, or nil.
function gm.state() return given and given.shared.gm end

-- Did a GM write this? data is packet 0x017, a line in chat. Only the game's own mark counts, never a name or what it says.
-- The mark is the lowest bit of byte 6, which puts [GM] in front of the line. The 8 there is something else: a system text the game looks up itself.
function gm.wrote(data) return data:byte(5) == GM_PROMPT or (data:byte(6) or 0) % 2 == 1 end

-------------------------------------------------------------------- what it says

local function when(lock)
    if not lock.at then return 'earlier' end
    return 'at ' .. os.date(os.date('%x', lock.at) == os.date('%x') and '%H:%M' or '%H:%M on %d %B', lock.at)
end

-- The whole message, for the box and for chat.
local function message(lock)
    if lock.test then
        return ('TEST %s: this is what you see when a GM writes to you. AutoPilot has stopped everything. Type //ap gm ok when you want to use it again.'):format(when(lock))
    elseif lock.unread then
        return ("AutoPilot can't read whether a GM wrote to you, so it has stopped everything. Read your chat. Type //ap gm ok when you want to use it again. (data/gm_%s.json is damaged)"):format(who or '')
    end
    return ('A GM wrote to you %s. AutoPilot has stopped everything. Read your chat and answer yourself. Type //ap gm ok when you want to use it again.'):format(when(lock))
end

-- Why something doesn't start now, or nil when it may.
function gm.why()
    local lock = gm.state()
    if not lock then return end
    if lock.test then return 'Not now: this is a test of the GM stop. Type //ap gm ok to end it' end
    return ('Not now: %s. Answer first, then type //ap gm ok'):format(lock.unread and "it can't read whether a GM wrote to you" or 'a GM wrote to you ' .. when(lock))
end

-- Says why. The same only once in a few seconds.
local function refuse()
    local text, now = gm.why(), os.clock()
    if text and not (refused == text and now - refused_at < SAY_AGAIN) then given.say(text) end
    refused, refused_at = text, now
end
function gm.say_why() if gm.locked() then refuse() return true end end

-- Does something you asked for. What the door stops meanwhile is told to you.
function gm.asking(fn, ...)
    if not gm.locked() then return fn(...) end
    asked, refused = true, nil
    local a, b, c = fn(...)
    asked = false
    return a, b, c
end

-- The line of text in three or four, as wide as the other boxes.
local function folded(text)
    local lines, line = {}, ''
    for word in text:gsub('//ap gm ok', '//ap_gm_ok'):gmatch('%S+') do -- what you have to type stays in one piece
        if #line + #word > 58 then lines[#lines + 1], line = line, '' end
        line = line == '' and word or line .. ' ' .. word
    end
    lines[#lines + 1] = line
    return (table.concat(lines, '\n'):gsub('//ap_gm_ok', '//ap gm ok'))
end

local function show_box()
    local lock = gm.state()
    if lock and windower.ffxi.get_info().logged_in then
        box:text(folded(message(lock)))
        box:show()
    else box:hide() end
end

-------------------------------------------------------------------- the file

local function path(name) return windower.addon_path .. 'data/gm_' .. name .. '.json' end

-- The lock in the file, or false. A file that is there but can't be read counts as locked: a GM may have written.
local function read(name)
    local file = path(name)
    if not windower.file_exists(file) and not windower.file_exists(file .. '.new') then return false end
    local ok, t = pcall(function() return json.decode(files.read(file) or '') end)
    t = ok and type(t) == 'table' and t or {}
    if t.locked == false then return false end
    if t.locked ~= true then return {unread = true, saved = true} end
    return {at = tonumber(t.at), test = t.test == true or nil, saved = true}
end

local function save()
    local lock = who and locks[who]
    if not lock or lock.saved then return end
    local ok, done = pcall(files.write, path(who), json.encode({locked = true, at = lock.at, test = lock.test or false}))
    if ok and done then lock.saved, save_told = true, false return end
    save_at = os.clock() + RETRY
    if save_told then return end
    save_told = true
    given.say(("That a GM wrote to you couldn't be saved in data/gm_%s.json. Everything stays stopped, and it tries again. Don't reload AutoPilot until you have answered"):format(who))
end

-- Takes the file away. Returns whether the lock is out of it.
local function forget(name)
    local file = path(name)
    os.remove(file)
    os.remove(file .. '.new')
    if not windower.file_exists(file) and not windower.file_exists(file .. '.new') then return true end
    local ok, done = pcall(files.write, file, '{"locked":false}')
    return ok and done
end

-- Whose lock it is: call it with the name of who is playing. Nothing happens while that stays the same.
function gm.playing(name)
    if not name or name == who then return end
    who, save_told = name, false
    if nobodys then locks[name], nobodys = nobodys, nil end
    if locks[name] == nil then locks[name] = read(name) end
    given.shared.gm = locks[name] or nil
    save()
end

-------------------------------------------------------------------- locking and unlocking

-- Runs every stop. One that breaks doesn't keep the others from running.
local function stop_all()
    for _, stop in ipairs(given.stops) do
        local ok, problem = pcall(stop[2])
        if not ok then given.note(('The GM stop could not stop %s: %s'):format(stop[1], tostring(problem))) end
    end
end

-- First the lock itself, then everything stops, then the file, and the box and chat last.
local function lock(test)
    local now = who and locks[who] or not who and nobodys
    if now and (test or not now.test and not now.unread) then return false end
    local new = {at = os.time(), test = test or nil}
    given.shared.gm, stops = new, stops + 1
    if who then locks[who] = new else nobodys = new end
    stop_all()
    pcall(save)
    pcall(show_box)
    given.note(test and 'TEST of the GM stop: everything stopped' or 'A GM wrote to you: everything stopped')
    given.say(message(new))
    return true
end

-- Takes the lock off. Nothing starts by itself: what was waiting is dropped first, while it is still locked.
local function unlock()
    stop_all()
    local gone = not who or forget(who)
    if who then locks[who] = false end
    given.shared.gm, nobodys = nil, nil
    show_box()
    given.note('You answered: AutoPilot can be used again')
    given.say('AutoPilot can be used again. Nothing started by itself: turn on what you want, like //ap on')
    if not gone then given.say(("data/gm_%s.json couldn't be removed, so it is stopped again after a reload. Delete that file yourself"):format(who)) end
end

-- //ap gm, //ap gm test and //ap gm ok
function gm.command(what)
    if what == 'ok' then
        if gm.locked() then return unlock() end
        return given.say('No GM wrote to you, so nothing is stopped')
    elseif what == 'test' then
        if not lock(true) then given.say('It is stopped already: ' .. message(gm.state())) end
    elseif what then given.say('Use //ap gm, //ap gm test or //ap gm ok')
    elseif gm.locked() then given.say(message(gm.state()))
    else given.say('No GM wrote to you. If one does, everything stops until you type //ap gm ok. //ap gm test shows what that looks like') end
end

-------------------------------------------------------------------- what starts something

local function any() return true end
local function one_of(text)
    local t = {}
    for word in text:gmatch('%S+') do t[word] = true end
    return function(a2) return t[a2 or ''] end
end
local function not_of(text, bare) -- bare: whether the command alone starts something, too
    local is = one_of(text)
    return function(a2) if not a2 then return bare end return not is(a2) end
end
-- By command: whether it starts something, from its second and third word. The rest only looks, stops or changes a setting.
local STARTS = {
    on = any, toggle = any,
    fish = function(a2) return not a2 or a2 == 'on' or a2 == 'start' end,
    craft = not_of('stop off'),
    pact = not_of('stop off list assault'),
    skillup = not_of('stop off', true),
    follow = function(a2, a3) return a2 and a2 ~= 'off' and not tonumber(a2) and not (a2 == 'me' and a3 == 'off') end,
    route = one_of('start on'),
    invite = function(a2, a3) return a2 == 'now' or a2 == 'sync' and a3 == 'now' end,
    profile = function(a2, a3) return a2 == 'start' and a3 == 'now' end,
}
STARTS.fishing, STARTS.bp, STARTS.skill, STARTS.routes, STARTS.profiles = STARTS.fish, STARTS.pact, STARTS.skillup, STARTS.route, STARTS.profile
-- The same for the built-in tools, by any of their commands.
local TOOLS = {
    autora = one_of('start shoot'), treasury = one_of('lotall passall done'), pouches = not_of('on off original ours'),
    scoreboard = one_of('report reportstat rs'),
}
TOOLS.ara, TOOLS.tr, TOOLS.sb = TOOLS.autora, TOOLS.treasury, TOOLS.scoreboard

local function starts(list, cmd, a2, a3)
    local is = list[cmd]
    return is and is(a2 and a2:lower(), a3 and a3:lower())
end

-- A command after //ap: says why and returns true when it has to wait.
function gm.refuses(cmd, a2, a3)
    if not gm.locked() or not (starts(STARTS, cmd, a2, a3) or starts(TOOLS, cmd, a2, a3)) then return false end
    refused = nil
    refuse()
    return true
end
-- A command of a built-in tool, like //ara start.
function gm.refuses_tool(cmd, a2)
    if not gm.locked() or not starts(TOOLS, cmd:lower(), a2) then return false end
    refused = nil
    refuse()
    return true
end

-- What the page asks: by address, whether it starts something.
local function button(body)
    local ok, b = pcall(json.decode, body)
    return ok and type(b) == 'table' and (b.key or '') .. ' ' .. (b.id or '') or ''
end
local PRESSES = {['inviting syncnow'] = true, ['follow target'] = true, ['follow me'] = true, ['autora start'] = true, ['scoreboard report'] = true,
    ['modes warp'] = true, ['modes holla'] = true, ['modes dem'] = true, ['modes mea'] = true}
local ASKS = {
    auto = function(body) return body == 'on' end,
    fish = function(body) return body == 'on' end,
    craft = function(body) return body ~= 'stop' end,
    route = function(body) return body:match('^start') ~= nil end,
    use = function(body) local ok, b = pcall(json.decode, body) return not (ok and type(b) == 'table' and b.stop) end,
    ['tool-press'] = function(body) return PRESSES[button(body)] end,
    tool = function(body) return button(body) == 'follow who' and not body:find('"value"%s*:%s*""') end,
}
function gm.guard(routes)
    for address, is in pairs(ASKS) do
        local answer = routes['POST /' .. address]
        routes['POST /' .. address] = function(body)
            if gm.locked() and is(body) then return 400, 'txt', gm.why() end
            return answer(body)
        end
    end
end

-- Another of your game windows: "follow me" waits, and stopping doesn't. Returns true when it has to wait.
function gm.refuses_ipc(text)
    if not gm.locked() or not text:find('^autopilot follow ') and not text:find('^autopilot zoned ') or text:find(' follow off$') then return false end
    if text:find('^autopilot follow ') then refuse() end
    return true
end

-------------------------------------------------------------------- the door: what AutoPilot, its tools and its GearSwap send

local SAFE = {gs = true, gearswap = true, ap = true, autopilot = true, bind = true, unbind = true, wait = true} -- commands that do nothing in the game
local LUA = {load = true, unload = true, reload = true, l = true, u = true, r = true}
local GEAR = {[0x50] = true, [0x51] = true, [0x1A] = true, [0x36] = true, [0x37] = true} -- gear, and what you did yourself: GearSwap sends that on
local QUIET_LINE = {['/macro'] = true, ['/echo'] = true} -- only you see these

local function shut()
    if asked then refuse() end
end

-- A line for the game, like /ma "Cure" <me>
local function line_passes(text)
    local word = tostring(text):lower():match('^%s*(/%a+)')
    return QUIET_LINE[word] or hand and word ~= '/item'
end

-- A command for Windower. Every part of it has to be harmless.
local function command_passes(text)
    for part in tostring(text):gmatch('[^;]+') do
        local word, rest = part:match('^%s*@?%s*(%S*)%s*(.*)$')
        word = word:lower()
        if word == 'bind' then return true end -- what the key does is for when you press it
        local ok = word == '' or SAFE[word] or word == 'lua' and LUA[(rest:match('^%a+') or ''):lower()]
            or word == 'input' and line_passes(rest) or hand and word ~= 'input' and word ~= 'lua'
        if not ok then return false end
    end
    return true
end

-- GearSwap's packets: the gear, and your own action.
function gm.gear(id, data)
    if gm.locked() and not GEAR[id] then return end
    local was = hand
    hand = true
    windower.packets.inject_outgoing(id, data)
    hand = was
end
-- GearSwap hears a line you typed or a macro of yours: what it sends for that is yours too.
function gm.by_hand(fn, ...)
    if not gm.locked() then return fn(...) end
    hand = true
    local a, b = fn(...)
    hand = false
    return a, b
end

-- The door itself. lib/yours.lua puts its own ear in front of this, so this file is required first.
do
    local type_it, send, out, into = windower.chat.input, windower.send_command, windower.packets.inject_outgoing, windower.packets.inject_incoming
    windower.chat.input = function(text, ...)
        if gm.locked() and not line_passes(text) then return shut() end
        return type_it(text, ...)
    end
    windower.send_command = function(text, ...)
        if gm.locked() and not command_passes(text) then return shut() end
        return send(text, ...)
    end
    windower.packets.inject_outgoing = function(id, ...)
        if gm.locked() and not (hand and GEAR[id]) then return shut() end
        return out(id, ...)
    end
    windower.packets.inject_incoming = function(id, ...)
        if gm.locked() and id == 0x058 then return end -- it picks a target for you
        return into(id, ...)
    end
    for _, name in ipairs({'run', 'turn', 'follow', 'set_equip', 'lot_item', 'pass_item', 'drop_item', 'put_item', 'get_item', 'move_item', 'cancel_buff',
        'set_blue_magic_spell', 'remove_blue_magic_spell', 'reset_blue_magic_spells', 'set_attachment', 'remove_attachment', 'reset_attachments'}) do
        local act = windower.ffxi[name]
        if act then
            windower.ffxi[name] = function(...)
                if gm.locked() and not (name == 'run' and ... == false) then return shut() end
                return act(...)
            end
        end
    end
end

-------------------------------------------------------------------- listening

-- g: shared, say(text), note(text), box (from the texts library) and stops = {{name, function that stops it and drops what waits}}.
-- Call it before the game's other events are asked for, and before a profile is loaded.
function gm.setup(g)
    given, box = g, g.box
    gm.playing((windower.ffxi.get_player() or {}).name)
    windower.register_event('incoming chunk', function(id, data, _, injected)
        if id == 0x017 and not injected and gm.wrote(data) then lock() end
    end)
    windower.register_event('login', function(name) gm.playing(name or (windower.ffxi.get_player() or {}).name) end)
    windower.register_event('logout', function() who = nil box:hide() end) -- the lock itself stays until somebody logs in
    -- On its own, so it goes on when something else in AutoPilot breaks.
    windower.register_event('prerender', function()
        local now = os.clock()
        asked, hand = false, false
        if now < look_at and look_at - now <= LOOK then return end
        look_at = now + LOOK
        gm.playing((windower.ffxi.get_player() or {}).name)
        if now >= save_at then save() end
        show_box()
    end)
end

return gm
