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

# ---------------- 주인공: 남자 용사. 옷·장갑·장화·목도리는 회색으로 그려 두고 장비 빛깔로 물들인다 ----------------
BOY, BAND = 'c8743a', '4a90f0'
def look(s, blush='ffb4a4'):  # 굵은 눈썹, 또렷한 눈
    k = {'!': '!', 'x': 'x', '-': '-'}.get(s.eye, 'o'); was, s.hat = s.hat, False; pal = {'D': EYE, 'W': 'ffffff', 'I': '4a7ac8', 'H': '8a4a24', 'B': blush}
    for q in (-1, 1):
        X = 1.4 + 4.4 * q - 1.5
        if k == 'x': s.bit(X, -15.8, ['D..', '.D.', 'D..'] if q < 0 else ['..D', '.D.', '..D'], pal)
        elif k == '-': s.bit(X, -13.8, ['D.D', '.D.'], pal)
        else: s.bit(X, -16.8, ['.D.', 'DWD', 'DDD', 'IDI'] if k == 'o' else ['DDD', 'DWD', 'IDI'], pal)
        if k != 'x': s.bit(X, -19 + (k == '!'), ['HH.', '.HH'] if (q < 0) == (k == '!') else ['.HH', 'HH.'], pal)
        s.bit(1.4 + 6 * q - 1, -12, ['BB'], pal)
    s.hat = was; s.mouth(1.6, -11.8, s.mou)
def mop(s, cap):  # 삐죽삐죽한 머리. cap은 모자를 쓸 때: 위로 솟은 머리가 없다
    s.hat = False; g = s.leg * .6; u = s.up * .25
    back = s.el(0, -18.4, 11.2, 9.2) | s.poly((-10, -20), (-14.6, -15 + g), (-10, -14), (-12.4, -10.4 + g), (-6, -11)) | s.poly((9, -18), (13, -13.6 - g), (8, -12))
    if not cap: back |= s.poly((-10, -22), (-14, -27 - u), (-5, -26), (-5.4, -32 - u), (1, -27), (4, -32.6 - u), (6.4, -26.4), (12.6, -28 - u), (10.6, -20))
    s.fill(back, BOY); skin(s)
    top = s.el(0, -18.8, 11, 9) & ~s.rect(-20, -18.8, 20, 9)
    s.fill(top | s.poly((-11, -19), (-5, -19), (-8.6, -12.6), (-10.8, -13)) | s.poly((-7.6, -19), (-1, -19), (-5.4, -15)) | s.poly((-2, -19), (4.4, -19), (2, -16)) | s.poly((3.6, -19), (9, -19), (7.8, -15.4)) | s.poly((7.6, -19), (11, -19), (10.8, -14)), BOY, shade=1)
    s.a[s.el(-1, -21, 8.4, 4.4) & ~s.el(-.4, -19.6, 8.8, 4.4) & top, :3] = mix(rgb(BOY), rgb('fff0c0'), .55)
    if not cap:
        s.fill(s.el(0, -18.6, 11.4, 9.2) & (abs(s.y + 21.4 * (1 - s.sq) + s.up) < 1.6), BAND, shade=1); s.fill(s.el(2, -21.4, 2.2), 'ffe060', shade=1)
        s.fill(s.poly((-10, -21), (-17, -19 + g - u), (-15.4, -16 + g - u), (-10, -19)), BAND, shade=1)
def hero(s, part):
    c, a, f = 'f0f0f0', s.leg * 1.6, s.leg * 1.6 - s.up * .7; x = 6.6 + max(0, -s.arm) * 1.5; y = -7.2 - a - s.arm * 2; s.hat = False
    torso = s.poly((-4.6, -11), (4.6, -11), (6.2, -3.4), (5, -2.2), (-5, -2.2), (-6.2, -3.4))
    def arms(r=2.3): s.fill(s.el(-6.6, -7.2 + a, r, r + .6), c, shade=1); s.fill(s.el(x, y, r, r + .6), c, shade=1)
    def belt(): s.fill(s.rect(-5.8, -5.6, 5.8, -3.8), c, shade=1); s.bit(-.4, -5.6, ['YYY', 'YYY'], {'Y': 'ffffff'})
    if part == 'legs': return feet(s, c, r=2.7)
    if part == 'hand': s.fill(s.el(-6.9, -4.6 + a, 2.1, 1.9), c, shade=1); s.fill(s.el(x + .3, y + 2.6, 2.1, 1.9), c, shade=1); return
    if part == 'scarf':
        s.fill(s.poly((-4, -11.6), (-12, -11.4 + f), (-14.6, -7.4 + f), (-10, -8 + f), (-4, -9)), c, shade=1); s.fill(s.el(0, -10, 6, 1.9), c, shade=1); return
    if part == 'cape': s.fill(s.poly((-5, -12), (5, -12), (9, -1.6 - s.leg), (4, -.6), (-2, -1.4), (-9, -.4 + f * .4), (-15, -3 + f)), c); return
    if part in ('head', 'cap'): s.up += 2.4; mop(s, part == 'cap'); return look(s)
    cut, lay = part.split('_'); A = lay == 'a'
    if cut == 'tunic': A and (arms(), s.fill(torso, c, shade=2)) or A or (belt(), s.fill(s.poly((-3, -11), (3, -11), (0, -7.6)), c, shade=1))
    if cut == 'plate':
        if A: arms(); s.fill(torso, c, shade=2); s.tone(s.rect(-.4, -10, .6, -3) & torso, '8a8aa0', .6)
        else: s.fill(s.el(-6.6, -9.6 + a * .5, 3.4, 2.6), c, shade=1); s.fill(s.el(x, y - 2.2, 3.4, 2.6), c, shade=1); s.fill(s.poly((-6, -4.4), (6, -4.4), (6.8, -1.6), (3, -2.6), (0, -1), (-3, -2.6), (-6.8, -1.6)), c, shade=1)
    if cut == 'robe':
        if A: arms(2.7); s.fill(s.poly((-4.8, -11), (4.8, -11), (9, -1.4 + s.leg), (-9, -1.4 - s.leg)), c, shade=2)
        else: s.fill(s.poly((-8.4, -3.2 - s.leg), (8.4, -3.2 + s.leg), (9.2, -.6 + s.leg), (-9.2, -.6 - s.leg)), c, shade=1); s.fill(s.rect(-1, -9, 1.6, -3), c, shade=1)
    if cut == 'vest':
        if A: s.fill((torso | s.el(-5.4, -9, 2.4, 2) | s.el(5.4, -9, 2.4, 2)) & ~s.poly((-2, -12), (3.4, -12), (2.4, -1), (-1, -1)), c, shade=1)
        else: arms(); s.fill(torso, c, shade=1)
    if cut == 'suit':
        if A: s.fill(s.poly((-5.4, -7), (5.4, -7), (6.4, -1.6), (-6.4, -1.6)) | s.rect(-4.4, -11, -2.4, -6) | s.rect(2.6, -11, 4.6, -6), c, shade=1)
        else: arms(); s.fill(torso, c, shade=2)
    if cut == 'fur':
        if A: arms(3); s.fill(torso | s.el(0, -6, 7.4, 4.6), c, shade=2)
        else: [s.fill(s.el(q, -2.4 + (i % 2), 2, 1.7), c, shade=1) for i, q in enumerate((-6, -3, 0, 3, 6))]; [s.fill(s.el(q, r, 2.4, 1.6), c, shade=1) for q, r in ((-7, -4.8 + a), (x + .4, y + 2))]
CUTS = ('tunic', 'plate', 'robe', 'vest', 'suit', 'fur')
CUT = {n: k for k, l in {'plate': 'mirror gravemail armor2 armor2b armor2c cookievest crunch_armor choco_armor a_armor o_armor phoenix meltarmor', 'robe': 'armor0c star_armor taro_armor cloud_armor t_armor armor1b candyvest', 'vest': 'haggle armor0b tigervest honey_armor armor1c',
    'suit': 'balloonsuit berry_armor', 'fur': 'yetiarmor unicorn_armor mint_armor'}.items() for n in l.split()}
CAPE = {'phoenix': 'ff9a30', 'star_armor': '2c2a78', 't_armor': '2a2a70', 'o_armor': 'ffb8d8', 'a_armor': '207880', 'unicorn_armor': 'd0b0ff', 'gravemail': 'e84860', 'cloud_armor': 'b8c8ff', 'crunch_armor': 'c04848', 'mirror': '6ab0f0', 'choco_armor': '5a2c22', 'armor2b': '7a48c0'}  # 망토가 달린 갑옷
PAINT = {'sumobelt': ['ffe3c8', '3a78c8'], 'scarfneck': ['48b878'], 'golemcore': ['c88050'], 'whistle': ['ffd040'], 'gearneck': ['d0dcec'], 'owlneck': ['d88838'], 'sunneck': ['5cc85a'], 't_neck': ['ffe0f4'], 'balletshoe': ['d8c0ff']}  # 틀을 안 쓰고 그린 장비의 빛깔

class Pen(S):  # 몬스터와 보스도 같은 명암으로, 눈은 크고 반짝이게
    fill, bit, hat = H.fill, H.bit, False
    def eyes(s, x, y, gap, kind='o', h=5, w=3, col=EYE, blush='ff8fa8', white=False):
        pal = {'D': EYE, 'W': 'ffffff', 'I': '8a5aa8', 'B': blush}; big = w > 3
        for k in (-1, 1):
            n = 5 if big else 3; X, Y = x + gap * k - n / 2, y - (4 if big else 3)
            if kind in 'x^-': S.eyes(s, x, y, gap, kind, h, w, col, None, white); break
            if white: g = ['.WWW.', 'WDDDW', 'WDWDW', 'WDDDW', 'WDDDW', '.WWW.'] if big else ['WWW', 'DWW', 'DDW', 'DDW'] if k < 0 else ['WWW', 'WWD', 'WDD', 'WDD']
            else: g = ['.DDD.', 'DWWDD', 'DWDDD', 'DDDDD', 'DDDWD', '.III.'] if big else ['.D.', 'DWD', 'DDD', 'DID']
            if kind == '!': g = g[1:]; Y += 1
            s.bit(X, Y, g, pal)
            if kind == '!': b = ['DD...', '.DDD.', '...DD'] if big else ['DD.', '.DD']; s.bit(X, Y - 2, b if k < 0 else [r[::-1] for r in b], pal)
        if blush and not white:
            for k in (-1, 1): s.bit(x + (gap + (3.4 if big else 2.2)) * k - 1, y + 2, ['BBB', 'BBB'] if big else ['BB'], pal)
cast.Pen = Pen
def sheets(add):
    parts = ['cape', 'legs', 'hand', 'scarf', 'head', 'cap'] + [f'{c}_{l}' for c in CUTS for l in 'ab']
    for i in range(10):
        back = {}
        for part in parts:
            s = H(48, 48); pose(s, i); s.up += 0 if part == 'legs' else 1.5; hero(s, part); add(f'hero_{part}_{i}', s.outline()); back[part] = s.a[..., 3] > 0
        for n in ('head', 'cap'):  # 바탕과 구분되는 크림색 테두리
            m = back['legs'] | back['hand'] | back['tunic_a'] | back['scarf'] | back[n]; s = H(48, 48); s.a[binary_dilation(m, iterations=1), :] = (*rgb('fffbee'), 255); add(f'hero_back{n}_{i}', s)
def pose(s, i):  # 9는 눈 깜빡임
    cast.pose(s, 0 if i == 9 else i); s.sq *= .55; s.up *= .7
    if i == 9: s.eye = '-'
