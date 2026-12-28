-- Several profiles for one job: making, switching, renaming and deleting them, in game and from the page.
start_addon()
become('WAR', 'SAM')
play(1)
local json = require('lib/json')
local root = windower.addon_path
local function profile() return json.decode(select(2, browse('GET', '/profile'))) end
local function tp() return profile().ws.tp end
local function news(name) return select(2, browse('GET', '/state')):match('\n' .. name .. '\t?([^\n]*)') end
local function file(name) return read_file(root .. 'profiles/' .. name .. '.json') end

test('a new profile starts as a copy, and changes go to the one in use', function()
    ap('ws tp 1500')
    ap('profile new Sortie')
    check(said('Sortie'), 'nothing in chat')
    same(tp(), 1500, 'TP copied')
    ap('ws tp 2000')
    same(tp(), 2000, 'TP in Sortie')
    ap('profile main')
    same(tp(), 1500, 'TP in Main')
    ap('profile sortie') -- upper and lower case don't matter
    same(tp(), 2000, 'TP in Sortie again')
end)

test('the page is told which one is in use, and which there are', function()
    play(1)
    same(news('setups'), 'Sortie\tSortie', 'in use, then the list')
    same(profile().setup, 'Sortie', 'in the profile itself')
    local box = false
    for _, b in pairs(boxes) do if tostring(b.text):find('AutoPilot') and tostring(b.text):find('Sortie') then box = true end end
    check(box, 'the box in game does not say it')
    ap('profile main')
    play(1)
    same(news('setups'), '\tSortie', 'with Main in use')
    same(profile().setup, '', 'Main has no name')
end)

test('it is remembered for that job when you change jobs or reload', function()
    ap('profile sortie')
    become('WHM', 'SCH')
    play(2)
    same(profile().setup, '', 'on another job')
    check(not news('setups'):find('Sortie'), 'WAR profiles are listed on WHM')
    become('WAR', 'SAM')
    play(2)
    same(profile().setup, 'Sortie', 'back on WAR')
    ap('reload')
    same(tp(), 2000, 'TP after a reload')
end)

test('next goes through them all, for a macro', function()
    ap('profile new Solo')
    ap('profile next')
    same(profile().setup, 'Sortie', 'after Solo') -- in order of name, with Main first
    ap('profile next')
    same(profile().setup, '', 'after Sortie')
    ap('profile next')
    same(profile().setup, 'Solo', 'after Main')
end)

test('switching keeps Auto as it was', function()
    ap('on')
    ap('profile sortie')
    play(1)
    check(news('state'):find('^1'), 'Auto went off')
    ap('off')
end)

test('what the page saves goes to the profile it was for', function()
    ap('profile sortie')
    local p = profile()
    p.ws.tp = 2500
    ap('profile main') -- in game, before the page has saved
    same(browse('POST', '/profile', json.encode(p)), 200, 'answer')
    same(tp(), 1500, 'TP in Main')
    ap('profile sortie')
    same(tp(), 2500, 'TP in Sortie')
    p.setup = 'Gone'
    same(browse('POST', '/profile', json.encode(p)), 400, 'for one that is not there')
    p.setup = '../../evil'
    same(browse('POST', '/profile', json.encode(p)), 400, 'with a path for a name')
    p.setup = nil -- a page left open from before there were several: it can't know which one it shows
    p.ws.tp = 2700
    same(browse('POST', '/profile', json.encode(p)), 400, 'without a name')
    same(tp(), 2500, 'TP after that')
    ap('ws tp 2600')
end)

test('a new name is checked', function()
    for _, name in ipairs({'main', 'new', 'next', 'sortie', 'a/b', '..', 'x.json', 'a@b', ('x'):rep(25), 'con'}) do
        clear()
        ap('profile new ' .. name)
        same(profile().setup, 'Sortie', name .. ' was made')
    end
    ap('profile new')
    same(profile().setup, 'Sortie', 'without a name')
end)

test('rename keeps what is in it', function()
    ap('profile rename Sortie Boss')
    same(profile().setup, 'Sortie Boss', 'name')
    same(tp(), 2600, 'TP')
    same(file('WAR_SAM@Sortie'), nil, 'the old file')
    ap('profile rename sortie boss') -- only the capitals
    same(profile().setup, 'sortie boss', 'name')
    same(tp(), 2600, 'TP')
    ap('profile main')
    ap('profile rename Other')
    same(profile().setup, '', 'Main keeps its name')
end)

test('delete moves the file to backup, and Main stays', function()
    ap('profile sortie boss')
    ap('profile delete sortie boss')
    same(profile().setup, '', 'Main is used')
    same(tp(), 1500, 'TP')
    same(file('WAR_SAM@sortie boss'), nil, 'the file')
    local kept
    for _, name in ipairs(windower.get_dir(root .. 'backup/profiles') or {}) do if name:find('^WAR_SAM@sortie boss') then kept = true end end
    check(kept, 'no copy in backup/profiles')
    ap('profile delete main')
    same(tp(), 1500, 'Main after trying to delete it')
end)

test('one whose file is gone is not used, and you are told', function()
    ap('profile solo')
    os.remove(root .. 'profiles/WAR_SAM@Solo.json')
    clear()
    ap('reload')
    check(said('Solo'), 'nothing in chat')
    same(profile().setup, '', 'Main is used')
end)

test('the page can do the same', function()
    same(browse('POST', '/setup', 'new\tEvent'), 200, 'new')
    same(profile().setup, 'Event', 'name')
    same(browse('POST', '/setup', 'use\t'), 200, 'back to Main')
    same(profile().setup, '', 'name')
    same(browse('POST', '/setup', 'use\tEvent'), 200, 'use')
    same(browse('POST', '/setup', 'rename\tParty'), 200, 'rename')
    same(profile().setup, 'Party', 'new name')
    same(browse('POST', '/setup', 'delete\tParty'), 200, 'delete')
    same(profile().setup, '', 'after deleting')
    same(browse('POST', '/setup', 'use\tParty'), 400, 'one that is gone')
end)

test('profiles that came with git pull are found', function()
    ap('profile main')
    local f = io.open(root .. 'profiles/WAR_SAM@From home.json', 'wb')
    f:write(select(2, browse('GET', '/profile')))
    f:close()
    ap('profile')
    check(said('From home'), 'not in the list')
    ap('profile from home')
    same(profile().setup, 'From home', 'name')
    ap('profile delete from home')
end)

local function write(path, text) local f = io.open(root .. path, 'wb') f:write(text) f:close() end
local function saved_tp(name) return json.decode(file(name)).ws.tp end
local function kept(pattern) -- what is in backup/profiles
    for _, name in ipairs(windower.get_dir(root .. 'backup/profiles') or {}) do
        if name:find(pattern) then return read_file(root .. 'backup/profiles/' .. name) end
    end
end

test('when the file of the one in use goes away, its settings do not end up in Main', function()
    ap('profile main')
    ap('ws tp 1100')
    ap('profile new Trial')
    ap('ws tp 2900')
    os.remove(root .. 'profiles/WAR_SAM@Trial.json')
    clear()
    ap('profile')
    check(said('Trial is gone'), 'nothing in chat')
    same(profile().setup, '', 'Main is used')
    same(tp(), 1100, 'TP in Main')
end)

test('a name that was made in the meantime is not overwritten', function()
    local p = profile()
    p.ws.tp, p.setup = 2345, nil
    write('profiles/WAR_SAM@Late.json', json.encode(p))
    same(browse('POST', '/setup', 'new\tLate'), 400, 'new')
    same(saved_tp('WAR_SAM@Late'), 2345, 'TP in it')
    same(browse('POST', '/setup', 'new\t Late '), 400, 'new, with spaces around it')
    same(browse('POST', '/setup', 'use\tLate'), 200, 'use')
    same(tp(), 2345, 'TP in use')
end)

test('a damaged one keeps its own text when you rename or delete it', function()
    local broken = '{"ws": {"tp": 1234}, <<<<<<< HEAD'
    write('profiles/WAR_SAM@Late.json', broken)
    ap('reload')
    ap('profile rename Later')
    same(file('WAR_SAM@Later'), broken, 'after renaming')
    ap('profile delete Later')
    same(kept('^WAR_SAM@Later .*json$'), broken, 'after deleting')
end)

test('deleting one that is not in use keeps what you changed in it with commands', function()
    ap('profile new Aside')
    ap('ws tp 2222')
    ap('profile main')
    ap('profile delete Aside')
    check((kept('^WAR_SAM@Aside .*lua$') or ''):find('ws_tp = 2222', 1, true), 'its changes are gone')
end)

test('renaming does not pick up changes left behind under the new name', function()
    ap('profile new Alpha')
    ap('ws tp 1300')
    write('data/' .. game.player.name .. '_WAR_SAM@Beta.lua', 'return {ws_tp = 2700}')
    ap('profile rename Beta')
    same(tp(), 1300, 'TP')
end)

test('import reads JOB_SUB.json into Main, also with another one in use', function()
    ap('ws tp 1400')
    local p = profile()
    p.ws.tp, p.setup = 1900, nil
    write('profiles/WAR_SAM.json', json.encode(p))
    clear()
    ap('import')
    check(said('Main'), 'it does not say where it went')
    same(profile().setup, 'Beta', 'in use')
    same(tp(), 1400, 'TP in Beta')
    ap('profile main')
    same(tp(), 1900, 'TP in Main')
    ap('profile delete Beta')
end)
