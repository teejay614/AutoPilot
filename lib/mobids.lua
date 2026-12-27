-- Which enemy has an ID: the hex ID wikis give for a placeholder (like 176), the short number some addons show, or the full ID.
-- The names come from the game's own files, so it also knows the ones you never met or can't see from here.
local mobids = {}

local FIRST = 0x1000000 -- full IDs start here: this, then 4096 for each zone, then the short number
local kept = {} -- the names of the last zone asked for: {zone, names = {[short number] = name}}

-- Some bytes out of a file, or nil.
local function part(path, from, count)
    local f = io.open(path, 'rb')
    if not f then return end
    f:seek('set', from)
    local data = f:read(count)
    f:close()
    return data and #data == count and data or nil
end

-- The file the game keeps as this number, or nil. A small table in each ROM folder says if it is there, and another says where.
local function find_file(root, number)
    for rom = 1, 9 do
        local folder, n = rom == 1 and '' or 'ROM' .. rom .. '/', rom == 1 and '' or rom
        local has = part(root .. folder .. 'VTABLE' .. n .. '.DAT', number, 1)
        if has and has:byte() == rom then
            local at = part(root .. folder .. 'FTABLE' .. n .. '.DAT', number * 2, 2)
            if not at then return end
            local v = at:byte(1) + at:byte(2) * 256
            return ('%sROM%s/%d/%d.DAT'):format(root, n, math.floor(v / 128), v % 128)
        end
    end
end

-- Everyone in a zone: {[short number] = name}. The file has 32 bytes for each: 28 for the name and 4 for the full ID.
local function names(root, zone)
    if kept.zone == zone then return kept.names end
    local path = find_file(root .. '/', zone < 256 and 6720 + zone or 86235 + zone)
    local f = path and io.open(path, 'rb')
    if not f then return {} end
    local data, found = f:read('*a') or '', {}
    f:close()
    for at = 1, #data - 31, 32 do
        local a, b, c, d = data:byte(at + 28, at + 31)
        local id, name = a + b * 256 + c * 65536 + d * 16777216, data:sub(at, at + 27):match('^[^%z]*')
        if math.floor((id - FIRST) / 4096) == zone and name:find('%S') then found[id % 4096] = name end
    end
    if next(found) then kept = {zone = zone, names = found} end
    return found
end

-- The enemies text could mean, as {id, name, hex, as = 'hex', 'number' or 'id'}. 176 can be two: hex 176, or the number 176, which is hex 0B0.
-- root: the game's folder. zone: the number of the zone you are in, for the short ones.
function mobids.find(root, zone, text)
    local rows, seen = {}, {}
    local function add(z, index, as)
        local name = z and index and names(root, z)[index]
        if not name or seen[index] then return end
        seen[index] = true
        rows[#rows + 1] = {id = FIRST + z * 4096 + index, name = name, hex = ('%03X'):format(index), as = as}
    end
    text = text:match('^%s*(.-)%s*$')
    local hex = text:match('^0[xX](%x+)$') or text:match('^%x+$')
    local number = text:match('^%d+$') and tonumber(text)
    if number and #text == 8 then
        if number >= FIRST then add(math.floor((number - FIRST) / 4096), number % 4096, 'id') end
        return rows
    end
    if hex and #hex <= 3 then add(zone, tonumber(hex, 16), 'hex') end
    if number and number < 4096 then add(zone, number, 'number') end
    return rows
end

return mobids
