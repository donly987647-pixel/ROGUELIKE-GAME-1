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

HX, HY = 22, 12
def ground():  # 마을 땅 한 장
    w, h = HX * 32, HY * 32; s = S(w, h, 0, 0); s.a[..., :3] = rgb('9be08a'); s.a[..., 3] = 255; y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(4)
    f = np.sin(x / 31 + y / 47) + np.sin(x / 53 - y / 29 + 2) + np.sin((x + y) / 71); s.a[f > 1.3, :3] = mix('9be08a', '8ad67c', .7)
    for i in range(700):
        X, Y_ = r.integers(w - 2), r.integers(1, h); c = ['b4eca0', '7cc870', 'fff0f4'][0 if i < 330 else 1 if i < 660 else 2]
        for dx, dy in ((0, 0), (1, 0), (0, -1))[:2 + i % 2]: s.a[Y_ + dy, X + dx, :3] = rgb(c)
    P_ = lambda a, b: ((a + HX) * 16, (b + HY) * 16)
    m = s.el(*P_(0, 3), 150, 74)
    for a, b in ((-17.5, -2.4), (-9, -2.8), (9, -2.8), (17.5, -2.4)): m |= s.line(34, P_(a, b), P_(a * .72, 1.4), P_(a * .3, 2.4))
    m |= s.line(64, P_(0, -3.4), P_(0, 2)) | s.line(34, P_(-15.5, 9), P_(-8, 5.5)) | s.line(34, P_(13, 8), P_(6, 5.5))
    m |= s.el(*P_(14, 8), 56, 34) | s.el(*P_(-6.5, 10.4), 74, 26) | s.line(30, P_(-5.5, 10), P_(-3, 5.5))
    o = binary_dilation(m, iterations=3) & ~m; s.a[o, :3] = rgb('d09a5c'); s.a[binary_dilation(m, iterations=1) & ~m, :3] = rgb('b87c48')
    s.a[m, :3] = rgb('f8dca4'); t = m & (((x + (y // 14 % 2) * 11) % 22 == 0) | (y % 14 == 0)); s.a[t, :3] = rgb('ecc484'); t2 = m & (((x + (y // 14 % 2) * 11) % 22 == 1) | (y % 14 == 1)) & ~t; s.a[t2, :3] = rgb('fff0c8')
    ys, xs = np.nonzero(m)
    for i in range(260): j = r.integers(len(xs)); s.a[ys[j], xs[j], :3] = rgb(['c8884c', 'ff9cbc', 'fff8e0'][i % 3])
    c = P_(0, 3); q = s.ring(*c, 72, 5, 40) & m; s.a[q, :3] = rgb('ff9cbc')
    return s
