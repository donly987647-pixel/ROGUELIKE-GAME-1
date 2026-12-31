"""배경음악을 합성해 music/*.wav로 저장한다: python3 tools/make_music.py (numpy 필요)"""
import wave
import numpy as np
R = 22050
rng = np.random.default_rng(7)
f = lambda n: 440 * 2 ** ((n - 69) / 12)

def note(n, d, kind, vol):
    t = np.arange(int(d * R)) / R
    p = f(n) * t
    if kind == 'bass': w = 2 * np.abs(2 * (p % 1) - 1) - 1 + .35 * np.sign(np.sin(2 * np.pi * p)); e = np.exp(-t * 4)
    elif kind == 'lead':
        p = f(n) * t + .004 * np.sin(2 * np.pi * 5.5 * t)
        w = sum(np.sin(2 * np.pi * p * k) / k for k in (1, 3, 5)); e = np.exp(-t * 2.6)
    elif kind == 'pluck': w = sum(np.sin(2 * np.pi * p * k) / k ** 1.3 for k in (1, 2, 3, 4)); e = np.exp(-t * 9)
    else: w = sum(np.sin(2 * np.pi * p * (1 + c)) for c in (-.003, 0, .003)) / 2; e = np.minimum(1, t * 8) * .8
    e = e * np.minimum(1, t * 300) * np.minimum(1, (d - t) * 60)
    return w * e * vol

def kick(): t = np.arange(int(.2 * R)) / R; return np.sin(2 * np.pi * (45 * t + 7 * (1 - np.exp(-t * 28)))) * np.exp(-t * 16) * .75
def snare(): t = np.arange(int(.16 * R)) / R; return (rng.normal(size=t.size) * .28 + np.sin(2 * np.pi * 190 * t) * .3) * np.exp(-t * 24)
def hat(o): t = np.arange(int((.12 if o else .04) * R)) / R; return np.diff(rng.normal(size=t.size), prepend=0) * np.exp(-t * (25 if o else 90)) * .09

def song(name, bpm, chords, tunes, minor=False):
    beat = 60 / bpm; bars = len(chords); out = np.zeros(int(round(bars * 4 * beat * R)))
    def put(at, w):
        i = int(at * beat * R); idx = (i + np.arange(w.size)) % out.size  # 끝소리는 앞으로 이어 붙여 이음매를 없앤다
        out[idx] += w
    for b, (root, minor3) in enumerate(chords):
        tri = [0, 3 if minor3 else 4, 7]; at = b * 4
        for i in range(8): put(at + i / 2, note(root - 24 + (12 if i % 4 == 3 else 7 if i % 8 == 6 else 0), beat * .48, 'bass', .26))
        for k in tri: put(at, note(root + k, beat * 4, 'pad', .035))
        for i in range(16):
            put(at + i / 4, note(root + 12 + (tri + [12])[[0, 1, 2, 3, 2, 1, 2, 1][i % 8]], beat * .24, 'pluck', .05))
            put(at + i / 4, hat(i % 4 == 2))
        for i in (0, 2) if b % 4 != 3 else (0, 1.5, 2, 3.5): put(at + i, kick())
        for i in (1, 3) if b % 8 != 7 else (1, 3, 3.25, 3.5, 3.75): put(at + i, snare())
        x = at
        for n, d in tunes[b % len(tunes)]:
            if n: put(x, note(n, beat * d * .95, 'lead', .15))
            x += d
    out = np.tanh(out * 1.15); out *= .8 / np.abs(out).max()
    with wave.open(f'music/{name}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((out * 32767).astype('<i2').tobytes())
    print(name, round(out.size / R, 1), '초')

C, D, E, F, G, A, B = 60, 62, 64, 65, 67, 69, 71
o = 12
song('beach', 152, [(C, 0), (G - o, 0), (A - o, 1), (F, 0), (C, 0), (G - o, 0), (F, 0), (G - o, 0), (A - o, 1), (F, 0), (C, 0), (G - o, 0), (A - o, 1), (F, 0), (G - o, 0), (G - o, 0)], [
    [(G + o, 1), (E + o, .5), (G + o, .5), (C + 24, 1), (B + o, .5), (A + o, .5)], [(B + o, 1.5), (G + o, .5), (D + o, 1), (G + o, 1)],
    [(A + o, 1), (G + o, .5), (E + o, .5), (A + o, 1), (B + o, .5), (C + 24, .5)], [(A + o, 1.5), (F + o, .5), (C + o, 1), (0, 1)],
    [(E + o, .5), (G + o, .5), (C + 24, 1), (D + 24, .5), (C + 24, .5), (G + o, 1)], [(D + 24, 1), (B + o, 1), (G + o, 1), (B + o, 1)],
    [(C + 24, .5), (A + o, .5), (F + o, 1), (A + o, .5), (C + 24, .5), (A + o, 1)], [(B + o, .5), (C + 24, .5), (D + 24, 1), (B + o, 1), (0, 1)]])
song('maple', 140, [(D, 1), (D, 1), (F, 0), (G, 0), (D, 1), (C, 0), (A - o, 1), (A - o, 1), (F, 0), (C, 0), (G, 0), (D, 1), (F, 0), (C, 0), (A - o, 1), (A - o, 1)], [
    [(D + o, 1), (F + o, .5), (G + o, .5), (A + o, 1.5), (G + o, .5)], [(A + o, .5), (C + 24, .5), (A + o, 1), (G + o, .5), (F + o, .5), (D + o, 1)],
    [(F + o, 1), (A + o, 1), (C + 24, 1), (A + o, 1)], [(G + o, 1.5), (A + o, .5), (G + o, .5), (F + o, .5), (D + o, 1)],
    [(D + 24, 1), (C + 24, .5), (A + o, .5), (G + o, 1), (A + o, 1)], [(G + o, .5), (E + o, .5), (C + o, 1), (E + o, 1), (G + o, 1)],
    [(A + o, 2), (E + o, 1), (G + o, 1)], [(A + o, .5), (G + o, .5), (E + o, .5), (C + o, .5), (A, 1), (0, 1)]])
song('neon', 164, [(A - o, 1), (A - o, 1), (F - o, 0), (F - o, 0), (C, 0), (C, 0), (G - o, 0), (G - o, 0), (F - o, 0), (G - o, 0), (A - o, 1), (A - o, 1), (F - o, 0), (G - o, 0), (E - o, 0), (E - o, 0)], [
    [(A + o, .75), (A + o, .75), (C + 24, .5), (B + o, .5), (A + o, .5), (E + o, 1)], [(0, .5), (E + o, .5), (G + o, .5), (A + o, 1.5), (0, 1)],
    [(A + o, .75), (A + o, .75), (C + 24, .5), (D + 24, .5), (C + 24, .5), (A + o, 1)], [(0, .5), (C + 24, .5), (A + o, .5), (F + o, 1.5), (0, 1)],
    [(G + o, .75), (G + o, .75), (E + o, .5), (G + o, .5), (C + 24, .5), (E + 24, 1)], [(D + 24, .5), (C + 24, .5), (G + o, 1), (E + o, 1), (0, 1)],
    [(D + 24, .75), (B + o, .75), (G + o, .5), (B + o, 1), (D + 24, 1)], [(E + 24, .5), (D + 24, .5), (B + o, .5), (G + 13, .5), (E + o, 1), (0, 1)]])
