"""보스마다 하나씩인 무대와 장치, 소굴의 둥지. 바닥에는 붉은색과 분홍색을 쓰지 않는다 (적의 공격 예고와 섞이지 않게)"""
import math
from scipy.ndimage import binary_dilation
from lib import *

W, H = 640, 448  # 보스 방(20x14칸의 두 배)과 같은 크기
def blank(c):
    s = S(W, H, W / 2, H / 2); s.a[..., :3] = rgb(c); s.a[..., 3] = 255; return s
def wash(s, m, c, k): s.a[m, :3] = s.a[m, :3] * (1 - k) + rgb(c) * k
def rim(s, m, c, n=2): wash(s, binary_dilation(m, iterations=n) & ~m, c, 1)
def noise(s, m, cols, p, seed=3):
    r = np.random.default_rng(seed)
    for c in cols: g = (r.random((H, W)) < p) & m; wash(s, (g | np.roll(g, 1, 1)) & m, c, 1)
ALL = np.ones((H, W), bool)

def cake():  # 식탁보 위의 커다란 접시
    s = blank('dff5ec'); x, y = s.x.astype(int) + 1000, s.y.astype(int) + 1000
    a, b = (x // 20) % 2 == 0, (y // 20) % 2 == 0; wash(s, a, '9fdcc8', .5); wash(s, b, '9fdcc8', .5); wash(s, (x % 20 == 0) | (y % 20 == 0), 'ffffff', .35)
    p = s.el(0, 0, 232, 158); wash(s, s.el(4, 8, 238, 162), '3f7d78', .28); wash(s, p, 'fffdf6', 1); rim(s, p, '8fb4ac')
    wash(s, s.ring(0, 0, 222, 5, 150), '7ab8f0', .8); wash(s, s.ring(0, 0, 176, 4, 118), 'd9e4dc', 1); wash(s, s.el(0, 0, 172, 114), 'f6f2e6', 1); wash(s, s.el(-50, -40, 60, 22), 'ffffff', .6)
    for i in range(24):  # 접시 테의 꽃무늬
        q = i * math.pi / 12; X, Y = math.cos(q) * 199, math.sin(q) * 134
        if i % 2: s.fill(s.star(X, Y, 6), 'ffd24a', flat=True, edge=False)
        else: [s.fill(s.el(X + 4 * math.cos(k * 1.257), Y + 4 * math.sin(k * 1.257), 2.6), '7ab8f0', flat=True, edge=False) for k in range(5)]; s.fill(s.el(X, Y, 2), 'ffe070', flat=True, edge=False)
    noise(s, s.el(0, 0, 168, 110), ['ecdcb8'], .0012)
    for X, k in ((-282, 0), (282, 1)):  # 양옆에 놓인 포크와 나이프
        s.fill(s.rect(X - 6, -20, X + 6, 130, 5), 'c4d2e4', gloss=True)
        if k: s.fill(s.poly((X - 8, -20), (X - 8, -130), (X + 4, -140), (X + 9, -100), (X + 9, -20)), 'dce8f4', gloss=True)
        else: s.fill(s.rect(X - 15, -70, X + 15, -24, 8), 'dce8f4', gloss=True); [s.fill(s.rect(X + j - 3, -132, X + j + 3, -56, 2), 'dce8f4') for j in (-12, 0, 12)]
    return s
def mole():  # 파이 텃밭: 격자 파이 껍질과 굴 구멍
    s = blank('e8c88c'); x, y = s.x, s.y; f = np.sin(x / 41 + y / 67) + np.sin(x / 71 - y / 37 + 2); wash(s, f > .7, 'dfb978', .8)
    noise(s, ALL, ['c99a58', 'f4dcaa', 'b98848'], .004)
    p = s.el(0, 0, 250, 168); wash(s, p, 'b98a54', 1); wash(s, p & (f > .3), 'ac7c48', .8); noise(s, p, ['9a6c3c', 'cfa268'], .008, 8); rim(s, p, '7a4e2c', 3)
    u, v = (x * .8 + y + 4000) % 92, (x * .8 - y + 4000) % 92  # 사이사이로 밭이 보이는 격자
    for q in (u, v): wash(s, p & (q < 24), 'f0cc8c', 1); wash(s, p & (q < 3), 'fbe6b4', 1); wash(s, p & (q > 21) & (q < 24), 'c08c4c', 1); wash(s, p & (q >= 24) & (q < 28), '6a4426', .35)
    for i in range(34): q = i * math.pi / 17; s.fill(s.el(math.cos(q) * 262, math.sin(q) * 177, 17, 13), 'eec07a', gloss=i % 3 == 0)
    for X, Y in ((-120, -78), (120, -78), (-150, 62), (150, 62), (0, 118), (0, -128)): s.fill(s.el(X, Y, 30, 17), 'c8925a'); s.fill(s.el(X, Y + 1, 21, 11), '5a3a28', flat=True, edge=False); wash(s, s.el(X, Y + 5, 17, 6), '7a5238', 1)
    return s
def sundae():  # 얼어붙은 빙수 호수
    s = blank('f2fbff'); x, y = s.x, s.y; f = np.sin(x / 37 + y / 61) + np.sin(x / 67 - y / 31 + 1); wash(s, f > .8, 'dff2fb', 1); noise(s, ALL, ['ffffff', 'cfe6f4'], .004)
    d = np.hypot(x / 252, y / 172) + .035 * np.sin(np.arctan2(y, x) * 7) + .02 * np.sin(np.arctan2(y, x) * 13 + 1); p = d < 1
    wash(s, p, 'a4d8f2', 1); wash(s, d < .8, '93cbec', 1); wash(s, d < .55, '86c0e6', 1); rim(s, p, 'ffffff', 5); wash(s, p & np.roll(~p, 5, 0), '6aa4d0', 1)
    for i in range(-9, 10): k = i * 44; wash(s, p & (np.abs(x + y * .7 - k) < (9 if i % 3 == 0 else 3)), 'ffffff', .22)
    r = np.random.default_rng(5)
    for i in range(9):  # 금이 간 얼음
        a = i * .7 + r.random() * .4; X, Y = math.cos(a) * 40, math.sin(a) * 28; l = [(X, Y)]
        for j in range(5): a += r.uniform(-.5, .5); X += math.cos(a) * 34; Y += math.sin(a) * 24; l.append((X, Y))
        wash(s, s.line(2.4, *l) & p, 'eaf8ff', .9); wash(s, s.line(1.2, *[(q + 1, w + 2) for q, w in l]) & p, '5a94c4', .55)
    for i in range(6): a = i * math.pi / 3; wash(s, s.line(4, (0, 0), (math.cos(a) * 58, math.sin(a) * 40)), 'ffffff', .75); [wash(s, s.line(3, (math.cos(a) * 36, math.sin(a) * 25), (math.cos(a) * 36 + math.cos(a + q) * 18, math.sin(a) * 25 + math.sin(a + q) * 13)), 'ffffff', .75) for q in (.8, -.8)]
    wash(s, s.ring(0, 0, 76, 3, 53), 'ffffff', .7); return s
def gelato():  # 마술 극장: 마루와 별 조명, 둘레의 객석 카펫
    s = blank('5a5a9c'); x, y = s.x, s.y; g = ((x + 1000) % 26 < 13) ^ ((y + 1000) % 26 < 13); wash(s, g, '64649f', 1); noise(s, ALL, ['8c8cd0'], .0015)
    p = s.rect(-262, -178, 262, 178, 34); wash(s, s.rect(-262, -166, 262, 192, 34), '34305c', 1); wash(s, p, 'cdbfe8', 1); row = ((y + 1000) // 18).astype(int)
    wash(s, p & (row % 2 == 0), 'c4b4e2', 1); wash(s, p & ((y + 1000) % 18 < 1), '9c8cc8', 1); wash(s, p & ((x + 1000 + row * 47) % 110 < 1), '9c8cc8', 1); rim(s, p, 'ffd86a', 4); wash(s, s.rect(-252, -168, 252, 168, 28) & ~s.rect(-249, -165, 249, 165, 26), 'f6e6a0', .9)
    wash(s, s.el(0, 0, 150, 102), 'ece4fa', 1); wash(s, s.el(0, 0, 118, 80), 'fbf6ff', 1); wash(s, s.ring(0, 0, 150, 3, 102), 'a493d4', 1)
    m = s.poly(*[(math.sin(math.pi * i / 5) * (92 if i % 2 == 0 else 40), -math.cos(math.pi * i / 5) * (64 if i % 2 == 0 else 28)) for i in range(10)]); wash(s, m, 'ffe48a', 1); rim(s, m, 'c8a84a', 2)
    for i in range(-12, 13):  # 무대 끝의 전구
        for k in (-1, 1): s.fill(s.el(i * 20, k * 171, 3.4), 'fff4c0', flat=True, edge=False)
    return s
def dragon():  # 비스킷 신전: 밝은 바닥이라 짙은 용이 또렷하다. 둘레로 카라멜이 흐른다
    s = blank('5a3428'); x, y = s.x, s.y; f = np.sin(x / 23 + y / 41) + np.sin(x / 47 - y / 19 + 2); wash(s, f > .6, '6a4030', 1)
    d = np.hypot(x / 288, y / 200) + .02 * np.sin(np.arctan2(y, x) * 9); wash(s, d < 1.02, '3c2018', 1); wash(s, (d < 1) & (d > .84), 'e8a83c', 1); wash(s, (d < .97) & (d > .88) & (f > .1), 'ffd46a', 1); wash(s, (d < .86) & (d > .83), '7a4a30', 1)
    p = d < .84; wash(s, p, 'ecd6ac', 1); row = ((y + 1000) // 40).astype(int); X = x + 1000 + row % 2 * 26
    q = ((X // 52).astype(int) * 7 + row * 5) % 4; wash(s, p & (q == 0), 'e2c896', 1); wash(s, p & (q == 2), 'f4e2be', 1); wash(s, p & ((X % 52 < 2) | ((y + 1000) % 40 < 2)), 'b4905c', 1); wash(s, p & (((X % 52 >= 2) & (X % 52 < 4)) | (((y + 1000) % 40 >= 2) & ((y + 1000) % 40 < 4))), 'fff2d4', .7)
    for a in (10, 26, 42): wash(s, p & (np.hypot(X % 52 - a, (y + 1000) % 40 - 21) < 1.7), 'b4905c', .8)
    wash(s, s.ring(0, 0, 112, 6, 78), 'b07c40', 1); wash(s, s.ring(0, 0, 90, 3, 62), 'b07c40', .8)
    for i in range(8): a = i * math.pi / 4; s.fill(s.poly((math.cos(a) * 82, math.sin(a) * 57), (math.cos(a + .17) * 54, math.sin(a + .17) * 38), (math.cos(a) * 30, math.sin(a) * 21), (math.cos(a - .17) * 54, math.sin(a - .17) * 38)), 'c08c48', flat=True, edge=False)
    return s
def fondue():  # 마녀의 부엌: 푸른 돌바닥, 둘레로 흘러내린 치즈
    s = blank('56668a'); x, y = s.x, s.y; row = ((y + 1000) // 32).astype(int); X = x + 1000 + row % 2 * 24; q = ((X // 48).astype(int) * 3 + row * 7) % 5
    for i, c in ((0, '60729a'), (2, '6a7ca2'), (3, '4e5e82')): wash(s, q == i, c, 1)
    wash(s, (X % 48 < 2) | ((y + 1000) % 32 < 2), '36405e', 1); wash(s, ((X % 48 >= 2) & (X % 48 < 3)) | (((y + 1000) % 32 >= 2) & ((y + 1000) % 32 < 3)), '8898bc', .7); noise(s, ALL, ['7c8cb4', '46547a'], .002)
    wash(s, s.ring(0, 0, 190, 4, 130), 'a8c4f0', .8); wash(s, s.ring(0, 0, 150, 2, 102), 'a8c4f0', .7)
    for i in range(6): a, b = i * math.pi / 3 - math.pi / 2, (i + 2) * math.pi / 3 - math.pi / 2; wash(s, s.line(3, (math.cos(a) * 186, math.sin(a) * 127), (math.cos(b) * 186, math.sin(b) * 127)), 'a8c4f0', .7)
    e = np.minimum(W / 2 - np.abs(x), H / 2 - np.abs(y)); g = e < 17 + 9 * np.sin(x / 15) * np.cos(y / 19) + 6 * np.sin((x - y) / 9); wash(s, binary_dilation(g, iterations=3) & ~g, '28304a', .7); wash(s, g, 'ffcf4a', 1); wash(s, g & np.roll(~g, -3, 0), 'e0a030', 1); wash(s, g & np.roll(~g, 5, 0), 'fff0a0', .7)
    return s
STAGE = {'cake': cake, 'mole': mole, 'sundae': sundae, 'gelato': gelato, 'dragon': dragon, 'fondue': fondue}

# ---------------- 장치: 뒤에 _x가 붙은 것은 쓰고 난 모습 ----------------
GOLD, WAF, CARA = 'ffcf4a', 'f0c070', 'c07a3c'
def candle(on):
    def f(s):
        h = 44 if on else 14; s.fill(s.el(0, -4, 17, 7), 'fff6ea', gloss=True); m = s.fill(s.rect(-9, -h, 9, -4, 4), 'fffaf0', gloss=True)
        [s.tone(s.line(4, (-12, q), (12, q - 9)) & m, '6cc0f0', .9) for q in range(-h, 6, 12)]
        if on: s.fill(s.line(2, (0, -h - 5), (0, -h)), '4a2036', flat=True); s.fill(s.el(0, -h - 11, 5, 8) | s.poly((-4, -h - 13), (0, -h - 24), (4, -h - 13)), 'ffb030', gloss=True); s.fill(s.el(0, -h - 9, 2.4, 4), 'fff4b0', flat=True, edge=False)
        else: s.fill(s.el(0, -h, 9, 3), 'e0d4c4', flat=True)
    return f
def gong(on):
    def f(s):
        for x in (-19, 19): s.fill(s.rect(x - 2.5, -50, x + 2.5, 0, 1), CARA)
        s.fill(s.rect(-24, -53, 24, -47, 2), CARA, gloss=True); t = 0 if on else 5
        s.fill(s.line(1.6, (-8, -47), (-8 + t, -38)) | s.line(1.6, (8, -47), (8 + t, -38)), 'fff0d8', flat=True); s.fill(s.el(t, -25, 15, 15), GOLD if on else 'b89a58', gloss=on); s.fill(s.ring(t, -25, 11, 2), 'fff0a0' if on else 'd0b878', flat=True, edge=False); s.fill(s.el(t, -25, 4.4), 'f0a030' if on else '9a7c40', gloss=on)
    return f
def icicle(on):
    def f(s):
        s.fill(s.el(0, -4, 18, 7), 'f4fcff')
        if on: s.fill(s.poly((-14, -4), (-17, -28), (-9, -44), (-3, -4)), '9cdcfa', gloss=True); s.fill(s.poly((3, -4), (12, -38), (17, -24), (14, -4)), '8cd0f4', gloss=True); s.fill(s.poly((-9, -4), (-10, -46), (0, -64), (10, -44), (9, -4)), 'b8ecff', gloss=True); s.tone(s.poly((-5, -10), (-6, -44), (0, -56), (-1, -10)), 'ffffff', .6)
        else: [s.fill(s.poly((x - 5, -3), (x - 1, -h), (x + 5, -3)), '9cdcfa') for x, h in ((-10, 13), (0, 17), (10, 11))]
    return f
def mirror(on):
    def f(s):
        s.fill(s.line(4, (-12, 0), (0, -14)) | s.line(4, (12, 0), (0, -14)), CARA); s.fill(s.el(0, -34, 18, 25), GOLD, gloss=True); m = s.fill(s.el(0, -34, 13.5, 20.5), '8ecbf4' if on else '4a4470', flat=True); s.fill(s.star(0, -60, 6), 'fff0a0', gloss=True)
        if on: s.tone(s.poly((-12, -22), (4, -54), (10, -50), (-6, -16)) & m, 'ffffff', .6)
        else: [s.tone(s.line(1.6, (0, -34), (x, y)) & m, 'cfd8ff', .9) for x, y in ((-12, -50), (10, -52), (14, -28), (-3, -14), (-14, -30))]
    return f
def milk(on):
    def f(s):
        if on:
            s.fill(s.rect(-13, -38, 13, 0, 5), 'dfeaf6', gloss=True); s.fill(s.poly((-13, -36), (-8, -46), (8, -46), (13, -36)), 'cfdcec'); s.fill(s.rect(-9, -52, 9, -45, 2), '8cc4f4', gloss=True); s.fill(s.rect(-13, -27, 13, -11), '6cb0f0', flat=True); s.fill(s.el(0, -17, 4.4, 5) | s.poly((-3, -18), (0, -26), (3, -18)), 'ffffff', flat=True, edge=False)
        else: s.fill(s.el(5, -2, 26, 8), 'fffdf6', flat=True); s.tilt = 1.35; s.fill(s.rect(-11, -30, 11, 0, 5), 'c8d6e8'); s.tilt = 0
    return f
def icebox(on):
    def f(s):
        if on: [s.fill(s.rect(x - 7, y - 7, x + 7, y + 7, 2), 'c4f0ff', gloss=True) for x, y in ((-9, -33), (8, -34), (0, -42))]
        s.fill(s.poly((-20, -30), (20, -30), (14, 0), (-14, 0)), 'b4c4dc', gloss=True); s.fill(s.rect(-22, -33, 22, -28, 2), 'e4eef8'); s.fill(s.rect(-17, -17, 17, -13), '7aa8e0', flat=True)
        if not on: s.fill(s.el(0, -31, 18, 2), '6a7a98', flat=True)
    return f
RIG = {'candle': candle, 'gong': gong, 'icicle': icicle, 'mirror': mirror, 'milk': milk, 'icebox': icebox}

def nest(act, hurt):  # 간식 둥지: 막마다 재료가 다르고, 많이 맞으면 갈라진다
    a, b, c = [('e8b060', 'c88840', 'ffe0a0'), ('9cd4f0', '6cb0dc', 'eafaff'), ('8a5840', '6a3c2c', 'c89060'), ('d0c0f8', 'a894e0', 'f4f0ff')][act]
    def f(s):
        s.fill(s.el(0, -9, 29, 12), b); s.fill(s.el(0, -20, 24, 19), a, gloss=True); s.fill(s.el(-15, -29, 9, 8) | s.el(13, -32, 10, 9), a, gloss=True); s.fill(s.el(1, -36, 11, 9), a, gloss=True)
        for x, y, r in ((0, -15, 9), (-14, -26, 4.4), (13, -29, 4.8)): s.fill(s.el(x, y, r, r * .9), '2c1424', flat=True); [s.dot(x + k * r * .4, y, 'ffe45a', 2, 2) for k in (-1, 1)]
        for i in range(9): s.fill(s.line(3.4, (-27 + i * 6.6, -4 - (i % 3) * 3), (-22 + i * 6.6, -10 + (i % 2) * 6)), [c, b][i % 2])
        if hurt: [s.fill(s.line(1.8, *l), '2c1424', flat=True, edge=False) for l in (((-20, -18), (-13, -14), (-15, -7)), ((6, -44), (3, -35), (8, -29), (4, -25)), ((20, -22), (14, -18), (18, -10)))]
    return f
def mark(s): s.fill(s.poly((-6, -8), (6, -8), (0, 1)), 'fff0a0', gloss=True)  # 쓸 수 있는 장치 위의 표시

def feast(s):  # 축제 케이크: 삼단에 촛불
    s.fill(s.el(0, -4, 38, 8), 'fff6ea', gloss=True); s.fill(s.rect(-34, -4, 34, -1), 'e8d4dc', flat=True)
    for w, y, h, c, t in ((30, -6, 20, 'f4c080', 'ffb0c8'), (21, -26, 17, 'ffd8e4', 'fff4f0'), (12, -43, 14, 'f4c080', 'ff8cb0')):
        s.fill(s.rect(-w, y - h, w, y, 3), c, gloss=True); s.fill(s.rect(-w, y - h * .55, w, y - h * .35), 'c86a4c', flat=True)
        s.fill(s.el(0, y - h, w + 2, 4.6), t); [s.fill(s.el(x, y - h + 4 + (i % 2) * 2.4, 3.6, 4.4), t, edge=False) for i, x in enumerate(np.linspace(-w + 1, w - 1, max(3, w // 4)))]
    for i, x in enumerate((-24, -8, 8, 24)): s.fill(s.el(x, -30, 3.4), ['ff5a8c', 'ffd23f', '6cc8f4', '8ad47a'][i], gloss=True)
    for x in (-7, 0, 7): s.fill(s.rect(x - 1.5, -71, x + 1.5, -58), ['fff0a0', 'a0e0ff', 'ffb0e0'][(x + 7) // 7]); s.fill(s.el(x, -74, 2, 3.4), 'ffd23f', edge=False)
def lantern(c):
    def f(s): s.fill(s.rect(-1, -18, 1, -13), '7a4030', flat=True); s.fill(s.el(0, -8, 7, 6.6), c, gloss=True); s.fill(s.rect(-4, -15, 4, -13), GOLD, flat=True); s.fill(s.rect(-4, -3, 4, -1), GOLD, flat=True); s.fill(s.el(0, -8, 2.6, 4), 'fffbe0', flat=True, edge=False)
    return f
def hammer(s): s.fill(s.line(4, (-8, 9), (3, -3)), CARA, gloss=True); s.fill(s.poly((-4, -8), (2, -12), (11, -1), (6, 4)), 'b8c4dc', gloss=True)
def medal(s): s.fill(s.poly((-8, -11), (-2, -11), (2, 0), (-3, 2)), '6cb0f0'); s.fill(s.poly((8, -11), (2, -11), (-2, 0), (3, 2)), 'ff7aa0'); s.fill(s.el(0, 4, 7.4), GOLD, gloss=True); s.fill(s.star(0, 4, 4.4), 'fffbe0', flat=True)

def extra(add):
    def mk(n, w, h, f): s = S(w, h); f(s); add(n, s.outline())
    def ico(n, f): s = S(24, 24, 12, 12); f(s); add(n, s.outline())
    mk('feast', 84, 84, feast); [mk(f'lantern{i}', 18, 22, lantern(c)) for i, c in enumerate(('ff9ab8', 'ffc850', '8ad8f0', 'b8a0f8'))]; ico('u_hammer', hammer); ico('u_medal', medal)
    for n, f in RIG.items(): mk('rig_' + n, 60, 84, f(True)); mk('rig_' + n + '_x', 72, 84, f(False))
    for i in range(4): mk(f'nest{i}', 68, 56, nest(i, False)); mk(f'nest{i}_x', 68, 56, nest(i, True))
    mk('rigmark', 18, 14, mark)
