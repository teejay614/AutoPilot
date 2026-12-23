-- //ap fit and //ap export gear: what you own against every job file.
start_addon()
local json = require('lib/json')
local fit = require('lib/gearfit')
local exports = windower.addon_path .. 'exports/'

local function put(bag, at, name) game.items[bag][at] = {id = id_of('items', name), count = 1, status = 0, slot = at, bazaar = 0} end
local function wait_till_done(seconds)
    local till = game.clock + (seconds or 120)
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

test('a shared cap: physical damage taken is worth nothing once damage taken is at 50%', function()
    ap('best pld')
    wait_till_done()
    for _, r in ipairs(fit.state().best.jobs[1].rows) do check(r.total and #r.gear > 0, 'an empty set: ' .. r.label) end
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
    check(said('Reading %d+ prices'), 'it does not read prices')
    play(90)
    check(said('Saved %d+ pieces of gear'), 'it is not saved')
    local data = assert(json.decode(read_file(exports .. 'Tester_gear.json')))
    local by_name = {}
    for _, x in ipairs(data.gear) do by_name[x.name] = x end
    same(by_name['Brutal Earring'].stats.da, 5, 'Double Attack the text gives no number for')
    same(by_name['Brutal Earring'].price, nil, 'a price for what you cannot sell')
    same(by_name['Emperor Hairpin'].price, 5000, 'price')
    same(by_name['Boii Calligae +3'].bag, 'Safe', 'bag')
    check(by_name['Nyame Mail'].stats.def > 100 and #by_name['Nyame Mail'].jobs > 10, 'Nyame Mail')
end)
