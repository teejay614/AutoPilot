-- The //ap commands that change your magic: cure, cura, waltz, blue, songs, rolls, geo, runes, dispel, status, buff, burst, debuff, raise, helper
-- and default. Each is a function of (args, a2, cmd), like the others in AutoPilot.lua, which hands them on to here.
-- setup() gives what they need from AutoPilot.lua, and puts them in its table of commands.
-- The profile and whether Auto is on change, so those are asked for each time.
local json = require('lib/json')
local magic = require('lib/magic')
local spells = require('lib/spells')
local profiles = require('lib/profile')
local mc = {}
local C = {} -- by command word
mc.commands = C

local given, say, save, on_off, pick, name_and_state, set
function mc.setup(g, commands)
    given, say, save, on_off, pick, name_and_state, set = g, g.say, g.save, g.on_off, g.pick, g.name_and_state, g.set
    for word, f in pairs(C) do commands[word] = f end
end

function C.cure(args, a2, cmd)
    local profile, on = given.profile(), given.on()
    local c, who = profile.magic.cures, profile.magic.who
    local n = tonumber(args[#args])
    if (a2 == 'hp' or a2 == 'danger') and n then c[a2 == 'hp' and 'hpp' or 'danger'] = n
    elseif a2 == 'group' then
        local a3 = args[3] and args[3]:lower()
        if a3 == 'hp' and n then c.group_hpp = n elseif a3 == 'over' and n then c.group_over = n elseif n then c.group, c.group_count = true, n
        else
            local now = on_off(a3, c.group)
            if now == nil then return say('Use //ap cure group on, off, 3, hp 70 or over 50') end
            c.group = now
        end
    elseif a2 == 'over' and n then c.over = n
    elseif a2 == 'alliance' and n then c.ally_hpp = n
    elseif a2 == 'top' then
        if args[3] and args[3]:lower() == 'mp' and n then c.top_mpp = n elseif n then c.top, c.top_hpp = true, n
        else
            local now = on_off(args[3] and args[3]:lower(), c.top)
            if now == nil then return say('Use //ap cure top on, off, 90 or mp 50') end
            c.top = now
        end
    elseif a2 == 'first' and args[3] then
        if args[3]:lower() == 'hp' and n then c.first_hpp = n
        else
            local had
            for i, v in ipairs(c.first) do if v:lower() == args[3]:lower() then had = i end end
            if had then table.remove(c.first, had) else c.first[#c.first + 1] = args[3] end
        end
    elseif a2 == 'use' and args[3] then
        local name, state = name_and_state(args, 3)
        local all = {}
        for _, kind in ipairs({spells.cures, spells.curagas}) do for x in pairs(kind) do all[#all + 1] = x end end
        table.sort(all)
        name = pick(all, name, function(x) return x end)
        if not name then return say('Use the name of a cure, like //ap cure use cure vi off') end
        local had
        for i, v in ipairs(c.skip) do if v == name then had = i end end
        local use = on_off(state, had ~= nil)
        if use and had then table.remove(c.skip, had) elseif not use and not had then c.skip[#c.skip + 1] = name end
    elseif a2 == 'who' and args[3] then
        local key = pick({'me', 'players', 'trusts', 'alliance'}, args[3], function(x) return x end)
        if not key then return say('Use me, players, trusts or alliance') end
        local now = on_off(args[4] and args[4]:lower(), who[key])
        if now == nil then return say('Use //ap cure who ' .. key .. ' on or off') end
        who[key] = now
    elseif a2 and a2 ~= 'on' and a2 ~= 'off' then return say('Type //ap help cure')
    else c.on = on_off(a2, c.on) end
    profile.magic = profiles.magic(profile.magic)
    c, who = profile.magic.cures, profile.magic.who
    local names = {}
    for _, k in ipairs({'me', 'players', 'trusts', 'alliance'}) do if who[k] then names[#names + 1] = k end end
    say(('Cures %s: below %d%% HP, in danger below %d%%. Curaga %s. For: %s'):format(c.on and 'ON' or 'OFF', c.hpp, c.danger,
        c.group and ('when %d are below %d%%'):format(c.group_count, c.group_hpp) or 'OFF', #names > 0 and table.concat(names, ', ') or 'nobody'))
    say(('Top up %s. Alliance below %d%%. First, below %d%%: %s. Not using: %s'):format(c.top and ('below %d%%, while MP is over %d%%'):format(c.top_hpp, c.top_mpp) or 'OFF', c.ally_hpp, c.first_hpp, #c.first > 0 and table.concat(c.first, ', ') or 'nobody', #c.skip > 0 and table.concat(c.skip, ', ') or 'none'))
    if c.on and not on then say('Auto is off. Cures start once you turn it on') end
    save()
end
C.cures = C.cure
C.heal = C.cure
function mc.heal_kind(args, a2, cmd) -- cura, waltz, blue
    local profile, on = given.profile(), given.on()
    local K, c = magic.heal.KINDS[cmd], profile.magic[cmd]
    local n, a3 = tonumber(args[#args]), args[3] and args[3]:lower()
    if (a2 == 'hp' or a2 == 'danger' or a2 == 'over') and n and K.single then c[a2 == 'hp' and 'hpp' or a2] = n
    elseif (a2 == 'hp' or a2 == 'over' or tonumber(a2)) and n and not K.single then c[a2 == 'hp' and 'group_hpp' or a2 == 'over' and 'group_over' or 'group_count'] = n
    elseif a2 == 'group' and K.single then
        if a3 == 'hp' and n then c.group_hpp = n elseif a3 == 'over' and n then c.group_over = n elseif n then c.group, c.group_count = true, n
        else
            local now = on_off(a3, c.group)
            if now == nil then return say('Use //ap ' .. cmd .. ' group on, off, 3, hp 70 or over 50') end
            c.group = now
        end
    elseif a2 == 'misery' and not K.single then
        local now = on_off(a3, c.misery)
        if now == nil then return say('Use //ap cura misery on or off') end
        c.misery = now
    elseif a2 == 'use' and a3 then
        local name, state = name_and_state(args, 3)
        name = pick(magic.heal.names(cmd), name, function(x) return x end)
        if not name then return say('Use one of ' .. table.concat(magic.heal.names(cmd), ', ')) end
        local had
        for i, v in ipairs(c.skip) do if v == name then had = i end end
        local use = on_off(state, had ~= nil)
        if use and had then table.remove(c.skip, had) elseif not use and not had then c.skip[#c.skip + 1] = name end
    elseif a2 and a2 ~= 'on' and a2 ~= 'off' then return say('Type //ap help ' .. cmd)
    else c.on = on_off(a2, c.on) end
    profile.magic = profiles.magic(profile.magic)
    c = profile.magic[cmd]
    local several = ('when %d near you are below %d%%'):format(c.group_count, c.group_hpp)
    say(('%s %s: %s. Not using: %s'):format(K.title, c.on and 'ON' or 'OFF', K.single and ('below %d%% HP, in danger below %d%%. For several: %s'):format(c.hpp, c.danger, c.group and several or 'OFF')
        or several .. (c.misery and ', only with Afflatus Misery' or ''), #c.skip > 0 and table.concat(c.skip, ', ') or 'none'))
    if c.on and not on then say('Auto is off. It starts once you turn it on') end
    save()
end
function mc.role_command(args, a2, cmd) -- songs, rolls, geomancy, runes, dispel
    local profile, on = given.profile(), given.on()
    local text, problem = magic.roles.command(magic.roles.COMMANDS[cmd], args, profile.magic, on_off, pick)
    if problem then return say(problem) end
    profile.magic = profiles.magic(profile.magic)
    for _, line in ipairs(magic.roles.about(profile.magic, magic.roles.COMMANDS[cmd])) do say(line) end
    if text then say(text) end
    save()
end
function C.default(args, a2, cmd)
    local profile, on = given.profile(), given.on()
    local what = a2 and a2 ~= 'all' and pick(profiles.RESETS, ({status = 'removal', priorities = 'order', cure = 'cures', buff = 'buffs', debuff = 'debuffs'})[a2] or a2, function(x) return x end)
    if not a2 or a2 ~= 'all' and not what then return say('Use //ap default cures, cura, waltz, blue, status, buffs, debuffs, songs, rolls, geo, order or all') end
    for _, x in ipairs(what and {what} or profiles.RESETS) do profiles.reset(profile, x) end
    say((what and a2 or 'Healing, status, buffs, debuffs, songs, rolls, geomancy and order') .. ' back to default. What you have picked stays')
    save()
end
C.defaults = C.default
function C.status(args, a2, cmd)
    local profile, on = given.profile(), given.on()
    local r = profile.magic.removal
    local step = (a2 == 'high' or a2 == 'normal' or a2 == 'low') and a2
    if a2 == 'waltz' then
        local now = on_off(args[3] and args[3]:lower(), r.waltz)
        if now == nil then return say('Use //ap status waltz on or off') end
        r.waltz = now
        say('Healing Waltz for status effects ' .. (r.waltz and 'ON' or 'OFF'))
        return save()
    end
    if step and (not args[3] or args[3]:lower() == 'on' or args[3]:lower() == 'off') then r[step] = on_off(args[3] and args[3]:lower(), r[step])
    elseif step then
        local x = pick(r.list, table.concat(args, ' ', 3), function(v) return v.name end)
        if not x then return say('No such status effect. Type //ap status list') end
        x.level, x.on = step, true
    elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
        local name, state = name_and_state(args, a2 == 'first' and 3 or 2)
        local x = name ~= '' and pick(r.list, name, function(v) return v.name end)
        if not x then return say('No such status effect. Type //ap status list') end
        if a2 == 'first' then
            for i, v in ipairs(r.list) do if v == x then table.remove(r.list, i) break end end
            table.insert(r.list, 1, x)
        else x.on = on_off(state, x.on) end
    elseif a2 ~= 'list' then r.on = on_off(a2, r.on) end
    local names = {}
    for _, level in ipairs(magic.LEVELS) do
        local here = {}
        for _, x in ipairs(r.list) do if x.level == level then here[#here + 1] = x.name .. (x.on and '' or ' (off)') end end
        names[#names + 1] = level:upper() .. (r[level] and ' ' or ' (off) ') .. (#here > 0 and table.concat(here, ', ') or 'nothing')
    end
    say('Removing status effects ' .. (r.on and 'ON' or 'OFF') .. ': ' .. table.concat(names, ' > '))
    save()
end
C.removal = C.status
function C.buff(args, a2, cmd)
    local profile, on = given.profile(), given.on()
    local b = profile.magic.buffs
    local all = {}
    for n in pairs(spells.buffs) do all[#all + 1] = n end
    table.sort(all)
    local function buff(text) -- its entry, added if it is new
        local name = text ~= '' and pick(all, text, function(x) return x end)
        if not name then say('No buff with that name. See the Buffs page in //ap ui') return end
        for _, x in ipairs(b.list) do if x.name == name then return x end end
        b.list[#b.list + 1] = {name = name, on = false}
        b.list = profiles.magic(profile.magic).buffs.list
        return b.list[#b.list]
    end
    if a2 == 'mp' and tonumber(args[3]) then b.mpp = tonumber(args[3])
    elseif a2 == 'gather' and tonumber(args[3]) then
        b.gather = math.max(1, math.min(6, math.floor(tonumber(args[3]))))
        say(('Protectra, Shellra, songs and rolls wait until %d of your party are close to you, for up to %d seconds'):format(b.gather, magic.GATHER_WAIT))
    elseif a2 == 'leave' then
        local now = on_off(args[3] and args[3]:lower(), b.leave ~= false)
        if now == nil then return say('Use //ap buff leave on or off') end
        b.leave = now
        say('Leaving buffs to a job that does them better ' .. (b.leave and 'ON' or 'OFF') .. ': Protect to a PLD, Haste and Refresh to a RDM, Regen to a SCH, for up to ' .. magic.LEAVE_FOR .. ' seconds. Haste for as long as a RDM player is there')
    elseif a2 == 'ask' then
        local now = on_off(args[3] and args[3]:lower(), b.ask)
        if now == nil then return say('Use //ap buff ask on or off') end
        b.ask = now
        say('Asking in party chat for buffs you go without, in fights of over a minute, ' .. (b.ask and 'ON' or 'OFF')
            .. ': Refresh, Haste and Ballad, or on a fighter Haste, songs, rolls, Geomancy, Boost-STR, Protect and Shell')
    elseif a2 == 'follow' then
        local now = on_off(args[3] and args[3]:lower(), b.follow ~= false)
        if now == nil then return say('Use //ap buff follow on or off') end
        b.follow = now
        say(b.follow and 'Barspells follow what the enemy casts. Until it casts, you get the one you ticked' or 'Barspells don\'t follow the enemy. You always get the one you ticked')
    elseif a2 == 'high' or a2 == 'normal' or a2 == 'low' then
        local word = args[3] and args[3]:lower()
        if not word or word == 'on' or word == 'off' then b[a2] = on_off(word, b[a2])
        else
            local x = buff(table.concat(args, ' ', 3))
            if not x then return end
            x.level, x.on = a2, true
        end
    elseif a2 == 'accession' and args[3] and args[3]:lower() == 'keep' then
        local now = on_off(args[4] and args[4]:lower(), b.accession_keep)
        if now == nil then return say('Use //ap buff accession keep on or off') end
        b.accession_keep = now
    elseif a2 == 'accession' and args[3] and args[3]:lower() == 'gather' then
        local now = on_off(args[4] and args[4]:lower(), b.accession_gather)
        if now == nil then return say('Use //ap buff accession gather on or off') end
        b.accession_gather = now
        say('Saying "Gather together. Accession" in party chat before a buff is spread, when somebody is too far away, ' .. (b.accession_gather and 'ON' or 'OFF'))
    elseif a2 == 'accession' and args[3] and args[3]:lower() == 'first' then -- this one gets a stratagem before the others
        local x = buff(table.concat(args, ' ', 4))
        if not x then return end
        if not spells.buffs[x.name].accession then return say('Accession doesn\'t work on ' .. x.name) end
        x.accession = true
        for i, n in ipairs(b.accession) do if n == x.name then table.remove(b.accession, i) break end end
        table.insert(b.accession, 1, x.name)
    elseif a2 == 'accession' and (not args[3] or args[3]:lower() == 'list') then a2 = 'accession' -- only show them, below
    elseif a2 == 'fight' or a2 == 'rest' or a2 == 'first' or a2 == 'accession' then
        local name, state = name_and_state(args, 3)
        local x = buff(name)
        if not x then return end
        if a2 == 'fight' then
            x.fight = on_off(state, x.fight == true) or nil
            if x.fight then x.rest = nil end
        elseif a2 == 'rest' then -- the opposite of fight
            if spells.buffs[x.name].enemy then return say(x.name .. ' needs an enemy, so it is only cast in fights') end
            x.rest = on_off(state, x.rest == true) or nil
            if x.rest then x.fight = nil end
        elseif a2 == 'accession' then
            if not spells.buffs[x.name].accession then return say('Accession doesn\'t work on ' .. x.name) end
            x.accession = on_off(state, x.accession == true) or nil
        else
            for i, v in ipairs(b.list) do if v == x then table.remove(b.list, i) break end end
            table.insert(b.list, 1, x)
        end
    elseif a2 == 'who' then
        local x = #args > 3 and buff(table.concat(args, ' ', 3, #args - 1))
        if not x then return say('Use //ap buff who haste everyone') end
        if x.me == nil then return say(x.name .. ' is always cast on yourself') end
        local who = args[#args]
        if who:lower() == 'me' or who:lower() == 'everyone' then x[who:lower()] = not x[who:lower()]
        else
            local at
            for i, n in ipairs(x.names) do if n:lower() == who:lower() then at = i end end
            if at then table.remove(x.names, at) else x.names[#x.names + 1] = who end
        end
        x.on = true
    elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
        local name, state = name_and_state(args, 2)
        local x = buff(name)
        if not x then return end
        x.on = on_off(state, x.on)
    elseif a2 ~= 'list' then b.on = on_off(a2, b.on) end
    profile.magic = profiles.magic(profile.magic)
    b = profile.magic.buffs
    if a2 == 'accession' then
        say(('Accession, first to last: %s. %s'):format(#b.accession > 0 and table.concat(b.accession, ' > ') or 'nothing picked yet',
            b.accession_keep and 'The last stratagem is kept for status effects and cures' or 'It may use your last stratagem'))
    end
    local names = {}
    for _, x in ipairs(b.list) do
        if x.on then
            local who = {}
            if x.me then who[1] = 'you' end
            if x.everyone then who[#who + 1] = 'everyone' end
            for _, n in ipairs(x.names or {}) do who[#who + 1] = n end
            names[#names + 1] = x.name .. (x.me ~= nil and ' (' .. (#who > 0 and table.concat(who, ', ') or 'nobody') .. ')' or '') .. (x.level ~= 'normal' and ' ' .. x.level or '') .. (x.fight and ' in fights' or x.rest and ' out of fights' or '')
                .. (x.accession and ' with Accession' or '')
        end
    end
    say(('Buffs %s, down to %d%% MP: %s'):format(b.on and 'ON' or 'OFF', b.mpp, #names > 0 and table.concat(names, ', ') or 'none picked yet'))
    save()
end
C.buffs = C.buff
function C.burst(args, a2, cmd)
    local profile, on = given.profile(), given.on()
    local burst = cmd:sub(1, 1) ~= 'd'
    local m = profile.magic
    local x = burst and m.burst or m.debuffs
    local n, a3 = tonumber(args[3]), args[3] and args[3]:lower()
    if a2 == 'mp' and n then x.mpp = n
    elseif burst and tonumber(a2) then x.count = tonumber(a2)
    elseif burst and a2 == 'debuffs' then
        local now = on_off(a3, x.debuffs)
        if now == nil then return say('Use //ap burst debuffs on or off') end
        x.debuffs = now
    elseif not burst and a2 == 'hp' and n then x.hpp = n
    elseif not burst and (a2 == 'high' or a2 == 'normal' or a2 == 'low') then
        if not a3 or a3 == 'on' or a3 == 'off' then x[a2] = on_off(a3, x[a2])
        else
            local entry = pick(x.list, table.concat(args, ' ', 3), function(v) return v.name end)
            if not entry then return say('No debuff with that name. Type //ap debuff list') end
            entry.level, entry.on = a2, true
        end
    elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
        local name, state = name_and_state(args, a2 == 'first' and 3 or 2)
        local entry = name ~= '' and pick(x.list, name, function(v) return v.name end)
        local version
        for _, g in ipairs(burst and not entry and spells.nukes or {}) do
            local found = name ~= '' and pick(g.spells, name, function(v) return v end)
            if found and not version then
                version = found
                for _, v in ipairs(x.list) do if v.name == g.name then entry = v end end
            end
        end
        if not entry then return say('No ' .. (burst and 'burst' or 'debuff') .. ' with that name. Type //ap ' .. (burst and 'burst' or 'debuff') .. ' list') end
        if a2 == 'first' then
            for i, v in ipairs(x.list) do if v == entry then table.remove(x.list, i) break end end
            table.insert(x.list, 1, entry)
        elseif version then
            local skip = set(entry.skip)
            skip[version] = not on_off(state, not skip[version]) or nil
            entry.skip = {}
            for v in pairs(skip) do entry.skip[#entry.skip + 1] = v end
        else entry.on = on_off(state, entry.on) end
    elseif a2 ~= 'list' then x.on = on_off(a2, x.on) end
    profile.magic = profiles.magic(m)
    x = burst and profile.magic.burst or profile.magic.debuffs
    local names, others = {}, {}
    for _, v in ipairs(x.list) do
        if v.on then names[#names + 1] = v.name .. (burst and #v.skip > 0 and ' (not ' .. table.concat(v.skip, ', ') .. ')' or '')
        else others[#others + 1] = v.name end
    end
    local picked = #names > 0 and table.concat(names, ' > ') or 'none picked yet'
    if burst then say(('Magic bursts %s, up to %d per skillchain%s, down to %d%% MP: %s'):format(x.on and 'ON' or 'OFF', x.count, x.debuffs and ', debuffs first' or '', x.mpp, picked))
        local own = {}
        for i = 1, x.count do if x.each[i].mode ~= 'list' then own[#own + 1] = i end end
        if #own > 0 then say('Burst ' .. table.concat(own, ', ') .. ' picks its own spells instead. See Magic bursts in //ap ui') end
    else
        local steps = {}
        for _, level in ipairs(magic.LEVELS) do
            local here = {}
            for _, v in ipairs(x.list) do if v.on and v.level == level then here[#here + 1] = v.name end end
            if #here > 0 then steps[#steps + 1] = level:upper() .. (x[level] and ' ' or ' (off) ') .. table.concat(here, ', ') end
        end
        if #steps > 0 then picked = table.concat(steps, ' > ') end
        say(('Debuffs %s, on enemies above %d%% HP, down to %d%% MP: %s'):format(x.on and 'ON' or 'OFF', x.hpp, x.mpp, picked))
    end
    if a2 == 'list' then say('Others: ' .. table.concat(others, ', ')) end
    save()
end
C.bursts = C.burst
C.mb = C.burst
C.debuff = C.burst
C.debuffs = C.burst
function C.raise(args, a2, cmd)
    local profile, on = given.profile(), given.on()
    local r = profile.magic.raise
    local n, a3 = tonumber(args[3]), args[3] and args[3]:lower()
    if a2 == 'mp' and n then r.mpp = n
    elseif a2 == 'fight' then
        local now = on_off(a3, r.fight)
        if now == nil then return say('Use //ap raise fight on or off') end
        r.fight = now
    elseif a2 == 'who' then
        local key = a3 and pick({'players', 'alliance'}, a3, function(x) return x end)
        if not key then return say('Use //ap raise who players or alliance') end
        local now = on_off(args[4] and args[4]:lower(), r[key])
        if now == nil then return say('Use //ap raise who ' .. key .. ' on or off') end
        r[key] = now
    elseif a2 and a2 ~= 'on' and a2 ~= 'off' and a2 ~= 'list' then
        local text, state = name_and_state(args, 2)
        text = ({['1'] = 'Raise', ['2'] = 'Raise II', ['3'] = 'Raise III'})[text] or text
        local name = pick(spells.raises, text, function(x) return x end) or pick(spells.raises, 'raise ' .. text, function(x) return x end)
        if not name then return say('Use ' .. table.concat(spells.raises, ', ')) end
        local now_on = set(r.list)
        now_on[name] = on_off(state, now_on[name] == true) or nil
        r.list = {}
        for _, x in ipairs(spells.raises) do if now_on[x] then r.list[#r.list + 1] = x end end
    elseif a2 ~= 'list' then r.on = on_off(a2, r.on) end
    profile.magic = profiles.magic(profile.magic)
    r = profile.magic.raise
    local who = (r.players and 'party' or '') .. (r.players and r.alliance and ' and ' or '') .. (r.alliance and 'alliance' or '')
    say(('Raising %s: %s. For: %s, %s, down to %d%% MP'):format(r.on and 'ON' or 'OFF', #r.list > 0 and table.concat(r.list, ' > ') or 'no spell picked',
        who ~= '' and who or 'nobody', r.fight and 'also in fights' or 'only after fights', r.mpp))
    save()
end
function C.helper(args, a2, cmd)
    local profile, on = given.profile(), given.on()
    if (a2 == 'martyr' or a2 == 'devotion') and (tonumber(args[3]) or args[3] and args[3]:lower() == 'who' and args[4]) then
        local h = profile.magic.helpers
        if tonumber(args[3]) then h[a2] = tonumber(args[3])
        else
            local at
            for i, n in ipairs(h.devotion_to) do if n:lower() == args[4]:lower() then at = i end end
            if at then table.remove(h.devotion_to, at) else h.devotion_to[#h.devotion_to + 1] = args[4] end
        end
        profile.magic = profiles.magic(profile.magic)
        h = profile.magic.helpers
        say(('Martyr below %d%% HP. Devotion below %d%% MP, for %s'):format(h.martyr, h.devotion, #h.devotion_to > 0 and table.concat(h.devotion_to, ', ') or 'anyone in your party'))
    else
        local h = profile.magic.helpers
        local names, set_now = {}, set(h.list)
        for n in pairs(spells.helpers) do names[#names + 1] = n end
        table.sort(names)
        if not a2 or a2 == 'on' or a2 == 'off' then h.on = on_off(a2, h.on)
        elseif a2 == 'misery' then -- Misery in place of Solace while no other player is with you
            local now = on_off(args[3] and args[3]:lower(), h.misery)
            if now == nil then return say('Use //ap helper misery on or off') end
            h.misery = now
            if h.misery then
                set_now['Afflatus Solace'] = true
                h.list = json.list({})
                for _, n in ipairs(names) do if set_now[n] then h.list[#h.list + 1] = n end end
            end
            say('Afflatus Misery and Cura while no other player is in your party or alliance, and Solace when one is: ' .. (h.misery and 'ON' or 'OFF')
                .. (h.misery and not h.on and '. Type //ap helper on too' or ''))
        elseif a2 ~= 'list' then
            local text, state = name_and_state(args, 2)
            local name = pick(names, text, function(x) return x end)
            if not name then return say('Use ' .. table.concat(names, ', ')) end
            set_now[name] = on_off(state, set_now[name] == true) or nil
            h.list = json.list({})
            for _, n in ipairs(names) do if set_now[n] then h.list[#h.list + 1] = n end end
        end
        say('Helping abilities ' .. (h.on and 'ON' or 'OFF') .. ': ' .. (#h.list > 0 and table.concat(h.list, ', ') or 'none picked yet'))
    end
    save()
end
C.helpers = C.helper

return mc
