"""바닥, 소품, 탄, 메뉴 틀, 풍경"""
import math
from lib import *
from icons import coin as _coin, R, G, B, Y, P, W, C, O, M, K, WAF, GOLD, STEEL, CARA

# ---------------- 소품 (가운데 아래가 원점) ----------------
def lolly(s, c, c2, h=34):
    s.fill(s.line(3, (0, 0), (0, -h)), W); s.fill(s.el(0, -h - 8, 12), c, gloss=True)
    for i in range(26):
        a = i * .5; r = 1 + i * .38; s.tone(s.el(r * math.cos(a), -h - 8 + r * math.sin(a), 1.5), c2, .95)
def cotton(s, c): s.fill(s.line(5, (0, 0), (0, -20)), CARA); s.fill(s.el(-9, -24, 10, 8) | s.el(9, -24, 10, 8) | s.el(0, -34, 13, 11) | s.el(0, -22, 9, 7), c, gloss=True)
def gum(s, c): s.fill(s.el(0, -8, 12, 11) & ~s.rect(-20, 0, 20, 10), c, gloss=True); r = np.random.default_rng(3); [s.px(s.ox + r.integers(-9, 9), s.oy - r.integers(3, 16), 'ffffff', s.a[..., 3] > 0) for _ in range(9)]
def berry(s): s.fill(s.poly((-12, -14), (12, -14), (3, 0), (-3, 0)) | s.el(0, -14, 12, 6), 'f03050', gloss=True); [s.dot(x, y, 'ffe890', 1, 2) for x, y in ((-6, -12), (0, -8), (6, -12), (-2, -15), (3, -4))]; s.fill(s.star(0, -20, 9, 7, .45), G)
def icerock(s): s.fill(s.poly((-13, 0), (-10, -12), (-3, -18), (6, -15), (12, -6), (11, 0)), 'a0e4fa', gloss=True); s.fill(s.poly((-3, -18), (6, -15), (2, -8), (-6, -10)), 'e4faff', flat=True, edge=False)
def icetree(s): s.fill(s.line(4, (0, 0), (0, -8)), CARA); [s.fill(s.poly((-w, y), (w, y), (0, y - 15)), c) for w, y, c in ((14, -6, '70d8c0'), (11, -15, '90e8d0'), (8, -24, 'd8fff4'))]
def cane(s): m = s.fill(s.line(6, (0, 0), (0, -30), (4, -37), (11, -37), (14, -31)), W); [s.tone(s.line(2.6, (-10, y), (24, y - 14)) & m, R, .95) for y in range(-44, 14, 8)]
def chocorock(s): s.fill(s.poly((-13, 0), (-12, -10), (-5, -17), (7, -15), (13, -7), (12, 0)), '6a3a2c', gloss=True); s.fill(s.line(2, (-6, -14), (-2, -8), (-5, -2)), 'ff8a30', flat=True, edge=False)
def vent(s): s.fill(s.poly((-15, 0), (-7, -16), (7, -16), (15, 0)), '5a2e26'); s.fill(s.el(0, -16, 7, 3), 'ffb030', flat=True); s.fill(s.el(-2, -10, 2, 7) | s.el(4, -11, 1.8, 5), 'ff7020', flat=True)
def jar(s, c): s.fill(s.rect(-7, -14, 7, 0, 3), 'd0f0ff', gloss=True); s.fill(s.rect(-6, -9, 6, -1, 2), c, edge=False); s.fill(s.rect(-6, -18, 6, -13, 1.4), R)
def box(s): s.fill(s.rect(-9, -14, 9, 0, 1), 'e0a860'); s.fill(s.rect(-9, -8, 9, -5), 'f0c890', edge=False); s.fill(s.rect(-1.5, -14, 1.5, 0), K, edge=False)
def tuft(s, c): s.fill(s.poly((-5, 0), (-6, -6), (-2, -1)), c); s.fill(s.poly((-2, 0), (0, -9), (2, 0)), c); s.fill(s.poly((2, -1), (6, -6), (5, 0)), c)
def flower(s, c): s.fill(s.line(1.4, (0, 0), (0, -7)), G); [s.fill(s.el(3 * math.cos(a), -9 + 3 * math.sin(a), 2.2), c) for a in np.arange(5) * 1.257]; s.fill(s.el(0, -9, 1.6), Y, flat=True)
def door(s):  # 생강쿠키 집 모양 문
    s.fill(s.rect(-22, -34, 22, 0, 2), 'c87c40'); s.fill(s.poly((-28, -32), (0, -58), (28, -32), (24, -28), (0, -49), (-24, -28)), W, gloss=True)
    s.fill(s.el(0, -18, 14, 16) & ~s.rect(-30, 0, 30, 20) | s.rect(-14, -18, 14, 0), '4a2036', flat=True); s.fill(s.el(0, -14, 9, 12) & ~s.rect(-30, 0, 30, 20) | s.rect(-9, -14, 9, 0), 'ffd890', flat=True, edge=False)
    for x, y, c in ((-18, -26, R), (18, -26, G), (-18, -14, Y), (18, -14, B), (-18, -4, G), (18, -4, R)): s.fill(s.el(x, y, 2.6), c, gloss=True)
def shop(s):
    s.fill(s.rect(-26, -34, -23, 0), CARA); s.fill(s.rect(23, -34, 26, 0), CARA)
    s.fill(s.poly((-8, -10), (8, -10), (7, -22), (-7, -22)), '6cb8f0'); s.fill(s.el(0, -26, 8, 7.4), 'ffd8b4'); s.fill(s.el(-4, -35, 4.6) | s.el(4, -35, 4.6) | s.el(0, -37, 5), 'ffffff', gloss=True); s.fill(s.rect(-6.4, -34, 6.4, -30, 1), W); s.eyes(0, -25, 3, '^'); s.fill(s.poly((-5, -23), (0, -21), (5, -23), (3, -20), (-3, -20)), 'f0f0f0')
    s.fill(s.rect(-27, -14, 27, 0, 1.5), WAF); [s.tone(s.rect(x, -13, x + 1, -1), 'a8641c', .6) for x in range(-24, 27, 6)]; s.fill(s.rect(-29, -17, 29, -13, 1), W)
    for i in range(7): s.fill(s.rect(-28 + i * 8, -48, -20 + i * 8, -38) | s.el(-24 + i * 8, -38, 4, 3.4), [R, W][i % 2])
    s.fill(s.el(-17, -20, 4, 3.4), K, gloss=True); s.fill(s.el(17, -20, 4, 3.4), M, gloss=True)
def chest(s, op=False):
    s.fill(s.rect(-16, -14, 16, 0, 2), K); s.tone(s.rect(-16, -5, 16, -2), 'e04878', .8); s.fill(s.rect(-3, -14, 3, 0), GOLD)
    if op: s.fill(s.rect(-14, -17, 14, -12), '5a2040', flat=True); s.fill(s.rect(-16, -30, 16, -20, 3), R, gloss=True); s.fill(s.rect(-3, -30, 3, -20), GOLD); [s.fill(s.star(x, y, 3.4), Y, flat=True) for x, y in ((-7, -16), (1, -18), (8, -15))]
    else: s.fill(s.rect(-17, -23, 17, -13, 3), R, gloss=True); s.fill(s.rect(-3, -23, 3, -13), GOLD); s.fill(s.el(-6, -26, 5.4, 3.6), GOLD); s.fill(s.el(6, -26, 5.4, 3.6), GOLD); s.fill(s.el(0, -25, 2.8), GOLD)
def spring(s, dry=False):
    s.fill(s.el(0, -5, 24, 7), W); s.fill(s.el(0, -7, 20, 5), 'c8a8b0' if dry else 'ff90b8', flat=True); s.fill(s.rect(-3, -26, 3, -7), W); s.fill(s.el(0, -26, 12, 4), W); s.fill(s.el(0, -27, 9.6, 2.6), 'c8a8b0' if dry else 'ff90b8', flat=True)
    if not dry:
        for x in (-10, 10): s.fill(s.line(3, (x, -26), (x * 1.25, -8)), 'ffb0d0', flat=True)
    s.fill(s.heart(0, -33, 6), 'c8a8b0' if dry else R, gloss=True)
def altar(s): s.fill(s.el(-11, -2, 3) | s.el(11, -2, 3), '3a2860'); s.fill(s.el(0, -13, 17, 13), '6a48b8', gloss=True); s.fill(s.el(0, -23, 14, 4.4), '9cf060'); [s.fill(s.el(x, y, r), 'c8ff90') for x, y, r in ((-5, -28, 3), (5, -32, 2.4), (0, -38, 1.8))]; s.fill(s.heart(0, -11, 5), R)
def e_fairy(s): [s.fill(s.el(k * 9, -24, 7, 5, k * .5), 'd8f6ff', flat=True) for k in (-1, 1)]; s.fill(s.poly((-7, -8), (7, -8), (4, -20), (-4, -20)), 'ff90c8', gloss=True); s.fill(s.el(0, -26, 7.4), 'ffd8b4'); s.fill(s.el(0, -31, 7.6, 4.4), 'ffe070', gloss=True); s.eyes(0, -25, 3, 'o'); s.mouth(0, -22, 'D'); s.fill(s.line(1.4, (7, -13), (14, -22)), CARA); s.fill(s.star(15, -24, 4), Y, flat=True)
def e_oven(s): s.fill(s.rect(-20, -34, 20, 0, 3), 'e8586c', gloss=True); s.fill(s.rect(-22, -38, 22, -32, 2), W); s.fill(s.rect(-14, -22, 14, -4, 3), '4a2036', flat=True); s.fill(s.poly((-11, -5), (-7, -15), (-3, -9), (1, -19), (5, -9), (9, -15), (12, -5)), O, flat=True); s.fill(s.poly((-5, -5), (0, -12), (5, -5)), Y, flat=True); [s.fill(s.el(x, -28, 2), Y) for x in (-12, -4, 4, 12)]
def e_twins(s):
    for k, c in ((-1, K), (1, B)): x = k * 17; s.fill(s.rect(x - 12, -16, x + 12, 0, 2), c); s.fill(s.rect(x - 14, -22, x + 14, -14, 2), W); s.fill(s.rect(x - 2, -22, x + 2, 0), Y); s.fill(s.el(x - 5, -25, 5, 3.4), Y); s.fill(s.el(x + 5, -25, 5, 3.4), Y)
def e_trader(s): s.fill(s.poly((-13, 0), (13, 0), (7, -20), (-7, -20)), '6a48b8', gloss=True); s.fill(s.el(0, -24, 8, 7.4), 'f0c090'); s.fill(s.poly((-10, -27), (10, -27), (4, -40), (-2, -36)), '6a48b8'); s.fill(s.rect(-11, -29, 11, -26, 1), Y); s.eyes(0, -23, 3, 'o'); s.mouth(0, -20, 'u'); s.fill(s.rect(8, -14, 22, 0, 2), CARA); s.fill(s.el(15, -16, 4), G, gloss=True); s.fill(s.star(12, -7, 3), Y, flat=True)
def e_cake(s): s.fill(s.rect(-2, -12, 2, 0), W); s.fill(s.el(0, -13, 20, 6), 'fff0f4', gloss=True); s.fill(s.poly((-9, -15), (10, -15), (10, -25), (-9, -21)), 'f8d8a0'); s.fill(s.poly((-9, -18), (10, -20), (10, -18), (-9, -16)), R, flat=True); s.fill(s.poly((-10, -21), (10, -25), (10, -29), (2, -29)), W, gloss=True); s.fill(s.el(6, -31, 3), R, gloss=True)
PROP = {
    'ev_fairy': (e_fairy, 44, 44), 'ev_oven': (e_oven, 52, 46), 'ev_twins': (e_twins, 72, 36), 'ev_trader': (e_trader, 54, 48), 'ev_cake': (e_cake, 48, 42),
    'big0_0': (lambda s: lolly(s, K, W), 30, 60), 'big0_1': (lambda s: cotton(s, 'ffb0d8'), 44, 50), 'big0_2': (lambda s: lolly(s, Y, O, 26), 30, 52), 'rock0_0': (lambda s: gum(s, '7cd870'), 30, 26), 'rock0_1': (berry, 32, 36),
    'big1_0': (icetree, 34, 46), 'big1_1': (cane, 34, 46), 'big1_2': (lambda s: cotton(s, 'e0f4ff'), 44, 50), 'rock1_0': (icerock, 32, 24), 'rock1_1': (lambda s: gum(s, '80c8f8'), 30, 26),
    'big2_0': (vent, 36, 26), 'big2_1': (lambda s: cotton(s, '8a5038'), 44, 50), 'big2_2': (lambda s: lolly(s, O, '7c2a20', 28), 30, 52), 'rock2_0': (chocorock, 32, 24), 'rock2_1': (lambda s: gum(s, 'c86030'), 30, 26),
    'dec0_0': (lambda s: tuft(s, '58c070'), 16, 14), 'dec0_1': (lambda s: flower(s, 'ffffff'), 14, 18), 'dec0_2': (lambda s: flower(s, 'c8b0ff'), 14, 18), 'dec1_0': (lambda s: tuft(s, 'c8f0ff'), 16, 14), 'dec1_1': (lambda s: s.fill(s.star(0, -5, 5, 6, .4), 'ffffff', flat=True), 14, 14), 'dec1_2': (lambda s: flower(s, '90d8f8'), 14, 18),
    'dec2_0': (lambda s: tuft(s, 'b8804c'), 16, 14), 'dec2_1': (lambda s: s.fill(s.el(0, -3, 4, 2.6), 'a86844', gloss=True), 12, 10), 'dec2_2': (lambda s: flower(s, 'e8c070'), 14, 18),
    'jar0': (lambda s: jar(s, K), 20, 22), 'jar1': (lambda s: jar(s, B), 20, 22), 'jar2': (lambda s: jar(s, O), 20, 22), 'box': (box, 24, 20), 'door': (door, 62, 64), 'shop': (shop, 64, 54), 'chest': (chest, 40, 36), 'chestopen': (lambda s: chest(s, True), 40, 36),
    'spring': (spring, 54, 44), 'springdry': (lambda s: spring(s, True), 54, 44), 'altar': (altar, 42, 46)}

# ---------------- 탄과 반짝임 (가운데 원점) ----------------
def fx_(add):
    def mk(n, w, h, f, line=True): s = S(w, h, w / 2, h / 2); f(s); add(n, s.outline() if line else s)
    mk('soul', 14, 14, lambda s: (s.fill(s.el(0, 0, 5), W), s.dot(-2, 0, INK, 1, 2), s.dot(2, 0, INK, 1, 2)))
    for i, (c, d) in enumerate((('ff6a94', W), ('8ad4f8', W), ('7a4430', O), ('b8a0f0', Y))): mk(f'roll{i}', 44, 44, lambda s: (s.fill(s.el(0, 0, 18), c, gloss=True), [s.fill(s.line(4.4, (0, 0), (15 * math.cos(g), 15 * math.sin(g))), d, flat=True, edge=False) for g in (0, 2.09, 4.19)], s.fill(s.el(0, 0, 5), c)))
    mk('candy', 14, 12, lambda s: (s.fill(s.poly((-2, 0), (-6, -4), (-6, 4)), Y), s.fill(s.poly((2, 0), (6, -4), (6, 4)), Y), s.fill(s.el(0, 0, 3.4), P, gloss=True)))
    mk('star', 16, 16, lambda s: s.fill(s.star(0, 0, 7), Y, gloss=True)); mk('meteor', 26, 26, lambda s: (s.fill(s.poly((2, -2), (-9, -11), (-4, 2)), O, flat=True), s.fill(s.star(3, 3, 9), Y, gloss=True)))
    mk('shield', 34, 34, lambda s: (s.fill(s.ring(0, 0, 15, 2), 'ffb0d0', flat=True), s.tone(s.el(0, 0, 13), 'ffffff', .3)), False)
    mk('wave', 22, 50, lambda s: (s.fill(s.el(-6, 0, 15, 23) & ~s.el(-13, 0, 16, 23), 'fff0b0', flat=True), s.fill(s.el(-7, 0, 14, 20) & ~s.el(-12, 0, 15, 21), 'ffffff', flat=True, edge=False)), False)
    mk('hole', 40, 40, lambda s: (s.fill(s.el(0, 0, 18, 9, -.4), P), s.fill(s.el(0, 0, 13), K), s.fill(s.el(0, 0, 11), '2a1030', gloss=True)))
    mk('coin', 12, 12, lambda s: (s.fill(s.el(0, 0, 4.4), GOLD, gloss=True), s.dot(0, 0, 'c07010', 1, 4))); mk('mat', 12, 14, lambda s: s.fill(s.poly((0, -6), (4, -1), (2, 5), (-2, 5), (-4, -1)), M, gloss=True))
    for i, n in enumerate((9, 7, 5)): mk(f'puff{i}', 22, 22, lambda s: s.fill(s.el(0, 0, n), 'ffffff', flat=True), False)
    mk('spark', 9, 9, lambda s: s.fill(s.star(0, 0, 4.4, 4, .25), 'ffffff', flat=True), False); mk('dot', 4, 4, lambda s: s.fill(s.rect(-2, -2, 2, 2), 'ffffff', flat=True), False)
    mk('splat0', 30, 20, lambda s: s.fill(s.el(0, 0, 9, 5) | s.el(8, 3, 4, 2.6) | s.el(-9, -2, 3.6, 2.4) | s.el(3, -6, 3, 2), 'ffffff', flat=True), False); mk('splat1', 30, 20, lambda s: s.fill(s.el(-2, 1, 7, 4.4) | s.el(7, -3, 3.4, 2) | s.el(-10, 4, 2, 1.4) | s.el(11, 3, 1.6, 1.2), 'ffffff', flat=True), False)
    mk('shade', 24, 10, lambda s: s.fill(s.el(0, 0, 11, 4.4), 'ffffff', flat=True), False)
    m = S(16, 64, 8, 64); yy = np.linspace(0, 1, 64)[:, None]; xx = 1 - abs(np.linspace(-1, 1, 16))[None]
    m.a[...] = 255; m.a[..., 3] = np.round((yy ** 1.2 * np.clip(xx * 1.4, 0, 1)) * 5) / 5 * 255; add('beam', m)
    g = S(48, 48, 24, 24); d = np.hypot(g.x, g.y) / 24; g.a[...] = 255; g.a[..., 3] = np.round(np.clip(1 - d, 0, 1) ** 1.5 * 5) / 5 * 255; add('glow', g)

# ---------------- 바닥: 이어 붙는 96x96 ----------------
def floor(act):
    base, spots, dots = [('9be08a', '8ad67c', ['b4eca0', '7cc870', 'fff0f4']), ('d4f2fb', 'c4e8f6', ['ffffff', 'b0dcf0', 'e8fbff']), ('7a4634', '6c3c2e', ['8c5440', '5c3026', 'ff9a48']), ('dfe6ff', 'cfd8fc', ['f6f8ff', 'bccaf6', 'ffe88a']), ('3a3a82', '323276', ['4a4a9a', '2c2c66', 'ffe88a'])][act]
    n = 96; r = np.random.default_rng(act + 5); s = S(n, n, 0, 0); s.a[..., :3] = rgb(base); s.a[..., 3] = 255
    y, x = np.mgrid[0:n, 0:n]
    f = sum(np.sin(2 * np.pi * (a * x + b * y) / n + p) for a, b, p in ((1, 1, .4), (2, -1, 2), (-1, 2, 4), (3, 2, 1)))
    s.a[f > 1.45, :3] = mix(base, spots, .55)
    if act == 1: s.a[(x + y) % 48 == 0, :3] = mix(base, 'ffffff', .45)
    if act == 2:
        g = ((x % 32 == 0) | (y % 32 == 0)); s.a[g, :3] = mix(base, '2a1010', .3); e = ((x % 32 == 1) | (y % 32 == 1)) & ~g; s.a[e, :3] = mix(base, 'ffc890', .16)
    for i in range(46):
        X, Y_ = r.integers(n, size=2); c = dots[0 if i < 22 else 1 if i < 42 else 2]
        for dx, dy in ((0, 0), (1, 0)) + (((0, -1),) if i % 3 == 0 else ()): s.a[(Y_ + dy) % n, (X + dx) % n, :3] = rgb(c)
    return s

# ---------------- 메뉴 틀 (3배로 저장) ----------------
def frame(n, w, h, body, edge, line=INK, r=4, top=None, dots=None):
    s = S(w, h, 0, 0); s.a[s.rect(0, 0, w, h, r)] = [*rgb(line), 255]; s.a[s.rect(1, 1, w - 1, h - 1, r - 1)] = [*rgb(edge), 255]; s.a[s.rect(3, 3, w - 3, h - 3, max(1, r - 2))] = [*rgb(body), 255]
    if top: s.a[s.rect(3, 3, w - 3, 5, 1)] = [*rgb(top), 255]
    if dots:
        for x, y in ((4, 4), (w - 6, 4), (4, h - 6), (w - 6, h - 6)): s.a[y:y + 2, x:x + 2] = [*rgb(dots), 255]
    return s
def hexa(a, b, k): return '%02x%02x%02x' % tuple(int(round(x)) for x in mix(a, b, k)[:3])
def button(face, lip, hi, down=False):
    s = S(20, 20, 0, 0); y = 2 if down else 0; s.a[s.rect(0, y, 20, 20, 4)] = [*rgb(INK), 255]; s.a[s.rect(1, y + 1, 19, 19, 3)] = [*rgb(lip), 255]; s.a[s.rect(1, y + 1, 19, 16 + y / 2, 3)] = [*rgb(face), 255]; s.a[s.rect(3, y + 2, 17, y + 3.4)] = [*rgb(hi), 255]; return s
def skins():
    return {'panel': frame('', 32, 32, 'f8eeda', 'a87a4c', r=6, top='fffaf0', dots='e8b84c'), 'card': frame('', 24, 24, 'fcf4e4', 'c09a6c', r=5, top='ffffff'), 'note': frame('', 24, 24, 'ffffff', 'd8cfc8', r=2, top='ffffff'), 'dark': frame('', 24, 24, '2a2640', '8a7050', r=5), 'tip': frame('', 20, 20, '4a2440', 'ffb0c8', r=5),
            'slot': frame('', 20, 20, 'f4dcc8', 'd8a888', r=4), 'glasscard': frame('', 32, 32, 'fff8ee', 'ffffff', r=6),
            'btn': button('ffd8a0', 'd89048', 'fff0d0'), 'btn_h': button('ffe6b8', 'e8a050', 'ffffff'), 'btn_p': button('f0c080', 'd89048', 'ffe0b0', True), 'btn_x': button('d8c8c4', 'b0a09c', 'e8dcd8'),
            'red': button('d84c58', '8c2438', 'f09a94'), 'red_h': button('e8646c', 'a43044', 'f8b8b0'), 'red_p': button('b83c4a', '8c2438', 'd87078', True), 'sun': button('ffae3c', 'd0701c', 'ffe08a'), 'sun_h': button('ffc05c', 'dc8028', 'ffecb0'), 'sun_p': button('f09a2c', 'd0701c', 'ffc868', True), **{n + e: button(*c) for n, l in {  # 하는 일마다 다른 단추 빛깔
                'blue': ('5a9cf0', '2c60b8', 'b4d8ff'), 'grape': ('a078f0', '6444b8', 'd8c4ff'), 'gold': ('ffcc38', 'c88414', 'fff0a0'), 'mint': ('58c8a8', '2c8a74', 'b8f4e0'), 'gray': ('eee4e4', 'b4a0a8', 'ffffff'), 'sel': ('40365e', '261e3c', '7468a0')}.items()
                for e, c in (('', l), ('_h', tuple(hexa(x, 'ffffff', .18) for x in l)), ('_p', (hexa(l[0], l[1], .25), l[1], hexa(l[2], l[0], .4), True)))},
            'bar': frame('', 20, 12, '2a2238', 'e8d8b8', r=4)}

# ---------------- 풍경 480x270 ----------------
def scene(k, props):  # 0~2 막
    w, h = 480, 270; s = S(w, h, 0, 0); y, x = np.mgrid[0:h, 0:w]
    sky = [['4a62a0', '7c86b4', 'b49cac', 'e8b49c', 'f8d4a4'], ['2c3468', '46548c', '6c80b0', '94a8c8', 'b8ccdc'], ['24142c', '481c38', '803038', 'b85038', 'e08840'], ['ff9cb8', 'ffb4c4', 'ffcccc', 'ffe0cc', 'fff0d4']][k]
    b = y / 170 * 5; dith = ((x + y) % 2) * .35; i = np.clip((b + dith).astype(int), 0, 4); s.a[..., :3] = np.array([rgb(c) for c in sky])[i]; s.a[..., 3] = 255
    r = np.random.default_rng(k + 2)
    if k == 1: [s.px(r.integers(w), r.integers(130), 'ffffff') for _ in range(120)]
    sun = s.el(370, 60, 26); s.fill(sun, ['fff0a0', 'f4f8ff', 'ffd060', 'fff6d0'][k], edge=False)
    for _ in range(6):
        cx, cy = r.integers(20, 460), r.integers(20, 100); s.fill(s.el(cx, cy, 24, 8) | s.el(cx - 12, cy + 3, 16, 6) | s.el(cx + 10, cy - 5, 13, 8), ['ffffff', 'e8f0ff', '6a2440', 'fff4f4'][k], edge=False, deep=5)
    hills = [('b08898', '8ca884', '64905c'), ('7c8cb4', '94b0c4', 'b0c8d4'), ('5c2438', '6a3430', '7a4634'), ('f8c0b0', 'c8e4a0', 'a8e094')][k]
    if k < 3:  # 먼 산: 케이크 성, 빙수 봉우리, 화산
        if k == 0:
            for q, (ww, hh, cc) in enumerate(((46, 24, 'c89868'), (34, 22, 'c08894'), (22, 20, 'c89868'), (10, 18, 'b86c80'))): yy = 172 - sum((24, 22, 20, 18)[:q]); s.fill(s.rect(150 - ww, yy - hh, 150 + ww, yy, 3), cc); s.fill(s.rect(150 - ww - 2, yy - hh - 3, 150 + ww + 2, yy - hh + 4, 3), 'ffffff')
            s.fill(s.el(150, 82, 6), 'f03050', gloss=True)
        else:
            for px_, sz in ((150, 95), (250, 62), (60, 58)):
                s.fill(s.poly((px_ - sz, 176), (px_ - 10, 176 - sz), (px_ + 10, 176 - sz), (px_ + sz, 176)), ['', '8cc8f4', '4a2028'][k]); s.fill(s.poly((px_ - sz * .42, 176 - sz * .62), (px_ - 10, 176 - sz), (px_ + 10, 176 - sz), (px_ + sz * .42, 176 - sz * .62), (px_ + sz * .2, 176 - sz * .5), (px_, 176 - sz * .7), (px_ - sz * .2, 176 - sz * .5)), ['', 'ffffff', 'ff7a30'][k])
    for j, c in enumerate(hills):
        base = 140 + j * 34; t = base - 16 * np.sin(x / (46 + j * 20) + j * 2.1 + k) - 9 * np.sin(x / 21 + j); m = y > t
        s.fill(m, c, flat=True, edge=False); e = m & (y < t + 3); s.a[e, :3] = mix(c, 'ffffff', .4)
    def put(n, X, Y_, z=1):
        a, ox, oy = props[n]; a = np.repeat(np.repeat(a, z, 0), z, 1); H, W_ = a.shape[:2]
        for yy in range(H):
            for xx in range(W_):
                if a[yy, xx, 3] > 0 and 0 <= Y_ - oy * z + yy < h and 0 <= X - ox * z + xx < w: s.a[int(Y_ - oy * z + yy), int(X - ox * z + xx)] = a[yy, xx]
    act = k
    for i in range(17):
        X = int(r.integers(6, w - 6)); Y_ = 196 + i * 4; put(f'{["big", "rock", "dec", "dec"][i % 4]}{act}_{r.integers(3 if i % 4 != 1 else 2)}', X, Y_)
    put(f'big{act}_0', 430, 268, 2); put(f'rock{act}_0', 370, 268, 2)
    return s
