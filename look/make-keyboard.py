#!/usr/bin/env python3
"""Writes the on-screen keyboard layouts. usage: make-keyboard.py OUTDIR
OUTDIR/normal/ = full width (the default), OUTDIR/split/ = split for thumbs. Each has us.json for text and
terminal.json with extra Linux characters (Esc, Ctrl, Alt and arrows are in the bar above it, set in set-keyboard.sh).
The third key in the bottom row switches between the two. Styles: l / r = left / right half, gap = the empty middle."""
import json, sys, os

def key(k, side):
    if isinstance(k, dict): return {**k, 'style': k.get('style', side)}
    a = [k] if isinstance(k, str) else list(k)
    d = {'symbol': a[0], 'label': a[0], 'style': side}
    if a[1:]: d['symbols'] = a[1:]
    return d

GAP = lambda w: {'symbol': ' ', 'label': '', 'use': 'toggle', 'width': w, 'style': 'gap'}
SPACE = lambda s, w: {'symbol': ' ', 'label': '', 'width': w, 'style': s}
SWITCH = lambda icon: {'symbol': 'KEY_SWITCH', 'label': '', 'icon': icon, 'style': 'sys'}

def row(left, right, gap):
    return [key(k, 'l') for k in left] + ([GAP(gap)] if gap else []) + [key(k, 'r') for k in right]

E = {'e': 'eèéêëē', 'u': 'uûüùúū', 'i': 'iîïíīì', 'o': 'oôöòóœøōõ', 'a': 'aàáâäæãåā', 's': 'sß', 'c': 'cç', 'n': 'nñ'}

def letters(up):
    f = lambda c: [('ẞ' if x == 'ß' else x.upper()) if up else x for x in E.get(c, c)]
    q = ['"', "'", '“', '”'] if up else ["'", '"', '’', '“', '”']
    r = lambda s: [f(c) for c in s]
    return [(r('qwert'), r('yuiop')), (r('asdfg'), r('hjkl') + [q]), (r('zxcv'), r('bnm'))]

L = lambda *a: [list(x) for x in a]
SYM = [(L('1¹½⅓¼', '2²⅔', '3³¾', '4⁴', '5'), L('6', '7', '8', '9', '0∅')),
       (L('@', '#', '$€£¥¢', '%‰', '&'), L('-_–—·', '+±', '(<{[', ')>}]', '/\\')),
       (L('*†★', '"“”«»', "'‘’‹›", ':'), L(';', '!¡', '?¿'))]
SYM2 = [(L('~', '`', '|', '•', '√'), L('π', '÷', '×', '§', '∆')),
        (L('£', '¢', '€', '¥', '^↑↓←→'), L('°', '_', '=≠≈∞', '{', '}')),
        (L('\\', '©', '®', '™'), L('<≤', '>≥', '%'))]
END = {'': L(',;', '.!?-:@#'), 'shift': L(',;', '.!?-:@#'), 'opt': L(',', '.…'), 'opt+shift': L('[', ']')}
TERM = [('|', '-'), (['/', '\\'], '_'), ({'symbol': 'KEY_TAB', 'label': 'Tab'}, '~')]

def layout(name, split, terminal):
    out = []; gap = 4.0 if split else 0
    for level, mode, body in (('', 'default', letters(0)), ('shift', 'latched', letters(1)), ('opt', 'locked', SYM), ('opt+shift', 'locked', SYM2)):
        linux = terminal and level in ('', 'shift')
        if linux: rows = [row(a + [x], [y] + b, gap and gap - 2) for (a, b), (x, y) in zip(body, TERM)]
        else: rows = [row(a, b, gap) for a, b in body]
        a, b = END[level]; start = [SWITCH('surface-keyboard-full-symbolic' if split else 'surface-keyboard-split-symbolic'), key(a, 'l')]
        if split: rows.append(start + [SPACE('l', 1.5), GAP(3.5), SPACE('r', 2.0), key(b, 'r')])   # with the built-in keys: 14 wide
        else: rows.append(start + [SPACE('l', 5.0 if linux else 3.0), key(b, 'r')])                # 12 or 10 wide
        out.append({'level': level, 'mode': mode, 'rows': rows})
    return {'levels': out, 'locale': 'en', 'name': name}

if __name__ == '__main__':
    for d, split in (('normal', False), ('split', True)):
        os.makedirs(os.path.join(sys.argv[1], d), exist_ok=True)
        for f, term in (('us', False), ('terminal', True)):
            json.dump(layout(d, split, term), open(os.path.join(sys.argv[1], d, f + '.json'), 'w'), ensure_ascii=False)
    icon = lambda body: f'<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><g fill="#2e3436">{body}</g></svg>\n'
    r = lambda x, y, w, h: f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="1"/>'
    open(os.path.join(sys.argv[1], 'surface-keyboard-split-symbolic.svg'), 'w').write(icon(''.join(r(x, y, 5, 3) for x in (0, 11) for y in (2, 6.5, 11))))
    open(os.path.join(sys.argv[1], 'surface-keyboard-full-symbolic.svg'), 'w').write(icon(r(0, 2, 16, 3) + r(0, 6.5, 16, 3) + r(0, 11, 16, 3)))
