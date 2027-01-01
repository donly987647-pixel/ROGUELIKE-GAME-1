"""보스: 작은 병사들보다 서너 배 큰 몸집. 덩어리마다 거친 네 단계 그늘과 먹 선, 어둠 속에서 빛나는 눈"""
import copy, math, multiprocessing
from scipy.ndimage import distance_transform_edt as edt, uniform_filter, binary_dilation
from tiny import T, CROSS, np, rgb, INK, mix, dark
from horde import pal, tool
from polish import rim, calm
_n = np.random.default_rng(5); ROUGH = np.repeat(np.repeat(_n.random((90, 90)), 2, 0), 2, 1)
def tones(c):  # 어두울수록 남보라로, 밝을수록 노란빛으로 기우는 여섯 단계. 첫째는 그늘 끝에 되비치는 서늘한 빛
    c = rgb(c); return [mix(c, rgb('3c2a78'), .5), mix(c, rgb('1e1040'), .6), mix(c, rgb('34186a'), .32), c, mix(c, rgb('ffe6a0'), .34), mix(c, rgb('fffbe4'), .68)]
AS = {9: 0, 10: 1, 11: 2, 12: 4, 13: 6, 14: 7}
class B(T):
    def __init__(s, w, h, i):
        j = i; i = AS.get(i, i)  # 9부터는 사이 동작: 가까운 본 동작의 표정을 따른다
        super().__init__(w, h); s.i = i; s.d = [0, 1, 0, -2, 0, -2, 3, -1, 1, 1, 0, -1, -1, 1, 0][j]; s.r = [0, .12, .1, -.1, -.1, .1, -1, 1, .5, .05, .08, 0, 0, -.5, .72][j]; s.eye = {6: '!', 7: '!', 8: 'x'}.get(i, 'o')
        s.leg = [((0, 0), (0, 0)), ((0, 0), (0, 0)), ((-2, 0), (1, 3)), ((0, 0), (0, 1)), ((1, 3), (-2, 0)), ((0, 1), (0, 0)), ((-2, 0), (2, 0)), ((-3, 0), (4, 0)), ((0, 0), (1, 2)), ((0, 0), (0, 0)), ((0, 0), (0, 0)), ((-1, 0), (1, 2)), ((1, 2), (-1, 0)), ((-1, 0), (1, 0)), ((-2, 0), (3, 0))][j]; s.wide = i in (6, 7)
    def m(s, k, c, rough=.0, ink=True, lift=0, flat=False):  # 덩어리 하나
        if not k.any(): return
        on = s.a[..., 3] > 0
        if ink: s.a[binary_dilation(k, CROSS) & ~k & on] = [*rgb(INK), 255]
        t = np.array(tones(c))
        if flat: q = np.full(k.shape, 3 + lift)
        else:
            d = edt(np.pad(k, 3)); z = max(2., min(d.max(), 15)); d = np.minimum(d, z); g = np.sqrt(np.clip(1 - (1 - d / z) ** 2, 0, 1)) * z; g = uniform_filter(g, 3); gy, gx = np.gradient(g)
            l = ((.6 * gx + .8 * gy + .5) / np.sqrt(gx ** 2 + gy ** 2 + 1))[3:-3, 3:-3] + (ROUGH[:k.shape[0], :k.shape[1]] - .5) * min(rough, .8) * .55; q = np.clip(np.digitize(l, [-.16, .26, .8, 1.04]) + 1 + lift, 1, 5); q = calm(np.where(k, q, -1), 2, 6)
            deep = d[3:-3, 3:-3]; q[(q == 1) & (deep <= 1.5) & (d.max() > 5)] = 0  # 그늘진 가장자리의 되비침
        s.a[k, :3] = t[q[k]]; s.a[k, 3] = 255
    def paint(s, k, c): k = k & (s.a[..., 3] > 0); s.a[k, :3] = rgb(c)
    def tint(s, k, c, v=.5): k = k & (s.a[..., 3] > 0); s.a[k, :3] = s.a[k, :3] * (1 - v) + rgb(c) * v; return k
    def look(s, x, y, w, h, c='ffe27a', slant=0):  # 빛나는 눈 하나
        if s.i == 8: return s.bar(x, y + h // 2, x + w - 1, y + h // 2, INK)
        c = 'ff5240' if s.wide else c
        for k in range(w):
            o = round(slant * k); s.bar(x + k, y + o, x + k, y + h - 1, c)
        if h > 1 and w > 1: s.bar(x, y + max(0, round(slant * 0)), x, y + max(0, round(slant * 0)), 'ffffff')
    def eyes2(s, x, y, gap, w, h, c='ffe27a', slant=.5):
        s.look(x - gap - w + 1, y, w, h, c, slant); n = s.a.copy()
        for k in range(w):  # 오른쪽은 거울처럼
            o = round(slant * (w - 1 - k))
            if s.i == 8: s.bar(x + gap + k, y + h // 2, x + gap + k, y + h // 2, INK)
            else: s.bar(x + gap + k, y + o, x + gap + k, y + h - 1, 'ff5240' if s.wide else c)
        if s.i != 8 and h > 1: s.px(x + gap + w - 1 + s.ox, y + s.oy, 'ffffff')
    def maw(s, x, y, w, h, c='fff4dc', open=None, up=True):  # 이빨 난 입
        h = h + 2 if s.wide else h; s.m(s.rect(x - w, y, x + w, y + h, 1), '2a1020', flat=True)
        for k in range(-w + 1, w, 3): s.bar(x + k, y, x + k + 1, y, c); s.bar(x + k, y + 1, x + k, y + 1, c)
        for k in range(-w + 2, w, 3): s.bar(x + k, y + h - 1, x + k + 1, y + h - 1, c)
    def limb(s, x, y, a, n, t0, t1, c, rough=0): X, Y = x + math.cos(a) * n, y + math.sin(a) * n; k = s.line(t0, (x, y), ((x + X) / 2, (y + Y) / 2)) | s.line(t1, ((x + X) / 2, (y + Y) / 2), (X, Y)); s.m(k, c, rough); return X, Y
    def feet(s, gap, rx, ry, c, h=0, body=None):
        for g, (q, u) in zip((-gap, gap), s.leg):
            if h: s.m(s.rect(g + q - rx * .7, -h - 2, g + q + rx * .7, -u - 1, 2), body or c)
            s.m(s.el(g + q + 1, -ry - u, rx, ry) & (s.y < -u), c)
    def drips(s, x0, x1, y, c, n=4, seed=1):  # 흘러내리는 것
        r = np.random.default_rng(seed); k = np.zeros((s.h, s.w), bool)
        for x in np.linspace(x0, x1, n): k |= s.rect(x - 1.5, y - 3, x + 1.5, y + r.integers(1, 7), 1.4)
        return k
BIG = {}
def boss(w, h):
    def f(g): BIG[g.__name__] = (g, w, h); return g
    return f
@boss(120, 104)
def cake(s, d, r):
    c = s.poly((-20, -46 + d), (20, -46 + d), (27 - r * 3, -6), (18, -3), (8, -6), (-6, -3), (-18, -6), (-29 - r * 2, -4)); s.m(c, '9c2444', .3)
    s.feet(10, 7, 4, 'c88c40'); s.limb(-20, -33 + d, 2.3 - r * .5, 15, 10, 9, 'f4dcc0'); s.m(s.el(-31 + r * 3, -21 + d + r * 5, 6.5, 6), 'd8a038')
    b = s.el(0, -22 + d, 23, 19); s.m(b, 'f0c890', .2); [s.paint(b & s.rect(-26, y + d, 26, y + 3 + d), c) for y, c in ((-29, 'c83c5c'), (-18, 'b02c50'), (-8, '8c2044'))]; s.tint(b & s.el(8, -12 + d, 22, 18) & ~s.el(-6, -26 + d, 23, 20), '2a1040', .35)
    s.m(s.el(0, -38 + d, 22, 7) | s.drips(-17, 17, -34 + d, '', 6, 3), 'fff0e0', .15)
    s.m(s.el(0, -49 + d, 13, 12), '5a2c34'); s.m(s.rect(-14, -60 + d, 14, -52 + d, 3) | s.drips(-11, 11, -51 + d, '', 4, 8), 'ffe6ec'); s.eyes2(0, -50 + d, 3, 4, 4); s.m(s.poly((-11, -43 + d), (11, -43 + d), (7, -33 + d), (0, -28 + d), (-7, -33 + d)), 'fff0e0', .5)
    s.m(s.poly((-12, -61 + d), (-14, -72 + d), (-7, -66 + d), (0, -75 + d), (7, -66 + d), (14, -72 + d), (12, -61 + d)), 'ffc838'); [s.paint(s.rect(x - 1, -64 + d, x + 1, -62 + d), c) for x, c in ((-8, 'e83858'), (0, '58c8f0'), (8, 'e83858'))]
    a = -1.1 + r * .9; x, y = s.limb(20, -34 + d, .6 + r * .6, 13, 10, 9, 'f4dcc0'); [s.bar(x + math.cos(a) * k, y + math.sin(a) * k, x + math.cos(a) * (k + 1), y + math.sin(a) * (k + 1), 'd8a038', 2) for k in range(-12, 30)]
    for o in (-5, 0, 5): q = (x + math.cos(a) * 30 - math.sin(a) * o, y + math.sin(a) * 30 + math.cos(a) * o); s.m(s.line(2.4, q, (q[0] + math.cos(a) * 11, q[1] + math.sin(a) * 11)), 'e8ecf8')
    s.m(s.line(3, (x + math.cos(a) * 29 + math.sin(a) * 6, y + math.sin(a) * 29 - math.cos(a) * 6), (x + math.cos(a) * 29 - math.sin(a) * 6, y + math.sin(a) * 29 + math.cos(a) * 6)), 'd8dcec'); s.m(s.el(x, y, 6.5, 6), 'd8a038')
@boss(110, 104)
def sundae(s, d, r):
    for k in (-1, 1): s.m(s.poly((k * 8, -50 + d), (k * (30 + r * 4), -66 + d), (k * 25, -50 + d), (k * (32 + r * 3), -42 + d), (k * 20, -34 + d)), '8cd4f8')
    g = s.poly((-9, -44 + d), (9, -44 + d), (20, -24 + d), (28, -3), (20, -1), (12, -4), (4, 0), (-5, -4), (-14, 0), (-22, -3), (-28, -2), (-20, -24 + d)); s.m(g, 'dceeff', .55); s.paint(g & s.rect(-30, -8, 30, -5), '8c3048'); s.m(g & s.poly((-4, -40 + d), (4, -40 + d), (9, -9), (-9, -9)), '5c9ce0', .2); [s.paint(s.rect(x, y + d, x + 1, y + 1 + d), '7c2840') for x, y in ((-15, -18), (13, -20), (17, -13), (-19, -11), (11, -28), (-11, -28))]
    s.limb(-10, -40 + d, 2.5 - r * .6, 13, 5, 4, 'b8dcf8'); s.m(s.el(0, -40 + d, 10, 6), '5c9ce0'); s.m(s.el(0, -40 + d, 3, 3), 'e83858')
    s.m(s.rect(-13, -62 + d, 13, -38 + d, 6), '4c7cd0', .3); s.m(s.rect(-8, -60 + d, 8, -44 + d, 5), 'f0e8f8'); s.m(s.el(0, -62 + d, 11, 6), '4c7cd0'); s.eyes2(0, -54 + d, 2, 4, 4, '2848b0', .6); s.bar(-1, -47 + d, 1, -47 + d, 'c03858')
    s.m(s.poly((-12, -62 + d), (-16, -76 + d), (-8, -69 + d), (-5, -84 + d), (0, -71 + d), (5, -84 + d), (8, -69 + d), (16, -76 + d), (12, -62 + d)), 'a8e8ff'); s.m(s.el(0, -66 + d, 3, 3), 'e83858')
    a = -1.25 + r * 1.1; x, y = s.limb(10, -40 + d, .5 + r * .5, 13, 5, 4, 'b8dcf8'); P = lambda k, o=0: (x + math.cos(a) * k - math.sin(a) * o, y + math.sin(a) * k + math.cos(a) * o); s.m(s.line(2.4, P(-14), P(22)), 'd8b050'); s.m(s.poly(P(20), P(26, -6), P(40), P(26, 6)), '9ce4ff'); s.m(s.el(x, y, 3.5), 'e4f0ff')
@boss(128, 104)
def dragon(s, d, r):
    for k in (-1, 1):
        u = r * 10 - 4 * (s.i % 2); W = s.poly((k * 10, -40 + d), (k * 34, -74 + d + u), (k * 58, -62 + d + u), (k * 52, -46 + d + u), (k * 47, -50 + d + u), (k * 42, -32 + d + u), (k * 35, -40 + d + u), (k * 27, -22 + d), (k * 12, -24 + d)); s.m(W, 'b04c2c', .25); s.m(s.line(3.4, (k * 10, -40 + d), (k * 34, -74 + d + u), (k * 58, -62 + d + u)), '5a2c28'); s.paint(W & s.line(1.6, (k * 33, -70 + d + u), (k * 42, -34 + d + u)), '5a2c28'); s.paint(W & s.line(1.6, (k * 33, -70 + d + u), (k * 28, -24 + d)), '5a2c28')
    s.m(s.line(8, (-14, -12), (-30, -8), (-40, -14 - d)) | s.poly((-38, -10), (-52, -20 - d), (-40, -22 - d)), '6c3428', .2); s.feet(15, 9, 5, '5a2c28')
    s.m(s.el(0, -21 + d, 22, 19), '7c3c2c', .35); b = s.el(1, -17 + d, 13, 16); s.m(b, 'f0a848'); [s.paint(b & s.rect(-15, y + d, 15, y + d), 'b8642c') for y in range(-28, -2, 5)]
    for k in (-1, 1): x, y = s.limb(k * 18, -28 + d, math.pi / 2 - k * (.5 + r * .9), 14, 9, 8, '7c3c2c', .2); [s.m(s.poly((x + o - 1.5, y), (x + o + 1.5, y), (x + o + k * 1, y + 6)), 'fff0d0') for o in (-4, 0, 4)]
    h = d - 2 - (r < -.5) * 3 + (r > .9) * 4
    for k in (-1, 1): s.m(s.poly((k * 8, -58 + h), (k * 15, -78 + h), (k * 23, -82 + h), (k * 21, -72 + h), (k * 17, -54 + h)), 'f4d8a0')
    s.m(s.el(0, -52 + h, 18, 14) | s.rect(-11, -48 + h, 11, -33 + h, 4), '7c3c2c', .3); s.m(s.rect(-11, -46 + h, 11, -36 + h, 4), '9c5034'); s.paint(s.rect(-6, -44 + h, -4, -43 + h) | s.rect(4, -44 + h, 6, -43 + h), INK); s.maw(0, -39 + h, 10, 4); s.eyes2(0, -55 + h, 6, 6, 4, 'ffc040', .6)
    for x in (-6, 0, 6): s.m(s.poly((x - 3, -63 + h), (x, -71 + h - (x == 0) * 4), (x + 3, -63 + h)), 'ff8a3c')
    for p in (((-16, -26), (-12, -20), (-15, -14)), ((15, -28), (18, -22), (14, -16))): s.bar(*[v + (d if q else 0) for q, v in enumerate(p[0])], *[v + (d if q else 0) for q, v in enumerate(p[1])], 'ffb43c'); s.bar(p[1][0], p[1][1] + d, p[2][0], p[2][1] + d, 'ff8a3c')
@boss(116, 92)
def mole(s, d, r):
    s.m(s.el(0, -4, 36, 7) | s.el(-20, -8, 12, 6) | s.el(22, -7, 11, 6), 'a8683c', .7)
    s.m(s.el(0, -28 + d, 24, 25), '5c4450', .55); s.m(s.el(0, -18 + d, 15, 15), '9c7468', .4)
    s.m(s.poly((-9, -34 + d), (9, -34 + d), (7, -24 + d), (0, -20 + d), (-7, -24 + d)), 'e8a890'); s.m(s.el(0, -33 + d, 6, 4.5), 'e0506c'); s.maw(0, -25 + d, 6, 3); s.eyes2(0, -39 + d, 8, 5, 3, 'ffe27a', .5)
    s.m(s.el(0, -46 + d, 25, 12) & (s.y < -41 + d), 'e0a050', .2); s.m(s.rect(-27, -44 + d, 27, -40 + d, 2), 'c07c38'); [s.paint(s.rect(x, -43 + d, x + 1, -41 + d), '8a5028') for x in range(-24, 25, 5)]
    s.m(s.el(-12, -57 + d, 5), 'e83c58'); s.m(s.el(13, -56 + d, 5), 'e83c58'); s.m(s.el(0, -61 + d, 6), 'e83c58'); s.m(s.el(0, -50 + d, 5), 'fff0a0'); s.m(s.el(0, -50 + d, 3), 'ffffff', flat=True)
    for k in (-1, 1):
        x, y = s.limb(k * 20, -28 + d, math.pi / 2 - k * (1.0 + r * 1.3), 13, 11, 12, '5c4450', .4); s.m(s.el(x, y, 9, 8), 'e8a890'); a = math.pi / 2 - k * (.4 + r * 1.3)
        for o in (-.6, -.2, .2, .6): s.m(s.line(3, (x + math.cos(a + o) * 6, y + math.sin(a + o) * 6), (x + math.cos(a + o) * 14, y + math.sin(a + o) * 14)), 'fff4dc')
@boss(104, 112)
def gelato(s, d, r):
    c = s.poly((-10, -52 + d), (10, -52 + d), (22 + r * 6, -30 + d), (30 + r * 7, -6), (20, -10), (12, -4), (-12, -4), (-20, -10), (-30 - r * 5, -6), (-22 - r * 4, -30 + d)); s.m(c, '6c2c84', .2); s.m(c & s.poly((-7, -50 + d), (7, -50 + d), (17, -4), (-17, -4)), 'f0588c')
    s.feet(6, 5, 3, '241c3c', 22, '2c2448'); s.m(s.poly((-10, -50 + d), (10, -50 + d), (8, -22 + d), (-8, -22 + d)), '2c2850'); s.m(s.poly((-4, -50 + d), (4, -50 + d), (0, -32 + d)), 'fff8f0'); s.m(s.poly((-6, -49 + d), (0, -46 + d), (6, -49 + d), (6, -43 + d), (0, -46 + d), (-6, -43 + d)), 'e83c58'); [s.paint(s.rect(0, y + d, 1, y + 1 + d), 'ffd24a') for y in (-38, -32, -27)]
    s.m(s.el(0, -60 + d, 10, 10), 'fff0e0'); m = s.poly((-11, -65 + d), (11, -65 + d), (9, -56 + d), (2, -58 + d), (-2, -58 + d), (-9, -56 + d)); s.m(m, '2c1c4c'); s.eyes2(0, -62 + d, 3, 4, 4, '9cf0ff', .5); s.bar(-3, -53 + d, 3, -53 + d, 'b03058'); s.px(-4 + s.ox, -54 + d + s.oy, 'b03058'); s.px(4 + s.ox, -54 + d + s.oy, 'b03058')
    s.m(s.rect(-15, -71 + d, 15, -67 + d, 2), 'e0a050'); w = s.poly((-10, -71 + d), (10, -71 + d), (7 + r * 2, -93 + d), (-7 + r * 2, -93 + d)); s.m(w, 'e0a050'); [s.paint(w & s.line(1, (-14, y + d), (14, y + 9 + d)), 'a8682c') for y in range(-100, -66, 6)]; [s.paint(w & s.line(1, (14, y + d), (-14, y + 9 + d)), 'a8682c') for y in range(-100, -66, 6)]
    for x, y, q in ((-5, -96, 'ff9cc0'), (5, -96, '8ce8c8'), (0, -101, 'fff0c8')): s.m(s.el(x + r * 2, y + d, 7, 6), q)
    for k in (-1, 1): x, y = s.limb(k * 10, -46 + d, (math.pi / 2 - k * 1.15) - k * r * .8, 17, 5, 4, '2c2850'); s.m(s.el(x, y, 3.6), 'fff8f0'); s.m(s.el(x + k * 3, y - 9, 5.5, 5) | s.poly((x + k * 3 - 3, y - 5), (x + k * 3 + 3, y - 5), (x + k * 3, y + 1)), 'ff9cc0' if k < 0 else '8ce8c8')
@boss(112, 108)
def fondue(s, d, r):
    s.feet(18, 5, 5, '3c3450'); s.m(s.el(0, -21, 30, 20), '544c6c', .25); s.m(s.rect(-32, -38, 32, -32, 3), '6c6488'); [s.m(s.ring(k * 31, -24, 7, 3), '6c6488') for k in (-1, 1)]; s.m(s.el(0, -38, 28, 5) | s.drips(-22, 24, -32, '', 6, 4), 'ffc040'); [s.m(s.el(x, -40 - (s.i % 2) * (x % 3), q), 'ffe080') for x, q in ((-17, 3.5), (15, 4), (-8, 2.5))]
    for x, y in ((-10, -22), (9, -22)): s.m(s.poly((x - 5, y - 3), (x + 5, y), (x + 3, y + 4), (x - 4, y + 3)) if x < 0 else s.poly((x + 5, y - 3), (x - 5, y), (x - 3, y + 4), (x + 4, y + 3)), 'ff8a3c' if not s.wide else 'ffe27a')
    s.m(s.rect(-12, -14, 12, -10, 1), '2a1c34', flat=True); [s.bar(x, -14, x + 1, -13, 'ff8a3c') for x in range(-10, 11, 4)]
    s.m(s.poly((-12, -40 + d), (12, -40 + d), (8, -60 + d), (-8, -60 + d)), '7c2c5c', .2); s.m(s.rect(-14, -72 + d, 14, -52 + d, 6), 'e08c3c', .4); s.m(s.el(0, -63 + d, 9, 9), 'd8e0a0'); s.m(s.poly((-1, -62 + d), (2, -62 + d), (3, -58 + d), (-3, -58 + d)), 'b0c078'); s.eyes2(0, -65 + d, 3, 4, 3, 'ffe27a', .5); s.bar(-4, -56 + d, 4, -56 + d, INK); s.bar(2, -55 + d, 3, -55 + d, 'fff4dc')
    s.m(s.el(0, -71 + d, 24, 4.5), '5c2450'); s.m(s.poly((-13, -72 + d), (13, -72 + d), (8, -86 + d), (16 + r * 3, -100 + d), (0, -92 + d)), '7c2c68', .2); s.m(s.rect(-12, -76 + d, 12, -73 + d, 1), 'ffc040')
    for k in (-1, 1): x, y = s.limb(k * 9, -54 + d, math.pi / 2 - k * (1.3 + r * .4), 14, 6, 5, '7c2c5c'); s.m(s.el(x, y, 3.6), 'd8e0a0')
    a = -1.3 + r * 1.0; P = lambda k: (x + math.cos(a) * k, y + math.sin(a) * k); s.m(s.line(2.6, P(-12), P(24)), 'a8683c'); s.m(s.el(*P(28), 6.5, 6), 'ffc040'); s.m(s.el(x, y, 3.6), 'd8e0a0')
@boss(116, 112)
def moon(s, d, r):
    s.feet(9, 7, 4, '3c3468', 12, 'e8e4f4'); s.m(s.poly((-17, -36 + d), (17, -36 + d), (21, -10 + d), (-21, -10 + d)), '4a4494', .1); [s.paint(s.rect(x, -24 + d, x + 1, -12 + d), 'ffd24a') for x in (-13, -5, 3, 11)]; s.paint(s.rect(-22, -12 + d, 22, -11 + d), 'ffd24a')
    x, y = s.limb(-17, -38 + d, 2.2 - r * .5, 13, 9, 8, 'e8e4f4'); s.m(s.el(x, y, 5), 'e8e4f4')
    s.m(s.el(0, -35 + d, 18, 13), '3c3880'); s.m(s.el(0, -35 + d, 7), 'ffe27a'); s.m(s.el(2, -36 + d, 5.5), '3c3880', ink=False, flat=True); [s.m(s.poly((k * 12, -50 + d), (k * 28, -45 + d), (k * 26, -32 + d), (k * 15, -36 + d)), '5c54b0') or 0 for k in (-1, 1)]; [s.paint(s.line(1, (k * 14, -41 + d), (k * 27, -37 + d)), 'ffd24a') for k in (-1, 1)]
    for k in (-1, 1): s.m(s.poly((k * 4, -64 + d), (k * 5, -92 + d), (k * (12 + abs(r) * 4), -94 + d), (k * 13, -64 + d)), 'f4f0fc'); s.m(s.poly((k * 7, -68 + d), (k * 7, -87 + d), (k * (10 + abs(r) * 3), -89 + d), (k * 11, -68 + d)), 'ff9cb8', ink=False)
    s.m(s.el(0, -58 + d, 14, 12), 'f4f0fc', .2); s.m(s.poly((-15, -60 + d), (-13, -70 + d), (0, -74 + d), (13, -70 + d), (15, -60 + d), (0, -64 + d)), '4a4494'); s.m(s.poly((-9, -70 + d), (-12, -80 + d), (0, -74 + d), (12, -80 + d), (9, -70 + d), (0, -67 + d)), 'ffd24a'); s.eyes2(0, -59 + d, 4, 4, 4, 'e83c58', .6); s.m(s.el(0, -53 + d, 2, 1.5), 'ff8cac'); s.bar(-3, -50 + d, 3, -50 + d, INK); s.bar(4, -60 + d, 9, -52 + d, 'd88ca8')
    a = -1.25 + r * 1.15; x, y = s.limb(17, -38 + d, .7 + r * .5, 13, 9, 8, 'e8e4f4'); P = lambda k, o=0: (x + math.cos(a) * k - math.sin(a) * o, y + math.sin(a) * k + math.cos(a) * o); s.m(s.line(3.6, P(-12), P(30)), '8a5a3c'); s.m(s.poly(P(20, -14), P(36, -14), P(36, 14), P(20, 14)), 'e0b070', .2); [s.paint(s.line(1.4, P(20, o), P(36, o)), 'a86c3c') for o in (-9, 9)]; s.m(s.el(x, y, 5), 'e8e4f4')
@boss(128, 96)
def whale(s, d, r):
    d -= 7; f = -r * 6 + (s.i % 2) * 2; s.m(s.poly((-40, -34 + d), (-58, -52 + d + f), (-62, -38 + d + f), (-54, -34 + d + f), (-62, -26 + d + f), (-50, -20 + d + f), (-38, -26 + d)), 'c084d8', .2)
    s.m(s.el(-2, -32 + d, 44, 27) | s.poly((-20, -50 + d), (-46, -34 + d), (-20, -14 + d)), 'd898e0', .25); b = s.el(8, -18 + d, 36, 14) & s.el(-2, -32 + d, 44, 27); s.m(b, 'fff0fa'); [s.paint(b & s.line(1, (x, -28 + d), (x - 8, -2 + d)), 'c8a0d4') for x in range(-18, 42, 7)]
    for x, y, q in ((-22, -56, 9), (-10, -62, 11), (4, -58, 9)): s.m(s.el(x, y + d, q, q * .75), 'fff6ff', .1)
    s.m(s.poly((16, -58 + d), (30, -56 + d), (44, -42 + d), (46, -32 + d), (34, -36 + d), (20, -46 + d)), '8a94b8'); [s.m(s.el(x, y + d, 1.7), 'ffd24a') for x, y in ((24, -52), (33, -46), (41, -38))]; s.m(s.poly((32, -58 + d), (40, -74 + d), (42, -52 + d)), 'e8ecf8')
    s.look(25, -35 + d, 6, 4, 'ffe27a', .5); s.bar(20, -24 + d, 41, -26 + d, INK); s.bar(18, -25 + d, 19, -25 + d, INK)
    s.m(s.poly((-6, -18 + d), (10, -18 + d), (2 + r * 6, 2 + d), (-14 + r * 5, 4 + d)), 'b070cc', .2); s.m(s.poly((-26, -14 + d), (-16, -14 + d), (-24 + r * 4, 0 + d)), '9c5cc0')
    if s.i in (1, 3, 5, 7): s.m(s.line(3, (-10, -68 + d), (-10, -76 + d)) | s.el(-16, -78 + d, 4) | s.el(-4, -78 + d, 4), 'b8e8ff')
@boss(112, 116)
def night(s, d, r):
    c = s.poly((-14, -62 + d), (14, -62 + d), (26 + r * 4, -34 + d), (34 + r * 5, -4), (24, -9), (16, -1), (6, -7), (-5, 0), (-15, -7), (-25, -1), (-34 - r * 4, -7), (-26, -34 + d)); s.m(c, '28204c', .35)
    s.m(s.poly((-13, -58 + d), (13, -58 + d), (16, -12 + d), (8, -7), (0, -11), (-8, -7), (-16, -12 + d)), 'e0d8f0', .25); s.m(s.poly((-4, -58 + d), (4, -58 + d), (2, -12 + d), (-2, -12 + d)), '9c2c4c'); [s.paint(s.rect(x, y + d, x + 1, y + 1 + d), 'ffd24a') for x in (-9, 8) for y in (-48, -40, -32)]; s.paint(s.el(7, -22 + d, 3, 2) | s.el(-9, -18 + d, 2, 3) | s.rect(10, -28 + d, 11, -20 + d), 'a02040')
    s.m(s.poly((-15, -62 + d), (0, -52 + d), (15, -62 + d), (12, -54 + d), (0, -46 + d), (-12, -54 + d)), 'c83454')
    s.m(s.el(0, -68 + d, 12, 11), '1c1634'); s.eyes2(0, -70 + d, 3, 5, 4, 'ff5c6c' if s.i < 6 else 'ffe27a', .7); s.bar(-7, -63 + d, 7, -63 + d, 'ff5c6c'); [s.bar(x, -62 + d, x, -61 + d, 'ff5c6c') for x in range(-6, 7, 3)]
    s.m(s.rect(-12, -82 + d, 12, -74 + d, 1), 'f0ecff'); s.m(s.el(-10, -92 + d, 9, 9) | s.el(10, -92 + d, 9, 9) | s.el(0, -97 + d, 12, 11) | s.rect(-10, -92 + d, 10, -80 + d), 'f0ecff', .3); s.m(s.rect(-12, -80 + d, 12, -77 + d), '7c3cb0')
    for k in (-1, 1):
        x, y = s.limb(k * 14, -54 + d, math.pi / 2 - k * (1.0 + r * .8), 19, 7, 5, 'e0d8f0', .2); s.m(s.el(x, y, 4), '1c1634'); a = (-1.2 if k > 0 else -math.pi + 1.2) + k * r * 1.1; P = lambda t, o=0: (x + math.cos(a) * t - math.sin(a) * o * k, y + math.sin(a) * t + math.cos(a) * o * k); s.m(s.line(3, P(-5), P(5)), '6c3c34'); s.m(s.poly(P(5, -3), P(26, -3), P(26, 9), P(7, 8)), 'd8e4f8'); s.paint(s.line(1.4, P(8, 7), P(25, 8)), 'ffffff'); s.m(s.el(x, y, 4), '1c1634')
@boss(120, 96)
def pancake(s, d, r):
    for g, (q, u) in zip((-17, 17), s.leg): s.m(s.el(g + q, -9 - u, 13, 10) & (s.y < -u), 'f0bc78', .1)
    for k in (-1, 1): x, y = s.limb(k * 26, -38 + d, math.pi / 2 - k * (1.0 + r * .9), 14, 15, 13, 'f0bc78', .1); s.m(s.el(x, y, 7.5), 'f0bc78'); [s.bar(x + k * 3, y - 2 + o, x + k * 5, y - 2 + o, 'a8642c') for o in (0, 3)]
    b = s.el(0, -29 + d, 31, 23); s.m(b, 'f0bc78', .15); [s.paint(s.el(k * 13, -41 + d, 1.6), 'c8744c') for k in (-1, 1)]; s.paint(s.line(1, (-20, -35 + d), (-8, -33 + d)) | s.line(1, (20, -35 + d), (8, -33 + d)) | s.rect(0, -25 + d, 1, -23 + d), 'b87440')
    s.m(b & s.rect(-34, -17 + d, 34, -9 + d), 'b83450'); s.m(s.rect(-7, -18 + d, 7, -2 + d, 1), 'b83450'); s.m(s.rect(-4, -17 + d, 4, -10 + d, 1), 'ffd24a')
    s.m(s.el(0, -55 + d, 16, 11), 'f0bc78'); s.eyes2(0, -56 + d, 5, 5, 3, '301828', .6); s.paint(s.line(1.6, (-11, -61 + d), (-4, -58 + d)) | s.line(1.6, (11, -61 + d), (4, -58 + d)), '5a3020'); s.bar(-4, -49 + d, 4, -49 + d, '7c3028'); [s.paint(s.el(k * 11, -51 + d, 2.4, 1.6), 'f08c78') for k in (-1, 1)]
    for j, y in enumerate((-64, -69, -74)): s.m(s.rect(-18 + j, y - 3 + d, 18 - j, y + 2 + d, 2.4), 'd8903c'); s.paint(s.rect(-17 + j, y + 1 + d, 17 - j, y + 1 + d), 'fff0c0')
    s.m(s.el(0, -78 + d, 14, 3) | s.drips(-10, 11, -74 + d, '', 4, 6), '8c4420'); s.m(s.poly((-5, -84 + d), (3, -86 + d), (7, -82 + d), (6, -77 + d), (-4, -77 + d)), 'ffe680')
@boss(116, 104)
def queenbee(s, d, r):
    d -= 7; f = (s.i % 2) * 7
    for k in (-1, 1): s.m(s.poly((k * 7, -48 + d), (k * 34, -76 + d + f), (k * 50, -66 + d + f), (k * 44, -50 + d + f), (k * 14, -40 + d)), 'b8e0f8'); s.m(s.poly((k * 8, -42 + d), (k * 38, -42 + d + f), (k * 34, -28 + d + f), (k * 14, -32 + d)), '98c8ec')
    b = s.el(-3, -20 + d, 17, 20) | s.poly((-14, -10 + d), (8, -10 + d), (-8 + r * 8, 8 + d)); s.m(b, 'ffc038', .15); [s.paint(b & s.rect(-24, y + d, 24, y + 3 + d), '34203c') for y in (-30, -20, -10, -1)]
    s.m(s.el(0, -44 + d, 12, 10), 'fff0d0', .6); s.m(s.poly((-9, -42 + d), (9, -42 + d), (6, -32 + d), (-6, -32 + d)), '8a5cb8')
    s.m(s.el(0, -59 + d, 13, 12), 'ffc038'); s.m(s.rect(-15, -70 + d, 15, -52 + d, 6) & ~s.el(0, -56 + d, 11, 11), '34203c'); s.eyes2(0, -58 + d, 3, 5, 5, 'b83470', .5); s.bar(-2, -50 + d, 2, -50 + d, INK); [s.paint(s.el(k * 9, -52 + d, 2, 1.4), 'f08c50') for k in (-1, 1)]
    s.m(s.poly((-11, -69 + d), (-13, -81 + d), (-6, -75 + d), (0, -84 + d), (6, -75 + d), (13, -81 + d), (11, -69 + d)), 'ffe27a'); s.m(s.el(0, -73 + d, 2.6), 'e83c58')
    for k in (-1, 1): s.m(s.line(1.6, (k * 7, -70 + d), (k * 17, -80 + d)) | s.el(k * 18, -81 + d, 2.4), '34203c'); x, y = s.limb(k * 10, -42 + d, math.pi / 2 - k * (1.1 + r * .7), 14, 5, 4, '34203c')
    a = -1.0 + r * 1.0; P = lambda t, o=0: (x + math.cos(a) * t - math.sin(a) * o, y + math.sin(a) * t + math.cos(a) * o); s.m(s.line(2.4, P(-16), P(20)), 'c87c2c'); s.m(s.poly(P(18, -4), P(34), P(18, 4)), 'fff4dc')
@boss(112, 100)
def toast(s, d, r):
    for g, (q, u) in zip((-17, 17), s.leg): s.m(s.rect(g + q - 5, -12 - u, g + q + 5, -4 - u), '545c7c'); s.m(s.rect(g + q - 9, -6 - u, g + q + 10, -u - 1, 2), '8c94b0')
    u = 9 if s.i == 7 else 4 if s.i == 6 else 0; [s.m(s.el(x - 5, -66 + d - u, 6) | s.el(x + 5, -66 + d - u, 6) | s.rect(x - 9, -66 + d - u, x + 9, -46 + d), 'd8984c') or s.m(s.rect(x - 6, -66 + d - u, x + 6, -46 + d, 2), 'f8dca0', ink=False) for x in (-13, 13)]
    b = s.rect(-29, -54 + d, 29, -10 + d, 7); s.m(b, 'b8c0d8', .1); s.m(s.rect(-25, -56 + d, 25, -50 + d, 3), '3c4464'); s.paint(b & s.rect(-29, -16 + d, 29, -14 + d), '7c84a4'); [s.m(s.el(x, y + d, 1.8), '7c84a4') for x in (-25, 25) for y in (-46, -20)]
    s.m(s.rect(-21, -44 + d, 21, -24 + d, 4), '2c2444', flat=True); s.eyes2(0, -40 + d, 5, 8, 6, 'ff8a3c', .5); [s.bar(x, -28 + d, x + 1, -28 + d + (x % 4 == 0), 'ff8a3c') for x in range(-12, 13, 3)]
    s.m(s.el(-15, -19 + d, 3.4), 'e83c58'); s.m(s.el(-6, -19 + d, 3.4), '5cc878'); s.m(s.rect(2, -21 + d, 18, -17 + d, 1), '545c7c'); s.paint(s.rect(4, -20 + d, 4 + [3, 5, 7, 9, 7, 5, 13, 13, 2][s.i], -18 + d), 'ffc040')
    for k in (-1, 1): x, y = s.limb(k * 29, -36 + d, math.pi / 2 - k * (.8 + r * 1.1), 15, 7, 7, '545c7c'); s.m(s.el(x, y, 9, 8.5), '8c94b0'); s.m(s.el(x, y, 4.5), 'e83c58')
@boss(128, 104)
def rex(s, d, r):
    s.m(s.poly((-10, -36 + d), (-40, -34 + d + r * 4), (-60, -44 - d + r * 5), (-42, -20 + d), (-12, -12 + d)), 'd83c54', .25); [s.m(s.poly((x - 4, y + d), (x - 2, y - 8 + d), (x + 4, y + d)), '5cb04c') for x, y in ((-44, -38), (-32, -38), (-20, -44), (-10, -54))]
    for g, (q, u) in zip((-14, 10), s.leg): s.m(s.el(g + q, -18 - u + d * .5, 11, 13), 'c8344c', .2); s.m(s.rect(g + q - 5, -12 - u, g + q + 5, -4 - u), 'c8344c'); s.m(s.el(g + q + 4, -4 - u, 11, 4) & (s.y < -u), 'a82848'); [s.m(s.el(g + q + 7 + o, -2 - u, 2, 2), 'fff4dc') for o in (0, 5)]
    s.m(s.el(0, -36 + d, 19, 20, .3), 'e04458', .2); s.m(s.el(9, -31 + d, 10, 15, .25), 'ffd0a8'); [s.paint(s.rect(x, y + d, x, y + 1 + d), 'ffe27a') for x, y in ((-12, -42), (-6, -48), (-14, -32), (-7, -38), (-8, -26), (-2, -54), (-28, -30), (-36, -32), (-16, -20), (10, -76), (4, -70), (18, -78))]
    for o in (0, 6): x, y = s.limb(15 + o, -36 + d + o * .4, .9 + r * .6, 8, 5, 4, 'c8344c'); s.m(s.el(x + 1, y + 1, 1.8), 'fff4dc')
    j = 9 if s.wide else 3; s.m(s.poly((6, -60 + d), (32, -58 + d), (40, -56 + d + j), (34, -50 + d + j), (8, -48 + d)), 'c8344c'); [s.m(s.poly((x, -56 + d + j * .8), (x + 2, -62 + d + j * .8), (x + 4, -56 + d + j * .8)), 'fff4dc') for x in (18, 25, 32)]
    s.m(s.el(10, -68 + d, 17, 14) | s.poly((8, -78 + d), (36, -74 + d), (44, -66 + d), (42, -59 + d), (10, -58 + d)), 'e04458', .2); [s.m(s.poly((x, -60 + d), (x + 2, -54 + d), (x + 4, -60 + d)), 'fff4dc') for x in (17, 24, 31, 37)]; s.look(14, -72 + d, 7, 4, 'ffe27a', .5); s.paint(s.line(2, (12, -75 + d), (22, -71 + d)), INK); s.bar(37, -69 + d, 38, -68 + d, INK)
    s.m(s.poly((-8, -74 + d), (-14, -86 + d), (-2, -82 + d), (4, -94 + d), (10, -83 + d), (22, -88 + d), (18, -76 + d), (4, -78 + d)), '5cb04c')
@boss(116, 112)
def snowman(s, d, r):
    for k, (x, y, z) in enumerate(((-26, 0, .8), (27, 0, .8))):
        u = d if k else -d; u = max(-2, u); s.m(s.el(x, -11 * z * 1.1, 15 * z, 14 * z) & (s.y < 0), 'dce8fc', .15); s.m(s.el(x, -33 * z + u, 12 * z, 11 * z), 'f4f8ff', .15); s.m(s.rect(x - 11, -24 + u, x + 11, -20 + u, 2), ('3c8cd8', '48b070')[k]); [s.look(x + o, -31 + u, 2, 3, '302048') for o in (-4, 3)]; s.m(s.poly((x - 1, -28 + u), (x + 9 * (1 if k == 0 else -1), -26 + u), (x - 1, -25 + u)), 'f08a30'); s.m(s.rect(x - 9, -37 + u, x + 9, -34 + u, 1), ('3c8cd8', '48b070')[k]); s.m(s.el(x, -38 + u, 8, 6) & (s.y < -35 + u), ('3c8cd8', '48b070')[k]); s.m(s.el(x, -44 + u, 3), 'fff8f0')
    s.m(s.el(0, -18, 24, 19) & (s.y < 0), 'dce8fc', .2); s.m(s.el(0, -44 + d * .6, 19, 16), 'ecf4ff', .2); [s.m(s.el(0, y + d * .6, 2), '3c3458') for y in (-48, -41, -34)]
    for k in (-1, 1): a = math.pi / 2 - k * (1.9 + r * .8); x, y = k * 17, -46 + d; X, Y = x + math.cos(a) * 20, y + math.sin(a) * 20; s.m(s.line(3, (x, y), (X, Y)) | s.line(2.2, (X, Y), (X + math.cos(a - .6) * 7, Y + math.sin(a - .6) * 7)) | s.line(2.2, (X, Y), (X + math.cos(a + .6) * 7, Y + math.sin(a + .6) * 7)), '6c4438')
    s.m(s.el(0, -68 + d, 15, 14), 'f4f8ff', .15); s.m(s.rect(-15, -58 + d, 15, -53 + d, 2), 'd83c50'); s.m(s.rect(7, -56 + d, 12, -42 + d, 1), 'd83c50'); s.eyes2(0, -72 + d, 4, 4, 5, '302048', .6); s.m(s.poly((-2, -67 + d), (17, -64 + d), (-2, -62 + d)), 'f08a30'); [s.bar(x, y + d, x, y + d, '302048') for x, y in ((-7, -60), (-4, -59), (0, -59), (4, -59), (7, -60))]
    s.m(s.rect(-18, -82 + d, 18, -78 + d, 2), '3c2c58'); s.m(s.rect(-12, -98 + d, 12, -81 + d, 2), '4c3870'); s.paint(s.rect(-11, -86 + d, 11, -83 + d), 'd83c50')
@boss(108, 92)
def penguin(s, d, r):
    s.feet(9, 9, 4, 'f09a30'); s.m(s.el(0, -29 + d, 21, 26), '34447c', .15); s.m(s.el(2, -25 + d, 14, 20), 'f0f4ff')
    s.m(s.poly((-21, -44 + d), (-9, -48 + d), (-5, -16 + d), (-20, -8 + d)), '28346c'); s.m(s.poly((21, -44 + d), (12, -48 + d), (9, -16 + d), (20, -8 + d)), '28346c'); [s.paint(s.rect(x, y + d, x + 1, y + 1 + d), 'ffd24a') for x in (-9, 11) for y in (-38, -31, -24)]; [s.m(s.rect(k * 18 - 6, -49 + d, k * 18 + 6, -45 + d, 1), 'ffd24a') for k in (-1, 1)]; s.paint(s.line(2.4, (-12, -46 + d), (12, -18 + d)), 'd83c50')
    s.m(s.el(1, -56 + d, 17, 14), '34447c', .1); s.m(s.el(-4, -54 + d, 8, 8) | s.el(9, -54 + d, 8, 8), 'f0f4ff'); s.eyes2(3, -57 + d, 3, 4, 5, '28204c', .6); s.m(s.poly((0, -53 + d), (20, -50 + d), (1, -45 + d)), 'f09a30'); s.bar(2, -49 + d, 15, -50 + d, 'a8582c')
    s.m(s.poly((-18, -65 + d), (20, -65 + d), (16, -69 + d), (-15, -69 + d)), '28346c'); s.m(s.poly((-22, -68 + d), (0, -84 + d), (23, -68 + d), (0, -72 + d)), '28346c'); s.paint(s.line(1.5, (-20, -69 + d), (0, -73 + d), (21, -69 + d)), 'ffd24a'); s.m(s.el(0, -76 + d, 3.4), 'f0f4ff')
    x, y = s.limb(-20, -42 + d, 2.0 - r * .7, 17, 7, 6, '34447c'); a = -.9 + r * .9; x, y = s.limb(20, -42 + d, .9 + r * .2, 13, 7, 6, '34447c'); P = lambda t, o=0: (x + math.cos(a) * t - math.sin(a) * o, y + math.sin(a) * t + math.cos(a) * o); s.m(s.line(2.4, P(3, -5), P(3, 5)), 'ffd24a'); s.m(s.poly(P(4, -2), P(30, -3), P(36, 2), P(28, 2), P(4, 2)), 'e0ecff')
@boss(124, 104)
def yeti(s, d, r):
    for g, (q, u) in zip((-13, 13), s.leg): s.m(s.rect(g + q - 9, -18 - u, g + q + 9, -u - 1, 4), 'c0d8f0', .7); [s.m(s.el(g + q - 5 + o * 5, -2 - u, 2.4, 2), '5c7cb0') for o in range(3)]
    b = s.el(0, -36 + d, 30, 27) | s.el(-18, -52 + d, 14, 11) | s.el(18, -52 + d, 14, 11); s.m(b, 'e4f0ff', .95); s.m(s.el(0, -29 + d, 15, 16), 'b8d0f0', .8)
    for k in (-1, 1): x, y = s.limb(k * 28, -50 + d, math.pi / 2 - k * (.35 + r * 1.5), 27, 15, 17, 'e4f0ff', .9); s.m(s.el(x, y, 9, 8.5), '7c9cd0'); [s.m(s.el(x - 5 + o * 5, y + 7, 2.6, 2.6), '5c7cb0') for o in range(3)]
    s.m(s.rect(-15, -71 + d, 15, -44 + d, 8), 'e4f0ff', .9); s.m(s.rect(-12, -64 + d, 12, -47 + d, 5), '5c84c0'); s.eyes2(0, -61 + d, 3, 5, 4, 'ffe27a', .7); s.maw(0, -54 + d, 8, 4)
    for k in (-1, 1): s.m(s.poly((k * 10, -68 + d), (k * 26, -74 + d), (k * 28, -87 + d), (k * 18, -82 + d), (k * 8, -76 + d)), 'a8d8f8')
    s.m(s.el(0, -72 + d, 12, 5) | s.drips(-8, 8, -68 + d, '', 4, 9), 'e83c6c'); s.m(s.el(3, -78 + d, 4), 'd02c44')
@boss(116, 108)
def harp(s, d, r):
    d -= 7; f = (s.i % 2) * 6
    for k in (-1, 1): s.m(s.poly((k * 6, -46 + d), (k * 26, -84 + d + f), (k * 46, -82 + d + f), (k * 40, -56 + d + f), (k * 12, -38 + d)), '8cdcf8'); s.m(s.poly((k * 6, -40 + d), (k * 36, -44 + d + f), (k * 40, -22 + d + f), (k * 12, -28 + d)), 'c0a8f8')
    s.m(s.poly((-8, -46 + d), (8, -46 + d), (14, -24 + d), (8 - r * 4, 2 + d), (0, -6 + d), (-10 - r * 4, 3 + d), (-15, -24 + d)), 'a8b8f8', .2); s.m(s.el(0, -44 + d, 9, 7), '5c6cd0'); s.m(s.rect(-15, -70 + d, 15, -36 + d, 7) & ~s.el(0, -52 + d, 8, 14), 'f0f4ff', .2); s.m(s.el(0, -58 + d, 9, 9), 'ffe8e0'); s.m(s.poly((-10, -58 + d), (-9, -69 + d), (9, -69 + d), (10, -58 + d), (0, -64 + d)), 'f0f4ff'); s.eyes2(0, -59 + d, 3, 3, 5, '4450b0', .4); s.bar(-1, -52 + d, 1, -52 + d, 'c04870'); s.m(s.poly((-9, -68 + d), (-6, -80 + d), (0, -71 + d), (6, -80 + d), (9, -68 + d)), '8cecff')
    x0, y0 = 15, -12 + d; s.m(s.line(4, (x0, y0), (x0 + 20, y0 - 8), (x0 + 24, y0 - 38)) | s.line(4, (x0, y0), (x0 + 2, y0 - 34), (x0 + 12, y0 - 42), (x0 + 24, y0 - 38)), 'ffd870'); [s.bar(x0 + 4 + o * 4, y0 - 3 - o * 1.6, x0 + 4 + o * 4, y0 - 35 - o * .6, 'e8ffff' if (o + s.i) % 2 else '8cdcf8') for o in range(5)]
    x, y = s.limb(9, -42 + d, .4 + r * .6, 14, 4, 4, 'ffe8e0'); x, y = s.limb(-9, -42 + d, 2.3 - r * .9, 14, 4, 4, 'ffe8e0')
@boss(124, 104)
def golem(s, d, r):
    for g, (q, u) in zip((-15, 15), s.leg): s.m(s.rect(g + q - 10, -19 - u, g + q + 10, -u - 1, 2), '5c3430', .5)
    s.m(s.rect(-15, -28 + d, 15, -14 + d, 2), '4c2a2c', .5); b = s.poly((-28, -60 + d), (28, -60 + d), (30, -40 + d), (20, -24 + d), (-20, -24 + d), (-30, -40 + d)); s.m(b, '7c4838', .6); s.m(s.rect(-26, -65 + d, 26, -57 + d, 3) | s.drips(-20, 20, -56 + d, '', 5, 12), 'fff0e0', .2)
    for p in ((-20, -44, -12, -38), (-12, -38, -15, -30), (18, -48, 12, -41), (12, -41, 17, -33)): s.bar(p[0], p[1] + d, p[2], p[3] + d, 'ff8a3c', 2)
    s.m(s.el(0, -42 + d, 7), '2c1828', flat=True); s.m(s.el(0, -42 + d, 5), 'ff8a3c' if not s.wide else 'ffe27a')
    for k in (-1, 1): x, y = s.limb(k * 30, -52 + d, math.pi / 2 - k * (.25 + r * 1.3), 15, 13, 12, '5c3430', .5); a = math.pi / 2 - k * (.05 + r * 1.3); x, y = x + math.cos(a) * 8, y + math.sin(a) * 8; s.m(s.poly((x - 12, y - 7), (x - 5, y - 11), (x + 9, y - 10), (x + 12, y + 2), (x + 8, y + 10), (x - 9, y + 10), (x - 13, y + 2)), '7c4838', .7); s.bar(x - 6, y - 3, x - 1, y + 3, 'ff8a3c'); s.m(s.el(k * 30, -58 + d, 9, 8), '8c9cac', .6)
    s.m(s.rect(-13, -80 + d, 13, -60 + d, 3), '7c4838', .5); s.m(s.rect(-10, -75 + d, 10, -68 + d, 1), '2c1828', flat=True); s.eyes2(0, -74 + d, 2, 5, 4, 'ffb43c', .5); [s.bar(x, -64 + d, x + 1, -64 + d, INK) for x in range(-8, 8, 4)]; s.m(s.rect(-14, -84 + d, 14, -79 + d, 2), 'e8a0a8'); [s.m(s.el(x, -85 + d, 3.4), c) for x, c in ((-8, '5cb04c'), (1, 'e83c58'), (9, '5cb04c'))]
@boss(108, 108)
def pepper(s, d, r):
    for k in (-1, 1): u = -r * 7 + (s.i % 2) * 3; s.m(s.poly((k * 10, -46 + d), (k * 32, -66 + d + u), (k * 46, -56 + d + u), (k * 38, -50 + d + u), (k * 36, -36 + d + u), (k * 26, -40 + d + u), (k * 14, -30 + d)), '7c1c3c', .2)
    s.feet(8, 7, 4, '4c1830', 15, 'a82438'); s.m(s.line(3.6, (-8, -18 + d), (-22, -12), (-32, -22 - d)) | s.poly((-32, -32 - d), (-38, -20 - d), (-26, -20 - d)), 'a82438')
    s.m(s.poly((-17, -48 + d), (17, -48 + d), (19, -34 + d), (11, -12 + d), (0, -7 + d), (-11, -12 + d), (-19, -34 + d)), 'd8343c', .15); s.m(s.poly((-9, -40 + d), (9, -40 + d), (5, -20 + d), (-5, -20 + d)), 'f0843c'); [s.bar(-5, y + d, 5, y + d, 'b04028') for y in (-34, -28)]; s.m(s.rect(-15, -18 + d, 15, -13 + d, 1), '4c1830'); s.m(s.el(0, -16 + d, 4, 3.6), 'ffd24a')
    s.m(s.el(0, -60 + d, 17, 15) | s.poly((-15, -56 + d), (15, -56 + d), (0, -41 + d)), 'e03c3c', .15); s.eyes2(0, -62 + d, 3, 7, 5, 'ffe27a', .7); s.maw(0, -53 + d, 9, 4)
    for k in (-1, 1): s.m(s.poly((k * 9, -70 + d), (k * 22, -76 + d), (k * 24, -92 + d), (k * 31, -78 + d), (k * 25, -66 + d), (k * 15, -62 + d)), 'fff0d0')
    s.m(s.poly((-12, -71 + d), (-6, -77 + d), (-3, -74 + d), (0, -86 + d), (6, -88 + d), (4, -75 + d), (12, -71 + d), (6, -69 + d), (0, -71 + d), (-6, -69 + d)), '4c9c48')
    x, y = s.limb(-17, -44 + d, 2.3 - r * .8, 15, 8, 7, 'd8343c'); s.m(s.el(x, y, 5), '4c1830'); a = -1.2 + r * 1.0; x, y = s.limb(17, -44 + d, .7 + r * .6, 14, 8, 7, 'd8343c'); P = lambda t, o=0: (x + math.cos(a) * t - math.sin(a) * o, y + math.sin(a) * t + math.cos(a) * o); s.m(s.line(3, P(-16), P(22)), '5c3430'); s.m(s.line(3, P(22, -7), P(22, 7)), 'ffb43c'); [s.m(s.poly(P(22, o - 1.6), P(34 + (o == 0) * 4, o), P(22, o + 1.6)), 'ffe27a') for o in (-6, 0, 6)]; s.m(s.el(x, y, 5), '4c1830')
@boss(128, 108)
def train(s, d, r):
    d = d // 2; s.m(s.rect(-46, -14, 40, -5), '3c2838'); [s.m(s.el(x, -8, 8), 'a8483c') or s.m(s.el(x, -8, 4.4), 'ffd24a') or s.bar(x, -8, x + math.cos(s.i * 1.1) * 6, -8 + math.sin(s.i * 1.1) * 6, '5c2c34') for x in (-36, -16, 4)]; s.m(s.el(26, -6, 6), 'a8483c')
    s.m(s.rect(-52, -66 + d, -16, -14 + d, 2), '8c3440', .2); s.m(s.rect(-56, -72 + d, -12, -64 + d, 3), '5c2838'); s.m(s.rect(-45, -56 + d, -23, -38 + d, 2), 'ffe27a'); s.paint(s.rect(-35, -56 + d, -33, -38 + d), '5c2838'); s.paint(s.rect(-50, -28 + d, -18, -26 + d), 'ffd24a')
    s.m(s.rect(-16, -52 + d, 28, -14 + d, 8), '6c3c34', .25); [s.m(s.rect(x, -53 + d, x + 3, -14 + d, 1), 'ffd24a') for x in (-10, 8)]
    s.m(s.poly((8, -52 + d), (20, -52 + d), (24, -74 + d), (4, -74 + d)), '4c2c34'); s.m(s.rect(2, -78 + d, 26, -73 + d, 2), 'ffd24a'); s.m(s.el(-6, -54 + d, 6, 5), 'ffd24a')
    for x, y, q in ((12, -84, 6), (4, -92, 8), (-8, -96 - s.i % 2 * 2, 6)): s.m(s.el(x, y + d, q, q * .8), 'f8e8e0', .3)
    s.m(s.el(30, -33 + d, 19, 20), '8c4c3c', .15); s.m(s.ring(30, -33 + d, 19, 3.4, 20), 'ffd24a'); s.eyes2(30, -42 + d, 3, 7, 6, 'fff4c0', .6); s.maw(30, -30 + d, 11, 6)
    s.m(s.poly((18, -14), (46, -14), (58, -1), (14, -1)), 'b83c44'); [s.paint(s.line(1.4, (x, -13), (x * 1.5 - 14, -2)), '5c2838') for x in (26, 33, 40)]; s.m(s.el(30, -56 + d, 5.5), 'fff4c0')
@boss(124, 104)
def kraken(s, d, r):
    for k in (-1, 1):
        for j, (x0, x1, y1) in enumerate(((10, 24, -4), (16, 40, -6), (20, 50, -30))):
            w = math.sin(s.i * 1.3 + j * 2 + k) * 3; lift = r * (-22 if j == 2 else -6) if r < 0 else r * 10 * (j == 2); p = [(k * x0, -22 + d), (k * (x0 + x1) / 2, -8 + w), (k * (x1 + w), y1 + lift * .5), (k * (x1 + 3 + w), y1 - 9 + lift)]
            s.m(s.line(11, *p[:2]) | s.line(9, *p[1:3]) | s.line(6, *p[2:]), '6c3450', .2); [s.m(s.el(q[0], q[1] + 2, 1.9), 'f0a8a0') for q in ((p[1][0] + k * 3, p[1][1]), ((p[1][0] + p[2][0]) / 2, (p[1][1] + p[2][1]) / 2), p[2])]
    s.m(s.el(0, -52 + d, 25, 30) | s.el(0, -26 + d, 21, 14), '7c3c58', .3); [s.paint(s.el(x, y + d, q, q * .8), '5c2848') for x, y, q in ((-13, -66, 4), (-4, -74, 3), (12, -68, 3.4), (16, -56, 2.4), (-18, -54, 2.6))]
    s.m(s.el(0, -80 + d, 21, 7) & (s.y < -74 + d) | s.rect(-20, -79 + d, 20, -73 + d, 2), '34243c'); s.m(s.poly((-26, -74 + d), (0, -80 + d), (26, -74 + d), (20, -70 + d), (-20, -70 + d)), '4c3450'); s.m(s.poly((-24, -76 + d), (-14, -92 + d), (0, -86 + d), (14, -92 + d), (24, -76 + d), (0, -80 + d)), '4c3450'); s.m(s.el(0, -84 + d, 3.6), 'fff4dc'); s.paint(s.rect(-2, -85 + d, -1, -84 + d) | s.rect(1, -85 + d, 2, -84 + d), INK)
    for k in (-1, 1): s.m(s.el(k * 11, -44 + d, 8, 7), 'ffe27a' if k > 0 else '34243c'); k > 0 and s.m(s.el(11, -43 + d, 3.4, 5), '2c1830', flat=True)
    s.paint(s.line(1.6, (-22, -58 + d), (-4, -48 + d)), '34243c'); s.m(s.poly((3, -54 + d), (21, -60 + d), (20, -53 + d), (4, -48 + d)), '7c3c58'); s.maw(0, -31 + d, 9, 4)
@boss(128, 104)
def eclair(s, d, r):
    d -= 7; f = (s.i % 2) * 9 - r * 5
    for k in (-1, 1): s.m(s.poly((k * 10, -48 + d), (k * 34, -74 + d + f), (k * 60, -72 + d + f), (k * 50, -60 + d + f), (k * 56, -52 + d + f), (k * 44, -46 + d + f), (k * 46, -36 + d + f), (k * 32, -36 + d + f), (k * 12, -26 + d)), '3c5cb0', .25); s.m(s.poly((k * 12, -46 + d), (k * 34, -68 + d + f), (k * 44, -64 + d + f), (k * 30, -46 + d + f), (k * 12, -32 + d)), 'ffd24a', .2)
    s.m(s.poly((-8, -18 + d), (8, -18 + d), (14, 4 + d), (4, -2 + d), (0, 6 + d), (-4, -2 + d), (-14, 4 + d)), 'ffd24a'); s.m(s.rect(-15, -56 + d, 15, -12 + d, 13), 'd89c50', .2); s.m(s.el(0, -52 + d, 15, 12) | s.drips(-10, 11, -42 + d, '', 4, 5), '5a3030'); s.m(s.el(0, -24 + d, 9, 8), 'fff0d4'); [s.paint(s.rect(x, y + d, x + 2, y + 1 + d), c) for x, y, c in ((-9, -52, 'ffd24a'), (6, -48, '58c8f0'), (-4, -44, 'ff8cac'))]
    for k in (-1, 1): s.m(s.line(3, (k * 6, -12 + d), (k * 7, -4 + d)), 'f08a30'); s.m(s.poly((k * 7 - 5, -5 + d), (k * 7 + 5, -5 + d), (k * 7 + 4, 1 + d), (k * 7, -2 + d), (k * 7 - 4, 1 + d)), 'f08a30')
    h = d + (r > .9) * 3; s.m(s.el(0, -66 + h, 14, 13), '3c5cb0', .15); s.m(s.poly((-7, -62 + h), (7, -62 + h), (2, -50 + h), (-2, -50 + h)), 'f0a030'); s.eyes2(0, -69 + h, 4, 6, 5, 'fff070', .8); s.m(s.poly((-5, -77 + h), (-12, -92 + h), (-3, -86 + h), (0, -98 + h), (5, -86 + h), (14, -92 + h), (6, -77 + h)), 'ffd24a')
    if s.wide: [s.bar(k * 38, -28 + d, k * 32, -18 + d, 'fff070', 2) or s.bar(k * 32, -18 + d, k * 39, -18 + d, 'fff070', 2) or s.bar(k * 39, -18 + d, k * 33, -6 + d, 'fff070', 2) for k in (-1, 1)]
@boss(108, 112)
def clown(s, d, r):
    s.feet(11, 10, 5, 'd83c50', 14, '4c3c9c'); b = s.el(0, -32 + d, 19, 20); s.m(b, 'e8b83c', .1); s.paint(b & (s.x > 0) & (s.x < 30), '7c4cc0'); s.tint(b & s.el(8, -24 + d, 18, 18) & ~s.el(-5, -38 + d, 20, 20), '2a1040', .35); [s.m(s.el(0, y + d, 3.4), 'd83c50') for y in (-39, -28)]; s.m(s.rect(-20, -54 + d, 20, -48 + d, 2) | s.drips(-17, 17, -47 + d, '', 7, 2), 'f8f4ff', .2)
    s.m(s.el(-17, -66 + d, 8, 9) | s.el(-15, -75 + d, 7), 'e8503c', .5); s.m(s.el(17, -66 + d, 8, 9) | s.el(15, -75 + d, 7), '48b8a0', .5); s.m(s.el(0, -66 + d, 14, 13), 'fff4f0')
    for k in (-1, 1): s.paint(s.poly((k * 6 - 3, -65 + d), (k * 6, -77 + d), (k * 6 + 3, -65 + d), (k * 6, -56 + d)), '5c48b0' if k < 0 else 'd83c50'); 
    s.eyes2(0, -68 + d, 4, 4, 5, 'ffe27a', .5); s.m(s.el(0, -62 + d, 3.6), 'e83c50'); m = s.poly((-10, -60 + d), (-6, -57 + d), (6, -57 + d), (10, -60 + d), (6, -52 + d), (-6, -52 + d)); s.m(m, 'a81c3c', flat=True); s.maw(0, -57 + d, 5, 2)
    s.m(s.poly((-11, -77 + d), (11, -77 + d), (3 + r * 3, -97 + d)), '7c4cc0'); s.paint(s.line(2.6, (-9, -82 + d), (9, -82 + d)), 'ffd24a'); s.m(s.el(3 + r * 3, -98 + d, 4), 'd83c50'); s.m(s.rect(-13, -79 + d, 13, -75 + d, 2), 'f8f4ff')
    for k in (-1, 1): x, y = s.limb(k * 18, -44 + d, math.pi / 2 - k * (1.5 + r * .8), 15, 8, 7, 'e8b83c' if k > 0 else '7c4cc0'); s.m(s.el(x, y, 5.5), 'f8f4ff'); s.m(s.el(x + k * 2, y - 11, 6.5), ('48b8a0', 'd83c50')[k > 0]); s.m(s.el(x + k * 2, y - 11, 3, 6.5), 'f8f4ff', ink=False, flat=True)
@boss(112, 112)
def genie(s, d, r):
    s.m(s.el(0, -6, 16, 6) | s.poly((12, -9), (30, -16), (28, -9), (14, -3)), 'e0a830'); s.m(s.rect(-10, -3, 10, -0, 1), 'a86c24'); s.m(s.ring(-18, -8, 6, 2.6), 'e0a830')
    w = math.sin(s.i * 1.2) * 4; s.m(s.poly((-3, -10), (4, -10), (12 + w, -20 + d), (14, -38 + d), (-14, -38 + d), (-6 + w, -24 + d)), '48a8c8', .3); s.m(s.el(0, -46 + d, 22, 16) | s.el(-14, -54 + d, 11, 9) | s.el(14, -54 + d, 11, 9), '5cc8d8', .1); s.paint(s.line(1, (-12, -45 + d), (-1, -44 + d)) | s.line(1, (12, -45 + d), (1, -44 + d)) | s.rect(0, -52 + d, 0, -36 + d), '3484a8'); s.m(s.rect(-15, -37 + d, 15, -31 + d, 2), 'd83c6c'); s.m(s.el(0, -34 + d, 4), 'ffd24a')
    s.m(s.poly((-16, -60 + d), (16, -60 + d), (11, -52 + d), (0, -47 + d), (-11, -52 + d)), 'ffd24a'); s.m(s.el(0, -52 + d, 3), 'd83c6c')
    for k in (-1, 1): x, y = s.limb(k * 22, -54 + d, math.pi / 2 - k * (1.0 + r * 1.3), 17, 11, 9, '5cc8d8'); s.m(s.rect(x - 5, y - 8, x + 5, y - 4, 1), 'ffd24a'); s.m(s.el(x, y, 6.5), '5cc8d8')
    s.m(s.el(0, -70 + d, 12, 12), '5cc8d8'); s.eyes2(0, -72 + d, 3, 5, 4, 'fff070', .6); s.m(s.poly((-8, -64 + d), (8, -64 + d), (3, -54 + d), (0, -50 + d), (-3, -54 + d)), '2c2450'); s.bar(-4, -62 + d, 4, -62 + d, 'fff4dc'); [s.m(s.ring(k * 13, -66 + d, 3.4, 1.6), 'ffd24a') for k in (-1, 1)]
    s.m(s.el(0, -82 + d, 15, 8), 'fff4ec', .15); s.paint(s.line(1.2, (-12, -84 + d), (6, -77 + d)) | s.line(1.2, (-3, -89 + d), (12, -81 + d)), 'c8a0c8'); s.m(s.el(0, -84 + d, 4), 'd83c6c'); s.m(s.poly((-1, -88 + d), (2, -101 + d), (10, -98 + d), (5, -88 + d)), 'ffd24a')
@boss(104, 108)
def ballet(s, d, r):
    t = s.i % 2; s.m(s.poly((-5, -30 + d), (1, -30 + d), (1, -4), (-2, -4)), 'ffd8d0'); s.m(s.poly((-3, -8), (3, -8), (1, 0), (-1, 0)), 'e85c8c'); a = .5 + r * .9 if r >= 0 else .9; X, Y = 4 + math.cos(a) * 26, -28 + d + math.sin(a) * 26 * (.9 if r < .9 else .2); s.m(s.line(5.4, (3, -28 + d), (X, Y)), 'ffd8d0'); s.m(s.line(5, (X, Y), (X + math.cos(a) * 6, Y + math.sin(a) * 5)), 'e85c8c')
    s.m(s.ring(-20, -44 + d, 8, 4) | s.ring(-20, -58 + d, 8, 4) | s.line(3.6, (-20, -51 + d), (-4, -48 + d)), 'e0a830')
    k = s.el(0, -31 + d, 31, 8 + t); s.m(k, 'ffe4f0', .8); s.m(s.el(0, -35 + d, 24, 6), 'ff9cc0', .5); s.m(s.poly((-8, -56 + d), (8, -56 + d), (6, -36 + d), (-6, -36 + d)), 'c83c74'); s.paint(s.rect(0, -55 + d, 0, -37 + d), 'ffd24a'); [s.paint(s.rect(x, y + d, x + 1, y + d), 'ffd24a') for x in (-4, 3) for y in (-50, -44)]
    for q in (-1, 1): x, y = s.limb(q * 8, -54 + d, math.pi / 2 - q * (2.2 + r * .7 - t * .1), 21, 4.6, 3.8, 'ffe0d8'); s.m(s.el(x, y, 2.8), 'ffe0d8'); s.m(s.el(q * 8, -54 + d, 3.6, 3), 'ffd24a')
    s.m(s.rect(-2, -60 + d, 2, -55 + d), 'e8b0a8'); s.m(s.el(0, -69 + d, 11, 11), 'fff0ec'); s.m(s.poly((-12, -66 + d), (-11, -79 + d), (0, -83 + d), (11, -79 + d), (12, -66 + d), (6, -75 + d), (-4, -76 + d)), '6c3450'); s.m(s.el(0, -85 + d, 6, 5), '6c3450'); s.m(s.rect(-7, -83 + d, 7, -80 + d, 1), 'ffd24a'); s.eyes2(0, -69 + d, 3, 4, 5, '3c68c8', .3); [s.paint(s.el(q * 7, -63 + d, 2, 1.5), 'ff8cac') for q in (-1, 1)]; s.bar(-1, -62 + d, 1, -62 + d, 'c83c5c'); s.bar(-5, -62 + d, -5, -59 + d, 'a87c84'); s.bar(5, -62 + d, 5, -59 + d, 'a87c84')
LEAN = {6: -4, 7: 4, 8: -3, 13: -2, 14: 2}
def draw(o, i):
    g, w, h = o; s = B(w, h, i); g(s, s.d, s.r)
    if i in LEAN: s.lean(LEAN[i])
    return rim(s)
def one(k): s = draw(BIG[k[0]], k[1]); s.a = np.clip(s.a, 0, 255).astype('uint8'); return s
def sheets(add):  # 코어를 나눠 그린다
    l = [(n, i) for n in BIG for i in range(15)]
    with multiprocessing.get_context('fork').Pool(4) as p: R = dict(zip(l, p.map(one, l, 8)))
    for (n, i), s in R.items():
        add(f'{n}_{i}', s)
        if n == 'gelato': t = copy.deepcopy(s); t.a[..., :3] = (t.a[..., :3] * .55 + np.array([200, 244, 255]) * .45).astype('uint8'); add(f'fake_{i}', t)  # 거울에 비친 허상은 물빛
