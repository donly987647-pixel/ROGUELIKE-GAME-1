"""정예 열둘이 저마다 넷씩 지닌 장비의 그림 (고대, 유적, 서사, 전설)"""
import math
from lib import *
from more import *
import icons, third, sixth
from third import stick, swirl, petals, wings, flake
from icons import sword, bow, mail, mitt, boot, ring, neck, cap, stripes, grid
from fourteenth import cape, belt, CAPES, BELTS, dots, heart, star, pts, rows, both
from fifteenth import bolt, flame, crescent, gem, eye, leaf, ham, band, d_, STAR, SKY, BONE
CREAM, PUD, CAR, SUG, HONEY, ICE, LAVA = 'fff4dc', 'ffc850', '8a4428', 'ffe8c8', 'ffb830', 'a8e4ff', 'ff8a30'
def drip_(s, c, y=-2, w=9): s.fill(s.rect(-w, y - 4, w, y, 1.6) | s.el(-w * .6, y, 2, 3.6) | s.el(w * .1, y, 2, 5) | s.el(w * .7, y, 2, 3), c, edge=False)  # 흘러내린 시럽
def antler(s, k, x, y, c, z=1): s.fill(s.line(2, (x, y), (x + k * 5 * z, y - 6 * z), (x + k * 4 * z, y - 11 * z)) | s.line(1.7, (x + k * 5 * z, y - 6 * z), (x + k * 10 * z, y - 9 * z)) | s.line(1.5, (x + k * 3 * z, y - 3.6 * z), (x + k * 8 * z, y - 3 * z)), c, gloss=True)
def feather(s, x, y, l, a, c, c2): dx, dy = math.cos(a), math.sin(a); s.fill(s.el(x + dx * l / 2, y + dy * l / 2, l / 2, l * .2, a), c, gloss=True); s.tone(s.line(.9, (x, y), (x + dx * l * .9, y + dy * l * .9)), c2, .9)
def face(s, y, c='2a1030', w=3): [s.dot(k * w - 1, y, c, 2, 2) for k in (-1, 1)]

icons.WPN.update({
    'hb_great': lambda s: (s.fill(s.line(3, (-3, 0), (12, 0)), 'b87840'), [s.fill(s.el(15 + i * 3, 0, 1.9, 8 - abs(i - 1.5) * 1.6), HONEY if i % 2 else 'ffd868', gloss=True) for i in range(4)], s.fill(s.el(22, 8, 1.8, 3), HONEY, flat=True)),
    'tk_sword': lambda s: (s.fill(s.rect(-3, -2, 4, 2, 1), CAR), s.fill(s.el(4, 0, 3.6, 5), PUD, gloss=True), s.fill(s.line(3.6, (7, 0), (13, -3), (18, 2), (23, -1)), 'ff7898', gloss=True), s.fill(s.el(25, -1, 3.8), 'ff90b0', gloss=True)),
    'sr_bow': lambda s: (s.fill(s.line(3, (-7, 0), (1, 0)), 'a86438'), s.fill(s.line(3, (1, 0), (6, -8)) | s.line(3, (1, 0), (6, 8)), 'c8803c', gloss=True), s.fill(s.line(1.3, (6, -8), (0, -1)) | s.line(1.3, (6, 8), (0, 1)), 'f04858', flat=True), s.fill(s.el(3, 0, 4.6), 'ffffff', gloss=True), flake(s, 3, ICE)),
    'bl_wand': lambda s: (stick(s, '8a98b4', 11, 'ffffff'), s.fill(s.poly((11, -3), (26, -8), (26, 8), (11, 3)), 'd8f4ff', gloss=True), [s.fill(s.line(1.5, (x, -2 - (x - 13) * .3), (x + 2, 2 + (x - 13) * .3)), c, flat=True, edge=False) for x, c in ((13, '58b0f0'), (17, 'ff90b0'), (21, '58b0f0'))]),
    'mo_great': lambda s: (s.fill(s.line(3, (-4, 0), (22, 0)), '8a5a3c'), s.fill(s.poly((12, -2), (9, -12), (18, -11), (26, -7), (22, -1)), ICE, gloss=True), s.fill(s.poly((13, 2), (12, 9), (19, 7), (21, 1)), 'd8f6ff', gloss=True), s.fill(s.rect(13, -2.4, 20, 2.4, 1), '5a78a8')),
    'ck_bow': lambda s: (bow(s, 'e0943c', 'fff0d4', 1), s.fill(s.el(-3, -11, 2.6), 'e84838', gloss=True), s.fill(s.el(-3, 11, 2.6), 'e84838', gloss=True), s.fill(s.el(5, 0, 2.4), STAR, gloss=True)),
    'ck_sword': lambda s: (sword(s, 'e08a34', 'c83830', 24, 4, 'point', stripes('fff0d4', 4)), flame(s, 24, 1, 3.4), s.fill(s.poly((2, -4), (-3, -9), (4, -7)), 'c83830'), s.fill(s.poly((2, 4), (-3, 9), (4, 7)), 'c83830')),
    'ov_wand': lambda s: (stick(s, '5a3c44', 13, LAVA), s.fill(s.rect(11, -6, 23, 6, 3), 'a84a38', gloss=True), s.fill(s.rect(13.6, -3.4, 20.6, 3.4, 2), '2a1420', flat=True), flame(s, 17, 1, 2.6)),
    'sg_wand': lambda s: (stick(s, '3c3490', 12, STAR), s.fill(s.ring(18, 0, 7.4, 1.5), STAR), [s.fill(s.star(18 + 7 * math.cos(a), 7 * math.sin(a), 2.6, 4, .4), 'ffffff', flat=True) for a in (0, 2.1, 4.2)], s.fill(s.star(18, 0, 4.4), 'c89cff', gloss=True)),
    'dr_great': lambda s: (s.fill(s.line(3.2, (-4, 0), (14, 0)), 'b06a3c'), s.fill(s.rect(12, -8, 26, 8, 3), 'e04858', gloss=True), s.fill(s.rect(12, -8, 15, 8, 1), CREAM), s.fill(s.rect(23, -8, 26, 8, 1), CREAM), bolt(s, 19, 0, .9)),
    'gr_bow': lambda s: (bow(s, 'b8a0f0', 'fff4fa'), [feather(s, x, k * y, 8, k * a, 'ffc0e0', 'ffffff') for k in (-1, 1) for x, y, a in ((2, 8, .5), (5, 3, .2))], s.fill(s.el(5, 0, 2.6), STAR, gloss=True)),
})
third.DUAL.update({
    'aq_dual': lambda s: (s.fill(s.line(2.6, (-3, 0), (4, 0)), '7a3040'), s.fill(s.ring(11, 1, 7, 3) & (s.y < 2), 'c8603c', gloss=True), s.fill(s.poly((16, 0), (20, 5), (14, 3)), BONE), s.fill(s.el(4, 0, 2.6), STAR, gloss=True)),
    'sc_dual': lambda s: (s.fill(s.line(2.6, (-3, 0), (3, 0)), '5a2c28'), [s.fill(s.el(4 + i * 3.4, -i * .8, 2.7), 'd87830', gloss=True) for i in range(4)], s.fill(s.poly((15, -5), (20, 2), (14, 0)), 'ff5a48', gloss=True)),
    'dr_dual': lambda s: (s.fill(s.line(2.6, (-3, 0), (14, 0)), 'd89850', gloss=True), s.fill(s.el(16, 0, 3.6), CREAM, gloss=True), s.fill(s.rect(1, -2, 4, 2), 'e04858', flat=True)),
})
icons.HAT.update({
    'aq_helm': lambda s: (band(s, STAR, 'd89020', 1), [s.fill(s.poly((x - 2.6, 1), (x, -5), (x + 2.6, 1)), STAR) for x in (-6, 0, 6)], [(s.fill(s.line(1.6, (k * 4, -1), (k * 7, -8), (k * 11, -9)), '8a3c5c', flat=True), s.fill(s.el(k * 11, -9, 2), 'e04868', gloss=True)) for k in (-1, 1)]),
    'hb_helm': lambda s: (s.fill(s.rect(-8, -6, 8, 6, 3.4), HONEY, gloss=True), s.fill(s.rect(-6.6, -10, 6.6, -5, 1.4), 'c87830'), drip_(s, 'ffe890', -2, 7), s.fill(s.rect(-9, 3, 9, 6, 1), '8a5028'), [s.fill(s.el(k * 9, -7, 2.8), '8a5638', gloss=True) for k in (-1, 1)]),
    'tk_helm': lambda s: (s.fill(s.poly((-7, 5), (-5, -5), (5, -5), (7, 5)), PUD, gloss=True), drip_(s, CAR, -3, 5.4), s.fill(s.rect(-10, 3, 10, 6.4, 1.4), STAR), [s.fill(s.poly((x - 2, 3.4), (x, -2), (x + 2, 3.4)), STAR) for x in (-8, 8)], s.fill(s.el(0, -9, 2.6), 'f04868', gloss=True)),
    'sr_helm': lambda s: (cap(s, 'e8a860', 'a86438'), [s.tone(s.line(1, (x, -4), (x + 3, 2)) & (s.a[..., 3] > 0), 'a86438', .7) for x in (-7, -3, 1, 5)], s.fill(s.el(0, -4, 8, 3.2) & (s.y < -3), 'ffffff', edge=False), s.fill(s.line(2, (0, -5), (1, -10)), '8a5030')),
    'mo_helm': lambda s: (cap(s, '8a98b8', ICE), [antler(s, k, k * 6, -1, ICE) for k in (-1, 1)], s.fill(s.rect(-1, -5, 1, 4), 'ffffff', flat=True, edge=False)),
    'sg_helm': lambda s: (s.fill(s.el(0, 4, 12, 3.4), '34307c', gloss=True), s.fill(s.poly((-7, 3), (-3, -5), (4, -12), (4, -5), (7, 3)), '34307c', gloss=True), s.fill(s.rect(-7, 0, 7, 3), 'b070e8', flat=True, edge=False), s.fill(s.star(0, 1, 3.4), STAR, flat=True), s.fill(s.star(4, -12, 2.6, 4, .4), 'ffffff', flat=True), dots(s, STAR, .8, (-1, -4), (2, -7))),
})
icons.GEAR.update({
    'aq_armor': lambda s: (mail(s, 'fffaf0', 'a04858'), [s.fill(s.rect(x - 2.4, y - 2.2, x + 2.4, y + 2.2, .6), c, flat=True) for x, y, c in ((-2.6, -1, 'e8dce8'), (2.6, -1, 'ffffff'), (0, 3.4, 'f4e8f0'))], s.fill(s.el(0, -5, 1.8), 'f04868', gloss=True)),
    'bl_armor': lambda s: (mail(s, 'b0bccc', '58b0f0'), s.fill(s.el(0, 0, 4.4), 'd8f4ff', gloss=True), [s.fill(s.poly((0, 0), (4 * math.cos(a), 4 * math.sin(a)), (3 * math.cos(a + .9), 3 * math.sin(a + .9))), '5a6888', flat=True, edge=False) for a in (0, 2.1, 4.2)]),
    'mo_armor': lambda s: (mail(s, '8a98b4', 'ffffff'), s.fill(s.el(-5, -6, 4, 3) | s.el(5, -6, 4, 3) | s.el(0, -5, 5, 3.4), 'ffffff', gloss=True), s.fill(s.rect(-3, 2, 3, 5, 1), 'e84860', gloss=True)),
    'ov_armor': lambda s: (mail(s, 'b4583c', '8c7c94'), [s.fill(s.rect(-6, y, 6, y + .9), '6a2c28', flat=True, edge=False) for y in (-3, 1)], [s.fill(s.rect(x, y, x + .9, y + 3), '6a2c28', flat=True, edge=False) for x, y in ((-3, -6), (3, -2), (-1, 1))], flame(s, 0, 6, 2)),
    'gr_armor': lambda s: (mail(s, 'fff4fa', 'ffb0d8'), [feather(s, 0, 7 - i * 3.6, 6.4, math.pi + .5 if k < 0 else -.5, 'b8c0ff', 'ffffff') for i in range(3) for k in (-1, 1)], s.fill(s.el(0, -5, 2), STAR, gloss=True)),
    'hb_glove': lambda s: (mitt(s, '9a6440', HONEY), [s.fill(s.el(x, y, r), 'ffd8b0', flat=True) for x, y, r in ((-1, 0, 2.6), (-5, -5, 1.3), (-1, -7, 1.3), (3, -5, 1.3))], s.fill(s.el(3, 4, 1.8, 3.4), HONEY, flat=True, edge=False)),
    'bl_glove': lambda s: (mitt(s, 'e8f8ff', '6888b8'), s.fill(s.line(1.8, (-5, 0), (1, -4), (4, -1)), '8a98b4', flat=True), s.fill(s.el(-5, 0, 2), 'f04868', gloss=True)),
    'ov_glove': lambda s: (mitt(s, 'e85838', '544a68'), s.fill(s.poly((-5, -9), (-8, -14), (-2, -10)) | s.poly((2, -9), (5, -14), (5, -8)), '8c7c94', gloss=True), flame(s, -1, 0, 2.8, 'ffb040')),
    'dr_glove': lambda s: (mitt(s, 'c88c58', 'e04858'), bolt(s, -1, -3, .8), [s.fill(s.el(x, 5.4, 1), STAR, flat=True) for x in (-5, -1, 3)]),
    'tk_boot': lambda s: (boot(s, 'f8c850', CAR), [s.fill(s.el(x, 7, 2.2, 1.7), 'f8c850', gloss=True) for x in (3, 7, 11)], s.fill(s.el(-2, -3, 1.7), 'ff90a8', flat=True)),
    'sr_boot': lambda s: (boot(s, 'f4fbff', 'a86438'), s.fill(s.el(5, 7, 5), 'ffffff', gloss=True), flake(s, 5, ICE), s.fill(s.el(-2, -9, 5, 2), 'e8a860', gloss=True)),
    'ck_boot': lambda s: (boot(s, 'd88c3c', 'c83830'), [s.fill(s.poly((x, y), (x - 3, y - 3), (x + 2, y - 2)), 'fff0d4', flat=True) for x, y in ((-5, 0), (-5, 4), (-4, -4))], [s.dot(x, y, 'ffffff', 1, 1) for x, y in ((-1, 2), (3, 3), (6, 2), (-2, -2))]),
    'gr_boot': lambda s: (boot(s, 'ffc83c', 'ffb0d8'), [s.fill(s.poly((x, 5), (x + 4, 10), (x - 1, 9)), '6a4a8a') for x in (1, 5, 9)], feather(s, -4, -6, 8, math.pi + .7, 'b8c0ff', 'ffffff')),
    'tk_ring': lambda s: (s.fill(s.ring(0, 3, 7, 2.6), CAR), s.fill(s.poly((-5, -2), (-3.6, -9), (3.6, -9), (5, -2)), PUD, gloss=True), s.fill(s.rect(-3.6, -10, 3.6, -7, 1.2), CAR), s.fill(s.el(0, -11.6, 1.8), 'f04868', gloss=True)),
    'ov_ring': lambda s: (s.fill(s.ring(0, 3, 7, 2.6), '6a5a78'), s.fill(s.el(0, -5, 5), '3a2030', gloss=True), flame(s, 0, -4, 2.8)),
    'sc_ring': lambda s: (s.fill(s.ring(0, 3, 7, 2.6), 'c8642c'), [s.fill(s.line(2.4, (k * 2, -4), (k * 6, -7), (k * 2.4, -11)), PUD, gloss=True) for k in (-1, 1)], s.fill(s.el(0, -4, 2.4), 'ff5240', gloss=True)),
    'sg_ring': lambda s: (s.fill(s.ring(0, 3, 7, 2.6), 'b49af0'), s.fill(s.el(0, -5, 5.4), '2a2468', gloss=True), s.fill(s.star(0, -5, 4), STAR, flat=True), s.fill(s.ring(0, -5, 7, 1), 'ffffff', flat=True, edge=False)),
    'aq_neck': lambda s: (neck(s, 'c8603c', 'fff4e0'), s.fill(s.el(0, 5, 5.4, 6.4), 'fff4e0', gloss=True), dots(s, 'f0a0b0', 1.2, (-2, 3), (2, 6), (-1, 8)), s.fill(s.poly((-3, -1), (-3, -4), (0, -2), (3, -4), (3, -1)), STAR)),
    'mo_neck': lambda s: (neck(s, '8a5a3c', ICE), s.fill(s.el(0, 4, 2), 'ffffff', gloss=True), [antler(s, k, k * 1, 6, ICE, .7) for k in (-1, 1)]),
    'sc_neck': lambda s: (neck(s, 'e8b060', LAVA), s.fill(s.rect(-5, -1, 5, 9, 2), 'd87830', gloss=True), s.fill(s.rect(-5, -1, 5, 2, 1), PUD, flat=True, edge=False), [s.fill(s.el(x, y, r), 'ffe0a0', flat=True, edge=False) for x, y, r in ((-2, 5, 1.2), (2, 4, 1), (1, 7, .9))]),
    'sg_neck': lambda s: (neck(s, STAR, 'c89cff'), s.fill(s.el(0, 4, 5.6), 'b08cf0', gloss=True), s.fill(s.el(-1, 3, 2.4), 'f0e4ff', flat=True, edge=False), s.fill(s.rect(-4, 8.6, 4, 10.6, 1), STAR)),
})
C16 = {'hb_cape': ('flow', '7a4c34', HONEY, both(pts('5a3424', 1.3, (-4, 0), (3, -2), (0, 4)), rows(HONEY, 6))), 'sr_cape': ('flow', 'd88848', 'fff0dc', both(rows('a85c2c', -2, 2), pts('fff0dc', 1.4, (0, 5)))),
    'sc_cape': ('short', 'b85428', PUD, both(rows('7a3020', -3, 0, 3), pts(PUD, 1, (-6, 2), (6, 2)))), 'gr_cape': ('wing', 'ffc0e0', 'a0a8f8')}
B16 = {'bl_belt': ('98a8c8', ICE, 'o', lambda s: [s.fill(s.poly((0, 3.6), (4 * math.cos(a), 3.6 + 4 * math.sin(a)), (3 * math.cos(a + .9), 3.6 + 3 * math.sin(a + .9))), '5a78b8', flat=True, edge=False) for a in (0, 2.1, 4.2)]),
    'ck_belt': ('d88c3c', 'c83830', 'bow', lambda s: dots(s, 'fff0d4', .9, (-9, 0), (-6, 2), (6, 2), (9, 0))), 'dr_belt': ('e04858', CREAM, 'o', lambda s: bolt(s, 0, 3.6, .6, 'ffb020'))}
CAPES.update(C16); BELTS.update(B16)
for n, o in C16.items(): icons.GEAR[n] = (lambda n, o: lambda s: cape(s, n, *o))(n, o)
for n, o in B16.items(): icons.GEAR[n] = (lambda o: lambda s: belt(s, *o))(o)
sixth.CUT.update({'aq_armor': 'suit', 'bl_armor': 'plate', 'mo_armor': 'fur', 'ov_armor': 'plate', 'gr_armor': 'robe'})
sixth.CAPE.update({'gr_armor': 'b8c0ff', 'bl_armor': '58b0f0'})
sixth.BADGE.update({'aq_armor': 'dots', 'bl_armor': 'cross', 'mo_armor': 'sash', 'ov_armor': 'stripe', 'gr_armor': 'star'})
sixth.PAINT.update({'tk_ring': ['ffc850', '8a4428'], 'ov_ring': ['ff8a30'], 'sc_ring': ['ffc24a', 'c8642c'], 'sg_ring': ['b49af0', 'ffe070']})
def u_home(s): s.fill(s.rect(-8, -1, 8, 10, 1), 'f4d8b0', gloss=True); s.fill(s.poly((-12, 1), (-6, -9), (6, -9), (12, 1)), 'd04a54', gloss=True); [s.fill(s.el(x, 1, 2.6, 2.2), 'fff0e0', edge=False) for x in (-9, -4.5, 0, 4.5, 9)]; s.fill(s.rect(-3, 3, 3, 10, 2), '7a4630'); s.fill(s.rect(4, -12, 7, -7), '8c7c94'); s.dot(1, 7, 'ffd84a', 1, 1)
def extra(add):
    for n in ('u_home',): s = S(30, 30, 15, 15); globals()[n](s); add(n, s.outline())
