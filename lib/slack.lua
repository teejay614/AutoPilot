-- Posts a line in your own Slack channel, through a link (an "incoming webhook") you make in Slack. Nothing is sent without that link.
-- The link is a secret: whoever has it can post there. So it is only in data/slack.txt on this PC, and never said in chat.
local https, json, files = require('lib/https'), require('lib/json'), require('lib/files')
local slack = {}

local HOST = 'hooks.slack.com'
local AGAIN = 20 -- seconds before it tries again when Slack didn't answer
local TRIES = 3
local MOST = 10  -- posts that can wait, so a long time without internet doesn't end in a flood

local path, say = nil, function() end
local held, run = {}, nil -- the connection, and what is sending
local queue, tries, next_at = {}, 0, 0

-- where: the file with the link. tell(text) writes in chat.
function slack.setup(where, tell)
    https.hang_up(held)
    path, say, run, queue, tries, next_at = where, tell, nil, {}, 0, 0
end

-- The part of the link after the site, or nil if it isn't one.
local function link_in(text) return text and text:match('https://hooks%.slack%.com(/services/%w+/%w+/%w+)') end

-- Asked each time, so you can also put the link in the file yourself while you play.
local function link() return link_in(files.read(path)) end

-- Puts a line in the queue. ping: whether your phone should make a sound. test: say in chat that it worked.
function slack.post(text, ping, test)
    if not link() then return false end
    if #queue >= MOST then table.remove(queue, run and 2 or 1) end
    text = text:gsub('&', '&amp;'):gsub('<', '&lt;'):gsub('>', '&gt;')
    queue[#queue + 1] = {text = (ping and '<!channel> ' or '') .. text, test = test}
    return true
end

local function send(where, text)
    local page, why = https.get(held, HOST, where, 'Content-Type: application/json\r\n', 'POST', json.encode({text = text}))
    if not page then return nil, why end
    return tonumber(page:match('^HTTP/%d%.%d (%d+)')), 'no answer'
end

-- Every frame.
function slack.step(now)
    if not run then
        if not queue[1] or now < next_at then return end
        local where = link()
        if not where then queue = {} return end
        run = coroutine.create(function() return send(where, queue[1].text) end)
    end
    local ok, status, why = coroutine.resume(run)
    if ok and coroutine.status(run) ~= 'dead' then return end
    run = nil
    https.hang_up(held)
    if not ok then status, why = nil, status end
    if status == 200 then
        if queue[1].test then say('Slack has it. Look in your channel') end
        table.remove(queue, 1)
        tries, next_at = 0, now + 1 -- Slack wants one a second at most
    elseif status and status >= 400 and status < 500 and status ~= 429 then
        queue, tries = {}, 0
        say(('Slack does not take your link (answer %d). Make a new one there, and give it with //hunt slack <link>'):format(status))
    else
        tries, next_at = tries + 1, now + AGAIN
        if tries >= TRIES then
            table.remove(queue, 1)
            tries = 0
            say(('could not reach Slack: %s'):format(tostring(status or why)))
        end
    end
end

-- //hunt slack ...
function slack.command(text)
    local what = text:lower()
    if what == 'off' then
        queue = {}
        os.remove(path)
        os.remove(path .. '.new')
        return say('nothing goes to Slack any more, and your link is gone from this PC')
    elseif what == '' then
        return say(link() and 'your favourites are posted in Slack. //hunt slack test tries it, //hunt slack off stops it'
            or 'not set up. Make an incoming webhook in Slack, and type //hunt slack <link>')
    elseif what ~= 'test' then
        local where = link_in(text)
        if not where then return say('that is not a Slack link. It starts with https://hooks.slack.com/services/') end
        if not files.write(path, 'https://' .. HOST .. where) then return say('could not save your link') end
    end
    if not slack.post('AutoPilot can post here. You get a line when a favourite NM is near you.', true, true) then
        return say('there is no link yet. Make an incoming webhook in Slack, and type //hunt slack <link>')
    end
    say('sending a test to Slack')
end

return slack
