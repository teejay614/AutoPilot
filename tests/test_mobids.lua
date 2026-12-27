-- The ID box of the Enemy list: which enemy a hex ID, a short number or a full ID is, from the game's own files.
start_addon()
local json = require('lib/json')
local FIRST = 0x1000000
local function entry(id, name) return name .. ('\0'):rep(28 - #name) .. bytes(id, 4) end
local function zone_file(zone, list)
    local out = {entry(0, 'none')}
    for _, e in ipairs(list) do out[#out + 1] = entry(FIRST + zone * 4096 + e[1], e[2]) end
    return table.concat(out)
end
-- Zone 291 is file 86526, at ROM9/6/54. Zone 100 is file 6820, at ROM/26/37.
local files = {
    ['ROM9/VTABLE9.DAT'] = {[86526] = '\9'}, ['ROM9/FTABLE9.DAT'] = {[86526 * 2] = bytes(6 * 128 + 54, 2)},
    ['VTABLE.DAT'] = {[6820] = '\1'}, ['FTABLE.DAT'] = {[6820 * 2] = bytes(26 * 128 + 37, 2)},
    ['ROM9/6/54.DAT'] = zone_file(291, {{176, 'Steamed Jagil'}, {374, 'Sinewy Matamata'}, {375, 'Ironhide Matamata'}, {5, 'Minacious Matamata'}}),
    ['ROM/26/37.DAT'] = zone_file(100, {{374, 'Orcish Mesmerizer'}}),
}
local open = io.open
function io.open(path, mode)
    if not path:find('%.DAT$') then return open(path, mode) end
    local file, at
    for name, f in pairs(files) do if path:gsub('//', '/'):sub(-#name - 1) == '/' .. name and (not file or #name > #at) then file, at = f, name end end
    if not file then return end
    local from = 0
    return {seek = function(_, _, to) from = to end, close = function() end,
        read = function(_, n) if type(file) == 'string' then return file end return file[from] or ('\0'):rep(n) end}
end
local function ask(text)
    local code, body = browse('POST', '/mobid', text)
    same(code, 200, 'answer')
    return json.decode(body).rows
end

test('a hex ID finds the enemy and its name, met or not', function()
    local rows = ask('177')
    same(#rows, 1, 'enemies')
    same(rows[1].name, 'Ironhide Matamata') same(rows[1].id, FIRST + 291 * 4096 + 375) same(rows[1].hex, '177') same(rows[1].as, 'hex')
end)

test('a number that can be hex or not gives both, hex first', function()
    local rows = ask(' 176 ')
    same(#rows, 2, 'enemies')
    same(rows[1].name, 'Sinewy Matamata') same(rows[1].as, 'hex')
    same(rows[2].name, 'Steamed Jagil') same(rows[2].as, 'number') same(rows[2].hex, '0B0')
end)

test('0x in front is only hex, and one that is the same both ways is there once', function()
    same(#ask('0x176'), 1, 'with 0x')
    same(#ask('5'), 1, 'the same both ways')
end)

test('a full ID works from any zone', function()
    local rows = ask(tostring(FIRST + 100 * 4096 + 374))
    same(#rows, 1, 'enemies') same(rows[1].name, 'Orcish Mesmerizer') same(rows[1].as, 'id')
end)

test('short ones are of the zone you are in', function()
    game.zone = 100
    same(ask('176')[1].name, 'Orcish Mesmerizer')
    game.zone = 291
end)

test('names, wrong IDs and missing files find nothing', function()
    for _, text in ipairs({'', 'Goblin', 'FFF', '99999', '00000001', '99999999'}) do same(#ask(text), 0, text) end
    game.zone = 101
    same(#ask('176'), 0, 'a zone without a file')
    game.zone = 291
end)
io.open = open
