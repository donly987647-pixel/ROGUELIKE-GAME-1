"""주인공, 몬스터, 보스. 그림마다 9장: 0-1 서기, 2-5 걷기, 6 준비, 7 공격, 8 아픔"""
import math
from lib import *

def pose(s, f):
    s.sq = [0, .07, .1, -.06, .1, -.06, .2, -.12, .1][f]
    s.up = [0, 0, 0, 3, 0, 3, 0, 1, 1][f]
    s.leg = [0, 0, 1, 0, -1, 0, 0, 1, 0][f]
    s.arm = [0, 0, .3, 0, -.3, 0, 1, -1, 0][f]
    s.eye = ['o', 'o', 'o', 'o', 'o', 'o', '!', '!', 'x'][f]
    s.mou = ['u', 'u', 'u', 'u', 'u', 'u', 'n', 'D', 'o'][f]
def feet(s, col, w=3.5, r=2.2):
    u, q = s.up, s.sq; s.sq = 0; s.up = 0
    for k in (-1, 1): s.fill(s.el(k * w + s.leg * 1.5, -1.6 - (max(0, s.leg * k) * 2 + u * .5), r + .3, r), col)
    s.up, s.sq = u, q

def jelly(s):
    b = s.poly((-9, 0), (-9.5, -4), (-6.5, -13), (-3, -15), (3, -15), (6.5, -13), (9.5, -4), (9, 0))
    s.fill(b, 'f04868', gloss=True)
    for x in (-5, 0, 5): s.tone(s.line(1.2, (x * .7, -14), (x, -1)), 'ffb0c0', .35)
    s.fill(s.el(0, -15.5, 6, 2.6), 'fff4e4'); s.fill(s.el(0, -18, 2.2), 'e02848', gloss=True)
    s.eyes(1, -7, 3.2, s.eye); s.mouth(1, -4, s.mou)
def cookie(s):
    feet(s, 'a8683a')
    b = s.fill(s.el(0, -10.5, 8.5, 8.2), 'dc9c56')
    for x, y in ((-5, -14), (4, -16), (-6, -8), (6, -11), (0, -17), (3, -4.5)): s.fill(s.el(x, y, 1.6, 1.4), '5a2c22', edge=False)
    s.eyes(1, -10, 3, s.eye); s.mouth(1, -7, s.mou)
    a = s.arm; s.fill(s.line(3, (4, -6), (13, -7 - a * 3)), 'ffffff'); s.tone(s.line(1.2, (7, -9), (8, -4)) | s.line(1.2, (11, -10), (12, -4)), 'f04868', .9)
    s.fill(s.el(5, -6, 1.8), 'dc9c56')
def mallow(s):
    feet(s, 'f0a8bc', 2.6, 1.6)
    s.fill(s.rect(-6, -12, 6, -2, 2.5), 'fff0f2', gloss=True); s.fill(s.el(0, -11.6, 6, 2.2), 'ffffff', flat=True)
    s.eyes(1, -7, 2.6, s.eye); s.mouth(1, -4.5, s.mou)
    s.fill(s.poly((-5, -12), (-3.5, -16), (-1.5, -13)), 'ffb4cc'); s.fill(s.poly((1.5, -13), (3.5, -16), (5, -12)), 'ffb4cc')
def donut(s):
    feet(s, 'b87840', 6, 3)
    s.fill(s.el(0, -15, 15, 13.5), 'e0a458')
    ic = s.el(0, -16.5, 13.4, 11.2) | s.el(-8, -9, 3, 3.6) | s.el(2, -7, 3.4, 3.4) | s.el(9, -10, 2.6, 3.4)
    s.fill(ic, 'ff86b0', gloss=True); s.bits(ic & ~s.el(0, -15, 6, 6), SPR, 22, 4)
    s.fill(s.el(0, -20.5, 3.8, 2.6), '8a4a30'); s.tone(s.el(0, -20, 3.6, 1.7), '4a2036', .5)
    s.eyes(1, -13, 4, s.eye, 4, 3); s.mouth(1, -8.5, s.mou)
    for k in (-1, 1): s.fill(s.el(k * 15.5, -11 - s.arm * 8, 4, 4.4), 'e0a458')
def waffle(s):
    feet(s, 'b8742e', 5, 2.6)
    s.fill(s.rect(-10, -22, 10, -2, 3), 'e8ac4a')
    for i in (-5, 0, 5):
        s.tone(s.rect(i - .5, -21, i + .5, -3), 'a8641c', .75); s.tone(s.rect(-9, -12 + i - .5, 9, -12 + i + .5), 'a8641c', .75)
    s.fill(s.rect(-7, -24, 7, -18, 2) | s.rect(-7, -20, -4, -13, 1.5) | s.rect(4, -20, 7, -15, 1.5), 'c85a1e', gloss=True)
    s.fill(s.rect(-3, -27, 3, -23, 1), 'ffe88a')
    s.fill(s.rect(-7, -14, 8, -6, 2), 'f4c878', edge=False); s.eyes(1, -11, 3.6, s.eye); s.mouth(1, -8, s.mou)
    a = s.arm; s.fill(s.el(11 + a * -3, -9 - max(a, 0) * 4, 6, 7.5), 'c8783a'); s.fill(s.el(11 + a * -3, -9 - max(a, 0) * 4, 3.4, 4.6), 'fff0d8')
def pop(s):
    q = s.leg
    for x, k in ((-7, 1), (-4, -1), (4, 1), (7, -1)): s.fill(s.line(2.6, (x, -5), (x + q * k * 2, -1.2)), '58b8ec')
    s.fill(s.line(2.4, (-9, -9), (-15, -13 - s.arm * 2)), 'f0cc90')
    s.fill(s.rect(-10, -13, 8, -4, 4), '6cc8f8', gloss=True); s.fill(s.rect(-10, -13, -3, -4, 4), 'ff9ac0')
    y = -13 + (3 if s.arm == 1 else 0)
    s.fill(s.el(9, y, 6, 5.4), '6cc8f8', gloss=True); s.fill(s.el(13, y + 2, 3, 2.4), 'c8f0ff')
    s.fill(s.poly((4, y - 3), (4, y - 9), (8, y - 5)), '58b8ec'); s.fill(s.poly((9, y - 5), (12, y - 9), (12.5, y - 3)), '58b8ec')
    s.eyes(9.5, y, 2.2, s.eye, blush=None); s.dot(15, y + 1, '3a1830', 2, 1)
    if s.mou == 'D': s.dot(12.5, y + 4, 'd84a5a', 3, 2)
def macaron(s):
    s.up += 3
    s.fill(s.el(0, -4.5, 8.5, 4.6), 'a878e8'); s.fill(s.rect(-8, -9, 8, -6, 1.4), 'fff4e4')
    s.fill(s.el(0, -11, 8.8, 5.4), 'b888f4', gloss=True)
    s.eyes(1, -11, 3, s.eye); s.mouth(1, -7.6, s.mou)
    s.fill(s.poly((-7, -14), (7, -14), (3, -19), (5, -25), (-2, -20)), '6a48b8'); s.fill(s.rect(-8.5, -15.4, 8.5, -13.4, 1), '5a3aa0'); s.fill(s.star(0, -17, 2.4), 'ffd84a', flat=True)
    a = s.arm; s.fill(s.line(1.6, (9, -4), (12, -13 - a * 4)), 'f0cc90'); s.fill(s.star(12, -15 - a * 4, 3.4), 'ffd84a', flat=True)
def cone(s):
    s.fill(s.poly((-7, -9), (7, -9), (1.5, 0), (-1.5, 0)), 'e8ac58')
    for i in range(-3, 4): s.tone(s.line(.8, (i * 3, -9), (i * 3 + 5, 0)) | s.line(.8, (i * 3, -9), (i * 3 - 5, 0)), 'a8641c', .5)
    s.fill(s.el(0, -13, 8.5, 7) | s.el(-6, -9, 2.4) | s.el(0, -8, 2.6) | s.el(6, -9, 2.4), '9cf0d8', gloss=True); s.bits(s.el(0, -17, 6, 2), ['5a2c22'], 5, 2)
    s.eyes(1, -12, 3.2, s.eye); s.mouth(1, -9, s.mou)
    s.fill(s.el(-1, -20, 2.4), 'e83050', gloss=True); a = s.arm
    s.fill(s.poly((7, -8), (16, -10 - a * 2), (16, -7 - a * 2)), 'c8f0ff')
def choco(s):
    feet(s, '5a2c22', 2.6, 1.6)
    s.fill(s.poly((-5, -11), (-6.5, -16), (-2, -13)), 'ffb43c'); s.fill(s.poly((5, -11), (6.5, -16), (2, -13)), 'ffb43c')
    b = s.fill(s.el(0, -8, 7, 6.6), '7c4430', gloss=True); s.fill(s.el(0, -11.6, 5.4, 2.6) & b, 'a86040', edge=False)
    s.eyes(1, -7.6, 3, s.eye, blush='ff7a4a', white=True); s.mouth(1, -4.8, s.mou)
def popping(s):
    r = 7.2 + (1.5 if s.arm == 1 else 0)
    for k in (-1, 1): s.fill(s.poly((k * 6, -8), (k * 13, -13), (k * 11.5, -8), (k * 13, -3)), 'ffe88a')
    b = s.fill(s.el(0, -8.5, r), 'ff5a4a', gloss=True)
    for i in (-1, 1): s.tone(s.line(2, (i * 5 - 3, -16), (i * 5 + 3, 0)) & b, 'ffe88a', .8)
    s.fill(s.line(1.5, (0, -15), (2, -18), (5, -18)), '4a2036'); s.fill(s.star(6, -18, 3), 'ffd84a', flat=True)
    s.eyes(1, -8.5, 2.8, s.eye); s.mouth(1, -5.6, s.mou)
def espresso(s):
    s.up += 2
    s.fill(s.el(0, -1.8, 10, 2.4), 'f4e4d4'); s.fill(s.ring(-9, -9, 4, 1.8), 'fff6ea')
    s.fill(s.poly((-8.5, -15), (8.5, -15), (6, -3), (-6, -3)), 'fff6ea'); s.fill(s.el(0, -15, 8.6, 3), 'fff6ea'); s.fill(s.el(0, -15, 6.6, 1.9), '6a3422', flat=True)
    s.fill(s.poly((-7.9, -12), (7.9, -12), (7.3, -10), (-7.3, -10)), 'e0503c', edge=False)
    s.eyes(1, -7.6, 3, s.eye); s.mouth(1, -5, s.mou)
    for x, h in ((-3, 22), (2, 25)): s.fill(s.line(1.6, (x, -17), (x + 1.5, -19), (x, -21), (x + 1.5, -h)), 'e8dcec', flat=True)
    a = s.arm; s.fill(s.line(1.6, (9, -5), (12, -14 - a * 4)), 'c0c8d8'); s.fill(s.el(12, -16 - a * 4, 2, 2.8), 'd8e0ec')
def brownie(s):
    feet(s, '3e1c1a', 6, 3)
    s.fill(s.rect(-11, -22, 11, -3, 3), '6e3a2a'); s.fill(s.rect(-12, -25, 12, -18, 3) | s.el(-7, -17, 2.4, 3) | s.el(6, -17, 2.6, 4), 'ff7a3c', gloss=True)
    for x, y in ((-6, -8), (7, -6), (-8, -13)): s.fill(s.el(x, y, 2, 1.6), 'e8b878')
    s.eyes(2, -12, 4, s.eye, 4, 3, blush='ff7a4a', white=True); s.mouth(2, -7, s.mou)
    s.fill(s.poly((-10, -24), (-13, -31), (-5, -25)), 'fff0d8'); s.fill(s.poly((10, -24), (13, -31), (5, -25)), 'fff0d8')
    a = s.arm; l = s.fill(s.line(4, (4, -5), (22, -6 - max(a, 0) * 10)), 'ffffff')
    for i in range(4): s.tone(s.line(2, (7 + i * 5, -14 - max(a, 0) * 6), (9 + i * 5, 0)) & l, 'e83050', .95)
def thief(s):  # 황금 마시멜로 도둑: 복면과 금화 자루
    feet(s, '8a5a20', 3, 1.8)
    s.fill(s.el(-9, -9, 6.4, 6.6), 'b07a48', gloss=True); s.fill(s.el(-9, -16, 2.6, 1.8), 'b07a48'); s.fill(s.star(-9, -9, 3), 'ffd84a', flat=True)
    s.fill(s.rect(-6, -17, 8, -3, 4), 'ffd23c', gloss=True)
    s.fill(s.rect(-6.6, -13.6, 8.6, -8.6, 1.4), '4a3a78'); s.fill(s.poly((-6, -12), (-11, -16), (-10, -11)), '4a3a78')
    s.eyes(2, -11, 2.8, s.eye, white=True, blush=None); s.mouth(2, -6, s.mou)
    s.fill(s.el(1, -18, 6, 2.6), '4a3a78')
FOES = {'thief': (thief, 40, 32), 'jelly': (jelly, 28, 26), 'cookie': (cookie, 32, 26), 'mallow': (mallow, 22, 24), 'donut': (donut, 48, 40), 'waffle': (waffle, 40, 36), 'pop': (pop, 40, 30), 'macaron': (macaron, 36, 38),
        'cone': (cone, 38, 32), 'choco': (choco, 24, 26), 'popping': (popping, 34, 30), 'espresso': (espresso, 36, 38), 'brownie': (brownie, 58, 42)}

# ---- 보스
def cake(s):
    a = s.arm
    for k in (-1, 1): s.fill(s.line(5, (k * 20, -22), (k * 31, -20 - a * 16)), 'fff0f2'); s.fill(s.el(k * 32, -20 - a * 17, 4.6), 'fff0f2')
    s.fill(s.line(3, (33, 0 - a * 14), (33, -44 - a * 10)), 'd8e0ec')
    for i in (-4, 0, 4): s.fill(s.line(2.4, (33 + i, -44 - a * 10), (33 + i, -56 - a * 10)), 'd8e0ec')
    s.fill(s.rect(29, -46 - a * 10, 37, -42 - a * 10, 2), 'd8e0ec')
    def tier(w, y0, y1, col, cream):
        s.fill(s.rect(-w, y0, w, y1, 3), col); s.tone(s.rect(-w, (y0 + y1) / 2 - .5, w, (y0 + y1) / 2 + 1.5), 'fff0f2', .8)
        m = s.rect(-w - 1, y0 - 3, w + 1, y0 + 3, 3)
        n = int(w / 3)
        for i in range(-n, n + 1): m |= s.el(i * 3.2, y0 + 3 + (i * 7 % 3), 2, 2.6)
        s.fill(m, cream, gloss=True)
    tier(26, -18, 0, 'f0b470', 'ffb0c8'); tier(19, -38, -20, 'f4c080', 'fff4f4'); tier(12, -52, -40, 'f0b470', 'ff90b4')
    for x in (-21, -11, 11, 21): s.fill(s.el(x, -20.5, 3, 3.4), 'f03050', gloss=True)
    s.eyes(2, -29, 6.5, s.eye, 6, 4); s.mouth(2, -23, s.mou)
    s.fill(s.poly((-8, -56), (-10, -66), (-4, -61), (0, -69), (4, -61), (10, -66), (8, -56)), 'ffd040', gloss=True)
    for x, y in ((-10, -66), (0, -69), (10, -66)): s.fill(s.el(x, y, 2), 'f03050')
def sundae(s):
    a = s.arm
    s.fill(s.rect(-12, -4, 12, 0, 1.5), 'a8dcf4'); s.fill(s.rect(-3, -12, 3, -3, 1), 'a8dcf4')
    s.fill(s.poly((-23, -36), (23, -36), (13, -10), (-13, -10)), '8cd0f4', gloss=True)
    for i in (-2, -1, 0, 1, 2): s.tone(s.line(1.5, (i * 9, -35), (i * 5, -11)), 'ffffff', .4)
    s.fill(s.el(-13, -41, 11, 10), 'ff9ec0', gloss=True); s.fill(s.el(13, -41, 11, 10), 'fff0c0', gloss=True); s.fill(s.el(0, -51, 14, 13), '9cf0e0', gloss=True)
    s.fill(s.rect(-12, -64, 12, -58, 3) | s.el(-9, -57, 2.4, 4) | s.el(-1, -57, 2.6, 5) | s.el(8, -57, 2.4, 3.4), '6a3422', gloss=True)
    s.eyes(2, -49, 5.5, s.eye, 6, 4); s.mouth(2, -43, s.mou)
    for k in (-1, 0, 1): s.fill(s.poly((k * 8 - 3.4, -63), (k * 8 + 3.4, -63), (k * 10, -76 + abs(k) * 4)), 'c8f0ff')
    s.fill(s.el(0, -65, 3), 'e83050', gloss=True)
    for k in (-1, 1): s.fill(s.el(k * 26, -30 - a * 12 * (k > 0), 5.4), '9cf0e0', gloss=True)
    y = -32 - a * 12; s.fill(s.line(3.4, (28, y + 14), (28, y - 22)), 'e0e8f4'); s.fill(s.el(28, y - 29, 6, 9), 'e0e8f4', gloss=True)
def dragon(s):
    a = s.arm
    for k in (-1, 1):
        w = [(k * 10, -36), (k * 26, -62 - a * 8), (k * 43, -56 - a * 12), (k * 38, -44 - a * 6), (k * 42, -32 - a * 4), (k * 31, -34), (k * 28, -22), (k * 18, -26)]
        s.fill(s.poly(*w), 'c85a2c'); s.fill(s.line(2.6, *w[:3]), '6a3426')
    s.fill(s.line(9, (-14, -8), (-28, -5), (-37, -12)), '7c4430'); s.fill(s.poly((-34, -11), (-43, -20), (-41, -8)), 'ffb43c')
    for k in (-1, 1): s.fill(s.el(k * 13, -5, 8, 6), '6a3426'); [s.dot(k * 13 + i * 4, -2, 'fff0d8', 2, 2) for i in (-1, 0, 1)]
    s.fill(s.el(0, -22, 21, 19), '7c4430', gloss=True); b = s.fill(s.el(2, -18, 13, 14), 'ffc060')
    for y in (-26, -20, -14, -8): s.tone(s.rect(-12, y, 16, y + 1.5) & b, 'e07828', .8)
    for k in (-1, 1): s.fill(s.el(k * 19, -24 - a * 8, 5, 6.5), '7c4430')
    for k in (-1, 1): s.fill(s.poly((k * 8, -58), (k * 19, -72), (k * 15, -54)), 'fff0d8')
    s.fill(s.el(0, -49, 17, 14), '8a4c36', gloss=True); s.fill(s.el(4, -43, 12, 7), 'a8624a')
    s.fill(s.rect(-9, -64, 9, -59, 2) | s.el(-6, -58, 2, 3) | s.el(3, -58, 2.4, 4), 'ff7a3c', gloss=True)
    s.eyes(3, -51, 7, s.eye, 6, 4, blush='ff7a4a', white=True); s.dot(0, -45, '3a1830', 2, 1); s.dot(8, -45, '3a1830', 2, 1)
    if s.mou == 'D':
        s.fill(s.rect(-4, -42, 12, -37, 2), '8a2030', flat=True); [s.dot(x, -41, 'ffffff', 2, 2) for x in (-2, 3, 9)]
    else: s.dot(4, -40, '3a1830', 12, 1); s.dot(-1, -39, 'ffffff', 2, 2); s.dot(9, -39, 'ffffff', 2, 2)
BOSS = {'cake': (cake, 92, 84), 'sundae': (sundae, 84, 92), 'dragon': (dragon, 100, 92)}

# ---- 주인공: 옷은 갑옷 색을 입히도록 따로 그린다
def hero(s, part):
    if part == 'coat':
        s.fill(s.poly((-5, -10), (5, -10), (6.5, -2.5), (-6.5, -2.5)), 'e8e8e8'); s.fill(s.el(-6, -7 + s.leg, 2.2, 2.6), 'e8e8e8'); s.fill(s.el(6, -7 - s.arm * 2, 2.2, 2.6), 'e8e8e8'); return
    if part == 'legs': feet(s, '7a4632', 3, 2.2); return
    s.fill(s.el(0, -16, 9, 8), 'ffd8b4')                                       # 얼굴
    s.fill((s.el(0, -18.5, 9.6, 7.4) & ~s.el(1.5, -13.8, 7.4, 6)) | s.el(-8, -14, 2.4, 4.5) | s.poly((-3, -19), (5, -19), (2, -15.5)), 'c8683a')  # 머리칼
    s.eyes(2, -13.5, 3.4, {'!': 'o'}.get(s.eye, s.eye), 4, 2); s.mouth(2, -10, 'u' if s.mou == 'n' else s.mou)
    s.fill(s.rect(-6, -9.6, 6, -7.2, 1.2) | s.poly((-5, -9), (-13, -8 + s.leg * 1.5 - s.up * .5), (-12, -4 + s.leg - s.up * .5), (-5, -7)), 'f04058')  # 목도리

# ---- 코스튬: 한 장에 몸까지 다 그린다. 이름은 c_<코스튬>_<자세>
SKIN = 'ffd8b4'
def body(s, col, legs, belly=None, wide=0):
    feet(s, legs, 3, 2.2); s.up += 1.5
    s.fill(s.poly((-5 - wide, -10), (5 + wide, -10), (6.5 + wide, -2.5), (-6.5 - wide, -2.5)), col)
    if belly: s.fill(s.el(1, -5.4, 3.8, 3.4), belly, edge=False)
    for k, y in ((-6, -7 + s.leg), (6, -7 - s.arm * 2)): s.fill(s.el(k, y, 2.2, 2.6), col)
def face(s, blush='ff8fa8'): s.eyes(2, -13.5, 3.4, {'!': 'o'}.get(s.eye, s.eye), 4, 2, blush=blush); s.mouth(2, -10, 'u' if s.mou == 'n' else s.mou)
def hood(s, col): s.fill(s.el(0, -17, 10, 9), col, gloss=True); s.fill(s.el(1.6, -14, 7.4, 6), SKIN)
def bare(s, hair): s.fill(s.el(0, -16, 9, 8), SKIN); s.fill((s.el(0, -18.5, 9.6, 7.4) & ~s.el(1.5, -13.8, 7.4, 6)) | s.el(-8, -14, 2.4, 4.5) | s.poly((-3, -19), (5, -19), (2, -15.5)), hair)
def c_berry(s): body(s, 'ff5a78', '58b060'); hood(s, 'f83858'); [s.dot(x, y, 'ffe890', 1, 2) for x, y in ((-7, -19), (-3, -23), (3, -23), (7, -20), (-8, -14))]; s.fill(s.star(0, -25, 7.5, 6, .45), '5ccf5e'); s.fill(s.line(2, (0, -26), (2, -30)), '3c9c48'); face(s)
def c_penguin(s): body(s, '4a6cb8', 'ff9a30', 'ffffff'); hood(s, '4a6cb8'); s.fill(s.poly((-2, -22), (6, -22), (2, -18.5)), 'ffa630'); [s.dot(x, -24, 'ffffff', 2, 2) for x in (-3, 6)]; face(s)
def c_dragon(s): s.fill(s.poly((-5, -8), (-16, -15 - s.up), (-14, -7), (-16, -3), (-6, -4)), 'ff7a28'); body(s, '7a4030', '5a2c22', 'ffb040'); [s.fill(s.poly((x, -22), (x * 1.9, -31), (x * 1.7 + 1, -20)), 'ffc040') for x in (-5, 6)]; hood(s, '7a4030'); [s.fill(s.poly((x - 2, -24), (x, -28), (x + 2, -24)), 'ff7a28') for x in (-1, 3)]; face(s)
def c_cat(s): s.fill(s.line(3, (-5, -4), (-12, -6), (-13, -12)), 'ff9cc8'); body(s, 'ffb0d4', 'fff0f6', 'fff0f6'); [(s.fill(s.poly((x - 4, -22), (x + k, -31), (x + 4, -20)), 'ffb0d4'), s.fill(s.poly((x - 2, -23), (x + k * .7, -28), (x + 2, -22)), 'ff70a8', flat=True, edge=False)) for x, k in ((-6, -2), (6, 2))]; hood(s, 'ffb0d4'); face(s); s.fill(s.poly((0, -7), (-4, -9.5), (-4, -5)) | s.poly((0, -7), (4, -9.5), (4, -5)), '70e0c8')
def c_rabbit(s): body(s, 'fff4f0', 'ffd0dc', 'ffd0dc'); [(s.fill(s.el(x, -30 + s.up * .3, 3, 8, r), 'fff4f0'), s.fill(s.el(x, -30 + s.up * .3, 1.4, 5.6, r), 'ff9cb8', flat=True, edge=False)) for x, r in ((-5, -.2), (4, .25))]; hood(s, 'fff4f0'); face(s); s.fill(s.el(-6, -4, 2.6), 'ffffff')
def c_wizard(s): body(s, '7a50d8', '503090', wide=1); [s.fill(s.star(x, y, 1.8), 'ffe050', flat=True, edge=False) for x, y in ((-2, -5), (4, -6))]; bare(s, 'd8c8ff'); face(s); s.fill(s.poly((-8, -21), (8, -21), (3, -32), (-6, -39)), '7a50d8', gloss=True); s.fill(s.el(0, -21, 12.5, 2.8), '8c62ea'); s.fill(s.star(0, -27, 4), 'ffe050'); s.fill(s.el(-6, -39, 2.2), 'ffe050')
def c_ghost(s): s.up += 1.5; s.fill(s.el(0, -16, 11, 10) | s.poly((-11, -16), (11, -16), (12, -2 + s.leg), (8, -4), (4, -1), (0, -4), (-4, -1), (-8, -4), (-12, -2 - s.leg)), 'fbf4ff', gloss=True); s.fill(s.el(11, -9 - s.arm * 2, 3, 2.4), 'fbf4ff'); s.fill(s.el(-11, -9 + s.leg, 3, 2.4), 'fbf4ff'); s.eyes(2, -14, 3.8, {'!': 'o'}.get(s.eye, s.eye), 5, 3); s.mouth(2, -9, 'o'); s.fill(s.el(-1, -26, 4.4, 2.4), '8a4c30', gloss=True); s.fill(s.el(0, -28.5, 2), 'f03050')
def c_pirate(s): body(s, 'c83848', '4a2c28', 'fff0e0'); bare(s, '6a3a28'); face(s); s.fill(s.el(6, -14, 2.8, 2.6), '3a2028', flat=True); s.fill(s.line(1.2, (6, -14), (-6, -19)), '3a2028', flat=True); s.fill(s.poly((-13, -20), (-8, -29), (0, -25), (8, -29), (13, -20), (0, -22)) | s.el(0, -23, 9, 4), '5a3424', gloss=True); s.fill(s.line(1.6, (-11, -20.5), (0, -21.6), (11, -20.5)), 'ffc840', flat=True, edge=False); s.fill(s.el(0, -25, 2.8), 'f0b868'); s.dot(-1, -25, '5a3424'); s.dot(1, -24, '5a3424')
def c_ninja(s): s.fill(s.poly((-7, -18), (-18, -20 + s.leg - s.up), (-17, -14 + s.leg - s.up), (-7, -15)), 'ff5a5a'); body(s, '5c9048', '2e4a2c'); s.fill(s.rect(-6, -6.4, 6, -4.4), 'ff5a5a', edge=False); s.fill(s.el(0, -16.5, 9.8, 9), '6fa858', gloss=True); s.fill(s.rect(-4.5, -17, 9.4, -11, 3), SKIN); s.fill(s.rect(-9, -20.6, 9.4, -17.4, 1), 'ff5a5a'); s.fill(s.rect(-1, -21, 5, -17, 1), 'dfe8f0'); s.eyes(2, -13.5, 3.4, {'!': 'o'}.get(s.eye, s.eye), 3, 2, blush=None)
def c_king(s): s.fill(s.poly((-6, -10), (4, -10), (6, -1), (-12, -1 + s.leg - s.up * .4)), 'e83858'); body(s, 'fff4e0', '8a3050', 'ffd860'); bare(s, 'ffd070'); face(s); s.fill(s.poly((-8, -21), (-10, -31), (-4, -26), (0, -33), (4, -26), (10, -31), (8, -21)), 'ffc62e', gloss=True); [s.fill(s.el(x, y, 1.8), c) for x, y, c in ((-10, -32, 'f03050'), (0, -34, '58b8ff'), (10, -32, '5ccf5e'))]; s.fill(s.el(-3, -8, 3, 2) | s.el(3, -8, 3, 2), 'ffffff')
def c_pudding(s): body(s, 'ffd850', 'b86a28', 'fff0b0'); hood(s, 'ffd850'); face(s); s.fill(s.poly((-9.6, -20), (-6.6, -30), (6.6, -30), (9.6, -20)), 'ffe06a', gloss=True); s.fill(s.el(0, -30, 7, 2.8) | s.el(-5, -27, 1.8, 3.6) | s.el(1, -26, 1.8, 4) | s.el(5.4, -28, 1.6, 3), 'b8682a'); s.fill(s.el(0, -34, 2.4), 'f03050', gloss=True)
def c_boba(s): body(s, 'd8b088', '6a4632', 'f4e0c4'); [s.dot(x, y, '3a2028', 2, 2) for x, y in ((-1, -4), (2, -3), (4, -5))]; bare(s, '7a5038'); face(s); s.fill(s.line(3, (4, -26), (8, -37)), 'ff70a0'); s.fill(s.el(0, -21, 13, 3.4), 'e8c498'); s.fill(s.el(0, -24, 8, 6) & ~s.rect(-20, -21, 20, 0), 'e8c498', gloss=True); s.fill(s.rect(-8, -23.5, 8, -21, 1), '30b8a8'); s.fill(s.rect(-6, -9.6, 6, -7.2, 1.2), '30b8a8')
def c_unicorn(s):
    for i, c in enumerate(('ff6a8a', 'ffb040', '6ad880', '58b8ff', 'b070ff')): s.fill(s.el(-8 - i * .8, -23 + i * 4.4 + (s.leg if i > 2 else 0), 4, 3.4), c)
    body(s, 'fbf6ff', 'ff9ccc', 'ffd8f0'); s.fill(s.poly((-7, -23), (-8, -30), (-2, -25)), 'fbf6ff'); s.fill(s.poly((5, -24), (9, -30), (9, -21)), 'fbf6ff'); hood(s, 'fbf6ff'); m = s.fill(s.poly((-1, -24), (6, -24), (4, -37)), 'ffd24a', gloss=True); [s.tone(s.line(1, (-3, y), (8, y - 3)) & m, 'e08a20', .8) for y in (-26, -30)]; face(s)
WEAR = {n[2:]: f for n, f in list(globals().items()) if n.startswith('c_')}

def sheets(add):
    for n, f in WEAR.items():
        for i in range(9): s = S(48, 56); pose(s, i); s.sq *= .6; s.up *= .7; f(s); add(f'c_{n}_{i}', s.outline())
    for n, (f, w, h) in {**FOES, **BOSS}.items():
        for i in range(9):
            s = S(w, h); pose(s, i)
            if n in BOSS: s.sq *= .45; s.up *= .7
            f(s); add(f'{n}_{i}', s.outline())
    for i in range(9):
        for part in ('legs', 'coat', 'head'):
            s = S(34, 34); pose(s, i); s.sq *= .6; s.up *= .7; s.up += 0 if part == 'legs' else 1.5
            hero(s, part); add(f'hero_{part}_{i}', s.outline())
