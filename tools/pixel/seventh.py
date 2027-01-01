"""방 장치 일곱과 떠돌이 가게: 솜사탕 양 주인, 가게 물건"""
import math
import numpy as np
import world
from lib import *
from sixth import Pen
from icons import R, G, B, Y, P, W, C, O, M, K, WAF, GOLD, STEEL, CARA

# ---------------- 방 장치 (가운데 아래가 원점) ----------------
def mine(on):  # 톡톡캔디 통: 치면 곧 터진다
    def f(s):
        s.fill(s.rect(-9, -18, 9, 0, 3), 'ff6a2a' if on else '7a4ad0', gloss=True); s.fill(s.rect(-10, -16, 10, -13, 1), GOLD); s.fill(s.rect(-10, -5, 10, -2, 1), GOLD)
        s.fill(s.star(0, -9, 5, 5, .5), 'fff6a0', flat=True); s.fill(s.line(2, (0, -18), (2, -22), (5, -23)), CARA)
        s.fill(s.star(6, -24, 5 if on else 3, 6, .45), 'ffe050' if on else 'ff9a4a', flat=True)
    return f
def jpad(on):  # 젤리 발판
    def f(s):
        h = 3 if on else 7
        s.fill(s.el(0, -4, 17, 6), '2a9a78'); s.fill(s.el(0, -3 - h, 14, 5.4) | s.rect(-14, -3 - h, 14, -4), '5ae8a8', gloss=True); s.fill(s.el(0, -4 - h, 11, 3.6), 'a8ffd4', flat=True)
        s.fill(s.poly((0, -8 - h), (6, -3 - h), (2, -3 - h), (2, -1 - h), (-2, -1 - h), (-2, -3 - h), (-6, -3 - h)), 'ffffff', flat=True, edge=False)
    return f
def bell(s):  # 주방 종: 치면 케이크가 쏟아진다
    s.fill(s.rect(-12, -5, 12, 0, 2), '8a4c30'); s.fill(s.el(0, -6, 12, 13) & ~s.rect(-20, -5, 20, 20), GOLD, gloss=True); s.fill(s.rect(-14, -8, 14, -5, 1), 'ffe890'); s.fill(s.el(0, -20, 3), R, gloss=True)
def post(s): s.fill(s.el(0, -3, 11, 5), 'b86a34'); s.fill(s.rect(-4, -20, 4, -3, 2), W, gloss=True); [s.tone(s.line(2.4, (-8, y), (8, y - 8)) & s.rect(-4, -20, 4, -3), R, .95) for y in range(-20, 4, 7)]; s.fill(s.el(0, -21, 6, 5), GOLD, gloss=True)
def arm(s):  # 가로로 누운 막대사탕. 가운데가 축
    s.fill(s.line(4, (0, 0), (58, 0)), W); s.fill(s.el(64, 0, 13), 'ff8ab8', gloss=True)
    for i in range(28): a = i * .5; r = 1 + i * .4; s.tone(s.el(64 + r * math.cos(a), r * math.sin(a), 1.6), 'ffffff', .95)
def curse(op):  # 저주받은 상자
    def f(s):
        s.fill(s.rect(-15, -14, 15, 0, 2), '4a3a86'); s.fill(s.rect(-3, -14, 3, 0), '9cf060')
        if op: s.fill(s.rect(-13, -17, 13, -12), '1c1034', flat=True); s.fill(s.rect(-15, -29, 15, -20, 3), '6a48b8', gloss=True); [s.fill(s.el(x, y, r), 'b8ff80', flat=True) for x, y, r in ((-7, -17, 2.4), (0, -19, 3), (7, -16, 2))]
        else:
            s.fill(s.rect(-16, -23, 16, -13, 3), '6a48b8', gloss=True); s.fill(s.el(0, -15, 6, 6.4), W); [s.fill(s.el(x, -16, 1.6, 2), '1c1034', flat=True, edge=False) for x in (-2.4, 2.4)]; s.fill(s.rect(-3, -11, 3, -8), W, flat=True); s.dot(-1, -9, '1c1034', 1, 2); s.dot(2, -9, '1c1034', 1, 2)
            for k in (-1, 1): s.fill(s.poly((k * 9, -23), (k * 15, -31), (k * 14, -21)), '9cf060')
    return f
def bush(on):  # 딸기 덤불: 치면 딸기 하나
    def f(s):
        s.fill(s.el(-8, -7, 9, 8) | s.el(8, -7, 9, 8) | s.el(0, -14, 10, 9), '4cb85c' if on else '8ab87a', gloss=True); [s.fill(s.el(x, y, 2.4, 1.6), '8ae08a', edge=False) for x, y in ((-10, -11), (3, -19), (10, -9))]
        if on: [(s.fill(s.el(x, y, 3.4, 3.8), 'ff3a5a', gloss=True), s.dot(x, y - 4, 'd8ffb0', 3, 1)) for x, y in ((-6, -6), (6, -11), (-1, -15), (10, -4))]
    return f
def pig(s):  # 황금 돼지 저금통
    for x in (-8, -2, 6, 11): s.fill(s.rect(x - 2, -5, x + 2, 0, 1), 'd89a20')
    s.fill(s.el(1, -12, 15, 11), 'ffc83a', gloss=True); s.fill(s.poly((-11, -20), (-8, -27), (-3, -21)), 'ffb020'); s.fill(s.poly((0, -22), (5, -27), (7, -20)), 'ffb020')
    s.fill(s.el(-13, -10, 5, 4.4), 'ffdc80'); s.dot(-15, -10, '8a4c18', 1, 2); s.dot(-12, -10, '8a4c18', 1, 2); s.dot(-9, -15, '3a1830', 2, 3); s.dot(-3, -15, '3a1830', 2, 3); s.fill(s.rect(1, -24, 9, -22), '8a4c18', flat=True, edge=False); s.fill(s.ring(17, -13, 3, 1.6), 'ffb020')
def berry1(s): s.fill(s.el(0, 0, 5.4, 6) | s.poly((-5, 1), (5, 1), (0, 8)), 'ff3a5a', gloss=True); [s.dot(x, y, 'ffe890') for x, y in ((-2, 1), (2, 0), (0, 4))]; s.fill(s.star(0, -6, 5, 5, .4), G)

# ---------------- 가게 ----------------
WOOL, WOOL2 = 'ffc4e0', 'bfe6ff'
def sheep(mood):  # 솜사탕 양: 프레첼 뿔, 줄무늬 앞치마. 0 평소 1 눈 감음 2 기쁨 3 시무룩
    def f(s):
        up = 3 if mood == 2 else 0; s.up = up
        s.fill(s.el(-22, -16, 13, 14) | s.el(22, -16, 13, 14) | s.el(-14, -26, 13, 12) | s.el(14, -26, 13, 12) | s.el(0, -16, 25, 17), WOOL, gloss=True)
        s.fill(s.poly((-14, -26), (14, -26), (18, 2), (-18, 2)), 'fff6ea'); [s.tone(s.poly((x, -26), (x + 4, -26), (x * 1.25 + 5, 2), (x * 1.25, 2)) & s.poly((-14, -26), (14, -26), (18, 2), (-18, 2)), 'ff6a8c', .9) for x in (-13, -5, 3, 11)]
        s.fill(s.rect(-8, -14, 8, -5, 2), 'fff0c8'); s.fill(s.heart(0, -10, 3.4), R, flat=True)
        if mood == 2: [s.fill(s.line(6, (k * 18, -20), (k * 27, -33)), '6a4a58') for k in (-1, 1)]; [s.fill(s.el(k * 28, -35, 4), '5a3a4a') for k in (-1, 1)]
        elif mood == 3: [s.fill(s.line(6, (k * 19, -20), (k * 21, -8)), '6a4a58') for k in (-1, 1)]
        else: s.fill(s.line(6, (-19, -20), (-25, -10), (-19, -5)), '6a4a58'); s.fill(s.line(6, (19, -20), (27, -14), (25, -25)), '6a4a58'); s.fill(s.el(25, -27, 4), '5a3a4a')
        for k in (-1, 1): s.fill(s.el(k * 21, -48, 8, 4.6, k * .5), '6a4a58'); s.fill(s.el(k * 21, -48, 5, 2.4, k * .5), 'ffb0c0', flat=True, edge=False)
        s.fill(s.el(0, -46, 17, 16), 'fff0dc')
        s.fill(s.el(-13, -60, 9, 8) | s.el(13, -60, 9, 8) | s.el(0, -66, 12, 9) | s.el(-6, -58, 8, 6) | s.el(7, -58, 8, 6), WOOL, gloss=True); s.fill(s.el(9, -67, 7, 5) | s.el(17, -60, 5, 5), WOOL2)
        for k in (-1, 1):  # 프레첼 뿔
            s.fill(s.ring(k * 21, -61, 8, 4), 'c8783a', gloss=True); s.fill(s.el(k * 21, -61, 2, 2), 'c8783a', edge=False); [s.dot(k * 21 + x, -61 + y, 'fffbe8') for x, y in ((-5, -3), (4, -4), (5, 3), (-3, 5))]
        for k in (-1, 1):
            x = k * 8
            if mood == 0: s.fill(s.el(x, -46, 3, 4), '3b1a38', flat=True, edge=False); s.dot(x - 1, -48, 'ffffff', 2, 2); s.dot(x + 1, -44, 'c87aa0')
            elif mood == 3: s.fill(s.el(x, -45, 3, 3.4), '3b1a38', flat=True, edge=False); s.dot(x - 1, -46, 'ffffff', 2, 1); s.fill(s.line(1.6, (x - 3, -51 + k), (x + 3, -51 - k)), '8a5a68', flat=True, edge=False)
            else: s.fill(s.line(2, (x - 4, -44), (x, -47 if mood == 2 else -43), (x + 4, -44)), '3b1a38', flat=True, edge=False)
            s.fill(s.el(k * 12, -39, 3, 1.8), 'ff9cae', flat=True, edge=False)
        s.fill(s.el(0, -40, 2.2, 1.6), 'e87a90', flat=True, edge=False)
        if mood == 2: s.fill(s.el(0, -35, 4.4, 3.4) & ~s.rect(-9, -40, 9, -36), 'd84a5a', flat=True, edge=False)
        elif mood == 3: s.fill(s.line(1.6, (-3, -34), (0, -36), (3, -34)), '8a3048', flat=True, edge=False)
        else: s.fill(s.line(1.6, (-4, -37), (-2, -35), (0, -37), (2, -35), (4, -37)), '8a3048', flat=True, edge=False)
        s.fill(s.poly((-10, -30), (0, -26), (-10, -22)), GOLD); s.fill(s.poly((10, -30), (0, -26), (10, -22)), GOLD); s.fill(s.el(0, -26, 3), R, gloss=True)
        s.up = 0
    return f
def shop(s):  # 던전의 좌판
    s.fill(s.rect(-26, -34, -23, 0), CARA); s.fill(s.rect(23, -34, 26, 0), CARA)
    s.fill(s.el(-7, -18, 8, 8) | s.el(7, -18, 8, 8), WOOL, gloss=True); s.fill(s.el(0, -25, 8, 7.4), 'fff0dc'); s.fill(s.el(-6, -31, 5, 4) | s.el(6, -31, 5, 4) | s.el(0, -33, 6, 5), WOOL, gloss=True)
    for k in (-1, 1): s.fill(s.ring(k * 11, -30, 4, 2.4), 'c8783a')
    s.eyes(0, -25, 3.6, 'o'); s.mouth(0, -21, 'u')
    s.fill(s.rect(-27, -14, 27, 0, 1.5), WAF); [s.tone(s.rect(x, -13, x + 1, -1), 'a8641c', .6) for x in range(-24, 27, 6)]; s.fill(s.rect(-29, -17, 29, -13, 1), W)
    for i in range(7): s.fill(s.rect(-28 + i * 8, -48, -20 + i * 8, -38) | s.el(-24 + i * 8, -38, 4, 3.4), [R, W][i % 2])
    s.fill(s.el(-19, -20, 4, 3.4), K, gloss=True); s.fill(s.el(19, -20, 4, 3.4), M, gloss=True)
def lamb(i):  # 마을 상점 앞의 양
    def f(s):
        s.sq = .04 * i; [s.fill(s.rect(x - 2, -5, x + 2, 0, 1), '6a4a58') for x in (-4, 4)]
        s.fill(s.el(-6, -9, 6, 6) | s.el(6, -9, 6, 6) | s.el(0, -9, 8, 7), WOOL, gloss=True); s.fill(s.rect(-4, -12, 4, -4, 1), 'fff6ea'); s.fill(s.heart(0, -8, 2.4), R, flat=True)
        s.fill(s.el(0, -18, 8.4, 7.6), 'fff0dc'); s.fill(s.el(-6, -24, 5, 4.4) | s.el(6, -24, 5, 4.4) | s.el(0, -26, 6, 5), WOOL, gloss=True)
        for k in (-1, 1): s.fill(s.ring(k * 11, -23, 4, 2.4), 'c8783a')
        s.eyes(0, -18, 3.6, 'o'); s.mouth(0, -14, 'u')
    return f
world.PROP['shop'] = (shop, 64, 54)

def snack(s): s.fill(s.poly((-9, 0), (9, 0), (6, 9), (-6, 9)), '6cb0f0', gloss=True); s.fill(s.el(-4, -2, 5, 4.4) | s.el(4, -2, 5, 4.4), 'fff4e0', gloss=True); s.fill(s.el(0, -6, 5, 4.4), 'ffb0d0', gloss=True); s.fill(s.el(2, -10, 2.4), 'ff3a5a'); s.fill(s.line(2, (5, -5), (9, -11)), 'c88850')
def gacha(s): s.fill(s.rect(-8, 3, 8, 11, 2), 'ff5a7a', gloss=True); s.fill(s.el(0, -3, 9, 8), 'dff4ff', gloss=True); [s.fill(s.el(x, y, 2.6), c) for x, y, c in ((-4, 0, 'ffd23f'), (1, 1, '6cc8f4'), (5, -1, '8ad47a'), (-1, -4, 'ff8ac0'))]; s.fill(s.rect(-9, 2, 9, 4), GOLD, flat=True); s.fill(s.el(0, 7, 2.4), W); s.fill(s.rect(-3, -12, 3, -10), GOLD, flat=True)
def pack(s): s.fill(s.poly((-9, 10), (-7, -4), (7, -4), (9, 10)), 'c88850', gloss=True); s.fill(s.poly((-7, -4), (-9, -9), (0, -6), (9, -9), (7, -4)), 'e8b070'); s.fill(s.rect(-8, -5, 8, -3), R, flat=True); s.fill(s.star(0, 4, 4.4), 'a0f0dc', flat=True)
def person(s): s.fill(s.el(0, -4, 6, 6), 'ffe3c8', gloss=True); s.fill(s.el(0, -7, 7, 5) & ~s.rect(-9, -5, 9, 5), 'b8653c'); s.fill(s.el(0, 10, 9, 8) & ~s.rect(-12, 9, 12, 20), 'ff6a8c', gloss=True); s.dot(-2, -3, '3a1830', 1, 2); s.dot(3, -3, '3a1830', 1, 2)

def dice(s): s.fill(s.rect(-8, -8, 8, 8, 3), 'fffaf0', gloss=True); s.fill(s.rect(-8, 5, 8, 8, 2), 'd8c0e8', flat=True); [s.fill(s.el(x, y, 1.9), c) for x, y, c in ((-4, -4, 'ff5a7a'), (4, -4, '6a48c0'), (0, 0, 'ff5a7a'), (-4, 4, '6a48c0'), (4, 4, 'ff5a7a'))]
def extra(add):
    def mk(n, w, h, f, oy=None): s = Pen(w, h, None, oy); f(s); add(n, s.outline())
    def ico(n, f): s = Pen(24, 24, 12, 12); f(s); add(n, s.outline())
    mk('toy_mine', 30, 34, mine(False)); mk('toy_mine_x', 30, 34, mine(True)); mk('toy_pad', 40, 24, jpad(False)); mk('toy_pad_x', 40, 24, jpad(True))
    mk('toy_bell', 34, 30, bell); mk('toy_post', 28, 32, post); mk('toy_curse', 38, 38, curse(False)); mk('toy_curse_x', 38, 38, curse(True))
    mk('toy_bush', 40, 30, bush(True)); mk('toy_bush_x', 40, 30, bush(False)); mk('toy_pig', 44, 34, pig); mk('strawb', 16, 20, berry1, 9)
    s = Pen(84, 32, 4, 16); arm(s); add('toy_arm', s.outline())
    [mk(f'sheep{i}', 84, 84, sheep(i), 80) for i in range(4)]
    [mk(f'lamb_{i}', 40, 38, lamb(i)) for i in (0, 1)]
    ico('u_snack', snack); ico('u_gacha', gacha); ico('u_pack', pack); ico('u_me', person); ico('u_dice', dice)
