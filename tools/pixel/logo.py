"""제목 '줍줍용사': 말랑한 젤리 글자들이 살아 있다. 줍의 ㅂ은 전리품을 받아먹는 주머니, 용은 왕관 쓴 얼굴과 초코 도넛, 사는 검을 든 꼬마다 (Ui.logo)"""
import numpy as np
from scipy.ndimage import binary_dilation, binary_fill_holes
from lib import *
GW, GH, PAD, DEEP = 56, 51, 5, 5
Y, X = np.mgrid[:GH, :GW] + .5
def cap(a, b, r):  # 둥근 막대
    (x0, y0), (x1, y1) = a, b; dx, dy = x1 - x0, y1 - y0; u = np.clip(((X - x0) * dx + (Y - y0) * dy) / max(1e-6, dx * dx + dy * dy), 0, 1)
    return np.hypot(X - x0 - u * dx, Y - y0 - u * dy) <= r
def egg(cx, cy, rx, ry, p=2.4): return (abs(X - cx) / rx) ** p + (abs(Y - cy) / ry) ** p <= 1
def pad(x0, y0, x1, y1, r): return np.hypot(np.maximum(0, np.maximum(x0 + r - X, X - x1 + r)), np.maximum(0, np.maximum(y0 + r - Y, Y - y1 + r))) <= r
NONE = np.zeros((GH, GW), bool)
# 글자마다 [밝은 빛, 몸, 어두운 몸, 옆면]
JELLY = {'berry': ('ffb0a0', 'ff6a5c', 'e8434c', '9c2440'), 'mango': ('fff0a0', 'ffcc3c', 'f9a326', 'b0601c'), 'melon': ('c8f8b0', '6cd88c', '3cb47c', '1c7460'), 'soda': ('c0f0ff', '5cbcf8', '3a8ce8', '2850a0'),
    'choco': ('c88860', '94503c', '743a30', '4c2428'), 'steel': ('ffffff', 'd4ecff', '9cc8f0', '5878b8'), 'gold': ('fff4b0', 'ffd04a', 'eea02c', 'a0601c'), 'wood': ('c08858', '98603c', '784428', '502c20')}
def glyph(k):  # [(모양, 빛깔)], 구멍, 눈 [(x, y)], 입
    if k == 'jup':  # ㅂ은 주머니: 위 칸에서 눈이 내다보고 아래 칸이 입이다
        top = cap((8, 4), (48, 4), 3.6) | cap((26, 6), (9, 15), 3.3) | cap((30, 6), (47, 15), 3.3)
        bar = cap((4, 24), (52, 24), 3.6) | cap((28, 25), (28, 30), 3)
        up, lo = pad(12, 24, 44, 38, 4), (Y > 41.5) & egg(28, 41.5, 13.5, 6.4, 2.1)
        bag = (pad(4, 31, 52, 51, 8) | cap((8, 33), (8, 40), 4) | cap((48, 33), (48, 40), 4)) & ~up & ~lo
        return [(top | bar | bag, None)], (up & (Y > 31)) | lo, [(15, 32), (36, 32)], (lo, 28)
    if k == 'yong':  # 위 ㅇ은 얼굴, 아래 ㅇ은 초코 도넛
        hole, hole2 = egg(28, 9.6, 13.5, 5.2), egg(28, 41, 10.5, 3.6)
        face = egg(28, 9.6, 21, 9.6) & ~hole
        bar = cap((18, 18), (18, 25), 3.4) | cap((38, 18), (38, 25), 3.4) | cap((4, 26.5), (52, 26.5), 3.7)
        return [(face | bar, None), (egg(28, 41, 22.5, 10) & ~hole2, 'choco')], hole | hole2, [(19, 6), (32, 6)], None
    # ㅅ은 씩씩하게 걷는 꼬마, ㅏ는 그 손의 검
    body = egg(18, 9, 10.5, 9, 2.2) | cap((15, 11), (5, 46), 4.7) | cap((18, 18), (31, 46), 4.7) | cap((17, 12), (17, 20), 5)
    steel = (abs(X - 43) <= 4) & (Y > 5) & (Y < 27) | (abs(X - 43) <= Y * .8) & (Y <= 5.5)
    guard = pad(38, 24, 56, 30.5, 2.6); grip = (abs(X - 43) <= 3) & (Y > 29) & (Y < 45)
    return [(body, None), (grip, 'wood'), (steel, 'steel'), (guard | egg(43, 46.3, 4.7, 4.7, 2), 'gold')], NONE, [(12, 7), (20, 7)], None
def letter(k, hue, seed, bite=False):  # bite: 입을 크게 벌리고 눈을 질끈 감는다
    parts, hole, eyes, mouth = glyph(k); w, h = GW + PAD * 2, GH + PAD * 2 + DEEP; s = S(w, h, w // 2, h // 2); a = s.a
    def big(m): o = np.zeros((h, w), bool); o[PAD:PAD + GH, PAD:PAD + GW] = m; return o
    m = big(np.logical_or.reduce([p[0] for p in parts])); own = np.full((h, w), '', object)
    for p, c in parts: own[big(p)] = c or hue
    solid = m.copy(); under = np.cumsum(m[::-1], 0)[::-1] > 0; side = {}
    for d in range(1, DEEP + 1):
        r = np.roll(m, d, 0) if d < 3 else np.roll(m, d, 0) & ~under
        for y, x in zip(*np.nonzero(r & ~solid)): own[y, x] = own[y - d, x]
        solid |= r
    sq = np.ones((3, 3), bool); cr = np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], bool)
    rim = binary_fill_holes(binary_dilation(binary_dilation(solid, sq), cr)) | binary_dilation(big(hole), sq)
    a[rim] = [*rgb('2a1838'), 255]; a[big(hole) & ~solid] = [*rgb('4a1c38'), 255]
    for y, x in zip(*np.nonzero(solid & ~m)): a[y, x] = [*rgb(JELLY[own[y, x]][3]), 255]
    for y, x in zip(*np.nonzero(m)):
        hi, mid, lo, _ = (rgb(c) for c in JELLY[own[y, x]]); at = lambda dy, dx: m[y + dy, x + dx] and own[y + dy, x + dx] == own[y, x]
        q = mid
        if not at(1, 0) or not at(2, 0) or not at(0, 1): q = lo
        if not at(-1, 0) or not at(0, -1): q = hi
        a[y, x] = [*np.round(q).astype(int), 255]
    def put(x, y, c): a[PAD + y, PAD + x] = [*rgb(c), 255]
    # 젤리의 반짝임: 획의 왼쪽 위에 흰 점 둘
    for x0, y0 in {'jup': ((9, 3), (5, 23), (5, 37)), 'yong': ((10, 7), (6, 25), (11, 36)), 'sa': ((10, 5), (7, 32))}[k]:
        for dx in (0, 1, 2, 4): put(x0 + dx, y0, 'ffffff')
        put(x0, y0 + 1, 'ffffff')
    # 생크림: 맨 윗줄에서 물결치며 흘러내린다
    wave = [3, 3, 5, 6, 6, 5, 3, 3, 3, 4, 5, 4, 3, 3]
    for x in range(w):
        ys = np.nonzero(m[:, x])[0]
        if k == 'sa' or not len(ys) or ys[0] > PAD + 9: continue
        y0 = ys[0]; run = 1
        while m[y0 + run, x]: run += 1
        n = min(wave[(x + seed * 5) % len(wave)], run - 1)  # 획보다 길어지지 않게
        for d in range(n): a[y0 + d, x, :3] = rgb('fffaf0' if d < n - 1 else 'f0dcd0')
        if n < run: a[y0 + n, x, :3] = rgb(JELLY[own[y0 + n, x]][2])
    def dot(x, y, c): put(x, y, c); put(x + 1, y, c)
    if k == 'jup':
        for i, x in enumerate((11, 19, 27, 35, 43)): dot(x, 1 + (i * 2 + seed) % 3, ['5cc8f8', 'ff6e70', '7adc78', 'ffcc3c', 'a884f0'][(i + seed) % 5])
    if k == 'yong':  # 왕관과 도넛의 스프링클
        for i, (x, y) in enumerate(((10, 37), (17, 34), (26, 33), (35, 34), (43, 37), (11, 44), (20, 47), (31, 48), (41, 45))): dot(x, y, ['ff8ea0', '8ce8a0', 'ffe070', '8cd8ff'][i % 4])
    for i, (x, y) in enumerate(eyes):  # 눈: 눈동자가 안쪽을 본다
        small = k == 'sa'; ew, eh = (3, 5) if small else (5, 6)
        if bite:
            for j, dy in enumerate((2, 1, 1, 2) if small else (4, 3, 2, 3, 4)): put(x + j, y + dy, '2a1838' if small else 'fff4e0'); put(x + j, y + dy + 1, '2a1838' if small else 'fff4e0')
        elif small:
            for yy in range(eh):
                for xx in range(ew): put(x + xx, y + yy, '2a1838')
            put(x, y, 'ffffff'); put(x + 1, y + 1, 'ffffff')
        else:
            for yy in range(eh):
                for xx in range(ew):
                    if (xx in (0, ew - 1)) and (yy in (0, eh - 1)): continue
                    put(x + xx, y + yy, 'ffffff')
            px = x + (2 if i == 0 else 1)
            for yy in range(1, 5):
                for xx in range(2): put(px + xx, y + yy, '2a1838')
            put(px, y + 1, 'ffffff')
    if k == 'sa':  # 머리의 새싹, 볼, 입
        for x in (9, 24): dot(x, 12, 'ff9ca8')
        for x, y in ((16, 12), (17, 13), (18, 12)) if not bite else ((16, 12), (17, 12), (18, 12), (16, 13), (17, 13), (18, 13), (17, 14)): put(x, y, '2a1838')
        for y in range(4, 24): put(42, y, 'ffffff'); put(44, y, '8cbcec')
    if mouth:  # 혀와 이
        lo = mouth[0]
        for y, x in zip(*np.nonzero(lo)):
            if y >= (45 if not bite else 44) and abs(x + .5 - 28) < (7 if not bite else 10): put(x, y, 'ff7c88')
            if y == 42 and x in (20, 21, 22, 33, 34, 35): put(x, y, 'ffffff')
    return s
def crown():  # '용'의 왕관
    s = S(26, 18, 13, 16); a = s.a; rows = ['....1......11......1....', '...121....1221....121...', '...121....1331....121...', '...1221..122221..1221...', '...12221.122221.12221...', '...122221222222122221...', '...122222222222222221...', '...122222222222222221...', '...144442444424444421...', '...144444444444444441...', '....1111111111111111....']
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c != '.': a[y + 3, x + 1] = [*rgb({'1': '2a1838', '2': 'ffd24a', '3': 'ff6460', '4': 'e8982c'}[c]), 255]
    for x in (6, 7, 12, 18): a[10, x + 1] = [*rgb('fff4b0'), 255]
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
    for i, (k, hue) in enumerate((('jup', 'berry'), ('jup', 'mango'), ('yong', 'melon'), ('sa', 'soda'))):
        add('logo_%d' % i, letter(k, hue, i)); add('logo_%db' % i, letter(k, hue, i, True))
    add('logo_crown', crown()); add('logo_ribbon', ribbon())
if __name__ == '__main__':
    from PIL import Image
    im = Image.new('RGBA', (270, 180), (70, 110, 80, 255)); d = {}
    sheets(lambda n, s: d.__setitem__(n, Image.fromarray(np.clip(s.a, 0, 255).astype('uint8'), 'RGBA')))
    for f, y in (('', 16), ('b', 100)):
        for i in range(4): im.alpha_composite(d['logo_%d%s' % (i, f)], (6 + i * 60, y + [4, 8, 3, 7][i]))
        im.alpha_composite(d['logo_crown'], (6 + 120 + 20, y - 7)); im.alpha_composite(d['logo_ribbon'], (190, y + 54))
    im.resize((1350, 900), 0).save('/tmp/claude-0/s/725928051007/scratchpad/z.png')
