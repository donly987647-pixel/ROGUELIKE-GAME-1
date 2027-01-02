class_name Fx
extends RefCounted
# 파편, 번쩍임, 피해 숫자, 화면 흔들림. 자리는 땅 칸, 그리기는 도트
const N := 460
var bits := []     # [자리, 속도, 높이, 높이 속도, 색, 남은, 전체, 도트 크기, 중력]
var glints := []   # 모양 있는 번쩍임 {k, p, t, all, c, ...}
var texts := []    # [자리, 높이, 글, 색, 크기, 지난 시간, 누구, 합]
var marks := []    # 바닥 얼룩 [자리, 색, 크기, 그림]
var fresh := true  # 얼룩이 바뀌었다
var shake := 0.0
var can_shake := true
var can_num := true # 피해 숫자
var few := false   # 낮은 화질
var edge := 2      # 칼 궤적의 생김새: 2 보통, 3 묵직하게(대검), 4 가늘게(쌍단검)

var slim := false # 좁은 세로 화면: 용사 위에 뜨는 것을 줄인다
func wipe() -> void:
	bits.clear()
	glints.clear()
	texts.clear()
	marks.clear()
	fresh = true
	shake = 0
func jolt(x: float) -> void: if can_shake: shake = minf(1.2, maxf(shake, x) + x * .2)

func burst(p: Vector2, c: Color, n := 6, v := 6.0, h := .8, z := 2, life := .5, g := 1.0) -> void:
	if few: n = ceili(n * .5)
	for i in n:
		var t := life * randf_range(.6, 1.3)
		bits.append([p + Vector2.from_angle(randf() * TAU) * .15, Vector2.from_angle(randf() * TAU) * randf_range(.2, 1) * v * .55, h, randf_range(.2, 1) * v * .8, c.lightened(randf() * .3) if randf() < .5 else c, t, t, z + randi() % 2, 22.0 * g])
	if bits.size() > N: bits = bits.slice(bits.size() - N)
func candy(p: Vector2, n := 20, v := 9.0) -> void: # 알록달록 사탕 조각
	for c in [Color("ff5a7a"), Color("ffd24a"), Color("5ac8fa"), Color("8be06a"), Color("c080ff")]: burst(p, c, ceili(n / 5.0), v, .8, 2, .8)
func add(o: Dictionary) -> void:
	o.all = o.t
	if not o.has("s"): o.s = randi() % 8
	glints.append(o)
func ring(p: Vector2, r: float, c: Color, life := .35) -> void: add({"k": "ring", "p": p, "r": r, "c": c, "t": life})
func disc(p: Vector2, r: float, c: Color, life := .3) -> void: add({"k": "disc", "p": p, "r": r, "c": c, "t": life})
func slash(p: Vector2, a: float, r: float, c: Color, life := .18, flip := false) -> void: add({"k": "slash", "p": p, "a": a, "r": r, "c": c, "t": life, "f": flip, "e": edge})
func lane(p: Vector2, d: Vector2, l: float, w: float, c: Color, life := .25) -> void: add({"k": "lane", "p": p, "d": d, "l": l, "w": w, "c": c, "t": life})
func bolt(p: Vector2, c := Color("ffe850"), r := 2.4) -> void:
	add({"k": "bolt", "p": p, "c": c, "t": .28, "s": randi() % 99})
	ring(p, r, c, .3)
	burst(p, c, 10, 8)
func link(a: Vector2, b: Vector2, c: Color) -> void: add({"k": "link", "p": a, "b": b, "c": c, "t": .22, "s": randi() % 99})
func star(p: Vector2, c: Color, z := 1.0, h := .9) -> void: add({"k": "star", "p": p, "h": h, "c": c, "z": z, "t": .13, "a": randf() * TAU})
func puff(p: Vector2, c := Color.WHITE, n := 5, wide := .6) -> void:
	for i in n:
		var o := Vector2.from_angle(TAU * i / n + randf()) * wide
		add({"k": "puff", "p": p + o * .4, "v": o * 3.0, "c": c, "t": randf_range(.25, .45)})
func text(p: Vector2, t: String, c: Color, z := 42, h := 1.6) -> void:
	texts.append([p + Vector2(randf_range(-.3, .3), 0), h, t, c, 24 if z >= 58 else 12, 0.0, 0, 0.0])
	if texts.size() > 40: texts.pop_front()
func num(id: int, p: Vector2, x: float, crit: bool, c: Color, h: float) -> void: # 잇달아 맞은 피해는 숫자 하나에 더한다
	if not can_num: return
	for t in texts:
		if t[6] != id or t[5] > .32: continue
		t[7] += x
		t[2] = big(t[7]) + ("!" if crit or t[2].ends_with("!") else "")
		if crit: t[3] = c
		t[0] = p
		t[5] = 0.0
		return
	texts.append([p + Vector2(randf_range(-.25, .25), 0), h, big(x) + ("!" if crit else ""), c, 12, 0.0, id, x])
	if texts.size() > 26: texts.pop_front()
func coin(p: Vector2, n: int) -> void: # 잇달아 주운 골드는 숫자 하나에 더한다
	for t in texts: if t[6] == -7 and t[5] < .5:
		t[7] += n
		t[2] = "+%sG" % Ui.num(roundi(t[7]))
		t[0] = p
		t[5] = 0.0
		return
	texts.append([p, 2.9, "+%sG" % Ui.num(n), Color("ffd84a"), 12, 0.0, -7, float(n)])
func pop(p: Vector2, r: float, c: Color, life := .3, h := .5) -> void: add({"k": "pop", "p": p, "r": r, "c": c, "t": life, "h": h}) # 몸 높이에서 터지는 것
func hit(p: Vector2, a: float, c: Color, z := 1.0, h := .8) -> void: add({"k": "hit", "p": p, "h": h, "c": c, "z": z, "t": .16, "a": a})
func splat(p: Vector2, c: Color, z := 1.0) -> void:
	marks.append([p, c, z, "splat%d" % (randi() % 2)])
	if marks.size() > 45: marks.pop_front()
	fresh = true

func tick(dt: float) -> void:
	shake = maxf(0, shake - dt * 2.6)
	var keep := []
	for b in bits:
		b[5] -= dt
		if b[5] <= 0: continue
		b[3] -= b[8] * dt
		b[2] += b[3] * dt
		if b[2] < 0:
			b[2] = 0.0
			b[3] *= -.4
			b[1] *= .5
		b[0] += b[1] * dt
		keep.append(b)
	bits = keep
	for g in glints:
		g.t -= dt
		if g.has("v"): g.p += g.v * dt
	glints = glints.filter(func(g): return g.t > 0)
	for t in texts: t[5] += dt
	texts = texts.filter(func(t): return t[5] < .75)

func draw_marks(c: CanvasItem) -> void:
	for m in marks: Art.put(c, m[3], m[0] * Art.U, Vector2.ONE * m[2], 0, m[1])
func zig(c: CanvasItem, a: Vector2, b: Vector2, k: Color, s: int, w := 2.0) -> void: # 지그재그 번개
	var v := PackedVector2Array([a])
	for i in range(1, 6): v.append((a.lerp(b, i / 6.0) + (b - a).normalized().orthogonal() * (((s * (i + 3) * 7) % 13) - 6)).round())
	v.append(b)
	c.draw_polyline(v, Color(k, k.a), w + 2)
	c.draw_polyline(v, Color(1, 1, 1, k.a), w)
# ---------- 셰이더로 그리는 것 (shaders/blast.gdshader) ----------
enum {RING, DISC, SLASH, HEAVY, THIN, LANE, HIT, PUFF, GOO, POOL, ELITE, BUBBLE, TAIL, PILLAR, GOO_IN}
static func quad(c: CanvasItem, o: Vector2, x: Vector2, y: Vector2, kind: int, t: float, s: int, col: Color) -> void: # o 가운데, x와 y는 반지름이 되는 두 축
	var u := Vector2(int(clampf(t, 0, 1) * 63) * 2 + .004, (kind + 16 * (s % 8)) * 2 + .004)
	c.draw_polygon(PackedVector2Array([o - x - y, o + x - y, o + x + y, o - x + y]), PackedColorArray([col]), PackedVector2Array([u, u + Vector2(.992, 0), u + Vector2(.992, .992), u + Vector2(0, .992)]))
static func round_(c: CanvasItem, o: Vector2, r: float, kind: int, t: float, s: int, col: Color, flat := 1.0) -> void: quad(c, o.round(), Vector2(r, 0), Vector2(0, r * flat), kind, t, s, col)
func draw_low(c: CanvasItem) -> void: # 땅에 퍼지는 것은 몸보다 아래에
	for g in glints:
		if g.k != "ring" and g.k != "disc": continue
		round_(c, g.p * Art.U, g.r * Art.U, RING if g.k == "ring" else DISC, 1.0 - g.t / g.all, g.s, Color(g.c, minf(1, g.c.a * 1.1)))
func draw_top(c: CanvasItem) -> void:
	for g in glints:
		var u: float = 1.0 - g.t / g.all
		var p: Vector2 = g.p * Art.U
		match g.k:
			"slash":
				var x: Vector2 = Vector2.from_angle(g.a) * g.r * Art.U
				quad(c, (p - Vector2(0, 8)).round(), x, x.orthogonal() * (1 if g.f else -1), g.e, u, g.s, Color(g.c, minf(1, g.c.a)))
			"lane":
				var x: Vector2 = g.d * g.l * Art.U * .5
				quad(c, p + x, x, g.d.orthogonal() * g.w * Art.U * .62, LANE, u, g.s, g.c)
			"hit":
				var x: Vector2 = Vector2.from_angle(g.a) * 18 * g.z
				quad(c, (p - Vector2(0, g.h * Art.U)).round(), x, x.orthogonal(), HIT, u, g.s, g.c)
			"puff": round_(c, p - Vector2(0, 6 + u * 8), 11 * g.get("z", 1.0), PUFF, u, g.s, g.c)
			"pop": round_(c, p - Vector2(0, g.h * Art.U), g.r * Art.U, DISC, u, g.s, g.c)
			"pillar": quad(c, p - Vector2(0, 72), Vector2(26, 0), Vector2(0, 76), PILLAR, u, g.s, g.c)
func draw_light(c: CanvasItem) -> void: # 터지는 것은 둘레를 물들인다
	if few: return
	var n := 0
	for g in glints:
		if g.k not in ["disc", "pop", "bolt", "pillar"] or n > 7: continue
		n += 1
		var u: float = 1.0 - g.t / g.all
		Art.put(c, "pool", g.p * Art.U - Vector2(0, 6), Vector2(1.1, .9) * (2.0 + g.get("r", 3.0) * .85), 0, Color(g.c, .3 * g.c.a * (1 - u) * (1 - u)))
func draw(c: CanvasItem) -> void:
	for g in glints:
		var u: float = 1.0 - g.t / g.all
		var p: Vector2 = g.p * Art.U
		var k := Color(g.c, g.c.a * minf(1, (1 - u) * 2))
		match g.k:
			"pillar": # 빛기둥을 따라 떠오르는 별
				for i in 8:
					var q := p + Vector2(sin(i * 2.4) * 24, 4 - fmod(u * 1.3 + i * .13, 1.0) * 96).round()
					c.draw_rect(Rect2(q - Vector2(1, 3), Vector2(2, 6)), Color(1, 1, .8, 1 - u))
					c.draw_rect(Rect2(q - Vector2(3, 1), Vector2(6, 2)), Color(1, 1, .8, 1 - u))
			"fall": # 하늘에서 떨어지는 것
				Art.put(c, "shade", p, Vector2.ONE * (1 + u * 3) * (1.6 if g.n == "bigcake" else .5), 0, Color(.2, .05, .2, .3 * u))
				Art.put(c, g.n, p + Vector2(110, -330) * (1 - u) * (1 - u) * (Vector2(0, 1) if g.n == "bigcake" else Vector2.ONE), Vector2.ONE, 0 if g.n == "bigcake" else u * 9, Color.WHITE)
			"bolt": zig(c, p - Vector2(0, 150), p, k, g.s)
			"link": zig(c, p - Vector2(0, 10), g.b * Art.U - Vector2(0, 10), k, g.s, 1.0)
			"star": Art.put(c, "spark", p - Vector2(0, g.h * Art.U), Vector2.ONE * g.z * (1.6 + u * 2), g.a, g.c)
	for b in bits:
		var q: Vector2 = (b[0] * Art.U - Vector2(0, b[2] * Art.U)).round()
		var z: int = b[7] if b[5] > b[6] * .35 else 1
		if not few and b[1].length_squared() + b[3] * b[3] > 12: # 빠른 조각은 꼬리를 끈다
			var w: Vector2 = (q - (b[1] * Art.U - Vector2(0, b[3] * Art.U)) * .022).round()
			c.draw_line(w + Vector2.ONE * z * .5, q + Vector2.ONE * z * .5, Color(b[4], .45), maxf(1, z - 1))
		c.draw_rect(Rect2(q, Vector2.ONE * z), b[4])
		if z > 2: # 오른쪽 아래의 그늘
			c.draw_rect(Rect2(q + Vector2(0, z - 1), Vector2(z, 1)), Color(b[4].darkened(.35), b[4].a))
			c.draw_rect(Rect2(q, Vector2.ONE), Color(1, 1, 1, b[4].a))
func draw_text(c: CanvasItem, me := Vector2.INF, roof := -INF) -> void: # roof: 이보다 위는 체력 막대에 가린다. me: 글자가 가리지 않을 주인공의 자리
	for t in texts:
		var u: float = t[5] / .75
		var z: int = t[4]
		var p: Vector2 = (t[0] * Art.U - Vector2(100, t[1] * Art.U + 14 * (1 - pow(1 - minf(1, u * 1.6), 2)) - (4 if u < .08 else 0))).round()
		var a := clampf((1 - u) * 3, 0, 1)
		var o := p + Vector2(100, 0) - me * Art.U
		if absf(o.x) < 26 and o.y > -40 and o.y < 16:
			if t[6]: p.x += (26 - absf(o.x)) * (1 if o.x >= 0 else -1) # 숫자는 옆으로
			else: p.y -= o.y + 40 # 말은 머리 위로
			a *= .6 # 용사 곁에서는 비쳐 보인다
		if not t[6]: p.y = maxf(p.y, roof)
		var hot: bool = t[6] > 0 and t[2].ends_with("!") # 치명타
		var f: Font = Ui.F11 if z == 12 and not t[6] else Ui.B11 # 숫자는 굵게
		var k := 1.0 + (1.1 if hot else .5) * maxf(0, 1 - t[5] / (.14 if hot else .1)) # 톡 튀어나온다
		if hot and not few: # 뒤에서 별이 터진다
			var e := minf(1, t[5] / .3)
			Art.put(c, "spark", p + Vector2(100, -4), Vector2.ONE * (2.4 + 2.2 * e), .4 + e, Color(1, .72, .2, .75 * (1 - e)))
		c.draw_set_transform(p + Vector2(100, 0), 0, Vector2(k, k))
		p = Vector2(-100, 0)
		c.draw_string_outline(f, p, t[2], HORIZONTAL_ALIGNMENT_CENTER, 200, z, 6 if hot else 5 if t[6] else 4, Color(.45, .1, .08, a) if hot else Color(.14, .07, .16, a))
		c.draw_string(f, p, t[2], HORIZONTAL_ALIGNMENT_CENTER, 200, z, Color(t[3], a))
	c.draw_set_transform(Vector2.ZERO)

static func big(x: float) -> String:
	if x >= 1e8: return "%.1f억" % (x / 1e8)
	if x >= 1e4: return "%.1f만" % (x / 1e4)
	return str(maxi(1, roundi(x)))
