"""배경음악 5곡을 만든다: python3 tools/make_music.py → music/*.wav (외부 음원 없음. 옛 게임기 소리)"""
import wave, os
import numpy as np
R = 22050
rng = np.random.default_rng(3)
f = lambda n: 440 * 2 ** ((n - 69) / 12)

def note(buf, t, n, d, kind, vol):
    m = int(d * R); x = np.arange(m) / R; h = f(n); w = 2 * np.pi * h * x
    if kind == 'lead':   # 네모파에 떨림
        w = w + .018 * h / 50 * np.sin(2 * np.pi * 5.5 * x) * np.minimum(1, x * 4)
        s = sum(np.sin(w * k) / k * np.sin(np.pi * k * .3) for k in range(1, 10) if h * k < 9000) * np.exp(-x * 2.2) * np.minimum(1, x * 200)
    elif kind == 'arp': s = sum(np.sin(w * k) / k for k in (1, 3, 5) if h * k < 9000) * np.exp(-x * 11)
    elif kind == 'bell': s = (np.sin(w) + .4 * np.sin(w * 2) + .25 * np.sin(w * 3.98)) * np.exp(-x * 5)
    elif kind == 'bass': s = (2 / np.pi) * np.arcsin(np.sin(w)) * np.exp(-x * 3.5) * 1.3
    elif kind == 'pad': s = (np.sin(w) + np.sin(w * 1.004) + .3 * np.sin(w * 2)) / 2 * np.minimum(1, x * 3)
    elif kind == 'drum': s = np.sin(2 * np.pi * (46 * x + 8 * (1 - np.exp(-x * 30)))) * np.exp(-x * 11) * 1.5
    else: s = np.diff(rng.standard_normal(m), prepend=0) * np.exp(-x * (55 if kind == 'hat' else 20)) * .5
    s *= np.minimum(1, (d - x) / min(.03, d / 2))
    i = (int(t * R) + np.arange(m)) % len(buf)   # 끝을 넘으면 앞으로 돌려 이음매를 없앤다
    np.add.at(buf, i, s * vol)

# tune: 마디마다 8분음표 여덟 칸. 숫자는 으뜸음에서 센 음계 자리(1~7, 위 옥타브는 8~), . 쉼, - 늘임
def song(name, bpm, key, scale, chords, tune, beat, lead='lead', swing=0.0, soft=1.0):
    e = 30 / bpm; bars = len(tune); L = int(bars * 8 * e * R); a = np.zeros(L)
    at = lambda i: (i + (swing if i % 2 else 0)) * e
    deg = lambda k: key + 12 * ((k - 1) // 7) + scale[(k - 1) % 7]
    for b in range(bars):
        c = chords[b % len(chords)]; tri = [deg(c), deg(c + 2), deg(c + 4)]
        for n in tri: note(a, at(b * 8), n - 12, 8 * e, 'pad', .045)
        for i in range(8):
            u = at(b * 8 + i)
            for j in range(2): note(a, u + j * e / 2, tri[(i * 2 + j) % 3] + 12 * ((i + j) % 2), .16, 'arp', .035 * soft)
            if beat[0][i] == 'x': note(a, u, 0, .3, 'drum', .4)
            if beat[1][i] == 'x': note(a, u, 0, .2, 'snare', .14)
            if beat[2][i] == 'x': note(a, u, 0, .06, 'hat', .06)
            if beat[3][i] != '.': note(a, u, tri[0] - 24 + int(beat[3][i]) * 12 + (7 if beat[3][i] == '2' else 0) - (12 if beat[3][i] == '2' else 0), e * .95, 'bass', .26)
        ln = tune[b].split(); i = 0
        while i < 8:
            if ln[i] not in '.-':
                d = 1
                while i + d < 8 and ln[i + d] == '-': d += 1
                note(a, at(b * 8 + i), deg(int(ln[i])) + 12, e * d * (1.0 if d > 1 else .85) + .05, lead, .15)
            i += 1
    a = a + np.roll(a, int(e * 1.5 * R)) * .2 + np.roll(a, int(e * 3 * R)) * .09
    a = np.tanh(a * 1.3); a = a / np.abs(a).max() * .8
    os.makedirs('music', exist_ok=True)
    with wave.open(f'music/{name}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((a * 32000).astype('<i2').tobytes())

maj = [0, 2, 4, 5, 7, 9, 11]; mino = [0, 2, 3, 5, 7, 8, 10]; harm = [0, 2, 3, 5, 7, 8, 11]; lyd = [0, 2, 4, 6, 7, 9, 11]
song('town', 92, 60, maj, [1, 6, 4, 5], [
    '5 - 3 5 6 - 5 -', '3 - 1 3 5 - - .', '4 - 6 8 6 - 4 -', '5 - 4 3 2 - - .',
    '5 - 3 5 8 - 7 -', '6 - 5 3 5 - - .', '4 5 6 4 3 - 2 -', '1 - 3 - 1 - - .',
    '8 - 7 8 9 - 5 -', '6 - 7 6 5 - 3 -', '4 - 3 4 6 - 8 -', '7 - 6 - 5 - - .',
    '8 - 7 8 10 - 9 -', '8 - 6 5 3 - 5 -', '4 - 6 - 5 - 7 -', '8 - - - . . . .'], ['x...x...', '..x...x.', 'xxxxxxxx', '1.2.1.2.'], 'bell', .16, .8)
song('meadow', 138, 62, maj, [1, 5, 6, 4], [
    '1 3 5 3 8 - 5 .', '7 - 5 - 2 3 2 .', '6 5 3 1 3 - 6 .', '4 5 6 8 6 - 5 .',
    '1 3 5 3 8 - 10 .', '9 - 7 - 5 7 9 .', '8 7 6 3 6 - 8 .', '6 5 4 2 1 - - .',
    '10 - 8 10 12 - 10 8', '9 - 7 9 11 - 9 7', '8 - 6 8 10 - 8 6', '6 8 6 4 5 - - .',
    '10 10 . 8 12 - 10 8', '9 9 . 7 11 - 9 .', '8 7 6 5 6 8 10 8', '9 - 7 - 8 - - .'], ['x..xx...', '..x...x.', 'xxxxxxxx', '1.121.12'])
song('snow', 126, 64, lyd, [1, 2, 6, 5], [
    '5 . 8 . 7 5 . 3', '4 . 6 . 9 - 8 .', '6 . 8 . 10 8 . 6', '7 - 5 - 9 - - .',
    '5 . 8 . 7 5 . 10', '9 . 6 . 4 - 6 .', '8 6 5 3 6 - 5 .', '2 - 5 - 7 - - .',
    '12 - 11 10 8 - 5 .', '9 - 8 6 4 - 6 .', '10 - 9 8 6 - 3 .', '7 8 9 7 5 - - .',
    '12 - 11 10 12 - 8 .', '13 - 11 9 6 - 4 .', '8 . 6 . 10 . 8 .', '9 - 7 - 5 - - .'], ['x...x.x.', '..x...x.', '.xx.xxx.', '1..12.1.'], 'bell')
song('volcano', 150, 57, harm, [1, 1, 6, 5], [
    '1 1 5 1 8 - 7 5', '6 5 3 5 1 - - .', '6 6 8 6 10 - 8 6', '7 - 5 - 9 7 5 .',
    '1 1 5 1 8 - 10 8', '9 8 7 5 3 - 5 .', '8 8 6 8 13 - 10 8', '7 9 7 5 7 - - .',
    '8 10 12 10 8 5 3 5', '8 10 12 - 15 - 12 .', '13 10 8 6 8 10 13 .', '12 - 11 - 9 - 7 .',
    '8 10 12 10 8 5 3 5', '10 8 7 8 5 - 3 .', '6 8 10 8 13 12 10 8', '7 8 9 7 8 - - .'], ['x.xxx.x.', '..x...xx', 'xxxxxxxx', '11211121'])
song('boss', 168, 60, harm, [1, 6, 4, 5], [
    '1 . 1 5 . 1 8 .', '6 . 6 8 . 6 10 .', '4 . 4 8 . 6 11 .', '5 7 9 7 12 - 11 9',
    '8 . 8 7 8 . 5 .', '10 . 8 6 8 . 3 .', '11 . 10 8 6 . 4 .', '9 7 5 7 9 11 12 .',
    '15 - 12 - 10 - 8 -', '13 - 10 - 8 - 6 -', '11 - 13 - 15 - 11 -', '12 11 9 7 9 11 12 14',
    '15 14 15 12 10 12 8 .', '13 12 13 10 8 10 6 .', '11 10 11 8 6 8 4 .', '5 7 9 11 12 - - .'], ['xx.xx.x.', '..x...x.', 'xxxxxxxx', '11111112'])
song('sky', 120, 65, lyd, [1, 5, 2, 4], [
    '3 - 5 - 8 - 7 5', '9 - 7 - 5 - - .', '6 - 4 - 9 - 8 6', '8 - 6 - 4 - - .',
    '3 - 5 - 8 - 10 8', '9 - 11 - 9 7 5 .', '6 8 9 8 6 - 4 .', '4 6 8 - 6 - - .',
    '10 - 12 - 10 - 8 -', '9 - 11 - 9 - 7 -', '9 - 8 6 4 - 6 .', '8 - 6 - 8 11 - .',
    '12 - 10 - 8 10 12 -', '14 - 12 11 9 - 7 .', '6 - 9 - 8 6 4 .', '6 - 8 - 4 - - .'], ['x.....x.', '..x...x.', 'x.xxx.xx', '1.5.1.5.'], 'bell', .1, .7)
song('night', 156, 61, harm, [1, 4, 6, 5], [
    '1 - . 5 - . 8 -', '7 - . 4 - . 6 -', '6 - . 3 - . 8 -', '7 9 7 5 7 - . .',
    '8 - 7 8 5 - 3 -', '8 - 6 8 4 - 1 -', '10 - 8 10 6 - 3 -', '9 7 5 4 2 - . .',
    '12 - 10 8 12 - 10 8', '11 - 8 6 11 - 8 6', '13 - 10 8 13 - 10 8', '12 11 9 7 5 7 9 11',
    '15 - . 12 - . 10 -', '13 - . 11 - . 8 -', '10 8 6 8 10 13 15 -', '14 12 11 9 11 - - .'], ['x..x..x.', '..x...x.', 'x.x.x.x.', '1..11.1.'])
