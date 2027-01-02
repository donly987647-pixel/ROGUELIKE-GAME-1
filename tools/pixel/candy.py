"""단추의 틀: 하는 일마다 모양이 다른 과자. 24x20칸을 3배로 저장하고, 가운데 8칸은 늘리지 않고 이어 붙인다 (Ui.skin)"""
from lib import *
from tiny import dark
from realm import hexof
W, H = 24, 20
def base(face, lip, hi, down, deep=4):
    s = S(W, H, 0, 0); y = 2 if down else 0; d = deep - 2 if down else deep; a = s.a
    a[y:, :] = [*rgb(INK), 255]
    a[H - 1 - d:H - 1, 1:W - 1, :3] = rgb(lip); a[H - 2, 1:W - 1, :3] = dark(rgb(lip), .3)     # 옆면
    a[y + 1:H - 1 - d, 1:W - 1, :3] = rgb(face); a[y + 1, 2:W - 2, :3] = rgb(hi)                 # 윗면과 빛
    a[H - 2 - d, 1:W - 1, :3] = dark(rgb(face), .16); a[y + 2:H - 2 - d, W - 2, :3] = dark(rgb(face), .16)
    a[y + 2:H - 3 - d, 1, :3] = mix(rgb(face), rgb(hi), .45)
    for x, q in ((0, y), (1, y), (0, y + 1), (W - 1, y), (W - 2, y), (W - 1, y + 1), (0, H - 1), (1, H - 1), (0, H - 2), (W - 1, H - 1), (W - 2, H - 1), (W - 1, H - 2)): a[q, x] = 0  # 두 칸씩 깎은 모서리
    for x, q in ((1, y + 1), (W - 2, y + 1), (1, H - 2), (W - 2, H - 2)): a[q, x] = [*rgb(INK), 255]
    return s, y, H - 2 - d
def put(s, x, y, c): s.a[y, x, :3] = rgb(c)
def each(f):  # 이어 붙는 8칸 무늬를 온 너비에
    for x in range(2, W - 2): f(x, x % 8)
def icing(s, y, b, c, shade):  # 흘러내린 크림
    deep = (2, 2, 3, 4, 4, 3, 2, 2)
    def f(x, i):
        n = min(deep[i], 3 if x in (2, W - 3) else 4)
        for k in range(1, n): put(s, x, y + k, c)
        put(s, x, y + n, shade)
    each(f); put(s, 3, y + 1, 'ffffff'); put(s, 4, y + 1, 'ffffff')
def coin(s, y, b, c, shade):  # 동전 옆면의 톱니와 반짝임
    for x in range(2, W - 2):
        if x % 2: [put(s, x, q, c) for q in range(b + 1, H - 2)]
    for x, q in ((3, 3), (4, 2), (W - 4, 4), (W - 5, 5)): put(s, x, y + q, shade)
def rivet(s, y, b, c, shade):  # 쇠판의 못
    for x in (3, W - 5):
        for q in (y + 3, b - 3): put(s, x, q, c); put(s, x + 1, q, c); put(s, x, q + 1, shade); put(s, x + 1, q + 1, shade)
    each(lambda x, i: put(s, x, b + 1, shade) if i in (0, 1) else None)
def sprinkle(s, y, b, c, shade):  # 알록달록 스프링클
    for x, q, k in ((3, 3, 'ffd84a'), (4, 3, 'ffd84a'), (5, b - y - 3, '7ae0c0'), (5, b - y - 2, '7ae0c0'), (W - 4, 3, 'ff8ab0'), (W - 4, 4, 'ff8ab0'), (W - 6, b - y - 2, 'ffd84a'), (W - 5, b - y - 2, 'ffd84a')): put(s, x, y + q, k)
def stitch(s, y, b, c, shade):  # 바느질 자국
    each(lambda x, i: [put(s, x, q, c) for q in (y + 3, b - 1)] if i % 4 < 2 and 2 < x < W - 3 else None)
    for q in range(y + 5, b - 2, 3): put(s, 3, q, c); put(s, W - 4, q, c)
def biscuit(s, y, b, c, shade):  # 비스킷의 구멍과 물결 가장자리
    for x in (4, W - 5):
        for q in (y + 4, b - 3): put(s, x, q, shade)
    each(lambda x, i: put(s, x, b + 1, c) if i % 4 in (1, 2) else None)
def choco(s, y, b, c, shade):  # 판 초콜릿의 안쪽 턱
    for x in range(3, W - 3): put(s, x, y + 3, shade); put(s, x, b - 1, c)
    for q in range(y + 3, b - 1): put(s, 3, q, shade)
    for q in range(y + 4, b): put(s, W - 4, q, c)
def ticket(s, y, b, c, shade):  # 지금 펼친 쪽: 밑줄이 금빛
    for x in range(2, W - 2): put(s, x, b, c); put(s, x, b - 1, shade)
KIND = {  # 윗면, 옆면, 빛, 꾸밈, 꾸밈의 두 빛깔
    'btn': ('6e4c58', '3a2434', 'a88494', choco, '86626e', '4e3442'), 'red': ('d04a54', '7a1e38', 'ff9a90', icing, 'fff0e0', 'a83448'), 'sun': ('ec9430', '944a1c', 'ffd886', icing, 'fff4d0', 'c0701c'),
    'blue': ('3f7cd0', '1e3f86', '96ccff', rivet, 'd8f0ff', '1e3f86'), 'grape': ('8654c8', '452874', 'ccaaff', sprinkle, '', ''), 'gold': ('e2a82c', '8a5318', 'ffec98', coin, 'd89a30', 'fff4b8'),
    'mint': ('3a9e84', '1a565a', '98ecd0', stitch, 'a8f0d8', ''), 'gray': ('665c7c', '322a4a', '9c92b6', biscuit, '665c7c', '3e3654'), 'sel': ('f4ead8', '8a7488', 'ffffff', ticket, 'ffb830', 'ffdc80')}
def skins():
    h = lambda a, b, k: hexof(mix(rgb(a), rgb(b), k)); o = {}
    for n, (f, l, t, deco, c, sh) in KIND.items():
        for e, k in (('', 0), ('_h', .14), ('_p', -.16)):
            g = lambda x: x if not x or not k else h(x, 'ffffff' if k > 0 else '1f1830', abs(k))
            s, y, b = base(g(f), l, g(t), k < 0); deco(s, y, b, g(c), g(sh)); o[n + e] = s
    s, y, b = base('4a4050', '2c2634', '5e5466', False); o['btn_x'] = s
    return o
