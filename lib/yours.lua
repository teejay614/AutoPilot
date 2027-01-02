-- Your turn: what you press by hand while Auto is on. AutoPilot finishes what it is on and starts nothing new, your command goes
-- to the game once, and then Auto carries on. Without this the next trust or cure starts the moment the last one ends, and what
-- you press during a cast is lost: the game refuses it, and the built-in GearSwap throws it away before the game even hears it.
--
-- press() hears every line you type or a macro has. step() watches the one that waits, lib/brain.lua picks the moment, and
-- send() types it. shared.turn is the command it is about: {key, kind, name, text, state, at, ...}. state is
--   waiting  held back until AutoPilot is done, or until your ring is ready
--   going    in the hands of the game
--   pausing  you put on something to use, or are picking a target, so your command is about to come
-- Nothing is ever sent twice: a second ring charge or potion is worse than one that didn't go off.
-- setup() gives what it needs from AutoPilot.lua, and lib/snapshot.lua reads the game for it.
require('lib/gm') -- its door goes in first, so nothing typed here gets around it
local yours = {}

local MOST = 30        -- seconds a command can wait for its turn, on top of the time a ring needs
local WORN_LONG = 60   -- it doesn't wait for gear that has to be on for longer than this
local RING_SPARE = 3   -- seconds to wait after a ring should be ready: the game is not that exact
local TO_WEAR = 4      -- seconds for something you just put on to be on
local TO_START = 3     -- seconds for the game to begin it
local TO_PRESS = 5     -- seconds to use a ring once it is ready, or to pick a target
local SOON = 5         -- seconds of recast that are worth waiting for
local SAY_AGAIN = 10   -- seconds before it says the same thing about the same command again
local AFTER = {item = 3} -- seconds after it is done in which one more press still belongs to it. 1 for the rest
local STILL = {spell = true, item = true, ra = true} -- you have to stand still for these

local KINDS = {['/ma'] = 'spell', ['/magic'] = 'spell', ['/song'] = 'spell', ['/so'] = 'spell', ['/ninjutsu'] = 'spell', ['/nin'] = 'spell',
    ['/ja'] = 'ja', ['/jobability'] = 'ja', ['/pet'] = 'ja', ['/bstpet'] = 'ja', ['/ms'] = 'ja', ['/monsterskill'] = 'ja',
    ['/ws'] = 'ws', ['/weaponskill'] = 'ws', ['/item'] = 'item',
    ['/ra'] = 'ra', ['/range'] = 'ra', ['/rangedattack'] = 'ra', ['/shoot'] = 'ra', ['/throw'] = 'ra', ['/equip'] = 'wear'}
-- What the game reports when each kind is done. Some abilities, like Jump, are reported like a weaponskill.
local DONE = {spell = {[4] = true}, item = {[5] = true}, ra = {[2] = true},
    ja = {[3] = true, [6] = true, [14] = true, [15] = true}, ws = {[3] = true, [6] = true, [14] = true}}
local BEGINS = {[7] = true, [8] = true, [9] = true, [12] = true}
local STARTED, STOPPED = 24931, 28787

local given, shared
local typing = {}      -- what AutoPilot, its GearSwap and its tools typed themselves: {line, till}
local typed_at = -100  -- when that was last a command
local last             -- your last command that is done: {key, till}
local told             -- the last thing it said: {key, till}
local worn = {}        -- by slot: {at, index, bag}, when the game said it is on
yours.held = nil       -- the line on its way now was held back, so the built-in GearSwap and tools leave it alone too

local function clean(text) return (text:gsub('<wait[%s%d%.]*>', ''):gsub('^%s+', ''):gsub('%s+$', '')) end
local function same_line(text) return clean(text):lower():gsub('%s+', ' ') end

-- What a typed line asks for, or nil when it is chat, moving, targeting or a menu. choose: you still have to pick the target.
function yours.parse(text)
    text = clean(text)
    local word, rest = text:match('^(/%a+)%s*(.*)$')
    local kind = word and KINDS[word:lower()]
    if not kind then return end
    if kind == 'wear' then rest = rest:gsub('^%S+%s*', '') end
    local name, target = rest:match('^"([^"]*)"%s*(%S*)')
    if kind == 'ra' then name, target = 'Ranged attack', rest
    elseif not name then
        name, target = rest:match('^(.-)%s+(<%S+>)$')
        if not name then name, target = rest:match('^(.-)%s+(%d+)$') end
        name, target = name or rest, target or ''
    end
    if name == '' then return end
    return {kind = kind, name = name, text = text, still = STILL[kind], choose = target:lower():find('^<st') ~= nil,
        key = (kind .. ':' .. name .. ':' .. target):lower()}
end

local function length(seconds) return ('%d:%02d'):format(math.floor(seconds / 60), math.floor(seconds % 60)) end

-- Can this command work? g: what snapshot.for_turn saw. Returns the seconds it needs first, or nil and why it can't.
function yours.check(turn, g, now)
    if g.cant then return nil, g.cant end
    if (g.recast or 0) > SOON then return nil, 'not ready for ' .. length(g.recast) end
    local wait = g.recast or 0
    if g.delay then
        if g.delay > WORN_LONG then return nil, ('it has to be on for %d minutes first'):format(math.ceil(g.delay / 60)) end
        if g.on_for then wait = math.max(wait, g.delay + RING_SPARE - g.on_for)
        elseif now - turn.at > TO_WEAR then return nil, 'you are not wearing it. //ap gs use ' .. turn.name:lower() .. ' puts it on and uses it'
        else wait = math.max(wait, g.delay + RING_SPARE) end
    end
    if g.blocked then wait = math.max(wait, 1) end -- asleep or stunned: when that is over
    return wait
end

local function say(turn, now, text)
    if told and told.key == turn.key and now < told.till then return end
    told = {key = turn.key, till = now + SAY_AGAIN}
    given.tell(turn.name .. ': ' .. text)
end

-- This one won't be used any more, or has been. GearSwap hears it once, so gear it put on for you can come off again.
local function drop(t)
    local done = t.done
    t.done = nil
    if done then done() end
end

-- This one is over. The one you pressed meanwhile is next.
local function over(now, more)
    local t = shared.turn
    shared.turn = t.after
    if t.after then t.after.at = now end
    last = {key = t.key, till = now + (more or 0)}
    drop(t)
end

-- Is AutoPilot done with what it was on?
local function free(turn, now)
    if shared.casting or now < shared.busy_until or now - typed_at < 1 then return false end
    if turn.still and shared.running or shared.back_to_it then turn.ran = now end
    return not turn.ran or now - turn.ran > 0.5
end

-- Puts a command in line. Returns false when it can't work, and then the one that waited keeps its place.
local function wait_for(turn, now)
    local t = shared.turn
    if t and t.state == 'going' and not t.after then -- it may work by the time this one is over, so that is looked at then
        t.after = turn
        return true
    end
    local needs, problem = yours.check(turn, given.look(turn, now), now)
    if problem then
        say(turn, now, problem)
        return false
    end
    if t and t.state == 'going' then
        drop(t.after)
        t.after = turn
        return true
    end
    if t then over(now) end
    turn.needs = needs
    shared.turn = turn
    return true
end

local function known(key, now) -- the same one again
    local t = shared.turn
    if t and t.state ~= 'pausing' and (t.key == key or t.after and t.after.key == key) then return true end
    return last and last.key == key and now < last.till
end

local function new(cmd, state, now)
    cmd.state, cmd.at = state, now
    return cmd
end

-- Was this line typed by AutoPilot itself, or by something in it?
local function ours(text, now)
    local line = same_line(text)
    for i, x in ipairs(typing) do
        if x.line == line and now >= x.from and now < x.till then
            table.remove(typing, i)
            return true
        end
    end
end

-- A line on its way to the game. Returns true to hold it back. modified and blocked: what another addon made of it before us.
function yours.press(text, now, modified, blocked)
    yours.held = nil
    if not given or ours(text, now) or blocked or modified == '' then return false end
    local cmd = yours.parse(modified or text)
    if not cmd or not given.wanted() then return false end
    if known(cmd.key, now) then
        yours.held = text
        return true
    end
    local t = shared.turn
    if cmd.kind == 'wear' then
        local delay = given.delay(cmd.name)
        if delay and delay <= WORN_LONG and not t then
            shared.turn = new(cmd, 'pausing', now)
            cmd.till = now + delay + RING_SPARE + TO_PRESS
        end
        return false
    elseif cmd.choose then -- the game asks for the target first, and then has the command
        if not t or t.state == 'pausing' then
            shared.turn = new(cmd, 'pausing', now)
            cmd.till = now + TO_PRESS
        end
        return false
    end
    new(cmd, 'waiting', now)
    if (not t or t.state == 'pausing') and free(cmd, now) then
        local g = given.look(cmd, now)
        if not g.delay or g.on_for and g.on_for >= g.delay or g.cant then -- nothing to wait for. If it can't work, the game says why
            if t then over(now) end
            cmd.state, cmd.sent = 'going', now
            shared.turn = cmd
            return false
        end
    end
    wait_for(cmd, now)
    yours.held = text
    return true
end

-- //gs c warp and the like: GearSwap puts the ring on, and this uses it when it is ready. done() is for when it can come off again.
-- Returns nothing when Auto is off, so GearSwap does it by itself, 'again' when it was already asked, or whether it will.
function yours.use(name, now, done)
    if not given or not given.wanted() then return end
    local cmd = yours.parse('/item "' .. name .. '" <me>')
    if known(cmd.key, now) then return 'again' end
    local t = shared.turn
    if t and t.state == 'going' and t.kind == 'item' and given.delay(t.name) then -- it would go on over the ring you are using
        say(cmd, now, 'you are using ' .. t.name .. '. Press it again after that')
        return 'no'
    end
    cmd.done = done
    return wait_for(new(cmd, 'waiting', now), now) and 'yes' or 'no'
end

-- Something you asked GearSwap for, like //gs c food: the same as pressing it.
function yours.type(text, now)
    if not yours.press(text, now) then yours.input(text) end
end

-- A tool, like RollTracker, stopped this line and asks you to press it again. So it is over, and the next press counts.
function yours.stopped(text, now)
    local t, cmd = shared and shared.turn, yours.parse(text)
    if not t or not cmd or t.key ~= cmd.key or t.state ~= 'going' or t.ends then return end
    over(now)
    last = nil
end

-- Watches the command that has its turn. Call it often.
function yours.step(now)
    local t = shared.turn
    if not t then return end
    if t.state == 'pausing' then
        if now > t.till then over(now) end
    elseif t.state == 'going' then
        if t.ends then
            if now > t.ends then over(now) end
        elseif now - t.sent > TO_START then
            if t.held then say(t, now, 'it did not go off, ' .. (t.why or 'the game refused it')) end
            over(now)
        end
    else
        local g = given.look(t, now)
        local needs, problem = yours.check(t, g, now)
        if not problem and now - t.at > MOST + (g.delay or 0) then problem = 'it could not be used in time' end
        if problem then
            say(t, now, problem)
            return over(now)
        end
        t.needs = needs
        t.ready = needs <= 0 and free(t, now)
    end
end

-- What lib/brain.lua has to know: {text, still, ready, cure = a cure for somebody about to die may still go first}.
function yours.view()
    local t = shared.turn
    if not t then return end
    local left = t.state == 'waiting' and t.needs or 0
    return {name = t.name, text = 'Your turn: ' .. t.name .. (left > 1 and (' in %ds'):format(math.ceil(left)) or ''),
        still = t.still and t.state ~= 'pausing' and left <= 1, ready = t.state == 'waiting' and t.ready,
        cure = t.state == 'pausing' or t.state == 'waiting' and (left > 5 or not t.cured)}
end

-- Now: types it, once.
function yours.send(now)
    local t = shared.turn
    if not t or t.state ~= 'waiting' then return end
    t.state, t.sent, t.held = 'going', now, true
    yours.input(t.text)
end

-- What happens in battle: did yours begin, stop or finish? What AutoPilot was on can still land while you pick a target,
-- and a trust it called too, so it looks at what it was.
function yours.seen(a, me, now)
    local t = shared.turn
    if not t or a.actor_id ~= me or t.state == 'waiting' or t.kind == 'wear' then return end
    local picking = t.state == 'pausing'
    if BEGINS[a.category] then
        local first = a.targets and a.targets[1] and a.targets[1].actions and a.targets[1].actions[1]
        if picking and (a.param == STOPPED or not first or not given.is(t, first.param)) then return end
    elseif (picking or t.kind == 'spell' or t.kind == 'item') and not given.is(t, a.param) then return end
    if BEGINS[a.category] and a.param == STOPPED then over(now, 1)
    elseif BEGINS[a.category] and a.param == STARTED or a.category == 7 then
        t.state, t.ends = 'going', now + given.time(t) + TO_START
    elseif DONE[t.kind][a.category] then
        if t.kind == 'item' or t.kind == 'ra' then shared.busy_until = math.max(shared.busy_until, now + 1.5) end -- the game needs a moment
        over(now, AFTER[t.kind] or 1)
    end
end

-- The game says why something didn't work.
function yours.refused(why)
    local t = shared.turn
    if t and t.state == 'going' and not t.ends then t.why = why end
end

-- The game says what you wear in a slot now, from its 0x050 packet.
function yours.wears(data, now) worn[data:byte(6)] = {at = now, index = data:byte(5), bag = data:byte(7)} end
-- How long this has been on. Long ago when it was on before AutoPilot started.
function yours.on_for(slot, index, bag, now)
    local w = worn[slot]
    return w and w.index == index and w.bag == bag and now - w.at or 9999
end

-- Is it busy with this piece of gear? Then it has to stay on.
function yours.using(name)
    local t = shared and shared.turn
    return t and (t.kind == 'item' or t.kind == 'wear') and t.name:lower() == name:lower() or false
end

-- Forgets everything. why: said when a command of yours was still waiting.
function yours.stop(now, why)
    local t = shared.turn
    if not t then return end
    if t.state == 'waiting' and why then given.tell(('%s: not used, %s. Press it again'):format(t.name, why)) end
    if t.after then drop(t.after) end
    t.after = nil
    over(now)
end

------------------------------------------------------------------ what AutoPilot types itself

local function mark(line, from, now)
    for i = #typing, 1, -1 do if now > typing[i].till then table.remove(typing, i) end end
    local cmd = yours.parse(line)
    if not cmd or cmd.kind == 'wear' then return end
    typing[#typing + 1] = {line = same_line(line), from = from, till = from + 2}
    if from <= now then typed_at = now end
end

-- Everything AutoPilot, its displays and its GearSwap type goes through these two, so what is left is yours.
local type_it, send = windower.chat.input, windower.send_command
function yours.input(text)
    mark(text, os.clock(), os.clock())
    return type_it(text)
end
windower.chat.input = yours.input
windower.send_command = function(text, ...)
    local now = os.clock()
    local from = now
    for part in tostring(text):gmatch('[^;]+') do
        local wait, line = part:match('^@?%s*wait%s+([%d.]+)'), part:match('^@?%s*input%s+(/.*)$')
        if wait then from = from + (tonumber(wait) or 0) elseif line then mark(line, from, now) end
    end
    return send(text, ...)
end

function yours.setup(g) given, shared = g, g.shared end

-- Its switch, on the Config page and with //ap yourturn.
function yours.switch(on, now)
    given.settings.your_turn = on
    if not on then yours.stop(now) end
    given.save()
end

return yours
