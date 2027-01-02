"""망토와 허리띠"""
import math
from lib import *
from more import *
import icons, sixth
from icons import LAST
from ninth import PEARL, NAVY
STAR, BOBA = 'ffe070', '5a3020'
def dots(s, c, r, *p): [s.fill(s.el(x, y, r), c, flat=True, edge=False) for x, y in p]
SHAPE = {}  # 이름 → 등에서 펄럭이는 모양

# ---------------- 망토: flow 펄럭이는, long 긴, wing 날개, short 어깨만 덮는 ----------------
def cape(s, n, kind, c, c2, d=None):
    SHAPE[n] = [kind, c, c2]; LAST[:] = [c, c2]
    if kind == 'flow': m = s.poly((-5, -9), (5, -9), (10, 7), (5, 5.4), (1, 9), (-4, 6), (-10, 9))
    elif kind == 'long': m = s.poly((-5, -9), (5, -9), (9, 8), (7.4, 11), (4.6, 8), (2, 11), (-1, 8), (-4, 11), (-6.6, 8), (-9, 11))
    elif kind == 'short': m = s.poly((-5, -8), (5, -8), (11, 2), (9, 6), (4, 4), (0, 7), (-4, 4), (-9, 6), (-11, 2))
    else: m = s.poly((-1, -5), (-7, -10), (-12, -8), (-11, -3), (-12, 1), (-8, 3), (-7, 8), (-3, 6), (-1, 2)) | s.poly((1, -5), (7, -10), (12, -8), (11, -3), (12, 1), (8, 3), (7, 8), (3, 6), (1, 2))
    s.fill(m, c, gloss=True)
    if kind == 'wing': [s.fill(s.line(1.4, (k * 3, y0), (k * 10, y1)) & m, c2, flat=True, edge=False) for k in (-1, 1) for y0, y1 in ((-3, -7), (0, -2), (3, 3))]; s.fill(s.el(0, -1, 2.4, 5), c2, gloss=True)
    else:
        ys, xs = np.nonzero(m); low = np.zeros_like(m)
        for q in np.unique(xs): z = ys[xs == q].max(); low[max(0, z - 1):z + 1, q] = m[max(0, z - 1):z + 1, q]
        s.fill(low, c2, flat=True, edge=False); s.fill(s.poly((-9.4, -13), (-5, -11), (0, -7.6), (5, -11), (9.4, -13), (8, -7), (4, -5.4), (-4, -5.4), (-8, -7)), c2, gloss=True)
    if d: d(s)
    if kind != 'wing': s.fill(s.el(0, -6.6, 2.1), STAR, gloss=True)
heart = lambda c, y=0, r=3.6: lambda s: s.fill(s.heart(0, y, r), c, flat=True)
star = lambda c, y=0, r=4, n=5, k=.5: lambda s: s.fill(s.star(0, y, r, n, k), c, flat=True)
pts = lambda c, r, *p: lambda s: dots(s, c, r, *p)
def rows(c, *y): return lambda s: [s.tone(s.rect(-12, q, 12, q + 1.2) & (s.a[..., 3] > 0) & (s._xy()[1] > -6), c, .85) for q in y]
def both(*f): return lambda s: [g(s) for g in f]
CAPES = {
    'cape0': ('flow', 'f0dcc0', 'c07a40'), 'cape0b': ('short', 'e8c070', '8a5a30', rows('c89040', -2, 1)), 'cape0c': ('flow', 'c8d4e4', '6a88b0', rows('8aa4c8', -3, 1)),
    'cape1': ('flow', 'ff8ab0', 'fff4f8', heart('fff4f8')), 'cape1b': ('long', '7ce0c0', '5a3020', pts('5a3020', 1, (-3, 0), (2, -3), (4, 3), (-2, 5))), 'cape1c': ('short', 'ffb040', 'fff0c0', star('fff0c0', -1, 3.6)),
    'cape2': ('long', 'c080f8', 'ffe070', star('ffe070')), 'cape2b': ('flow', '60b8f8', 'ffffff', pts('ffffff', 1.2, (-4, 1), (0, -2), (4, 2), (-1, 4))), 'cape2c': ('wing', 'fff6e8', 'ffb0c8'),
    # 영웅
    'towelcape': ('short', 'fafaff', '58a8f0', rows('a8d4ff', -1, 2)), 'leafcape': ('flow', '6ccc70', '3a8a48', lambda s: s.tone(s.line(1.2, (0, -6), (0, 6)) | s.line(1, (0, 0), (-5, 3)) | s.line(1, (0, -2), (5, 2)), '3a8a48', .9)), 'bluecape': ('long', '4a78d8', 'f4f0e0', star('f4f0e0', 0, 3.6, 4, .4)),
    # 전설
    'gumcape': ('flow', 'ff9ad0', 'c0407a', pts('ffe0f0', 1.8, (-3, 1), (3, 3))), 'batcape': ('wing', '5a4080', 'b080f0'), 'candlecape': ('long', 'f05038', 'ffc040', lambda s: s.fill(s.el(0, 1, 2.4, 3.6), 'ffc040', flat=True)), 'umbrella': ('short', 'f04a5a', 'ffffff', lambda s: [s.fill(s.poly((k * 2, -7), (k * 4 - 1.6, 5), (k * 4 + 1.6, 5)) & (s.a[..., 3] > 0), 'ffffff', flat=True, edge=False) for k in (-1.6, 0, 1.6)]),
    # 유니크
    'moonfeather': ('wing', 'b8d8ff', '6a8af0'), 'stagecape': ('long', 'c02848', 'ffd050', rows('8a1430', -3, 1, 5)), 'jellyveil': ('flow', '90f0f0', '38a8c8', pts('d8ffff', 1.4, (-4, 3), (1, 0), (4, 4))),
    # 신화
    'auroracape': ('long', '60e8c0', 'c080ff', both(rows('a0a0ff', -2, 0), rows('ff90d8', 4))), 'dragonwing': ('wing', 'f05a30', 'ffc850'),
    'a_cape': ('long', '1c8ca0', 'ffe08a', star('ffe08a', 0, 4.6, 8, .5)), 'o_cape': ('wing', 'fff8ff', 'ff90d0', lambda s: [s.tone(s.rect(-13, -11 + i * 3.4, 13, -8 + i * 3.4) & (s.a[..., 3] > 0), c, .45) for i, c in enumerate(('ff7a8a', 'ffc060', 'f0f070', '80e090', '70b0ff', 'c080ff'))]),
    # 세트
    'berry_cape': ('flow', 'f03c5c', '58b84c', pts('ffe890', .9, (-3, -1), (1, 2), (4, -1), (-4, 4))), 'mint_cape': ('long', '8ce8d0', 'ffffff', star('ffffff', 0, 4.4, 6, .4)), 'star_cape': ('long', '3a3a98', 'ffe070', pts('ffe070', 1, (-3, -2), (3, 0), (-1, 3), (4, 5))),
    'cloud_cape': ('wing', 'ffffff', 'b8d0ff'), 'taro_cape': ('flow', 'a070d8', 'e8d0ff', pts('5a3a80', 1.2, (-3, 2), (2, -1), (3, 4))),
}
def belt(s, c, c2, kind='o', d=None):
    LAST[:] = [c, c2]; s.fill((s.el(0, -1, 12, 7.4) & ~s.el(0, -4.4, 9.4, 4.6)), c, gloss=True)
    {'o': lambda: s.fill(s.el(0, 3.6, 4.6), c2, gloss=True), 'sq': lambda: (s.fill(s.rect(-4.6, 0, 4.6, 8, 1.4), c2, gloss=True), s.fill(s.rect(-2, 2.4, 2, 5.6), c, flat=True)), 'heart': lambda: s.fill(s.heart(0, 3.4, 5), c2, gloss=True),
     'star': lambda: s.fill(s.star(0, 3.6, 6.4), c2, gloss=True), 'bow': lambda: (s.fill(s.poly((0, 3), (-7, -1), (-7, 7)) | s.poly((0, 3), (7, -1), (7, 7)), c2, gloss=True), s.fill(s.poly((-1, 4), (-4, 11), (-1, 10)) | s.poly((1, 4), (4, 11), (1, 10)), c2), s.fill(s.el(0, 3, 2), 'ffffff')),
     'gem': lambda: s.fill(s.poly((-5, 1), (5, 1), (6, 4), (0, 10), (-6, 4)), c2, gloss=True)}[kind]()
    if d: d(s)
BELTS = {
    'belt0': ('c88848', 'f0dcc0'), 'belt0b': ('8a6a48', 'd8a868', 'sq'), 'belt0c': ('b8c4d8', 'f0f4ff', 'sq'),
    'belt1': ('ff6a8a', 'fff0f4', 'bow'), 'belt1b': ('5cc8a8', '6a3a28', 'sq'), 'belt1c': ('ffb040', 'f05040', 'heart'),
    'belt2': ('b070f0', 'ffe070', 'star'), 'belt2b': ('f05878', '90e0ff', 'gem'), 'belt2c': ('58a8f0', 'ffe070', 'heart'),
    'whiskbelt': ('a8b4cc', 'ffe070', 'o', lambda s: [s.fill(s.line(1.4, (x, 4), (x * 1.6, 11)), 'e0e8f4', flat=True) for x in (-3, 0, 3)]), 'applebelt': ('7ab850', 'f04038', 'o', lambda s: s.fill(s.el(2, -2, 2.4, 1.3, -.5), '58b84c', flat=True)), 'pouchbelt': ('b87840', '8a5028', 'sq', lambda s: [s.fill(s.rect(x - 2.6, 0, x + 2.6, 6, 1.4), 'd89858', gloss=True) for x in (-8, 8)]),
    'sodabelt': ('48b0f0', 'ffffff', 'o', lambda s: dots(s, '48b0f0', 1, (-1.6, 3), (1.4, 5), (1, 2))), 'drumbelt': ('f0a030', 'fff0d8', 'o', lambda s: s.fill(s.ring(0, 3.6, 4.6, 1.2), 'c03030', flat=True, edge=False)), 'ropebelt': ('e8d0a0', 'f05a6a', 'bow'), 'coinbelt': ('5a8a50', 'ffd040', 'o', lambda s: [s.fill(s.el(x, 2, 2.2), 'ffd040', gloss=True) for x in (-8, 8)]),
    'gearbelt': ('7a6a90', 'ffb040', 'star', lambda s: s.fill(s.el(0, 3.6, 2), '5a4a70', flat=True)), 'championbelt': ('3a3050', 'ffd040', 'sq', lambda s: s.fill(s.star(0, 4, 3.6), 'f04050', flat=True)), 'thornbelt': ('f05040', 'ffe070', 'gem', lambda s: [s.fill(s.poly((x - 1.4, 0), (x, 6), (x + 1.4, 0)), 'ffe070', flat=True) for x in (-9, 9)]),
    'galaxybelt': ('3a3a8a', 'f090ff', 'gem', lambda s: dots(s, 'ffffff', .8, (-9, 0), (-6, 3), (7, 3), (10, -1))), 'lavabelt': ('5a2c22', 'ff7a28', 'heart', lambda s: dots(s, 'ffc040', .9, (-8, 1), (8, 1), (-6, 4), (6, 4))),
    'a_belt': ('1c8ca0', 'ffe08a', 'star'), 'o_belt': ('fff8ff', 'ffd860', 'gem', lambda s: [s.fill(s.el(x, y, 1.7), c, gloss=True) for x, y, c in ((-10, -1, 'ff7a8a'), (-7, 3, 'ffc060'), (7, 3, '70b0ff'), (10, -1, 'c080ff'))]),
    'choco_belt': ('6a3626', 'ff9a30', 'gem'), 'honey_belt': ('3a2a28', 'ffc830', 'sq', lambda s: [s.fill(s.rect(x - 1.2, -2, x + 1.2, 6) & (s.el(0, -1, 12, 7.4) & ~s.el(0, -4.4, 9.4, 4.6)), 'ffc830', flat=True, edge=False) for x in (-8, 8)]), 'crunch_belt': ('c04848', 'ffe0a0', 'sq'), 'unicorn_belt': ('ffc0e8', '90d8ff', 'star'),
}
for n, o in CAPES.items(): icons.GEAR[n] = (lambda n, o: lambda s: cape(s, n, *o))(n, o)
for n, o in BELTS.items(): icons.GEAR[n] = (lambda o: lambda s: belt(s, *o))(o)
