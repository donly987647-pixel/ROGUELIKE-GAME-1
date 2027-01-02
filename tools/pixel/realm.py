"""땅과 건물: 벽돌 벽으로 둘러싸인 방, 흙길, 둥근 나무, 널빤지 가게, 쇠 모서리를 댄 창틀"""
import math
from scipy.ndimage import binary_dilation, gaussian_filter
from tiny import T, CROSS, np, rgb, INK, mix, dark, lite
from lords import B
from lib import S
HX, HY = 20, 16
SY = 29  # 남쪽 끝
POND = (-16.7, 14.4, 2.7, 4.2)
RIDE = (16.7, 13.4)
YARD = (-13, 10, 26, 17)  # 훈련장. arena.gd의 것들과 같다
def soft(r, n, z, wrap=True): return gaussian_filter(r.random((n, n) if isinstance(n, int) else n), z, mode='wrap')
def over(s, k, a, v=1): s.a[k, :3] = s.a[k, :3] * (1 - v) + a * v
# ---------------- 바닥 한 장 96x96, 벽 한 장 96x34 (윗면 8, 앞면 26) ----------------
LAND = [('527a54', '466c4c', '6b9460', '3a5a42'), ('5d6e92', '52628a', '7488ac', '3c4a70'), ('54363e', '482c36', '6c4648', '2c1a26'), ('7e86b8', '7078ac', '9aa4d0', '565c94'), ('3e3766', '352e5a', '544a80', '241f44')]
SIDE = [('7c6a5c', '5c4c4c', '86ac62'), ('66789c', '48587e', 'e6f0fc'), ('6a4044', '482a34', 'c05a34'), ('a8a4cc', '7c78a8', 'f0d890'), ('6a4450', '4a2e40', 'c89050')]
def stones(s, x0, y0, x1, y1, bw, bh, base, gap, r, jit=.09, hi=.16, shift=.5):
    for j, y in enumerate(range(y0, y1, bh)):
        for x in range(x0 - bw, x1 + bw, bw):
            X = x + int(bw * shift) * (j % 2); c = mix(rgb(base), rgb(gap if r.random() < .6 else 'ffe8c0'), r.random() * jit); q = [(X + i, y + k) for i in range(bw) for k in range(bh)]
            for a, b in q:
                if not (x0 <= a < x1 and y0 <= b < y1): continue
                i, k = a - X, b - y; s.a[b, a, :3] = rgb(gap) if i == bw - 1 or k == bh - 1 else mix(c, rgb('fff0d0'), hi) if k == 0 or i == 0 and k < bh - 2 else mix(c, rgb(gap), .35) if k == bh - 2 or i == bw - 2 else c
def floor(i):
    n = 96; r = np.random.default_rng(i + 5); s = S(n, n, 0, 0); s.a[..., 3] = 255; base, lo, hi, gap = LAND[i]; s.a[..., :3] = rgb(base)
    if i == 0:
        f = soft(r, n, 7); k = f > np.quantile(f, .68); s.a[k, :3] = rgb(lo)
        for _ in range(60): x, y = r.integers(n, size=2); c = hi if r.random() < .6 else gap; [s.a.__setitem__(((y + b) % n, (x + a) % n, slice(0, 3)), rgb(c)) for a, b in ((0, 0), (1, 1), (2, 0))]
        for _ in range(7): x, y = r.integers(n, size=2); s.a[y, x, :3] = rgb(['fff4dc', 'ffb0c8', 'ffe27a'][_ % 3])
    elif i == 4:  # 부엌의 바둑 타일
        y, x = np.mgrid[0:n, 0:n]; t = ((x // 16 + y // 16) % 2 == 0); s.a[t, :3] = rgb(lo); e = (x % 16 == 15) | (y % 16 == 15); s.a[e, :3] = rgb(gap); h = ((x % 16 == 0) | (y % 16 == 0)) & ~e; over(s, h, rgb(hi), .35)
    else: stones(s, 0, 0, n, n, [0, 32, 24, 24][i], [0, 16, 12, 16][i], base, gap, r, .2, [0, .13, .07, .16][i])
    if i in (1, 2, 3, 4):
        for _ in range(9):  # 금과 부스러기
            x, y = r.integers(n, size=2)
            for _ in range(r.integers(3, 8)): s.a[y % n, x % n, :3] = rgb(gap); x += r.integers(-1, 2); y += r.integers(0, 2)
        for _ in range(26): x, y = r.integers(n, size=2); over(s, (np.arange(n)[:, None] == y) & ((np.arange(n) == x) | (np.arange(n) == (x + 1) % n)), rgb(hi if _ % 2 else lo), .8)
    return s
def side(i):
    s = S(96, 34, 0, 0); s.a[..., 3] = 255; face, gap, top = SIDE[i]; r = np.random.default_rng(i + 40); x = np.arange(96); s.a[:8, :, :3] = lite(rgb(face), .22)
    stones(s, 0, 0, 96, 8, 16, 8, hexof(lite(rgb(face), .24)), gap, r, .12, .2); stones(s, 0, 8, 96, 34, [16, 16, 16, 24, 32][i], [7, 7, 7, 9, 9][i], face, gap, r, .3, .14); s.a[8, :, :3] = rgb(INK); s.a[9:12, :, :3] *= .74; s.a[30:, :, :3] *= .8
    if i in (0, 1, 2, 3):  # 덩굴, 쌓인 눈, 달아오른 금, 금테
        h = [9, 7, 0, 2][i] + np.round([5, 3, 0, 0][i] * np.sin(x / 96 * 2 * np.pi * 5) + [3, 1, 0, 0][i] * np.sin(x / 96 * 2 * np.pi * 11 + 1)).astype(int)
        for a in x:
            if h[a] > 0: s.a[(8 if i == 3 else 1):(8 if i == 3 else 1) + h[a], a, :3] = rgb(top); s.a[(8 if i == 3 else 1) + h[a] - 1, a, :3] = dark(rgb(top), .4)
        if i == 0: [s.a.__setitem__((r.integers(1, 6), r.integers(96), slice(0, 3)), lite(rgb(top), .4)) for _ in range(30)]
        if i == 2:
            for q in range(6):
                a, b = q * 16 + int(r.integers(4, 12)), 12
                while b < 32: s.a[b, a % 96, :3] = rgb('ff9a3c'); a += r.integers(-1, 2); b += 1
    else:  # 나무 벽판과 놋쇠 못
        for a in range(8, 96, 32): s.a[18:20, a:a + 2, :3] = rgb(top)
        s.a[28:30, :, :3] = rgb(top)
    return s
def hexof(c): return '%02x%02x%02x' % tuple(int(round(v)) for v in c[:3])
# ---------------- 나무와 바위 ----------------
def mk(w, h): return B(w, h, 0)
def leaf(s, x, y, rx, ry, c): s.m(s.el(x, y, rx, ry), c, .75)
def tree(c, c2=None, fruit=None, k=1.):
    s = mk(64, 72); s.m(s.poly((-3, 0), (3, 0), (2.4, -18), (-2.4, -18)) | s.poly((-7, 0), (7, 0), (2, -6), (-2, -6)), '7a5040', .4); d = hexof(dark(rgb(c), .25))
    leaf(s, -10 * k, -22, 11 * k, 9, d); leaf(s, 10 * k, -23, 11 * k, 9, d); leaf(s, 0, -24, 13 * k, 10, c); leaf(s, -6 * k, -34, 11 * k, 10, c); leaf(s, 7 * k, -36, 10 * k, 10, c2 or c); leaf(s, 0, -44, 9 * k, 8, c2 or c)
    for x, y in ((-12, -24), (-3, -28), (9, -26), (3, -40), (-7, -37), (13, -35)) if fruit else (): s.put(x, y, 'AA\nAA', {'A': fruit}); s.px(x + s.ox, y + s.oy, 'ffffff')
    return s.rim()
def pine(c, snow):
    s = mk(48, 72); s.m(s.rect(-2, -10, 2, 0), '5c4048', .3)
    for w, y in ((16, -6), (13, -18), (10, -30), (6, -41)): s.m(s.poly((-w, y), (-w * .5, y + 2), (0, y + 1), (w * .5, y + 2), (w, y), (w * .25, y - 15), (-w * .25, y - 15)), c, .6); s.m(s.poly((-w * .7, y - 5), (0, y - 3), (w * .7, y - 5), (w * .25, y - 15), (-w * .25, y - 15)), snow, .3, ink=False)
    s.m(s.poly((-5, -50), (5, -50), (0, -62)), snow, .2); return s.rim()
def pillar(c, top, broken=False, glow=None):
    s = mk(40, 72); h = 24 if broken else 44; s.m(s.rect(-12, -6, 12, 0, 1), c, .3); b = s.rect(-9, -h, 9, -5); s.m(b, c, .25); [s.paint(b & s.rect(-9, y, 9, y), hexof(dark(rgb(c), .5))) for y in range(-14, -h, -10)]; [s.paint(b & s.rect(x, -h, x, -5), hexof(dark(rgb(c), .35))) for x in (-4, 3)]
    if broken: s.m(s.poly((-9, -h), (-9, -h - 5), (-3, -h - 1), (2, -h - 7), (9, -h - 2), (9, -h + 2), (-9, -h + 2)), c, .4); s.m(s.poly((8, -5), (16, -3), (15, 0), (7, 0)), c, .4)
    else: s.m(s.rect(-12, -h - 6, 12, -h, 1), c, .2); s.m(s.rect(-12, -h - 9, 12, -h - 5, 1), top, .3)
    if glow: s.m(s.el(0, -26, 4, 5), glow)
    return s.rim()
def spire(c, hi):
    s = mk(48, 64); [s.m(s.poly((x - w, 0), (x - w * .8, -h * .6), (x + w * .1, -h), (x + w * .8, -h * .55), (x + w, 0)), q) for x, w, h, q in ((-9, 7, 24, c), (9, 7, 30, c), (0, 9, 46, hi))]; s.bar(-3, -36, -4, -14, 'ffffff'); return s.rim()
def snag(c, ember):
    s = mk(56, 64); k = s.poly((-5, 0), (6, 0), (3, -28), (-3, -28)) | s.line(4, (0, -26), (-12, -40)) | s.line(3.4, (0, -22), (12, -36)) | s.line(3, (-9, -36), (-9, -48)) | s.line(2.6, (10, -34), (17, -32)) | s.line(2.6, (11, -35), (9, -46)) | s.line(3, (-3, -14), (-12, -19)); s.m(k, c, .5)
    for p in (((0, -4), (1, -12), (-1, -20)), ((-4, -31), (-9, -37), (-9, -37))): s.bar(*p[0], *p[1], ember); s.bar(*p[1], *p[2], ember)
    return s.rim()
def rock(c, hi, w=12, moss=None):
    s = mk(44, 36); s.m(s.poly((-w, 0), (-w - 1, -7), (-w * .5, -15), (w * .4, -17), (w, -9), (w + 1, 0)), c, .35); s.m(s.poly((w * .3, 0), (w * .5, -7), (w + 4, -8), (w + 6, 0)), c, .35)
    if moss: s.m(s.poly((-w * .9, -9), (-w * .5, -15), (w * .4, -17), (w * .8, -11), (w * .2, -12), (-w * .3, -9)), moss, .6, ink=False)
    s.bar(-3, -8, -1, -5, hexof(dark(rgb(c), .6))); s.bar(-1, -5, -2, -2, hexof(dark(rgb(c), .6))); return s.rim()
def puff(c, z=1.):
    s = mk(64, 44); [s.m(s.el(x, y, r * z, r * .8 * z), c, .2) for x, y, r in ((-13, -9, 10), (13, -9, 11), (0, -11, 14), (-4, -18, 10), (7, -19, 9))]; return s.rim()
def bush(c, f):
    s = mk(44, 30); leaf(s, -8, -7, 9, 7, c); leaf(s, 8, -7, 9, 7, c); leaf(s, 0, -10, 10, 8, c); [s.put(x, y, 'A', {'A': f}) for x, y in ((-10, -9), (-2, -13), (4, -8), (10, -10))]; return s.rim()
def barrel(c='8a5c40', n=1):
    s = mk(44, 60)
    def one(x, y): b = s.el(x, y - 9, 9, 11) & s.rect(x - 9, y - 18, x + 9, y); s.m(b, c, .2); [s.m(b & s.rect(x - 9, y + o, x + 9, y + o + 1), '8890a8') for o in (-15, -5)]; s.m(s.el(x, y - 18, 7, 2.6), hexof(lite(rgb(c), .15)))
    if n > 1: one(-8, 0); one(10, 0); one(1, -15)
    else: one(0, 0)
    return s.rim()
def shelf():
    s = mk(48, 60); s.m(s.rect(-18, -46, 18, 0, 1), '6c4438', .2); s.m(s.rect(-15, -43, 15, -3), '2c1c38', flat=True); [s.m(s.rect(-16, y, 16, y + 2), '8a5c44') for y in (-32, -19, -6)]
    for x, y, c in ((-11, -32, 'd84858'), (-4, -32, 'f0c040'), (5, -32, '58a8d8'), (11, -32, '9c6cd0'), (-9, -19, 'e8e0f0'), (0, -19, '5cb078'), (9, -19, 'e08c3c'), (-10, -6, 'f0c040'), (1, -6, 'd84858'), (10, -6, 'e8e0f0')): s.m(s.rect(x - 3, y - 7, x + 3, y, 1), c); s.m(s.rect(x - 2, y - 9, x + 2, y - 7), 'c8a070')
    return s.rim()
def sack(c='d8c8a8'): s = mk(36, 34); s.m(s.el(0, -8, 11, 9) | s.poly((-5, -14), (5, -14), (7, -22), (-7, -22)), c, .3); s.m(s.rect(-5, -17, 5, -15), 'a04a40'); s.bar(-3, -8, 3, -8, 'a08868'); s.bar(0, -11, 0, -5, 'a08868'); return s.rim()
def crate(): s = mk(32, 30); s.m(s.rect(-10, -19, 10, 0, 1), 'a06c44', .2); s.m(s.rect(-10, -19, 10, -14), 'b88050'); k = s.rect(-7, -11, 7, -3); s.paint(k & s.line(2, (-7, -11), (7, -3)), 'c89058'); [s.paint(s.rect(-9, y, 9, y), '6c4434') for y in (-13, -2)]; [s.paint(s.rect(x, -12, x, -2), '6c4434') for x in (-8, 7)]; return s.rim()
def pot(c, band): s = mk(30, 30); s.m(s.el(0, -8, 8.4, 8) | s.rect(-4, -18, 4, -12), c, .1); s.m(s.rect(-6, -20, 6, -17, 1), c); s.paint(s.el(0, -8, 8.4, 8) & s.rect(-9, -10, 9, -8), band); return s.rim()
def bits(rows, p, w=20, h=20): s = T(w, h); r = rows.strip('\n').split('\n'); s.put(-(max(map(len, r)) // 2), -len(r), rows, p, auto=False); return s
TUFT = '.A..A.\n.A.AA.\nAAbAbA'; BLOOM = '.F.\nFYF\n.F.\n.A.\nAAb'; TALL = '..F..\n.FYF.\n..F..\n..A..\nA.A.b\n.AAb.'; PEB = '.AA..\nAAAb.\nbbb.A'; BONE = 'A...A\n.AAA.\nA...A'; MUSH = '.FFF.\nFWFFF\n.AAA.\n..A..'; CRYS = '..A..\n.AAb.\nAAAbA\nAAbbA'
# ---------------- 벽의 등불과 마을 살림 ----------------
def torch(k, f):
    s = mk(28, 44)
    if k == 1: s.m(s.rect(-5, -24, 5, -10, 1), '8cc8f0'); s.m(s.el(0, -17, 2.6 + f, 4 + f), 'f0fcff', flat=True); s.m(s.rect(-6, -26, 6, -23), '48587c'); s.m(s.rect(-6, -11, 6, -8), '48587c')
    elif k == 4: s.m(s.line(1.6, (0, -34), (0, -24)), '8890a8'); s.m(s.poly((-7, -12), (7, -12), (4, -24), (-4, -24)), 'c89050'); s.m(s.el(0, -11, 4, 3), 'fff4b0', flat=True)
    else:
        s.m(s.rect(-2, -14, 2, -4), '6c4438'); s.m(s.rect(-4, -16, 4, -13, 1), '9098b0'); c = [('ff8a30', 'ffe27a'), 0, ('ff5a28', 'ffc040'), ('8c7cf0', 'd8f0ff')][k]; h = (26, 29, 24)[f]; s.m(s.poly((-5, -17), (-4, -22), (-1 + f, -h - 2), (2, -23), (4, -21), (5, -17)), c[0], flat=True); s.m(s.poly((-2, -17), (0, -h + 4), (2, -17)), c[1], ink=False, flat=True)
    return s.rim()
def brazier(f): s = mk(32, 46); s.m(s.poly((-7, 0), (-4, 0), (0, -10), (4, 0), (7, 0), (2, -14), (-2, -14)), '545c7c'); s.m(s.poly((-9, -20), (9, -20), (6, -12), (-6, -12)), '6c7494'); h = (34, 37, 32)[f]; s.m(s.poly((-7, -20), (-6, -27), (-2, -h + 3), (0, -28), (3 - f, -h), (6, -26), (7, -20)), 'ff8a30', flat=True); s.m(s.poly((-3, -20), (0, -h + 8), (4, -20)), 'ffe27a', ink=False, flat=True); return s.rim()
def lamp(): s = mk(24, 52); s.m(s.rect(-1, -36, 1, 0), '3c3450'); s.m(s.rect(-4, -3, 4, 0, 1), '3c3450'); s.m(s.rect(-5, -46, 5, -35, 1), 'ffd870'); s.paint(s.rect(-1, -44, 1, -38), 'fffbe0'); s.m(s.poly((-7, -45), (7, -45), (3, -50), (-3, -50)), '3c3450'); s.m(s.rect(-5, -36, 5, -34), '3c3450'); return s.rim()
def bench(): s = mk(44, 28); [s.m(s.rect(x - 1, -8, x + 2, 0), '4c3c50') for x in (-12, 11)]; s.m(s.rect(-15, -17, 15, -12, 1), 'a06c44', .2); s.m(s.rect(-15, -9, 15, -6, 1), 'b88050', .2); return s.rim()
def fountain(): s = mk(96, 84); s.m(s.el(0, -13, 40, 15), '8c90b0', .3); s.m(s.el(0, -16, 35, 11), '4c90c8', flat=True); s.paint(s.ring(0, -16, 27, 1.4, 8), 'b8e8ff'); s.m(s.rect(-6, -40, 6, -14, 1), '9ca0c0', .2); s.m(s.el(0, -40, 19, 6), '9ca0c0', .2); s.m(s.el(0, -42, 15, 3.4), '68b0e0', flat=True); s.m(s.poly((-9, -44), (9, -44), (4, -50), (6, -60), (0, -66), (-6, -60), (-4, -50)), 'e84860', .1); s.m(s.poly((-6, -62), (-2, -66), (0, -71), (2, -66), (6, -62), (0, -60)), '58a858'); [s.px(x + s.ox, y + s.oy, 'ffe8a0') for x, y in ((-3, -58), (2, -55), (-1, -51), (3, -60))]; [s.paint(s.line(1.4, (k * 15, -40), (k * 18, -18)), 'c8f0ff') for k in (-1, 1)]; return s.rim()
ROOF = {'smith': ('b84c3c', 'a8b0c8'), 'sell': ('e0a038', 'e0a038'), 'codex': ('3c7c9c', 'e8d8b0'), 'dojo': ('5c6a88', 'd8b070'), 'gacha': ('8c4ca8', 'ffd24a'), 'wear': ('c84860', 'ffd24a'), 'pet': ('5c9c4c', 'f0c8a0')}
def house(id, w, h):  # 널빤지 벽, 골이 진 지붕, 문과 창, 간판
    s = mk(w * 2 + 44, h + 50); roof, trim = ROOF[id]; wall, d = {'smith': ('6c6478', 34), 'codex': ('9c7458', 36), 'gacha': ('7c5c80', 40), 'wear': ('a87858', 40), 'pet': ('b08458', 30)}.get(id, ('a07050', 34)); rh = h - d
    b = s.rect(-w + 5, -d, w - 5, 0); s.m(b, wall, .1); [s.paint(b & s.rect(-w, y, w, y), hexof(dark(rgb(wall), .42))) for y in range(-d + 6, 0, 6)]; r = np.random.default_rng(len(id) * 7); [s.paint(b & s.rect(x, y + 1, x, y + 5), hexof(dark(rgb(wall), .42))) for y in range(-d, 0, 6) for x in r.integers(-w + 8, w - 8, 3)]; s.tint(b & s.rect(-w, -d, w, -d + 5), '241440', .45)
    [s.m(s.rect(k * (w - 7) - 3, -d, k * (w - 7) + 3, 0), hexof(dark(rgb(wall), .25)), .1) for k in (-1, 1)]; s.m(s.rect(-w + 3, -4, w - 3, 0), '8088a0', .5)
    dx = -w * .28 if id not in ('wear', 'dojo') else 0; s.m(s.rect(dx - 10, -25, dx + 10, 0, 2), '4c3040'); s.m(s.rect(dx - 7, -22, dx + 7, 0, 1), '8a5038', .2); [s.paint(s.rect(dx + o, -21, dx + o, -1), '5c3430') for o in (-3, 2)]; s.m(s.el(dx + 4, -11, 1.4), 'ffd24a'); s.m(s.rect(dx - 12, -2, dx + 12, 1), '9ca0b8', .3)
    for x in ((w * .36,) if dx else (-w * .62, w * .62)): s.m(s.rect(x - 9, -26, x + 9, -11, 1), '4c3040'); s.m(s.rect(x - 7, -24, x + 7, -13), 'ffd878', flat=True); s.paint(s.rect(x - 7, -24, x + 7, -22), 'fff4b8'); s.paint(s.rect(x - .5, -24, x + .5, -13) | s.rect(x - 7, -18.5, x + 7, -18), '6c4438'); s.m(s.rect(x - 9, -11, x + 9, -8), 'b08058')
    top = s.poly((-w - 3, -d + 3), (w + 3, -d + 3), (w - 8, -d - rh + 8), (-w + 8, -d - rh + 8)); s.m(top, roof, .1); [s.paint(top & s.line(1.2, (x, -d + 4), (x * .86, -d - rh + 6)), hexof(dark(rgb(roof), .38))) for x in range(-w + 4, w, 8)]; [s.paint(top & s.line(1, (x + 1.6, -d + 4), (x * .86 + 1.6, -d - rh + 6)), hexof(lite(rgb(roof), .2))) for x in range(-w + 4, w, 8)]
    s.m(s.rect(-w - 4, -d, w + 4, -d + 4, 1), hexof(dark(rgb(roof), .3))); s.m(s.rect(-w + 6, -d - rh + 5, w - 6, -d - rh + 9, 1), hexof(lite(rgb(roof), .15))); s.tint(top & s.rect(-w - 3, -d - 5, w + 3, -d), '241440', .3)
    if id == 'smith': s.m(s.rect(w * .5, -h - 12, w * .5 + 13, -d - 8, 1), '7c7488', .4); s.m(s.rect(w * .5 - 2, -h - 15, w * .5 + 15, -h - 11, 1), '9c94a8', .3)
    if id == 'gacha': s.m(s.el(0, -h - 7, 16, 15), 'c8f0ff'); [s.m(s.el(x, -h + y, 4.4), c) for x, y, c in ((-8, -2, 'e84860'), (1, 0, 'ffd24a'), (9, -3, '58b0e8'), (-4, -10, '78c868'), (5, -11, 'c078f0'))]; s.m(s.rect(-17, -h + 2, 17, -h + 8, 2), 'ffd24a')
    if id == 'wear': s.m(s.poly((-15, -h + 9), (15, -h + 9), (0, -h - 9)), trim); s.m(s.star(0, -h + 2, 6), 'fff8e0')
    if id == 'pet': [s.m(s.poly((k * (w - 10) - 7, -h + 8), (k * (w - 10) + 7, -h + 8), (k * (w - 10) + k * 2, -h - 8)), roof) for k in (-1, 1)]
    if id == 'sell': k = s.poly((-w - 2, -d + 2), (w + 2, -d + 2), (w - 1, -d + 11), (-w + 1, -d + 11)); s.m(k, 'f4ecdc'); [s.paint(k & s.rect(x, -d + 2, x + 7, -d + 12), 'd84c50') for x in range(-w - 4, w + 4, 14)]
    return s.rim()
def gate():  # 던전 입구: 무너진 돌 성문과 소용돌이
    s = mk(176, 150); c = '807890'
    for k in (-1, 1): s.m(s.rect(k * 52 - 16, -92, k * 52 + 16, 0, 1), c, .5); s.m(s.rect(k * 52 - 19, -100, k * 52 + 19, -90, 1), hexof(lite(rgb(c), .12)), .4); [s.m(s.rect(k * 52 + o - 4, -109, k * 52 + o + 4, -99), c, .4) for o in (-13, 0, 13)]; s.m(s.poly((k * 52 - 8, -74), (k * 52 + 8, -74), (k * 52 + 8, -42), (k * 52, -50), (k * 52 - 8, -42)), 'b83c50', .1); s.m(s.star(k * 52, -62, 5), 'ffd24a')
    w = s.rect(-37, -76, 37, 0); s.m(w, c, .5); s.m(s.rect(-40, -84, 40, -75, 1), hexof(lite(rgb(c), .12)), .4); [s.m(s.rect(o - 5, -92, o + 5, -83), c, .4) for o in (-30, -15, 0, 15, 30)]; stone = s.rect(-70, -92, 70, 0)
    for y in range(-88, 0, 8):
        for x in range(-72 + (y // 8 % 2) * 8, 72, 16): s.paint(stone & (s.a[..., 3] > 0) & s.rect(x, y, x, y + 7) & ~s.rect(-30, -60, 30, 0), '5c5470')
        s.paint(stone & (s.a[..., 3] > 0) & s.rect(-70, y, 70, y) & ~(s.rect(36, -80, 62, -36) | s.rect(-62, -80, -36, -36)), '5c5470')
    a = s.rect(-25, -36, 25, 0) | s.el(0, -36, 25, 24); s.m(s.rect(-30, -36, 30, 0) | s.el(0, -36, 30, 29), 'a098b0', .3); s.m(a, '241040', flat=True); s.paint(a & s.el(0, -26, 20, 22), '4a1c78'); s.paint(a & s.el(0, -26, 14, 16), '8034b8'); s.paint(a & s.el(0, -26, 8, 10), 'd07cf8'); s.paint(a & s.el(0, -26, 3.4, 5), 'fff0ff')
    for x, y, c2 in ((-62, -30, 'x'), (-44, -12, 'x'), (58, -20, 'x'), (34, -70, 'x'), (-30, -80, 'x')): s.m(s.el(x, y, 7, 5), '5c8c50', .8)
    s.m(s.rect(-34, -3, 34, 2, 1), 'a098b0', .3); return s.rim()
def arch():
    s = mk(110, 96); [s.m(s.rect(k * 38 - 3, -64, k * 38 + 3, 0), '7a5040', .2) or s.m(s.rect(k * 38 - 6, -4, k * 38 + 6, 0, 1), '8088a0', .3) for k in (-1, 1)]; s.m(s.rect(-44, -72, 44, -60, 2), 'a06c44', .2); s.m(s.rect(-30, -84, 30, -62, 2), '8c5c40', .2); s.m(s.rect(-27, -81, 27, -65, 1), 'c89058', .2); return s.rim()
def door():  # 방의 문: 쇠테를 두른 아치
    s = mk(72, 74); s.m(s.rect(-25, -34, 25, 0, 1) | s.el(0, -34, 25, 22), '8a8498', .4); a = s.rect(-17, -32, 17, 0) | s.el(0, -32, 17, 16); s.m(a, '2a1438', flat=True); s.paint(a & s.el(0, -18, 13, 17), '5a2470'); s.paint(a & s.el(0, -16, 8, 11), 'a050c8'); s.paint(a & s.el(0, -15, 4, 6), 'f0c0ff')
    for q in (-2.6, -2.1, -1.57, -1.04, -.54): x, y = math.cos(q) * 21, -34 + math.sin(q) * 19; s.paint(s.line(1, (x * .84, y + 2), (x * 1.12, y - 3)) & (s.a[..., 3] > 0) & ~a, '5c5470')
    [s.paint(s.rect(k * 21 - 4, y, k * 21 + 4, y), '5c5470') for k in (-1, 1) for y in (-10, -20, -30)]; s.m(s.rect(-28, -3, 28, 1, 1), 'a8a0b8', .3); return s.rim()
def put(add, n, s): add(n, s)
def pool():  # 바닥에 번지는 불빛: 계단처럼 끊어지는 네 겹
    s = S(50, 50, 25, 25); d = np.hypot(s.x, s.y) / 24.5; s.a[..., :3] = 255; s.a[..., 3] = np.select([d < .34, d < .56, d < .78, d < 1], [255, 176, 104, 48], 0); return s
def frost(w, h):  # 몸을 가둔 얼음: 각진 덩어리와 삐죽한 결정
    s = mk(w * 2 + 12, h + 14)
    for x, t, q in ((-w * .72, h * .62, .34), (w * .74, h * .7, .32), (-w * .3, h * .92, .46), (w * .3, h, .48)): k = w * q; s.m(s.poly((x - k, 0), (x - k * .9, -t * .7), (x - k * .1, -t), (x + k * .9, -t * .62), (x + k, 0)), '9cdcfc'); s.tint(s.poly((x - k * .5, -2), (x - k * .6, -t * .66), (x - k * .1, -t * .9), (x - k * .05, -2)), 'ffffff', .55)
    s.m(s.poly((-w, 0), (-w * .8, -h * .2), (-w * .3, -h * .1), (w * .2, -h * .24), (w * .7, -h * .12), (w, 0)), 'd8f6ff'); return s.rim()
def steam(k):  # 연기 한 송이: 부풀다 흩어진다
    s = mk(28, 28); z = (3, 4.4, 5.6, 6)[k]; s.m(s.el(-z * .5, -z, z * .8, z * .7) | s.el(z * .5, -z * 1.1, z * .8, z * .8) | s.el(0, -z * 1.6, z * .8, z * .7), 'f0e8f0', .3)
    if k == 3: y, x = np.mgrid[0:s.a.shape[0], 0:s.a.shape[1]]; s.a[(x // 2 * 7 + y // 2 * 5) % 4 < 2, 3] = 0
    return s
def sheets(add):
    for k in range(4): add(f'steam{k}', steam(k))
    add('frost0', frost(15, 26)); add('frost1', frost(25, 44))
    add('pool', pool()); R = {'big0_0': tree('5c9c4c', None, 'e84058'), 'big0_1': tree('e07c9c', 'f0a0b4'), 'big0_2': tree('c8a83c', 'e0c458'), 'rock0_0': rock('7c7888', '', 12, '5c9450'), 'rock0_1': bush('4c8c4c', 'ff8cac'),
         'big1_0': pine('3c6c80', 'e8f4ff'), 'big1_1': spire('5ca0d8', '9cdcfc'), 'big1_2': pillar('7c8cb0', 'f0f8ff'), 'rock1_0': rock('6c7ca4', '', 12, 'ecf6ff'), 'rock1_1': spire('5ca0d8', '9cdcfc'),
         'big2_0': snag('4c3440', 'ff8a3c'), 'big2_1': spire('3c2838', '5c3c48'), 'big2_2': pillar('6c4850', '8c5c58', False, 'ff8a3c'), 'rock2_0': rock('5c3c44', '', 13, 'e0582c'), 'rock2_1': pillar('6c4850', '8c5c58', True),
         'big3_0': tree('a890e0', 'c8b4f4', 'ffe27a'), 'big3_1': pillar('b0aed4', 'ffdc80'), 'big3_2': spire('b090f0', 'e0ccff'), 'rock3_0': puff('e8ecff'), 'rock3_1': pillar('b0aed4', 'ffdc80', True),
         'big4_0': barrel('8a5c48', 3), 'big4_1': shelf(), 'big4_2': pillar('5c5080', 'd0a050'), 'rock4_0': barrel(), 'rock4_1': sack()}
    for n, s in R.items(): add(n, s)
    for k, (a, b, f, y) in enumerate((('7ab060', '3c6444', 'ff9cb8', 'ffe27a'), ('a8c4e8', '6c84b0', 'e8f8ff', '8cdcf8'), ('7c4c50', '3c2430', 'ff8a3c', 'ffe27a'), ('c0c4f0', '8088c0', 'ffe27a', 'fffbe0'), ('6c6098', '342c58', 'f0e8d8', 'ffe27a'))):
        p = {'A': a, 'b': b, 'F': f, 'Y': y, 'W': 'ffffff'}; add(f'dec{k}_0', bits([TUFT, PEB, PEB, TUFT, BONE][k], p)); add(f'dec{k}_1', bits([BLOOM, CRYS, CRYS, BLOOM, PEB][k], p)); add(f'dec{k}_2', bits([TALL, PEB, BONE, CRYS, MUSH][k], p))
        for i in range(3): add(f'wall{k}_{i}', torch(k, i))
    for i in range(3): add(f'fire{i}', brazier(i))
    add('box', crate()); [add(f'jar{i}', pot(c, b)) for i, (c, b) in enumerate((('b86c4c', 'f0c070'), ('5c88a8', 'd8f0ff'), ('9c6c98', 'f0c0e0')))]
    add('lamp', lamp()); add('bench', bench()); add('fountain', fountain()); add('door', door()); add('arch', arch()); add('hedge', bush('4c8c4c', 'fff0a0'))
    for n, (w, h) in {'smith': (50, 76), 'sell': (50, 74), 'codex': (50, 78), 'dojo': (56, 72), 'gacha': (46, 82), 'wear': (48, 84), 'pet': (40, 64)}.items(): add('b_' + n, house(n, w, h))
    add('b_gate', gate())
# ---------------- 마을 땅 ----------------
def town():
    w, h = HX * 32, (HY + SY) * 16; s = S(w, h, 0, 0); s.a[..., 3] = 255; r = np.random.default_rng(4); t = np.tile(floor(0).a[..., :3], (h // 96 + 1, w // 96 + 1, 1))[:h, :w]; s.a[..., :3] = t; f = gaussian_filter(r.random((h, w)), 9); g = gaussian_filter(r.random((h, w)), 4)
    P = lambda a, b: ((a + HX) * 16, (b + HY) * 16); wob = (f - f.mean()) / f.std() * 5 + (g - g.mean()) / g.std() * 2
    def path(x0, y0, x1, y1, k):  # 가장자리가 울퉁불퉁한 흙길
        (a, b), (c, d) = P(x0, y0), P(x1, y1); dx, dy = c - a, d - b; u = np.clip(((s.x - a) * dx + (s.y - b) * dy) / (dx * dx + dy * dy), 0, 1); return np.hypot(s.x - a - u * dx, s.y - b - u * dy) + wob < k * 16
    m = path(-18, -4.7, 18, -4.7, 1.3) | path(-18, 4.9, 18, 4.9, 1.2) | path(0, -7, 0, 9, 1.7) | path(0, 8, 0, 11, 2.2) | path(-2, 7.6, -14.6, 9, .9) | path(2, 7.6, 15, 10, .9); c = P(0, .6); m |= np.hypot((s.x - c[0]) / 92, (s.y - c[1]) / 66) * 92 + wob < 92
    q = (np.arange(w) // 3 * 3, np.arange(h) // 3 * 3); m = m[np.ix_(q[1], q[0])]  # 물결진 가장자리를 세 칸 단위로 또렷하게
    e = binary_dilation(m, CROSS, 3) & ~m; s.a[e, :3] = rgb('3c5c40'); s.a[binary_dilation(m, CROSS) & ~m, :3] = rgb('5c3c30'); s.a[m, :3] = rgb('8c6244'); z = gaussian_filter(r.random((h, w)), 5); s.a[m & (z > np.quantile(z, .66)), :3] = rgb('7e563c'); s.a[m & (np.roll(~m, 4, 0) | np.roll(~m, 2, 0)), :3] = rgb('6c4836')
    for _ in range(900):
        x, y = r.integers(2, w - 4), r.integers(2, h - 4)
        if m[y:y + 2, x:x + 3].all(): s.a[y, x:x + 2, :3] = rgb('a87c58' if _ % 3 else '5c3c30')
    c = P(0, .6); plaza = np.hypot((s.x - c[0]) / 70, (s.y - c[1]) / 50) < 1; st = S(w, h, 0, 0); stones(st, 0, 0, w, h, 18, 10, '9890a0', '645c74', r, .25, .16); s.a[plaza, :3] = st.a[plaza, :3]; s.a[binary_dilation(plaza, CROSS, 2) & ~plaza, :3] = rgb('4c4058')
    px, py, rx, ry = POND; c = P(px, py); pond = np.hypot((s.x - c[0]) / (rx * 16), (s.y - c[1]) / (ry * 16)) + wob * .008 < 1; s.a[binary_dilation(pond, CROSS, 6) & ~pond, :3] = rgb('a8885c'); s.a[binary_dilation(pond, CROSS, 2) & ~pond, :3] = rgb('5c4838'); s.a[pond, :3] = rgb('4484a8'); s.a[pond & np.roll(~pond, 6, 0), :3] = rgb('30648c'); d = np.hypot((s.x - c[0]) / (rx * 16), (s.y - c[1]) / (ry * 16)); s.a[pond & (np.abs(d - .66) < .025) & (np.sin(s.x / 9) > -.1), :3] = rgb('a8e0f0')
    c = P(RIDE[0], RIDE[1] - .2); k = np.hypot((s.x - c[0]) / 50, (s.y - c[1]) / 27) < 1; s.a[binary_dilation(k, CROSS, 3) & ~k, :3] = rgb('4c4058'); s.a[k, :3] = st.a[k, :3]
    x0, y0, yw, yh = YARD; (X0, Y0), (X1, Y1) = P(x0, y0), P(x0 + yw, y0 + yh); X, Y = np.meshgrid(np.arange(w) // 2 * 2, np.arange(h) // 2 * 2); wq = wob[Y, X]  # 훈련장: 다져진 모래밭, 돌 테두리, 대련 자리의 흰 금
    dx, dy = np.maximum(X0 + 22 - X, X - X1 + 22).clip(0), np.maximum(Y0 + 22 - Y, Y - Y1 + 22).clip(0); yard = np.hypot(dx, dy) + wq * .35 < 22
    s.a[binary_dilation(yard, CROSS, 4) & ~yard, :3] = rgb('3c5c40'); s.a[binary_dilation(yard, CROSS, 2) & ~yard, :3] = rgb('5c3c30'); s.a[yard, :3] = rgb('b48c5c'); z = gaussian_filter(r.random((h, w)), 6)[Y, X]
    s.a[yard & (z > np.quantile(z, .7)), :3] = rgb('a67e50'); s.a[yard & (z < np.quantile(z, .2)), :3] = rgb('c09a68'); s.a[yard & np.roll(~yard, 4, 0), :3] = rgb('8c6440')
    for _ in range(1500):
        x, y = r.integers(2, w - 4), r.integers(2, h - 4)
        if yard[y:y + 2, x:x + 3].all(): s.a[y, x:x + 1 + _ % 2, :3] = rgb(['d8b480', '8c6440', '967048'][_ % 3])
    chalk = np.zeros((h, w), bool); wear_ = gaussian_filter(r.random((h, w)), 2); wear_ = wear_ > np.quantile(wear_, .22)
    for cx, cy, rr, n in ((0, 16.2, 62, 2), (-8.6, 17.2, 44, 1), (8.6, 17.6, 44, 1), (0, 23.4, 40, 1)):
        c = P(cx, cy); d = np.hypot(s.x - c[0], (s.y - c[1]) / .72)
        for i in range(n): chalk |= np.abs(d - rr + i * 7) < 1.3 - i * .5
    for a in range(4): u, v = P(8.6, 14.2 + a * 1.7); chalk |= (np.abs(s.y - v) < 1) & (np.abs(s.x - u) < 8)
    s.a[chalk & yard & wear_, :3] = rgb('f0dcb0')
    g = binary_dilation(m | pond | k | plaza | yard, iterations=9)
    for _ in range(360):
        x, y = r.integers(4, w - 8), r.integers(4, h - 8)
        if g[y, x]: continue
        a = bits([TUFT, TUFT, BLOOM, TUFT, TALL][_ % 5], {'A': '7ab060', 'b': '3c6444', 'F': ['ff9cb8', 'fff4dc', 'ffe27a'][_ % 3], 'Y': 'ffe27a'}).a; on = a[..., 3] > 0; yy, xx = np.nonzero(on)
        for v, u in zip(yy, xx):
            if 0 <= y + v - 17 < h and 0 <= x + u - 10 < w: s.a[y + v - 17, x + u - 10, :3] = a[v, u, :3]
    return s
# ---------------- 창틀: 어두운 자줏빛 판에 쇠 모서리 (3배로 저장) ----------------
def frame(w, h, body, edge, corner=None, hi=None, inner=None, c=5):
    s = S(w, h, 0, 0); s.a[...] = [*rgb(INK), 255]; s.a[1:h - 1, 1:w - 1, :3] = rgb(edge); s.a[2:h - 2, 2:w - 2, :3] = rgb(inner or INK); s.a[3:h - 3, 3:w - 3, :3] = rgb(body)
    if hi: s.a[3, 3:w - 3, :3] = rgb(hi)
    for x, y in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)): s.a[y, x] = 0
    if corner:
        for fx in (0, 1):
            for fy in (0, 1):
                for a in range(1, c + 1):
                    for b in range(1, c + 1):
                        if a <= 2 or b <= 2:
                            X, Y = (w - 1 - a if fx else a), (h - 1 - b if fy else b); s.a[Y, X] = [*(rgb(corner) if not (a == 1 or b == 1) else lite(rgb(corner), .45) if not fy else dark(rgb(corner), .1)), 255]
                for a in range(1, c + 2): X, Y = (w - 1 - a if fx else a), (h - 2 - c if fy else c + 1); s.a[Y, X, :3] = rgb(INK) if a <= 2 else s.a[Y, X, :3]; X, Y = (w - 2 - c if fx else c + 1), (h - 1 - a if fy else a); s.a[Y, X, :3] = rgb(INK) if a <= 2 else s.a[Y, X, :3]
    return s
def button(face, lip, hi, down=False):
    s = S(20, 20, 0, 0); y = 2 if down else 0; s.a[y:, :] = [*rgb(INK), 255]; s.a[y + 1:19, 1:19, :3] = rgb(lip); s.a[y + 1:16 + y // 2, 1:19, :3] = rgb(hi); s.a[y + 2:16 + y // 2, 2:19, :3] = dark(rgb(face), .22); s.a[y + 2:15 + y // 2, 2:18, :3] = rgb(face)
    for a, b in ((0, y), (19, y), (0, 19), (19, 19)): s.a[b, a] = 0
    return s
def skins():
    h = lambda a, b, k: hexof(mix(rgb(a), rgb(b), k)); steel = '8c9cc0'
    kinds = {'btn': ('6c5068', '3c2840', 'a08098'), 'red': ('b83c4c', '6c1c34', 'f08080'), 'sun': ('e08c30', '8c4420', 'ffd078'), 'blue': ('3c74c0', '1c3c7c', '88c0f8'), 'grape': ('7c50b8', '40246c', 'c09cf0'), 'gold': ('d8a030', '84501c', 'ffe48c'), 'mint': ('3c9880', '1c5458', '8ce0c0'), 'gray': ('5c5470', '302844', '9088a8'), 'sel': ('e8e0f0', '8c7ca0', 'ffffff')}
    o = {'panel': frame(32, 32, '42293c', '6c4c5c', steel, '54384a', c=6), 'card': frame(24, 24, '54384c', '7c5c6c', None, '66465a'), 'note': frame(24, 24, '4a3044', '7c5c6c', None, '5c3e54'), 'dark': frame(24, 24, '261a30', '5c4a68', steel, c=4), 'tip': frame(20, 20, '2c1c34', 'b0a0c0', None), 'slot': frame(20, 20, '32202f', '6c4c5c', None, '241624'), 'glasscard': frame(32, 32, '42293c', '8c6c7c', steel, '54384a', c=6), 'btn_x': button('4c4050', '302834', '645868'), 'bar': frame(20, 12, '1c1424', '8c84a0', None)}
    for n, l in kinds.items(): o[n] = button(*l); o[n + '_h'] = button(*(h(x, 'ffffff', .16) for x in l)); o[n + '_p'] = button(h(l[0], l[1], .3), l[1], h(l[2], l[0], .5), True)
    return o
