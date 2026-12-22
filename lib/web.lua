-- A tiny web server so a browser on this PC can show and edit AutoPilot.
-- It only listens on 127.0.0.1, and only answers pages it served itself: other websites
-- can't read your settings or press buttons.
local web = {}

local TYPES = {html = 'text/html; charset=utf-8', js = 'text/javascript; charset=utf-8', json = 'application/json; charset=utf-8',
    txt = 'text/plain; charset=utf-8'}
local MAX_REQUEST = 100000
local REASON = {[200] = 'OK', [400] = 'Bad Request', [403] = 'Forbidden', [404] = 'Not Found', [413] = 'Too Large'}

local server, clients, routes = nil, {}, nil
web.port = nil

-- routes['GET /state'] = function(body) return status, type, text end
-- One that has to wait for something returns a function instead. It is asked each frame until it returns those three.
function web.start(socket, first_port, handlers)
    routes = handlers
    for port = first_port, first_port + 9 do -- one port per game window
        local s = socket.tcp()
        if s and s:bind('127.0.0.1', port) and s:listen(8) then
            s:settimeout(0)
            server, web.port = s, port
            return port
        end
        if s then s:close() end
    end
end

local function respond(request)
    local head, body = request:match('^(.-\r\n)\r\n(.*)$')
    local method, path = head:match('^(%u+) ([^ ?]+)')
    local fields = {}
    for k, v in head:gmatch('([%w-]+): *([^\r\n]*)\r\n') do fields[k:lower()] = v end
    local here = {['127.0.0.1:' .. web.port] = true, ['localhost:' .. web.port] = true}
    local origin = fields.origin and fields.origin:gsub('^http://', '')
    if not here[fields.host] or (origin and not here[origin]) or (method == 'POST' and not origin) then
        return 403, 'txt', 'Only pages opened with //ap ui can use this.'
    end
    local route = routes[(method or '') .. ' ' .. (path or '')]
    if not route then return 404, 'txt', 'Not found' end
    return route(body)
end

local function finish(c, status, kind, text)
    c.out = ('HTTP/1.1 %d %s\r\nContent-Type: %s\r\nContent-Length: %d\r\nCache-Control: no-store\r\nX-Content-Type-Options: nosniff\r\n' ..
        'X-Frame-Options: DENY\r\nConnection: close\r\n\r\n%s'):format(status, REASON[status], TYPES[kind], #text, text)
    c.sent = 0
end

local function read(c)
    local data, err, partial = c.socket:receive(8192)
    c.input = c.input .. (data or partial or '')
    local head_end = c.input:find('\r\n\r\n', 1, true)
    local length = head_end and tonumber(c.input:sub(1, head_end + 1):lower():match('\r\ncontent%-length: *(%d+)')) or 0
    if #c.input > MAX_REQUEST or length > MAX_REQUEST then return finish(c, 413, 'txt', 'Too large') end
    if head_end and #c.input >= head_end + 3 + length then
        local ok, status, kind, text = pcall(respond, c.input)
        if ok and type(status) == 'function' then c.later = status
        elseif ok then finish(c, status, kind, text)
        else finish(c, 400, 'txt', 'Something went wrong: ' .. tostring(status)) end
    elseif err == 'closed' then
        c.done = true
    end
end

local function write(c)
    local last, _, partial = c.socket:send(c.out, c.sent + 1)
    local now_at = last or partial or c.sent
    if not last and _ ~= 'timeout' then c.done = true end
    c.sent = now_at
    if c.sent >= #c.out then c.done = true end
end

-- Call this often. It never waits.
function web.update(now)
    if not server then return end
    while #clients < 16 do
        local s = server:accept()
        if not s then break end
        s:settimeout(0)
        clients[#clients + 1] = {socket = s, input = '', started = now}
    end
    for i = #clients, 1, -1 do
        local c = clients[i]
        if c.later then
            local ok, status, kind, text = pcall(c.later)
            if not ok then status, kind, text = 400, 'txt', 'Something went wrong: ' .. tostring(status) end
            if status then
                c.later = nil
                finish(c, status, kind, text)
            end
        elseif not c.out then read(c) end
        if c.out then write(c) end
        if c.done or now - c.started > 10 then
            c.socket:close()
            table.remove(clients, i)
        end
    end
end

function web.stop()
    for _, c in ipairs(clients) do c.socket:close() end
    clients = {}
    if server then server:close() end
    server, web.port = nil, nil
end

return web
