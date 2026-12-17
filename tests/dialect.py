"""Turns Windower's Lua into plain Lua 5.1, so the addon's own files can run outside the game.

Windower lets you call a method on a value without brackets around it: 'text':upper(), {1, 2}:map(f), 5:clamp(1, 3),
true:fn(), function() end(). Plain Lua needs (...) around those, and that is all this adds. Lines stay where they are.
"""
import re

TOKEN = re.compile(
    r'''--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|[A-Za-z_]\w*|\s+|\d[\w.]*|\.\.\.|.''', re.S)
BEFORE_VALUE = ('return', 'and', 'or', 'not', 'in', 'then', 'else', 'do')


def tokens(source):
    return [m.group(0) for m in TOKEN.finditer(source)]


def plain(source):
    t = tokens(source)

    def near(i, step):
        i += step
        while 0 <= i < len(t) and (t[i].isspace() or t[i].startswith('--')):
            i += step
        return t[i] if 0 <= i < len(t) else ''

    def argument(i):
        """Is the value at i what a function gets, as in f 'text' or f {1}? Then it can't have brackets of its own."""
        p = near(i, -1)
        return bool(re.match(r'\w', p)) and p not in BEFORE_VALUE or p in (')', ']')

    opens, closes, stack = {}, {}, []

    def wrap(a, b):
        opens[a] = opens.get(a, 0) + 1
        closes[b] = closes.get(b, 0) + 1

    for i, x in enumerate(t):
        if x in ('function', 'if', 'do', 'repeat', '{'):
            stack.append((x, i))
        elif x in ('end', 'until') and stack:
            kind, start = stack.pop()
            if kind == 'function' and near(start, 1) == '(' and near(i, 1) in ('(', ':'):
                wrap(start, i)
        elif x == '}' and stack:
            _, start = stack.pop()
            if near(i, 1) in (':', '[') and not argument(start):
                wrap(start, i)
        elif x in ('true', 'false', '...') or x[0].isdigit():
            if near(i, 1) == ':':
                wrap(i, i)
        elif x[0] in '"\'' or re.match(r'\[=*\[', x):
            if near(i, 1) in (':', '[') and not argument(i):
                wrap(i, i)
    return ''.join('(' * opens.get(i, 0) + x + ')' * closes.get(i, 0) for i, x in enumerate(t))
