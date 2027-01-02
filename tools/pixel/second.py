"""2차에 늘어난 그림: 기술 아이콘, 새 적 여섯, 새 보스 셋, 수련장"""
import math
import cast, icons, town, world
from lib import *
from icons import R, G, B, Y, P, W, C, O, M, K, WAF, GOLD, STEEL, CARA, swing
feet = cast.feet

# ---------------- 적 ----------------
def cup(s):  # 컵케이크 요정: 다친 친구를 낫게 한다
    s.up += 2
    s.fill(s.poly((-7, -8), (7, -8), (5, -1), (-5, -1)), 'ffd23c'); [s.tone(s.line(1, (x, -8), (x * .7, -1)), 'c88020', .6) for x in (-5, -2, 2, 5)]
    [s.fill(s.el(k * 10, -13 - s.arm * 2, 4, 2.6, k * -.5), 'd8f6ff', gloss=True) for k in (-1, 1)]
    s.fill(s.el(0, -11, 8.4, 5) | s.el(0, -15, 6, 4) | s.el(0, -18, 3, 3), 'ffd8ec', gloss=True)
    s.eyes(1, -11, 3, s.eye); s.mouth(1, -8, s.mou)
    s.fill(s.heart(0, -21, 3.4), 'f03050', gloss=True)
    a = s.arm; s.fill(s.line(1.6, (8, -5), (12, -13 - a * 4)), 'fff0e0'); s.fill(s.heart(12, -16 - a * 4, 3), '58d878', flat=True)
def roll(s):  # 롤케이크 구르미: 벽에 튕기며 구른다
    ball = s.mou == 'D'
    if ball:
        s.fill(s.el(0, -10, 10.5), 'f4c878', gloss=True); s.fill(s.ring(0, -10, 8, 2), 'fff4ec', flat=True); s.fill(s.ring(0, -10, 4, 1.8), 'fff4ec', flat=True); s.fill(s.el(1, -10, 2), 'f04868', flat=True)
        [s.fill(s.line(1.4, (-15, y), (-11, y)), 'ffffff', flat=True) for y in (-14, -8, -3)]; return
    feet(s, 'b87840', 5, 2.4)
    s.fill(s.rect(-12, -17, 6, -2, 7), 'dc9c50', gloss=True)
    s.fill(s.el(6, -9.5, 7, 8), 'f8d898'); s.fill(s.ring(6, -9.5, 5.4, 1.4, 6.2), 'ff90b0', flat=True, edge=False)
    s.eyes(6, -10, 2.8, s.eye); s.mouth(6, -6.6, s.mou)
    [s.fill(s.el(x, -17, 2.6, 2), 'fff4ec') for x in (-9, -4, 1)]; s.fill(s.el(-4, -19.5, 2.2), 'e83050', gloss=True)
def boba(s):  # 버블티 문어: 달아나며 펄을 흘린다
    q = s.leg
    for x, k in ((-7, 1), (-2.5, -1), (2.5, 1), (7, -1)): s.fill(s.line(3, (x * .8, -5), (x + q * k * 2, -1.4)), 'c88c58')
    s.fill(s.poly((-8, -18), (8, -18), (6.5, -4), (-6.5, -4)), 'e8c09a', gloss=True)
    [s.fill(s.el(x, y, 1.7), '3a2030', edge=False) for x, y in ((-4, -5), (0, -4.6), (4, -5), (-2, -7), (2.4, -7))]
    s.fill(s.el(0, -18, 9, 2.8), 'fff4ec'); s.fill(s.el(0, -20, 7, 4) & ~s.rect(-20, -18, 20, 0), 'd8f4ff', gloss=True)
    s.fill(s.line(3, (2, -20), (5, -29)), 'ff70a0'); s.eyes(1, -12.4, 3.2, s.eye); s.mouth(1, -9.6, s.mou)
def mochi(s):  # 찰떡 모찌: 잡으면 둘로 갈라진다
    feet(s, 'e89ab0', 4, 2)
    s.fill(s.el(0, -9, 11, 9), 'fff6f8', gloss=True); s.fill(s.el(0, -4, 10.4, 4), 'ffe0ea', edge=False)
    s.eyes(1, -9, 3.6, s.eye, 3, 3); s.mouth(1, -5.6, s.mou)
    s.fill(s.poly((-5, -17), (-9, -21), (-2, -19)) | s.poly((3, -18), (6, -23), (8, -16)), '7cc85a'); s.fill(s.el(1, -18, 3), '9cdc70', gloss=True)
    a = s.arm; [s.fill(s.el(k * 11, -8 - a * 3, 2.8, 3.2), 'fff6f8') for k in (-1, 1)]
def wisp(s):  # 시나몬 유령: 등 뒤로 돌아온다
    s.up += 4
    s.fill(s.el(0, -13, 9, 9) | s.poly((-9, -13), (9, -13), (11, -2 + s.leg), (6, -4), (3, 0), (-1, -4), (-5, -1 - s.leg), (-8, -5)), 'c87848', gloss=True)
    m = s.fill(s.ring(0, -14, 7, 1.6), 'f0b878', flat=True, edge=False); s.fill(s.el(1.4, -11, 6.6, 5), '4a2030', flat=True)
    for k in (-1, 1):
        if s.eye == 'x': s.eyes(1.4, -11, 3, 'x', col='ffe070', blush=None); break
        s.dot(1.4 + k * 3, -11, 'ffe070', 2, 3); s.dot(1.4 + k * 3, -11, 'ff7a3c', 1, 1)
    a = s.arm; s.fill(s.line(3, (9, -9), (17, -12 - a * 7)), 'a85a30'); s.tone(s.line(1, (10, -10), (17, -13 - a * 7)), 'f0b878', .8)
def fount(s):  # 초코 분수: 제자리에서 사방으로 뿜는다
    s.fill(s.el(0, -3, 14, 4), 'fff0e0', gloss=True); s.fill(s.el(0, -5, 11, 2.6), '6a3426', flat=True)
    s.fill(s.rect(-7, -20, 7, -4, 3), 'ffe0c8', gloss=True); s.eyes(0, -11, 3, s.eye, blush='ff7a4a'); s.mouth(0, -8, s.mou)
    s.fill(s.el(0, -21, 10, 3), 'fff0e0'); s.fill(s.el(0, -22, 8, 2), '6a3426', flat=True)
    [s.fill(s.line(2.4, (x, -21), (x * 1.25, -7)), '6a3426', flat=True) for x in (-8.6, 8.6)]
    h = 27 + s.arm * 3; s.fill(s.poly((-3, -21), (3, -21), (4, -h), (-4, -h)), '7c4430', gloss=True); s.fill(s.el(0, -h, 5, 3), '94563e', gloss=True)
    [s.fill(s.el(x, -h - 3 - s.arm * 2, 1.6), '7c4430') for x in (-6, 6)]
cast.FOES.update({'cup': (cup, 38, 32), 'roll': (roll, 38, 30), 'boba': (boba, 34, 36), 'mochi': (mochi, 34, 32), 'wisp': (wisp, 44, 34), 'fount': (fount, 38, 42)})

# ---------------- 보스 ----------------
def mole(s):  # 타르트 두더지 대장
    a = s.arm; feet(s, 'ffb0a0', 12, 5)
    s.fill(s.el(0, -24, 25, 23), '8a5a48', gloss=True); s.fill(s.el(3, -17, 16, 14), 'c89478', edge=False)
    for k in (-1, 1):
        x, y = k * 27, -22 - a * 15 * (1 if k > 0 else .7)
        s.fill(s.line(9, (k * 17, -24), (x, y)), '8a5a48'); s.fill(s.el(x, y, 7, 7), 'ffc0b0', gloss=True)
        [s.fill(s.poly((x + k * 3 + i * 3.4 - 2, y - 3), (x + k * 6 + i * 4, y - 13), (x + k * 3 + i * 3.4 + 2, y - 3)), 'fff4e0') for i in (-1, 0, 1)]
    s.eyes(3, -31, 7, s.eye, 6, 4); s.fill(s.el(4, -24, 6, 4.6), 'ff7a90', gloss=True)
    s.mouth(4, -17, s.mou); [s.dot(x, -15 if s.mou == 'D' else -17, 'ffffff', 3, 4) for x in (2, 6)]
    [s.fill(s.line(1, (4 + k * 8, -23 + i), (4 + k * 16, -25 + i * 3)), 'fff0e0', flat=True) for k in (-1, 1) for i in (0, 2)]
    # 딸기 타르트 헬멧
    s.fill(s.poly((-21, -40), (21, -40), (17, -52), (-17, -52)), 'e8ac58', gloss=True); [s.tone(s.line(1.4, (x, -40), (x * .84, -52)), 'a8641c', .6) for x in range(-18, 20, 6)]
    s.fill(s.el(0, -52, 19, 5), 'fff0b8'); [(s.fill(s.el(x, y, 5, 5.6), 'f03050', gloss=True), s.dot(x - 1, y, 'ffe890'), s.dot(x + 2, y + 2, 'ffe890')) for x, y in ((-11, -55), (0, -58), (11, -55))]
    s.fill(s.el(0, -46, 5), 'ffe070', gloss=True); s.fill(s.el(0, -46, 2.6), 'ffffff', flat=True)
def gelato(s):  # 젤라또 마술사
    a = s.arm; s.up += 3
    s.fill(s.poly((-11, -46), (11, -46), (27, -4), (18, -8), (10, -2), (0, -7), (-10, -2), (-18, -8), (-27, -4)), '7a50d8', gloss=True)
    s.fill(s.poly((-9, -44), (9, -44), (13, -8), (0, -11), (-13, -8)), 'fff0f8'); [s.fill(s.el(0, y, 2), 'ff70a8', gloss=True) for y in (-32, -24, -16)]
    s.fill(s.poly((-9, -40), (0, -36), (-9, -31)) | s.poly((9, -40), (0, -36), (9, -31)), 'f04868', gloss=True)
    s.fill(s.el(-9, -52, 11, 9), 'ff9ec0', gloss=True); s.fill(s.el(9, -52, 11, 9), '9cf0d8', gloss=True); s.fill(s.el(0, -55, 13, 12), 'fff4d8', gloss=True)
    s.eyes(2, -54, 5.4, s.eye, 6, 4); s.mouth(2, -47.6, s.mou); s.fill(s.line(1.4, (-4, -50), (1, -51)) | s.line(1.4, (4, -51), (9, -50)), '5a2a44', flat=True)
    # 콘 모자
    s.fill(s.el(0, -65, 19, 4), 'c87c40', gloss=True); h = s.fill(s.poly((-11, -66), (11, -66), (3, -90), (-2, -90)), 'e8ac58'); [s.tone(s.line(1.2, (i * 6 - 12, -66), (i * 6, -90)) & h, 'a8641c', .6) for i in range(5)]; [s.tone(s.line(1.2, (i * 6 + 0, -66), (i * 6 - 12, -90)) & h, 'a8641c', .6) for i in range(5)]
    s.fill(s.rect(-12, -70, 12, -65, 1), 'f04868'); s.fill(s.star(0, -91, 4.4), 'ffe050', flat=True)
    for k in (-1, 1):
        x, y = k * 26, -32 - a * 13 * (1 if k > 0 else .6); s.fill(s.line(6, (k * 11, -40), (x, y)), '7a50d8'); s.fill(s.el(x, y, 4.6), 'ffffff', gloss=True)
        if k > 0: s.fill(s.line(2.4, (x, y), (x + 5, y - 17)), '4a2036'); s.fill(s.line(2.4, (x + 4, y - 14), (x + 5, y - 17)), 'ffffff', flat=True); s.fill(s.star(x + 5, y - 20, 4), 'ffe050', flat=True)
        else: [s.fill(s.rect(x - 8 + i * 4, y - 13 + abs(i - 1) * 2, x - 3 + i * 4, y - 4, 1), c) for i, c in enumerate(('ffffff', 'ffd0e0', 'ffffff'))]
def fondue(s):  # 퐁듀 마녀
    a = s.arm
    # 냄비
    [s.fill(s.line(4, (k * 15, -6), (k * 20, 0)), '5a3a3a') for k in (-1, 1)]
    s.fill(s.el(0, -17, 32, 16) & ~s.rect(-50, -50, 50, -20), 'd83c40', gloss=True); s.fill(s.rect(-33, -25, 33, -18, 3), 'f05850', gloss=True); [s.fill(s.ring(k * 34, -20, 5, 2.4), '5a3a3a') for k in (-1, 1)]
    s.fill(s.el(0, -25, 30, 6), 'ffb028', gloss=True); [s.fill(s.el(x, -24 - (a > 0) * 2, r, r * .7), 'ffe070', gloss=True) for x, r in ((-20, 3.4), (21, 4), (-13, 2))]
    [s.fill(s.rect(x - 3, -22, x + 3, y, 3), 'ffb028') for x, y in ((-24, -10), (-6, -13), (12, -8), (26, -13))]
    # 마녀
    s.fill(s.poly((-9, -44), (9, -44), (14, -24), (-14, -24)), '6a3a8a', gloss=True); s.fill(s.poly((-5, -42), (5, -42), (0, -33)), 'ffb028')
    s.fill(s.el(-11, -48, 5, 9) | s.el(11, -48, 5, 9), 'ff8a3c'); s.fill(s.el(0, -52, 13, 11.5), 'ffe0b8', gloss=True); s.fill(s.el(0, -59, 13, 5) & ~s.el(2, -52, 10, 8), 'ff8a3c')
    s.eyes(2, -51, 5, s.eye, 5, 4, blush='ff7a4a'); s.mouth(2, -45.6, s.mou)
    s.fill(s.el(0, -61, 23, 4.6), '5a2c70', gloss=True); s.fill(s.poly((-13, -62), (13, -62), (6, -78), (12, -88), (-3, -80)), '6a3a8a', gloss=True); s.fill(s.rect(-13, -66, 12, -62, 1), 'ffb028'); s.fill(s.el(0, -64, 3), 'ffe070', gloss=True)
    # 국자와 꼬치
    x, y = 25, -38 - a * 12; s.fill(s.line(5, (9, -40), (x, y)), '6a3a8a'); s.fill(s.line(2.6, (x, y + 8), (x + 3, y - 24)), 'c0c8d8'); s.fill(s.el(x + 3, y - 28, 7, 5.4), 'd8e0ec', gloss=True); s.fill(s.el(x + 3, y - 30, 5, 2.4), 'ffb028', flat=True)
    x, y = -24, -38 - a * 8; s.fill(s.line(5, (-9, -40), (x, y)), '6a3a8a'); s.fill(s.line(2, (x, y + 8), (x - 3, y - 18)), 'c0c8d8'); s.fill(s.rect(x - 8, y - 25, x + 2, y - 15, 1.5), 'f0c878', gloss=True)
def fake(s): gelato(s); s.tone(s.a[..., 3] > 0, 'c8f4ff', .45)  # 허상은 물빛
cast.BOSS.update({'mole': (mole, 90, 72), 'gelato': (gelato, 84, 104), 'fondue': (fondue, 92, 98), 'fake': (fake, 84, 104)})

# ---------------- 기술 아이콘 ----------------
def wave_(s, x, c): s.fill(s.el(x, 0, 6, 9.6) & ~s.el(x - 4, 0, 6, 9), c, flat=True)
icons.UI.update({
    's_gale': lambda s: [wave_(s, x, c) for x, c in ((-6, K), (0, Y), (6, W))],
    's_guard': lambda s: (s.fill(s.poly((-9, -8), (0, -11), (9, -8), (8, 3), (0, 11), (-8, 3)), B, gloss=True), s.fill(s.poly((-5, -5), (0, -7), (5, -5), (4, 2), (0, 6), (-4, 2)), W, flat=True), s.fill(s.heart(0, -1, 3), R, flat=True)),
    's_flit': lambda s: (s.fill(s.poly((2, -12), (-8, 2), (-1, 2), (-3, 12), (8, -3), (1, -3)), Y, gloss=True), [s.fill(s.line(1.8, a, b), W, flat=True) for a, b in (((-11, -8), (-5, -4)), ((11, 8), (5, 5)))]),
    's_crack': lambda s: [s.fill(s.star(x, y, r, 8, .55), c) for x, y, r, c in ((-7, 6, 4, O), (-1, 1, 5.4, O), (6, -5, 6.6, Y))],
    's_shout': lambda s: (s.fill(s.poly((-11, -3), (-6, -3), (2, -9), (2, 9), (-6, 3), (-11, 3)), O, gloss=True), [s.fill((s.ring(2, 0, r, 2)) & ~s.rect(-20, -20, 4, 20) & (abs(s.y) < s.x * .9), Y, flat=True) for r in (7, 11)]),
    's_whirl': lambda s: (s.fill(s.poly((-9, -5), (9, -5), (0, 11)), WAF, gloss=True), s.fill(s.el(0, -5, 9.4, 3.4), R, gloss=True), s.fill(s.rect(-1.4, -11, 1.4, -5), W), s.fill(s.line(1.8, (-11, 6), (-6, 9)), W, flat=True), s.fill(s.line(1.8, (11, 6), (6, 9)), W, flat=True)),
    's_flip': lambda s: (s.fill((s.ring(1, 1, 8, 2.6)) & ~s.rect(-20, 2, 2, 20), B), s.fill(s.poly((-11, 0), (-3, 0), (-7, 7)), B), s.fill(s.star(4, 3, 4.6, 8, .5), Y, flat=True)),
    's_snipe': lambda s: (s.fill(s.ring(2, -2, 8, 2), R), [s.fill(s.rect(a, b, c, d), R, flat=True) for a, b, c, d in ((1, -12, 3, -7), (1, 3, 3, 8), (-8, -3, -3, -1), (7, -3, 12, -1))], s.fill(s.el(2, -2, 3), Y, gloss=True), s.fill(s.line(2, (-11, 11), (-5, 5)), W, flat=True)),
    's_buddy': lambda s: (s.fill(s.poly((-8, 8), (-9, 2), (-5, -6), (5, -6), (9, 2), (8, 8)), '70e070', gloss=True), s.eyes(0, 1, 3, 'o', 3, 2), s.mouth(0, 5), s.fill(s.poly((0, -11), (3, -6), (-3, -6)), R)),
    's_ult_sword': lambda s: (s.fill(s.star(0, 0, 11.4, 8, .5), R), [s.fill(s.line(3, (k * -7, 7), (k * 7, -7)), c) for k, c in ((1, W), (-1, Y))]),
    's_ult_great': lambda s: (s.fill(s.rect(-9, 1, 9, 8, 1.5), 'f0b470'), s.fill(s.rect(-9, -2, 9, 3, 2), K, gloss=True), s.fill(s.rect(-5.5, -7, 5.5, -1, 1.5), W), s.fill(s.el(0, -9, 2.8), R, gloss=True), [s.fill(s.line(1.6, (x, -11), (x, -6)), Y, flat=True) for x in (-9, 9)]),
    's_ult_bow': lambda s: [(s.fill(s.line(1.8, (x - 5, y - 6), (x, y)), c, flat=True), s.fill(s.star(x, y, r), c, gloss=True)) for x, y, r, c in ((-4, -4, 4.4, B), (6, -1, 4.6, K), (0, 6, 5.4, Y))],
})
icons.UI.pop('s_ult')

# ---------------- 전투에서 쓰는 그림 ----------------
def bigcake(s):
    def tier(w, y0, y1, c, d):
        s.fill(s.rect(-w, y0, w, y1, 3), c); m = s.rect(-w - 1, y0 - 4, w + 1, y0 + 4, 3)
        for i in range(-int(w / 5), int(w / 5) + 1): m |= s.el(i * 5, y0 + 4 + i * 7 % 4, 3, 5)
        s.fill(m, d, gloss=True)
    tier(56, -34, 0, 'f0b470', 'ff90b8'); tier(40, -66, -38, 'fff0d8', 'fff8f4'); tier(24, -92, -70, 'f0b470', '9cf0d8')
    [s.fill(s.el(x, -38, 5), 'f03050', gloss=True) for x in (-46, -46 / 2, 23, 46)]; s.fill(s.el(0, -100, 8), 'f03050', gloss=True); s.fill(s.line(2, (0, -106), (5, -114)), '3c9c48')
def bud(f):
    def g(s):
        s.sq = .12 * f; s.fill(s.poly((-7, 0), (-8, -5), (-5, -13), (5, -13), (8, -5), (7, 0)), '70e070', gloss=True); s.eyes(1.4, -7, 2.6, '!' if f else 'o', blush='ff9ab0'); s.mouth(1.4, -3.6, 'o' if f else 'u')
        s.fill(s.poly((-7, -13), (7, -13), (2, -20)), 'f04060', gloss=True); s.fill(s.el(2, -20, 2), W); a = 9 - 3 * f; s.fill(s.line(3, (a - 2, -11), (a + 2, -7), (a - 2, -2)), 'd08838'); s.fill(s.line(1, (a - 2, -11), (a - 2, -2)), 'ffffff', flat=True)
    return g
def mound(s): s.fill(s.el(0, -4, 17, 7) | s.el(-6, -9, 6, 5) | s.el(5, -10, 7, 5), 'a86a48', gloss=True); [s.fill(s.el(x, y, 2.4, 2), 'e8ac58') for x, y in ((-11, -5), (2, -12), (10, -6), (-3, -4))]
def dojo(s):  # 수련장: 막대사탕 기둥과 과녁
    s.fill(s.rect(-46, -8, 46, 0, 2), 'c88848'); [s.tone(s.rect(x, -8, x + 1, 0), '8a5024', .7) for x in range(-44, 46, 11)]
    s.fill(s.rect(-36, -44, 36, -7), '7a3a4c'); s.fill(s.rect(-33, -42, 33, -7), 'ffe8c0', flat=True, edge=False); [s.tone(s.rect(x, -42, x + 1.4, -7), 'd8a868', .8) for x in (-22, -11, 0, 11, 22)]; s.tone(s.rect(-33, -25, 33, -23.6), 'd8a868', .8)
    for x in (-39, 39): m = s.fill(s.rect(x - 4, -48, x + 4, 0, 2), W); [s.tone(s.line(3, (x - 6, y), (x + 6, y - 8)) & m, R, .95) for y in range(-42, 8, 10)]
    s.fill(s.poly((-60, -44), (-50, -58), (50, -58), (60, -44), (48, -48), (-48, -48)), '58b0d8', gloss=True); s.fill(s.poly((-44, -57), (-32, -72), (32, -72), (44, -57)), '58b0d8', gloss=True); s.fill(s.rect(-34, -75, 34, -70, 2), W); drips = town.drips; drips(s, -44, 44, -56, 'ffffff', 4)
    [s.fill(s.poly((k * 34, -74), (k * 42, -82), (k * 38, -70)), GOLD) for k in (-1, 1)]
    s.fill(s.el(-17, -23, 11), W); [s.fill(s.el(-17, -23, r), c, flat=True, edge=False) for r, c in ((9, R), (6, W), (3, R))]; s.fill(s.line(1.6, (-16, -24), (-6, -33)), 'a05a30'); s.fill(s.poly((-7, -35), (-2, -36), (-4, -31)), Y)
    s.fill(s.line(3, (17, -7), (17, -26)), 'c87c40'); s.fill(s.line(3, (8, -21), (26, -21)), 'c87c40'); s.fill(s.rect(11, -24, 23, -11, 3), 'f0d8a0', gloss=True); s.fill(s.el(17, -30, 6.6), 'fff0d0', gloss=True); s.eyes(17, -30, 2.4, 'x', blush=None)
    town.sign(s, 0, -62, lambda a: [a.fill(a.line(3, (k * -7, 7), (k * 6, -7)), c) for k, c in ((1, 'e0e8f4'), (-1, R))])
town.PROP['b_dojo'] = (dojo, 128, 92)

def extra(add):
    def mk(n, w, h, f, oy=None): s = S(w, h, w / 2, h / 2 if oy is None else oy); f(s); add(n, s.outline())
    mk('bigcake', 124, 122, bigcake, 118); mk('buddy0', 32, 28, bud(0), 26); mk('buddy1', 32, 28, bud(1), 26); mk('mound', 44, 24, mound, 20)
    mk('starfall', 26, 26, lambda s: (s.fill(s.poly((2, -2), (-9, -11), (-4, 2)), K, flat=True), s.fill(s.star(3, 3, 8), Y, gloss=True)))
    mk('bigarrow', 60, 22, lambda s: (s.fill(s.line(4, (-26, 0), (12, 0)), W), [s.tone(s.line(2, (x, 3), (x + 4, -3)), R, .95) for x in range(-24, 12, 7)], s.fill(s.poly((8, -8), (27, 0), (8, 8)), Y, gloss=True), s.fill(s.poly((-28, -7), (-18, 0), (-28, 7)), K)))
