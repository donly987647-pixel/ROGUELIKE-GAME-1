class_name Forge
extends Control
# 강화 창: 받침 위의 장비, 별 20개, 성공과 파괴 확률, 그리고 두드리는 맛
const INK := Color("1f1830")
var ui: Ui
var v: Vault
var id := -1
var it := {}
var st := "idle"       # idle 고르는 중, charge 두드리는 중, 1 성공, 0 실패, -2 파괴
var t := 0.0
var clock := 0.0
var beats := 0         # 몇 번 두드렸나
var bits := []         # [자리, 속도, 색, 남은 시간, 크기]
var quake := 0.0
var flash := 0.0
var lost := 0          # 부서지고 건진 골드
var was := 0           # 두드리기 전 단계
var sure := {}         # 파괴 위험을 알고 두드리기로 한 단계
var front: Control
var box := Rect2()
var at := Vector2()    # 장비가 놓인 자리
var close := Callable()
var safe := false      # 이번에 파괴방지 주문서를 쓴다

func _init(u: Ui, i: int) -> void:
	ui = u
	v = u.v
	id = i
	it = v.find(i)
	was = it.plus
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
func _ready() -> void:
	resized.connect(build)
	build()
func _process(dt: float) -> void:
	clock += dt
	t += dt
	quake = maxf(0, quake - dt * 2)
	flash = maxf(0, flash - dt * 2.4)
	for b in bits:
		b[1].y += 800 * dt
		b[0] += b[1] * dt
		b[3] -= dt
	bits = bits.filter(func(b): return b[3] > 0)
	if st == "charge":
		var n: int = 1 if quick() else 3 if it.plus < 10 else 4 if it.plus < 15 else 5
		var gap: float = .12 if quick() else .24 + .012 * it.plus
		if beats < n and t > beats * gap + .05:
			beats += 1
			quake = .15 + .08 * beats
			ui.sfx.play("forge", .7 + .14 * beats)
			sprinkle(7 + it.plus, Color("ffc850"), 380)
		elif t > n * gap + (.05 if quick() else .16 + .03 * maxi(0, it.plus - 9)): land()
	elif st in ["1", "0"] and t > (.25 if quick() else .9 if st == "0" else 1.1 + .02 * it.plus): enter("idle")
	queue_redraw()
	if is_instance_valid(front): front.queue_redraw()
func quick() -> bool: return v.save.opt.get("quickf", false)
func sprinkle(n: int, c: Color, sp: float) -> void:
	for i in mini(n, 260 - bits.size()): bits.append([at, Vector2.from_angle(randf() * TAU) * sp * randf_range(.3, 1.2) - Vector2(0, sp * .5), [c, c.lightened(.5), Color("fff6d0")][randi() % 3], randf_range(.4, 1.1), randf_range(5, 12)])
func enter(s: String) -> void:
	st = s
	t = 0
	build()

func build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var z := Vector2(minf(size.x - 20, 980), 640) if not ui.tall else Vector2(size.x - 20, 1010)
	box = Rect2((size - z) / 2, z)
	at = box.position + (Vector2(250, 330) if not ui.tall else Vector2(z.x / 2, 320))
	if st == "-2": broken()
	else: sheet()
	if st != "idle" and st != "-2":
		var c := Button.new() # 결과를 눌러서 빨리 넘긴다
		c.flat = true
		c.focus_mode = Control.FOCUS_NONE
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.set_meta("main", true)
		c.pressed.connect(func(): if st in ["1", "0"] and t > .2: enter("idle"), CONNECT_DEFERRED)
		add_child(c)
	front = Control.new()
	front.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.draw.connect(over)
	add_child(front)
	if ui.pad: ui.focus.call_deferred(-1)
func sheet() -> void: # 오른쪽(세로는 아래): 지금과 다음, 확률, 값
	var h := ui.row(self, 10)
	h.position = box.position + Vector2(20, 14)
	h.size = Vector2(box.size.x - 40, 54)
	ui.title(h, "장비 강화", 32, Color("ffe070"))
	ui.gap(h)
	for x in [["u_stone", v.save.stone, "a8dcff"], ["u_scroll", v.save.scroll, "ffd8a0"]]:
		h.add_child(Icon.make(x[0], 34, Color.WHITE))
		ui.label(h, Ui.num(x[1]), 24, Color(x[2])).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ui.button(h, "닫기", func(): close.call()).custom_minimum_size.x = 100
	var p := ui.panel(self, 18, "card")
	p.position = box.position + (Vector2(500, 148) if not ui.tall else Vector2(20, 520))
	p.size = Vector2(box.size.x - 520, box.size.y - 168) if not ui.tall else Vector2(box.size.x - 40, box.size.y - 540)
	var c := ui.col(p, 8)
	if it.plus >= D.PLUS.size():
		ui.gap(c, false)
		ui.title(c, "최고 단계 달성!", 42, Ui.GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		ui.label(c, "더 두드릴 곳이 없습니다", 24, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER)
		ui.gap(c, false)
		return
	var o: Array = D.PLUS[it.plus]
	ui.title(c, "+%d  →  +%d" % [it.plus, it.plus + 1], 40, Ui.ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	for k in it.base: ui.line(c, D.STAT[k][0], "%s → %s" % [Ui.num(roundi(it.base[k] * D.plus(it.plus))), Ui.num(roundi(it.base[k] * D.plus(it.plus + 1)))], Ui.GOOD, 24)
	ui.rule(c)
	if v.save.scroll < 1 or not v.risky(it): safe = false
	for x in [["성공", o[0], Ui.GOOD], ["실패 (그대로)", 100 - o[0] - (0.0 if safe else o[1]), Ui.DIM], ["파괴", 0.0 if safe else o[1], Ui.BAD]]: if x[1] or x[0] == "파괴": ui.line(c, x[0], Ui.per(x[1]), x[2], 24, x[2])
	ui.gap(c, false)
	var pc := v.plus_cost(it)
	var held: bool = v.risky(it) and it.lock and not safe
	if v.risky(it): # 무조건 사라지니 쓸지 고민하게 한다
		var sb := ui.button(c, "파괴방지 주문서 쓰기: %s" % ("켬" if safe else "끔") if v.save.scroll else "파괴방지 주문서가 없습니다", func():
			safe = not safe
			build(), false, v.save.scroll < 1, 20)
		sb.custom_minimum_size.y = 50
		sb.name = "scroll"
		ui.label(c, "성공하든 실패하든 한 장이 사라집니다" if safe else "상점에서 아주 비싸게 팝니다" if v.save.scroll < 1 else "쓰면 이번 한 번은 부서지지 않습니다", 20, Color("ffd8a0") if safe else Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	ui.button(c, "강화석이 모자랍니다 (%s개)" % Ui.num(pc) if v.save.stone < pc else "잠금을 풀어야 합니다" if held else "강화!  강화석 %s개" % Ui.num(pc), hit, true, v.save.stone < pc or held or st != "idle", 28).custom_minimum_size.y = 74
	ui.button(c, "빠르게 두드리기: %s" % ("켬" if quick() else "끔"), func():
		v.save.opt.quickf = not quick()
		v.write()
		build(), false, false, 20).custom_minimum_size.y = 46
func hit() -> void:
	var bad: float = D.PLUS[it.plus][1]
	if bad and not safe and not sure.has(it.plus): # 단계마다 처음 한 번은 물어본다
		sure[it.plus] = 1
		return warn(bad)
	was = it.plus
	lost = v.scrap(it)
	beats = 0
	enter("charge")
func warn(bad: float) -> void:
	for c in get_children(): c.visible = c == front
	var p := ui.panel(self, 30, "panel")
	p.size = Vector2(minf(560, size.x - 40), 0)
	p.position = Vector2((size.x - p.size.x) / 2, size.y / 2 - 150)
	var c := ui.col(p, 14)
	ui.title(c, "부서질 수 있습니다", 36, Ui.BAD, HORIZONTAL_ALIGNMENT_CENTER)
	ui.rich(c, "%s 확률로 %s +%d이 부서져 사라집니다. 그래도 두드릴까요?" % [Ui.per(bad), it.n, it.plus])
	var r := ui.row(c, 10)
	ui.button(r, "취소", func():
		sure.erase(it.plus)
		build()).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.button(r, "두드리기!", hit, true).size_flags_horizontal = Control.SIZE_EXPAND_FILL
func land() -> void: # 결과
	var r := v.enhance(id, safe)
	match r:
		1:
			flash = minf(.8, .45 + .03 * it.plus)
			quake = .3 + .04 * it.plus
			ui.sfx.play("forge" if it.plus < 8 else "legend" if it.plus < 15 else "mythic", 1.0 + it.plus * .03)
			if it.plus >= 10: ui.sfx.play("jackpot")
			sprinkle(40 + it.plus * 9, Color("ffe070") if it.plus < 15 else Color("ff90e0"), 460 + it.plus * 20)
		0:
			quake = .6
			ui.sfx.play("no")
			ui.sfx.play("thud", .8)
		-2:
			quake = 1.6
			flash = .5
			ui.sfx.play("crack")
			ui.sfx.play("fall")
			sprinkle(70, D.tint(it), 620)
		_: return enter("idle")
	ui.act.emit("wear", null)
	enter(str(r))
func broken() -> void:
	var c := ui.col(self, 10)
	c.size = Vector2(minf(520, size.x - 40), 200)
	c.position = Vector2((size.x - c.size.x) / 2, size.y / 2 + 120)
	c.modulate.a = 0
	ui.label(c, "%s +%d은 부서졌습니다…\n%s 골드를 건졌습니다" % [it.n, was, Ui.num(lost)], 24, Color("fff0e0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	ui.button(c, "닫기", func(): close.call(), true)
	c.create_tween().tween_property(c, "modulate:a", 1.0, .4).set_delay(.9)

func star(c: CanvasItem, q: Vector2, r: float, col: Color, edge: Color) -> void:
	for k in 2:
		var p := PackedVector2Array()
		for i in 10: p.append(q + Vector2.from_angle(-PI / 2 + i * PI / 5) * (r if i % 2 == 0 else r * .5) * (1.35 if k == 0 else 1.0))
		c.draw_colored_polygon(p, edge if k == 0 else col)
func _draw() -> void:
	var jig := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * quake * 22
	draw_rect(Rect2(Vector2.ZERO, size), Color(.06, .04, .14, .82))
	var b := Rect2(box.position + jig, box.size)
	draw_rect(b.grow(6), INK)
	draw_rect(b, Color("ffc850"))
	draw_rect(b.grow(-5), Color("263264"))
	for i in 9: draw_rect(Rect2(b.position + Vector2(5, 5 + i * (b.size.y - 10) / 9), Vector2(b.size.x - 10, (b.size.y - 10) / 9)), Color(Color("3a56a8"), .5 - i * .05))
	# 별 20개: 다섯 개씩 묶는다
	var n: int = it.plus
	var w := 40.0 if not ui.tall else 30.0
	var x0 := b.position.x + b.size.x / 2 - (20 * w + 3 * 18) / 2 + w / 2
	for i in 20:
		var q := Vector2(x0 + i * w + i / 5 * 18, b.position.y + 108)
		var on: bool = i < n and st != "-2"
		var z := w * .38
		if on and st == "1" and i == n - 1: z *= 1 + 2.6 * maxf(0, .5 - t)
		star(self, q, z, D.plus_col(i + 1) if on else Color("1a2248"), INK if on else Color("131a3a"))
		if on and i >= 9: Art.fit(self, "glow", q, w * 1.5, Color(D.plus_col(i + 1), .35 + .2 * sin(clock * 4 + i)))
	# 받침과 장비
	var m := at + jig
	var glow := Color("ffe070") if n < 5 else D.plus_col(n)
	if n >= 5: for i in 10: # 단계가 오를수록 뒤에서 빛이 돈다
		var a := i * TAU / 10 + clock * .3
		draw_polygon(PackedVector2Array([m, m + Vector2.from_angle(a - .13) * (150 + n * 4), m + Vector2.from_angle(a + .13) * (150 + n * 4)]), PackedColorArray([Color(glow, .2 + .02 * n), Color(glow, 0), Color(glow, 0)]))
	draw_set_transform(m + Vector2(0, 104), 0, Vector2(1, .34))
	draw_circle(Vector2.ZERO, 142, INK)
	draw_circle(Vector2.ZERO, 134, Color("c87c40"))
	draw_circle(Vector2(0, -26), 126, Color("ffe0a8"))
	draw_arc(Vector2(0, -26), 104, 0, TAU, 48, glow, 9)
	draw_set_transform(Vector2.ZERO)
	if st == "-2": return
	var heat := clampf(t * 1.6, 0, 1) if st == "charge" else 0.0
	Art.fit(self, "glow", m, 170 + n * 4 + 90 * heat + 10 * sin(clock * 3), Color(glow.lerp(Color.WHITE, heat * .5), .4 + .4 * heat))
	var up := absf(sin(clock * 2)) * 8 if st == "idle" else 0.0
	Art.fit(self, Icon.of(it), m + Vector2(sin(clock * 90) * 6 * heat, -up), 176 * (1 + .25 * maxf(0, .4 - t) * 2.5 * float(st == "1")), Color(.55, .5, .6) if st == "0" and t < .5 else Color.WHITE)
	var name_: String = it.n + (" +%d" % n if n else "")
	line(self, name_, Vector2(m.x, m.y + 178), 24, D.tint(it).lightened(.4))
func line(c: CanvasItem, s: String, q: Vector2, z: int, col: Color, out := 10) -> void:
	var f := Ui.LOGO if z > 40 else Ui.face(z)
	c.draw_string_outline(f, q - Vector2(600, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 1200, z, out, Color(INK, col.a))
	c.draw_string(f, q - Vector2(600, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 1200, z, col)
func over() -> void: # 맨 위: 망치, 불꽃, 결과 글씨
	var c := front
	if st == "charge": # 망치가 내려친다
		var u := fmod(t / (.12 if quick() else .24 + .012 * it.plus), 1.0)
		Art.fit(c, "u_hammer", at + Vector2(92, -150 + 90 * u * u), 130)
		for i in 5: c.draw_arc(at, 70 + i * 26 + 60 * (1 - u), clock * 5 + i, clock * 5 + i + 1.6, 16, Color(1, .8, .4, .5), 5)
	elif st == "1":
		var k := clampf(t / .9, 0, 1)
		for i in 3: c.draw_arc(at, 60 + (340 + i * 80) * k, 0, TAU, 64, Color(Color("fff0a0"), 1 - k), 16 * (1 - k) + 1)
		for i in 16: c.draw_line(at + Vector2.from_angle(i * TAU / 16) * (80 + 160 * k), at + Vector2.from_angle(i * TAU / 16) * (110 + 300 * k), Color(D.plus_col(it.plus).lightened(.3), 1 - k), 8)
		var z := 1 + maxf(0, .25 - t) * 5
		line(c, "강화 성공!" if it.plus < 10 else "대성공!!" if it.plus < 15 else "전설의 손놀림!!!", at - Vector2(0, 130), roundi(60 * z), Color("ffe870"), 18)
		line(c, "+%d" % it.plus, at - Vector2(0, 70 + 30 * k), 48, D.plus_col(it.plus).lightened(.3), 16)
	elif st == "0":
		for i in 8: c.draw_circle(at + Vector2.from_angle(i * .8) * 90 * minf(1, t * 2) - Vector2(0, 40 * t), 22 * maxf(0, 1 - t * 1.4), Color(.7, .66, .76, .7))
		line(c, "강화 실패…" if not safe else "강화 실패… 장비는 무사합니다", at - Vector2(0, 120), 48, Color("b8c0d8"), 16)
	elif st == "-2":
		c.draw_rect(Rect2(Vector2.ZERO, size), Color(.1, 0, .06, minf(.72, t * 1.5)))
		var m := size / 2 - Vector2(0, 60)
		var q := at.lerp(m, smoothstep(0, 1, clampf(t * 3, 0, 1)))
		if t < .35: Art.fit(c, Icon.of(it), q, 176 + 60 * t, Color(2, 1.2, 1.2))
		else: for i in 11: # 산산조각
			var e := t - .35
			c.draw_set_transform(q + Vector2.from_angle(i * .6) * 260 * (1 - exp(-3 * e)) + Vector2(0, 90 * e * e), e * (i - 5), Vector2.ONE)
			c.draw_colored_polygon(PackedVector2Array([Vector2(-20, -12), Vector2(16, -18), Vector2(10, 20)]), Color([Color("fff0e0"), D.tint(it), Color("8a6a7a")][i % 3], maxf(0, 1 - e * .5)))
		c.draw_set_transform(Vector2.ZERO)
		if t > .35: line(c, "파괴", m + Vector2(0, 20), roundi(96 * (1 + maxf(0, .6 - t) * 3)), Color("ff5a5a"), 22)
	for b in bits: c.draw_rect(Rect2(b[0], Vector2.ONE * b[4]), Color(b[2], minf(1, b[3] * 3)))
	if flash > 0: c.draw_rect(Rect2(Vector2.ZERO, size), Color(1, .98, .9, minf(.95, flash)))
