"""Makes docs/commands.js, the Commands page of the editor, from lib/help.lua and the code. Needs lupa, like the tests.

    python tools/commands.py            write it again, after a change to a command or its help
    python tools/commands.py --check    only say whether it is up to date. tests/page.py does this too

What a command does and its lines come from lib/help.lua, and its other names from the code. Here is only what those don't know:
the group of each command, one example, what kind it is, what its <words> mean, and the own commands of the built-in addons.
A command or word that is missing somewhere stops it. tests/test_commandpage.lua tries the examples, kinds and old names in the pretend game.
"""
import json, pathlib, re, sys
from lupa import lua51

root = pathlib.Path(__file__).resolve().parent.parent
OUT = root / 'docs/commands.js'

# The groups of the page: (name, what is in it, {command: example}). An example is something that works when you type it.
GROUPS = [
    ('First steps', 'Start and stop, choose what AutoPilot does for you, and the boxes on your screen.', {'on / off': 'on', 'ui': 'ui', 'help': 'help ws', 'use': 'use just fishing', 'yourturn': 'yourturn on', 'gm': 'gm', 'zone': 'zone on', 'overlay': 'overlay full', 'order': 'order cures weaponskills',
        'hold': 'hold hp 30 weaponskills'}),
    ('Weaponskills and abilities', 'Which weaponskills it uses and when, skillchains, job abilities and answers to enemy moves.', {'ws': 'ws tp 1500', 'area': 'area 3', 'sc': 'sc auto', 'chain': 'chain clear', 'spam': 'spam on', 'ja': 'ja berserk off', 'lasts': 'lasts', 'react': 'react stun mortal ray'}),
    ('Fights and moving', 'Which enemies it fights, where it stands and how far it goes.', {'combat': 'combat on', 'fight': 'fight party', 'enemy': 'enemy list', 'pull': 'pull add provoke', 'run': 'run close', 'range': 'range 12', 'back': 'back 1', 'side': 'side behind',
        'face': 'face on', 'camp': 'camp here', 'route': 'route list', 'follow': 'follow t'}),
    ('Healing', 'Cures, status effects and raising, for you and your party.', {'cure': 'cure hp 75', 'cura': 'cura on', 'waltz': 'waltz on', 'blue': 'blue on', 'status': 'status paralysis off', 'raise': 'raise on', 'helper': 'helper list'}),
    ('Magic and pets', 'Buffs, debuffs, bursts, songs, rolls, geomancy, runes and blood pacts.', {'buff': 'buff haste on', 'debuff': 'debuff slow on', 'dispel': 'dispel on', 'burst': 'burst holy on', 'song': 'song add victory march', 'roll': 'roll chaos > samurai', 'geo': 'geo indi fury',
        'rune': 'rune ignis ignis lux', 'pact': 'pact volt strike', 'skillup': 'skillup 400', 'default': 'default cures'}),
    ('Trusts, medicine and food', 'Who it calls, and which items it uses on you.', {'trust': 'trust save', 'med': 'med add echo drops', 'food': 'food add sushi', 'callout': 'callout list', 'posts': 'posts off', 'invite': 'invite add Joachim'}),
    ('Gear', 'GearSwap, gear modes, and which gear is best.', {'gearswap': 'gs warp', 'gear': 'gear DT', 'weapon': 'weapon Chango', 'lowhp': 'lowhp on', 'needs': 'needs', 'best': 'best war', 'fit': 'fit war'}),
    ('Fishing, crafting and prices', 'Catch, make, buy and sell.', {'fish': 'fish limit 50', 'craft': 'craft bronze ingot 12', 'watch': 'watch add shard of mercy 350k', 'auctions': 'auctions'}),
    ('Missions and content', 'What you finished, and what is left.', {'missions': 'missions promathia', 'quests': 'quests bastok', 'assault': 'assault lebros', 'gaol': 'gaol 1', 'besieged': 'besieged', 'sortie': 'sortie on'}),
    ('Profiles and logs', 'Keep, switch and share your settings, and write down what happens.', {'profile': 'profile next', 'export': 'export', 'import': 'import', 'reload': 'reload', 'diary': 'diary on', 'chatlog': 'chatlog on', 'damagelog': 'damagelog savage blade', 'heallog': 'heallog on', 'partylog': 'partylog on', 'log': 'log on', 'logs': 'logs save'}),
    ('Displays', 'The boxes of the old display addons, built in.', {'show': 'show list'}),
    ('Tools', 'Small helpers from other addons, built in, and a few that only AutoPilot has.', {'tools': 'tools'}),
]

# The label of each command. One whose first line in the help is NAME [on|off] is a switch by itself, so it isn't here.
KINDS = {
    'switch': ['on / off', 'posts', 'use', 'show', 'ja', 'spam'],
    'setting': ['overlay', 'order', 'hold', 'sc', 'chain', 'fight', 'enemy', 'range', 'back', 'side', 'watch'],
    'action': ['ui', 'route', 'follow', 'default', 'skillup', 'pact', 'craft', 'gear', 'weapon', 'profile', 'export', 'import', 'reload', 'logs', 'gm'],
    'shows': ['help', 'lasts', 'needs', 'best', 'fit', 'auctions', 'missions', 'quests', 'assault', 'gaol', 'besieged', 'tools'],
}

# What you can fill in for each <word>. A number like <1-99> and a choice like <a|b> explain themselves. 'command word' is for that command only.
ITEM, SPELL = 'the name of an item', 'the name of a spell'
WORDS = {
    'ability, spell or ranged': 'the name of a job ability or a spell, or the word ranged', 'alpha': 'a number from 0 to 255: how solid it is', 'area': 'the name of an area', 'avatar': 'the name of an avatar, like ramuh',
    'red': 'a number from 0 to 255', 'green': 'a number from 0 to 255', 'blue': 'a number from 0 to 255', 'chat': 'where to say it, like p for party or l for linkshell', 'choice': 'the name of a choice', 'choices': 'the same words as in GearSwap itself',
    'command': 'the name of a command, like ws', 'cure': 'the name of a cure, like cure vi', 'effect': 'the name of a status effect, like paralysis', 'enemy': 'the name of an enemy', 'factor': 'a number, like 1.5', 'feature': 'the name of a feature, as on the Config page',
    'file': 'the name of a file', 'first': 'the one that goes first', 'second': 'the one after it, and so on', 'how many': 'a number', 'item': ITEM, 'job': 'the three letters of a job, like war', 'layout': 'the name you gave a layout, like solo', 'level': 'a skill level, like 400', 'link': 'the web address that Slack gives you',
    'mode': 'the name of a mode in your job file', 'move': 'the name of an enemy move or spell', 'name': 'a name', 'name or ID': 'the name of an enemy, or its ID', 'names': 'names, with a space between them', 'new name': 'any name', 'old name': 'the name it has now', 'number': 'a number',
    'pixels': 'a number, like 32', 'price': 'a price in gil. 350k and 2m work too', 'role or name': 'a role like geo, or the name of a trust', 'roles or names': 'roles or names of trusts, with a comma between them', 'rune': 'the name of a rune, like ignis', 'seconds': 'a number of seconds',
    'set': 'the name of a set in your job file', 'slot': 'an equipment slot, like head, or all', 'song': 'the name of a song', 'spell': SPELL, 'stat': 'a number on the scoreboard, like acc', 'storyline': 'the name of a storyline, like promathia', 'text': 'what your job file listens to',
    'the rest': 'any of the other forms', 'value': 'what to set it to', 'waltz': 'the name of a waltz', 'what': 'weaponskills, abilities, healing, buffs, fights or moving', 'word': 'any word', 'ws': 'the name of a weaponskill', 'x': 'how far from the left, in pixels',
    'y': 'how far from the top, in pixels', 'yalms': 'a number of yalms', '> name': 'the player it is for', 'all': 'the word all',
    'area name': 'the name of a weaponskill', 'ws name': 'the name of a weaponskill, like savage blade', 'spam name': 'the name of a weaponskill', 'ja name': 'the name of a job ability', 'damagelog name': 'the name of a weaponskill or spell', 'helper name': 'the name of an ability',
    'buff name': 'the name of a buff. In "who", also the name of a player', 'burst name': SPELL + ', or its element', 'debuff name': 'the name of a debuff', 'cure name': 'the name of a player', 'fight name': 'the name of a player', 'follow name': 'the name of a player',
    'geo name': 'the name of a player', 'autojoin name': 'the name of a player', 'invite name': 'the name of a player', 'trusts|none': 'names of trusts with a comma between them, or none', 'role': 'carry, dps, healer, tank, support, geo, brd, cor or rdm', 'findall name': 'the name of a character', 'scoreboard name': 'the name of a player', 'roll name': 'the name of a player', 'song name': 'the name of a player', 'hunt name': 'the name of an NM, or of a key or item',
    'craft name': 'what you want to make', 'fish name': 'the name of a fish, an item or a bait', 'food name': 'the name of a food', 'pact name': 'the name of a blood pact', 'profile name': 'the name of a profile', 'pull name': 'the name of an ability or spell', 'route name': 'the name of a route',
    'trust name': 'the name of a trust, or of a preset', 'tools name': 'the name of a tool', 'order first': 'one of the words in this line', 'order second': 'the next one, and as many more as you like', 'roll first': 'the name of a roll, like chaos', 'roll second': 'the name of another roll',
    'name|none': 'the name of a weaponskill, or none', 'spell|off': 'the name of a spell, like fury, or off', 'element|off': 'an element, like fire, or off', 'mode|off': 'the name of a mode in your job file, or off',
    'me|everyone|a name': 'me, everyone or the name of a player', 'show name': 'the name of a display', 'help word': 'anything, like cure or trust', 'gearswap word': 'a part of the name of a set',
}
# What a form does, where the help leaves it out because it is clear in chat. By its first words. The others are in does_it().
DOES = {
    'use <fighting': 'a whole part with everything in it', 'use everything': 'every part and feature on', 'overlay full': 'the main box with what is on and the skillchain steps', 'overlay small': 'the main box without extra lines', 'overlay off': 'no main box',
    'lasts <enemy>': 'how long one enemy lasted', 'react remove': 'take a move off your list', 'fight off': "don't start fights", 'enemy remove': 'take it off your list', 'pull remove': 'take it off your list',
    'side any': 'where it stands when it fights', 'route rename': 'another name for a route', 'route delete': 'throw a route away', 'follow off': 'stop following', 'cure who': 'who gets cures', 'cura over': 'how many % too big it may be',
    'cura use': 'which ones it may use', 'blue hp': 'heal people below this HP%', 'blue danger': 'below this they go first, with the strongest', 'blue over': 'how many % too big it may be', 'blue use': 'which ones it may use', 'raise who': 'who it raises',
    'song remove': 'take it off your list', 'song nitro': 'nitro: Nightingale and Troubadour first. marcato and clarion: use those. others: sing again for who came too late. fight: only in fights', 'roll snake': 'snake, fold and crooked: use Snake Eye, Fold or Crooked Cards. fight: only in fights',
    'geo entrust': 'the Indi spell to give to another player', 'geo circle': 'use Full Circle, Blaze of Glory, Dematerialize, Ecliptic Attrition, Life Cycle or Radial Arcana. fight: only in fights', 'pact stop': 'stop, and do no pact', 'skillup stop': 'stop',
    'trust add': 'put a trust on your list', 'trust remove': 'take a trust off your list', 'trust preset [on|off]': 'use the list for jobs that have none of their own', 'trust preset new': 'make, rename or throw away one of these lists', 'med add': 'put it on your list',
    'med remove': 'take it off your list', 'food add': 'put it on your list', 'food remove': 'take it off your list', 'callout remove': "don't say this one", 'callout stun remove': "don't ask for Stun on this one", 'callout stun list': 'the moves it asks for Stun on', 'invite [on|off]': 'invite the players you allow when they ask, or not', 'invite list': 'how it is set, and who may ask', 'gear <mode>': 'the gear mode to go to', 'weapon <mode>': 'the weapon mode to go to', 'fish remove': 'take it off your list',
    'craft stop': 'stop after this one', 'watch add stack': 'the same, for a whole stack', 'watch remove': 'take it off your list', 'watch [on|off]': 'look for these by itself, or not', 'import': 'use the profile in that file', 'reload': 'after you changed it by hand',
    'show <gear': 'one display, or all of them', 'show list': 'which ones are on',
}
# These say how it is when you type nothing after them, and the help has no line of its own for that.
TELLS = {'diary'}

# Commands that lib/help.lua has no line about, because //ap help says them in its own way.
EXTRA = [
    ('help', 'every command in chat, or one of them', ['help  the list', 'help <command>  all its lines', 'help <word>  every command that has to do with it']),
    ('ui', 'open the editor in your browser. Nearly everything can be set there', ['ui  says so if it is open already', 'ui new  open one more anyway']),
]
INSIDE = {'gsmodes', 'gsmore'}  # GearSwap sends these by itself

# The own commands of the built-in addons, by their key in lib/displays.lua. bare: what the old name does when you type nothing after it.
# example: without its name. Each first word has to be in the code of that addon.
ADDONS = {
    'gear': {'about': 'what you are wearing, as icons', 'bare': 'lists its commands', 'example': 'size 32', 'forms': [
        'pos <x> <y>  move it', 'size <pixels>  how big each icon is', 'scale <factor>  the same, as a number of times 32 pixels', 'alpha <0-255>  how solid the icons are', 'background <red> <green> <blue> <alpha>  its background',
        'ammocount  show or hide how much ammo you have', 'encumbrance  show or hide the crosses on slots you can\'t use', 'hideonzone  hide it while you zone', 'hideoncutscene  hide it in cutscenes',
        'justify  the ammo number on the left or the right', 'help  the list in chat']},
    'skillchains': {'about': 'the skillchain on your target, its timer and what can close it', 'bare': 'lists its commands', 'example': 'move', 'forms': [
        'move  show it so you can drag it. Again when you are done', 'save [all]  keep the place for this character, or for all', 'weapon  show or hide your weaponskills on this job',
        'spell  the same for spells', 'pet  the same for pet skills', 'burst  the magic burst elements', 'props  the skillchain properties', 'step  the step it is at', 'timer  the timer', 'color  the colours', 'aeonic  count aeonic weapons']},
    'scoreboard': {'about': 'damage for everyone in your alliance', 'bare': 'lists its commands', 'example': 'reset', 'forms': [
        'reset  start counting again', 'report [chat] [name]  say it in party chat and so on, like report p', 'reportstat <stat> [name] [chat]  the same for one number, like reportstat acc p', 'stat <stat> [name]  that number, only for you',
        'filter add <enemy>  count only these enemies. filter clear, filter show', 'visible  hide or show it', 'pos <x> <y>  move it', 'set <choice> <value>  like set numplayers 8', 'help  the list in chat']},
    'distance': {'about': 'how far away your target is', 'bare': 'lists its commands', 'example': 'gun', 'forms': [
        'gun  colours for shooting with a gun. Also bow and xbow', 'magic  colours for casting range. Also ninjutsu', 'ja  show your abilities with it', 'height  how much higher or lower the target is',
        'maxdecimal  all the decimals, or two', 'default  back to normal', 'help  the list in chat']},
    'tparty': {'about': "everyone's TP at the party list, and your target's HP%", 'bare': 'says how to use it', 'example': 'tp', 'forms': ['tp  show or hide the TP', "hp  show or hide your target's HP%"]},
    'pettp': {'about': "your pet's HP, MP and TP", 'bare': 'does nothing', 'example': 'save', 'forms': ['save  keep its place for all your characters', 'verbose  say more in chat', 'help  the list in chat']},
    'points': {'about': 'the exp, limit, capacity and exemplar points you get an hour', 'bare': 'says it in chat', 'example': 'reset', 'forms': [
        'reset  start counting again', 'box  the box, or not', 'help  the list in chat']},
    'battlemod': {'about': 'a shorter battle log in chat', 'bare': 'does nothing', 'example': 'help', 'forms': [
        'simplify  its own short lines', 'condensedamage  hits of one round in one line. Also sumdamage, swingnumber and condensecrits', 'condensetargets  several targets in one line. Also targetnumber, condensetargetname, oxford and commamode',
        'cancelmulti  leave out the same line twice', 'showownernames  whose pet it is', 'crafting  say sooner what your synthesis makes', 'showblocks  blocks with a shield. Also showguards, showcritws and showrollinfo',
        'reload  read its files again', 'colortest  show every colour', 'help  the list in chat, and what is on']},
    'omen': {'about': 'your objectives in Omen', 'bare': 'hides or shows the box', 'example': '', 'forms': []},
    'autojoin': {'about': 'accept party invites', 'bare': 'says how it is set', 'example': 'whitelist add Joachim', 'forms': [
        'whitelist add|remove <name>  who may invite you. Without a name it shows the list', 'blacklist add|remove <name>  who may not', 'mode whitelist|blacklist  which of the two lists it goes by',
        'autodecline true|false  turn down people on the blacklist']},
    'autora': {'about': 'keep shooting while you are engaged', 'bare': 'lists its commands', 'example': 'range best', 'forms': [
        'start  the same as Ctrl+D', 'stop  the same as Alt+D', 'shoot  one shot', 'haltontp  stop at 1000 TP, or not', 'range any|good|best  from where it shoots', 'autostart  start by itself in each fight, or not', 'help  the list in chat']},
    'rolltracker': {'about': 'Corsair rolls in chat', 'bare': 'lists its commands', 'example': 'autostop', 'forms': [
        'autostop  hold back the first Double-Up on a lucky roll, or not', 'luckyinfo  say the lucky and unlucky numbers, or not', 'channel roll|warn <1-255>  the kind of chat line it uses', 'color bonus|lucky|unlucky|warn <1-255>  its colours', 'help  the list in chat']},
    'instals': {'about': 'talk in your linkshell right after you zone', 'bare': '', 'example': '', 'forms': []},
    'sellnpc': {'about': 'sell items when you open a shop', 'bare': 'does nothing', 'example': 'auto list', 'forms': [
        '<item>  sell it at the next shop. Also the name of a group in profiles.lua', 'auto on|off  sell what is on your list at every shop', 'auto list  your list', 'auto add <item>  put it on your list', 'auto remove <item>  take it off']},
    'dupefind': {'about': 'items you keep in more than one place', 'bare': 'looks for them', 'example': 'nostack', 'forms': [
        'nostack  also items that don\'t stack', 'rare  also rare items. Also ex', 'findall  on all your characters', 'group <number> <names>  which characters belong together']},
    'findall': {'about': 'where you keep something', 'bare': 'needs an item', 'example': 'remedy', 'forms': [
        '<item>  on all your characters', ':<name> <item>  on one character', '!<name> <item>  on all but that one', '<item> --export=<file>  also write it to a file']},
    'pouches': {'about': 'use all of one item', 'bare': 'needs an item', 'example': 'bead pouch', 'forms': ['<item>  use every one in your bag. /heal stops it']},
    'treasury': {'about': 'lot, pass or drop items by your lists, and stack your bag', 'bare': 'lists its commands', 'example': 'lot list', 'forms': [
        'lot add|remove <item>  lot on it. lot list, lot clear', 'pass add|remove <item>  pass on it. pass list, pass clear', 'drop add|remove <item>  throw it out of your bag, once autodrop is on. drop list, drop clear',
        'lotall  lot on everything in the pool', 'passall  pass on everything in the pool', 'clearall  empty all three lists', 'autodrop [on|off]  really throw away what is on the drop list. Gone is gone', 'autostack [on|off]  stack your bag',
        'alwayslot [on|off]  lot on everything that is on no list', 'delay <seconds>  how long it waits', 'verbose [on|off]  say more in chat', 'global <the rest>  also for your other characters that are in the game', 'save  keep it for all your characters',
        'help  the list in chat']},
    'spellcheck': {'about': 'spells you are missing', 'bare': 'lists its commands', 'example': 'whm', 'forms': ['whm  also blm, smn, nin, brd, blu, geo and tru for trusts', 'help  how to use it']},
    'whereisdi': {'about': 'where Domain Invasion is on your server', 'bare': 'says where it is', 'example': 'mireu', 'forms': [
        'status  where it is now', 'mireu  when Mireu was last beaten', 'show  the box', 'hide  no box', 'chat  say it in chat when it moves, or not', 'send  tell the site what you see, or not', 'help  the list in chat']},
    'shopprices': {'about': "what the item you pick in an NPC's shop goes for on the auction house", 'bare': 'hides the box, or shows the last shop again', 'example': 'bag', 'forms': [
        'again  read new prices', 'stacks  the price of a stack, or not', 'bag  your own items, or not', 'help  the list in chat']},
    'limbus': {'about': 'where the ??? and the NMs are in Temenos and Apollyon', 'bare': 'lists what it found', 'example': 'copy', 'forms': [
        'copy  copy the list, for Discord', 'box  the box, or not', 'tell  lines in chat, or not', 'help  the list in chat']},
    'hunt': {'about': 'your favourite NMs: when they can be back, and what you still miss', 'bare': 'lists it', 'example': 'kills', 'forms': [
        'add <name>  make an NM a favourite', 'skip <name>  take it out', 'all  every NM of the area you are in', 'none  none of them', 'kills  when you killed each', 'got <name>  count something as yours', 'miss <name>  put it back',
        'drops close|all|none  whose drops are in the box', 'box  the box, or not', 'tell  lines in chat, or not', 'slack <link>  a message in your own Slack. slack test, slack off', 'help  the list in chat']},
}

# The separate GearSwap addon and the fisher addon answer in other places than the displays.
GEARSWAP = ['gs c <text>  a command for your job file, like gs c warp', 'gs equip <set>  put on one set', 'gs enable <slot>  let it change that slot again, or all', 'gs disable <slot>  leave that slot alone',
    'gs export <choices>  write your gear as a set', 'gs validate <choices>  compare your sets with your bags', 'gs load <file>  another job file', 'gs showswaps  say each change in chat',
    'gs debugmode  for finding a problem. Also gs demomode']
# works: the old way to type an example. differs: where the two are not the same.
OLD = {
    'gearswap': {'addon': 'GearSwap', 'names': ['gs', 'gearswap'], 'works': ['//gs c warp'], 'differs': 'With //gs, a word for your job file needs a c in front: //gs c warp is //ap gs warp.'},
    'fish': {'addon': 'fisher', 'names': ['fisher'], 'works': ['//fisher start', '//fisher add moat carp'], 'differs': '//fisher start 50 is //ap fish limit 50 and then //ap fish on. Only //fisher fatigue has no //ap form.'},
}
# Two things with nearly one name. Shown with the command.
MIND = {
    'sc': "//ap sc is how AutoPilot makes skillchains. //sc is another thing: the skillchain box, which is //ap skillchains.",
    'skillchains': '//sc is this box. //ap sc is another thing: how AutoPilot makes skillchains.',
    'equipviewer': '//ap gear is not this one. That is your GearSwap gear mode.',
    'gear': '//ap gear is your GearSwap gear mode. The box with your equipment is //ap equipviewer, or //ap show gear.',
    'distance': "Windower also has a small addon called distance. If you load that one, //distance goes to it. //dp and //ap distance still reach this one.",
    'reload': '//ap reload reads your AutoPilot profile. For your GearSwap job file it is //ap gs reload.',
    'findall': '//find remedy and //ap find remedy look only in your own bags.',
    'gearswap': '//ap gs reload and //ap gs export are about your job file and gear. //ap reload and //ap export are about your AutoPilot profile.',
    'export': '//ap export writes your AutoPilot profile. //ap gs export is the one of GearSwap, and writes your gear.',
}
GONE = ['Silmaril', 'Debuffed', 'dbTracker', 'tTracker']  # AutoPilot does what they did, in its own way. Said when you look for one


def read(path):
    return (root / path).read_text(encoding='utf8')


class Problem(Exception):
    pass


def plain(x):
    """A Lua table as Python lists and dicts."""
    if lua51.lua_type(x) != 'table':
        return x
    keys = list(x.keys())
    return [plain(x[i]) for i in range(1, len(keys) + 1)] if keys and all(isinstance(k, int) for k in keys) else {k: plain(v) for k, v in x.items()}


def facts():
    """What the code itself says: the help, the other names, the words it knows and the built-in addons."""
    lua = lua51.LuaRuntime()
    lua.execute('function require() return {} end')
    main, magic = read('AutoPilot.lua'), read('lib/magiccommands.lua')
    listed = [(h[0], h[1], h[2] if len(h) > 2 else []) for h in plain(lua.execute(read('lib/help.lua')))]
    same = plain(lua.execute('return ' + re.search(r'^local SAME = (\{.*\})$', main, re.M)[1]))
    addons = plain(lua.execute(read('lib/displays.lua'))['LIST'])
    theirs = {key: name for name, key in re.findall(r"\{addon = '(\w+)', display = '(\w+)'", read('lib/replaced.lua'))}
    for d in addons:
        d['was'] = theirs.get(d['key'])  # None for the ones AutoPilot made itself
    words = set(re.findall(r'\b(?:early|commands)\.(\w+)(?:, commands\.\w+)* = ', main)) | set(re.findall(r', commands\.(\w+)', main))
    words |= set(re.findall(r'^(?:function )?C\.(\w+)', magic, re.M))
    words |= set(re.findall(r'(\w+) = ', re.search(r'^roles\.COMMANDS = \{(.*)\}$', read('lib/roles.lua'), re.M)[1]))
    words |= set(re.findall(r'^    (\w+) = \{title', re.search(r'^defaults\.HEALS = \{(.*?)^\}', read('lib/defaults.lua'), re.M | re.S)[1], re.M))
    return listed, same, addons, words - INSIDE


def split(line, known):
    """A line of the help as {do, does}, or {note} when it is only a remark."""
    do, _, does = line.partition('  ')
    if line.startswith('//') or re.split(r'\W', do)[0] in known:
        return {'do': do, 'does': does}
    return {'note': line}


def does_it(form):
    """The form with what it does filled in, if the help left that out."""
    do = form.get('do')
    if do and not form['does']:
        known = [does for start, does in DOES.items() if do.startswith(start)]
        form['does'] = known[0] if known else 'turn one on or off' if re.fullmatch(r'\w+ <[^>]+> \[on\|off\]', do) else 'turn it on or off' if re.fullmatch(r'\w+ \[on\|off\]', do) else 'what is picked now' if do.endswith(' list') else ''
        if not form['does']:
            raise Problem(f'//ap {do}: say in DOES in tools/commands.py what it does, or in lib/help.lua')
    return form


def one_of(text):
    choices = [re.sub(r'^(\d+)-(\d+)$', r'\1 to \2', x) for x in text.split('|')]
    return ', '.join(choices[:-1]) + ' or ' + choices[-1]


def words_of(command, forms):
    """Every word in the forms that you fill in or choose: what it can be, and whether it is needed."""
    out, told = [], any(f.get('do') == command for f in forms) or command in TELLS
    for f in forms:
        for word in re.findall(r'<[^>]+>|\[[^\]]+\]|[^\s<>\[\]]+\|[^\s<>\[\]]+', f.get('do', '')):
            inside, optional = word.strip('<>[]') if word[0] == '<' else word.strip('[]'), word[0] == '['
            if word in [w['word'] for w in out]:
                continue
            number = re.fullmatch(r'(\d+)-(\d+)', inside)
            means = WORDS.get(f'{command} {inside}') or WORDS.get(inside) or (f'a number from {number[1]} to {number[2]}' if number else '|' in inside and one_of(inside))
            if not means:
                raise Problem(f'//ap {f["do"]}: say in WORDS in tools/commands.py what {word} can be')
            if word == '[on|off]' and not told:
                means += '. Without it, it changes to the other one'
            out.append({'word': word, 'means': means, 'needed': not optional})
    return out


def make():
    listed, same, addons, words = facts()
    named = {w for h in listed + EXTRA for w in h[0].split(' / ')}
    of_addon = {}  # every word that //ap hands to a built-in addon
    for d in addons:
        for w in {d['key'], d['name'].lower(), *d['commands']}:
            if ' ' not in w and w not in ('gear', 'sc'):  # the two that //ap keeps for itself
                of_addon[w] = d['key']
    problems = [f'//ap {w} is in the code, but lib/help.lua says nothing about it, and neither does SAME in AutoPilot.lua' for w in sorted(words - named - set(same))]
    problems += [f'lib/help.lua tells about {w}, which is not in the code' for w in sorted(named - words - {'gs', 'gearswap'})]
    problems += [f'//ap {w} is a command, and the name of a built-in addon too, so one of them is never reached' for w in sorted(words & set(of_addon) - {'gs', 'gearswap'})]
    problems += [f'SAME in AutoPilot.lua sends help about {w} to {to}, which has none' for w, to in sorted(same.items()) if to not in {h[0] for h in listed}]
    problems += [f'{d["key"]} is in lib/displays.lua, but not in ADDONS in tools/commands.py' for d in addons if d['key'] not in ADDONS]

    by_name = {h[0]: h for h in listed + EXTRA}
    placed = [c for *_, commands in GROUPS for c in commands]
    problems += [f'{c} has no group in tools/commands.py' for c in by_name if c not in placed]
    problems += [f'{c} is in a group in tools/commands.py, but not in the help' for c in placed if c not in by_name]
    kinds = {c: kind for kind, commands in KINDS.items() for c in commands}
    switches = {c for c, h in by_name.items() if len(h[2]) > 0 and h[2][0].startswith(f'{c} [on|off]')}
    problems += [f'{c} has no label in KINDS in tools/commands.py' for c in by_name if c not in kinds and c not in switches]
    problems += [f'{c} is in KINDS in tools/commands.py, but it is no command, or its help makes it a switch already' for c in kinds if c not in by_name or c in switches]
    if problems:
        raise Problem('\n'.join(problems))

    known = named | set(same) | words | {'gs'}
    groups = []
    for name, about, commands in GROUPS:
        out = []
        for c, example in commands.items():
            lines = by_name[c][2]
            if c in ('show', 'tools'):  # each addon in them gets a place of its own
                lines = [x for x in lines if re.split(r'\W', x)[0] == c or c == 'tools' and x.startswith('show ')]
            if c == 'gearswap':
                lines = lines + GEARSWAP
            forms = [does_it(f) for f in [split(x, known) for x in lines] or [{'do': c, 'does': ''}]]
            one = {'name': c, 'kind': kinds.get(c, 'switch'), 'about': by_name[c][1], 'forms': forms, 'words': words_of(c, forms), 'example': example,
                'also': sorted(w for w, to in same.items() if to == c and w in words | {'gs'} and w not in c.split(' / '))}
            for key, more in (('old', OLD.get(c)), ('mind', MIND.get(c))):
                if more:
                    one[key] = more
            out.append(one)
        for d in addons:
            if name != ('Tools' if d.get('tool') else 'Displays'):
                continue
            a, key = ADDONS[d['key']], d['key']
            main = 'equipviewer' if key == 'gear' else key  # //ap gear is the gear mode
            source = ''.join(f.read_text(encoding='latin-1') for f in sorted((root / 'displays' / d['addon']).glob('*.lua'))).lower()
            for f in a['forms']:
                word = re.split(r'\W', f)[0]
                if word and not re.search(r'\b%s\b' % word, source):
                    raise Problem(f'displays/{d["addon"]} knows no {word}')
            forms = [f'{main} [on|off]  turn it on or off', *(f'{main} {f}' for f in a['forms'])]
            if key == 'findall':
                forms.append('find <item>  only in your own bags')
            forms = [split(f, {main, 'find'}) for f in forms]
            names = sorted((w for w, whole in d['commands'].items() if whole is True), key=lambda w: (len(w), w)) if a['bare'] else []  # not //find, which looks for less
            out.append({'name': main, 'kind': 'switch', 'about': a['about'], 'forms': forms, 'words': words_of(key, forms), 'example': f'{main} {a["example"] or "on"}',
                'also': sorted(w for w, k in of_addon.items() if k == key and w != main and d['commands'].get(w, True) is True),
                'old': {'addon': d['was'] or d['name'], 'names': sorted(d['commands']), 'ours': not d['was'], 'works': [f'//{w} {a["example"]}' for w in names if a['example']],
                    'differs': f'With nothing after it, //{names[0]} {a["bare"]}, and //ap {main} turns it on or off.' if names else ''},
                **({'mind': MIND[main]} if main in MIND else {})})
        groups.append({'name': name, 'about': about, 'commands': out})
    return ('// Made by tools/commands.py from lib/help.lua and the code. Don\'t change it by hand\nconst COMMANDS = [\n'
        + ''.join('  {"name": %s, "about": %s, "commands": [\n%s\n  ]},\n' % (json.dumps(g['name']), json.dumps(g['about']), ',\n'.join('    ' + json.dumps(c, ensure_ascii=False) for c in g['commands'])) for g in groups)
        + '];\nconst COMMANDS_GONE = ' + json.dumps(GONE) + ';\n')


if __name__ == '__main__':
    try:
        text = make()
    except Problem as e:
        sys.exit(str(e))
    if '--check' in sys.argv:
        if not OUT.exists() or OUT.read_text(encoding='utf8') != text:
            sys.exit('docs/commands.js is not what lib/help.lua and the code say. Run python tools/commands.py')
        print('The Commands page has every command')
    else:
        OUT.write_text(text, encoding='utf8', newline='\n')
        print('Wrote docs/commands.js')
