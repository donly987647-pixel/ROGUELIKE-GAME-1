"""막마다 더 사는 잡몹 넷과 고유 정예 둘. 움직임은 scripts/tricks.gd에 있다"""
import math
import cast
from cast import feet
from fifth import cloud, STAR, LAV, SKYB, CREAM, NAVY
from lib import *
HONEY, WOOD, ICE, MINT, COAL, FIRE = 'ffb830', 'b8743c', 'bcecff', '8cecd0', '5a3436', 'ff8a2c'

# ---------------- 딸기 크림 초원 ----------------
def ant(s):  # 설탕 개미: 각설탕을 머리에 이고 줄지어 다닌다
    q = s.leg
    for i, x in enumerate((-9, -5, -1, 4)): s.fill(s.line(1.8, (x, -6), (x + q * (1 if i % 2 else -1) * 2 - 1, -.8)), '6a3a2a')
    s.fill(s.el(-8, -7, 5.4, 4.6), 'a8583a', gloss=True); s.fill(s.el(-1, -7, 3.2, 3), 'a8583a')
    s.fill(s.el(6, -9, 5.6, 5.2), 'c06a44', gloss=True)
    for x in (4, 9): s.fill(s.line(1.4, (x, -13), (x + 3, -17)), '6a3a2a'); s.fill(s.el(x + 3, -17, 1.4), HONEY)
    s.fill(s.rect(-11, -18 - max(0, s.arm) * 2, -3, -10 - max(0, s.arm) * 2, 1), 'ffffff'); s.tone(s.rect(-10, -14, -4, -11), 'c8dcf4', .6)
    s.eyes(7, -9, 2.4, s.eye, white=True, blush=None); s.mouth(7, -6.4, s.mou)
def bee(s):  # 꿀벌 사탕
    s.up += 6
    for k in (-1, 1): s.fill(s.el(k * 6, -17 - s.leg * k, 5, 3.4, k * .5), 'e4f6ff')
    s.fill(s.poly((-9, -8), (-15, -6 - s.arm), (-9, -4)), '5a4030')
    b = s.fill(s.el(0, -8, 9.6, 7.4), 'ffd030', gloss=True)
    for x in (-5.5, -1.5): s.tone(s.rect(x - 1.2, -18, x + 1.2, 2) & b, '5a3424', .95)
    for k in (-1, 1): s.fill(s.line(1.3, (4 + k * 2, -14), (5 + k * 4, -19)), '5a3424'); s.fill(s.el(5 + k * 4, -19, 1.4), 'ffb0c8')
    s.eyes(4, -8, 2.6, s.eye); s.mouth(4, -5, s.mou)
def sprout(s):  # 딸기 두더지싹: 흙에서 쏙 나와 씨를 뱉는다
    s.fill(s.el(0, -2, 13, 4), 'a8683a'); s.fill(s.el(-8, -3, 3.4, 2.4), 'c88448'); s.fill(s.el(8, -2, 3, 2), 'c88448')
    b = s.fill(s.poly((-8, -13), (-5, -17), (5, -17), (8, -13), (6, -5), (2, -2), (-2, -2), (-6, -5)), 'f04868', gloss=True)
    for x, y in ((-5, -13), (5, -14), (-4, -5), (4, -5), (0, -15)): s.dot(x, y, 'ffe070', 1, 2)
    for x, r in ((-5, -.9), (0, 0), (5, .9)): s.fill(s.el(x, -19 - (x == 0) * 2, 2.6, 4.4, r), '6cc850')
    s.eyes(0, -10.5, 3, s.eye); s.mouth(0, -7, s.mou)
def snail(s):  # 크림 달팽이
    s.fill(s.el(1, -2.4, 13, 2.8), 'ffe6b8'); s.fill(s.el(10, -7, 4.4, 5), 'ffe6b8', gloss=True)
    for x in (8, 12): s.fill(s.line(1.5, (x, -11), (x + .6, -16 - s.leg)), 'ffe6b8'); s.fill(s.el(x + .6, -16 - s.leg, 1.7), 'ffffff')
    s.fill(s.el(-3, -11, 9.4, 9), 'ffa8c4', gloss=True); s.tone(s.ring(-3, -11, 6.8, 1.7), 'fff6ea', .95); s.tone(s.ring(-2, -10.4, 3.4, 1.5), 'fff6ea', .95)
    s.fill(s.el(-4, -20, 2.4), 'e02848', gloss=True)
    s.eyes(10.6, -7.4, 1.9, s.eye); s.mouth(10.6, -4.6, s.mou)
def antqueen(s):  # 정예: 설탕 여왕개미
    q = s.leg
    for i, x in enumerate((-14, -8, -2, 5)): s.fill(s.line(2.6, (x, -10), (x + q * (1 if i % 2 else -1) * 2 - 2, -1)), '6a3a2a')
    s.fill(s.el(-11, -12, 9.4, 8.4), 'd0704a', gloss=True); [s.tone(s.line(1.6, (x, -22), (x - 1, -3)), 'ffe0a8', .5) for x in (-15, -10)]
    s.fill(s.el(1, -12, 4.6, 4.4), 'c06a44')
    s.fill(s.poly((-6, -18), (-20, -30), (-9, -28), (-2, -19)), 'fff0f6'); s.fill(s.el(10, -16, 9, 8.4), 'd87c50', gloss=True)
    s.fill(s.poly((3, -22), (2, -31), (7, -26), (10, -33), (13, -26), (18, -31), (17, -22)), 'ffd23c', gloss=True); s.fill(s.el(10, -25, 1.8), 'f04868')
    a = s.arm; s.fill(s.line(2, (17, -8), (21, -19 - a * 4)), 'ffffff'); s.fill(s.rect(17.6, -25 - a * 4, 24.4, -19 - a * 4, 1), 'ffffff')
    s.eyes(11, -16, 3.6, s.eye, 4, 3, white=True); s.mouth(11, -11.4, s.mou)
def honeybear(s):  # 정예: 꿀단지 곰
    feet(s, '9a5c2c', 6, 3.4); a = s.arm
    for k in (-1, 1): s.fill(s.el(k * 8, -33, 3.8), 'b8743c'); s.fill(s.el(k * 8, -33, 1.8), 'ffd8a0', flat=True)
    s.fill(s.el(0, -26, 11, 9.4), 'b8743c', gloss=True)
    s.fill(s.poly((-13, -17), (13, -17), (15, -10), (12, -2), (-12, -2), (-15, -10)), 'e89a3c', gloss=True); s.fill(s.rect(-13, -20, 13, -16, 2), 'f8c060')
    s.fill(s.el(-8, -15, 3, 4) | s.el(0, -16, 3, 3) | s.el(7, -14, 3, 5) | s.rect(-11, -18, 10, -16), 'ffd848', gloss=True)
    for k in (-1, 1): s.fill(s.el(k * 15, -12 - a * 9 * (k > 0) - max(a, 0) * 3, 4.4, 4.8), 'b8743c')
    s.fill(s.el(1, -23, 4.4, 3.2), 'ffe0b0'); s.dot(1, -25, '3a1830', 3, 2)
    s.eyes(1, -28, 4, s.eye, 4, 3); s.mouth(1, -22.6, s.mou)

# ---------------- 민트 빙수 설원 ----------------
def ice(s):  # 각얼음 미끄럼이
    s.fill(s.rect(-9, -17, 9, -1, 2.5), ICE, gloss=True); s.fill(s.poly((-9, -15), (-4, -19), (12, -19), (9, -16), (-7, -16)), 'f0fcff', flat=True)
    s.tone(s.line(1.4, (-6, -4), (-2, -14)), 'ffffff', .7); s.fill(s.el(5, -4.4, 2), 'e83050', edge=False)
    s.eyes(0, -10, 3.4, s.eye); s.mouth(0, -6.6, s.mou)
def mirror(s):  # 거울 양갱: 이쪽 걸음을 거꾸로 따라 한다
    feet(s, '4a3a6a', 4, 2)
    s.fill(s.rect(-9, -24, 9, -2, 4), 'c8b0f0'); m = s.fill(s.rect(-6.6, -21.6, 6.6, -4.4, 3), 'd4f4ff', flat=True)
    s.tone(s.poly((-7, -8), (4, -22), (7, -22), (-7, -4)) & m, 'ffffff', .75)
    s.fill(s.star(0, -25, 3.4), STAR, flat=True); a = s.arm
    for k in (-1, 1): s.fill(s.el(k * 10.5, -11 - a * 5 * k, 2.6), 'c8b0f0')
    s.eyes(0, -13, 2.9, s.eye); s.mouth(0, -9.4, s.mou)
def igloo(s, open_=None):  # 빙수 이글루: 닫혀 있을 때는 단단하다. 6·7번 그림에서 문을 연다
    o = s.arm != 0 and s.leg * 0 == 0 and s.eye in '!'
    s.fill(s.el(0, -2, 15, 3), 'd8f0fa'); d = s.fill((s.el(0, -3, 13.5, 15)) & ~s.rect(-20, -2, 20, 9), 'eafaff', gloss=True)
    for y in (-7, -12): s.tone(s.line(1, (-14, y), (14, y)) & d, '8cc8e4', .8)
    for x, y in ((-8, -5), (8, -5), (-5, -9.5), (5, -9.5), (0, -14)): s.tone(s.line(1, (x, y - 2), (x, y + 2)) & d, '8cc8e4', .8)
    s.fill((s.el(0, -17, 6, 3) | s.el(-5, -14, 2, 3) | s.el(4, -14, 2.2, 4)), 'ff8fb0', gloss=True); s.fill(s.el(0, -20, 2.2), 'e02848', gloss=True)
    if o: s.fill(s.el(0, -5, 6.6, 6.4) & ~s.rect(-9, -2, 9, 9), '2c3a68', flat=True); s.eyes(0, -6, 2.8, s.eye, white=True, blush=None)
    else: s.fill(s.rect(-6, -11, 6, -2, 2.5), '8cd8f4'); s.eyes(0, -6, 2.6, '-' if s.eye != 'x' else 'x', blush=None)
def bat(s):  # 고드름 박쥐
    s.up += 9; w = s.leg * 5 + s.arm * 3
    for k in (-1, 1): s.fill(s.poly((k * 4, -10), (k * 11, -17 - w), (k * 18, -12 - w), (k * 15, -8 - w * .4), (k * 11, -9), (k * 8, -5)), '7a8ce0')
    s.fill(s.el(0, -9, 7.4, 6.8), '94a8f4', gloss=True)
    for k in (-1, 1): s.fill(s.poly((k * 2, -14), (k * 5, -20), (k * 7, -12)), '94a8f4')
    for x, l in ((-3, 4), (0, 6), (3, 4)): s.fill(s.poly((x - 1.6, -3.4), (x + 1.6, -3.4), (x, -3 + l)), 'dcf6ff')
    s.eyes(0, -10, 3, s.eye, white=True); s.mouth(0, -6.6, s.mou)
def snowroll(s):  # 정예: 눈덩이 다람쥐
    feet(s, 'a8683a', 4, 2.4); a = s.arm
    s.fill(s.el(-12, -14, 5.6, 9, -.4) | s.el(-14, -23, 5, 5), 'd08848', gloss=True); s.tone(s.el(-13, -16, 2, 7, -.3), 'fff0d8', .8)
    s.fill(s.el(-1, -9, 7.4, 7), 'd08848'); s.fill(s.el(0, -8, 4.6, 5), 'fff0d8', flat=True, edge=False); s.fill(s.el(0, -20, 9, 8), 'd89450', gloss=True)
    for k in (-1, 1): s.fill(s.poly((k * 4, -26), (k * 7, -33), (k * 9, -24)), 'd08848')
    s.fill(s.rect(-8, -14.5, 8, -11, 1.6), '3ab0a0'); s.fill(s.rect(4, -13, 7.6, -5, 1.4), '3ab0a0')
    s.fill(s.el(13, -9 - max(a, 0) * 12, 7.4), 'f4fcff', gloss=True)
    s.eyes(1, -20, 3.4, s.eye, 4, 3); s.mouth(1, -15.8, s.mou)
def blender(s):  # 정예: 빙수기 대장
    feet(s, '4a6a88', 7, 3); a = s.arm
    s.fill(s.rect(-12, -12, 12, -2, 3), '58b8d8', gloss=True); s.fill(s.rect(-14, -13.5, 14, -10.5, 1.5), 'e8f4fa')
    g = s.fill(s.poly((-9, -13), (-12, -32), (12, -32), (9, -13)), 'd4f2ff', gloss=True)
    s.fill((s.el(0, -18, 10, 8) | s.el(-3, -24, 6, 4)) & g & s.rect(-12, -26, 12, -13.5), 'ffffff', edge=False); s.tone(s.el(3, -24, 6, 3) & g, 'ff9ab8', .9)
    s.fill(s.rect(-13, -35, 13, -31, 1.5), '58b8d8'); s.fill(s.line(2.6, (0, -35), (0, -39), (9 * (1 - abs(a)) + 2, -39 + a * 2)), 'c0ccd8'); s.fill(s.el(9 * (1 - abs(a)) + 3, -39 + a * 2, 2.6), 'f04868', gloss=True)
    for k in (-1, 1): s.fill(s.el(k * 15, -8 - a * 6, 3.4), '58b8d8')
    s.eyes(0, -20, 4, s.eye, 4, 3); s.mouth(0, -15.6, s.mou)

# ---------------- 초코 용암 화산 ----------------
def chili(s):  # 불고추 폭주족
    feet(s, '8a2c1c', 2.6, 1.8)
    s.fill(s.poly((-7, -15), (7, -15), (8, -9), (4, -3), (-3, -2), (-10, -5 + s.leg), (-4, -7)), 'f0442c', gloss=True); s.fill(s.el(0, -16, 6, 2.4), '5cb84c'); s.fill(s.line(2, (0, -17), (2, -21)), '5cb84c')
    f = s.leg * 2
    s.fill(s.poly((-8, -12), (-13, -15 - f), (-12, -10), (-17, -9 + f), (-11, -5), (-8, -6)), FIRE, flat=True); s.fill(s.poly((-8, -10), (-12, -9), (-8, -7)), STAR, flat=True, edge=False)
    s.eyes(1.5, -11, 2.8, s.eye, white=True, blush=None); s.mouth(1.5, -7.6, s.mou)
def smore(s):  # 스모어 짝꿍: 둘이 뜨거운 끈으로 이어져 있다
    feet(s, '8a5a34', 3.4, 2)
    s.fill(s.rect(-9, -6, 9, -2, 1.2), 'd89c54'); s.fill(s.rect(-8, -8.4, 8, -5.6, 1), '6a3426'); s.fill(s.rect(-8, -15, 8, -8, 3), 'fff6ee', gloss=True); s.fill(s.el(-5, -7.6, 2, 2.6), 'fff6ee', edge=False)
    s.fill(s.rect(-9, -18.4, 9, -14.4, 1.2), 'd89c54'); [s.dot(x, -16.4, '9a6430') for x in (-5, 0, 5)]
    a = s.arm; s.fill(s.line(1.6, (8, -9), (12, -15 - a * 3)), WOOD); s.fill(s.el(12.4, -16 - a * 3, 2.4), FIRE, flat=True)
    s.eyes(0, -11.6, 3, s.eye); s.mouth(0, -8.8, s.mou)
def churro(s):  # 츄러스 지렁이의 머리
    s.fill(s.el(0, -9, 8.6, 8), 'e0943c', gloss=True)
    for x in (-5, 0, 5): s.tone(s.line(1.4, (x - 2, -17), (x + 1, -1)), 'a85c1c', .45)
    s.bits(s.el(0, -13, 7, 4), ['ffffff', 'fff0c8'], 9, 3); s.fill(s.el(0, -15.6, 6, 2.6) | s.el(-4, -12.6, 1.8, 2.6) | s.el(4, -13, 1.8, 2), '6a3426', gloss=True)
    s.eyes(0, -9, 3.2, s.eye, white=True); s.mouth(0, -4.8, s.mou)
def churrob(s):  # 츄러스 마디
    s.sq *= .5; s.fill(s.el(0, -7, 7, 6.4), 'e0943c', gloss=True); [s.tone(s.line(1.4, (x - 2, -14), (x + 1, 0)), 'a85c1c', .5) for x in (-4, 0, 4)]; s.bits(s.el(0, -10, 6, 3), ['ffffff'], 5, 5)
def volcano(s):  # 뿜뿜 화산이
    feet(s, '4a2a2c', 6, 2.6); u = max(0, s.arm) * 2
    b = s.fill(s.poly((-14, -2), (-7, -20), (7, -20), (14, -2)), '8a5248', gloss=True); s.fill((s.el(0, -20, 7, 3) | s.el(-5, -16, 2, 4) | s.el(3, -15, 2.2, 5)), FIRE, gloss=True); s.fill(s.el(0, -20.6, 4.6, 1.5), STAR, flat=True, edge=False)
    for x, y in ((-4, 26), (1, 29), (5, 25)): s.fill(s.el(x, -y - u, 2.2), 'e8dcec' if u == 0 else 'ffb040')
    s.eyes(0, -9, 3.8, s.eye, white=True); s.mouth(0, -5.6, s.mou)
def churroking(s):  # 정예: 츄러스 용의 머리
    for k in (-1, 1): s.fill(s.poly((k * 6, -20), (k * 15, -31), (k * 12, -18)), 'fff0d8')
    s.fill(s.el(0, -14, 14, 12), 'e89a3c', gloss=True); [s.tone(s.line(2, (x - 3, -27), (x + 2, -2)), 'a85c1c', .4) for x in (-9, -3, 3, 9)]
    s.fill(s.el(0, -23, 10, 4.4) | s.el(-7, -18, 2.6, 4) | s.el(6, -18, 2.8, 5), '6a3426', gloss=True); s.bits(s.el(0, -24, 9, 3), SPR, 10, 7)
    s.fill(s.poly((-5, -26), (0, -34), (5, -26)), 'ffd23c', gloss=True); s.fill(s.el(3, -8, 8, 5), 'f8c070', gloss=True)
    if s.arm: s.fill(s.poly((10, -8), (19, -12), (16, -7), (20, -4), (10, -5)), FIRE, flat=True)
    s.eyes(2, -15, 5, s.eye, 5, 3, white=True); s.mouth(4, -7, s.mou)
def churrokb(s):
    s.sq *= .5; s.fill(s.el(0, -10, 11, 9.6), 'e89a3c', gloss=True); [s.tone(s.line(2, (x - 3, -21), (x + 1, 0)), 'a85c1c', .45) for x in (-6, 0, 6)]; s.fill(s.poly((-3, -18), (0, -25), (3, -18)), 'ffd23c'); s.bits(s.el(0, -14, 9, 4), ['ffffff'], 9, 6)
def oven(s):  # 정예: 화덕 괴물
    feet(s, '5a3436', 8, 3.4); a = s.arm
    s.fill(s.el(0, -18, 17, 16) & ~s.rect(-30, -2, 30, 9), 'c86848', gloss=True)
    for y in (-8, -15, -22, -29): s.tone(s.line(1, (-18, y), (18, y)), '7a3430', .5)
    for x, y in ((-10, -12), (10, -12), (-13, -19), (13, -19), (-6, -26), (6, -26)): s.tone(s.line(1, (x, y - 3), (x, y + 3)), '7a3430', .5)
    s.fill(s.rect(-4, -42, 5, -31, 1.5), 'a85040'); s.fill(s.rect(-5.5, -44, 6.5, -40, 1), 'e0c8a8')
    h = 6 + max(0, a) * 3; s.fill(s.el(1, -9, 10, h) & ~s.rect(-20, -3, 20, 9), '3a1c24', flat=True)
    s.fill(s.poly((-6, -3.4), (-5, -8), (-2, -5), (1, -11 - max(0, a) * 3), (4, -5), (7, -9), (8, -3.4)), FIRE, flat=True); s.fill(s.poly((-2, -3.4), (1, -7), (4, -3.4)), STAR, flat=True, edge=False)
    for k in (-1, 1): s.fill(s.el(k * 18, -12 - a * 8, 4.4, 4), 'c0c8d4')
    s.eyes(1, -22, 5, s.eye, 5, 3, white=True)

# ---------------- 별사탕 구름섬 ----------------
def halo(s):  # 별고리 유령
    s.up += 4; w = s.leg * 1.5
    s.fill(s.el(0, -13, 8.4, 8.4) | s.poly((-8.4, -13), (8.4, -13), (9 + w, 0), (5, -3), (1 + w, 1), (-4, -3), (-8 + w, 0)), 'eee6ff', gloss=True)
    s.fill(s.ring(0, -23, 6.4, 1.8, 2.6), STAR); s.fill(s.star(0, -6, 2.4), STAR, flat=True, edge=False)
    s.eyes(0, -14, 3, s.eye); s.mouth(0, -10.6, s.mou)
def teddy(s):  # 풍선 곰: 둥실둥실, 맞으면 멀리 튕긴다
    s.up += 5; s.fill(s.line(1.2, (0, -1), (1 + s.leg, 4)), 'ffffff', edge=False); s.fill(s.poly((-2, 0), (2, 0), (0, -3)), '6ab8f0')
    for k in (-1, 1): s.fill(s.el(k * 7, -20, 3.6), '7cc8fa', gloss=True); s.fill(s.el(k * 11, -9 - s.arm * 3, 3.2), '7cc8fa')
    s.fill(s.el(0, -11.5, 10.4, 9.8), '7cc8fa', gloss=True); s.fill(s.el(0, -9, 4.4, 3.4), 'e4f6ff', flat=True, edge=False); s.dot(0, -10.4, '3a1830', 3, 2)
    s.eyes(0, -14, 4, s.eye); s.mouth(0, -8, s.mou)
def wind(s):  # 바람개비 새: 바람으로 밀어낸다
    s.up += 4; t = s.leg * .6 + s.arm * .8
    for i, c in enumerate(('ff9ac0', 'ffe070', '8be0c8', '9ac8ff')): r = t + i * math.pi / 2; s.fill(s.poly((-7, -13), (-7 + math.cos(r) * 11, -13 + math.sin(r) * 11), (-7 + math.cos(r + .8) * 8, -13 + math.sin(r + .8) * 8)), c)
    s.fill(s.el(1, -8, 8, 7.2), 'fff2c8', gloss=True); s.fill(s.el(0, -5.6, 3.6, 2.6, .3), 'ffd88a'); s.fill(s.poly((8, -10), (14 + s.arm, -8), (8, -6)), 'ffa040')
    s.fill(s.poly((0, -14), (-1, -19), (2, -17), (4, -20), (4, -14)), 'ffb8d0'); s.eyes(4.4, -9.6, 2, s.eye)
    for x in (-1, 3): s.fill(s.line(1.4, (x, -1), (x, 2)), 'ffa040', edge=False)
def ufo(s):  # 솜사탕 접시
    s.up += 7; s.fill(s.el(0, -12, 7, 7.4), 'c8f4ff', gloss=True); s.fill(s.el(0, -11, 4.6, 4.4), 'ffc0dc', flat=True, edge=False); s.eyes(0, -11.4, 2.2, s.eye, blush=None); s.mouth(0, -9, s.mou)
    s.fill(s.el(0, -5, 14, 4.6), LAV, gloss=True); s.fill(s.el(0, -2.4, 7, 2), '8a78d8')
    for i, x in enumerate((-9, -3, 3, 9)): s.fill(s.el(x, -4.6 + abs(x) * -.06, 1.6), (STAR, '8be0c8')[(i + int(s.leg != 0)) % 2], flat=True)
def stargazer(s):  # 정예: 별자리 마녀
    s.up += 2; a = s.arm
    m = s.fill(s.poly((-13, 0), (13, 0), (6, -18), (-6, -18)), '3c4496', gloss=True); [s.fill(s.star(x, y, 2), STAR, flat=True, edge=False) for x, y in ((-6, -4), (1, -9), (7, -4))]
    s.tone(s.line(.9, (-6, -4), (1, -9), (7, -4)) & m, 'fff6c0', .8)
    s.fill(s.el(0, -22, 8.6, 7.6), 'ffeede'); s.fill((s.el(0, -25, 9.4, 6) | s.el(-8, -19, 3, 6) | s.el(8, -19, 3, 6)) & ~s.el(0, -20, 7, 5.4), 'b49af0', gloss=True)
    s.fill(s.poly((-12, -27), (12, -27), (4, -36), (-7, -45)), '3c4496', gloss=True); s.fill(s.el(0, -27, 13.4, 2.6), '5a64c0'); s.fill(s.star(-7, -45, 4), STAR, flat=True)
    s.fill(s.line(2.2, (12, -4), (16, -22 - a * 5)), 'e0c070'); s.fill(s.ring(16, -27 - a * 5, 5.4, 1.8), STAR); s.fill(s.star(16, -27 - a * 5, 3), 'ffffff', flat=True)
    s.eyes(1, -21, 3.4, s.eye, 4, 3); s.mouth(1, -17.4, s.mou)
def drum(s):  # 정예: 천둥북 너구리
    feet(s, '5a4a50', 6, 3); a = s.arm
    s.fill(s.el(-15, -9, 5, 7, .5), 'a88a78'); s.tone(s.line(2.4, (-20, -10), (-11, -7)) | s.line(2.4, (-18, -14), (-11, -12)), '5a4a50', .9)
    for k in (-1, 1): s.fill(s.poly((k * 4, -31), (k * 10, -38), (k * 12, -28)), 'a88a78')
    s.fill(s.el(0, -25, 12, 9.4), 'b89a86', gloss=True); s.fill(s.el(-5, -25, 4.6, 4, .3) | s.el(6, -25, 4.6, 4, -.3), '5a4a50', flat=True, edge=False); s.fill(s.el(.5, -21, 4, 3), 'fff0e0'); s.dot(.5, -22.6, '3a1830', 3, 2)
    s.fill(s.rect(-13, -17, 13, -3, 3), '4a7ad8', gloss=True); s.fill(s.el(0, -10, 9.4, 7), 'fff6e0'); s.fill(s.poly((1, -16), (-4, -9), (0, -9), (-2, -4), (4, -11), (0, -11)), STAR, flat=True)
    for k in (-1, 1): y = -14 - (a if k > 0 else -a) * 9; s.fill(s.line(2, (k * 14, y + 4), (k * 9, y - 4)), 'f0cc90'); s.fill(s.el(k * 9, y - 5, 2.4), 'ffffff'); s.fill(s.el(k * 15, y + 4, 3.2), 'a88a78')
    s.eyes(.5, -25, 5, s.eye, 3, 3, white=True, blush=None); s.mouth(.5, -19.4, s.mou)

NEW = {'ant': (ant, 34, 26), 'bee': (bee, 40, 34), 'sprout': (sprout, 34, 30), 'snail': (snail, 38, 30), 'antqueen': (antqueen, 60, 44), 'honeybear': (honeybear, 50, 46),
    'ice': (ice, 34, 28), 'mirror': (mirror, 34, 38), 'igloo': (igloo, 38, 32), 'bat': (bat, 48, 42), 'snowroll': (snowroll, 52, 46), 'blender': (blender, 46, 52),
    'chili': (chili, 44, 30), 'smore': (smore, 38, 30), 'churro': (churro, 30, 28), 'churrob': (churrob, 26, 24), 'volcano': (volcano, 38, 42), 'churroking': (churroking, 52, 44), 'churrokb': (churrokb, 34, 34), 'oven': (oven, 56, 54),
    'halo': (halo, 32, 40), 'teddy': (teddy, 38, 36), 'wind': (wind, 48, 36), 'ufo': (ufo, 38, 36), 'stargazer': (stargazer, 52, 64), 'drum': (drum, 52, 52)}
cast.FOES.update(NEW)
if __name__ == '__main__':  # 한눈에 보기: python3 tools/pixel/eleventh.py 어디.png
    import sys, numpy as np; from PIL import Image
    rows = []
    for n, (f, w, h) in NEW.items():
        r = np.zeros((66, 66 * 5, 4), 'uint8') + np.array([190, 220, 170, 255], 'uint8')
        for j, i in enumerate((0, 2, 6, 7, 8)):
            s = S(w, h); cast.pose(s, i); f(s); g = np.clip(s.outline().a, 0, 255).astype('uint8'); m = g[..., 3] > 0; y, x = 64 - h, j * 66 + 33 - w // 2; r[y:y + h, x:x + w][m] = g[m]
        rows.append(r)
    k = (len(rows) + 2) // 3; c = [np.concatenate(rows[i * k:(i + 1) * k] + [rows[0] * 0] * (k - len(rows[i * k:(i + 1) * k]))) for i in range(3)]
    im = Image.fromarray(np.concatenate(c, 1), 'RGBA'); im.resize((im.width * 2, im.height * 2), 0).save(sys.argv[1])
