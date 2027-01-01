"""3차에 늘어난 그림: 마법봉과 쌍단검, 그 기술 아이콘, 의뢰 게시판"""
from scipy.ndimage import binary_dilation
import math
import icons, town
from lib import *
from icons import I, sword, stripes, grid, R, G, B, Y, P, W, C, O, M, K, WAF, GOLD, STEEL, CARA

# ---------------- 마법봉: 막대 끝의 장식이 저마다 다르다 ----------------
def stick(s, c, L=15, c2=None):
    m = s.fill(s.line(2.8, (-2, 0), (L, 0)), c)
    if c2: [s.tone(s.line(1.4, (x, 3), (x + 3, -3)) & m, c2, .95) for x in range(-2, L, 5)]
def swirl(s, x, c, c2, r=5.6):
    s.fill(s.el(x, 0, r), c, gloss=True)
    for i in range(14): a = i * .7; q = .6 + i * r * .06; s.tone(s.el(x + q * math.cos(a), q * math.sin(a), .9) & s.el(x, 0, r - .6), c2, .95)
def puff(s, x, c): s.fill(s.el(x - 2, -3, 3.6) | s.el(x - 2, 3, 3.6) | s.el(x + 2.4, 0, 4.2), c, gloss=True)
def wings(s, x, c): [s.fill(s.poly((x - 1, k * 3), (x - 7, k * 9), (x + 3, k * 6)), c) for k in (-1, 1)]
def petals(s, x, c, c2): [s.fill(s.el(x + 4.2 * math.cos(a), 4.2 * math.sin(a), 2.7), c) for a in [i * 1.2566 for i in range(5)]]; s.fill(s.el(x, 0, 2.4), c2, gloss=True)
def moon(s, x, c): s.fill(s.el(x, 0, 6) & ~s.el(x + 3.4, 0, 5), c, gloss=True)
def flake(s, x, c): [s.fill(s.line(1.8, (x - 6 * math.cos(a), -6 * math.sin(a)), (x + 6 * math.cos(a), 6 * math.sin(a))), c, flat=True) for a in (0, 1.047, 2.094)]; s.fill(s.el(x, 0, 2.2), W)
def ringy(s, x, c, c2): s.fill(s.ring(x, 0, 6, 3), c, gloss=True); [s.dot(x + 4.4 * math.cos(a), 4.4 * math.sin(a), c2) for a in range(6)]
icons.WPN.update({
    'wand0': lambda s: (stick(s, CARA), s.fill(s.el(17, 0, 4.6), WAF, gloss=True), [s.dot(x, y, '7c4430') for x, y in ((15, -1), (18, 1), (17, -3), (16, 2))]),
    'wand0b': lambda s: (stick(s, 'a05a30'), s.fill(s.el(17, 0, 5.4, 4), 'c88848', gloss=True), s.fill(s.line(1, (12, 0), (22, 0)), '8a4c28', flat=True)),
    'wand0c': lambda s: (stick(s, 'e8d0a8'), s.fill(s.star(17, 0, 6, 5, .5, .3), 'f0c878', gloss=True)),
    'wand1': lambda s: (stick(s, W), swirl(s, 17, R, W)), 'wand1b': lambda s: (stick(s, W, 15, M), petals(s, 17, K, Y)), 'wand1c': lambda s: (stick(s, 'ffe0ec'), puff(s, 17, 'ffb8dc')),
    'wand2': lambda s: (stick(s, GOLD), s.fill(s.star(17, 0, 7.6), Y, gloss=True)), 'wand2b': lambda s: (stick(s, P), moon(s, 17, 'fff0a0')), 'wand2c': lambda s: (stick(s, W, 14, R), s.fill(s.heart(17, 0, 6), 'ff5a8c', gloss=True)),
    'popwand': lambda s: (stick(s, W, 14, R), puff(s, 16, 'fff4c8'), [s.fill(s.el(x, y, 1.9), 'ffe070') for x, y in ((21, -5), (12, 6), (22, 4))]),
    'icewand': lambda s: (stick(s, 'd8f6ff'), wings(s, 13, '8cdcfa'), flake(s, 18, '9ce8ff')),
    'galaxywand': lambda s: (stick(s, '5a60d0', 14, Y), ringy(s, 17, '7a50d8', 'fff0a0'), s.fill(s.star(17, 0, 3.6), Y, flat=True)),
    'o_wand': lambda s: (stick(s, 'ffffff', 15), wings(s, 13, 'ffffff'), [s.fill(s.el(17, 0, r), c, flat=True) for r, c in ((7, 'ff7a9c'), (5.8, 'ffd24a'), (4.6, '8be06a'), (3.4, '7ad0ff'))], s.fill(s.star(17, 0, 4.4), 'fffbe0', flat=True)),
})

# ---------------- 쌍단검: 든 그림은 한 자루, 아이콘은 엇갈린 두 자루 ----------------
def dg(c, g=GOLD, L=15, w=2.3, tip='point', deco=None): return lambda s: sword(s, c, g, L, w, tip, deco)
def fork(s): s.fill(s.line(2.4, (-2, 0), (8, 0)), STEEL); s.fill(s.rect(7, -4, 10, 4, 1), STEEL); [s.fill(s.line(1.7, (9, y), (16, y)), STEEL) for y in (-3, 0, 3)]
def stickd(s): s.fill(s.poly((-2, -1.8), (17, -.9), (17, .9), (-2, 1.8)), 'c84a3c'); s.fill(s.rect(-2, -2, 3, 2), GOLD, flat=True)
def candle(s): s.fill(s.line(4, (0, 0), (11, 0)), W); [s.tone(s.line(1.5, (x, 3), (x + 3, -3)) & s.line(4, (0, 0), (11, 0)), B, .95) for x in (0, 4, 8)]; s.fill(s.el(15, 0, 4, 2.6), O, gloss=True); s.fill(s.el(14.4, 0, 2, 1.4), Y, flat=True); s.fill(s.rect(1.6, -4, 3.6, 4, 1), GOLD)
def fang(s): s.fill(s.poly((3, -3.4), (12, -4), (18, 2), (10, 1.6), (3, 3.4)), 'fff0d8', gloss=True); s.fill(s.rect(1, -4.4, 4, 4.4, 1), C); s.fill(s.line(3, (-3, 0), (2, 0)), 'f05020')
def rainbow(s, m): [s.tone(s.rect(4 + i * 3, -6, 7 + i * 3, 6) & m, c, .75) for i, c in enumerate(('ff7a9c', 'ffb84a', 'fff08a', '8be06a', '7ad0ff'))]
DUAL = {
    'dual0': dg(WAF, 'c87c40', deco=grid('a8641c')), 'dual0b': fork, 'dual0c': dg('e8d8c0', 'a05a30', 14, 2.6, 'round'),
    'dual1': dg(W, R, deco=stripes(R)), 'dual1b': dg(M, C, 15, 2.4), 'dual1c': dg('ffb0d0', W, 15, 2.6, 'round', stripes('ff70a0')),
    'dual2': dg('d8f0ff', B, 17, 2.4), 'dual2b': dg('d0a8ff', Y, 17, 2.4, deco=stripes('f0e0ff')), 'dual2c': dg('ffd860', G, 17, 2.4),
    'chopdual': stickd, 'candledual': candle, 'fangdual': fang,
    'o_dual': lambda s: (sword(s, 'ffffff', GOLD, 18, 2.8, deco=rainbow), s.fill(s.star(3.4, 0, 4.4, 4, .45), 'ffe060', flat=True)),
}
def blade(s, c, a, x=0, y=0, L=13):  # 아이콘 속 단검
    q = lambda u, w: (x + u * math.cos(a) - w * math.sin(a), y + u * math.sin(a) + w * math.cos(a))
    s.fill(s.poly(q(-3, -1.8), q(L - 6, -1.8), q(L - 2, 0), q(L - 6, 1.8), q(-3, 1.8)), c); s.fill(s.line(2, q(-3, -3.6), q(-3, 3.6)), GOLD); s.fill(s.line(2, q(-4, 0), q(-7, 0)), 'a05a30')

RAIN = ('ff6a8c', 'ffb84a', 'fff08a', '8be06a', '7ad0ff')
icons.UI.update({
    's_roller': lambda s: (s.fill(s.el(2, 0, 8.4), P, gloss=True), [s.tone(s.ring(2, 0, r, 1.4), 'f0d8ff', .9) for r in (6, 3)], [s.fill(s.line(1.6, (-12, y), (-8, y)), W, flat=True) for y in (-5, 0, 5)]),
    's_pop': lambda s: ([s.fill(s.line(2.2, (5 * math.cos(a), 5 * math.sin(a)), (11 * math.cos(a), 11 * math.sin(a))), [K, Y][i % 2], flat=True) for i, a in enumerate([j * math.pi / 4 for j in range(8)])], s.fill(s.heart(0, 0, 5), R, gloss=True)),
    's_beam': lambda s: ([s.fill(s.poly((-9, 9), (4 + i * 1.8, -12 + i * 1.2), (6.4 + i * 1.8, -10.6 + i * 1.8)), c, flat=True, edge=False) for i, c in enumerate(RAIN)], s.fill(s.star(-7, 7, 4.6), Y, gloss=True)),
    's_well': lambda s: (s.fill(s.el(0, 0, 10.6), P, gloss=True), [s.tone(s.el(math.cos(i * .55) * (1 + i * .38), math.sin(i * .55) * (1 + i * .38), 1.5) & s.el(0, 0, 10), 'ffd0f0', .95) for i in range(22)], s.fill(s.el(0, 0, 2.4), '4a2058', flat=True)),
    's_hop': lambda s: ([s.fill(s.star(x, y, r), c, gloss=r > 5) for x, y, r, c in ((-7, 6, 4, B), (6, -4, 6.4, Y))], [s.fill(s.el(x, y, 1.3), W, flat=True) for x, y in ((-3, 2.6), (-.4, .6))]),
    's_cross': lambda s: (blade(s, 'e0f0ff', -math.pi / 4, -3, 4, 15), blade(s, 'ffd0e0', -3 * math.pi / 4, 3, 4, 15)),
    's_toss': lambda s: [blade(s, c, a, x, y, 13) for c, a, x, y in (('e0f0ff', -.9, -2, 0), ('ffd0e0', -.35, 1, 4), ('d8ffd0', 0.2, -1, 8))],
    's_jam': lambda s: (blade(s, 'ff5a7c', -math.pi / 4, -4, 5, 17), [s.fill(s.el(x, y, r, r * 1.3), 'e8284c', gloss=True) for x, y, r in ((5, 5, 2.4), (0, 9, 1.7), (9, 0, 1.7))]),
    's_shade': lambda s: (s.fill(s.el(-4, -1, 6.4, 8), 'c8b0f4'), s.fill(s.el(4, 2, 7, 8.4), '6a48a8', gloss=True), s.eyes(4, 1, 2.6, 'o', col='fff0a0')),
    's_dance': lambda s: (s.fill(s.ring(0, 0, 10.6, 2.4) & ~s.rect(-20, -3, 20, 3), M), blade(s, 'e0f0ff', 0, -1, -3, 11), blade(s, 'ffd0e0', math.pi, 1, 3, 11)),
    's_ult_wand': lambda s: ([s.fill(s.poly((0, 0), (12 * math.cos(a - .24), 12 * math.sin(a - .24)), (12 * math.cos(a + .24), 12 * math.sin(a + .24))), RAIN[i % 5], flat=True) for i, a in enumerate([j * math.pi / 4 + .2 for j in range(8)])], s.fill(s.star(0, 0, 6), 'fffbe0', gloss=True)),
    's_ult_dual': lambda s: ([s.fill(s.line(1.7, (-10 * math.cos(a), -10 * math.sin(a)), (10 * math.cos(a), 10 * math.sin(a))), c, flat=True) for a, c in ((.2, K), (1.1, Y), (2.0, 'c8f4ff'), (2.7, W))], s.fill(s.star(0, 0, 4.4, 4, .4), R)),
    'board': lambda s: (s.fill(s.rect(-10, -9, 10, 7, 2), CARA), s.fill(s.rect(-7, -6, 0, 3), W, flat=True), s.fill(s.rect(1, -6, 7, 1), 'ffe0a0', flat=True), [s.dot(x, -6, R, 2, 2) for x in (-4, 4)], [s.fill(s.line(2, (x, 7), (x, 11)), CARA) for x in (-7, 7)]),
    'tower': lambda s: ([s.fill(s.rect(-w, y, w, y + 6, 1.4), c, gloss=True) for w, y, c in ((10, 5, 'f0b470'), (7.4, -1, K), (5, -7, W))], s.fill(s.el(0, -9, 2.4), R, gloss=True)),
    'map': lambda s: (s.fill(s.poly((-11, -8), (-4, -10), (4, -8), (11, -10), (11, 8), (4, 10), (-4, 8), (-11, 10)), 'ffe8b8', gloss=True), [s.tone(s.rect(x, -9, x + 1, 9), 'c89458', .8) for x in (-4, 4)], [s.dot(x, y, R, 2, 1) for x, y in ((-8, 4), (-6, 2), (-1, 3), (2, 0))], s.fill(s.heart(6, -3, 4), R)),
    'stamp': lambda s: (s.fill(s.star(0, 0, 11, 10, .8), R, gloss=True), s.fill(s.heart(0, 0, 5), W, flat=True)),
})

# ---------------- 마을 의뢰 게시판 ----------------
def board(s):
    for x in (-32, 32): m = s.fill(s.rect(x - 4, -56, x + 4, 0, 2), W); [s.tone(s.line(3, (x - 6, y), (x + 6, y - 8)) & m, R, .95) for y in range(-50, 8, 10)]
    s.fill(s.rect(-38, -52, 38, -12, 3), CARA, gloss=True); s.fill(s.rect(-34, -48, 34, -16, 2), 'f0c890', flat=True); [s.tone(s.rect(-34, y, 34, y + 1), 'c89458', .6) for y in (-40, -32, -24)]
    for x, y, w, h, c, k in ((-24, -45, 14, 18, 'fffaf0', R), (-5, -46, 15, 13, 'ffe4ee', B), (-4, -30, 13, 12, 'fff0b8', G), (15, -44, 15, 22, 'e4f6ff', Y)):
        s.fill(s.rect(x, y, x + w, y + h), c, flat=True); [s.tone(s.rect(x + 2, y + 5 + i * 3, x + w - 2 - i % 2 * 3, y + 6 + i * 3), '9a7284', .7) for i in range(int((h - 6) / 3))]; s.fill(s.el(x + w / 2, y + 1, 1.9), k, gloss=True)
    s.fill(s.poly((-48, -52), (-34, -68), (34, -68), (48, -52)), 'ffb03c', gloss=True); town.drips(s, -47, 47, -53, W, 4, 8)
    s.fill(s.heart(0, -64, 8), R, gloss=True); s.fill(s.el(-46, -4, 7, 5) | s.el(-40, -7, 6, 6), '58b868', gloss=True); s.fill(s.el(44, -4, 7, 5) | s.el(39, -7, 5, 5), '58b868', gloss=True)
town.PROP['b_board'] = (board, 108, 80)

def extra(add):
    def mk(n, w, h, f, oy=None): s = S(w, h, w / 2, h / 2 if oy is None else oy); f(s); add(n, s.outline())
    for n, f in DUAL.items():
        s = I(34, 26, 5, 13); f(s); add('w_' + n, s.outline())
        a, b = I(ox=4, oy=20), I(ox=20, oy=20); a.tilt = -math.pi / 4; b.tilt = -3 * math.pi / 4
        for q in (a, b): f(q); q.outline()
        m = b.a[..., 3] > 0; a.a[m] = b.a[m]; add('i_' + n, a)
    mk('magic', 16, 16, lambda s: (s.fill(s.star(0, 0, 6.6), 'ffd8f4', gloss=True), s.fill(s.el(0, 0, 2.6), 'ff7ac8', flat=True)))
    mk('magic2', 24, 24, lambda s: (s.fill(s.star(0, 0, 10.4, 6, .6), 'ffe878', gloss=True), s.fill(s.el(0, 0, 4.6), 'ff7ac8', gloss=True)))
    mk('dagger', 24, 12, lambda s: sword(s, 'e0f4ff', GOLD, 9, 2.2)); mk('roller', 40, 40, lambda s: (s.fill(s.el(0, 0, 16), P, gloss=True), [s.tone(s.ring(0, 0, r, 2), 'f4e0ff', .9) for r in (12.6, 7.6)], s.fill(s.star(0, 0, 4.6), Y, flat=True)))
