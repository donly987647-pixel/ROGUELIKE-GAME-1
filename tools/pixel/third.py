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

def title(w, h, props):  # 첫 화면: 노을 진 디저트 왕국
    s = S(w, h, 0, 0); y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(8); s.a[..., 3] = 255; cx = w // 2; g0 = int(h * .7)
    sky = [rgb(c) for c in ('5a3c8c', '8a4c9c', 'c868a0', 'f48ca0', 'ffb898', 'ffe0a8')]
    b = np.clip((y / g0 * 6 + ((x + y) % 2) * .4 + (y % 2) * .15).astype(int), 0, 5); s.a[..., :3] = np.array(sky)[b]
    for _ in range(int(w * h / 1800)):
        X, Y_ = r.integers(w), r.integers(int(h * .3)); s.px(X, Y_, 'fff4d0')
        if r.random() < .25: [s.px(X + a, Y_ + c, 'ffd8c0') for a, c in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    mx, my = cx + int(w * .33), int(h * .2); s.fill(s.el(mx, my, 27), 'ffe0a0', edge=False); [s.fill(s.el(mx + a, my + c, q), 'c88850', flat=True, edge=False) for a, c, q in ((-9, -8, 4), (8, -3, 3), (-3, 9, 4.5), (11, 10, 2.6), (-15, 5, 2.4))]
    for i in range(9):
        X, Y_, z = r.integers(0, w), int(h * (.16 + .42 * r.random())), .7 + r.random() * .8; c = ['ffc8c8', 'ffdcc8', 'f0a0c0'][i % 3]
        s.fill(s.el(X, Y_, 34 * z, 9 * z) | s.el(X - 15 * z, Y_ + 2, 20 * z, 8 * z) | s.el(X + 12 * z, Y_ - 6 * z, 17 * z, 10 * z) | s.el(X - 4 * z, Y_ - 8 * z, 12 * z, 9 * z), c, flat=True, edge=False)
    for j, (c, up, k) in enumerate((('b06cb0', 62, 90), ('d888b0', 34, 61), ('a4d890', 6, 47))):
        t = g0 - up - (15 - j * 3) * np.sin(x / k + j * 2.2) - 7 * np.sin(x / 23 + j); s.fill(y > t, c, flat=True, edge=False); s.a[(y > t) & (y < t + 3), :3] = mix(c, 'ffffff', .45)
    def put(n, X, Y_, z=1, dark=0):
        a, ox, oy = props[n]; a = np.repeat(np.repeat(np.asarray(a, float), z, 0), z, 1); x0, y0 = int(X - ox * z), int(Y_ - oy * z)
        for q in range(max(0, -y0), min(a.shape[0], h - y0)):
            l, m = max(0, -x0), min(a.shape[1], w - x0)
            if m <= l: return
            k = a[q, l:m, 3] > 0; s.a[y0 + q, x0 + l:x0 + m, :3][k] = a[q, l:m, :3][k] * (1 - dark) + rgb('8a4c9c') * dark
    # 둥근 케이크 언덕 위의 성
    top = g0 - 26; m = s.el(cx, top + 24, 128, 34) | s.rect(cx - 128, top + 24, cx + 128, h); s.fill(m, 'f0c078', edge=False); s.tone(m & (y > top + 48) & (y < top + 58), 'ff9cb4', .9); cr = s.el(cx, top + 16, 134, 30); s.fill(cr, 'fff0ec', edge=False)
    for i in range(-12, 13): q = abs(i * 10.6) / 134; s.fill(s.el(cx + i * 10.6, top + 16 + 28 * math.sqrt(max(0, 1 - q * q)), 7, 8 + i * i * 7 % 6), 'fff0ec', edge=False)
    put('big1_0', cx - 104, top + 20); put('big1_1', cx + 104, top + 18); put('b_gate', cx, top + 18, 1); put('hedge', cx - 92, top + 26); put('hedge', cx + 92, top + 26)
    fl = y > h * .845 + 3 * np.sin(x / 31); s.fill(fl, '86cf78', flat=True, edge=False); s.a[fl & (y < h * .845 + 3 * np.sin(x / 31) + 3), :3] = rgb('c4f0a8')
    if w > h:
        for n, X, Y_ in (('b_sell', cx + 196, .83), ('b_smith', cx - 196, .83), ('b_codex', cx - 292, .87), ('b_cook', cx + 288, .87), ('lamp', cx - 140, .87), ('lamp', cx + 138, .87)): put(n, X, h * Y_)
    else:
        for n, X, Y_ in (('b_sell', cx + 122, .8), ('b_smith', cx - 122, .8), ('lamp', cx - 62, .84), ('lamp', cx + 62, .84)): put(n, X, h * Y_)
    way = np.abs(x - cx - 9 * np.sin(y / 13)) < 11 + np.maximum(0, y - h * .83) * .75; w_ = way & (y > h * .845 + 3 * np.sin(x / 31)); s.a[w_, :3] = rgb('f8dca4'); s.a[w_ & ((y % 12 == 0) | ((x + (y // 12 % 2) * 12) % 24 == 0)), :3] = rgb('ecc484'); s.a[binary_dilation(w_, iterations=2) & fl & ~w_, :3] = rgb('b87c48')
    for i in range(int(w / 26)): put(f'dec0_{r.integers(3)}', [r.integers(0, max(1, cx - 60)), r.integers(cx + 60, w)][i % 2], r.integers(int(h * .9), h))
    s.a[..., :3] = s.a[..., :3] * .93 + rgb('ff9c78') * .07
    return s
