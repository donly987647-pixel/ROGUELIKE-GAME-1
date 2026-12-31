"""배경음악 5곡을 만든다: python3 tools/make_music.py → music/*.wav (외부 음원 없음)"""
import wave, os
import numpy as np
R = 22050
rng = np.random.default_rng(3)
f = lambda n: 440 * 2 ** ((n - 69) / 12)

def note(buf, t, n, d, kind, vol):
    m = int(d * R); x = np.arange(m) / R; h = f(n)
    if kind == 'pad':
        s = sum(np.sin(2 * np.pi * h * k * x * (1 + e)) / k for k in (1, 2, 3) for e in (-.003, .003)) / 3
        s *= np.minimum(1, x / (d * .3)) * np.minimum(1, (d - x) / (d * .35))
    elif kind == 'bass':
        s = np.tanh(2 * np.sin(2 * np.pi * h * x)) * np.exp(-x * 5)
    elif kind == 'pluck':
        s = (np.sin(2 * np.pi * h * x) + .5 * np.sin(4 * np.pi * h * x) + .2 * np.sin(6.02 * np.pi * h * x)) * np.exp(-x * 4.5)
    elif kind == 'drum':
        s = np.sin(2 * np.pi * (48 * x + 9 * (1 - np.exp(-x * 26)))) * np.exp(-x * 8) * 1.6
    else:
        w = rng.standard_normal(m); s = np.diff(w, prepend=0) * np.exp(-x * (40 if kind == 'hat' else 16)) * .5
    i = (int(t * R) + np.arange(m)) % len(buf)   # 끝을 넘으면 앞으로 돌려 이음매를 없앤다
    np.add.at(buf, i, s * vol)

def song(name, bpm, chords, scale, beat, seed, dens):
    r = np.random.default_rng(seed); b = 60 / bpm; bars = len(chords) * 2
    L = int(bars * 4 * b * R); a = np.zeros(L)
    for bar in range(bars):
        root, third = chords[bar // 2]; t = bar * 4 * b
        if bar % 2 == 0:
            for n in (root, root + 7, root + third + 12): note(a, t, n + 12, 8 * b, 'pad', .11)
        for s in range(16):
            u = t + s * b / 4
            if beat:
                if beat[0][s] == 'x': note(a, u, 0, .4, 'drum', .42)
                if beat[1][s] == 'x': note(a, u, 0, .25, 'snare', .16)
                if beat[2][s] == 'x': note(a, u, 0, .08, 'hat', .07)
                if beat[3][s] == 'x': note(a, u, root - 12 + (12 if s % 8 == 6 else 0), .35, 'bass', .22)
            if r.random() < dens and s % 2 == 0:
                note(a, u, root + 24 + scale[r.integers(len(scale))], 1.1, 'pluck', .11)
    e = np.zeros(L)
    for k, d in enumerate((.19, .31, .47, .67)): e += np.roll(a, int(d * R)) * .32 / (k + 1)
    a = np.tanh((a + e) * 1.2); a = a / np.abs(a).max() * .8
    os.makedirs('music', exist_ok=True)
    with wave.open(f'music/{name}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((a * 32000).astype('<i2').tobytes())

m = [0, 2, 3, 7, 8, 12]; ph = [0, 1, 4, 5, 7, 12]
song('town', 72, [(45, 3), (41, 4), (48, 4), (43, 4)], [0, 3, 7, 10, 12, 14], None, 1, .3)
song('grave', 112, [(45, 3), (45, 3), (41, 4), (43, 4), (45, 3), (48, 4), (41, 4), (40, 4)], m, ['x..x..x.x..x..x.', '....x.......x...', 'x.x.x.x.x.x.x.x.', 'x..x..x.x..x..x.'], 2, .22)
song('frost', 120, [(47, 3), (43, 4), (50, 4), (45, 4), (47, 3), (43, 4), (40, 3), (42, 4)], [0, 2, 3, 7, 10, 14], ['x...x...x...x...', '....x.......x..x', '..x...x...x...x.', 'x.xx..x.x.xx..x.'], 5, .34)
song('abyss', 132, [(40, 3), (41, 4), (40, 3), (43, 3), (40, 3), (41, 4), (38, 3), (41, 4)], ph, ['x..xx..xx..xx.x.', '....x..x....x...', 'xxxxxxxxxxxxxxxx', 'xx.xx.xxxx.xx.xx'], 9, .2)
song('boss', 146, [(38, 3), (38, 3), (34, 4), (36, 4), (38, 3), (39, 4), (34, 4), (33, 4)], ph, ['x.x.x..xx.x.x..x', '....x.......x.xx', 'x.xxx.xxx.xxx.xx', 'xxx.xxx.xxx.xxxx'], 12, .34)
