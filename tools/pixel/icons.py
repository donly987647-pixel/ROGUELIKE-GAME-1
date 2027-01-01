"""24x24 아이콘: 유물, 장비, 화면 그림. 가운데가 원점"""
import math
from scipy.ndimage import binary_dilation
from lib import *
R, G, B, Y, P, W, C, O, M, K = 'f04060', '5cc85a', '58b0f0', 'ffd040', 'b070f0', 'fff4e8', '7c4430', 'ff8a3c', '8cf0d0', 'ff90b8'
WAF, GOLD, STEEL, CARA = 'e8ac58', 'ffc83c', 'd0dcec', 'd88838'
def I(w=24, h=24, ox=None, oy=None): return S(w, h, w / 2 if ox is None else ox, h / 2 if oy is None else oy)

# ---------------- 유물 ----------------
def sugar(s): s.fill(s.rect(-8, -1, 1, 8, 1.5), W, gloss=True); s.fill(s.rect(-1, -8, 8, 1, 1.5), 'ffe0ea', gloss=True)
def milk(s): s.fill(s.poly((-6, -8), (6, -8), (5, 9), (-5, 9)), 'c8e8fa'); s.fill(s.poly((-5, -4), (5, -4), (4, 8), (-4, 8)), 'ffffff'); s.eyes(0, 1, 2, '^', blush=K)
def straw(s):
    m = s.fill(s.line(4.4, (-6, 9), (2, -5), (8, -8)), W); [s.tone(s.line(1.8, (-9 + i * 4, 4 - i * 4), (-1 + i * 4, 8 - i * 4)) & m, R, .95) for i in range(5)]
def sprinkle(s):
    for i, (x, y, r) in enumerate([(-6, -5, .5), (3, -7, -.6), (6, 0, 1.2), (-1, 0, .1), (-7, 4, -.8), (1, 7, .9), (7, 7, -.3)]):
        s.fill(s.line(3, (x - 2 * math.cos(r), y - 2 * math.sin(r)), (x + 2 * math.cos(r), y + 2 * math.sin(r))), [R, Y, B, G, P, O, K][i])
def crumb(s):
    m = s.el(0, 0, 9) & ~s.el(8, -7, 4.6) & ~s.el(3, -9, 3); s.fill(m, 'dc9c56'); [s.fill(s.el(x, y, 1.6), '5a2c22', edge=False) for x, y in ((-4, -4), (2, 0), (-5, 3), (1, 6), (6, 3))]; s.fill(s.el(8, -8, 1.4), 'dc9c56'); s.fill(s.el(5, -5, 1), 'dc9c56')
def butter(s): s.fill(s.rect(-9, 3, 9, 7, 1.5), STEEL); s.fill(s.poly((-7, -3), (4, -6), (8, -3), (8, 3), (-7, 3)), 'ffe060'); s.fill(s.poly((-7, -3), (4, -6), (8, -3), (-3, -1)), 'fff0a0', flat=True)
def jam(s): s.fill(s.rect(-7, -5, 7, 9, 3), 'e83050', gloss=True); s.fill(s.rect(-7, -9, 7, -5, 1.5), W); [s.tone(s.rect(x, -9, x + 1.5, -5), R, .7) for x in (-5, -1, 3)]; s.fill(s.rect(-5, -1, 5, 5, 1), W); s.fill(s.heart(0, 1.5, 2.6), R, flat=True, edge=False)
def coin(s): s.fill(s.el(0, 0, 8.6), GOLD); s.fill(s.ring(0, 0, 8.6, 1.8), 'f0a020', edge=False); s.fill(s.star(0, 0, 5), C, flat=True, edge=False)
def honey(s): s.fill(s.poly((-7, -4), (-9, 2), (-6, 8), (6, 8), (9, 2), (7, -4)), O, gloss=True); s.fill(s.rect(-7, -8, 7, -4, 1.5), WAF); s.fill(s.el(-3, -3, 2, 4) | s.el(3, -3, 2, 3), 'ffd860'); s.fill(s.poly((-3, 0), (3, 0), (4.5, 3), (3, 6), (-3, 6), (-4.5, 3)), 'ffe890', edge=False)
def croissant(s): [s.fill(s.el(x, y, rx, ry, r), 'e09a48') for x, y, rx, ry, r in ((-8, 4, 3, 2.6, .7), (8, 4, 3, 2.6, -.7), (-5.5, 0, 3.6, 5, .5), (5.5, 0, 3.6, 5, -.5), (0, -2, 4.2, 6, 0))]
def mint(s):
    for x, y, r in ((-4, 1, .8), (4, 1, -.8), (0, -4, 0)): s.fill(s.el(x, y, 3.6, 6.4, -r), '48c878'); s.tone(s.line(1, (x - math.sin(r) * 5, y + 5 * math.cos(r)), (x + math.sin(r) * 4, y - 4 * math.cos(r))), 'd0ffd8', .7)
    s.fill(s.line(1.8, (0, 4), (0, 9)), '389858')
def lemon(s): m = s.fill(s.el(0, 0, 9), 'ffd830'); s.fill(s.el(0, 0, 7.4), 'fff8d0', flat=True, edge=False); s.fill(s.el(0, 0, 6.4), 'ffe450', flat=True, edge=False); [s.tone(s.line(1.2, (0, 0), (7 * math.cos(a), 7 * math.sin(a))), 'fff8d0', 1) for a in np.arange(8) * math.pi / 4]
def shot(s): s.fill(s.ring(7, 1, 3.6, 1.8), W); s.fill(s.poly((-7, -4), (7, -4), (5, 7), (-5, 7)), W); s.fill(s.el(0, -4, 7, 2.4), W); s.fill(s.el(0, -4, 5.4, 1.5), '5a2c22', flat=True); s.fill(s.poly((-1, 0), (3, 0), (1, 2), (3, 2), (-1, 6), (0, 3), (-2, 3)), Y, flat=True)
def clover(s): [s.fill(s.el(x, y, 4.2), '6cd060') for x, y in ((-4, -4), (4, -4), (-4, 4), (4, 4))]; s.fill(s.el(0, 0, 2), 'e8ffb0'); s.fill(s.line(1.8, (2, 3), (7, 10)), '3c9c48')
def cherry(s): s.fill(s.line(1.4, (-4, 3), (1, -8), (5, 3)), '58a848'); s.fill(s.el(5, -7, 4, 2, -.3), G); s.fill(s.el(-4.5, 5, 4.6), 'f02848', gloss=True); s.fill(s.el(5, 6, 4.4), 'f02848', gloss=True)
def cloud(s): s.fill(s.line(2, (0, 2), (0, 10)), WAF); s.fill(s.el(-5, -1, 5) | s.el(5, -1, 5) | s.el(0, -5, 5.6) | s.el(0, 1, 5), 'ffb0d8', gloss=True); s.eyes(0, -1, 2.4, '^', blush='ff70a8')
def popper(s): s.fill(s.poly((-7, -6), (7, -8), (7, 8), (-7, 9)), '9058e0'); s.fill(s.star(0, 0, 6, 8, .55), Y, flat=True); s.fill(s.el(0, 0, 2.4), R, flat=True); [s.dot(x, y, c, 2, 2) for x, y, c in ((-9, -9, B), (9, -3, G), (3, -10, K))]
def chili(s): s.fill(s.poly((-7, -5), (-1, -7), (3, -3), (5, 2), (9, 8), (1, 6), (-5, 1)), 'f03828', gloss=True); s.fill(s.el(-5, -6, 3.4, 2.4), G); s.fill(s.line(1.8, (-6, -7), (-8, -10)), '3c9c48'); s.fill(s.poly((5, -2), (8, -9), (10, -3), (8, 0)), O, flat=True)
def ice(s): s.fill(s.poly((0, -9), (8, -5), (8, 4), (0, 9), (-8, 4), (-8, -5)), '8cdcfa'); s.fill(s.poly((0, -9), (8, -5), (0, -1), (-8, -5)), 'd8f6ff', flat=True); s.fill(s.star(0, 3, 4, 6, .35), 'ffffff', flat=True, edge=False)
def soda(s): s.fill(s.poly((-5, -5), (5, -5), (6, 8), (-6, 8)), '58d0c0', gloss=True); s.fill(s.rect(-3, -9, 3, -5, 1), 'c0e8f0'); s.fill(s.poly((1, -3), (-4, 3), (0, 3), (-2, 8), (4, 1), (1, 1)), Y, flat=True); [s.dot(x, y, 'ffffff') for x, y in ((-4, 0), (4, -2), (4, 5))]
def chestnut(s): s.fill(s.star(0, 0, 10, 12, .68), '8a6a3a'); s.fill(s.poly((-5, 2), (0, -6), (5, 2), (3, 6), (-3, 6)), 'a8502c', gloss=True); s.fill(s.rect(-4, 3, 4, 6, 1), 'f0c890', edge=False)
def shield(s): s.fill(s.el(0, 5, 9, 4), K); s.fill(s.rect(-8, -1, 8, 3, 1), W); s.fill(s.el(0, -4, 9, 5), 'ff80b0', gloss=True); s.fill(s.poly((-3, -3), (3, -3), (3, 1), (0, 4), (-3, 1)), GOLD)
def donuts(s): m = s.el(0, 0, 9) & ~s.el(0, 0, 3); s.fill(m, 'e0a458'); i = s.el(0, -.8, 7.8) & ~s.el(0, 0, 3.8); s.fill(i, K, gloss=True); s.bits(i, SPR, 9, 3)
def churro(s): m = s.fill(s.line(5, (-7, 8), (6, -6)), 'd08838'); [s.tone(s.line(1.2, (-9 + i * 4, 4 - i * 4), (-4 + i * 4, 10 - i * 4)) & m, '8a4c1c', .8) for i in range(5)]; s.fill(s.star(7, -7, 4), Y, flat=True)
def pudding(s): s.fill(s.el(0, 7, 10, 2.4), W); s.fill(s.poly((-5, -6), (5, -6), (8, 6), (-8, 6)), 'ffd860', gloss=True); s.fill(s.el(0, -6, 5.4, 2.4) | s.el(-4, -4, 1.4, 3) | s.el(3, -4, 1.6, 4), 'a85020'); s.eyes(0, 1, 2.8, '^')
def birthday(s):
    s.fill(s.rect(-8, 0, 8, 8, 1.5), 'f4c080'); s.fill(s.rect(-9, -2, 9, 2, 1.5) | s.el(-5, 2, 1.8, 2.4) | s.el(1, 2, 1.8, 3) | s.el(6, 2, 1.8, 2), K, gloss=True)
    for x, c in ((-5, B), (0, Y), (5, G)): s.fill(s.rect(x - 1, -7, x + 1, -2), c); s.fill(s.el(x, -9, 1.2, 1.8), O, flat=True)
def fondue(s): s.fill(s.line(1.6, (4, -2), (8, -10)), STEEL); s.fill(s.heart(3, -5, 3), R); s.fill(s.el(0, 2, 9, 6), 'e05040', gloss=True); s.fill(s.el(0, -1, 8, 3), '6a3020'); s.fill(s.rect(-6, 8, 6, 10), '806070')
def lava(s): s.fill(s.poly((-6, -4), (6, -4), (9, 8), (-9, 8)), '6a3422'); s.fill(s.el(0, -4, 6, 2.4) | s.el(-3, 0, 1.8, 5) | s.el(3, -1, 1.8, 4), 'ff7020', gloss=True); s.fill(s.poly((-3, -5), (-1, -11), (1, -7), (4, -10), (3, -5)), Y, flat=True)
def pepper(s): s.fill(s.rect(-5, -2, 5, 9, 2), 'c04838', gloss=True); s.fill(s.rect(-5, -8, 5, -2, 2.4), STEEL); [s.dot(x, -5, INK) for x in (-2, 0, 2)]; [s.dot(x, y, '3a1830', 2, 2) for x, y in ((8, -8), (9, -2), (-8, -6))]
def ghost(s): s.fill(s.el(0, -2, 8, 7.4) | s.poly((-8, -2), (8, -2), (9, 8), (4, 5), (0, 9), (-4, 5), (-9, 8)), W, gloss=True); s.eyes(0, -2, 3, 'o'); s.mouth(0, 2, 'o'); s.fill(s.el(0, -9, 3, 1.8), CARA)
def hourglass(s): s.fill(s.poly((-6, -7), (6, -7), (1, 0), (6, 7), (-6, 7), (-1, 0)), 'c8f0ff'); s.fill(s.poly((-4, -4), (4, -4), (0, 0)) | s.poly((0, 2), (5, 7), (-5, 7)), K, flat=True, edge=False); s.fill(s.rect(-8, -10, 8, -7, 1), CARA); s.fill(s.rect(-8, 7, 8, 10, 1), CARA)
def rainbow(s):
    for r, c in ((9.4, R), (7.8, O), (6.2, Y), (4.6, G), (3, B), (1.5, W)): s.fill(s.el(0, 0, r), c, flat=True, edge=False)
    s.tone(s.el(-3, -4, 4, 3), 'ffffff', .3)
def knife(s): s.fill(s.poly((-9, -4), (4, -4), (4, 2), (-6, 2)), STEEL, gloss=True); s.fill(s.rect(4, -4, 11, 0, 1.4), 'a85030'); [s.dot(-6 + i * 3, 3, STEEL, 2, 1) for i in range(4)]; s.fill(s.el(-4, 7, 2.6, 1.6), WAF); s.fill(s.el(3, 8, 1.8, 1.4), WAF)
def wand(s): s.fill(s.line(2.4, (-8, 9), (2, -2)), CARA); s.fill(s.star(4, -4, 7), Y, gloss=True); s.fill(s.el(4, -4, 1.8), B, flat=True); [s.dot(x, y, 'ffffff') for x, y in ((-6, -7), (9, 6), (-2, -9))]
def dice(s): s.fill(s.poly((0, -10), (9, -5), (9, 5), (0, 10), (-9, 5), (-9, -5)), C); s.fill(s.poly((0, -10), (9, -5), (0, 0), (-9, -5)), 'a86844', flat=True); [s.fill(s.el(x, y, 1.4), W, flat=True, edge=False) for x, y in ((0, -5), (-6, 0), (-3, 5), (3, 2), (6, 4), (5, -1))]
def tart(s): s.fill(s.poly((-9, 0), (9, 0), (6, 8), (-6, 8)), 'd89048'); s.fill(s.el(0, 0, 9, 3), 'ffe8a0'); s.fill(s.poly((-5, 0), (-7, -7), (-3, -4), (0, -11), (3, -4), (7, -7), (5, 0)), 'ff6030'); s.fill(s.poly((-2, 0), (0, -6), (2, 0)), Y, flat=True)
def spicy(s): [s.fill(s.poly((k * 5, 0), (k * 11, -5), (k * 11, 5)), 'ffb040') for k in (-1, 1)]; m = s.fill(s.el(0, 0, 7), 'f02828', gloss=True); s.eyes(0, 0, 2.8, '!', blush=None); s.mouth(0, 3, 'n')
def twins(s):
    for x, c in ((4, 'a86030'), (-4, 'c87c40')): s.fill(s.el(x, -4, 4.6), c); s.fill(s.rect(x - 3, 0, x + 3, 8, 1.4) | s.rect(x - 5.4, 1, x + 5.4, 4, 1.4), c); s.eyes(x, -4, 1.6, 'o', 2, 1, blush=None); s.dot(x, 3, R, 1, 1); s.dot(x, 5, G, 1, 1)
def meteor(s): s.fill(s.poly((2, 0), (-11, -11), (0, -4)), O, flat=True); s.fill(s.poly((0, 3), (-9, -4), (3, -2)), Y, flat=True); s.fill(s.poly((4, -3), (-2, -11), (7, -2)), K, flat=True); s.fill(s.star(3, 3, 8, 5, .55, .3), 'ffe860', gloss=True)
def crown(s): s.fill(s.poly((-9, 6), (-10, -6), (-4, 0), (0, -9), (4, 0), (10, -6), (9, 6)), GOLD, gloss=True); s.fill(s.rect(-9, 4, 9, 8, 1), 'f0a020'); [s.fill(s.el(x, y, 1.8), c) for x, y, c in ((-10, -7, R), (0, -9, B), (10, -7, G), (0, 5.8, R))]
def infinity(s): s.fill(s.ring(-5, 0, 5.8, 2.8), K); s.fill(s.ring(5, 0, 5.8, 2.8), B); s.fill(s.line(3, (-2, -3), (2, 3)), P); s.dot(-7, -4, 'ffffff', 2, 1); s.dot(4, -5, 'ffffff', 2, 1)
def hole(s): s.fill(s.el(0, 0, 10, 4.6, -.4), P); s.fill(s.ring(0, 0, 7.6, 1.6), K); s.fill(s.el(0, 0, 6), '2a1030', gloss=True); [s.dot(x, y, 'ffffff') for x, y in ((-9, -8), (9, 8), (8, -9))]
RELIC = dict(sugar=sugar, milk=milk, straw=straw, sprinkle=sprinkle, crumb=crumb, butter=butter, jam=jam, coin=coin, honey=honey, croissant=croissant, mint=mint, lemon=lemon, espresso=shot, clover=clover, cherry=cherry, cloud=cloud,
             popping=popper, chili=chili, ice=ice, soda=soda, chestnut=chestnut, shield=shield, donut=donuts, churro=churro, pudding=pudding, birthday=birthday, fondue=fondue, lava=lava, pepper=pepper, ghost=ghost, hourglass=hourglass,
             rainbow=rainbow, knife=knife, wand=wand, dice=dice, tart=tart, spicy=spicy, twins=twins, meteor=meteor, crown=crown, infinity=infinity, hole=hole)

# ---------------- 무기: 오른쪽으로 뻗은 모양 ----------------
def sword(s, c, g=GOLD, L=20, w=2.4, tip='point', deco=None):
    s.fill(s.line(2.6, (-2, 0), (3, 0)), 'a05a30')
    m = s.fill(s.poly((4, -w), (L - 4, -w), (L, 0), (L - 4, w), (4, w)) if tip == 'point' else s.rect(4, -w, L, w, w), c, gloss=False)
    if deco: deco(s, m)
    s.fill(s.rect(2.5, -4.4, 5, 4.4, 1), g)
def stripes(col, k=4): return lambda s, m: [s.tone(s.line(1.8, (6 + i * k, 5), (9 + i * k, -5)) & m, col, .92) for i in range(6)]
def grid(col): return lambda s, m: [s.tone((s.line(.9, (6 + i * 4, 9), (6 + i * 4, -9)) | s.rect(4, -.5, 30, .5)) & m, col, .7) for i in range(6)]
def drip(col): return lambda s, m: s.fill(m & (s._xy()[1] < -.5), col, edge=False)
def bow(s, c, c2=W, spikes=0, eye=False):
    s.fill(s.line(1, (-3, -10), (-3, 10)), 'f4e8e0', flat=True)
    m = s.fill(s.line(3.4, (-3, -11), (2, -8), (5, -3), (5, 3), (2, 8), (-3, 11)), c); [s.tone(s.line(1.4, (-2, y - 1), (8, y + 2)) & m, c2, .9) for y in (-9, -4, 1, 6)]
    if spikes: [s.fill(s.poly((5, y - 1.6), (10, y * 1.3), (5, y + 1.6)), c) for y in (-6, 0, 6)]
    if eye: s.fill(s.el(5, 0, 3.4), W); s.fill(s.el(5.4, 0, 1.8), R, flat=True)
WPN = {
    'sword0': lambda s: sword(s, WAF, 'c87c40', deco=grid('a8641c')), 'sword1': lambda s: sword(s, W, R, deco=stripes(R)), 'sword2': lambda s: sword(s, 'd8f0ff', K, 21, 2.6),
    'great0': lambda s: sword(s, 'd8a868', 'a05a30', 25, 4, 'round'), 'great1': lambda s: sword(s, C, GOLD, 26, 4.6, 'round', grid('4a2018')), 'great2': lambda s: sword(s, STEEL, R, 27, 4.8),
    'bow0': lambda s: bow(s, 'd08838', '8a4c1c'), 'bow1': lambda s: bow(s, W, R), 'bow2': lambda s: bow(s, 'c090f8', W),
    'windblade': lambda s: (sword(s, 'a0f0b0', G, 22, 2.4, deco=stripes(W)), s.fill(s.star(4, 0, 5.5, 4, .4), K), s.fill(s.el(4, 0, 1.6), Y)),
    'frostblade': lambda s: (sword(s, '8cdcfa', 'd8f6ff', 23, 3), [s.fill(s.poly((x, -2), (x + 2, -5.6), (x + 4, -2)), 'd8f6ff') for x in (8, 13)]),
    'tribow': lambda s: bow(s, 'd08838', Y, 1), 'abyssbow': lambda s: bow(s, '5a2c40', P, 1, True),
    'earthrend': lambda s: (s.fill(s.line(3, (-2, 0), (28, 0)), 'a05a30'), s.fill(s.rect(6, -5, 25, 5, 2), 'e8b878', gloss=True), [s.fill(s.star(x, 0, 2.4), O, flat=True) for x in (11, 20)]),
    'reaper': lambda s: (s.fill(s.line(2.4, (-3, 1), (22, 1)), 'f0a0c0'), s.fill(s.poly((17, 1), (24, 3), (27, -2), (24, -6), (15, -7), (9, -4), (17, -3)), 'e8f0fa', gloss=True), s.fill(s.el(23, 1, 2.4), R)),
    'doom': lambda s: (s.fill(s.line(2.8, (-3, 0), (18, 0)), Y), s.fill(s.rect(15, -7, 25, 7, 2), R, gloss=True), s.fill(s.rect(14, -7, 17, 7, 1), Y), s.fill(s.rect(23, -7, 26, 7, 1), Y), s.fill(s.star(20, 0, 3), W, flat=True))}

# ---------------- 방어구: 투구는 머리 위에 그대로 얹힌다 ----------------
def cap(s, c, c2): s.fill(s.el(0, 4, 9.4, 8) & ~s.rect(-12, 5, 12, 20), c, gloss=True); s.fill(s.rect(-10.5, 3, 10.5, 6, 1.4), c2)
def h_paper(s): s.fill(s.poly((-8, 4), (8, 4), (10, -8), (4, -3), (0, -9), (-4, -3), (-10, -8)), W); s.fill(s.rect(-9, 2, 9, 6, 1), R)
def h_chef(s): s.fill(s.el(-5, -3, 5.4) | s.el(5, -3, 5.4) | s.el(0, -6, 6), 'ffffff', gloss=True); s.fill(s.rect(-8, 0, 8, 6, 1), W)
def h_cup(s): s.fill(s.poly((-7, -2), (7, -2), (10, 6), (-10, 6)), Y); [s.tone(s.line(1, (x * .7, -2), (x, 6)), 'c88020', .6) for x in (-8, -4, 0, 4, 8)]; s.fill(s.el(0, -4, 8, 3.4) | s.el(0, -7, 5, 3), K, gloss=True); s.fill(s.el(0, -10, 2), R)
def h_chili(s): cap(s, 'f03828', G); s.fill(s.poly((-3, -3), (3, -3), (7, -11), (0, -7)), 'f03828'); [s.fill(s.poly((k * 8, 3), (k * 11, -5), (k * 5, -1)), O) for k in (-1, 1)]
def h_crown(s): s.fill(s.poly((-9, 6), (-11, -6), (-5, 0), (0, -9), (5, 0), (11, -6), (9, 6)), '8a4c30', gloss=True); s.fill(s.rect(-9, 3, 9, 6, 1), GOLD); [s.fill(s.el(x, y, 1.8), O) for x, y in ((-11, -7), (0, -10), (11, -7))]
def h_berry(s): s.fill(s.el(0, 1, 9.6, 8) & ~s.rect(-12, 6, 12, 20), 'f02c4c', gloss=True); [s.dot(x, y, 'ffe890', 1, 2) for x, y in ((-5, 0), (0, 3), (5, 0), (-2, -3), (3, -3))]; s.fill(s.star(0, -6, 6.4, 6, .5), G); s.fill(s.line(2, (0, -6), (2, -10)), '3c9c48')
def h_mint(s): cap(s, M, W); s.fill(s.poly((-3, -4), (0, -11), (3, -4)), 'd8f6ff'); [s.fill(s.poly((k * 5, -2), (k * 10, -9), (k * 9, 1)), 'd8f6ff') for k in (-1, 1)]
def h_choco(s): cap(s, C, O); [s.fill(s.poly((k * 5, -2), (k * 12, -10), (k * 9.5, 2)), W) for k in (-1, 1)]; s.fill(s.poly((-3, -3), (0, -10), (3, -3)), O)
LAST = []  # 방금 그린 장비의 [바탕, 테두리] 빛깔: 주인공의 옷도 같은 빛깔로 물들인다
def mail(s, c, c2, d=None): LAST[:] = [c, c2]; s.fill(s.el(-7.5, -4, 3.8, 4.2), c2); s.fill(s.el(7.5, -4, 3.8, 4.2), c2); s.fill(s.poly((-6, -8), (-2.6, -8), (0, -5), (2.6, -8), (6, -8), (7, 0), (6, 9), (-6, 9), (-7, 0)), c, gloss=True); s.fill(s.rect(-6.4, 4, 6.4, 6.4), c2, edge=False); d and d()
def mitt(s, c, c2, d=None): LAST[:] = [c, c2]; s.fill(s.el(6, 0, 3, 4.6, -.6), c); s.fill(s.rect(-7, -9, 5, 4, 5), c, gloss=True); s.fill(s.rect(-7, 3, 5, 8, 1.6), c2); d and d()
def boot(s, c, c2, d=None): LAST[:] = [c, c2]; s.fill(s.rect(-6, -9, 2, 6, 2) | s.rect(-6, 0, 9, 7, 3), c, gloss=True); s.fill(s.rect(-7, -10, 3, -6, 1.6), c2); s.fill(s.rect(-7, 6, 10, 9, 1), c2); d and d()
def ring(s, c, g, kind='o'):
    s.fill(s.ring(0, 3, 7, 2.6), c)
    {'o': lambda: s.fill(s.el(0, -5, 4.4), g, gloss=True), 'star': lambda: s.fill(s.star(0, -5, 6), g, gloss=True), 'heart': lambda: s.fill(s.heart(0, -6, 5), g, gloss=True), 'sq': lambda: s.fill(s.rect(-4, -9, 4, -2, 1), g, gloss=True),
     'cherry': lambda: (s.fill(s.el(-3, -4, 3.2), g, gloss=True), s.fill(s.el(3, -4, 3.2), g, gloss=True), s.fill(s.line(1.2, (-3, -6), (0, -11), (3, -6)), G)), 'glass': lambda: s.fill(s.poly((-4, -11), (4, -11), (1, -6), (4, -1), (-4, -1), (-1, -6)), g, gloss=True)}[kind]()
def neck(s, c, g, kind='o'):
    LAST[:] = [g, c]
    s.fill(s.line(1.8, (-8, -9), (-6, -2), (0, 2), (6, -2), (8, -9)), c)
    {'o': lambda: s.fill(s.el(0, 4, 5), g, gloss=True), 'star': lambda: s.fill(s.star(0, 4, 6.4), g, gloss=True), 'snow': lambda: (s.fill(s.star(0, 4, 7, 6, .4), g), s.fill(s.el(0, 4, 1.6), W, flat=True)), 'heart': lambda: s.fill(s.heart(0, 3, 5.4), g, gloss=True),
     'dice': lambda: (s.fill(s.rect(-5, -1, 5, 9, 1.4), g, gloss=True), [s.dot(x, y, W, 2, 2) for x, y in ((-2, 2), (2, 6), (2, 2), (-2, 6))]), 'swirl': lambda: (s.fill(s.el(0, 4, 6), g), s.fill(s.ring(0, 4, 4, 1.2), W, flat=True, edge=False), s.fill(s.el(0, 4, 1.4), W, flat=True, edge=False))}[kind]()
def emb(s, f): return lambda: f(s)
star_ = lambda c: (lambda s: s.fill(s.star(0, -1, 4), c, flat=True))
HAT = {'helm0': h_paper, 'helm1': h_chef, 'helm2': h_cup, 'bloodhelm': h_chili, 'abysscrown': h_crown, 'berry_helm': h_berry, 'mint_helm': h_mint, 'choco_helm': h_choco}
GEAR = {
    'armor0': lambda s: mail(s, 'f0dcc0', CARA), 'armor1': lambda s: mail(s, K, W), 'armor2': lambda s: mail(s, WAF, C, emb(s, lambda s: [s.tone(s.rect(-6, y, 6, y + 1), 'a8641c', .6) for y in (-3, 1)])),
    'mirror': lambda s: mail(s, 'c8f0ff', B, emb(s, lambda s: s.fill(s.el(0, -1, 3.6), W, gloss=True))), 'gravemail': lambda s: mail(s, 'fff0f4', K, emb(s, lambda s: (s.fill(s.rect(-1, -8, 1, 9), R), s.fill(s.star(0, -2, 4.4, 4, .5), R)))),
    'haggle': lambda s: mail(s, G, W, emb(s, lambda s: s.fill(s.el(0, -1, 3.4), GOLD, gloss=True))), 'phoenix': lambda s: mail(s, 'ff6838', Y, emb(s, lambda s: s.fill(s.poly((-3, 2), (-4, -4), (0, -2), (3, -6), (4, 2)), Y, flat=True))),
    'berry_armor': lambda s: mail(s, 'f03c5c', G, emb(s, lambda s: s.fill(s.heart(0, -2, 3.4), W, flat=True))), 'mint_armor': lambda s: mail(s, M, 'd8f6ff', emb(s, lambda s: s.fill(s.star(0, -1, 4.4, 6, .4), W, flat=True))), 'choco_armor': lambda s: mail(s, C, O, emb(s, lambda s: s.fill(s.poly((-3, 3), (0, -5), (3, 3)), O, flat=True))),
    'glove0': lambda s: mitt(s, 'f0dcc0', CARA), 'glove1': lambda s: mitt(s, R, W), 'glove2': lambda s: mitt(s, STEEL, B), 'emberhand': lambda s: mitt(s, 'fff0e0', C, emb(s, lambda s: s.tone(s.el(-1, -8, 7, 4), 'c06020', .7))),
    'lordhand': lambda s: mitt(s, C, O, emb(s, lambda s: s.fill(s.poly((-4, 1), (-1, -7), (2, 1)), 'ff7020', flat=True))), 'berry_glove': lambda s: mitt(s, 'f03c5c', G, emb(s, lambda s: s.fill(s.heart(-1, -3, 3), W, flat=True))),
    'mint_glove': lambda s: mitt(s, M, W, emb(s, lambda s: s.fill(s.star(-1, -3, 4, 6, .4), W, flat=True))), 'choco_glove': lambda s: mitt(s, C, 'ffb040', emb(s, lambda s: [s.fill(s.poly((x - 1.6, -6), (x, -12), (x + 1.6, -6)), W) for x in (-4, 0, 3)])),
    'boot0': lambda s: boot(s, 'f0dcc0', CARA), 'boot1': lambda s: boot(s, '58c0a0', W), 'boot2': lambda s: boot(s, K, C, emb(s, lambda s: s.fill(s.el(6, 1, 2.4), R))), 'stormboots': lambda s: boot(s, 'ffd040', P, emb(s, lambda s: s.fill(s.poly((0, -7), (-4, 0), (-1, 0), (-3, 5), (2, -2), (-1, -2)), W, flat=True))),
    'glacier': lambda s: boot(s, 'a0e4fa', W, emb(s, lambda s: s.fill(s.rect(-8, 9, 11, 11), STEEL))), 'berry_boot': lambda s: boot(s, 'f03c5c', G, emb(s, lambda s: s.fill(s.heart(5, 2, 2.6), W, flat=True))), 'mint_boot': lambda s: boot(s, M, W, emb(s, lambda s: s.fill(s.poly((-6, -4), (-11, -9), (-6, -8)), 'd8f6ff'))), 'choco_boot': lambda s: boot(s, C, O, emb(s, lambda s: [s.fill(s.poly((x - 1.4, 5), (x + 2, 9), (x + 1.4, 3)), W) for x in (6, 9)])),
    'ring0': lambda s: ring(s, 'd88848', 'f0dcc0'), 'ring1': lambda s: ring(s, STEEL, B), 'ring2': lambda s: ring(s, GOLD, R, 'heart'), 'stormring': lambda s: ring(s, P, Y, 'star'), 'deadring': lambda s: ring(s, G, R, 'cherry'), 'midas': lambda s: ring(s, GOLD, 'ffe070', 'sq'), 'shard': lambda s: ring(s, 'c090f8', 'a0f0ff', 'glass'),
    'neck0': lambda s: neck(s, 'd8a868', 'dc9c56'), 'neck1': lambda s: neck(s, STEEL, K, 'heart'), 'neck2': lambda s: neck(s, GOLD, 'a0f0ff', 'star'), 'hunterneck': lambda s: neck(s, R, O, 'swirl'), 'everfrost': lambda s: neck(s, 'a0e4fa', 'd8f6ff', 'snow'), 'gambler': lambda s: neck(s, GOLD, C, 'dice')}

# ---------------- 화면용 ----------------
def ring_sword(s): s.fill(s.ring(0, 0, 10, 2.6), O); s.fill(s.poly((6, -10), (12, -8), (7, -3)), O)
def swing(s, c): s.fill(s.el(0, 0, 10) & ~s.el(-4, 3, 9.6), c, flat=True)
UI = {
    's_atk': lambda s: (swing(s, 'ffe8b0'), s.fill(s.line(3, (-8, 8), (3, -3)), W)), 's_dash': lambda s: [s.fill(s.poly((x, -7), (x + 5, 0), (x, 7), (x + 4, 7), (x + 9, 0), (x + 4, -7)), c, flat=True) for x, c in ((-9, '3888d8'), (-4, B), (1, 'b8e8ff'))],
    's_ult': lambda s: (s.fill(s.star(0, 0, 11, 8, .5), R), s.fill(s.star(0, 0, 7, 8, .5), Y, flat=True), s.fill(s.el(0, 0, 2.4), W, flat=True)),
    's_spin': ring_sword, 's_rush': lambda s: (s.fill(s.poly((-10, -3), (4, -3), (4, -7), (11, 0), (4, 7), (4, 3), (-10, 3)), Y), s.fill(s.line(1.6, (-10, -7), (-2, -7)), W, flat=True), s.fill(s.line(1.6, (-10, 7), (-2, 7)), W, flat=True)),
    's_slam': lambda s: (s.fill(s.rect(-4, -10, 4, 2, 1.5), 'e8b878'), s.fill(s.star(0, 5, 9, 9, .55), O), s.fill(s.el(0, 5, 3), Y, flat=True)), 's_leap': lambda s: (s.fill(s.ring(0, 6, 9, 2.4) & ~s.rect(-12, 6, 12, 20), Y), s.fill(s.poly((5, 3), (13, 3), (9, 10)), Y)),
    's_fan': lambda s: [s.fill(s.line(2.4, (-7, 8), (-7 + 14 * math.sin(a), 8 - 15 * math.cos(a))), c) for a, c in ((.1, R), (.75, Y), (1.4, B))], 's_rain': lambda s: [(s.fill(s.line(2, (x, y - 7), (x, y)), W), s.fill(s.poly((x - 3, y), (x + 3, y), (x, y + 4)), R)) for x, y in ((-7, 1), (0, 6), (7, -1))],
    'gold': coin, 'mats': lambda s: (s.fill(s.poly((0, -10), (7, -3), (4, 9), (-4, 9), (-7, -3)), M, gloss=True), s.fill(s.poly((0, -10), (3, -2), (0, 9), (-3, -2)), 'd8fff4', edge=False)),
    'heart': lambda s: s.fill(s.heart(0, -1, 9), R, gloss=True), 'bag': lambda s: (s.fill(s.ring(0, -6, 5, 2), 'c86a3a'), s.fill(s.rect(-9, -5, 9, 9, 3), K, gloss=True), s.fill(s.rect(-9, -1, 9, 2), R), s.fill(s.el(0, 1, 2.6), GOLD)), 'pause': lambda s: [s.fill(s.rect(x - 2, -7, x + 2, 7, 1), W) for x in (-4, 4)],
    'lock': lambda s: (s.fill(s.ring(0, -4, 5, 2), STEEL), s.fill(s.rect(-7, -2, 7, 8, 2), GOLD, gloss=True), s.dot(0, 3, INK, 2, 4)), 'up': lambda s: s.fill(s.poly((0, -9), (9, 0), (4, 0), (4, 9), (-4, 9), (-4, 0), (-9, 0)), G),
    'fight': lambda s: [s.fill(s.line(3, (k * -8, 8), (k * 6, -8)), c) for k, c in ((1, W), (-1, R))], 'elite': crown, 'shop': lambda s: (s.fill(s.rect(-8, 0, 8, 9), WAF), [s.fill(s.rect(-10 + i * 4, -8, -6 + i * 4, 0) | s.el(-8 + i * 4, 0, 2), [R, W][i % 2]) for i in range(5)]),
    'chest': lambda s: (s.fill(s.rect(-10, -1, 10, 8, 1.5), K), s.fill(s.rect(-11, -5, 11, 0, 1.5), R, gloss=True), s.fill(s.rect(-1.6, -5, 1.6, 8), Y), s.fill(s.el(-4, -7, 3.4, 2.4), Y), s.fill(s.el(4, -7, 3.4, 2.4), Y)), 'spring': lambda s: s.fill(s.heart(0, -1, 9), 'ff70a8', gloss=True),
    'horde': lambda s: [(s.fill(s.el(x, y, 5), c), s.eyes(x, y, 1.8, 'o', 2, 1, blush=None)) for x, y, c in ((-6, 4, K), (6, 4, M), (0, -5, Y))], 'altar': lambda s: (s.fill(s.el(0, 3, 9, 7), '6a48b8', gloss=True), s.fill(s.el(0, -3, 8, 3), '9cf060'), s.fill(s.el(-3, -8, 2), '9cf060'), s.fill(s.el(4, -9, 1.4), '9cf060')),
    'boss': lambda s: (s.fill(s.el(0, -2, 9, 8), W, gloss=True), s.fill(s.rect(-5, 3, 5, 9, 1.4), W), [s.fill(s.el(k * 3.6, -1, 2.6, 3), INK, flat=True, edge=False) for k in (-1, 1)], [s.dot(x, 8, INK, 1, 3) for x in (-2, 2)], s.fill(s.poly((-6, -8), (-7, -13), (0, -10), (7, -13), (6, -8)), GOLD)),
    'note': lambda s: (s.fill(s.rect(-7, -9, 7, 9, 1.5), 'fff4d8'), [s.fill(s.rect(-9, y - 2, 9, y + 2, 2), 'f0b860', gloss=True) for y in (-8, 8)], s.fill(s.heart(0, -2, 3), R, flat=True), s.dot(0, 4, 'c88848', 8, 1)),
    'hold': lambda s: (s.fill(s.rect(-2, -11, 2, -7), STEEL), s.fill(s.el(0, 1, 9), R, gloss=True), s.fill(s.el(0, 1, 6.6), 'fff8ea', flat=True), s.fill(s.line(1.6, (0, 1), (0, -4)), INK, flat=True, edge=False), s.fill(s.line(1.6, (0, 1), (4, 3)), INK, flat=True, edge=False)),
    'thief': lambda s: (s.fill(s.el(0, 2, 9, 8), 'b07a48', gloss=True), s.fill(s.poly((-5, -9), (5, -9), (3, -4), (-3, -4)), 'b07a48'), s.fill(s.rect(-4, -6, 4, -4, 1), R), s.fill(s.star(0, 2, 5), Y, flat=True)),
    'trap': lambda s: (s.fill(s.el(3, 0, 8), K, gloss=True), s.fill(s.el(3, 0, 3), W, flat=True), [s.fill(s.line(1.6, (-12, y), (-7, y)), W, flat=True) for y in (-5, 0, 5)]),
    'event': lambda s: (s.fill(s.el(0, -2, 11, 8) | s.poly((-6, 3), (-1, 5), (-8, 10)), W), s.fill((s.ring(0, -4, 4, 2) & ~s.rect(-6, -3, -.5, 6)) | s.rect(-1, -2, 1, 0) | s.el(0, 2.6, 1.3), '9a48e0', flat=True, edge=False)),
    'k_rice': lambda s: (s.fill(s.poly((0, -9), (9, 5), (7, 8), (-7, 8), (-9, 5)), W, gloss=True), s.fill(s.rect(-4, 1, 4, 8), '3a4a3a'), s.dot(-3, -1, INK, 1, 2), s.dot(3, -1, INK, 1, 2)),
    'k_hand': lambda s: (s.fill(s.line(3, (-8, 9), (1, 0)), CARA), s.fill(s.el(4, -4, 6, 5, -.7), STEEL, gloss=True)),
    'k_step': lambda s: (boot(s, '58c0f0', W), s.fill(s.poly((-6, -5), (-12, -9), (-11, -5), (-13, -3), (-6, -1)), W)),
    'k_lunch': lambda s: (s.fill(s.rect(-10, -5, 10, 8, 2), R, gloss=True), s.fill(s.rect(-8, -3, 8, 6, 1), 'fff8ea', flat=True), s.fill(s.el(-4, 1.5, 3), 'ffb040'), s.fill(s.el(4, 0, 3), G), s.fill(s.heart(4, 4, 2), K, flat=True), s.fill(s.ring(0, -6, 4, 1.6) & ~s.rect(-9, -5, 9, 3), 'c86a3a')),
    'k_taste': lambda s: (s.fill(s.el(0, 0, 10), W), s.fill(s.el(0, 0, 7), 'ffe0ea', flat=True), s.fill(s.poly((-5, -2), (0, -6), (0, -3.6), (5, -3.6), (5, -1), (0, -1), (0, 1)), '3a9ae0', flat=True, edge=False), s.fill(s.poly((5, 2), (0, 6), (0, 3.6), (-5, 3.6), (-5, 1), (0, 1), (0, -1)), 'f05a80', flat=True, edge=False)),
    'k_rest': lambda s: (s.fill(s.rect(-10, -1, 10, 7, 3), 'c8a0f8', gloss=True), s.fill(s.rect(-8, -8, 8, 1, 3), 'dcc0ff', gloss=True), s.fill(s.heart(0, -3, 3), K, flat=True), [s.fill(s.rect(x - 1.5, 7, x + 1.5, 10), CARA) for x in (-7, 7)]),
    'k_purse': lambda s: (s.fill(s.el(0, 2, 10, 7.6), G, gloss=True), s.fill(s.rect(-8, -6, 8, -3, 1), GOLD), s.fill(s.el(-2, -8, 2), GOLD), s.fill(s.el(2, -8, 2), GOLD), s.fill(s.el(0, 3, 3.4), Y, gloss=True)),
    'k_dough': lambda s: (s.fill(s.el(0, 3, 10, 6), 'f0d0a0', gloss=True), s.fill(s.el(-1, -3, 6, 4), 'f8dcb0', gloss=True), [s.fill(s.el(x, y, 2.2), G, flat=True) for x, y in ((-2, -8), (2, -8), (0, -11))]),
    'k_spring': lambda s: ([s.fill(s.el(0, y, 7, 2.4) & ~s.el(0, y - .6, 4.6, 1), STEEL) for y in (8, 4, 0)], s.fill(s.rect(-9, -8, 9, -3, 2), 'ff7a3c', gloss=True)),
    'power': lambda s: s.fill(s.star(0, 0, 10), Y, gloss=True), 'q': lambda s: s.fill((s.ring(0, -4, 6, 3) & ~s.rect(-12, -3, -.5, 6)) | s.rect(-1.5, 0, 1.5, 4) | s.el(0, 8, 2), 'c8a8b8'), 'relic': pudding}
WEAR = {}
def icons(add):
    for n, f in RELIC.items(): s = I(); f(s); add('r_' + n, s.outline())
    for n, f in GEAR.items(): s = I(); LAST.clear(); f(s); add('i_' + n, s.outline()); WEAR[n] = list(LAST)
    for n, f in HAT.items():
        s = I(26, 26, 13, 15); f(s); add('i_' + n, s.outline()); m = binary_dilation(s.a[..., 3] > 0); b = I(26, 26, 13, 15); b.a[m, :] = (255, 251, 238, 255); add('hat_' + n, b)  # 썼을 때 뒤에 깔리는 밝은 테두리
    for n, f in WPN.items():
        b = 'bow' in n
        s = I(ox=9 if b else 5, oy=12 if b else 19); s.tilt = -.6 if b else -math.pi / 4; f(s); add('i_' + n, s.outline())
        s = I(34, 26, 5, 13); f(s); add('w_' + n, s.outline())
    for n, f in UI.items(): s = I(); f(s); add('u_' + n, s.outline())
