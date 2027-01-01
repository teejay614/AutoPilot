-- The layouts of the fight window you saved by name, and the picture of your screen on the Config page where you drag its boxes.
-- They are for all your characters, in data/layouts.json. lib/strip.lua knows where the boxes are and moves them.
local json = require('lib/json')
local files = require('lib/files')
local strip = require('lib/strip')
local layouts = {MOST = 20, LONG = 24} -- how many, and letters in a name

local given -- supplies = the box of what you are low on, letters() = how wide each box is, settings = all of them, ready() = whether the fight window is on, save()
local saved -- {{name, places}, ...} by name. Read once, as only this writes it

function layouts.setup(g) given = g end

local function path() return windower.addon_path .. 'data/layouts.json' end

local function all()
    if saved then return saved end
    local ok, list = pcall(json.decode, files.read(path()) or '[]')
    saved = {}
    for _, l in ipairs(ok and type(list) == 'table' and list or {}) do
        if type(l) == 'table' and type(l.name) == 'string' and type(l.places) == 'string' then saved[#saved + 1] = {name = l.name, places = l.places} end
    end
    return saved
end

local function write()
    table.sort(saved, function(a, b) return a.name:lower() < b.name:lower() end)
    files.write(path(), json.encode(json.list(saved)))
end

local function find(name)
    for i, l in ipairs(all()) do if l.name:lower() == name:lower() then return i, l end end
end

-- For the page: your screen, each box, and the names of what you saved. ready is false while the boxes are not each on their own.
function layouts.state()
    local screen, names = windower.get_windower_settings(), json.list({})
    for i, l in ipairs(all()) do names[i] = l.name end
    local ready = given.ready() and given.settings.fight_apart == true
    return {ready = ready, wide = screen.ui_x_res, high = screen.ui_y_res, boxes = json.list(ready and strip.where(given.supplies, given.letters()) or {}), saved = names}
end

local DO = {
    save = function(name)
        if not given.settings.fight_apart then return 'Each card has to be on its own first: //ap overlay fight apart' end
        if #name > layouts.LONG or name:find('[%c]') then return 'A name can have up to ' .. layouts.LONG .. ' letters' end
        local _, old = find(name)
        if not old and #all() >= layouts.MOST then return 'You have ' .. layouts.MOST .. ' layouts. Delete one first' end
        if old then old.places = strip.spots(given.supplies) else saved[#saved + 1] = {name = name, places = strip.spots(given.supplies)} end
        write()
        return nil, 'Saved your cards as the layout ' .. (old or {name = name}).name
    end,
    use = function(name)
        local _, l = find(name)
        if not l then return 'You have no layout called ' .. name end
        if not given.ready() then return 'That is for the fight window. Type //ap overlay fight wide first' end
        strip.take(l.places, given.supplies)
        given.save()
        return nil, 'Your cards are in the layout ' .. l.name .. ' now'
    end,
    delete = function(name)
        local i, l = find(name)
        if not l then return 'You have no layout called ' .. name end
        table.remove(saved, i)
        write()
        return nil, 'Deleted the layout ' .. l.name .. '. Your cards stay where they are'
    end,
}

-- what = 'save', 'use' or 'delete'. Returns what was wrong, or nil and what it did.
function layouts.ask(what, name)
    name = (name or ''):match('^%s*(.-)%s*$')
    if not DO[what] then return 'Unknown order' end
    if name == '' then return 'Give it a name' end
    return DO[what](name)
end

-- You dragged a box on the page. Returns what was wrong, or nil.
function layouts.move(key, x, y)
    if not (given.ready() and given.settings.fight_apart) then return 'Each card has to be on its own first' end
    if not strip.move(key, tonumber(x), tonumber(y), given.supplies) then return 'There is no card ' .. key end
    given.save()
end

-- //ap overlay layout ...: words = what comes after that. Returns what to say.
function layouts.command(words)
    local what = (words[1] or ''):lower()
    if what == '' then
        local names = {}
        for i, l in ipairs(all()) do names[i] = l.name end
        return names[1] and 'Your layouts: ' .. table.concat(names, ', ') or 'You have no layouts yet. //ap overlay layout save <name> keeps where your cards are now'
    end
    local order = (what == 'save' or what == 'delete') and words[2] and table.remove(words, 1) and what or 'use'
    local problem, said = layouts.ask(order, table.concat(words, ' '))
    return problem or said
end

return layouts
