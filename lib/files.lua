-- Saving and reading AutoPilot's own files, so a crash halfway or a damaged file never costs you what was in it.
local json = require('lib/json')
local files = {}

local tell = function() end
function files.setup(say) tell = say end -- say(text) writes in chat

local function there(path)
    local f = io.open(path, 'rb')
    if f then f:close() end
    return f ~= nil
end

-- What is in it, or nil. If the game crashed just before the new one got its name, that one is read.
function files.read(path)
    local f = io.open(path, 'rb') or io.open(path .. '.new', 'rb')
    if not f then return end
    local text = f:read('*a')
    f:close()
    return text
end

-- Writes it next to the old one first, and only then puts it in its place. Returns whether that worked.
function files.write(path, text)
    local f = io.open(path .. '.new', 'wb')
    if not f then return false end
    local ok = f:write(text)
    f:close()
    if not ok then return false end -- a full disk: the old one is still there
    os.remove(path)
    return os.rename(path .. '.new', path) and true or false
end

-- A log from before it got its newest columns: gives it the new first line, head, so its columns have their names. The rest stays as it is.
function files.retitle(path, head)
    local f = io.open(path, 'rb')
    if not f then return end
    local first = f:read('*l') or ''
    local rest = first ~= '' and #first + 1 < #head and head:sub(1, #first + 1) == first .. '\t' and f:read('*a')
    f:close()
    if rest then files.write(path, head .. rest) end
end

-- Something to write to in parts, like a file. Closing it saves it all at once, and returns whether that worked.
function files.draft(path)
    local parts = {}
    return {write = function(_, text) parts[#parts + 1] = text end, close = function() return files.write(path, table.concat(parts)) end}
end

-- Gives a file that can't be read another name, so the next save doesn't wipe it, and says so.
function files.set_aside(path)
    local from = there(path) and path or path .. '.new'
    os.remove(path .. '.damaged')
    if not os.rename(from, path .. '.damaged') then return end
    local name = path:match('[^/\\]+$')
    tell(('%s could not be read, so AutoPilot starts a new one. The old one is kept as %s.damaged'):format(name, name))
end

-- The table in a JSON file. Empty if there is no file, or if it is damaged: then it is set aside.
function files.read_json(path)
    local text = files.read(path)
    local t = text and json.decode(text)
    if type(t) == 'table' then return t end
    if text then files.set_aside(path) end
    return {}
end

return files
