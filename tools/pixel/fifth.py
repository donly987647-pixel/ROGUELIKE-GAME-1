"""4번째 지역(별사탕 구름섬), 숨은 보스(밤의 파티셰), 펫의 그림. 바닥에는 붉은색과 분홍색을 쓰지 않는다"""
import math
import cast, icons, town, world, fourth, more
from cast import feet, pose, body, bare, face, hood
from icons import sword, stripes, G, B, Y, P, W, C, O, M, WAF, GOLD, STEEL, CARA
from third import stick
from more import mail, mitt, boot, ring, beret
from fourth import blank, wash, rim, noise, ALL
from lib import *
LAV, SKYB, STAR, CREAM, NAVY = 'c8b4f8', 'a8d4ff', 'ffe070', 'fff8ea', '2c2a68'
def cloud(s, x, y, r, col, gloss=True):  # 뭉게구름 덩이
    return s.fill(s.el(x, y, r * 1.25, r * .8) | s.el(x - r * .8, y + r * .2, r * .7, r * .55) | s.el(x + r * .8, y + r * .2, r * .7, r * .55) | s.el(x - r * .25, y - r * .45, r * .7, r * .65), col, gloss=gloss)

# ---------------- 몬스터 ----------------
def starlet(s):  # 별사탕 꼬마
    feet(s, 'd89a30', 2.6, 1.6); m = s.fill(s.star(0, -10, 10.5, 6, .7), STAR, gloss=True); s.tone(s.el(0, -4, 7, 3) & m, 'ffb84a', .5)
    s.eyes(1, -9, 3, s.eye); s.mouth(1, -6, s.mou)
def bunny(s):  # 달토끼 병사
    feet(s, 'd8c8f0', 3, 2)
    for x, r in ((-3.6, -.15), (3.6, .2)): s.fill(s.el(x, -24 + s.leg, 2.4, 7, r), 'f6efff'); s.fill(s.el(x, -24 + s.leg, 1, 4.6, r), LAV, flat=True, edge=False)
    s.fill(s.el(0, -7, 6.4, 5.6), '8a9cf0'); s.fill(s.el(0, -15, 8, 6.6), 'f6efff', gloss=True); s.fill(s.rect(-7, -10.4, 7, -8, 1), STAR)
    s.eyes(1, -14.6, 3, s.eye); s.mouth(1, -11.6, s.mou)
    a = s.arm; s.fill(s.line(2.4, (8, -3), (9, -17 - a * 4)), CARA); s.fill(s.rect(4.6, -22 - a * 4, 13.4, -15 - a * 4, 2), WAF, gloss=True)
def floaty(s):  # 솜사탕 해파리
    s.up += 4
    for i, x in enumerate((-6, -2, 2, 6)): s.fill(s.line(2.2, (x, -9), (x + math.sin(i * 2 + s.leg * 2) * 2, -4), (x - s.leg, 1)), SKYB)
    s.fill((s.el(0, -13, 10, 9.5) & ~s.rect(-20, -9, 20, 20)) | s.el(-6, -9, 3.6, 2.6) | s.el(0, -8.6, 3.8, 2.8) | s.el(6, -9, 3.6, 2.6), LAV, gloss=True)
    s.eyes(1, -13, 3.4, s.eye); s.mouth(1, -10, s.mou); s.fill(s.star(-1, -23, 3), STAR, flat=True)
def thunder(s):  # 천둥 구름빵
    feet(s, '6a78b8', 6, 3); cloud(s, 0, -15, 13, '9aa8dc'); s.fill(s.el(0, -8, 14, 6), '8896d0', edge=False)
    s.eyes(1, -15, 4.4, s.eye, 4, 3, white=True); s.mouth(1, -9.4, s.mou)
    for k in (-1, 1): s.fill(s.el(k * 16, -11 - s.arm * 8, 4, 4.4), '8896d0')
    s.fill(s.poly((-3, -36), (5, -36), (1, -30), (6, -30), (-4, -20), (-1, -27), (-6, -27)), STAR, flat=True)
def comet(s):  # 별똥별 술사
    s.up += 2; s.fill(s.poly((-9, 0), (9, 0), (5, -14), (-5, -14)), '4a64c8', gloss=True); [s.fill(s.star(x, y, 1.8), STAR, flat=True, edge=False) for x, y in ((-3, -4), (4, -6))]
    s.fill(s.el(0, -16, 7, 6), 'e6f2ff'); s.eyes(1, -15.6, 3, s.eye); s.mouth(1, -12.8, s.mou)
    s.fill(s.poly((-9, -19), (9, -19), (2, -27), (-8, -33)), '4a64c8', gloss=True); s.fill(s.el(0, -19, 10, 2.2), '6a86e8'); s.fill(s.star(-8, -33, 3), STAR, flat=True)
    a = s.arm; s.fill(s.line(1.8, (9, -3), (13, -15 - a * 4)), CARA); s.fill(s.poly((13, -17 - a * 4), (4, -23 - a * 4), (11, -21 - a * 4)), '8cd8ff', flat=True); s.fill(s.star(14, -17 - a * 4, 4), STAR, flat=True)
def lamb(s):  # 솜사탕 양
    q = s.leg
    for x, k in ((-7, 1), (-3, -1), (3, 1), (7, -1)): s.fill(s.line(2.6, (x, -5), (x + q * k * 2, -1)), '7a6aa8')
    s.fill(s.el(-1, -10, 11, 7) | s.el(-8, -13, 5) | s.el(-2, -16, 6, 5) | s.el(5, -14, 5) | s.el(-10, -8, 4.4), 'dcecff', gloss=True)
    y = -12 + (3 if s.arm == 1 else 0); s.fill(s.el(10, y, 5.4, 5.6), 'f4e4d4'); s.fill(s.el(9, y - 5.4, 4.6, 2.8), 'ffffff')
    for k, x in ((-1, 5), (1, 14)): s.fill(s.ring(x, y - 3, 3.6, 2) & ~s.rect(x - k * 9 if k > 0 else x, y - 9, x if k > 0 else x + 9, y + 9), STAR)
    s.eyes(11, y, 2.2, s.eye); s.dot(12, y + 3, '3a1830', 2, 1)
cast.FOES.update({'starlet': (starlet, 28, 28), 'bunny': (bunny, 36, 40), 'floaty': (floaty, 30, 36), 'thunder': (thunder, 48, 44), 'comet': (comet, 40, 44), 'lamb': (lamb, 40, 32)})

# ---------------- 보스 ----------------
def moon(s):  # 달토끼 떡방아 장군
    a = s.arm; feet(s, 'e8dcf4', 9, 4.4)
    for x, r in ((-9, -.2), (9, .22)): s.fill(s.el(x, -66 + s.leg * 2, 5, 15, r), 'fbf6ff', gloss=True); s.fill(s.el(x, -65 + s.leg * 2, 2.2, 10, r), LAV, flat=True, edge=False)
    s.fill(s.poly((-17, -30), (17, -30), (21, -4), (-21, -4)), '5a6ad0', gloss=True); s.fill(s.poly((-8, -30), (8, -30), (5, -8), (-5, -8)), CREAM); s.fill(s.rect(-20, -15, 20, -10, 1), STAR); s.fill(s.el(0, -12.5, 5), 'fff6c0', gloss=True)
    s.fill(s.el(0, -43, 19, 15), 'fbf6ff', gloss=True); s.eyes(2, -42, 7, s.eye, 6, 4); s.mouth(2, -34, s.mou); s.fill(s.el(2, -37.6, 2, 1.4), LAV)
    s.fill(s.rect(-19, -55, 19, -51, 1), 'e8b040'); s.fill(s.el(0, -56, 7) & ~s.el(4, -58, 6), STAR, gloss=True)
    for k in (-1, 1): s.fill(s.el(k * 21, -26, 6, 5), '7a8ae8', gloss=True)
    y = a * 16; s.fill(s.line(4.6, (27, -2 - y), (29, -46 - y)), CARA); s.fill(s.rect(17, -64 - y, 41, -44 - y, 6), 'f0d8a8', gloss=True); [s.fill(s.rect(17, -61 - y + i, 41, -58 - y + i), 'c89050', edge=False) for i in (0, 11)]; s.fill(s.el(27, -20 - y * .6, 5), 'fbf6ff')
def whale(s):  # 솜사탕 고래
    a = s.arm; s.up += 5; s.sq *= .8
    s.fill(s.poly((-34, -28), (-52, -46 + s.leg * 3), (-47, -28), (-54, -14 + s.leg * 3)), 'a8b8f8', gloss=True)
    m = s.fill(s.el(0, -28, 40, 25), 'b8ccff', gloss=True); s.fill(s.el(6, -15, 33, 13) & m, CREAM, edge=False); [s.tone(s.line(1.2, (x, -20), (x - 3, -5)) & m, 'c8b8e0', .8) for x in range(-14, 34, 7)]
    for x, y, r in ((-20, -46, 8), (-6, -52, 9), (10, -50, 8)): s.fill(s.el(x, y, r, r * .8), 'e6dcff', gloss=True)
    s.fill(s.el(-8, -8 - a * 5, 12, 5, .5 - a * .5), 'a8b8f8', gloss=True); s.eyes(20, -30, 9, s.eye, 6, 4); s.mouth(22, -21, s.mou)
    if s.mou == 'D': s.fill(s.el(23, -17, 11, 6.5), '4a3a78', flat=True); s.fill(s.el(23, -13.6, 7, 3), 'ff9ac0', flat=True, edge=False)
    for i, (x, y) in enumerate(((-3, -66), (-11, -70), (6, -71), (-3, -75))): s.fill(s.star(x, y - (i % 2) * s.leg * 2, 3.4), [STAR, '9ce8ff'][i % 2], flat=True)
def night(s):  # 밤의 파티셰
    a = s.arm; s.up += 3
    s.fill(s.poly((-12, -46), (12, -46), (30, -2 + s.leg), (20, -7), (11, -1), (0, -6), (-11, -1), (-20, -7), (-30, -2 - s.leg)), '2c2a68', gloss=True); [s.dot(x, y, 'fff0a0', 2, 2) for x, y in ((-20, -12), (-16, -24), (18, -18), (21, -9), (14, -30))]
    s.fill(s.poly((-9, -44), (9, -44), (13, -8), (0, -11), (-13, -8)), '4a4a98'); [s.fill(s.el(k * 3.4, y, 1.6), STAR, edge=False) for y in (-32, -25, -18) for k in (-1, 1)]
    s.fill(s.poly((-10, -42), (0, -35), (10, -42), (5, -33), (-5, -33)), '9cc8ff', gloss=True)
    s.fill(s.el(0, -53, 13, 11), 'e8e0f8', gloss=True); s.eyes(2, -52, 5.2, s.eye, 6, 4, blush='b8a0f0'); s.mouth(2, -45.6, s.mou); s.fill(s.line(1.6, (-5, -46.4), (0, -48), (4, -48), (9, -46.4)), '2c2a68', flat=True, edge=False)
    s.fill(s.rect(-12, -66, 12, -60, 1), '6a68c8'); s.fill(s.el(-9, -73, 8.4, 8) | s.el(9, -73, 8.4, 8) | s.el(0, -77, 10, 9), '3c3a88', gloss=True); s.fill(s.el(2, -73, 6) & ~s.el(6, -75, 5.4), 'ffe88a', gloss=True)
    y = a * 14; s.fill(s.el(20, -26 - y * .7, 4.4), 'e8e0f8'); s.fill(s.line(3.4, (20, -24 - y * .7), (25, -30 - y)), CARA); s.fill(s.poly((23, -28 - y), (30, -32 - y), (40, -62 - y), (28, -52 - y)), 'cfe4ff', gloss=True)
    s.fill(s.el(-20, -26 + a * 4, 4.4), 'e8e0f8'); s.fill(s.line(1.6, (-22, -28), (-24, -33)), STEEL); s.fill(s.rect(-29, -42, -19, -32, 2), 'fff0a0', gloss=True); s.fill(s.poly((-30, -42), (-24, -48), (-18, -42)), '3c3a88')
cast.BOSS.update({'moon': (moon, 92, 104), 'whale': (whale, 118, 88), 'night': (night, 90, 104)})

# ---------------- 코스튬 ----------------
def c_cloud(s): body(s, 'dcecff', '8a9cf0', 'ffffff', 1); s.fill(s.el(-7, -9, 4) | s.el(6, -9, 4) | s.el(0, -8, 4.4, 3), 'ffffff', gloss=True); bare(s, 'b8a0f0'); face(s); s.fill(s.el(0, -23, 9, 6) | s.el(-8, -21, 5) | s.el(8, -21, 5) | s.el(-3, -28, 5), 'f0f6ff', gloss=True); [s.fill(s.ring(k * 11, -18, 4, 2.2), STAR) for k in (-1, 1)]; s.fill(s.star(2, -24, 2.6), STAR, flat=True)
def c_night(s): s.fill(s.poly((-6, -10), (5, -10), (9, -1), (0, -2), (-13, -1 + s.leg - s.up * .4)), '2c2a68'); body(s, '4a4a98', '2c2a68', '7a78d0'); bare(s, '3a3468'); face(s, 'c0a0f0'); s.fill(s.rect(-8, -25, 8, -21, 1), '6a68c8'); s.fill(s.el(-6, -30, 5.6, 5) | s.el(6, -30, 5.6, 5) | s.el(0, -33, 6.6, 6), '3c3a88', gloss=True); s.fill(s.el(1, -30, 4) & ~s.el(4, -31.5, 3.6), 'ffe88a'); s.fill(s.rect(-6, -9.6, 6, -7.2, 1.2), '9cc8ff')
cast.WEAR.update({'cloud': c_cloud, 'night': c_night})

# ---------------- 장비 ----------------
more.GEAR.update({
    'starboots': lambda s: (boot(s, '6a86e8', STAR), s.fill(s.star(5, 1, 3.6), 'fff6b0', flat=True), [s.fill(s.star(x, y, 2), STAR, flat=True) for x, y in ((-9, -6), (-10, 1))]),
    'cloud_armor': lambda s: (mail(s, 'dcecff', LAV), s.fill(s.el(-4, 2, 3.4) | s.el(3, 2, 3.4) | s.el(0, 0, 3.6), 'ffffff', gloss=True)), 'cloud_glove': lambda s: (mitt(s, 'dcecff', LAV), s.fill(s.el(-3, -3, 2.6) | s.el(1, -3, 2.8), 'ffffff', edge=False)), 'cloud_boot': lambda s: (boot(s, 'dcecff', LAV), s.fill(s.el(-2, 5, 3) | s.el(3, 5, 3.4) | s.el(8, 5, 2.6), 'ffffff', gloss=True)),
    'nightring': lambda s: (ring(s, '6a68c8', NAVY), s.fill(s.el(0, -5, 7), NAVY, gloss=True), s.fill(s.el(0, -5, 5) & ~s.el(3, -6.4, 4.4), 'ffe88a'))})
more.HAT.update({'cloud_helm': lambda s: (beret(s, 'dcecff', LAV), s.fill(s.el(-5, -1, 4) | s.el(4, -2, 4.4), 'ffffff', gloss=True), s.fill(s.star(6, 2, 2.6), STAR, flat=True)),
    'nighthat': lambda s: (s.fill(s.rect(-8, 1, 8, 6, 1), '6a68c8'), s.fill(s.el(-6, -4, 5.6) | s.el(6, -4, 5.6) | s.el(0, -7, 6), '3c3a88', gloss=True), s.fill(s.el(1, -4, 4) & ~s.el(4, -5.4, 3.6), 'ffe88a'))})
icons.WPN.update({
    'moonhammer': lambda s: (s.fill(s.line(3, (-2, 0), (18, 0)), CARA), s.fill(s.rect(13, -8, 27, 8, 4), 'f0d8a8', gloss=True), [s.fill(s.rect(x, -8, x + 2, 8), 'c89050', edge=False) for x in (15, 23)], s.fill(s.el(20, 0, 3.4) & ~s.el(22, -1, 3), STAR, flat=True)),
    'whalewand': lambda s: (stick(s, '8a9cf0'), s.fill(s.poly((11, 0), (8, -6), (13, -3), (13, 3), (8, 6)), 'a8b8f8'), s.fill(s.el(18, 0, 6.4, 5), 'b8ccff', gloss=True), s.dot(21, -1, INK, 1, 2), s.fill(s.star(17, -8, 2.6), STAR, flat=True)),
    'nightdual': lambda s: (s.fill(s.line(3, (-3, 0), (3, 0)), NAVY), s.fill(s.poly((3, -4), (12, -6), (21, -1), (14, 4), (3, 3)) & ~s.el(11, -8, 6, 4), 'cfe4ff', gloss=True), s.fill(s.el(3, 0, 2.6), STAR))})

# ---------------- 펫: 두 장씩 ----------------
def p_hamster(s, f): feet_(s, 'e8a878', f); s.fill(s.el(0, -8, 8.6, 7.6), 'fff0dc', gloss=True); s.fill(s.el(0, -12.4, 7.6, 3.8), 'f0b878', edge=False); [s.fill(s.el(k * 6, -14.6, 2.6), 'f0b878') for k in (-1, 1)]; s.eyes(1, -9, 3, 'o'); s.mouth(1, -6.4); s.fill(s.el(3, -3.4, 2), 'f0b878', edge=False)
def feet_(s, c, f, w=3.4): [s.fill(s.el(k * w + (f if k > 0 else -f) * .8, -1.4 - (f if k > 0 else 0), 2, 1.6), c) for k in (-1, 1)]
def p_chick(s, f): feet_(s, 'ff9a30', f, 2.6); s.fill(s.poly((-8, -1.6), (8, -1.6), (5.6, -13), (-5.6, -13)) | s.el(0, -4, 8.4, 3), 'ffe070', gloss=True); s.fill(s.el(0, -13, 5.8, 2.4) | s.el(-4, -11.6, 1.6, 2.6) | s.el(3, -11.6, 1.6, 2.2), 'b8682a'); s.eyes(1, -8, 2.8, 'o'); s.fill(s.poly((2, -6), (6.4, -5), (2, -3.6)), 'ff9a30'); s.fill(s.el(-6.4, -5 - f, 2.6, 2), 'ffd040')
def p_cat(s, f): s.fill(s.line(2.4, (-6, -4), (-11, -7), (-10, -12 - f)), 'b8a0f0'); feet_(s, 'b8a0f0', f); s.fill(s.el(0, -5, 6, 4.4), 'c8b4f8'); [s.fill(s.poly((x - 3, -13), (x + k, -19), (x + 3, -12)), 'c8b4f8') for x, k in ((-5, -1), (5, 1))]; s.fill(s.el(0, -10, 8, 6), 'd8c8ff', gloss=True); s.eyes(1, -9.6, 3, 'o'); s.mouth(1, -7); s.fill(s.star(0, -14.4, 2.8), STAR, flat=True)
def p_turtle(s, f): [s.fill(s.el(x + (f if i % 2 else -f) * .8, -1.6, 2.4, 1.8), 'f0c880') for i, x in enumerate((-6, 5))]; s.fill(s.el(9, -6 - f * .5, 4.4, 4), 'ffe0a0', gloss=True); m = s.fill(s.el(-1, -5, 9.4, 8.4) & ~s.rect(-20, -2.4, 20, 9), 'a8dc70', gloss=True); [s.tone(s.line(1, (x, -14), (x + d, -2)) & m, '6aa840', .8) for x, d in ((-5, 4), (0, 4), (5, 4), (-1, -5), (4, -5), (9, -5))]; s.eyes(10, -6.4, 1.8, 'o', 2, 2, blush=None)
def p_fox(s, f): s.fill(s.el(-8, -8 - f, 4.4, 6, -.5), 'c8ecff', gloss=True); s.fill(s.el(-10, -12 - f, 2.4, 2.8, -.5), 'ffffff', edge=False); feet_(s, '7ab4e8', f); s.fill(s.el(0, -5, 6, 4.4), 'b0e0ff'); [s.fill(s.poly((x - 3, -13), (x + k * 1.6, -21), (x + 3, -12)), '9cd4fa') for x, k in ((-5, -1), (5, 1))]; s.fill(s.el(0, -10, 7.6, 5.8), 'b0e0ff', gloss=True); s.fill(s.el(2, -7.4, 5, 2.8), 'ffffff', edge=False); s.eyes(1.4, -10, 3, 'o'); s.dot(3, -7, '3a1830', 2, 1)
def p_drake(s, f): [s.fill(s.poly((k * 4, -9), (k * 13, -15 - f * 2), (k * 11, -8), (k * 12, -5)), 'ffb040') for k in (-1, 1)]; feet_(s, '5a2c22', f); s.fill(s.el(0, -5.6, 6, 5), '8a5038'); s.fill(s.el(1, -4.4, 3.4, 3.2), 'ffc860', edge=False); [s.fill(s.poly((x - 1.6, -16), (x * 1.6, -21), (x + 1.6, -15)), 'fff0c0') for x in (-4, 4)]; s.fill(s.el(0, -12, 7.4, 5.8), '8a5038', gloss=True); s.eyes(1, -12, 3, 'o', white=True); s.mouth(1, -8.6)
def p_lamb(s, f): [s.fill(s.line(2, (x, -4), (x + (f if i % 2 else -f), -1)), '7a6aa8') for i, x in enumerate((-5, -1, 3))]; s.fill(s.el(-1, -8, 8, 5.4) | s.el(-6, -10, 3.6) | s.el(-1, -12, 4) | s.el(4, -11, 3.6), 'f4f8ff', gloss=True); s.fill(s.el(7, -9 + f * .5, 4, 4.2), 'f4e0d0'); s.fill(s.el(6, -13 + f * .5, 3.6, 2.2), 'ffffff'); s.eyes(7.6, -9 + f * .5, 1.8, 'o', 2, 2)
def p_owl(s, f): [s.fill(s.el(k * 8, -9 + f * 1.5, 3.4, 6, k * (.4 + f * .5)), '3c3a88') for k in (-1, 1)]; s.fill(s.el(0, -9, 8, 8), '5a58b8', gloss=True); s.fill(s.el(0, -5.4, 5, 4), 'c8c0ff', edge=False); [s.fill(s.poly((k * 3, -15), (k * 7.6, -20), (k * 7.4, -12)), '5a58b8') for k in (-1, 1)]; [s.fill(s.el(k * 3.2, -11, 3), 'fffbe0', flat=True) for k in (-1, 1)]; s.eyes(0, -11, 3.2, 'o', 3, 2, blush=None); s.fill(s.poly((-1.6, -8.6), (1.6, -8.6), (0, -5.8)), 'ffb040'); s.fill(s.el(0, -17, 3) & ~s.el(1.6, -18, 2.6), 'ffe88a')
PETS = {n[2:]: f for n, f in list(globals().items()) if n.startswith('p_')}
def egg(k):
    def f(s):
        m = s.fill(s.el(0, 1, 7.6, 9.6) | s.el(0, 3.4, 8.2, 7), 'fff4dc', gloss=True); [s.fill(s.star(x, y, 2.6) & m, c, flat=True, edge=False) for x, y, c in ((-4, -3, STAR), (4, 0, '9cd4ff'), (-2, 6, LAV), (3, -6, '9ce8c0'))]
        if k: [s.fill(s.line(1.4, *p), INK, flat=True, edge=False) for p in (((-7, 0), (-3, -3), (0, 1), (4, -3), (8, 0)), ((0, 1), (-1, 6)), ((4, -3), (3, -7)))]
    return f
def moonbit(s): s.fill(s.el(0, 0, 9) & ~s.el(5, -3, 8), 'ffee9a', gloss=True); s.fill(s.star(5, -3, 3.4, 4, .3), 'ffffff', flat=True)

# ---------------- 마을: 펫 목장 ----------------
def ranch(s):
    s.fill(s.rect(-34, -40, 34, 0, 2), 'ffe8b8'); [s.tone(s.rect(x, -38, x + 1, 0), 'd8a860', .7) for x in range(-30, 34, 8)]
    s.fill(s.poly((-42, -36), (-26, -62), (26, -62), (42, -36)), '8ad0f0', gloss=True); s.fill(s.el(-28, -37, 9, 5) | s.el(-12, -36, 9, 6) | s.el(4, -37, 9, 5) | s.el(20, -36, 9, 6) | s.el(33, -37, 7, 5), W, gloss=True)
    s.fill(s.el(0, -21, 11, 12) | s.rect(-11, -21, 11, 0), '8a5a3c'); s.fill(s.el(0, -20, 8, 9) | s.rect(-8, -20, 8, 0), '5a3828', flat=True, edge=False)
    [(s.fill(s.el(x, -19, 6), W), s.fill(s.el(x, -19, 4.4), 'ffeca0', flat=True)) for x in (-23, 23)]
    s.fill(s.el(0, -53, 10), W); s.fill(s.el(0, -50, 4, 3.4), 'c8783c', flat=True); [s.fill(s.el(x, y, 1.8, 2.2), 'c8783c', flat=True, edge=False) for x, y in ((-5, -54), (-2, -57.5), (2, -57.5), (5, -54))]
    for k in (-1, 1):  # 짚더미 위의 알
        s.fill(s.el(k * 27, -2, 10, 4), 'f0c860', gloss=True); s.fill(s.el(k * 27, -8, 4.4, 5.6), ['c8b4f8', 'a0e8c8'][k > 0], gloss=True)
town.PROP['b_pet'] = (ranch, 92, 70)

# ---------------- 구름섬의 소품 ----------------
def pillar(s): s.fill(s.rect(-6, -30, 6, 0, 1), 'f4ecff', gloss=True); [s.tone(s.rect(x, -29, x + 1, -1), 'b8a4e0', .7) for x in (-3, 1)]; s.fill(s.rect(-9, -34, 9, -29, 1), 'e0d0ff'); s.fill(s.star(0, -42, 9), STAR, gloss=True)
def rock_(s, c): cloud(s, 0, -9, 10, c)
def crystal(s): [s.fill(s.poly((x - 4, 0), (x - 5, -h * .6), (x, -h), (x + 5, -h * .6), (x + 4, 0)), c, gloss=True) for x, h, c in ((-7, 14, 'a8e4ff'), (7, 13, LAV), (0, 21, 'c8f0ff'))]
world.PROP.update({'big3_0': (lambda s: world.cotton(s, 'd4c4ff'), 44, 50), 'big3_1': (pillar, 30, 58), 'big3_2': (lambda s: world.cotton(s, 'c4e8ff'), 44, 50), 'rock3_0': (lambda s: rock_(s, 'f4f0ff'), 40, 26), 'rock3_1': (crystal, 32, 28),
    'dec3_0': (lambda s: world.tuft(s, 'd8e8ff'), 16, 14), 'dec3_1': (lambda s: s.fill(s.star(0, -5, 5), STAR, gloss=True), 14, 14), 'dec3_2': (lambda s: world.flower(s, 'fff6c0'), 14, 18)})

# ---------------- 무대와 장치 ----------------
def sky_floor(s, seed):  # 하늘 위에 뜬 구름
    r = np.random.default_rng(seed)
    for _ in range(26): x, y = r.uniform(-310, 310), r.uniform(-215, 215); wash(s, s.el(x, y, r.uniform(20, 60), r.uniform(8, 20)), 'ffffff', .35)
def st_moon():  # 달 위의 떡방앗간
    s = blank('8ca8ec'); sky_floor(s, 4); p = s.el(0, 0, 268, 184); wash(s, s.el(4, 12, 272, 186), '4a5ca8', .5); wash(s, p, 'f4ecc8', 1); rim(s, p, 'c8b070', 4); wash(s, s.el(-20, -14, 236, 156), 'fbf4da', 1)
    for x, y, r in ((-150, -70, 26), (130, 80, 32), (160, -84, 18), (-90, 108, 20), (30, -130, 15), (-196, 30, 14), (212, 12, 12)): wash(s, s.el(x, y, r, r * .68), 'dcc890', 1); wash(s, s.el(x + 3, y + 3, r - 4, r * .68 - 3), 'ece0b4', 1)
    wash(s, s.ring(0, 0, 100, 4, 68), 'c8b070', .7); wash(s, s.el(0, 0, 88, 58), 'fffbee', 1); m = s.el(0, 0, 54, 36) & ~s.el(20, -8, 46, 30); wash(s, m, 'f0c850', 1); rim(s, m, 'b89040', 1); noise(s, p, ['e4d4a0'], .0014); return s
def st_whale():  # 고래가 사는 하늘 바다
    s = blank('9cc4f8'); x, y = s.x, s.y
    for i in range(-14, 15): yy = i * 17 + 5 * np.sin(x / 26 + i); wash(s, abs(y - yy) < 1.3, 'd4ecff', .8)
    p = s.el(0, 0, 252, 168) | s.el(-190, 60, 74, 52) | s.el(190, -60, 74, 52) | s.el(170, 90, 66, 46) | s.el(-170, -90, 66, 46); wash(s, np.roll(p, 9, 0) & ~p, '6c94d8', .8); wash(s, p, 'eef4ff', 1); rim(s, p, 'a8bcf0', 3)
    for X, Y, r in ((-120, -60, 60), (110, 60, 66), (120, -80, 46), (-110, 84, 50)): wash(s, s.el(X, Y, r, r * .56), 'e2eaff', 1)
    wash(s, s.el(0, 0, 124, 80), 'fbfdff', 1); wash(s, s.ring(0, 0, 124, 4, 80), 'b8c8f8', 1)
    for i in range(12): g = i * TAU_ / 12; s.fill(s.star(math.cos(g) * 146, math.sin(g) * 98, 6), ['ffe88a', 'c8b4f8', 'a8e4ff'][i % 3], flat=True, edge=False)
    noise(s, p, ['d4def8'], .0014); return s
TAU_ = math.pi * 2
def st_night():  # 모두 잠든 밤의 주방
    s = blank('16143c'); x, y = s.x, s.y; r = np.random.default_rng(9)
    for _ in range(150): s.px(r.integers(W_), r.integers(H_), ['fff6c0', 'c8d0ff', '8a90e0'][r.integers(3)])
    p = s.rect(-272, -186, 272, 186, 40); g = ((x + 1000) % 40 < 20) ^ ((y + 1000) % 40 < 20); wash(s, p, '3c3c84', 1); wash(s, p & g, '46469a', 1); wash(s, p & (((x + 1000) % 20 < 1) | ((y + 1000) % 20 < 1)), '34347a', .7); rim(s, p, '8c88e0', 4)
    wash(s, s.rect(-260, -174, 260, 174, 32) & ~s.rect(-257, -171, 257, 171, 30), 'ffe88a', .8)
    wash(s, s.el(0, 0, 150, 102), '5452b0', 1); wash(s, s.ring(0, 0, 150, 4, 102), 'c8c0ff', .9); wash(s, s.el(0, 0, 112, 76), '6462c4', 1); m = s.el(0, 0, 70, 48) & ~s.el(28, -10, 60, 40); wash(s, m, 'ffeea0', 1); rim(s, m, 'b8a050', 1)
    for i in range(8): q = i * TAU_ / 8 + .39; s.fill(s.star(math.cos(q) * 131, math.sin(q) * 89, 6, 4, .35), 'fff6c0', flat=True, edge=False)
    noise(s, p, ['5a58b8'], .001); return s
W_, H_ = fourth.W, fourth.H
fourth.STAGE.update({'moon': st_moon, 'whale': st_whale, 'night': st_night})
def mortar(on):
    def f(s):
        s.fill(s.poly((-18, -26), (18, -26), (13, 0), (-13, 0)), 'c89050', gloss=True); [s.fill(s.rect(-17, y, 17, y + 3), 'e8b860', edge=False) for y in (-22, -8)]; s.fill(s.el(0, -26, 18, 5.4), 'a06a34')
        if on: s.fill(s.el(0, -28, 13, 6), 'fffaf0', gloss=True); s.fill(s.line(4, (5, -30), (12, -62)), CARA); s.fill(s.rect(-1, -44, 13, -30, 4), 'f0d8a8', gloss=True)
        else: s.fill(s.el(0, -26, 13, 3), '6a4424', flat=True); s.fill(s.el(20, -3, 9, 4), 'fffaf0', gloss=True)
    return f
def pinwheel(on):
    def f(s):
        s.fill(s.line(4, (0, 0), (0, -44)), 'f4ecff'); q = .3 if on else 1.1; r = 21 if on else 12
        for i in range(4): a = q + i * math.pi / 2; b = a + .95; s.fill(s.poly((0, -46), (r * math.cos(a), -46 + r * math.sin(a)), (r * .8 * math.cos(b), -46 + r * .8 * math.sin(b))), ['8cc8ff', STAR, LAV, 'a0ecd0'][i] if on else '8a94b8', gloss=on)
        s.fill(s.el(0, -46, 3.6), 'ffffff', gloss=True); s.fill(s.el(0, -2, 11, 4), 'e4ecff')
    return f
def starlamp(on):
    def f(s):
        s.fill(s.el(0, -2, 11, 4), '4a4898'); s.fill(s.line(4, (0, -2), (0, -36)), '6a68c8'); s.fill(s.star(0, -50, 18), 'ffe88a' if on else '4a4a80', gloss=on)
        if on: s.fill(s.star(0, -50, 9), 'fffbe0', flat=True, edge=False)
        else: s.fill(s.line(1.6, (-6, -58), (0, -50), (-3, -42)), INK, flat=True, edge=False)
    return f
fourth.RIG.update({'mortar': mortar, 'pinwheel': pinwheel, 'starlamp': starlamp})

def extra(add):
    def mk(n, w, h, f, line=True, mid=True): s = S(w, h, w / 2, h / 2) if mid else S(w, h); f(s); add(n, s.outline() if line else s)
    for n, f in PETS.items(): [mk(f'p_{n}_{i}', 32, 28, lambda s: f(s, i), mid=False) for i in range(2)]
    for i in range(2): mk(f'egg{i}', 24, 26, egg(i))
    mk('moonbit', 24, 24, moonbit)

# ---------------- 풍경 ----------------
def scene(k, props):  # 3 구름섬, 4 달빛 주방
    w, h = 480, 270; s = S(w, h, 0, 0); y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(k + 2)
    sky = [['7c98f0', '9cb8f8', 'c0d0fc', 'dcd8ff', 'f4e8ff'], ['0e0c2c', '1a1848', '2a2868', '403c90', '5c54b4']][k - 3]
    i = np.clip((y / 200 * 5 + ((x + y) % 2) * .35).astype(int), 0, 4); s.a[..., :3] = np.array([rgb(c) for c in sky])[i]; s.a[..., 3] = 255
    def put(n, X, Y_, z=1):
        a, ox, oy = props[n]; a = np.repeat(np.repeat(a, z, 0), z, 1); H, W2 = a.shape[:2]
        for yy in range(H):
            for xx in range(W2):
                if a[yy, xx, 3] > 0 and 0 <= Y_ - oy * z + yy < h and 0 <= X - ox * z + xx < w: s.a[int(Y_ - oy * z + yy), int(X - ox * z + xx)] = a[yy, xx]
    if k == 3:
        s.fill(s.el(370, 56, 26), 'fff6c0', edge=False)
        for a, c in enumerate(('ffd0a0', 'fff0a0', 'b0f0c0', 'a0d8ff', 'c8b0ff')): m = s.ring(150, 190, 150 - a * 6, 6); s.tone(m & (y < 190), c, .75)
        for _ in range(9): cloud(s, r.integers(10, 470), r.integers(20, 120), r.integers(10, 22), 'ffffff', False)
        for X, Y_, R_ in ((90, 150, 44), (250, 130, 34), (400, 158, 52)):  # 떠 있는 섬
            s.fill(s.poly((X - R_, Y_), (X + R_, Y_), (X + R_ * .3, Y_ + R_ * .8), (X - R_ * .2, Y_ + R_ * .9)), 'b0a0e4'); s.fill(s.el(X, Y_, R_ * 1.15, R_ * .3) | s.el(X - R_ * .7, Y_ - 3, R_ * .4, R_ * .28) | s.el(X + R_ * .6, Y_ - 4, R_ * .45, R_ * .3), 'f8f4ff', gloss=True)
        put('big3_1', 90, 146); put('big3_0', 66, 148); put('big3_1', 250, 126); put('big3_2', 420, 152); put('big3_0', 384, 154); put('big3_1', 402, 152)
        for j, c in enumerate(('d8d4ff', 'e8ecff', 'ffffff')):
            for X in range(-20, 520, 44): s.fill(s.el(X + j * 17, 206 + j * 26, 38, 22), c, edge=False)
            s.a[(y > 208 + j * 26)] = [*rgb(c), 255]
        for i in range(12): put(f'{["rock", "dec"][i % 2]}3_{r.integers(2)}', int(r.integers(6, 474)), 214 + i * 4)
        put('big3_0', 430, 268, 2); put('rock3_1', 366, 268, 2)
    else:
        [s.px(r.integers(w), r.integers(190), 'fff6d0') for _ in range(160)]; s.fill(s.el(350, 74, 44), 'fff0b0', edge=False, gloss=True); [s.tone(s.el(350 + a, 74 + b, c), 'e8d080', .6) for a, b, c in ((-14, -10, 9), (12, 14, 7), (16, -16, 5))]
        for X, a, c in ((60, 90, '1c1a48'), (150, 130, '24225a'), (240, 100, '1c1a48'), (430, 110, '24225a')): s.fill(s.rect(X - 26, 230 - a, X + 26, 260), c, flat=True); s.fill(s.poly((X - 32, 232 - a), (X, 196 - a), (X + 32, 232 - a)), '34327a', flat=True); [s.fill(s.rect(X + d, 246 - a + e_, X + d + 7, 256 - a + e_), 'ffe88a', flat=True, edge=False) for d in (-15, 7) for e_ in (0, 24)]
        s.fill(s.rect(-5, 214, 490, 280), '3a387e', flat=True); [s.tone(s.rect(X, 214, X + 20, 280), '4a489a', .8) for X in range(0, 480, 40)]; s.fill(s.rect(-5, 210, 490, 217), '8c88e0')
        for X, n in ((70, 'rig_starlamp'), (420, 'rig_starlamp')): put(n, X, 262)
    return s

# ---------------- 마을 바로 가기 그림 ----------------
def q_gate(s): s.fill(s.el(0, -2, 9, 9) | s.rect(-9, -2, 9, 10), 'ffe0ec', gloss=True); s.fill(s.el(0, -1, 6, 6) | s.rect(-6, -1, 6, 10), '7a3ad0', flat=True); s.fill(s.el(0, 1, 3.4), 'e8b0ff', flat=True, edge=False)
def q_stash(s): s.fill(s.rect(-10, -2, 10, 9, 2), CARA, gloss=True); s.fill(s.el(0, -2, 10, 7) & ~s.rect(-20, -2, 20, 20), 'f0b860', gloss=True); s.fill(s.rect(-10, -3, 10, 0), '7a4430'); s.fill(s.rect(-2.4, -4, 2.4, 3, 1), GOLD, gloss=True)
def q_codex(s): s.fill(s.poly((0, -6), (-10, -8), (-10, 7), (0, 9)), '4aa8b8', gloss=True); s.fill(s.poly((0, -6), (10, -8), (10, 7), (0, 9)), '4aa8b8'); s.fill(s.poly((0, -5), (-8, -7), (-8, 5), (0, 7)), 'fffaf0', edge=False); s.fill(s.poly((0, -5), (8, -7), (8, 5), (0, 7)), 'fff0dc', edge=False); [s.fill(s.rect(k * 4 - 2, y, k * 4 + 2, y + 1), 'c0a898', flat=True, edge=False) for k in (-1, 1) for y in (-3, 0, 3)]
def q_dojo(s): s.fill(s.el(0, 0, 10), 'ffffff', gloss=True); s.fill(s.el(0, 0, 7.4), '5ab8f0', flat=True, edge=False); s.fill(s.el(0, 0, 4.8), 'ffffff', flat=True, edge=False); s.fill(s.el(0, 0, 2.4), STAR, flat=True, edge=False); s.fill(s.line(2, (1, -1), (9, -9)), CARA)
def q_cook(s): s.fill(s.rect(-8, -1, 8, 9, 3), '8a94b8', gloss=True); s.fill(s.rect(-10, -4, 10, 0, 1), 'c0c8e0', gloss=True); s.fill(s.el(0, -6, 2.4), GOLD); [s.fill(s.el(k * 10.4, 3, 1.8), 'c0c8e0') for k in (-1, 1)]; s.fill(s.heart(0, 4, 3), 'ff7aa0', flat=True)
def q_wear(s): s.fill(s.poly((-4, -8), (4, -8), (10, -3), (7, 1), (5, 0), (6, 9), (-6, 9), (-5, 0), (-7, 1), (-10, -3)), 'b88af0', gloss=True); s.fill(s.poly((-3, -8), (3, -8), (0, -4)), 'ffffff', flat=True); s.fill(s.star(0, 3, 3), STAR, flat=True)
def q_pet(s): s.fill(s.el(0, 4, 6.6, 5.4), 'e89a58', gloss=True); [s.fill(s.el(x, y, 2.6, 3.2), 'e89a58') for x, y in ((-8, -1), (-3.2, -6), (3.2, -6), (8, -1))]
old_ = extra
def extra(add):
    old_(add)
    for n in ('gate', 'stash', 'codex', 'dojo', 'cook', 'wear', 'pet'): s = S(26, 26, 13, 13); globals()['q_' + n](s); add('q_' + n, s.outline())
