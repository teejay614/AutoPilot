-- The Commands page of the editor: every example you can copy from it, and every other name it gives, has to work in the game.
-- tests/page.py checks that docs/commands.js is up to date. In a file of its own, as the examples change nearly every setting.
start_addon()
become('WAR', 'SAM')
play(1)
local json = require('lib/json')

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
    for line in read_file(windower.addon_path .. 'docs/commands.js'):gmatch('[^\r\n]+') do
        local c = line:match('^    ({.*}),?$')
        c = c and json.decode(c)
        if c then
            try(c.example)
            for _, name in ipairs(c.also) do try(name .. (c.example:match(' .*') or '')) end
        end
    end
    check(n > 120, 'only found ' .. n)
end)

test('the old names of the built-in addons on the page are the ones that work', function()
    for line in read_file(windower.addon_path .. 'docs/commands.js'):gmatch('[^\r\n]+') do
        local c = line:match('^    ({.*}),?$')
        c = c and json.decode(c)
        local d = c and c.old and c.old.bare and require('lib/displays').find(c.name)
        if d then
            local names = {}
            for name in pairs(d.commands) do names[#names + 1] = name end
            table.sort(names)
            same(table.concat(c.old.names, ' '), table.concat(names, ' '), c.name)
        end
    end
end)
