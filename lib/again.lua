-- Keeps Auto on through //lua reload autopilot, for who wants that. Just before the addon stops it writes down that Auto was on, and your camp.
-- Right after it starts again it reads that once. Only the same character in the same zone and job goes on, and only within half a minute.
local json = require('lib/json')
local files = require('lib/files')
local again = {SOON = 30, WAIT = 2} -- seconds a reload may take, and until Auto goes on after it: GearSwap has to be there first
local was -- what is waiting to go on

local function path(name) return windower.addon_path .. 'data/again_' .. name .. '.json' end -- with two characters in the game, each has its own

-- Who you are and where, or nil while nobody is logged in.
function again.who()
    local p, info = windower.ffxi.get_player(), windower.ffxi.get_info()
    return p and info and {name = p.name, job = p.main_job .. '/' .. (p.sub_job or ''), zone = info.zone} or nil
end

-- who = {name, job, zone}. camp = {x, y} or nil. at = os.time()
function again.leave(who, camp, at)
    files.write(path(who.name), json.encode({name = who.name, job = who.job, zone = who.zone, at = at, x = camp and camp.x, y = camp and camp.y}))
end

-- Reads it, once. Returns whether there is something to go on with.
function again.start(name, at)
    local text = files.read(path(name))
    os.remove(path(name))
    os.remove(path(name) .. '.new')
    local ok, t = pcall(json.decode, text or '')
    was = ok and type(t) == 'table' and type(t.at) == 'number' and at >= t.at and at - t.at <= again.SOON and t or nil
    return was ~= nil
end

-- You turned Auto on or off yourself meanwhile, or changed zone or job, so that goes.
function again.forget() was = nil end

-- It is time. Returns whether Auto goes on, and your camp.
function again.back(who)
    local t = was
    was = nil
    if not t or not who or t.name ~= who.name or t.job ~= who.job or t.zone ~= who.zone then return false end
    return true, type(t.x) == 'number' and type(t.y) == 'number' and {x = t.x, y = t.y} or nil
end

return again
