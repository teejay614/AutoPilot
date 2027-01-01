-- The Commands page of the editor: every example you can copy from it, and every other name it gives, has to work in the game.
-- tests/page.py checks that docs/commands.js is up to date. In a file of its own, as the examples change nearly every setting.
start_addon()
become('WAR', 'SAM')
play(1)
local json = require('lib/json')
local list = {} -- the commands on the page
for line in read_file(windower.addon_path .. 'docs/commands.js'):gmatch('[^\r\n]+') do
    local c = line:match('^    ({.*}),?$')
    if c then list[#list + 1] = json.decode(c) end
end

-- What a command writes: the profile, the settings and every other file, but not the logs.
local function saves(words)
    local wrote, open, config = {}, io.open, require('config')
    local save = config.save
    io.open = function(path, mode)
        local f = open(path, mode)
        if f and mode and mode:find('[wa]') and not path:find('log') then wrote[#wrote + 1] = path end
        return f
    end
    config.save = function(...) wrote[#wrote + 1] = 'settings' return save(...) end
    ap('use everything')
    play(1)
    for i = #wrote, 1, -1 do wrote[i] = nil end
    clear()
    ap(words)
    local answer = table.concat(chat, ' | ')
    play(1)
    io.open, config.save = open, save
    return #wrote > 0 and table.concat(wrote, ', '), answer
end

test('the label of each command is right: what only shows something changes nothing, and a setting is kept', function()
    local seen = {}
    for _, c in ipairs(list) do
        seen[c.kind] = (seen[c.kind] or 0) + 1
        if c.kind == 'shows' then
            for _, words in ipairs({c.name, c.example}) do
                local wrote = saves(words)
                check(not wrote, '//ap ' .. words .. ' only shows something, but it wrote ' .. tostring(wrote))
            end
        elseif c.kind == 'setting' then check(saves(c.example), '//ap ' .. c.example .. ' is a setting, but nothing was saved') end
    end
    for _, kind in ipairs({'switch', 'setting', 'action', 'shows'}) do check((seen[kind] or 0) > 5, kind .. ': ' .. tostring(seen[kind])) end
end)

test('a command that the page calls a switch changes over when you type only its name', function()
    local n = 0
    for _, c in ipairs(list) do
        local flips = false
        for _, w in ipairs(c.words) do if w.word == '[on|off]' and w.means:find('the other one', 1, true) then flips = true end end
        if c.kind == 'switch' and flips and c.forms[1]['do'] == c.name .. ' [on|off]' and c.name ~= 'fish' then -- fishing can't start here
            n = n + 1
            local _, off = saves(c.name .. ' off')
            local _, on = saves(c.name .. ' on')
            check(on ~= off, '//ap ' .. c.name .. ' on and off say the same: ' .. on)
            local _, other = saves(c.name)
            same(other, off, '//ap ' .. c.name .. ' after on')
        end
    end
    check(n > 40, 'only tried ' .. n)
end)

test('an old command on the page does the same as its //ap command', function()
    local displays, n = require('lib/displays'), 0
    local got
    local later = displays.command
    for _, c in ipairs(list) do
        local d = c.old and displays.find(c.name)
        for _, words in ipairs(d and c.old.works or {}) do
            n = n + 1
            ap('use everything')
            ap(c.name .. ' on')
            local real = displays.command
            displays.command = function(name, ...) got = displays.find(name:lower()).key .. ' ' .. tostring(displays.find(name:lower()).commands[name:lower()]) .. ' ' .. table.concat({...}, ' ') return true end
            got = nil
            command(words:sub(3))
            local old = got
            got = nil
            ap(c.example)
            displays.command = real
            check(old, words .. ' went nowhere')
            same(got, old, words)
        end
    end
    displays.command = later
    check(n > 25, 'only tried ' .. n)
end)

test('every example and every other name on the Commands page is a real command', function()
    local n = 0
    local function try(words)
        n = n + 1
        ap('use everything') -- a part that is off would hide that a command isn't there
        clear()
        ap(words)
        check(not said('Unknown command'), '//ap ' .. words .. ' is not a command')
        if #errors > 0 then error('//ap ' .. words .. '\n' .. errors[1]) end
    end
    for _, c in ipairs(list) do
        try(c.example)
        for _, name in ipairs(c.also) do try(name .. (c.example:match(' .*') or '')) end
    end
    check(n > 120, 'only found ' .. n)
end)

test('the old names of the built-in addons on the page are the ones that work', function()
    for _, c in ipairs(list) do
        local d = c.old and require('lib/displays').find(c.name)
        if d then
            local names = {}
            for name in pairs(d.commands) do names[#names + 1] = name end
            table.sort(names)
            same(table.concat(c.old.names, ' '), table.concat(names, ' '), c.name)
        end
    end
end)
