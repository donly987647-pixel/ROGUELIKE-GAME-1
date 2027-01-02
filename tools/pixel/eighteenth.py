"""주울 맛이 나는 것: 도는 금화, 금화 더미와 주머니, 반짝임, 유물 카드 뒷면의 문장"""
import math
from lib import *
from icons import R, Y, P, W, C, GOLD
AU, DK, LT = 'ffc42e', 'b86a10', 'fff2a0'
def coin(s, x, y, rx, ry=5.6, mark=True):
    s.fill(s.el(x, y + .9, rx, ry), DK, flat=True)
    m = s.fill(s.el(x, y, rx, ry), AU, flat=True)
    if rx < 2: return
    s.tone(s.el(x, y, rx, ry) & ~s.el(x + .7, y + .9, rx, ry), LT, .95)
    s.tone(s.el(x, y, rx, ry) & ~s.el(x - .7, y - .7, rx, ry), 'e08a18', .8)
    if mark and rx > 2.4: s.fill(s.star(x, y + .2, min(rx, ry) * .62, 5, .5), 'fff2a0', flat=True, edge=False)
def heap(s, l): [coin(s, x, y, 4.2, 2.7, False) for x, y in l]
def pouch(s):
    heap(s, [(-7, 7), (7, 7), (0, 8)])
    s.fill(s.poly((-4, -5), (4, -5), (8, 2), (7.4, 7), (-7.4, 7), (-8, 2)), 'b0683a', gloss=True)
    s.fill(s.poly((-5, -10), (-2, -8), (0, -10.5), (2, -8), (5, -10), (3.4, -5), (-3.4, -5)), 'c88048')
    s.fill(s.rect(-4.4, -6, 4.4, -4, 1), 'ffe070', flat=True); coin(s, 0, 1.4, 3.8, 3.8)
def crest(s):  # 카드 뒷면 한가운데: 금테 안의 컵케이크
    s.fill(s.star(0, 0, 25, 8, .84), 'd8962c'); s.fill(s.el(0, 0, 19.5), 'ffd860', flat=True); s.fill(s.el(0, 0, 17), '3a3470', flat=True)
    [s.fill(s.el(math.cos(a) * 21.4, math.sin(a) * 21.4, 1.5), W, flat=True, edge=False) for a in (i * math.tau / 8 + math.tau / 16 for i in range(8))]
    s.fill(s.poly((-7.5, 2), (7.5, 2), (5.4, 11), (-5.4, 11)), 'e0a050'); [s.tone(s.line(1, (x, 2), (x * .74, 11)), 'a86428', .9) for x in (-4, 0, 4)]
    s.fill(s.el(0, 0, 9.4, 4.4), W, gloss=True); s.fill(s.el(0, -4.4, 6.4, 3.8), W, gloss=True); s.fill(s.el(0, -8, 3.4, 2.8), W, gloss=True); s.fill(s.el(0, -11.4, 2.6), 'f05058', gloss=True)
def extra(add):
    def mk(n, w, h, f, line=True): s = S(w, h, w / 2, h / 2); f(s); add(n, s.outline() if line else s)
    for i, r in enumerate((5.6, 4.4, 2.5, .9, 2.5, 4.4)): mk(f'coin_{i}', 15, 16, lambda s, r=r: coin(s, 0, 0, r))
    mk('gold_1', 22, 18, lambda s: heap(s, [(-4, 3.4), (4.4, 3.8), (.4, 1)]))
    mk('gold_2', 28, 22, lambda s: heap(s, [(-8, 6), (8, 6), (0, 7), (-4.4, 3.4), (4.6, 3.2), (0, .6), (.4, -2)]))
    mk('gold_3', 28, 28, pouch)
    mk('twinkle', 13, 13, lambda s: s.fill(s.star(0, 0, 6.2, 4, .16), 'ffffff', flat=True, edge=False), False)
    mk('crest', 54, 54, crest)
