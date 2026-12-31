class_name Hud
extends Control
# 전투 중 계기판과 터치 조작
signal pause
signal bag
var a: Arena
var v: Vault
var touch := false
var stick := -1          # 이동 손가락
var stick0 := Vector2.ZERO
var stick1 := Vector2.ZERO
var held := {}           # 손가락 → 단추
var lag := 1.0           # 뒤따라 줄어드는 생명력
var blag := 1.0
var toasts := []
var banner := []         # [큰 글, 작은 글, 남은 시간]
var big: Font = load("res://fonts/BlackHanSans-Regular.ttf")
var gold_pop := 0.0
var gold_was := 0
const INK := Color("120d14")
const BONE := Color("f0e4cc")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func toast(it: Dictionary, up: bool) -> void:
	toasts.push_front([it.n + ("  ▲ 더 강함" if up else ""), D.RCOL[it.r], 4.0, Icon.of(it)])
	if toasts.size() > 5: toasts.pop_back()
func say(t: String, s: String) -> void: banner = [t, s, 2.6]

func buttons() -> Dictionary: # 이름 → [가운데, 반지름]
	var s := size
	if touch: return {"atk": [s + Vector2(-125, -125), 68.0], "dash": [s + Vector2(-262, -78), 48.0], "s1": [s + Vector2(-258, -190), 44.0], "s2": [s + Vector2(-178, -272), 44.0], "ult": [s + Vector2(-66, -282), 46.0]}
	var c := Vector2(s.x / 2, s.y - 56)
	return {"dash": [c + Vector2(-126, 0), 36.0], "s1": [c + Vector2(-42, 0), 36.0], "s2": [c + Vector2(42, 0), 36.0], "ult": [c + Vector2(126, 0), 36.0]}
func corner() -> Dictionary: return {"pause": Rect2(size.x - 68, 14, 54, 54), "bag": Rect2(size.x - 130, 14, 54, 54)}

func _input(e: InputEvent) -> void:
	if not visible or a.paused: return
	var t := get_global_transform_with_canvas().affine_inverse()
	if e is InputEventScreenTouch:
		touch = true
		a.pad.mouse = false
		var p := t * (e.position as Vector2)
		if e.pressed:
			for k in corner():
				if corner()[k].grow(8).has_point(p):
					get_viewport().set_input_as_handled()
					emit_signal(k)
					return
			for k in buttons():
				var b: Array = buttons()[k]
				if p.distance_to(b[0]) < b[1] + 16:
					held[e.index] = k
					press(k)
					return
			if p.x < size.x * .5 and stick < 0:
				stick = e.index
				stick0 = p
				stick1 = p
		else:
			held.erase(e.index)
			if e.index == stick: stick = -1
	elif e is InputEventScreenDrag and e.index == stick:
		stick1 = t * (e.position as Vector2)
		if stick0.distance_to(stick1) > 80: stick0 = stick1 + (stick0 - stick1).normalized() * 80
	elif e is InputEventMouseButton and e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION:
		touch = false
		for k in corner():
			if corner()[k].has_point(t * (e.position as Vector2)):
				get_viewport().set_input_as_handled()
				emit_signal(k)
				return

# 처음 하는 사람에게 하나씩 알려 준다. 해 보면 다음으로 넘어간다
var tip := 0
var tip_t := 0.0
func guide(dt: float) -> void:
	if v.save.seen or not a.hero or a.paused: return
	var h := a.hero
	var did := false
	match tip:
		0: did = a.pad.move.length() > .3
		1: did = h.act.get("id", "") == "atk"
		2: did = h.dash > 0 and h.evade > 0
		3: did = h.act.get("id", "") in ["s1", "s2"]
		4: did = v.run.bag.size() > 0 and tip_t > 6
		5: did = tip_t > 7
	if tip == 4 and v.run.bag.is_empty(): tip_t = 0
	else: tip_t += dt
	if did and tip_t > (1.2 if tip < 4 else 0.0):
		tip += 1
		tip_t = 0
		if tip > 5:
			v.save.seen = true
			v.write()
func tip_text() -> String:
	if v.save.seen or a.paused: return ""
	match tip:
		0: return "왼쪽 화면을 끌어 움직이세요" if touch else "WASD로 움직이세요"
		1: return "큰 칼 단추를 누르고 있으면 계속 공격합니다" if touch else "J나 왼클릭을 누르고 있으면 계속 공격합니다"
		2: return "바닥이 붉어지면 화살 단추로 대시하세요. 대시 중에는 맞지 않습니다" if touch else "바닥이 붉어지면 Space로 대시하세요. 대시 중에는 맞지 않습니다"
		3: return "작은 단추 둘은 기술입니다" if touch else "K와 L은 기술입니다"
		4: return "" if v.run.bag.is_empty() else "주운 장비는 오른쪽 위 상자를 열어 바로 낄 수 있습니다"
		5: return "막 보스를 잡아야 미확정 전리품이 내 것이 됩니다"
	return ""

func press(k: String) -> void:
	if a.hero: a.hero.want[k] = .22 if k != "atk" else .3
func release() -> void:
	stick = -1
	held.clear()
func move() -> Vector2:
	if stick < 0: return Vector2.ZERO
	var d := (stick1 - stick0) / 70.0
	return d.limit_length(1) if d.length() > .15 else Vector2.ZERO

func _process(dt: float) -> void:
	if not visible: return
	guide(dt)
	for t in toasts: t[2] -= dt
	toasts = toasts.filter(func(t): return t[2] > 0)
	if banner:
		banner[2] -= dt
		if banner[2] <= 0: banner = []
	gold_pop = maxf(0, gold_pop - dt * 4)
	queue_redraw()

func txt(p: Vector2, t: String, z: int, c := BONE, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, f: Font = null) -> void:
	if not f: f = get_theme_default_font()
	draw_string_outline(f, p, t, al, w, z, 7, INK)
	draw_string(f, p, t, al, w, z, c)

func bar(r: Rect2, u: float, ghost: float, c: Color) -> void:
	draw_rect(r.grow(3), INK)
	draw_rect(r, Color("2c222c"))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(ghost, 0, 1), r.size.y)), Color("f0e4cc", .55))
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(u, 0, 1), r.size.y)), c)
	draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(u, 0, 1), r.size.y * .35)), Color(1, 1, 1, .16))

func _draw() -> void:
	var h := a.hero
	if not h or not v.run: return
	var run := v.run
	# 생명력
	var u: float = h.hp / h.st.hp
	lag = maxf(u, lerpf(lag, u, .06))
	if u < .3 and not h.dead: # 위험할 때 가장자리가 붉어진다
		var k := .22 + .1 * sin(Time.get_ticks_msec() * .008)
		for i in 5: draw_rect(Rect2(Vector2.ONE * i * 9, size - Vector2.ONE * i * 18), Color(.8, .05, .05, k * (1 - i / 5.0)), false, 10)
	bar(Rect2(24, 24, 300, 26), u, lag, Color("c8322b"))
	txt(Vector2(24, 45), "%d / %d" % [ceili(h.hp), roundi(h.st.hp)], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 300)
	bar(Rect2(24, 60, 300, 8), h.ult / 100.0, 0, Color("ffb14a") if h.ult < 100 else Color("fff0b0"))
	var x := 24.0
	for b in run.boons: # 이번 판의 축복
		Icon.put(self, Icon.BOON[b], Vector2(x + 13, 94), 25, Color("e8c98a"))
		if run.boons[b] > 1: txt(Vector2(x + 16, 112), str(int(run.boons[b])), 16)
		x += 34
		if x > 400: break
	# 막과 방
	var cx := size.x / 2
	txt(Vector2(cx - 300, 38), "%d막  %s" % [run.act + 1, D.ACT[run.act].n], 24, BONE, HORIZONTAL_ALIGNMENT_CENTER, 600, big)
	for i in 7:
		var p := Vector2(cx - 90 + i * 30, 58)
		if i == 6: Icon.put(self, "skull", p, 26, Color("ff3d74") if run.room == 6 else Color("8a7480"))
		else:
			draw_circle(p, 9, INK)
			draw_circle(p, 6, Color("ff9a4a") if i == run.room else Color("d9c9a8") if i < run.room else Color("5a4c58"))
	for f in a.foes:
		if f.boss and f.born <= 0:
			var w := minf(640, size.x - 420)
			blag = maxf(f.hp / f.top, lerpf(blag, f.hp / f.top, .05))
			bar(Rect2(cx - w / 2, 106, w, 20), f.hp / f.top, blag, Color("b8224a"))
			draw_rect(Rect2(cx - 1, 103, 2, 26), INK)
			txt(Vector2(cx - w / 2, 98), D.ACT[run.act].bn, 24, BONE, HORIZONTAL_ALIGNMENT_CENTER, w, big)
		elif not f.boss and f.hp < f.top and f.born <= 0:
			var p := a.cam.unproject_position(Vector3(f.p.x, 2.0 + f.r * 1.3, f.p.y))
			var w := 74.0 if f.elite else 42.0
			draw_rect(Rect2(p.x - w / 2 - 2, p.y - 2, w + 4, 9), INK)
			draw_rect(Rect2(p.x - w / 2, p.y, w * f.hp / f.top, 5), Color("ffb03a") if f.elite else Color("e0483a"))
			if f.shield > 0: draw_rect(Rect2(p.x - w / 2, p.y - 5, w * f.shield / (f.top * .15), 4), Color("8fd0ff"))
	# 화면 밖의 적과 문
	var far := []
	for f in a.foes: if f.born <= 0: far.append([f.p, Color("ff4a4a") if not f.elite else Color("ffb03a")])
	for g in a.gates: far.append([g[1], Color("ffe08a")])
	for q in far:
		var p := a.cam.unproject_position(Vector3(q[0].x, .8, q[0].y))
		var rc := Rect2(Vector2.ZERO, size).grow(-8)
		if rc.has_point(p): continue
		var e := p.clamp(rc.position + Vector2(26, 26), rc.end - Vector2(26, 26))
		var n := (p - size / 2).normalized()
		draw_colored_polygon(PackedVector2Array([e + n * 20, e + n.orthogonal() * 13 - n * 8, e - n.orthogonal() * 13 - n * 8]), INK)
		draw_colored_polygon(PackedVector2Array([e + n * 15, e + n.orthogonal() * 9 - n * 5, e - n.orthogonal() * 9 - n * 5]), q[1])
	var say := tip_text()
	if say:
		var w := get_theme_default_font().get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 48
		var tr := Rect2(size.x / 2 - w / 2, size.y * .7, w, 50)
		draw_rect(tr, Color(INK, .88))
		draw_rect(tr, Color("ffb14a"), false, 2)
		txt(tr.position + Vector2(0, 34), say, 24, BONE, HORIZONTAL_ALIGNMENT_CENTER, w)
	# 미확정 전리품
	if run.gold != gold_was:
		if run.gold > gold_was: gold_pop = 1
		gold_was = run.gold
	var r := Rect2(size.x - 262, 82, 248, 76)
	draw_rect(r, Color("120d14", .82))
	draw_rect(r, Color("ff7f27"), false, 2)
	txt(r.position + Vector2(12, 26), "미확정", 20, Color("ffb07a"))
	Icon.put(self, "coin", r.position + Vector2(100, 19), 20 + gold_pop * 8, Color("ffd257"))
	txt(r.position + Vector2(114, 26), Ui.num(run.gold), 21, Color("ffe08a"))
	Icon.put(self, "shard", r.position + Vector2(194, 19), 22, Color("8fe0d0"))
	txt(r.position + Vector2(206, 26), str(run.mats), 21, Color("bff0e6"))
	var n := [0, 0, 0, 0, 0]
	for it in run.bag: n[it.r] += 1
	for i in 5:
		var q := r.position + Vector2(22 + i * 47, 56)
		draw_rect(Rect2(q - Vector2(8, 8), Vector2(16, 16)), D.RCOL[i] if n[i] else Color(D.RCOL[i], .25))
		txt(q + Vector2(12, 8), str(n[i]), 20, BONE if n[i] else Color("7a6c74"))
	for k in corner():
		draw_rect(corner()[k], Color("120d14", .82))
		draw_rect(corner()[k], Color("6a5a58"), false, 2)
		Icon.put(self, "chest" if k == "bag" else k, corner()[k].get_center(), 32, BONE)
	# 기술 단추
	var bs := buttons()
	var keys := {"dash": "Space", "s1": "K · Q", "s2": "L · E", "ult": "I · R"}
	for k in bs:
		var p: Vector2 = bs[k][0]
		var z: float = bs[k][1]
		var on: bool = k in held.values()
		var c := Color("ffb14a")
		var cd := 0.0
		var ic: String = h.kind if k == "atk" else "dash" if k == "dash" else "ult" if k == "ult" else Icon.SKILL[h.kind][0 if k == "s1" else 1]
		var ready := true
		if k == "s1" or k == "s2":
			var i := 0 if k == "s1" else 1
			cd = h.cd[i] / (D.WEAPON[h.kind][k][1] * (1.0 - h.st.cdr / 100.0))
			ready = h.cd[i] <= 0
		elif k == "ult":
			ready = h.ult >= 100
			cd = 1.0 - h.ult / 100.0
			c = Color("ff5a3a")
		elif k == "dash": ready = h.charges > 0
		draw_circle(p, z + 3, INK)
		draw_circle(p, z, Color("3a2c34") if not on else Color("6a4a3a"))
		if cd > 0:
			var v2 := PackedVector2Array([p])
			for j in 25: v2.append(p + Vector2.from_angle(-PI / 2 - TAU * cd * j / 24) * z)
			if cd > .02: draw_colored_polygon(v2, Color(0, 0, 0, .55))
		Icon.put(self, ic, p, z * 1.05, BONE if ready else Color("8a7c80"))
		draw_arc(p, z, 0, TAU, 40, c if ready else Color("5a4c58"), 3 if not (k == "ult" and ready) else 5, true)
		if k == "dash":
			for j in h.max_charges(): draw_circle(p + Vector2((j - (h.max_charges() - 1) / 2.0) * 16, z + 1), 6, Color("ffd257") if j < h.charges else Color("4a3c44"))
		elif cd > 0 and k != "ult": txt(p + Vector2(-40, 10), "%.1f" % h.cd[0 if k == "s1" else 1], 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 80)
		if not touch: txt(p + Vector2(-50, -z - 10), keys[k], 17, Color("c8b8a0"), HORIZONTAL_ALIGNMENT_CENTER, 100)
	if touch:
		var s0 := stick0 if stick >= 0 else Vector2(150, size.y - 150)
		draw_circle(s0, 78, Color(1, 1, 1, .07))
		draw_arc(s0, 78, 0, TAU, 40, Color(1, 1, 1, .28), 3, true)
		draw_circle(stick1 if stick >= 0 else s0, 32, Color(1, .85, .6, .5))
	# 주운 장비
	for i in toasts.size():
		var t: Array = toasts[i]
		var k := clampf(t[2], 0, 1)
		var q := Vector2(24, (size.y - 40 if not touch else size.y * .52) - i * 32)
		Icon.put(self, t[3], q + Vector2(12, -7), 24, Color(t[1], k))
		draw_string_outline(get_theme_default_font(), q + Vector2(32, 0), t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, 7, Color(INK, k))
		draw_string(get_theme_default_font(), q + Vector2(32, 0), t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(t[1], k))
	if banner:
		var k := clampf(minf(banner[2] * 2, (2.6 - banner[2]) * 4), 0, 1)
		var y := size.y * .36
		draw_rect(Rect2(0, y - 78, size.x, 134), Color(0.05, .03, .05, .62 * k))
		draw_string(big, Vector2(0, y), banner[0], HORIZONTAL_ALIGNMENT_CENTER, size.x, 72, Color(1, .82, .5, k))
		draw_string(get_theme_default_font(), Vector2(0, y + 38), banner[1], HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, Color(.94, .89, .8, k))
