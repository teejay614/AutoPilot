require("strings")
local https = require("lib/https") -- AutoPilot: its own, which doesn't hold up the game
local json = require("parse")
local sha = require("sha2")

local search_endpoint = "https://api.whereisdi.com/items/di_location?fields=date_created,location.*&sort=-date_created&limit=1&filter[server][_eq]="
local location_endpoint = "https://api.whereisdi.com/items/di_location"
local user_endpoint = "https://api.whereisdi.com/users"
local mireu_endpoint = "https://api.whereisdi.com/items/di_location?fields=date_created&sort=-date_created&limit=1&filter[location][_in]=00000031000001200000000000000003,00000031000001210000000100000003,00000031000001230000000200000003&filter[server][_eq]="
local debug = false

local M = { }

function M.login(player, server_id, server_name)
    local user = sha.sha256(player.."@"..server_name)
    local player_hash = string.sub(user, 1, 42)
    local token = sha.sha256(user)
    local body = '{"first_name":"Player '..player_hash..'", "server":"'..server_id..'", "email":"'..user..'", "token":"'..token..'", "role":"8a1a1e19-4eb4-4779-8c1a-4024f40ed4b4"}'
    
    post(user_endpoint, "", body)
end

-- AutoPilot: what the site said, or nil if it didn't answer or it can't be read
local function data_of(code, body)
    if code ~= 200 then return end
    local ok, result = pcall(json.parse, body)
    return ok and type(result) == 'table' and type(result.data) == 'table' and result.data or nil
end

-- AutoPilot: the answers come later, as done(message, timestamp), so the game doesn't wait for the site
function M.get_di_location(server, done)
    get(search_endpoint..server, function(code, body)
        local message = ''
        local timestamp = 0
        local result = data_of(code, body)

        if result then
            if next(result) ~= nil then
                -- Not Nil
                result = result[1]
                local age = request_age(result["date_created"])
                local max_age = result["location"]["max_age"]

                if age > max_age then
                    message = "Location unknown (no recent data received)"
                else
                    message = result["location"]["en_us"]
                    timestamp = convert_to_timestamp(result["date_created"])
                end
            else -- Nil
                message = "No location results available."
            end
        else -- not 200
            message = "Unable to contact location server."
        end

        done(message, timestamp)
    end)
end

function M.get_mireu(server, done)
    get(mireu_endpoint..server, function(code, body)
        local message = ''
        local result = data_of(code, body)

        if result then
            if next(result) ~= nil then
                -- Not Nil
                result = result[1]
                local age = request_age(result["date_created"])

                -- Convert to time stamp
                message = "Mireu last defeated "..disp_time(age).." ago."
            else -- Nil
                message = "Unable to get last Mireu death time."
            end
        else -- not 200
            message = "Unable to contact location server."
        end

        done(message)
    end)
end

function M.post_di_location(player, server, location)
    local user = sha.sha256(player.."@"..res.servers[server].name)
    local player_hash = string.sub(user, 1, 42)
    local token = sha.sha256(user)
    location = location:gsub("%W","")
    local body = '{"player":"Player '..player_hash..'", "server":"'..server..'", "location":"'..location..'"}'

    post(location_endpoint, token, body)
end

-- API Functions
-- AutoPilot: one request at a time, in order, and a bit of it each frame, so the game never waits for the site.

local waiting, run, held = {}, nil, {} -- requests to do, the one it is doing, and its connection

local function ask(method, endpoint, fields, body, done)
    local host, path = endpoint:match('^https://([^/]+)(/.*)$')
    fields = 'User-Agent: whereisdi/'.._addon.version..'\r\n'..fields
    waiting[#waiting + 1] = {done = done, thread = coroutine.create(function() return https.get(held, host, path, fields, method, body) end)}
end

function M.busy() return run ~= nil or #waiting > 0 end

function M.stop()
    https.hang_up(held)
    waiting, run = {}, nil
end

-- Every frame.
function M.step()
    run = run or table.remove(waiting, 1)
    if not run then return end
    local ok, page = coroutine.resume(run.thread)
    if ok and coroutine.status(run.thread) ~= 'dead' then return end
    local done = run.done
    run = nil
    https.hang_up(held)
    local code, body = tostring(ok and page or ''):match('^HTTP/%d%.%d (%d+).-\r\n\r\n(.*)$')
    if debug then log("Code: "..tostring(code)) end
    if done then done(tonumber(code), body) end
end

function get(url, done)
    ask('GET', url, 'Accept: application/json\r\n', nil, done)
end

function post(endpoint, token, body)
    if debug then
        log("Body: "..body)
    end

    local fields = 'Content-Type: application/json\r\n'
    if token ~= nil then
        fields = fields..'Authorization: Bearer '..token..'\r\n'
    end
    ask('POST', endpoint, fields, body)
end

function convert_to_timestamp(date)
    local request = date
    local pattern = "(%d+)%-(%d+)%-(%d+)T(%d+):(%d+):(%d+)%.(%d+)"
    local xyear, xmonth, xday, xhour, xminute, xseconds, xmillies, xoffset = request:match(pattern)
    local convertedTimestamp = os.time({year = xyear, month = xmonth, day = xday, hour = xhour, min = xminute, sec = xseconds})
    local timezone = os.date('%z')
    local signum, hours, minutes = timezone:match '([+-])(%d%d)(%d%d)'

    if signum == '+' then
        convertedTimestamp = convertedTimestamp + (hours * 60 * 60) + (minutes * 60)
    else
        convertedTimestamp = convertedTimestamp - (hours * 60 * 60) - (minutes * 60)
    end

    return convertedTimestamp
end

function request_age(r_date)
    local convertedTimestamp = convert_to_timestamp(r_date)
    local now = os.time()

    return os.difftime(now, convertedTimestamp)
end

function disp_time(time)
    local days = math.floor(time/86400)
    local hours = math.floor(math.mod(time, 86400)/3600)
    local minutes = math.floor(math.mod(time,3600)/60)
    local seconds = math.floor(math.mod(time,60))
    return string.format("%d days, %d hours, %d minutes, %d seconds", days, hours, minutes, seconds)
end  

return M
