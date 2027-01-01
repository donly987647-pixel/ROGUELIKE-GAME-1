"""첫 화면 그림 세 가지: 소풍(하늘과 잔디), 별밤(남색과 달), 푸딩(크림과 캐러멜)"""
import math
from scipy.ndimage import binary_dilation
from lib import *

def sky(s, cols, end):  # 점묘로 부드럽게 이어지는 하늘
    h, w = s.a.shape[:2]; y, x = np.mgrid[0:h, 0:w]; n = len(cols); b4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16
    s.a[..., :3] = np.array([rgb(c) for c in cols])[np.clip((y / end * (n - 1) + b4[y % 4, x % 4]).astype(int), 0, n - 1)]; s.a[..., 3] = 255
def cloud(s, x, y, z, c, shade):
    def m(dy): return s.el(x, y + dy, 40 * z, 9 * z) | s.el(x - 18 * z, y - 5 * z + dy, 17 * z, 12 * z) | s.el(x + 4 * z, y - 12 * z + dy, 19 * z, 16 * z) | s.el(x + 24 * z, y - 4 * z + dy, 13 * z, 9 * z)
    s.fill(m(0), shade, flat=True, edge=False); s.fill(m(-3 * z) & m(0), c, flat=True, edge=False)
def hill(s, top, c, lip=None, k=.5): h, w = s.a.shape[:2]; y = np.mgrid[0:h, 0:w][0]; m = y > top; s.fill(m, c, flat=True, edge=False); e = m & (y < top + 3); s.a[e, :3] = rgb(lip) if lip else mix(c, 'ffffff', k); return m
def putter(s, props):
    h, w = s.a.shape[:2]
    def put(n, X, Y, z=1, tint=None, k=0):
        a, ox, oy = props[n]; a = np.repeat(np.repeat(np.asarray(a, float), z, 0), z, 1); x0, y0 = int(X - ox * z), int(Y - oy * z); q0, q1, l, m = max(0, -y0), min(a.shape[0], h - y0), max(0, -x0), min(a.shape[1], w - x0)
        if q1 <= q0 or m <= l: return
        p = a[q0:q1, l:m]; on = p[..., 3] > 0; s.a[y0 + q0:y0 + q1, x0 + l:x0 + m, :3][on] = p[..., :3][on] if not tint else p[..., :3][on] * (1 - k) + rgb(tint) * k
    return put
def day(w, h, props):  # 맑은 날의 소풍
    s = S(w, h, 0, 0); y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(3); cx = w // 2; g = h - 104 if w > h else 408; put = putter(s, props)
    sky(s, ['7cc8ee', '98d6f2', 'b6e4f4', 'd4f0f2', 'f0f8e4', 'fff6d6'], g - 20)
    for X, Y, z in (((60, 92, 1.1), (560, 70, 1.3), (168, 40, .7), (455, 140, .8), (20, 176, .9), (620, 186, 1)) if w > h else ((50, 60, .9), (318, 40, .8), (30, 250, 1), (330, 272, 1.1))): cloud(s, X, Y, z, 'ffffff', 'd6eef6')
    hill(s, g - 62 - 16 * np.sin(x / 74 + 1) - 5 * np.sin(x / 21), 'b4dccc')
    put('b_gate', cx + (196 if w > h else 92), g - 46, 1, 'd4f0e8', .3)
    hill(s, g - 40 - 12 * np.sin(x / 58 + 3.4), 'a4d89c')
    for n, X, d in (('big2_1', -268, 30), ('big0_2', -214, 42), ('big3_2', -150, 36), ('big2_1', 130, 30), ('big1_0', 286, 34), ('big0_2', 252, 26)) if w > h else (('big0_2', -150, 30), ('big3_2', -104, 40), ('big1_0', 30, 30), ('big2_1', 160, 24)): put(n, cx + X, g - d + 12)
    m = hill(s, g - 14 - 20 * np.exp(-((x - cx) / (w * .34)) ** 2), '8ccc74', 'c8eca0')
    for _ in range(w * h // 900):  # 풀잎
        X, Y = r.integers(w), r.integers(g - 30, h)
        if m[Y, X] and m[max(0, Y - 5), X]: s.px(X, Y, '74b866'); s.px(X + 1, Y - 1, '74b866'); s.px(X - 1, Y - 1, 'a8dc88')
    a, b = (138, 20) if w > h else (118, 22); yy = g - 2; c = s.poly((cx - a + 26, yy - b), (cx + a - 26, yy - b), (cx + a, yy + b), (cx - a, yy + b)); s.fill(c, 'fffdf4', flat=True)  # 체크 돗자리
    u = (x - cx) / (a - 13 + (y - yy) * .65) * 9; v = (y - yy + b) / 8; i = (np.floor(u).astype(int) % 2) + (np.floor(v).astype(int) % 2); s.a[c & (i == 1), :3] = rgb('ffe9a0'); s.a[c & (i == 2), :3] = rgb('ffd25e'); s.a[binary_dilation(c, iterations=2) & ~c, :3] = rgb('5c9a58'); s.a[c & ~s.poly((cx - a + 27, yy - b + 2), (cx + a - 27, yy - b + 2), (cx + a - 4, yy + b - 2), (cx - a + 4, yy + b - 2)), :3] = rgb('fff8dc')
    for _ in range(w // 13):
        X, Y = r.integers(w), r.integers(g - 4, h - 4)
        if abs(X - cx) > a + 8 or Y > yy + b + 14: put(['dec0_1', 'dec0_1', 'dec0_2', 'dec0_0'][r.integers(4)], X, Y)
    return s
def night(w, h, props):  # 달 밝은 밤의 모닥불
    s = S(w, h, 0, 0); y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(5); cx = w // 2; g = h - 104 if w > h else 408; put = putter(s, props)
    sky(s, ['1c2450', '243064', '2e4078', '3c568c', '52749c', '7098a8'], g - 10)
    for _ in range(w * h // 1100):
        X, Y = r.integers(w), r.integers(int(g * .8)); c = ['fff4c8', 'c8dcff', '8ca8d8'][r.integers(3)]; s.px(X, Y, c)
        if r.random() < .16: [s.px(X + p, Y + q, '8ca8d8') for p, q in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    mx, my, mr = (cx + 184, 92, 54) if w > h else (cx + 88, 274, 52)
    for k, al in ((1.55, .07), (1.3, .1), (1.14, .14)): d = s.el(mx, my, mr * k); s.a[d, :3] = s.a[d, :3] * (1 - al) + rgb('ffe8a0') * al
    s.fill(s.el(mx, my, mr), 'ffe08a', edge=False, deep=14)
    for p, q, z in ((-20, -16, 9), (18, -24, 6), (8, 10, 12), (-28, 18, 6), (30, 12, 5), (-6, 34, 5)): e = s.el(mx + p, my + q, z, z * .9); s.fill(e, 'eab858', flat=True, edge=False); s.fill(e & s.el(mx + p + 1, my + q + 2, z, z * .9), 'f6cc70', flat=True, edge=False)
    for X, Y, z in (((90, 120, 1.1), (590, 150, 1), (300, 190, .7)) if w > h else ((40, 262, .8), (320, 320, .9))): cloud(s, X, Y, z, '6484b0', '50709c')
    hill(s, g - 60 - 15 * np.sin(x / 70 + 2) - 5 * np.sin(x / 23), '3a5a86', '5478a0')
    put('b_gate', cx - (188 if w > h else 98), g - 44, 1, '3c5088', .42)
    hill(s, g - 38 - 11 * np.sin(x / 55 + 4), '2f5c74', '4c8490')
    for n, X, d in (('big0_2', -276, 30), ('big3_2', -116, 30), ('big0_2', 120, 32), ('big0_2', 168, 24), ('big3_0', 250, 30), ('big0_2', 292, 20)) if w > h else (('big0_2', -160, 20), ('big0_2', 40, 32), ('big3_0', 108, 26), ('big0_2', 158, 20)): put(n, cx + X, g - d + 8, 1, '28406c', .5)
    hill(s, g - 14 - 18 * np.exp(-((x - cx) / (w * .36)) ** 2), '2c6660', '4c9080')
    for k, al in ((1, .16), (.72, .2), (.45, .26)): d = s.el(cx, g + 2, 170 * k, 40 * k) & (y > g - 34); s.a[d, :3] = s.a[d, :3] * (1 - al) + rgb('ffc060') * al
    for _ in range(w // 12):
        X, Y = r.integers(w), r.integers(g - 2, h - 4); put(['dec0_0', 'dec0_1', 'dec0_2'][r.integers(3)], X, Y, 1, '1c4450', .25 if abs(X - cx) < 150 else .5)
    for p, q in ((-15, 1), (15, 1), (-9, 5), (9, 5), (0, 7)): s.fill(s.el(cx + p, g + q, 6, 4.4), 'a8a4b8', deep=4)
    for p in (-1, 1): s.fill(s.line(6, (cx - 13 * p, g - 1), (cx + 11 * p, g - 9)), 'a06a40', deep=3)
    return s
def pudding(w, h, props):  # 커다란 푸딩 위의 용사. 배경은 크림 한 가지
    s = S(w, h, 0, 0); y, x = np.mgrid[0:h, 0:w]; cx = w // 2; g = h - 90 if w > h else 430
    s.a[..., 3] = 255; s.a[..., :3] = rgb('fff3d6'); q = ((x + y) // 20 % 2 == 0) ; s.a[q, :3] = rgb('ffeec8')
    t = h * .8 if w > h else 452; m = y > t + 5 * np.sin(x / 26); s.a[m, :3] = rgb('b8e2d0'); s.a[m & (y < t + 5 * np.sin(x / 26) + 4), :3] = rgb('dff4e8'); s.a[m & ((x // 18 + y // 18) % 2 == 0) & (y > t + 12), :3] = rgb('acdac6')
    s.a[s.el(cx, g + 8, 158, 22), :3] = rgb('94c8b4'); s.fill(s.el(cx, g, 150, 20), 'ffffff', deep=12); s.fill(s.el(cx, g - 4, 118, 13), 'dce8f4', flat=True, edge=False)
    H = 96 if w > h else 112; top, bot = 66, 96; body = s.poly((cx - top, g - H), (cx + top, g - H), (cx + bot, g - 12), (cx - bot, g - 12)) | s.el(cx, g - 12, bot, 12); s.fill(body, 'ffd468', deep=30)
    cap = s.el(cx, g - H, top + 2, 13); drip = cap | (s.rect(cx - 66, g - H, cx + 66, g - H + 9))
    for i, d in enumerate((20, 34, 16, 40, 24, 15, 31, 19)): X = cx - 63 + i * 18; drip |= s.rect(X - 8, g - H, X + 8, g - H + d, 8)
    wide = s.poly((cx - top - 2, g - H - 14), (cx + top + 2, g - H - 14), (cx + bot, g - 12), (cx - bot, g - 12)); s.fill(drip & wide, 'b8682c', deep=9); s.fill(s.el(cx, g - H, top - 3, 10), 'd08840', flat=True, edge=False); s.fill(s.el(cx - 22, g - H - 3, 24, 3), 'eab070', flat=True, edge=False)
    for X, Y, rx, ry in ((-74, -44, 4, 15), (-69, -66, 3, 4)): s.fill(s.el(cx + X, g + Y, rx, ry, .18), 'fff6cc', flat=True, edge=False)
    for k in (-1, 1): s.fill(s.el(cx + k * 24, g - 46, 4.6, 6.4), '5a3028', flat=True, edge=False); s.fill(s.el(cx + k * 24 - 1.4, g - 48.6, 1.7, 2.2), 'ffffff', flat=True, edge=False); s.fill(s.el(cx + k * 41, g - 36, 8, 4.4), 'ffb060', flat=True, edge=False)
    mo = s.ring(cx, g - 42, 6.4, 2.2, 5) & (y > g - 42); s.fill(mo, '5a3028', flat=True, edge=False)
    return s
LOOK = {'day': day, 'night': night, 'pudding': pudding}
