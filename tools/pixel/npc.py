"""마을 사람들: 점 눈을 한 동물 장인들. npc_<자리>_0, 1은 숨 쉬는 두 장"""
import math
from sixth import H, rgb, mix, np, binary_dilation
K, CREAM = '1b1428', 'f2e2c4'
class N(H):
    def torso(s, col, legs, wide=0, robe=False, trim=None):
        for k in (-1, 1): s.fill(s.el(k * 3.1, -1.8, 2.7, 2.1), legs, shade=1)
        s.up += s.bob
        s.fill(s.el(-6.4 - wide, -7.4, 2.5, 3.6, .25), col, shade=1); s.fill(s.el(6.4 + wide, -7.4, 2.5, 3.6, -.25), col, shade=1)
        s.fill(s.poly((-4.6 - wide, -12), (4.6 + wide, -12), (8 + wide, -.8), (-8 - wide, -.8)) if robe else s.poly((-4.8 - wide, -12), (4.8 + wide, -12), (6.2 + wide, -3), (-6.2 - wide, -3)), col, shade=2)
        if trim: s.fill(s.poly((-7.8 - wide, -2.6), (7.8 + wide, -2.6), (8.2 + wide, -.6), (-8.2 - wide, -.6)) if robe else s.rect(-6 - wide, -4.8, 6 + wide, -3.2), trim, shade=1)
    def paws(s, col, wide=0): s.fill(s.el(-7.2 - wide, -4.6, 2, 1.9), col, shade=1); s.fill(s.el(7.2 + wide, -4.6, 2, 1.9), col, shade=1)
    def face(s, col, muzzle=None, nose=K, rx=9.6, ry=7.6, y=-17.6):
        s.fill(s.el(0, y, rx, ry), col, shade=2)
        if muzzle: s.fill(s.el(1.4, y + 3.4, 4.6, 3), muzzle, edge=False, shade=1)
        g = ['DDD'] if s.shut else ['DD', 'DD', 'DD']
        for k in (-1, 1): s.bit(1.4 + 4.3 * k - 1, y - .6 + (1 if s.shut else 0), g, {'D': K})
        if nose: s.bit(.6, y + 2, ['NN'], {'N': nose})
    def apron(s, col, band): s.fill(s.poly((-3.6, -11), (3.6, -11), (5, -2), (-5, -2)), col, shade=1); s.fill(s.rect(-5, -6.6, 5, -5.2), band, flat=True, edge=False)
def smith(s):  # 곰 대장장이: 가죽 앞치마, 이마에 올린 고글, 큰 망치
    s.fill(s.line(2, (10, -2), (12.6, -19)), '7a4c30', shade=1); s.fill(s.rect(7.4, -24, 18, -17.6, 1), '8a94a8', shade=2)
    s.torso('5c6a86', '4a3428', 1.4); s.apron('a0623a', '5e3826'); s.paws('8a5636', 1.4)
    for k in (-1, 1): s.fill(s.el(k * 7.4, -24, 3.4, 3.2), '8a5636', shade=1); s.fill(s.el(k * 7.4, -23.6, 1.6, 1.5), 'd09a70', edge=False, flat=True)
    s.face('8a5636', 'd8a878'); s.fill(s.rect(-9.4, -23.6, 9.4, -21.6), '3a2c38', shade=1)
    for k in (-1, 1): s.fill(s.el(k * 3.6 + .6, -22.8, 3, 2.6), 'd8a040', shade=1); s.fill(s.el(k * 3.6 + .6, -22.8, 1.6, 1.4), '9ce0e8', edge=False, flat=True)
def sell(s):  # 양 상인: 솜사탕 털, 말린 뿔, 등짐
    s.fill(s.rect(-12, -19, -4, -5, 2), '8a5a3a', shade=2); s.fill(s.rect(-12, -22, -4, -18, 1.6), 'c04a5a', shade=1)
    s.torso('c8566c', '4a3040', .4, True, 'f0d8b8'); s.apron('f2e2c4', 'c8566c'); s.paws('4a3040', .4)
    s.fill(s.el(0, -21, 10.8, 8.2) | s.el(-9, -18, 4, 4) | s.el(9, -18, 4, 4) | s.el(-4, -27, 4.4, 3.6) | s.el(4, -27.4, 4.4, 3.6), 'f0cfd8', shade=2)
    s.face('5a4250', None, 'd88a98', 7.8, 6.4, -17); [s.bit(1.4 + 4.3 * k - 1, -17.6, ['WW'] if s.shut else ['WW', 'WW', 'WW'], {'W': 'ffe8b0'}) for k in (-1, 1)]
    for k in (-1, 1): s.fill(s.ring(k * 10.4, -19, 4, 2.2), 'd8b070', shade=1)
def codex(s):  # 부엉이 사서: 동그란 안경과 두꺼운 책
    s.torso('3c4a7c', '3a2c38', .8, True, 'd8a848'); s.fill(s.poly((-3, -12), (3, -12), (0, -6)), CREAM, shade=1)
    for k in (-1, 1): s.fill(s.poly((k * 4, -24), (k * 11.4, -30), (k * 10, -20)), '7a6250', shade=1)
    s.fill(s.el(0, -18.4, 10.2, 8.4), '7a6250', shade=2); s.fill(s.el(-3.4, -17.6, 4.6, 5) | s.el(4.6, -17.6, 4.6, 5), 'e8d4b0', edge=False, shade=1)
    for k in (-1, 1): s.fill(s.ring(.6 + 4.2 * k, -18, 3.9, 1.1), 'e0b050', flat=True, edge=False); s.bit(-.4 + 4.2 * k, -18.6 + s.shut, ['DD'] if s.shut else ['DD', 'DD'], {'D': K})
    s.fill(s.poly((-.8, -16.4), (2.4, -16.4), (.8, -12.8)), 'e8a040', shade=1)
    s.fill(s.rect(-6, -9.6, 7, -2.6, 1), '9c3c48', shade=1); s.fill(s.rect(-4.6, -8.4, 5.6, -7.4), 'e0b050', flat=True, edge=False); s.paws('7a6250', -.4)
def board(s):  # 여우 전령: 깃털 달린 초록 모자와 편지 가방
    s.fill(s.el(-11, -7, 5.4, 3.6, -.7), 'd8702c', shade=1); s.fill(s.el(-14, -10.6, 2.6, 2.4), CREAM, shade=1, edge=False)
    s.torso('4c7a58', '4a3428', 0, False, 'c89850'); s.fill(s.line(1.8, (-5, -12), (6, -4)), '8a5a34', shade=1); s.fill(s.rect(3.6, -7, 11, -1.4, 1), 'a86c3c', shade=1); s.bit(6.6, -4.6, ['YY'], {'Y': 'ffd76a'}); s.paws('4a3040')
    for k in (-1, 1): s.fill(s.poly((k * 3, -23), (k * 10.6, -31), (k * 10, -19)), 'd8702c', shade=1); s.fill(s.poly((k * 6, -24), (k * 9.4, -28), (k * 9, -21)), '4a2a30', edge=False, flat=True)
    s.face('d8702c', CREAM, K); s.fill(s.poly((-10.4, -22), (10.6, -22.6), (6, -28), (-7, -29)), '3e6a4c', shade=1); s.fill(s.poly((-11.4, -21.4), (12.4, -22.4), (11, -24), (-10.4, -23.4)), '2f5340', shade=1); s.fill(s.poly((4, -25), (9.6, -34), (8.6, -25)), 'e8c04c', shade=1)
def dojo(s):  # 토끼 사범: 도복, 검은 띠, 붉은 머리띠
    s.torso('e6dcc8', 'e6dcc8', .2); s.fill(s.line(1.3, (-4, -12), (2, -6)), '8a7a70', flat=True, edge=False); s.fill(s.line(1.3, (4, -12), (0, -7)), '8a7a70', flat=True, edge=False); s.fill(s.rect(-6.2, -6, 6.2, -4.2), '2c2438', shade=1); s.fill(s.poly((1, -5), (4, -5), (5, -.6), (2.6, -1)), '2c2438', shade=1); s.paws('d8d0cc')
    for k, r in ((-1, -.18), (1, .5)): s.fill(s.el(k * 4.8 + (2 if k > 0 else 0), -29.6, 2.9, 7.4, r), 'd8d0cc', shade=1); s.fill(s.el(k * 4.8 + (2 if k > 0 else 0), -29, 1.2, 4.8, r), 'c88a90', edge=False, flat=True)
    s.face('d8d0cc', None, 'c87a84'); s.fill(s.poly((-9.8, -22.4), (9.8, -22.4), (9.4, -20.2), (-9.4, -20.2)), 'c03a44', shade=1); s.fill(s.poly((-9, -21.8), (-15, -18 + s.bob), (-13.4, -23)), 'c03a44', shade=1)
    s.bit(-3.8, -19.8, ['DDD.', '..DD'], {'D': '8a7a80'}); s.bit(4.8, -19.8, ['.DDD', 'DD..'], {'D': '8a7a80'})
def gacha(s):  # 너구리 도박사: 실크해트와 보라 조끼, 손끝의 금화
    s.fill(s.el(-11, -5.6, 5, 3, -.6), '6a6472', shade=1); [s.tone(s.line(1.6, (x, -11), (x - 2, 0)), '2c2438', .8) for x in (-9, -13)]
    s.torso('6a4a94', '2c2438', 0, False, 'e0b050'); s.fill(s.poly((-2.2, -12), (2.2, -12), (0, -5)), CREAM, shade=1); s.bit(-1.6, -11.6, ['R.R', '.R.'], {'R': 'd8485a'}); s.paws(CREAM)
    for k in (-1, 1): s.fill(s.el(k * 8, -23.4, 2.8, 2.8), '6a6472', shade=1)
    s.face('8a8494', CREAM, None); s.fill(s.el(-3, -17, 3.6, 2.5, -.3) | s.el(5.8, -17, 3.6, 2.5, .3), '2c2438', edge=False, flat=True); [s.bit(1.4 + 4.3 * k - 1, -17.8 + s.shut, ['WW'] if s.shut else ['WW', 'WW'], {'W': 'ffe8b0'}) for k in (-1, 1)]; s.bit(.6, -15, ['NN'], {'N': K})
    s.fill(s.rect(-5.6, -33, 6.4, -23, 1), '3a2c58', shade=2); s.fill(s.rect(-5.4, -26.4, 6.2, -24.2), 'd8485a', flat=True, edge=False); s.fill(s.rect(-9.4, -24.4, 10.2, -22.2, 1), '3a2c58', shade=1)
    s.fill(s.el(9.8, -9 - s.bob * 2, 2.5), 'ffc84a', shade=1)
def wear(s):  # 사자 문장관: 갈기와 붉은 망토, 두루마리
    s.fill(s.poly((-5, -13), (5, -13), (10.6, -1), (-11, -.4)), 'a8323e', shade=2); s.torso('d8c8a0', '5a3a30', .2, False, 'a8323e'); s.fill(s.star(0, -8.6, 2.6), 'e0a83c', flat=True, edge=False); s.paws('d8a050')
    m = s.el(0, -18.4, 12, 10.4); 
    for i in range(12): m |= s.el(11.4 * math.cos(i * .524), -18.4 + 9.8 * math.sin(i * .524), 3)
    s.fill(m, 'a85428', shade=2); s.face('e0aa58', CREAM, K, 8, 6.8, -17.4); s.fill(s.poly((-6, -24), (-6.6, -31), (-2.6, -27.6), (.6, -32), (3.8, -27.6), (7.6, -31), (7, -24)), 'f0c048', shade=1)
    s.fill(s.rect(5.6, -9.4, 9.4, -1, 1), CREAM, shade=1); s.fill(s.rect(5, -10.4, 10, -8.8), 'a8323e', flat=True)
def pet(s):  # 목장지기: 밀짚모자를 쓴 꼬마 염소, 머리 위의 병아리
    s.torso('6a8ab8', '5a3a2c', -.2); s.fill(s.rect(-4.4, -9, 4.4, -2.8, 1), '8a5a34', shade=1); s.fill(s.rect(-4.4, -12, -2.6, -8), '8a5a34', flat=True); s.fill(s.rect(2.6, -12, 4.4, -8), '8a5a34', flat=True); s.paws('efe4d0', -.2)
    for k in (-1, 1): s.fill(s.el(k * 10, -18, 3.6, 1.9, k * .5), 'd8c8b0', shade=1)
    s.face('efe4d0', None, 'c8808a', 8.8, 7.2); s.fill(s.poly((-.6, -11.4), (3, -11.4), (1.4, -8.4)), 'd8c8b0', shade=1)
    s.fill(s.el(0, -23.6, 13, 3.4), 'd8a850', shade=1); s.fill(s.el(0, -26, 7, 4.6), 'e4b860', shade=2); s.fill(s.rect(-7, -25, 7, -23.4), 'a8483c', flat=True, edge=False)
    s.fill(s.el(3, -32, 3.6, 3.2), 'ffd860', shade=1); s.bit(3.6, -33, ['D'], {'D': K}); s.bit(6, -32, ['OO'], {'O': 'e8843c'})
FOLK = {'smith': smith, 'sell': sell, 'codex': codex, 'board': board, 'dojo': dojo, 'gacha': gacha, 'wear': wear, 'pet': pet}
def keeper(mood):  # 상점 계산대 뒤의 양 상인, 크게. 0 평소 1 눈 감음 2 기쁨 3 시무룩
    def f(s):
        W, D, V = 'e8c4d0', '54404c', 'b04858'; s.fill(s.rect(-31, -40, -13, -6, 3), '8a5a3a', shade=2); s.fill(s.rect(-32, -47, -12, -38, 3), 'b04050', shade=2)
        s.up = 3 if mood == 2 else 0; s.fill(s.poly((-15, -32), (15, -32), (27, 2), (-27, 2)), V, shade=3); s.fill(s.poly((-9, -31), (9, -31), (13, 2), (-13, 2)), CREAM, shade=2); s.fill(s.rect(-12, -12, 12, -9), V, flat=True, edge=False); s.fill(s.rect(-6, -9, 6, -3, 1), 'd8c098', shade=1)
        for k in (-1, 1):  # 팔
            if mood == 2: s.fill(s.line(7, (k * 16, -26), (k * 27, -38)), V, shade=2); s.fill(s.el(k * 29, -41, 4.6, 4.6), D, shade=1)
            else: y = 2 if mood == 3 else 0; s.fill(s.line(8, (k * 18, -26), (k * 25, -12 + y), (k * 17, -7 + y)), V, shade=2); s.fill(s.el(k * 14, -6 + y, 4.6, 4), D, shade=1)
        s.fill(s.el(0, -50, 24, 19) | s.el(-20, -40, 9, 9) | s.el(20, -40, 9, 9) | s.el(-10, -66, 10, 8) | s.el(9, -67, 11, 8) | s.el(-21, -56, 7, 7) | s.el(21, -56, 7, 7), W, shade=3)
        for x, y in ((-12, -66), (8, -68), (-20, -42), (21, -42)): s.a[s.ring(x, y, 4.6, 1.2, 4) & (s.y < y + 1) & (s.a[..., 3] > 0), :3] = rgb('f8e4e4')
        s.fill(s.el(0, -43, 17, 14), D, shade=2); s.fill(s.poly((-13, -52), (-4, -54), (-7, -46)) | s.poly((-5, -54), (5, -54), (1, -47)) | s.poly((4, -54), (13, -52), (8, -46)), W, shade=1)
        for k in (-1, 1):
            s.fill(s.el(k * 21, -39 + (3 if mood == 3 else 0), 6.6, 3.6, k * .4), D, shade=1); s.fill(s.ring(k * 24, -50, 9, 5.4), 'd0a468', shade=2); s.fill(s.el(k * 24, -50, 2.4), 'd0a468', shade=1); [s.dot(k * 24 + x, -50 + y, '9a7040', 2, 1) for x, y in ((-7, -3), (4, -6), (4, 5))]
            X = 1 + k * 7
            if mood in (1, 2): s.bit(X - 2, -43, ['WWWW'] if mood == 1 else ['.WW.', 'W..W'], {'W': 'ffe8b0'})
            else: s.bit(X - 1.5, -46, ['LLL', 'LLL', 'WWW', 'WWW', 'WWW'] if not mood else ['WWW', 'WWW', 'WWW'], {'W': 'ffd88c', 'L': 'fff6d8'})
            if mood == 3: s.bit(X - 2, -48, ['..DD', 'DD..'] if k < 0 else ['DD..', '..DD'], {'D': K})
        s.bit(-.5, -38, ['NNN', '.N.'], {'N': 'd88a98'}); s.bit(-1.5, -34, {2: ['MMMMM', '.RRR.'], 3: ['.MMM.', 'M...M']}.get(mood, ['M...M', '.MMM.']), {'M': 'c89aa4', 'R': 'd8485a'})
        s.fill(s.poly((-9, -33), (9, -33), (0, -25)), 'd8a848', shade=1); s.fill(s.el(0, -29, 2.6), 'ffd86a', shade=1); s.up = 0
    return f
def extra(add):
    for i in range(4): s = N(84, 84, 42, 80); keeper(i)(s); add(f'sheep{i}', s.outline())
    for n, f in FOLK.items():
        for i in range(2):
            s = N(48, 48); s.bob, s.shut = (0, 1)[i], False; f(s); add(f'npc_{n}_{i}', s.outline())
        s = N(48, 48); s.bob, s.shut = 0, True; f(s); add(f'npc_{n}_2', s.outline())
