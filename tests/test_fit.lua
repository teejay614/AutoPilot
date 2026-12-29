-- //ap fit and //ap export gear: what you own against every job file.
start_addon()
local json = require('lib/json')
local fit = require('lib/gearfit')
local exports = windower.addon_path .. 'exports/'

local function put(bag, at, name) game.items[bag][at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
local function wait_till_done(seconds)
    local till = game.clock + (seconds or 400)
    while fit.state().busy and game.clock < till do play(0.5) end
    same(fit.state().busy, nil, 'still busy')
end
local function job_of(report, name) for _, j in ipairs(report.jobs) do if j.job == name then return j end end end

-- The WAR file's own weaponskill gear, with a plain piece on the hands. 20 pieces or more, or it waits for your bags.
for i, name in ipairs({'Chango', 'Utu Grip', 'Knobkierrie', 'Nyame Helm', 'Nyame Mail', 'Nyame Gauntlets', 'Nyame Flanchard', 'Nyame Sollerets', "Sakpata's Helm", "Sakpata's Plate",
    "Sakpata's Gauntlets", "Sakpata's Cuisses", "Sakpata's Leggings", 'War. Beads +2', 'Sailfi Belt +1', 'Moonshade Earring', 'Thrud Earring', 'Niqmaddu Ring', 'Regal Ring', 'Null Shawl',
    'Loricate Torque +1', 'Defending Ring'}) do put('wardrobe', i, name) end
put('wardrobe2', 1, 'Boii Mufflers +3')
put('wardrobe2', 2, 'Bronze Cap')
put('safe', 1, 'Boii Calligae +3')

test('one job, while another is on: it finds the better piece, and says where it is', function()
    become('WHM', 'SCH')
    ap('fit war')
    check(said('Checking your gear for WAR'), 'it says nothing')
    wait_till_done()
    local state = fit.state()
    same(state.problem, nil, 'problem')
    same(#state.report.jobs, 1, 'jobs')
    local war = job_of(state.report, 'WAR')
    same(war.problem, nil, 'problem of WAR')
    check(war.sets > 10, 'only ' .. war.sets .. ' sets')
    local hands, feet
    for _, s in ipairs(war.swaps) do
        check(s.gain >= 2 and s.use ~= s.now and #s.sets > 0, 'a strange swap: ' .. s.use .. ' instead of ' .. s.now)
        if s.use == 'Boii Mufflers +3' then hands = s end
        if s.use == 'Boii Calligae +3' then feet = s end
    end
    check(hands and hands.slot == 'hands' and not hands.away, 'the better hands are not there')
    check(feet and feet.away == 'Safe' or war.fetch[1], 'it misses what is in the safe')
    same(state.report.spare, nil, 'gear in no set, after only one job')
    check(said('swaps to look at'), 'no answer in chat')
    check(read_file(exports .. 'Tester_WAR_gear_fit.txt'):find('=== WAR'), 'no file')
end)

test('the best sets of a job: whole sets, with haste at its cap, in a file GearSwap can read', function()
    ap('best war')
    wait_till_done()
    local best = fit.state().best
    same(fit.state().problem, nil, 'problem')
    same(#best.jobs, 1, 'jobs')
    same(best.jobs[1].problem, nil, 'problem of WAR')
    local by_label = {}
    for _, r in ipairs(best.jobs[1].rows) do
        by_label[r.label] = by_label[r.label] or r
        local seen = {}
        for _, g in ipairs(r.gear) do
            check(not seen[g.name], g.name .. ' twice in ' .. r.label)
            seen[g.name] = true
        end
        for _, s in ipairs(r.sets) do check((s.gain or 0) >= 0, 'worse than what you have: ' .. s.name) end
    end
    for _, want in ipairs({'TP', 'TP accuracy', 'TP attack capped', 'TP defensive', 'Idle', "Upheaval"}) do check(by_label[want], 'no set for ' .. want) end
    local function wears(label, name) for _, g in ipairs(by_label[label].gear) do if g.name == name then return true end end end
    check(wears('Upheaval', 'Knobkierrie') and wears('Upheaval', 'Thrud Earring'), 'the weapon skill set')
    check(not wears('TP', 'Bronze Cap'), 'a Bronze Cap')
    for _, label in ipairs({'Idle', 'TP', 'TP accuracy'}) do
        local r = by_label[label]
        check(r.pdt and r.mdt and r.pdt > 0 and r.pdt <= 50 and r.mdt <= 50, 'damage taken of ' .. label)
    end
    same(by_label.Upheaval.pdt, nil, 'damage taken as a goal in a weapon skill set')
    check(by_label.TP.hit and by_label.TP.hit_goal and by_label['TP accuracy'].hit_goal > by_label.TP.hit_goal, 'the accuracy goal')
    local text = read_file(exports .. 'Tester_WAR_best_sets.lua')
    check(loadstring(text), 'Lua cannot read the file')
    check(text:find('sets.OffenseMode', 1, true) and text:find('%-%-~ '), 'the file')
    same(browse('POST', '/fit', 'best war'), 200, 'from the page')
    wait_till_done()
    ap('best xyz')
    check(said('There is no job file for XYZ'), 'a job that is not there')
end)

test('what to get next: pieces you do not have, from the list that comes with AutoPilot, never put in your set', function()
    ap('best war')
    wait_till_done()
    local best = fit.state().best
    local compared, get = 0, 0
    for _, r in ipairs(best.jobs[1].rows) do
        if r.ideal then
            compared = compared + 1
            check(r.ideal.percent > 0 and r.ideal.percent <= 100, r.label .. ' is at ' .. r.ideal.percent .. '%')
        end
        for _, x in ipairs(r.get or {}) do
            get = get + 1
            check(x.gain >= 2, x.name .. ' adds next to nothing')
        end
        for _, g in ipairs(r.gear) do check(g.bag ~= 'goal', g.name .. ' is not yours') end
    end
    check(compared > 5 and get > 5, compared .. ' sets compared, ' .. get .. ' pieces to get')
    check(#best.upgrades > 0, 'no list')
    for i = 2, #best.upgrades do check(best.upgrades[i - 1].total >= best.upgrades[i].total, 'not in order') end
    local text = read_file(exports .. 'Tester_WAR_upgrades.txt')
    check(text:find('WAR: your sets are at', 1, true) and text:find(best.upgrades[1].name, 1, true), text:sub(1, 600))
end)

test('a reward you can have only one of: the others are a swap, and never two in a set', function()
    put('wardrobe2', 3, "Lehko's Ring")
    ap('best war')
    wait_till_done()
    local swaps = 0
    for _, p in ipairs(fit.state().best.upgrades) do
        if p.name == "Cornelia's Ring" or p.name == "Ephramad's Ring" then swaps = swaps + 1 same(p.swap, "Lehko's Ring", p.name) end
    end
    check(swaps > 0, 'no swap')
    for _, r in ipairs(fit.state().best.jobs[1].rows) do
        for _, g in ipairs(r.ideal and r.ideal.gear or {}) do check(g.name ~= "Cornelia's Ring" and g.name ~= "Ephramad's Ring", g.name .. ' in the best there is for you, in ' .. r.label) end
    end
    game.items.wardrobe2[3] = nil
end)

test('Regain counts in an idle set at the damage taken cap: the medal for a citizen of Bastok, and the choker for others', function()
    for at, name in ipairs({'Rep. Plat. Medal', 'Bathy Choker +1', 'Murky Ring'}) do put('wardrobe3', at, name) end
    local function idle_neck(nation)
        game.player.nation = nation
        ap('best war')
        wait_till_done()
        for _, r in ipairs(fit.state().best.jobs[1].rows) do
            if r.label == 'Idle' then for _, g in ipairs(r.gear) do if g.slot == 'neck' then return g.name end end end
        end
    end
    local bastok, sandoria = idle_neck(1), idle_neck(0)
    game.items.wardrobe3 = {}
    same(bastok, 'Rep. Plat. Medal', 'a citizen of Bastok')
    same(sandoria, 'Bathy Choker +1', "a citizen of San d'Oria")
end)

test('a shared cap: physical damage taken is worth nothing once damage taken is at 50%', function()
    ap('best pld')
    wait_till_done()
    for _, r in ipairs(fit.state().best.jobs[1].rows) do check(r.total and #r.gear > 0, 'an empty set: ' .. r.label) end
end)

test('a cap that depends on the job: Treasure Hunter stops at 4 on a Warrior, so the set wears no more', function()
    local th = {['Volte Cap'] = 1, ['Volte Jupon'] = 2, ['Volte Hose'] = 1, ['Volte Boots'] = 1, ['Chaac Belt'] = 1} -- 6 in all
    local at = 0
    for name in pairs(th) do at = at + 1 put('wardrobe3', at, name) end
    ap('best war')
    wait_till_done()
    game.items.wardrobe3 = {}
    local row
    for _, r in ipairs(fit.state().best.jobs[1].rows) do if r.label == 'Treasure Hunter' then row = row or r end end
    check(row, 'no Treasure Hunter set')
    local sum = 0
    for _, g in ipairs(row.gear) do sum = sum + (th[g.name] or 0) end
    same(sum, 4, 'Treasure Hunter in the set')
end)

test('a Summoner gets a Blood Pact delay set, for sets.Precast.BP, also when the job file has none', function()
    put('wardrobe3', 1, 'Glyphic Bracers +3') put('wardrobe3', 2, 'Epitaph') -- delay -8, delay II -5
    for i, name in ipairs({'Con. Doublet +3', 'Glyphic Horn +3', "Beckoner's Horn +2", 'Glyphic Doublet +2', 'Volte Cap', 'Volte Jupon', 'Volte Hose', 'Volte Boots',
        'Chaac Belt', 'Hoxne Ring', 'Gorney Ring'}) do put('wardrobe3', i + 2, name) end -- enough for a Summoner to make sets with
    ap('best smn')
    wait_till_done()
    game.items.wardrobe3 = {}
    local row
    for _, r in ipairs(fit.state().best.jobs[1].rows) do if r.label == 'Blood Pact delay' then row = row or r end end
    check(row, 'no Blood Pact delay set: ' .. tostring(fit.state().best.jobs[1].problem))
    local has = {}
    for _, g in ipairs(row.gear) do has[g.name] = true end
    check(has['Glyphic Bracers +3'] and has['Epitaph'], 'the delay gear')
    local path = row.sets[1] and table.concat(row.sets[1].path, '.')
    same(path, 'Precast.BP', 'the set it is for')
end)

test('nothing is worn, typed or sent meanwhile', function()
    ap('gearswap off')
    play(5)
    clear()
    ap('fit war')
    wait_till_done()
    same(#typed + #sent, 0, 'commands')
    for _, p in ipairs(packets_sent) do check(p.id ~= 0x050 and p.id ~= 0x051, 'it changed your gear') end
end)

test('every job file can be checked, and what no set has is listed', function()
    ap('fit')
    wait_till_done(600)
    local state = fit.state()
    same(state.problem, nil, 'problem')
    same(#state.report.jobs, 22, 'jobs')
    for _, j in ipairs(state.report.jobs) do check(not j.problem or j.problem:find('too little gear'), j.job .. ': ' .. tostring(j.problem)) end
    local cap
    for _, x in ipairs(state.report.spare) do
        if x.name == 'Bronze Cap' then cap = x end
        check(x.name ~= 'Nyame Mail', 'Nyame Mail is in many sets')
    end
    check(cap and cap.where == 'Wardrobe 2', 'the Bronze Cap is not listed')
end)

test('the page asks the same', function()
    same(browse('POST', '/fit', 'war'), 200, 'start')
    wait_till_done()
    local status, text = browse('GET', '/fit')
    same(status, 200, 'status')
    same(json.decode(text).report.jobs[1].job, 'WAR', 'job')
    same(browse('POST', '/fit', 'all'), 200, 'start with every job')
    wait_till_done(600)
    same(#fit.state().report.jobs, 22, 'jobs')
    ap('fit xyz')
    check(said('There is no job file for XYZ'), 'a job that is not there')
end)

test('the export has the stats, and the price of what you can sell', function()
    game.server = 28
    put('wardrobe2', 3, 'Brutal Earring')
    put('wardrobe2', 4, 'Emperor Hairpin')
    local pin = id_of('items', 'Emperor Hairpin')
    ffxiah = function(path)
        if not path:find('/item/' .. pin .. '/') then return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [];</script>' end
        return 'HTTP/1.1 200 OK\r\n\r\n<script>Item.sales = [{"price":5000},{"price":5000}];</script><span class=\'sales-rate\'>0.5</span>'
    end
    ap('export gear')
    check(said('Saved %d+ pieces of gear'), 'it is not saved at once')
    check(said('Reading %d+ prices'), 'it does not read prices')
    play(90)
    check(said('Added the prices'), 'the prices are not added')
    check((fit.state().exported or ''):find('Added the prices'), 'the Gear page does not hear how it went')
    local data = assert(json.decode(read_file(exports .. 'Tester_gear.json')))
    same(data.nation, 0, 'your nation, for what only its citizens get')
    local by_name = {}
    for _, x in ipairs(data.gear) do by_name[x.name] = x end
    same(by_name['Brutal Earring'].stats.da, 5, 'Double Attack the text gives no number for')
    same(by_name['Brutal Earring'].price, nil, 'a price for what you cannot sell')
    same(by_name['Emperor Hairpin'].price, 5000, 'price')
    same(by_name['Boii Calligae +3'].bag, 'Safe', 'bag')
    check(by_name['Nyame Mail'].stats.def > 100 and #by_name['Nyame Mail'].jobs > 10, 'Nyame Mail')
end)

local writer = require('lib/setwriter')
local jobs = windower.addon_path .. 'gearswap/data/'
local backups = windower.addon_path .. 'backup/gearswap/'
local function backups_of(job)
    local out = {}
    for _, f in ipairs(windower.dir_exists(backups) and windower.get_dir(backups) or {}) do if f:sub(1, #job + 1) == job .. ' ' then out[#out + 1] = f end end
    return out
end
local function put_file(path, text) local f = assert(io.open(path, 'wb')) f:write(text) f:close() end

test('stats that only count sometimes are not mistaken for the plain ones', function()
    put('wardrobe2', 3, 'Raetic Bangles +1')
    put('wardrobe2', 4, 'Gavialis Helm')
    ap('export gear')
    play(90)
    local stats = {}
    for _, x in ipairs(json.decode(read_file(exports .. 'Tester_gear.json')).gear) do stats[x.name] = x.stats end
    same(stats['Raetic Bangles +1'].acc, 55, 'accuracy, without that for ranged attacks and magic')
    same(stats['Raetic Bangles +1'].racc, 55, 'ranged accuracy')
    same(stats['Gavialis Helm'].wsd, nil, 'weapon skill damage that depends on the day')
    game.items.wardrobe2[3], game.items.wardrobe2[4] = nil, nil
end)

test('export all: every piece from every bag and storage slip, and nothing that is not gear', function()
    local bags = {'inventory', 'safe', 'storage', 'locker', 'satchel', 'sack', 'case', 'safe2', 'wardrobe', 'wardrobe2', 'wardrobe3', 'wardrobe4', 'wardrobe5', 'wardrobe6', 'wardrobe7', 'wardrobe8'}
    for _, bag in ipairs(bags) do put(bag, 70, 'Bronze Cap') end
    put('inventory', 71, 'Fire Crystal')
    put('inventory', 72, 'Insect Ball')
    local slips = require('slips')
    local slip = slips.storages[4]
    game.items.sack[71] = {id = slip, count = 1, status = 0, slot = 71, bazaar = 0, extdata = string.char(5) .. ('\0'):rep(23)}
    ap('export all')
    play(90)
    local found, on_slip = {}, {}
    for _, x in ipairs(json.decode(read_file(exports .. 'Tester_gear.json')).gear) do
        if x.name == 'Bronze Cap' then found[x.bag:lower():gsub(' ', '')] = true end
        if x.bag:find('^Storage Slip') then on_slip[x.id] = true end
        check(x.name ~= 'Fire Crystal' and x.name ~= 'Insect Ball', 'a crystal or bait')
    end
    for _, bag in ipairs(bags) do check(found[bag], 'nothing from ' .. bag) end
    check(on_slip[slips.items[slip][1]] and on_slip[slips.items[slip][3]] and not on_slip[slips.items[slip][2]], 'what is on the slip')
    check(said('2 on storage slips'), 'it does not say how many')
    for _, bag in ipairs(bags) do game.items[bag][70] = nil end
    game.items.inventory[71], game.items.inventory[72], game.items.sack[71] = nil, nil, nil
end)

test('gear that is put away and would help is listed, but not slower movement gear', function()
    put('wardrobe2', 60, 'Shneddick Ring')
    put('safe2', 60, "Hermes' Sandals")
    put('safe2', 61, "Pummeler's Mask +3")
    local report
    check(not fit.start('WAR', function(r) report = r end, error, true))
    wait_till_done()
    check(report and report.take_out, 'no list')
    local found = {}
    for _, p in ipairs(report.take_out) do found[p.name] = p.where end
    for _, r in ipairs(report.jobs[1].rows) do if r.label == 'Movement' then same(#r.fetch, 0, 'movement speed is added up') end end
    for _, r in ipairs(report.jobs[1].rows) do for _, x in ipairs(r.fetch) do same(found[x.name], x.where, x.name) end end
    check(#report.take_out > 0, 'nothing')
    check(fit.what_to_get(report):find('=== Put away, and worth moving', 1, true), 'not in the file')
    game.items.wardrobe2[60], game.items.safe2[60], game.items.safe2[61] = nil, nil, nil
end)

test('an idle set reaches the damage taken cap with the Shneddick Ring on, as that is what you stand in', function()
    for at, name in ipairs({'Shneddick Ring', 'Murky Ring', 'Alabaster Earring'}) do put('wardrobe3', at, name) end -- and the Defending Ring from above
    local function best()
        local report
        check(not fit.start('WAR', function(r) report = r end, error, true))
        wait_till_done()
        local out = {}
        for _, r in ipairs(report.jobs[1].rows) do
            for _, s in ipairs(r.sets) do
                if s.name == 'Idle' or s.name == 'Idle.Resting' then
                    out[s.name] = {pdt = r.pdt, was = s.was_pdt, row = r}
                    for _, g in ipairs(r.gear) do out[s.name][g.slot] = g.name end
                end
            end
        end
        return out
    end
    put('safe2', 62, 'Stikini Ring +1')
    local with = best()
    game.items.safe2[62] = nil
    put('wardrobe3', 1, 'Bronze Cap')
    local without = best()
    game.items.wardrobe3 = {}
    local own = with.Idle.right_ring -- goes on when you rest or cast
    check(own and own ~= 'Shneddick Ring' and own ~= with.Idle.left_ring, 'the ring under it: ' .. tostring(own))
    for _, what in ipairs({'fetch', 'get'}) do
        for _, x in ipairs(with.Idle.row[what] or {}) do check(x.slot ~= 'right_ring', x.name .. ' would never be on: ' .. what) end
    end
    for _, x in ipairs(with.Idle.row.ideal and with.Idle.row.ideal.gear or {}) do check(x.slot ~= 'right_ring', x.name .. ' in the best there is') end
    same(with.Idle.pdt, 50, 'damage taken with the ring on')
    check(with['Idle.Resting'].right_ring, 'no second ring while you rest')
    check(without.Idle.right_ring, 'no second ring without the Shneddick Ring')
end)

test('a piece an idle set waits for does not go on when the cap is lost by it with the Shneddick Ring on', function()
    local bag = game.items.wardrobe4
    game.items.wardrobe4 = {}
    for at, name in ipairs({'Shneddick Ring', 'Murky Ring', 'Defending Ring', 'Alabaster Earring', 'Odnowa Earring +1', 'Crepuscular Pebble', 'Null Masque', "Gleti's Cuirass",
        'Nyame Gauntlets', "Gleti's Breeches", 'Nyame Sollerets', 'Null Belt', 'Solemnity Cape', 'Loricate Torque +1', 'Stikini Ring +1'}) do put('wardrobe4', at, name) end
    game.player.jobs.BLU = 99
    local report
    check(not fit.start('BLU', function(r) report = r end, error, true))
    wait_till_done()
    game.items.wardrobe4 = bag
    local found
    for _, r in ipairs(report.jobs[1].rows) do
        for _, s in ipairs(r.sets) do if s.name == 'Idle' then found = true check(s.was_mdt >= 50, 'magic damage taken is only -' .. tostring(s.was_mdt) .. '%') end end
    end
    check(found, 'no Idle set')
end)

test('running gear is one piece, and leaves the damage taken of the idle set alone', function()
    put('wardrobe2', 60, 'Shneddick Ring')
    put('wardrobe2', 61, "Hermes' Sandals")
    put('wardrobe2', 62, 'Murky Ring')
    local report
    check(not fit.start('WAR', function(r) report = r end, error, true))
    wait_till_done()
    local idle, move
    for _, r in ipairs(report.jobs[1].rows) do if r.label == 'Idle' then idle = r elseif r.label == 'Movement' then move = r end end
    check(idle and move, 'no Idle or Movement set')
    same(#move.gear, 1, 'pieces')
    same(move.gear[1].name, 'Shneddick Ring')
    local rings = {}
    for _, g in ipairs(idle.gear) do if g.slot:find('ring') then rings[g.slot] = g.name end end
    check(rings[move.gear[1].slot] ~= 'Murky Ring', 'it takes the place of the Murky Ring')
    put('wardrobe2', 63, 'Geo. Sandals +4') -- the GEO file runs in these and the ring
    game.player.jobs.GEO = 99
    for i, name in ipairs({"Nicander's Necklace", "Gishdubar Sash", "Eshmun's Ring", "Purity Ring", "Azimuth Hood +2", "Bagua Tunic", "Geomancy Mitaines", "Miasmic Pants", "Azimuth Gaiters +2", "Loricate Torque +1", "Luminary Sash", "Calamitous Earring", "Azimuth Earring +1", "Defending Ring", "Solemnity Cape", "Null Masque", "Azimuth Coat +2", "Nyame Gauntlets", "Nyame Flanchard", "Bathy Choker +1", "Null Belt", "Alabaster Earring"}) do put('wardrobe3', i, name) end
    check(not fit.start('GEO', function(r) report = r end, error, true))
    wait_till_done()
    local told
    for _, r in ipairs(report.jobs[1].rows) do if r.label == 'Movement' then for _, x in ipairs(r.look) do told = told or x.name == 'Geo. Sandals +4' and x.why:find('only the fastest') end end end
    check(told, 'it does not say that the sandals do nothing: ' .. tostring(report.jobs[1].problem))
    game.items.wardrobe2[63] = nil
    for i = 1, 22 do game.items.wardrobe3[i] = nil end
    game.items.wardrobe2[60], game.items.wardrobe2[61], game.items.wardrobe2[62] = nil, nil, nil
end)

test('best use puts the sets in the job file, and keeps the old file first', function()
    local old, other = read_file(jobs .. 'WAR.lua'), read_file(jobs .. 'WHM.lua')
    ap('best use war')
    wait_till_done(600)
    check(said('Changed %d+ sets in 1 job file%.'), 'it does not say what it changed')
    local new = read_file(jobs .. 'WAR.lua')
    check(new ~= old, 'the file is the same')
    check(loadstring(new), 'the new file does not load')
    same(read_file(jobs .. 'WHM.lua'), other, 'the file of another job')
    same(#backups_of('WAR'), 1, 'one copy, however many rounds it takes')
    same(read_file(backups .. backups_of('WAR')[1]), old, 'the copy is the old file')
    ap('best war')
    wait_till_done()
    same(fit.state().best.jobs[1].problem, nil, 'the new file can be read')

    ap('best undo war')
    same(read_file(jobs .. 'WAR.lua'), old, 'undone')
    same(#backups_of('WAR'), 2, 'the file from before the undo is kept too')
    ap('best undo war')
    check(said('there is no older version'), 'nothing older')
    same(read_file(jobs .. 'WAR.lua'), old, 'and nothing changes')
end)

test('best use and undo from the page, and a job that is not there', function()
    local old = read_file(jobs .. 'WAR.lua')
    same(fit.use('war', function() end), nil, 'use')
    check(fit.undo('war', function() end):find('still checking'), 'undo while it is busy')
    wait_till_done(600)
    same(browse('POST', '/fit', 'undo war'), 200, 'undo')
    same(browse('POST', '/fit', 'use war'), 200, 'use from the page')
    wait_till_done(600)
    check(read_file(jobs .. 'WAR.lua') ~= old, 'the page changed nothing')
    check(json.decode(select(2, browse('GET', '/fit'))).used.text:find('Changed %d+ sets'), 'the page is not told')
    same(browse('POST', '/fit', 'undo war'), 200, 'undo')
    same(read_file(jobs .. 'WAR.lua'), old, 'undone')
    same(browse('POST', '/fit', 'use xyz'), 400, 'no such job')
    same(browse('POST', '/fit', 'use nothing'), 400, 'not every job by accident')
    same(browse('POST', '/fit', 'undo xyz'), 400, 'no such job to undo')
    ap('best use')
    check(said('Say which job'), 'it wants a job')
    same(read_file(jobs .. 'WAR.lua'), old, 'still the same')
end)

test('no copy, no change: a file is left alone when it cannot be saved first, or would not load', function()
    local path = jobs .. 'Trial.lua'
    local gear = {}
    for _, slot in ipairs({'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist', 'back'}) do gear[#gear + 1] = {slot = slot, name = 'New ' .. slot, stats = 'STR+1'} end
    local raw = {main = 'Chango'}
    for _, g in ipairs(gear) do raw[g.slot] = 'Old ' .. g.slot end
    local rows = {{label = 'WS', total = 'STR+8', gear = gear, sets = {{name = 'WS', path = {'WS'}, raw = raw, gain = 5}}}}
    local text = '-- sets.WS = {}\r\nfunction get_sets()\r\n\tsets.WS = { main = "Chango", head = "Old, } head", --[[ } ]] body = "Old body" }\r\n\tother = 1\r\nend\r\n'
    put_file(path, text)
    local open = io.open
    io.open = function(p, mode) if mode == 'wb' and p:find('backup') then return nil end return open(p, mode) end
    local names, why = writer.use(path, rows, {})
    io.open = open
    check(not names and why:find('could not save your old file'), 'it goes on without a copy')
    same(read_file(path), text, 'the file')

    put_file(path, text .. 'this is no Lua\r\n')
    names, why = writer.use(path, rows, {})
    check(not names and why:find('would not work'), 'it writes a file that does not load')
    same(#backups_of('Trial'), 0, 'copies')

    put_file(path, text)
    names = assert(writer.use(path, rows, {}))
    same(#names, 1, 'sets')
    local new = read_file(path)
    check(new:find('main = "Chango"', 1, true) and new:find('head = "New head"', 1, true) and new:find('other = 1', 1, true), 'the wrong text: ' .. new)
    check(new:find('goals = { head = "Old head"', 1, true), 'gear you do not have yet is no longer a goal')
    check(not new:gsub('\r\n', ''):find('\n'), 'line ends are mixed')
    same(read_file(backups .. backups_of('Trial')[1]), text, 'the copy')
    os.remove(path)
end)

test('a search stops when you switch off the part that changes your gear', function()
    local before = fit.state().best
    fit.best('war', function() end)
    check(fit.state().busy, 'it does not search')
    ap('use gear off')
    play(3)
    same(fit.state().busy, nil, 'it goes on')
    check(fit.state().best == before, 'it went on and has a new answer')
    same(browse('POST', '/fit', 'best war'), 400, 'the page while it is off')
    ap('fit war')
    same(fit.state().busy, nil, 'and the command')
    ap('use everything')
end)
