-- Trust presets: lists of trusts kept outside the job profiles, so you set them up once and every job can use them.
-- A preset is a list of steps. Each step is one trust: by name, or a role like 'tank', filled with one you have learned.
-- They are in data/NAME_trusts.json. A job uses the preset if it has no list of its own, or if you told it to (profile.trusts.from).
-- pick() only gets tables. The rest reads the file and answers //ap trust and the page.
local json, files = require('lib/json'), require('lib/files')
local presets = {PLACES = 5, MAX_STEPS = 12, MAX_SETS = 10, TRIES = 3}

-- What a step can be besides a name, and who fills it, the first choice first. The jobs are those in tools/trust_jobs.py.
presets.ROLES = {
    {key = 'geo', name = 'Geomancer', words = {'geomancer'}, trusts = {'Sylvie (UC)', 'Cornelia', 'Brygid', 'Kuyin Hathdenna', 'Moogle', 'Sakura', 'Star Sibyl', 'Kupofried'}},
    {key = 'brd', name = 'Bard', words = {'bard'}, trusts = {'Joachim', 'Ulmia'}},
    {key = 'tank', name = 'Tank', words = {'pld', 'paladin'},
        trusts = {'AAEV', 'August', 'Valaineral', 'Amchuchu', 'Trion', 'Mnejing', 'Rughadjeen', 'Curilla', 'Rahal', 'Gessho', 'AAHM'}},
    {key = 'rdm', name = 'Red Mage', words = {'redmage'}, trusts = {'Koru-Moru', 'Arciela II', 'King of Hearts', 'Arciela'}},
    {key = 'whm', name = 'Healer', words = {'healer', 'whitemage'},
        trusts = {'Monberaux', 'Yoran-Oran (UC)', 'Apururu (UC)', 'Ygnas', 'Mihli Aliapoh', 'Cherukiki', 'Pieuje (UC)', 'Karaha-Baruha', 'Ferreous Coffin', 'Kupipi'}},
    {key = 'cor', name = 'Corsair', words = {'corsair'}, trusts = {'Qultada'}},
}
presets.START = {'geo', 'geo', 'brd', 'brd', 'tank', 'rdm', 'whm'} -- what Main has in it at first

local role_of, role_word, role_for = {}, {}, {} -- role_for: the role of a trust, by its name
for _, r in ipairs(presets.ROLES) do
    role_of[r.key], role_word[r.key] = r, r.key
    for _, n in ipairs(r.trusts) do role_for[n] = r.key end
    for _, w in ipairs(r.words) do role_word[w] = r.key end
end

local given, trusts, names -- trusts: every trust by name, from the game's list of spells. names: those names, A to Z
function presets.setup(g)
    given, trusts, names = g, g.trust_by_name, {}
    for n in pairs(trusts) do names[#names + 1] = n end
    table.sort(names) -- so "lion" finds Lion before Lion II
end

local function plain(name) return (name:lower():gsub('[^%w]', '')) end
local function copy(list) local t = json.list({}) for i, x in ipairs(list) do t[i] = x end return t end

------------------------------------------------------------------ who a preset picks

-- The trusts for a list of steps. known: the spells you have learned, by id. party: {names, others} as in snapshot.lua.
-- fails: how often the game refused each one in a row. One that is out already fills its role, so nobody is called twice for it.
function presets.pick(list, known, party, fails)
    local mine, taken, theirs = {}, {}, {}
    local function party_name(n) return plain(trusts[n].party_name) end
    for n, sp in pairs(trusts) do if known[sp.id] then mine[n], theirs[party_name(n)] = true, true end end
    local places = presets.PLACES
    for _, n in ipairs(party.others) do if not theirs[plain(n)] then places = places - 1 end end -- a trust that was just called can look like a player
    for _, step in ipairs(list) do if mine[step] then taken[party_name(step)] = taken[party_name(step)] or step end end -- these keep their own place
    local function fill(role)
        local first, refused
        for _, n in ipairs(role.trusts) do
            if mine[n] and not taken[party_name(n)] then
                if party.names[party_name(n)] then return n end
                if (fails[n] or 0) < presets.TRIES then first = first or n else refused = refused or n end
            end
        end
        return first or refused
    end
    local out = {}
    for _, step in ipairs(list) do
        if #out >= places then break end
        local role = role_of[step]
        local n = role and fill(role) or not role and mine[step] and taken[party_name(step)] == step and step or nil
        if role and n then taken[party_name(n)] = n end
        out[#out + 1] = n
    end
    return out
end

-- Who to call with other players in your party. base: who you would call without them. covered: what they fill already, see inviting.covered.
-- With nobody to heal, a healer is first. Then those in covered.first, and then base. Players who fill a role take the last trust of it.
function presets.compose(base, known, party, fails, covered)
    local out, had, mine = {}, {}, {}
    for n, sp in pairs(trusts) do mine[n] = known[sp.id] or nil end
    local function usable(n) return mine[n] and ((fails[n] or 0) < presets.TRIES or party.names[plain(trusts[n].party_name)]) end
    local function add(n)
        local key = plain(trusts[n].party_name)
        if not had[key] then out[#out + 1], had[key] = n, true end
    end
    if not covered.healed then
        local healer
        for _, from in ipairs({covered.first, base, role_of.whm.trusts}) do
            for _, n in ipairs(from) do if not healer and role_for[n] == 'whm' and usable(n) then healer = n end end
        end
        if healer then add(healer) end
    end
    for _, n in ipairs(covered.first) do if role_for[n] ~= 'whm' and usable(n) then add(n) end end
    for _, n in ipairs(base) do if trusts[n] then add(n) end end
    for role, many in pairs(covered) do
        for i = #out, 1, -1 do if role_of[role] and many > 0 and role_for[out[i]] == role then table.remove(out, i) many = many - 1 end end
    end
    for i = #out, presets.PLACES - covered.players + 1, -1 do out[i] = nil end
    return out
end

------------------------------------------------------------------ the file

local owner, store -- whose presets these are, and {on = used on every job, use = name, sets = {{name, list}}}

local function same_name(a, b) return a:lower() == b:lower() end
local function find(name, sets) for i, x in ipairs(sets or store.sets) do if same_name(x.name, name) then return x, i end end end
local TAKEN = {on = true, off = true, add = true, remove = true, set = true, save = true, new = true, rename = true, delete = true, use = true, list = true}

-- What is wrong with a name, or nil.
local function wrong(name)
    if name == '' then return 'Give it a name too, like //ap trust preset new Sortie' end
    if #name > 24 or name:find("[^%w %-']") then return "A name can have up to 24 letters, numbers, spaces, - and '" end
    if TAKEN[name:lower()] then return 'That name is taken. Pick another one' end
end

local function steps(raw)
    local list, seen = json.list({}), {}
    for _, x in ipairs(type(raw) == 'table' and raw or {}) do
        if #list >= presets.MAX_STEPS then break end
        if type(x) == 'string' and (role_of[x] or trusts[x] and not seen[x]) then
            list[#list + 1] = x
            seen[x] = true
        end
    end
    return list
end

-- Names of trusts, each once.
local function named(raw)
    local list, seen = json.list({}), {}
    for _, n in ipairs(type(raw) == 'table' and raw or {}) do
        if type(n) == 'string' and trusts[n] and not seen[n] then list[#list + 1], seen[n] = n, true end
    end
    return list
end

-- What a file or the page says, without anything that can't be. nil if there is no preset in it.
local function clean(raw)
    local out = {on = raw.on == true, sets = json.list({}), priority = named(raw.priority), first = named(raw.first)}
    for _, x in ipairs(type(raw.sets) == 'table' and raw.sets or {}) do
        if #out.sets < presets.MAX_SETS and type(x) == 'table' and type(x.name) == 'string' and not wrong(x.name) and not find(x.name, out.sets) then
            out.sets[#out.sets + 1] = {name = x.name, list = steps(x.list)}
        end
    end
    if not out.sets[1] then return end
    out.use = (type(raw.use) == 'string' and find(raw.use, out.sets) or out.sets[1]).name
    return out
end

local function fresh() return {on = false, priority = json.list({}), first = json.list({}), use = 'Main', sets = json.list({{name = 'Main', list = copy(presets.START)}})} end
local function path() return windower.addon_path .. 'data/' .. owner .. '_trusts.json' end

-- The presets of the character you are on. Read once.
local function load()
    local p = windower.ffxi.get_player()
    if p and p.name ~= owner then
        owner = p.name
        store = clean(files.read_json(path())) or fresh()
    end
    store = store or fresh() -- nobody logged in yet
    return store
end
local function save()
    if owner and not files.write(path(), json.encode(store)) then given.say('Could not save your trust presets') end
end
local function current() return (find(load().use)) end

-- Who gets a place first when there are other players in your party. nil when you never chose.
function presets.priority()
    local list = load().priority
    return list[1] and list or nil
end
-- Who is called before the others, out of those that get a place. The sooner a trust is called, the closer it follows you.
local function first_up(list)
    local out, moved = {}, {}
    for _, n in ipairs(load().first) do
        for _, x in ipairs(list) do if x == n then out[#out + 1], moved[n] = n, true end end
    end
    for _, n in ipairs(list) do if not moved[n] then out[#out + 1] = n end end
    return out
end
-- which: 'priority' or 'first'. text: names with a comma between them, or none. Returns what is wrong, or nothing.
function presets.set_names(which, text)
    local list = {}
    for part in (text:lower() == 'none' and '' or text):gmatch('[^,]+') do
        part = part:match('^%s*(.-)%s*$')
        local n = #part > 2 and given.pick(names, part, function(x) return x end)
        if not n then return 'No trust called ' .. part end
        list[#list + 1] = n
    end
    load()[which] = named(list)
    save()
end
function presets.names(which) return load()[which] end

------------------------------------------------------------------ which jobs use it

-- Whether a job uses the preset. t is profile.trusts: {on, list, from = 'preset', 'own' or nil if you never chose}.
function presets.used(t)
    if t.from then return t.from == 'preset' end
    return #t.list == 0 and load().on
end
-- Whether trusts are called on this job.
function presets.on(t)
    if not presets.used(t) then return t.on end
    return load().on and (t.from == nil or t.on)
end

local last = {known = {}, party = {names = {}, others = {}}, fails = {}} -- what plan() was told, to answer a command with
-- The trusts for this job right now: {on, list, from}. lib/support.lua calls them.
function presets.plan(t, known, party, fails)
    last = {known = known, party = party, fails = fails}
    local used = presets.used(t)
    local on, list = presets.on(t), used and presets.pick(current().list, known, party, fails) or t.list
    if not on and party.recall then on, list = true, party.recall end -- who was out before somebody joined, when you call your trusts by hand
    if on and party.covered then list = presets.compose(list, known, party, fails, party.covered) end
    return {on = on, list = first_up(list), from = used and 'preset' or 'own', name = current().name, every = load().on}
end

------------------------------------------------------------------ commands

-- The steps in what somebody typed, like "geos > brds tank > Koru-Moru". Two of them for a plural. Second: what it doesn't know.
local function read(text)
    local out = {}
    local function one(word)
        local short = plain(word)
        local role, many = role_word[short], false
        if not role and short:sub(-1) == 's' then role, many = role_word[short:sub(1, -2)], true end
        local step = role or #short >= 3 and given.pick(names, word, function(x) return x end)
        if not step then return false end
        out[#out + 1] = step
        if many then out[#out + 1] = step end
        return true
    end
    for part in text:gmatch('[^,>]+') do
        part = part:match('^%s*(.-)%s*$')
        if part ~= '' and not one(part) then
            for word in part:gmatch('%S+') do if not one(word) then return nil, part end end
        end
    end
    return out
end

local function label(step) return role_of[step] and role_of[step].name or step end
local function labels(list)
    local out = {}
    for i, x in ipairs(list) do out[i] = label(x) end
    return #out > 0 and table.concat(out, ' > ') or 'nothing in it yet'
end

local function tell()
    local s, say = load(), given.say
    local c = current()
    say(('Trust preset %s: %s'):format(c.name, labels(c.list)))
    local now = presets.pick(c.list, last.known, last.party, last.fails)
    say('Right now that is ' .. (#now > 0 and table.concat(now, ', ') or 'nobody you have learned'))
    if #s.sets > 1 then
        local all = {}
        for i, x in ipairs(s.sets) do all[i] = x == c and x.name .. ' (in use)' or x.name end
        say('Presets: ' .. table.concat(all, ', '))
    end
    say(s.on and 'It is ON for every job without a list of its own' or 'It is OFF. //ap trust preset on uses it on every job without a list of its own')
end

local act = {}
function act.on() store.on = true end
function act.off() store.on = false end
function act.add(text)
    local more, unknown = read(text)
    if not more or #more == 0 then return 'No role or trust called ' .. (unknown or text) end
    local c = current()
    if #c.list + #more > presets.MAX_STEPS then return ('A preset can have up to %d'):format(presets.MAX_STEPS) end
    for _, x in ipairs(more) do c.list[#c.list + 1] = x end
    c.list = steps(c.list)
end
function act.remove(text)
    local less, c = read(text), current()
    local gone = false
    for _, x in ipairs(less or {}) do
        for i = #c.list, 1, -1 do if c.list[i] == x then table.remove(c.list, i) gone = true break end end
    end
    if not gone then return 'That is not in the preset' end
end
function act.set(text)
    local list, unknown = read(text)
    if not list or #list == 0 then return unknown and 'No role or trust called ' .. unknown or 'Say who, like //ap trust preset set geo, geo, brd, brd, tank' end
    if #list > presets.MAX_STEPS then return ('A preset can have up to %d'):format(presets.MAX_STEPS) end
    current().list = steps(list)
end
function act.save()
    local out = given.out()
    if #out == 0 then return 'No trusts are out right now' end
    current().list = steps(out)
end
function act.use(name)
    local there = find(name)
    if not there then return 'There is no trust preset called ' .. name end
    store.use = there.name
end
function act.new(name)
    local problem = wrong(name) or find(name) and 'There is a preset called ' .. find(name).name .. ' already'
        or #store.sets >= presets.MAX_SETS and ('You can have up to %d'):format(presets.MAX_SETS)
    if problem then return problem end
    store.sets[#store.sets + 1] = {name = name, list = copy(current().list)}
    store.use = name
end
function act.rename(name)
    local c, there = current(), find(name)
    local problem = wrong(name) or there and there ~= c and 'There is a preset called ' .. there.name .. ' already'
    if problem then return problem end
    c.name, store.use = name, name
end
function act.delete(name)
    local there, at = find(name)
    if not there then return 'There is no trust preset called ' .. name end
    if #store.sets == 1 then return 'It is the only one, so it stays' end
    table.remove(store.sets, at)
    if store.use == there.name then store.use = store.sets[1].name end
end

-- //ap trust preset ...
local function preset_command(args)
    load()
    local what, rest = (args[3] or ''):lower(), table.concat(args, ' ', 4):match('^%s*(.-)%s*$')
    if what == '' or what == 'list' then return tell() end
    local problem
    if act[what] then problem = act[what](rest) else problem = act.use(table.concat(args, ' ', 3)) end
    if problem then return given.say(problem) end
    save()
    tell()
end

-- //ap trust ...: the list of the job you are on, and which of the two it uses.
function presets.command(args, a2)
    if a2 == 'preset' or a2 == 'presets' then return preset_command(args) end
    if a2 == 'priority' or a2 == 'first' then
        local text = table.concat(args, ' ', 3)
        local problem = text ~= '' and presets.set_names(a2, text)
        if problem then return given.say(problem) end
        local list = presets.names(a2)
        return given.say((a2 == 'first' and 'Called before the others: ' or 'Who gets a place first with other players: ') .. (list[1] and table.concat(list, ' > ') or 'nobody chosen'))
    end
    local t, name, say = given.profile().trusts, table.concat(args, ' ', 3), given.say
    if a2 == 'use' then
        local to = (args[3] or ''):lower()
        if to ~= 'preset' and to ~= 'own' then return say('Use //ap trust use preset, or //ap trust use own') end
        t.from, t.on = to, to == 'preset' or t.on
        if to == 'preset' and not load().on then say('The preset is off. //ap trust preset on switches it on') end
    elseif a2 == 'add' or a2 == 'remove' then
        local choices = a2 == 'add' and names or t.list
        name = name ~= '' and given.pick(choices, name, function(x) return x end)
        if not name then return say(a2 == 'add' and 'No trust with that name' or 'That trust is not in your list') end
        local at
        for i, n in ipairs(t.list) do if n == name then at = i end end
        if a2 == 'remove' then table.remove(t.list, at)
        else
            if not at and #t.list >= presets.PLACES then return say('Your list is full. Remove one first') end
            if not at then
                t.on = presets.on(t) -- if the preset was calling them, your own list does now
                t.list[#t.list + 1] = name
            end
            t.from = nil
        end
    elseif a2 == 'clear' or a2 == 'save' then
        local out = a2 == 'save' and given.out() or {}
        if a2 == 'save' and #out == 0 then return say('No trusts are out right now') end
        local had = #t.list > 0
        if a2 == 'save' then t.on, t.from = presets.on(t), nil end
        t.list = copy(out)
        if a2 == 'clear' and had and load().on then t.from = 'preset' end -- t.on stays, so trusts you switched off stay off
    elseif a2 ~= 'list' then
        local on = given.on_off(a2, presets.on(t))
        if on == nil then return say('Use //ap trust on, off, add, remove, clear, save, use, preset, first, priority or list') end
        if presets.used(t) then t.from = 'preset' end
        t.on = on
    end
    if a2 == 'remove' and #t.list == 0 and load().on then t.from = 'preset' end
    local on, used = presets.on(t), presets.used(t)
    if on and not given.on() and a2 ~= 'list' then say('Auto is off. Trusts are called once you turn it on') end
    local list = used and ('the preset %s: %s'):format(current().name, labels(current().list))
        or #t.list > 0 and table.concat(t.list, ', ') or 'none picked yet. //ap trust preset on uses the same ones on every job'
    say('Trusts ' .. (on and 'ON' or 'OFF') .. ': ' .. list)
    given.save()
end

------------------------------------------------------------------ the page

function presets.state()
    local s, roles = load(), {}
    for i, r in ipairs(presets.ROLES) do roles[i] = {key = r.key, name = r.name} end
    return {on = s.on, use = s.use, sets = s.sets, roles = roles, max = presets.MAX_STEPS, max_sets = presets.MAX_SETS}
end
-- What the page made of them. Returns what is wrong, or nothing.
function presets.change(raw)
    load()
    local new = type(raw) == 'table' and clean(raw)
    if not new then return 'There is no trust preset in that' end
    new.priority, new.first = store.priority, store.first -- these have their own place on the page
    store = new
    save()
end

return presets
