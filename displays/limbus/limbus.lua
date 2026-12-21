-- Finds the ??? and the roaming NMs in Limbus (Temenos and Apollyon), says on which floor they are, and remembers them. Runs inside AutoPilot, see lib/displays.lua.
-- It only looks at what the game already gave you, up to 50 yalms away: it asks the game nothing, and sends what you find to nobody.
-- What other players found is only on the page, see lib/limbusreports.lua.
config = require('config')
texts = require('texts')
local reports = require('lib/limbusreports')

_addon.name = 'Limbus'
_addon.author = 'AutoPilot'
_addon.commands = {'limbus'}

local TEMENOS, APOLLYON = 37, 38
local AREAS = {[TEMENOS] = 'Temenos', [APOLLYON] = 'Apollyon'}
local SIGHT = 50     -- yalms. Farther than this, what the game says about something can be old
local SURE = 30      -- a ??? this close that isn't there any more is gone
local PATIENCE = 10  -- seconds next to its place without seeing it, before it counts as gone
local JUMP = 60      -- yalms in one look: you were moved to another floor
local FILE = autopilot.data .. 'limbus.tsv'

-- The first word of an NM's name, for each job: Temenos, Apollyon. They are called after the armor of that job.
local NMS = {
    WAR = {'Agoge', "Pummeler's"}, MNK = {"Hesychast's", "Anchorite's"}, WHM = {'Piety', 'Theophany'}, BLM = {"Archmage's", "Spaekona's"},
    RDM = {'Vitiation', 'Atrophy'}, THF = {"Plunderer's", "Pillager's"}, PLD = {'Caballarius', 'Reverence'}, DRK = {"Fallen's", 'Ignominy'},
    BST = {'Ankusa', 'Totemic'}, BRD = {'Bihu', 'Brioso'}, RNG = {'Arcadian', 'Orion'}, SAM = {'Sakonji', 'Wakido'},
    NIN = {'Mochizuki', 'Hachiya'}, DRG = {'Pteroslaver', 'Vishap'}, SMN = {'Glyphic', "Convoker's"}, BLU = {'Luhlaza', "Assimilator's"},
    COR = {'Lanun', "Laksamana's"}, PUP = {'Pitre', 'Foire'}, DNC = {'Horos', 'Maxixi'}, SCH = {'Pedagogy', "Academic's"},
    GEO = {'Bagua', 'Geomancy'}, RUN = {'Futhark', 'Runeist'},
}
local job_of = {[TEMENOS] = {}, [APOLLYON] = {}}
for job, names in pairs(NMS) do job_of[TEMENOS][names[1]], job_of[APOLLYON][names[2]] = job, job end

settings = config.load({
    tell = true, -- say it in chat
    show = true, -- the box
    most = 8,    -- lines in it
    hours = 72,  -- how long to remember one
    others = true, -- what other players reported, on the page
    box = {pos = {x = 560, y = 160}, text = {font = 'Consolas', size = 10}, bg = {alpha = 190}, padding = 6, flags = {draggable = true}},
})
box = texts.new('', settings.box, settings)

local finds = {}          -- by the game's own number for it: {server, zone, spot, name, x, y, z, found, seen, gone, changed}
local spot                -- the floor you are on, like "North 4", or nil outside Limbus
local told, told_at       -- the floor the game itself wrote on the screen
local last                -- where you were at the last look
local missing = {}        -- since when a ??? isn't where it was
local dirty, looked, saved = false, 0, 0

local function say(text) windower.add_to_chat(207, 'Limbus: ' .. text) end
local function server() return windower.ffxi.get_info().server or 0 end
local function limbus() -- the zone, only when it is one of these two
    local zone = windower.ffxi.get_info().zone
    return AREAS[zone] and zone
end

------------------------------------------------------------------ what it remembers

local function old(f) return os.time() - f.seen > settings.hours * 3600 end

-- Your characters in other game windows write in the same file. Of two lines about one thing, the last change counts.
local function read_file()
    local f = io.open(FILE, 'r')
    if not f then return end
    for line in f:lines() do
        local n = {}
        for part in line:gmatch('[^\t]+') do n[#n + 1] = part end
        local id, changed = tonumber(n[1]), tonumber(n[12])
        if id and changed and #n == 12 and not (finds[id] and finds[id].server == tonumber(n[2]) and finds[id].changed >= changed) then
            finds[id] = {server = tonumber(n[2]), zone = tonumber(n[3]), spot = n[4], name = n[5], x = tonumber(n[6]), y = tonumber(n[7]), z = tonumber(n[8]),
                found = tonumber(n[9]), seen = tonumber(n[10]), gone = n[11] == '1', changed = changed}
        end
    end
    f:close()
end

local function write_file()
    if not dirty then return end
    read_file()
    local f = io.open(FILE, 'w')
    if not f then return end
    for id, x in pairs(finds) do
        if not old(x) then
            f:write(('%d\t%d\t%d\t%s\t%s\t%.1f\t%.1f\t%.1f\t%d\t%d\t%d\t%d\n'):format(id, x.server, x.zone, x.spot, x.name, x.x, x.y, x.z, x.found, x.seen, x.gone and 1 or 0, x.changed))
        end
    end
    f:close()
    dirty, saved = false, os.clock()
end

------------------------------------------------------------------ which floor

-- Temenos is a grid: every tower is a row, and every floor is a part of that row.
local ROWS = {280, 120, -40, -200, -360, -520}
local CENTRAL = {420, 140, -142}
local function temenos(x, y)
    local tower = y > 236 and 'North' or y > -44 and 'West' or y > -344 and 'East' or 'Central'
    if tower ~= 'Central' and x > 480 then return 'Entrance' end
    local floor = 1
    for _, edge in ipairs(tower == 'Central' and CENTRAL or ROWS) do if x < edge then floor = floor + 1 end end
    return tower .. ' ' .. floor
end

-- Apollyon's floors have odd shapes. For each: where you arrive, and its middle. East is west in a mirror.
local FLOORS = {NW = {{-440, -88, -400, 80}, {-534, 171, -560, 360}, {-294, 171, -280, 360}, {-628, 497, -520, 640}, {-388, 498, -240, 520}},
    SW = {{-468, -625, -400, -520}, {-576, -428, -520, -320}, {-428, -385, -280, -280}, {-176, -628, -120, -440}}}
local function apollyon(x, y)
    if math.abs(math.abs(x) - 608) < 50 and math.abs(y + 600) < 50 then return 'Entrance' end
    local west, best, near = -math.abs(x), nil, nil
    for side, floors in pairs(FLOORS) do
        for i, f in ipairs(floors) do
            for at = 1, 3, 2 do
                local far = (f[at] - west) ^ 2 + (f[at + 1] - y) ^ 2
                if not near or far < near then best, near = side:sub(1, 1) .. (x < 0 and 'W ' or 'E ') .. i, far end
            end
        end
    end
    return best
end

-- The bars on the screen have names like "NW_Floor_#1".
local TOWERS = {N = 'North', W = 'West', E = 'East', C = 'Central', NORTHERN = 'North', WESTERN = 'West', EASTERN = 'East', CENTRAL = 'Central', NW = 'NW', SW = 'SW', NE = 'NE', SE = 'SE'}
local function floor_bar(data)
    if #data < 0x8B or data:byte(0x25) < 2 then return end
    local found
    for i = 0, 4 do
        local at = 0x2D + i * 0x14
        local tower, floor = data:sub(at, at + 15):match('^(%a+)_Floor_#?(%d)')
        tower = tower and TOWERS[tower:upper()]
        if tower then
            if found and found ~= tower .. ' ' .. floor then return end -- more than one, so it isn't about where you are
            found = tower .. ' ' .. floor
        end
    end
    if found then told, told_at, spot = found, os.clock(), found end
end

-- You can only get to another floor by being moved there, so the floor stays the same until you jump.
local function find_floor(zone, me, now)
    local jumped = not last or last.zone ~= zone or (me.x - last.x) ^ 2 + (me.y - last.y) ^ 2 > JUMP ^ 2
    last = {zone = zone, x = me.x, y = me.y}
    if jumped then
        missing = {}
        if told and now - told_at > 10 then told = nil end
    end
    if told then spot = told
    elseif zone == TEMENOS then spot = temenos(me.x, me.y)
    elseif jumped or not spot then spot = apollyon(me.x, me.y) end
end

------------------------------------------------------------------ looking around

local function far(a, b) return math.sqrt((a.x - b.x) ^ 2 + (a.y - b.y) ^ 2 + (a.z - b.z) ^ 2) end

local WINDS = {[0] = 'E', 'NE', 'N', 'NW', 'W', 'SW', 'S', 'SE'}
local function way(me, m)
    return ('%d yalms %s'):format(math.floor(far(me, m) + 0.5), WINDS[math.floor(math.atan2(m.y - me.y, m.x - me.x) / (math.pi / 4) + 0.5) % 8])
end

local function label(f) -- "???", or "Agoge (WAR)"
    local job = job_of[f.zone][f.name:match('^%S+')]
    return job and ('%s (%s)'):format(f.name, job) or f.name
end

local function wanted(zone, m)
    if m.name == '???' then return true end
    return m.spawn_type == 16 and job_of[zone][m.name:match('^%S+') or ''] ~= nil
end

local function saw(zone, m, me)
    local now, f = os.time(), finds[m.id]
    if f and (f.server ~= server() or old(f)) then f = nil end
    local dead = m.name ~= '???' and (m.hpp == 0 or m.status == 2 or m.status == 3)
    if dead then
        if f and not f.gone then
            f.gone, f.seen, f.changed, dirty = true, now, now, true
            if settings.tell then say(label(f) .. ' is dead.') end
        end
        return
    end
    local new = not f or f.gone
    if not new and f.name == m.name and now - f.changed < 5 and f.spot == spot then return end
    finds[m.id] = {server = server(), zone = zone, spot = spot, name = m.name, x = m.x, y = m.y, z = m.z, found = new and now or f.found, seen = now, gone = false, changed = now}
    dirty = true
    if new and settings.tell then say(('%s at %s %s, %s.'):format(label(finds[m.id]), AREAS[zone], spot, way(me, m))) end
end

local function look(zone, me, now)
    local there = {}
    for _, m in pairs(windower.ffxi.get_mob_array()) do
        if m.name and m.valid_target and m.x and wanted(zone, m) and far(me, m) <= SIGHT then
            there[m.id] = m
            saw(zone, m, me)
        end
    end
    for id, f in pairs(finds) do
        if f.name == '???' and not f.gone and f.zone == zone and f.server == server() and not there[id] and far(me, f) <= SURE then
            missing[id] = missing[id] or now
            if now - missing[id] >= PATIENCE then
                f.gone, f.changed, dirty = true, os.time(), true
                if settings.tell then say(('The ??? at %s %s is gone.'):format(AREAS[zone], f.spot)) end
            end
        else missing[id] = nil end
    end
    return there
end

------------------------------------------------------------------ telling you

local function ago(t)
    local minutes = math.floor(math.max(0, os.time() - t) / 60)
    if minutes < 1 then return 'just now' end
    if minutes < 60 then return minutes .. 'm ago' end
    if minutes < 48 * 60 then return ('%dh %dm ago'):format(math.floor(minutes / 60), minutes % 60) end
    return ('%d days ago'):format(math.floor(minutes / 1440))
end

-- What is still there on your server, the last seen first. The page uses this too.
function known(zone)
    local list = {}
    for id, f in pairs(finds) do
        if not f.gone and not old(f) and f.server == server() and (not zone or f.zone == zone) then
            list[#list + 1] = {id = id, area = AREAS[f.zone], spot = f.spot, name = label(f), seen = f.seen, ago = ago(f.seen)}
        end
    end
    table.sort(list, function(a, b) if a.seen ~= b.seen then return a.seen > b.seen end return a.id < b.id end)
    return list
end
function others() -- what other players reported on your server, or nil
    local s = settings.others and require('resources').servers[server()]
    return s and reports.of(s.en, ago) or nil
end
function read_again() read_file() end -- for the page, as another window may have found something
function here() local zone = limbus() return zone and spot and (AREAS[zone] .. ' ' .. spot) or nil end

-- Text to paste in Discord, or nil.
function for_discord()
    read_file()
    local lines, s = {}, require('resources').servers[server()]
    for i, f in ipairs(known()) do lines[i] = ('%s at %s %s (%s)'):format(f.name, f.area, f.spot, f.ago) end
    if #lines == 0 then return end
    return ('Limbus%s:\n%s'):format(s and ' on ' .. s.en or '', table.concat(lines, '\n')), #lines
end
function copy()
    local text, count = for_discord()
    if not text then return 'Nothing found yet, so there is nothing to copy' end
    windower.copy_to_clipboard(text)
    return ('Copied %d. Paste it in Discord'):format(count)
end

function draw(there, me)
    local zone = limbus()
    if not zone or not settings.show or not spot then return box:hide() end
    local lines = {'Limbus: ' .. AREAS[zone] .. ' ' .. spot}
    local list = known(zone)
    for i = 1, math.min(#list, settings.most) do
        local f = list[i]
        local m = there and there[f.id]
        local line = ('%s  %s  %s'):format(f.name, f.spot, m and way(me, m) or f.ago)
        lines[#lines + 1] = m and '\\cs(130,255,130)' .. line .. '\\cr' or line
    end
    if #list == 0 then lines[2] = 'Nothing found yet' end
    box:text(table.concat(lines, '\n'))
    box:show()
end

------------------------------------------------------------------ what happens

windower.register_event('incoming chunk', function(id, data, _, injected)
    if id == 0x075 and not injected and limbus() then floor_bar(data) end
end)

windower.register_event('zone change', function()
    write_file()
    spot, told, last, missing = nil, nil, nil, {}
    box:hide()
end)

windower.register_event('prerender', function()
    reports.step()
    local now = os.clock()
    if now - looked < 1 then return end
    looked = now
    local zone = limbus()
    local me = zone and windower.ffxi.get_mob_by_target('me')
    if not me then
        write_file()
        return box:hide()
    end
    find_floor(zone, me, now)
    draw(look(zone, me, now), me)
    if now - saved > 30 then write_file() end
end)

windower.register_event('unload', function()
    reports.stop()
    write_file()
end)

windower.register_event('addon command', function(what)
    what = what and what:lower()
    if what == 'box' then
        settings.show = not settings.show
        config.save(settings)
        draw()
        say('the box is ' .. (settings.show and 'ON, while you are in Limbus' or 'OFF'))
    elseif what == 'tell' then
        settings.tell = not settings.tell
        config.save(settings)
        say('telling you in chat is ' .. (settings.tell and 'ON' or 'OFF'))
    elseif what == 'copy' then say(copy())
    elseif what == 'help' then say('//limbus lists what you found. //limbus copy copies that for Discord. //limbus box turns the box on or off, and //limbus tell the lines in chat')
    elseif what then say('there is no //limbus ' .. what .. '. Try //limbus help')
    else
        read_file()
        local list = known()
        if #list == 0 then return say('nothing found yet. It looks around by itself while you are in Temenos or Apollyon') end
        for _, f in ipairs(list) do say(('%s at %s %s, %s'):format(f.name, f.area, f.spot, f.ago)) end
    end
end)

read_file()
