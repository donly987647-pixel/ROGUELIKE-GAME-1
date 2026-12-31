class_name Track
extends RefCounted
# 매번 새로 만드는 순환 트랙. 중심선을 2m 간격 표본으로 저장한다.
const DS := 2.0
var pts := PackedVector2Array()
var ang := PackedFloat32Array()
var curv := PackedFloat32Array() # 양수 = 오른쪽으로 굽음
var hgt := PackedFloat32Array()
var n := 0
var length := 0.0

# size: 칸 수(길이), wild: 코너 급하기 0~1
func _init(size := 6, wild := .5) -> void:
	for i in 60:
		if build(size, wild): return
	push_error("트랙 생성 실패")

# 네모 칸을 이어 붙인 덩어리의 둘레를 길로 삼는다. 길끼리 겹치지 않고 직각·헤어핀이 자연스레 나온다.
func outline(size: int) -> Array:
	var cells := {Vector2i.ZERO: true}
	while cells.size() < size:
		var c: Vector2i = cells.keys().pick_random() + [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].pick_random()
		if cells.has(c): continue
		var ring := [] # 둘레 8칸에서 켜짐이 바뀌는 횟수가 2여야 구멍·대각 접촉이 없다
		for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(-1, 1), Vector2i(-1, 0)]: ring.append(cells.has(c + d))
		var flips := 0
		for i in 8: flips += int(ring[i] != ring[(i + 1) % 8])
		if flips == 2 and ring.count(true) < 4: cells[c] = true
	var next := {}
	for c in cells:
		if not cells.has(c + Vector2i.UP): next[c] = c + Vector2i(1, 0)
		if not cells.has(c + Vector2i.RIGHT): next[c + Vector2i(1, 0)] = c + Vector2i(1, 1)
		if not cells.has(c + Vector2i.DOWN): next[c + Vector2i(1, 1)] = c + Vector2i(0, 1)
		if not cells.has(c + Vector2i.LEFT): next[c + Vector2i(0, 1)] = c
	var p: Vector2i = next.keys()[0]
	var out := []
	for i in next.size():
		out.append(p)
		p = next[p]
	if randf() < .5: out.reverse()
	return out

func build(size: int, wild: float) -> bool:
	var v := []
	for p in outline(size): v.append(Vector2(p) * 58 + Vector2(randf_range(-6, 6), randf_range(-6, 6)))
	var raw := PackedVector2Array()
	var m := v.size()
	for i in m:
		var a: Vector2 = v[(i - 1 + m) % m]
		var b: Vector2 = v[i]
		var c: Vector2 = v[(i + 1) % m]
		var r := lerpf(25, randf_range(18, 25), wild)
		var p0 := b + (a - b).normalized() * r
		var p1 := b + (c - b).normalized() * r
		for j in 12: raw.append(p0.bezier_interpolate(p0.lerp(b, .55), p1.lerp(b, .55), p1, j / 11.0))
	# 같은 간격으로 다시 나눈다
	var total := 0.0
	for i in raw.size(): total += raw[i].distance_to(raw[(i + 1) % raw.size()])
	n = int(total / DS)
	var stepd := total / n
	pts = PackedVector2Array()
	var acc := 0.0
	for i in raw.size():
		var a := raw[i]
		var b := raw[(i + 1) % raw.size()]
		var d := a.distance_to(b)
		while pts.size() < n and pts.size() * stepd <= acc + d:
			pts.append(a.lerp(b, (pts.size() * stepd - acc) / d))
		acc += d
	n = pts.size()
	for s in 3:
		var q := pts.duplicate()
		for i in n: q[i] = (pts[(i - 1 + n) % n] + pts[i] * 2 + pts[(i + 1) % n]) / 4
		pts = q
	length = n * DS
	ang.resize(n); curv.resize(n); hgt.resize(n)
	for i in n: ang[i] = (pts[(i + 1) % n] - pts[(i - 1 + n) % n]).angle()
	for i in n:
		curv[i] = angle_difference(ang[(i - 2 + n) % n], ang[(i + 2) % n]) / (4 * DS)
		if absf(curv[i]) > 1 / 14.0: return false
	# 가장 곧은 곳을 출발선으로
	var best := 0
	var low := 1e9
	for i in n:
		var s := 0.0
		for j in range(-16, 14): s += absf(curv[(i + j + n) % n])
		if s < low:
			low = s
			best = i
	pts = turn(pts, best); ang = turn(ang, best); curv = turn(curv, best)
	var p1 := randf() * TAU
	var p2 := randf() * TAU
	for i in n:
		var u := i * TAU / n
		hgt[i] = 5.0 + sin(u * 2 + p1) * 3.0 + sin(u * 3 + p2) * 1.6
	return true

func turn(a, k: int):
	return a.slice(k) + a.slice(0, k)

func idx(s: float) -> int:
	return posmod(int(floorf(s / DS)), n)

func at(s: float, lat := 0.0) -> Vector2:
	var i := idx(s)
	var f := fposmod(s, DS) / DS
	var a := lerp_angle(ang[i], ang[(i + 1) % n], f)
	return pts[i].lerp(pts[(i + 1) % n], f) + Vector2(-sin(a), cos(a)) * lat

func angle(s: float) -> float:
	var i := idx(s)
	return lerp_angle(ang[i], ang[(i + 1) % n], fposmod(s, DS) / DS)

func height(s: float) -> float:
	var i := idx(s)
	return lerpf(hgt[i], hgt[(i + 1) % n], fposmod(s, DS) / DS)

func bend(s: float, ahead: float) -> float: # 앞쪽 구간의 평균 굽이
	var sum := 0.0
	var c := maxi(1, int(ahead / DS))
	for i in c: sum += curv[posmod(idx(s) + i, n)]
	return sum / c

func locate(p: Vector2, near: float) -> Vector2: # (거리 s, 옆 위치)
	var i0 := idx(near)
	var best := 1e9
	var bi := i0
	for k in range(-14, 15):
		var j := posmod(i0 + k, n)
		var d := pts[j].distance_squared_to(p)
		if d < best:
			best = d
			bi = j
	var a := ang[bi]
	var d2 := p - pts[bi]
	return Vector2(fposmod(bi * DS + d2.dot(Vector2.from_angle(a)), length), d2.dot(Vector2(-sin(a), cos(a))))
