"""모든 도트 그림을 만든다: python3 tools/make_pixels.py → art/ 와 scripts/atlas.gd (외부 그림 없음)"""
import os, sys, warnings
warnings.filterwarnings('ignore')
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pixel'))
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import numpy as np
from PIL import Image
import cast, icons, world, more, town, land, second, third, fourth, fifth, sixth, seventh, eighth, ninth, tenth, eleventh, twelfth, thirteenth, fourteenth, lib
from lib import S
from scipy.ndimage import binary_dilation
got = {}
ARMOR = 'mirror gravemail haggle phoenix candyvest sumobelt balloonsuit cookievest tigervest'.split()
STICK = {*cast.FOES, *cast.BOSS, *('p_' + n for n in fifth.PETS)}  # 배경과 섞이지 않게 크림색 테두리를 두르는 그림
def sticker(a):
    b = np.zeros((a.shape[0] + 2, a.shape[1] + 2, 4), 'uint8'); b[1:-1, 1:-1] = a; m = b[..., 3] > 0; e = binary_dilation(m) & ~m; b[e] = (255, 251, 238, 255); return b
TILE = {**dict.fromkeys('atk'.split(), 'e0557c'), 'dash': '2f86d8', **dict.fromkeys('spin rush gale guard flit'.split(), 'c8406c'), **dict.fromkeys('slam leap crack shout whirl'.split(), 'b8581c'), **dict.fromkeys('fan rain flip snipe buddy'.split(), '2c8a5c'),
    **dict.fromkeys('roller pop hop beam well'.split(), '6a48c0'), **dict.fromkeys('cross toss jam shade dance'.split(), '1c7c9c')}
def tile(n, a):  # 기술 아이콘: 무기 빛깔의 사탕 타일 위에 크림색 테를 두른 그림
    z = 30; s = S(z, z, 0, 0); y, x = np.mgrid[0:z, 0:z]; ult = n.startswith('ult'); c = '8a2c6c' if ult else TILE[n]; r = s.rect(1, 1, z - 2, z - 2, 7)
    s.fill(r, c, flat=True); inn = s.rect(3, 3, z - 4, z - 4, 5); d = np.hypot(x - 14.5, y - 13) / 15
    for k, w in ((.95, .0), (.7, .14), (.42, .28)): s.a[inn & (d < k), :3] = lib.mix(c, 'ffffff', w)
    s.a[r & ~inn & (y < 15), :3] = lib.mix('ffd860' if ult else c, 'ffffff', .55); s.a[r & ~inn & (y >= 15), :3] = lib.mix('ffb030' if ult else c, 'ffffff', .25)
    for p, q in ((6, 5), (7, 5), (6, 6), (24, 23)): s.a[q, p] = (255, 255, 255, 255)
    b = np.clip(s.outline().a, 0, 255).astype('uint8'); g = sticker(a); h, w = g.shape[:2]; oy, ox = (z - h) // 2, (z - w) // 2
    m = g[max(0, -oy):max(0, -oy) + z, max(0, -ox):max(0, -ox) + z]; oy, ox = max(0, oy), max(0, ox); b[oy:oy + m.shape[0], ox:ox + m.shape[1]][m[..., 3] > 0] = m[m[..., 3] > 0]
    return b
def add(n, s):  # 빈 가장자리를 잘라 낸다
    a = np.clip(s.a, 0, 255).astype('uint8'); ys, xs = np.nonzero(a[..., 3]); y0, x0 = ys.min(), xs.min()
    if n.startswith('u_s_'): b = tile(n[4:], a[y0:ys.max() + 1, x0:xs.max() + 1]); got[n] = (b, b.shape[1] / 2, b.shape[0] / 2); return
    if n.rsplit('_', 1)[0] in STICK: a, ox, oy = sticker(a[y0:ys.max() + 1, x0:xs.max() + 1]), s.ox - x0 + 1, s.oy - y0 + 1; got[n] = (a, ox, oy); return
    got[n] = (a[y0:ys.max() + 1, x0:xs.max() + 1], s.ox - x0, s.oy - y0)
cast.sheets(add); sixth.sheets(add); icons.icons(add); world.fx_(add); land.land(add); second.extra(add); third.extra(add); fourth.extra(add); fifth.extra(add); seventh.extra(add); ninth.extra(add); twelfth.extra(add); thirteenth.extra(add)
for n, (f, w, h) in {**world.PROP, **town.PROP}.items(): s = S(w, h); f(s); add(n, s.outline())
os.makedirs('art', exist_ok=True)
W = 1024; x = y = mh = 0; at = {}
for n in sorted(got, key=lambda n: -got[n][0].shape[0]):
    h, w = got[n][0].shape[:2]
    if x + w + 1 > W: x = 0; y += mh; mh = 0
    at[n] = (x, y); x += w + 1; mh = max(mh, h + 1)
sheet = np.zeros((y + mh, W, 4), 'uint8')
for n, (x, y) in at.items(): a = got[n][0]; sheet[y:y + a.shape[0], x:x + a.shape[1]] = a
Image.fromarray(sheet, 'RGBA').save('art/atlas.png', optimize=True)
with open('scripts/atlas.gd', 'w') as f:
    f.write('class_name Atlas\nextends RefCounted\n# tools/make_pixels.py가 만든다. 이름 → [x, y, 너비, 높이, 원점 x, 원점 y]\nconst AT := {\n')
    for n in sorted(at): a, ox, oy = got[n]; f.write(f'\t"{n}": [{at[n][0]}, {at[n][1]}, {a.shape[1]}, {a.shape[0]}, {ox:g}, {oy:g}],\n')
    f.write('}\n# 장비를 걸친 모습: 옷은 [모양, 바탕, 테두리, 망토, 무늬], 망토는 [모양, 바탕, 단], 나머지는 [빛깔, 단]\nconst WEAR := {\n')
    for n, c in icons.WEAR.items():
        c = sixth.PAINT.get(n, c)
        if not c: continue
        if n in fourteenth.SHAPE: c = fourteenth.SHAPE[n]
        elif len(c) > 1 and ('armor' in n or n in ARMOR or n in sixth.CUT): c = [sixth.CUT.get(n, 'tunic'), c[0], c[1], sixth.CAPE.get(n, ''), sixth.BADGE.get(n) or list(sixth.EMB)[sum(map(ord, n)) % 9]]
        else: c = c[:2]
        f.write(f'\t"{n}": {c},\n'.replace("'", '"'))
    f.write('}\n')
if os.environ.get('ATLAS'): sys.exit()  # 작은 그림만 다시 만들 때
def out(n, s, z=1): Image.fromarray(np.repeat(np.repeat(np.clip(s.a, 0, 255).astype('uint8'), z, 0), z, 1), 'RGBA').save(f'art/{n}.png', optimize=True)
for i in range(5): out(f'floor{i}', world.floor(i))
for n, s in world.skins().items(): out(n, s, 3)
for i, n in enumerate(('scene0', 'scene1', 'scene2')): out(n, world.scene(i, got))
[out('stage_' + n, f()) for n, f in fourth.STAGE.items()]
for i in (3, 4): out(f'scene{i}', fifth.scene(i, got))
out('town', town.ground()); out('title', tenth.day(640, 360, got)); out('title_tall', tenth.day(360, 640, got))
[out('run_' + k, tenth.strip(k, got)) for k in ('cloud', 'far', 'mid', 'road')]
print(len(got), '장', sheet.shape)
