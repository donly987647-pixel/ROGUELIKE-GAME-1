"""디저트 마을: 건물, 소품, 땅"""
import math
from lib import *
from world import R, G, B, Y, P, W, C, O, M, K, WAF, GOLD, STEEL, CARA, lolly, gum
def drips(s, x0, x1, y, c, seed=1, n=None):
    r = np.random.default_rng(seed); n = n or int((x1 - x0) / 9); st = (x1 - x0) / n
    m = s.rect(x0, y - 5, x1, y + 2)
    for i in range(n): m |= s.el(x0 + st * (i + .5), y + 1, st * .52, r.integers(3, 9))
    s.fill(m, c, deep=4)
def window(s, x, y, w=8, h=9, c='ffeca0'): s.fill(s.rect(x - w - 2, y - h - 2, x + w + 2, y + h + 2, 3), W); s.fill(s.rect(x - w, y - h, x + w, y + h, 2), c, flat=True); s.fill(s.rect(x - .8, y - h, x + .8, y + h) | s.rect(x - w, y - .8, x + w, y + .8), W, flat=True, edge=False)
def door(s, x, w=11, h=30, c='8a4c30', glow='ffd890'): s.fill(s.rect(x - w - 3, -h - 2, x + w + 3, 0, 4) | s.el(x, -h, w + 3, w + 3), W); s.fill(s.rect(x - w, -h, x + w, 0) | s.el(x, -h, w, w), c); s.fill(s.el(x, -h, w - 4, w - 5), glow, flat=True); s.fill(s.el(x + w - 4, -h / 2, 1.8), GOLD)
def sign(s, x, y, f, c=W): s.fill(s.el(x, y, 13), c); s.fill(s.el(x, y, 10.6), 'fff0e0', flat=True, edge=False); a = S(26, 26, 13, 13); f(a); a.outline(); m = a.a[..., 3] > 0; Y0, X0 = int(s.oy + y - 13), int(s.ox + x - 13); s.a[Y0:Y0 + 26, X0:X0 + 26][m] = a.a[m]
def smith(s):  # 초콜릿 대장간
    s.fill(s.rect(30, -96, 44, -50), '6a3a2c'); s.fill(s.rect(27, -100, 47, -92, 2), W)
    s.fill(s.rect(-46, -52, 46, 0, 2), '9a5c40')
    for y in range(-46, 0, 10): s.tone(s.rect(-46, y, 46, y + 1), '4a2018', .55); [s.tone(s.rect(x + (y // 10 % 2) * 8, y, x + 1 + (y // 10 % 2) * 8, y + 10), '4a2018', .55) for x in range(-46, 46, 16)]
    s.fill(s.poly((-56, -48), (-38, -84), (38, -84), (56, -48)), '5a3024', gloss=True); drips(s, -54, 54, -49, 'ff8a3a', 3)
    door(s, -20, 11, 26, '4a2820', 'ff9a40'); s.fill(s.rect(4, -36, 40, -8, 3), W); s.fill(s.rect(7, -33, 37, -10, 2), '4a1c18', flat=True); s.fill(s.poly((10, -10), (13, -22), (17, -16), (22, -29), (27, -16), (31, -22), (34, -10)), 'ff7a28', flat=True, edge=False); s.fill(s.poly((16, -10), (22, -20), (28, -10)), Y, flat=True, edge=False)
    sign(s, 0, -68, lambda a: (a.fill(a.line(2.6, (-6, 7), (3, -2)), 'a05a30'), a.fill(a.poly((-2, -5), (3, -9), (9, -3), (4, 2)), STEEL)))
def shop(s):  # 판매점
    s.fill(s.rect(-46, -54, 46, 0, 2), 'ffe0b0'); s.fill(s.poly((-52, -50), (-40, -84), (40, -84), (52, -50)), 'ff7a98', gloss=True); s.fill(s.rect(-42, -88, 42, -81, 3), W)
    for i in range(8): s.fill(s.rect(-52 + i * 13, -52, -39 + i * 13, -40) | s.el(-45.5 + i * 13, -40, 6.5, 5), [R, W][i % 2])
    s.fill(s.rect(-42, -34, 8, -10, 2), W); s.fill(s.rect(-39, -31, 5, -13), 'ffeca0', flat=True); [s.fill(s.el(x, -17, 5, 4.4), c, gloss=True) for x, c in ((-32, K), (-20, 'dc9c56'), (-8, M))]; s.fill(s.rect(-44, -12, 10, -6, 1.5), 'c87c40')
    door(s, 27, 10, 24, 'c84868'); sign(s, 0, -68, lambda a: (a.fill(a.el(0, 0, 8), GOLD, gloss=True), a.fill(a.star(0, 0, 4.4), 'c87820', flat=True)))
def store(s):  # 창고: 커다란 쿠키 단지
    s.fill(s.rect(-42, -64, 42, 0, 16), 'c4ecfa', gloss=True); s.fill(s.rect(-37, -44, 37, -4, 13), 'dff6fd', flat=True, edge=False)
    r = np.random.default_rng(2)
    for x, y in ((-28, -40), (-14, -44), (2, -41), (17, -44), (29, -38), (-31, -27), (31, -25), (-32, -13), (31, -12), (-20, -34), (22, -33)): s.fill(s.el(x, y, 7, 6.4), ['dc9c56', K, M, 'f0c060'][r.integers(4)], gloss=True)
    s.fill(s.rect(-46, -72, 46, -60, 4), R, gloss=True); s.fill(s.rect(-38, -82, 38, -70, 5), 'ff8aa0', gloss=True); s.fill(s.el(0, -86, 7), Y, gloss=True)
    door(s, 0, 12, 24, 'c87c40'); sign(s, 26, -52, lambda a: (a.fill(a.rect(-8, -1, 8, 8, 1), 'c87c40'), a.fill(a.rect(-9, -6, 9, 0, 1.4), 'e8a860'), a.fill(a.rect(-1.6, -6, 1.6, 5), GOLD)))
def cup(a, k=1): a.fill(a.ring(0, -3 * k, 8 * k, 2 * k) & ~a.rect(-20, 1 * k, 20, 20), 'e8a020'); a.fill(a.poly((-6 * k, -9 * k), (6 * k, -9 * k), (4 * k, 1 * k), (0, 4 * k), (-4 * k, 1 * k)), 'ffc832', gloss=True); a.fill(a.rect(-1.5 * k, 2 * k, 1.5 * k, 7 * k), 'e8a020'); a.fill(a.rect(-5 * k, 6 * k, 5 * k, 9 * k, 1), '8a4a3a'); a.fill(a.star(0, -4 * k, 2.8 * k), 'fffbe8', flat=True, edge=False)
def fame(s):  # 명예의 전당: 금빛 커스터드 지붕의 극장
    s.fill(s.rect(-48, -48, 48, 0, 3), 'fff0dc'); [s.fill(s.rect(x - 4, -46, x + 4, 0, 1.5), W) for x in (-40, -25, 25, 40)]
    s.fill(s.rect(-54, -56, 54, -46, 2), 'd8345c', gloss=True); s.fill(s.el(0, -56, 44, 32) & ~s.rect(-80, -56, 80, 20), 'ffc040', gloss=True)
    [s.tone(s.el(0, -56, 44, 32) & ~s.rect(-80, -56, 80, 20) & s.rect(x, -100, x + 5, -56), 'ffe088', .8) for x in (-34, -18, 13, 29)]
    drips(s, -54, 54, -56, W, 5); s.fill(s.rect(-3, -94, 3, -86), W); s.fill(s.star(0, -97, 9), 'ffe070', gloss=True)
    door(s, 0, 14, 28, 'c02c50', 'ffe8a0'); [s.fill(s.poly((x - 5, -44), (x + 5, -44), (x + 5, -24), (x, -28), (x - 5, -24)), c) for x, c in ((-32.5, '5a8ae8'), (32.5, '5a8ae8'))]
    sign(s, 0, -68, lambda a: cup(a, .9))
def book(s):  # 도감관: 와플 도서관
    s.fill(s.rect(-46, -50, 46, 0, 2), 'f0c070')
    for x in range(-46, 46, 11): s.tone(s.rect(x, -50, x + 1.4, 0), 'c08030', .7)
    for y in range(-50, 0, 11): s.tone(s.rect(-46, y, 46, y + 1.4), 'c08030', .7)
    s.fill(s.poly((-54, -48), (0, -88), (54, -48)), '58c0a8', gloss=True); drips(s, -54, 54, -48, W, 5)
    [s.fill(s.rect(x - 4, -44, x + 4, 0, 1.5), W) for x in (-38, 38)]; door(s, 0, 13, 27, '3a7a70'); window(s, -24, -24, 5, 9); window(s, 24, -24, 5, 9)
    sign(s, 0, -66, lambda a: (a.fill(a.poly((0, -5), (-9, -7), (-9, 5), (0, 7)), B), a.fill(a.poly((0, -5), (9, -7), (9, 5), (0, 7)), 'fff8e8'), a.dot(5, -1, C, 4, 1), a.dot(5, 2, C, 4, 1)))
def gacha(s):  # 두근두근 뽑기방: 커다란 캡슐 뽑기 기계
    s.fill(s.rect(-40, -46, 40, 0, 5), 'f04a6a', gloss=True); s.fill(s.rect(-44, -6, 44, 0, 2), 'b8284a'); s.fill(s.rect(-44, -52, 44, -43, 4), 'ffd860', gloss=True)
    s.fill(s.el(0, -84, 40, 38) & (s.y < -50), 'c8ecfa', gloss=True); m = s.el(0, -84, 36, 34) & (s.y < -53); r = np.random.default_rng(5)
    for y in (-58, -66, -74, -82):
        for x in range(-34, 36, 12): s.fill(s.el(x + (y // 8 % 2) * 6, y + r.integers(-2, 3), 6.4) & m, ['ff8ab0', Y, '58c8f8', G, P, O][r.integers(6)], gloss=True)
    s.tone(s.el(-16, -96, 10, 14, .5) & ~s.el(-12, -93, 10, 14, .5), 'ffffff', .8); s.fill(s.rect(-12, -126, 12, -118, 3), 'f04a6a', gloss=True); s.fill(s.el(0, -128, 5), Y, gloss=True)
    door(s, -20, 11, 24, 'a02040', 'ffe8a0'); s.fill(s.el(20, -28, 11), W); s.fill(s.el(20, -28, 8), 'ffd860', gloss=True); s.fill(s.rect(12, -30, 28, -26, 1.5), 'c87820'); s.fill(s.rect(10, -13, 32, -5, 2), '5a1830', flat=True); s.fill(s.el(21, -9, 4), '58c8f8', gloss=True)
def castle(s):  # 디저트 던전 입구: 케이크 성
    for k in (-1, 1): s.fill(s.rect(k * 56 - 14, -84, k * 56 + 14, 0, 3), 'fff0dc'); drips(s, k * 56 - 14, k * 56 + 14, -80, K, 4 + k, 3); s.fill(s.poly((k * 56 - 18, -84), (k * 56 + 18, -84), (k * 56, -116)), P, gloss=True); s.fill(s.el(k * 56, -118, 4), Y, gloss=True); window(s, k * 56, -52, 5, 8)
    s.fill(s.rect(-50, -62, 50, 0, 3), 'ffd8a0'); drips(s, -50, 50, -58, 'ff8ab0', 2); s.fill(s.rect(-38, -92, 38, -60, 3), 'fff0dc'); drips(s, -38, 38, -88, M, 6); s.fill(s.rect(-24, -114, 24, -90, 3), 'ffc0d4'); drips(s, -24, 24, -111, W, 7)
    [(s.fill(s.rect(x - 1.6, -128, x + 1.6, -115), c), s.fill(s.el(x, -131, 2, 3.4), O, flat=True)) for x, c in ((-13, B), (0, Y), (13, G))]
    s.fill(s.rect(-25, -34, 25, 0) | s.el(0, -34, 25, 22), W, gloss=True); m = s.rect(-20, -34, 20, 0) | s.el(0, -34, 20, 17); s.fill(m, '4a2058', flat=True)
    d = np.hypot(s.x, (s.y + 24)) ; s.a[m & (d < 17), :3] = rgb('7a3a90'); s.a[m & (d < 12), :3] = rgb('b860b8'); s.a[m & (d < 7), :3] = rgb('ffb0d8')
    [s.fill(s.el(x, y, 4.4), c, gloss=True) for x, y, c in ((-40, -36, R), (40, -36, R), (-40, -14, G), (40, -14, Y), (-28, -76, Y), (28, -76, B), (0, -76, R))]
def fountain(s):
    s.fill(s.el(0, -9, 40, 13), 'ffe0ec', gloss=True); s.fill(s.el(0, -12, 34, 9), '7a4230', flat=True); s.fill(s.el(-4, -13, 24, 5), '94563e', flat=True, edge=False); s.fill(s.rect(-5, -40, 5, -12), W); s.fill(s.el(0, -40, 20, 6), 'ffe0ec'); s.fill(s.el(0, -42, 16, 4), '7a4230', flat=True)
    [s.fill(s.line(3.4, (x, -41), (x * 1.3, -14)), '7a4230', flat=True) for x in (-16, 16)]; s.fill(s.el(0, -52, 9, 8), K, gloss=True); s.fill(s.el(0, -62, 6, 5), W, gloss=True); s.fill(s.el(0, -69, 4), R, gloss=True)
def lamp(s): s.fill(s.line(3, (0, 0), (0, -34)), W); [s.tone(s.line(2, (-4, y), (4, y - 5)) & s.line(3, (0, 0), (0, -34)), R, .95) for y in range(-32, 4, 8)]; s.fill(s.el(0, -40, 7), 'fff0a0', gloss=True); s.fill(s.el(0, -47, 4, 2), R)
def bench(s): s.fill(s.rect(-15, -9, 15, -5, 1), WAF, gloss=True); s.fill(s.rect(-15, -17, 15, -12, 1), WAF); [s.fill(s.rect(x - 1.5, -17, x + 1.5, 0), CARA) for x in (-12, 12)]
def table(s): s.fill(s.rect(-2, -12, 2, 0), W); s.fill(s.el(0, -13, 17, 6), 'fff0f4', gloss=True); s.fill(s.rect(-7, -21, 1, -14, 1), K); s.fill(s.el(-3, -23, 2), R); s.fill(s.rect(5, -19, 10, -14, 1), B)
def hedge(s): s.fill(s.el(-11, -8, 9, 8) | s.el(0, -10, 10, 10) | s.el(11, -8, 9, 8), '58b868', gloss=True); [s.dot(x, y, c, 2, 2) for x, y, c in ((-12, -10, 'ffb0d0'), (-2, -14, 'fff0a0'), (6, -7, 'ffb0d0'), (13, -11, 'ffffff'))]
def post(s): s.fill(s.rect(-1.6, -26, 1.6, 0), CARA); s.fill(s.poly((-14, -28), (10, -28), (15, -23), (10, -18), (-14, -18)), WAF); s.fill(s.heart(-1, -24, 3), R, flat=True)
def flag(s): [s.fill(s.poly((-48 + i * 16, -3 - 5 * math.sin(i / 5 * math.pi) * -1), (-36 + i * 16, -3 - 5 * math.sin((i + .8) / 5 * math.pi) * -1), (-42 + i * 16, 12 + 5 * math.sin((i + .4) / 5 * math.pi))), [R, Y, B, G, K, P][i]) for i in range(6)]
PROP = {'b_gacha': (gacha, 100, 142), 'b_smith': (smith, 120, 108), 'b_sell': (shop, 112, 100), 'b_stash': (store, 100, 100), 'b_wear': (fame, 118, 112), 'b_codex': (book, 116, 96), 'b_gate': (castle, 156, 140), 'fountain': (fountain, 88, 80), 'lamp': (lamp, 20, 54), 'bench': (bench, 36, 22), 'table': (table, 40, 30), 'hedge': (hedge, 46, 24), 'post': (post, 34, 34)}

def carousel(s):  # 회전목마: 마카롱 지붕, 줄무늬 기둥
    s.fill(s.el(0, -8, 40, 11), 'ffe0ec', gloss=True); s.fill(s.el(0, -11, 35, 8), 'fff6ea', flat=True)
    s.fill(s.rect(-6, -58, 6, -10), 'ffd070', gloss=True)
    s.fill(s.poly((-46, -56), (0, -92), (46, -56)), 'ff7a98', gloss=True); [s.tone(s.poly((x, -56), (0, -92), (x + 11, -56)), 'fffaf0', .9) for x in (-41, -17, 7, 31)]
    s.fill(s.rect(-46, -58, 46, -51, 3), W); drips(s, -45, 45, -52, 'ffd060', 5, 9); s.fill(s.star(0, -96, 7), Y, gloss=True)
def horse(s): s.fill(s.line(2, (0, -34), (0, 0)), GOLD, flat=True); s.fill(s.el(0, -11, 8, 5), W, gloss=True); s.fill(s.el(7, -17, 3.6, 5), W); s.fill(s.line(2.4, (-5, -8), (-7, -2)) | s.line(2.4, (5, -8), (7, -2)), W); s.fill(s.line(3, (4, -21), (2, -13)), K, flat=True); s.fill(s.rect(-3, -17, 3, -12, 1), R); s.dot(8, -18, INK, 1, 1)
def stall(a, b, goods):
    def f(s):
        [s.fill(s.rect(x - 1.6, -40, x + 1.6, 0), W) for x in (-26, 26)]; s.fill(s.rect(-28, -18, 28, 0, 2), WAF, gloss=True); [s.tone(s.rect(x, -18, x + 1, 0), CARA, .7) for x in range(-22, 28, 8)]
        s.fill(s.rect(-30, -21, 30, -16, 1), CARA); [s.fill(s.el(x, -24, 4.6, 4), c, gloss=True) for x, c in zip(range(-22, 27, 11), goods)]
        for i in range(8): s.fill(s.rect(-32 + i * 8, -50, -24 + i * 8, -38) | s.el(-28 + i * 8, -38, 4, 4), [a, b][i % 2])
        s.fill(s.poly((-32, -49), (-26, -58), (26, -58), (32, -49)), a, gloss=True)
    return f
def arch(s):  # 시장 입구
    for x in (-38, 38): m = s.fill(s.rect(x - 4, -58, x + 4, 0, 2), W); [s.tone(s.line(3, (x - 6, y), (x + 6, y - 8)) & m, K, .95) for y in range(-54, 8, 10)]; s.fill(s.el(x, -60, 6), Y, gloss=True)
    s.fill(s.ring(0, -52, 40, 9, 24) & ~s.rect(-60, -52, 60, 10), 'ff8ab0', gloss=True); s.fill(s.el(0, -74, 12), W, gloss=True); s.fill(s.el(0, -75, 6), K, gloss=True); s.fill(s.poly((-6, -75), (6, -75), (0, -65)), WAF)
def camp(k):
    def f(s): [s.fill(s.el(x, y, 4, 3), '9a90a8') for x, y in ((-11, -3), (11, -3), (-6, 0), (6, 0), (0, 1))]; s.fill(s.line(4, (-8, -2), (7, -7)), CARA); s.fill(s.line(4, (8, -2), (-7, -7)), CARA); s.fill(s.poly((-8, -5), (-6, -15 - k * 2), (-2, -11), (1 - k * 2, -24 + k * 2), (4, -12), (7, -17 + k), (8, -5)), 'ff8a30', flat=True); s.fill(s.poly((-4, -5), (-1 + k, -14), (4, -5)), Y, flat=True, edge=False)
    return f
def berry(s): [s.fill(s.el(x, -4, 6, 5), '58b868', gloss=True) for x in (-7, 6)]; s.fill(s.el(0, -8, 7, 6), '58b868', gloss=True); [(s.fill(s.poly((x - 3.4, y - 2), (x + 3.4, y - 2), (x, y + 4)) | s.el(x, y - 1.6, 3.4, 2), R), s.dot(x, y, Y, 1, 1)) for x, y in ((-8, -2), (0, -6), (7, -2))]
def fence(s): [s.fill(s.rect(x - 2, -13, x + 2, 0, 1), WAF) for x in (-13, 0, 13)]; [s.fill(s.rect(-17, y, 17, y + 3), 'f8dca4') for y in (-11, -5)]
def fencev(s): s.fill(s.rect(-1, -26, 1, 0), 'f8dca4'); [s.fill(s.rect(-2.5, y - 12, 2.5, y, 1), WAF) for y in (-12, 0)]
def bags(s):  # 훈련장 구석의 모래주머니
    [s.fill(s.el(x, y, 8, 4.6), c, gloss=True) for x, y, c in ((-8, -4, 'c89a64'), (8, -4, 'b88a58'), (0, -11, 'd8ac74'))]; [s.fill(s.rect(x - 1, y - 4, x + 1, y + 4), 'a04838', flat=True, edge=False) for x, y in ((-8, -4), (8, -4), (0, -11))]
def arms(s):  # 연습용 무기 걸이
    [s.fill(s.rect(x - 1.6, -24, x + 1.6, 0), CARA) for x in (-16, 16)]; [s.fill(s.rect(-18, y, 18, y + 3), WAF) for y in (-21, -8)]
    s.fill(s.poly((-11, -30), (-8, -30), (-8, -8), (-11, -8)), 'f4e4c0', gloss=True); s.fill(s.rect(-13, -9, -6, -6, 1), R); s.fill(s.line(3, (0, -28), (0, -3)), CARA); s.fill(s.rect(-5, -33, 5, -24, 2), 'd8ac74', gloss=True); s.fill(s.line(2.4, (10, -31), (10, -3)), CARA); s.fill(s.poly((6.5, -30), (13.5, -30), (10, -38)), STEEL, gloss=True)
def boat(s): s.fill(s.el(0, -4, 17, 8) & ~s.rect(-30, -30, 30, -4), Y, gloss=True); s.fill(s.line(2, (0, -6), (0, -27)), CARA); s.fill(s.poly((2, -27), (13, -11), (2, -10)), W); s.fill(s.poly((-2, -23), (-10, -10), (-2, -10)), K)
def duck(s): s.fill(s.el(0, -5, 8, 5), 'fffaf0', gloss=True); s.fill(s.el(6, -11, 4.6), 'fffaf0', gloss=True); s.fill(s.poly((10, -12), (14, -10.6), (10, -9)), O, flat=True); s.dot(7, -12, INK, 1, 2)
def balloon(s):  # 컵케이크 열기구
    [s.fill(s.line(1, (x, -26), (x * .5, -10)), CARA, flat=True) for x in (-14, 14)]; s.fill(s.rect(-8, -11, 8, 0, 2), WAF, gloss=True); s.fill(s.poly((-22, -48), (22, -48), (13, -24), (-13, -24)), 'ff8ab0'); [s.tone(s.poly((x, -48), (x + 5, -48), (x * .6 + 3, -24), (x * .6, -24)), W, .9) for x in (-18, -6, 6)]
    s.fill(s.el(0, -52, 26, 11), 'fff4e8', gloss=True); s.fill(s.el(0, -63, 19, 9), 'fff4e8', gloss=True); s.fill(s.el(0, -72, 11, 7), 'fff4e8', gloss=True); s.fill(s.el(0, -80, 5), R, gloss=True); [s.dot(x, y, c, 3, 1) for x, y, c in ((-14, -54, B), (4, -57, K), (14, -50, G), (-6, -65, P), (8, -66, Y))]
PROP.update({'fencev': (fencev, 10, 30), 'bags': (bags, 36, 20), 'arms': (arms, 42, 44), 'carousel': (carousel, 100, 108), 'horse': (horse, 26, 38), 'stall0': (stall(R, W, [R, Y, G, O, K]), 68, 62), 'stall1': (stall('58c0d8', W, [K, W, M, 'c89060', P]), 68, 62), 'arch': (arch, 96, 92), 'camp0': (camp(0), 32, 30), 'camp1': (camp(1), 32, 30), 'berry': (berry, 30, 20), 'fence': (fence, 38, 18), 'boat': (boat, 40, 32), 'duck': (duck, 32, 20), 'balloon': (balloon, 58, 90), 'flags': (lambda s: (setattr(s, 'up', 14), flag(s)), 104, 34)})

HX, HY = 20, 16
POND = (-11.6, 11.8, 5.2, 2.5)  # arena.gd의 POND와 같다
def ground():  # 마을 땅 한 장: 잔디 하나, 길 하나. 가게 줄 앞마다 곧은 길이 지나고 가운데서 만난다
    w, h = HX * 32, HY * 32; s = S(w, h, 0, 0); s.a[..., 3] = 255; y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(4)
    P_ = lambda a, b: ((a + HX) * 16, (b + HY) * 16)
    box = lambda x0, y0, x1, y1, k=14: s.rect(*P_(x0, y0), *P_(x1, y1), k)
    s.a[..., :3] = rgb('9be08a'); s.a[((x + y // 2) // 40 % 2 == 0), :3] = rgb('95db84')
    # 웨하스 길
    m = box(-18.8, -6.4, 18.8, -3.1) | box(-18.8, 3.4, 18.8, 6.2) | box(-2.3, -7, 2.3, 8) | s.el(*P_(0, .3), 84, 66)
    ring_ = s.el(*P_(0, 11.3), 92, 58) & ~s.el(*P_(0, 10.6), 58, 30); m |= ring_ | box(-6.4, 12.6, 6.4, 14.4, 12)
    s.a[binary_dilation(m, iterations=5) & ~m, :3] = rgb('7cc870'); s.a[binary_dilation(m, iterations=3) & ~m, :3] = rgb('c08a50')
    bw, bh = 22, 14; off = (y // bh % 2) * 11; s.a[m, :3] = rgb('f8dca4')
    s.a[m & (((x + off) % bw == 0) | (y % bh == 0)), :3] = rgb('f0cc90'); s.a[m & (((x + off) % bw == 1) & (y % bh > 0) | (y % bh == 1) & ((x + off) % bw > 0)), :3] = rgb('fff0c8')
    s.a[s.ring(*P_(0, .3), 74, 3, 56), :3] = rgb('ffb0c4')
    # 우유 연못
    px, py, rx, ry = POND; c = P_(px, py); pond = s.el(*c, rx * 16, ry * 16); s.a[binary_dilation(pond, iterations=6) & ~pond, :3] = rgb('ffe8b8'); s.a[binary_dilation(pond, iterations=2) & ~pond, :3] = rgb('c08a50')
    s.a[pond, :3] = rgb('d8f0ff'); s.a[pond & np.roll(~pond, 5, 0), :3] = rgb('a8d0f0'); d = np.hypot((x - c[0]) / (rx * 16), (y - c[1]) / (ry * 16)); s.a[pond & (np.abs(d - .66) < .025) & (np.sin(x / 9) > -.3), :3] = rgb('ffffff')
    # 회전목마 자리
    c = P_(11.2, 12.4); m2 = s.el(*c, 60, 30); s.a[binary_dilation(m2, iterations=3) & ~m2, :3] = rgb('c08a50'); s.a[m2, :3] = rgb('fff0c8'); s.a[s.ring(*c, 50, 3, 24), :3] = rgb('ffb0c4')
    # 길가의 꽃: 줄 맞춰 심는다
    free = ~binary_dilation(m | pond | m2, iterations=7)
    for q in range(-18, 19, 2):
        for yy in (-2.3, 7.0):
            a, b = P_(q + 1, yy); a, b = int(a), int(b)
            if a < w - 4 and free[b, a]: s.fill(s.el(a, b + 2, 4, 2), '6cbc60', flat=True, edge=False); s.fill(s.el(a, b - 2, 3, 2.6), ['ff9cbc', 'ffe070', 'ffffff'][q // 2 % 3], flat=True, edge=False); s.fill(s.el(a, b - 2, 1), 'ffb040', flat=True, edge=False)
    g = binary_dilation(m | pond | m2, iterations=8); t = ~g & (r.random((h, w)) < .0022)
    for k, dd in enumerate(((0, 0), (0, 2), (1, 1))): s.a[np.roll(t, dd, (0, 1)) & ~g, :3] = rgb(['7cc870', '7cc870', 'b4eca0'][k])
    return s
