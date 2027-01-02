--[[
AutoGear: the rules that pick your gear. Every job file starts with include('AutoGear').

A job file says WHICH gear is in each set. This file decides WHEN each set is worn:
  before a spell (Precast), while it is cast (Midcast), weaponskills (WS), abilities (JA), fighting (OffenseMode), idle (Idle).
Sets are layered: the plain set first, then the more exact ones on top. A set that doesn't exist is skipped.

Keys (hold Shift to go back instead of forward):
  F12  gear mode             F11  Treasure Hunter      F9  weapon mode
  Ctrl+F12  job mode         Ctrl+F11  second job mode (hold Alt instead of Ctrl to go back)
  Ctrl+F10  list your modes  Ctrl+F9   keep on what you are wearing (again to go back to automatic)

Commands:
  //gs c gear [name|back|list]     weapon, jobmode, jobmode2 and th work the same way. No name = the next one
  //gs c modes                     every mode, what it can be, and its key
  //gs c sets [word]               the names of your sets, or those with that word in them
  //gs c wear <set>                put on a set and keep it on, like //gs c wear Midcast.Cure
  //gs c hold                      keep on what you are wearing now
  //gs c auto                      back to automatic
  //gs c kite [on|off]             kiting: idle DT gear and running speed, also in a fight. sets.Kiting goes on top
  //gs c use <item>                put on an enchanted item and use it. Also: warp, warp club, holla, dem, mea, cp
  //gs c fish                      put your fishing rod on, on any job, or take it off again
  //gs c rod [name|best]           which rod that is. best = the best one you carry
  //gs c food, temps, display, info
  //gs c stats                     show or hide your DT, haste, ticks and hit rate under your modes (with BestInSlot)
  //gs c stats all                 also accuracy, attack, defence and the rest of your gear stats, or back to the short list
]]

local GS = gearswap
local res = GS.res
local texts, config = require('texts'), require('config')

local function say(text) windower.add_to_chat(207, 'Gear: ' .. text) end

------------------------------------------------------------------ sets a job file can fill in

local function make(root, names)
    for path in names:gmatch('%S+') do
        local at = root
        for name in path:gmatch('[^.]+') do
            at[name] = at[name] or {}
            at = at[name]
        end
    end
end

make(sets, [[
    Weapons.Sleep Weapons.Shield Weapons.Songs.Midcast
    Idle.Pet Idle.Sublimation Idle.Resting Idle.TP Idle.ACC Idle.DT Kiting
    OffenseMode.AM OffenseMode.AM1 OffenseMode.AM2 OffenseMode.AM3 DualWield TreasureHunter Enmity
    Precast.FastCast Precast.Blue_Magic Precast.Enhancing Precast.Cure Precast.Utsusemi Precast.Songs Precast.BP
    Precast.RA.Flurry Precast.RA.Flurry_II
    Midcast.SIRD Midcast.Cure Midcast.Curaga Midcast.Cura Midcast.Regen Midcast.Refresh
    Midcast.Nuke Midcast.Burst Midcast.Aspir Midcast.Drain Midcast.ACC Midcast.Skill
    Midcast.Enfeebling.MACC Midcast.Enfeebling.Potency Midcast.Enfeebling.Duration
    Midcast.Enhancing.Others Midcast.Enhancing.Gain Midcast.Enhancing.Elemental Midcast.Enhancing.Status Midcast.Enhancing.Skill
    Midcast.Dark.MACC Midcast.Dark.Absorb Midcast.Dark.Enhancing
    Midcast.BP Midcast.Summon Midcast.SummoningMagic Midcast.DummySongs
    Midcast.RA.TripleShot Midcast.RA.DoubleShot Midcast.RA.Barrage
    Midcast.RA.AM Midcast.RA.AM1 Midcast.RA.AM2 Midcast.RA.AM3
    JA Waltz Jig Samba Step Flourish Jugs PhantomRoll QuickDraw Storms Diffusion Geomancy.Geo Geomancy.Indi.Entrust
    Pet_Midcast Ready.Magic Ready.TP Ready.Debuff Ready.Standard Cursna_Received]])
sets.Midcast.RA['True Shot'] = {}
sets.Movement = {right_ring = 'Shneddick Ring'}
for _, kind in ipairs({'ACC', 'PDL', 'SB', 'CRIT', 'MEVA', 'AM', 'AM1', 'AM2', 'AM3'}) do
    make(sets, 'WS.' .. kind .. ' WS.RA.' .. kind)
end

-- Each song has its own set, and is found by a word in its name.
local SONGS = {'Finale', 'Lullaby', 'Threnody', 'Elegy', 'Requiem', 'March', 'Minuet', 'Madrigal', 'Ballad', 'Scherzo', 'Mazurka',
    'Paeon', 'Carol', 'Minne', 'Mambo', 'Etude', 'Prelude', 'Dirge', 'Sirvente', 'Aria'}
for _, song in ipairs(SONGS) do sets.Midcast[song] = {} end

Instrument = {}
make(Instrument, 'Count Potency Pianissimo Enfeebling AOE_Sleep Idle TP Mordant QuickMagic FastCast MAB')
Ammo = {Bullet = {}, Arrow = {}, Bolt = {}}

------------------------------------------------------------------ settings a job file can change

Food = ''                   -- for //gs c food
Subjob_Weapon = {}          -- the weapon mode to start on with a support job, like {DRG = 'Savage Blade'}. Any other starts on the one you set
AutoItem = false            -- use Remedy and Holy Water by itself
Idle_Ring = 'Shneddick Ring' -- on whenever you are not fighting, so you always walk fast. false = only while you move
Idle_Ring_Slot = 'right_ring' -- or 'left_ring', if your right one is the one that keeps you alive
Random_Lockstyle = false
Lockstyle_List = {1}
Ammo_Warning_Limit = 99
Tool_Warning_Limit = 50     -- ninja tools for Utsusemi
target_assist = true        -- cast on yourself what can only go on you, and don't cast enemy spells on friends
UI_Name, UI_Name2 = '', ''  -- what job mode 1 and 2 are called. Empty = not used
is_Busy = false
DualWield, TwoHand = false, false

------------------------------------------------------------------ modes

local Mode = {}
Mode.__index = function(mode, key)
    if key == 'value' or key == 'current' then return rawget(mode, rawget(mode, 'index')) end
    return Mode[key]
end

function Mode:options(...)
    for i = #self, 1, -1 do self[i] = nil end
    for i, name in ipairs({...}) do self[i] = name end
    self.index = 1
    return self
end

-- Finds it whatever the capitals. Returns false if there is none with that name.
function Mode:set(name)
    name = tostring(name):lower()
    for i, option in ipairs(self) do
        if tostring(option):lower() == name then
            self.index = i
            return true
        end
    end
    return false
end

function Mode:contains(name)
    for _, option in ipairs(self) do if option == name then return true end end
    return false
end

function Mode:cycle() self.index = self.index % #self + 1 return self.value end
function Mode:cycleback() self.index = (self.index - 2) % #self + 1 return self.value end
function Mode:reset() self.index = 1 end

local function new_mode(...) return setmetatable({index = 1}, Mode):options(...) end

state = {
    OffenseMode = new_mode('TP', 'ACC', 'DT'),
    WeaponMode = new_mode('OFF', 'ON'), -- 'Locked' keeps the weapons you hold, 'Unlocked' leaves them to each set
    TreasureMode = new_mode('None', 'Tag', 'Full Time'),
    JobMode = new_mode('OFF', 'ON'),
    JobMode2 = new_mode('OFF', 'ON'),
    RAMode = new_mode('Bullet', 'Arrow', 'Bolt'),
}
if player.main_job == 'THF' then
    state.TreasureMode:options('None', 'Tag', 'Full Time', 'SATA')
    state.TreasureMode:set('Full Time')
end

-- {command, which mode, what it is called, its key}
local MODES = {
    {'weapon', 'WeaponMode', 'Weapon', 'F9'},
    {'th', 'TreasureMode', 'TH', 'F11'},
    {'gear', 'OffenseMode', 'Gear', 'F12'},
    {'jobmode2', 'JobMode2', function() return UI_Name2 end, 'Ctrl+F11'},
    {'jobmode', 'JobMode', function() return UI_Name end, 'Ctrl+F12'},
}
local OTHER_NAMES = {offensemode = 'gear', weaponmode = 'weapon', treasurehunter = 'th', treasuremode = 'th'}

-- Every mode this job uses: {command, mode, name, key}.
local function modes_in_use()
    local list = {}
    for _, m in ipairs(MODES) do
        local name = type(m[3]) == 'function' and m[3]() or m[3]
        if name ~= '' then list[#list + 1] = {m[1], state[m[2]], name, m[4]} end
    end
    return list
end

------------------------------------------------------------------ which spells belong together

Elemental_WS = S {'Aeolian Edge', 'Burning Blade', 'Cataclysm', 'Cloudsplitter', 'Cyclone', 'Dark Harvest', 'Earth Crusher', 'Energy Drain',
    'Energy Steal', 'Flaming Arrow', 'Flash Nova', 'Freezebite', 'Frostbite', 'Garland of Bliss', 'Gust Slash', 'Herculean Slash', 'Hot Shot',
    'Infernal Scythe', 'Leaden Salute', 'Omniscience', 'Primal Rend', 'Raiden Thrust', 'Red Lotus Blade', 'Rock Crusher', 'Sanguine Blade',
    'Seraph Blade', 'Seraph Strike', 'Shadow of Death', 'Shining Blade', 'Shining Strike', 'Starburst', 'Sunburst', 'Thunder Thrust',
    'Trueflight', 'Vidohunir', 'Wildfire', 'Blade: Chi', 'Blade: Ei', 'Blade: Teki', 'Blade: To', 'Blade: Yu', 'Tachi: Goten', 'Tachi: Jinpu',
    'Tachi: Kagero', 'Tachi: Koki'}

-- The word is the set inside sets.Midcast.Enfeebling.
local ENFEEBLING = {
    MACC = S {'Dispel', 'Frazzle', 'Frazzle II', 'Poison', 'Poison II', 'Poisonga'},
    Potency = S {'Addle', 'Addle II', 'Blind', 'Blind II', 'Distract', 'Distract II', 'Distract III', 'Frazzle III', 'Gravity', 'Gravity II', 'Paralyze',
        'Paralyze II', 'Slow', 'Slow II'},
    Duration = S {'Bind', 'Bio', 'Bio II', 'Bio III', 'Break', 'Breakga', 'Dia', 'Dia II', 'Dia III', 'Diaga', 'Inundation', 'Silence', 'Sleep',
        'Sleep II', 'Sleepga', 'Sleepga II'},
}
-- The same for sets.Midcast.Dark.
local DARK = {
    MACC = S {'Death', 'Kaustra', 'Stun'},
    Absorb = S {'Absorb-ACC', 'Absorb-AGI', 'Absorb-Attri', 'Absorb-CHR', 'Absorb-DEX', 'Absorb-INT', 'Absorb-MND', 'Absorb-STR', 'Absorb-TP', 'Absorb-VIT'},
    Enhancing = S {'Dread Spikes', 'Endark', 'Endark II', 'Klimaform', 'Tractor'},
}
Elemental_Enfeeble = S {'Burn', 'Choke', 'Drown', 'Frost', 'Rasp', 'Shock'}
local DIVINE = S {'Banish', 'Banish II', 'Banish III', 'Banishga', 'Banishga II', 'Enlight', 'Enlight II', 'Flash', 'Holy', 'Holy II', 'Repose'}
local ENHANCING_SKILL = S {'Temper', 'Temper II', 'Enaero', 'Enblizzard', 'Enfire', 'Enstone', 'Enthunder', 'Enwater'}
local BAR_ELEMENTS = S {'Barfire', 'Barblizzard', 'Baraero', 'Barstone', 'Barthunder', 'Barwater', 'Barfira', 'Barblizzara', 'Baraera', 'Barstonra',
    'Barthundra', 'Barwatera'}
local HEALING = S {'Arise', 'Blindna', 'Cursna', 'Esuna', 'Paralyna', 'Poisona', 'Raise', 'Raise II', 'Raise III', 'Reraise', 'Reraise II', 'Reraise III',
    'Reraise IV', 'Sacrifice', 'Silena', 'Stona', 'Viruna'}
local NINJUTSU_ENFEEBLING = S {'Aisha: Ichi', 'Dokumori: Ichi', 'Hojo: Ichi', 'Hojo: Ni', 'Jubaku: Ichi', 'Kurayami: Ichi', 'Kurayami: Ni', 'Yurin: Ichi'}
-- Songs that are only sung to make room for one more.
local DUMMY_SONGS = S {"Army's Paeon", "Army's Paeon II", "Army's Paeon III", "Army's Paeon IV", 'Fowl Aubade', 'Goblin Gavotte', 'Gold Capriccio',
    'Herb Pastoral', "Knight's Minne", "Knight's Minne II", "Puppet's Operetta", "Scop's Operetta", 'Shining Fantasia', 'Warding Round'}

Geomancy_List, Indicolure_List = S {}, S {}
for _, spell in pairs(res.spells) do
    if spell.type == 'Geomancy' then (spell.en:startswith('Geo-') and Geomancy_List or Indicolure_List):add(spell.en) end
end

-- Blue magic. The job file can change these.
BlueNuke = S {'Entomb', 'Magic Hammer', 'Spectral Floe', 'Tenebral Crush'}
BlueACC = S {'Cruel Joke', 'Dream Flower', 'Reaving Wind'}
BlueHealing = S {'Healing Breeze', 'Magic Fruit', 'Plenilune Embrace', 'Restoral', 'Wild Carrot'}
BlueSkill = S {'Barrier Tusk', 'Cocoon', 'Erratic Flutter', 'Metallic Body', 'Mighty Guard', 'Nat. Meditation', 'Occultation'}
BlueTank = S {'Blank Gaze', 'Geist Wall', 'Jettatura', 'Sandspin', 'Sheep Song'}

-- Avatars' blood pacts.
Buff_BPs_Duration = S {'Aerial Armor', 'Crimson Howl', 'Crystal Blessing', 'Dream Shroud', 'Earthen Armor', 'Earthen Ward', 'Ecliptic Growl', 'Ecliptic Howl',
    'Fleet Wind', 'Frost Armor', 'Glittering Ruby', 'Hastega', 'Hastega II', 'Heavenward Howl', 'Inferno Howl', 'Lightning Armor', 'Noctoshield',
    'Rolling Thunder', 'Shining Ruby', 'Soothing Current'}
Buff_BPs_Healing = S {'Healing Ruby', 'Healing Ruby II', 'Spring Water', 'Whispering Wind'}
Debuff_BPs = S {'Diamond Storm', 'Eerie Eye', 'Lunar Cry', 'Lunar Roar', 'Mewing Lullaby', 'Nightmare', 'Pavor Nocturnus', 'Shock Squall', 'Sleepga',
    'Slowga', 'Somnolence', 'Tidal Roar', 'Ultimate Terror'}
Debuff_Rage_BPs = S {'Moonlit Charge', 'Tail Whip'}
Magic_BPs_NoTP = S {'Aerial Blast', 'Diamond Dust', 'Earthen Fury', 'Holy Mist', 'Howling Moon', 'Inferno', 'Judgment Bolt', 'Nether Blast',
    'Night Terror', 'Ruinous Omen', 'Searing Light', 'Thunderspark', 'Tidal Wave', 'Zantetsuken'}
Magic_BPs_TP = S {'Conflag Strike', 'Impact', 'Level ? Holy', 'Lunar Bay'}
Merit_BPs = S {'Geocrush', 'Grand Fall', 'Heavenly Strike', 'Meteor Strike', 'Thunderstorm', 'Wind Blade'}

-- A pet's Ready moves, for BST. The letters say which sets.Pet_Midcast they get: S plain, T more TP is better (TP), M magic damage (MAB),
-- D lands on magic accuracy (MACC), X several hits (Multi).
Ready_Standard, Ready_TP, Ready_Magic, Ready_Debuff, Ready_Multi = S {}, S {}, S {}, S {}, S {}
for kinds, moves in pairs({
    S = {'??? Needles', 'Big Scissors', 'Crossthrash', 'Digest', 'Fluid Spread', 'Fluid Toss', 'Frenzied Rage', 'Hoof Volley', 'Mega Scissors',
        'Power Attack', 'Predatory Glare', 'Rhinowrecker', 'Scythe Tail', 'Sickle Slash', 'Spiral Spin', 'Swooping Frenzy', 'Venom Shower',
        'Whirl Claws'},
    SD = {'Nihility Song'},
    SM = {'Dark Spore', 'Molting Plumage', 'Nectarous Deluge', 'Nepenthic Plunge', 'Numbshroom', 'Queasyshroom', 'Shakeshroom', 'Silence Gas',
        'Stink Bomb', 'Toxic Spit', 'Venom', 'Venom Spray'},
    ST = {'Acid Mist', 'Back Heel', 'Beak Lunge', 'Blockhead', 'Brain Crush', 'Bubble Curtain', 'Choke Breath', 'Claw Cyclone', 'Cyclotail',
        'Double Claw', 'Drainkiss', 'Fantod', 'Foot Kick', 'Frogkick', 'Grapple', 'Harden Shell', 'Head Butt', 'Lamb Chop', 'Leaf Dagger',
        'Mandibular Bite', 'Metallic Body', 'Needleshot', 'Nimble Snap', 'Rage', 'Razor Fang', 'Recoil Dive', 'Rhino Attack', 'Rhino Guard',
        'Ripper Fang', 'Scissor Guard', 'Secretion', 'Sensilla Blades', 'Sheep Charge', 'Somersault', 'Spinning Top', 'Suction', 'Sudden Lunge',
        'Tail Blow', 'Tegmina Buffet', 'Tortoise Stomp', 'Water Wall', 'Wild Carrot', 'Wild Oats', 'Zealous Snort'},
    STM = {'Aqua Breath', 'Bubble Shower', 'Charged Whisker', 'Cursed Sphere', 'Foul Waters', 'Snow Cloud'},
    STMD = {'Blaster', 'Chaotic Eye', 'Corrosive Ooze', 'Dream Flower', 'Dust Cloud', 'Filamented Hold', 'Fireball', 'Geist Wall', 'Gloeosuccus',
        'Hi-Freq Field', 'Infrasonics', 'Intimidate', 'Jettatura', 'Noisome Powder', 'Numbing Noise', 'Palsy Pollen', 'Pestilent Plume',
        'Purulent Ooze', 'Roar', 'Sandblast', 'Sandpit', 'Scream', 'Sheep Song', 'Soporific', 'Spider Web', 'Spoil', 'Spore', 'TP Drainkiss'},
    SX = {'Chomp Rush', 'Pecking Flurry', 'Pentapeck', 'Sweeping Gouge', 'Tickling Tendrils', 'Wing Slap'},
}) do
    for letter, list in pairs({S = Ready_Standard, T = Ready_TP, M = Ready_Magic, D = Ready_Debuff, X = Ready_Multi}) do
        if kinds:contains(letter) then for _, move in ipairs(moves) do list:add(move) end end
    end
end

------------------------------------------------------------------ what is going on

local busy_until = 0                          -- when the current action should be over at the latest
local moving, last_x, last_y, last_z = false
local held                                    -- a set that stays on until you say so
local kiting = false                          -- running from a monster: stay fast and hard to kill, also in a fight
local chain = {}                              -- the last skillchain: {target, at, elements}
local tagged = {}                             -- enemies that have your Treasure Hunter, by number
local hunted = {}                             -- Treasure Hunter on each enemy, by number: {level, sure}. Sure when the game said it
local hunted_line = ''                        -- what the box says about it, for your target
local stale                                   -- gear has to be chosen again
local asked_pianissimo = -100
local last_tick, last_job, last_stats = 0, 0, 0
local item_slot                               -- where an enchanted item is being used
local warned_ammo

local SPELLS = S {'WhiteMagic', 'BlackMagic', 'Ninjutsu', 'BlueMagic', 'BardSong', 'SummonerPact', 'Geomancy', 'Trust'}
local ABILITIES = S {'JobAbility', 'PetCommand', 'BloodPactWard', 'BloodPactRage'}

local settings = config.load('data/autogear.xml', {
    visible = true, -- the box with your modes
    info = true,    -- say in chat why something can't be used
    sets = false,   -- also say in chat which set was used, for //gs c info. AutoPilot's Logs page always has it
    stats = true,   -- your DT, haste and hit rate under your modes, when the job file uses BestInSlot
    stats_all = false, -- also accuracy, attack, defence and the rest of your gear stats there
    rod = 'best',   -- the fishing rod for //gs c fish, on every job
    box = {pos = {x = 1636, y = 803}, text = {size = 10, font = 'Consolas'}, bg = {alpha = 102}, padding = 2, flags = {draggable = true}},
})
local box = texts.new('', settings.box, settings)
config.reload(settings) -- gives the box its place, font and background. Otherwise that only happens when an addon loads, and this comes later

function info(text) if settings.info then windower.add_to_chat(8, tostring(text)) end end
-- What only matters when something is wrong with your gear: on AutoPilot's Logs page, and in chat if you want.
function quietly(text)
    if settings.sets then return info(text) end
    if windower.autopilot_log then windower.autopilot_log(text) end
end
function warn(text) windower.add_to_chat(123, tostring(text)) end
function log() end -- job files call it for finding problems. Nothing to see here

local function count(item)
    local n = player.inventory[item] and player.inventory[item].count or 0
    for i = 1, 8 do
        local bag = player[i == 1 and 'wardrobe' or 'wardrobe' .. i]
        if bag and bag[item] then n = n + (bag[item].count or 1) end
    end
    return n
end

local function name_of(gear) return type(gear) == 'table' and gear.name or gear end

-- Until then, a second action is stopped so it can't change the gear of the first.
local function busy_for(seconds)
    is_Busy, busy_until = true, os.clock() + seconds
end

function equip_set_command() windower.send_command('gs c update auto') end

------------------------------------------------------------------ layers

-- Gear, put together one set at a time. l:add('Midcast', 'Cure') puts sets.Midcast.Cure on top, and tells you if there is one.
local Layers = {}
Layers.__index = Layers
local function layers() return setmetatable({gear = {}}, Layers) end

local function find(...)
    local at = sets
    for _, name in ipairs({...}) do
        at = type(at) == 'table' and at[name]
        if not at then return end
    end
    return at
end

-- Does this set put anything on? A set like sets.Midcast also holds other sets, which don't count.
local SLOTS = S {'main', 'sub', 'range', 'ranged', 'ammo', 'head', 'neck', 'ear1', 'ear2', 'left_ear', 'right_ear', 'lear', 'rear', 'body', 'hands',
    'ring1', 'ring2', 'left_ring', 'right_ring', 'lring', 'rring', 'back', 'waist', 'legs', 'feet'}
local function has_gear(set)
    for slot in pairs(set) do if SLOTS:contains(slot) then return true end end
    return false
end

function Layers:add(...)
    local gear = find(...)
    if not gear then return false end
    self.gear = set_combine(self.gear, gear)
    if has_gear(gear) then self.last, self.last_name = table.concat({...}, '.'), select(select('#', ...), ...) end -- an empty set changes nothing
    return true
end

function Layers:wear(gear)
    if gear then self.gear = set_combine(self.gear, gear) end
end

-- sets.<root>.AM3.<weapon> and so on.
function Layers:aftermath(...)
    local level = buffactive['Aftermath: Lv.3'] and 'AM3' or buffactive['Aftermath: Lv.2'] and 'AM2' or buffactive['Aftermath: Lv.1'] and 'AM1'
        or buffactive['Aftermath'] and 'AM'
    if not level then return end
    local path = {...}
    path[#path + 1] = level
    path[#path + 1] = state.WeaponMode.value
    self:add(unpack(path))
end

-- A shield only fits if the weapon leaves you a hand for it.
local TWO_HANDED = S {'Hand-to-Hand', 'Great Sword', 'Great Axe', 'Scythe', 'Polearm', 'Great Katana', 'Staff'}
local needs_both = {} -- by weapon name

function Layers:shield()
    local main = name_of(self.gear.main) or player.equipment.main or ''
    if needs_both[main] == nil then
        local item = res.items:with('en', main) or res.items:with('enl', main)
        needs_both[main] = item and item.skill and TWO_HANDED:contains(res.skills[item.skill].en) or false
    end
    TwoHand = needs_both[main]
    if not DualWield and not TwoHand then self:add('Weapons', 'Shield') end
end

function Layers:weapons()
    local mode = state.WeaponMode.value
    if mode == 'Unlocked' then return end
    if mode == 'Locked' then
        local on = player.equipment
        return self:wear({main = on.main, sub = on.sub, range = on.range})
    end
    self:add('Weapons', mode)
    self:shield()
end

-- shooting: without ammo in the job file, the bow and arrows you have on stay on.
function Layers:ammo(shooting)
    local ammo = Ammo and Ammo[state.OffenseMode.value]
    if ammo then self:wear({ammo = ammo})
    elseif shooting then self:wear({range = player.equipment.range, ammo = player.equipment.ammo}) end
end

function Layers:treasure_hunter(spell)
    if state.TreasureMode.value ~= 'None' and spell.target.type == 'MONSTER' and not tagged[spell.target.id] then self:add('TreasureHunter') end
end

-- The belt or staff that makes magic stronger in the right weather, on the right day, or up close.
function Layers:element(spell)
    local today, sky = spell.element == world.day_element, spell.element == world.weather_element
    local obi = (today or sky) and count('Hachirin-no-Obi') > 0
    if spell.name:contains('Cure') or spell.name:startswith('Cura') then
        if obi then self:wear({waist = 'Hachirin-no-Obi'}) end
        if (today or sky) and count('Chatoyant Staff') > 0 then self:wear({main = 'Chatoyant Staff'}) end
        return
    end
    local strong = sky and (today or world.weather_intensity == 2)
    local close = spell.target.distance and spell.target.distance < 6 + (spell.target.model_size or 0)
    if not (obi and strong) and close and count("Orpheus's Sash") > 0 then self:wear({waist = "Orpheus's Sash"})
    elseif obi then self:wear({waist = 'Hachirin-no-Obi'}) end
end

-- Some spells can only be cast with one piece of gear on.
function Layers:needed(spell)
    local name = spell.name
    if name == 'Dispelga' then self:wear({main = 'Daybreak'})
    elseif name == 'Honor March' then self:wear({range = 'Marsyas'})
    elseif name == 'Aria of Passion' then self:wear({range = 'Loughnashade'})
    elseif name == 'Impact' and spell.action_type == 'Magic' then
        for _, cloak in ipairs({'Crepuscular Cloak', 'Twilight Cloak'}) do
            if count(cloak) > 0 then return self:wear({head = empty, body = cloak}) end
        end
    end
end

-- Who it is on, for the line in chat: <t> for an enemy, <me> for you, pt for your party, or a friend's name.
local PARTY_SPELLS = {'^Curaga', '^Cura$', '^Cura I+$', '^Protectra', '^Shellra', '^Bar%a+ra$', '^Boost%-', '^Auspice$', '^Esuna$', '^Teleport%-', '^Recall%-', '^Indi%-'}
-- What Accession spreads, without the number behind it. Cures only up to Cure IV.
local SPREADS = S {'Cure', 'Erase', 'Paralyna', 'Poisona', 'Blindna', 'Silena', 'Stona', 'Viruna', 'Cursna', 'Protect', 'Shell', 'Regen', 'Refresh', 'Phalanx',
    'Stoneskin', 'Blink', 'Aquaveil', 'Adloquium'}
local function spreads(name)
    local base = name:gsub(' [IVX]+$', '')
    return SPREADS[base] and name ~= 'Cure V' and name ~= 'Cure VI' or base:match('storm$') or base:match('^En%a+$')
end
local function who_gets(spell)
    local target = spell.target or {}
    if target.type == 'MONSTER' then
        local raw = target.raw or target.name
        return raw and raw:match('^<%a+>$') or '<t>' -- <bt> or <st> as you typed it
    end
    for _, pattern in ipairs(PARTY_SPELLS) do if spell.name:match(pattern) then return 'pt' end end
    if spell.type == 'CorsairRoll' or spell.name == 'Divine Waltz' or spell.name == 'Divine Waltz II' then return 'pt' end
    if spell.type == 'BardSong' and not buffactive['Pianissimo'] then return 'pt' end
    if buffactive['Accession'] and spreads(spell.name) then return 'pt' end
    if target.type == 'SELF' then return '<me>' end
    local name = target.name
    if name and name:match('^<.+>$') then -- sent as "<p1>", which the game hasn't turned into a name yet
        local friend = windower.ffxi.get_mob_by_target(name:sub(2, -2))
        name = friend and friend.name or name
    end
    return name and name ~= '' and name or '<t>'
end

-- The line about your gear, like "set JA.Provoke <t>". The spell is added when the set isn't named after it: "set Midcast.Cure Cirem (Cure IV)".
function Layers:tell(spell)
    if not self.last then return end
    local own = self.last_name == spell.english or self.last_name == spell.name -- sets.JA["Meditate"] for Meditate
    quietly('set ' .. self.last .. ' ' .. who_gets(spell) .. (own and '' or ' (' .. spell.name .. ')'))
end

------------------------------------------------------------------ while you do nothing special

local function engaged_gear(l)
    local mode, th = state.OffenseMode.value, state.TreasureMode.value
    l:add('OffenseMode')
    l:add('OffenseMode', mode)
    if state.WeaponMode.value ~= 'Locked' then
        l:add('Weapons', state.WeaponMode.value)
        l:shield()
        if DualWield then l:add('DualWield') end
    end
    if state.JobMode.value == 'Ranged' then l:add('Idle', mode) end
    l:aftermath('OffenseMode')
    if th ~= 'None' and (th == 'Full Time' or not tagged[player.target.id]
        or th == 'SATA' and (buffactive['Sneak Attack'] or buffactive['Trick Attack'] or buffactive['Feint'])) then
        l:add('TreasureHunter')
    end
end

local function idle_gear(l)
    l:add('Idle')
    l:add('Idle', state.OffenseMode.value)
    if player.status == 'Resting' then l:add('Idle', 'Resting') end
    if state.WeaponMode.value == 'Unlocked' then l:add('Weapons', 'Unlocked') else l:weapons() end
    if pet.isvalid then l:add('Idle', 'Pet') end
    if buffactive[187] then l:add('Idle', 'Sublimation') end -- while it is charging
    local still = {}
    for _, slot in ipairs({'left_ring', 'right_ring', 'legs', 'feet'}) do still[slot] = l.gear[slot] end
    if moving then l:add('Movement') end
    if Idle_Ring and player.status ~= 'Resting' and count(Idle_Ring) > 0 then -- the same gear standing and moving, as only the fastest piece counts
        l:wear(still)
        l:wear({[Idle_Ring_Slot] = Idle_Ring})
    end
end

-- The least damage taken, and fast. With the ring your feet and legs can stay in DT gear, as only the fastest piece counts.
local function kiting_gear(l)
    l:add('Idle')
    l:add('Idle', 'DT')
    l:weapons()
    local ring = Idle_Ring or 'Shneddick Ring'
    if count(ring) > 0 then l:wear({[Idle_Ring_Slot] = ring}) else l:add('Movement') end
    l:add('Kiting')
end

function choose_set()
    if buffactive['Sleep'] then return end
    if kiting then
        local l = layers()
        kiting_gear(l)
        return l.gear
    end
    if state.WeaponMode.value == 'Fishing' and find('Idle', 'Fishing') then
        return settings.rod == 'best' and sets.Idle.Fishing or set_combine(sets.Idle.Fishing, {range = settings.rod})
    end
    local l = layers()
    if player.status == 'Engaged' then engaged_gear(l) else idle_gear(l) end
    l:ammo()
    return l.gear
end

-- Puts on what you should be wearing now, with what the job file adds. hook is one more function of the job file.
-- Gear you use, like a Warp Ring: when you put it on yourself it stays on for a minute, so there is time to use it.
local KEEP_FOR = 60
local kept = {}      -- by slot: {name, till}
local usable         -- the names of all gear you can use, once needed
local look_again     -- when to choose your gear again after you zone
local check_off = 0  -- when to see again if what had to come off really did

-- What the game last said is in this slot. player.equipment also has what GearSwap asked for and the game may have missed.
local function really_on(slot)
    local name = GS.to_names_set({[slot] = GS.items.equipment[slot]})[slot]
    return type(name) == 'string' and name:lower() or ''
end

local function still_on(now) -- should something be off by now, but the game missed it, as when you warp? Then ask again
    if now < check_off then return false end
    check_off = now + 5
    local missed = false
    for slot, k in pairs(kept) do
        if k.till == 0 and not k.in_set and really_on(slot) == k.name then
            GS.injected_equipment_registry[GS.slot_map[slot]]:clear() -- or GearSwap thinks your own gear is already on
            missed = true
        end
    end
    return missed
end

local function keeps_over() -- is it time for something to come off?
    local now = os.clock()
    local over = still_on(now)
    for _, k in pairs(kept) do if k.till > 0 and now >= k.till then k.till, over = 0, true end end
    if look_again and now >= look_again then look_again, over = nil, true end
    return over
end

local function in_a_set(name) -- then it was probably put on for you
    local inside = {}
    local function look(set)
        if inside[set] then return false end
        inside[set] = true
        for key, value in pairs(set) do
            local entry = type(value) == 'table' and value.name or value
            if GS.slot_map[key] then
                if type(entry) == 'string' and entry:lower() == name then return true end
            elseif type(value) == 'table' and look(value) then return true end
        end
        return false
    end
    return look(sets)
end

local function is_usable(name) -- gear you use, like a Warp Ring
    if not usable then
        usable = {}
        for _, i in pairs(res.items) do if i.cast_delay and i.slots then usable[i.en:lower()] = true end end
    end
    return usable[name] or false
end

-- Did the game just say you put on gear you use, by hand? Then its minute has to start now, even if you stand still.
local function put_on_by_hand(data)
    local item = windower.ffxi.get_items(data:byte(7), data:byte(5))
    item = item and res.items[item.id]
    local slot = GS.default_slot_map[data:byte(6)]
    if item and kept[slot] and kept[slot].name ~= item.en:lower() then kept[slot] = nil end -- it came off
    if not item or not is_usable(item.en:lower()) then return false end
    return not kept[slot]
end

local function keeps(slot)
    local name = really_on(slot)
    if name == '' or name == 'empty' then return false end -- while you zone, it isn't known what you wear
    if windower.autopilot_using and windower.autopilot_using(name) then return true end -- AutoPilot is waiting to use it
    local k = kept[slot]
    if k and k.name == name then return os.clock() < k.till end
    kept[slot] = nil
    if not is_usable(name) then return false end
    local in_set = in_a_set(name)
    kept[slot] = {name = name, till = in_set and 0 or os.clock() + KEEP_FOR, in_set = in_set}
    if in_set then return false end
    say('Leaving ' .. GS.to_names_set({[slot] = GS.items.equipment[slot]})[slot] .. ' on for a minute')
    return true
end

-- A fishing rod stays on, with your bait or lure, until you fight, pick another weapon or take it off. So you can fish by hand.
local FISHING = 48 -- the skill of rods and bait
local BEST_RODS = {'Ebisu F. Rod +1', 'Ebisu Fishing Rod', 'Lu Sh. F. Rod +1', "Lu Shang's F. Rod"}
local rods, baits      -- by name in small letters, once needed
local rod_worn         -- the rod you had on when last seen
local rod_told         -- the rod you were told about
local rod_may_go = 0   -- until then it can come off

local function learn_rods()
    if rods then return end
    rods, baits = {}, {}
    for _, i in pairs(res.items) do
        if i.skill == FISHING and i.slots then (i.slots:contains(2) and rods or baits)[i.en:lower()] = i.en end
    end
end

local function worn(slot)
    local name = player.equipment[slot]
    return type(name) == 'string' and name:lower() or ''
end

local function rod_on()
    learn_rods()
    local name = worn('range')
    if look_again and (name == '' or name == 'empty') then return rod_worn end -- while you zone, it isn't known what you wear
    rod_worn = rods[name]
    return rod_worn
end

local function keeps_rod()
    local rod = rod_on()
    if not rod then rod_told = nil return false end
    if player.status == 'Engaged' or os.clock() < rod_may_go then return false end
    if rod_told ~= rod then
        rod_told = rod
        say('Leaving ' .. rod .. ' and your bait on until you fight. //gs c fish takes it off')
    end
    return true
end

local put_on = equip
function equip(...)
    for i = 1, select('#', ...) do if type(select(i, ...)) ~= 'table' then return put_on(...) end end
    local gear, fishing = {}, keeps_rod()
    for key, item in pairs(set_combine(...)) do
        local slot = GS.slot_map[key] and GS.default_slot_map[GS.slot_map[key]]
        if not slot or not (fishing and (slot == 'range' or slot == 'ammo')) and not keeps(slot) then gear[key] = item end
    end
    return put_on(gear)
end

local function wear_now(hook, ...)
    if held then return end
    local gear = choose_set()
    if not gear then return end
    if choose_set_custom then gear = set_combine(gear, choose_set_custom() or {}) end
    if hook then gear = set_combine(gear, hook(...) or {}) end
    equip(gear)
end

------------------------------------------------------------------ is this worth doing at all?

local CANT_ACT = {'Sleep', 'Stun', 'KO', 'Petrification', 'Charm', 'Terror'}

-- Returns why not, or nothing.
local function impossible(spell)
    if pet.isvalid and pet_midaction() then return 'your pet is busy' end
    for _, effect in ipairs(CANT_ACT) do if buffactive[effect] then return effect end end
    if spell.type == 'WeaponSkill' then
        if player.tp < 1000 then return 'not enough TP' end
        if buffactive['Amnesia'] then return 'Amnesia' end
    elseif ABILITIES:contains(spell.type) then
        if (windower.ffxi.get_ability_recasts()[spell.recast_id] or 0) > 0 then return 'not ready yet' end
    elseif SPELLS:contains(spell.type) then
        if (windower.ffxi.get_spell_recasts()[spell.recast_id] or 0) > 0 then return 'not ready yet' end
    end
end

local function use_remedy(spell)
    if windower.autopilot_stopped and windower.autopilot_stopped() then return false end -- a GM wrote to you: no items
    if not AutoItem or buffactive['Muddle'] or count('Remedy') == 0 then return false end
    if not (spell.type == 'JobAbility' and buffactive['Paralysis'] or spell.action_type == 'Magic' and buffactive['Silence']) then return false end
    cancel_spell()
    windower.chat.input('/item "Remedy" <me>')
    return true
end

-- Sends a spell to the right target. Returns true if it was stopped.
local function fix_target(spell)
    local to = target_assist and spell.action_type == 'Magic' and res.spells[spell.id] and res.spells[spell.id].targets
    if not to then return false end
    local kind, song = spell.target.type, spell.type == 'BardSong'
    local friends = to:contains('Party') or to:contains('Ally')
    if song and friends and buffactive['Pianissimo'] and kind ~= 'PLAYER' then -- ask who to sing it to
        if os.clock() - asked_pianissimo < 15 and kind == 'SELF' then -- you picked yourself
            asked_pianissimo = -100
            return false
        end
        asked_pianissimo = os.clock()
        cancel_spell()
        windower.chat.input('/ma "' .. spell.name .. '" <stpc>')
        return true
    end
    if to:contains('Enemy') then
        local charmed = spell.name:contains('Lullaby') or spell.name:contains('Sleep') -- people you may have to put to sleep
        if friends or to:contains('Self') or not kind or kind == 'MONSTER' or charmed then return false end
        cancel_spell()
        return true
    end
    if not friends and to:contains('Self') and kind ~= 'SELF' or song and kind ~= 'SELF' and kind ~= 'PLAYER' then
        change_target('<me>')
    elseif friends and kind == 'MONSTER' then
        cancel_spell()
        return true
    end
    return false
end

-- Keeps you from shooting your last special bullet. Returns true if it was stopped.
local function out_of_ammo(spell, gear)
    local name = name_of(gear.ammo)
    if not (Ammo and Ammo[state.OffenseMode.value]) or not name or name == '' or name == 'empty' then return false end
    local need, have = 1, count(name)
    local on = player.equipment.ammo
    if have == 0 and on and on ~= name and count(on) > 0 then -- none of the one in the job file, but another one is on: shoot that
        local item = res.items:with('en', on)
        if item and item.ammo_type and (item.stack or 1) > 1 then
            gear.ammo = on
            return false
        end
    end
    if spell.action_type == 'Ranged Attack' then
        need = buffactive['Triple Shot'] and 3 or buffactive['Double Shot'] and 2 or buffactive['Barrage'] and 8 or 1
    end
    if have <= need then
        cancel_spell()
        warn('Not shooting. ' .. (have == 0 and 'You have no ' or 'You would use up your last ') .. name)
        return true
    end
    if have > Ammo_Warning_Limit then warned_ammo = nil
    elseif warned_ammo ~= name then
        warned_ammo = name
        warn('*** Low on ammo: ' .. have .. ' ' .. name .. ' ***')
    end
    return false
end

local function check_tools(spell)
    if not spell.name:startswith('Utsusemi') then return end
    local have = count('Shihei') + count('Shikanofuda')
    if have < Tool_Warning_Limit then warn('*** Low on Utsusemi tools: ' .. have .. ' ***') end
end

------------------------------------------------------------------ the moment you press it

local function is_shot(spell)
    return spell.action_type == 'Ranged Attack' or spell.type == 'WeaponSkill' and (spell.skill == 'Marksmanship' or spell.skill == 'Archery')
end

local function weaponskill_gear(l, spell)
    local mode, shot = state.OffenseMode.value, is_shot(spell)
    l:add('WS')
    if shot then l:add('WS', 'RA') end
    l:add('WS', spell.english)
    if not l:add('WS', spell.english, mode) and mode ~= 'TP' then
        if shot then l:add('WS', 'RA', mode) else l:add('WS', mode) end
    end
    if shot then
        l:aftermath('WS', 'RA')
        l:ammo(true)
    else
        l:aftermath('WS')
    end
    if Elemental_WS:contains(spell.name) then l:element(spell) end
end

local function aiming_gear(l)
    l:add('Precast')
    l:add('Precast', 'RA')
    if buffactive[265] then l:add('Precast', 'RA', 'Flurry')
    elseif buffactive[581] or buffactive[228] then l:add('Precast', 'RA', 'Flurry_II') end -- 228 is Embrava
    l:ammo(true)
end

-- Which sets each kind of ability is in.
local ABILITY_SETS = {CorsairRoll = 'PhantomRoll', CorsairShot = 'QuickDraw', Waltz = 'Waltz', Jig = 'Jig', Samba = 'Samba', Step = 'Step',
    Flourish1 = 'Flourish', Flourish2 = 'Flourish', Flourish3 = 'Flourish',
    JobAbility = 'JA', Scholar = 'JA', Ward = 'JA', Rune = 'JA', Effusion = 'JA'}

-- Abilities that hit the enemy as your weapon does, and give TP for it. Super Jump does neither.
local JUMPS = S {'Jump', 'High Jump', 'Spirit Jump', 'Soul Jump'}

local function ability_gear(l, spell)
    local root = ABILITY_SETS[spell.type]
    if JUMPS:contains(spell.english) then -- what you fight in, under the set of the job file, if it has one
        l:add('OffenseMode')
        l:add('OffenseMode', state.OffenseMode.value)
        l:aftermath('OffenseMode')
    end
    l:add(root)
    if spell.name == 'Double-Up' then return l:add('PhantomRoll') end -- it reaches as far as the roll
    l:add(root, spell.english)
    if spell.name == 'Call Beast' or spell.name == 'Bestial Loyalty' then l:add('Jugs', state.JobMode.value) end
end

local song_gear -- further down

-- A Blood Pact: sets.Precast.BP is on as you use it, for its delay gear, and sets.Midcast.BP once it has gone off.
-- Under Astral Conduit the next one comes too soon to change.
local function pact_gear(l)
    if buffactive['Astral Conduit'] then l.gear = {} return end
    l:add('Precast')
    l:add('Precast', 'BP')
end

local function fast_cast_gear(l, spell)
    l:add('Precast')
    l:add('Precast', 'FastCast')
    if spell.skill == 'Enhancing Magic' then l:add('Precast', 'Enhancing') end
    if l:add('Precast', spell.english) then return end
    if HEALING:contains(spell.name) then l:add('Precast', 'Healing')
    elseif spell.name:contains('Cure') or spell.name:startswith('Cura') then l:add('Precast', 'Cure')
    elseif spell.name:startswith('Utsusemi') then l:add('Precast', 'Utsusemi')
    elseif spell.type == 'BlueMagic' then l:add('Precast', 'BlueMagic')
    elseif spell.type == 'BardSong' then
        if buffactive['Nightingale'] then -- it is sung at once, so wear the real gear already
            l:add('Midcast')
            song_gear(l, spell)
        else l:add('Precast', 'Songs') end
    end
end

-- Weapons, and what goes on top of everything.
local function finish(l, spell, casting)
    if not (spell.type == 'CorsairRoll' or spell.name == 'Double-Up' or casting and spell.type == 'Geomancy') then l:weapons() end
    if spell.type == 'BardSong' and spell.target.type ~= 'MONSTER' then
        l:add('Weapons', 'Songs')
        l:add('Weapons', 'Songs', 'Midcast')
        l:shield()
        local one = casting and buffactive['Pianissimo'] and not DUMMY_SONGS:contains(spell.name) and Instrument.Pianissimo
        if one then
            for _, song in ipairs(SONGS) do if spell.name:contains(song) and Instrument.Pianissimo[song] then one = Instrument.Pianissimo[song] end end
            if type(one) == 'string' or one.name then l:wear({range = one}) end
        end
    end
    l:treasure_hunter(spell)
end

function pretarget(spell, action)
    local why = impossible(spell)
    if why then
        cancel_spell()
        return info(spell.name .. ': ' .. why)
    end
    if use_remedy(spell) or fix_target(spell) then return end
    if pretarget_custom then pretarget_custom(spell, action) end
end

function precast(spell)
    if is_Busy and os.clock() < busy_until then return cancel_spell() end
    busy_for(1) -- longer once a spell has really started, see midcast
    check_tools(spell)

    local l = layers()
    l:add('Idle')
    l.last = nil -- what is under everything, so not worth a line in chat
    if spell.type == 'WeaponSkill' then weaponskill_gear(l, spell)
    elseif spell.action_type == 'Ranged Attack' then aiming_gear(l)
    elseif ABILITY_SETS[spell.type] then ability_gear(l, spell)
    elseif spell.type == 'BloodPactWard' or spell.type == 'BloodPactRage' then pact_gear(l)
    elseif spell.type ~= 'Item' then fast_cast_gear(l, spell) end

    if not held and (is_shot(spell) or spell.name == 'Bounty Shot') and out_of_ammo(spell, l.gear) then
        is_Busy = false
        return
    end
    if not SPELLS:contains(spell.type) and spell.type ~= 'Item' then l:tell(spell) end -- spells are told when they go off
    finish(l, spell)
    if precast_custom then l:wear(precast_custom(spell)) end
    l:needed(spell)
    if not held then equip(l.gear) end
end

------------------------------------------------------------------ while it is being cast

-- Adds the set whose list has this spell.
local function family(l, root, lists, name)
    for set_name, spells in pairs(lists) do if spells:contains(name) then return l:add('Midcast', root, set_name) end end
    return false
end

local function enfeebling_gear(l, spell)
    l:add('Midcast', 'Enfeebling')
    family(l, 'Enfeebling', ENFEEBLING, spell.name)
end

local function enhancing_gear(l, spell)
    local name = spell.name
    l:add('Midcast', 'Enhancing')
    if spell.target.type ~= 'SELF' or buffactive['Accession'] then l:add('Midcast', 'Enhancing', 'Others') end
    if name:startswith('Refresh') then l:add('Midcast', 'Refresh')
    elseif name:startswith('Regen') then l:add('Midcast', 'Regen')
    elseif name:contains('storm') then l:add('Storms')
    elseif name:startswith('Gain') then l:add('Midcast', 'Enhancing', 'Gain')
    elseif name:startswith('Phalanx') then l:add('Midcast', 'Phalanx')
    elseif BAR_ELEMENTS:contains(name) then l:add('Midcast', 'Enhancing', 'Elemental')
    elseif name:startswith('Bar') then l:add('Midcast', 'Enhancing', 'Status')
    elseif ENHANCING_SKILL:contains(name) or name:startswith('Boost') then l:add('Midcast', 'Enhancing', 'Skill') end
end

local function nuke_gear(l, spell)
    local burst = chain.target == spell.target.id and chain.at and os.clock() - chain.at < 8 and chain.elements:contains(spell.element)
    if burst then quietly('Magic burst!') end
    l:add('Midcast', burst and 'Burst' or 'Nuke')
    if spell.name:contains('helix') then
        l:add('Helix')
        l:add('Helix', spell.element)
        return
    end
    if spell.element == 'Earth' then l:add('Midcast', 'Nuke', 'Earth') end
    l:element(spell)
end

function song_gear(l, spell)
    local name = spell.name
    if DUMMY_SONGS:contains(name) then
        l:add('Midcast', 'DummySongs')
        return l:wear({range = Instrument.Count})
    end
    if l:add('Midcast', spell.english) then return end
    local instrument = Instrument.Potency
    if name:contains('Horde') then
        l:add('Midcast', 'Enfeebling')
        instrument = Instrument.AOE_Sleep
    elseif res.spells[spell.id].targets:contains('Enemy') and not name:contains('Lullaby') then
        l:add('Midcast', 'Enfeebling')
        instrument = Instrument.Enfeebling
    end
    for _, song in ipairs(SONGS) do if name:contains(song) and l:add('Midcast', song) then break end end
    l:wear({range = instrument})
end

local CASTING = {BardSong = song_gear}

function CASTING.WhiteMagic(l, spell)
    local name = spell.name
    local cure = name:startswith('Curaga') and 'Curaga' or name:startswith('Cura') and 'Cura' or name:contains('Cure') and 'Cure'
    if cure then
        l:add('Midcast', cure)
        l:element(spell)
    elseif l:add('Midcast', spell.english) then return
    elseif spell.skill == 'Enhancing Magic' and not name:startswith('Reraise') then enhancing_gear(l, spell)
    elseif DIVINE:contains(name) then l:add('Midcast', 'Divine')
    elseif spell.skill == 'Enfeebling Magic' then enfeebling_gear(l, spell) end
end

function CASTING.BlackMagic(l, spell)
    local name = spell.name
    if l:add('Midcast', spell.english) then
        if spell.skill == 'Elemental Magic' and not name:contains('helix') then l:element(spell) end
    elseif name:startswith('Aspir') then l:add('Midcast', 'Aspir')
    elseif name:startswith('Drain') then l:add('Midcast', 'Drain')
    elseif spell.skill == 'Enfeebling Magic' then enfeebling_gear(l, spell)
    elseif spell.skill == 'Dark Magic' then
        l:add('Midcast', 'Dark')
        if not family(l, 'Dark', DARK, name) then family(l, 'Enfeebling', ENFEEBLING, name) end
    elseif spell.skill == 'Enhancing Magic' then enhancing_gear(l, spell)
    elseif Elemental_Enfeeble:contains(name) then
        l:add('Midcast', 'Enfeebling')
        l:add('Midcast', 'Enfeebling', 'MACC')
    elseif spell.skill == 'Elemental Magic' then nuke_gear(l, spell) end
end

function CASTING.Ninjutsu(l, spell)
    if l:add('Midcast', spell.english) then return
    elseif spell.name:startswith('Utsusemi') then l:add('Midcast', 'Utsusemi')
    elseif spell.target.type == 'SELF' then l:add('Midcast', 'Enhancing')
    elseif NINJUTSU_ENFEEBLING:contains(spell.name) then l:add('Midcast', 'Enfeebling')
    else
        l:add('Midcast', 'Nuke')
        l:element(spell)
    end
end

function CASTING.BlueMagic(l, spell)
    local name = spell.english
    local kind = BlueNuke:contains(name) and 'Nuke' or BlueSkill:contains(name) and 'Skill' or BlueTank:contains(name) and 'Enmity'
        or BlueHealing:contains(name) and 'Healing' or BlueACC:contains(name) and 'ACC'
    if not l:add('Midcast', name) and kind then l:add('Midcast', 'BlueMagic', kind) end
    if kind == 'Nuke' then l:element(spell) end
    if buffactive['Diffusion'] then l:add('Diffusion') end
end

function CASTING.Geomancy(l, spell)
    if l:add('Geomancy', spell.english) then return end
    if Geomancy_List:contains(spell.english) then return l:add('Geomancy', 'Geo') end
    l:add('Geomancy', 'Indi')
    if spell.target.type ~= 'SELF' then l:add('Geomancy', 'Indi', 'Entrust') end
end

local function blood_pact(l, spell)
    if buffactive['Astral Conduit'] then l.gear = {} -- the next one comes too soon to change
    elseif not l:add('Midcast', spell.english) then l:add('Midcast', 'BP') end
end
CASTING.BloodPactWard, CASTING.BloodPactRage = blood_pact, blood_pact

function CASTING.SummonerPact(l, spell) return l:add('Midcast', spell.english) or l:add('Midcast', 'Summon') end
function CASTING.Monster(l) l:add('Ready') end

local function shooting_gear(l)
    local mode = state.OffenseMode.value
    l:add('Midcast', 'RA')
    if mode ~= 'TP' then l:add('Midcast', 'RA', mode) end
    l:aftermath('Midcast', 'RA')
    local extra = buffactive['Triple Shot'] and 'TripleShot' or buffactive['Double Shot'] and 'DoubleShot' or buffactive['Barrage'] and 'Barrage'
    if extra then l:add('Midcast', 'RA', extra) end
    l:ammo(true)
end

-- Casting these again only works once the old one is gone.
local function drop_old(spell)
    if spell.name == 'Stoneskin' and buffactive['Stoneskin'] then send_command('cancel 37')
    elseif (spell.name == 'Sneak' and spell.target.type == 'SELF' or spell.name == 'Spectral Jig') and buffactive['Sneak'] then send_command('cancel 71')
    elseif spell.name == 'Utsusemi: Ichi' and buffactive['Copy Image'] then send_command('wait .5;cancel 66') end
end

function midcast(spell)
    if SPELLS:contains(spell.type) and res.spells[spell.id] then busy_for((res.spells[spell.id].cast_time or 2) * .5 + 2.5) end
    drop_old(spell)
    local siphon = spell.name == 'Elemental Siphon'
    if held or spell.type == 'WeaponSkill' or spell.type == 'Item' or ABILITY_SETS[spell.type] and not siphon then return end
    if pet.isvalid and pet_midaction() then return end

    local l = layers()
    l:add('Idle')
    l.last = nil -- what is under everything, so not worth a line in chat
    l:add('Midcast')
    if spell.action_type == 'Ranged Attack' then shooting_gear(l)
    else
        l:add('Midcast', 'SIRD')
        if siphon then l:add('Midcast', 'SummoningMagic')
        elseif CASTING[spell.type] then CASTING[spell.type](l, spell) end
    end
    l:tell(spell)
    finish(l, spell, true)
    if midcast_custom then l:wear(midcast_custom(spell)) end
    l:needed(spell)
    equip(l.gear)
end

------------------------------------------------------------------ afterwards, and when something changes

function aftercast(spell)
    is_Busy = false
    if pet.isvalid and pet_midaction() then return end
    wear_now(aftercast_custom, spell)
end

local DOOM_SLOTS = {'neck', 'left_ring', 'right_ring', 'waist'}

function buff_change(name, gain)
    local effect = name:lower()
    if effect == 'doom' then
        if gain then
            equip(sets.Cursna_Received)
            disable(DOOM_SLOTS)
            if AutoItem and count('Holy Water') > 0 then windower.chat.input('/item "Holy Water" <me>') end
            return
        end
        enable(DOOM_SLOTS)
    elseif effect == 'sleep' then
        if gain then
            equip(set_combine(sets.Idle, sets.Weapons.Sleep))
            disable('main', 'range')
            if buffactive['Stoneskin'] then send_command('cancel 37') end -- so a hit wakes you
            return
        end
        enable('main', 'range')
    elseif gain and AutoItem and count('Remedy') > 0 and (effect == 'paralysis' or effect == 'silence' and (player.max_mp or 0) > 0) then
        windower.chat.input('/item "Remedy" <me>')
    end
    if is_Busy or pet.isvalid and pet_midaction() then return end
    wear_now(buff_change_custom, name, gain)
end

function status_change(new, old) wear_now(status_change_custom, new, old) end
function pet_change(which, gain) wear_now(pet_change_custom, which, gain) end

function pet_midcast(spell)
    if held then return end
    local l = layers()
    l:add('Pet_Midcast')
    l:add('Pet_Midcast', spell.english)
    if pet_midcast_custom then l:wear(pet_midcast_custom(spell)) end
    l:weapons()
    equip(l.gear)
end

function pet_aftercast(spell) wear_now(pet_aftercast_custom, spell) end

local function check_weapons()
    local can = windower.ffxi.get_abilities()
    DualWield = can and table.contains(can.job_traits or {}, 18) or false
end

-- The weapon mode for your support job, from Subjob_Weapon. One you pick yourself stays until you change support job.
local own_weapon, weapon_for
local function subjob_weapon(sub)
    own_weapon = own_weapon or state.WeaponMode.value -- what the job file starts on
    if not next(Subjob_Weapon) or (player.sub_job_id or 0) == 0 or sub == weapon_for or state.WeaponMode.value == 'Fishing' then return end
    weapon_for = sub
    local pick = Subjob_Weapon[sub] or own_weapon
    if not state.WeaponMode:set(pick) then say('No weapon mode called ' .. tostring(pick) .. ', which Subjob_Weapon has for ' .. sub) end
end

-- Your lockstyle set, a few seconds later: the game takes it off when you change jobs, and refuses a new one right away.
local style, style_asked = nil, 0
local function wear_style()
    if not style then return end
    style_asked = style_asked + 1
    local this = style_asked
    coroutine.schedule(function()
        if this ~= style_asked then return end -- asked again since, so only the last one counts
        local set = style
        if Random_Lockstyle and Lockstyle_List and #Lockstyle_List > 0 then set = Lockstyle_List[math.random(#Lockstyle_List)] end
        windower.send_command('input /lockstyleset ' .. set)
    end, 5)
end

function sub_job_change(new, old)
    wear_style()
    subjob_weapon(new)
    display_box_update()
    coroutine.schedule(function()
        check_weapons()
        equip_set_command()
    end, 2)
    if sub_job_change_custom then sub_job_change_custom(new, old) end
end

------------------------------------------------------------------ the box, and telling AutoPilot

local last_report

local last_more
local function report(everything) -- AutoPilot shows your modes and can change them
    local more = {}
    for _, m in ipairs(modes_in_use()) do -- the others: Treasure Hunter and what this job adds
        if m[1] ~= 'gear' and m[1] ~= 'weapon' then more[#more + 1] = table.concat({m[1], m[3], tostring(m[2].value), table.concat(m[2], ',')}, '=') end
    end
    more = 'ap gsmore ' .. table.concat(more, '|')
    if more ~= last_more or everything then
        last_more = more
        windower.send_command(more)
    end
    local line = 'ap gs ' .. tostring(state.OffenseMode.value) .. ',' .. tostring(state.WeaponMode.value)
    if line ~= last_report or everything then
        last_report = line
        windower.send_command(line)
    end
    if everything then
        windower.send_command('ap gsmodes offense ' .. table.concat(state.OffenseMode, ','))
        windower.send_command('ap gsmodes weapon ' .. table.concat(state.WeaponMode, ','))
    end
end

local picked, picked_at -- the mode you changed last, which shows all its choices for a moment
local SHOW_CHOICES, WIDE = 5, 32 -- seconds, letters in a line

local function paint(rgb, text) return '\\cs(' .. rgb .. ')' .. text .. '\\cr' end

local function choices(mode)
    local lines, line, long = {}, '', 0
    for i, option in ipairs(mode) do
        if long > 0 and long + #option > WIDE then lines[#lines + 1], line, long = line, '', 0 end
        line, long = line .. '  ' .. (i == mode.index and paint('120,230,140', '[' .. option .. ']') or paint('170,170,170', option)), long + #option + 2
    end
    lines[#lines + 1] = line
    return lines
end

-- "TH9" when the game said so. "TH4?" is what your gear gave on your first hit, as the game only tells it when it goes up.
local function hunted_on_target()
    local mob = windower.ffxi.get_mob_by_target('t')
    local th = mob and hunted[mob.id]
    if not th then return '' end
    return '  ' .. (th.sure and paint('120,230,140', 'TH' .. th.level) or paint('170,170,170', 'TH' .. th.level .. '?'))
end

-- Every mode this job uses and what it is on, for AutoPilot's fight window: {{name, value}}
function gear_modes()
    local list = {}
    for i, m in ipairs(modes_in_use()) do list[i] = {m[3], tostring(m[2].value)} end
    return list
end

local away = false -- AutoPilot's fight window has all this. The box still comes for a moment when you change a mode

local function draw_box()
    local lines = {}
    for _, m in ipairs(modes_in_use()) do
        local now = picked == m[1]
        lines[#lines + 1] = paint('150,150,150', ('%-9s'):format(m[4])) .. ('%-10s'):format(m[3]) .. paint(now and '120,230,140' or '255,200,90', tostring(m[2].value))
            .. (m[1] == 'th' and hunted_line or '')
        if now then for _, line in ipairs(choices(m[2])) do lines[#lines + 1] = line end end
    end
    if kiting then lines[#lines + 1] = paint('240,110,110', 'KITING') end
    if held then lines[#lines + 1] = paint('240,110,110', 'HOLDING ' .. held) end
    if settings.stats and BIS and BIS.stat_lines then
        for _, line in ipairs(BIS.stat_lines()) do lines[#lines + 1] = line end
    end
    box:text(table.concat(lines, '\n'))
    box:visible(settings.visible and (not away or picked ~= nil or kiting or held ~= nil))
end

local function show_choices(word)
    local at = os.clock()
    picked, picked_at = word, at
    coroutine.schedule(function()
        if picked_at ~= at then return end -- you changed another one since
        picked = nil
        draw_box()
    end, SHOW_CHOICES)
end

function display_box_update()
    draw_box()
    report()
end

------------------------------------------------------------------ enchanted items

local TELEPORTS = {warp = 'Warp Ring', ['warp club'] = 'Warp Cudgel', holla = 'Dim. Ring (Holla)', dem = 'Dim. Ring (Dem)', mea = 'Dim. Ring (Mea)', cp = 'Trizek Ring'}

local function free_item_slot()
    if not item_slot then return end
    windower.send_command('gs enable ' .. item_slot)
    kept[item_slot] = {name = really_on(item_slot), till = 0} -- used, so it can come off
    item_slot = nil
end

local using -- the last gear you asked to use, so an earlier one that is over leaves its slot alone
local function use_item(name)
    local item
    for _, i in pairs(res.items) do
        if i.cast_delay and i.slots and (i.en:lower() == name:lower() or i.enl and i.enl:lower() == name:lower()) then item = i break end
    end
    if not item then return say('No enchanted gear called ' .. name) end
    if count(item.en) == 0 then return say('You are not carrying ' .. item.en) end
    local slot
    for i = 15, 0, -1 do if item.slots:contains(i) then slot = GS.default_slot_map[i] end end
    -- With Auto on, AutoPilot stops for it and uses it once it is ready. So pressing this again doesn't use it twice.
    local mine, before = {}, using
    local function done()
        if using ~= mine then return end
        free_item_slot()
        equip_set_command()
    end
    using = mine
    local taken = windower.autopilot_use and windower.autopilot_use(item.en, done)
    if taken == 'again' or taken == 'no' then using = before return end
    if item_slot and item_slot ~= slot then enable(item_slot) end
    enable(slot)
    put_on({[slot] = item.en}) -- also over another ring you were going to use
    disable(slot)
    item_slot = slot
    if taken then return say('Using ' .. item.en .. ' as soon as it is ready') end
    say('Using ' .. item.en .. ' in ' .. item.cast_delay + 3 .. ' seconds')
    local stops = windower.autopilot_stops and windower.autopilot_stops()
    coroutine.schedule(function()
        if windower.autopilot_stops and windower.autopilot_stops() ~= stops then return end -- a GM wrote to you since
        windower.chat.input('/item "' .. item.en .. '" <me>')
    end, item.cast_delay + 3)
    coroutine.schedule(done, item.cast_delay + (item.cast_time or 0) + 6)
end

------------------------------------------------------------------ commands

local function mode_command(word, choice)
    local mode, name
    for _, m in ipairs(modes_in_use()) do if m[1] == word then mode, name = m[2], m[3] end end
    if not mode then return say('This job has no ' .. word) end
    if choice == 'list' then return say(name .. ': ' .. table.concat(mode, ', ') .. '. Now ' .. mode.value) end
    if choice == '' or choice == 'next' then mode:cycle()
    elseif choice == 'back' then mode:cycleback()
    elseif not mode:set(choice) then return say('No ' .. name .. ' called ' .. choice .. '. There is ' .. table.concat(mode, ', ')) end
    show_choices(word)
    if word == 'weapon' then
        check_weapons()
        if mode.value ~= 'Fishing' then rod_may_go = os.clock() + 3 end
    end
    if self_command_custom then self_command_custom(word == 'gear' and 'offensemode' or word == 'weapon' and 'weaponmode' or word) end
    display_box_update()
    wear_now()
end

local function show_modes()
    for _, m in ipairs(modes_in_use()) do
        local options = {}
        for i, option in ipairs(m[2]) do options[i] = i == m[2].index and '[' .. option .. ']' or option end
        windower.add_to_chat(207, ('%s  (%s, //gs c %s):  %s'):format(m[3], m[4], m[1], table.concat(options, '  ')))
    end
end

-- The names of all sets with gear in them, like Midcast.Cure, and the sets by name.
local function all_sets()
    local names, by_name = {}, {}
    local inside = {} -- a set can have itself in it
    local function look(set, path)
        if inside[set] then return end
        inside[set] = true
        local has_gear
        for key, value in pairs(set) do
            if GS.slot_map[key] then has_gear = true
            elseif type(value) == 'table' and type(key) == 'string' then look(value, path == '' and key or path .. '.' .. key) end
        end
        inside[set] = nil
        if has_gear and path ~= '' then names[#names + 1], by_name[path] = path, set end
    end
    look(sets, '')
    table.sort(names)
    return names, by_name
end

local function list_sets(word)
    local found = {}
    for _, name in ipairs((all_sets())) do if name:lower():find(word, 1, true) then found[#found + 1] = name end end
    if #found == 0 then return say('No set with "' .. word .. '" in its name') end
    for i = 1, math.min(#found, 60), 5 do windower.add_to_chat(207, table.concat(found, ',  ', i, math.min(i + 4, #found))) end
    if #found > 60 then say(#found - 60 .. ' more. Add a word, like //gs c sets cure') end
end

local function wear_set(word)
    local names, by_name = all_sets()
    local best
    for _, name in ipairs(names) do
        local low = name:lower()
        if low == word then best = name break end
        if not best and low:sub(-#word - 1) == '.' .. word then best = name end -- "cure" finds Midcast.Cure
    end
    if not best then return say('No set called ' .. word .. '. Look for one with //gs c sets <word>') end
    held = best
    equip(by_name[best])
    say('Wearing ' .. best .. ' until you type //gs c auto')
    display_box_update()
end

local function release()
    held, kiting = nil, false
    say('Automatic again')
    display_box_update()
    wear_now()
end

local function hold()
    if held then return release() end
    held = 'this gear'
    say('Keeping this on until you type //gs c auto')
    display_box_update()
end

local COMMANDS = {['update auto'] = function() wear_now() end, autopilot = function() report(true) end,
    modes = show_modes, sets = list_sets, auto = release, hold = hold}

function COMMANDS.kite(word)
    if word ~= '' and word ~= 'on' and word ~= 'off' then return say('Kiting is on or off: //gs c kite on') end
    kiting = word == 'on' or word == '' and not kiting
    held = nil -- or the gear you were holding stays on
    say(kiting and 'Kiting: DT gear and running speed until you type //gs c kite again' or 'Kiting off')
    display_box_update()
    wear_now()
end

function COMMANDS.wear(name) if name == '' then hold() else wear_set(name) end end
function COMMANDS.use(name) if name == '' then say('Use what? Like //gs c use warp ring') else use_item(name) end end

-- The rods you carry, best first.
local function my_rods()
    learn_rods()
    local list, rank = {}, {}
    for i, name in ipairs(BEST_RODS) do rank[name] = i end
    for _, name in pairs(rods) do if count(name) > 0 then list[#list + 1] = name end end
    table.sort(list, function(a, b)
        local x, y = rank[a] or 99, rank[b] or 99
        if x ~= y then return x < y end
        return a < b
    end)
    return list
end

function COMMANDS.fish()
    if rod_on() then
        if state.WeaponMode.value == 'Fishing' then mode_command('weapon', state.WeaponMode[1]) end -- or it goes right back on
        rod_may_go = os.clock() + 3
        put_on({range = empty, ammo = empty})
        say('Your fishing rod comes off')
        return wear_now()
    end
    if player.status == 'Engaged' then return say('Finish the fight first') end
    local rod = settings.rod
    if rod == 'best' then rod = my_rods()[1] end
    if not rod then return say('You are not carrying a fishing rod') end
    if count(rod) == 0 then return say('You are not carrying ' .. rod .. '. Pick another with //gs c rod <name>, or //gs c rod best') end
    rod_may_go = 0
    put_on({range = rod, ammo = not baits[worn('ammo')] and empty or nil})
    say(rod .. ' goes on. Now put on your bait or lure')
end

function COMMANDS.rod(word)
    local mine = my_rods()
    if word == '' then
        return say('Your rod on every job: ' .. settings.rod .. '. You carry ' .. (#mine > 0 and table.concat(mine, ', ') or 'none'))
    end
    local pick = word == 'best' and word or rods[word]
    if not pick then -- part of a name will do, if you carry it
        for _, name in ipairs(mine) do if name:lower():find(word, 1, true) then pick = name break end end
    end
    if not pick then return say('You carry no fishing rod called ' .. word) end
    settings.rod = pick
    config.save(settings)
    say('Your rod on every job: ' .. pick)
end

function COMMANDS.food()
    if Food == '' then return say('Food is not set in this job file') end
    local type_it = windower.autopilot_type or windower.chat.input
    type_it('/item "' .. Food .. '" <me>')
end

function COMMANDS.temps()
    local drinks = {}
    for i, who in ipairs({'Monarch', 'Braver', 'Fighter', 'Champion', 'Soldier', 'Barbarian'}) do drinks[i] = 'input /item "' .. who .. '\'s Drink" <me>' end
    windower.send_command(table.concat(drinks, ';wait 2.5;'))
end

function COMMANDS.display()
    settings.visible = not settings.visible
    config.save(settings)
    display_box_update()
end

function COMMANDS.stats(word)
    if word == 'all' then
        settings.stats, settings.stats_all = true, not settings.stats_all
        say(settings.stats_all and 'Showing all your stats' or 'Showing your DT, haste, hit, crit and double attack')
    else
        settings.stats = not settings.stats
    end
    config.save(settings)
    last_stats = 0 -- the lines are made again right away
    draw_box()
end

function COMMANDS.info()
    settings.sets = not settings.sets
    if settings.sets then settings.info = true end
    config.save(settings)
    say('Telling you in chat which set is used ' .. (settings.sets and 'ON' or 'OFF. The Logs page in //ap ui still has it'))
end

function self_command(text)
    local whole = text:lower():trim()
    local word, rest = whole:match('^(%S+)%s*(.*)$')
    if not word then return show_modes() end
    word = OTHER_NAMES[word] or word
    for _, m in ipairs(MODES) do if m[1] == word then return mode_command(word, rest) end end
    if TELEPORTS[whole] then return use_item(TELEPORTS[whole]) end
    if COMMANDS[whole] then return COMMANDS[whole]('') end
    if COMMANDS[word] then return COMMANDS[word](rest) end
    if self_command_custom then self_command_custom(text) end
end

------------------------------------------------------------------ what happens around you

local LIGHT, DARKNESS = S {'Light', 'Lightning', 'Wind', 'Fire'}, S {'Dark', 'Ice', 'Water', 'Earth'}
-- In the order of the game's messages: Light, Darkness, Gravitation, Fragmentation, Distortion, Fusion, Compression, Liquefaction,
-- Induration, Reverberation, Transfixion, Scission, Detonation, Impaction.
local CHAINS = {LIGHT, DARKNESS, S {'Dark', 'Earth'}, S {'Lightning', 'Wind'}, S {'Ice', 'Water'}, S {'Light', 'Fire'}, S {'Dark'}, S {'Fire'},
    S {'Ice'}, S {'Water'}, S {'Light'}, S {'Earth'}, S {'Wind'}, S {'Lightning'}}
local RADIANCE, UMBRA = S {767, 769}, S {768, 770}

local function chain_elements(message)
    if not message then return end
    return CHAINS[message - 287] or CHAINS[message - 384] or RADIANCE:contains(message) and LIGHT or UMBRA:contains(message) and DARKNESS or nil
end

local TAGS = S {1, 2, 3, 4, 6, 14} -- what gives an enemy your Treasure Hunter: hits, shots, weaponskills, spells, abilities

-- The game says so when Treasure Hunter goes up, whoever did it: 603 from a hit, 608 from an ability.
local function hear_hunted(act)
    for _, t in pairs(act.targets) do
        for _, hit in pairs(t.actions or {}) do
            if hit.message == 603 or hit.message == 608 then hunted[t.id] = {level = hit.param, sure = true} end
            if hit.add_effect_message == 603 or hit.add_effect_message == 608 then hunted[t.id] = {level = hit.add_effect_param, sure = true} end
        end
    end
end

windower.raw_register_event('action', function(act)
    hear_hunted(act)
    local first = act.targets[1]
    if not first then return end
    local hit = first.actions and first.actions[1]
    local elements = hit and chain_elements(hit.add_effect_message)
    if elements then chain = {target = first.id, at = os.clock(), elements = elements}
    elseif act.category == 3 and chain.target == first.id then chain = {} end -- a weaponskill without a skillchain ends it

    local me = windower.ffxi.get_player()
    if me and act.actor_id == me.id and TAGS:contains(act.category) and not tagged[first.id] then
        local mob = windower.ffxi.get_mob_by_id(first.id)
        if mob and mob.is_npc then
            tagged[first.id] = os.clock()
            local level = BIS and BIS.treasure_hunter and BIS.treasure_hunter() or 0
            if level > 0 and not hunted[first.id] then hunted[first.id] = {level = level} end
            if state.TreasureMode.value ~= 'None' then stale = true end
        end
    end
end)

windower.raw_register_event('action message', function(_, target, _, _, message)
    if message == 6 or message == 20 or message == 97 then tagged[target], hunted[target] = nil, nil end -- it died, and its number is used again
end)

windower.raw_register_event('incoming chunk', function(id, data)
    if id == 0x050 and data:byte(5) > 0 and put_on_by_hand(data) then stale = true end
end)

windower.raw_register_event('target change', function() if state.TreasureMode.value ~= 'None' then stale = true end end)

windower.raw_register_event('zone change', function()
    tagged, hunted, chain = {}, {}, {}
    free_item_slot()
    for _, k in pairs(kept) do k.till = 0 end -- it took you here, or you don't need it any more
    look_again = os.clock() + 5               -- by then the game has told what you wear
end)

local function watch_moving()
    local me = windower.ffxi.get_mob_by_target('me')
    if not me then return end
    local now = last_x and (me.x - last_x) ^ 2 + (me.y - last_y) ^ 2 + (me.z - last_z) ^ 2 > 0.01 or false
    last_x, last_y, last_z = me.x, me.y, me.z
    if now ~= moving then
        moving = now
        if me.status ~= 1 then stale = true end -- running gear is only for out of combat
    end
end

windower.raw_register_event('prerender', function()
    local now = os.clock()
    if now - last_tick < .2 then return end
    last_tick = now
    local line, was = hunted_on_target(), away
    away = windower.autopilot_has_box and windower.autopilot_has_box() or false
    if line ~= hunted_line or away ~= was then
        hunted_line = line
        draw_box()
    end
    if settings.stats and BIS and BIS.stats_tick and now - last_stats >= 1 then
        last_stats = now
        if BIS.stats_tick(now, settings.stats_all) then draw_box() end
    end
    if is_Busy and now > busy_until then is_Busy = false end
    if is_Busy then return end
    watch_moving()
    if keeps_over() then stale = true end
    if Cycle_Timer and now - last_job > (Cycle_Time or 2) then
        last_job = now
        Cycle_Timer()
    end
    if stale then
        stale = false
        equip_set_command()
    end
end)

------------------------------------------------------------------ starting and stopping

local KEYS = {['f12'] = 'gear', ['f11'] = 'th', ['f9'] = 'weapon',
    ['~f12'] = 'gear back', ['~f11'] = 'th back', ['~f9'] = 'weapon back', -- ~ is Shift
    ['^f12'] = 'jobmode', ['!f12'] = 'jobmode back', ['^f11'] = 'jobmode2', ['!f11'] = 'jobmode2 back', -- ^ is Ctrl, ! is Alt
    ['^f10'] = 'modes', ['^f9'] = 'hold'}

-- Each job file calls this once, after its settings.
function jobsetup(lockstyle, book, page)
    style = lockstyle
    wear_style()
    windower.send_command('wait 1;input /macro book ' .. book .. ';wait 1;input /macro set ' .. page)
    for key, command in pairs(KEYS) do windower.send_command('bind ' .. key .. ' gs c ' .. command) end
end

local unloaded
function file_unload()
    unloaded = true
    if BIS then BIS.stopped = true end
    for key in pairs(KEYS) do windower.send_command('unbind ' .. key) end
    if user_file_unload then user_file_unload() end
end

enable('main', 'sub', 'range', 'ammo', 'head', 'neck', 'left_ear', 'right_ear', 'body', 'hands', 'left_ring', 'right_ring', 'back', 'waist', 'legs', 'feet')

coroutine.schedule(function() -- once the job file has set its modes
    if unloaded then return end
    check_weapons()
    subjob_weapon(player.sub_job)
    display_box_update()
    report(true)
    equip_set_command()
end, 2)
