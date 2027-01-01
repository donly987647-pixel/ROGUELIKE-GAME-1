"""한 칸씩 찍은 작은 사람들: 네모난 머리, 점 눈, 짙은 테두리. 글자판에 모양을 찍고 자세마다 부위를 한두 칸씩 옮긴다.
대문자는 바탕, 같은 소문자는 그늘, 1은 옆 빛깔의 밝은 쪽. K는 먹, E는 눈, W는 흰색, .은 빈칸"""
import math
import numpy as np
from scipy.ndimage import binary_dilation
from lib import S, INK, rgb, mix
import polish

CROSS = np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], bool)
def dark(c, k=.42): return mix(c, rgb('241644'), k)
def lite(c, k=.4): return mix(c, rgb('fff0c4'), k)
class T(S):
    """원점은 발 가운데. 그림의 왼쪽 위 칸을 (x, y)에 놓는다"""
    def __init__(s, w, h): super().__init__(w, h, w // 2, h - 3); s.eye = 'o'; s.hot = 'ff4a3c'
    def put(s, x, y, rows, pal, flip=False, flipy=False, auto=True):
        rows = [r for r in rows.strip('\n').split('\n')] if isinstance(rows, str) else rows
        w = max(map(len, rows)); g = np.array([list(r.ljust(w, '.')) for r in rows])
        if flip: g = g[:, ::-1]
        if flipy: g = g[::-1]
        big = np.pad(g, 1, constant_values='.')
        for j in range(g.shape[0]):
            for i in range(w):
                c = g[j, i]
                if c in '. ': continue
                X, Y = round(x + i + s.ox), round(y + j + s.oy)
                if c == 'E':
                    if s.eye == 'x':
                        col = rgb(pal.get('e', pal.get('S', pal.get('A', '888888')))) if big[j, i + 1] == 'E' else rgb(INK if lum(pal.get('E', INK)) < 120 else pal['E'])
                    else: col = rgb(s.hot) if s.eye == '!' and lum(pal.get('E', INK)) > 90 else rgb(pal.get('E', INK))
                elif c == 'K': col = rgb(INK)
                elif c == 'W': col = rgb(pal.get('W', 'fff8ec'))
                elif c == '1': col = lite(rgb(pal[next((q for q in [*g[j, i + 1:], *g[j, :i][::-1]] if q in pal and q not in 'EKW'), 'A')]))
                elif c.islower() and c not in pal and c.upper() in pal: col = dark(rgb(pal[c.upper()]))
                else:
                    col = rgb(pal[c])
                    if auto and c.isupper() and c not in 'EKW':  # 오른쪽 아래 가장자리는 저절로 그늘진다
                        u = lambda q: c if q.upper() == c or q == '1' else q
                        below, right, up = u(big[j + 2, i + 1]), u(big[j + 1, i + 2]), u(big[j, i + 1])
                        if below != c and up == c: col = dark(col, .3)
                if 0 <= X < s.w and 0 <= Y < s.h: s.a[Y, X] = [*col, 255]
        return s
    def rim(s): return polish.rim(s)
    def bar(s, x0, y0, x1, y1, col, t=1):  # 한 칸 굵기의 막대
        n = max(abs(round(x1 - x0)), abs(round(y1 - y0)), 1)
        for k in range(n + 1):
            X, Y = round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n)
            for i in range(t):
                for j in range(t): s.px(X + i + s.ox, Y + j + s.oy, col)
    def lean(s, k):  # 위로 갈수록 k칸까지 기운다
        ys = np.nonzero(s.a[..., 3].any(1))[0]
        if not len(ys): return
        top, base = ys.min(), s.oy
        for y in range(top, base): s.a[y] = np.roll(s.a[y], round(k * (base - y) / max(1, base - top)), axis=0)
def lum(c): c = rgb(c); return float(c @ np.array([.3, .59, .11]))

# ---------------- 용사: 부위를 회색으로 찍어 두고 장비 빛깔로 물들인다 ----------------
G = {'A': 'ecebf2', 'a': 'a79fc4', '1': 'ffffff', 'D': '8a80ae'}
HAIR = {'B': 'a8502c', 'b': '7a3226', 'H': 'c8703c', 'C': 'f2c062', 'c': 'c88844', 'S': 'ffe0c0', 's': 'e8b090', 'E': '241634', 'e': 'ffe0c0', 'G': '86d058', 'g': '4c9848'}
SPROUT = """
.GG..GG.
..GgGG..
...g....
"""
HEAD = """
..BBHHHBB...
.BBHHBBBBBB.
BBBBBBBBBBBb
BCBBCBBBCBBb
CCCCCCBCCCCc
CCCSCCSSCSCc
CCSSSSSSSSSc
CCSSESSSSESs
cCSSESSSSESs
.cSSESSSSES.
..sSSSSSSs..
"""
POSE = [  # 몸 내림, 머리 내림, 머리 앞으로, 왼발 (앞, 위), 오른발 (앞, 위), 뒷손 내림, 앞손 (앞, 내림)
    (0, 0, 0, (0, 0), (0, 0), 0, (0, 0)), (0, 1, 0, (0, 0), (0, 0), 0, (0, 0)),
    (0, 0, 0, (-1, 0), (1, 1), 0, (-1, 0)), (-1, -1, 0, (0, 0), (0, 1), -1, (0, 0)), (0, 0, 0, (1, 1), (-1, 0), 0, (1, -1)), (-1, -1, 0, (0, 1), (0, 0), 0, (0, 0)),
    (1, 1, -1, (-1, 0), (1, 0), 0, (-2, -1)), (0, 0, 1, (-2, 0), (2, 0), 1, (2, -1)), (0, 1, -1, (0, 0), (1, 1), -1, (1, -1)), (0, 0, 0, (0, 0), (0, 0), 0, (0, 0)),
    (-1, 0, 0, (-1, 0), (1, 2), -1, (-1, 0)), (-1, 0, 0, (1, 2), (-1, 0), 0, (1, -1)), (1, 0, 1, (-1, 0), (2, 0), 1, (1, 1)), (0, 0, 2, (-3, 0), (1, 1), -1, (-2, 0))]  # 10-11 걷기 사이, 12 휘두른 뒤, 13 대시
CUT = {
    'tunic': ('.AAAAAA.\nAAAAAAAA\nAAAAAAAA\n.AAAAAA.\n.AAAAAA.', '...AA...\n........\n........\n.AAAAAA.\n........'),
    'plate': ('.AAAAAA.\n.A1AAAA.\n.AAAaAA.\n.AAAAAA.\n.aAAAAa.', 'AAA..AAA\nAAa..AAa\n........\n.AAAAAA.\n.A.AA.A.'),
    'robe': ('.AAAAAA.\nAAAAAAAA\nAAAAAAAA\nAAAAAAAA\nAAAAAAAA\nAAAAAAAAAA', '...AA...\n...AA...\n...AA...\n...AA...\n...AA...\nAAAAAAAAAA'),
    'vest': ('.AA..AA.\nAAA..AAA\n.AA..AA.\n.AA..AA.\n.AA..AA.', '.AAAAAA.\nAAAAAAAA\nAAAAAAAA\n.AAAAAA.\n........'),
    'suit': ('.A....A.\n.A....A.\n.AAAAAA.\n.AAAAAA.\n.AAAAAA.', '.AAAAAA.\nAAAAAAAA\nAAAAAAAA\n.AAAAAA.\n........'),
    'fur': ('.AAAAAA.\nAAAAAAAA\nAAAAAAAA\nAAAAAAAA\n.AAAAAA.', 'AAAAAAAA\n.a.aa.a.\n........\n........\nAAAAAAAA')}
CUT.update({  # 아이템마다 몸매가 다르게
    'coat': ('.AA..AA.\nAAA..AAA\nAAA..AAA\nAAA..AAA\nAAA..AAA\nAAA..AAA', '...AA...\n...AA...\n...AA...\n...AA...\n........\n........'),
    'scale': ('.AAAAAA.\n.AAAAAA.\n.AAAAAA.\n.AAAAAA.\n.AAAAAA.', 'AA.AA.AA\n..A..A..\n.A.AA.A.\n..A..A..\n.AAAAAA.'),
    'puff': ('.AAAAAA.\nAAAAAAAAAA\nAAAAAAAAAA\nAAAAAAAAAA\nAAAAAAAA', '..A..A..\n...A..A...\nA..A..A..A\n..........\n.AAAAAA.'),
    'frill': ('.AAAAAA.\n.AAAAAA.\n.AAAAAA.\nAAAAAAAAAA\nAAAAAAAAAAAA', '.A.AA.A.\n........\n.AAAAAA.\n..........\nA.AA.AA.AA.A')})
REDYE = {'sunneck': ['ffc020', '5cc85a'], 'whistle': ['ff9a30', 'ffe070'], 'm_neck': ['ffe070', 'f0603c'], 'e_neck': ['2a9a60', 'f0d8a0']}  # 다른 것과 똑같던 빛깔
MID = ('robe', 'coat', 'puff', 'frill')
RECUT = dict(mirror='scale', gravemail='coat', phoenix='scale', cookievest='puff', meltarmor='puff', a_armor='scale', star_armor='coat', candyvest='frill', cloud_armor='puff', hanbok='frill',
    raincoat='coat', armor1b='frill', armor1c='coat', armor2b='scale', berry_armor='frill', balloonsuit='puff', taro_armor='coat', armor0c='coat')
EMB = {'heart': 'X.X\nXXX\n.X.', 'star': '.X.\nXXX\nX.X', 'dots': 'X.X\n...\n.X.', 'stripe': 'XXXX\n....\nXXXX', 'button': 'X\n.\nX', 'cross': '.X.\nXXX\n.X.', 'bolt': '.XX\n.X.\nXX.', 'check': 'X.X\n.X.\nX.X', 'sash': 'X...\n.X..\n..X.'}
CAPE = {'flow': ['..AAAAAA\n.AAAAAAA\n.AAAAAAa\nAAAAAAAa\nAAAAAAa.\nAAAAAaa.\n.AAAA...', '..AAAAAA\n.AAAAAAA\nAAAAAAAa\nAAAAAAa.\nAAAAAAa.\nAAAAa...\n.AA.....'],
    'long': ['..AAAAAAAA\n.AAAAAAAAA\n.AAAAAAAAA\nAAAAAAAAAA\nAAAAAAAAAA\nAAAAAAAAAa\nAAAAAAAAAa\nA.AAA.AAa.', '..AAAAAAAA\n.AAAAAAAAA\nAAAAAAAAAA\nAAAAAAAAAA\nAAAAAAAAAa\nAAAAAAAAAa\nAAAAAAAAa.\nAA.AAA.A..'],
    'wing': ['.AA........AA.\nAAAA......AAAA\nAAAAA....AAAAA\nAAAAAA..AAAAAA\n.AaAAA..AAAaA.\n..aAA....AAa..\n...a......a...', '..............\n.AAA......AAA.\nAAAAA....AAAAA\nAAAAAA..AAAAAA\nAAaAAA..AAAaAA\nA.aAA....AAa.A\n...a......a...']}
# 등급이 오를 때마다 덧붙는 장식. 왼쪽 것을 찍고 오른쪽에 거울로 한 번 더 찍는다: [글자판, x, 위에서부터]
TWIN = {
    'pad1': ('.AAA\nAAAA', -7, 0), 'pad1_t': ('....\nA...', -7, 0),
    'pad2': ('.AAA.\nAAAAA\nAAAAA\n.AA..', -9, -1), 'pad2_t': ('.....\n.....\nAAAAA', -9, -1),
    'pad3': ('A....\nAA...\nAAAA.\nAAAAA\nAAAAA\n.AAA.', -9, -3), 'pad3_t': ('A....\n.....\n.....\n.....\nAAAAA', -9, -3),
    'pad4': ('A......\nAA.A...\nAAAAA..\n.AAAAA.\nAAAAAAA\n.AAAAAA\nAAAAA..\n.AA....', -11, -5), 'pad4_t': ('A......\n...A...\n.......\n.......\nA......\n.AAAAA.\nA......', -11, -5),
    'skirt1': ('.AA\nAAA', -5, 4), 'skirt1_t': ('...\nAAA', -5, 4),
    'skirt2': ('.AAA\nAAAA\nAAA.\nA...', -7, 3), 'skirt2_t': ('....\n....\nAAA.\nA...', -7, 3),
    'boot1': ('AAAA\n....\n....', -5, 4), 'boot2': ('A...\nAA..\nAAAA', -8, 3), 'boot3': ('A....\nAA...\nAAA..\nAAAAA\n.AAA.', -10, 1),
    'horn0': ('AA\nAA', -8, -12), 'horn1': ('A..\nAA.\n.AA', -8, -15), 'horn2': ('A....\nAA...\nAAA..\n.AAA.\n..AAA\n...AA', -10, -15), 'horn3': ('..A....\n.AA....\nAA.....\nAAA....\nAAAA...\n.AAAAA.\n..AAAAA\n....AAA', -12, -17),
    'wing1a': ('A.......\nAA......\nAAAA....\n.AAAAA..\nAAAAAAAA\n.AAAAAAA\n..AAAAAA\n.AAAAA..\n..AA....', -15, -9), 'wing1b': ('........\nA.......\nAAA.....\nAAAAAA..\nAAAAAAAA\n.AAAAAAA\nAAAAAAA.\n.AAA....\nAA......', -15, -8),
    'wing2a': ('A...........\nAA..A.......\nAAA.AA......\n.AAAAAAA....\n.AAAAAAAAA..\nAAAAAAAAAAAA\n.AAAAAAAAAAA\n..AAAAAAAAAA\nAAAAAAAAAA..\n.AAAAAAAA...\n...AAAA.....\n..AAA.......\n.AA.........', -19, -14),
    'wing2b': ('............\nA...........\nAA.AA.......\nAAAAAAAA....\n.AAAAAAAAA..\nAAAAAAAAAAAA\nAAAAAAAAAAAA\n.AAAAAAAAAAA\nAAAAAAAAAA..\nAAAAAAAA....\n..AAAAA.....\nAAAA........\nAA..........', -19, -13)}
def twin(s, k, top, dx=0):
    r, x, y = TWIN[k]; s.put(x + dx, top + y, r, G); w = max(map(len, r.split('\n'))); s.put(-x - w + dx, top + y, r, G, flip=True)
def ornament(name, i):
    s = T(48, 48); by, hy, hx, fl, fr, back, (ax, ay) = POSE[i]; top = -7 + by; k = name[3:]
    if k.startswith('horn'): twin(s, k, top + hy, hx)
    elif k in TWIN: twin(s, k, top)
    elif k in ('fist1', 'fist2'):
        r = {'fist1': 'AAA\nAAA\nAAA', 'fist2': 'A..\nAAAA\nAAAA\n.AAA'}[k]; w = 3 if k == 'fist1' else 4; s.put(-6 if w == 3 else -7, top + 2 + back, r, G); s.put(3 + ax, top + 2 + ay, r, G, flip=True)
    elif k == 'gem1': s.put(-1, top + 1, 'AA\nAA', G)
    elif k == 'gem2': s.put(-2, top, '.AA.\nA11A\nAAAA\n.AA.', G)
    elif k == 'buckle': s.put(-2, top + 2, 'AAAA\nA11A\nAAAA', G)
    elif k == 'worn': s.put(-3, top + 1, 'AA.\nA..\n....A\n...AA', {'A': 'ffffff'}, auto=False)
    elif k == 'tail': s.put(-12, top + 3 - (i in (2, 5)), '....AA\n..AAAA\nAAAAA.\n.AAA..\nAA....', G)
    elif k.startswith('halo'):
        big = k == 'halo2'; y = top + hy - 21 - (i in (1, 3, 5))
        s.put(-6 + hx, y, '...AAAAAA...\n.AA......AA.\nAA........AA\n.AA......AA.\n...AAAAAA...', G, auto=False)
        if big: s.put(-7 + hx, y - 4, '......AA......\n..A...AA...A..\n..AA.AAAA.AA..\nA..AA.AA.AA..A', G, auto=False)
    return s
ORN = ['or_' + k for k in [*TWIN, 'fist1', 'fist2', 'gem1', 'gem2', 'buckle', 'worn', 'tail', 'halo1', 'halo2']]
def part(name, i):
    """용사의 부위 하나를 자세 i로. 먹 테두리는 따로 빚는다"""
    s = T(48, 48); by, hy, hx, fl, fr, back, (ax, ay) = POSE[i]; sway = i in (1, 2, 5, 7, 11, 13)
    s.eye = {6: '!', 8: 'x'}.get(i, 'o'); top = -7 + by
    if name == 'legs': s.put(-4 + fl[0], -2 - fl[1], 'AAA\nAAA', G); s.put(1 + fr[0], -2 - fr[1], 'AAA\nAAA', G)
    elif name == 'legs_b': s.put(-4 + fl[0], -3 - fl[1], 'AAA', G); s.put(1 + fr[0], -3 - fr[1], 'AAA', G)
    elif name == 'hand': s.put(-5, top + 3 + back, 'AA\nAA', G); s.put(3 + ax, top + 3 + ay, 'AA\nAA', G)
    elif name == 'hand_b': s.put(-5, top + 2 + back, 'AA', G); s.put(3 + ax, top + 2 + ay, 'AA', G)
    elif name == 'scarf': s.put(-4 + hx, top - 1, 'AAAAAAAA\n.aAAAAa.', G); s.put(-8 + hx, top - 1 + sway, 'AAAA\nAAa.', G)
    elif name in ('head', 'cap'):
        q = HEAD
        if i == 9: q = q.replace('E', 'S', 4).replace('CCSSSSSSSSSc\nCCSSSSSSSSSs', 'CCSSSSSSSSSc\nCCSSSSSSSSSs')
        s.put(-6 + hx, top - 11 + hy - by + by, q, HAIR, auto=False)
        if name == 'head': s.put(-4 + hx, top - 14 + hy - (i in (3, 5)), SPROUT, HAIR, auto=False)
    elif name == 'mantle': s.put(-5, top, 'AAAAAAAAAA\nAA......Aa', G)
    elif name == 'capelet': s.put(-5, top, 'AAAAAAAAAA\nAAAAAAAAAA\n.aAA.AAa..', G)
    elif name == 'belt': s.put(-3, top + 3, 'AAAAAA', G)
    elif name == 'buckle': s.put(-1, top + 3, 'XX', {'X': 'ffffff'})
    elif name.startswith('emb_'): s.put(-1, top + 1, EMB[name[4:]], {'X': 'ffffff'}, auto=False)
    elif name.startswith('cape_'):
        k, lay = name[5:].split('_'); r = CAPE[k][sway].split('\n')
        if lay == 'b':
            g = np.array([list(x) for x in r]); low = np.full_like(g, '.')
            for q in range(g.shape[1]):
                z = np.nonzero(g[:, q] != '.')[0]
                if len(z): low[z.max(), q] = 'A'
            r = [''.join(x) for x in low]
        s.put(-7 if k == 'wing' else -8 if k == 'flow' else -8, top - (3 if k == 'wing' else 0), r, G)
    else:
        cut, lay = name.split('_'); r = CUT[cut][lay == 'b']; x = -4
        if cut in MID:
            for j, line in enumerate(r.split('\n')): s.put(-len(line) // 2, top + j, line, G, auto=False)
        else: s.put(x, top, r, G)
    return s
def line(s):  # 부위를 둘러싼 흰 한 칸. 먹이나 금빛으로 물들여 쓴다
    on = s.a[..., 3] > 0; o = T(s.w, s.h); o.a[binary_dilation(on, CROSS)] = 255; return o
PARTS = ['legs', 'hand', 'scarf', 'head', 'cap', 'mantle', 'capelet', 'belt', 'buckle', 'legs_b', 'hand_b'] + [f'cape_{k}_{l}' for k in CAPE for l in 'ab'] + ['emb_' + k for k in EMB] + [f'{c}_{l}' for c in CUT for l in 'ab']
EDGED = {'legs', 'hand', 'scarf', 'head', 'cap', 'mantle', 'capelet', 'cape_flow_a', 'cape_long_a', 'cape_wing_a', *(c + l for c in CUT for l in ('_a', '_b'))}
def hero(add):
    for i in range(len(POSE)):
        for p in PARTS:
            s = part(p, i) if p.startswith(('emb_', 'buckle')) else polish.light(part(p, i), .8); add(f'hero_{p}_{i}', s)
            if p in EDGED: add(f'hero_{p}_o_{i}', line(s))
        for p in ORN:
            s = ornament(p, i) if p.endswith(('_t', 'worn')) else polish.light(ornament(p, i), .8); add(f'hero_{p}_{i}', s)
            if not p.endswith(('_t', 'worn')) and 'halo' not in p and 'gem' not in p: add(f'hero_{p}_o_{i}', line(s))
