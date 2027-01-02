"""제목 '줍줍용사': 카라멜을 굳힌 도톰한 글자에 크림이 흘러내린다. 글자마다 따로 찍어 게임에서 하나씩 떨어뜨린다 (Ui.logo)"""
import numpy as np
from scipy.ndimage import binary_dilation, binary_fill_holes
from lib import *
GW, GH, PAD, DEEP = 40, 46, 4, 5
def box(m, x0, y0, x1, y1): m[y0:y1, x0:x1] = True
def slab(m, a, b, t):  # 굵기 t의 비스듬한 획. 한 줄씩 밀어 계단이 고르다
    (x0, y0), (x1, y1) = a, b
    for y in range(y0, y1):
        x = round(x0 + (x1 - x0) * (y - y0) / max(1, y1 - 1 - y0)); m[y, max(0, x):x + t] = True
def ring(m, cx, cy, rx, ry, hx, hy):
    yy, xx = np.mgrid[:GH, :GW]; d = lambda a, b: (abs(xx - cx + .5) / a) ** 2.6 + (abs(yy - cy + .5) / b) ** 2.6
    m |= (d(rx, ry) <= 1); m &= ~(d(hx, hy) <= 1)
def glyph(k):
    m = np.zeros((GH, GW), bool)
    if k == 'jup':
        box(m, 4, 0, 36, 6); slab(m, (16, 6), (1, 18), 7); slab(m, (17, 6), (32, 18), 7)
        box(m, 0, 21, 40, 27); box(m, 17, 27, 23, 31)
        box(m, 4, 29, 10, 46); box(m, 30, 29, 36, 46); box(m, 10, 33, 30, 37); box(m, 10, 41, 30, 46)
    elif k == 'yong':
        ring(m, 20, 8, 16, 8, 10, 3); box(m, 11, 15, 17, 22); box(m, 23, 15, 29, 22); box(m, 0, 21, 40, 27)
        n = np.zeros_like(m); ring(n, 20, 38, 17, 8.4, 11, 3.2); m |= n
    else:
        slab(m, (9, 2), (0, 44), 7); slab(m, (9, 14), (17, 44), 7); box(m, 9, 0, 16, 14)
        box(m, 27, 0, 34, 46); box(m, 34, 18, 40, 25)
    # 획의 바깥 모서리를 한 칸씩 깎아 둥글게
    p = np.pad(m, 1); up, dn, lf, rt = p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]
    return m & ~((~up | ~dn) & (~lf | ~rt))
def letter(k, seed):
    m0 = glyph(k); w, h = GW + PAD * 2, GH + PAD * 2 + DEEP; s = S(w, h, w // 2, h // 2); a = s.a
    m = np.zeros((h, w), bool); m[PAD:PAD + GH, PAD:PAD + GW] = m0
    solid = m.copy()
    for d in range(1, DEEP + 1):  # 글자 안쪽의 틈은 얕게, 맨 아래는 도톰하게
        r = np.roll(m, d, 0)
        solid |= r if d < 3 else r & ~(np.cumsum(m[::-1], 0)[::-1] > 0)
    sq = np.ones((3, 3), bool); cr = np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], bool)
    rim = binary_dilation(binary_dilation(solid, sq), cr); edge = binary_dilation(solid, cr)
    a[binary_fill_holes(rim)] = [*rgb('2a1838'), 255]; a[edge] = [*rgb('3c2148'), 255]
    side = solid & ~m
    for y in range(h):
        for x in range(w):
            if side[y, x]: a[y, x, :3] = rgb('8c3c20' if y and m[y - 1, x] else 'a84c24' if y > 1 and (m[y - 2, x] or m[y - 3, x]) else '74301f'); a[y, x, 3] = 255
    band = [(0, 'fff0a0'), (.22, 'ffdc5c'), (.5, 'ffbe38'), (.74, 'fb9a2c'), (1, 'ec7a26')]
    for y in range(h):
        t = np.clip((y - PAD) / GH, 0, 1); i = max(j for j in range(len(band)) if band[j][0] <= t); i = min(i, len(band) - 2)
        u = (t - band[i][0]) / (band[i + 1][0] - band[i][0]); u = round(u * 3) / 3
        c = mix(rgb(band[i][1]), rgb(band[i + 1][1]), u)
        for x in range(w):
            if not m[y, x]: continue
            q = c
            if not m[y, x - 1] or not m[y - 1, x]: q = mix(c, rgb('fff8d8'), .6)
            elif not m[y, x + 1] or not m[y + 1, x]: q = mix(c, rgb('b04820'), .45)
            a[y, x] = [*np.round(q).astype(int), 255]
    # 크림: 기둥마다 맨 위 획의 윗머리에서 물결치며 흘러내린다
    wave = [3, 3, 4, 6, 7, 7, 6, 4, 3, 3, 4, 5, 5, 4]
    for x in range(w):
        ys = np.nonzero(m[:, x])[0]
        if not len(ys) or ys[0] > PAD + 8: continue
        y0 = ys[0]; run = 1
        while m[y0 + run, x]: run += 1
        n = min(wave[(x + seed * 5) % len(wave)], run - 1)
        if run < 4: continue
        for d in range(n): a[y0 + d, x, :3] = rgb('fffaf0' if d < n - 1 or d < 2 else 'f4d8c0')
        if n < run: a[y0 + n, x, :3] = rgb('d8802c')
    rs = np.random.RandomState(seed + 3)  # 크림 위의 스프링클
    spots = [(y, x) for y in range(PAD + 1, PAD + 5) for x in range(PAD + 2, w - PAD - 3) if (a[y, x:x + 2, :3] == rgb('fffaf0')).all() and (a[y + 1, x:x + 2, :3] == rgb('fffaf0')).all()]
    last = -9
    for y, x in sorted((spots[i] for i in rs.permutation(len(spots))[:24]), key=lambda p: p[1]):
        if x - last < 6: continue
        last = x; c = ['58c8f0', '7adc78', 'ff6e70', 'a884f0'][(x // 6 + seed) % 4]; a[y, x:x + 2, :3] = rgb(c)
    return s
def blade():  # 글자 뒤를 가로지르는 사탕 검 (왼쪽이 손잡이)
    w, h = 232, 30; s = S(w, h, w // 2, h // 2); a = s.a; cy = 14
    def bar(x0, x1, half, cs):
        for x in range(x0, x1):
            hf = half(x) if callable(half) else half
            for y in range(cy - hf, cy + hf + 1): a[y, x] = [*rgb(cs[min(len(cs) - 1, int((y - cy + hf) / (2 * hf + 1) * len(cs)))]), 255]
    bar(40, 228, lambda x: 6 if x < 214 else max(0, 6 - (x - 213) // 2), ['ffffff', 'e8f6ff', 'bfe2ff', '8cc4f4', '5c98e0'])
    for x in range(46, 212): a[cy, x, :3] = rgb('6aa6e8'); a[cy + 1, x, :3] = rgb('d8efff')
    for x in range(60, 212, 24): a[cy - 5:cy - 2, x:x + 5, :3] = 255
    bar(14, 36, 3, ['b86a3c', '8c4828', '6a3220'])
    for x in range(16, 35, 5): a[cy - 3:cy + 4, x:x + 2, :3] = rgb('ffd25c')
    bar(34, 41, 12, ['fff0a0', 'ffd24a', 'f0a82c', 'c87820'])
    yy, xx = np.mgrid[:h, :w]
    for (x, r, c) in ((9, 7, 'f0a82c'), (9, 5, 'ff6460'), (8, 2, 'ffc0b0')): a[(xx - x) ** 2 + (yy - cy + (1 if r == 2 else 0)) ** 2 <= r * r + 1] = [*rgb(c), 255]
    m = a[..., 3] > 0; o = binary_dilation(m, np.ones((3, 3), bool)) & ~m; a[o] = [*rgb('2a1838'), 255]
    return s
def ribbon():  # 작은 제목의 리본. 가운데 칸은 이어 붙인다: 왼쪽 24, 가운데 8, 오른쪽 24
    w, h = 56, 24; s = S(w, h, w // 2, h // 2); a = s.a; ink = [*rgb('2a1838'), 255]
    def r(x0, y0, x1, y1, c): a[y0:y1, x0:x1] = [*rgb(c), 255]
    for f in (0, 1):
        g = (lambda x0, x1: (x0, x1)) if not f else (lambda x0, x1: (w - x1, w - x0))
        x0, x1 = g(0, 16); r(x0, 7, x1, 24, '2a1838'); x0, x1 = g(1, 15); r(x0, 8, x1, 23, 'c0402e'); x0, x1 = g(1, 15); r(x0, 8, x1, 10, 'e0604a')
        for i in range(8):
            x0, x1 = g(0, 7 - abs(i - 3.5).__floor__() - 1 + 0); a[12 + i, x0:x1] = 0
            e = 7 - abs(i - 3.5).__floor__() - 1; a[12 + i, e if not f else w - 1 - e] = ink
        x0, x1 = g(10, 16); r(x0, 18, x1, 23, '7a2030')
    r(8, 0, w - 8, 20, '2a1838'); r(9, 1, w - 9, 19, 'e4503c'); r(9, 1, w - 9, 3, 'ff8a68'); r(9, 16, w - 9, 19, 'b8342e')
    for x in range(10, w - 10, 4): r(x, 4, x + 2, 5, 'ffd88a'); r(x, 14, x + 2, 15, 'ffd88a')
    return s
def sheets(add):
    for i, k in enumerate(('jup', 'jup', 'yong', 'sa')): add('logo_%d' % i, letter(k, i))
    add('logo_sword', blade()); add('logo_ribbon', ribbon())
if __name__ == '__main__':
    from PIL import Image
    im = Image.new('RGBA', (300, 110), (70, 110, 80, 255)); d = {}
    sheets(lambda n, s: d.__setitem__(n, Image.fromarray(np.clip(s.a, 0, 255).astype('uint8'), 'RGBA')))
    im.alpha_composite(d['logo_sword'], (18, 34))
    for i in range(4): im.alpha_composite(d['logo_%d' % i], (58 + i * 44, [14, 18, 13, 17][i]))
    im.alpha_composite(d['logo_ribbon'], (120, 78)); im.resize((1200, 440), 0).save('/tmp/claude-0/s/725928051007/scratchpad/z.png')
