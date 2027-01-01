-- Why a trust didn't come out: the game's own words, kept while a call is waiting to be checked.
local trustwhy = {}

local ABOUT = {'trust', 'alter ego'}                                       -- surely about the call
local MAYBE = {'unable to', 'cannot', "can't", 'must wait', 'not allowed'} -- probably, when nothing better is said
local MOST = 150                                                           -- letters it keeps

-- What people say, linkshells and lines of addons. None of that is ever kept.
local function people(mode) return mode <= 15 or mode >= 205 and mode <= 222 end

local function has(text, words)
    for _, w in ipairs(words) do if text:find(w, 1, true) then return true end end
    return false
end

-- A line of the game's own. attempt: the call that is waiting, shared.attempt. A line about trusts goes before any other.
function trustwhy.line(attempt, text)
    if not attempt or not attempt.trust or type(text) ~= 'string' then return end
    text = text:gsub('[\30\31\127].', ''):gsub('%c', ' '):gsub('[\128-\255]', ''):gsub('^%s+', ''):gsub('%s+$', '')
    local low = text:lower()
    local sure = has(low, ABOUT)
    if sure and not attempt.sure or not attempt.why and has(low, MAYBE) then
        attempt.why, attempt.sure = text:sub(1, MOST), sure
    end
end

-- A line in the chat window, with its colour number.
function trustwhy.heard(attempt, text, mode)
    if attempt and attempt.trust and not people((tonumber(mode) or 0) % 256) then trustwhy.line(attempt, text) end
end

local told = {} -- [trust] = the reason that is in the diary already

-- The trust didn't come out. Returns the reason, and whether it is another one than last time.
function trustwhy.refused(attempt)
    local why = attempt.why or "the game didn't say why"
    local new = told[attempt.name] ~= why
    told[attempt.name] = why
    return why, new
end

-- Does it pass by itself? 'soon': too close to a fight or another cast. 'full': the game still keeps the place of a player who just left.
-- nil for anything else, like a place that allows no trusts.
function trustwhy.passes(why)
    local low = why:lower()
    return low:find('unable to cast spells at this time', 1, true) and 'soon' or low:find('maximum number of alter egos', 1, true) and 'full' or nil
end

function trustwhy.came(name) told[name] = nil end

return trustwhy
