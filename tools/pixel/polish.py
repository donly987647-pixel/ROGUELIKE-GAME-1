"""마지막 손질: 왼쪽 위에서 드는 빛과 오른쪽 아래의 서늘한 그늘, 빛을 받는 쪽은 제 빛깔로 물든 테두리"""
from lib import np, rgb, mix, INK, binary_dilation, uniform_filter
CROSS = np.array([[0, 1, 0], [1, 1, 1], [0, 1, 0]], bool)
SUN, SHADE = rgb('fff2c8'), rgb('3a1c6c')
def at(a, dx, dy, v=0):  # (dx, dy)만큼 떨어진 이웃
    b = np.pad(a, [(2, 2), (2, 2)] + [(0, 0)] * (a.ndim - 2), constant_values=v); h, w = a.shape[:2]; return b[2 + dy:2 + dy + h, 2 + dx:2 + dx + w]
def light(s, k=1.0):  # 납작한 칠에 가장자리 빛과 그늘을 넣는다. 눈과 입은 건드리지 않는다
    c = s.a[..., :3].astype(float); on = s.a[..., 3] > 0; lum = c @ np.array([.3, .59, .11]); dim = lum < 62; ok = on & ~dim
    up, dn, lt, rt = (at(on, *d, False) for d in ((0, -1), (0, 1), (-1, 0), (1, 0)))
    for m, col, v in ((ok & ~up, SUN, .42), (ok & up & ~lt, SUN, .2), (ok & up & ~rt & lt, SHADE, .26), (ok & ~dn & up, SHADE, .24), (ok & dn & ~at(on, 0, 2, False) & up & rt, SHADE, .1)):
        s.a[m, :3] = c[m] * (1 - v * k) + col * v * k
    return s
def rim(s, soft=.66):  # 한 칸 테두리: 빛을 받는 위와 왼쪽은 몸의 빛깔이 스며 부드럽고, 아래와 오른쪽은 먹이라 또렷하다
    on = s.a[..., 3] > 0; c = s.a[..., :3].astype(float); e = binary_dilation(on, CROSS) & ~on; out = np.tile(rgb(INK), (*on.shape, 1)).astype(float)
    for d in ((1, 0), (0, 1)):  # 이 칸의 오른쪽이나 아래에 몸이 있다
        m = e & at(on, *d, False); q = at(c, *d); out[m] = q[m] * (1 - soft) * .8 + rgb('1c1030') * soft
    m = e & (at(on, 0, -1, False) | at(on, -1, 0, False)); out[m] = rgb(INK)
    s.a[e, :3] = out[e]; s.a[e, 3] = 255; return s
def calm(q, n=2, top=5):  # 외딴 칸을 둘레에 맞춰 덩어리를 깨끗이 한다
    ys, xs = np.nonzero(q >= 0); box = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1)); b = q[box]
    for _ in range(n):
        v = np.stack([uniform_filter((b == k).astype(np.float32), 3, mode='constant') * 9 + (b == k) * 1.5 for k in range(top)]); b = np.where(b >= 0, v.argmax(0), -1)
    q[box] = b; return q
