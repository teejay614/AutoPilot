-- The browser page: every address it uses, what it may change, and who may not.
start_addon()
become('WAR', 'SAM')
play(2)
local json = require('lib/json')
local function ask(method, path, body)
    local code, text = browse(method, path, body)
    if code ~= 200 then error(('%s %s answered %s: %s'):format(method, path, tostring(code), tostring(text)), 2) end
    return text
end

test('the page and its files are there', function()
    check(ask('GET', '/'):find('<html'), 'no page')
    check(#ask('GET', '/data.js') > 1000, 'no data.js')
    check(#ask('GET', '/examples.js') > 100, 'no examples.js')
end)

test('every address the page uses exists', function()
    local page, n = read_file(windower.addon_path .. 'docs/index.html'), 0
    for path in page:gmatch("fetch%('([%l-]+)'") do
        n = n + 1
        if path ~= 'items' then ask('GET', '/' .. path) end
    end
    for path in page:gmatch("post%('([%l-]+)'") do
        n = n + 1
        check(browse('POST', '/' .. path, 'nonsense') ~= 404, 'the page uses ' .. path .. ', which the addon does not know')
    end
    check(n >= 12, 'only found ' .. n .. ' addresses in the page')
end)

test('other websites get nothing', function()
    same(browse('GET', '/state', '', {Origin = 'https://example.com'}), 403, 'from another website')
    same(browse('GET', '/state', '', {Host = 'example.com'}), 403, 'under another name')
    same(browse('POST', '/auto', 'on', {Origin = 'https://example.com'}), 403, 'a button from another website')
    same(browse('POST', '/auto', 'on', {Origin = false}), 403, 'a button from nowhere')
    same(said('Auto ON'), nil, 'in chat')
    same(browse('GET', '/../AutoPilot.lua'), 404, 'a file outside docs')
    same(browse('POST', '/profile', ('x'):rep(200000)), 413, 'far too much')
end)

test('Auto, boxes and tools have working switches', function()
    ask('POST', '/auto', 'on')
    check(said('Auto ON'), 'Auto is not on')
    ask('POST', '/auto', 'off')
    ask('POST', '/overlay', 'small')
    same(browse('POST', '/overlay', 'huge'), 400, 'a box that is not there')
    ask('POST', '/show', 'dupefind on')
    play(1)
    same(require('lib/displays').find('dupefind').on, true, 'dupefind')
    same(browse('POST', '/show', 'nothing on'), 400, 'a tool that is not there')
end)

test('a profile goes out, changes and comes back', function()
    local p = json.decode(ask('GET', '/profile'))
    same(p.job, 'WAR', 'job')
    p.ws.tp = 1234
    ask('POST', '/profile', json.encode(p))
    same(json.decode(ask('GET', '/profile')).ws.tp, 1234, 'TP')
    check(not ask('GET', '/profile'):find('Tester'), 'your name is in your profile')
end)

test("a bad profile changes nothing, and can't bring code or unknown names", function()
    local before = ask('GET', '/profile')
    same(browse('POST', '/profile', 'os.exit()'), 400, 'code')
    same(browse('POST', '/profile', '{"app": "Other"}'), 400, "another program's file")
    local p = json.decode(before)
    p.job = 'WHM'
    same(browse('POST', '/profile', json.encode(p)), 400, 'for another job')
    same(json.decode(ask('GET', '/profile')).ws.tp, 1234, 'TP')
    p.job = 'WAR'
    p.abilities[1].name = 'x"; os.exit()'
    p.ws.tp = 1e9
    check(ask('POST', '/profile', json.encode(p)):find('not in this game'), 'it does not say what it skipped')
    same(json.decode(ask('GET', '/profile')).ws.tp, 3000, 'TP')
end)

test('a profile that goes out and comes back keeps every setting', function()
    local function flat(v, at, out)
        if type(v) == 'table' then for k, x in pairs(v) do flat(x, at .. '.' .. tostring(k), out) end else out[at] = tostring(v) end
        return out
    end
    for _, jobs in ipairs({{'WAR', 'SAM'}, {'WHM', 'SCH'}, {'BRD', 'DNC'}, {'COR', 'NIN'}, {'GEO', 'RDM'}, {'RUN', 'BLU'}}) do
        become(jobs[1], jobs[2])
        play(1)
        local before = ask('GET', '/profile')
        ask('POST', '/profile', before)
        local a, b = flat(json.decode(before), '', {}), flat(json.decode(ask('GET', '/profile')), '', {})
        for k, x in pairs(a) do same(b[k], x, jobs[1] .. k) end
        for k, x in pairs(b) do same(a[k], x, jobs[1] .. k) end
    end
    become('WAR', 'SAM')
    play(1)
end)

test('Selling: the list, your bag, searching, and changing it', function()
    carry(1, 'Bat Wing', 12)
    carry(2, 'Fire Crystal', 4)
    carry(3, 'Bat Fang', 3, 5) -- in your bazaar
    local s = json.decode(ask('GET', '/lists')).sell
    same(s.on and s.auto, true, 'selling')
    same(#s.list, 2, 'on the list')
    same(s.list[1].name, 'Bat Fang', 'first on the list')
    same(#s.bag, 2, 'in your bag')
    same(s.bag[1].count, 12, 'bat wings')
    local crystal = id_of('items', 'Fire Crystal')
    ask('POST', '/sell', json.encode({add = crystal}))
    same(#json.decode(ask('GET', '/lists')).sell.list, 3, 'after adding one')
    check(read_file(windower.addon_path .. 'data/sellnpc/Tester.json'):find('Fire Crystal'), 'it was not saved')
    ask('POST', '/sell', json.encode({remove = crystal, auto = false}))
    s = json.decode(ask('GET', '/lists')).sell
    same(#s.list, 2, 'after removing it')
    same(s.auto, false, 'selling')
    same(json.decode(ask('POST', '/sell-find', 'fire cry'))[1].name, 'Fire Crystal', 'found first')
    same(#json.decode(ask('POST', '/sell-find', '')), 0, 'found without a word')
end)

test('Selling: no to what shops do not take, and to nonsense', function()
    for id, item in pairs(require('resources').items) do
        if type(item) == 'table' and item.flags and item.flags['No NPC Sale'] then
            same(browse('POST', '/sell', json.encode({add = id})), 400, item.en)
            break
        end
    end
    same(browse('POST', '/sell', json.encode({add = 999999})), 400, 'an item that is not there')
    same(browse('POST', '/sell', 'x'), 400, 'nonsense')
    same(#json.decode(ask('GET', '/lists')).sell.list, 2, 'on the list')
end)

test('Party invites: lists, names and modes', function()
    local j = json.decode(ask('GET', '/lists')).join
    same(j.mode, 'whitelist', 'mode')
    same(j.whitelist[1], 'Goodfriend', 'who may invite you')
    ask('POST', '/join', json.encode({list = 'blacklist', add = 'badGUY'}))
    ask('POST', '/join', json.encode({mode = 'blacklist', decline = true}))
    j = json.decode(ask('GET', '/lists')).join
    same(j.blacklist[1], 'Badguy', 'the name')
    same(j.mode, 'blacklist', 'mode')
    same(j.decline, true, 'declining')
    ask('POST', '/join', json.encode({list = 'blacklist', remove = 'Badguy'}))
    same(#json.decode(ask('GET', '/lists')).join.blacklist, 0, 'after removing')
    same(browse('POST', '/join', json.encode({list = 'whitelist', add = 'x y'})), 400, 'not a name')
    same(browse('POST', '/join', json.encode({list = 'friends', add = 'Goodguy'})), 400, 'not a list')
    same(browse('POST', '/join', json.encode({mode = 'all'})), 400, 'not a mode')
end)

test('both pages know when their tool is off', function()
    ap('show sellnpc off')
    ap('show autojoin off')
    play(1)
    local all = json.decode(ask('GET', '/lists'))
    same(all.sell.on, false, 'selling')
    same(all.join.on, false, 'invites')
    same(browse('POST', '/sell', '{"auto": true}'), 400, 'changing it')
    same(browse('POST', '/join', '{"decline": true}'), 400, 'changing the other')
end)

test('the numbers of items for the Zone page', function()
    local found = ask('POST', '/items', 'Fire Crystal\nNo Such Thing')
    check(found:find(tostring(id_of('items', 'Fire Crystal'))), 'it found ' .. found)
    check(not found:find('No Such Thing'), 'it found ' .. found)
end)

test('JSON: what goes in comes out, and bad text is refused', function()
    local t = json.decode(json.encode({a = 'x"\\\n\t', b = {1, 2.5, -3}, c = true, d = json.list({})}))
    same(t.a, 'x"\\\n\t', 'text')
    same(t.b[2], 2.5, 'a number')
    same(json.encode(json.list({})), '[]', 'an empty list')
    for _, bad in ipairs({'', '{', '[1,', '{"a" 1}', '"x', 'nul', '[1] 2', '{a: 1}'}) do same(json.decode(bad), nil, bad) end
end)
