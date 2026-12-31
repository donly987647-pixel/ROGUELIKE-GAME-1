"""모든 도트 그림을 만든다: python3 tools/make_pixels.py → art/ 와 scripts/atlas.gd (외부 그림 없음)"""
import os, sys, warnings
warnings.filterwarnings('ignore')
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pixel'))
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import numpy as np
from PIL import Image
import cast, icons, world, more, town, land, second, third, fourth, fifth, sixth, seventh
from lib import S
got = {}
def add(n, s):  # 빈 가장자리를 잘라 낸다
    a = np.clip(s.a, 0, 255).astype('uint8'); ys, xs = np.nonzero(a[..., 3]); y0, x0 = ys.min(), xs.min()
    got[n] = (a[y0:ys.max() + 1, x0:xs.max() + 1], s.ox - x0, s.oy - y0)
cast.sheets(add); sixth.sheets(add); icons.icons(add); world.fx_(add); land.land(add); second.extra(add); third.extra(add); fourth.extra(add); fifth.extra(add); seventh.extra(add)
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
    f.write('}\n')
def out(n, s, z=1): Image.fromarray(np.repeat(np.repeat(np.clip(s.a, 0, 255).astype('uint8'), z, 0), z, 1), 'RGBA').save(f'art/{n}.png', optimize=True)
for i in range(5): out(f'floor{i}', world.floor(i))
for n, s in world.skins().items(): out(n, s, 3)
for i, n in enumerate(('scene0', 'scene1', 'scene2')): out(n, world.scene(i, got))
[out('stage_' + n, f()) for n, f in fourth.STAGE.items()]
for i in (3, 4): out(f'scene{i}', fifth.scene(i, got))
out('town', town.ground()); out('title', third.title(640, 360, got)); out('title_tall', third.title(360, 640, got))
print(len(got), '장', sheet.shape)
