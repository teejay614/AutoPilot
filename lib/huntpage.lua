-- What the Hunts page gets and sends. d: the hunt helper as lib/displays.lua keeps it. The choices themselves are in lib/hunt.lua.
local json = require('lib/json')
local huntpage = {}

-- on: whether the hunt helper is on. here: the number of your zone. The rest is left out while it is off, or before it knows who you are.
-- areas: the Adoulin NMs of lib/hunt.lua, with all it knows. fav: the keys of your favourites. rows: the news of the other NMs. The page has the list itself.
function huntpage.state(d, zone)
    local out = {on = d.on == true, here = zone}
    if d.on then
        local areas, fav, rows = d.env.hunts()
        if areas then out.areas, out.fav, out.rows = areas, json.list(fav), json.list(rows) end
    end
    return out
end

-- raw: {zone = 258, name = 'Stoneskin Slime' or nothing for the whole area, on = true or false}, or only on = false to take them all out. Returns what was wrong, or nil.
function huntpage.change(d, raw)
    if not d.on then return 'The hunt helper is off' end
    if type(raw) ~= 'table' or type(raw.on) ~= 'boolean' or raw.name ~= nil and type(raw.name) ~= 'string' or not d.env.choose(raw.zone, raw.name, raw.on) then
        return 'That did not work'
    end
end

return huntpage
