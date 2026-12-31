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
def dress(s):  # 의상실: 마카롱 집
    s.fill(s.rect(-44, -46, 44, 0, 6), 'fff0f4'); [s.tone(s.rect(x, -46, x + 5, 0) & s.rect(-44, -46, 44, 0, 6), 'ffc8dc', .9) for x in range(-40, 44, 14)]
    s.fill(s.el(0, -46, 52, 11), W); s.fill(s.el(0, -56, 54, 14), 'c8a0f8', gloss=True); s.fill(s.el(0, -66, 40, 9), W); s.fill(s.el(0, -76, 38, 13), M, gloss=True); s.fill(s.heart(0, -94, 8), R, gloss=True)
    window(s, 27, -24, 9, 10, 'ffe4f0'); s.fill(s.el(27, -26, 3), 'ffd8b4', edge=False); s.fill(s.poly((23, -23), (31, -23), (33, -14), (21, -14)), P, edge=False); door(s, -14, 11, 25, 'a070e0', 'ffe0f4')
    sign(s, 0, -62, lambda a: (a.fill(a.line(1.6, (0, -4), (0, -7), (3, -8)), STEEL), a.fill(a.poly((-9, 3), (0, -4), (9, 3), (7, 5), (0, 0), (-7, 5)), K)))
def book(s):  # 도감관: 와플 도서관
    s.fill(s.rect(-46, -50, 46, 0, 2), 'f0c070')
    for x in range(-46, 46, 11): s.tone(s.rect(x, -50, x + 1.4, 0), 'c08030', .7)
    for y in range(-50, 0, 11): s.tone(s.rect(-46, y, 46, y + 1.4), 'c08030', .7)
    s.fill(s.poly((-54, -48), (0, -88), (54, -48)), '58c0a8', gloss=True); drips(s, -54, 54, -48, W, 5)
    [s.fill(s.rect(x - 4, -44, x + 4, 0, 1.5), W) for x in (-38, 38)]; door(s, 0, 13, 27, '3a7a70'); window(s, -24, -24, 5, 9); window(s, 24, -24, 5, 9)
    sign(s, 0, -66, lambda a: (a.fill(a.poly((0, -5), (-9, -7), (-9, 5), (0, 7)), B), a.fill(a.poly((0, -5), (9, -7), (9, 5), (0, 7)), 'fff8e8'), a.dot(5, -1, C, 4, 1), a.dot(5, 2, C, 4, 1)))
def kitchen(s):  # 비밀 주방: 커다란 솥 지붕
    s.fill(s.rect(-44, -48, 44, 0, 3), 'fff0d8'); [s.tone(s.rect(x, y, x + 9, y + 1), 'e8c898', .8) for x in range(-44, 44, 12) for y in range(-44, 0, 9)]
    s.fill(s.rect(22, -108, 32, -76), 'c86a4a'); s.fill(s.rect(19, -112, 35, -105, 2), W); [s.fill(s.el(x, y, r), 'fff8f0', flat=True) for x, y, r in ((29, -120, 5), (24, -127, 3.6))]
    s.fill(s.el(0, -52, 52, 36) & ~s.rect(-60, -52, 60, 0), 'e8485e', gloss=True); s.fill(s.rect(-54, -56, 54, -46, 4), W); s.fill(s.rect(-7, -94, 7, -86, 3), GOLD, gloss=True); drips(s, -50, 50, -46, 'ffd878', 8)
    window(s, 25, -22, 10, 10, 'ffd890'); s.fill(s.el(25, -16, 7, 4), '5a6078'); s.fill(s.el(23, -23, 2), W, flat=True, edge=False); s.fill(s.el(27, -27, 1.6), W, flat=True, edge=False)
    door(s, -16, 11, 26, 'a04a30'); sign(s, 0, -68, lambda a: (a.fill(a.rect(-5, -7, 5, 7, 1), 'fff4d8'), a.fill(a.rect(-7, -9, 7, -6, 1.4), 'f0b860'), a.fill(a.rect(-7, 6, 7, 9, 1.4), 'f0b860'), a.fill(a.heart(0, 0, 3), R, flat=True)))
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
PROP = {'b_cook': (kitchen, 116, 134), 'b_smith': (smith, 120, 108), 'b_sell': (shop, 112, 100), 'b_stash': (store, 100, 100), 'b_wear': (dress, 116, 110), 'b_codex': (book, 116, 96), 'b_gate': (castle, 156, 140), 'fountain': (fountain, 88, 80), 'lamp': (lamp, 20, 54), 'bench': (bench, 36, 22), 'table': (table, 40, 30), 'hedge': (hedge, 46, 24), 'post': (post, 34, 34)}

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
def boat(s): s.fill(s.el(0, -4, 17, 8) & ~s.rect(-30, -30, 30, -4), Y, gloss=True); s.fill(s.line(2, (0, -6), (0, -27)), CARA); s.fill(s.poly((2, -27), (13, -11), (2, -10)), W); s.fill(s.poly((-2, -23), (-10, -10), (-2, -10)), K)
def duck(s): s.fill(s.el(0, -5, 8, 5), 'fffaf0', gloss=True); s.fill(s.el(6, -11, 4.6), 'fffaf0', gloss=True); s.fill(s.poly((10, -12), (14, -10.6), (10, -9)), O, flat=True); s.dot(7, -12, INK, 1, 2)
def balloon(s):  # 컵케이크 열기구
    [s.fill(s.line(1, (x, -26), (x * .5, -10)), CARA, flat=True) for x in (-14, 14)]; s.fill(s.rect(-8, -11, 8, 0, 2), WAF, gloss=True); s.fill(s.poly((-22, -48), (22, -48), (13, -24), (-13, -24)), 'ff8ab0'); [s.tone(s.poly((x, -48), (x + 5, -48), (x * .6 + 3, -24), (x * .6, -24)), W, .9) for x in (-18, -6, 6)]
    s.fill(s.el(0, -52, 26, 11), 'fff4e8', gloss=True); s.fill(s.el(0, -63, 19, 9), 'fff4e8', gloss=True); s.fill(s.el(0, -72, 11, 7), 'fff4e8', gloss=True); s.fill(s.el(0, -80, 5), R, gloss=True); [s.dot(x, y, c, 3, 1) for x, y, c in ((-14, -54, B), (4, -57, K), (14, -50, G), (-6, -65, P), (8, -66, Y))]
PROP.update({'carousel': (carousel, 100, 108), 'horse': (horse, 26, 38), 'stall0': (stall(R, W, [R, Y, G, O, K]), 68, 62), 'stall1': (stall('58c0d8', W, [K, W, M, 'c89060', P]), 68, 62), 'arch': (arch, 96, 92), 'camp0': (camp(0), 32, 30), 'camp1': (camp(1), 32, 30), 'berry': (berry, 30, 20), 'fence': (fence, 38, 18), 'boat': (boat, 40, 32), 'duck': (duck, 32, 20), 'balloon': (balloon, 58, 90), 'flags': (lambda s: (setattr(s, 'up', 14), flag(s)), 104, 34)})

HX, HY = 26, 16
RIVER = [(-8.8, -4.6), (-8.8, -3.2), (-9.8, -.6), (-9, 2.4), (-10, 5.2), (-9.2, 8), (-7, 11), (-3.6, 12.8), (0, 13)]  # arena.gd의 RIVER와 같다
def curve(p, n=10):  # 점들을 잇는 부드러운 선
    q = [p[0]] + list(p) + [p[-1]]; o = []
    for i in range(1, len(q) - 2):
        a, b, c, d = map(np.array, q[i - 1:i + 3])
        for j in range(n): t = j / n; o.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return o + [tuple(p[-1])]
def ground():  # 마을 땅 한 장: 케이크 언덕, 말차 숲, 딸기 우유 장터, 초코 강
    w, h = HX * 32, HY * 32; s = S(w, h, 0, 0); s.a[..., 3] = 255; y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(4)
    P_ = lambda a, b: ((a + HX) * 16, (b + HY) * 16)
    way = lambda t, *p: s.line(t, *[P_(*q) for q in curve(p, 8)])
    wob = 26 * np.sin(y / 37) + 12 * np.sin(y / 15 + 1) + r.normal(0, 5, (h, w)); X = x + wob
    zone = np.where(X < P_(-9.4, 0)[0], 0, np.where(X > P_(6.6, 0)[0], 2, 1))
    f = np.sin(x / 31 + y / 47) + np.sin(x / 53 - y / 29 + 2) + np.sin((x + y) / 71)
    for z, (a, b, c, d) in enumerate((('b6cf7c', 'a4c06a', '8aa854', 'd6e6a4'), ('9be08a', '8ad67c', '7cc870', 'b4eca0'), ('ffd2dc', 'fcc2d0', 'f0a4ba', 'ffe8ec'))):
        m = zone == z; s.a[m, :3] = rgb(a); s.a[m & (f > 1.2), :3] = rgb(b); g = m & (r.random((h, w)) < .006)
        for k, dd in enumerate(((0, 0), (0, 1), (1, 0))): s.a[np.roll(g, dd, (1, 0)) & m, :3] = rgb([c, d, c][k])
    def pave(m, base, seam, hi, rim, bw=22, bh=14):
        s.a[binary_dilation(m, iterations=3) & ~m, :3] = rgb(rim); s.a[m, :3] = rgb(base); off = (y // bh % 2) * (bw // 2)
        s.a[m & (((x + off) % bw == 0) | (y % bh == 0)), :3] = rgb(seam); s.a[m & (((x + off) % bw == 1) & (y % bh > 0) | (y % bh == 1) & ((x + off) % bw > 0)), :3] = rgb(hi)
    # 말차 숲: 코코아 흙길
    m = way(30, (-7, 2.6), (-12, 2.8), (-15.6, 1.4), (-17.6, -1.4)) | way(28, (-13, 2.6), (-16.4, 5), (-20.4, 7.4)) | way(28, (-7.6, 7.6), (-12, 8.6), (-14.8, 13.4)) | s.el(*P_(-17.6, -.6), 50, 20) | s.el(*P_(-20.4, 7.6), 48, 18) | s.el(*P_(-14.6, 12.6), 78, 34)
    m &= x < P_(-7.4, 0)[0]
    s.a[binary_dilation(m, iterations=3) & ~m, :3] = rgb('8a5a38'); s.a[m, :3] = rgb('c08a58'); g = m & (r.random((h, w)) < .05); s.a[g, :3] = rgb('a87044'); g = m & (r.random((h, w)) < .03); s.a[g, :3] = rgb('dcae7c')
    # 장터: 하양과 민트 타일
    m = way(44, (4, 3.4), (9, 4), (14, 6.6), (22, 6.2)) | way(30, (8.6, 3.4), (8.6, .6)) | way(30, (16, 6), (17.2, .6)) | way(30, (16, 7), (18.6, 10), (19.4, 12.4)) | s.el(*P_(9.6, 8.6), 58, 30) | s.el(*P_(8.6, .8), 46, 18) | s.el(*P_(17.2, .6), 46, 18) | s.el(*P_(19.4, 12.4), 52, 20) | way(24, (7, 6), (9.6, 8.6))
    s.a[binary_dilation(m, iterations=3) & ~m, :3] = rgb('d07a94'); ch = ((x // 14 + y // 10) % 2) == 0; s.a[m, :3] = rgb('fffaf2'); s.a[m & ch, :3] = rgb('c8f0e4'); s.a[m & ((x % 14 == 0) | (y % 10 == 0)), :3] = rgb('e4d8d4')
    # 분수 광장과 계단으로 가는 웨하스 길
    m = s.el(*P_(0, 3), 112, 62) | way(56, (0, -4), (0, 0)) | way(34, (-4.6, .4), (-3, 1.6)) | way(26, (-6, 5), (-7.6, 7.6)) | way(28, (-5, 2.6), (-7.6, 2.6)) | way(26, (1, 6), (1.6, 9), (.6, 10.4)) | s.el(*P_(-4.6, .2), 40, 14)
    pave(m, 'f8dca4', 'ecc484', 'fff0c8', 'c08a50'); c = P_(0, 3.2)
    for a, k, z in ((86, 'ff9cbc', 4), (52, 'a8ecd8', 3)): s.a[s.ring(*c, a, z, a * .55), :3] = rgb(k)
    [s.fill(s.heart(c[0] + math.cos(i * math.pi / 4) * 68, c[1] + math.sin(i * math.pi / 4) * 38, 5), ['ff7aa0', 'ffd060'][i % 2], flat=True, edge=False) for i in range(8)]
    # 초코 강과 우유 연못
    rv = way(42, *RIVER) & (y > P_(0, -4.2)[1]); pond = s.el(*P_(1.4, 13.2), 84, 34); al = rv | pond
    s.a[binary_dilation(al, iterations=6) & ~al, :3] = rgb('ffe8b8'); s.a[binary_dilation(al, iterations=2) & ~al, :3] = rgb('5a2c22')
    s.a[rv, :3] = rgb('7a4230'); s.a[rv & np.roll(~rv, 4, 0), :3] = rgb('5e3024'); s.a[way(16, *RIVER) & rv, :3] = rgb('8c5038')
    d = np.hypot((x - P_(1.4, 0)[0]) / 84, (y - P_(0, 13.2)[1]) / 34); s.a[pond, :3] = rgb('fdf0e4'); s.a[pond & np.roll(~pond, 5, 0), :3] = rgb('e0c4b8'); g = pond & (np.abs(d - .66) < .025) & (np.sin(x / 9) > -.3); s.a[g, :3] = rgb('ffffff')
    mixz = pond & (x + 10 * np.sin(y / 5) < P_(-2.2, 0)[0]); s.a[mixz, :3] = rgb('b07a5c'); s.a[mixz & (x + 10 * np.sin(y / 5) < P_(-3, 0)[0]), :3] = rgb('8c5038')
    for bx, by, l in ((-9.1, 2.5, 34), (-9.5, 7.6, 34)):  # 웨하스 다리
        a, b = P_(bx, by); s.fill(s.rect(a - l, b - 17, a + l, b + 21, 3), CARA); s.fill(s.rect(a - l, b - 17, a + l, b + 15, 3), WAF, flat=True)
        for i in range(-l + 8, l, 9): s.tone(s.rect(a + i, b - 16, a + i + 1.4, b + 15), 'c08030', .8)
        for k in (-17, 12): s.fill(s.rect(a - l - 2, b + k, a + l + 2, b + k + 4, 1), 'fff0dc', gloss=True); [s.fill(s.el(a + q * l, b + k + 1, 4), R, gloss=True) for q in (-1, 1)]
    # 딸기밭
    a, b = P_(10.2, 13); s.fill(s.rect(a - 62, b - 26, a + 62, b + 26, 6), 'a86a48', flat=True); [s.fill(s.rect(a - 56, b + q, a + 56, b + q + 8, 3), '8a5034', gloss=False) for q in (-19, -3, 13)]
    # 케이크 언덕: 크림 위, 옆면은 빵과 딸기 크림 층, 가운데 웨하스 계단
    x0, y0 = P_(-14, -6.6); x1, y1 = P_(14.4, -4.1); X2 = x; edge = y0 + 5 * np.sin(x / 23) + 3 * np.sin(x / 9)
    top = (X2 > x0 + 5 * np.sin(y / 17)) & (X2 < x1 + 5 * np.sin(y / 13)) & (y < edge); face = (x > x0 + 2) & (x < x1 - 2) & (y >= edge) & (y < y1)
    s.a[(x > x0 + 2) & (x < x1 + 6) & (y >= y1) & (y < y1 + 7), :3] = s.a[(x > x0 + 2) & (x < x1 + 6) & (y >= y1) & (y < y1 + 7), :3] * .8
    for q0, q1, c in ((0, 9, 'f0c078'), (9, 15, 'ff9cb4'), (15, 24, 'e4ac64'), (24, 50, 'c88a4c')): s.a[face & (y - y0 + 4 >= q0) & (y - y0 + 4 < q1), :3] = rgb(c)
    g = face & (r.random((h, w)) < .05); s.a[g, :3] = rgb('b87840'); s.a[face & (y >= y1 - 2), :3] = rgb('7a4a30')
    s.a[top, :3] = rgb('fff6f0'); s.a[top & (f > .9), :3] = rgb('ffeaea'); s.a[top & np.roll(~top, 2, 1), :3] = rgb('d8b0b4'); s.a[top & np.roll(~top, -2, 1), :3] = rgb('d8b0b4'); g = top & (r.random((h, w)) < .004)
    for k in range(3): s.a[np.roll(g, k, 1) & top, :3] = rgb(['ffb0c8', 'a8e8d8', 'ffe090'][k])
    q = x0 + 6; k = 0
    while q < x1 - 6: e = 5 + (k * 7) % 5; s.fill(s.el(q, y0 + 4 + (k * 5) % 4, 7, e + 2) | s.rect(q - 6, y0 - 5, q + 6, y0 + 2), 'fff6f0', edge=False); q += 11; k += 1
    s.a[(x > x0) & (x < x1) & (y > y0 - 14) & (y < y0 - 1), :3] = rgb('fff6f0')
    m = way(50, (0, -7), (0, -9)) | way(28, (1, -7.6), (5, -7.8), (9.2, -7.8)) | s.el(*P_(9.2, -7.8), 44, 12) | s.el(*P_(0, -8.6), 84, 20) & top; m &= y < y0 + 2
    pave(m, 'ffd6e2', 'f4b4c8', 'ffeef4', 'e490ac', 18, 12)
    a, b = P_(-8.8, -9.4); s.fill(s.el(a, b, 34, 18), 'ffe0ec', gloss=True); s.fill(s.el(a, b - 1, 28, 13), '7a4230', flat=True); s.fill(s.rect(a - 14, b + 8, a + 14, y0 + 6), '7a4230', flat=True); s.fill(s.rect(a - 15, y0 - 2, a + 15, y1 + 4), '8c5038', flat=True)
    a, b = P_(0, -7)[0], y0 - 4
    for i in range(8): s.fill(s.rect(a - 38, b + i * 7, a + 38, b + i * 7 + 8, 1), ['f8dca4', 'f0c880'][i % 2], gloss=False); s.a[int(b + i * 7 + 6):int(b + i * 7 + 8), int(a - 37):int(a + 37), :3] = rgb('b87c48')
    for k in (-1, 1): s.fill(s.rect(a + k * 41 - 5, b - 6, a + k * 41 + 5, b + 57, 3), 'fff0dc', gloss=True); s.fill(s.el(a + k * 41, b + 55, 7, 6), 'ff8ab0', gloss=True); s.fill(s.el(a + k * 41, b - 8, 6), R, gloss=True)
    return s
