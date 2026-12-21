-- What other players reported in Limbus, from vana-portal.com. It is only read while the Limbus page is open in your browser.
-- The site gives the reports of all servers at once, so it isn't told which one is yours, or anything else about you.
local https, json = require('lib/https'), require('lib/json')
local reports = {}

local HOST, PATH = 'vana-portal.com', '/api/v1/reports'
local AGAIN = 300 -- seconds before it reads them again, to be kind to the site. Also when it didn't answer
local AREAS = {temenos = 'Temenos', apollyon = 'Apollyon'}
local TOWERS = {northern = 'North', western = 'West', eastern = 'East', central = 'Central', nw = 'NW', sw = 'SW', ne = 'NE', se = 'SE'}

local held, run = {}, nil -- the connection, and what is reading
local list, tried, problem -- the reports, when it last asked, and why that didn't work

-- One report as a line for the page, or nil if it is over or isn't understood.
local function line_of(r)
    if type(r) ~= 'table' or r.status ~= 'active' or r.expired == true then return end
    local area, tower, floor, minutes = AREAS[r.area], TOWERS[r.tower], tonumber(r.floor), tonumber(r.minutesSinceUpdate)
    local name = r.spawnType == 'question' and '???' or r.enemyDisplay
    if not (area and tower and floor and minutes and type(r.server) == 'string' and type(name) == 'string') then return end
    if name ~= '???' and type(r.job) == 'string' and r.job:find('^%u%u%u$') then name = ('%s (%s)'):format(name, r.job) end
    return {server = r.server, area = area, spot = ('%s %d'):format(tower, floor), name = name, seen = os.time() - math.floor(minutes * 60)}
end

local function read()
    local page, why = https.get(held, HOST, PATH, 'Accept: application/json\r\n')
    if not page then return nil, why end
    local status, body = page:match('^HTTP/%d%.%d (%d+).-\r\n\r\n(.*)$')
    if status ~= '200' then return nil, 'answer ' .. tostring(status) end
    local all = json.decode(body)
    if type(all) ~= 'table' or type(all.data) ~= 'table' then return nil, 'an answer it does not understand' end
    local found = {}
    for _, r in ipairs(all.data) do found[#found + 1] = line_of(r) end
    return found
end

function reports.stop()
    https.hang_up(held)
    if run then run, tried = nil, nil end
end

-- Every frame.
function reports.step()
    if not run then return end
    local ok, found, why = coroutine.resume(run)
    if ok and coroutine.status(run) ~= 'dead' then return end
    run = nil
    https.hang_up(held)
    if ok and found then list, problem = found, nil else problem = tostring(ok and why or found) end
end

-- For the page: the reports of one server, the last seen first. Asking for them is what makes it read them.
function reports.of(server, ago)
    if not run and (not tried or os.clock() - tried >= AGAIN) then tried, run = os.clock(), coroutine.create(read) end
    local mine = {}
    for _, r in ipairs(list or {}) do
        if r.server == server then mine[#mine + 1] = {area = r.area, spot = r.spot, name = r.name, seen = r.seen, ago = ago(r.seen)} end
    end
    table.sort(mine, function(a, b)
        if a.seen ~= b.seen then return a.seen > b.seen end
        return a.area .. a.spot .. a.name < b.area .. b.spot .. b.name
    end)
    return {server = server, list = json.list(mine), known = list ~= nil, problem = problem}
end

return reports
