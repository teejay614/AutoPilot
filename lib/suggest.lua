-- Moves worth answering, from the ones enemies have already used on you. The Reactions page lists them, each added with one click.
-- This knows a short list of well-known ones, and asks lib/movelog.lua what the others did to you.
-- The page adds more from BG Wiki, for the monster families you have met.
local suggest = {}

-- turn = a gaze, so turning away works. stun = it has to be stopped. why = what it does, in a few words.
local function gaze(why) return {act = 'turn', why = why} end
local function stun(why) return {act = 'stun', why = why} end
suggest.KNOWN = {
    ['mortal ray'] = gaze('Gaze: Doom'), ['hypnosis'] = gaze('Gaze: Sleep'), ['petro eyes'] = gaze('Gaze: Petrify'),
    ['baleful gaze'] = gaze('Gaze: Petrify'), ['chaotic eye'] = gaze('Gaze: Silence'), ['blank gaze'] = gaze('Gaze: takes off a buff'),
    ['jettatura'] = gaze('Gaze: Terror'),
    ['sleep'] = stun('Sleep'), ['sleep ii'] = stun('Sleep'), ['sleepga'] = stun('Sleep on everyone near'), ['sleepga ii'] = stun('Sleep on everyone near'),
    ['horde lullaby'] = stun('Sleep on everyone near'), ['horde lullaby ii'] = stun('Sleep on everyone near'),
    ['foe lullaby'] = stun('Sleep'), ['foe lullaby ii'] = stun('Sleep'),
    ['dream flower'] = stun('Sleep on everyone near'), ['slumber powder'] = stun('Sleep'), ['sheep song'] = stun('Sleep on everyone near'),
    ['break'] = stun('Petrify'), ['breakga'] = stun('Petrify on everyone near'), ['death'] = stun('Death'),
    ['belly dance'] = stun('Charm'), ['silencega'] = stun('Silence on everyone near'),
    ['meteor'] = stun('Big damage to everyone near'), ['flare'] = stun('Big fire damage'), ['self-destruct'] = stun('Big damage to everyone near'),
}

-- Whether a rule already answers this move from this enemy.
local function listed(rules, who, move)
    for _, r in ipairs(rules) do
        if r.move:lower() == move:lower() and (not r.enemy or r.enemy:lower() == who:lower()) then return true end
    end
    return false
end

-- From seen = track.pick's list ({who, name, spell}, the ones to show first first), the known moves not on rules yet.
-- Each move once, with the first enemy seen using it: {who, name, act, why}. At most most.
-- worth(who, move) says why one is worth stopping by what it did to you, or nil. Those have log = true and count for that enemy only:
-- the same move from a weaker one may do nothing.
function suggest.pick(seen, rules, most, worth)
    local out, done = {}, {}
    for _, m in ipairs(seen) do
        local k = suggest.KNOWN[m.name:lower()]
        if k and not done[m.name:lower()] and not listed(rules, m.who, m.name) then
            done[m.name:lower()] = true
            out[#out + 1] = {who = m.who, name = m.name, act = k.act, why = k.why}
        elseif not k and worth and not listed(rules, m.who, m.name) then
            local why = worth(m.who, m.name)
            if why then out[#out + 1] = {who = m.who, name = m.name, act = 'stun', why = why, log = true} end
        end
        if #out >= most then break end
    end
    return out
end

return suggest
