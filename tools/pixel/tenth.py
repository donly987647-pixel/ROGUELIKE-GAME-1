"""첫 화면 그림: 맑은 하늘과 쿠키 길"""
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
        s.a[y0 + q0:y0 + q1, x0 + l:x0 + m, 3][on] = 255
    return put
def day(w, h, props):
    s = S(w, h, 0, 0); y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(3); cx = w // 2; g = h - 104 if w > h else 408; put = putter(s, props)
    sky(s, ['7cc8ee', '98d6f2', 'b6e4f4', 'd4f0f2', 'f0f8e4', 'fff6d6'], g - 20)
    for X, Y, z in (((60, 92, 1.1), (560, 70, 1.3), (168, 40, .7), (455, 140, .8), (20, 176, .9), (620, 186, 1)) if w > h else ((50, 60, .9), (318, 40, .8), (30, 250, 1), (330, 272, 1.1))): cloud(s, X, Y, z, 'ffffff', 'd6eef6')
    hill(s, g - 62 - 16 * np.sin(x / 74 + 1) - 5 * np.sin(x / 21), 'b4dccc')
    put('b_gate', cx + (-216 if w > h else 96), g - 46, 1, 'd4f0e8', .3)
    hill(s, g - 40 - 12 * np.sin(x / 58 + 3.4), 'a4d89c')
    for n, X, d in (('big2_1', -268, 30), ('big0_2', -214, 42), ('big3_2', -150, 36), ('big2_1', 60, 34), ('big1_0', 276, 34), ('big0_2', 180, 30)) if w > h else (('big0_2', -150, 30), ('big3_2', -104, 40), ('big1_0', 30, 30), ('big2_1', 160, 24)): put(n, cx + X, g - d + 12)
    m = hill(s, g - 14 - 20 * np.exp(-((x - cx) / (w * .34)) ** 2), '8ccc74', 'c8eca0')
    for _ in range(w * h // 900):  # 풀잎
        X, Y = r.integers(w), r.integers(g - 30, h)
        if m[Y, X] and m[max(0, Y - 5), X]: s.px(X, Y, '74b866'); s.px(X + 1, Y - 1, '74b866'); s.px(X - 1, Y - 1, 'a8dc88')
    top, bot = g - 13 + 3 * np.sin(x / 19), g + 20 + 3 * np.sin(x / 23 + 1); way = (y > top) & (y < bot); s.a[way, :3] = rgb('f8dca4')  # 쿠키 길
    s.a[way & (((y - g) % 11 == 0) | ((x + ((y - g) // 11 % 2) * 12) % 24 == 0)), :3] = rgb('ecc484'); s.a[way & (y < top + 2), :3] = rgb('fff0cc'); s.a[binary_dilation(way, iterations=2) & ~way, :3] = rgb('b87c48')
    for _ in range(w // 13):
        X, Y = r.integers(w), r.integers(g - 4, h - 4)
        if Y > g + 36: put(['dec0_1', 'dec0_1', 'dec0_2', 'dec0_0'][r.integers(4)], X, Y)
    return s

# 첫 화면의 흐르는 풍경: 옆으로 이어 붙여도 끊기지 않는 띠들 (scripts/opening.gd가 저마다 다른 빠르기로 민다)
def wave(x, w, *l): return sum(a * np.sin(2 * math.pi * k * x / w + p) for k, a, p in l)
def loop(put, w):  # 가장자리에 걸친 것은 반대쪽에도 그린다
    def f(n, X, Y, *o): [put(n, X + d, Y, *o) for d in (-w, 0, w)]
    return f
def strip(kind, props):
    w = 640; h = {'cloud': 190, 'far': 130, 'mid': 110, 'road': 330, 'near': 60}[kind]
    s = S(w, h, 0, 0); y, x = np.mgrid[0:h, 0:w]; r = np.random.default_rng(7); put = loop(putter(s, props), w)
    if kind == 'cloud':
        for X, Y, z in ((70, 60, 1.1), (210, 130, .7), (330, 50, .9), (455, 110, 1), (565, 40, .7)): cloud(s, X, Y, z, 'ffffff', 'd6eef6')
    if kind == 'far':
        hill(s, 92 + wave(x, w, (2, 12, 1), (5, 5, 2)), 'b4dccc')
        put('b_gate', 150, 104, 1, 'd4f0e8', .3); put('big0_2', 430, 98, 1, 'c4e4d8', .45); put('big2_0', 470, 100, 1, 'c4e4d8', .45); put('big1_0', 560, 100, 1, 'c4e4d8', .45)
        s.fill(y > 104 + wave(x, w, (3, 6, .5)), 'b4dccc', flat=True, edge=False)
    if kind == 'mid':
        m = hill(s, 74 + wave(x, w, (2, 10, 3.4), (4, 5, .7)), 'a4d89c')
        for n, X, Y in (('big2_1', 40, 92), ('big0_2', 92, 100), ('big3_2', 190, 90), ('big1_0', 262, 98), ('big2_2', 330, 92), ('big0_1', 402, 100), ('big3_1', 470, 94), ('big1_2', 530, 98), ('big2_1', 596, 90)): put(n, X, Y)
    if kind == 'road':  # 길의 가운데가 30줄에 온다
        g = 30; m = hill(s, 10 + wave(x, w, (3, 3, 1)), '8ccc74', 'c8eca0')
        for _ in range(w * h // 900):
            X, Y = int(r.integers(w)), int(r.integers(8, h))
            if m[Y, X] and m[max(0, Y - 5), X]: s.px(X, Y, '74b866'); s.px((X + 1) % w, Y - 1, '74b866'); s.px(X - 1, Y - 1, 'a8dc88')
        top, bot = g - 13 + wave(x, w, (5, 3, 0)), g + 20 + wave(x, w, (4, 3, 1)); way = (y > top) & (y < bot); s.a[way, :3] = rgb('f8dca4')
        s.a[way & (((y - g) % 11 == 0) | ((x + ((y - g) // 11 % 2) * 10) % 20 == 0)), :3] = rgb('ecc484'); s.a[way & (y < top + 2), :3] = rgb('fff0cc'); s.a[binary_dilation(way, iterations=2) & ~way, :3] = rgb('b87c48')
        for _ in range(w // 7):
            X, Y = int(r.integers(w)), int(r.integers(g + 38, h - 4)); put(['dec0_1', 'dec0_1', 'dec0_2', 'dec0_0'][r.integers(4)], X, Y)
    return s
