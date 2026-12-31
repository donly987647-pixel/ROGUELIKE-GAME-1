"""땅의 무늬와 담장 장식, 타격 그림. 싸우는 자리의 바닥에는 붉은색을 쓰지 않는다 (붉은색은 적의 공격만)"""
import math
from lib import *

TONE_ = [('a9e897', '89d27b'), ('e9fbff', 'c0e4f4'), ('88503c', '66382a'), ('f0f2ff', 'c4d0fa')]
def patch(s, c, seed):  # 바닥의 큰 얼룩: 가장자리가 도트로 흩어진다
    r = np.random.default_rng(seed); d = np.full(s.x.shape, 9.0)
    for i in range(6):
        x, y, rx = r.uniform(-34, 34), r.uniform(-14, 14), r.uniform(20, 34)
        d = np.minimum(d, ((s.x - x) / rx) ** 2 + ((s.y - y) / (rx * .52)) ** 2)
    yy, xx = np.mgrid[0:s.h, 0:s.w]
    m = (d < .8) | (d < 1) & ((xx + yy) % 2 == 0)
    s.a[m] = [*rgb(c), 255]
def cloth(s):  # 소풍 돗자리
    m = s.poly((-40, 12), (-30, -18), (40, -12), (32, 18)); s.fill(m, 'e8f8f0', flat=True, edge=False)
    u = np.floor((s.x + s.y * .35 + 200) / 8).astype(int); v = np.floor((s.y - s.x * .15 + 200) / 6).astype(int)
    s.tone(m & (u % 2 == 0), '8fd8c4', .45); s.tone(m & (v % 2 == 0), '8fd8c4', .45); e = m & binary_dilation(~m); s.a[e, :3] = rgb('6cb8a4')
def pool(s, rim, c, hi):  # 얼음 연못, 초코 웅덩이
    b = lambda k: s.el(-12, 1, 30 + k, 14 + k * .6) | s.el(18, -3, 24 + k, 12 + k * .6) | s.el(4, 7, 26 + k, 10 + k * .6)
    s.fill(b(3), rim, flat=True, edge=False); s.fill(b(0), c, flat=True, edge=False)
    for x, y, w in ((-22, -4, 12), (-16, 0, 7), (12, -8, 14), (20, -4, 6), (2, 9, 10)): s.tone(s.rect(x, y, x + w, y + 1) & b(-3), hi, .8)
def step(s, c, k): s.fill(s.el(0, 0, 9 + k, 5 + k * .4), c, edge=False, deep=2); s.tone(s.el(-2, -1.4, 4, 1.4), 'ffffff', .18)
def bunting(s, cols, kind):  # 뒷담의 장식 줄: 깃발, 고드름 전구, 등불
    for x in (-32, 32): s.fill(s.line(4, (x, 0), (x, -34)), 'fff0f0'); [s.tone(s.line(2, (x - 4, y), (x + 4, y - 5)), '8ac8d8', .9) for y in range(-32, 2, 7)]; s.fill(s.el(x, -36, 3.6), cols[0], gloss=True)
    at = lambda x: -31 + 9 * (1 - (x / 30) ** 2)
    for x in range(-30, 31): s.dot(x, at(x), INK)
    for i, x in enumerate(range(-24, 25, 12)):
        y = at(x) + 1; c = cols[i % len(cols)]
        if kind == 0: s.fill(s.poly((x - 4, y), (x + 4, y), (x, y + 9)), c)
        elif kind == 1: s.fill(s.el(x, y + 4, 3, 4), c, gloss=True)
        else: s.fill(s.rect(x - 3, y, x + 3, y + 8, 2), c, gloss=True); s.fill(s.rect(x - 1, y + 2, x + 1, y + 6), 'fff4c0', flat=True, edge=False)
def land(add):
    def mk(n, w, h, f, line=False, ox=None, oy=None): s = S(w, h, w / 2 if ox is None else ox, h / 2 if oy is None else oy); f(s); add(n, s.outline() if line else s)
    for k, (a, b) in enumerate(TONE_):
        for i in range(3): mk(f'patch{k}_{i}', 150, 80, lambda s: patch(s, [a, b, a][i], k * 9 + i))
        for i in range(3): mk(f'step{k}_{i}', 28, 18, lambda s: step(s, [('ecd9a0', 'e4cc90', 'f0e0ae'), ('f6feff', 'dcf2fb', 'ffffff'), ('9a6248', '92583f', 'a46c50'), ('fff2c0', 'f4e4a4', 'fff8dc')][k][i], i - 1))
    mk('set0', 90, 46, cloth); mk('set1', 100, 50, lambda s: pool(s, 'f8feff', 'a8d8f0', 'ffffff')); mk('set2', 100, 50, lambda s: pool(s, '8a5642', '4e281e', '9a6a54')); mk('set3', 100, 50, lambda s: pool(s, 'ffffff', '8cbcf8', 'e8f4ff'))
    mk('wall0', 76, 44, lambda s: bunting(s, ['ffd24a', '6cc8f0', 'b48cf0', '8be06a'], 0), True, oy=42); mk('wall1', 76, 44, lambda s: bunting(s, ['fff0a0', '90d8f8', 'c8b0f8', 'a0f0d8'], 1), True, oy=42); mk('wall2', 76, 44, lambda s: bunting(s, ['e8b050', 'c89850'], 2), True, oy=42); mk('wall3', 76, 44, lambda s: bunting(s, ['ffe070', 'c8b4f8', '9cd8ff'], 1), True, oy=42); mk('wall4', 76, 44, lambda s: bunting(s, ['8c88e0', 'ffe88a'], 2), True, oy=42)
    # 구름 그림자
    mk('cloud', 190, 90, lambda s: s.fill(s.el(-30, 4, 52, 26) | s.el(26, -4, 58, 30) | s.el(0, 12, 70, 24), 'ffffff', flat=True))
    # 타격: 진행 방향(오른쪽)으로 길게 터지는 별
    for i, (a, b, c) in enumerate(((9, 5, 4), (17, 6, 3), (22, 3, 1.4))):
        def hit(s):
            m = s.poly((-a * .6, 0), (0, -c), (a, 0), (0, c)) | s.poly((0, -a * .7), (c, 0), (0, a * .7), (-c, 0))
            for q in (.7, -.7, 2.4, -2.4): dx, dy = math.cos(q), math.sin(q); m |= s.poly((dx * a * .75, dy * a * .75), (-dy * b * .4, dx * b * .4), (dy * b * .4, -dx * b * .4))
            if i == 2: m &= ~s.el(0, 0, 8)
            s.fill(m, 'ffffff', flat=True)
        mk(f'hit{i}', 54, 54, hit)
    # 휘두른 자취: 끝으로 갈수록 가늘어지는 초승달. in은 하얀 심
    for k in range(4):
        t = [20, 17, 10, 4][k]; w0, w1 = [(-1.5, .6), (-1.6, 1.5), (-.9, 1.6), (0, 1.6)][k]
        def arc(s, inner):
            r = np.hypot(s.x, s.y); g = np.arctan2(s.y, s.x); u = np.clip((g - w0) / (w1 - w0), 0, 1); on = (g > w0) & (g < w1)
            th = t * np.sin(np.pi * u ** .7) * (.45 if inner else 1); s.fill(on & (r < 46 - (1 if inner else 0)) & (r > 46 - th), 'ffffff', flat=True)
        mk(f'slash{k}', 100, 100, lambda s: arc(s, False)); mk(f'slashin{k}', 100, 100, lambda s: arc(s, True))
    # 적의 탄: 어느 막에서나 같은 색과 모양
    def orb(s): s.fill(s.el(0, 0, 6.4), 'ff1f5e', flat=True); s.fill(s.el(0, 0, 4.4), 'ff7aa0', flat=True, edge=False); s.fill(s.el(-.6, -.8, 2.6), 'ffffff', flat=True, edge=False)
    for i in range(3): mk(f'orb{i}', 18, 18, orb, True)
    mk('arrow', 24, 11, lambda s: (s.fill(s.line(2, (-10, 0), (6, 0)), 'ffffff'), s.fill(s.poly((3, -4), (11, 0), (3, 4)), '5ad0ff')), True)
    mk('donutlet', 16, 16, lambda s: (s.fill(s.el(0, 0, 6.4) & ~s.el(0, 0, 2), '7ce8d0', gloss=True), s.dot(-3, 1, 'ffd24a'), s.dot(3, -2, 'ffffff'), s.dot(2, 4, '5a8cff')), True)
    mk('bang', 12, 22, lambda s: (s.fill(s.poly((-3.4, -9), (3.4, -9), (1.6, 3), (-1.6, 3)), 'ff2a50', flat=True), s.fill(s.el(0, 7, 2.2), 'ff2a50', flat=True)), True)
