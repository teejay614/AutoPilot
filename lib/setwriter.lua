-- //ap best use: writes the sets of //ap best into a job file, after it saved the file as it was. //ap best undo: puts that back.
-- It changes the text of the sets and nothing else. What stays: weapons, shields, everything that is no armor, sets with a few pieces that
-- go on over another set, and sets with a purpose a score doesn't know, like Refresh, songs and pets (what is not in WRITE).
local setwriter = {}
local BACKUPS = windower.addon_path .. 'backup/gearswap/'

local ORDER = {'ammo', 'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist', 'left_ear', 'right_ear', 'left_ring', 'right_ring', 'back'}
local SLOTS = {ear1 = 'left_ear', lear = 'left_ear', learring = 'left_ear', ear2 = 'right_ear', rear = 'right_ear', rearring = 'right_ear',
    ring1 = 'left_ring', lring = 'left_ring', ring2 = 'right_ring', rring = 'right_ring'}
for _, slot in ipairs(ORDER) do SLOTS[slot] = slot end
local WRITE = {}
for name in ([[Idle|Idle.TP|Idle.ACC|Idle.DT|Idle.PDT|Idle.PDL|Idle.SB|Idle.CRIT|Idle.MEVA|MEVA|Enmity|JA.Provoke|Midcast.Flash|Step|Waltz|SIRD|Midcast|
OffenseMode|OffenseMode.TP|OffenseMode.ACC|OffenseMode.ATK|OffenseMode.DT|OffenseMode.PDT|OffenseMode.PDL|OffenseMode.CRIT|OffenseMode.MEVA|OffenseMode.SB|OffenseMode.AoE|
Precast.FastCast|Precast.Cure|Precast.Enhancing|Precast.Healing|Precast.BlueMagic|Precast.RA|
Midcast.Cure|Midcast.Curaga|Midcast.Cura|Midcast.SIRD|Midcast.Enhancing|Midcast.Enhancing.Skill|Midcast.Regen|Midcast.Phalanx|Midcast.Temper II|
Midcast.Enfeebling|Midcast.Enfeebling.MACC|Midcast.Enfeebling.Potency|Midcast.Enfeebling.Duration|Midcast.Enfeebling.Drain|Midcast.Enfeebling.Aspir|
Midcast.Dark|Midcast.Dark.MACC|Midcast.Dark.Absorb|Midcast.Dark.Enhancing|Midcast.Divine|Midcast.Diaga|Midcast.Nuke|Midcast.Burst|Midcast.RA|Midcast.RA.ACC|
Midcast.Summon|Midcast.MAB|Midcast.BlueMagic.ACC|Midcast.BlueMagic.Healing|Midcast.BlueMagic.Nuke|Midcast.BlueMagic.Skill|
QuickDraw.DMG|QuickDraw.ACC|WS|WS.ACC|WS.PDL|WS.WSD|WS.CRIT|WS.MAB|WS.MEVA|]]):gmatch('([^|\n]+)|') do WRITE[name] = true end

------------------------------------------------------------------ reading Lua, as much of it as this needs

local function after_string(text, at) -- at: where it opens
    local quote = text:sub(at, at)
    at = at + 1
    while at <= #text and text:sub(at, at) ~= quote do at = at + (text:sub(at, at) == '\\' and 2 or 1) end
    return at + 1
end

-- The same text with spaces for comments, so every place in it stays the same.
local function without_comments(text)
    local out, at, from = {}, 1, 1
    while true do
        at = text:find('["\'%-]', at)
        if not at then break end
        if text:sub(at, at) ~= '-' then at = after_string(text, at)
        elseif text:sub(at + 1, at + 1) ~= '-' then at = at + 1
        else
            local level = text:match('^%[(=*)%[', at + 2)
            local stop = level and select(2, text:find(']' .. level .. ']', at, true)) or (text:find('\n', at, true) or #text + 1) - 1
            out[#out + 1] = text:sub(from, at - 1)
            out[#out + 1] = text:sub(at, stop):gsub('[^\n]', ' ')
            at, from = stop + 1, stop + 1
        end
    end
    out[#out + 1] = text:sub(from)
    return table.concat(out)
end

-- Where the bracket that opens at `at` closes, or nil.
local function end_of(code, at)
    local depth = 0
    while true do
        at = code:find('["\'(){}%[%]]', at)
        if not at then return nil end
        local c = code:sub(at, at)
        if c == '"' or c == "'" then at = after_string(code, at)
        else
            depth = depth + (c:find('[({%[]') and 1 or -1)
            if depth == 0 then return at end
            at = at + 1
        end
    end
end

-- The fields of the table that opens at `at`: {key, text}
local function fields(code, at)
    local out, stop, start = {}, end_of(code, at), at + 1
    at = start
    while at <= stop do
        local c = code:sub(at, at)
        if c == '"' or c == "'" then at = after_string(code, at)
        elseif at < stop and c:find('[({%[]') then at = end_of(code, at) + 1
        else
            if at == stop or c == ',' or c == ';' then
                local field = code:sub(start, at - 1):match('^%s*(.-)%s*$')
                if field ~= '' then out[#out + 1] = {key = field:match('^([%w_]+)%s*=') or field:match('^%[%s*["\'](.-)["\']%s*%]%s*='), text = field:gsub('[ \t]+\n', '\n')} end
                start = at + 1
            end
            at = at + 1
        end
    end
    return out
end

-- The names in  sets.A['B']  and where it ends
local function path_at(code, at)
    local path = {}
    at = at + 4
    while true do
        local name, stop = code:match('^%.([%a_][%w_]*)()', at)
        if not name then name, stop = code:match('^%[%s*"([^"\n]+)"%s*%]()', at) end
        if not name then
            local from = code:match("^%[%s*()'", at)
            if from then
                local past = after_string(code, from)
                name, stop = code:sub(from + 1, past - 2):gsub("\\'", "'"), code:match('^%s*%]()', past)
                if not stop then name = nil end
            end
        end
        if not name then return path, at end
        path[#path + 1], at = name, stop
    end
end

-- Every  sets.A.B = ...  at the start of a line: {[path] = {where the value starts, ...}}
local function statements(code)
    local out, at = {}, 0
    while at do
        local from = code:match('^[ \t]*()sets[%.%[]', at + 1)
        if from then
            local path, past = path_at(code, from)
            local value = code:match('^[ \t]*=[ \t]*()[%w_{]', past)
            if value and path[1] then
                local key = table.concat(path, '\0')
                out[key] = out[key] or {}
                table.insert(out[key], value)
            end
        end
        at = code:find('\n', at + 1, true)
    end
    return out
end

------------------------------------------------------------------ writing

local function quoted(text) return '"' .. text:gsub('\\', '\\\\'):gsub('"', '\\"') .. '"' end
local function field_for(name, augments, bag, rank)
    if not (augments and #augments > 0) and not bag and not rank then return quoted(name) end
    local parts = {'name = ' .. quoted(name)}
    if augments and #augments > 0 then
        local list = {}
        for i, a in ipairs(augments) do list[i] = quoted(a) end
        parts[2] = 'augments = { ' .. table.concat(list, ', ') .. ' }'
    end
    if bag then parts[#parts + 1] = 'bag = ' .. quoted(bag) end
    if rank then parts[#parts + 1] = 'priority = ' .. rank end
    return '{ ' .. table.concat(parts, ', ') .. ' }'
end

local function wanted(row, s)
    if not (WRITE[s.name] or s.path[1] == 'WS' and #s.path == 2 and row.label == s.path[2]) then return false end
    local armor = 0
    for slot in pairs(s.raw or {}) do if SLOTS[slot] and slot ~= 'ammo' then armor = armor + 1 end end
    if armor < 8 then return false end
    return (s.gain or 0) >= 2 or math.min(row.pdt or 0, 50) > (s.was_pdt or 0) + .5 or math.min(row.mdt or 0, 50) > (s.was_mdt or 0) + .5
end

-- text: a job file. rows: what BIS.best found for it. owned: {[name in lower case] = true}
-- Returns the new text and the names of the sets in it that changed.
function setwriter.rewrite(text, rows, owned)
    local crlf = text:find('\r\n', 1, true)
    text = text:gsub('\r\n', '\n')
    local code = without_comments(text)
    local where, edits, names = statements(code), {}, {}
    for _, row in ipairs(rows) do
        local chosen = {}
        for _, s in ipairs(row.sets) do if wanted(row, s) then chosen[table.concat(s.path, '\0')] = true end end
        for _, s in ipairs(row.sets) do
            local key = table.concat(s.path, '\0')
            local at = chosen[key] and where[key] and #where[key] == 1 and where[key][1]
            local open, stop, head, tail
            if at and code:sub(at, at) == '{' then open, stop, head, tail = at, end_of(code, at), '', ''
            elseif at and code:find('^set_combine%(', at) then
                stop, open = end_of(code, at + 11), code:find('{', at, true)
                local close = open and stop and open < stop and end_of(code, open)
                if close and code:sub(close + 1, stop - 1):find('^%s*$') then head, tail = code:sub(at, open - 1), ')' end
            end
            if head and stop then
                local raw, gear, keep, has_goals = s.raw, {}, {}, false
                local own = fields(code, open)
                for _, g in ipairs(row.gear) do gear[g.slot] = g end
                if raw.range then gear.ammo = nil end -- an instrument or another ranged piece and ammo push each other out
                for _, f in ipairs(own) do
                    if f.key == 'goals' then has_goals = true end
                    if not SLOTS[f.key or ''] then keep[#keep + 1] = f.text end
                end
                local base = head:match('^set_combine%((sets%S-)%s*,%s*$')
                local base_path, base_end
                if base then base_path, base_end = path_at(base, 1) end
                local new
                if base and base_end == #base + 1 and chosen[table.concat(base_path, '\0')] then -- all this gear comes from the set it is made of
                    if not has_goals then keep[#keep + 1] = 'goals = ' .. base .. '.goals' end
                    new = '{ ' .. table.concat(keep, ', ') .. ' }'
                else
                    local hoped, ranked = {}, false
                    for _, slot in ipairs(ORDER) do
                        local was = raw[slot]
                        local name = type(was) == 'table' and was.name or was
                        if gear[slot] and type(name) == 'string' and name ~= '' and name ~= 'empty' and not owned[name:lower()] then
                            hoped[#hoped + 1] = slot .. ' = ' .. field_for(name, type(was) == 'table' and was.augments)
                        end
                    end
                    if #hoped > 0 and not has_goals then keep[#keep + 1] = 'goals = { ' .. table.concat(hoped, ', ') .. ' }' end
                    for _, f in ipairs(own) do if SLOTS[f.key or ''] and not gear[SLOTS[f.key]] then keep[#keep + 1] = f.text end end
                    -- A file that cares in which order pieces go on: most HP first, so your HP doesn't dip in between
                    for _, was in pairs(raw) do if type(was) == 'table' and was.priority then ranked = true end end
                    local rich, rank = {}, {}
                    for i, slot in ipairs(ORDER) do if ranked and gear[slot] and (gear[slot].hp or 0) >= 50 then rich[#rich + 1] = {slot = slot, hp = gear[slot].hp, i = i} end end
                    table.sort(rich, function(a, b) if a.hp ~= b.hp then return a.hp < b.hp end return a.i < b.i end)
                    for i, x in ipairs(rich) do rank[x.slot] = i end
                    local lines = {'{ --~ ' .. row.total}
                    for _, f in ipairs(keep) do lines[#lines + 1] = '\t\t' .. f:gsub('\n%s*', '\n\t\t\t') .. ',' end
                    for _, slot in ipairs(ORDER) do
                        local g = gear[slot]
                        if g then lines[#lines + 1] = ('\t\t%s = %s,'):format(slot, field_for(g.name, g.augments, g.bag, rank[slot])) .. ((g.stats or '') ~= '' and ' --~ ' .. g.stats or '') end
                    end
                    new = table.concat(lines, '\n') .. '\n\t}'
                end
                edits[#edits + 1] = {at = at, stop = stop, new = head .. new .. tail}
                names[#names + 1] = s.name
            end
        end
    end
    table.sort(edits, function(a, b) return a.at > b.at end)
    for _, e in ipairs(edits) do text = text:sub(1, e.at - 1) .. e.new .. text:sub(e.stop + 1) end
    if crlf then text = text:gsub('\n', '\r\n') end
    return text, names
end

------------------------------------------------------------------ files

local function read(path)
    local f = io.open(path, 'rb')
    if not f then return nil end
    local text = f:read('*a')
    f:close()
    return text
end
local function write(path, text)
    local f = io.open(path, 'wb')
    if not f then return false end
    f:write(text)
    f:close()
    return read(path) == text
end
local function name_of(path) return path:match('([^/\\]+)%.lua$') end

-- Saves the file as it is now. what: '' or ' before undo'. Returns the name of the copy, or nil if it isn't safely there.
local function save(path, text, what)
    windower.create_dir(windower.addon_path .. 'backup')
    windower.create_dir(BACKUPS)
    local base, n = ('%s %s%s'):format(name_of(path), os.date('%Y-%m-%d %H%M%S'), what), 1
    local name = base .. '.lua'
    while windower.file_exists(BACKUPS .. name) do n = n + 1; name = base .. ' ' .. n .. '.lua' end
    return write(BACKUPS .. name, text) and name or nil
end

-- Puts the sets in the file. backup: the copy an earlier round of the same change made. Returns the names of the sets and the copy, or nil and why not.
function setwriter.use(path, rows, owned, backup)
    local text = read(path)
    if not text then return nil, 'could not read ' .. path end
    local new, names = setwriter.rewrite(text, rows, owned)
    if #names == 0 then return names, backup end
    local fine, why = loadstring(new)
    if not fine then return nil, 'the new file would not work, so yours stays as it is: ' .. tostring(why) end
    backup = backup or save(path, text, '')
    if not backup then return nil, 'could not save your old file first, so yours stays as it is' end
    if not write(path, new) then
        write(path, text)
        return nil, 'could not write the file. Your old one is in AutoPilot/backup/gearswap/' .. backup
    end
    return names, backup
end

-- The newest copy that differs from the file goes back. Doing it again goes one further back. No copy is ever deleted.
function setwriter.undo(path)
    local now, base, copies = read(path), name_of(path), {}
    if not now then return nil, 'could not read ' .. path end
    for _, file in ipairs(windower.dir_exists(BACKUPS) and windower.get_dir(BACKUPS) or {}) do
        local stamp = file:sub(1, #base + 1) == base .. ' ' and file:sub(#base + 2):match('^(%d%d%d%d%-%d%d%-%d%d %d%d%d%d%d%d.*)%.lua$')
        if stamp and not stamp:find('undo', 1, true) then copies[#copies + 1] = file end
    end
    table.sort(copies, function(a, b) return a > b end)
    for i, file in ipairs(copies) do if read(BACKUPS .. file) == now then for _ = 1, i do table.remove(copies, 1) end break end end
    if not copies[1] then return nil, 'there is no older version of it' end
    local old = read(BACKUPS .. copies[1])
    if not save(path, now, ' before undo') then return nil, 'could not save the file you have now first, so it stays as it is' end
    if not old or not write(path, old) then write(path, now) return nil, 'could not write the file' end
    return copies[1]
end

return setwriter
