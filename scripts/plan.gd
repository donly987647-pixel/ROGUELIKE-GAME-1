class_name Plan
extends RefCounted
# 방의 생김새. 바닥은 모서리가 둥근 네모 여러 장을 겹쳐 만들고(동그라미도 그 하나), 구덩이와 연못도 같은 모양으로 뚫는다.
# 한 장은 [가운데, 반너비, 모서리 둥글기]. 겹친 모양이라도 가장 가까운 한 장 안으로 밀어 넣으면 되므로 어디서도 끼지 않는다
const BIG := { # 싸우는 방. "in"/"out"은 들어오는 자리와 문의 x, "gap"은 문 둘 사이의 반
	"plate": {"l": [[0, 0, 18, 13, 13]]},
	"donut": {"l": [[0, 0, 17, 14, 14]], "pit": [[0, 0, 4.4, 3.4, 3.4]]},
	"heart": {"l": [[-8, -4.5, 9.8, 9.5, 9.5], [8, -4.5, 9.8, 9.5, 9.5], [0, 2, 13.5, 8, 7.5], [0, 7.5, 7.5, 6.5, 6]], "gap": 7.5},
	"cross": {"l": [[0, 0, 19, 6, 3], [0, 0, 8, 14, 3]]},
	"ell": {"l": [[-9, 0, 8.5, 14, 4], [2, 7.5, 19, 6.5, 4]], "in": 12, "out": -9, "gap": 4},
	"zig": {"l": [[6, -8, 13, 6, 4], [-6, 8, 13, 6, 4], [0, 0, 6.5, 13.5, 3]], "in": -12, "out": 12, "gap": 4},
	"twin": {"l": [[-10, 2.5, 9.5, 10, 9.5], [10, -2.5, 9.5, 10, 9.5], [0, 0, 10, 4.5, 1]], "in": -10, "out": 10, "gap": 4},
	"flower": {"l": [[0, 0, 12, 9.5, 9], [0, -7, 7.5, 7, 7], [-11, -2.5, 7.5, 7, 7], [11, -2.5, 7.5, 7, 7], [-7, 7, 7.5, 7, 7], [7, 7, 7.5, 7, 7]], "gap": 4},
	"tee": {"l": [[0, -7, 19, 6.5, 4], [0, 2, 8, 12, 4]]},
	"isles": {"l": [[-11, -7.4, 7.6, 6.6, 6.2], [11, -7.4, 7.6, 6.6, 6.2], [-11, 7.4, 7.6, 6.6, 6.2], [11, 7.4, 7.6, 6.6, 6.2], [0, -7.4, 8.4, 3.2, 0], [0, 7.4, 8.4, 3.2, 0], [-11, 0, 3.5, 8, 0], [11, 0, 3.5, 8, 0]], "in": -11, "out": 11, "gap": 4},
	"stairs": {"l": [[-10.5, 8, 8.5, 6, 3], [0, 0, 9.5, 6.5, 3], [10.5, -8, 8.5, 6, 3]], "in": -11, "out": 11, "gap": 4},
	"river": {"l": [[0, 0, 18, 13, 4]], "pit": [[-12.5, 0, 8.5, 1.3, 1.3], [12.5, 0, 8.5, 1.3, 1.3]]},
	"frame": {"l": [[0, -8, 18, 6, 4], [0, 8, 18, 6, 4], [0, 0, 9, 13, 2]], "gap": 8},
	"shoe": {"l": [[-12, -1, 7, 13, 6], [12, -1, 7, 13, 6], [0, 7, 18, 6.8, 6]], "gap": 12},
	"ponds": {"l": [[0, 0, 19, 12.5, 6]], "pit": [[-9, -2.5, 3.2, 2.6, 2.6], [9, 2, 3.2, 2.6, 2.6]]},
}
const SMALL := { # 쉬어 가는 방
	"plate": {"l": [[0, 0, 13, 9, 9]]}, "tile": {"l": [[0, 0, 12.5, 9, 3]]},
	"heart": {"l": [[-6, -2.6, 7, 7, 6.8], [6, -2.6, 7, 7, 6.8], [0, 1.5, 10, 6, 5.5], [0, 5, 6.5, 5, 4.6]], "gap": 5.5},
	"flower": {"l": [[0, 0, 9, 7, 6], [-7, -4, 6, 5.5, 5.5], [7, -4, 6, 5.5, 5.5], [-7, 4, 6, 5.5, 5.5], [7, 4, 6, 5.5, 5.5]]},
	"cross": {"l": [[0, 0, 13, 5, 2.5], [0, 0, 7.5, 9.5, 2.5]]},
}
const WIDE := 1.15 # 싸우는 방의 크기. 위 표의 숫자에 곱한다
const ROOMY := 1.1 # 쉬어 가는 방
const TRAP := ["plate", "ponds", "flower", "river"] # 사탕이 굴러오는 방은 가로막는 곳이 적어야 한다
const EXTRA := { # 보스 무대는 넓은 바탕(20 x 14)의 테두리만 저마다 다르다. 장치 넷의 자리는 늘 안쪽이다
	"cake": [[0, 0, 20, 14, 9]], "mole": [[0, 0, 17, 14, 6], [0, 0, 20, 9.5, 5]], "sundae": [[0, -2, 20, 12, 9], [0, 4, 15.5, 10, 9]],
	"gelato": [[0, 0, 20, 14, 14]], "dragon": [[0, 0, 20, 10.5, 3], [0, 0, 15.5, 14, 3]], "fondue": [[0, 0, 20, 14, 12]],
	"moon": [[0, 0, 20, 14, 14]], "whale": [[-8, 0, 12, 12.5, 11], [8, 0, 12, 12.5, 11], [0, 0, 13, 14, 9]], "night": [[0, 0, 20, 11, 5], [0, 0, 16.5, 14, 6]],
	"pancake": [[0, 0, 20, 14, 14]], "queenbee": [[-7, 0, 13, 14, 8], [7, 0, 13, 14, 8]], "toast": [[0, 0, 20, 13.5, 4]], "rex": [[0, 0, 20, 14, 8], [0, 0, 20, 9, 2]],
	"snowman": [[0, -4, 15, 10, 9.5], [0, 3, 20, 11, 10]], "penguin": [[0, 0, 20, 14, 3]], "yeti": [[0, 0, 20, 12, 6], [0, 0, 13, 14, 6]], "harp": [[-6, 2, 14, 12, 11], [6, -1, 14, 13, 11]],
	"golem": [[0, 0, 20, 14, 5]], "pepper": [[0, 0, 20, 14, 14]], "train": [[0, 0, 20, 12.5, 2]], "kraken": [[0, 0, 20, 14, 12], [0, 0, 20, 7, 3]],
	"eclair": [[0, -3, 20, 11, 10], [0, 4, 14.5, 10, 9]], "clown": [[0, 0, 20, 14, 14]], "genie": [[-8, 0, 12, 12, 11], [8, 0, 12, 12, 11], [0, 0, 15, 14, 8]], "ballet": [[0, 0, 20, 14, 14]]}
static var force := "" # 시험할 때 모양을 고정한다

var id := ""
var parts := []
var pits := []
var half := Vector2(20, 14)
var into := Vector2.ZERO
var out := 0.0
var gap := 5.0

static func pick(kind: String, room: int, key: int) -> String: # 한 막 안에서는 같은 모양이 되풀이되지 않는다
	if force: return force
	var l: Array = SMALL.keys() if kind in ["shop", "chest", "spring", "altar", "event"] else TRAP.duplicate() if kind == "trap" else BIG.keys()
	var r := RandomNumberGenerator.new()
	r.seed = key
	for i in range(l.size() - 1, 0, -1):
		var j := r.randi() % (i + 1)
		var t = l[i]
		l[i] = l[j]
		l[j] = t
	return l[room % l.size()]
static func box(h: Vector2) -> Plan: # 마을처럼 네모난 땅
	var p := Plan.new()
	p.parts = [[Vector2.ZERO, h, 0.0]]
	p.half = h
	return p
static func make(name: String, small: bool, flip: bool) -> Plan:
	var p := Plan.new()
	p.id = name
	var o: Dictionary = {"l": EXTRA[name]} if EXTRA.has(name) else SMALL[name] if small and SMALL.has(name) else BIG.get(name, {"l": [[0, 0, 19, 13, 0]]})
	var s := -1.0 if flip else 1.0
	var big := 1.0 if EXTRA.has(name) else ROOMY if small and SMALL.has(name) else WIDE
	for e in o.l: p.parts.append([Vector2(e[0] * s, e[1]) * big, Vector2(e[2], e[3]) * big, e[4] * big])
	for e in o.get("pit", []): p.pits.append([Vector2(e[0] * s, e[1]) * big, Vector2(e[2], e[3]) * big, e[4] * big])
	p.half = Vector2.ZERO
	for e in p.parts: p.half = p.half.max(e[0].abs() + e[1])
	p.out = o.get("out", 0.0) * s * big
	p.gap = o.get("gap", 5.0) * big
	var x: float = o.get("in", 0.0) * s * big
	var y := p.half.y
	while y > 0 and p.ground(Vector2(x, y)) < 2.4: y -= .25
	p.into = Vector2(x, y)
	return p

# ---------- 자리 재기 ----------
static func depth(o: Array, q: Vector2) -> float: # 안쪽이면 가장자리까지의 거리, 밖이면 음수
	var d: Vector2 = (q - o[0]).abs() - o[1] + Vector2(o[2], o[2])
	return o[2] - minf(maxf(d.x, d.y), 0) - d.max(Vector2.ZERO).length()
func ground(q: Vector2) -> float:
	var m := -1e9
	for o in parts: m = maxf(m, depth(o, q))
	return m
func deep(q: Vector2) -> float: # 연못까지 쳐서
	var m := ground(q)
	for o in pits: m = minf(m, -depth(o, q))
	return m
func hold(q: Vector2, r: float) -> Vector2: # 바닥 안으로
	var best := q
	var far := 1e18
	for o in parts:
		var k := maxf(o[2] - r, 0)
		var e: Vector2 = (o[1] - Vector2(r, r) - Vector2(k, k)).max(Vector2.ZERO)
		var d: Vector2 = q - o[0]
		var c := d.clamp(-e, e)
		var p: Vector2 = o[0] + c + (d - c).limit_length(k)
		var f := p.distance_squared_to(q)
		if f < 1e-8: return q
		if f < far:
			far = f
			best = p
	return best
func shove(q: Vector2, r: float) -> Vector2: # 연못 밖으로
	for o in pits:
		if depth(o, q) <= -r: continue
		var d: Vector2 = q - o[0]
		var s := Vector2(-1 if d.x < 0 else 1, -1 if d.y < 0 else 1)
		var e: Vector2 = o[1] - Vector2(o[2], o[2])
		var b := d.abs() - e
		if b.x > 0 and b.y > 0: q = o[0] + s * (e + b.normalized() * (o[2] + r))
		elif b.x > b.y: q.x = o[0].x + s.x * (o[1].x + r)
		else: q.y = o[0].y + s.y * (o[1].y + r)
	return q
func wet(q: Vector2, r: float) -> bool: return pits.any(func(o): return depth(o, q) > -r)
func top(x: float) -> Vector2: # 이 x에서 가장 위쪽 바닥. 문이 서는 자리
	var y := -half.y
	while y < half.y and ground(Vector2(x, y)) < .3: y += .1
	return Vector2(x, y)

# ---------- 길 ----------
var wide := 0
var tall := 0
var free := PackedByteArray()  # 지나갈 수 있는 칸 (한 칸이 1)
var steps := PackedInt32Array() # 주인공까지 남은 칸 수
var aim_at := -1
func chart(rocks: Array) -> void:
	wide = int(half.x) * 2 + 3
	tall = int(half.y) * 2 + 3
	free.resize(wide * tall)
	for y in tall: for x in wide:
		var q := Vector2(x - wide / 2, y - tall / 2)
		free[y * wide + x] = int(deep(q) >= .7 and not rocks.any(func(o): return o[0].distance_to(q) < o[1] + .7))
	aim_at = -1
func cell(q: Vector2) -> int: return clampi(roundi(q.y) + tall / 2, 0, tall - 1) * wide + clampi(roundi(q.x) + wide / 2, 0, wide - 1)
func spread(c: int) -> void: # 한 칸에서 온 방으로 퍼지는 거리
	if c == aim_at: return
	aim_at = c
	steps.resize(wide * tall)
	steps.fill(9999)
	steps[c] = 0
	var l := PackedInt32Array([c])
	var i := 0
	while i < l.size():
		var e := l[i]
		i += 1
		for d in [1, -1, wide, -wide]:
			var n: int = e + d
			if n < 0 or n >= steps.size() or not free[n] or steps[n] < 9999: continue
			steps[n] = steps[e] + 1
			l.append(n)
func clear(p: Vector2, q: Vector2) -> bool: # 곧장 갈 수 있나
	var n := ceili(p.distance_to(q) / .7)
	for i in range(1, n): if not free[cell(p.lerp(q, float(i) / n))]: return false
	return true
func way(p: Vector2, to: Vector2) -> Vector2: # to로 가려면 어느 쪽으로 걸어야 하나
	if free.is_empty() or clear(p, to): return (to - p).normalized()
	spread(cell(to))
	var c := cell(p)
	var best := c
	for d in [1, -1, wide, -wide, wide + 1, wide - 1, -wide + 1, -wide - 1]:
		var n: int = c + d
		if n < 0 or n >= steps.size() or steps[n] >= steps[best]: continue
		if absi(d) > 1 and absi(d) != wide and free[c]: # 모서리를 가로지르지 않는다
			var side: int = d - signi(d) * wide
			if not free[c + side] or not free[c + d - side]: continue
		best = n
	if best == c: return (to - p).normalized()
	return (Vector2(best % wide - wide / 2, best / wide - tall / 2) - p).normalized()
func trail(from: Vector2, to: Vector2) -> PackedVector2Array: # 징검다리를 놓을 부드러운 길
	var l := PackedVector2Array([from])
	var p := from
	for i in 160:
		if p.distance_to(to) < .8: break
		p += way(p, to) * .5
		l.append(p)
	for k in 6: for i in range(1, l.size() - 1): l[i] = (l[i - 1] + l[i] * 2 + l[i + 1]) / 4
	return l
