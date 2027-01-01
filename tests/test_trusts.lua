-- The trust presets, kept outside the job profiles: which trusts a preset picks, which jobs use it, and changing it in game and on the page.
start_addon()
become('WAR', 'SAM')
play(1)
local json = require('lib/json')
local presets = require('lib/trustpresets')
local roster = {} -- every trust, as the addon keeps them
for _, sp in pairs(require('resources').spells) do if type(sp) == 'table' and sp.type == 'Trust' then roster[sp.en] = sp end end
local function plain(name) return (name:lower():gsub('[^%w]', '')) end
local PARTY = {'Sylvie (UC)', 'Cornelia', 'Joachim', 'Ulmia', 'Valaineral', 'Koru-Moru', 'Kupipi'}

-- Who a list picks. learned: names. more: {players = how many others, out = trusts that are out, fails = {}}
local function plan(list, learned, more)
    more = more or {}
    local known, names, others = {}, {}, {}
    for _, n in ipairs(learned) do known[roster[n].id] = true end
    for _, n in ipairs(more.out or {}) do names[plain(roster[n].party_name)] = true end
    for i = 1, more.players or 0 do others[i], names['friend' .. i] = 'Friend' .. i, true end
    return table.concat(presets.pick(list, known, {names = names, others = others}, more.fails or {}), ', ')
end
local function news(name) return select(2, browse('GET', '/state')):match('\n' .. name .. '\t?([^\n]*)') end
local function profile() return json.decode(select(2, browse('GET', '/profile'))) end
local function page() return json.decode(select(2, browse('GET', '/trusts'))) end
local function called() -- who it calls first, with whatever went before over and forgotten
    ap('off')
    play(9)
    ap('reload')
    clear()
    ap('on')
    return wait_for('^/ma', 6)
end
local function begin(main, sub, learned) -- everything as it is for somebody who never touched it
    become(main or 'WAR', sub or 'SAM')
    for i = 1, 5 do game.party['p' .. i] = nil end
    knows(learned or PARTY)
    play(1)
    clear()
end

test('every trust it can pick for a role is in the game, and has that job on the page', function()
    local listed = read_file(windower.addon_path .. 'docs/data.js'):match('const TRUST_JOBS = (%b{})')
    for _, r in ipairs(presets.ROLES) do
        check(#r.trusts > 0, r.key .. ' has nobody')
        for _, n in ipairs(r.trusts) do
            check(roster[n], n .. ' is not a trust')
            local job, does = listed:match('"' .. n:gsub('%p', '%%%0') .. '": %["(%u+)/%u+", "([^"]+)"%]')
            check(r.key == 'tank' and does == 'tank' or r.key == 'whm' and does == 'healer' or r.key:upper() == job, n .. ' is no ' .. r.key)
        end
    end
end)

test('roles are filled in order, one trust for each', function()
    same(plan({'geo', 'brd', 'tank', 'rdm', 'whm'}, PARTY), 'Sylvie (UC), Joachim, Valaineral, Koru-Moru, Kupipi', 'one of each')
    same(plan(presets.START, PARTY), 'Sylvie (UC), Cornelia, Joachim, Ulmia, Valaineral', 'what it starts with')
    same(plan({'whm', 'geo'}, PARTY), 'Kupipi, Sylvie (UC)', 'another order')
end)

test('trusts you have not learned are skipped, and the next in the list moves up', function()
    same(plan(presets.START, {'Cornelia', 'Ulmia', 'Koru-Moru', 'Kupipi'}), 'Cornelia, Ulmia, Koru-Moru, Kupipi', 'with some missing')
    same(plan({'Joachim', 'Kupipi'}, {'Kupipi'}), 'Kupipi', 'by name')
    same(plan(presets.START, {}), '', 'with none')
end)

test('other players leave fewer places', function()
    same(plan(presets.START, PARTY, {players = 1}), 'Sylvie (UC), Cornelia, Joachim, Ulmia', 'with one')
    same(plan(presets.START, PARTY, {players = 3}), 'Sylvie (UC), Cornelia', 'with three')
    same(plan(presets.START, PARTY, {players = 5}), '', 'with five')
end)

test('a trust you name is kept for its own place, and never picked twice', function()
    same(plan({'brd', 'Joachim'}, PARTY), 'Ulmia, Joachim', 'a role before the name')
    same(plan({'rdm', 'rdm'}, {'Arciela', 'Arciela II', 'Koru-Moru'}), 'Koru-Moru, Arciela II', 'two versions of one')
    same(plan({'Arciela', 'Arciela II'}, {'Arciela', 'Arciela II'}), 'Arciela', 'both by name')
end)

test('one that is out already fills its role, also when it is not the first choice', function()
    same(plan({'tank', 'whm'}, {'Valaineral', 'Curilla', 'Kupipi'}, {out = {'Curilla'}}), 'Curilla, Kupipi', 'a tank you called yourself')
    same(plan({'geo'}, PARTY, {out = {'Cornelia'}, players = 0}), 'Cornelia', 'a geomancer')
    -- The party list can miss for a moment that a new trust is one. That is not another player.
    local known = {[roster.Curilla.id] = true, [roster.Kupipi.id] = true}
    same(#presets.pick({'tank', 'whm'}, known, {names = {curilla = true}, others = {'Curilla', 'A', 'B', 'C'}}, {}), 2, 'places')
end)

test('one the game keeps refusing makes way for the next of its role', function()
    same(plan({'geo'}, PARTY, {fails = {['Sylvie (UC)'] = 3}}), 'Cornelia', 'after three times')
    same(plan({'geo'}, PARTY, {fails = {['Sylvie (UC)'] = 3, Cornelia = 3}}), 'Sylvie (UC)', 'when all are refused')
end)

test('it is off until you switch it on, and then jobs without a list use it', function()
    begin()
    same(called(), nil, 'called before it is switched on')
    ap('trust preset on')
    same(called(), '/ma "Sylvie (UC)" <me>', 'the first')
    add_friend('p1', 0x200101, 'Sylvie').mob.is_npc = true
    same(called(), '/ma "Cornelia" <me>', 'the second')
    begin('WHM', 'SCH')
    same(called(), '/ma "Sylvie (UC)" <me>', 'on another job')
    check(news('trustnote'):find('Calling') or news('trustnote'):find('Waiting'), 'the page does not say what it does')
    same(#profile().trusts.list, 0, 'it went into the profile')
end)

test('a job with its own list keeps it', function()
    begin('RDM', 'NIN')
    ap('trust add Kupipi')
    ap('trust on')
    same(called(), '/ma "Kupipi" <me>', 'called')
    same(table.concat(profile().trusts.list, ','), 'Kupipi', 'its list')
    ap('trust off')
    same(called(), nil, 'called with its list off')
    -- A list from before there were presets
    local p = profile()
    p.trusts = {on = true, list = json.list({'Ulmia'})}
    same(browse('POST', '/profile', json.encode(p)), 200, 'saved')
    same(called(), '/ma "Ulmia" <me>', 'an older list')
end)

test('a job with a list can use the preset, and go back without losing it', function()
    begin('RDM', 'NIN')
    ap('trust use preset')
    same(called(), '/ma "Sylvie (UC)" <me>', 'with the preset')
    same(profile().trusts.list[1], 'Ulmia', 'its list is still there')
    same(news('trustfrom'), 'preset\t1\tMain\t1', 'what the page is told')
    ap('reload')
    same(profile().trusts.from, 'preset', 'after a reload')
    ap('trust use own')
    same(called(), '/ma "Ulmia" <me>', 'its own again')
    same(news('trustfrom'), 'own\t1\tMain\t1', 'what the page is told')
end)

test('trust off stops the preset on this job only', function()
    begin('BLM', 'SCH')
    check(called(), 'nothing called at first')
    ap('trust off')
    same(called(), nil, 'called after trust off')
    begin('THF', 'WAR')
    check(called(), 'another job stopped too')
    begin('BLM', 'SCH')
    same(called(), nil, 'called when you come back to the job')
    ap('trust clear')
    same(called(), nil, 'called after emptying a list that is off')
    ap('trust on')
    check(called(), 'nothing after trust on')
end)

test('adding a trust gives the job its own list, and emptying it goes back to the preset', function()
    begin('BST', 'DNC')
    ap('trust add Ulmia')
    ap('trust on')
    same(called(), '/ma "Ulmia" <me>', 'its own')
    ap('trust clear')
    check(said('preset'), 'it does not say the preset is used now')
    same(called(), '/ma "Sylvie (UC)" <me>', 'the preset')
end)

test('the preset can be changed in game, by role or by name', function()
    begin()
    ap('trust preset set geos > brds tank > rdm > whm')
    same(table.concat(page().sets[1].list, ','), 'geo,geo,brd,brd,tank,rdm,whm', 'as you would write it')
    ap('trust preset set tank, sylvie, Koru-Moru')
    same(table.concat(page().sets[1].list, ','), 'tank,Sylvie (UC),Koru-Moru', 'with names')
    ap('trust preset add healer')
    ap('trust preset remove tank')
    same(table.concat(page().sets[1].list, ','), 'Sylvie (UC),Koru-Moru,whm', 'after adding and removing')
    clear()
    ap('trust preset set geo, nobody at all')
    check(said('nobody at all'), 'it does not say what it does not know')
    same(#page().sets[1].list, 3, 'steps after a mistake')
    ap('trust preset add Kupipi')
    ap('trust preset add Kupipi')
    same(#page().sets[1].list, 4, 'the same name twice')
    ap('trust preset set geo geo brd brd tank rdm whm')
    clear()
    ap('trust preset')
    check(said('Main') and said('Sylvie'), 'it does not show the preset and who it picks')
end)

test('several presets, with names, that stay after a reload', function()
    begin()
    ap('trust preset new Tanky')
    same(page().use, 'Tanky', 'in use')
    same(#page().sets[2].list, 7, 'it starts as a copy')
    ap('trust preset set tank whm')
    same(called(), '/ma "Valaineral" <me>', 'called')
    ap('reload')
    same(page().use, 'Tanky', 'after a reload')
    ap('trust preset main')
    same(page().use, 'Main', 'back to Main')
    ap('trust preset use tanky')
    ap('trust preset rename Safe')
    same(page().use, 'Safe', 'its new name')
    clear()
    ap('trust preset new safe')
    check(said('already'), 'the same name twice')
    ap('trust preset delete Safe')
    same(#page().sets, 1, 'left over')
    same(page().use, 'Main', 'in use after deleting')
    clear()
    ap('trust preset delete Main')
    same(#page().sets, 1, 'the last one was deleted')
end)

-- Who is called, in order, when each one that is called also comes out. players: how many others there are.
local function come(players)
    for i = 1, 5 do game.party['p' .. i] = nil end
    for i = 1, players do add_friend('p' .. i, 0x200100 + i, i == 1 and 'Goodfriend' or 'Otherfriend') end
    ap('off')
    play(9)
    ap('reload')
    clear()
    ap('on')
    local out = {}
    for i = players + 1, 5 do
        local line = wait_for('^/ma', 15)
        if not line then break end
        local name = line:match('"(.-)"')
        out[#out + 1] = name
        add_friend('p' .. i, 0x200020 + i, (name:gsub(' %(UC%)$', ''))).mob.is_npc = true
        clear()
    end
    return table.concat(out, ', ')
end

test('with other players, trusts with priority get the places, and you choose who is called first', function()
    begin(nil, nil, {'Monberaux', 'Sylvie (UC)', 'Cornelia', 'Joachim', 'Ulmia'})
    ap('trust clear')
    for _, n in ipairs({'Cornelia', 'Joachim', 'Ulmia', 'Monberaux', 'Sylvie (UC)'}) do ap('trust add ' .. n) end
    ap('trust use own')
    ap('trust on')
    ap('invite off')
    same(come(2), 'Cornelia, Joachim, Ulmia', 'without priorities')
    ap('trust priority monberaux, sylvie, cornelia, joachim, ulmia')
    same(come(2), 'Monberaux, Sylvie (UC), Cornelia', 'with priorities')
    ap('trust first cornelia')
    same(come(2), 'Cornelia, Monberaux, Sylvie (UC)', 'with Cornelia first')
    same(come(3), 'Monberaux, Sylvie (UC)', 'no place for Cornelia')
    same(come(0), 'Cornelia, Joachim, Ulmia, Monberaux, Sylvie (UC)', 'alone')
    add_friend('p1', 0x200101, 'Goodfriend')
    play(1)
    ap('invite role Goodfriend healer')
    clear()
    ap('trust priority')
    check(said('Monberaux > Sylvie'), 'it does not say who')
    same(browse('POST', '/tool', json.encode({key = 'trustorder', id = 'priority', value = {'Ulmia', 'Cornelia'}})), 200, 'from the page')
    same(table.concat(presets.priority(), ', '), 'Ulmia, Cornelia', 'what the page chose')
    local all = page()
    same(browse('POST', '/trusts', json.encode({on = all.on, use = all.use, sets = all.sets})), 200, 'a preset changed on the page')
    same(table.concat(presets.priority(), ', '), 'Ulmia, Cornelia', 'after changing a preset')
    ap('trust priority nobody at all')
    check(said('No trust called'), 'a name that is no trust')
    ap('trust priority none')
    ap('trust first none')
    same(presets.priority(), nil, 'after none')
    ap('trust off')
    ap('trust clear')
end)

test('a player who heals keeps the healer home, and one who sings takes the place of a bard', function()
    local roster_ids = {}
    for _, n in ipairs({'Monberaux', 'Sylvie (UC)', 'Cornelia', 'Joachim', 'Ulmia'}) do roster_ids[roster[n].id] = true end
    local first = {'Monberaux', 'Sylvie (UC)', 'Cornelia', 'Joachim', 'Ulmia'}
    local function who(covered)
        covered.first = first
        return table.concat(presets.compose(first, roster_ids, {names = {}, others = {}}, {}, covered), ', ')
    end
    same(who({players = 2, whm = 1, healed = true}), 'Sylvie (UC), Cornelia, Joachim', 'with a healer')
    same(who({players = 2, brd = 1}), 'Monberaux, Sylvie (UC), Cornelia', 'with a bard')
    same(who({players = 1, brd = 1}), 'Monberaux, Sylvie (UC), Cornelia, Joachim', 'with one bard only')
end)

test('trust preset save takes the trusts you have out', function()
    begin()
    add_friend('p1', 0x200101, 'Kupipi').mob.is_npc = true
    play(1)
    ap('trust preset save')
    same(table.concat(page().sets[1].list, ','), 'Kupipi', 'the preset')
    ap('trust preset set geo geo brd brd tank rdm whm')
end)

test('the page changes it, and nonsense is left out', function()
    begin()
    local state = page()
    same(state.on, true, 'on')
    same(state.roles[1].key, 'geo', 'the roles')
    same(browse('POST', '/trusts', json.encode({on = true, use = 'B', sets = {{name = 'A', list = {'geo'}}, {name = 'B', list = {'whm', 'Nobody', 5, 'Ulmia', 'Ulmia'}}, {name = 'b', list = {}}, {name = '../x', list = {}}}})), 200, 'answer')
    state = page()
    same(#state.sets, 2, 'presets')
    same(state.use, 'B', 'in use')
    same(table.concat(state.sets[2].list, ','), 'whm,Ulmia', 'its list')
    same(browse('POST', '/trusts', 'rubbish'), 400, 'rubbish')
    same(browse('POST', '/trusts', json.encode({on = false, use = 'x', sets = {}})), 400, 'no presets at all')
    same(#page().sets, 2, 'kept')
    check(news('features'):find('trustpresets'), 'the page is not told it can')
end)

test('switched off, nobody is called on any job', function()
    ap('trust preset off')
    begin('WHM', 'SCH')
    same(called(), nil, 'called')
    begin('SAM', 'WAR')
    ap('trust use preset')
    same(called(), nil, 'called on a job that asks for it')
end)
