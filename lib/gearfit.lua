-- //ap best: the best set you can make for each kind of action. //ap fit: where each piece of gear you own fits best, over the job files of all your jobs. //ap export gear: all of it in a file.
-- The scoring is gearswap/data/BestInSlot.lua. It runs here with each job file in turn, in a world where nothing is worn, shown or sent,
-- so it doesn't matter which job you are on, or if GearSwap is on. A little of it each frame, so the game goes on.
local json = require('lib/json')
local extdata = require('extdata')
local res = require('resources')
local setwriter = require('lib/setwriter')
local gearfit = {}

local FOLDER = windower.addon_path .. 'gearswap/'
local BUDGET = 0.008 -- seconds of each frame
local QUIET_BUDGET = 0.003 -- when you didn't ask for it
local PRICE_PATIENCE = 240 -- seconds to wait for FFXIAH before it writes the file anyway
local SLOTS = {[0] = 'main', 'sub', 'range', 'ammo', 'head', 'body', 'hands', 'legs', 'feet', 'neck', 'waist', 'left_ear', 'right_ear', 'left_ring', 'right_ring', 'back'}
local SLOT_MAP = {ranged = 2, ear1 = 11, ear2 = 12, learring = 11, rearring = 12, lear = 11, rear = 12, lring = 13, rring = 14, ring1 = 13, ring2 = 14}
for id, name in pairs(SLOTS) do SLOT_MAP[name] = id end

------------------------------------------------------------------ a world for a job file

local function noop() end
local quiet -- answers everything with nothing, however deep you look
quiet = setmetatable({}, {__index = function() return quiet end, __call = function() return quiet end, __newindex = noop})
local function hushed(t) return setmetatable(t, {__index = function() return noop end}) end

local function combine(...)
    local out = {}
    for i = 1, select('#', ...) do
        local set = select(i, ...)
        for key, item in pairs(type(set) == 'table' and set or {}) do if SLOT_MAP[key] then out[SLOTS[SLOT_MAP[key]]] = item end end
    end
    return out
end

local function path_of(name)
    local me = windower.ffxi.get_player().name
    name = name:gsub('%.lua$', '') .. '.lua'
    for _, folder in ipairs({'data/' .. me .. '/', 'data/common/', 'data/', 'libs/'}) do
        if windower.file_exists(FOLDER .. folder .. name) then return FOLDER .. folder .. name end
    end
end

-- The job file GearSwap would load for this job (gearswap/engine/refresh.lua), or nil.
local function file_of(job)
    local me, long = windower.ffxi.get_player().name, res.jobs[job].en
    for _, name in ipairs({me .. '_' .. res.jobs[job].ens, me .. '-' .. res.jobs[job].ens, me .. '_' .. long, me .. '-' .. long, me, res.jobs[job].ens, long}) do
        if path_of(name) then return name end
    end
end

-- pause: given while the need list is made, which has to go in small steps
local function world(job, cache, pause)
    for _, name in ipairs({'functions', 'tables', 'strings', 'lists', 'sets', 'queues', 'maths'}) do
        local stop = error
        require(name)
        _G.error = stop -- some libraries change it to one that only writes in chat
    end
    local player, me = windower.ffxi.get_player(), windower.ffxi.get_mob_by_target('me')
    player.main_job_id, player.main_job, player.main_job_full = job, res.jobs[job].ens, res.jobs[job].en
    player.main_job_level = player.jobs[player.main_job]
    player.status, player.equipment, player.race_id = 'Idle', {}, me and me.race
    for _, bag in ipairs({'inventory', 'wardrobe', 'wardrobe2', 'wardrobe3', 'wardrobe4', 'wardrobe5', 'wardrobe6', 'wardrobe7', 'wardrobe8', 'satchel', 'sack', 'case'}) do player[bag] = {} end

    local env
    local function include(name)
        local path = path_of(name)
        if not path then error('it includes ' .. name .. ', which is not there', 0) end
        if pause then pause() end
        return setfenv(assert(loadfile(path)), env)()
    end
    local wearable = function(id)
        local item = res.items[id]
        return item and item.jobs and item.slots and item.jobs[job] and item.level <= player.main_job_level
            and (not player.race_id or not item.races or item.races[player.race_id]) and (player.superior_level or 0) >= (item.superior_level or 0) or false
    end
    local read_only = setmetatable({}, {__index = function(_, name) return name:find('^get_') and windower.ffxi[name] or noop end})
    local gone = {open = function() return nil, 'not now' end, lines = function() return noop end}
    env = setmetatable({
        BIS_REPORT = {cache = cache, next = gearfit.next, ideal = gearfit.ideal or gearfit.one_job, need = pause and true or nil}, player = player, buffactive = {}, pet = {isvalid = false}, sets = {}, state = {}, empty = {name = 'empty'},
        world = {}, alliance = {}, party = {}, fellow = {}, _settings = {}, language = 'english', lua_base_path = FOLDER,
        gearswap = {res = res, extdata = extdata, slot_map = SLOT_MAP, default_slot_map = SLOTS, equippable_item_bags = {res.bags:equippable(true):extract()},
            check_wearable = wearable, require = require},
        windower = hushed({ffxi = read_only, text = quiet, prim = quiet, chat = quiet, packets = quiet, addon_path = FOLDER, windower_path = windower.windower_path,
            file_exists = windower.file_exists, dir_exists = windower.dir_exists}),
        coroutine = setmetatable({schedule = noop, sleep = noop}, {__index = coroutine}), io = gone,
        include = include, set_combine = combine, print = noop, add_to_chat = noop, texts = quiet,
        require = function(name)
            if name == 'texts' or name == 'images' then return quiet end
            if name == 'config' then return {load = function(a, b) return b or a end, save = noop, register = noop, reload = noop} end
            if path_of(name) then return include(name) end
            return require(name)
        end,
    }, {__index = _G})
    for _, name in ipairs({'equip', 'enable', 'disable', 'cancel_spell', 'change_target', 'cast_delay', 'print_set', 'send_command', 'set_language', 'show_swaps', 'debug_mode',
        'include_path', 'register_unhandled_command', 'move_spell_target', 'midaction', 'pet_midaction'}) do env[name] = noop end
    env._G = env
    return env
end

-- Runs a function that calls pause() often. Returns what it returns, or nil and the problem.
local function in_steps(fn, pause)
    local co, ok, result, more = coroutine.create(fn), nil, nil, nil
    repeat
        ok, result, more = coroutine.resume(co, coroutine.yield)
        pause()
    until not ok or coroutine.status(co) == 'dead'
    if ok then return result, more end
    return nil, tostring(result)
end

-- Reads the job file, and fills its sets the way BestInSlot does in the game. Returns the world, or nil and why not.
local function open_job(job, file, cache)
    local env
    local ok, problem = pcall(function()
        env = world(job, cache)
        env.include(file)
        if not env.BIS then env.include('BestInSlot') end -- somebody's own file
        env.get_sets()
    end)
    if ok then return env end
    return nil, 'could not read ' .. file .. '.lua: ' .. tostring(problem)
end

------------------------------------------------------------------ your gear

local function round(n, digits) local p = 10 ^ (digits or 1) return math.floor(n * p + 0.5) / p end
local function sells(item) return not (item.flags and (item.flags['No Auction'] or item.flags['No PC Trade'] or item.flags['Exclusive'])) end
local function shop() -- the tool that reads FFXIAH, if it is on
    local d = require('lib/displays').find('shopprices')
    return d and d.on and d.env and d.env.look_up_prices and d.env or nil
end
local function price_of(id) local s = shop() return s and s.known_price(id) or nil end

-- Every piece of gear you have, wherever it is: {item, bag, at, where}. Nothing while you log in or zone. Also why it could not read your storage slips, if so.
local function all_gear()
    local all, out = windower.ffxi.get_items(), {}
    if not all then return out end
    for _, bag in pairs(res.bags) do
        local key = type(bag) == 'table' and bag.en and bag.en:lower():gsub(' ', '')
        if key and key ~= 'temporary' and key ~= 'recycle' then
            for at, item in pairs(type(all[key]) == 'table' and all[key] or {}) do
                local r = type(item) == 'table' and item.id and item.id > 0 and res.items[item.id]
                if r and r.slots and r.jobs and r.ammo_type ~= 'Bait' then out[#out + 1] = {item = item, bag = key, at = at, where = bag.en} end
            end
        end
    end
    local ok, slips = pcall(function() return require('slips').get_player_items() end)
    for slip, ids in pairs(ok and slips or {}) do
        for _, id in ipairs(ids) do
            local r = res.items[id]
            if r and r.slots and r.jobs then out[#out + 1] = {item = {id = id}, bag = 'slip', at = id, where = res.items[slip].en} end
        end
    end
    table.sort(out, function(a, b) if a.bag ~= b.bag then return a.bag < b.bag end return a.at < b.at end)
    return out, not ok and tostring(slips) or nil
end

-- The names between quotes in a job file, without what is only in a comment.
local function names_in(path, out)
    local f = io.open(path, 'rb')
    if not f then return end
    local text = f:read('*a'):gsub('%-%-%[%[.-%]%]', ''):gsub('%-%-[^\n]*', '')
    f:close()
    for _, quote in ipairs({'"', "'"}) do
        for line in text:gmatch('[^\n]+') do for name in line:gmatch(quote .. '(.-)' .. quote) do out[name:lower()] = true end end
    end
end

-- For the need list: what it sells for and if it does, and a number that changes with what you own.
function gearfit.worth(id) local yes = sells(res.items[id]) return yes, yes and price_of(id) or nil end
gearfit.file_of, gearfit.path_of = file_of, path_of
local function sum_of(text, pause)
    local n = 7
    for i = 1, #text do
        n = (n * 31 + text:byte(i)) % 2147483648
        if pause and i % 1000 == 0 then pause() end
    end
    return n
end
local function read_file(path)
    local f = path and io.open(path, 'rb')
    if not f then return '' end
    local text = f:read('*a')
    f:close()
    return text or ''
end
local rules -- of the files the scores come from: an update of AutoPilot can change them. Read once, as they only count once it is loaded again
function gearfit.new_files() rules = nil end
-- pause: given when nobody waits for it, to go in small steps. In what order things are in your bags makes no difference.
function gearfit.sign(job, pause)
    if not rules then
        local n = 0
        for _, name in ipairs({'', '-Data', '-Gear', '-Need'}) do
            n = n + sum_of(read_file(FOLDER .. 'data/BestInSlot' .. name .. '.lua'), pause)
            if pause then pause() end
        end
        rules = n
    end
    local total, gear = 0, all_gear()
    for _, g in ipairs(gear) do
        local r = res.items[g.item.id]
        if r.jobs[job] then
            local more = not r.cast_delay and type(g.item.extdata) == 'string' and g.item.extdata or '' -- those with a use have a clock in it
            total = total + sum_of(g.item.id .. g.bag .. more)
            if pause then pause() end
        end
    end
    local me = windower.ffxi.get_player()
    if #gear == 0 or not me then return end
    local file = file_of(job)
    local own = sum_of(file and read_file(path_of(file)) or '', pause)
    return ('%.0f %.0f %.0f %d %d'):format(total, own, rules, me.jobs[res.jobs[job].ens] or 0, me.nation or -1)
end

------------------------------------------------------------------ the report

local run           -- the one that is busy: {job, at, of, go}
local last          -- the last report
local last_best     -- the same of //ap best
local last_problem

-- What no set has, and that beats nothing either. Not what is on a storage slip: that takes no room.
local function spare_gear(found, named, effects, least)
    local out = {}
    for _, g in ipairs(all_gear()) do
        local r, key = res.items[g.item.id], g.bag .. ' ' .. g.at
        local in_sets, gain, best = 0, 0, nil
        for job, pieces in pairs(found) do
            local p = pieces[key]
            if p then
                in_sets = in_sets + p.sets
                gain = math.max(gain, p.gain or 0)
                if p.share and (not best or p.share > best.share) then best = {share = p.share, job = job, set = p.set, now = p.now} end
            end
        end
        if g.bag ~= 'slip' and in_sets == 0 and not named[r.en:lower()] and not named[(r.enl or r.en):lower()] and gain < least then
            local what = effects(r.id)
            out[#out + 1] = {name = r.en, where = g.where, kind = (r.slots[0] or r.slots[1] or r.slots[2]) and 'weapon' or (what.vague or r.cast_time or r.cast_delay) and 'effect' or 'plain',
                share = best and math.min(100, round(best.share, 0)) or nil, job = best and best.job, set = best and best.set, now = best and best.now,
                effect = what.vague, sells = sells(r) or nil, price = sells(r) and price_of(r.id) or nil}
        end
    end
    table.sort(out, function(a, b) if a.name ~= b.name then return a.name < b.name end return a.where < b.where end)
    return out
end

-- For the need list of one job: what BIS.best says with need on. Runs in a coroutine, like check() below.
local function find_needs(jobs, pause)
    local j = jobs[1]
    local env, problem = in_steps(function(rest)
        local env = world(j.id, {}, rest)
        env.include(j.file)
        if not env.BIS then env.include('BestInSlot') end
        env.get_sets()
        return env
    end, pause)
    if not env then return {job = j.name, problem = 'could not read ' .. j.file .. '.lua: ' .. problem} end
    local built, why = in_steps(env.BIS.build, pause)
    if not built then return {job = j.name, problem = why and 'could not fill the sets: ' .. why or 'you have too little gear for this job'} end
    local rows, sections = in_steps(env.BIS.best, pause)
    if not rows then return {job = j.name, problem = 'could not look at the sets: ' .. sections} end
    local weapons, odd = {}, {}
    for id in pairs(env.BIS.no_weapon) do weapons[#weapons + 1] = res.items[id].en end
    for name, where in pairs(env.BIS.unknown) do odd[#odd + 1] = ('"%s" in sets.%s'):format(name, where) end
    table.sort(weapons)
    table.sort(odd)
    return {job = j.name, rows = rows, sections = sections, weapons = weapons, odd = odd}
end

-- For //ap best. Runs in a coroutine, like check() below.
local function find_best(jobs, pause)
    local cache, out = {}, json.list({})
    for i, j in ipairs(jobs) do
        run.job, run.at = j.name, i
        pause()
        local row = {job = j.name, file = j.file .. '.lua', rows = json.list({})}
        out[#out + 1] = row
        local env, problem = open_job(j.id, j.file, cache)
        pause()
        if env then
            local ok, built = pcall(env.BIS.build)
            if not ok then problem = 'could not fill the sets: ' .. tostring(built)
            elseif not built then problem = 'you have too little gear for this job' end
        end
        pause()
        if not problem then
            local rows, why = in_steps(env.BIS.best, pause)
            if not rows then problem = 'could not make the sets: ' .. why end
            for k, r in ipairs(rows or {}) do
                r.sets, r.gear, r.fetch, r.look = json.list(r.sets), json.list(r.gear), json.list(r.fetch), json.list(r.look)
                for _, s in ipairs(r.sets) do s.gain, s.path = s.gain and round(s.gain), json.list(s.path) end
                r.cost = r.cost and round(r.cost)
                r.next = r.next and json.list(r.next)
                r.get, r.swap = r.get and json.list(r.get), r.swap and json.list(r.swap)
                for _, list in ipairs({r.get or {}, r.swap or {}}) do
                    for _, x in ipairs(list) do x.gain, x.augments = round(x.gain), x.augments and json.list(x.augments) end
                end
                if r.ideal then
                    r.ideal.percent, r.ideal.gear = round(r.ideal.percent, 0), json.list(r.ideal.gear)
                    for _, x in ipairs(r.ideal.gear) do x.augments = x.augments and json.list(x.augments) end
                end
                for _, x in ipairs(r.fetch) do x.gain = round(x.gain) end
                for _, g in ipairs(r.gear) do g.augments = g.augments and json.list(g.augments) end
                row.rows[k] = r
            end
        end
        row.problem = problem
    end
    return {character = windower.ffxi.get_player().name, made = os.date('%Y-%m-%d %H:%M'), jobs = out}
end

-- Runs in a coroutine. pause() gives the game its turn. It must not be called inside a pcall: Lua can't stop there.
local function check(jobs, pause)
    local cache, found, named, out, effects, least = {}, {}, {}, json.list({}), nil, nil
    names_in(FOLDER .. 'data/AutoGear.lua', named)
    for i, j in ipairs(jobs) do
        run.job, run.at = j.name, i
        pause()
        local row = {job = j.name, file = j.file .. '.lua', sets = 0, swaps = json.list({}), fetch = json.list({})}
        out[#out + 1] = row
        names_in(path_of(j.file), named)
        local env, problem = open_job(j.id, j.file, cache)
        pause()
        if env then
            local ok, built = pcall(env.BIS.build)
            if not ok then problem = 'could not fill the sets: ' .. tostring(built)
            elseif not built then problem = 'you have too little gear for this job' end
        end
        pause()
        if not problem then
            effects = env.BIS.effects
            local result, why = in_steps(env.BIS.fit, pause)
            if result then
                row.sets, found[j.name], least = result.sets, result.pieces, result.least
                for k, s in ipairs(result.swaps) do
                    row.swaps[k] = {slot = s.slot, use = s.use, now = s.now, gain = round(s.gain), sets = json.list(s.sets), away = s.away, check = s.check}
                end
                for k, x in ipairs(result.fetch) do row.fetch[k] = x end
                if result.sets == 0 then problem = 'its sets have other names than the ones here, so they could not be scored' end
            else problem = 'could not score the sets: ' .. why end
        end
        row.problem = problem
    end
    return {character = windower.ffxi.get_player().name, made = os.date('%Y-%m-%d %H:%M'), jobs = out, whole = jobs.whole or nil,
        spare = jobs.whole and effects and json.list(spare_gear(found, named, effects, least)) or nil}
end

local function count(report)
    local swaps, fetch = 0, 0
    for _, j in ipairs(report.jobs) do swaps, fetch = swaps + #j.swaps, fetch + #j.fetch end
    return swaps, fetch
end
local function sets_text(sets) return table.concat(sets, ', ', 1, math.min(#sets, 4)) .. (#sets > 4 and (' and %d more'):format(#sets - 4) or '') end

-- The report as text, to read or to hand to somebody.
local function as_text(report)
    local L = {'Where your gear fits: ' .. report.character .. ', ' .. report.made, '',
        'The numbers are how much higher a set scores with that one piece changed. They are an estimate from the stats on the gear, not a damage test.',
        'LOOK FIRST means the piece it replaces does something the numbers leave out.'}
    for _, j in ipairs(report.jobs) do
        L[#L + 1] = ''
        L[#L + 1] = ('=== %s (%s, %d different sets) ==='):format(j.job, j.file, j.sets)
        if j.problem then L[#L + 1] = 'Not checked: ' .. j.problem end
        for _, s in ipairs(j.swaps) do
            L[#L + 1] = ('+%.1f%%  %s: %s instead of %s%s'):format(s.gain, (s.slot:gsub('_', ' ')), s.use, s.now, s.away and ' (it is in your ' .. s.away .. ')' or '')
            L[#L + 1] = '        in ' .. sets_text(s.sets)
            if s.check then L[#L + 1] = '        LOOK FIRST: ' .. s.now .. ' has ' .. s.check end
        end
        if #j.swaps == 0 and not j.problem then L[#L + 1] = 'Nothing you own scores higher than what is in these sets.' end
        for _, x in ipairs(j.fetch) do L[#L + 1] = ('Your file names %s, but it is in your %s.'):format(x.name, x.where) end
    end
    if report.spare then
        for _, part in ipairs({{'plain', 'Gear that is in no set'}, {'effect', 'In no set, but it does something the numbers leave out'}, {'weapon', 'Weapons, shields, grips and instruments that no file names (these are not scored)'}}) do
            L[#L + 1] = ''
            L[#L + 1] = '=== ' .. part[2] .. ' ==='
            for _, x in ipairs(report.spare) do
                if x.kind == part[1] then
                    L[#L + 1] = ('%s, %s'):format(x.name, x.where) .. (part[1] ~= 'weapon' and x.share and ('. Closest: %d%% as good as %s in %s %s'):format(x.share, x.now, x.job, x.set) or '')
                        .. (x.effect and '. ' .. x.effect or '') .. (x.price and ('. Sells for about %d'):format(x.price) or '')
                end
            end
        end
    end
    return table.concat(L, '\r\n') .. '\r\n'
end

local function quoted(text) -- as the job files have it
    text = text:gsub('\\', '\\\\')
    if text:find('"', 1, true) then return "'" .. text:gsub("'", "\\'") .. "'" end
    return '"' .. text .. '"'
end
local function set_name(path)
    local out = 'sets'
    for _, name in ipairs(path) do out = out .. (name:find('^[%a_][%w_]*$') and '.' .. name or '[' .. quoted(name) .. ']') end
    return out
end

-- The best sets of one job, to read and to copy into its job file.
local function as_lua(report, j)
    local L = {('-- The best sets %s can make for %s, by AutoPilot (//ap best), %s.'):format(report.character, j.job, report.made),
        '-- Nothing loads this file. Copy the sets you like into ' .. j.file .. '. Weapons, shields and instruments are not in it: they are not scored.',
        '-- The scores are estimates from the stats on the gear, with the weights in BestInSlot-Data.lua.'}
    if j.problem then L[#L + 1] = '-- Not made: ' .. j.problem end
    for _, r in ipairs(j.rows) do
        L[#L + 1] = ''
        L[#L + 1] = '-- ' .. r.label .. '. In all: ' .. r.total
        if r.pdt then L[#L + 1] = ('-- Damage taken: -%d%% physical, -%d%% magic%s'):format(r.pdt, r.mdt, math.min(r.pdt, r.mdt) < 50 and '. You have no gear for the full 50%' or '') end
        if r.hit then L[#L + 1] = ('-- Accuracy + 3/4 DEX: %d of the %d for a 95%% hit rate'):format(r.hit, r.hit_goal) end
        if r.haste and r.haste < 25 then L[#L + 1] = ('-- Only %d%% haste: you have no gear for the full 25%%'):format(r.haste) end
        for i, s in ipairs(r.sets) do
            if i > 1 or s.missing or s.gain then
                L[#L + 1] = '-- ' .. set_name(s.path) .. (s.missing and ' is not in your file yet' or s.gain and (s.gain < 0.05 and ': yours is as good' or (': scores %.1f%% higher than yours'):format(s.gain)) or '')
            end
        end
        L[#L + 1] = set_name(r.sets[1].path) .. ' = {'
        for _, g in ipairs(r.gear) do
            local item = quoted(g.name)
            if g.augments then
                local list = {}
                for i, a in ipairs(g.augments) do list[i] = quoted(a) end
                item = ('{ name = %s, augments = { %s } }'):format(item, table.concat(list, ', '))
            end
            L[#L + 1] = ('    %s = %s,%s'):format(g.slot, item, (g.stats ~= '' or g.now) and ' --~ ' .. g.stats .. (g.now and ' (now ' .. g.now .. ')' or '') or '')
        end
        L[#L + 1] = '}'
        if r.ideal then
            local parts = {}
            for i, g in ipairs(r.ideal.gear) do parts[i] = g.name .. (g.have and '' or '*') end
            L[#L + 1] = ('-- This is at %d%% of the best there is (* = to get or upgrade): %s'):format(r.ideal.percent, table.concat(parts, ', '))
        end
        for i, x in ipairs(r.get or {}) do
            if i <= 3 then L[#L + 1] = ('-- To get: %s%s would add %.1f%%'):format(x.name, x.from and ' (' .. x.from .. ')' or '', x.gain) end
        end
        for _, x in ipairs(r.look) do L[#L + 1] = ('-- Look first: %s has %s'):format(x.name, x.why) end
        for _, x in ipairs(r.fetch) do L[#L + 1] = ('-- %s in your %s would add %.1f%%'):format(x.name, x.where, x.gain) end
    end
    return table.concat(L, '\r\n') .. '\r\n'
end

-- What to get, from the best sets of all jobs in the report: the pieces that help the most sets by the most.
local function upgrades(report)
    local by_piece, out = {}, json.list({})
    for _, j in ipairs(report.jobs) do
        local alike = {} -- a job with many weapon skill sets doesn't need gear for them more than one with a few
        for _, r in ipairs(j.rows) do alike[r.group] = (alike[r.group] or 0) + 1 end
        for _, r in ipairs(j.rows) do
            for _, list in ipairs({r.get or {}, r.swap or {}}) do for _, x in ipairs(list) do
                local p = by_piece[x.id]
                if not p then
                    local item = res.items[x.id]
                    p = {id = x.id, name = x.name, from = x.from, own = x.own, away = x.away, swap = x.swap, slot = x.slot, total = 0, sets = 0, best = 0, jobs = json.list({}), price = sells(item) and price_of(x.id) or nil, sells = sells(item) or nil}
                    by_piece[x.id], out[#out + 1] = p, p
                end
                p.total, p.sets = p.total + math.min(x.gain, 5) * r.importance / math.sqrt(alike[r.group]), p.sets + 1
                if p.jobs[#p.jobs] ~= j.job then p.jobs[#p.jobs + 1] = j.job end
                if x.gain > p.best then p.best, p.where, p.stats, p.now, p.augments = x.gain, j.job .. ' ' .. r.label, x.stats, x.now, x.augments end
            end end
        end
    end
    table.sort(out, function(a, b) if a.total ~= b.total then return a.total > b.total end return a.name < b.name end)
    return out
end
-- What is on a storage slip or in a bag you can't wear from, and beats what is in the sets
local function to_take_out(report)
    local by_piece, out = {}, json.list({})
    for _, j in ipairs(report.jobs) do
        local alike = {}
        for _, r in ipairs(j.rows) do alike[r.group] = (alike[r.group] or 0) + 1 end
        for _, r in ipairs(j.rows) do
            for _, x in ipairs(r.fetch) do
                local p = by_piece[x.id]
                if not p then
                    p = {id = x.id, name = x.name, where = x.where, total = 0, sets = 0, best = 0, jobs = json.list({})}
                    by_piece[x.id], out[#out + 1] = p, p
                end
                p.total, p.sets = p.total + math.min(x.gain, 5) * r.importance / math.sqrt(alike[r.group]), p.sets + 1
                if p.jobs[#p.jobs] ~= j.job then p.jobs[#p.jobs + 1] = j.job end
                if x.gain > p.best then p.best, p.set, p.stats, p.now = x.gain, j.job .. ' ' .. r.label, x.stats, x.now end
            end
        end
    end
    table.sort(out, function(a, b) if a.total ~= b.total then return a.total > b.total end return a.name < b.name end)
    return out
end

local function upgrades_text(report)
    local L = {'What to get next: ' .. report.character .. ', ' .. report.made, '',
        'Compared with the best gear in the game, from the list in gearswap/data/BestInSlot-Gear.lua. The pieces that help the most jobs by the most come first, and sets for hitting and weapon skills count for more.',
        'The numbers are how much higher a set scores with that one piece in it, at its top augments. They are an estimate from the stats on the gear, not a damage test.',
        'Weapons, shields and instruments are not scored.'}
    for _, j in ipairs(report.jobs) do
        local sum, n, low = 0, 0, nil
        for _, r in ipairs(j.rows) do
            if r.ideal then
                sum, n = sum + r.ideal.percent, n + 1
                if not low or r.ideal.percent < low.ideal.percent then low = r end
            end
        end
        if n > 0 then L[#L + 1] = (j == report.jobs[1] and '\r\n' or '') .. ('%s: your sets are at %d%% of the best there is. Furthest behind: %s, %d%%'):format(j.job, sum / n + .5, low.label, low.ideal.percent) end
    end
    L[#L + 1] = ''
    L[#L + 1] = '=== Put away, and worth moving to a wardrobe ==='
    for n, p in ipairs(report.take_out) do
        L[#L + 1] = ('%d. %s, in your %s'):format(n, p.name, p.where)
        L[#L + 1] = ('       %d %s on %s. Most in %s: +%.1f%%%s. %s'):format(p.sets, p.sets == 1 and 'set' or 'sets', table.concat(p.jobs, ' '), p.set, p.best, p.now and ' over ' .. p.now or '', p.stats)
    end
    if #report.take_out == 0 then L[#L + 1] = 'Nothing. What you wear already is as good or better.' end
    for _, part in ipairs({'own', 'get', 'swap'}) do
        L[#L + 1] = ''
        L[#L + 1] = part == 'own' and '=== You have it, but it is put away, or not at its top rank or with these augments ===' or part == 'get' and '=== To get ==='
            or '=== You can only have one of these, and took another. Changing loses what that one does in your other sets ==='
        local n = 0
        for _, p in ipairs(report.upgrades) do
            if (p.swap and 'swap' or p.own and 'own' or 'get') == part and n < 60 then
                n = n + 1
                L[#L + 1] = ('%d. %s%s%s%s'):format(n, p.name, p.swap and ' instead of ' .. p.swap or '', p.from and ' (' .. p.from .. ')' or '', (p.away and ', in your ' .. p.away or '') .. (p.price and (', sells for about %d'):format(p.price) or p.sells and not p.own and ', can be bought' or ''))
                L[#L + 1] = ('       %d %s on %s. Most in %s: +%.1f%%%s. %s'):format(p.sets, p.sets == 1 and 'set' or 'sets', table.concat(p.jobs, ' '), p.where, p.best, p.now and ' over ' .. p.now or '', p.stats)
                if p.augments then L[#L + 1] = '       with ' .. table.concat(p.augments, ', ') end
            end
        end
        if n == 0 then L[#L + 1] = 'Nothing.' end
    end
    return table.concat(L, '\r\n') .. '\r\n'
end

-- Also for tools/best_sets.py, which makes the jobs side by side
function gearfit.what_to_get(report)
    report.upgrades, report.take_out = upgrades(report), to_take_out(report)
    return upgrades_text(report)
end

function gearfit.write(name, text)
    windower.create_dir(windower.addon_path .. 'exports')
    local f = io.open(windower.addon_path .. 'exports/' .. name, 'wb')
    if not f then return false end
    f:write(text)
    f:close()
    return true
end

local write = gearfit.write
-- Whether you wait for a run. The need list also makes some nobody asked for
local function waited_for(calm) return not calm or select(2, calm()) == true end
function gearfit.busy() return run ~= nil end
local function stop_run() -- the one that is busy. A quiet one says so to the need list, which tries again later
    local was = run
    run = nil
    if was and was.calm and was.failed then was.failed() end
end

-- Starts it. only is a job like WAR, or nil for all. done(report) or failed(problem) is called later. best: make sets, not the fit report, and 'use' when they go straight into the job files.
-- calm: a function, for the need list. It says whether it may go on now, and whether you wait for it. If not, it goes slower.
-- Returns why it can't start.
function gearfit.start(only, done, failed, best, calm)
    local me = windower.ffxi.get_player()
    if not me then return 'Log in first' end
    if run and (waited_for(run.calm) or not waited_for(calm)) then return 'It is still checking your gear' end
    if #all_gear() == 0 then return 'Your bags are still loading. Try again in a moment' end
    stop_run()
    local jobs = {whole = not only}
    for id = 1, 22 do
        local name = res.jobs[id].ens
        if (me.jobs[name] or 0) > 0 and (not only or only:upper() == name) then
            local file = file_of(id)
            if file then jobs[#jobs + 1] = {id = id, name = name, file = file} end
        end
    end
    if #jobs == 0 then return only and 'There is no job file for ' .. only:upper() or 'There are no job files' end
    -- against the best there is only for one job: in the game that takes a minute or two for each
    run = {at = 1, of = #jobs, job = jobs[1].name, calm = calm, failed = failed}
    if not calm then last_problem = nil end
    gearfit.one_job = best == true and only ~= nil
    local mine = run
    local work = coroutine.create(best == 'need' and find_needs or best and find_best or check)
    local function step()
        if run ~= mine then return end
        local go, quick = true, not calm
        if calm then go, quick = calm() end
        if not go then return coroutine.schedule(step, 1) end
        local till = os.clock() + (quick and BUDGET or QUIET_BUDGET)
        repeat
            local ok, result = coroutine.resume(work, jobs, coroutine.yield)
            if not ok then
                run = nil
                if not calm then last_problem = tostring(result) end
                return failed and failed(tostring(result))
            elseif coroutine.status(work) == 'dead' then
                run = nil
                if best == 'need' then return done(result) end
                if best then
                    last_best = result
                    local file, text = result.character .. (only and '_' .. only:upper() or '') .. '_upgrades.txt', gearfit.what_to_get(result)
                    if #result.upgrades > 0 and write(file, text) then result.upgrades_file = file end
                    for _, j in ipairs(result.jobs) do
                        local name = result.character .. '_' .. j.job .. '_best_sets.lua'
                        if #j.rows > 0 and write(name, as_lua(result, j)) then j.written = name end
                    end
                    return done and done(result)
                end
                last = result
                result.file = result.character .. (only and '_' .. only:upper() or '') .. '_gear_fit.txt'
                if not write(result.file, as_text(result)) then result.file = nil end
                return done and done(result)
            end
        until os.clock() >= till
        coroutine.schedule(step, 0.03)
    end
    coroutine.schedule(step, 0)
end

gearfit.stop = stop_run

local last_used -- what the last change to your job files did, for the page
local ROUNDS = 3 -- a set can be made of another one that changed, so it looks again

local function job_named(job)
    for id = 1, 22 do if res.jobs[id].ens == tostring(job):upper() then return id end end
end

-- Puts the best sets in the job file, after it saved the file as it was. job is like WAR, or nil for all. Returns why it can't start.
function gearfit.use(job, say)
    local before, changed = {}, {}
    local problems, total, round = json.list({}), 0, 0
    local function tell(text) last_used = {text = text, made = os.date('%H:%M')} say(text) end
    local function finish()
        local files = 0
        for _ in pairs(before) do files = files + 1 end
        if total == 0 and #problems == 0 then return tell('Nothing to change: your sets are already as good, or have a purpose a score does not know') end
        local text = total == 0 and 'Nothing was changed' or ('Changed %d sets in %d job file%s. Your old version%s in AutoPilot/backup/gearswap. //ap gs reload uses the new sets, //ap best undo %s puts the old ones back')
            :format(total, files, files == 1 and '' or 's', files == 1 and ' is' or 's are', job and job:lower() or '<job>')
        tell(text .. (#problems > 0 and '. ' .. table.concat(problems, '. ') or ''))
    end
    local function go()
        round = round + 1
        return gearfit.start(job, function(report)
            local owned, again = {}, false
            for _, g in ipairs(all_gear()) do
                local r = res.items[g.item.id]
                if g.bag ~= 'slip' then owned[r.en:lower()], owned[r.enl:lower()] = true, true end
            end
            for _, j in ipairs(report.jobs) do
                local path = path_of(j.file)
                if j.problem then if round == 1 then problems[#problems + 1] = j.job .. ': ' .. j.problem end
                elseif path then
                    local names, copy = setwriter.use(path, j.rows, owned, before[j.job])
                    if not names then problems[#problems + 1] = j.job .. ': ' .. copy
                    elseif #names > 0 then
                        before[j.job], again = copy, true
                        changed[j.job] = changed[j.job] or {}
                        for _, name in ipairs(names) do if not changed[j.job][name] then changed[j.job][name], total = true, total + 1 end end
                    end
                end
            end
            if again and round < ROUNDS and not go() then return end
            finish()
        end, function(why) problems[#problems + 1] = why finish() end, 'use')
    end
    last_used = nil
    return go()
end

-- Puts the version from before back. Returns why it can't.
function gearfit.undo(job, say)
    local id = job_named(job)
    if not windower.ffxi.get_player() then return 'Log in first' end
    if not id then return 'Say which job, like //ap best undo war' end
    if run then return 'It is still checking your gear' end
    local file = file_of(id)
    if not file then return 'There is no job file for ' .. job:upper() end
    local copy, why = setwriter.undo(path_of(file))
    if not copy then return job:upper() .. ': ' .. why end
    local text = ('%s is back to how it was: %s. The one you had now is saved too. //ap gs reload uses it'):format(file .. '.lua', copy)
    last_used = {text = text, made = os.date('%H:%M')}
    say(text)
end

local exported -- what the export said last, for the page
-- For the page.
function gearfit.state() return {busy = run and not run.calm and {job = run.job, at = run.at, of = run.of} or nil, problem = last_problem, report = last, best = last_best, used = last_used, exported = exported} end

------------------------------------------------------------------ the export

-- The game has a picture of each element in its texts
local ELEMENTS = {[0] = 'Fire', 'Ice', 'Wind', 'Earth', 'Lightning', 'Water', 'Light', 'Dark'}
local function plain(text) return (text:gsub('\238\128([\128-\135])', function(c) return ELEMENTS[c:byte() - 128] end)) end
local function link(name) return (name:gsub(' ', '_'):gsub("'", '%%27')) end

local function export_table()
    local me, info = windower.ffxi.get_player(), windower.ffxi.get_info()
    local env = world(me.main_job_id, {})
    env.include('AutoGear')
    env.include('BestInSlot')
    local used = {}
    for _, j in ipairs(last and last.jobs or {}) do
        for _, s in ipairs(j.swaps) do used[s.use] = used[s.use] or {} table.insert(used[s.use], ('%s %s instead of %s'):format(j.job, s.slot, s.now)) end
    end
    local items = json.list({})
    for i, g in ipairs(all_gear()) do
        local r = res.items[g.item.id]
        local copy, what = env.BIS.read_copy(g.item, g.bag, g.at), env.BIS.effects(r.id)
        local stats, slots, jobs, augments = {}, json.list({}), json.list({}), json.list({})
        for stat, value in pairs(copy.stats) do stats[stat] = round(value, 2) end
        for id = 0, 15 do if r.slots[id] then slots[#slots + 1] = SLOTS[id] end end
        for id = 1, 22 do if r.jobs[id] then jobs[#jobs + 1] = res.jobs[id].ens end end
        for _, a in ipairs(copy.augments or {}) do if a ~= 'none' then augments[#augments + 1] = tostring(a) end end
        local text = res.item_descriptions[r.id]
        local row = {id = r.id, name = r.en, full_name = r.enl, bag = g.where, level = r.level, item_level = r.item_level, slots = slots, jobs = jobs,
            augments = augments, rank = copy.rank, path = copy.path, stats = stats, text = text and plain(text.en) or nil, other_effects = what.vague, better_in = used[r.en] and json.list(used[r.en]) or nil,
            bg_wiki = 'https://www.bg-wiki.com/ffxi/' .. link(r.en)}
        if sells(r) then row.ffxiah, row.price = 'https://www.ffxiah.com/item/' .. r.id, price_of(r.id) end
        items[i] = row
    end
    local levels = {}
    for job, level in pairs(me.jobs or {}) do levels[job] = level end
    return {character = me.name, server = res.servers[info.server] and res.servers[info.server].en or nil, made = os.date('%Y-%m-%d %H:%M'), job_levels = levels, superior_level = me.superior_level, nation = me.nation, race = (windower.ffxi.get_mob_by_target('me') or {}).race, gear = items}
end

local exporting = false
-- Writes exports/NAME_gear.json, and again when it looked up what your gear sells for. say(text) tells how it goes. Returns why it can't start.
function gearfit.export(tell)
    local function say(text) exported = text tell(text) end
    if not windower.ffxi.get_player() then return 'Log in first' end
    if exporting then return 'It is still reading prices' end
    local gear = all_gear()
    if #gear == 0 then return 'Your bags are still loading. Try again in a moment' end
    local function save(again)
        exporting = false
        if not windower.ffxi.get_player() then return end
        local ok, data = pcall(export_table)
        if not ok then say('Could not save your gear: ' .. tostring(data)) return end
        local name = data.character .. '_gear.json'
        if not write(name, json.encode(data)) then say('Could not write the file') return end
        if again then return say('Added the prices to AutoPilot/exports/' .. name) end
        local bags, slips, seen = 0, 0, {}
        for _, x in ipairs(data.gear) do
            if x.bag:find('^Storage Slip') then slips = slips + 1 elseif not seen[x.bag] then seen[x.bag], bags = true, bags + 1 end
        end
        say(('Saved %d pieces of gear in AutoPilot/exports/%s: %d from %d bags and %d on storage slips'):format(#data.gear, name, #data.gear - slips, bags, slips))
        local _, problem = all_gear()
        if problem then say('Your storage slips could not be read, so what is on them is missing: ' .. problem) end
        return true
    end
    local ids, seen = {}, {}
    for _, g in ipairs(gear) do
        if not seen[g.item.id] and sells(res.items[g.item.id]) then ids[#ids + 1], seen[g.item.id] = g.item.id, true end
    end
    local tool = shop()
    local left = tool and tool.look_up_prices(ids) or 0
    if not save() or left == 0 then return end -- the gear at once, the prices when they are there
    exporting = true
    say(('Reading %d prices from FFXIAH to add to it. About %d seconds'):format(left, left * 2))
    local till = os.clock() + PRICE_PATIENCE
    local function wait()
        local now = shop()
        if now and now.prices_left() > 0 and os.clock() < till then return coroutine.schedule(wait, 1) end
        save(true)
    end
    coroutine.schedule(wait, 1)
end

-- //ap best, //ap best war, //ap best use war and //ap best undo war
function gearfit.best(job, say, which)
    if job == 'use' then
        if not which then return say('Say which job, like //ap best use war, or //ap best use all. It saves your old file first') end
        local whole = which:lower() == 'all'
        local problem = gearfit.use(not whole and which or nil, say)
        return say(problem or 'Making the best sets for ' .. (whole and 'all your jobs' or which:upper()) .. ' and putting them in the job file. It saves your old one first')
    elseif job == 'undo' then
        local problem = gearfit.undo(which or '', say)
        return problem and say(problem)
    end
    local problem = gearfit.start(job, function(report)
        local made, better = 0, 0
        for _, j in ipairs(report.jobs) do
            for _, r in ipairs(j.rows) do
                made = made + 1
                for _, s in ipairs(r.sets) do if (s.gain or 0) >= 2 then better = better + 1 end end
            end
        end
        say(('Made %d best sets. %d sets in your job files can be better. See the Gear page in //ap ui, or AutoPilot/exports/%s_%s_best_sets.lua%s')
            :format(made, better, report.character, job and job:upper() or 'JOB', report.upgrades_file and '. What to get next is in ' .. report.upgrades_file or ''))
    end, function(why) say('Could not make your best sets: ' .. why) end, true)
    say(problem or job and 'Making the best sets for ' .. job:upper() or 'Making the best sets for all your jobs. This takes some minutes, and you can go on playing')
end

-- //ap fit and //ap fit war
function gearfit.command(job, say)
    local problem = gearfit.start(job, function(report)
        local swaps, fetch = count(report)
        say(('%d swaps to look at%s%s. See the Gear page in //ap ui%s'):format(swaps, report.spare and (', %d pieces in no set'):format(#report.spare) or '',
            fetch > 0 and (', %d to move to a wardrobe'):format(fetch) or '', report.file and ', or AutoPilot/exports/' .. report.file or ''))
    end, function(why) say('Could not check your gear: ' .. why) end)
    say(problem or job and 'Checking your gear for ' .. job:upper() or 'Checking your gear against your job files. You can go on playing')
end

return gearfit
