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
var big: Font = load("res://fonts/SongMyung-Regular.ttf")
var gold_pop := 0.0
var gold_was := 0
const INK := Color("0a0505")
const BONE := Color("e6d6b8")
const GILT := Color("c8a064")
var life := Orb.make(Color(.62, .015, .01))
var rage := Orb.make(Color(.75, .26, .02))

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(life)
	add_child(rage)

func toast(it: Dictionary, up: bool) -> void:
	toasts.push_front([it.n + ("  ▲" if up else ""), D.tint(it), 4.0, Icon.of(it)])
	if toasts.size() > 5: toasts.pop_back()
func say(t: String, s: String) -> void: banner = [t, s, 2.6]

func buttons() -> Dictionary: # 이름 → [가운데, 반지름]
	var s := size
	if touch: return {"atk": [s + Vector2(-134, -132), 80.0], "dash": [s + Vector2(-298, -92), 60.0], "s1": [s + Vector2(-274, -226), 53.0], "s2": [s + Vector2(-152, -306), 53.0], "ult": [s + Vector2(-392, -190), 50.0]}
	var c := Vector2(s.x / 2, s.y - 50)
	return {"atk": [c + Vector2(-152, 0), 34.0], "dash": [c + Vector2(-76, 0), 34.0], "s1": [c, 34.0], "s2": [c + Vector2(76, 0), 34.0], "ult": [c + Vector2(152, 0), 34.0]}
func corner() -> Dictionary: return {"pause": Rect2(size.x - 82, 14, 64, 64), "bag": Rect2(size.x - 156, 14, 64, 64)} if touch else {"pause": Rect2(size.x - 68, 14, 54, 54), "bag": Rect2(size.x - 130, 14, 54, 54)}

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
			var k := under(p, 34)
			if k:
				held[e.index] = k
				press(k)
			elif p.x < size.x * .5: # 어디를 짚든 그 자리가 스틱이 된다
				stick = e.index
				stick0 = p
				stick1 = p
		else:
			held.erase(e.index)
			if e.index == stick: stick = -1
	elif e is InputEventScreenDrag and e.index == stick:
		stick1 = t * (e.position as Vector2)
		if stick0.distance_to(stick1) > 74: stick0 = stick1 + (stick0 - stick1).normalized() * 74
	elif e is InputEventScreenDrag and held.has(e.index): # 손을 떼지 않고 옆 단추로 미끄러져도 눌린다
		var k := under(t * (e.position as Vector2), 4)
		if k and k != held[e.index]:
			held[e.index] = k
			press(k)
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
		0: return "왼쪽 화면을 끌어 움직이세요" if touch else "왼쪽 스틱으로 움직이세요" if a.pad.joy else "WASD로 움직이세요"
		1: return ("적에게 다가가면 저절로 공격합니다. 큰 칼 단추로도 공격합니다" if v.save.opt.auto else "큰 칼 단추를 누르고 있으면 계속 공격합니다") if touch else "X를 누르고 있으면 계속 공격합니다" if a.pad.joy else "J나 왼클릭을 누르고 있으면 계속 공격합니다"
		2: return "바닥이 붉어지면 화살 단추로 대시하세요. 대시 중에는 맞지 않습니다" if touch else "바닥이 붉어지면 A로 대시하세요. 대시 중에는 맞지 않습니다" if a.pad.joy else "바닥이 붉어지면 Space로 대시하세요. 대시 중에는 맞지 않습니다"
		3: return "작은 단추 둘은 기술입니다" if touch else "Y와 B는 기술입니다" if a.pad.joy else "K와 L은 기술입니다"
		4: return "" if v.run.bag.is_empty() else "주운 장비는 오른쪽 위 상자를 열어 바로 낄 수 있습니다"
		5: return "막 보스를 잡아야 미확정 전리품이 내 것이 됩니다"
	return ""

func under(p: Vector2, slack: float) -> String: # 손가락 밑의 단추. 어중간하면 가장 가까운 것
	var best := ""
	var bs := slack
	for k in buttons():
		var b: Array = buttons()[k]
		var s: float = p.distance_to(b[0]) - b[1]
		if s < bs:
			bs = s
			best = k
	return best
var tapped := {}         # 단추 → 눌린 뒤 지난 시간
func press(k: String) -> void:
	tapped[k] = 0.0
	if a.hero: a.hero.want[k] = .34 if touch else .22 if k != "atk" else .3
	if touch: a.buzz(8)
func release() -> void:
	stick = -1
	held.clear()
func move() -> Vector2:
	if stick < 0: return Vector2.ZERO
	var d := (stick1 - stick0) / 74.0
	return d.normalized() * clampf(d.length() * 2.2, .45, 1) if d.length() > .12 else Vector2.ZERO # 조금만 밀어도 달린다

func _process(dt: float) -> void:
	if not visible: return
	guide(dt)
	for k in tapped: tapped[k] += dt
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

func pic(n: String, r: Rect2, c := Color.WHITE) -> void: draw_texture_rect(Ui.art(n), r, false, c)
func plate(n: String, r: Rect2) -> void: draw_style_box(Ui.skin(n), r)
func gem(p: Vector2, z: float, c: Color) -> void: draw_colored_polygon(PackedVector2Array([p + Vector2(0, -z), p + Vector2(z, 0), p + Vector2(0, z), p + Vector2(-z, 0)]), c)

func _draw() -> void:
	var h := a.hero
	if not h or not v.run: return
	var run := v.run
	var cx := size.x / 2
	var u: float = h.hp / h.st.hp
	lag = maxf(u, lerpf(lag, u, .06))
	if u < .3 and not h.dead: # 위험할 때 가장자리에 피가 번진다
		var k := .3 + .12 * sin(Time.get_ticks_msec() * .008)
		var red := Color(.45, .0, .0, k)
		var no := Color(.45, .0, .0, 0)
		var w := size.y * .3
		for e in [[Vector2.ZERO, Vector2(size.x, 0), Vector2(0, w)], [Vector2(0, size.y), size, Vector2(0, -w)], [Vector2.ZERO, Vector2(0, size.y), Vector2(w, 0)], [Vector2(size.x, 0), size, Vector2(-w, 0)]]:
			draw_polygon(PackedVector2Array([e[0], e[1], e[1] + e[2], e[0] + e[2]]), PackedColorArray([red, red, no, no]))
	loot()
	for f in a.foes:
		if f.boss and f.born <= 0:
			var w := minf(640, size.x - 540)
			blag = maxf(f.hp / f.top, lerpf(blag, f.hp / f.top, .05))
			var r := Rect2(cx - w / 2, 42, w, 48)
			var q := Rect2(r.position + Vector2(w * .052, 14), Vector2(w * .896, 20))
			draw_rect(q, Color("0c0606"))
			draw_rect(Rect2(q.position, Vector2(q.size.x * blag, 20)), Color("8a7a60"))
			var e := q.position + Vector2(q.size.x * clampf(f.hp / f.top, 0, 1), 0)
			draw_polygon(PackedVector2Array([q.position, e, e + Vector2(0, 20), q.position + Vector2(0, 20)]), PackedColorArray([Color("b01a12"), Color("b01a12"), Color("4a0806"), Color("4a0806")]))
			draw_rect(Rect2(cx - 1, q.position.y, 2, 20), Color(0, 0, 0, .6))
			pic("bar", r)
			txt(Vector2(cx - w / 2, 40), D.ACT[run.act].bn, 30, Color("e0a070"), HORIZONTAL_ALIGNMENT_CENTER, w, big)
		elif not f.boss and f.hp < f.top and f.born <= 0:
			var p := a.cam.unproject_position(Vector3(f.p.x, 2.0 + f.r * 1.3, f.p.y))
			var w := 78.0 if f.elite else 46.0
			draw_rect(Rect2(p.x - w / 2 - 2, p.y - 2, w + 4, 8), Color(INK, .9))
			draw_rect(Rect2(p.x - w / 2, p.y, w * f.hp / f.top, 4), Color("d8963a") if f.elite else Color("a8180f"))
			if f.shield > 0: draw_rect(Rect2(p.x - w / 2, p.y - 5, w * f.shield / (f.top * .15), 4), Color("8fb8e0"))
	# 화면 밖의 적과 문
	var far := []
	for f in a.foes: if f.born <= 0: far.append([f.p, Color("c02418") if not f.elite else Color("e0963a")])
	for g in a.gates: far.append([g[1], Color("f0d08a")])
	for q in far:
		var p := a.cam.unproject_position(Vector3(q[0].x, .8, q[0].y))
		var rc := Rect2(Vector2.ZERO, size).grow(-8)
		if rc.has_point(p): continue
		var e := p.clamp(rc.position + Vector2(26, 26), rc.end - Vector2(26, 26))
		var n := (p - size / 2).normalized()
		draw_colored_polygon(PackedVector2Array([e + n * 20, e + n.orthogonal() * 13 - n * 8, e - n.orthogonal() * 13 - n * 8]), INK)
		draw_colored_polygon(PackedVector2Array([e + n * 15, e + n.orthogonal() * 9 - n * 5, e - n.orthogonal() * 9 - n * 5]), q[1])
	# 축복
	var x := 20.0
	var by := 20.0
	for b in run.boons:
		pic("slot", Rect2(x, by, 44, 44))
		pic("g_" + Icon.BOON[b], Rect2(x + 5, by + 5, 34, 34))
		if run.boons[b] > 1: txt(Vector2(x + 28, by + 42), str(int(run.boons[b])), 17, Color("ffe2a8"))
		x += 47
		if x > 390:
			x = 20
			by += 47
	# 막과 방
	if not a.foes.any(func(f): return f.boss and f.born <= 0): # 보스전에는 그 자리에 보스 생명력
		txt(Vector2(cx - 300, 36), "%d막  %s" % [run.act + 1, D.ACT[run.act].n], 27, GILT, HORIZONTAL_ALIGNMENT_CENTER, 600, big)
		draw_line(Vector2(cx - 118, 56), Vector2(cx + 96, 56), Color(GILT, .35), 1.5, true)
		for i in 7:
			var p := Vector2(cx - 96 + i * 32, 56)
			if i == 6: Icon.put(self, "skull", p + Vector2(4, 0), 30, Color.WHITE if run.room == 6 else Color(.55, .5, .48))
			else:
				gem(p, 9, INK)
				gem(p, 6.5, Color("ff7a2a") if i == run.room else GILT if i < run.room else Color("3a302a"))
	var say := tip_text()
	if say:
		var w := get_theme_default_font().get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 56
		var tr := Rect2(cx - w / 2, size.y * .7 if not touch else 100.0, w, 54)
		plate("tip", tr)
		txt(tr.position + Vector2(0, 35), say, 22, BONE, HORIZONTAL_ALIGNMENT_CENTER, w)
	# 미확정 전리품
	if run.gold != gold_was:
		if run.gold > gold_was: gold_pop = 1
		gold_was = run.gold
	var r := Rect2(size.x - 268, 80 if not touch else 88, 254, 90)
	plate("panel2", r)
	txt(r.position + Vector2(17, 34), "미확정", 20, Color("e0783a"), HORIZONTAL_ALIGNMENT_LEFT, -1, big)
	Icon.put(self, "coin", r.position + Vector2(98, 28), 27 + gold_pop * 8, Color.WHITE)
	txt(r.position + Vector2(115, 35), Ui.num(run.gold), 19, Color("ecc878"))
	Icon.put(self, "shard", r.position + Vector2(196, 27), 25, Color.WHITE)
	txt(r.position + Vector2(211, 35), str(run.mats), 19, Color("a8dcd2"))
	var n := [0, 0, 0, 0, 0]
	for it in run.bag: n[it.r] += 1
	for i in 5:
		var q := r.position + Vector2(27 + i * 46, 62)
		gem(q, 8, INK)
		gem(q, 6.5, D.RCOL[i] if n[i] else Color(D.RCOL[i], .25))
		txt(q + Vector2(12, 7), str(n[i]), 18, BONE if n[i] else Color("6a5c50"))
	for k in corner():
		pic("slot", corner()[k])
		Icon.put(self, "chest" if k == "bag" else k, corner()[k].get_center(), 26, GILT)
	skills(h, u)
	# 주운 장비
	for i in toasts.size():
		var t: Array = toasts[i]
		var k := clampf(t[2], 0, 1)
		var q := Vector2(22, (size.y - 28 if not touch else size.y * .52) - i * 36)
		var f := get_theme_default_font()
		var w := f.get_string_size(t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 58
		draw_polygon(PackedVector2Array([q + Vector2(-22, -24), q + Vector2(w, -24), q + Vector2(w, 9), q + Vector2(-22, 9)]), PackedColorArray([Color(0, 0, 0, .75 * k), Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0, 0, 0, .75 * k)]))
		Icon.put(self, t[3], q + Vector2(12, -7), 32, Color(1, 1, 1, k))
		draw_string_outline(f, q + Vector2(34, 0), t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 6, Color(INK, k))
		draw_string(f, q + Vector2(34, 0), t[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(t[1], k))
	if banner:
		var k := clampf(minf(banner[2] * 2, (2.6 - banner[2]) * 4), 0, 1)
		var y := size.y * .27 # 싸움을 가리지 않게 위쪽
		for s in [0, 1]: # 가운데가 짙은 먹빛 띠
			var c0 := Color(0, 0, 0, 0)
			var c1 := Color(.02, 0, 0, .85 * k)
			var x0 := 0.0 if s == 0 else cx
			draw_polygon(PackedVector2Array([Vector2(x0, y - 88), Vector2(x0 + cx, y - 88), Vector2(x0 + cx, y + 62), Vector2(x0, y + 62)]), PackedColorArray([c0, c1, c1, c0] if s == 0 else [c1, c0, c0, c1]))
		for yy in [y - 88, y + 62]: for s in [-1, 1]: draw_polyline_colors(PackedVector2Array([Vector2(cx, yy), Vector2(cx + s * 420, yy)]), PackedColorArray([Color(GILT, k), Color(GILT, 0)]), 2.0, true)
		draw_string_outline(big, Vector2(0, y), banner[0], HORIZONTAL_ALIGNMENT_CENTER, size.x, 78, 12, Color(.25, .02, 0, k * .8))
		draw_string(big, Vector2(0, y), banner[0], HORIZONTAL_ALIGNMENT_CENTER, size.x, 78, Color(.93, .72, .42, k))
		draw_string(get_theme_default_font(), Vector2(0, y + 40), banner[1], HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, Color(.86, .78, .66, k))

func loot() -> void: # 바닥 장비의 이름표. 겹치면 위로 쌓는다
	var f := get_theme_default_font()
	var put: Array[Rect2] = []
	for o in a.drops:
		if not o.has("it") or o.t < .45: continue
		var p := a.cam.unproject_position(o.node.position + Vector3(0, 1.0, 0))
		var z := 17 + int(o.it.r >= 3) * 3
		var w := f.get_string_size(o.it.n, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x + 20
		var r := Rect2(p.x - w / 2, p.y - 28, w, 27)
		for k in 8:
			var hit := put.filter(func(q): return q.intersects(r))
			if hit.is_empty(): break
			r.position.y = hit[0].position.y - 29
		put.append(r)
		var c: Color = D.tint(o.it)
		draw_rect(r, Color(0, 0, 0, .78))
		draw_rect(r, Color(c, .7 if o.it.r >= 2 else .3), false, 1.0)
		draw_string(f, r.position + Vector2(0, 20 + int(o.it.r >= 3)), o.it.n, HORIZONTAL_ALIGNMENT_CENTER, w, z, c)

func skills(h: Hero, u: float) -> void:
	var cx := size.x / 2
	if not touch: pic("plate", Rect2(cx - 330, size.y - 116, 660, 124))
	var z := 82.0 if not touch else 56.0
	var ox := 296.0 if not touch else 60.0
	life.put(Vector2(cx - ox, size.y - z + 4), z, u, lag, "%d / %d" % [ceili(h.hp), roundi(h.st.hp)])
	rage.put(Vector2(cx + ox, size.y - z + 4), z, h.ult / 100.0, 0, "분노 %d" % int(h.ult) if h.ult < 100 else "폭발!", 1.0 if h.ult >= 100 else 0.0)
	var keys := {"atk": "J", "dash": "Space", "s1": "K", "s2": "L", "ult": "I"} if not a.pad.joy else {"atk": "X", "dash": "A", "s1": "Y", "s2": "B", "ult": "RB"}
	var bs := buttons()
	for k in bs:
		var p: Vector2 = bs[k][0]
		var r: float = bs[k][1]
		var on: bool = k in held.values() or (k == "atk" and h.act.get("id", "") == "atk")
		var cd := 0.0
		var ic: String = "s_atk" if k == "atk" else "s_dash" if k == "dash" else "s_ult" if k == "ult" else Icon.SKILL[h.kind][0 if k == "s1" else 1]
		var ready := true
		if k == "s1" or k == "s2":
			var i := 0 if k == "s1" else 1
			cd = h.cd[i] / (D.WEAPON[h.kind][k][1] * (1.0 - h.st.cdr / 100.0))
			ready = h.cd[i] <= 0
		elif k == "ult":
			ready = h.ult >= 100
			cd = 1.0 - h.ult / 100.0
		elif k == "dash": ready = h.charges > 0
		var hit: float = tapped.get(k, 9.0)
		if hit < .25: # 눌린 순간이 손가락 밖으로 번져 보인다
			draw_arc(p, r * (1.0 + hit * 2.2), 0, TAU, 48, Color(1, .75, .4, 1 - hit * 4), 5, true)
			if touch: r *= 1.0 - .1 * (1 - hit * 4)
		if touch:
			draw_circle(p, r * 1.02, Color(.04, .02, .02, .55))
			draw_arc(p, r * 1.02, 0, TAU, 56, Color(GILT if ready else Color("5a4c40"), .9), 3, true)
			if cd > .02 and k != "atk": draw_arc(p, r * 1.02, -PI / 2, -PI / 2 + TAU * (1 - minf(cd, 1)), 56, Color("ffb050"), 6, true)
			if k == "ult" and ready: draw_arc(p, r * 1.1, 0, TAU, 56, Color(1, .35, .1, .6 + .4 * sin(Time.get_ticks_msec() * .006)), 6, true)
		var q := Rect2(p - Vector2(r, r), Vector2(r, r) * 2)
		if not touch: pic("slot_g" if ready else "slot", q)
		var e := q.grow(-r * (.23 if not touch else .3))
		pic(ic, e, (Color(1.35, 1.25, 1.1) if on else Color.WHITE) if ready else Color(.42, .4, .42))
		if cd > .02 and not touch: draw_rect(Rect2(e.position, Vector2(e.size.x, e.size.y * minf(cd, 1))), Color(0, 0, 0, .6))
		if k == "ult" and ready and not touch: draw_rect(q.grow(1), Color(1, .3, .1, .55 + .4 * sin(Time.get_ticks_msec() * .006)), false, 3)
		if k == "dash":
			for j in h.max_charges(): 
				var g := p + Vector2((j - (h.max_charges() - 1) / 2.0) * 15, -r - 1)
				gem(g, 7.5, INK)
				gem(g, 5.5, Color("7ab4f0") if j < h.charges else Color("2a2624"))
		elif cd > 0 and k != "ult": txt(p + Vector2(-40, 9), "%.1f" % h.cd[0 if k == "s1" else 1], 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 80)
		if not touch: txt(p + Vector2(-34, r - 2), keys[k], 14, Color("cdbb98"), HORIZONTAL_ALIGNMENT_CENTER, 68)
	if touch:
		var s0 := stick0 if stick >= 0 else Vector2(190, size.y - 165)
		var lit := .6 if stick >= 0 else .3
		draw_circle(s0, 78, Color(0, 0, 0, .3))
		draw_arc(s0, 78, 0, TAU, 48, Color(GILT, lit), 3, true)
		if stick >= 0 and move(): draw_arc(s0, 78, move().angle() - .5, move().angle() + .5, 16, Color("ffb050"), 7, true)
		for i in 4: gem(s0 + Vector2.from_angle(i * PI / 2) * 78, 7, GILT)
		var t := stick1 if stick >= 0 else s0
		draw_circle(t, 32, Color("1a1412", .85))
		draw_arc(t, 32, 0, TAU, 36, GILT, 3, true)
