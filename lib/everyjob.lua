-- Settings that are the same for every job and character: the card under the parts on the Config page.
-- They used to be kept for each job, or for each character. That one counts until you change a setting here, and from then on this does.
-- What a job or character had is never changed or thrown away.
local every = {}

-- In the order of the page. per = whose own it is until then. Enemy records, the party logs, hiding boxes, keeping Auto on and reloading by itself never had one of their own.
every.LIST = {
    {key = 'zoneoff', name = 'Turn Auto off when I zone', per = 'job'},
    {key = 'stayon', name = 'Keep Auto on when I reload'},
    {key = 'newest', name = 'Reload by itself after an update'},
    {key = 'offhides', name = 'Hide my boxes when I turn Auto off'},
    {key = 'menus', name = 'Hide my boxes while a game window is open'},
    {key = 'lowhp', name = 'Low HP gear', per = 'job'},
    {key = 'mainbox', name = 'Main box', per = 'character'},
    {key = 'diary', name = 'Diary', per = 'character'},
    {key = 'heallog', name = 'Healing log', per = 'character'},
    {key = 'partylog', name = 'Party log'},
    {key = 'chatlog', name = 'Party chat log'},
    {key = 'debufflog', name = 'Debuff log', per = 'character'},
    {key = 'records', name = 'Enemy records'},
}
local by_key = {}
for _, x in ipairs(every.LIST) do by_key[x.key] = x end

local given = {} -- file(), settings, profile() (yours, or nil), save(), send(text) to your other game windows, and stop = {[key] = what to stop when it goes off}
function every.setup(with) given = with end

local last_text, last_chosen
local function chosen() -- {[key] = on or off} of those you changed. Only to look at
    local text = given.file and given.file().every_job
    if type(text) ~= 'string' then text = '' end
    if text ~= last_text then
        last_text, last_chosen = text, {}
        for key, state in text:gmatch('(%l+)=(%l+)') do
            if by_key[key] and (state == 'on' or state == 'off') then last_chosen[key] = state == 'on' end
        end
    end
    return last_chosen
end

local function profile() return given.profile and given.profile() or {} end
local OWN = { -- what this job or character has itself
    zoneoff = function() return profile().zone_off ~= false end,
    lowhp = function() return (profile().low_hp or {}).on == true end,
    mainbox = function() return (given.settings or {}).overlay ~= 'off' end,
    diary = function() return (given.settings or {}).diary ~= false end,
    heallog = function() return (given.settings or {}).heal_log ~= false end,
    debufflog = function() return (given.settings or {}).debuff_log ~= false end,
    partylog = function() return true end,
    newest = function() return false end, -- a new version with a mistake in it would start without you there
    chatlog = function() return false end, -- it is what you say, so only when you ask for it
    offhides = function() return true end,
    menus = function() return true end,
    stayon = function() return false end, -- Auto starts off, unless you ask for this
    records = function() return true end,
}

function every.on(key)
    local on = chosen()[key]
    if on == nil then return OWN[key]() end
    return on
end

-- The low HP gear to use: {on, hpp = below this it changes, restore = until this, mode = the gear mode}.
function every.low_hp()
    local file, own = given.file and given.file() or {}, profile().low_hp or {}
    local below, till, mode = tostring(file.every_low or ''):match('^below=(%d+),until=(%d+),mode=(.+)$')
    if chosen().lowhp == nil then return {on = own.on == true, hpp = own.hpp or 50, restore = own.restore or 80, mode = own.mode or 'DT'} end
    return {on = chosen().lowhp, hpp = tonumber(below) or 50, restore = tonumber(till) or 80, mode = mode or 'DT'}
end

-- What the main box shows: full, small, timers or off.
function every.box()
    if not every.on('mainbox') then return 'off' end
    local shows = (given.settings or {}).overlay
    return shows == 'off' and 'full' or shows or 'full'
end

------------------------------------------------------------------ changing one

local function keep(low) -- the low HP gear for every job. In one text, as Windower would read a gear mode like 007 back as a number
    given.file().every_low = ('below=%d,until=%d,mode=%s'):format(low.hpp, low.restore, low.mode)
end

local function put(states)
    local list, now = {}, chosen()
    for _, x in ipairs(every.LIST) do
        local on = states[x.key]
        if on == nil then on = now[x.key] end
        if on ~= nil then list[#list + 1] = x.key .. '=' .. (on and 'on' or 'off') end
    end
    local file = given.file()
    file.every_job = table.concat(list, ',')
    given.save()
    if given.send then given.send(('autopilot every %s %s'):format(file.every_job, file.every_low or '')) end
end

-- What another game window of yours changed. That one saved it, but this one would write its own old choices over it. Returns whether it was for this.
function every.hear(text)
    local job, low = text:match('^autopilot every ([%l=,]+) ?(.*)$')
    if not job then return false end
    local was, file = {}, given.file()
    for _, x in ipairs(every.LIST) do was[x.key] = every.on(x.key) end
    file.every_job, file.every_low = job, low
    for _, x in ipairs(every.LIST) do
        if was[x.key] and not every.on(x.key) and given.stop and given.stop[x.key] then given.stop[x.key]() end
    end
    return true
end

function every.set(key, on)
    local worked = every.on(key)
    if key == 'lowhp' and chosen().lowhp == nil then keep(every.low_hp()) end -- those of the job you are on
    put({[key] = on})
    if worked and not on and given.stop and given.stop[key] then given.stop[key]() end
end

-- A number or the gear mode of the low HP gear: 'at', 'till' or 'mode'. Returns whether that worked.
function every.low(field, value)
    local low, n = every.low_hp(), tonumber(value)
    if field == 'at' and n and n >= 1 and n <= 99 then low.hpp = math.floor(n)
    elseif field == 'till' and n and n >= 2 and n <= 100 then low.restore = math.floor(n)
    elseif field == 'mode' and value:find('^[%w_][%w_ -]*$') and #value <= 30 then low.mode = value
    else return false end
    keep(low)
    put({lowhp = low.on})
    return true
end

-- Everything as it is now, for every job and character.
function every.all()
    local states = {}
    for _, x in ipairs(every.LIST) do states[x.key] = every.on(x.key) end
    if chosen().lowhp == nil then keep(every.low_hp()) end
    put(states)
end

------------------------------------------------------------------ for //ap use and the page

function every.rows() -- {key, on, whether it counts for every job yet}
    local out = {}
    for i, x in ipairs(every.LIST) do out[i] = {x.key, every.on(x.key), not x.per or chosen()[x.key] ~= nil} end
    return out
end

-- Whose it is now, for the end of a sentence: 'on every job'.
function every.where(key) return by_key[key].per == 'job' and 'on every job' or 'for all your characters' end

-- name: what it is called, or its key.
function every.find(name)
    for _, x in ipairs(every.LIST) do if x.key == name or x.name:lower() == name then return x end end
end

-- Returns what to say, or nothing if it is none of these.
function every.change(name, on)
    local x = every.find(name)
    if not x then return end
    every.set(x.key, on)
    return ('%s is %s %s.'):format(x.name, on and 'on' or 'off', every.where(x.key))
end

-- What the page asks: 'diary off', 'lowhp at 50', 'lowhp till 80', 'lowhp mode DT', or 'all'. Returns what to say, or nothing and a problem.
function every.ask(body)
    if body == 'all' then
        every.all()
        return 'These are the same for every job and character now.'
    end
    local field, value = body:match('^lowhp (%l+) (.+)$')
    if field then
        if every.low(field, value) then return 'Changed on every job.' end
        return nil, 'That does not work there'
    end
    local key, state = body:match('^(%l+) (%l+)$')
    if not by_key[key] or state ~= 'on' and state ~= 'off' then return nil, 'Unknown setting' end
    return every.change(key, state == 'on')
end

return every
