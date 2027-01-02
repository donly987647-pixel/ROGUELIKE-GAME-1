class_name Finish
extends RefCounted
# 모험의 매듭을 보여 주는 세 화면: 다음 땅으로 가는 길, 막을 마친 전리품, 쓰러진 뒤의 정산
const INK := Color("1f1830")
const AIR := [[Color("ffb8cc"), Color("fff2f6")], [Color("ffffff"), Color("c8ecff")], [Color("ff9a3c"), Color("ffd860")], [Color("fff6c8"), Color("c8b8ff")], [Color("fff0a8"), Color("a8b8ff")]] # 땅마다 흩날리는 것의 빛깔

# ---------- 함께 쓰는 배경 ----------
static func live(u: Ui, f: Callable, behind := false) -> Control: # 온 화면에 계속 다시 그리는 판. f(판, 시계)
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	u.add_child(c)
	if behind: u.move_child(c, 1)
	var s := [0.0]
	c.set_meta("t", s)
	c.draw.connect(func(): f.call(c, s[0]))
	c.create_tween().set_loops().tween_callback(func():
		s[0] += .033
		c.queue_redraw()).set_delay(.033)
	return c
static func drift(c: Control, t: float, land: int, n := 34, al := 1.0) -> void: # 꽃잎, 눈, 불티, 별가루
	var z := c.size
	for i in n:
		var near := .5 + .5 * fmod(i * .37, 1.0)
		var w := fmod(i * .618 + t * .03 * near, 1.0)
		var h := fmod(i * .377 + t * (.05 + .07 * near) * (-1 if land == 2 else 1) + 9, 1.0)
		var p := Vector2(w * (z.x + 80) - 40 + sin(t * 1.3 + i) * 26 * near, h * (z.y + 60) - 30).round()
		var k := Color(AIR[land][i % 2], al * (.35 + .5 * near) * (1.0 if land < 2 else .55 + .45 * sin(t * 4 + i * 2)))
		var r := roundf(3 + 4 * near)
		if land < 3: c.draw_rect(Rect2(p, Vector2(r * (1.6 if land == 0 else 1.0), r)), k)
		else:
			c.draw_rect(Rect2(p - Vector2(1, r), Vector2(2, r * 2)), k)
			c.draw_rect(Rect2(p - Vector2(r, 1), Vector2(r * 2, 2)), k)
static func dusk(c: Control, top: float, low: float, k := INK) -> void: # 위아래를 어둑하게 눌러 글이 잘 보이게
	var z := c.size
	for o in [[0.0, z.y * .5, top, 0.0], [z.y * .45, z.y * .55, 0.0, low]]:
		var r := Rect2(0, o[0], z.x, o[1])
		c.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(0, r.end.y)]), PackedColorArray([Color(k, o[2]), Color(k, o[2]), Color(k, o[3]), Color(k, o[3])]))
static func show(u: Ui, c: Control, wait: float, off := Vector2(0, 40)) -> void: Motion.slide(u, c, off, wait, .34)
static func deal(u: Ui, f: Control, wait: float, gap := .07) -> void: # 전리품이 낮은 등급부터 한 장씩 뒤집힌다. 가장 좋은 것은 맨 끝에
	var n := f.get_child_count()
	for i in n:
		var k := f.get_child(i) as Control
		if u.bot: continue
		var it: Dictionary = k.it if k is Cell else {}
		var good: bool = it and it.r >= 4
		k.modulate.a = 0
		var q := k.create_tween()
		q.tween_interval(wait + (n - 1 - i) * gap + (.25 if good else 0.0))
		q.tween_callback(func():
			k.pivot_offset = k.size / 2
			k.scale = Vector2(0, 1.15)
			k.modulate = Color(2.2, 2.2, 2.2, 1)
			u.sfx.play("legend" if good and i == 0 else "rare" if good else "pick", 1.0 if good else .85 + (n - i) * .03))
		q.tween_property(k, "scale", Vector2.ONE * (1.25 if good else 1.1), .13).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		q.parallel().tween_property(k, "modulate", Color.WHITE, .25)
		if good: q.tween_callback(func(): Motion.burst(u, k.get_global_rect().get_center(), 18, [D.tint(it), Color.WHITE, Color("ffe070")], 120))
		q.tween_property(k, "scale", Vector2.ONE, .12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
static func stamp(u: Ui, t: Control, wait: float, snd := "stamp") -> void: # 도장처럼 내려찍힌다
	if u.bot: return
	t.modulate.a = 0
	t.resized.connect(func(): t.pivot_offset = t.size / 2)
	var w := t.create_tween()
	w.tween_interval(wait)
	w.tween_property(t, "scale", Vector2.ONE, .18).from(Vector2.ONE * 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	w.parallel().tween_property(t, "modulate:a", 1.0, .1)
	w.tween_callback(func(): u.sfx.play(snd))
	w.tween_property(t, "scale", Vector2.ONE * .94, .05)
	w.tween_property(t, "scale", Vector2.ONE, .12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
static func tile(u: Ui, to: Node, ic: String, n: int, unit: String, c: Color, wait: float, name_ := "") -> void: # 숫자가 차르륵 올라가는 칸
	var p := u.panel(to, 10, "card")
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size.x = 10
	var r := u.row(p, 8)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_child(Icon.make(ic, 40, Color.WHITE))
	var q := u.col(r, 0)
	if name_: u.label(q, name_, 20, Ui.DIM)
	var g := u.label(q, Ui.num(n) + unit, 26, c)
	g.custom_minimum_size.x = Notice.wide(Ui.F11, Ui.num(n) + unit, 26) + 6 # 구르는 동안 칸이 흔들리지 않게
	if u.bot: return
	g.text = "0" + unit
	Motion.play(g, wait, .8, func(k): g.text = Ui.num(roundi(n * Motion.soft(k))) + unit)
	if ic == "u_gold": g.create_tween().tween_method(func(k): if k < 1: u.sfx.play("coin", .8 + k * .5), 0.0, 1.0, .8).set_delay(wait)

static func story(u: Ui, to: Node, gap: int) -> VBoxContainer: # 결과 화면의 내용: 길면 이 안에서 밀어 본다. 단추는 이 밖, 화면 아래에 늘 서 있다
	var s := u.scroll(to)
	s.name = "story"
	s.set_meta("zone", to)
	var c := u.col(s, gap)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

# ---------- 다음 땅으로 ----------
static func voyage(u: Ui, a: int, from: int) -> void: # 풍경 속을 걸어 다음 땅으로 간다. 위에는 여정 지도, 아래에는 이름
	var v := u.v
	u.again = func(): voyage(u, a, from)
	u.screen("voyage", 0)
	var tall := u.tall
	var land: Dictionary = D.here(v.run)
	var at := D.land(v.run)
	var sk := mini(at, D.SKY)
	u.vista(at, 1.0, 1.14)
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	u.add_child(c)
	var s := {"t": 0.0, "gone": false}
	var go := func():
		if s.gone or s.t < .7: return
		s.gone = true
		u.act.emit("arrive", null)
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed: go.call())
	var w := Hero.dress(v)
	var soil: Color = [Color("4f7a4a"), Color("8fb8d0"), Color("5a3028"), Color("8478b8"), Color("3a3468")][at]
	c.draw.connect(func():
		var z := c.size
		var t: float = s.t
		var bar := 46.0 * Motion.soft(minf(1, t * 2)) # 위아래의 검은 띠
		var say := func(p: Vector2, x: String, n: int, k: Color, al := HORIZONTAL_ALIGNMENT_LEFT, wid := -1.0):
			c.draw_string_outline(Ui.face(n), p, x, al, wid, n, 10 if n < 30 else 22, Color(INK, k.a))
			c.draw_string(Ui.face(n), p, x, al, wid, n, k)
		var at_ := func(x: float) -> float: return clampf((t - x) * 2.6, 0, 1)
		dusk(c, .55, .7)
		drift(c, t + 5, at)
		# 가까이 지나가는 길: 멀리는 천천히, 가까이는 빨리
		var road := z.y - (150 if not tall else 300)
		var run_ := 1 - pow(1 - clampf(t / 2.6, 0, 1), 2)
		var far := run_ * 900 + t * 8
		for i in 9:
			var x := fposmod(i * 230.0 - far * .55, 2070.0) - 200
			Art.put(c, "big%d_%d" % [sk, i % 3], Vector2(x, road + 12), Vector2.ONE * (2.2 + .3 * (i % 2)), 0, Color(.34, .3, .46, .92))
		c.draw_rect(Rect2(0, road, z.x, z.y - road), soil.darkened(.34))
		c.draw_rect(Rect2(0, road, z.x, 8), soil.lightened(.16))
		c.draw_rect(Rect2(0, road + 8, z.x, 6), soil.darkened(.12))
		for i in int(z.x / 46) + 3:
			var x := fposmod(i * 46.0 - far, z.x + 92) - 46
			c.draw_rect(Rect2(roundf(x), road + 26 + (i % 3) * 16, 20, 5), soil.darkened(.16))
		for i in 12: Art.put(c, "dec%d_%d" % [sk, i % 3], Vector2(fposmod(i * 171.0 - far, 2052.0) - 120, road + 10 + (i % 2) * 6).round(), Vector2.ONE * 2.6, 0, Color(.86, .84, .92))
		# 걷는 용사와 펫
		var walking := t < 2.5
		var hx := lerpf(-90, z.x * (.66 if not tall else .5), Motion.soft(clampf(t / 2.5, 0, 1)))
		var foot := Vector2(hx, road + 34)
		var step := int(t * 10) % 4
		if v.save.pet: 
			Art.put(c, "shade", foot + Vector2(-104, 2), Vector2(3, 3), 0, Color(.1, .03, .15, .4))
			Art.put(c, "p_%s_%d" % [v.save.pet, int(t * 6) % 2], foot + Vector2(-104, -absf(sin(t * 9)) * (10 if walking else 2)), Vector2(-3.4, 3.4))
		Art.put(c, "shade", foot + Vector2(0, 2), Vector2(4.4, 4), 0, Color(.1, .03, .15, .45))
		if walking: for i in 4:
			var q := fmod(t * 2.4 + i * .25, 1.0)
			Art.put(c, "steam%d" % int(q * 3.99), (foot + Vector2(-26 - q * 54, -6 - q * 20)).round(), Vector2.ONE * 2, 0, Color(1, 1, 1, .6 - q * .6))
		Hero.armed(c, foot - Vector2(0, absf(sin(t * 10)) * 7 if walking else 0.0), 2 + step if walking else int(t * 2) % 2, false, w, 4.4)
		c.draw_rect(Rect2(0, 0, z.x, bar), INK)
		c.draw_rect(Rect2(0, z.y - bar, z.x, bar), INK)
		# 이름
		var y := road - (196 if not tall else 300)
		var k1: float = at_.call(.35)
		var ins := func(k: float) -> float: return -70 * pow(1 - k, 3)
		say.call(Vector2(66 + ins.call(k1), y), D.where(v.run), 36, Color(1, .88, .45, k1))
		var k2: float = at_.call(.55)
		say.call(Vector2(62 + ins.call(k2) * 1.6, y + 78), land.n, 72, Color(1, 1, 1, k2))
		var line := Motion.soft(clampf((t - .8) * 1.8, 0, 1)) * minf(z.x - 130, Notice.wide(Ui.face(72), land.n, 72) + 20)
		c.draw_rect(Rect2(64, y + 94, line, 9), INK)
		c.draw_rect(Rect2(66, y + 96, maxf(0, line - 4), 5), Color(AIR[at][1]).lerp(Color("ffd84a"), .5))
		var txt: String = land.say
		var cut := txt.find(". ") + 1 if tall else txt.length()
		say.call(Vector2(66, y + 136), txt.substr(0, cut), 24, Color(1, .94, .95, at_.call(1.0)))
		if cut < txt.length(): say.call(Vector2(66, y + 168), txt.substr(cut + 1), 24, Color(1, .94, .95, at_.call(1.1)))
		# 여정 지도
		var k: float = at_.call(.3)
		var o := Vector2(z.x / 2 - 200, 140 if not tall else 190)
		if v.run.secret: # 달빛 문 너머: 여정 지도에 없는 곳
			var p := Vector2(z.x / 2, 176 if not tall else 250)
			Hud.rays(c, p, 230, Color(1, .95, .7, .2 * k), t * .3, 9)
			for i in 12: Art.put(c, "spark", p + Vector2.from_angle(t * .5 + i * TAU / 12) * (104 + 8 * sin(t * 3 + i)), Vector2.ONE * 4, t * 2, Color(1, .94, .62, k))
			Art.fit(c, "night_0", p, 48, Color(.25, .22, .5, k).lerp(Color.WHITE, smoothstep(1.4, 2.4, t) * k))
			return
		var move_ := smoothstep(.9, 2.4, t)
		var head := lerpf(maxf(from, 0), a, move_)
		for i in 2: for j in 9:
			var d: float = (i * 200 + 50 + j * 12) / 200.0
			var lit: bool = d <= head
			c.draw_rect(Rect2(o + Vector2(d * 200 - 5, -5), Vector2(10, 10)), Color(INK, k))
			c.draw_rect(Rect2(o + Vector2(d * 200 - 3, -3), Vector2(6, 6)), Color(Color("ffd84a") if lit else Color("8c84a0"), k))
		for i in 3:
			var p := o + Vector2(i * 200, 0)
			var here := i == a
			var pop := 1 + .12 * sin(clampf((t - 2.3) * 2.4, 0, 1) * PI) if here else 1.0
			if here: Hud.rays(c, p, 120, Color(1, .9, .5, .3 * k * move_), t * .5, 9)
			for q in [[50, INK], [45, Color("fff6e0") if i <= a else Color("b4acc0")], [39, Color("d8455a") if here else Color("4c9a5c") if i < a else Color("5c5470")], [34, Color("2f1f30")]]: c.draw_circle(p, q[0] * pop, Color(q[1], k))
			var b := D.boss(v.run, i) + "_0"
			Art.fit(c, b, p, 24.0 * 66 / Atlas.AT[b][3] * pop, Color(Color.WHITE if here and move_ >= 1 else Color(.7, .68, .74) if i < a else Color(.3, .2, .32), k))
			if i < a:
				c.draw_circle(p + Vector2(32, 30), 17, Color(INK, k))
				c.draw_circle(p + Vector2(32, 30), 13, Color(Color("4cc05c"), k))
				c.draw_polyline(PackedVector2Array([p + Vector2(25, 30), p + Vector2(30, 36), p + Vector2(39, 24)]), Color(1, 1, 1, k), 4)
			say.call(p + Vector2(-95, 82), D.here(v.run, i).n, 20, Color(1, 1, 1, k) if i <= a else Color(.8, .78, .86, k), HORIZONTAL_ALIGNMENT_CENTER, 190.0)
		Hero.armed(c, o + Vector2(head * 200, -54 - absf(sin(t * 9)) * 5 * float(move_ < 1)), 2 + int(t * 8) % 4 if move_ > 0 and move_ < 1 and head > 0 else int(t * 2) % 2, false, w, 2.0, Color(1, 1, 1, k)))
	var m := MarginContainer.new() # 게임패드와 손가락 모두 누를 수 있는 단추
	m.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	m.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	m.grow_vertical = Control.GROW_DIRECTION_BEGIN
	m.add_theme_constant_override("margin_right", 48 if not tall else 36)
	m.add_theme_constant_override("margin_bottom", 64 if not tall else 84)
	u.add_child(m)
	var b := u.button(m, "들어가기", go, true, false, 36)
	b.custom_minimum_size = Vector2(260, 74)
	b.modulate.a = 0
	b.create_tween().tween_property(b, "modulate:a", 1.0, .4).set_delay(1.1)
	var w2 := c.create_tween()
	w2.tween_method(func(x):
		s.t = x
		c.queue_redraw(), 0.0, 7.0, 7.0)
	w2.tween_callback(go)
	u.sfx.play("chest", .8)

# ---------- 막을 마쳤다 ----------
static func secured(u: Ui, got: Dictionary, a: int, up: bool) -> void: # 보스를 물리친 자랑과 이제 내 것이 된 전리품
	var v := u.v
	var tall := u.tall
	u.again = func(): secured(u, got, a, up)
	var m := u.screen("secured", .0)
	var night: bool = got.boss == "night"
	var at: int = D.NIGHT if night else D.land(v.run, a) if v.run else u.land_
	u.vista(at, .8, 1.08)
	var top := 96.0 if not tall else 150.0
	live(u, func(c: Control, t: float):
		var z := c.size
		dusk(c, .35, .72)
		var o := Vector2(z.x / 2, top)
		Hud.rays(c, o, maxf(z.x, z.y) * .62, Color(1, .9, .55, .2), t * .12, 14)
		Hud.rays(c, o, maxf(z.x, z.y) * .4, Color(1, 1, .9, .16), -t * .17, 11)
		drift(c, t, at, 26, .8)
		if t < 6: for i in 60: # 축하 종이
			var k := clampf(t - .25, 0, 9)
			if k <= 0: break
			var vx := sin(i * 12.9898) * 560
			var q := o + Vector2(vx * (1 - exp(-k * 1.6)), -absf(cos(i * 7.3)) * 420 * (1 - exp(-k * 2.2)) + 150 * k * k * .5 + 60 * k)
			if q.y > z.y: continue
			c.draw_set_transform(q, k * (2 + i % 4) + i)
			c.draw_rect(Rect2(-7, -3, 14, 6), Arena.PEN[i % Arena.PEN.size()])
		c.draw_set_transform(Vector2.ZERO), true)
	var all := u.col(m, 12 if not tall else 14)
	var c := story(u, all, 12 if not tall else 16)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	# 머리: 물리친 보스와 도장
	var hd := Control.new()
	hd.custom_minimum_size.y = 150 if not tall else 260
	hd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(hd)
	var name_ := "%s 처치!" % D.BOSS_KO[got.boss]
	var did := "%s 클리어" % ("숨은 보스" if night else D.where(v.run) if v.run else "%d막" % (a + 1))
	var s := [0.0 if not u.bot else 9.0]
	hd.draw.connect(func():
		var t: float = s[0]
		var x := hd.size.x / 2
		var e := Motion.back(clampf(t / .35, 0, 1))
		var o := Vector2(x, 84) if tall else Vector2(x - maxf(Notice.wide(Ui.BIG, did, 72), 300) / 2 - 20, 76)
		for q in [[74, INK], [68, Color("fff6e0")], [60, Color("d8455a")], [54, Color("3a2438")]]: hd.draw_circle(o, q[0] * e, q[1])
		var b: String = got.boss + "_0"
		var fall := clampf((t - .45) * 4, 0, 1)
		hd.draw_set_transform(o + Vector2(0, 30), .0 + .22 * fall)
		Art.fit(hd, b, Vector2(0, -30), 24.0 * 92 / Atlas.AT[b][3] * e, Color.WHITE.lerp(Color(.62, .56, .68), fall))
		hd.draw_set_transform(Vector2.ZERO)
		if fall >= 1: for i in 3: Art.put(hd, "star", o + Vector2(cos(t * 3 + i * TAU / 3) * 40, -44 + sin(t * 3 + i * TAU / 3) * 9), Vector2.ONE * 1.5) # 머리 위를 도는 별
		var al := HORIZONTAL_ALIGNMENT_CENTER if tall else HORIZONTAL_ALIGNMENT_LEFT
		var lx := 0.0 if tall else o.x + 92
		var wid := hd.size.x if tall else -1.0
		var k := clampf((t - .2) * 4, 0, 1)
		hd.draw_string_outline(Ui.BIG, Vector2(lx, 188 if tall else 50), name_, al, wid, 30, 12, Color(INK, k))
		hd.draw_string(Ui.BIG, Vector2(lx, 188 if tall else 50), name_, al, wid, 30, Color(1, .9, .55, k))
		if t < .5: return
		var g := 1 + 1.3 * pow(1 - clampf((t - .5) / .16, 0, 1), 2) + .07 * sin(clampf((t - .66) / .2, 0, 1) * PI) # 도장
		var big := 72 if not tall else 64
		var w := Notice.wide(Ui.BIG, did, big)
		var mid := Vector2(lx + w / 2 if not tall else x, 96 if not tall else 226)
		hd.draw_set_transform(mid, 0, Vector2(g, g))
		hd.draw_string_outline(Ui.BIG, Vector2(-w / 2, big * .36), did, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 24, INK)
		hd.draw_string_outline(Ui.BIG, Vector2(-w / 2, big * .36), did, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 10, Color("d8455a"))
		hd.draw_string(Ui.BIG, Vector2(-w / 2, big * .36), did, HORIZONTAL_ALIGNMENT_LEFT, -1, big, Color.WHITE)
		hd.draw_set_transform(Vector2.ZERO))
	if not u.bot:
		var tw := hd.create_tween().set_loops()
		tw.tween_callback(func():
			s[0] += .033
			hd.queue_redraw()).set_delay(.033)
		hd.create_tween().tween_callback(func(): u.sfx.play("stamp")).set_delay(.66)
	# 번 것
	var box := u.col(c, 10)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.custom_minimum_size.x = minf(860, u.get_viewport_rect().size.x - (36 if tall else 90))
	var r := u.row(box, 10)
	tile(u, r, "u_gold", int(got.gold), " G", Ui.GOLD, .75, "골드")
	tile(u, r, "u_xp", int(got.get("xp", 0)), "", Color("6cb4ff"), .85, "경험")
	if got.get("stone"): tile(u, r, "u_stone", int(got.stone), "개", Color("a8dcff"), .95, "강화석")
	show(u, r, .55)
	var p := u.panel(box, 14, "card")
	var q := u.col(p, 8)
	var h := u.row(q, 8)
	h.add_child(Icon.make("u_chest", 32, Color.WHITE))
	u.label(h, "손에 넣은 장비 %d개" % got.items.size(), 24, Color("ffe070")).add_theme_font_override("font", Ui.B11)
	u.gap(h)
	u.label(h, "누르면 자세히", 20, Ui.DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var n: int = got.items.size()
	u.items_row(q, got.items, (78 if n <= 8 else 66) if not tall else 78 if n <= 14 else 66, 20 if not tall else 28)
	show(u, p, .65)
	deal(u, q.get_child(-1), 1.0)
	var say := func(x: String, k: Color):
		var l := u.label(c, x, 24, k, HORIZONTAL_ALIGNMENT_CENTER, true)
		l.add_theme_constant_override("outline_size", 10)
		l.add_theme_color_override("font_outline_color", INK)
		show(u, l, 1.0, Vector2(0, 20))
	if night: say.call("숨은 보스를 물리쳤습니다!" + (" 전용 전설 장비를 손에 넣었습니다!" if got.items.any(func(i): return i.u and D.UNIQ[i.u].src == "night") else ""), Color("ffe070"))
	elif a == 2: say.call("난이도 %d 클리어!" % v.save.last + ("  다음 난이도가 열렸습니다." if up else ""), Color("ffe070"))
	else: say.call("이제 쓰러져도 잃지 않습니다. 다음 막에서 줍는 장비만 걸립니다.", Ui.CREAM)
	u.extras(c, got)
	var b: BoxContainer = u.row(all, 16) if not tall else u.col(all, 12) # 가로에서는 바로 입기도 같은 줄에
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	if v.run and v.stronger(): # 새로 얻은 것이 더 강하면 여기서 바로 입는다
		var w2 := u.button(b if not tall else all, "더 강한 장비가 있습니다! 바로 입기", func(): pass, false, false, 24)
		w2.custom_minimum_size = Vector2(440, 60) if tall else Vector2(400, 66)
		w2.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		w2.pressed.connect(func():
			var was := v.force(v.stats())
			v.best_set()
			u.act.emit("wear", null)
			u.sfx.play("rare")
			w2.disabled = true
			w2.text = "갈아입었습니다! 전투력 %s → %s" % [Ui.num(was), Ui.num(v.force(v.stats()))])
		show(u, w2, 1.1, Vector2(0, 20))
	if tall: all.move_child(b, -1)
	if a == 2 and v.moonlit():
		u.button(b, "여기서 마치기", func(): u.act.emit("ending", null), false, false, 24).custom_minimum_size = Vector2(260, 66)
		u.button(b, "달빛 문으로 들어가기", func(): u.act.emit("moon", null), true, false, 28).custom_minimum_size = Vector2(400, 66)
	elif a == 2: u.button(b, "계속", func(): u.act.emit("ending", null), true, false, 28).custom_minimum_size = Vector2(320, 66)
	else:
		u.button(b, "마을로 귀환", func(): u.act.emit("home", null), false, false, 24).custom_minimum_size = Vector2(260, 66)
		u.button(b, "다음 막: %s" % D.here(v.run, a + 1).n, func(): u.act.emit("next", null), true, false, 28).custom_minimum_size = Vector2(380, 66)
	if not u.bot:
		b.modulate.a = 0
		b.create_tween().tween_property(b, "modulate:a", 1.0, .3).set_delay(1.0)
	u.guard()

# ---------- 쓰러졌다 ----------
static func fallen(u: Ui, lost: Dictionary, sum: Dictionary) -> void: # 가져온 것과 잃어버린 것
	var v := u.v
	var tall := u.tall
	u.again = func(): fallen(u, lost, sum)
	var gave: bool = sum.get("quit", false)
	var m := u.screen("fallen", .0)
	u.vista(sum.land, .3, 1.06).modulate = Color(.5, .42, .6) if not gave else Color(.66, .64, .78)
	var high := 148.0 if not tall else 300.0
	var w := Hero.dress(v)
	live(u, func(c: Control, t: float):
		var z := c.size
		dusk(c, .5, .7, Color("181028"))
		var o := Vector2(z.x / 2, high - (22 if not tall else 34))
		var k := Motion.soft(clampf(t * 1.6, 0, 1))
		var cone := Color(.78, .74, 1, .2 * k) if not gave else Color(1, .92, .7, .2 * k) # 무대 위의 조명 하나
		c.draw_polygon(PackedVector2Array([Vector2(o.x - 40, 0), Vector2(o.x + 40, 0), Vector2(o.x + 190, o.y), Vector2(o.x - 190, o.y)]), PackedColorArray([Color(cone, .02), Color(cone, .02), cone, cone]))
		c.draw_set_transform(o, 0, Vector2(1, .2))
		c.draw_circle(Vector2.ZERO, 190, cone)
		c.draw_set_transform(Vector2.ZERO)
		if gave: drift(c, t, sum.land, 18, .5)
		else: for i in 16: # 가라앉는 먼지
			var q := fmod(i * .217 + t * .05, 1.0)
			c.draw_rect(Rect2((Vector2(o.x + sin(i * 5.1 + t * .4) * 170, q * o.y)).round(), Vector2(4, 4)), Color(.86, .84, 1, .5 * sin(q * PI) * k))
		Art.put(c, "shade", o, Vector2(5, 4.4), 0, Color(.05, .02, .1, .5))
		var zoom := 4.0 if not tall else 5.4
		if gave: Hero.armed(c, o, int(t * 2) % 2, false, w, zoom)
		else:
			var drop := clampf((t - .35) / .12, 0, 1) # 비틀거리다 털썩 쓰러진다
			if drop <= 0: Hero.doll(c, o + Vector2(sin(t * 34) * 5, 0), 1, false, w, zoom, Color(1.5, 1.1, 1.1), Vector2(1.06, .92))
			else:
				var hit := clampf((t - .35) / .3, 0, 1)
				Hero.doll(c, o, 8, false, w, zoom, Color.WHITE, Vector2(1 + .16 * (1 - hit), 1 - .2 * (1 - hit)))
				if hit < 1: for s in [-1, 1]: for i in 3: Art.put(c, "steam%d" % int(hit * 3.99), (o + Vector2(s * (40 + hit * (40 + i * 26)), -6 - i * 7 * hit)).round(), Vector2.ONE * 3, 0, Color(1, 1, 1, .7 * (1 - hit)))
			for i in 3: Art.put(c, "star", o + Vector2(0, -zoom * 22) + Vector2(cos(t * 2.6 + i * TAU / 3) * 42, sin(t * 2.6 + i * TAU / 3) * 11), Vector2.ONE * 1.6, 0, Color(1, 1, 1, drop))
			if v.save.pet: Art.put(c, "p_%s_%d" % [v.save.pet, int(t * 2) % 2], o + Vector2(96, 2 - absf(sin(t * 3)) * 4), Vector2(3, 3)) # 펫이 곁을 지킨다
			, true)
	var c := u.col(m, 10 if not tall else 14)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	var sky := Control.new()
	sky.custom_minimum_size.y = high - 22 if not tall else high - 60
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(sky)
	c.alignment = BoxContainer.ALIGNMENT_BEGIN
	var t := u.title(c, "마을로 돌아왔습니다" if gave else "배탈이 났어요...", 60 if tall else 48, Color("9cd0ff") if gave else Color("c8a8ff"), HORIZONTAL_ALIGNMENT_CENTER)
	stamp(u, t, .35, "tap" if gave else "fall")
	var info := "%s · %s · 처치 %d · %d분 %02d초" % ["난이도 %d" % sum.tier, sum.where, sum.kills, int(sum.time) / 60, int(sum.time) % 60]
	var l := [u.label(c, info, 20, Ui.CREAM, HORIZONTAL_ALIGNMENT_CENTER)]
	if sum.by[1] and not gave: l.append(u.label(c, "%s%s에 %s 피해를 입고 쓰러졌습니다" % [sum.by[0] + "의 " if sum.by[0] else "", sum.by[1], Ui.num(sum.by[2])], 22, Color("ffb070"), HORIZONTAL_ALIGNMENT_CENTER, true))
	for i in l.size():
		l[i].add_theme_constant_override("outline_size", 8)
		l[i].add_theme_color_override("font_outline_color", INK)
		show(u, l[i], .5 + i * .1, Vector2(0, 16))
	var won: Array = sum.won.map(func(i): return v.find(i)).filter(func(i): return not i.is_empty())
	for it in lost.get("kept", []): if not won.any(func(i): return i.id == it.id): won.append(it)
	var foot := u.col(c, 10)
	foot.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	foot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	foot.custom_minimum_size.x = minf(1060, u.get_viewport_rect().size.x - (30 if tall else 80))
	var mid := story(u, foot, 10)
	var g := u.row(mid, 10)
	tile(u, g, "u_gold", int(sum.wong + lost.gold), " G", Ui.GOLD, .8, "골드")
	tile(u, g, "u_stone", int(lost.get("stone", 0)), "개", Color("a8dcff"), .9, "강화석")
	tile(u, g, "u_xp", int(sum.xp), "", Color("8cc8ff"), 1.0, "경험")
	show(u, g, .65)
	var r: BoxContainer = u.row(mid, 12) if not tall else u.col(mid, 12)
	var z := 60 if tall else 54
	var box := u.haul(r, "가져온 장비 %d개" % won.size(), "u_chest", Ui.GOOD)
	if won:
		u.items_row(box, won, z, 18 if tall else 12)
		deal(u, box.get_child(-1), 1.0, .05)
	else: u.label(box, "이번에는 빈손입니다", 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	show(u, box.get_parent(), .75, Vector2(-40, 0))
	var b := u.haul(r, "잃어버린 장비 %d개" % lost.items.size(), "u_lock", Ui.BAD)
	if lost.items:
		u.items_row(b, lost.items, z, 18 if tall else 12)
		for k in b.get_child(-1).get_children(): k.self_modulate = Color(.72, .66, .76)
		u.label(b, "%s 보스를 못 잡아 주운 장비의 절반을 잃었습니다" % sum.where, 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	else: u.label(b, "잃어버린 장비가 없습니다", 20, Ui.GOOD, HORIZONTAL_ALIGNMENT_CENTER, true)
	show(u, b.get_parent(), .85, Vector2(40, 0))
	# 용사 레벨: 번 경험만큼 막대가 차오른다
	var rose: int = v.save.level - sum.level
	var xb := Control.new()
	xb.custom_minimum_size.y = 34
	xb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	foot.add_child(xb)
	var s := [1.0 if u.bot else 0.0]
	var to: float = clampf(float(v.save.xp) / D.xp_need(v.save.level), 0, 1)
	var was: float = 0.0 if rose > 0 else maxf(0, to - float(sum.xp) / D.xp_need(v.save.level))
	xb.draw.connect(func():
		var k: float = was + (rose + to - was) * s[0] # 레벨이 오른 만큼 막대가 여러 번 찬다
		var q := Rect2(Vector2.ZERO, xb.size)
		xb.draw_rect(q, INK)
		xb.draw_rect(q.grow(-3), Color("3c3a68"))
		xb.draw_rect(Rect2(3, 3, (q.size.x - 6) * (fmod(k, 1.0) if k < rose + 1 and k != roundf(k) or to < 1 else 1.0), q.size.y - 6), Color("3f96ea"))
		xb.draw_rect(Rect2(3, 3, (q.size.x - 6) * fmod(k, 1.0), 5), Color("8cc8ff"))
		var n: int = sum.level + int(k) if rose > 0 else v.save.level
		xb.draw_string(Ui.F11, Vector2(0, Ui.base(q, 24)), "용사 레벨 %d" % n + ("  ▲ 점수 %d점" % (n - sum.level) if n > sum.level else ""), HORIZONTAL_ALIGNMENT_CENTER, q.size.x, 24, Color("b8f8b0") if n > sum.level else Color.WHITE))
	if not u.bot: Motion.play(xb, 1.1, 1.0, func(k):
		s[0] = Motion.soft(k)
		xb.queue_redraw())
	show(u, xb, .95, Vector2(0, 24))
	var br := u.row(foot, 14)
	for o in [["마을로", "home", null, gave], ["다시 모험" if gave else "바로 다시 도전", "retry", sum.tier, not gave]]:
		var k := u.button(br, o[0], func(): u.act.emit(o[1], o[2]), o[3], false, 24)
		k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k.custom_minimum_size.y = 68 if tall else 56
	show(u, br, 1.05, Vector2(0, 24))
	u.guard()
