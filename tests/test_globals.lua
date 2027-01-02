-- No new globals: reads the compiled code of AutoPilot.lua and every file in lib/, and says where a name is used that nobody made local.
-- displays/ and GearSwap run in spaces of their own, so they are left out.

-- What plain Lua has, what Windower adds, and the last line: what its libraries in addons/libs make for everybody
local KNOWN = {}
for name in ([[
    _G _VERSION assert collectgarbage dofile error getfenv getmetatable ipairs load loadfile loadstring module next pairs pcall print rawequal rawget rawset
    require select setfenv setmetatable tonumber tostring type unpack xpcall coroutine debug io math os package string table
    windower _addon
    ActionPacket _libs _meta _raw
]]):gmatch('%S+') do KNOWN[name] = true end
-- Put in _G on purpose: the libraries change these two, and we put the real one back
local ON_PURPOSE = {error = true, notice = true}

-- Every use of a global in a compiled file: {{name, line, kind}}, where kind is 'reads' or 'writes'
local function uses_of(code)
    local int_size, size_size, number_size = code:byte(8), code:byte(9), code:byte(11)
    local at, out = 13, {} -- after the header
    local function number(size)
        local v = 0
        for i = size - 1, 0, -1 do v = v * 256 + code:byte(at + i) end
        at = at + size
        return v
    end
    local function text()
        local n = number(size_size)
        at = at + n
        return n > 0 and code:sub(at - n, at - 2) or ''
    end
    local function one_function()
        text() number(int_size) number(int_size) -- its name and lines
        at = at + 4
        local orders, constants, lines = {}, {}, {}
        for i = 1, number(int_size) do orders[i] = number(4) end
        for i = 0, number(int_size) - 1 do
            local kind = number(1)
            if kind == 1 then at = at + 1 elseif kind == 3 then at = at + number_size elseif kind == 4 then constants[i] = text() end
        end
        for _ = 1, number(int_size) do one_function() end
        for i = 1, number(int_size) do lines[i] = number(int_size) end
        for _ = 1, number(int_size) do text() number(int_size) number(int_size) end -- its locals
        for _ = 1, number(int_size) do text() end
        local holds_g = {} -- the places that hold _G itself, for _G.name = value
        for i, order in ipairs(orders) do
            local what, a = order % 64, math.floor(order / 64) % 256
            local name = constants[math.floor(order / 2 ^ 14)]
            if what == 5 then out[#out + 1] = {name, lines[i], 'reads'} holds_g[a] = name == '_G'
            elseif what == 7 then out[#out + 1] = {name, lines[i], 'writes'}
            elseif what == 9 then
                local key = math.floor(order / 2 ^ 23)
                if holds_g[a] and not (key >= 256 and ON_PURPOSE[constants[key - 256]]) then
                    out[#out + 1] = {'_G.' .. tostring(constants[key - 256]), lines[i], 'writes'}
                end
            elseif what ~= 8 then holds_g[a] = nil end
        end
    end
    one_function()
    return out
end

-- What is wrong in this text of a file, a line for each: 'lib/x.lua:12 writes the global name'
local function strays(text, file)
    local out = {}
    for _, use in ipairs(uses_of(string.dump(assert(loadstring(text, '@' .. file))))) do
        local name, line, kind = unpack(use)
        if kind == 'writes' or not KNOWN[name] then out[#out + 1] = ('%s:%d %s the global %s'):format(file, line, kind, name) end
    end
    return out
end

test('a stray global is found, with its line', function()
    local function finds(text, wanted) same(table.concat(strays(text, 'lib/x.lua'), ', '), wanted, text) end
    finds('local a = 1\nlocal function f()\n    a = 2\n    b = 3\nend\nreturn f', 'lib/x.lua:4 writes the global b')
    finds('local a = {}\n\na.n = tostrin(a.n)', 'lib/x.lua:3 reads the global tostrin')
    finds('function helper() end', 'lib/x.lua:1 writes the global helper')
    finds('windower = nil', 'lib/x.lua:1 writes the global windower')
    finds('\n_G.mine = 1', 'lib/x.lua:2 writes the global _G.mine')
    finds('local error = error\n_G.error = error', '')
    finds('local t = {}\nfor i, x in ipairs(t) do t[i] = tostring(x) end\nreturn t', '')
end)

test('AutoPilot.lua and lib/ make no globals, and use none that are not there', function()
    local wrong, files = {}, 0
    for _, file in pairs(py.files) do
        if file == 'AutoPilot.lua' or file:find('^lib/.*%.lua$') then
            files = files + 1
            for _, line in ipairs(strays(py.load(windower.addon_path .. file).plain(), file)) do wrong[#wrong + 1] = line end
        end
    end
    check(files > 50, 'files looked at: ' .. files)
    if #wrong > 0 then error(table.concat(wrong, '\n'), 0) end
end)
