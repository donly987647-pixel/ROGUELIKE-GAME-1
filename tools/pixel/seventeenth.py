"""일반, 희귀, 영웅 장비의 네 번째부터 여섯 번째 생김새 (d, e, f)"""
import math
import icons, third, fourteenth
from lib import *
from icons import sword, stripes, grid, drip, bow, mail, mitt, boot, ring, neck, cap, R, G, B, Y, P, W, C, O, M, K, WAF, GOLD, STEEL, CARA
from third import stick, swirl, puff, wings, petals, moon, flake, ringy, dg
from more import deco
from fourteenth import cape, belt, heart, star, pts, rows
BREAD, NUT, TIN = 'e0b070', '8a5a38', 'b4c0d0'
def on(k, c=W): return lambda s: deco(k, c)(s)
def g(f, a, b, k=None, col=W):  # 부위 틀에 바탕, 테두리, 무늬를 얹는다
    return lambda s: f(s, a, b, (lambda: deco(k, col)(s)) if k else None)

# ---------------- 검과 대검 ----------------
def cutter(s): s.fill(s.line(3, (-2, 0), (9, 0)), 'f05040'); s.fill(s.el(15, 0, 6.4), TIN, gloss=True); s.fill(s.el(15, 0, 2), 'f05040', flat=True)
def breadstick(s): m = s.fill(s.line(4.4, (-2, 0), (19, 0)), 'd89850'); [s.tone(s.line(1.1, (x, -3), (x + 2, 3)) & m, 'fff0c8', .9) for x in (3, 8, 13, 17)]
def ladle(s): s.fill(s.line(2.8, (-2, 0), (15, 0)), TIN); s.fill(s.el(19, 1, 5.6, 6.2), TIN, gloss=True); s.fill(s.el(19, -.6, 3.8, 3), 'f0b060', flat=True)
def pan(s): s.fill(s.line(3.4, (-2, 0), (11, 0)), NUT); s.fill(s.el(18, 0, 7.4), '5a6478', gloss=True); s.fill(s.el(18, 0, 5.4), '78849a', flat=True); s.fill(s.el(18, 0, 3), W, flat=True); s.fill(s.el(18, 0, 1.5), Y, flat=True)
def tray(s): s.fill(s.line(3, (-2, 0), (8, 0)), 'a05a30'); s.fill(s.rect(7, -6, 27, 6, 1.6), BREAD, gloss=True); [s.fill(s.el(x, y, 1.6), NUT, flat=True, edge=False) for x, y in ((11, -2), (17, 2), (23, -2))]
def corn(s): s.fill(s.line(3, (-2, 0), (7, 0)), '5cb850'); m = s.fill(s.el(17, 0, 10, 5), 'ffd84a', gloss=True); [s.tone(s.line(.9, (x, -6), (x, 6)) & m, 'd89820', .8) for x in range(9, 27, 3)]; s.fill(s.poly((6, -4), (13, 0), (6, 4)), '5cb850')
def jellyb(s): sword(s, 'ff7ab0', W, 26, 4.8, 'round'); [s.fill(s.el(x, y, 1.3), 'ffd0e4', flat=True, edge=False) for x, y in ((9, -1), (14, 2), (19, -1), (23, 1))]
def macasword(s): s.fill(s.line(3, (-2, 0), (24, 0)), W); [s.fill(s.rect(x, -6, x + 4, 6, 2), c, gloss=True) for x, c in ((7, K), (12, M), (17, Y), (22, P))]
icons.WPN.update({
    'sword0d': cutter, 'sword0e': breadstick, 'sword0f': lambda s: sword(s, 'c89058', G, 18, 3, 'round', stripes('8a5a30', 5)),
    'sword1d': lambda s: sword(s, 'ffb45c', W, 20, 2.6, deco=stripes('ff8030')), 'sword1e': lambda s: sword(s, '8ac8ff', Y, 21, 2.4, 'round', stripes(W, 5)), 'sword1f': lambda s: sword(s, 'b8e860', K, 20, 2.8, deco=drip('e8ffb0')),
    'sword2d': lambda s: (sword(s, 'ff7a8c', GOLD, 22, 2.6), s.fill(s.heart(3.6, 0, 3.4), W)), 'sword2e': lambda s: (sword(s, '60d8b0', W, 22, 2.6, deco=grid('b0fff0')), s.fill(s.star(3.6, 0, 4), Y)), 'sword2f': lambda s: (sword(s, '5a3a78', Y, 22, 2.8, deco=stripes('a070e0', 5))),
    'great0d': ladle, 'great0e': pan, 'great0f': tray, 'great1d': corn, 'great1e': lambda s: sword(s, M, '4a2a20', 26, 4.8, 'round', grid('4a9880')), 'great1f': lambda s: sword(s, 'b0d8ff', R, 26, 4.8, 'round', stripes(W, 5)),
    'great2d': jellyb, 'great2e': macasword, 'great2f': lambda s: (sword(s, '8a5ad0', GOLD, 27, 5), s.fill(s.star(12, 0, 3.4), Y, flat=True), s.fill(s.star(19, 0, 2.6), Y, flat=True)),
    # ---------------- 활 ----------------
    'bow0d': lambda s: bow(s, 'c8d4e0', '8a98b0'), 'bow0e': lambda s: bow(s, 'f0d8a0', R), 'bow0f': lambda s: bow(s, '7a4a30', BREAD),
    'bow1d': lambda s: bow(s, 'ff9a50', '5cb850'), 'bow1e': lambda s: bow(s, 'ffa8d0', 'fff0a0'), 'bow1f': lambda s: bow(s, '98d850', W),
    'bow2d': lambda s: (bow(s, 'ffc8dc', R), s.fill(s.heart(5, 0, 4), R, gloss=True)), 'bow2e': lambda s: (bow(s, '5a3a28', M), s.fill(s.el(5, 0, 3.4), M, gloss=True)), 'bow2f': lambda s: (bow(s, 'ffd24a', 'ff8a3c'), s.fill(s.star(5, 0, 4.6), W, gloss=True)),
    # ---------------- 마법봉 ----------------
    'wand0d': lambda s: (stick(s, TIN), s.fill(s.el(17, 0, 5, 3.6), TIN, gloss=True), s.fill(s.el(17, -.6, 3, 1.8), '8a98b0', flat=True)),
    'wand0e': lambda s: (stick(s, NUT), [s.fill(s.el(x, y, 2.6), 'd89850', gloss=True) for x, y in ((14, -3), (14, 3), (19, 0))]),
    'wand0f': lambda s: (stick(s, 'f0e0c0'), s.fill(s.rect(13, -4.6, 21, 4.6, 1), 'd8a050', gloss=True), grid('9a6a28')(s, s.rect(13, -4.6, 21, 4.6, 1))),
    'wand1d': lambda s: (stick(s, '5cb850'), s.fill(s.el(17, 0, 5.6), O, gloss=True), s.fill(s.el(13, -4, 3, 1.6, .6), '5cb850')),
    'wand1e': lambda s: (stick(s, W, 15, B), swirl(s, 17, '70c0ff', W)), 'wand1f': lambda s: (stick(s, 'fff0a0'), petals(s, 17, W, O)),
    'wand2d': lambda s: (stick(s, '5a3020', 14, K), ringy(s, 17, 'e0a458', R)), 'wand2e': lambda s: (stick(s, GOLD), wings(s, 13, W), s.fill(s.el(17, 0, 5), 'ff6a9c', gloss=True)),
    'wand2f': lambda s: (stick(s, '48b8a0'), flake(s, 17, '70f0d0')),
})
# ---------------- 쌍단검 ----------------
def peeler(s): s.fill(s.line(3, (-2, 0), (6, 0)), 'f05040'); s.fill(s.ring(12, 0, 5.4, 2), TIN); s.fill(s.line(1.4, (12, -5), (12, 5)), 'e8f0ff', flat=True)
def skewer(s): s.fill(s.line(1.6, (-2, 0), (17, 0)), BREAD); [s.fill(s.el(x, 0, 2.6), c, gloss=True) for x, c in ((5, 'd89050'), (9.6, '7ab850'), (14, 'd89050'))]
third.DUAL.update({
    'dual0d': peeler, 'dual0e': skewer, 'dual0f': dg(TIN, NUT, 14, 2, 'round'),
    'dual1d': dg('ffb45c', G, 15, 2.4, deco=stripes(W)), 'dual1e': dg('8ac8ff', W, 15, 2.6, 'round'), 'dual1f': dg('fff08a', R, 15, 2.4, deco=stripes('ffc040')),
    'dual2d': dg('ff6a8c', W, 17, 2.6, deco=stripes('ffc0d0', 5)), 'dual2e': dg('60d8b0', P, 17, 2.4), 'dual2f': dg('5a3a78', O, 17, 2.6, deco=stripes('b080f0', 5)),
})
# ---------------- 모자 ----------------
def pot(s): s.fill(s.rect(-9, -5, 9, 5, 2), TIN, gloss=True); s.fill(s.rect(-11, 3, 11, 6, 1.4), '8a98b0'); s.fill(s.rect(-3, -9, 3, -5, 1), '5a6478')
def scarf(c, c2): return lambda s: (s.fill(s.el(0, 3, 9.6, 8) & ~s.rect(-12, 5, 12, 20), c, gloss=True), [s.fill(s.el(x, y, 1.2), c2, flat=True, edge=False) for x, y in ((-5, 0), (0, -2), (5, 0), (-2, 3), (3, 3))], s.fill(s.poly((8, 3), (13, 0), (12, 7)), c))
def bag(s): s.fill(s.poly((-8, 6), (8, 6), (9, -7), (5, -10), (0, -8), (-5, -10), (-9, -7)), 'd0a068', gloss=True); s.fill(s.rect(-4, -3, 4, 2, 1), 'f4e4c0', flat=True)
def brim(c, c2, top=-8): return lambda s: (s.fill(s.rect(-6.4, top, 6.4, 4, 2.4), c, gloss=True), s.fill(s.rect(-6.4, 0, 6.4, 3, .5), c2, flat=True), s.fill(s.el(0, 4.6, 11.4, 2.6), c))
def beanie(c, c2, c3): return lambda s: (cap(s, c, c2), s.fill(s.el(0, -5.4, 3.2), c3, gloss=True))
def beret(c, c2): return lambda s: (s.fill(s.el(-1, -1, 10.4, 5.6, -.12), c, gloss=True), s.fill(s.rect(-8, 2, 8, 5, 1), c2), s.fill(s.line(1.8, (0, -6), (1, -9)), c2))
def donuth(s): m = s.fill(s.el(0, 0, 10.6, 6), 'e0a458'); s.fill(s.el(0, -1.4, 9.4, 4.6), 'ff9ac0', gloss=True); s.fill(s.el(0, -2.4, 3.4, 1.5), 'a86a38', flat=True); [s.dot(x, y, c, 2, 1) for x, y, c in ((-6, -2, W), (-3, 1, Y), (4, 1, B), (6, -2, W))]
def melonh(s): s.fill(s.el(0, 3, 10, 9) & ~s.rect(-13, 5, 13, 20), '5cb850', gloss=True); [s.tone(s.line(1.5, (x, -7), (x * 1.5, 5)) & (s.a[..., 3] > 0), '2e7a38', .9) for x in (-5, 0, 5)]; s.fill(s.rect(-10.4, 3, 10.4, 6, 1), 'ff6a78')
icons.HAT.update({'helm0d': pot, 'helm0e': scarf('d8b890', W), 'helm0f': bag, 'helm1d': brim('ffb45c', W), 'helm1e': beanie('8ac8ff', W, Y), 'helm1f': scarf('ff8ab0', 'fff0a0'), 'helm2d': donuth, 'helm2e': melonh, 'helm2f': (lambda s: (beret('7a4ab8', GOLD)(s), s.fill(s.star(-5, -2, 3), Y, flat=True)))})
# ---------------- 갑옷, 장갑, 신발 ----------------
icons.GEAR.update({
    'armor0d': g(mail, 'd8c8a8', '7a8a58', 'dot', '7a8a58'), 'armor0e': g(mail, TIN, '6a7890', 'line', 'e8f0ff'), 'armor0f': g(mail, 'c88850', 'f4e4c0', 'heart', 'f4e4c0'),
    'armor1d': g(mail, '8ac8ff', W, 'line'), 'armor1e': g(mail, 'b8e860', '5a8a30', 'dot', W), 'armor1f': g(mail, 'fff0a0', 'ff8a3c', 'star', 'ff8a3c'),
    'armor2d': g(mail, 'ff5a78', W, 'dot', 'fff0a0'), 'armor2e': g(mail, '5a3a28', M, 'zig', M), 'armor2f': g(mail, '60d8b0', GOLD, 'heart', W),
    'glove0d': g(mitt, TIN, '6a7890'), 'glove0e': g(mitt, 'c88850', 'f4e4c0'), 'glove0f': g(mitt, 'fff4dc', '8ab860', 'dot', '8ab860'),
    'glove1d': g(mitt, '8ac8ff', W, 'star', W), 'glove1e': g(mitt, 'ffa8d0', R, 'dot'), 'glove1f': g(mitt, 'ffb45c', '5cb850', 'line', W),
    'glove2d': g(mitt, '5a3a28', 'ffb0c8', 'zig', 'ffb0c8'), 'glove2e': g(mitt, '60d8b0', GOLD, 'star', GOLD), 'glove2f': g(mitt, '8a5ad0', 'ffe070', 'dot', 'ffe070'),
    'boot0d': g(boot, '8a5a38', 'd8b078'), 'boot0e': g(boot, '7a98b8', 'f05040'), 'boot0f': g(boot, 'f4e4c0', '5cb850'),
    'boot1d': g(boot, '8ac8ff', Y), 'boot1e': g(boot, 'fff0a0', R, 'dot', R), 'boot1f': g(boot, 'b8e860', '4a7a28'),
    'boot2d': g(boot, 'ff5a78', GOLD, 'star', GOLD), 'boot2e': g(boot, '5a3a28', M, 'heart', M), 'boot2f': g(boot, 'fff4f8', 'b070f0', 'zig', 'b070f0'),
    # ---------------- 반지와 목걸이 ----------------
    'ring0d': lambda s: ring(s, TIN, 'e8f0ff', 'sq'), 'ring0e': lambda s: ring(s, NUT, 'e8c070'), 'ring0f': lambda s: ring(s, 'e8c070', 'b87840', 'heart'),
    'ring1d': lambda s: ring(s, W, O), 'ring1e': lambda s: ring(s, 'ffb0d0', 'ff5a8c', 'sq'), 'ring1f': lambda s: ring(s, '5cb850', R, 'cherry'),
    'ring2d': lambda s: ring(s, GOLD, '58e0b0', 'sq'), 'ring2e': lambda s: ring(s, 'ff8ab0', '8ae0ff', 'star'), 'ring2f': lambda s: ring(s, '5a3a28', 'ffb040', 'glass'),
    'neck0d': lambda s: neck(s, TIN, 'f0d060', 'dice'), 'neck0e': lambda s: neck(s, NUT, 'c88850', 'swirl'), 'neck0f': lambda s: neck(s, 'e8d8b0', '8ab860'),
    'neck1d': lambda s: neck(s, W, '8ac8ff', 'star'), 'neck1e': lambda s: neck(s, 'ffb0d0', 'ffb45c', 'heart'), 'neck1f': lambda s: neck(s, '5cb850', 'ff6a78', 'o'),
    'neck2d': lambda s: neck(s, GOLD, 'ff5a78', 'snow'), 'neck2e': lambda s: neck(s, '5a3a28', M, 'swirl'), 'neck2f': lambda s: neck(s, 'b070f0', 'ffe070', 'dice'),
})
# ---------------- 망토와 허리띠 ----------------
CAPES = {
    'cape0d': ('short', 'd8d0c0', '8a9a70', pts('8a9a70', 1, (-4, 0), (1, -2), (5, 1), (-1, 3))), 'cape0e': ('long', 'd8b078', '8a5a38', rows('a87848', -1, 3)), 'cape0f': ('flow', 'fff4dc', 'f05040', rows('f05040', 1)),
    'cape1d': ('flow', '8ac8ff', 'ffffff', star('ffffff', 0, 3.8)), 'cape1e': ('short', 'b8e860', '4a8a38', pts('ffffff', 1.2, (-4, 0), (1, -2), (5, 1))), 'cape1f': ('long', 'ffb0d0', 'ffe070', rows('ff80a8', -2, 2, 6)),
    'cape2d': ('long', 'ff5a78', 'fff0a0', heart('fff0a0', 0, 4)), 'cape2e': ('flow', '5a3a28', '8cf0d0', pts('8cf0d0', 1.3, (-4, 1), (0, -2), (4, 2), (-1, 4))), 'cape2f': ('wing', 'ffe890', 'ff9a40')}
BELTS = {
    'belt0d': ('a8b0a0', '7a8a58', 'o'), 'belt0e': ('d8a050', 'f4e4c0', 'bow'), 'belt0f': ('7a4a30', 'e8c070', 'heart'),
    'belt1d': ('8ac8ff', 'ffe070', 'star'), 'belt1e': ('b8e860', 'ff6a78', 'o'), 'belt1f': ('ffb0d0', 'b070f0', 'gem'),
    'belt2d': ('5a3a28', '8cf0d0', 'heart'), 'belt2e': ('60d8b0', 'fff0f4', 'bow'), 'belt2f': ('ffc040', 'f04868', 'gem')}
for n, o in CAPES.items(): icons.GEAR[n] = (lambda n, o: lambda s: cape(s, n, *o))(n, o)
for n, o in BELTS.items(): icons.GEAR[n] = (lambda o: lambda s: belt(s, *o))(o)
