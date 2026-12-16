"""The help text the game itself shows for abilities, weaponskills and spells. Windower has no file for these, so they are read
from the game's own data files. Nothing is changed there."""
import pathlib, struct, winreg

NAMES, TEXTS = {'abilities': 55701, 'spells': 55702}, {'abilities': 55733, 'spells': 55734} # file numbers, English

def table(game, number):
    place, where = (game / 'VTABLE.DAT').read_bytes()[number], struct.unpack_from('<H', (game / 'FTABLE.DAT').read_bytes(), number * 2)[0]
    data = (game / ('ROM' if place == 1 else f'ROM{place}') / str(where >> 7) / f'{where & 127}.DAT').read_bytes()
    size, count = struct.unpack_from('<I', data, 32)[0], struct.unpack_from('<I', data, 40)[0]
    return [data[64 + i * size + 40:64 + (i + 1) * size].split(b'\0')[0].decode('ascii', 'replace').strip() for i in range(count)]

def read():
    """{'abilities': {name: text}, 'spells': {name: text}}. Weaponskills are with the abilities."""
    with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, r'SOFTWARE\WOW6432Node\PlayOnlineUS\InstallFolder') as key:
        game = pathlib.Path(winreg.QueryValueEx(key, '0001')[0])
    out = {}
    for kind in NAMES:
        out[kind] = {}
        for name, text in zip(table(game, NAMES[kind]), table(game, TEXTS[kind])):
            if len(name) > 1 and len(text) > 1: out[kind].setdefault(name, text)
    return out
