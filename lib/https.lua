-- Reads one page from a website, a bit of it each frame, so the game never waits for the site.
-- luau's error only writes in chat inside a display, so problems are given back instead.
local https = {}

https.PATIENCE = 15 -- seconds for one page

-- `held` is a table that keeps the connection, so you can hang up when you stop halfway.
function https.hang_up(held)
    if held.line then pcall(held.line.close, held.line) end
    held.line = nil
end

-- Runs in a coroutine, and stops for a frame each time there is nothing to do yet. Returns the whole answer, or nil and why not.
-- `fields` are more lines to ask with, each ending in \r\n. To send something, give the method and the body too.
function https.get(held, host, path, fields, method, body)
    fields = fields or ''
    local socket, ssl = require('socket'), require('ssl')
    local till = os.clock() + https.PATIENCE
    local function wait()
        if os.clock() > till then return false end
        coroutine.yield()
        return true
    end
    local function busy(why) return why == 'timeout' or why == 'wantread' or why == 'wantwrite' end

    local line = socket.tcp()
    held.line = line
    line:settimeout(0)
    local ok, why = line:connect(host, 443)
    if not ok then
        if why ~= 'timeout' then return nil, why end
        repeat
            if not wait() then return nil, 'timeout' end
            local _, ready = socket.select(nil, {line}, 0)
        until ready and ready[1]
    end
    local safe
    safe, why = ssl.wrap(line, {mode = 'client', protocol = 'any', options = {'all', 'no_sslv2', 'no_sslv3', 'no_tlsv1'}, verify = 'none'})
    if not safe then return nil, why end
    line, held.line = safe, safe
    line:sni(host)
    line:settimeout(0)
    while true do
        ok, why = line:dohandshake()
        if ok then break end
        if not busy(why) then return nil, why end
        if not wait() then return nil, 'timeout' end
    end

    -- HTTP/1.0, so the answer comes in one piece and ends when the site hangs up.
    if not fields:lower():find('user-agent:', 1, true) then fields = 'User-Agent: Mozilla/5.0 (compatible; Windower addon)\r\n' .. fields end
    if body then fields = fields .. 'Content-Length: ' .. #body .. '\r\n' end
    local ask = ('%s %s HTTP/1.0\r\nHost: %s\r\n%sConnection: close\r\n\r\n%s'):format(method or 'GET', path, host, fields, body or '')
    local from = 1
    while from <= #ask do
        local last, problem, partly = line:send(ask, from)
        if not last and not busy(problem) then return nil, problem end
        from = (last or partly or from - 1) + 1
        if not last and not wait() then return nil, 'timeout' end
    end

    local parts = {}
    while true do
        local all, problem, part = line:receive(16384)
        parts[#parts + 1] = all or part
        if problem == 'closed' then break end
        if problem and not busy(problem) then return nil, problem end
        if not wait() then return nil, 'timeout' end
    end
    https.hang_up(held)
    return table.concat(parts)
end

return https
