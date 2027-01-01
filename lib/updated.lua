-- Says when AutoPilot was updated in its folder while the game still runs the old one: nothing new works until you reload it.
-- With "Reload by itself after an update" on, it also says when that can be done: between two fights.
-- It remembers its own files as they were when it started, and reads them again one at a time. Your job files, profiles and data aren't part of it.
local updated = {}

local STEP = 0.5       -- seconds between two files, so you never notice it. All of them take about a minute
local WAIT = 10        -- seconds after the first change, so the update is all there before you reload
local AGAIN = 30 * 60  -- seconds until it says so again, or tries to reload again
local QUIET = 1        -- seconds with nothing going on before it reloads

local list, was, read = {}, {}, nil -- the files, what was in them, and how to read one
local at, next_at, found, found_at, told_at = 0, 0, nil, nil, nil
local quiet_at, reload_at -- since when nothing is going on, and when it asked for the reload

-- folder: AutoPilot's own, with a slash at the end. dir(path) lists a folder. get(path) is what is in a file, or nil.
function updated.start(folder, dir, get)
    list, was, read, at, next_at, found, found_at, told_at = {}, {}, get, 0, 0, nil, nil, nil
    quiet_at, reload_at = nil, nil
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

-- Call this now and then. by_itself: it reloads without you. Returns what to say, or nil.
function updated.step(now, by_itself)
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
    if by_itself then return 'AutoPilot was updated. It reloads by itself when you are between two fights' end
    return 'AutoPilot was updated, but the game still runs the old one. Type //lua reload autopilot between two fights to use the new one'
end

-- Whether to reload now. free: nothing is going on, like a fight or a spell. Says yes once, and not again for a while if nothing came of it.
function updated.due(now, free)
    if not free or not found or now - found_at < WAIT or reload_at and now - reload_at < AGAIN then
        quiet_at = nil
        return false
    end
    quiet_at = quiet_at or now
    if now - quiet_at < QUIET or not changed(found) then return false end
    reload_at, quiet_at = now, nil
    return true
end

-- Whether the addon stops now because of that. Then Auto goes on afterwards, as you didn't ask for the reload yourself.
function updated.reloading(now) return reload_at ~= nil and now - reload_at < WAIT end

return updated
