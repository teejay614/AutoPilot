-- Invites the players you allow when they send you a tell, as the addon PartyManager by Frodobald does.
-- It lets the fight end, sends your trusts away, invites them, waits until they are here, sets Level Sync if you want that, and then lets Auto go on.
-- Your trusts come back by themselves, for the places that are left: see lib/trustpresets.lua. Off until you switch it on.
-- setup() gives what it needs: say(text) in chat, send(text) types in the game, inject(id, data), ipc(text) and trust_by_name. Time is s.now.
-- What you chose is in data/NAME_invites.json.
local json, files, support = require('lib/json'), require('lib/files'), require('lib/support')
local inviting = {}

local PLACES = 6         -- in a party
local CALM = 3           -- seconds without a fight before it goes on
local ACCEPT = 180       -- seconds they have to accept
local ARRIVE = 600       -- seconds they have to get to you
local TRUST_REST = 120   -- seconds the game lets nobody call trusts after somebody joins or Level Sync changes
local TRUST_TIME = 90    -- seconds to call them all before it fights anyway
local SYNC_TIME = 10     -- seconds until Level Sync should be on
local UNSYNC_TIME = 45   -- and off: the game counts down from 30
local SYNC_BUFF = 269
local IPC = 'autopilot'
local TELL = 3           -- the kind of chat line

-- What they can say they come as, after your word. step: the place of a trust preset they fill.
local WORDS = {carry = {role = 'carry'}, dps = {role = 'dps'}, dd = {role = 'dps'}, healer = {role = 'healer', step = 'whm'}, whm = {role = 'healer', step = 'whm'},
    tank = {role = 'tank', step = 'tank'}, pld = {role = 'tank', step = 'tank'}, run = {role = 'tank', step = 'tank'}, support = {role = 'support'},
    geo = {role = 'support', step = 'geo'}, brd = {role = 'support', step = 'brd'}, cor = {role = 'support', step = 'cor'}, rdm = {role = 'support', step = 'rdm'}}
local LIMITS = {carry = 'carry', healer = 'healer', dps = 'DPS'} -- and what to call them in a tell
local OPEN = {inv = true, invite = true} -- with the word you start with, both work

-- The trusts that come first with players in your party. Of the healers only one, when nobody heals.
local FIRST = {'Monberaux', 'Cornelia', 'Sylvie (UC)'}

local given, trust_names = {}, {}
local owner, store -- whose choices these are, and the choices
local inbox, queue = {}, {} -- tells that came in, and who is next: {name, as}
local roles = {}   -- what somebody said they come as, by name
local levels = {}  -- by id: {job, level}
local job          -- what it is doing: {stage, name, since, ...}
local recall -- the trusts that were out before it sent them away, by the name of the spell
local fresh = {}  -- who joined without an invite from here, and when: {name = time}
local calm_since, before, synced_to, others_wait, last -- last: the last snapshot, to answer a command with

local function plain(name) return (name:lower():gsub('[^%w]', '')) end
local function fix(name) return name:sub(1, 1):upper() .. name:sub(2):lower() end

function inviting.setup(g)
    given, trust_names = g, {}
    for _, sp in pairs(g.trust_by_name) do trust_names[plain(sp.party_name)] = true end
end

------------------------------------------------------------------ what you chose

local function whole(x, usual) return type(x) == 'number' and x >= 0 and x <= 5 and x % 1 == 0 and x or usual end
local function is_name(x) return type(x) == 'string' and #x >= 3 and #x <= 15 and x:match('^%a+$') ~= nil end
local function clean(raw)
    local out = {on = raw.on == true, word = type(raw.word) == 'string' and raw.word:match('^%w+$') or 'inv', allowed = json.list({}),
        sync = (raw.sync == 'joined' or raw.sync == 'lowest' or is_name(raw.sync)) and raw.sync or 'off', limits = {}}
    local most = type(raw.limits) == 'table' and raw.limits or {}
    out.limits.carry, out.limits.healer, out.limits.dps = whole(most.carry, 5), whole(most.healer, 2), whole(most.dps, 3)
    for _, n in ipairs(type(raw.allowed) == 'table' and raw.allowed or {}) do if is_name(n) then out.allowed[#out.allowed + 1] = fix(n) end end
    out.first = json.list({})
    for _, n in ipairs(type(raw.first) == 'table' and raw.first or FIRST) do if given.trust_by_name[n] then out.first[#out.first + 1] = n end end
    return out
end
local function path() return windower.addon_path .. 'data/' .. owner .. '_invites.json' end
local function load()
    local p = windower.ffxi.get_player()
    if p and p.name ~= owner then
        owner, roles, before, synced_to, fresh = p.name, {}, nil, nil, {}
        store = clean(files.read_json(path()))
    end
    store = store or clean({}) -- nobody logged in yet
    return store
end
inviting.choices = load
function inviting.save()
    if owner and not files.write(path(), json.encode(store)) then given.say('Could not save who you invite') end
end

local function allowed(name)
    for i, n in ipairs(load().allowed) do if n == name then return i end end
end

------------------------------------------------------------------ what the game tells

-- A line of chat. Only tells count. step() looks at them, when it knows your party.
function inviting.chat(data)
    local gm = require('lib/gm')
    if data:byte(5) ~= TELL or gm.wrote(data) or gm.locked() or not load().on then return end -- a GM never gets an answer
    local name = data:sub(9, 23):match('^%a+')
    if name and allowed(fix(name)) then inbox[#inbox + 1] = {name = fix(name), text = (data:sub(24):match('^[^%z]*')):lower()} end
end

-- Somebody's job and levels: 0x0DD is somebody in your party, 0x0DF is you. Level Sync can lower them, so the highest counts while the job stays the same.
function inviting.levels(id, data)
    local who, main, level, master = require('lib/status').read_levels(id, data)
    if not who then return end
    local had, now = levels[who], level * 100 + master
    if not had or had.job ~= main or had.level < now then levels[who] = {job = main, level = now} end
end

------------------------------------------------------------------ who is here

-- The other players in your party, by name. One that isn't in sight counts too, and a trust that was just called doesn't.
local function people(s)
    local out, n = {}, 0
    for _, name in ipairs(s.party.others) do
        if not trust_names[plain(name)] then out[name], n = true, n + 1 end
    end
    return out, n
end
local function trusts_out(s)
    local _, n = people(s)
    return s.party.count - 1 - n > 0
end
local function member(s, name)
    for _, m in ipairs(s.members) do if m.name == name and not m.trust and not m.ally then return m end end
end
-- What they come as: what they said, or else their job. Somebody who said nothing and isn't here yet counts as DPS.
local function comes_as(s, name)
    if roles[name] then return roles[name] end
    local m = member(s, name)
    return m and m.job and WORDS[m.job:lower()] or WORDS.dps
end
local function count(s, role)
    local n = comes_as(s, s.player.name).role == role and 1 or 0
    for name in pairs((people(s))) do if comes_as(s, name).role == role then n = n + 1 end end
    for _, q in ipairs(queue) do if (q.as or WORDS.dps).role == role then n = n + 1 end end
    return n
end

-- The places of a trust preset that the players with you fill already, like {whm = 1}. nil when there are none, or this is off.
-- first: who you gave priority with //ap trust priority. That works with this off too.
function inviting.covered(s, first)
    if not first and not load().on then return end
    local _, n = people(s)
    if n == 0 then return end
    local out = {first = first or load().first, players = n}
    for name in pairs((people(s))) do
        local step = comes_as(s, name).step
        if step then out[step] = (out[step] or 0) + 1 end
    end
    out.healed = out.whm ~= nil or comes_as(s, s.player.name).step == 'whm' -- nobody is: then a healer is the first trust
    return out
end
-- Who was out before it sent your trusts away, until they have been called again. lib/trustpresets.lua calls them when you call yours by hand.
function inviting.recall() return job and recall end
-- Is it calling trusts now? Then that goes on with Auto off too.
function inviting.calling() return job ~= nil and job.stage == 'trusts' and recall ~= nil end

------------------------------------------------------------------ asking to join

local function reply(name, text) given.send('/t ' .. name .. ' ' .. text) end

-- Puts somebody in the queue, or returns why not.
local function add(s, name, as)
    local here, n = people(s)
    if here[name] then return 'You are already in the party.' end
    if job and job.name == name then return 'One moment, you are next.' end
    for _, q in ipairs(queue) do if q.name == name then return 'One moment, you are next.' end end
    if not s.party.leader then return 'Sorry, I am not the party leader' .. (s.party.led_by and '. That is ' .. s.party.led_by or '') .. '.' end
    local coming = #queue + (job and job.name and not here[job.name] and 1 or 0)
    if 1 + n + coming >= PLACES then return 'Sorry, the party is full.' end
    local role = (as or WORDS.dps).role
    local waiting = job and job.name and not here[job.name] and comes_as(s, job.name).role == role and 1 or 0
    if LIMITS[role] and count(s, role) + waiting >= load().limits[role] then return ('Sorry, there is no place for another %s.'):format(LIMITS[role]) end
    queue[#queue + 1] = {name = name, as = as}
end

local function read_tells(s)
    local now, mine = inbox, store.word:lower()
    inbox = {}
    for _, x in ipairs(now) do
        local asks, as = false, nil
        for word in x.text:gmatch('%w+') do
            if word == mine or mine == 'inv' and OPEN[word] then asks = true
            elseif WORDS[word] and (not as or word == 'carry') then as = WORDS[word] end
        end
        if asks then
            local no = add(s, x.name, as)
            reply(x.name, no or 'One moment, I will invite you after this fight.')
            given.say(no and ('%s asked to join: "%s"'):format(x.name, no) or x.name .. ' asked to join. Inviting them once the fight is over')
        end
    end
end

------------------------------------------------------------------ one step at a time

local function go(stage, now) job.stage, job.since, job.tried = stage, now, nil end

-- Who to sync to, as a name, or nil and why not.
local function sync_target(s)
    local mode = job and job.sync or load().sync
    if mode == 'off' then return end
    if mode == 'joined' then return job and job.joined end
    if mode ~= 'lowest' then
        if mode == s.player.name or member(s, mode) then return mode end
        return nil, mode .. ' is not here to sync to'
    end
    local best, low
    for _, m in ipairs(s.members) do
        local l = not m.trust and not m.ally and levels[m.id]
        if l and (not low or l.level < low) then best, low = m.name, l.level end
    end
    return best, not best and "Don't know anybody's level yet, so no Level Sync" or nil
end

-- The players who are here with you, you too, and whether they all have the same level. unknown: the names of those whose level we don't know.
local function compare(s)
    local first, same, unknown = nil, true, {}
    for _, m in ipairs(s.members) do
        if not m.trust and not m.ally then
            local l = levels[m.id]
            if not l then unknown[#unknown + 1] = m.name
            elseif first and l.level ~= first then same = false
            else first = l.level end
        end
    end
    return same and #unknown == 0, unknown
end

-- The order of the party menu for Level Sync: 6 switches it on for that name, 7 off.
local function level_sync(name, order)
    given.inject(0x077, string.char(0x77, 0x0C, 0, 0) .. name:sub(1, 15) .. ('\0'):rep(16 - math.min(#name, 15)) .. string.char(0, order, 0, 0))
end

local function next_up(now) -- the next one in the queue, or on to Level Sync
    local q = table.remove(queue, 1)
    if not q then return go('sync', now) end
    job.name, roles[q.name] = q.name, q.as
    go(job.ready and 'dismiss' or 'finish', now)
end

local act = {}
function act.finish(s)
    if s.now - calm_since < CALM then return 'Finishing this fight, then ' .. (job.name and 'inviting ' .. job.name or 'sorting out the party') end
    job.ready = true
    go('dismiss', s.now)
end
function act.dismiss(s)
    if trusts_out(s) and (job.tries or 0) < 3 then
        recall = recall or #s.trusts_out > 0 and s.trusts_out or nil
        if not job.tried or s.now - job.tried > 5 then
            given.send('/returntrust all')
            job.tried, job.tries = s.now, (job.tries or 0) + 1
        end
        return 'Sending your trusts away'
    end
    if trusts_out(s) and s.party.count >= PLACES and job.name then
        given.say('Your trusts did not leave, so there is no place for ' .. job.name)
        roles[job.name], job.name = nil, nil
    end
    if not job.name then return go('sync', s.now) end
    given.send('/pcmd add ' .. job.name)
    job.trusts_at = s.now + TRUST_REST
    go('join', s.now)
end
function act.join(s)
    local name, here = job.name, people(s)[job.name]
    if here and member(s, name) then
        given.say(name .. ' is here')
        job.joined, job.name, job.trusts_at = name, nil, math.max(job.trusts_at, (job.accepted or s.now) + TRUST_REST)
        return next_up(s.now)
    end
    if here and not job.accepted then job.accepted = s.now end
    if s.now - (job.accepted or job.since) > (here and ARRIVE or ACCEPT) then
        given.say(here and name .. ' is not here after 10 minutes, so it goes on without waiting' or name .. ' did not accept the invite')
        if not here then roles[name] = nil end
        job.name = nil
        return next_up(s.now)
    end
    return here and 'Waiting for ' .. name .. ' to get here' or 'Waiting for ' .. name .. ' to accept the invite'
end
function act.sync(s)
    for name in pairs(fresh) do if member(s, name) then fresh[name] = nil end end -- this is for them too
    local to, problem = sync_target(s)
    if problem then given.say(problem) end
    if not to then return go('rest', s.now) end
    if not s.buffs[SYNC_BUFF] then
        level_sync(to, 6)
        job.to = to
        return go('synced', s.now)
    end
    if synced_to == to then return go('rest', s.now) end -- it is right already
    if not job.tried then
        level_sync(s.player.name, 7)
        job.tried, synced_to = s.now, nil
    elseif s.now - job.tried > UNSYNC_TIME then
        given.say('Level Sync does not go off. Change it yourself in the party menu')
        return go('rest', s.now)
    end
    return 'Waiting for Level Sync to go off'
end
function act.synced(s)
    if s.buffs[SYNC_BUFF] then
        synced_to, job.trusts_at = job.to, s.now + TRUST_REST
        given.say('Level Sync to ' .. job.to)
        return go('rest', s.now)
    end
    if s.now - job.since > SYNC_TIME then
        given.say(('Level Sync to %s did not go on. Set it yourself in the party menu'):format(job.to))
        return go('rest', s.now)
    end
    return 'Setting Level Sync to ' .. job.to
end
-- The game calls no trusts for a while. Then they come, as they always do, and the next fight waits for them.
function act.rest(s, p)
    local wanted = (s.on or recall) and s.trust_party and s.trust_party.on and #s.trust_party.list > 0 and not s.town and s.party.leader and not s.party.alliance and s.party.count < PLACES
    if not wanted then return go('done', s.now) end
    local left = (job.trusts_at or 0) - s.now
    if left > 0 then return ('Trusts can be called in %ds'):format(math.ceil(left)), true end
    go('trusts', s.now)
end
function act.trusts(s, p)
    local trust, why = support.trust(s, p)
    if not trust and not why or s.now - job.since > TRUST_TIME then return go('done', s.now) end
    return 'Calling your trusts'
end

local function start(now) job = {since = now} calm_since = now end

-- Somebody came into the party another way, like by your own invite. Once they are here and their level is known, Level Sync is set again if it has to change.
local function look_at_fresh(s, here)
    for name, at in pairs(fresh) do
        if not here[name] or s.now - at > ARRIVE then fresh[name] = nil end
    end
    local mode = store.sync
    if not store.on or mode == 'off' or job or queue[1] or not s.party.leader or s.party.alliance then return end
    for name in pairs(fresh) do
        local m = member(s, name)
        if m and (mode ~= 'lowest' or levels[m.id]) then
            fresh[name] = nil
            local to = mode == 'joined' and name or sync_target(s)
            if to and not (s.buffs[SYNC_BUFF] and synced_to == to) and not (mode == 'lowest' and compare(s)) then
                start(s.now)
                job.joined = name
                given.say(name .. ' joined. Setting Level Sync once the fight is over')
                return go('finish', s.now)
            end
        end
    end
end

-- Sets Level Sync for the party as it is now, to one player or as you chose. With nothing chosen it is the lowest. Returns why not.
local function sync_now(s, name)
    if job or queue[1] then return 'It is busy with the party already' end
    local _, n = people(s)
    if n == 0 then return 'There is no other player in your party' end
    if not s.party.leader then return 'You are not the party leader' .. (s.party.led_by and '. That is ' .. s.party.led_by or '') .. ', so you cannot set Level Sync' end
    local mode = name or load().sync
    if mode == 'off' or mode == 'joined' then mode = 'lowest' end
    if mode == 'lowest' then
        local same, unknown = compare(s)
        if same then return 'Everybody has the same level, so there is nothing to sync' end
        if unknown[1] then return "Don't know the level of " .. table.concat(unknown, ', ') .. ' yet. Say who, like //ap invite sync now ' .. s.party.others[1] end
    end
    start(s.now)
    job.sync = mode
    local to, problem = sync_target(s)
    if problem or s.buffs[SYNC_BUFF] and synced_to == to then
        job = nil
        return problem or 'Level Sync is to ' .. to .. ' already'
    end
    go('finish', s.now)
    given.say('Level Sync to ' .. to .. ' once the fight is over')
end

-- Says everybody's level, the lowest first.
local function say_levels(s)
    local known, rest, here = {}, {}, {}
    for _, m in ipairs(s.members) do
        if not m.trust and not m.ally then
            here[m.name] = true
            if levels[m.id] then known[#known + 1] = {name = m.name, level = levels[m.id].level} else rest[#rest + 1] = m.name end
        end
    end
    for name in pairs((people(s))) do if not here[name] then rest[#rest + 1] = name end end
    table.sort(known, function(a, b) if a.level ~= b.level then return a.level < b.level end return a.name < b.name end)
    table.sort(rest)
    for i, k in ipairs(known) do
        local level, master = math.floor(k.level / 100), k.level % 100
        known[i] = ('%s %d%s'):format(k.name, level, level == 99 and ', master ' .. master or '')
    end
    if known[1] then given.say('Levels, the lowest first: ' .. table.concat(known, '. ')) end
    if rest[1] then given.say('Not known: ' .. table.concat(rest, ', ') .. '. They are anonymous or somewhere else, or the game has not told yet') end
end

-- Called all the time. Returns why no new fight should start, or nil. Second: whether trusts have to wait too.
function inviting.step(s, p)
    load()
    last = s
    local now = s.now
    if s.fighting or not calm_since or calm_since > now then calm_since = now end
    local here, n = people(s)
    if store.on then read_tells(s) else inbox = {} end
    if before then
        for name in pairs(before) do
            if not here[name] then
                roles[name] = nil
                -- The one everybody was synced to left. Whoever you sync to now comes next.
                if store.on and not job and n > 0 and synced_to == name and (store.sync == 'lowest' or here[store.sync]) then start(now) go('finish', now) end
            end
        end
    end
    if before then for name in pairs(here) do if not before[name] then fresh[name] = now end end end
    before = here
    if not job and queue[1] then
        start(now)
        next_up(now)
    end
    look_at_fresh(s, here)
    for _ = 1, 8 do -- from one step to the next, until one has to wait
        if not job then break end
        local text, no_trusts = act[job.stage](s, p)
        if job.stage == 'done' then
            job, recall = nil, nil
            given.ipc(IPC .. ' inviting ' .. s.player.name .. ' done')
            given.say('The party is ready')
            if queue[1] then start(now) next_up(now) end
        elseif text then
            if not job.told or now - job.told > 5 then -- your characters in other windows wait too
                job.told = now
                given.ipc(IPC .. ' inviting ' .. s.player.name)
            end
            return text, no_trusts or job.stage ~= 'trusts'
        end
    end
    if others_wait and (now > others_wait.till or not s.party.names[plain(others_wait.name)]) then others_wait = nil end
    if others_wait then return others_wait.name .. ' is inviting somebody' end
end

-- One of your characters in another window is busy with this. It says so every 5 seconds.
function inviting.ipc(msg, now)
    local name, done = msg:match('^' .. IPC .. ' inviting (%a+) ?(%a*)$')
    if not name then return end
    others_wait = done == '' and {name = name, till = now + 12} or nil
    return true
end

function inviting.stop()
    local was = job ~= nil
    job, recall, queue, inbox = nil, nil, {}, {}
    if was and owner then given.ipc(IPC .. ' inviting ' .. owner .. ' done') end
    return was
end
function inviting.busy() return job ~= nil end
function inviting.clear() inviting.stop() others_wait, before, calm_since, fresh = nil, nil, nil, {} end

------------------------------------------------------------------ commands and the page

-- Each changes one thing. Returns what is wrong, or nothing.
function inviting.allow(name)
    if not is_name(name) then return 'A name has 3 to 15 letters' end
    if not allowed(fix(name)) then
        store.allowed[#store.allowed + 1] = fix(name)
        table.sort(store.allowed)
    end
    inviting.save()
end
function inviting.set_allowed(list)
    for _, n in ipairs(list) do if not is_name(n) then return 'A name has 3 to 15 letters' end end
    load().allowed = json.list({})
    for _, n in ipairs(list) do inviting.allow(n) end
    inviting.save()
end
function inviting.set_word(word)
    if not word:match('^%w+$') or #word > 15 or WORDS[word:lower()] then return 'Use one word of letters and numbers, and not a role like healer' end
    load().word = word
    inviting.save()
end
function inviting.set_sync(to)
    local low = to:lower()
    if low == 'off' or low == 'joined' or low == 'lowest' then to = low elseif is_name(to) then to = fix(to) else return 'Use //ap invite sync off, joined, lowest or a name' end
    load().sync = to
    inviting.save()
end
function inviting.set_limit(role, most)
    if not LIMITS[role] or not whole(most) then return 'Use //ap invite limit carry, healer or dps, and a number from 0 to 5' end
    load().limits[role] = most
    inviting.save()
end
-- text: names with a comma between them, or none. The start of a name is enough.
function inviting.set_first(text)
    local list = json.list({})
    for part in (text:lower() == 'none' and '' or text):gmatch('[^,]+') do
        part = part:match('^%s*(.-)%s*$'):lower()
        local found
        for n in pairs(given.trust_by_name) do
            if n:lower() == part then found = n break end
            if #part > 2 and n:sub(1, #part):lower() == part and (not found or n < found) then found = n end
        end
        if not found then return 'No trust called ' .. part end
        list[#list + 1] = found
    end
    if text == '' then return 'Say who, like //ap invite first monberaux, cornelia, sylvie. Or none' end
    load().first = list
    inviting.save()
end
function inviting.turn(on)
    load().on = on
    if not on then inviting.stop() end
    inviting.save()
end

local function status_line()
    local c = load()
    given.say(('Inviting players who send you a tell is %s. The word is "%s". Allowed: %s'):format(c.on and 'ON' or 'OFF', c.word, #c.allowed > 0 and table.concat(c.allowed, ', ') or 'nobody yet'))
    given.say(('Level Sync: %s. At most %d carried, %d healers and %d DPS'):format(
        ({off = 'off', joined = 'to who joined', lowest = 'to the lowest level'})[c.sync] or 'to ' .. c.sync, c.limits.carry, c.limits.healer, c.limits.dps))
    given.say('Type //ap invite levels for the level of everybody here')
    given.say('Trusts that come first with players: ' .. (#c.first > 0 and table.concat(c.first, ', ') or 'none'))
end

-- //ap invite ...
function inviting.command(args)
    local a2, a3 = (args[2] or (load().on and 'off' or 'on')):lower(), args[3] or ''
    load()
    local problem
    if a2 == 'on' or a2 == 'off' then inviting.turn(a2 == 'on')
    elseif a2 == 'add' then problem = inviting.allow(a3)
    elseif a2 == 'remove' then
        local i = allowed(fix(a3))
        if not i then problem = a3 .. ' is not on the list' else table.remove(store.allowed, i) inviting.save() end
    elseif a2 == 'word' then problem = inviting.set_word(a3)
    elseif a2 == 'first' then problem = inviting.set_first(table.concat(args, ' ', 3))
    elseif a2 == 'levels' or a2 == 'sync' and a3:lower() == 'now' then
        if not last then return given.say('Log in first') end
        if a2 == 'levels' then return say_levels(last) end
        if args[4] and not is_name(args[4]) then return given.say('A name has 3 to 15 letters') end
        problem = sync_now(last, args[4] and fix(args[4]))
        return problem and given.say(problem)
    elseif a2 == 'sync' then
        problem = inviting.set_sync(a3)
        if not problem and load().sync ~= 'off' and last and select(2, people(last)) > 0 then
            given.say('This is for when somebody joins. For the party you are in now, type //ap invite sync now')
        end
    elseif a2 == 'limit' then problem = inviting.set_limit(a3:lower(), tonumber(args[4]))
    elseif a2 == 'stop' then return given.say(inviting.stop() and 'Stopped inviting' or 'It is not inviting anybody')
    elseif a2 == 'role' or a2 == 'now' then
        local name, as = fix(a3), WORDS[(args[4] or ''):lower()]
        if not is_name(a3) or args[4] and not as and args[4]:lower() ~= 'none' then return given.say('Use //ap invite ' .. a2 .. ' <name> and carry, dps, healer, tank, support, geo, brd, cor or rdm') end
        if a2 == 'role' then
            roles[name] = as
            return given.say(name .. (as and ' counts as ' .. args[4]:lower() or ' counts by their job'))
        end
        if not last then return given.say('Log in first') end
        problem = not store.on and 'Inviting is off. Type //ap invite on first' or add(last, name, as)
        return given.say(problem or 'Inviting ' .. name .. ' once the fight is over')
    elseif a2 ~= 'list' then problem = 'Unknown choice. Type //ap help invite' end
    if problem then return given.say(problem) end
    status_line()
end

-- For the button on the page. Returns what to show there.
function inviting.sync_now() return not last and 'Log in first.' or sync_now(last) or 'Setting Level Sync once the fight is over.' end

return inviting
