-- The hunt helper: reads the game for lib/hunt.lua, draws the box and answers //hunt. Runs inside AutoPilot, see lib/displays.lua.
-- It only looks at what the game already gave you, up to 50 yalms away: it asks the game nothing. It tells nobody, except your own Slack if you give it a link.
config = require('config')
texts = require('texts')
local hunt = require('lib/hunt')
local files = require('lib/files')
local json = require('lib/json')
local slack = require('lib/slack')
local res = require('resources')

_addon.name = 'Hunt'
_addon.author = 'AutoPilot'
_addon.commands = {'hunt'}

local SIGHT = 50      -- yalms. Farther than this, what the game says about something can be old
local MOVED = 10      -- seconds after a change of area until your bags are sure to be all there
local COLOURS = {near = '130,255,130', due = '255,200,90', wait = '150,150,150', have = '110,205,110', miss = '150,150,150'}
local DROPS = {close = 'only of the NM you are close to', all = 'of all your favourites here', none = 'not in the box'}
local BAGS = {'inventory', 'safe', 'safe2', 'storage', 'locker', 'satchel', 'sack', 'case'}
for i = 1, 8 do BAGS[#BAGS + 1] = 'wardrobe' .. (i > 1 and i or '') end

settings = config.load({
    show = true,      -- the box
    tell = true,      -- say it in chat
    elsewhere = true, -- timers from other areas in the box
    respawn = false,  -- how long each one takes to come back, in the box
    drops = 'close',  -- whose drops are in the box: close, all or none
    box = {pos = {x = 560, y = 400}, text = {font = 'Consolas', size = 10}, bg = {alpha = 190}, padding = 6, flags = {draggable = true}},
})
box = texts.new('', settings.box, settings)

local owner, state, have, told -- whose they are, see lib/hunt.lua, and what is in your bags: [item id] = true, or nil until they were read
local names                    -- the same by name, with what is on your storage slips, see hunt.names
local read_at = 0              -- when to read your bags next, or nil when nothing changed
local loading = false          -- between two areas your bags look empty
local looked = 0
local claims = {}              -- [id] = whether your party had the claim of an NM when you last saw it

local function say(text) windower.add_to_chat(207, 'Hunt: ' .. text) end
slack.setup(autopilot.data .. 'slack.txt', say)
local function path() return autopilot.data .. owner .. '_hunt.json' end
local function save() files.write(path(), json.encode({died = state.died, sold = state.sold, had = state.had, fav = state.fav, kills = state.kills})) end

local function open(name)
    owner, have, names, told, read_at, claims = name, nil, nil, {}, os.clock(), {}
    state = hunt.state(files.read_json(path()))
end

local WINDS = {[0] = 'E', 'NE', 'N', 'NW', 'W', 'SW', 'S', 'SE'}
local function way(far, me, m)
    return ('%d yalms %s'):format(math.floor(far + 0.5), WINDS[math.floor(math.atan2(m.y - me.y, m.x - me.x) / (math.pi / 4) + 0.5) % 8])
end

-- The ids of your party and its pets: {[id] = true}
local function ours()
    local ids, party = {}, windower.ffxi.get_party() or {}
    for i = 0, 5 do
        local mob = party['p' .. i] and party['p' .. i].mob
        if mob then
            ids[mob.id] = true
            local pet = mob.pet_index and windower.ffxi.get_mob_by_index(mob.pet_index)
            if pet then ids[pet.id] = true end
        end
    end
    return ids
end

-- Whether your party killed it: it gave the last hit, or had the claim.
local function by_us(id, killer)
    local ids, m = ours(), windower.ffxi.get_mob_by_id(id)
    local claim = m and m.claim_id and m.claim_id ~= 0 and m.claim_id or nil
    if ids[killer] then return true end
    if claim then return ids[claim] == true end
    return claims[id] == true
end

-- The NMs and placeholders around you: {[id] = '23 yalms NE'}. By name too, as the game keeps old things in its list.
local function around(zone)
    local near, me = {}, windower.ffxi.get_mob_by_target('me')
    local ids
    if not me then return near end
    local function look(id, names) -- names: one, or several with a comma between them
        local m = windower.ffxi.get_mob_by_id(id)
        if m and names and (', ' .. names .. ', '):find(', ' .. m.name .. ', ', 1, true) and m.valid_target and m.hpp > 0 and m.status ~= 2 and m.status ~= 3 then
            ids = ids or ours()
            claims[id] = ids[m.claim_id] == true -- a new one starts without a claim
            local far = math.sqrt((m.x - me.x) ^ 2 + (m.y - me.y) ^ 2 + (m.z - me.z) ^ 2)
            if far <= SIGHT then near[id] = way(far, me, m) end
        end
    end
    for _, nm in ipairs(state and hunt.watched(state, zone) or {}) do
        for _, id in ipairs(nm.ids or {nm.id}) do look(id, nm.name) end
        if nm.id and nm.placeholder then look(nm.id - 1, nm.placeholder) end
        for _, id in ipairs(nm.holders or {}) do look(id, nm.placeholder) end
    end
    return near
end

-- The square of the map you are in, like 'H-8'. Nothing where the game doesn't know.
local function square()
    local ok, at = pcall(windower.ffxi.get_position)
    return ok and type(at) == 'string' and at:match('%u%-%d+') or nil
end

-- Whether it notes what dies and counts down to when it is back. That has a switch of its own.
local function timing() return autopilot.parts.uses('killtimers') end

local function context()
    local zone = windower.ffxi.get_info().zone
    return {zone = zone, area = res.zones[zone] and res.zones[zone].en or '', state = state, have = have, near = around(zone), ours = claims, date = os.time(),
        elsewhere = settings.elsewhere, respawn = settings.respawn, drops = settings.drops, names = names, timers = timing(), square = square(), name = function(id) return res.items[id].en end}
end

-- What is in all your bags, or nil when they aren't there yet.
local function read_bags()
    local items, found, some = windower.ffxi.get_items(), {}, false
    for _, bag in ipairs(BAGS) do
        for _, x in ipairs(items and items[bag] or {}) do
            if type(x) == 'table' and x.id and x.id > 0 then found[x.id], some = true, true end
        end
    end
    return some and found or nil
end

-- The names of all that, in short and in full, and of what is on your storage slips.
local function read_names(found)
    local list = {}
    local function add(id)
        local r = res.items[id]
        list[#list + 1] = r and r.en
        list[#list + 1] = r and r.enl
    end
    for id in pairs(found) do add(id) end
    local ok, slips = pcall(function() return require('slips').get_player_items() end)
    for _, ids in pairs(ok and slips or {}) do for _, id in ipairs(ids) do add(id) end end
    return hunt.names(list)
end

local function check_bags(now)
    if loading or not read_at or now < read_at then return end
    local before, found = have, read_bags()
    read_at = nil
    if not found then
        have = have or {}
        return
    end
    have, names = found, read_names(found)
    local ctx = context()
    local changed, used = hunt.bags(ctx, before, windower.ffxi.get_info().time or 0)
    if used then told.used = ctx.date end
    if changed then save() end
end

function draw(ctx)
    local lines = settings.show and ctx and hunt.box(ctx)
    if not lines then return box:hide() end
    local out = {}
    local function paint(text, colour) return colour and text ~= '' and '\\cs(' .. COLOURS[colour] .. ')' .. text .. '\\cr' or text end
    for i, l in ipairs(lines) do
        local from, to = unpack(l.mark or {})
        out[i] = from and paint(l[1]:sub(1, from - 1), l[2]) .. paint(l[1]:sub(from, to), 'near') .. paint(l[1]:sub(to + 1), l[2]) or paint(l[1], l[2])
    end
    box:text(table.concat(out, '\n'))
    box:show()
end

-- Whether it knows who you are and what you have.
local function ready()
    local player = windower.ffxi.get_player()
    if not player then return false end
    if player.name ~= owner then open(player.name) end
    check_bags(os.clock())
    return have ~= nil
end

function redraw() draw(ready() and context()) end

-- For the Zone page, see lib/zonenms.lua. nil when it doesn't know yet who you are.
function nms_here()
    ready()
    return state and hunt.here(context()) or nil
end

-- For the Hunts page: the Adoulin areas, the keys of your favourites, and the news of the others. Nothing when it doesn't know yet who you are.
function hunts()
    ready()
    if not state then return end
    local ctx = context()
    return hunt.areas(ctx), hunt.favourites(state), hunt.others(ctx)
end

-- What you pressed there. Returns whether it worked. name: of the NM, or nil for the whole area. Without an area it takes out all your favourites.
function choose(zone, name, on)
    ready()
    if not state or not hunt.choose(state, zone, name, on) then return false end
    save()
    redraw()
    return true
end

windower.register_event('prerender', function()
    local now = os.clock()
    slack.step(now)
    if now - looked < 1 then return end
    looked = now
    if loading or not ready() then return box:hide() end
    local ctx = context()
    hunt.look(ctx)
    local lines, posts = hunt.news(ctx, told)
    for _, line in ipairs(lines) do if settings.tell then say(line) end end
    for _, p in ipairs(posts) do slack.post(p.text, p.ping) end
    draw(ctx)
end)

windower.register_event('incoming chunk', function(id, data, _, injected)
    if injected then return end
    if id == 0x00A or id == 0x00B then loading = true -- the old area ends, or the new one starts
    elseif id == 0x01D and loading then loading, read_at = false, os.clock() + MOVED
    elseif id >= 0x01D and id <= 0x020 then read_at = math.max(read_at or 0, os.clock() + 1)
    elseif id == 0x029 and state and #data >= 0x1A and timing() then
        local message = (data:byte(0x19) + data:byte(0x1A) * 256) % 32768
        if message ~= 6 and message ~= 20 and message ~= 97 then return end
        local target = data:byte(9) + data:byte(10) * 256 + data:byte(11) * 65536 + data:byte(12) * 16777216
        local actor = data:byte(5) + data:byte(6) * 256 + data:byte(7) * 65536 + data:byte(8) * 16777216
        local mob = windower.ffxi.get_mob_by_id(target)
        if hunt.died(state, target, os.time(), hunt.is(target) and by_us(target, message == 6 and actor or 0), mob and mob.name) then save() end
        claims[target] = nil
    end
end)

windower.register_event('zone change', function() box:hide() end)

windower.register_event('addon command', function(what, ...)
    what = what and what:lower()
    local text = table.concat({...}, ' ')
    if what == 'box' or what == 'tell' then
        local key = what == 'box' and 'show' or 'tell'
        settings[key] = not settings[key]
        config.save(settings)
        redraw()
        say((what == 'box' and 'the box is ' or 'telling you in chat is ') .. (settings[key] and 'ON' or 'OFF'))
    elseif what == 'slack' then slack.command(text)
    elseif what == 'drops' then
        if text ~= '' and not DROPS[text:lower()] then return say('like this: //hunt drops close, //hunt drops all or //hunt drops none') end
        settings.drops = text ~= '' and text:lower() or ({close = 'all', all = 'none'})[settings.drops] or 'close'
        config.save(settings)
        redraw()
        say('drops: ' .. DROPS[settings.drops])
    elseif what == 'help' then
        say('//hunt lists what you miss and where to get it. //hunt box and //hunt tell turn the box and the lines in chat on or off')
        say('//hunt slack <link> posts in your own Slack when a favourite is near you, when you fight it, when it dies and when it can be back. //hunt slack test, //hunt slack off')
        say('//hunt drops close, all or none: whose drops are in the box')
        say('//hunt got <name> counts something as yours, like //hunt got regen. //hunt miss <name> puts it back')
        say('//hunt kills says how often you killed each of your favourites, and when')
        say('Only your favourites are in the box. //hunt add emperor makes an NM one, //hunt skip emperor takes it out. //hunt all and //hunt none do it for every NM of your area')
    elseif what and not ({got = true, miss = true, add = true, skip = true, all = true, none = true, kills = true})[what] then say('there is no //hunt ' .. what .. '. Try //hunt help')
    elseif what == 'kills' and not timing() then say(autopilot.parts.refuse('killtimers'))
    elseif not ready() then say('your bags are still loading. Try again in a moment')
    elseif not what then for _, line in ipairs(hunt.list(context())) do say(line) end
    elseif what == 'kills' then for _, line in ipairs(hunt.kills(context())) do say(line) end
    elseif what == 'all' or what == 'none' then
        local ctx = context()
        if choose(ctx.zone, nil, what == 'all') then say(('%s: %s'):format(ctx.area, what == 'all' and 'all NMs are favourites' or 'no NM is a favourite'))
        else say('there are no known NMs here') end
    elseif text == '' and (what == 'add' or what == 'skip') then say(('like this: //hunt %s slime'):format(what))
    elseif what == 'add' or what == 'skip' then
        local changed, words = hunt.pick(context(), text, what == 'add')
        if changed then
            save()
            redraw()
        end
        say(words)
    elseif text == '' then say(('like this: //hunt %s regen'):format(what))
    else
        local changed, words = hunt.mark(context(), text, what == 'got')
        if changed then save() end
        say(words)
    end
end)
