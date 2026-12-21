-- Which assaults you finished. The game sends that with your quest log every time you change zones, so this only has to listen.
-- Kept for each character in data/assaults.json, because it isn't sent again when you only load AutoPilot.
local json = require('lib/json')
local assault = {}

-- In the game's own order, so the place in this list is its number. Each area has one for every rank.
local AREAS = {'Leujaoam Sanctum', 'Mamool Ja Training Grounds', 'Lebros Cavern', 'Periqia', 'Ilrusi Atoll'}
local RANKS = {'Private Second Class', 'Private First Class', 'Superior Private', 'Lance Corporal', 'Corporal', 'Sergeant', 'Sergeant Major', 'Chief Sergeant', 'Second Lieutenant', 'First Lieutenant'}
local NAMES = {
    'Leujaoam Cleansing', 'Orichalcum Survey', 'Escort Professor Chanoix', 'Shanarha Grass Conservation', 'Counting Sheep', 'Supplies Recovery', 'Azure Experiments', 'Imperial Code', 'Red Versus Blue', 'Bloody Rondo',
    'Imperial Agent Rescue', 'Preemptive Strike', 'Sagelord Elimination', 'Breaking Morale', 'The Double Agent', 'Imperial Treasure Retrieval', 'Blitzkrieg', 'Marids in the Mist', 'Azure Ailments', 'The Susanoo Shuffle',
    'Excavation Duty', 'Lebros Supplies', 'Troll Fugitives', 'Evade and Escape', 'Siegemaster Assassination', 'Apkallu Breeding', 'Wamoura Farm Raid', 'Egg Conservation', 'Operation: Black Pearl', 'Better Than One',
    'Seagull Grounded', 'Requiem', 'Saving Private Ryaaf', 'Shooting Down the Baron', 'Building Bridges', 'Stop the Bloodshed', 'Defuse the Threat', 'Operation: Snake Eyes', 'Wake the Puppet', 'The Price Is Right',
    'Golden Salvage', 'Lamia No. 13', 'Extermination', 'Demolition Duty', 'Searat Salvation', 'Apkallu Seizure', 'Lost and Found', 'Deserter', 'Desperately Seeking Cephalopods', "Bellerophon's Bliss",
}
local COMPLETED = 0x00C0 -- the part of the quest log with finished Aht Urhgan quests and assaults

local waiting -- what came while the game didn't say yet who you are

local function path() return windower.addon_path .. 'data/assaults.json' end
local function me()
    local p = windower.ffxi.get_player()
    return p and p.name and p.name .. ' ' .. tostring(windower.ffxi.get_info().server)
end
local function read_all()
    local f = io.open(path(), 'rb')
    local t = f and json.decode(f:read('*a'))
    if f then f:close() end
    return type(t) == 'table' and t or {}
end
local function done_by(who) -- [number] = true, or nil if it isn't known
    local list = who and read_all()[who]
    if not list then return end
    local done = {}
    for _, n in ipairs(list) do done[n] = true end
    return done
end

-- Keeps it. Returns a line for chat when you just finished one.
local function keep(who, list)
    local before = done_by(who)
    local news = {}
    for _, n in ipairs(list) do if before and not before[n] then news[#news + 1] = NAMES[n] end end
    if before and #news == 0 then return end
    local all = read_all() -- your other characters may have written since
    all[who] = json.list(list)
    local f = io.open(path(), 'wb')
    if not f then return end
    f:write(json.encode(all))
    f:close()
    if #news == 0 then return end
    return ('Assault finished: %s. %s'):format(table.concat(news, ', '), #list == #NAMES and 'That was the last one' or #NAMES - #list .. ' to go')
end

-- For every packet 0x056. say(text) writes in chat, a bit later.
function assault.incoming(data, say)
    if #data < 0x26 or data:byte(0x25) + data:byte(0x26) * 256 ~= COMPLETED then return end
    local list = {}
    for n = 1, #NAMES do
        if math.floor(data:byte(0x15 + math.floor(n / 8)) / 2 ^ (n % 8)) % 2 == 1 then list[#list + 1] = n end
    end
    local first = not waiting
    waiting = list
    if not first then return end
    local tries = 0
    local function settle() -- while you zone the game may not know your name yet
        local who = me()
        tries = tries + 1
        if not who and tries < 30 then return coroutine.schedule(settle, 2) end
        local now = waiting
        waiting = nil
        local text = who and keep(who, now)
        if text then say(text) end
    end
    coroutine.schedule(settle, 2)
end

-- For the page: every area with its ten assaults.
function assault.state()
    local done = done_by(me())
    if not done then return {known = false} end
    local areas, count = {}, 0
    for a, area in ipairs(AREAS) do
        local list = {}
        for i = 1, 10 do
            local n = (a - 1) * 10 + i
            if done[n] then count = count + 1 end
            list[i] = {name = NAMES[n], rank = RANKS[i], done = done[n] == true}
        end
        areas[a] = {name = area, list = json.list(list)}
    end
    return {known = true, done = count, total = #NAMES, areas = json.list(areas)}
end

-- //ap assault, with the start of an area's name for all ten of that one.
function assault.command(word, say)
    local s = assault.state()
    if not s.known then return say('I don\'t know your assaults yet. Change zones once, then the game tells me') end
    if word then
        for _, area in ipairs(s.areas) do
            if area.name:lower():find(word, 1, true) == 1 then
                say(area.name)
                for _, x in ipairs(area.list) do say(('%s  %s (%s)'):format(x.done and 'done' or 'TO DO', x.name, x.rank)) end
                return
            end
        end
        return say('There is no area like ' .. word .. '. Use leujaoam, mamool, lebros, periqia or ilrusi')
    end
    say(('Assaults: %d of %d done'):format(s.done, s.total))
    for _, area in ipairs(s.areas) do
        local left = {}
        for _, x in ipairs(area.list) do if not x.done then left[#left + 1] = x.name end end
        say(area.name .. ': ' .. (#left == 0 and 'all done' or 'to do: ' .. table.concat(left, ', ')))
    end
end

return assault
