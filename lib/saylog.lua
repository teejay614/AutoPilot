-- What you say in party chat, written down so the posts AutoPilot makes can be worded the way you do: data/my_party_chat.tsv.
-- Only your own lines, and only party chat: those you type or have in a macro, and those AutoPilot posts. Never what others say, and no tells.
-- It stays on this PC. Off until you switch it on, in lib/everyjob.lua. It starts over at 1 MB, keeping the last one as my_party_chat.tsv.old.
-- The columns: time, character, zone, job, by (you or AutoPilot), and what was said, with the game's auto-translate words as {Haste}.
local res = require('resources')
local every = require('lib/everyjob')
local log = {MOST = 1e6}
log.HEAD = table.concat({'time', 'character', 'zone', 'job', 'by', 'said'}, '\t') .. '\n'

local SPEECH, PARTY = 0x0B5, 4 -- the packet with what you say, and its number for party chat
local SOON = 10 -- seconds in which a line AutoPilot posted goes out
local posted = {} -- by text: when AutoPilot posted it

function log.path() return windower.addon_path .. 'data/my_party_chat.tsv' end
function log.on() return every.on('chatlog') end

-- Call this with what AutoPilot is about to post, without the /p.
function log.mine(text, now) if log.on() then posted[text] = now end end

-- The text with its auto-translate words as {Haste}. An item has its own kind.
function log.words(text)
    return (text:gsub('\253(.)(.)(.)(.)\253', function(kind, _, high, low)
        local list = kind:byte() == 7 and res.items or kind:byte() == 2 and res.auto_translates
        local x = list and list[high:byte() * 256 + low:byte()]
        return '{' .. (x and x.en or '?') .. '}'
    end))
end

local function write(line)
    local f = io.open(log.path(), 'ab')
    if not f then return end
    local size = f:seek('end')
    if size > log.MOST then
        f:close()
        os.remove(log.path() .. '.old')
        os.rename(log.path(), log.path() .. '.old')
        f, size = io.open(log.path(), 'ab'), 0
        if not f then return end
    end
    f:write((size == 0 and log.HEAD or '') .. line)
    f:close()
end

-- Call this for each packet that goes out.
function log.outgoing(id, data, now)
    if id ~= SPEECH or data:byte(5) ~= PARTY or not log.on() then return end
    local raw = data:sub(7):gsub('%z+$', '')
    local by = posted[raw] and now - posted[raw] <= SOON and 'AutoPilot' or 'you'
    posted[raw] = nil
    local text = log.words(raw):gsub('%c', ' ')
    if windower.from_shift_jis then text = windower.from_shift_jis(text) end
    local me, info = windower.ffxi.get_player() or {}, windower.ffxi.get_info() or {}
    local zone = res.zones[info.zone]
    local job = (me.main_job or '') .. (me.sub_job and '/' .. me.sub_job or '')
    write(table.concat({os.date('%Y-%m-%d %H:%M:%S'), me.name or '', zone and zone.en or '', job, by, text}, '\t') .. '\n')
end

function log.listen()
    windower.register_event('outgoing chunk', function(id, data) if id == SPEECH then log.outgoing(id, data, os.clock()) end end)
end

-- //ap chatlog. on: what it should be now.
function log.switch(on, say)
    every.set('chatlog', on)
    say('Party chat log ' .. (on and 'ON: what you say in party chat is in data/my_party_chat.tsv' or 'OFF. What is there stays') .. ', for all your characters')
end

return log
