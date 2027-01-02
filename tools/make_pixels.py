"""모든 도트 그림을 만든다: python3 tools/make_pixels.py → art/ 와 scripts/atlas.gd (외부 그림 없음)"""
import os, sys, warnings
warnings.filterwarnings('ignore')
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pixel'))
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
import numpy as np
from PIL import Image
import cast, icons, world, more, town, land, second, third, fourth, fifth, sixth, seventh, eighth, ninth, eleventh, twelfth, thirteenth, fourteenth, fifteenth, sixteenth, seventeenth, eighteenth, candy, logo, npc, lib
from lib import S
from scipy.ndimage import binary_dilation
got = {}
ARMOR = 'mirror gravemail haggle phoenix candyvest sumobelt balloonsuit cookievest tigervest'.split()
STICK = {*cast.FOES, *cast.BOSS, *('p_' + n for n in fifth.PETS)}  # 살아 있는 것들
def sticker(a, c=(255, 251, 238, 255)):
    b = np.zeros((a.shape[0] + 2, a.shape[1] + 2, 4), 'uint8'); b[1:-1, 1:-1] = a; m = b[..., 3] > 0; e = binary_dilation(m) & ~m; b[e] = c; return b
DUSK, TOWN = (.68, .68, .10), (.84, .86, .05)  # 싸우는 땅과 마을의 어스름
WORLD = 'big rock dec patch step set wall jar box door lamp fence fencev hedge flags tree bench fountain arch post'.split()
def mood(n, a):  # 살아 있는 것은 또렷하게, 둘레의 것은 어스름에 가라앉힌다. 전리품은 그대로 빛난다
    k = n.split('_')[0].rstrip('0123456789'); f = a.astype(float)
    if n.rsplit('_', 1)[0] in STICK or n.startswith(('npc', 'hero_head', 'hero_cap_', 'sheep')): g = (.86, .98, .02)
    elif k in WORLD: g = DUSK
    elif n.startswith(('ev_', 'shop')): g = (.86, .9, .03)
    elif k in PLACE: g = TOWN
    elif k in ('rig', 'toy'): g = (.84, .92, .03)
    else: return a
    c = f[..., :3].copy(); f[..., :3] = lib.grade(c, *g)
    if g in (DUSK, TOWN) and k not in ('patch', 'step', 'set'):  # 창문과 등불은 어스름 속에서도 환하다
        for h in ('ffeca0', 'fff0a0', 'ffd890', 'ffe8a0', 'ff9a40'): on = np.abs(c - lib.rgb(h)).max(-1) < 14; f[on, :3] = lib.mix(h, 'ffc860', .25)
    return f.astype('uint8')
PLACE = [n.split('_')[0].rstrip('0123456789') for n in {**world.PROP, **town.PROP}]
TILE = {**dict.fromkeys('atk'.split(), 'b83c48'), 'dash': '2f86d8', **dict.fromkeys('spin rush gale guard flit'.split(), 'a8324a'), **dict.fromkeys('slam leap crack shout whirl'.split(), 'a04c20'), **dict.fromkeys('fan rain flip snipe buddy'.split(), '2c8a5c'),
    **dict.fromkeys('roller pop hop beam well'.split(), '6a48c0'), **dict.fromkeys('cross toss jam shade dance'.split(), '1c7c9c')}
def tile(n, a):  # 기술 아이콘: 무기 빛깔의 사탕 타일 위에 크림색 테를 두른 그림
    z = 30; s = S(z, z, 0, 0); y, x = np.mgrid[0:z, 0:z]; ult = n.startswith('ult'); c = '6a2858' if ult else TILE[n]; r = s.rect(1, 1, z - 2, z - 2, 7)
    s.fill(r, c, flat=True); inn = s.rect(3, 3, z - 4, z - 4, 5); d = np.hypot(x - 14.5, y - 13) / 15
    for k, w in ((.95, .0), (.7, .14), (.42, .28)): s.a[inn & (d < k), :3] = lib.mix(c, 'ffffff', w)
    s.a[r & ~inn & (y < 15), :3] = lib.mix('ffd860' if ult else c, 'ffffff', .55); s.a[r & ~inn & (y >= 15), :3] = lib.mix('ffb030' if ult else c, 'ffffff', .25)
    for p, q in ((6, 5), (7, 5), (6, 6), (24, 23)): s.a[q, p] = (255, 255, 255, 255)
    b = np.clip(s.outline().a, 0, 255).astype('uint8'); g = sticker(a); h, w = g.shape[:2]; oy, ox = (z - h) // 2, (z - w) // 2
    m = g[max(0, -oy):max(0, -oy) + z, max(0, -ox):max(0, -ox) + z]; oy, ox = max(0, oy), max(0, ox); b[oy:oy + m.shape[0], ox:ox + m.shape[1]][m[..., 3] > 0] = m[m[..., 3] > 0]
    return b
def add(n, s):  # 빈 가장자리를 잘라 낸다
    a = mood(n, np.clip(s.a, 0, 255).astype('uint8')); ys, xs = np.nonzero(a[..., 3]); y0, x0 = ys.min(), xs.min()
    if n.startswith('u_s_'): b = tile(n[4:], a[y0:ys.max() + 1, x0:xs.max() + 1]); got[n] = (b, b.shape[1] / 2, b.shape[0] / 2); return
    got[n] = (a[y0:ys.max() + 1, x0:xs.max() + 1], s.ox - x0, s.oy - y0)
npc.extra(add); cast.sheets(add); sixth.sheets(add); icons.icons(add); world.fx_(add); land.land(add); second.extra(add); third.extra(add); fourth.extra(add); fifth.extra(add); seventh.extra(add); ninth.extra(add); twelfth.extra(add); thirteenth.extra(add); fifteenth.extra(add); sixteenth.extra(add); eighteenth.extra(add); logo.sheets(add)
for n, (f, w, h) in {**world.PROP, **town.PROP}.items(): s = S(w, h); f(s); add(n, s.outline())
# ---- 작은 도트로 새로 찍은 것들이 옛 그림을 대신한다. 빛깔을 가라앉히지 않는다
import tiny, horde, herd, lords, folk, realm
def raw(n, s): a = np.clip(s.a, 0, 255).astype('uint8'); ys, xs = np.nonzero(a[..., 3]); y0, x0 = ys.min(), xs.min(); got[n] = (a[y0:ys.max() + 1, x0:xs.max() + 1], s.ox - x0, s.oy - y0)
def worn(a):  # 모자 아이콘을 작은 머리에 맞춰 줄인다: 칸마다 가장 많은 빛깔을 고르고 먹 테두리를 새로 두른다
    ink = np.abs(a[..., :3].astype(int) - lib.rgb(lib.INK)).sum(-1) < 30; on = (a[..., 3] > 0); ys, xs = np.nonzero(on & ~ink); a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; ink = ink[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; h, w = a.shape[:2]; W_ = 13 if w > 15 else 11; H_ = max(4, min(9, round(h * W_ / w))); s = tiny.T(30, 30)
    for j in range(H_):
        for i in range(W_):
            c = a[int(j * h / H_):max(int(j * h / H_) + 1, int((j + 1) * h / H_)), int(i * w / W_):max(int(i * w / W_) + 1, int((i + 1) * w / W_))].reshape(-1, 4); c = c[c[:, 3] > 0]
            if len(c) * 2 < (h / H_) * (w / W_) * .8: continue
            u, k = np.unique(c[:, :3], axis=0, return_counts=True); k = k * np.where(np.abs(u.astype(int) - lib.rgb(lib.INK)).sum(-1) < 30, .45, 1); s.a[s.oy - H_ + j, s.ox - W_ // 2 + i] = [*u[k.argmax()], 255]
    return s.rim()
for n in [n for n in got if n.startswith('hat_')]: raw('h_' + n[4:], worn(got['i_' + n[4:]][0]))
for m in (horde, lords, folk, realm): m.sheets(raw)
tiny.hero(raw)
for n in [n for n in got if n.startswith(('w_', 'h_'))]:  # 무기와 모자의 빛: 그림 바깥을 한 칸 두른 흰 테
    a, ox, oy = got[n]; s = S(a.shape[1] + 4, a.shape[0] + 4, ox + 2, oy + 2); m = np.zeros(s.a.shape[:2], bool); m[2:-2, 2:-2] = a[..., 3] > 0; s.a[binary_dilation(m) & ~m] = (255, 255, 255, 255); raw('l_' + (n if n[0] == 'h' else n[2:]), s)
for n in list(got):
    if n.startswith(('hat_', 'hero_back', 'patch', 'step', 'set', 'b_board', 'b_stash', 'npc_board')) or n in ('wall0', 'wall1', 'wall2', 'wall3', 'wall4', 'sheep0', 'sheep1', 'sheep2', 'sheep3'): del got[n]
os.makedirs('art', exist_ok=True)
W = 2048; x = y = mh = 0; at = {}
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
        c = tiny.REDYE.get(n, c)
        if n in tiny.RECUT: c = [tiny.RECUT[n], *c[1:]]
        f.write(f'\t"{n}": {c},\n'.replace("'", '"'))
    f.write('}\n')
if os.environ.get('ATLAS'): sys.exit()  # 작은 그림만 다시 만들 때
def out(n, s, z=1): Image.fromarray(np.repeat(np.repeat(np.clip(s.a, 0, 255).astype('uint8'), z, 0), z, 1), 'RGBA').save(f'art/{n}.png', optimize=True)
for i in range(5): out(f'floor{i}', realm.floor(i)); out(f'side{i}', realm.side(i))
for n, s in {**realm.skins(), **candy.skins()}.items(): out(n, s, 3)
for i, n in enumerate(('scene0', 'scene1', 'scene2')): out(n, world.scene(i, got))
[out('stage_' + n, f().grade(.5, .78, .1)) for n, f in fourth.STAGE.items()]
for i in (3, 4): out(f'scene{i}', fifth.scene(i, got))
out('town', realm.town())
print(len(got), '장', sheet.shape)
