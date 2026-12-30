-- What enemy moves do, in a few words, for the box with their moves. The game only says a move's name.
-- The settings page reads the words from BG Wiki and hands them over, a family of monsters at a time. They are kept in data/move_notes.json.
-- A move it has no words for gets what it did to you before, from lib/movelog.lua.
local json, files = require('lib/json'), require('lib/files')
local movenotes = {}

local LONGEST = 72 -- letters of a note in the box
local MOST = 200   -- moves in one family

-- Moves BG Wiki explains somewhere else than on the page of the family, like on the Ambuscade page. In our own words, by the move's name.
local OWN = {
    ['ward breach'] = 'Takes Shell off',
    ['hurl anathema'] = 'Mute, Slow, Paralyze and Virus. Often on who silenced it',
}

local notes -- notes[family][move in small letters] = words

function movenotes.path() return windower.addon_path .. 'data/move_notes.json' end
function movenotes.forget() notes = nil end -- read the file again

local function open()
    if notes then return end
    notes = {}
    local text = files.read(movenotes.path())
    local ok, t = pcall(json.decode, text or '{}')
    for family, moves in pairs(ok and type(t) == 'table' and t or {}) do
        if type(moves) == 'table' then
            notes[family] = {}
            for move, words in pairs(moves) do
                if type(move) == 'string' and type(words) == 'string' then notes[family][move] = words end
            end
        end
    end
end

-- Plain letters only, as the box can't draw others, and short enough for one line.
local function short(words)
    words = words:gsub('[^\32-\126]+', ' '):gsub('%s+', ' '):gsub('^ ', ''):gsub(' $', '')
    if #words <= LONGEST then return words end
    return (words:sub(1, LONGEST - 3):gsub('%s+%S*$', '')) .. '...'
end

-- From the page: {family, moves = {{name, note}}}. Returns what is wrong with it, or nil.
function movenotes.learn(t)
    if type(t) ~= 'table' or type(t.family) ~= 'string' or t.family == '' or type(t.moves) ~= 'table' then return 'No moves in it' end
    open()
    local new = {}
    for i, m in ipairs(t.moves) do
        if i > MOST then break end
        if type(m) == 'table' and type(m.name) == 'string' and type(m.note) == 'string' then
            local words = short(m.note)
            if words ~= '' then new[m.name:lower()] = words end
        end
    end
    if not next(new) then return end
    notes[t.family] = new
    if not files.write(movenotes.path(), json.encode(notes)) then return "Couldn't save the notes in AutoPilot/data" end
end

-- What this move does, or nil. The enemy's own family goes first, then any family with a move of that name.
function movenotes.of(enemy, move)
    open()
    move = move:lower()
    local from
    for family, moves in pairs(notes) do
        if moves[move] then
            if enemy:sub(-#family) == family then return moves[move] end
            if not from or family < from then from = family end
        end
    end
    return OWN[move] or from and notes[from][move] or nil
end

-- The line under a move in the box, or nil.
function movenotes.line(enemy, move)
    local words = movenotes.of(enemy, move)
    if words then return words end
    local did = require('lib/movelog').words(enemy, move)
    return did and did:find('^hit you') and short('Before, it ' .. did) or nil
end

return movenotes
