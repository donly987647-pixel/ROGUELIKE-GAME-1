"""주인공과 코스튬: 큰 머리, 큰 눈, 두 단계로 딱 떨어지는 명암. cast와 fifth의 코스튬 함수에 새 몸과 얼굴을 끼운다"""
import math
import numpy as np
import cast, fifth
from lib import *

SKIN, HAIR, EYE = 'ffe3c8', 'b8653c', '3b1a38'
def shift(m, x, y):  # m을 (x, y)만큼 옮긴다
    o = np.zeros_like(m); h, w = m.shape
    o[max(0, y):h + min(0, y), max(0, x):w + min(0, x)] = m[max(0, -y):h - max(0, y), max(0, -x):w - max(0, x)]; return o
class H(S):
    hat = False  # 머리가 커진 만큼 모자와 귀도 키운다
    def _xy(s):
        x, y = super()._xy()
        return (x / 1.16, (y + 22.4) / 1.12 - 21) if s.hat else (x, y)
    def fill(s, m, col, flat=False, gloss=False, edge=True, deep=99, lift=0, shade=None):
        if not m.any(): return m
        on = s.a[..., 3] > 0; c = rgb(col); ys, xs = np.nonzero(m); z = min(np.ptp(xs), np.ptp(ys)) + 1
        dark, light = mix(c, rgb('7a3a86'), .3), mix(c, rgb('fffbe6'), .5)
        s.a[m, :3] = c
        if not flat and z > 3:
            k = shade or (1 if z < 8 else 2 if z < 15 else 3)
            s.a[m & ~shift(m, -k, -k), :3] = dark
            if z > 5: s.a[m & ~shift(m, 1, 1) & shift(m, -k - 1, -k - 1), :3] = light
        s.a[m, 3] = 255
        if edge: e = m & binary_dilation(on & ~m); s.a[e, :3] = mix(c, rgb(INK), .62 if z > 7 else .2)
        if gloss and z > 7:
            x0, y0 = xs.min() + max(2, round(np.ptp(xs) * .24)), ys.min() + max(2, round(np.ptp(ys) * .2))
            for dx, dy in ((0, 0), (1, 0), (2, 0), (0, 1)): s.px(x0 + dx, y0 + dy, 'ffffff', m)
        return m
    def bit(s, x, y, rows, pal):  # 글자로 찍는 작은 그림. 눌림과 높이는 몸을 따른다
        X, Y = round(x * (1 + s.sq) + s.ox), round(y * (1 - s.sq) - s.up + s.oy)
        for j, r in enumerate(rows):
            for i, c in enumerate(r):
                if c != '.': s.px(X + i, Y + j, pal[c])
    def eyes(s, x, y, gap, kind='o', h=5, w=3, col=EYE, blush='ff9cae', white=False):
        was, s.hat = s.hat, False; pal = {'D': EYE, 'W': 'ffffff', 'I': 'a4563c', 'B': blush or SKIN, 'b': 'ffbcc0'}
        for k in (-1, 1):
            X = x + gap * k - 1.5
            if kind == 'x': s.bit(X, y - 1, ['D..', '.D.', 'D..'] if k < 0 else ['..D', '.D.', '..D'], pal)
            elif kind == '-': s.bit(X, y + 1, ['D.D', '.D.'], pal)
            else:
                s.bit(X, y - 2, ['.DD', 'DWW', 'DWD', 'DDD', 'IDI'] if k < 0 else ['DD.', 'WWD', 'WDD', 'DDD', 'IDI'], pal)
                if kind == '!': s.bit(X, y - 4, ['D..', '.DD'] if k < 0 else ['..D', 'DD.'], pal)
            if blush: s.bit(x + (gap + 1.6) * k - 1.6, y + 3, ['BBB', '.B.'] if h < 4 else ['BBB'], pal)
        s.hat = was
    def mouth(s, x, y, kind='u', col='8a3048'):
        p = {'M': col, 'R': 'ff6a7a', 'W': 'ffffff'}; was, s.hat = s.hat, False
        s.bit(x - 2, y, {'u': ['M..M', '.MM.'], 'o': ['.MM.', '.MM.'], 'D': ['MMMM', 'MRRM', '.MM.'], 'n': ['.MM.']}.get(kind, ['.MM.']), p); s.hat = was

def feet(s, col, w=3.2, r=2.4):
    was, s.hat = s.hat, False; u, q = s.up, s.sq; s.sq = s.up = 0
    for k in (-1, 1): s.fill(s.el(k * w + s.leg * k * 1.6, -2 - max(0, s.leg * k) * 2 - u * .5, r + .5, r), col, shade=1)
    s.up, s.sq = u, q; s.hat = was
def body(s, col, legs, belly=None, wide=0):
    s.hat = False; feet(s, legs); s.up += 1.5; a = s.leg * 1.6
    s.fill(s.el(-6.6 - wide * .6, -7.2 + a, 2.3, 2.9), col, shade=1)
    s.fill(s.poly((-4.6 - wide, -11), (4.6 + wide, -11), (6.4 + wide, -3.4), (5 + wide, -2.2), (-5 - wide, -2.2), (-6.4 - wide, -3.4)), col, shade=2)
    if belly: s.fill(s.el(1, -5.8, 3.9, 3.3), belly, edge=False, flat=True)
    s.fill(s.el(6.6 + wide * .6 + max(0, -s.arm) * 1.5, -7.2 - a - s.arm * 2, 2.3, 2.9), col, shade=1); s.hat = True
def look(s, blush='ff9cae'):
    k = {'!': '!', 'x': 'x', '-': '-'}.get(s.eye, 'o'); s.eyes(1.4, -14.8, 4.6, k, blush=blush); s.mouth(1.6, -11.8, s.mou)
def skin(s): s.fill(s.el(1, -15.4, 9.4, 7.2), SKIN, shade=1)
def hood(s, col):
    s.hat = False; s.fill(s.el(0, -17.6, 11.6, 10), col, gloss=True); skin(s)
    s.fill((s.el(1, -15.4, 9.4, 7.2) & ~s.el(1.4, -10.4, 11, 9.6)) | s.poly((-3, -22), (5, -22), (1.5, -16.6)), HAIR, shade=1); s.hat = True
def bare(s, hair):  # 뒷머리, 얼굴, 앞머리, 윤기
    s.hat = False; g = s.leg * .7
    s.fill(s.el(0, -18.2, 11.6, 9.6) | s.el(-9.2, -12.2 + g, 3, 4.6) | s.el(9.4, -13.4 - g, 2.4, 3.6), hair); skin(s)
    top = s.el(0, -18.6, 11.4, 9.4) & ~s.rect(-20, -18.6, 20, 9)
    s.fill(top | s.poly((-11, -19), (-3, -19), (-6.6, -13.2), (-10.6, -11.4)) | s.poly((-6, -19), (2.4, -19), (-1.6, -15)) | s.poly((0, -19), (7.4, -19), (4.6, -15.8)) | s.poly((5.6, -19), (11.2, -19), (10.6, -12.6)), hair, shade=1)
    ring = s.el(-1, -20.6, 8.6, 4.6) & ~s.el(-.4, -19.2, 9, 4.6) & top
    s.a[ring, :3] = mix(rgb(hair), rgb('fff4d8'), .55); s.hat = True

def hero(s, part):  # cap은 모자를 쓸 때의 머리: 삐친 머리와 핀이 없다
    if part == 'legs': return feet(s, '7a4632')
    if part == 'coat':
        c, a = 'f0f0f0', s.leg * 1.6
        s.fill(s.el(-6.6, -7.2 + a, 2.3, 2.9), c, shade=1); s.fill(s.poly((-4.6, -11), (4.6, -11), (6.4, -3.4), (5, -2.2), (-5, -2.2), (-6.4, -3.4)), c, shade=2)
        s.fill(s.el(6.6 + max(0, -s.arm) * 1.5, -7.2 - a - s.arm * 2, 2.3, 2.9), c, shade=1); return
    a = s.leg * 1.6; f = s.leg * 1.6 - s.up * .7
    for x, y in ((-6.8, -4.6 + a), (6.8 + max(0, -s.arm) * 1.5, -4.6 - a - s.arm * 2)): s.fill(s.el(x, y, 1.7, 1.5), SKIN, flat=True)   # 손
    s.fill(s.rect(-3, -8, 4.6, -2.2, 1.6), 'fffaf0', shade=1); s.bit(-.4, -5, ['R.R', 'RRR', '.R.'], {'R': 'ff6a86'})                            # 앞치마와 하트 주머니
    s.fill(s.poly((-5, -10.6), (-13, -10.4 + f), (-15.6, -6.4 + f), (-11, -7 + f), (-5, -7.8)), 'ff4a64', shade=1); s.fill(s.line(1.6, (-14, -9 + f), (-15.2, -6.6 + f)), 'fff2e4', flat=True, edge=False)  # 목도리 끝
    bare(s, HAIR); s.hat = False
    if part == 'head': s.fill(s.line(2.2, (0, -27), (1.4, -30.4 - s.up * .3), (5, -31 + s.sq * 14)), HAIR, flat=True)                                      # 삐친 머리
    if part == 'head': s.fill(s.el(-6.4, -21.4, 2.7, 2.6) | s.poly((-9, -21), (-3.8, -21), (-6.4, -17)), 'ff4a64', shade=1); s.bit(-8.4, -25, ['.G.G', 'GGGG'], {'G': '4cb85c'}); s.bit(-7.4, -22, ['W..', '..W'], {'W': 'fff0b0'})  # 딸기 핀
    look(s)
    s.fill(s.el(0, -8.4, 6.6, 1.7), 'ff4a64', shade=1); s.fill(s.el(-4.6, -7.6, 2.2, 1.9), 'ff4a64', shade=1)                                  # 목도리

for m in (cast, fifth): m.body, m.hood, m.bare, m.face, m.feet = body, hood, bare, look, m.feet
def c_ninja(s):
    f = s.leg - s.up; body(s, '5c9048', '2e4a2c'); s.fill(s.rect(-6, -6.6, 6, -4.8), 'ff5a5a', edge=False); s.hat = False
    s.fill(s.poly((-9, -20), (-19, -22 + f), (-20, -16 + f), (-9, -17)), 'ff5a5a'); s.fill(s.el(0, -17.6, 11.6, 10), '6fa858', gloss=True); s.fill(s.rect(-7, -18.6, 10.4, -11, 3.4), SKIN, shade=1)
    s.fill(s.rect(-11, -22.4, 11, -18.6, 1), 'ff5a5a'); s.fill(s.rect(-2, -23, 5, -18.2, 1), 'dfe8f0'); s.eyes(1.4, -14.8, 4.6, s.eye, blush=None)
def c_ghost(s):
    s.hat = False; s.up += 1.5; f = s.leg
    s.fill(s.el(0, -17, 12.4, 11) | s.poly((-12.2, -17), (12.2, -17), (13, -2 + f), (9, -4.6), (4.6, -1), (0, -4.6), (-4.6, -1), (-9, -4.6), (-13, -2 - f)), 'fbf4ff', gloss=True)
    for x, y in ((12.4, -9 - s.arm * 2), (-12.4, -9 + f)): s.fill(s.el(x, y, 3, 2.4), 'fbf4ff')
    s.eyes(1.4, -14.6, 4.6, s.eye); s.mouth(1.6, -11, 'o'); s.fill(s.el(-1, -27.6, 5, 2.6), '8a4c30', gloss=True); s.fill(s.el(0, -30.4, 2.3), 'f03050')
class Pen(S): fill = H.fill  # 몬스터와 보스도 같은 명암으로
cast.Pen = Pen
cast.WEAR.update({'ninja': c_ninja, 'ghost': c_ghost})
def sheets(add):
    for n, f in cast.WEAR.items():
        for i in range(10): s = H(56, 64); pose(s, i); f(s); add(f'c_{n}_{i}', s.outline())
    for i in range(10):
        for part in ('legs', 'coat', 'head', 'cap'): s = H(48, 48); pose(s, i); s.up += 0 if part == 'legs' else 1.5; hero(s, part); add(f'hero_{part}_{i}', s.outline())
def pose(s, i):  # 9는 눈 깜빡임
    cast.pose(s, 0 if i == 9 else i); s.sq *= .55; s.up *= .7
    if i == 9: s.eye = '-'
