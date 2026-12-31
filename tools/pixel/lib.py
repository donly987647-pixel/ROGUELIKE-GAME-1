"""도트 그림 도구. 모양을 채우면 빛과 외곽선이 저절로 붙는다."""
import colorsys, math
import numpy as np
from scipy.ndimage import distance_transform_edt as edt, uniform_filter, binary_dilation

INK = '4a2036'
def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
def mix(a, b, k): return rgb(a) * (1 - k) + rgb(b) * k if isinstance(a, str) else a * (1 - k) + b * k
_r = {}
def ramp(h):  # 어두운 쪽은 보라, 밝은 쪽은 노랑으로 기운 다섯 단계
    if h not in _r:
        c = rgb(h)
        _r[h] = [mix(c, rgb('3a1440'), .62), mix(c, rgb('6a2458'), .32), c, mix(c, rgb('fff2c0'), .34), mix(c, rgb('fffdf0'), .68)]
    return _r[h]

class S:
    def __init__(s, w, h, ox=None, oy=None):
        s.w, s.h = w, h
        s.a = np.zeros((h, w, 4))
        y, x = np.mgrid[0:h, 0:w]
        s.ox, s.oy = (w / 2 if ox is None else ox), (h - 2 if oy is None else oy)
        s.x, s.y = x + .5 - s.ox, y + .5 - s.oy
        s.sq, s.up, s.tilt = 0, 0, 0   # 눌림, 뜬 높이, 기울기
    # ---- 모양 (가운데 아래가 원점, 위가 음수)
    def _xy(s):
        x, y = s.x, s.y + s.up
        if s.tilt:
            c, n = math.cos(s.tilt), math.sin(s.tilt)
            x, y = x * c + y * n, -x * n + y * c
        return x / (1 + s.sq), y / (1 - s.sq)
    def el(s, x, y, rx, ry=None, rot=0):
        ry = rx if ry is None else ry
        X, Y = s._xy(); X = X - x; Y = Y - y
        if rot: c, n = math.cos(rot), math.sin(rot); X, Y = X * c + Y * n, -X * n + Y * c
        return (X / rx) ** 2 + (Y / ry) ** 2 <= 1
    def rect(s, x0, y0, x1, y1, r=0):
        X, Y = s._xy(); cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        dx = np.maximum(abs(X - cx) - (abs(x1 - x0) / 2 - r), 0); dy = np.maximum(abs(Y - cy) - (abs(y1 - y0) / 2 - r), 0)
        return dx ** 2 + dy ** 2 <= (r ** 2 if r else 1e-9)
    def poly(s, *p):
        X, Y = s._xy(); m = np.zeros(X.shape, bool); n = len(p)
        for i in range(n):
            (x0, y0), (x1, y1) = p[i], p[(i + 1) % n]
            if y0 == y1: continue
            m ^= ((y0 > Y) != (y1 > Y)) & (X < (x1 - x0) * (Y - y0) / (y1 - y0) + x0)
        return m
    def line(s, t, *p):  # 굵은 선
        X, Y = s._xy(); m = np.zeros(X.shape, bool)
        for (x0, y0), (x1, y1) in zip(p, p[1:]):
            dx, dy = x1 - x0, y1 - y0; l = dx * dx + dy * dy or 1
            u = np.clip(((X - x0) * dx + (Y - y0) * dy) / l, 0, 1)
            m |= (X - x0 - u * dx) ** 2 + (Y - y0 - u * dy) ** 2 <= (t / 2) ** 2
        return m
    def ring(s, x, y, r, t, ry=None): return s.el(x, y, r, ry) & ~s.el(x, y, r - t, (ry or r) - t)
    def star(s, x, y, r, n=5, k=.45, rot=0):
        return s.poly(*[(x + math.sin(rot + math.pi * i / n) * r * (1 if i % 2 == 0 else k), y - math.cos(rot + math.pi * i / n) * r * (1 if i % 2 == 0 else k)) for i in range(2 * n)])
    def heart(s, x, y, r): return s.el(x - r * .5, y - r * .25, r * .56) | s.el(x + r * .5, y - r * .25, r * .56) | s.poly((x - r, y), (x + r, y), (x, y + r * 1.05))
    # ---- 칠하기
    def fill(s, m, col, flat=False, gloss=False, edge=True, deep=99, lift=0):
        if not m.any(): return m
        R = ramp(col); on = s.a[..., 3] > 0
        if flat: s.a[m, :3] = R[2 + lift]
        else:
            pad = np.pad(m, 3); d = edt(pad); d = np.minimum(d, deep); k = max(1.5, d.max())
            hgt = np.sqrt(np.clip(1 - (1 - d / k) ** 2, 0, 1)) * k * .9
            hgt = uniform_filter(hgt, 3); gy, gx = np.gradient(hgt)
            l = (.55 * gx + .85 * gy + .62) / np.sqrt(gx ** 2 + gy ** 2 + 1); l = l[3:-3, 3:-3]
            i = np.digitize(l, [.02, .42, .82, 1.02]); i = np.clip(i + lift, 0, 4)
            s.a[m, :3] = np.array(R)[i[m]]
        s.a[m, 3] = 255
        if edge:  # 다른 모양 위에 얹힌 가장자리
            out = on & ~m
            e = m & binary_dilation(out)
            s.a[e, :3] = R[0]
        if gloss:
            ys, xs = np.nonzero(m); w, h = np.ptp(xs) + 1, np.ptp(ys) + 1
            gx0, gy0 = xs.min() + max(1, round(w * .22)), ys.min() + max(1, round(h * .18))
            for dx, dy in ((0, 0), (1, 0), (0, 1)) + (((2, 0), (0, 2), (1, 1)) if min(w, h) > 12 else ()): s.px(gx0 + dx, gy0 + dy, 'ffffff', m)
        return m
    def px(s, x, y, col, m=None):  # 화면 좌표
        x, y = int(x), int(y)
        if 0 <= x < s.w and 0 <= y < s.h and (m is None or m[y, x]): s.a[y, x] = [*rgb(col), 255]
    def dot(s, x, y, col, w=1, h=1):  # 몸 좌표의 점
        X = (x * (1 + s.sq)); Y = y * (1 - s.sq)
        if s.tilt: c, n = math.cos(s.tilt), math.sin(s.tilt); X, Y = X * c - Y * n, X * n + Y * c
        x0, y0 = round(X + s.ox - w / 2), round(Y - s.up + s.oy - h / 2)
        for i in range(w):
            for j in range(h): s.px(x0 + i, y0 + j, col)
    def tone(s, m, col, k):  m = m & (s.a[..., 3] > 0); s.a[m, :3] = s.a[m, :3] * (1 - k) + rgb(col) * k
    def outline(s, col=INK, thick=1):
        on = s.a[..., 3] > 0
        for _ in range(thick): o = binary_dilation(on) & ~on; s.a[o] = [*rgb(col), 255]; on |= o
        return s
    # ---- 얼굴
    def eyes(s, x, y, gap, kind='o', h=3, w=2, col='3a1830', blush='ff8fa8', white=False):
        for k in (-1, 1):
            X = x + gap * k
            if white and kind != 'x': s.dot(X, y, 'fff6ea', w + 2, h + 1)
            if kind == 'o': s.dot(X, y, col, w, h); s.dot(X - (w - 1) / 2, y - (h - 1) / 2, 'ffffff')
            elif kind == '-': s.dot(X, y, col, w + 1, 1)
            elif kind == '^': s.dot(X, y - 1, col, 1, 1); s.dot(X - 1, y, col); s.dot(X + 1, y, col)
            elif kind == '!': s.dot(X, y, col, w, h); s.dot(X, y + .5, 'ffd24a', 1, 1); s.dot(X - k * .5, y - h / 2 - .5, col, w + 1, 1); s.dot(X + k * 1.5, y - h / 2 - 1.5, col, 1, 1)
            elif kind == 'x':
                for i in (-1, 0, 1): s.dot(X + i, y + (0 if i == -k * 1 else (1 if i == 0 else 0)) + (abs(i) and 0), col)
                s.dot(X + k, y - 1, col); s.dot(X + k, y + 1, col); s.dot(X - k * 0, y, col)
            if blush: s.dot(X + k * 2.6, y + h / 2 + 1, blush, 2, 1)
    def mouth(s, x, y, kind='u', col='3a1830'):
        if kind == 'u': s.dot(x - 1, y, col); s.dot(x, y + 1, col); s.dot(x + 1, y, col)
        elif kind == 'o': s.dot(x, y + .5, col, 2, 2)
        elif kind == 'D': s.dot(x, y, col, 5, 1); s.dot(x, y + 1, 'd84a5a', 3, 1); s.dot(x - 2, y + 1, col); s.dot(x + 2, y + 1, col); s.dot(x, y + 2, col, 3, 1)
        elif kind == 'n': s.dot(x, y, col, 3, 1); s.dot(x - 2, y + 1, col); s.dot(x + 2, y + 1, col)
    def bits(s, m, cols, n, seed=1):  # 스프링클
        r = np.random.default_rng(seed); ys, xs = np.nonzero(m)
        for i in range(n):
            j = r.integers(len(xs)); d = r.integers(2); c = cols[i % len(cols)]
            s.px(xs[j], ys[j], c, m); s.px(xs[j] + d, ys[j] + 1 - d, c, m)
SPR = ['ff5a7a', 'ffd24a', '5ac8fa', '8be06a', 'ffffff']
