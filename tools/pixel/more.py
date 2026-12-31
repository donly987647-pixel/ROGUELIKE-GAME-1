"""늘어난 유물과 장비의 아이콘. icons.py의 틀을 그대로 쓴다"""
import math
from icons import *
from lib import *

def latte(s): shot_cup(s, 'e8c49c'); s.fill(s.heart(0, -4.4, 2), W, flat=True, edge=False)
def shot_cup(s, c): s.fill(s.ring(8, 2, 3.6, 1.8), M); s.fill(s.poly((-8, -4), (8, -4), (6, 8), (-6, 8)), M, gloss=True); s.fill(s.el(0, -4, 8, 2.8), M); s.fill(s.el(0, -4, 6.4, 1.8), c, flat=True)
def bubble(s): s.fill(s.rect(-9, 4, 4, 9, 1), R); s.fill(s.el(1, -3, 8), 'ff9cc8', gloss=True); s.dot(4, -6, 'ffffff', 2, 1)
def chips(s): [s.fill(s.poly((x - 4, y + 3), (x + 4, y + 3), (x + 1, y - 5)), '6a3a28', gloss=True) for x, y in ((0, -5), (-5, 4), (5, 5))]
def syrup(s): s.fill(s.rect(-5, -3, 5, 9, 2), 'fff0b8', gloss=True); s.fill(s.rect(-2, -8, 2, -3), 'fff0b8'); s.fill(s.rect(-3, -10, 3, -7, 1), '6a4632'); s.fill(s.rect(-5, 0, 5, 5), W); s.fill(s.star(0, 2.5, 2.4), Y, flat=True, edge=False)
def raisin(s): [s.fill(s.el(x, y, 4, 3.2, r), '6a3a78', gloss=True) for x, y, r in ((-5, -4, .4), (4, -5, -.5), (-3, 4, -.3), (6, 4, .5))]
def pair(s): [(s.fill(s.el(x, y + 2.6, 6, 2.6), c), s.fill(s.rect(x - 5.4, y - .8, x + 5.4, y + 1.6), W, edge=False), s.fill(s.el(x, y - 1.6, 6, 3.2), c, gloss=True)) for x, y, c in ((3, -5, M), (-3, 5, K))]
def pretzel(s): s.fill(s.ring(-4.4, -2, 5.4, 2.8) | s.ring(4.4, -2, 5.4, 2.8) | s.line(3, (-7, 2), (4, 8)) | s.line(3, (7, 2), (-4, 8)), 'b86a30', gloss=True); [s.dot(x, y, 'ffffff') for x, y in ((-8, -4), (-3, -6), (4, -7), (8, -2), (0, 6), (-5, 5))]
def yogurt(s): s.fill(s.poly((-7, -4), (7, -4), (5.4, 9), (-5.4, 9)), W, gloss=True); s.fill(s.rect(-6.4, 0, 6.4, 5), B, edge=False); s.fill(s.el(0, -4, 8, 2.6), 'fffaf0'); s.fill(s.el(-2, -6, 2.4), '5a6ae0'); s.fill(s.el(2.4, -6, 2.2), R)
def peach(s): s.fill(s.rect(-7, -5, 7, 9, 1.4), STEEL, gloss=True); s.fill(s.rect(-7, -1, 7, 6), 'ffb080', edge=False); s.fill(s.heart(0, 2, 3), 'ff7a70', flat=True, edge=False); s.fill(s.el(0, -5, 7, 2.6), 'ffc890'); s.fill(s.el(5, -8, 3, 1.6, -.5), G)
def tea(s): s.fill(s.line(1.2, (0, -2), (3, -9), (8, -9)), 'e8dcd0', flat=True); s.fill(s.rect(6, -11, 11, -6), R); s.fill(s.poly((-3, -4), (3, -4), (7, 1), (7, 9), (-7, 9), (-7, 1)), 'f4e4c8', gloss=True); s.fill(s.el(0, 4, 3.6), '9a5028', edge=False)
def popcorn(s): s.fill(s.poly((-7, -1), (7, -1), (5, 10), (-5, 10)), W); [s.fill(s.poly((x, -1), (x + 2.6, -1), (x * .72 + 1.6, 10), (x * .72, 10)), R, edge=False) for x in (-6, -1, 4)]; [s.fill(s.el(x, y, 3.2), 'fff0b0', gloss=True) for x, y in ((-5, -3), (0, -2), (5, -3), (-3, -7), (3, -7))]
def shoe(s): s.fill(s.poly((-8, -7), (-2, -7), (0, 0), (8, 2), (9, 7), (-8, 7)), M, gloss=True); s.fill(s.ring(-5, 9, 2.6, 1.4) | s.ring(1, 9, 2.6, 1.4) | s.ring(7, 9, 2.6, 1.4), Y)
def cocoa(s): shot_cup(s, '6a3a28'); [s.fill(s.rect(x, -8, x + 5, -4, 1), W) for x in (-5, 1)]
def kettle(s): s.fill(s.ring(0, -5, 6, 1.8), CARA); s.fill(s.poly((6, 0), (12, -5), (11, 0), (7, 5)), B); s.fill(s.el(0, 3, 8, 6.4), B, gloss=True); s.fill(s.rect(-4, -4, 4, -2, 1), STEEL); s.dot(11, -8, 'ffffff', 2, 2)
def bite(s): s.fill(s.el(0, 0, 9.4) & ~(s.el(8, -7, 4.4) | s.el(10, 0, 3.6)), 'dc9c56', gloss=True); [s.fill(s.el(x, y, 1.6), C, flat=True, edge=False) for x, y in ((-4, -3), (0, 4), (-5, 4), (2, -1))]
def bung(s): s.fill(s.poly((4, 0), (11, -6), (11, 6)), 'd88838'); s.fill(s.el(-1, 0, 8.6, 6), 'e8a050', gloss=True); s.eyes(-3, -1, 2.6, '!', blush=None); s.mouth(-3, 3, 'n'); [s.fill(s.line(1.4, (x, -10), (x + 1, -7)), R, flat=True) for x in (-6, -2, 2)]
def piggy(s): s.fill(s.el(0, 1, 9, 7), 'ff9cc0', gloss=True); [s.fill(s.rect(x, 6, x + 3, 10), 'ff80a8') for x in (-6, 3)]; s.fill(s.el(6, 2, 3, 2.4), 'ff80a8'); s.eyes(3, -1, 2.4, 'o', 2, 2, blush=None); s.fill(s.el(-2, -8, 3.4), GOLD, gloss=True)
def bomb(s): s.fill(s.line(1.8, (3, -6), (6, -10)), W); s.fill(s.el(0, 2, 8), P, gloss=True); s.fill(s.star(7, -10, 3.6), Y, flat=True); s.eyes(0, 1, 2.8, '!', blush=None)
def bee(s): [s.fill(s.el(x, -6, 4, 5, r), 'd8f4ff') for x, r in ((-3, -.4), (4, .4))]; m = s.fill(s.el(0, 2, 8.6, 6.4), 'ffcc30', gloss=True); [s.tone(s.rect(x, -5, x + 2.4, 9) & m, '4a2a20', .95) for x in (-6, -1)]; s.eyes(5, 1, 1.6, 'o', 2, 2, blush=None)
def tower(s): [s.fill(s.rect(-w, y - 5, w, y, 1.4), c, gloss=i == 0) for i, (w, y, c) in enumerate(((9, 9, K), (7, 4, 'fff0d8'), (5, -1, M), (3, -6, Y)))]; s.fill(s.el(0, -11, 1.8), R)
def butterfly(s): [s.fill(s.el(k * 5, -3, 4.6, 5.4, k * .5), B, gloss=True) for k in (-1, 1)]; [s.fill(s.el(k * 4, 5, 3.4, 3.6), K, gloss=True) for k in (-1, 1)]; s.fill(s.line(2.4, (0, -6), (0, 7)), '6a4632')
def popsicle(s): [s.fill(s.rect(x - 1, 5, x + 1, 10), WAF) for x in (-4, 4)]; s.fill(s.rect(-8, -10, 8, 6, 3), '8a5038', gloss=True); s.fill(s.rect(-1, -10, 1, 6), '5a2c22', flat=True, edge=False)
def dryice(s): s.fill(s.poly((-7, -3), (0, -7), (7, -3), (7, 5), (0, 9), (-7, 5)), 'c8f0ff', gloss=True); [s.fill(s.el(x, y, r), 'ffffff', deep=2) for x, y, r in ((-7, 6, 3.4), (0, 8, 3.6), (7, 6, 3.2), (-2, -9, 2.4))]
def spatula(s): s.fill(s.line(2.6, (-8, 9), (1, -1)), 'a05a30'); s.fill(s.poly((-1, -2), (3, -10), (10, -6), (5, 3)), K, gloss=True); s.fill(s.star(-6, -5, 4), Y, flat=True)
def spoon(s): s.fill(s.line(3, (-8, 9), (2, -2)), GOLD); s.fill(s.el(5, -5, 6, 4.6, -.8), GOLD, gloss=True); s.fill(s.el(5, -5.6, 3.6, 2.6, -.8), K, edge=False)
def wasabi(s): s.fill(s.el(0, 4, 9, 5), W); s.fill(s.el(0, 0, 7, 5), '98d850', gloss=True); s.fill(s.poly((-3, -3), (0, -11), (4, -3)), '7cc040'); s.eyes(0, 1, 2.4, '!', blush=None)
def ticket(s): s.tilt = -.25; s.fill(s.rect(-10, -5.5, 10, 5.5, 1) & ~s.el(-10, 0, 2) & ~s.el(10, 0, 2), GOLD, gloss=True); s.fill(s.star(0, 0, 4), R, flat=True); s.tilt = 0
def parfait(s): s.fill(s.poly((-6, -4), (6, -4), (2, 7), (-2, 7)), 'c8f0ff'); s.fill(s.poly((-5, -2), (5, -2), (3.6, 2), (-3.6, 2)), K, edge=False); s.fill(s.rect(-5, 7, 5, 9, 1), 'c8f0ff'); s.fill(s.el(0, -5, 6, 4), W, gloss=True); s.fill(s.ring(0, -6, 3.4, 1.2), P, flat=True); s.fill(s.el(4, -9, 2.2), R)
def galaxy(s): s.fill(s.poly((-7, 0), (-12, -5), (-12, 5)), P); s.fill(s.poly((7, 0), (12, -5), (12, 5)), P); s.fill(s.el(0, 0, 8), '3a2a80', gloss=True); s.fill(s.el(0, 0, 7, 2, -.5), K, flat=True, edge=False); [s.dot(x, y, 'ffffff') for x, y in ((-3, -4), (3, 3), (4, -2), (-4, 3))]; s.fill(s.star(0, -1, 2.6), Y, flat=True, edge=False)
def bigheart(s): s.fill(s.heart(0, 0, 10), 'ff4a80', gloss=True); s.eyes(0, -1, 3.4, '^', blush='ffb0c8'); s.mouth(0, 2, 'u')
RELIC2 = dict(latte=latte, bubble=bubble, chips=chips, syrup=syrup, raisin=raisin, pair=pair, pretzel=pretzel, yogurt=yogurt, peach=peach, tea=tea, popcorn=popcorn, shoe=shoe, cocoa=cocoa, kettle=kettle, bite=bite, bung=bung, piggy=piggy, bomb=bomb,
              bee=bee, tower=tower, butterfly=butterfly, popsicle=popsicle, dryice=dryice, spatula=spatula, spoon=spoon, wasabi=wasabi, ticket=ticket, parfait=parfait, galaxy=galaxy, bigheart=bigheart)

RAIN = ['ff6a8a', 'ffb040', 'ffe460', '6ad880', '58b8ff', 'b070ff']
def bands(s, m, k=3.4, x0=-12):  # 무지갯빛: 태초
    for i in range(14): s.tone(s.poly((x0 + i * k, 14), (x0 + i * k + k + .4, 14), (x0 + i * k + k + 8, -14), (x0 + i * k + 8, -14)) & m, RAIN[i % 6], .62)
def stars(s, *p): [s.fill(s.star(x, y, r), 'fff8c0', flat=True) for x, y, r in p]
WPN2 = {
    'sword0b': lambda s: sword(s, 'f0d0a0', '8a5030', 20, 2.8, 'round'), 'sword0c': lambda s: sword(s, 'e8e0d8', M, 19, 2.2),
    'sword1b': lambda s: sword(s, M, C, deco=stripes(W)), 'sword1c': lambda s: sword(s, 'ffb0d0', Y, 21, 2.2),
    'sword2b': lambda s: sword(s, 'ffd860', R, 21, 3, deco=stripes('fff4c0')), 'sword2c': lambda s: sword(s, 'c0a0ff', B, 22, 2.4),
    'great0b': lambda s: sword(s, 'e8d8c0', G, 25, 4.4, 'round', stripes('c0a078', 6)), 'great0c': lambda s: (s.fill(s.line(3, (-2, 0), (22, 0)), 'b87840'), s.fill(s.el(22, 0, 6, 5), 'c88848', gloss=True)),
    'great1b': lambda s: sword(s, R, W, 26, 4.6, 'round', stripes('ffc0d0', 5)), 'great1c': lambda s: sword(s, 'fff0d0', O, 26, 4.8, 'round', drip(K)),
    'great2b': lambda s: sword(s, '9ce8ff', P, 27, 5), 'great2c': lambda s: (s.fill(s.line(3, (-2, 0), (18, 0)), 'a05a30'), s.fill(s.rect(14, -8, 26, 8, 2), WAF, gloss=True), grid('a8641c')(s, s.rect(14, -8, 26, 8, 2))),
    'bow0b': lambda s: bow(s, 'e0a858', 'fff0d0'), 'bow0c': lambda s: bow(s, '9a6a48', G), 'bow1b': lambda s: bow(s, M, C), 'bow1c': lambda s: bow(s, 'ffc040', W), 'bow2b': lambda s: bow(s, 'f04868', 'ffe890'), 'bow2c': lambda s: bow(s, '58b8ff', 'fff0a0'),
    'mintsaber': lambda s: (sword(s, M, C, 23, 2, deco=grid('6a3a28')), s.fill(s.poly((6, 3), (20, 4), (23, 7), (8, 7)), '6a3a28')), 'wafflehammer': lambda s: (s.fill(s.line(3, (-2, 0), (18, 0)), R), grid('a05a1c')(s, s.fill(s.rect(12, -9, 26, 9, 3), 'f0b858', gloss=True)), s.fill(s.rect(17, -10.4, 21, -6, 1), 'fff0a0')),
    'jellobow': lambda s: (bow(s, '70e070', 'd0ffc0'), s.fill(s.el(4, 0, 4), '70e070', gloss=True), s.eyes(4, 0, 1.6, 'o', 2, 2, blush=None)), 'icebow': lambda s: bow(s, '90dcff', W, 1),
    'lavasword': lambda s: (sword(s, '5a2c22', O, 24, 3.6), s.fill(s.line(1.6, (6, 1), (11, -1), (16, 1), (21, 0)), 'ff8030', flat=True, edge=False)), 'nightbow': lambda s: (bow(s, '3a3088', Y, 1), s.fill(s.star(6, 0, 4), Y)),
    'o_sword': lambda s: (sword(s, 'ffffff', GOLD, 25, 3.4, deco=lambda s, m: bands(s, m, 3.4, 0)), s.fill(s.star(3.5, 0, 6, 4, .4), 'ffe060'), stars(s, (18, -6, 2.4))), 'o_great': lambda s: (s.fill(s.line(3, (-2, 0), (28, 0)), GOLD), bands(s, s.fill(s.rect(6, -6, 25, 6, 3), 'ffffff', gloss=True), 3.4, -4), stars(s, (11, 0, 2.6), (20, 0, 2.6))),
    'o_bow': lambda s: (bow(s, 'ffffff', W, 1), bands(s, s.line(3.4, (-3, -11), (2, -8), (5, -3), (5, 3), (2, 8), (-3, 11)), 3), s.fill(s.star(5, 0, 5), 'ffe060'))}
def e(f): return lambda: f
def deco(k, c=W):
    return {'dot': lambda s: [s.fill(s.el(x, y, 1.3), c, flat=True, edge=False) for x, y in ((-3, -3), (2, -1), (-2, 2), (3, 3))], 'star': lambda s: s.fill(s.star(0, -1, 4), c, flat=True), 'heart': lambda s: s.fill(s.heart(0, -2, 3.2), c, flat=True), 'line': lambda s: [s.fill(s.rect(-5, y, 5, y + 1.4), c, flat=True, edge=False) for y in (-4, 0)],
            'bee': lambda s: [s.fill(s.rect(-6, y, 6, y + 2), '4a2a20', flat=True, edge=False) for y in (-5, 0)], 'zig': lambda s: s.fill(s.poly((1, -7), (-3, 0), (0, 0), (-2, 5), (3, -2), (0, -2)), c, flat=True)}[k]
def G_(f, a, b, d=None, c=W): return lambda s: f(s, a, b, (lambda: deco(d, c)(s)) if d else None)
GEAR2 = {
    'armor0b': G_(mail, 'e8d0a8', G), 'armor0c': G_(mail, 'e0d8e8', B, 'line', 'b8a8c8'), 'armor1b': G_(mail, M, W, 'dot'), 'armor1c': G_(mail, 'ffd870', O), 'armor2b': G_(mail, 'b07ae8', W, 'star', Y), 'armor2c': G_(mail, '58b8ff', W, 'heart'),
    'glove0b': G_(mitt, 'e0c090', 'a06038'), 'glove0c': G_(mitt, 'd8e0e8', B), 'glove1b': G_(mitt, M, C), 'glove1c': G_(mitt, 'ffd050', R, 'dot'), 'glove2b': G_(mitt, 'b888f8', W, 'star', Y), 'glove2c': G_(mitt, 'ff90b8', R, 'heart'),
    'boot0b': G_(boot, 'c89868', '7a4a30'), 'boot0c': G_(boot, 'd8dce8', B), 'boot1b': G_(boot, 'ffb050', W), 'boot1c': G_(boot, 'ff80a8', 'fff0c0', 'dot'), 'boot2b': G_(boot, '8a68e0', Y), 'boot2c': G_(boot, '58b8ff', W, 'heart'),
    'ring0b': lambda s: ring(s, 'c89868', G), 'ring0c': lambda s: ring(s, STEEL, 'fff0c0', 'sq'), 'ring1b': lambda s: ring(s, 'ffb060', M), 'ring1c': lambda s: ring(s, STEEL, Y, 'star'), 'ring2b': lambda s: ring(s, P, K, 'heart'), 'ring2c': lambda s: ring(s, GOLD, B, 'sq'),
    'neck0b': lambda s: neck(s, 'c89868', R), 'neck0c': lambda s: neck(s, STEEL, 'fff0c0', 'heart'), 'neck1b': lambda s: neck(s, STEEL, M, 'o'), 'neck1c': lambda s: neck(s, 'ffb060', 'ffd860', 'swirl'), 'neck2b': lambda s: neck(s, GOLD, P, 'heart'), 'neck2c': lambda s: neck(s, K, 'ffe060', 'snow'),
    'popglove': lambda s: (mitt(s, 'fff0b0', R), [s.fill(s.el(x, y, 2.6), 'fffbe0') for x, y in ((-5, -8), (0, -10), (4, -7))]), 'jellyboots': G_(boot, '70e890', 'c8ffb0', 'dot', 'e8ffe0'), 'cocoaring': lambda s: (ring(s, C, 'fff0e0', 'sq'), s.fill(s.el(0, -8, 3, 1.4), '6a3a28', flat=True)), 'candyvest': lambda s: (s.fill(s.poly((-7, -7), (7, -7), (11, 9), (-11, 9)), R), mail(s, P, Y, lambda: deco('star', Y)(s))),
    'cottonneck': lambda s: (neck(s, W, 'ffc0e0'), s.fill(s.el(-4, 5, 4) | s.el(4, 5, 4) | s.el(0, 3, 4.6), 'ffc0e0', gloss=True)), 'prismring': lambda s: (ring(s, W, W), bands(s, s.el(0, -5, 4.4))), 'sodaboot': G_(boot, '40c0e8', 'fff0a0', 'zig', 'ffffff'), 'meltarmor': lambda s: (mail(s, 'ffd070', C), s.fill(s.rect(-6, -8, 6, -2) | s.el(-4, -1, 1.8, 4) | s.el(0, -1, 1.8, 5) | s.el(4, -2, 1.8, 3), '7a4030', gloss=True)),
    'giantglove': lambda s: (mitt(s, 'fffaf4', K), s.eyes(-1, -3, 2.4, '^')), 'coupon': lambda s: (neck(s, G, G), s.fill(s.rect(-6, 0, 6, 9, 1), 'fff0d0'), s.fill(s.line(1.4, (-3, 7), (3, 2)), R, flat=True), s.dot(-3, 3, R, 2, 2), s.dot(3, 6, R, 2, 2)), 'vipboot': G_(boot, '4a3058', GOLD, 'star', Y), 'voidneck': lambda s: (neck(s, P, '2a1040'), s.fill(s.ring(0, 4, 6, 1.8), K)),
    'honey_armor': G_(mail, 'ffcc30', '4a2a20', 'bee'), 'honey_glove': G_(mitt, 'ffcc30', '4a2a20'), 'honey_boot': G_(boot, 'ffcc30', '4a2a20', 'bee'), 'star_armor': G_(mail, '4a50c0', 'c0b0ff', 'star', Y), 'star_glove': G_(mitt, '4a50c0', Y, 'star', Y), 'star_boot': G_(boot, '4a50c0', Y, 'star', Y),
    'o_armor': lambda s: (mail(s, 'ffffff', GOLD), bands(s, s.poly((-6, -8), (-2.6, -8), (0, -5), (2.6, -8), (6, -8), (7, 0), (6, 9), (-6, 9), (-7, 0))), stars(s, (0, -1, 4.4))), 'o_glove': lambda s: (mitt(s, 'ffffff', GOLD), bands(s, s.rect(-7, -9, 5, 3, 5)), stars(s, (-1, -3, 4))), 'o_boot': lambda s: (boot(s, 'ffffff', GOLD), bands(s, s.rect(-6, -6, 2, 6, 2) | s.rect(-6, 0, 9, 6, 3)), stars(s, (5, 2, 3)), s.fill(s.poly((-6, -3), (-12, -9), (-6, -8)), 'ffffff')),
    'o_ring': lambda s: (s.fill(s.ring(0, 3, 7, 2.6), 'ffffff'), bands(s, s.ring(0, 3, 7, 2.6)), s.fill(s.star(0, -5, 7), 'ffe060', gloss=True)), 'o_neck': lambda s: (neck(s, GOLD, 'ffffff', 'heart'), bands(s, s.heart(0, 3, 5.4)), stars(s, (0, 3, 2.4)))}
def beanie(s, c, c2): cap(s, c, c2); s.fill(s.el(0, -5, 2.6), c2)
def beret(s, c, c2): s.fill(s.el(1, 0, 11, 5), c, gloss=True); s.fill(s.rect(-8, 3, 8, 6, 1), c2); s.fill(s.line(1.6, (1, -4), (2, -8)), c2)
def brim(s, c, c2): s.fill(s.el(0, 4, 12.5, 3), c); s.fill(s.el(0, 1, 7.6, 7) & ~s.rect(-12, 4, 12, 20), c, gloss=True); s.fill(s.rect(-7.6, 1.4, 7.6, 3.6), c2, edge=False)
HAT2 = {'helm0b': lambda s: beanie(s, 'e8d0a8', G), 'helm0c': lambda s: beret(s, 'c89868', '7a4a30'), 'helm1b': lambda s: beret(s, R, W), 'helm1c': lambda s: beanie(s, M, W), 'helm2b': lambda s: (brim(s, P, Y), s.fill(s.star(5, 1, 3.4), Y, flat=True)), 'helm2c': lambda s: (brim(s, 'fff0d0', R), s.fill(s.heart(5, 1, 3), R, flat=True)),
        'popcornhat': lambda s: (s.fill(s.poly((-9, -4), (9, -4), (8, 6), (-8, 6)), W), [s.fill(s.rect(x, -4, x + 2.4, 6), R, edge=False) for x in (-7, -1, 5)], [s.fill(s.el(x, y, 3.4), 'fff0b0', gloss=True) for x, y in ((-6, -6), (0, -5), (6, -6), (-3, -9), (3, -9))]), 'sugarcrown': lambda s: (s.fill(s.poly((-9, 6), (-11, -5), (-4, 0), (0, -9), (4, 0), (11, -5), (9, 6)), 'd8f0ff', gloss=True), s.fill(s.el(0, 2, 2.6), K)),
        'cakehelm': lambda s: (s.fill(s.rect(-10, -3, 10, 6, 2), 'fff0d8'), s.fill(s.rect(-10, -6, 10, -1, 2) | s.el(-6, -1, 2.4, 3) | s.el(1, -1, 2.4, 3.6) | s.el(7, -1, 2.2, 2.6), K, gloss=True), s.fill(s.el(0, -9, 3), R, gloss=True)), 'clonehelm': lambda s: (cap(s, 'e0f4ff', P), s.fill(s.el(-4, 0, 3.4), W, gloss=True), s.fill(s.el(4, 0, 3.4), K, gloss=True)),
        'honey_helm': lambda s: (cap(s, 'ffcc30', '4a2a20'), [s.fill(s.line(1.4, (k * 3, -3), (k * 6, -10)), '4a2a20') for k in (-1, 1)], [s.fill(s.el(k * 6, -10, 2), 'ffcc30') for k in (-1, 1)]), 'star_helm': lambda s: (s.fill(s.poly((-8, 5), (8, 5), (2, -11)), '4a50c0', gloss=True), s.fill(s.el(0, 5, 11, 2.4), '6a70e0'), s.fill(s.star(0, 0, 3.6), Y, flat=True)),
        'o_helm': lambda s: (s.fill(s.poly((-9, 6), (-12, -7), (-5, -1), (0, -12), (5, -1), (12, -7), (9, 6)), 'ffffff', gloss=True), bands(s, s.poly((-9, 6), (-12, -7), (-5, -1), (0, -12), (5, -1), (12, -7), (9, 6))), s.fill(s.rect(-9, 3, 9, 6.4, 1), GOLD), s.fill(s.star(0, -1, 4), 'fff8c0'))}
RELIC.update(RELIC2); WPN.update(WPN2); GEAR.update(GEAR2); HAT.update(HAT2)
