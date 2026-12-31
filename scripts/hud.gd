class_name Hud
extends Control
# 경기 계기판과 터치 단추
const D := preload("res://scripts/data.gd")
const INK := Color("17223d")
const RED := Color("ff4b3e")
const YEL := Color("ffc928")
var race: Race
var run := {}
var font: Font = load("res://fonts/Jua.ttf")
var icons := {}
var held := {}       # 눌린 단추
var notes := []      # {s, c, t}
var touch := true
var map := PackedVector2Array()

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	for k in ["rocket", "peel", "shield", "magnet", "storm", "boost", "coin", "wrench"]: icons[k] = load("res://art/%s.svg" % k)

func setup(r: Race) -> void:
	race = r
	notes = []
	map = PackedVector2Array()
	var b := Rect2(r.track.pts[0], Vector2.ZERO)
	for p in r.track.pts: b = b.expand(p)
	var k := 150.0 / maxf(b.size.x, b.size.y)
	for i in range(0, r.track.n, 4): map.append((r.track.pts[i] - b.get_center()) * k)
	map.append(map[0])
	set_meta("c", b.get_center())
	set_meta("k", k)

func note(s: String, c := Color.WHITE) -> void:
	notes = notes.filter(func(n): return n.s != s) # 같은 말은 쌓지 않는다
	if notes.size() > 1: notes.pop_front()
	notes.append({"s": s, "c": c, "t": 1.3})

# 단추 배치: 왼손은 방향, 오른손은 드리프트·부스터·아이템
func pads() -> Dictionary:
	var tall := size.y > size.x
	var k := 1.0 if tall else 1.1
	var y := size.y - (200 if tall else 120)
	var x := size.x
	return {
		"left": [Vector2(92 * k, y), 80.0 * k], "right": [Vector2(262 * k, y), 80.0 * k],
		"drift": [Vector2(x - 104 * k, y - 4), 92.0 * k],
		"boost": [Vector2(x - (128 if tall else 290) * k, y - (206 if tall else -6)), 74.0 * k],
		"item": [Vector2(x - (296 if tall else 128) * k, y - (196 if tall else 196)), 68.0 * k],
		"pause": [Vector2(x - 52, 52), 38.0],
	}

func pad_at(p: Vector2) -> String:
	var best := ""
	var d := 1.0
	var a := pads()
	for k in a:
		var q: float = p.distance_to(a[k][0]) / (a[k][1] * 1.35)
		if q < d:
			d = q
			best = k
	if best == "" and p.y > size.y * .55 and p.x < size.x * .5: # 왼쪽 아래 넓은 곳은 모두 방향
		best = "left" if p.x < (a.left[0].x + a.right[0].x) / 2 else "right"
	return best

func txt(p: Vector2, s: String, z: int, c := Color.WHITE, center := false) -> void:
	if center: p.x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x / 2
	draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, maxi(8, int(z / 5.0)), INK)
	draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, c)

# 기울어진 막대
func slab(x: float, y: float, w: float, h: float, c: Color) -> void:
	var d := h * .28
	draw_colored_polygon(PackedVector2Array([Vector2(x + d, y), Vector2(x + w + d, y), Vector2(x + w - d, y + h), Vector2(x - d, y + h)]), c)

func arrow(c: Vector2, r: float, dir: int, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(dir * r * .5, 0), c + Vector2(-dir * r * .32, -r * .5), c + Vector2(-dir * r * .32, r * .5)]), col)

func _process(dt: float) -> void:
	for n in notes: n.t -= dt
	notes = notes.filter(func(n): return n.t > 0)
	if visible: queue_redraw()

func _draw() -> void:
	if race == null or run.is_empty(): return
	var k := race.me
	var tall := size.y > size.x
	var W := size.x
	# 순위
	txt(Vector2(20, 100), str(k.rank), 104, YEL if k.rank <= race.conf.need else Color.WHITE)
	txt(Vector2(30 + font.get_string_size(str(k.rank), HORIZONTAL_ALIGNMENT_LEFT, -1, 104).x, 100), "/%d등" % race.karts.size(), 36)
	txt(Vector2(22, 148), "%d등 안에 들어오면 통과" % race.conf.need if race.conf.need > 1 else "%s을 이겨라" % race.karts[0].name, 32, Color("d9ecff"))
	txt(Vector2(22, 200), "%d/%d바퀴" % [race.lap_of(k), race.laps], 42)
	draw_texture_rect(icons.coin, Rect2(196, 164, 42, 42), false)
	txt(Vector2(246, 200), str(k.coins), 42, YEL)
	# 미니맵
	var mc := Vector2(W - 100, 190)
	if not map.is_empty():
		var ps := PackedVector2Array()
		for p in map: ps.append(p + mc)
		draw_polyline(ps, INK, 15)
		draw_polyline(ps, Color.WHITE, 7)
		for i in range(race.karts.size() - 1, -1, -1):
			var o := race.karts[i]
			if o != k: draw_circle(mc + (o.pos - get_meta("c")) * get_meta("k"), 7, o.body)
		var q: Vector2 = mc + (k.pos - get_meta("c")) * get_meta("k")
		draw_circle(q, 12, INK)
		draw_circle(q, 9, YEL)
	# 드리프트 게이지: 카트를 가리지 않게 맨 아래. 세로 화면에서는 폭 전체를 쓴다
	var a := pads()
	var gw := W - 72 if tall else 380.0
	var gx := W / 2 - gw / 2
	var gy := size.y - (76 if tall else 60)
	var fill := Color("36c5ff") if k.drift == 0 else [YEL, Color("4fd0ff"), Color("ff8a2a")][race.level(k)] as Color
	slab(gx - 6, gy - 6, gw + 12, 42, INK)
	var cells := 20 if tall else 12
	for i in cells:
		var f := clampf(k.gauge * cells - i, 0, 1)
		var cw := gw / cells
		slab(gx + i * cw + 2, gy, cw - 4, 30, Color(1, 1, 1, .13))
		if f > 0: slab(gx + i * cw + 2, gy, (cw - 4) * f, 30, fill)
	var sp := Vector2(W * .605, gy - 46) if tall else Vector2(W / 2, gy - 18)
	txt(sp, str(int(k.v * 5.2)), 60, Color("8fe8ff") if k.boost > 0 or k.snap > 0 else Color.WHITE, true)
	# 단추
	for id in a:
		var c: Vector2 = a[id][0]
		var r: float = a[id][1]
		var on := held.values().has(id)
		if id == "item" and k.item == "" and not race.conf.get("items", false): continue
		if not touch and id in ["left", "right", "drift"]: continue
		var col := INK
		if id == "drift": col = RED
		elif id == "boost" and k.stock > 0: col = Color("1787d8")
		elif id == "item" and k.item != "": col = Color("7b4fd6")
		if on: r *= .93
		draw_circle(c, r, Color(col.darkened(.35) if on else col, .8 if id != "pause" else .6))
		draw_arc(c, r, 0, TAU, 48, Color(1, 1, 1, .9), 5)
		match id:
			"left": arrow(c, r, -1, Color.WHITE)
			"right": arrow(c, r, 1, Color.WHITE)
			"drift": txt(c + Vector2(0, 13), "드리프트", 36, Color.WHITE, true)
			"boost":
				draw_texture_rect(icons.boost, Rect2(c - Vector2(r, r) * .62, Vector2(r, r) * 1.24), false, Color(1, 1, 1, 1.0 if k.stock > 0 else .3))
				for i in int(race.st.rack): # 보관 칸
					var q := c + Vector2.from_angle(-PI / 2 + (i - (race.st.rack - 1) / 2.0) * .5) * (r + 2)
					draw_circle(q, 15, INK)
					draw_circle(q, 11, YEL if i < k.stock else Color("56617a"))
			"item": if k.item != "": draw_texture_rect(icons[k.item], Rect2(c - Vector2(r, r) * .7, Vector2(r, r) * 1.4), false)
			"pause": for s in [-1, 1]: draw_rect(Rect2(c + Vector2(s * 9 - 5, -14), Vector2(10, 28)), Color.WHITE)
	if not touch: txt(Vector2(W / 2, size.y - 14), "방향키 조향  /  Shift 드리프트  /  Ctrl 또는 X 부스터  /  Z 아이템", 22, Color("d9ecff"), true)
	# 알림
	var cy := size.y * (.27 if tall else .26)
	if k.done == 0: for i in notes.size(): txt(Vector2(W / 2, cy + i * 62), notes[i].s, 50, Color(notes[i].c, minf(1, notes[i].t * 3)), true)
	if race.count > 0 and race.count < 3: txt(Vector2(W / 2, size.y * .42), str(ceili(race.count)), 190, YEL, true)
	if race.count > 0: txt(Vector2(W / 2, size.y * .42 + 70), "%s  /  %s" % [D.WORLDS[clampi(int(race.stage / 3.0), 0, 2)].name, race.conf.name], 38, Color.WHITE, true)
	if race.count <= 0 and race.time < .8: txt(Vector2(W / 2, size.y * .42), "출발!", 130, YEL, true)
	if k.done > 0: txt(Vector2(W / 2, size.y * .42), "%d등!" % k.done, 170, YEL, true)
	if k.boost > 0: # 속도선
		for i in 18:
			var an := i * TAU / 18 + sin(race.time * 31 + i * 9) * .2
			var d := Vector2.from_angle(an)
			var o := size / 2 + d * size.length() * .36
			draw_line(o, o + d * size.length() * .2, Color(1, 1, 1, .22), 5)
