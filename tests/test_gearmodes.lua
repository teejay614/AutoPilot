-- The gear mode and weapon mode a profile puts you in: once when it is loaded, not in a fight, and only modes GearSwap has.
start_addon()
become('WHM', 'SCH')
play(1)
local json = require('lib/json')
local function profile() return json.decode(select(2, browse('GET', '/profile'))) end
local function told(now) -- what GearSwap says
    ap('gs ' .. now)
    ap('gsmodes offense TP,ACC,DT')
    ap('gsmodes weapon Seraph Strike,Black Halo,Unlocked')
end
local function sends(pattern) -- how often it was asked for
    local n = 0
    for _, x in ipairs(sent) do if x:find(pattern) then n = n + 1 end end
    return n
end
local function tool(id, value) return browse('POST', '/tool', json.encode({key = 'modes', id = id, value = value})) end
local function choice(id)
    for _, t in ipairs(json.decode(select(2, browse('GET', '/tools')))) do
        if t.key == 'modes' then for _, o in ipairs(t.options) do if o.id == id then return o end end end
    end
end

test('a profile without them leaves your modes alone', function()
    told('DT,Unlocked')
    play(2)
    same(sends('mode '), 0, 'modes asked for')
    same(profile().gear_modes.weapon, '', 'weapon')
end)

test('a command keeps them in the profile, and puts them on', function()
    ap('profile new Battle')
    ap('profile gear tp') -- upper and lower case don't matter
    ap('profile weapon black halo')
    play(1)
    same(sends('^gs c offensemode TP$'), 1, 'gear mode')
    same(sends('^gs c weaponmode Black Halo$'), 1, 'weapon mode')
    same(profile().gear_modes.gear, 'TP', 'gear in the profile') same(profile().gear_modes.weapon, 'Black Halo', 'weapon in the profile')
    clear()
    ap('profile weapon Excalibur')
    check(said('no weapon mode called Excalibur') and said('Seraph Strike'), 'it does not say which there are')
    same(profile().gear_modes.weapon, 'Black Halo', 'after a wrong one')
    ap('profile weapon')
    check(said('Black Halo'), 'it does not say what is picked')
end)

test('switching to it puts them on once, and what you pick yourself after that stays', function()
    ap('profile main')
    told('DT,Unlocked')
    clear()
    ap('profile battle')
    play(1)
    same(sends('offensemode TP'), 1, 'gear mode') same(sends('weaponmode Black Halo'), 1, 'weapon mode')
    told('TP,Black Halo')
    told('ACC,Unlocked') -- by hand
    clear()
    play(5)
    same(sends('mode '), 0, 'modes asked for after that')
    ap('ws tp 1200') -- and when something else in the profile changes
    local p = profile()
    p.ws.tp = 1300
    same(browse('POST', '/profile', json.encode(p)), 200, 'saved by the page')
    play(1)
    same(sends('mode '), 0, 'modes asked for after a save')
    same(profile().gear_modes.weapon, 'Black Halo', 'after a save')
end)

test('the weapon waits until the fight is over, the gear does not', function()
    ap('profile main')
    told('DT,Unlocked')
    local mob = add_mob({id = 9101, index = 101, name = 'Goblin'})
    fight(mob)
    play(1)
    clear()
    ap('profile battle')
    play(2)
    same(sends('offensemode TP'), 1, 'gear mode') same(sends('weaponmode'), 0, 'weapon mode in the fight')
    check(said('after this fight'), 'it does not say so')
    stop_fighting()
    mob.hpp, mob.status, mob.claim_id = 0, 3, 0
    play(15)
    same(sends('weaponmode Black Halo'), 1, 'weapon mode after it')
end)

test('a weapon you pick while it waits is yours', function()
    ap('profile main')
    told('DT,Unlocked')
    local mob = add_mob({id = 9102, index = 102, name = 'Goblin'})
    fight(mob)
    play(1)
    ap('profile battle')
    play(1)
    told('TP,Seraph Strike')
    play(1)
    clear()
    stop_fighting()
    mob.hpp, mob.status, mob.claim_id = 0, 3, 0
    play(15)
    same(sends('weaponmode'), 0, 'weapon mode')
end)

test('a job change waits for the modes of the new job file', function()
    become('WAR', 'SAM')
    play(1)
    clear()
    become('WHM', 'SCH')
    ap('gs DT,Unlocked') -- the lists come after this one
    play(1)
    same(sends('mode '), 0, 'before it told which there are')
    told('DT,Unlocked')
    play(1)
    same(sends('offensemode TP'), 1, 'gear mode') same(sends('weaponmode Black Halo'), 1, 'weapon mode')
end)

test('a mode your job file does not have is never sent, and it says so once', function()
    become('WAR', 'SAM')
    become('WHM', 'SCH')
    ap('gs DT,Unlocked')
    ap('gsmodes offense TP,DT')
    ap('gsmodes weapon Asclepius,Unlocked')
    clear()
    play(3)
    same(sends('weaponmode'), 0, 'weapon mode')
    local n = 0
    for _, x in ipairs(chat) do if x:find('Black Halo') then n = n + 1 end end
    same(n, 1, 'lines in chat')
end)

test('low HP gear stays on, and gives the gear mode of the profile back', function()
    ap('profile main')
    told('ACC,Unlocked')
    ap('lowhp on') ap('on')
    play(1)
    health(nil, 30)
    play(1)
    check(ordered('offensemode DT'), 'no safer gear')
    told('DT,Unlocked')
    clear()
    ap('profile battle')
    play(2)
    same(sends('offensemode'), 0, 'gear mode while your HP is low')
    health(nil, 100)
    play(1)
    same(sends('offensemode TP'), 1, 'gear mode after it') same(sends('offensemode ACC'), 0, 'the old one')
    ap('off')
    ap('lowhp off')
end)

test('the page offers them next to the other gear choices', function()
    told('TP,Black Halo')
    same(choice('profile_weapon').value, 'Black Halo', 'weapon')
    same(tool('profile_weapon', ''), 200, 'leave it')
    same(profile().gear_modes.weapon, '', 'in the profile')
    same(tool('profile_weapon', 'Excalibur'), 400, 'one that is not there')
    clear()
    same(tool('profile_weapon', 'Seraph Strike'), 200, 'another')
    check(ordered('weaponmode Seraph Strike'), 'it is not put on')
end)

test('off leaves it again, and it is remembered', function()
    ap('profile gear off')
    clear()
    ap('reload')
    told('DT,Unlocked')
    play(1)
    same(sends('offensemode'), 0, 'gear mode') same(sends('weaponmode Seraph Strike'), 1, 'weapon mode')
end)

test('a profile that is called Gear already can still be picked', function()
    local file = io.open(windower.addon_path .. 'profiles/WHM_SCH@Gear.json', 'wb')
    file:write(read_file(windower.addon_path .. 'profiles/WHM_SCH@Battle.json'))
    file:close()
    ap('profile gear')
    same(profile().setup, 'Gear', 'in use')
    ap('profile main')
    ap('profile new weapon')
    same(profile().setup, '', 'a new one with that name')
end)

test('a name from a file is only text', function()
    local clean = require('lib/profile').extras
    local function weapon(v) return clean({gear_modes = {weapon = v}}, {trusts = {}, items = {}}, {}).gear_modes.weapon end
    same(weapon("Rudra's Storm"), "Rudra's Storm", 'a good one')
    same(weapon('x;lua u all'), '', 'a command') same(weapon({}), '', 'a list') same(weapon(('x'):rep(50)), '', 'a long one')
end)
