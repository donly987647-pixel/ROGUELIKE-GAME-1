"""지역마다 넷씩 더 사는 보스 열여섯과 그 무대·장치, 새 펫 열여섯. 바닥에는 붉은색과 분홍색을 쓰지 않는다"""
import math
import cast, fifth, fourth
from lib import *
from cast import feet
from fourth import blank, wash, rim, noise
STAR, CREAM, CARA, STEEL, GOLD, WAF = 'ffe06a', 'fff8ec', 'd88838', 'd0dcec', 'ffcf4a', 'f0c070'
TAU = math.pi * 2
def hands(s, x, y, c, r=5, lift=14): [s.fill(s.el(k * x, y - (s.arm * lift if k > 0 else s.arm * lift * .4), r, r * .95), c, gloss=True) for k in (-1, 1)]

# ---------------- 초원 ----------------
def pancake(s):  # 팬케이크 스모왕
    a = s.arm; feet(s, 'f0b868', 13, 5)
    for i, (w, y) in enumerate(((30, -10), (28, -20), (26, -30))): s.fill(s.rect(-w, y - 7, w, y + 6, 6), 'e8a850' if i % 2 else 'f4c070', gloss=i == 2); s.tone(s.rect(-w + 2, y - 1, w - 2, y + 1), 'fff0c0', .6)
    s.fill(s.poly((-25, -12), (25, -12), (8, -3), (-8, -3)) | s.rect(-29, -17, 29, -11, 2), '3a78c8'); s.fill(s.el(0, -13, 6, 5), STAR, gloss=True)
    hands(s, 32, -24, 'f4c070', 7)
    s.fill(s.el(0, -46, 21, 16), 'f8cc80', gloss=True); s.fill(s.el(0, -58, 18, 6) | s.el(-13, -53, 3.4, 7) | s.el(4, -52, 3.4, 8) | s.el(14, -54, 3, 5), 'c8702c', gloss=True)
    s.fill(s.el(0, -65, 7, 4.6), 'fff0a0', gloss=True); s.fill(s.el(0, -69, 3.6, 3), 'fff8d0')
    s.eyes(2, -45, 7.5, s.eye, 6, 4); s.mouth(2, -37, s.mou)
def queenbee(s):  # 꿀벌 여왕
    a = s.arm; s.up += 7; f = s.leg
    for k in (-1, 1): s.fill(s.el(k * 24, -46 - abs(f) * 3, 15, 9, k * -.5), 'dcf4ff', gloss=True); s.fill(s.el(k * 21, -34 + abs(f) * 2, 10, 6, k * .3), 'c4ecff')
    m = s.fill(s.el(0, -20, 16, 18), 'ffcf30', gloss=True); [s.tone(s.rect(-20, y, 20, y + 5) & m, '5a3420', .95) for y in (-27, -17, -7)]; s.fill(s.poly((-3, -4), (3, -4), (0, 5)), '5a3420')
    s.fill(s.el(0, -37, 14, 6), 'fff6e0', gloss=True); [s.fill(s.el(x, -35, 4), 'fff6e0') for x in (-10, -3, 4, 11)]
    for k in (-1, 1): s.fill(s.line(1.8, (k * 6, -60), (k * 11, -70)), '5a3420', flat=True); s.fill(s.el(k * 11, -71, 3), STAR, gloss=True)
    s.fill(s.el(0, -50, 14, 12), 'ffe070', gloss=True); s.eyes(2, -49, 5.5, s.eye, 6, 4); s.mouth(2, -42, s.mou)
    s.fill(s.poly((-9, -60), (-11, -70), (-5, -65), (0, -73), (5, -65), (11, -70), (9, -60)), 'ffb020', gloss=True); s.fill(s.el(0, -64, 2.2), '58b8ff', flat=True)
    hands(s, 17, -32, 'ffe070', 4); y = -34 - a * 14; s.fill(s.line(3, (17, y + 12), (23, y - 16)), CARA); s.fill(s.el(24, y - 20, 6, 7), 'ffb020', gloss=True); [s.tone(s.rect(17, y - 23 + i * 4, 31, y - 22 + i * 4), '8a4c1c', .7) for i in range(3)]
def toast(s):  # 토스트 발사대
    a = s.arm; feet(s, '5a6480', 15, 5)
    up = 14 if s.arm < 0 else 6 if s.arm == 1 else 10
    for x in (-11, 11): s.fill(s.rect(x - 8, -52 - up, x + 8, -34, 4) | s.el(x - 4, -52 - up, 5) | s.el(x + 4, -52 - up, 5), 'd89048'); s.fill(s.rect(x - 5.6, -50 - up, x + 5.6, -34, 3), 'ffe0a0', edge=False)
    s.fill(s.rect(-27, -44, 27, -3, 9), 'c4d0e0', gloss=True); s.fill(s.rect(-22, -46, 22, -41, 2), '4a5470'); s.fill(s.rect(-27, -12, 27, -7), '58a0e0', edge=False)
    s.fill(s.rect(-19, -37, 17, -16, 5), 'eaf4fc'); s.eyes(1, -28, 8, s.eye, 7, 4); s.mouth(1, -20, s.mou)
    s.fill(s.rect(27, -34 - a * 6, 34, -28 - a * 6, 2), STAR, gloss=True); s.fill(s.el(22, -10, 2.4), STAR, flat=True); s.fill(s.el(15, -10, 2.4), '70e080', flat=True)
    hands(s, 32, -18, '8c9cb8', 5)
def rex(s):  # 딸기 티라노
    a = s.arm; f = s.leg * 2
    s.fill(s.poly((-8, -28), (-30, -18 + f), (-44, -24 + f), (-32, -8 + f), (-8, -6)), 'f04860', gloss=True); s.fill(s.star(-43, -25 + f, 6, 6, .5), '58b84c')
    for k in (-1, 1): s.fill(s.el(k * 10 + 1, -6 - max(0, s.leg * k) * 4, 9, 7), 'd83850'); [s.dot(k * 10 + 1 + i * 5, -2, 'fff0d8', 2, 2) for i in (-1, 0, 1)]
    s.fill(s.el(0, -24, 20, 18), 'f85870', gloss=True); s.fill(s.el(5, -19, 12, 13), 'ffe8c0', edge=False); [s.dot(x, y, 'ffe890', 2, 3) for x, y in ((-14, -30), (-9, -20), (-15, -18), (-6, -36))]
    for x, y in ((-20, -33), (-16, -42), (-11, -52)): s.fill(s.poly((x - 4, y + 5), (x - 5, y - 5), (x + 5, y)), '58b84c')
    s.fill(s.el(5, -51, 20, 14), 'f85870', gloss=True); s.fill(s.el(15, -45, 13, 8), 'ff7888'); [s.dot(x, y, 'ffe890', 2, 2) for x, y in ((-6, -58), (0, -62), (-9, -50))]
    s.fill(s.star(0, -64, 10, 6, .5), '58b84c'); s.fill(s.line(3, (0, -66), (3, -72)), '3c9c48')
    s.eyes(7, -53, 6.5, s.eye, 6, 4, white=True, blush='ff9a5a'); s.dot(23, -49, '3a1830', 2, 1)
    if s.mou == 'D': s.fill(s.rect(2, -43, 27, -36, 3), '8a2030', flat=True); [s.fill(s.poly((x, -43), (x + 4, -43), (x + 2, -39)), 'ffffff', flat=True) for x in (4, 11, 18)]
    else: s.dot(15, -42, '3a1830', 20, 1); [s.fill(s.poly((x, -42), (x + 4, -42), (x + 2, -38)), 'ffffff', flat=True) for x in (8, 18)]
    [s.fill(s.line(4, (x, -30), (x + 8, -28 - a * 6)), 'd83850') for x in (12, 2)]

# ---------------- 설원 ----------------
def snowman(s):  # 눈사람 삼형제
    a = s.arm; l = s.leg
    s.fill(s.el(0, -14, 25, 16), 'f4faff', gloss=True); s.fill(s.el(l, -37, 19, 14), 'f8fcff', gloss=True); [s.fill(s.el(l, y, 2), '4a4a70', flat=True) for y in (-38, -31)]
    for k in (-1, 1): y = -40 - (a * 14 if k > 0 else 0); s.fill(s.line(2.8, (k * 16, -38), (k * 30, y), (k * 35, y - 6)) | s.line(2.4, (k * 30, y), (k * 36, y + 2)), '9a6238')
    s.fill(s.rect(-15, -50, 15, -44, 3), '48b878'); s.fill(s.poly((8, -46), (17, -33 + l), (11, -31 + l), (4, -44)), '48b878')
    s.fill(s.el(0, -60, 16, 13), 'ffffff', gloss=True); s.eyes(1, -61, 6, s.eye, 6, 4); s.fill(s.poly((1, -58), (17, -55), (1, -53)), 'ff9a30'); s.mouth(-2, -52, s.mou)
    s.fill(s.rect(-14, -74, 14, -70, 2), '4868b8'); s.fill(s.rect(-9, -86, 9, -72, 2), '5a7ccc', gloss=True); s.fill(s.rect(-9, -77, 9, -74), STAR, flat=True)
def penguin(s):  # 펭귄 제독
    a = s.arm
    for k in (-1, 1): s.fill(s.el(k * 9, -3 - max(0, s.leg * k) * 3, 8, 4), 'ffa030')
    s.fill(s.el(0, -28, 22, 26), '3c5a9c', gloss=True); s.fill(s.el(1, -24, 15, 20), 'fbfdff', edge=False)
    for k in (-1, 1): s.fill(s.el(k * 22, -28 - (a * 10 if k > 0 else 0), 5, 13, k * (-.35 - (a * .8 if k > 0 else 0))), '34508c', gloss=True)
    s.fill(s.rect(-17, -22, 19, -17), '3c6ad0', edge=False); [s.fill(s.el(x, y, 1.6), STAR, flat=True) for x in (-3, 6) for y in (-30, -11)]
    s.eyes(2, -41, 7, s.eye, 6, 4); s.fill(s.poly((-3, -37), (9, -37), (3, -31)), 'ffa030', gloss=True)
    s.fill(s.poly((-24, -50), (-12, -66), (14, -66), (26, -50), (0, -54)), 'f8fbff', gloss=True); s.fill(s.rect(-17, -55, 19, -50, 1), '2c4480'); s.fill(s.star(1, -58, 5), STAR, gloss=True)
    y = -30 - a * 12; s.fill(s.line(3, (29, y + 14), (29, y - 18)), STEEL); s.fill(s.el(29, y - 22, 4) & ~s.el(29, y - 22, 1.6), STEEL); s.fill(s.line(3.4, (20, y + 8), (24, y + 16), (34, y + 16), (38, y + 8)), STEEL)
def yeti(s):  # 빙수 예티
    a = s.arm; feet(s, '8cc8ec', 14, 6)
    s.fill(s.el(0, -26, 28, 25), 'd8f2ff', gloss=True); [s.fill(s.poly((x - 5, -12 + (i % 2) * 5), (x, -2 + (i % 2) * 4), (x + 5, -12 + (i % 2) * 5)), 'd8f2ff') for i, x in enumerate((-20, -10, 0, 10, 20))]
    s.fill(s.el(0, -19, 15, 12), 'fbfeff', edge=False)
    for k in (-1, 1): y = -24 - (a * 22 if k > 0 else a * 6); s.fill(s.line(13, (k * 24, -36), (k * 33, y)), 'd8f2ff'); s.fill(s.el(k * 34, y + 4, 9, 8), '9cd4f4', gloss=True)
    s.fill(s.el(0, -52, 23, 18), 'e4f8ff', gloss=True); s.fill(s.el(2, -48, 16, 10), 'a8dcf4'); s.eyes(2, -50, 7, s.eye, 6, 4, white=True); s.mouth(2, -42, s.mou); [s.dot(x, -40, 'ffffff', 2, 3) for x in (-4, 8)]
    for k in (-1, 1): s.fill(s.poly((k * 13, -65), (k * 25, -79), (k * 21, -60)), 'fff0c0')
    s.fill(s.el(0, -69, 15, 6) | s.el(-9, -65, 3, 5) | s.el(6, -64, 3.4, 6), '8a5cd0', gloss=True); [s.fill(s.el(x, y, 2.4), c, gloss=True) for x, y, c in ((-6, -73, 'ffd24a'), (2, -75, '70e0a0'), (8, -72, '5ab8ff'))]
def harp(s):  # 얼음 하프 요정
    a = s.arm; s.up += 7; l = s.leg
    for k in (-1, 1): s.fill(s.poly((k * 8, -38), (k * 31, -58 - abs(l) * 4), (k * 36, -38), (k * 24, -24), (k * 10, -28)), 'c4f0ff', gloss=True)
    s.fill(s.poly((-7, -38), (7, -38), (19, -4 + l), (9, -8), (0, -2), (-9, -8), (-19, -4 - l)), '6cb8f4', gloss=True); [s.fill(s.star(x, y, 2.6, 6, .4), 'ffffff', flat=True, edge=False) for x, y in ((-8, -14), (7, -18), (0, -26))]
    s.fill(s.el(-11, -48, 6, 15) | s.el(11, -48, 6, 15) | s.el(0, -59, 15, 11), 'a0a8f4', gloss=True); s.fill(s.el(1, -50, 11.5, 10), 'ffeadc'); s.fill(s.poly((-11, -54), (-8, -62), (8, -62), (13, -53), (4, -57), (0, -54), (-4, -57)), 'a0a8f4')
    s.eyes(2, -49, 5, s.eye, 6, 4); s.mouth(2, -43, s.mou); [s.fill(s.poly((x - 3, -66), (x, -77 + abs(x) * .4), (x + 3, -66)), 'd8f8ff', gloss=True) for x in (-8, 0, 8)]
    y = -a * 6; s.fill(s.line(4, (16, -8 + y), (36, -14 + y), (37, -46 + y)), STAR); s.fill(s.line(4, (16, -8 + y), (18, -42 + y), (37, -46 + y)), 'ffb840'); [s.fill(s.line(1, (20 + i * 4, -42 - i + y), (20 + i * 4, -11 - i * .8 + y)), 'ffffff', flat=True, edge=False) for i in range(4)]
    hands(s, 15, -30, 'ffeadc', 3.4, 8)

# ---------------- 화산 ----------------
def golem(s):  # 브라우니 골렘
    a = s.arm; [s.fill(s.rect(k * 13 - 8, -10 - max(0, s.leg * k) * 3, k * 13 + 8, 0, 2), '7a4630') for k in (-1, 1)]
    s.fill(s.rect(-25, -46, 25, -8, 5), 'a0623e', gloss=True); [s.fill(s.rect(x, y, x + w, y + h, 1), c, edge=False) for x, y, w, h, c in ((-20, -40, 8, 5, '7a4630'), (12, -20, 8, 6, '7a4630'), (-18, -18, 6, 4, 'c88458'), (14, -40, 6, 4, 'c88458'))]
    s.fill(s.el(0, -25, 9), '5a3020'); s.fill(s.el(0, -25, 6.4), 'ffb030', gloss=True)
    for k in (-1, 1): y = -26 - (a * 20 if k > 0 else a * 5); s.fill(s.line(8, (k * 25, -38), (k * 34, y - 6)), '7a4630'); s.fill(s.rect(k * 36 - 10, y - 8, k * 36 + 10, y + 11, 4), 'b0704a', gloss=True); [s.tone(s.rect(k * 36 - 7 + i * 5, y + 3, k * 36 - 5 + i * 5, y + 10), '5a3020', .8) for i in range(3)]
    s.fill(s.rect(-19, -69, 19, -44, 5), 'b0704a', gloss=True); s.fill(s.rect(-20, -73, 20, -66, 3) | s.el(-12, -65, 3, 5) | s.el(1, -65, 3.4, 6) | s.el(13, -65, 3, 4), 'fff2dc', gloss=True)
    [s.fill(s.el(x, y, 3, 2.4, r), 'f0b060') for x, y, r in ((-10, -74, .4), (2, -76, -.3), (12, -74, .2))]; s.eyes(2, -57, 7.5, s.eye, 6, 4, white=True, blush='ff9a50'); s.mouth(2, -49, s.mou)
def pepper(s):  # 고추 마왕
    a = s.arm; feet(s, '8a2418', 7, 4); l = s.leg
    s.fill(s.poly((-10, -36), (10, -36), (25, -4 + l), (12, -8), (0, -3), (-12, -8), (-25, -4 - l)), '4a2858', gloss=True)
    s.fill(s.poly((-15, -58), (15, -58), (18, -38), (9, -14), (-1, -5), (-9, -16), (-18, -38)), 'f04028', gloss=True); s.tone(s.poly((-12, -52), (-8, -54), (-9, -24), (-13, -34)), 'ffb090', .6)
    for k in (-1, 1): s.fill(s.poly((k * 9, -58), (k * 24, -76), (k * 19, -55)), 'ffd040', gloss=True)
    s.fill(s.el(0, -59, 15, 5.6) | s.star(0, -58, 14, 7, .6), '4cb040', gloss=True); s.fill(s.line(4.4, (0, -60), (-2, -69), (4, -75)), '3a9038')
    s.eyes(2, -43, 6.5, s.eye, 6, 4, white=True, blush='ffa040'); s.mouth(2, -35, s.mou); s.fill(s.line(2, (-8, -31), (-2, -33), (2, -30), (6, -33), (12, -31)), '4a2858', flat=True, edge=False)
    hands(s, 22, -28, 'f04028', 4.6); y = -28 - a * 14; s.fill(s.line(3, (23, y + 22), (23, y - 22)), '6a3a28'); [s.fill(s.poly((23 + x - 2, y - 20), (23 + x + 2, y - 20), (23 + x * 1.2, y - 34)), STAR) for x in (-8, 0, 8)]; s.fill(s.rect(13, y - 22, 33, y - 18, 1), STAR)
def train(s):  # 초코 기관차
    a = s.arm; r = s.leg * .8
    for x in (-24, -4, 18): s.fill(s.el(x, -8, 9), 'ffc850', gloss=True); s.fill(s.el(x, -8, 5.4), '8a4c2c', flat=True); s.fill(s.line(1.8, (x - 5 * math.cos(r), -8 - 5 * math.sin(r)), (x + 5 * math.cos(r), -8 + 5 * math.sin(r))), 'ffe8b0', flat=True, edge=False)
    s.fill(s.rect(-37, -58, -12, -14, 3), '5a3020', gloss=True); s.fill(s.rect(-32, -51, -17, -37, 2), 'bfeeff', gloss=True); s.fill(s.rect(-41, -64, -8, -57, 3), 'ffb040', gloss=True)
    s.fill(s.rect(-14, -42, 30, -13, 8), '8a4c30', gloss=True); [s.fill(s.rect(x, -42, x + 4, -13), 'ffc850') for x in (-9, 7)]; s.fill(s.rect(-38, -17, 34, -11, 2), '5a3020')
    s.fill(s.el(26, -27, 16, 17), 'a86840', gloss=True); s.fill(s.el(27, -27, 12.5, 13.5), 'ffe6c0'); s.eyes(28, -29, 5.5, s.eye, 6, 4); s.mouth(28, -21, s.mou)
    s.fill(s.poly((24, -12), (42, -12), (47, -1), (22, -1)), 'ffc850', gloss=True); [s.tone(s.line(1.4, (30 + i * 4, -11), (30 + i * 5, -2)), '8a4c2c', .8) for i in range(3)]
    s.fill(s.poly((6, -42), (18, -42), (21, -58), (3, -58)), '5a3020', gloss=True); s.fill(s.rect(0, -62, 24, -57, 2), 'fff2dc'); [s.fill(s.el(x, y - max(0, -a) * 4, q), 'fffaf0', gloss=q > 5) for x, y, q in ((11, -67, 5), (3, -73, 6), (-6, -79, 4.4))]
def kraken(s):  # 먹물 초코 크라켄
    a = s.arm; l = s.leg
    for i, x in enumerate((-30, -18, -6, 6, 18, 30)):
        w = (l if i % 2 else -l) * 3; t = s.fill(s.line(9, (x * .55, -20), (x, -9 + w * .4), (x * 1.22, -3 - abs(x) * .16 + w)), '8858b8' if i % 2 else '7a4aa8', gloss=True); [s.dot(x * .8 + k * 3, -6 + w * .4, 'ffd0f0', 2, 2) for k in (0, 1)]
    for k in (-1, 1): y = -38 - (a * 20 if k > 0 else 0); s.fill(s.line(8, (k * 17, -26), (k * 33, -24 + y * .1), (k * 37, y)), '9868c8', gloss=True); s.fill(s.el(k * 36, y - 2, 6, 5), '9868c8')
    s.fill(s.el(0, -44, 25, 27), '9868c8', gloss=True); [s.fill(s.el(x, y, q), 'b48ce0', edge=False) for x, y, q in ((-13, -60, 4), (-5, -66, 2.6), (14, -62, 3))]
    s.fill(s.el(0, -67, 17, 6) | s.el(-12, -62, 3.4, 7) | s.el(0, -61, 4, 8) | s.el(13, -62, 3.2, 5), '6a3a24', gloss=True); s.fill(s.star(0, -73, 6), STAR, gloss=True)
    s.eyes(2, -41, 9, s.eye, 7, 5, white=True); s.mouth(2, -31, s.mou)

# ---------------- 구름섬 ----------------
def eclair(s):  # 에클레어 천둥새
    a = s.arm; s.up += 9; f = s.leg * 5 + a * 6
    for k in (-1, 1): s.fill(s.poly((k * 12, -34), (k * 30, -56 - f), (k * 50, -46 - f), (k * 41, -38 - f * .6), (k * 45, -28 - f * .4), (k * 32, -25), (k * 28, -16), (k * 12, -20)), '6c5ad0', gloss=True); s.fill(s.poly((k * 26, -47 - f), (k * 46, -44 - f), (k * 30, -36 - f * .6)), 'ffe060', edge=False)
    s.fill(s.poly((-7, -8), (7, -8), (15, 4), (4, -1), (0, 6), (-4, -1), (-15, 4)), '6c5ad0'); s.fill(s.el(0, -26, 16, 20), 'f4c878', gloss=True); s.fill(s.el(0, -33, 15, 11) | s.el(-9, -24, 3, 5) | s.el(2, -22, 3.4, 6) | s.el(10, -25, 3, 4), '6a3a24', gloss=True)
    s.fill(s.el(0, -49, 14, 12), '7c6ae0', gloss=True); s.fill(s.el(2, -46, 10, 8), 'f4f0ff', edge=False); s.eyes(3, -48, 5, s.eye, 6, 4); s.fill(s.poly((-1, -43), (11, -42), (3, -36)), 'ffb030', gloss=True)
    s.fill(s.poly((2, -76), (-8, -62), (0, -62), (-5, -54), (9, -66), (2, -66), (8, -76)), 'ffe850', gloss=True); [s.fill(s.line(2, (k * 5, -8), (k * 6, 0)), 'ffb030') for k in (-1, 1)]
def clown(s):  # 별사탕 광대
    a = s.arm; [s.fill(s.el(k * 10, -3 - max(0, s.leg * k) * 3, 9, 4), 'ffcc40' if k > 0 else '5ac0f0', gloss=True) for k in (-1, 1)]
    m = s.fill(s.poly((-13, -36), (13, -36), (19, -6), (-19, -6)), '5ac0f0', gloss=True); s.fill(m & (s.x > 0), 'ffe070'); [s.fill(s.el(0, y, 3), 'ffffff', gloss=True) for y in (-27, -17)]
    for i in range(7): s.fill(s.el(-15 + i * 5, -36 + (i % 2), 4), ['ffffff', 'b898f8'][i % 2])
    for k, c in ((-1, '70d878'), (1, 'b080f0')): s.fill(s.el(k * 17, -52, 9) | s.el(k * 15, -61, 7), c, gloss=True)
    s.fill(s.el(0, -52, 17, 14), 'fff4ea', gloss=True); s.eyes(1, -53, 6.5, s.eye, 6, 4); s.fill(s.el(1, -47, 3.6), 'ff4a5c', gloss=True); s.mouth(1, -42, 'D' if s.mou == 'u' else s.mou); s.fill(s.star(9, -57, 4), '58b8ff', flat=True, edge=False)
    s.fill(s.poly((-12, -63), (12, -63), (3, -86)), 'b080f0', gloss=True); s.fill(s.el(3, -87, 4), STAR, gloss=True); [s.fill(s.el(x, y, 1.8), 'fff0a0', flat=True) for x, y in ((-4, -67), (4, -70), (1, -77))]
    hands(s, 25, -30, 'ffffff', 4.6); [s.fill(s.el(x, y - a * 8, 4.4), c, gloss=True) for x, y, c in ((-29, -44, 'ff9a40'), (30, -46, '70d878'), (36, -60, '58b8ff'))]
def genie(s):  # 소다 지니
    a = s.arm; l = s.leg; s.fill(s.rect(-9, -9, 9, 1, 3), '58d0c0', gloss=True); s.fill(s.rect(-6, -13, 6, -8, 1), STAR)
    s.fill(s.poly((-4, -12), (4, -12), (15 + l, -24), (17, -38), (-17, -38), (-11 + l, -24)), '70e4ec', gloss=True); [s.fill(s.el(x, y, q), 'e4feff', flat=True, edge=False) for x, y, q in ((-4, -20, 2), (4, -26, 2.6), (-3, -31, 1.6))]
    s.fill(s.el(0, -40, 21, 12), '58d0e0', gloss=True); s.fill(s.poly((-9, -50), (9, -50), (5, -32), (-5, -32)), 'ffb040'); s.fill(s.rect(-15, -33, 15, -28, 2), STAR, gloss=True)
    for k in (-1, 1): y = -36 - (a * 18 if k > 0 else a * 4); s.fill(s.line(9, (k * 20, -42), (k * 30, y)), '70e4ec', gloss=True); s.fill(s.rect(k * 30 - 5, y - 3, k * 30 + 5, y + 2, 1), STAR); s.fill(s.el(k * 32, y - 6, 6), '8cf0f4', gloss=True)
    s.fill(s.el(0, -58, 15, 13), '8cf0f4', gloss=True); s.eyes(2, -58, 5.5, s.eye, 6, 4); s.mouth(2, -51, s.mou); s.fill(s.poly((-3, -47), (5, -47), (1, -40)), '3a4a90')
    s.fill(s.el(0, -71, 15, 6), 'fbf4ff', gloss=True); s.fill(s.el(0, -76, 9, 6), 'fbf4ff', gloss=True); s.fill(s.el(0, -71, 3.6), 'ff5a78', gloss=True); s.fill(s.poly((-2, -80), (3, -93), (5, -80)), 'b898f8')
def ballet(s):  # 태엽 발레리나
    a = s.arm; l = s.leg; s.fill(s.el(0, -2, 17, 5), 'ffe8b0', gloss=True); s.fill(s.line(3.4, (0, -18), (0, -3)), 'ffeadc'); s.fill(s.line(3.4, (2, -18), (11 + l * 3, -12 - abs(a) * 8)), 'ffeadc'); s.fill(s.poly((-2, -6), (3, -6), (1, 1)), 'b080f0')
    s.fill(s.ring(-22, -35, 8, 3.4) | s.ring(-22, -47, 8, 3.4) | s.rect(-16, -43, -5, -38), STAR, gloss=True)
    for r, y, c in ((26, -20, 'c8b0fa'), (22, -23, 'e0d0ff'), (17, -26, 'fbf6ff')): s.fill(s.el(0, y, r, 6 + l * .5) | s.star(0, y, r + 2, 14, .84) & s.el(0, y, r + 2, 8), c, gloss=True)
    s.fill(s.poly((-8, -44), (8, -44), (6, -26), (-6, -26)), 'b080f0', gloss=True); s.fill(s.star(0, -36, 3.4), STAR, flat=True)
    for k in (-1, 1): s.fill(s.line(3.6, (k * 8, -41), (k * 19, -52 - a * 5), (k * 9, -72 - a * 4 if k > 0 else -58)), 'ffeadc')
    s.fill(s.el(0, -56, 15, 12.5), '8a5a3c', gloss=True); s.fill(s.el(0, -71, 6.5, 6), '8a5a3c', gloss=True); s.fill(s.el(1, -53, 12, 9.4), 'ffeadc'); s.fill(s.poly((-12, -56), (-6, -65), (9, -65), (13, -55), (2, -60)), '8a5a3c'); s.fill(s.rect(-7, -68, 7, -65, 1), 'b080f0')
    s.eyes(2, -53, 5.2, s.eye, 6, 4); s.mouth(2, -46.6, s.mou); [s.fill(s.el(2 + k * 8, -48.6, 2), 'ffb0a0', flat=True, edge=False) for k in (-1, 1)]
cast.BOSS.update({'pancake': (pancake, 88, 82), 'queenbee': (queenbee, 88, 94), 'toast': (toast, 84, 88), 'rex': (rex, 104, 84), 'snowman': (snowman, 84, 98), 'penguin': (penguin, 88, 78), 'yeti': (yeti, 100, 92), 'harp': (harp, 88, 98),
    'golem': (golem, 104, 90), 'pepper': (pepper, 76, 88), 'train': (train, 102, 96), 'kraken': (kraken, 104, 90), 'eclair': (eclair, 114, 100), 'clown': (clown, 92, 104), 'genie': (genie, 92, 104), 'ballet': (ballet, 74, 92)})

# ---------------- 장치 ----------------
def both(f): return lambda on: (lambda s: f(s, on))
def syrup(s, on): s.fill(s.rect(-12, -36 if on else -14, 12, 0, 5), 'c8702c' if on else '8a6a50', gloss=on); on and (s.fill(s.rect(-7, -46, 7, -35, 2), 'e8a040'), s.fill(s.rect(-8, -52, 8, -45, 2), STAR, gloss=True), s.fill(s.rect(-12, -27, 12, -12), 'fff6e0', flat=True), s.fill(s.heart(0, -20, 4), 'c8702c', flat=True, edge=False)); on or s.fill(s.el(12, -2, 18, 5), 'e0a040', gloss=True)
def smoker(s, on): s.fill(s.rect(-12, -30, 10, 0, 3), 'b0bccc', gloss=True); s.fill(s.poly((-12, -30), (10, -30), (16, -46), (8, -48)), 'd0dcec'); s.fill(s.rect(10, -24, 20, -4, 2), 'a06a40'); on and [s.fill(s.el(x, y, q), 'fbfdff', gloss=q > 5) for x, y, q in ((15, -52, 5), (6, -60, 6.4), (15, -69, 4.6))]
def plug(s, on): s.fill(s.rect(-16, -44, 16, 0, 4), 'f4f0e4' if on else 'b8b4ac', gloss=on); s.fill(s.rect(-11, -37, 11, -17, 3), 'd8d2c4'); [s.fill(s.rect(x - 1.5, -33, x + 1.5, -23), INK, flat=True) for x in (-5, 5)]; s.fill(s.el(0, -8, 3.4), '70e080' if on else '5a5a5a', gloss=on); on and s.fill(s.poly((2, -64), (-7, -52), (-1, -52), (-3, -44), (7, -56), (1, -56)), STAR, flat=True)
def basket(s, on): on and [s.fill(s.el(x, y, 6), c, gloss=True) for x, y, c in ((-10, -24, 'f8b030'), (8, -26, '8ad05a'), (-1, -30, 'b070e0'), (14, -20, 'f8d040'), (-16, -19, '8ad05a'))]; s.fill(s.poly((-22, -20), (22, -20), (16, 0), (-16, 0)), 'd09850', gloss=True); [s.tone(s.rect(-22, y, 22, y + 1.6), '8a5a28', .7) for y in (-14, -8)]; on and s.fill(s.ring(0, -20, 20, 3) & (s.y < -22), 'b07c38')
def stove(s, on): s.fill(s.rect(-16, -36, 16, -4, 4), '4a4a68', gloss=True); s.fill(s.rect(4, -62, 12, -35, 1), '5c5c7c'); s.fill(s.rect(-10, -26, 10, -10, 3), 'ffb030' if on else '2a2a40', flat=True); on and s.fill(s.poly((-6, -11), (-7, -18), (-2, -16), (0, -25), (4, -17), (7, -19), (6, -11)), 'fff0a0', flat=True, edge=False); [s.fill(s.rect(x - 2, -4, x + 2, 0), '3a3a54') for x in (-12, 12)]
def fishbox(s, on): on and [s.fill(s.el(x, y, 9, 4, r) | s.poly((x + 7, y), (x + 13, y - 5), (x + 13, y + 5)), c, gloss=True) for x, y, r, c in ((-5, -27, .3, '7ab8e8'), (3, -33, -.3, 'ffb060'), (-2, -40, .1, '8cd8c0'))]; s.fill(s.rect(-20, -22, 20, 0, 1), 'c88c50', gloss=True); [s.tone(s.rect(-20, y, 20, y + 1.6), '7a4c20', .8) for y in (-15, -8)]
def bonfire(s, on): s.fill(s.line(6, (-15, -3), (13, -9)) | s.line(6, (15, -3), (-13, -9)), '8a5030', gloss=True); on and (s.fill(s.poly((-13, -8), (-16, -26), (-7, -20), (0, -50), (8, -22), (16, -30), (13, -8)), 'ff9030', gloss=True), s.fill(s.poly((-6, -8), (-7, -18), (0, -32), (7, -18), (6, -8)), 'fff0a0', flat=True, edge=False)); on or s.fill(s.el(0, -8, 8, 3), '6a6a7a')
def prism(s, on): s.fill(s.rect(-12, -6, 12, 0, 2), 'b0a0e0'); s.fill(s.poly((0, -58), (17, -10), (-17, -10)), 'd8f8ff' if on else '8c98b8', gloss=on); on and [s.tone(s.line(2, (2, -32), (16, -26 + i * 4)), c, .9) for i, c in enumerate(('ffe070', '8ce080', '70c0ff', 'c090ff'))]; on or s.fill(s.line(1.6, (-2, -44), (4, -30), (-3, -18)), INK, flat=True, edge=False)
def valve(s, on): s.fill(s.rect(-10, -30, 10, 0, 2), '8ca8c8', gloss=True); s.fill(s.rect(8, -22, 22, -13, 2), '8ca8c8'); s.fill(s.rect(-2, -40, 2, -29), 'b0c4dc'); s.fill(s.ring(0, -46, 11, 4) | s.rect(-9, -47.5, 9, -44.5) | s.rect(-1.5, -55, 1.5, -37), '58b0f0' if on else '6a7488', gloss=on); s.fill(s.poly((-5, -15), (0, -25), (5, -15)) | s.el(0, -13, 5), 'fffdf8', flat=True); on or s.fill(s.el(20, -2, 16, 5), 'fffdf8')
def yogurt(s, on): s.fill(s.poly((-16, -32), (16, -32), (12, 0), (-12, 0)), 'fbfdff' if on else 'c0c8d4', gloss=on); s.fill(s.rect(-15, -22, 15, -10), '70c8f0', flat=True); s.fill(s.el(0, -16, 4), 'ffffff', flat=True, edge=False); s.fill(s.el(0, -32, 17, 5), 'ffffff' if on else '8a94a8', gloss=True); on and (s.fill(s.el(0, -37, 9, 5) | s.el(1, -42, 5, 4), 'ffffff', gloss=True), s.fill(s.el(-7, -39, 3.4), '7a68d8', gloss=True))
def switch(s, on): s.fill(s.rect(-18, -8, 18, 0, 2), '5a5470', gloss=True); s.tilt = -.5 if on else .6; s.fill(s.line(4, (0, -5), (0, -44)), 'c0c8d8'); s.fill(s.el(0, -48, 7), 'ffc040' if on else '8a7a60', gloss=on); s.tilt = 0; s.fill(s.rect(-7, -14, 7, -6, 2), '7a7498')
def harpoon(s, on): s.fill(s.poly((-16, 0), (-6, -20), (6, -20), (16, 0)), 'a06a40', gloss=True); s.fill(s.rect(-7, -28, 7, -18, 2), '5c6c8c'); on and (s.fill(s.line(4, (-14, -18), (14, -44)), 'c8d4e4'), s.fill(s.poly((10, -48), (24, -54), (18, -38)), 'e8f0fa', gloss=True)); on or s.fill(s.line(2.4, (-10, -22), (4, -34)), '8a7a60')
def rod(s, on): s.fill(s.el(0, -3, 14, 5), '8c94b0', gloss=True); s.fill(s.line(3.4, (0, -4), (0, -52)), 'c8d0e0' if on else '7c8098'); [s.fill(s.el(0, y, 5, 2), 'ffc850' if on else '8a8070') for y in (-18, -30)]; s.fill(s.el(0, -56, 6), 'ffe060' if on else '7c8098', gloss=on); on and [s.fill(s.line(1.8, *q), 'fff8c0', flat=True) for q in (((-8, -66), (-13, -60), (-9, -58), (-14, -51)), ((8, -66), (13, -60), (9, -58), (14, -51)))]
def balloon(s, on):
    s.fill(s.rect(-7, -6, 7, 0, 2), '8c70c8')
    for x, y, c in ((-10, -48, '70d878'), (10, -52, '58b8ff'), (0, -62, 'ffc840')) if on else (): s.fill(s.line(1, (0, -5), (x, y)), 'ffffff', flat=True); s.fill(s.el(x, y, 9, 10.5), c, gloss=True)
    on or [s.fill(s.el(x, y, 4, 2.4, r), c) for x, y, r, c in ((-12, -3, .4, '70d878'), (13, -4, -.3, '58b8ff'), (3, -11, .9, 'ffc840'))]
def cork(s, on): s.fill(s.rect(-15, -40, 15, 0, 6), '58c8b8' if on else '5c8c88', gloss=on); s.fill(s.poly((-15, -38), (-6, -52), (6, -52), (15, -38)), '70d8c8' if on else '6c9c98'); s.fill(s.rect(-15, -27, 15, -12), 'fff6d0', flat=True); s.fill(s.star(0, -19, 5), 'f0a030', flat=True, edge=False); on and s.fill(s.rect(-7, -62, 7, -51, 2), 'd8a060', gloss=True); on or s.fill(s.el(0, -52, 6, 2), '2a4a48', flat=True)
def key(s, on): s.fill(s.rect(-16, -12, 16, 0, 3), 'b090e0', gloss=True); s.fill(s.line(5, (0, -10), (0, -34)), STAR if on else '8a8070'); s.fill((s.ring(-9, -44, 10, 4.4) | s.ring(9, -44, 10, 4.4)) if on else (s.ring(0, -51, 8, 3.6) | s.ring(0, -38, 8, 3.6)), STAR if on else '8a8070', gloss=on)
fourth.RIG.update({n: both(f) for n, f in dict(syrup=syrup, smoker=smoker, plug=plug, basket=basket, stove=stove, fishbox=fishbox, bonfire=bonfire, prism=prism, valve=valve, yogurt=yogurt, switch=switch, harpoon=harpoon, rod=rod, balloon=balloon, cork=cork, key=key).items()})

# ---------------- 무대: 지역의 바탕 위에 보스마다 다른 바닥 ----------------
def base(c, c2, k=20):  # 체크무늬 바탕
    s = blank(c); x, y = s.x.astype(int) + 1000, s.y.astype(int) + 1000; wash(s, ((x // k) + (y // k)) % 2 == 0, c2, .55); return s
def disc(s, rx, ry, c, line, lw=4): wash(s, s.el(4, 8, rx + 5, ry + 5), '3a2a50', .22); m = s.el(0, 0, rx, ry); wash(s, m, c, 1); rim(s, m, line, lw); return m
def dots(s, n, rx, ry, f): [f(math.cos(i * TAU / n) * rx, math.sin(i * TAU / n) * ry, i) for i in range(n)]
def st_pancake():  # 씨름판
    s = base('f0e0b0', 'e4cc90'); disc(s, 216, 146, 'f8e4b4', 'c8a060', 9); wash(s, s.ring(0, 0, 196, 5, 130), 'd8b878', 1); [wash(s, s.rect(x - 3, -24, x + 3, 24), 'fffdf0', 1) for x in (-34, 34)]
    dots(s, 16, 206, 138, lambda x, y, i: s.fill(s.el(x, y, 4), 'fff8dc', flat=True, edge=False)); noise(s, s.el(0, 0, 190, 124), ['e0c080'], .002); return s
def st_queenbee():  # 벌집 바닥
    s = blank('ffe08a'); x, y = s.x, s.y
    for j in range(-9, 10):
        for i in range(-13, 14): X, Y = i * 27 + (j % 2) * 13.5, j * 24; wash(s, s.el(X, Y, 12.4, 12.4), ['ffd060', 'ffd874', 'f8c850'][(i * 7 + j * 3) % 3], 1)
    m = s.el(0, 0, 96, 66); wash(s, m, 'fff2c0', 1); rim(s, m, 'd89c30', 4); s.fill(s.poly(*[(44 * math.cos(a * TAU / 6), 30 * math.sin(a * TAU / 6)) for a in range(6)]), 'ffd860', flat=True); return s
def st_toast():  # 조리대
    s = base('dfe8ee', 'c8d6e0', 32); m = s.rect(-250, -160, 250, 160, 22); wash(s, m, 'eef4f6', .85); rim(s, m, '90a8bc', 4); [wash(s, s.rect(-230, y, 230, y + 3), 'c4d4de', 1) for y in range(-140, 150, 28)]
    m = s.rect(-70, -48, 70, 48, 14) | s.el(-38, -44, 34, 22) | s.el(38, -44, 34, 22); wash(s, m, 'f0d8a0', 1); rim(s, m, 'b88848', 5); noise(s, m, ['d8b470'], .006); return s
def st_rex():  # 공룡 발자국이 찍힌 과수원
    s = base('cfeaa8', 'bcdc90', 40); disc(s, 250, 168, 'dcf0b4', '8cb860', 5)
    for x, y, r in ((-130, -50, 0), (-40, 40, 1), (60, -50, 0), (140, 56, 1)): [wash(s, s.el(x + a, y + b, c, d), 'b0d080', 1) for a, b, c, d in ((0, 6, 15, 12), (-15, -11, 6, 9), (0, -17, 6, 10), (15, -11, 6, 9))]
    noise(s, s.el(0, 0, 250, 168), ['a8cc74', 'f8fff0'], .002); return s
def st_snow():  # 눈밭에 남은 세 형제의 발자국
    s = blank('dceefb'); disc(s, 262, 178, 'f0f8ff', 'a8cce8', 5); [wash(s, s.ring(x, y, r, 3, r * .68), 'c4dcf0', 1) for x, y, r in ((0, 30, 110), (0, -40, 76), (0, -94, 46))]; [s.fill(s.el(0, y, 5, 4), '8cb0d0', flat=True, edge=False) for y in (-50, -28, 20, 48)]; noise(s, s.el(0, 0, 262, 178), ['ffffff', 'c8e0f4'], .003); return s
def st_penguin():  # 얼음 갑판
    s = blank('7cc0ea'); m = s.rect(-286, -190, 286, 190, 26); wash(s, m, 'd4effc', 1); rim(s, m, '5c9cd0', 5); [wash(s, s.rect(x, -186, x + 2, 186) & m, 'a4d4ee', 1) for x in range(-264, 280, 44)]
    wash(s, s.ring(0, 0, 90, 5, 62), '5c9cd0', .9); s.fill(s.line(7, (0, -36), (0, 34)) | s.line(6, (-20, -20), (20, -20)) | s.line(7, (-32, 12), (-20, 30), (0, 36), (20, 30), (32, 12)) | s.ring(0, -42, 8, 4), '5c9cd0', flat=True, edge=False); return s
def st_yeti():  # 얼음 동굴
    s = blank('a8d0ec'); r = np.random.default_rng(5); disc(s, 260, 176, 'd0eaf8', '78a8d0', 6)
    for _ in range(22): x, y = r.uniform(-220, 220), r.uniform(-140, 140); wash(s, s.poly((x - 16, y + 6), (x - 4, y - 9), (x + 15, y - 3), (x + 9, y + 9)) & s.el(0, 0, 250, 166), 'e4f6ff', .9)
    wash(s, s.ring(0, 0, 120, 5, 80), '98c4e4', .8); return s
def st_harp():  # 오선지가 얼어붙은 공연장
    s = blank('b4ccf4'); disc(s, 256, 172, 'e8f0ff', '8ca4dc', 5); [wash(s, s.ring(0, 0, r, 2, r * .68), 'b8c8f0', 1) for r in range(70, 250, 22)]
    dots(s, 10, 168, 114, lambda x, y, i: (s.fill(s.el(x, y, 6, 4.6), '7c8cd8', flat=True, edge=False), s.fill(s.line(2, (x + 5, y), (x + 5, y - 18)), '7c8cd8', flat=True, edge=False))); return s
def st_golem():  # 브라우니 채석장
    s = base('b88860', 'a87850', 40); m = s.rect(-268, -182, 268, 182, 20); wash(s, m, 'e0b888', .8); rim(s, m, '7a4c30', 5); x, y = s.x.astype(int) + 1000, s.y.astype(int) + 1000; wash(s, m & ((x % 40 < 2) | (y % 40 < 2)), 'b08058', .8)
    wash(s, s.rect(-74, -52, 74, 52, 8), 'f4d8ac', 1); rim(s, s.rect(-74, -52, 74, 52, 8), 'a06c40', 4); noise(s, m, ['c89868'], .003); return s
def st_pepper():  # 매운 가마솥
    s = blank('c09058'); disc(s, 262, 178, 'f0d498', '8a5a30', 7); wash(s, s.ring(0, 0, 220, 6, 150), 'd0a058', 1); [s.fill(s.poly(*[(r * math.cos(a), r * .68 * math.sin(a)) for a in (i * TAU / 8 - .07, i * TAU / 8 + .07)], (70 * math.cos(i * TAU / 8), 48 * math.sin(i * TAU / 8))), 'b8d070', flat=True, edge=False) for i in range(8) for r in (196,)]; wash(s, s.el(0, 0, 62, 42), 'fff0c4', 1); rim(s, s.el(0, 0, 62, 42), 'c89048', 3); return s
def st_train():  # 선로 셋
    s = base('d8c098', 'ccb084', 32); r = np.random.default_rng(3); noise(s, np.ones_like(s.x, bool), ['b89868', 'f0e0c0'], .004)
    for y in (-128, 0, 128): [s.fill(s.rect(x, y - 24, x + 12, y + 24, 2), 'a87848', flat=True) for x in range(-320, 320, 28)]; [s.fill(s.rect(-320, y + k * 15 - 3, 320, y + k * 15 + 3), 'e4ecf4', flat=True) for k in (-1, 1)]
    return s
def st_kraken():  # 초코 늪의 나무 데크
    s = blank('6c4c70'); x, y = s.x, s.y; [wash(s, abs(y - i * 18 - 5 * np.sin(x / 28 + i)) < 1.4, '8c6c98', .8) for i in range(-14, 15)]
    m = s.el(0, 0, 268, 176); wash(s, np.roll(m, 9, 0) & ~m, '4a3050', .9); wash(s, m, 'e0c498', 1); [wash(s, s.rect(-280, j, 280, j + 2) & m, 'b89060', 1) for j in range(-170, 180, 22)]; rim(s, m, 'a07848', 5); wash(s, s.ring(0, 0, 100, 5, 66), 'b89060', .9); return s
def st_eclair():  # 번개 무늬 제단
    s = blank('7c88d8'); fifth.sky_floor(s, 6); disc(s, 258, 174, 'e4e4ff', '5c60b8', 6); dots(s, 8, 190, 128, lambda x, y, i: s.fill(s.poly((x + 2, y - 14), (x - 8, y + 2), (x - 1, y + 2), (x - 3, y + 14), (x + 8, y - 3), (x + 1, y - 3)), 'fff0a0', flat=True, edge=False)); wash(s, s.el(0, 0, 92, 62), 'f8f8ff', 1); rim(s, s.el(0, 0, 92, 62), 'a0a4e8', 4); return s
def st_clown():  # 서커스 천막
    s = blank('8c80d8'); g = np.arctan2(s.y / .68, s.x); wash(s, ((g + math.pi) / TAU * 20).astype(int) % 2 == 0, 'a89cec', 1); m = disc(s, 250, 170, 'fff8e4', '6c5cb8', 7); wash(s, m & (((g + math.pi) / TAU * 16).astype(int) % 2 == 0), 'ffeec0', 1); wash(s, s.el(0, 0, 72, 49), 'c8ecff', 1); rim(s, s.el(0, 0, 72, 49), '6c9cd8', 4); s.fill(s.star(0, 0, 34), 'fff0a0', flat=True, edge=False); return s
def st_genie():  # 탄산 온천
    s = blank('90d8e8'); r = np.random.default_rng(2); m = s.el(0, 0, 264, 178); wash(s, m, 'd8f8f8', 1); rim(s, m, '5cb0c8', 5)
    for _ in range(60): x, y, q = r.uniform(-240, 240), r.uniform(-156, 156), r.uniform(4, 15); wash(s, s.ring(x, y, q, 2, q * .8) & m, 'a8e4ec', 1)
    wash(s, s.el(0, 0, 84, 57), 'f4ffff', 1); wash(s, s.ring(0, 0, 84, 5, 57), 'f0c860', 1); return s
def st_ballet():  # 오르골 속 시계판
    s = blank('a898dc'); m = disc(s, 260, 176, 'f4eefe', '7c68b8', 7); wash(s, s.ring(0, 0, 232, 4, 157), 'c8b4ec', 1)
    dots(s, 12, 204, 138, lambda x, y, i: s.fill(s.rect(x - 5, y - 8, x + 5, y + 8, 2) if i % 3 == 0 else s.el(x, y, 5), 'a088d8', flat=True, edge=False)); wash(s, s.ring(0, 0, 110, 3, 74), 'd8c8f4', 1); wash(s, s.el(0, 0, 46, 31), 'ffeab0', 1); rim(s, s.el(0, 0, 46, 31), 'd0a040', 3); return s
fourth.STAGE.update({'pancake': st_pancake, 'queenbee': st_queenbee, 'toast': st_toast, 'rex': st_rex, 'snowman': st_snow, 'penguin': st_penguin, 'yeti': st_yeti, 'harp': st_harp, 'golem': st_golem, 'pepper': st_pepper, 'train': st_train, 'kraken': st_kraken, 'eclair': st_eclair, 'clown': st_clown, 'genie': st_genie, 'ballet': st_ballet})

# ---------------- 펫 ----------------
F = fifth.feet_
def head(s, c, x=0, y=-10, rx=8, ry=6.4): s.fill(s.el(x, y, rx, ry), c, gloss=True)
def ears(s, c, c2, h=6): [(s.fill(s.poly((x - 3, -13), (x + k, -13 - h), (x + 3, -12)), c), s.fill(s.poly((x - 1, -13.6), (x + k * .7, -11 - h), (x + 1.4, -13)), c2, flat=True, edge=False)) for x, k in ((-5, -1), (5, 1))]
def p_duck(s, f): F(s, 'ff9a30', f, 3); s.fill(s.el(-2, -6, 8, 5.6) | s.poly((-8, -8), (-12, -12 - f), (-5, -10)), 'ffe48a', gloss=True); s.fill(s.el(-3, -6 - f, 4, 2.8), 'ffd050'); head(s, 'ffe48a', 3, -13, 6, 5.6); s.fill(s.el(3, -18, 4.6, 2) | s.el(0, -16.4, 1.4, 2.2), 'b8682a'); s.eyes(4, -13, 2.4, 'o', 3, 2); s.fill(s.el(9.4, -11, 3, 1.8), 'ff9a30')
def p_mouse(s, f): s.fill(s.line(1.6, (-6, -3), (-11, -5 - f), (-12, -10)), 'f0c0a0', flat=True); F(s, 'f0c0a0', f); [s.fill(s.el(x, -15.5, 4.2), 'ffd860') for x in (-6, 6)]; [s.fill(s.el(x, -15.5, 2.2), 'f0a040', flat=True, edge=False) for x in (-6, 6)]; s.fill(s.el(0, -8.4, 8.4, 7.4), 'ffe070', gloss=True); [s.fill(s.el(x, y, 1.4), 'f0b030', flat=True, edge=False) for x, y in ((-5, -5), (5, -12), (-3, -12))]; s.eyes(1, -9, 3, 'o'); s.mouth(1, -6.4)
def p_frog(s, f): [s.fill(s.el(k * 6, -2.4, 4, 2.4), '58b048') for k in (-1, 1)]; s.fill(s.el(0, -7, 9, 6.4), '8cdc70', gloss=True); [s.tone(s.line(1.2, (x, -13), (x * 1.3, -4)), '4ca040', .7) for x in (-5, 0, 5)]; [s.fill(s.el(k * 5, -13, 3.4), '8cdc70') for k in (-1, 1)]; [s.fill(s.el(k * 5, -13.2, 2.2), 'ffffff', flat=True) for k in (-1, 1)]; [s.dot(k * 5 + .5, -13, '3a1830', 2, 2) for k in (-1, 1)]; s.fill(s.el(0, -5, 5, 2.6), 'ffb0a0', edge=False, flat=True); s.mouth(0, -7)
def p_snail(s, f): s.fill(s.el(2, -2.4, 11, 2.6), 'ffe8c8', gloss=True); s.fill(s.el(-2, -9, 7.6), 'e8a860', gloss=True); s.fill(s.ring(-2, -9, 5.4, 1.5), 'fff4e0', flat=True, edge=False); s.fill(s.el(-2, -9, 2), 'fff4e0', flat=True, edge=False); s.fill(s.el(9, -7, 3.6, 4.4), 'ffe8c8', gloss=True); [s.fill(s.line(1.2, (9 + k, -10), (9 + k * 2.4, -14 - f)), 'e8c8a0', flat=True) for k in (-1, 1)]; s.eyes(10, -7, 1.8, 'o', 3, 2, blush=None)
def p_hedgehog(s, f): s.fill(s.star(-2, -8, 11, 14, .76), '8a5838'); F(s, 'f0c8a0', f); s.fill(s.el(3, -6.4, 6.6, 5.4), 'ffe4c8', gloss=True); s.eyes(3.6, -7.4, 2.6, 'o'); s.dot(9.4, -6, '3a1830', 2, 2); s.fill(s.el(-4, -13, 2), 'ffd060', edge=False); s.mouth(5, -4.6)
def p_penguin(s, f): [s.fill(s.el(k * 3.6 + f * k * .6, -1.6, 2.8, 1.6), 'ffa030') for k in (-1, 1)]; s.fill(s.el(0, -9, 8, 8.6), '4a6cb8', gloss=True); s.fill(s.el(1, -7.4, 5.4, 6), 'ffffff', edge=False); [s.fill(s.el(k * 8, -8 - f, 2, 4.4, k * -.4), '3c5a9c') for k in (-1, 1)]; s.eyes(1, -10, 2.8, 'o'); s.fill(s.poly((-.6, -8), (3.6, -8), (1.5, -5.6)), 'ffa030'); s.fill(s.rect(-7, -5.4, 7, -3.4, 1), 'ff9a50', edge=False)
def p_bee(s, f): [s.fill(s.el(k * 5 - 2, -16 - f * 1.6, 5, 3.4, k * -.5), 'dcf4ff', gloss=True) for k in (-1, 1)]; m = s.fill(s.el(-1, -8.6, 9, 6.6), 'ffd040', gloss=True); [s.tone(s.rect(x, -18, x + 2.6, 0) & m, '5a3420', .95) for x in (-7, -2.4)]; s.fill(s.poly((-9, -9.6), (-13, -8.6), (-9, -7.4)), '5a3420'); s.eyes(5, -9.4, 2.2, 'o'); s.mouth(5, -6.6)
def p_bat(s, f): [s.fill(s.poly((k * 5, -12), (k * 14, -17 - f * 3), (k * 13, -9 - f), (k * 9.4, -10), (k * 7, -6)), '7a4a34') for k in (-1, 1)]; [s.fill(s.poly((k * 2, -14), (k * 6.6, -20), (k * 6.6, -12)), '8a5038') for k in (-1, 1)]; head(s, '9a6044', 0, -9.6, 7.4, 7); s.eyes(0, -10, 3, 'o', white=True); [s.fill(s.poly((x - 1, -7), (x + 1, -7), (x, -4.6)), 'ffffff', flat=True, edge=False) for x in (-1.6, 1.8)]
def p_pig(s, f): F(s, 'f07890', f, 4); s.fill(s.el(0, -8, 9.4, 7.6), 'ffb0c0', gloss=True); [s.fill(s.poly((k * 3, -13), (k * 8, -18), (k * 8.4, -11)), 'ff90a8') for k in (-1, 1)]; s.fill(s.el(1.6, -6.6, 3.4, 2.4), 'ff90a8'); [s.dot(1.6 + k * 1.3, -6.6, '8a3048', 1, 2) for k in (-1, 1)]; s.eyes(1.4, -9.6, 4, 'o', blush=None); s.fill(s.star(0, -16.4, 4, 6, .5), '5cc050')
def p_squirrel(s, f): s.fill(s.el(-8, -9 - f, 5, 8, .2), 'd88848', gloss=True); s.fill(s.el(-9, -14 - f, 2.6, 3.4), 'ffe0b0', edge=False); F(s, 'b06a30', f); s.fill(s.el(1, -5, 5.6, 4.4), 'e09a58'); ears(s, 'd88848', 'ffe0b0', 5); head(s, 'e8a868', 1, -10.4, 7, 5.8); s.eyes(2, -10.6, 2.8, 'o'); s.fill(s.el(6.4, -4.6, 2.8, 2.6), 'a06030', gloss=True); s.fill(s.el(6.4, -6.8, 3, 1.2), '6a4020'); s.mouth(2, -7.8)
def p_panda(s, f): F(s, '3a3048', f, 4); s.fill(s.el(0, -6, 8, 5.4), 'fffaf4'); [s.fill(s.el(k * 7, -6, 2.4, 4), '3a3048') for k in (-1, 1)]; [s.fill(s.el(k * 6.4, -17, 3), '3a3048') for k in (-1, 1)]; head(s, 'ffffff', 0, -12, 8.6, 6.8); [s.fill(s.el(1 + k * 3.4, -11.6, 2.6, 2.8), '3a3048', flat=True, edge=False) for k in (-1, 1)]; [s.dot(1 + k * 3.4, -12, 'ffffff', 2, 2) for k in (-1, 1)]; s.dot(1, -9, '3a1830', 2, 1); s.fill(s.el(3, -3.6, 3, 2), '9cd870', edge=False)
def p_pony(s, f): [s.fill(s.line(2.6, (x, -5), (x + (f if i % 2 else -f) * 1.4, -1)), 'f0e8ff') for i, x in enumerate((-6, -2, 3))]; [s.fill(s.line(2.2, (-7, -9 + i), (-12, -7 + i * 2.4 - f)), c, flat=True) for i, c in enumerate(('ff8ab0', 'ffd860', '8ce0a0', '78c8ff'))]; s.fill(s.el(-1, -8, 7.4, 4.6), 'fffaff', gloss=True); head(s, 'fffaff', 7, -14, 5, 4.8); [s.fill(s.el(3 - i * .6, -17 + i * 3, 2.4), c) for i, c in enumerate(('ff8ab0', 'ffd860', '8ce0a0', '78c8ff'))]; s.fill(s.poly((6, -18), (10, -18), (9.6, -25)), 'ffe060'); s.eyes(8.4, -14, 1.8, 'o', 3, 2)
def p_specter(s, f): s.fill(s.el(0, -12, 8, 7.4) | s.poly((-8, -12), (8, -12), (9, -3 + f), (5, -5), (2, -1 - f), (-2, -5), (-5, -1 + f), (-9, -4)), 'f4ecff', gloss=True); s.eyes(1, -12, 3, 'o'); s.mouth(1, -8.6, 'o'); s.fill(s.el(0, -19, 4.6, 2.2), '9cc8ff', gloss=True); s.fill(s.el(0, -21.6, 2), STAR)
def p_whale(s, f): s.fill(s.poly((-7, -9), (-14, -15 - f * 2), (-12, -8), (-14, -4)), '8cacf0'); s.fill(s.el(0, -8.6, 10, 7), 'a4c4ff', gloss=True); s.fill(s.el(2, -5, 7, 3.2), 'ffffff', edge=False); s.fill(s.el(-2, -3.4 - f, 3, 1.8), '8cacf0'); s.eyes(5, -9.4, 2.4, 'o'); [s.fill(s.star(x, y - f, 2.2), STAR, flat=True) for x, y in ((-2, -19), (3, -21))]
def p_phoenix(s, f): s.fill(s.poly((-5, -6), (-14, -14 - f), (-11, -7), (-15, -4 + f), (-5, -3)), 'ff9030'); [s.fill(s.poly((k * 5, -10), (k * 12, -16 - f * 3), (k * 9, -5)), 'ff6a30') for k in (-1, 1)]; s.fill(s.el(0, -8, 7.4, 7.2), 'ffb040', gloss=True); s.fill(s.el(1, -5.4, 4.4, 3.6), 'fff0a0', edge=False); s.fill(s.poly((-4, -14), (-5, -22), (-1, -18), (1, -25), (3, -18), (6, -21), (4, -14)), 'ff6a30', gloss=True); s.eyes(1.4, -9.6, 2.8, 'o'); s.fill(s.poly((1, -7.6), (5.4, -7), (1.6, -5)), 'f04830')
def p_crowncat(s, f): s.fill(s.line(2.6, (-6, -4), (-11, -7), (-10, -13 - f)), 'fff4e0'); F(s, 'fff4e0', f); s.fill(s.poly((-5, -7), (5, -7), (8, -1), (-8, -1)), 'e84860'); ears(s, 'fff8ec', 'ffb0a0', 5); head(s, 'fffaf0', 0, -10, 8, 6); s.eyes(1, -9.6, 3, 'o'); s.mouth(1, -7); s.fill(s.poly((-5, -14), (-6, -21), (-2, -17.6), (0, -22), (2, -17.6), (6, -21), (5, -14)), STAR, gloss=True); s.fill(s.el(0, -16, 1.3), '58b8ff', flat=True, edge=False)
def p_galaxy(s, f): [s.fill(s.poly((k * 4, -9), (k * 14, -17 - f * 2), (k * 12, -8), (k * 13, -4)), '9a7cf8') for k in (-1, 1)]; F(s, '3c2c78', f); m = s.fill(s.el(0, -5.6, 6.4, 5), '4a3a98'); [s.fill(s.poly((x - 1.6, -16), (x * 1.7, -22), (x + 1.6, -15)), STAR) for x in (-4, 4)]; head(s, '5a48b0', 0, -12, 7.8, 6); [s.dot(x, y, c) for x, y, c in ((-5, -15, 'fff8c0'), (4, -16, '9ce8ff'), (-3, -4, 'fff8c0'), (2, -6, 'ffb0f0'), (6, -12, 'ffffff'))]; s.eyes(1, -12, 3, 'o', white=True); s.mouth(1, -8.6)
fifth.PETS.update({n[2:]: f for n, f in list(globals().items()) if n.startswith('p_')})
