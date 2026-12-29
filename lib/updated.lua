-- Says when AutoPilot was updated in its folder while the game still runs the old one: nothing new works until you reload it.
-- It remembers its own files as they were when it started, and reads them again one at a time. Your job files, profiles and data aren't part of it.
local updated = {}

local STEP = 0.5       -- seconds between two files, so you never notice it. All of them take about a minute
local WAIT = 10        -- seconds after the first change, so the update is all there before you reload
local AGAIN = 30 * 60  -- seconds until it says so again

local list, was, read = {}, {}, nil -- the files, what was in them, and how to read one
local at, next_at, found, found_at, told_at = 0, 0, nil, nil, nil

-- folder: AutoPilot's own, with a slash at the end. dir(path) lists a folder. get(path) is what is in a file, or nil.
function updated.start(folder, dir, get)
    list, was, read, at, next_at, found, found_at, told_at = {}, {}, get, 0, 0, nil, nil, nil
    local function add(path)
        local text = get(path)
        if text then list[#list + 1], was[path] = path, text end
    end
    local function add_all(sub)
        for _, name in ipairs(dir(folder .. sub) or {}) do if name:match('%.lua$') then add(folder .. sub .. name) end end
    end
    add(folder .. 'AutoPilot.lua')
    add_all('lib/')
    add_all('gearswap/engine/')
    for _, name in ipairs(dir(folder .. 'displays/') or {}) do
        name = name:gsub('[/\\]+$', '')
        if not name:find('.', 1, true) then add_all('displays/' .. name .. '/') end
    end
end

-- Whether this file is another one now. One that can't be read may be in the middle of an update, so that doesn't count yet.
local function changed(path)
    local text = read(path)
    return text ~= nil and text ~= was[path]
end

-- Call this now and then. Returns what to say, or nil.
function updated.step(now)
    if #list == 0 or now < next_at then return end
    next_at = now + STEP
    if not found then
        at = at % #list + 1
        if changed(list[at]) then found, found_at = list[at], now end
        return
    end
    if now - found_at < WAIT or told_at and now - told_at < AGAIN then return end
    if not changed(found) then -- it was put back
        found, told_at = nil, nil
        return
    end
    told_at = now
    return 'AutoPilot was updated, but the game still runs the old one. Type //lua reload autopilot between two fights to use the new one'
end

return updated
