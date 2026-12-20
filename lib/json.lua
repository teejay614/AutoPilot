-- Small JSON reader and writer for profile files. Reading never runs any code.
local json = {}

local ESCAPES = {['"'] = '"', ['\\'] = '\\', ['/'] = '/', b = '\b', f = '\f', n = '\n', r = '\r', t = '\t'}

local function utf8_char(n)
    if n < 0x80 then return string.char(n) end
    if n < 0x800 then return string.char(0xC0 + math.floor(n / 0x40), 0x80 + n % 0x40) end
    return string.char(0xE0 + math.floor(n / 0x1000), 0x80 + math.floor(n / 0x40) % 0x40, 0x80 + n % 0x40)
end

-- Returns the value, or nil and a message.
function json.decode(text)
    local pos = 1
    local function fail(what) error({json = what .. ' at character ' .. pos}) end
    local function skip() pos = text:find('[^ \t\r\n]', pos) or #text + 1 end

    local function str()
        local out = {}
        pos = pos + 1
        while true do
            local stop = text:find('["\\]', pos)
            if not stop then fail('Unfinished text') end
            out[#out + 1] = text:sub(pos, stop - 1)
            if text:sub(stop, stop) == '"' then
                pos = stop + 1
                return table.concat(out)
            end
            local e = text:sub(stop + 1, stop + 1)
            if e == 'u' then
                local hex = text:match('^%x%x%x%x', stop + 2)
                if not hex then fail('Bad character code') end
                out[#out + 1] = utf8_char(tonumber(hex, 16))
                pos = stop + 6
            else
                if not ESCAPES[e] then fail('Bad escape') end
                out[#out + 1] = ESCAPES[e]
                pos = stop + 2
            end
        end
    end

    local value
    local function container(close, read)
        local t = {}
        pos = pos + 1
        skip()
        if text:sub(pos, pos) == close then pos = pos + 1 return t end
        while true do
            read(t)
            skip()
            local c = text:sub(pos, pos)
            pos = pos + 1
            if c == close then return t end
            if c ~= ',' then fail('Expected , or ' .. close) end
            skip()
        end
    end

    function value(depth)
        if depth > 20 then fail('Too deep') end
        skip()
        local c = text:sub(pos, pos)
        if c == '"' then return str() end
        if c == '{' then
            return container('}', function(t)
                if text:sub(pos, pos) ~= '"' then fail('Expected a name') end
                local key = str()
                skip()
                if text:sub(pos, pos) ~= ':' then fail('Expected :') end
                pos = pos + 1
                t[key] = value(depth + 1)
            end)
        end
        if c == '[' then return container(']', function(t) t[#t + 1] = value(depth + 1) end) end
        for word, v in pairs({['true'] = true, ['false'] = false}) do
            if text:sub(pos, pos + #word - 1) == word then pos = pos + #word return v end
        end
        if text:sub(pos, pos + 3) == 'null' then pos = pos + 4 return nil end
        local number = text:match('^-?%d+%.?%d*[eE]?[+-]?%d*', pos)
        if not number or not tonumber(number) then fail('Unexpected text') end
        pos = pos + #number
        return tonumber(number)
    end

    local ok, result = pcall(function()
        local v = value(0)
        skip()
        if pos <= #text then fail('Extra text') end
        return v
    end)
    if ok then return result end
    return nil, type(result) == 'table' and result.json or tostring(result)
end

local function quote(s)
    return '"' .. s:gsub('[%z\1-\31\127"\\]', function(c) return ('\\u%04x'):format(c:byte()) end) .. '"'
end

-- Lists are tables with [1]; empty tables are written as {} unless marked with json.list.
local LIST = {__index = function() end} -- Windower's own table.concat crashes on a list that has no __index
function json.list(t) return setmetatable(t, LIST) end

function json.encode(v, indent)
    indent = indent or ''
    if type(v) == 'string' then return quote(v) end
    if type(v) ~= 'table' then return tostring(v) end
    local deeper, parts, flat = indent .. '  ', {}, true
    local is_list = v[1] ~= nil or getmetatable(v) == LIST
    if is_list then
        for _, x in ipairs(v) do
            if type(x) == 'table' then flat = false end
            parts[#parts + 1] = json.encode(x, deeper)
        end
    else
        local keys = {}
        for k, x in pairs(v) do
            keys[#keys + 1] = k
            if type(x) == 'table' then flat = false end
        end
        table.sort(keys)
        for _, k in ipairs(keys) do parts[#parts + 1] = quote(k) .. ': ' .. json.encode(v[k], deeper) end
    end
    local open, close = is_list and '[' or '{', is_list and ']' or '}'
    if flat then return open .. table.concat(parts, ', ') .. close end
    return open .. '\n' .. deeper .. table.concat(parts, ',\n' .. deeper) .. '\n' .. indent .. close
end

return json
