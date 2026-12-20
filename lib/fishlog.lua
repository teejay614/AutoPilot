-- Your fishing log: every bite and what came of it, casts without one, and skill-ups. One file for each character,
-- data/<name>_fishing_log.tsv, one line each: time, kind, what, detail, zone, bait, 1 if you did it by hand.
-- kind is caught, monster, skipped, lost, nothing or skill. detail is why it was lost, or the skill in tenths.
local log = {MOST = 1000000} -- bytes the page gets at first, the newest: about 15000 lines

local sizes = {}

local function path(name) return windower.addon_path .. 'data/' .. name .. '_fishing_log.tsv' end

local function size(name)
    if not sizes[name] then
        local f = io.open(path(name), 'rb')
        sizes[name] = f and f:seek('end') or 0
        if f then f:close() end
    end
    return sizes[name]
end

-- e = {kind, what, detail, zone, bait, hand}
function log.add(name, e)
    local before = size(name)
    local f = io.open(path(name), 'ab')
    if not f then return end
    local function clean(v) return (tostring(v or ''):gsub('[\t\r\n]', ' ')) end
    local line = table.concat({os.time(), e.kind, clean(e.what), clean(e.detail), clean(e.zone), clean(e.bait), e.hand and 1 or 0}, '\t') .. '\n'
    f:write(line)
    f:close()
    sizes[name] = before + #line
end

-- Changes whenever there is something new, so the page knows when to ask. log.owner is who is fishing.
function log.mark() return log.owner and log.owner .. ':' .. size(log.owner) or '' end

-- What was added after that many bytes, or the newest part. The first line says whose it is, where this starts and where it ends.
function log.read(name, from)
    local f = io.open(path(name), 'rb')
    local last = f and f:seek('end') or 0
    sizes[name] = last
    local start, text = from and from >= 0 and from <= last and from or nil, ''
    if f then
        local at = start or math.max(0, last - log.MOST)
        f:seek('set', at)
        text = f:read('*a') or ''
        f:close()
        if not start and at > 0 then -- it begins in the middle of a line
            local cut = text:find('\n', 1, true) or #text
            text, at = text:sub(cut + 1), at + cut
        end
        start = at
    end
    return ('%s\t%d\t%d\n%s'):format(name, start or 0, last, text)
end

-- Like "Today: 12 caught, 5 let go, 3 got away, 8 casts without a bite, skill +0.4".
function log.today(name)
    local d, n, skill = os.date('*t'), {}, 0
    local since = os.time({year = d.year, month = d.month, day = d.day, hour = 0})
    for time, kind, detail in log.read(name):gmatch('\n(%d+)\t(%l+)\t[^\t\n]*\t([^\t\n]*)') do
        if tonumber(time) >= since then
            n[kind] = (n[kind] or 0) + 1
            if kind == 'skill' then skill = skill + (tonumber(detail) or 0) end
        end
    end
    return ('Today: %d caught, %d let go, %d got away, %d cast%s without a bite, skill +%.1f'):format((n.caught or 0) + (n.monster or 0),
        n.skipped or 0, n.lost or 0, n.nothing or 0, n.nothing == 1 and '' or 's', skill / 10)
end

return log
