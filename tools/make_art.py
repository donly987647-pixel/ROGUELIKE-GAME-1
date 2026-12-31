"""질감과 화면 그림을 만든다: python3 tools/make_art.py → art/*.png (외부 그림 없음)
높낮이 그림을 먼저 만들고 왼쪽 위에서 빛을 비춰 조각한 것처럼 칠한다."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
rng = np.random.default_rng(7)
os.makedirs('art', exist_ok=True)
C = lambda h: np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
mix = lambda a, b, t: a + (b - a) * t
def step(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def fbm(n, beta=1.8, lo=1, hi=999, m=None): # 이음매 없는 구름무늬
    m = m or n
    f = np.hypot(np.fft.fftfreq(n)[:, None] * n, np.fft.rfftfreq(m)[None] * m); f[0, 0] = 1
    a = np.where((f >= lo) & (f <= hi), f ** -beta, 0)
    x = np.fft.irfft2(np.fft.rfft2(rng.standard_normal((n, m))) * a, s=(n, m))
    x -= x.mean(); return np.clip(x / x.std() / 5 + .5, 0, 1)

def blur(x, r): # 가장자리가 이어지는 흐리기
    f = np.hypot(np.fft.fftfreq(x.shape[0])[:, None], np.fft.rfftfreq(x.shape[1])[None])
    return np.fft.irfft2(np.fft.rfft2(x) * np.exp(-2 * (np.pi * f * r) ** 2), s=x.shape)

def save(name, rgb, a=None, mip=False, lossy=True):
    x = (np.clip(rgb, 0, 1) * 255).astype(np.uint8)
    if a is not None: x = np.dstack([x, (np.clip(a, 0, 1) * 255).astype(np.uint8)])
    Image.fromarray(x).save(f'art/{name}.png'); conf(name, mip, lossy)
def conf(name, mip=False, lossy=True): # 고도에 넘길 설정: 손실 압축으로 용량을 줄인다
    p = f'art/{name}.png.import'
    if not os.path.exists(p):
        open(p, 'w').write(f'[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://art/{name}.png"\n\n[params]\n\ncompress/mode={int(lossy)}\ncompress/lossy_quality=0.86\nmipmaps/generate={"true" if mip else "false"}\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=0\n')

half = lambda x: (x[::2, ::2] + x[1::2, ::2] + x[::2, 1::2] + x[1::2, 1::2]) / 4
def normal(h, k): # 높이 → 기울기 (rg), b에는 거칠기를 넣는다
    return np.clip(.5 - (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k, 0, 1), np.clip(.5 - (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k, 0, 1)

def cells(n, g, jit=.8, wob=0.0): # 불규칙한 조각: 가장자리까지 거리와 조각 번호
    p = rng.random((g, g, 2)) * jit + (1 - jit) / 2
    y, x = np.mgrid[0:n, 0:n] / n * g
    if wob: x = x + (fbm(n, 1.6, 3) - .5) * wob; y = y + (fbm(n, 1.6, 3) - .5) * wob
    ix, iy = np.floor(x).astype(int), np.floor(y).astype(int)
    f1 = np.full((n, n), 9.); f2 = f1.copy(); who = np.zeros((n, n), int)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            q = p[(iy + dy) % g, (ix + dx) % g]
            d = np.hypot(ix + dx + q[..., 0] - x, iy + dy + q[..., 1] - y)
            near = d < f1
            f2 = np.where(near, f1, np.minimum(f2, d))
            who = np.where(near, ((iy + dy) % g) * g + (ix + dx) % g, who); f1 = np.minimum(f1, d)
    return f2 - f1, who

def slabs(n, rows, wmin, wmax, wob): # 줄마다 폭이 다른 돌판
    y, x = np.mgrid[0:n, 0:n] / n
    x = (x + (fbm(n, 1.7, 2) - .5) * wob) % 1; y = (y + (fbm(n, 1.7, 2) - .5) * wob) % 1
    r = np.floor(y * rows).astype(int) % rows; fy = (y * rows) % 1
    edge = np.minimum(fy, 1 - fy) / rows; who = np.zeros((n, n), int)
    for i in range(rows):
        w = [];
        while sum(w) < 1: w.append(rng.uniform(wmin, wmax))
        c = np.cumsum(w) / sum(w); off = rng.random(); k = r == i; u = (x[k] + off) % 1
        j = np.searchsorted(c, u); lo = np.concatenate([[0], c])[j]; hi = c[np.minimum(j, len(c) - 1)]
        edge[k] = np.minimum(edge[k], np.minimum(u - lo, hi - u)); who[k] = i * 40 + j
    return edge, who

def pick(who, amp): # 조각마다 다른 값
    return (rng.random(who.max() + 1) * amp)[who]

def floor(name, n, kind):
    big, mid, fine = fbm(n, 1.7), fbm(n, 1.3, 4), fbm(n, .7, 20)
    if kind == 0: e, w = slabs(n, 5, .16, .34, .02); g = step(.002, .013, e + (mid - .5) * .008)
    elif kind == 1: e, w = cells(n, 6, .75, .5); g = step(.015, .12, e + (mid - .5) * .07)
    else: e, w = cells(n, 7, .95, .9); g = step(.03, .2, e + (mid - .5) * .12)
    ce, _ = cells(n, 4, 1, 1.3) # 금
    crack = (1 - step(.0, .014, ce)) * step(.52, .66, fbm(n, 1.9, 1, 9))
    h = g * (.55 + pick(w, .3)) + (mid - .5) * .5 + (fine - .5) * .22 - crack * .45
    pit = step(.68, .82, fbm(n, 1.0, 12)); h -= pit * .13
    tone = np.clip(.42 + pick(w, .3) - .15 + (big - .5) * .8 + (mid - .5) * .55 + (fine - .5) * .35, 0, 1)[..., None]
    pal = [('15120f', '6e6253'), ('10161d', '66788a'), ('08090c', '3f4148')][kind]
    c = mix(C(pal[0]), C(pal[1]), tone)
    c = mix(c, C('4a3a28'), (step(.5, .8, fbm(n, 1.8)) * .5)[..., None]) if kind == 0 else c
    c *= (.18 + .82 * g * (1 - crack * .8))[..., None] * (1 - pit[..., None] * .35)
    rough = np.clip(.82 - (big - .4) * .5 + (fine - .5) * .3, 0, 1)
    if kind == 0: # 틈새 이끼
        m = (1 - step(.004, .03, e)) * step(.5, .7, fbm(n, 1.6, 2)); c = mix(c, C('2c3018') * (.6 + fine[..., None]), (m * .75)[..., None])
    if kind == 1: # 서리
        f = step(.45, .75, fbm(n, 1.5, 2) + (1 - g) * .22) * (.5 + fine * .8); c = mix(c, C('9db6c8'), np.clip(f, 0, .8)[..., None]); rough = np.clip(rough - f * .45, .12, 1)
    if kind == 2: # 틈새의 용암
        l = (1 - step(.0, .1, e + (mid - .5) * .1)) * step(.6, .8, fbm(n, 1.8, 1, 8)); c = mix(c, C('ff7a12') * (.5 + mid[..., None]), l[..., None]); h -= l * .3
        halo = np.clip(blur(l, 14) * 1.1, 0, .5); c += halo[..., None] * C('3a1204')
    nx, ny = normal(blur(h, .8), 2.6 * n / 1024 * 1.4)
    save(name, c, mip=True); save(name + '_n', half(np.dstack([nx, ny, rough])), mip=True) # 결은 반 크기로도 충분하다

def wall(n=512):
    e, w = slabs(n, 7, .16, .3, .012); mid, fine, big = fbm(n, 1.3, 3), fbm(n, .7, 14), fbm(n, 1.8)
    g = step(.002, .016, e + (mid - .5) * .01); h = g * (.6 + pick(w, .35)) + (mid - .5) * .6 + (fine - .5) * .2
    t = (.25 + .75 * g) * (.62 + pick(w, .35) + (mid - .5) * .7 + (fine - .5) * .4 + (big - .5) * .5)
    nx, ny = normal(blur(h, .7), 2.0); save('wall', np.dstack([nx, ny, np.clip(t * .62, 0, 1)]), mip=True)

def detail(n=512): # 갑옷·천·뼈에 얹는 때와 긁힘
    mid, fine = fbm(n, 1.4, 3), fbm(n, .6, 24); im = Image.new('L', (n * 3, n * 3)); d = ImageDraw.Draw(im)
    for _ in range(260):
        x, y = rng.random(2) * n; a = rng.normal(.5, .7); l = rng.uniform(10, 70)
        for i in range(3):
            for j in range(3): d.line([x + i * n, y + j * n, x + i * n + l * np.cos(a), y + j * n + l * np.sin(a)], fill=int(rng.uniform(60, 220)), width=1)
    s = np.asarray(im)[n:2 * n, n:2 * n] / 255
    h = (mid - .5) * 1.2 + (fine - .5) * .35 - s * .3; nx, ny = normal(blur(h, .6), 1.6)
    save('detail', np.dstack([nx, ny, np.clip(.5 + (mid - .5) * 1.1 + (fine - .5) * .5 + s * .25, 0, 1)]), mip=True)

def splats(n=256): # 핏자국 4종을 한 장에
    out = np.zeros((n * 2, n * 2))
    for k in range(4):
        im = Image.new('L', (n, n)); d = ImageDraw.Draw(im); c = n / 2
        for _ in range(46):
            a = rng.random() * 6.283; r = abs(rng.normal(0, .17)) * n; z = max(2, (.13 - r / n * .3) * n * rng.uniform(.5, 1.2))
            x, y = c + r * np.cos(a), c + r * np.sin(a); d.ellipse([x - z, y - z, x + z, y + z], fill=255)
        for _ in range(26):
            a = rng.random() * 6.283; r0, r1 = rng.uniform(.1, .25) * n, rng.uniform(.28, .46) * n; z = rng.uniform(1, 5)
            p = lambda r: (c + r * np.cos(a), c + r * np.sin(a)); d.line([*p(r0), *p(r1)], fill=255, width=int(z)); x, y = p(r1); d.ellipse([x - z, y - z, x + z, y + z], fill=255)
        m = blur(np.asarray(im) / 255, 5) + (fbm(n, 1.3, 3) - .5) * .45
        j, i = divmod(k, 2); yy, xx = np.mgrid[0:n, 0:n] / n - .5
        out[j * n:j * n + n, i * n:i * n + n] = step(.42, .55, m) * (.75 + .25 * fbm(n, 1.2)) * step(.5, .44, np.hypot(xx, yy))
    save('blood', np.ones((n * 2, n * 2, 3)), out, mip=True)

def arcs(w=512, h=128): # 가로는 호를 따라, 세로 아래가 바깥
    v = np.mgrid[0:h, 0:w][0] / (h - 1); u = np.mgrid[0:h, 0:w][1] / (w - 1)
    st = fbm(h, 1.1, 2, 60, m=w); f = np.fft.rfft2(st); f[:, 7:] = 0; st = np.fft.irfft2(f, s=(h, w)); st = np.clip((st - st.mean()) / st.std() / 5 + .5, 0, 1) # 호를 따라 길게 흐르는 결
    a = step(.25, .98, v) ** 1.5 * (.35 + 1.3 * np.clip(st - .2, 0, 1)) + .9 * np.exp(-((v - .95) / .035) ** 2)
    a *= np.sin(np.pi * u) ** .7 * step(0, .03, 1 - v); save('slash', np.ones((h, w, 3)), a)
    n = fbm(h, 1.4, 2, m=w); r = .30 + .35 * v ** 3 + .9 * np.exp(-((v - .955) / .022) ** 2) + .45 * np.exp(-((v - .86) / .012) ** 2)
    save('zone', np.ones((h, w, 3)), np.clip(r * (.6 + .8 * n), 0, 1))
    e = np.abs(np.mgrid[0:64, 0:64][0] / 31.5 - 1); save('lane', np.ones((64, 64, 3)), .42 + .25 * e ** 3 + .9 * np.exp(-((e - .93) / .05) ** 2)) # 직선 예고
    s = np.hypot(*(np.mgrid[0:128, 0:128] / 63.5 - 1)); save('soft', np.ones((128, 128, 3)), np.clip(1 - s, 0, 1) ** 1.8)
    q = fbm(256, 2.0, 1, 40); s = np.hypot(*(np.mgrid[0:256, 0:256] / 127.5 - 1)); save('smoke', np.ones((256, 256, 3)), np.clip(1 - s, 0, 1) * step(.35, .8, q))

# ---------- 화면 그림: 높낮이에 빛을 비춘다 ----------
def lit(h, col, k=5.0, spec=.5, n=None): # col (h,w,3)
    gy, gx = np.gradient(h); nz = 1 / np.sqrt(1 + (gx * k) ** 2 + (gy * k) ** 2); nx, ny = -gx * k * nz, -gy * k * nz
    L = np.array([-.45, -.65, .62]); d = np.clip(nx * L[0] + ny * L[1] + nz * L[2], 0, 1)
    s = np.clip(nx * -.28 + ny * -.4 + nz * .87, 0, 1) ** 26
    r = np.clip(ny * .8 + .1, 0, 1) * .12 # 아래쪽에서 올라오는 붉은 반사
    return col * (.22 + 1.05 * d)[..., None] + s[..., None] * spec * (col * .6 + .4) + r[..., None] * C('8a3010')
IRON, GOLD, DARKG = C('4a4541'), C('b08a4a'), C('5f4726')
def noise(h, w): n = max(h, w); return fbm(n, 1.2, 4)[:h, :w], fbm(n, .6, 30)[:h, :w]
def rect(h, w, r=0): # 네모 안쪽 거리
    y, x = np.mgrid[0:h, 0:w] + .5; qx, qy = np.abs(x - w / 2) - w / 2 + r, np.abs(y - h / 2) - h / 2 + r
    return -(np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) + np.minimum(np.maximum(qx, qy), 0) - r)
tor = lambda d, c, w: np.sqrt(np.clip(1 - ((d - c) / w) ** 2, 0, 1)) # 둥근 테

def frame(name, n, bw, gold, fill=None, corner=True, fa=1.0): # 늘려 쓰는 창틀
    h, w = n, n; d = rect(h, w, 3); a, b = noise(h, w)
    H = tor(d, bw * .42, bw * .42) * bw * .5 + tor(d, bw * 1.18, bw * .2) * bw * .3
    col = np.where((d > bw * .95)[..., None], GOLD if gold else DARKG, IRON) * (.6 + .8 * a)[..., None]
    y, x = np.mgrid[0:h, 0:w] + .5; x = np.minimum(x, w - x); y = np.minimum(y, h - y); m = d < bw * 1.4
    if corner: # 모서리의 마름모 장식과 못
        c = bw * 1.55; q = np.abs(x - c) + np.abs(y - c); dia = q < bw * 1.7
        H = np.where(dia, bw * .75 - np.abs(q - bw * 1.0) * .35, H); col = np.where(dia[..., None], (GOLD if gold else IRON * 1.2) * (.65 + .7 * a)[..., None], col)
        riv = np.hypot(x - c, y - c); k = riv < bw * .6; H = np.where(k, bw * .7 + np.sqrt(np.clip((bw * .6) ** 2 - riv ** 2, 0, None)), H); col = np.where(k[..., None], C('7a1a12'), col); m = m | dia
        for s in (0, 1): # 모서리에서 뻗는 가시
            u, v = (x, y) if s else (y, x); t = (u - c) / (bw * 4.2); sp = (t > 0) & (t < 1) & (np.abs(v - bw * 1.75) < bw * .55 * (1 - t)); H = np.where(sp & ~dia, bw * .5 * (1 - t) - np.abs(v - bw * 1.75) * .4 + bw * .3, H); col = np.where((sp & ~dia)[..., None], (GOLD if gold else IRON), col); m = m | sp
    out = lit(H + b * .35, col, .9, .55); al = m.astype(float)
    if fill is not None:
        sh = step(0, bw * 5, d - bw * 1.3); bg = C(fill) * (.55 + .6 * a + .25 * (b - .5))[..., None] * (.45 + .55 * sh)[..., None]
        out = np.where(m[..., None], out, bg); al = np.where(m, 1, fa)
    save(name, out, al * np.clip(d, 0, 1), lossy=False)

def button(name, base, edge, press=0, glow=0.0):
    h, w = 64, 96; d = rect(h, w, 4); a, b = noise(h, w); y = np.mgrid[0:h, 0:w][0] / h
    H = tor(d, 3.5, 3.5) * 3 + step(8, 14, d) * (3 if not press else -3); m = d < 8
    col = np.where(m[..., None], C(edge) * (.6 + .7 * a)[..., None], C(base) * (.62 + .6 * a + (.35 * (.5 - y) if not press else -.2))[..., None] * 1.3)
    out = lit(H + b * .4, col, .8, .35) + (glow * np.exp(-((d - 9) / 7) ** 2))[..., None] * C('ff7a2a')
    out *= (1 - .6 * np.exp(-((d - 8.5) / 1.3) ** 2))[..., None]
    save(name, out, np.clip(d, 0, 1), lossy=False)

def orb(n=256): # 구슬 받침과 유리
    y, x = np.mgrid[0:n, 0:n] - n / 2 + .5; r = np.hypot(x, y) / (n / 2); t = np.arctan2(y, x); a, b = noise(n, n)
    H = tor(r, .885, .085) * 11 + tor(r, .79, .025) * 4; cl = np.zeros((n, n))
    for i in range(8): # 발톱
        q = np.abs(np.angle(np.exp(1j * (t - i * np.pi / 4 - np.pi / 8)))); w = .15 * np.clip((r - .70) / .27, 0, 1); k = (q < w) & (r > .7) & (r < .985); cl = np.where(k, 1, cl); H = np.where(k, 13 + 7 * (1 - (q / np.maximum(w, 1e-3)) ** 2), H)
    m = ((r > .765) & (r < .975)) | (cl > 0); col = np.where(((r < .815) | (cl > 0))[..., None], GOLD, IRON) * (.55 + .8 * a)[..., None]
    out = lit(H + b * .7, col, .8, .6); save('orb', out, m * np.clip((.985 - r) * n / 2, 0, 1), lossy=False)
    g = np.exp(-(((x / n + .13) / .13) ** 2 + ((y / n + .2) / .075) ** 2)) * .55 + np.exp(-((r - .74) / .05) ** 2) * np.clip(-y / n * 2, 0, 1) * .3 + np.exp(-((r - .72) / .07) ** 2) * np.clip(y / n * 2, 0, 1) * .2
    sh = step(.45, .8, r) * .75; al = np.maximum(sh, g) * (r < .79); save('glass', np.where((g > sh * .5)[..., None], 1., 0.), al, lossy=False)

def slot(name, gold, n=96):
    d = rect(n, n, 3); a, b = noise(n, n); H = tor(d, 4, 4) * 4 + tor(d, 9.5, 1.6) * 2; m = d < 11.5
    col = np.where((d > 8)[..., None], GOLD if gold else DARKG, IRON) * (.6 + .8 * a)[..., None]
    bg = C('0d0b0c') * (.7 + .5 * a)[..., None] + .02 * step(10, 40, d)[..., None]
    save(name, np.where(m[..., None], lit(H + b * .4, col, .8, .5), bg), np.clip(d, 0, 1), lossy=False)

def plate(w=900, h=150): # 아래 가운데 받침돌
    y, x = np.mgrid[0:h, 0:w] + .5; u = np.abs(x - w / 2) / (w / 2); top = 34 + 26 * u ** 2 + 14 * np.maximum(0, np.cos(u * 14)) * (u > .55); d = np.minimum(y - top, 999); a, b = noise(h, w)
    H = tor(d, 6, 6) * 5 + tor(d, 15, 2) * 2 + np.where(d > 20, -2, 0); col = np.where((np.abs(d - 15) < 2.5)[..., None], GOLD, np.where((d < 12.5)[..., None], IRON, C('2a2523'))) * (.55 + .85 * a)[..., None]
    out = lit(H + b * 1.1 + a * 5, col, .7, .4); save('plate', out, np.clip(d, 0, 1) * step(0, .03, 1 - u), lossy=False)

def bar(w=640, h=48): # 보스 생명력 틀
    d = rect(h, w, 3); a, b = noise(h, w); y, x = np.mgrid[0:h, 0:w] + .5; q = np.minimum(x, w - x); yy = np.abs(y - h / 2)
    body = (yy < 17) & (q > 26); e = np.where(body, np.minimum(17 - yy, q - 26), -1); hole = (e > 7); sp = (q < 44) & (yy < 22 * (1 - np.abs(q - 24) / 24))
    H = tor(e, 3.5, 3.5) * 4; H = np.where(sp, 7 - yy * .22 - np.abs(q - 24) * .12, H); m = (body & ~hole) | sp
    save('bar', lit(H + b * .4, np.where((sp | (e > 5))[..., None], GOLD, IRON) * (.6 + .8 * a)[..., None], .8, .5), m.astype(float), lossy=False)

def skill(name, paint, bg, n=128, hollow=0.0): # 어둠 속에서 타오르는 기술 그림
    s = 3; im = Image.new('L', (n * s, n * s)); d = ImageDraw.Draw(im); paint(d, n * s); m0 = im.resize((n, n), Image.LANCZOS)
    g = lambda r: np.asarray(m0.filter(ImageFilter.GaussianBlur(r))) / 255
    y, x = np.mgrid[0:n, 0:n] / n - .5; f = fbm(n, 1.6, 2); c = C(bg)
    out = c * (.28 * np.clip(1 - np.hypot(x, y) * 1.5, 0, 1) + .2 * f)[..., None] + c * (g(12) * 1.5)[..., None] + mix(c, 1, .45) * (g(4) * 1.0)[..., None] + (g(.8) ** 1.2 * (.65 + .5 * f) * (1 - hollow * step(.45, .95, g(7))))[..., None] * mix(c, 1, .8)
    save(name, out * (1 - .75 * step(.36, .55, np.maximum(np.abs(x), np.abs(y))))[..., None])
def curve(d, z, pts, w0, w1=0): # 끝이 가늘어지는 획
    pts = np.array(pts) * z; k = 60; t = np.linspace(0, 1, k)[:, None]; p = (1 - t) ** 2 * pts[0] + 2 * t * (1 - t) * pts[1] + t ** 2 * pts[2]
    for i, q in enumerate(p): r = (w0 * np.sin(np.pi * i / k) + w1) * z / 2; d.ellipse([q[0] - r, q[1] - r, q[0] + r, q[1] + r], fill=255)
def P(d, z, pts): d.polygon([(a * z, b * z) for a, b in pts], fill=255)
def ring_(d, z, r, w): d.ellipse([(.5 - r) * z, (.5 - r) * z, (.5 + r) * z, (.5 + r) * z], outline=255, width=int(w * z))
def s_spin(d, z):
    for i in range(3):
        a = i * 2.094; q = lambda r, t: (.5 + r * np.cos(a + t), .5 + r * np.sin(a + t)); curve(d, z, [q(.12, 0), q(.5, .5), q(.34, 1.7)], .1, .01)
def s_rush(d, z):
    P(d, z, [(.9, .1), (.5, .42), (.58, .5)]); curve(d, z, [(.1, .9), (.4, .55), (.86, .14)], .1, .01); curve(d, z, [(.08, .62), (.3, .5), (.6, .24)], .04); curve(d, z, [(.38, .92), (.5, .7), (.76, .4)], .04)
def s_smash(d, z):
    P(d, z, [(.44, .06), (.56, .06), (.6, .52), (.5, .62), (.4, .52)])
    for a in (-1.1, -.6, .6, 1.1): curve(d, z, [(.5, .64), (.5 + a * .22, .7), (.5 + a * .42, .86 - abs(a) * .08)], .05, .01)
    d.ellipse([.2 * z, .66 * z, .8 * z, .8 * z], outline=255, width=int(.025 * z))
def s_leap(d, z): curve(d, z, [(.1, .8), (.3, .0), (.72, .56)], .09, .02); P(d, z, [(.62, .52), (.88, .5), (.76, .84)]); curve(d, z, [(.5, .9), (.74, .84), (.96, .9)], .05)
def s_fan(d, z):
    for a in (-.55, 0, .55):
        c, s = np.sin(a), -np.cos(a); q = lambda r, o=0: (.5 + c * r - s * o, .92 + s * r + c * o); P(d, z, [q(.1, .012), q(.1, -.012), q(.62, -.012), q(.62, .012)]); P(d, z, [q(.6, .06), q(.84), q(.6, -.06)])
def s_rain(d, z):
    for x, y in ((.24, .1), (.46, .3), (.68, .06), (.84, .36), (.3, .5)): P(d, z, [(x, y), (x + .02, y), (x - .06, y + .3), (x - .08, y + .3)]); P(d, z, [(x - .12, y + .26), (x - .01, y + .28), (x - .1, y + .42)])
def s_dash(d, z):
    for i in range(3): x = .16 + i * .2; curve(d, z, [(x, .18), (x + .34, .5), (x, .82)], .03 + .03 * i, .01)
def s_ult(d, z):
    for i in range(10): a = i * .628; r = .44 if i % 2 else .32; P(d, z, [(.5 + .1 * np.cos(a - .5), .5 + .1 * np.sin(a - .5)), (.5 + r * np.cos(a), .5 + r * np.sin(a)), (.5 + .1 * np.cos(a + .5), .5 + .1 * np.sin(a + .5))])
    ring_(d, z, .2, .03)
def s_atk(d, z): curve(d, z, [(.14, .3), (.55, .0), (.88, .5)], .08, .0); P(d, z, [(.2, .74), (.74, .2), (.8, .16), (.78, .24), (.26, .8)]); P(d, z, [(.16, .66), (.34, .84), (.3, .88), (.12, .7)]); P(d, z, [(.2, .78), (.1, .88), (.13, .91), (.24, .82)])

# ---------- 장비 그림: 부품마다 부풀려서 빛을 비춘다 ----------
OUT = {}; KINDS = 'sword great bow helm armor glove boot ring neck'.split()
def item(name, parts, n=160, glow=None):
    if name[2:] in KINDS and name.startswith('i_') and n == 160: OUT[name[2:]] = parts
    s = 2; N = n * s; out = np.zeros((N, N, 3)); al = np.zeros((N, N)); G = lambda x, r: blur(x, r)
    a0, b0 = fbm(N, 1.3, 4), fbm(N, .6, 40)
    for shape, colr, hgt, rnd, spec in parts:
        im = Image.new('L', (N, N)); d = ImageDraw.Draw(im); Z = N / 110; T = lambda p: [(x * Z + N / 2, y * Z + N / 2) for x, y in p]
        for q in ([shape] if isinstance(shape, tuple) or (isinstance(shape[0], tuple) and not isinstance(shape[0][0], str)) else shape):
            if isinstance(q, list): d.polygon(T(q), fill=255)
            else: # ('o', x, y, rx, ry) 둥근 것, ('r', x, y, r, w) 고리, ('l', 점들, 폭) 선
                if q[0] == 'o': d.ellipse([*T([(q[1] - q[3], q[2] - q[4])])[0], *T([(q[1] + q[3], q[2] + q[4])])[0]], fill=255)
                if q[0] == 'r': d.ellipse([*T([(q[1] - q[3], q[2] - q[3])])[0], *T([(q[1] + q[3], q[2] + q[3])])[0]], outline=255, width=int(q[4] * Z))
                if q[0] == 'l': d.line(T(q[1]), fill=255, width=int(q[2] * Z), joint='curve')
        m = np.asarray(im) / 255.; r = rnd * Z / 2
        dome = np.sqrt(np.clip(G(m, r) * 2 - 1, 0, 1)) * m
        sh = np.clip(G(np.roll(m, (int(3 * Z), int(2 * Z)), (0, 1)), 2.5 * Z), 0, 1) * .75
        out *= (1 - sh * (1 - m))[..., None]; al = np.maximum(al, sh * .8)
        c = lit((dome * hgt * Z + b0 * .9 + a0 * 3), np.ones((N, N, 3)) * C(colr) * (.55 + .9 * a0)[..., None], .75, spec)
        e = 1 - np.clip(G(m, .7 * Z) * 2 - 1, 0, 1); c *= (1 - e * .55)[..., None] # 어두운 테두리
        out = mix(out, c, m[..., None]); al = np.maximum(al, m)
    if glow: # 뒤로 번지는 빛
        g = np.clip(G(al, 9 * Z / 3) * 1.1 + G(al, 9 * Z) * .5, 0, 1) * .8 * (.6 + .8 * a0); out = mix(C(glow) * np.ones((N, N, 3)), out, (al / np.maximum(1e-3, al + g * (1 - al)))[..., None]); al = al + g * (1 - al)
    im = Image.fromarray((np.clip(np.dstack([out, al]), 0, 1) * 255).astype(np.uint8)).resize((n, n), Image.LANCZOS)
    im.save(f'art/{name}.png'); conf(name)
ST, GO, LE, WO, BO, RE = 'a8adb5', 'c8963c', '5a3824', '6b4628', 'c8b48c', '8a1a14'
def rot(pts, a, ox=0, oy=0): c, s = np.cos(a), np.sin(a); return [(x * c - y * s + ox, x * s + y * c + oy) for x, y in pts]
def items():
    q = np.pi / 4; R = lambda p: rot(p, q)
    item('i_sword', [(R([(-7, -50), (0, -66), (7, -50), (6, 22), (-6, 22)]), ST, 4, 6, .9), (R([(-1.2, -48), (1.2, -48), (1.2, 18), (-1.2, 18)]), '50545c', 1, 2, .3), (R([(-3.5, 28), (3.5, 28), (3.5, 52), (-3.5, 52)]), LE, 4, 5, .2), (R([(-24, 18), (-20, 23), (20, 23), (24, 18), (21, 31), (-21, 31)]), GO, 5, 6, .8), (('o', *R([(0, 56)])[0], 6.5, 6.5), GO, 6, 7, .9), (('o', *R([(0, 26)])[0], 4, 4), RE, 5, 5, 1.)])
    item('i_great', [(R([(-13, -46), (0, -68), (13, -46), (11, 16), (-11, 16)]), '8f9299', 6, 11, .8), (R([(-2.5, -44), (2.5, -44), (2.5, 12), (-2.5, 12)]), '3c3e44', 2, 3, .3), ([R([(-12, -30), (-22, -24), (-12, -18)]), R([(12, -30), (22, -24), (12, -18)]), R([(-12, -8), (-22, -2), (-12, 4)]), R([(12, -8), (22, -2), (12, 4)])], '8f9299', 3, 4, .8), (R([(-4, 22), (4, 22), (4, 58), (-4, 58)]), LE, 5, 6, .2), (R([(-31, 8), (-24, 16), (24, 16), (31, 8), (26, 27), (-26, 27)]), GO, 6, 8, .8), (('o', *R([(0, 60)])[0], 7, 7), GO, 6, 8, .9), (('o', *R([(0, 20)])[0], 5, 5), RE, 5, 6, 1.)])
    arc = [(np.cos(t) * 46 - 22 + 6 * np.cos(3 * t), np.sin(t) * 50) for t in np.linspace(-1.35, 1.35, 30)]; ar = lambda p: rot(p, -.35)
    item('i_bow', [(('l', ar([arc[0], (-14, 0), arc[-1]]), 1.4), 'd8ccb0', 1, 1, .1), (('l', ar(arc), 7), WO, 6, 6, .3), (('l', ar(arc[12:18]), 11), LE, 5, 8, .2), ([('l', ar(arc[5:7]), 10), ('l', ar(arc[23:25]), 10), ('o', *ar([arc[0]])[0], 4, 4), ('o', *ar([arc[-1]])[0], 4, 4)], GO, 5, 7, .8), (('l', ar([(-30, 0), (38, 0)]), 2.5), BO, 2, 2, .2), (ar([(36, -7), (52, 0), (36, 7), (40, 0)]), ST, 3, 4, .9)])
    item('i_helm', [([(-30, 2), (-52, -14), (-50, -46), (-40, -24), (-26, -16)], BO, 7, 8, .5), ([(30, 2), (52, -14), (50, -46), (40, -24), (26, -16)], BO, 7, 8, .5), ([(-31, 6), (-28, -20), (-14, -38), (0, -43), (14, -38), (28, -20), (31, 6), (28, 42), (8, 48), (0, 34), (-8, 48), (-28, 42)], '8b9098', 14, 26, .8), ([(-24, 0), (-5, 7), (-5, 14), (-24, 9)], '0a0606', 0, 1, 0), ([(24, 0), (5, 7), (5, 14), (24, 9)], '0a0606', 0, 1, 0), ([(-4, -46), (4, -46), (4, 30), (0, 36), (-4, 30)], GO, 5, 6, .8), ([(-31, -4), (-26, -12), (26, -12), (31, -4), (28, 0), (0, 4), (-28, 0)], GO, 4, 6, .8), ([('o', -18, 28, 2, 2), ('o', -18, 36, 2, 2), ('o', 18, 28, 2, 2), ('o', 18, 36, 2, 2)], '15100e', 0, 1, 0)])
    item('i_armor', [([(-30, -34), (-14, -42), (0, -32), (14, -42), (30, -34), (30, 6), (22, 44), (0, 50), (-22, 44), (-30, 6)], '8b9098', 14, 26, .8), ([(-2, -28), (2, -28), (2, 46), (-2, 46)], '5a5e66', 3, 3, .5), ([(-26, 12), (26, 12), (25, 20), (-25, 20)], LE, 4, 6, .2), ([(-23, 30), (23, 30), (22, 34), (-22, 34)], '5a5e66', 2, 3, .5), (('o', -38, -24, 17, 16), '7d828a', 10, 17, .8), (('o', 38, -24, 17, 16), '7d828a', 10, 17, .8), ([('r', -38, -24, 17, 3), ('r', 38, -24, 17, 3)], GO, 3, 3, .8), ([(0, -24), (13, -12), (0, 4), (-13, -12)], GO, 5, 7, .8), ([(0, -18), (7, -12), (0, -3), (-7, -12)], RE, 5, 6, 1.), (('o', 0, 16, 5, 5), GO, 4, 5, .8)])
    item('i_glove', [([(-22, 48), (-28, 6), (18, 6), (14, 48)], '7d828a', 12, 20, .8), ([(-30, 10), (-26, -2), (20, -2), (22, 10)], GO, 5, 8, .8), ([(-22, 0), (-24, -22), (20, -22), (18, 0)], '8b9098', 9, 14, .7), ([(-34, -2), (-44, -20), (-36, -28), (-22, -12)], '8b9098', 7, 9, .7), ([('l', [(-18, -20), (-20, -42)], 9), ('l', [(-7, -20), (-7, -49)], 9), ('l', [(4, -20), (6, -47)], 9), ('l', [(15, -20), (19, -39)], 8)], '8b9098', 6, 8, .8), ([('o', -17, -20, 5, 5), ('o', -6, -22, 5, 5), ('o', 5, -22, 5, 5), ('o', 15, -19, 4.5, 4.5)], GO, 5, 6, .8), ([(-4, 16), (4, 26), (-4, 38), (-12, 26)], RE, 5, 6, 1.)])
    item('i_boot', [([(-26, -46), (10, -46), (8, 8), (18, 18), (42, 26), (46, 44), (-24, 44), (-26, 10)], '7d828a', 13, 20, .7), ([(-28, -48), (12, -48), (11, -36), (-27, -36)], GO, 5, 8, .8), ([(-26, 38), (48, 38), (48, 47), (-26, 47)], LE, 4, 6, .2), ([(-24, -12), (8, -12), (8, -5), (-24, -5)], LE, 4, 5, .2), ([(-24, 10), (10, 10), (13, 17), (-24, 17)], LE, 4, 5, .2), ([('o', -6, -8.5, 4.5, 4.5), ('o', -6, 13.5, 4.5, 4.5)], GO, 4, 5, .9), ([(-10, -34), (2, -34), (0, -16), (-4, -12), (-8, -16)], '9aa0a8', 5, 7, .9)])
    item('i_ring', [(('r', 0, 14, 32, 10), GO, 8, 9, .9), ([(-14, -14), (14, -14), (20, -32), (-20, -32)], GO, 6, 8, .8), ([(-16, -34), (-9, -48), (9, -48), (16, -34), (0, -14)], RE, 9, 13, 1.), ([('o', -24, -6, 4, 4), ('o', 24, -6, 4, 4)], GO, 4, 5, .9)])
    ch = [(np.sin(t) * 34, -np.cos(t) * 36 - 10) for t in np.linspace(-2.5, 2.5, 25)]
    item('i_neck', [([('o', x, y, 3.6, 3.6) for x, y in ch], GO, 5, 4, .9), ([(0, 6), (22, 26), (0, 54), (-22, 26)], GO, 8, 12, .8), ([(0, 15), (13, 27), (0, 44), (-13, 27)], RE, 8, 11, 1.), (('r', 0, 9, 6, 3), GO, 3, 3, .8)])
    item('i_coin', [(('o', -10, 22, 34, 16), 'b8842c', 6, 9, .7), (('o', 12, 8, 34, 16), 'd09a38', 6, 9, .8), (('o', -4, -12, 34, 18), 'e0ac44', 6, 9, .9), (('r', -4, -12, 20, 2), '8a6020', 1, 2, .3)], 96)
    item('i_shard', [([(-26, 34), (-34, 0), (-20, -18), (-10, 10), (-8, 38)], '3c9c90', 8, 12, 1.), ([(26, 34), (34, 6), (22, -12), (12, 10), (10, 38)], '3c9c90', 8, 12, 1.), ([(-14, 40), (-16, -20), (0, -50), (16, -20), (14, 40), (0, 48)], '62d0c0', 11, 16, 1.)], 96)
    item('i_skull', [([(-24, 14), (-34, -4), (-32, -28), (-16, -44), (16, -44), (32, -28), (34, -4), (24, 14), (20, 40), (-20, 40)], BO, 15, 24, .4), ([('o', -14, -4, 10, 10), ('o', 14, -4, 10, 10), [(0, 8), (6, 20), (-6, 20)]], '0a0505', 0, 1, 0), ([('l', [(x, 27), (x, 41)], 2) for x in (-12, -4, 4, 12)], '2a1c14', 0, 1, 0)], 96)

METAL = ('a8adb5', '8f9299', '8b9098', '7d828a', '9aa0a8')
def variants(): # 격이 낮은 것 두 가지와 고유 장비. 기본 그림의 부품을 빼고 물들인다
    import re
    def make(name, k, metal, trim, gem, drop=(), dark=None, wood=None, add=(), glow=None, eye=None):
        pal = {m: metal for m in METAL if metal}; pal.update({GO: trim, RE: gem, ST: metal or ST})
        if dark: pal.update({'50545c': dark, '3c3e44': dark, '5a5e66': dark})
        if wood: pal[WO] = wood
        if eye: pal['0a0606'] = eye
        item(name, [(p[0], pal.get(p[1], p[1]), *p[2:]) for i, p in enumerate(OUT[k]) if i not in drop] + list(add), glow=glow)
    low = {'sword': (5,), 'great': (2, 6), 'bow': (3,), 'helm': (0, 1, 7), 'armor': (4, 5, 6, 7, 8), 'glove': (5, 6), 'boot': (6,), 'ring': (3,), 'neck': (2,)}
    mid = {'sword': (5,), 'great': (2,), 'bow': (), 'helm': (0, 1), 'armor': (7, 8), 'glove': (6,), 'boot': (), 'ring': (), 'neck': ()}
    for k in KINDS:
        hide = k in ('helm', 'armor', 'glove', 'boot')
        make(f'i_{k}0', k, '6a4c34' if hide else '8c7c6c', {'ring': 'a8623a', 'neck': 'c0b08c'}.get(k, '5c5046'), '5a5048', low[k])
        make(f'i_{k}1', k, '767b84', 'a4a9b2', '3a68b0', mid[k], wood='2e2826')
    src = open('scripts/models.gd').read(); dat = open('scripts/data.gd').read()
    kind = {m[1]: m[3] or m[2] for m in re.finditer(r'\t"(\w+)": \{"n": "[^"]*", "slot": "(\w+)"(?:, "k": "(\w+)")?', dat)}
    q = np.pi / 4; R = lambda p: rot(p, q); tri = lambda x, y, a, l, w: [(x + np.cos(a + 1.57) * w, y + np.sin(a + 1.57) * w), (x + np.cos(a) * l, y + np.sin(a) * l), (x - np.cos(a + 1.57) * w, y - np.sin(a + 1.57) * w)]
    for m in re.finditer(r'\t"(\w+)": \["(\w+)", "(\w+)", "(\w+)", "(\w+)"\]', src):
        u, metal, trim, gl, ex = m.groups(); k = kind[u]; add = []; drop = ()
        if k == 'helm':
            if ex in ('crown', 'spike'): add = [([tri(x, -34 + abs(x) * .35, -1.57 + x * .018, 22, 5) for x in (-22, -11, 0, 11, 22)], trim, 5, 5, .9)]; drop = (0, 1)
            if ex == 'skull': add = [([('o', -14, 3, 9, 9), ('o', 14, 3, 9, 9)], '0a0605', 1, 3, 0), ([('o', -14, 3, 4, 4), ('o', 14, 3, 4, 4)], gl, 3, 4, 1.), ([('l', [(x, 26), (x, 42)], 2.4) for x in (-16, -8, 8, 16)], '241a12', 0, 1, 0)]; drop = (0, 1, 3, 4, 6, 7)
            if ex == 'horn': add = [([tri(x, -36, -1.57 + x * .02, 18, 5) for x in (-9, 0, 9)], gl, 5, 5, 1.)]
        if k == 'armor':
            if ex == 'spike' or ex == 'horn': add = [([tri(s * x, -36, -1.57 + s * .5, 24, 5) for s in (-1, 1) for x in (32, 44)], trim, 5, 5, .9)]
            if ex == 'wing': add = [([tri(s * 36, -28 + i * 8, -1.57 + s * (.55 + i * .35), 30 - i * 3, 5) for s in (-1, 1) for i in range(4)], gl, 5, 5, .9)]
            if ex == 'skull': add = [([('o', s * 38, -26, 11, 11) for s in (-1, 1)], BO, 8, 10, .4), ([('o', s * 38 + e * 4, -25, 2.8, 3) for s in (-1, 1) for e in (-1, 1)], '0a0605', 0, 1, 0), ([('l', [(x * 3, 22 + abs(x)), (x * 8, 30 + abs(x) * 2)], 3) for x in (-3, -2, -1, 1, 2, 3)], BO, 4, 4, .4)]
        if k == 'glove' and ex in ('spike', 'fang', 'skull', 'horn'): add = [([tri(x, y, -1.57 + x * .012, 16, 4) for x, y in ((-20, -40), (-7, -47), (6, -45), (19, -37))], BO if ex in ('fang', 'skull') else gl, 5, 4, .9)]
        if k == 'boot': add = [([tri(-24, -30 + i * 13, 3.6 - i * .2, 24 - i * 2, 6) for i in range(3)], gl if ex == 'wing' else BO if ex == 'skull' else trim, 5, 5, .9)]
        if k == 'ring' and ex in ('spike', 'crown'): add = [([tri(x, -30, -1.57 + x * .045, 26, 4) for x in (-18, 18)] + [tri(x, 34, 1.57 - x * .02, 18, 4) for x in (-14, 0, 14)], trim, 5, 5, .9)]
        if k == 'ring' and ex == 'skull': add = [(('o', 0, -32, 17, 16), BO, 9, 12, .4), ([('o', -6, -32, 4.5, 5), ('o', 6, -32, 4.5, 5)], gl, 1, 2, 1.)]
        if k == 'neck' and ex in ('spike', 'fang'): add = [([tri(x, 14 + abs(x) * -.3, 1.57 - x * .012, 26, 5) for x in (-28, 28)], BO if ex == 'fang' else gl, 5, 5, .9)]
        if u == 'gambler': add = [([(-17, 12), (17, 12), (17, 46), (-17, 46)], 'e8e0d0', 7, 9, .7), ([('o', x, y, 3.4, 3.4) for x, y in ((-9, 20), (9, 20), (0, 29), (-9, 38), (9, 38))], 'a01020', 0, 1, 0)]
        if k in ('sword', 'great'):
            w = 7 if k == 'sword' else 13
            if ex == 'wing': add = [([R(tri(s * 14, 24, -1.57 + s * (.5 + i * .4), 26 - i * 3, 4)) for s in (-1, 1) for i in range(3)], trim, 5, 5, .9)]
            else: add = [([R(tri(s * w, y, -1.57 + s * .9, 14, 5)) for s in (-1, 1) for y in (-34, -16, 2)], BO if ex == 'fang' else metal, 4, 4, .9)]
        if k == 'bow': b = rot([(26, -22), (30, 0), (26, 22)], -.35); add = [([tri(x, y, a - .35, 24, 5) for (x, y), a in zip(b, (-.7, 0, .7))], gl if ex == 'wing' else BO, 5, 5, .8)]
        make('u_' + u, k, metal, trim, gl, drop, dark=gl, wood=metal, add=add, glow=gl, eye=gl if k == 'helm' and ex != 'skull' else None)

def glyphs(): # 축복 그림: icon.gd의 도형을 불빛으로 다시 그린다
    import re
    src = open('scripts/icon.gd').read(); poly = {m[1]: eval(m[2]) for m in re.finditer(r'\t"(\w+)": (\[\[\[.*\]\]\]),?\n', src)}
    def draw(k):
        def f(d, z):
            for q in poly.get(k, []): P(d, z, [(x / 130 + .5, y / 130 + .5) for x, y in q])
            if k == 'eye': d.ellipse([.24 * z, .24 * z, .76 * z, .76 * z], outline=255, width=int(.05 * z)); d.ellipse([.42 * z, .42 * z, .58 * z, .58 * z], fill=255); [P(d, z, [(.5 + a * .14 - b * .03, .5 + b * .14 - a * .03), (.5 + a * .42, .5 + b * .42), (.5 + a * .14 + b * .03, .5 + b * .14 + a * .03)]) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            if k == 'clock': ring_(d, z, .32, .05); d.line([.5 * z, .5 * z, .5 * z, .27 * z], fill=255, width=int(.05 * z)); d.line([.5 * z, .5 * z, .66 * z, .58 * z], fill=255, width=int(.05 * z))
            if k == 'snow':
                for i in range(6):
                    a = i * np.pi / 3; e = lambda r, o=0: ((.5 + r * np.cos(a + o)) * z, (.5 + r * np.sin(a + o)) * z); d.line([*e(0), *e(.38)], fill=255, width=int(.04 * z))
                    for o in (-.35, .35): d.line([*e(.2), *e(.32, o)], fill=255, width=int(.035 * z))
            if k == 'burst': s_ult(d, z)
        return f
    for k, c in {'great': 'ff5a2a', 'wing': '9ad05a', 'heart': 'e01a1a', 'boot': '5ad0a0', 'eye': 'ffc23a', 'fang': 'd01020', 'star': '9a6aff', 'clock': '6ab0ff', 'shield': '9aa8b8', 'dash': '4a8ad8', 'bolt': '6aa0ff', 'flame': 'ff6a1a', 'snow': '6ad0ff', 'burst': 'ff3a1a', 'wave': '5ad0e0'}.items(): skill('g_' + k, draw(k), c, hollow=.0 if k in ('eye', 'clock', 'snow', 'burst') else .72)

if __name__ == '__main__':
    for i in range(3): floor(f'floor{i}', 1024, i)
    wall(); detail(); splats(); arcs()
    frame('panel', 192, 9, True, '1d1817', fa=.97); frame('panel2', 128, 6, False, '161213', corner=False, fa=.95); frame('card', 192, 8, False, '1a1514')
    frame('tip', 128, 5, True, '0a0808', corner=False, fa=.94)
    button('btn', '2e2725', '6a5a48'); button('btn_h', '4a3528', 'b08a4a', glow=.25); button('btn_p', '1e1816', '8a6a3a', 1); button('btn_x', '1c1a1a', '35302c')
    button('red', '6e1610', '9a7440'); button('red_h', '96200f', 'd8a85a', glow=.35); button('red_p', '430c09', '8a6a3a', 1)
    orb(); slot('slot', False); slot('slot_g', True); plate(); bar()
    for n, f, c in (('spin', s_spin, 'ff5a1a'), ('rush', s_rush, 'ff8a2a'), ('smash', s_smash, 'ff4a12'), ('leap', s_leap, 'e8641e'), ('fan', s_fan, 'd8a83a'), ('rain', s_rain, 'e0b850'), ('dash', s_dash, '4a8ad8'), ('ult', s_ult, 'e0201a'), ('atk', s_atk, 'b8a890')): skill('s_' + n, f, c)
    items(); variants(); glyphs()
