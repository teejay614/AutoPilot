-- What the Zone page says about the NMs of your zone right now. It gets everything passed in, and never asks the game itself.
local hunt = require('lib/hunt')
local json = require('lib/json')
local zonenms = {}

local SIGHT = 50 -- yalms. Farther than this, what the game says about something can be old

-- id and name: of your zone. mobs: windower.ffxi.get_mob_array(). met: the lines of lib/met.lua. rows: from the hunt helper, or nil when it is off or not ready.
-- on: whether the hunt helper is on.
function zonenms.state(id, name, mobs, met, rows, on)
    local out = {zone = name, hunt = on, hunting = #require('lib/nmlist').zone(id) > 0, rows = json.list(rows or hunt.places(id)), near = {}, killed = {}}
    for _, r in ipairs(out.rows) do if r.missing then json.list(r.missing) end end -- an empty one is still a list
    for _, m in pairs(mobs) do
        if m.spawn_type == 16 and m.valid_target and m.hpp > 0 and m.distance <= SIGHT * SIGHT then
            local far = math.floor(math.sqrt(m.distance) + 0.5)
            out.near[m.name] = math.min(out.near[m.name] or far, far)
        end
    end
    for _, l in ipairs(met) do if l.zone == name and l.killed_at then out.killed[l.name] = l.killed_at end end
    return out
end

return zonenms
