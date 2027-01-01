"""How long an NM stays away after it died, before its placeholder can bring it again. For the ones BG Wiki gives no time for.
tools/nms.py puts them in lib/nms.lua, and never over a time that is already there. Only the numbers, in minutes, no text.
They are what players wrote on the Japanese wiki, https://wiki.ffo.jp. The list of them comes from NMTimer-EN by hikaruoshino
(https://github.com/hikaruoshino/NMTimer-EN, MIT licence, Copyright (c) 2026 hikaruoshino). The firm ones were looked up again on the wiki on 1 January 2027."""

FIRM = {  # the wiki says it plainly, so the hunt helper counts down
    "Carpenters' Landing": {'Orctrap': 60}, 'Bibiki Bay': {'Intulo': 60}, "The Sanctuary of Zi'Tah": {'Keeper of Halidom': 60}, 'Valkurm Dunes': {'Golden Bat': 5},
    'Oldton Movalpolos': {'Bugbear Strongman': 60}, 'Batallia Downs [S]': {'La Velue': 60}, 'Garlaige Citadel': {'Hovering Hotpot': 10},
    'Lufaise Meadows': {'Megalobugard': 60}, 'Fort Karugo-Narugo [S]': {'Ratatoskr': 60}, 'Sea Serpent Grotto': {'Seww the Squidlimbed': 60},
    'Jugner Forest': {'Panzer Percival': 60}, "Ordelle's Caves": {'Donggu': 15}, 'Giddeus': {'Vuu Puqu the Beguiler': 20}, 'Eastern Altepa Desert': {'Dune Widow': 60},
    'Yuhtunga Jungle': {'Mischievous Micholas': 60}, 'Western Altepa Desert': {'Cactuar Cantautor': 60}, 'Pashhow Marshlands': {'Jolly Green': 20},
    'Maze of Shakhrami': {'Trembler Tabitha': 15}, 'Outer Horutoto Ruins': {'Desmodont': 15},
}
SAID = {  # only what some players saw, so it is told and never counted down
    'La Theine Plateau': {'Tumbling Truffle': 18}, 'Buburimu Peninsula': {'Helldiver': 30, 'Buburimboo': 15}, 'Rolanberry Fields': {'Black Triple Stars': 45},
    'Inner Horutoto Ruins': {'Nocuous Weapon': 15, 'Slendlix Spindlethumb': 15}, 'Tahrongi Canyon': {'Serpopard Ishtar': 26, 'Herbage Hunter': 30},
    'Batallia Downs': {'Tottering Toby': 10}, 'Pashhow Marshlands': {'Bloodpool Vorax': 16, "Ni'Zho Bladebender": 15}, 'Qufim Island': {'Slippery Sucker': 16},
    'Misareaux Coast': {'Okyupete': 60}, 'Beadeaux': {"Ge'Dha Evileye": 20, "Zo'Khu Blackcloud": 20}, 'Giddeus': {'Hoo Mjuu the Torrent': 60},
    'Meriphataud Mountains': {'Daggerclaw Dracos': 30}, 'Outer Horutoto Ruins': {'Ah Puch': 30}, 'Palborough Mines': {"Zi'Ghi Boneeater": 16, "Be'Hya Hundredwall": 20},
    'Konschtat Highlands': {'Stray Mary': 40}, 'Davoi': {'Hawkeyed Dnatbat': 20}, 'Dangruf Wadi': {'Teporingo': 10}, 'Valkurm Dunes': {'Valkurm Emperor': 15},
    'Ranguemont Pass': {'Hyakume': 18}, 'North Gustaberg [S]': {'Gloomanita': 60}, 'Castle Oztroja': {'Moo Ouzi the Swiftblade': 20},
}

def fill(lines):
    """The lines of lib/nms.lua with these waits in them, and how many were new. Stops when an NM isn't in the list, as its name can have changed."""
    left = {(zone, name): (minutes, flag) for table, flag in ((FIRM, ''), (SAID, 'a')) for zone, nms in table.items() for name, minutes in nms.items()}
    out, zone, new = [], None, 0
    for line in lines:
        x = line.split('|')
        if line.startswith('@'): zone = x[1]
        elif (zone, x[0]) in left:
            minutes, flag = left.pop((zone, x[0]))
            if x[1] == 'holder' and not x[4]:
                x[4], x[8], new = f'{minutes}-{minutes}', x[8] + flag, new + 1
                line = '|'.join(x)
        out.append(line)
    assert not left, f'not in the list any more: {left}'
    return out, new
