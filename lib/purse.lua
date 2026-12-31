-- How much gil you have: now, and at the end of each day, with what came in and went out. The diary (lib/diary.lua) counts it. With the
-- diary off the currencies (lib/currencies.lua) do, less often, and with both off nothing is kept. Each character has its own, in data/NAME_gil.json.
local json = require('lib/json')
local files = require('lib/files')
local purse = {KEEP = 400} -- days

local owner, days, changed -- days: {date, gil, got, spent}, the oldest first

local function path(name) return windower.addon_path .. 'data/' .. name .. '_gil.json' end
local function load(name)
    if name == owner then return days end
    purse.save()
    owner, days, changed = name, {}, false
    local saved = files.read_json(path(name)).days
    for _, d in ipairs(type(saved) == 'table' and saved or {}) do
        if type(d) == 'table' and type(d.date) == 'string' and type(d.gil) == 'number' and type(d.got) == 'number' and type(d.spent) == 'number' then days[#days + 1] = d end
    end
    return days
end

-- Writes what is new to the file.
function purse.save()
    if not changed then return end
    changed = false
    files.write(path(owner), json.encode({days = json.list(days)}))
end

-- This much gil you have on that date. more: how much it went up or down since the last look, or 0 if that was in another game.
function purse.saw(name, date, gil, more)
    local list = load(name)
    local d = list[#list]
    if not d or d.date ~= date then
        d = {date = date, got = 0, spent = 0}
        list[#list + 1] = d
        if #list > purse.KEEP then table.remove(list, 1) end
    end
    if d.gil == gil and more == 0 then return end
    d.gil = gil
    if more > 0 then d.got = d.got + more else d.spent = d.spent - more end
    changed = true
end

-- Forgets one day, or 'all' of them, when you clear them from the diary.
function purse.clear(name, what)
    local list = load(name)
    for i = #list, 1, -1 do if what == 'all' or list[i].date == what then table.remove(list, i) changed = true end end
    purse.save()
end

-- For the Diary page, the newest first.
function purse.state(name)
    local list, out = load(name), json.list({})
    for i = #list, 1, -1 do out[#out + 1] = list[i] end
    return {days = out}
end

return purse
