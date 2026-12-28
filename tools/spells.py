"""Spells AutoPilot may cast, what each one is for, and what you can choose on the Magic tab."""
def tiers(name, n): return [name + x for x in (' V', ' IV', ' III', ' II', '')[5 - n:]]  # strongest first

# to: 'one' = cast on whoever you pick, 'me' = cast on yourself (spells ending in -ra also reach your party).
# group: only one of these can be up at a time.
# enemy: cast on the enemy you fight, and the buff goes to you. The game's spell list doesn't say which buff, so status does.
BUFFS = {
    'Adloquium': {'spells': ['Adloquium'], 'to': 'one', 'about': 'Regain'},
    'Aquaveil': {'spells': ['Aquaveil'], 'to': 'me', 'about': 'Fewer interrupted spells'},
    'Auspice': {'spells': ['Auspice'], 'to': 'me', 'about': 'Subtle Blow for your party'},
    'Blink': {'spells': ['Blink'], 'to': 'me', 'about': 'Shadows that absorb hits'},
    'Cocoon': {'spells': ['Cocoon'], 'to': 'me', 'about': 'More defense. Blue magic, so set it first'},
    'Crusade': {'spells': ['Crusade'], 'to': 'me', 'about': 'More enmity'},
    'Enlight': {'spells': ['Enlight II', 'Enlight'], 'to': 'me', 'about': 'Your attacks add light damage and are more accurate', 'group': 'enspell'},
    'Haste': {'spells': ['Haste II', 'Haste'], 'to': 'one', 'about': 'Faster attacks and spells', 'group': 'speed'},
    'Flurry': {'spells': ['Flurry II', 'Flurry'], 'to': 'one', 'about': 'Faster ranged attacks. Replaces Haste', 'group': 'speed'},
    'Klimaform': {'spells': ['Klimaform'], 'to': 'me', 'about': 'More magic accuracy in matching weather'},
    'Metallic Body': {'spells': ['Metallic Body'], 'to': 'me', 'about': 'Absorbs damage, like Stoneskin. Blue magic, so set it first'},
    'Phalanx': {'spells': ['Phalanx'], 'to': 'me', 'about': 'Less damage taken'},
    'Phalanx II': {'spells': ['Phalanx II'], 'to': 'one', 'about': 'Less damage taken'},
    'Protect': {'spells': tiers('Protect', 5), 'area': tiers('Protectra', 5), 'to': 'one', 'about': 'More defense. Uses Protectra when several need it'},
    'Refresh': {'spells': tiers('Refresh', 3), 'to': 'one', 'about': 'Restores MP'},
    'Regen': {'spells': tiers('Regen', 5), 'to': 'one', 'about': 'Restores HP'},
    'Reraise': {'spells': tiers('Reraise', 4), 'to': 'me', 'about': 'Get back up when knocked out'},
    'Reprisal': {'spells': ['Reprisal'], 'to': 'me', 'about': 'Blocks more with your shield, and hurts enemies when you do'},
    'Shell': {'spells': tiers('Shell', 5), 'area': tiers('Shellra', 5), 'to': 'one', 'about': 'Less magic damage. Uses Shellra when several need it'},
    'Stoneskin': {'spells': ['Stoneskin'], 'to': 'me', 'about': 'Absorbs damage'},
    'Utsusemi': {'spells': ['Utsusemi: San', 'Utsusemi: Ni', 'Utsusemi: Ichi'], 'to': 'me', 'about': 'Shadows that take hits for you. Casts whichever is ready once they are gone, and needs its tools', 'any': True},
    'Migawari': {'spells': ['Migawari: Ichi'], 'to': 'me', 'about': 'Saves you from one huge hit'},
    'Kakka': {'spells': ['Kakka: Ichi'], 'to': 'me', 'about': 'More Store TP'},
    'Myoshu': {'spells': ['Myoshu: Ichi'], 'to': 'me', 'about': 'More Subtle Blow'},
    'Gekka': {'spells': ['Gekka: Ichi'], 'to': 'me', 'about': 'More enmity', 'group': 'enmity'},
    'Yain': {'spells': ['Yain: Ichi'], 'to': 'me', 'about': 'Less enmity', 'group': 'enmity'},
    'Foil': {'spells': ['Foil'], 'to': 'me', 'about': "Dodges special attacks more, and gets the enemy's attention"},
    'Endark': {'spells': ['Endark II', 'Endark'], 'to': 'me', 'about': 'Your attacks add dark damage, with more attack and accuracy', 'group': 'enspell'},
    'Dread Spikes': {'spells': ['Dread Spikes'], 'to': 'me', 'about': 'Takes HP from enemies that hit you', 'group': 'spikes'},
    'Temper': {'spells': ['Temper II', 'Temper'], 'to': 'me', 'about': 'More multiple attacks'},
}
for party, own, what in (('Barfira', 'Barfire', 'fire'), ('Barblizzara', 'Barblizzard', 'ice'), ('Baraera', 'Baraero', 'wind'),
                         ('Barstonra', 'Barstone', 'earth'), ('Barthundra', 'Barthunder', 'lightning'), ('Barwatera', 'Barwater', 'water')):
    BUFFS[party] = {'spells': [party, own], 'to': 'me', 'about': f'Resist {what}', 'group': 'element'}
for party, own, what in (('Barsleepra', 'Barsleep', 'sleep'), ('Barpoisonra', 'Barpoison', 'poison'), ('Barparalyzra', 'Barparalyze', 'paralysis'),
                         ('Barblindra', 'Barblind', 'blindness'), ('Barsilencera', 'Barsilence', 'silence'), ('Barpetra', 'Barpetrify', 'petrification'),
                         ('Barvira', 'Barvirus', 'disease and plague'), ('Baramnesra', 'Baramnesia', 'amnesia')):
    BUFFS[party] = {'spells': [party, own], 'to': 'me', 'about': f'Resist {what}', 'group': 'status'}
for stat in ('STR', 'DEX', 'VIT', 'AGI', 'INT', 'MND', 'CHR'):
    BUFFS['Boost-' + stat] = {'spells': ['Boost-' + stat, 'Gain-' + stat], 'to': 'me', 'about': f'More {stat}', 'group': 'stat'}
for name in ('Blaze', 'Ice', 'Shock'):
    BUFFS[name + ' Spikes'] = {'spells': [name + ' Spikes'], 'to': 'me', 'about': 'Hurts enemies that hit you', 'group': 'spikes'}
for name, what in (('fire', 'fire'), ('blizzard', 'ice'), ('aero', 'wind'), ('stone', 'earth'), ('thunder', 'lightning'), ('water', 'water')):
    BUFFS['En' + name] = {'spells': ['En' + name + ' II', 'En' + name], 'to': 'me', 'about': f'Your attacks add {what} damage', 'group': 'enspell'}
for name, what in (('Aurora', 'light'), ('Fire', 'fire'), ('Hail', 'ice'), ('Rain', 'water'), ('Sand', 'earth'), ('Thunder', 'lightning'), ('Void', 'dark'), ('Wind', 'wind')):
    BUFFS[name + 'storm'] = {'spells': [name + 'storm II', name + 'storm'], 'to': 'one', 'about': f'Calls {what} weather', 'group': 'storm'}

for i, stat in enumerate(('STR', 'DEX', 'VIT', 'AGI', 'INT', 'MND', 'CHR')): # the game has two buffs with the same name for each
    BUFFS['Absorb-' + stat] = {'spells': ['Absorb-' + stat], 'to': 'me', 'enemy': True, 'status': [80 + i, 119 + i], 'about': f'Takes {stat} from your enemy and gives it to you'}
BUFFS['Absorb-ACC'] = {'spells': ['Absorb-ACC'], 'to': 'me', 'enemy': True, 'status': [90, 553], 'about': 'Takes accuracy from your enemy and gives it to you'}
BUFFS['Drain II'] = {'spells': ['Drain III', 'Drain II'], 'to': 'me', 'enemy': True, 'status': [88], 'any': True, 'about': 'Takes HP from your enemy, and can go over your maximum. Drain III too, if you have it'}

# Status effects to remove, most urgent first. Only buff ids these spells can really take off: auras come straight back.
# waltz: what Dancer's Healing Waltz takes off too. Not Doom, Petrification, songs or helix (BG Wiki, December 2026).
REMOVALS = [
    {'name': 'Doom', 'spell': 'Cursna', 'status': [15]},
    {'name': 'Curse', 'spell': 'Cursna', 'status': [9, 20, 30], 'waltz': [9]},
    {'name': 'Petrification', 'spell': 'Stona', 'status': [7, 18]},
    # They fight for the enemy until it ends, so put them to sleep. Only spells for one, best first.
    {'name': 'Charm', 'spell': 'Sleep', 'spells': ['Sleep II', 'Repose', 'Sleep', 'Foe Lullaby II', 'Foe Lullaby'], 'status': [14, 17],
        'about': 'Puts them to sleep, as they fight for the enemy until it ends'},
    {'name': 'Max HP Down', 'spell': 'Erase', 'status': [144], 'waltz': [144]},
    {'name': 'Sleep', 'spell': 'Cure', 'status': [2, 19, 193], 'about': 'Wakes them with Cure, or Curaga for several'},
    {'name': 'Paralysis', 'spell': 'Paralyna', 'status': [4], 'waltz': [4]},
    {'name': 'Silence', 'spell': 'Silena', 'status': [6], 'waltz': [6]},
    {'name': 'Slow and Elegy', 'spell': 'Erase', 'status': [13, 194], 'waltz': [13]},
    {'name': 'Poison', 'spell': 'Poisona', 'status': [3], 'waltz': [3]},
    {'name': 'Blindness', 'spell': 'Blindna', 'status': [5], 'waltz': [5]},
    {'name': 'Disease and Plague', 'spell': 'Viruna', 'status': [8, 31], 'waltz': [8, 31]},
    {'name': 'Bind and Weight', 'spell': 'Erase', 'status': [11, 12], 'waltz': [11, 12]},
    {'name': 'Addle', 'spell': 'Erase', 'status': [21], 'waltz': [21]},
    {'name': 'Dia, Bio and other damage', 'spell': 'Erase', 'status': [134, 135, 186], 'waltz': [134, 135]},
    {'name': 'Max MP and TP Down', 'spell': 'Erase', 'status': [145, 189], 'waltz': [145, 189]},
    {'name': 'Flash', 'spell': 'Erase', 'status': [156], 'waltz': [156]},
    {'name': 'Burn, Frost and the like', 'spell': 'Erase', 'status': [128, 129, 130, 131, 132, 133], 'waltz': [128, 129, 130, 131, 132, 133], 'about': 'Burn, Frost, Choke, Rasp, Shock and Drown'},
    {'name': 'Requiem', 'spell': 'Erase', 'status': [192]},
    {'name': 'Nocturne', 'spell': 'Erase', 'status': [223]},
    {'name': 'Lowered stats', 'spell': 'Erase', 'status': [136, 137, 138, 139, 140, 141, 142, 146, 147, 148, 149, 167, 174, 175, 404], 'waltz': [136, 137, 138, 139, 140, 141, 142, 146, 147, 148, 149, 167, 174, 175, 404]},
]

# Buffs a job in your party does better, so you leave them to it: a paladin's Protect is stronger with a shield,
# a red mage has Haste II and Refresh III, and a scholar's Regen is stronger.
BETTER = {'Protect': {'PLD': True}, 'Haste': {'RDM': True}, 'Refresh': {'RDM': True}, 'Regen': {'SCH': True}}

# HP one cast restores with good cure gear. AutoPilot corrects these from what your own spells do.
CURES = {'Cure': 90, 'Cure II': 200, 'Cure III': 450, 'Cure IV': 900, 'Cure V': 1100, 'Cure VI': 1400}
CURAGAS = {'Curaga': 150, 'Curaga II': 300, 'Curaga III': 450, 'Curaga IV': 1100, 'Curaga V': 1500}

# Strongest first.
RAISES = ['Arise', 'Raise III', 'Raise II', 'Raise']

# What Accession can spread to your party. Not Haste, Reraise or raises, nor what only another main job can cast.
ACCESSION = {*(tiers('Cure', 4)), 'Erase', 'Paralyna', 'Poisona', 'Blindna', 'Silena', 'Stona', 'Viruna', 'Cursna', *tiers('Protect', 5), *tiers('Shell', 5),
             *tiers('Regen', 5), 'Refresh', 'Adloquium', 'Phalanx', 'Stoneskin', 'Blink', 'Aquaveil',
             *(n for name, b in BUFFS.items() if b.get('group') == 'storm' for n in b['spells']), *(b['spells'][-1] for n, b in BUFFS.items() if b.get('group') == 'enspell' and n not in ('Enlight', 'Endark'))}

# Job abilities that help with magic. buff: what shows they worked, 0 = nothing does.
HELPERS = {
    'Accession': {'jobs': ['SCH'], 'buff': 366, 'about': 'Spreads a cure, a status removal or a buff to your party. Costs double MP and one stratagem'},
    'Devotion': {'jobs': ['WHM'], 'main': True, 'buff': 0, 'about': 'Gives someone MP for a quarter of your HP, while you are above 70% HP'},
    'Martyr': {'jobs': ['WHM'], 'main': True, 'buff': 0, 'about': 'Heals someone at once for a quarter of your HP, while you are above 60% HP'},
    'Addendum: White': {'jobs': ['SCH'], 'buff': 401, 'about': 'Keeps it up after Light Arts. Scholars need it to remove status effects'},
    'Afflatus Solace': {'jobs': ['WHM'], 'buff': 417, 'about': 'Keeps it up, for stronger cures. Not while Afflatus Misery is up'},
    'Divine Caress': {'jobs': ['WHM'], 'buff': 453, 'about': 'Right before removing a status effect, so it is resisted next time'},
    'Divine Seal': {'jobs': ['WHM'], 'buff': 78, 'about': 'Right before curing someone in danger. Doubles that cure'},
    'Light Arts': {'jobs': ['SCH'], 'buff': 358, 'about': 'Keeps it up, for cheaper and faster white magic. Not while Dark Arts is up'},
    'Sublimation': {'jobs': ['SCH'], 'buff': 187, 'about': 'Stores MP slowly, and gives it back when you are below 50% MP'},
}

# What to cast on enemies to weaken them, strongest first. Not sleep, bind or break: those stop a fight instead of helping it.
DEBUFFS = {
    'Dia': {'spells': ['Dia III', 'Dia II', 'Dia'], 'status': [134, 135], 'about': 'Lowers defense and hurts it slowly. Not while Bio is on it'},
    'Slow': {'spells': ['Slow II', 'Slow'], 'status': [13, 194], 'about': 'It attacks less often'},
    'Paralyze': {'spells': ['Paralyze II', 'Paralyze'], 'status': [4], 'about': 'It sometimes loses its turn'},
    'Silence': {'spells': ['Silence'], 'status': [6], 'about': "It can't cast spells"},
    'Addle': {'spells': ['Addle II', 'Addle'], 'status': [21], 'about': 'It casts slower and less accurately'},
    'Blind': {'spells': ['Blind II', 'Blind'], 'status': [5], 'about': 'It misses more often'},
    'Distract': {'spells': ['Distract III', 'Distract II', 'Distract'], 'status': [148], 'about': 'Easier to hit'},
    'Frazzle': {'spells': ['Frazzle III', 'Frazzle II', 'Frazzle'], 'status': [404], 'about': 'Easier to hit with magic'},
    'Inundation': {'spells': ['Inundation'], 'status': [597], 'about': 'Stronger skillchains when people use different weapon types'},
    'Gravity': {'spells': ['Gravity II', 'Gravity'], 'status': [12], 'about': 'It moves slower and dodges less'},
    'Poison': {'spells': ['Poison II', 'Poison'], 'status': [3], 'about': 'Hurts it slowly'},
    'Bio': {'spells': ['Bio III', 'Bio II', 'Bio'], 'status': [135, 134], 'about': 'Lowers attack and hurts it slowly. Not while Dia is on it'},
    'Flash': {'spells': ['Flash'], 'status': [156], 'about': 'It misses for a moment, and turns to you'},
    'Elegy': {'spells': ['Carnage Elegy', 'Battlefield Elegy'], 'status': [194, 13], 'about': 'It attacks less often. A song, so it costs no MP'},
    'Requiem': {'spells': ['Foe Requiem VII', 'Foe Requiem VI', 'Foe Requiem V', 'Foe Requiem IV', 'Foe Requiem III', 'Foe Requiem II', 'Foe Requiem'], 'status': [192], 'about': 'Hurts it slowly. A song, so it costs no MP'},
    'Nocturne': {'spells': ['Pining Nocturne'], 'status': [223], 'about': 'It casts slower and less accurately. A song, so it costs no MP'},
    # Each of these removes the next one and is removed by the one before, so one only goes on when neither is there. That leaves three at once.
    'Burn': {'spells': ['Burn'], 'status': [128, 129, 133], 'about': 'Lowers INT and hurts it slowly. Not while Frost or Drown is on it'},
    'Frost': {'spells': ['Frost'], 'status': [129, 130, 128], 'about': 'Lowers AGI and hurts it slowly. Not while Choke or Burn is on it'},
    'Choke': {'spells': ['Choke'], 'status': [130, 131, 129], 'about': 'Lowers VIT and hurts it slowly. Not while Rasp or Frost is on it'},
    'Rasp': {'spells': ['Rasp'], 'status': [131, 132, 130], 'about': 'Lowers DEX and hurts it slowly. Not while Shock or Choke is on it'},
    'Shock': {'spells': ['Shock'], 'status': [132, 133, 131], 'about': 'Lowers MND and hurts it slowly. Not while Drown or Rasp is on it'},
    'Drown': {'spells': ['Drown'], 'status': [133, 128, 132], 'about': 'Lowers STR and hurts it slowly. Not while Burn or Shock is on it'},
}

# Damage for magic bursts, strongest first. Nothing that hits a whole group.
NUKES = {
    'Holy': ['Holy II', 'Holy'], 'Banish': ['Banish III', 'Banish II', 'Banish'],
    **{n: [n + ' VI', *tiers(n, 5)] for n in ('Thunder', 'Blizzard', 'Fire', 'Aero', 'Water', 'Stone')},
    'Helix': [h + t for t in (' II', '') for h in ('Luminohelix', 'Noctohelix', 'Ionohelix', 'Cryohelix', 'Pyrohelix', 'Anemohelix', 'Hydrohelix', 'Geohelix')],
    'Comet': ['Comet'], 'Drain': ['Drain III', 'Drain II', 'Drain'], 'Aspir': ['Aspir III', 'Aspir II', 'Aspir'],
}

# What each kind of song does, by the buff it gives.
SONG_KINDS = {195: 'Restores HP', 196: 'Restores MP', 197: 'Defense', 198: 'Attack', 199: 'Accuracy', 200: 'Ranged accuracy', 201: 'Evasion', 202: 'Resist sleep', 203: 'Resist poison',
    205: 'Resist blindness', 206: 'Resist silence', 207: 'Resist petrification', 209: 'Resist curse', 210: 'Resist bind', 213: 'Damage', 214: 'Faster attacks', 215: 'One stat', 216: 'Resist one element',
    218: 'Get back up when knocked out', 219: 'Move faster', 220: 'Less enmity lost', 221: 'Less enmity', 222: 'Saves you from one huge hit'}

# The total to stop at, and the one to get away from.
ROLLS = {
    "Allies'": (3, 10, 'Skillchain damage'), "Avenger's": (4, 8, 'Counter'), 'Beast': (4, 8, 'Pet attack'), "Blitzer's": (4, 9, 'Attack speed'), "Bolter's": (3, 9, 'Movement speed'), "Caster's": (2, 7, 'Fast Cast'),
    'Chaos': (4, 8, 'Attack'), 'Choral': (2, 6, 'Fewer interrupted spells'), "Companion's": (2, 10, 'Pet Regen and Regain'), "Corsair's": (5, 9, 'Experience'), "Courser's": (3, 9, 'Snapshot'), "Dancer's": (3, 7, 'Regen'),
    'Drachen': (4, 8, 'Pet accuracy'), "Evoker's": (5, 9, 'Refresh'), "Fighter's": (5, 9, 'Double Attack'), "Gallant's": (3, 7, 'Defense'), "Healer's": (3, 7, 'Cure potency received'), "Hunter's": (4, 8, 'Accuracy'),
    "Magus's": (2, 6, 'Magic defense'), "Miser's": (5, 7, 'Save TP'), "Monk's": (3, 7, 'Subtle Blow'), "Naturalist's": (3, 7, 'Enhancing magic duration'), 'Ninja': (4, 8, 'Evasion'), 'Puppet': (3, 7, 'Pet magic attack'),
    "Rogue's": (5, 9, 'Critical hits'), "Runeist's": (4, 8, 'Magic evasion'), 'Samurai': (2, 6, 'Store TP'), "Scholar's": (2, 6, 'Conserve MP'), "Tactician's": (5, 8, 'Regain'), "Warlock's": (4, 8, 'Magic accuracy'), "Wizard's": (5, 9, 'Magic attack'),
}

GEO = {'Regen': 'Restores HP', 'Refresh': 'Restores MP', 'Haste': 'Faster attacks', **{x: '' for x in ('STR', 'DEX', 'VIT', 'AGI', 'INT', 'MND', 'CHR')}, 'Fury': 'Attack', 'Barrier': 'Defense', 'Acumen': 'Magic attack',
    'Fend': 'Magic defense', 'Precision': 'Accuracy', 'Voidance': 'Evasion', 'Focus': 'Magic accuracy', 'Attunement': 'Magic evasion', 'Poison': 'Enemy: hurts it slowly', 'Wilt': 'Enemy: less attack', 'Frailty': 'Enemy: less defense',
    'Fade': 'Enemy: less magic attack', 'Malaise': 'Enemy: less magic defense', 'Slip': 'Enemy: less accuracy', 'Torpor': 'Enemy: less evasion', 'Vex': 'Enemy: less magic accuracy', 'Languor': 'Enemy: less magic evasion', 'Slow': 'Enemy: attacks less often',
    'Paralysis': 'Enemy: sometimes loses its turn', 'Gravity': 'Enemy: moves slower'}
RUNES = {'Ignis': 'Fire', 'Gelus': 'Ice', 'Flabra': 'Wind', 'Tellus': 'Earth', 'Sulpor': 'Thunder', 'Unda': 'Water', 'Lux': 'Light', 'Tenebrae': 'Dark'}
DISPELS = ['Dispel', 'Magic Finale', 'Blank Gaze'] # take a buff off the enemy
