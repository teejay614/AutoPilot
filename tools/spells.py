"""Spells AutoPilot may cast, what each one is for, and what you can choose on the Magic tab."""
def tiers(name, n): return [name + x for x in (' V', ' IV', ' III', ' II', '')[5 - n:]]  # strongest first

# to: 'one' = cast on whoever you pick, 'me' = cast on yourself (spells ending in -ra also reach your party).
# group: only one of these can be up at a time.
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

# Status effects to remove, most urgent first. Only buff ids these spells can really take off: auras come straight back.
REMOVALS = [
    {'name': 'Doom', 'spell': 'Cursna', 'status': [15]},
    {'name': 'Curse', 'spell': 'Cursna', 'status': [9, 20, 30]},
    {'name': 'Petrification', 'spell': 'Stona', 'status': [7, 18]},
    {'name': 'Max HP Down', 'spell': 'Erase', 'status': [144]},
    {'name': 'Sleep', 'spell': 'Cure', 'status': [2, 19, 193], 'about': 'Wakes them with Cure, or Curaga for several'},
    {'name': 'Paralysis', 'spell': 'Paralyna', 'status': [4]},
    {'name': 'Silence', 'spell': 'Silena', 'status': [6]},
    {'name': 'Slow and Elegy', 'spell': 'Erase', 'status': [13, 194]},
    {'name': 'Poison', 'spell': 'Poisona', 'status': [3]},
    {'name': 'Blindness', 'spell': 'Blindna', 'status': [5]},
    {'name': 'Disease and Plague', 'spell': 'Viruna', 'status': [8, 31]},
    {'name': 'Bind and Weight', 'spell': 'Erase', 'status': [11, 12]},
    {'name': 'Addle', 'spell': 'Erase', 'status': [21]},
    {'name': 'Dia, Bio and other damage', 'spell': 'Erase', 'status': [134, 135, 186, 128, 129, 130, 131, 132, 133, 192]},
    {'name': 'Max MP and TP Down', 'spell': 'Erase', 'status': [145, 189]},
    {'name': 'Lowered stats', 'spell': 'Erase', 'status': [136, 137, 138, 139, 140, 141, 142, 146, 147, 148, 149, 167, 174, 175, 404]},
]

# HP one cast restores with good cure gear. AutoPilot corrects these from what your own spells do.
CURES = {'Cure': 90, 'Cure II': 200, 'Cure III': 450, 'Cure IV': 900, 'Cure V': 1100, 'Cure VI': 1400}
CURAGAS = {'Curaga': 150, 'Curaga II': 300, 'Curaga III': 450, 'Curaga IV': 1100, 'Curaga V': 1500}

# Strongest first.
RAISES = ['Arise', 'Raise III', 'Raise II', 'Raise']

# What Accession can spread to your party. Not Haste, Reraise or raises, nor what only another main job can cast.
ACCESSION = {*(tiers('Cure', 4)), 'Erase', 'Paralyna', 'Poisona', 'Blindna', 'Silena', 'Stona', 'Viruna', 'Cursna', *tiers('Protect', 5), *tiers('Shell', 5),
             *tiers('Regen', 5), 'Refresh', 'Adloquium', 'Phalanx', 'Stoneskin', 'Blink', 'Aquaveil',
             *(n for name, b in BUFFS.items() if b.get('group') == 'storm' for n in b['spells']), *(b['spells'][-1] for n, b in BUFFS.items() if b.get('group') == 'enspell' and n != 'Enlight')}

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
