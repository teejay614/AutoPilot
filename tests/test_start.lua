-- The addon as a whole: starting, its files, what it takes over, and leaving again.
local profiles, json, res

test('every Lua file can be read', function()
    for _, f in ipairs(py.files) do
        if f:match('%.lua$') then
            local chunk, problem = loadfile(windower.addon_path .. f)
            if not chunk then error(problem) end
        end
    end
end)

test('it starts without an error', function()
    local there = {'Silmaril', 'sellnpc', 'omen', 'autojoin'} -- on this PC as separate addons
    local function main(name) return windower.addon_path .. '../' .. name .. '/' .. name .. '.lua' end
    for _, name in ipairs(there) do
        windower.create_dir(windower.addon_path .. '../' .. name)
        local f = io.open(main(name), 'wb') f:write('-- theirs') f:close()
    end
    start_addon()
    check(not said("didn't start"), 'a display did not start')
    check(#chat == 1 and said('//ap ui'), 'it says more than one line in chat when it starts')
    for _, name in ipairs(there) do
        check(ordered('lua unload ' .. name), name .. ' is not turned off')
        os.remove(main(name))
    end
    for _, name in ipairs({'pouches', 'rolltracker', 'findAll'}) do same(ordered('lua unload ' .. name), nil, name .. ', which is not on this PC') end
end)

test('it switches on the tools you had as addons, and turns those off', function()
    local displays = require('lib/displays')
    for _, key in ipairs({'omen', 'autojoin', 'autora', 'instals', 'rolltracker', 'sellnpc', 'pouches', 'treasury'}) do same(displays.find(key).on, true, key) end
    same(displays.find('dupefind').on, nil, 'dupefind, which is only in a comment')
    same(displays.find('spellcheck').on, nil, 'spellcheck, which you did not have')
    same(displays.find('findall').on, true, 'findAll, which starts on for everyone')
end)

test('it takes over their settings', function()
    local data = windower.addon_path .. 'data/'
    check(read_file(data .. 'autojoin.xml'):find('Goodfriend'), 'the friends of AutoJoin are gone')
    check(read_file(data .. 'sellnpc/Tester.json'):find('Bat Wing'), 'the list of SellNPC is gone')
    check(read_file(data .. 'sellnpc/profiles.lua'):find('bone chip'), 'the profiles of SellNPC are gone')
    check(read_file(data .. 'treasury.xml'):find('Bat Wing'), 'the pass list of Treasury is gone')
    check(read_file(data .. 'findall/Other.lua'):find('4112'), 'what your other character has is gone')
end)

test('it does that only once, and only says so once', function()
    play(20)
    same(#chat, 0, 'lines in chat')
    check(read_file(windower.addon_path .. 'data/settings.xml'):find('<took_tools>true'), 'it will do it again next time')
end)

test("you can use Windower's own version of one instead, and ours again", function()
    local displays, replaced = require('lib/displays'), require('lib/replaced')
    local d = displays.find('spellcheck')
    ap('show spellcheck on')
    play(2)
    ap('show spellcheck original')
    check(said('not on this PC'), 'it does not say the addon is not there')
    play(1)
    same(d.on, true, 'ours, when there is no other')
    local folder = windower.addon_path .. '../spellcheck/'
    windower.create_dir(folder)
    local f = io.open(folder .. 'spellcheck.lua', 'wb') f:write('-- theirs') f:close()
    clear()
    ap('show spellcheck original')
    play(1)
    same(d.on or false, false, 'ours')
    check(ordered('lua load spellcheck'), 'theirs is not loaded')
    check(read_file(windower.addon_path .. 'data/switches.xml'):find('<original>spellcheck'), 'it is not saved')
    clear()
    play(5)
    same(ordered('spellcheck'), nil, 'it is loaded over and over')
    ap('spellcheck whm')
    check(ordered('lua c spellcheck whm'), 'its command does not reach it')
    ap('show spellcheck off')
    play(1)
    check(ordered('lua unload spellcheck'), 'theirs stays on')
    ap('show spellcheck on')
    play(1)
    clear()
    ap('show spellcheck ours')
    play(1)
    same(d.on, true, 'ours again')
    check(ordered('lua unload spellcheck') and not ordered('lua load spellcheck'), 'theirs stays too')
    ap('show spellcheck original')
    play(1)
    os.remove(folder .. 'spellcheck.lua')
    ap('show spellcheck off')
    play(1)
    ap('show spellcheck on')
    play(2)
    same(d.on, true, 'ours, after the other was taken away')
    ap('show spellcheck ours')
    ap('show spellcheck off')
    play(1)
end)

test('every display and tool can be on at the same time, and off again', function()
    local displays = require('lib/displays')
    ap('show all on')
    for _, key in ipairs(displays.KEYS) do if not displays.find(key).on then ap('show ' .. key .. ' on') end end
    play(5)
    for _, key in ipairs(displays.KEYS) do same(displays.find(key).on, true, key) end
    local with = listening()
    for _, key in ipairs(displays.KEYS) do ap('show ' .. key .. ' off') end
    play(1)
    for _, d in ipairs(displays.LIST) do same(d.on or false, d.key == 'shopprices', d.key) end -- that one keeps the prices for other pages
    local without = listening()
    for _, key in ipairs(displays.KEYS) do ap('show ' .. key .. ' on') end
    play(5)
    same(listening(), with, 'events listened to after switching them all off and on')
    for _, key in ipairs(displays.KEYS) do ap('show ' .. key .. ' off') end
    play(1)
    same(listening(), without, 'events left over')
end)

test('all 22 jobs have a starter profile with only real names in it', function()
    profiles, json, res = require('lib/profile'), require('lib/json'), require('resources')
    local items = require('lib/items')
    local names = {abilities = {}, weaponskills = {}, skills = {}, trusts = {}, items = {}}
    for _, x in pairs(res.job_abilities) do if type(x) == 'table' and x.en then names.abilities[x.en] = true end end
    for _, x in pairs(res.weapon_skills) do if type(x) == 'table' and x.en then names.weaponskills[x.en] = true end end
    for _, x in pairs(res.skills) do if type(x) == 'table' and x.en then names.skills[x.en] = true end end
    for _, x in pairs(res.spells) do if type(x) == 'table' and x.type == 'Trust' then names.trusts[x.en] = true end end
    for name in pairs(items.medicines) do names.items[name] = true end
    for _, name in ipairs(items.foods) do names.items[name] = true end
    local function real(name, p)
        local text = profiles.encode(p, 'WAR', 'SAM')
        local clean, dropped = profiles.clean(json.decode(text), names)
        if not clean then error(name .. ': ' .. dropped) end
        same(#dropped, 0, name .. ', names the game does not know (' .. table.concat(dropped, ', ') .. ')')
        return clean, names
    end
    local jobs = 0
    for _, f in ipairs(py.files) do
        local job = f:match('^profiles/(%u%u%u)%.lua$')
        if job then
            jobs = jobs + 1
            local p = dofile(windower.addon_path .. f)
            for sub, list in pairs(p.support or {}) do
                for _, a in ipairs(list) do if not names.abilities[a.name] then error(job .. '/' .. sub .. ' has ' .. a.name) end end
            end
            real(job, p)
        elseif f:match('^examples/.*%.json$') then
            local clean, dropped = profiles.clean(json.decode(read_file(windower.addon_path .. f)), names)
            same(clean and #dropped, 0, f .. ', names the game does not know')
        end
    end
    same(jobs, 22, 'jobs')
end)

test('every job runs: on, in a fight, with everything it can use', function()
    local mob = add_mob({id = 5000, name = 'Dummy'})
    for id, j in pairs(res.jobs) do
        if type(j) == 'table' and j.ens ~= 'NON' and j.ens ~= 'MON' then
            become(j.ens, j.ens == 'WAR' and 'SAM' or 'WAR')
            for a, x in pairs(res.job_abilities) do if type(x) == 'table' then game.abilities[#game.abilities + 1] = a end end
            for s, x in pairs(res.spells) do if type(x) == 'table' then game.spells[s] = true end end
            ap('on')
            for _, what in ipairs({'cure', 'status', 'buff', 'burst', 'debuff', 'raise', 'helper', 'song', 'roll', 'geo', 'rune', 'dispel', 'waltz', 'cura', 'blue'}) do ap(what .. ' on') end
            health(nil, 60)
            fight(mob)
            game.player.vitals.tp = 1500
            play(6)
            health(nil, 100)
            ap('off')
        end
    end
end)

test('logging out and back in works', function()
    become('WAR', 'SAM')
    game.logged_in = false
    fire('logout')
    play(1)
    same(select(2, browse('GET', '/state')), '', 'news for the page while logged out')
    game.logged_in = true
    fire('login', 'Tester')
    play(3)
    check(#select(2, browse('GET', '/state')) > 100, 'no news for the page after logging in')
end)

test('what is on is the same for all your characters', function()
    local displays = require('lib/displays')
    local function log_in_as(name) -- login is when Windower puts that character's own settings back
        game.player.name = name
        game.logged_in = true
        fire('login', name)
        play(3)
    end
    ap('show scoreboard on')
    log_in_as('Othername')
    same(displays.find('scoreboard').on, true, 'on for the other character')
    ap('show scoreboard off')
    log_in_as('Tester')
    same(displays.find('scoreboard').on or false, false, 'off again for the first one')
end)

-- Login and logout put every text box back in place. One that is gone must not be asked to: texts.lua broke on it.
test('no box that is gone is put back in place at login and logout', function()
    local displays = require('lib/displays')
    for _, d in ipairs(displays.LIST) do
        if not d.chat then -- battlemod rewrites the chat log
            ap('show ' .. d.key .. ' on')
            play(1)
            ap('show ' .. d.key .. ' off')
            play(1)
            same(d.on or false, d.key == 'shopprices', d.key .. ' is still on')
        end
    end
    ap('gs off')
    play(1)
    ap('gs on')
    play(3)
    -- GearSwap destroys the job file's box each time it loads the file again
    become('COR', 'WAR')
    become('WAR', 'SAM')
    fire('login', game.player.name) -- another character, with GearSwap still on
    play(3)
    game.logged_in = false
    fire('logout')
    play(1)
    game.logged_in = true
    fire('login', game.player.name)
    play(3)
end)

test('it leaves cleanly', function()
    ap('autora start')
    fire('unload')
    local displays = require('lib/displays')
    for _, d in ipairs(displays.LIST) do same(d.on or false, false, d.key) end
end)
