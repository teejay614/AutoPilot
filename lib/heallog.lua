-- Your healing, written down so it can be looked over later: data/heals.tsv, one line per person each heal reached,
-- and one when somebody in your party dies. It starts over at 2 MB, keeping the last one as heals.tsv.old.
-- kind is heal, removed (a -na or Erase), raise, no effect, other or died.
-- hp before is their HP % just before it landed. missing is the HP they were down, and overheal is what went past full.
-- auto is 1 when AutoPilot cast it, 0 when you did it by hand.
local log = {HEAD = 'time\tkind\twhat\ttarget\thp before\thealed\tmissing\toverheal\tauto\tjob\tyour mp\n', MOST = 2e6}

local HEALED = {[7] = true, [24] = true, [102] = true, [263] = true, [306] = true, [318] = true, [367] = true}
local REMOVED = {[83] = true, [123] = true, [341] = true, [342] = true}
local RAISED = {[42] = true}
local NOTHING = {[75] = true, [156] = true, [283] = true}
local DIED = {[6] = true, [20] = true, [97] = true}

function log.path() return windower.addon_path .. 'data/heals.tsv' end

local function write(fields)
    local path = log.path()
    local f = io.open(path, 'ab')
    if not f then return end
    local size = f:seek('end')
    if size > log.MOST then
        f:close()
        os.remove(path .. '.old')
        os.rename(path, path .. '.old')
        f, size = io.open(path, 'ab'), 0
        if not f then return end
    end
    if size == 0 then f:write(log.HEAD) end
    for i, v in ipairs(fields) do fields[i] = (tostring(v):gsub('[\t\r\n]', ' ')) end
    f:write(os.date('%Y-%m-%d %H:%M:%S'), '\t', table.concat(fields, '\t'), '\n')
    f:close()
end

-- Is this one of yours to write down? A Healing Magic spell, or a job ability that heals.
function log.counts(a, res)
    if a.category == 4 then
        local sp = res.spells[a.param]
        return sp and sp.skill == 33 and sp.en or nil
    elseif a.category == 6 or a.category == 14 or a.category == 15 then
        local ja = res.job_abilities[a.param]
        if ja and (ja.type == 'Waltz' or ja.en == 'Benediction' or ja.en == 'Healing Waltz') then return ja.en end
    end
end

local function kind_of(message)
    if HEALED[message] then return 'heal'
    elseif REMOVED[message] then return 'removed'
    elseif RAISED[message] then return 'raise'
    elseif NOTHING[message] then return 'no effect' end
    return 'other'
end

-- a: the action. party: {[id] = {name, hp, hpp, most}} read before the heal shows on their HP. auto: AutoPilot cast it.
function log.action(a, res, party, auto, job, mpp)
    local what = log.counts(a, res)
    if not what then return 0 end
    local n = 0
    for _, t in ipairs(a.targets or {}) do
        local hit = t.actions and t.actions[1]
        if hit then
            local who, kind = party[t.id], kind_of(hit.message)
            local healed = kind == 'heal' and hit.param or nil
            local missing = who and who.most and who.most > 0 and math.max(0, math.floor(who.most - who.hp + 0.5)) or nil
            local over = healed and missing and math.max(0, healed - missing) or nil
            write({kind, what, who and who.name or ('#' .. tostring(t.id)), who and who.hpp or '', healed or '', missing or '', over or '',
                auto and 1 or 0, job or '', mpp or ''})
            n = n + 1
        end
    end
    return n
end

-- Somebody died. Written down only when they are in your party.
function log.message(target, message, party, job, mpp)
    if not DIED[message] then return false end
    local who = party[target]
    if not who then return false end
    write({'died', '', who.name, 0, '', '', '', 0, job or '', mpp or ''})
    return true
end

return log
