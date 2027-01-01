class_name Gacha
extends Control
# 두근두근 뽑기방: 캡슐이 흔들리며 색이 오르고, 등급이 높을수록 요란하게 터진다. 마을과 던전의 가게, 펫 알 깨우기가 같이 쓴다
const INK := Color("4a2036")
const SAY := ["오오, 이 떨림은?", "색이 또 바뀌면 숨 참아!", "오늘은 느낌이 좋은걸", "한 번만 더… 가 아니라 열 번!"]
const SHOUT := ["", "", "좋아!", "영웅 등장!", "전설이다!!", "유니크!!", "신화 강림!!!", "고대의 부름!!!", "태초의 빛!!!!"]
var ui: Ui
var v: Vault
var kind := "gear"
var list := []         # 뽑은 것들
var st := "idle"       # idle 고르는 중, charge 캡슐, card 하나 크게, grid 여러 개 펼치기, done 다 봤다
var t := 0.0           # 이 상태가 된 지 몇 초
var clock := 0.0
var climb := []        # 캡슐이 거쳐 갈 등급
var hop := 0           # 지금 몇 번째 등급
var cut := -1          # 크게 보여 주는 카드
var shown := 0         # 뒤집은 카드 수
var turned := []       # 카드마다 뒤집힌 때
var bits := []         # [자리, 속도, 색, 남은 시간, 크기, 그림]
var quake := 0.0
var flash := 0.0
var front: Control     # 연출을 그리는 판
var close := Callable()
var free_ := false

func _init(u: Ui, k := "gear") -> void:
	ui = u
	v = u.v
	kind = k
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
func _ready() -> void:
	resized.connect(build)
	build()
func _process(dt: float) -> void:
	clock += dt
	t += dt
	quake = maxf(0, quake - dt * 1.6)
	flash = maxf(0, flash - dt * 2.2)
	for b in bits:
		b[1].y += 700 * dt
		b[1] *= 1 - dt * .6
		b[0] += b[1] * dt
		b[3] -= dt
	bits = bits.filter(func(b): return b[3] > 0)
	run()
	queue_redraw()
	if is_instance_valid(front): front.queue_redraw()

# ---------- 고르는 화면 ----------
static func kinds(v: Vault) -> Array: return ["gear", "relic"] if v.run else ["gear", "fine", "pet"]
func build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	if st == "idle": lobby()
	front = Control.new()
	front.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.draw.connect(show_)
	add_child(front)
	if st != "idle": controls()
	if ui.pad: ui.focus.call_deferred(-1)
func lobby() -> void:
	var s := size
	if kind not in kinds(v): kind = "gear"
	var g: Dictionary = D.GACHA[kind]
	var h := ui.row(self, 12)
	h.position = Vector2(14, 12)
	h.size = Vector2(s.x - 28, 58)
	if not ui.tall: ui.title(h, "두근두근 뽑기방", 36)
	else: ui.title(h, "뽑기방", 36)
	ui.gap(h)
	var pr := ui.row(ui.panel(h, 10, "card"), 8)
	pr.add_child(Icon.make("u_gold", 34, Color.WHITE))
	ui.label(pr, Ui.num(v.purse()), 24, Ui.GOLD)
	pr.add_child(Icon.make("u_ticket", 34, Color.WHITE))
	ui.label(pr, Ui.num(v.save.ticket), 24, Color("c8601c"))
	if not ui.tall: ui.helper(h, "gacha")
	ui.button(h, "나가기", func(): close.call()).custom_minimum_size.x = 110
	# 기계를 고르는 쪽
	var tabs := ui.row(self, 8)
	var wide := minf(s.x - 28, 760)
	tabs.position = Vector2((s.x - wide) / 2 if ui.tall else 14.0, 84)
	tabs.size = Vector2(wide if ui.tall else s.x - 480, 56)
	for k in kinds(v):
		var b := ui.button(tabs, D.GACHA[k].n, func():
			kind = k
			build(), k == kind, false, 24)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# 설명과 확률
	var p := ui.panel(self, 18, "card")
	p.position = Vector2(s.x - 452, 84) if not ui.tall else Vector2(14, 640)
	p.size = Vector2(438, s.y - 100) if not ui.tall else Vector2(s.x - 28, s.y - 654)
	var c := ui.col(p, 8)
	ui.title(c, g.n, 32, Color(g.c).darkened(.15))
	ui.label(c, g.d, 20, Ui.DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	var q := ui.col(ui.scroll(c), 3)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l := v.pull_odds(kind)
	for i in range(l.size() - 1, -1, -1): if l[i] > 0: ui.line(q, D.RAR[i], Ui.pct(l[i]), D.RCOL[i].darkened(.12), 20, D.RCOL[i].darkened(.12))
	if g.cap:
		var w := ui.panel(c, 8, "card", Color("fff0c0"))
		ui.label(w, "앞으로 %d번 안에 %s 이상 확정!" % [v.pull_left(kind), D.RAR[g.top]], 20, Color("b04a10"), HORIZONTAL_ALIGNMENT_CENTER)
	elif kind == "relic": ui.label(c, "뽑을 때마다 값이 오릅니다. 가진 유물은 나오지 않습니다", 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var full: bool = kind in ["gear", "fine"] and v.space() < 1
	if full: ui.label(c, "가방과 창고가 가득 찼습니다", 20, Ui.BAD, HORIZONTAL_ALIGNMENT_CENTER)
	var r := ui.row(c, 8)
	for n in [1, 10] if kind != "relic" else [1]:
		var cost := v.pull_cost(kind, n)
		var b := ui.button(r, "%d번  %s" % [n, Stall.short(cost)], func(): go(n, false), n == 10 or kind == "relic", v.purse() < cost or kind in ["gear", "fine"] and v.space() < n, 24)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.icon = coin()
	if kind != "relic": ui.label(c, "10번은 한 번 값이 공짜! %s 하나는 꼭 나옵니다" % (D.RAR[g.ten] + " 이상"), 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	if kind == "gear" and v.save.ticket:
		var r2 := ui.row(c, 8)
		for n in [1, mini(10, v.save.ticket)] if v.save.ticket > 1 else [1]:
			var b := ui.button(r2, "뽑기권 %d장" % n, func(): go(n, true), n > 1 or v.save.ticket == 1, v.space() < n, 24)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.button(c, "연출 짧게 보기: %s" % ("켬" if v.save.opt.get("quick", false) else "끔"), func():
		v.save.opt.quick = not v.save.opt.get("quick", false)
		v.write()
		build(), false, false, 20).custom_minimum_size.y = 46
static var coin_: AtlasTexture
static func coin() -> AtlasTexture: # 단추 안의 금화
	if coin_: return coin_
	coin_ = AtlasTexture.new()
	coin_.atlas = Art.tex
	var r: Array = Atlas.AT["u_gold"]
	coin_.region = Rect2(r[0], r[1], r[2], r[3])
	return coin_

func go(n: int, free__: bool) -> void:
	var l := v.pull(kind, n, free__)
	if l.is_empty():
		ui.sfx.play("no")
		return build()
	free_ = free__
	if v.run: ui.act.emit("wear", null)
	play(l)
func play(l: Array) -> void: # 뽑은 것들을 보여 준다
	list = l
	shown = 0
	cut = -1
	turned = []
	for o in l: turned.append(-1.0)
	var r: int = l.reduce(func(a, o): return maxi(a, o.r), 0)
	climb = [r] if quick() else range(mini(r, 1), r + 1)
	hop = 0
	enter("charge")
	ui.sfx.play("gate")
func quick() -> bool: return v.save.opt.get("quick", false)
func best() -> int: return climb[-1]
func enter(s: String) -> void:
	st = s
	t = 0
	build()
func controls() -> void: # 연출 중에는 화면 전체가 단추다
	if st != "done":
		var c := Button.new()
		c.flat = true
		c.focus_mode = Control.FOCUS_NONE
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		c.set_meta("main", true)
		c.pressed.connect(tap, CONNECT_DEFERRED)
		add_child(c)
		var k := ui.button(self, "건너뛰기", skip, false, false, 24)
		k.size = Vector2(150, 56)
		k.position = Vector2(size.x - 166, 14)
		return
	var b := ui.row(self, 12)
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	b.size = Vector2(minf(size.x - 28, 860), 72)
	b.position = Vector2((size.x - b.size.x) / 2, size.y - (92 if not ui.tall else 170))
	var junk := list.filter(func(o): return o.k == "gear" and o.r < 3 and not v.run and v.find(o.it.id) and not v.safe(o.it)) # 레어까지는 한 번에 판다
	if junk.size() > 1: ui.button(b, "레어까지 %d개 팔기  +%s" % [junk.size(), Stall.short(junk.reduce(func(a, o): return a + v.value(o.it), 0))], func():
		for o in junk: v.sell(o.it.id, false)
		v.write()
		ui.sfx.play("coin")
		build(), false, false, 24)
	if list[0].k != "pet" or kind == "pet" and ui.now == "gacha":
		var n := list.size()
		var can: bool = (v.save.ticket >= n if free_ else v.purse() >= v.pull_cost(kind, n)) and (kind == "pet" or kind == "relic" or v.space() >= n)
		ui.button(b, "%d번 더  %s" % [n, "뽑기권" if free_ else Stall.short(v.pull_cost(kind, n))], func(): go(n, free_), false, not can, 24).custom_minimum_size = Vector2(190, 64)
	ui.button(b, "좋아요!", func():
		if ui.now != "gacha": return close.call()
		enter("idle"), true).custom_minimum_size = Vector2(190, 64)
func tap() -> void:
	match st:
		"charge":
			hop = climb.size() - 1
			pop()
		"card": if t > .35: after_card()
		"grid":
			if cut >= 0:
				if t > .3: cut = -1
			else: shown = list.size()
func skip() -> void:
	if st == "charge": wear()
	cut = -1
	for i in list.size(): if turned[i] < 0: turned[i] = clock
	shown = list.size()
	ui.sfx.play("jackpot" if best() >= 4 else "rare")
	enter("done")

# ---------- 흐름 ----------
var hops := .36        # 색 하나에 머무는 시간
func run() -> void:
	match st:
		"charge":
			var step := .34 if quick() else .5 + hop * .06
			if t > step:
				if hop < climb.size() - 1:
					hop += 1
					t = 0
					quake = maxf(quake, .2 + hop * .08)
					flash = .25 + .05 * hop
					ui.sfx.play("forge", .8 + .12 * hop)
					if climb[hop] >= 4: ui.sfx.play("thud", 1.3 - .08 * climb[hop])
					sprinkle(mid(), 10 + climb[hop] * 6, D.RCOL[climb[hop]], 420)
				elif t > step + (0.0 if best() < 4 or quick() else .55 if best() < 7 else 1.5): pop()
		"grid":
			if cut >= 0:
				if t > (1.1 if list[cut].r < 6 else 1.9): cut = -1
				return
			if shown >= list.size():
				for i in list.size(): if turned[i] < 0: turned[i] = clock
				if t > .5: enter("done")
				return
			if t > .15:
				t = 0
				turned[shown] = clock
				var o: Dictionary = list[shown]
				ui.sfx.play(["pick", "pick", "rare", "rare", "legend", "unique", "mythic", "mythic", "mythic"][o.r], 1.0 + shown * .03)
				sprinkle(spot(shown).get_center(), 6 + o.r * 5, D.RCOL[o.r], 260)
				if o.r >= 4 and not quick():
					cut = shown
					boom(o.r)
				shown += 1
func pop() -> void: # 캡슐이 열린다
	wear()
	boom(best())
	enter("card" if list.size() == 1 else "grid")
func wear() -> void: # 얻은 것을 몸에 반영한다
	for o in list: if o.k == "gear": ui.act.emit("bought", o.it)
	if list[0].k == "pet": ui.act.emit("hatched", null)
func after_card() -> void:
	turned[0] = clock
	enter("done")
func boom(r: int) -> void:
	flash = [.3, .35, .45, .6, .8, .95, 1.2, 1.5, 1.9][r]
	quake = [0.0, .1, .2, .35, .6, .8, 1.1, 1.4, 1.8][r]
	ui.sfx.play(["pick", "pick", "rare", "rare", "legend", "unique", "mythic", "mythic", "mythic"][r])
	if r >= 4: ui.sfx.play("jackpot", 1.0 if r < 7 else .8)
	if r >= 6: ui.sfx.play("boom", .7)
	sprinkle(mid(), 16 + r * r * 4, D.RCOL[r], 300 + r * 90)
func sprinkle(q: Vector2, n: int, c: Color, sp: float) -> void:
	for i in mini(n, 260 - bits.size()): bits.append([q, Vector2.from_angle(randf() * TAU) * sp * randf_range(.3, 1.3) - Vector2(0, sp * .4), [c, c.lightened(.4), Color("fff6d0"), Color.from_hsv(randf(), .5, 1)][randi() % 4], randf_range(.6, 1.5), randf_range(6, 14), "star" if randf() < .4 else ""])

# ---------- 그리기 ----------
func mid() -> Vector2: return size / 2 - Vector2(0, 20)
func spot(i: int) -> Rect2: # 여러 개일 때 카드 자리
	var n := list.size()
	var cols := (5 if n <= 10 else 10) if not ui.tall else (3 if n <= 12 else 5)
	var rows := ceili(float(n) / cols)
	var z := Vector2(minf((size.x - 40) / cols, 200), minf((size.y - (270 if not ui.tall else 420)) / rows, 230))
	var at := Vector2(size.x / 2 - z.x * cols / 2, (size.y - (60 if not ui.tall else 140)) / 2 - z.y * rows / 2 + 10)
	var last := n - (rows - 1) * cols
	var off := (cols - last) * z.x / 2 if i / cols == rows - 1 else 0.0
	return Rect2(at + Vector2(i % cols * z.x + off, i / cols * z.y), z).grow(-6)
static func pic(o: Dictionary) -> String: return Icon.of(o.it) if o.k == "gear" else "r_" + o.id if o.k == "relic" else "p_%s_0" % o.id
static func name_of(o: Dictionary) -> String: return o.it.n if o.k == "gear" else D.RELIC[o.id].n if o.k == "relic" else D.PET[o.id].n
func under(o: Dictionary) -> String: # 이름 밑의 한 줄
	if o.k == "gear": return "%s %s" % [D.rank(o.it), D.KIND_KO[o.it.kind] if o.it.slot == "weapon" else D.SLOT_KO[o.it.slot]]
	if o.k == "relic": return "%s 유물" % D.RAR[o.r]
	return "%s 펫" % D.RAR[o.r] if o.new else "골드 +%s" % Ui.num(o.gold) if o.has("gold") else "레벨 %d → %d!" % [o.was, o.lv]
func say(c: Control, s: String, at: Vector2, z: int, col: Color, w := 1400.0, out := 12) -> void:
	var f := Ui.LOGO if z > 40 and z != 48 else Ui.face(z)
	c.draw_string_outline(f, at - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_CENTER, w, z, out, Color(INK, col.a))
	c.draw_string(f, at - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_CENTER, w, z, col)
func rays(c: Control, q: Vector2, r: int, k: float) -> void: # 등급이 높을수록 촘촘하고 화려한 빛살
	var n := 8 + r * 2
	var far := size.length()
	for i in n:
		var a := i * TAU / n + clock * (.25 + r * .05)
		var col: Color = D.RCOL[r].lightened(.15) if r < 6 else Color.from_hsv(fmod(float(i) / n + clock * .2, 1), .55, 1)
		var w := PI / n * (.55 + .15 * sin(clock * 3 + i))
		c.draw_polygon(PackedVector2Array([q, q + Vector2.from_angle(a - w) * far, q + Vector2.from_angle(a + w) * far]), PackedColorArray([Color(col, .75 * k), Color(col, .05 * k), Color(col, .05 * k)]))
	if r >= 5: for i in 3: c.draw_arc(q, fmod(clock * 260 + i * 220, 660) + 60, 0, TAU, 64, Color(D.RCOL[r].lightened(.3), .5 * k * (1 - fmod(clock * 260 + i * 220, 660) / 660)), 10)
func _draw() -> void:
	# 벽: 사탕 줄무늬 천막과 조명
	var wall := Color("2c3a78")
	draw_rect(Rect2(Vector2.ZERO, size), wall)
	for i in int(size.x / 90) + 2: draw_colored_polygon(PackedVector2Array([Vector2(i * 90 - 40, 0), Vector2(i * 90 + 5, 0), Vector2(i * 90 - 60, size.y), Vector2(i * 90 - 105, size.y)]), Color("35468c"))
	for i in int(size.x / 64) + 1:
		var q := Vector2(i * 64 + 30, 74 + sin(i * .9) * 5)
		var on := int(clock * 3 + i) % 3 == 0
		if on: Art.fit(self, "glow", q, 60, Color([Color("ffe070"), Color("8af0c0"), Color("ff9ab8")][i % 3], .6))
		draw_circle(q, 7, INK)
		draw_circle(q, 5, [Color("ffe070"), Color("8af0c0"), Color("ff9ab8")][i % 3].darkened(0.0 if on else .35))
	if st != "idle": return
	# 커다란 뽑기 기계
	var m := Vector2((size.x - 452) / 2, size.y - 60) if not ui.tall else Vector2(size.x / 2, 590)
	draw_rect(Rect2(0, m.y - 6, size.x if ui.tall else size.x - 460, size.y - m.y + 6 if not ui.tall else 60.0), Color("5a3a78"))
	Art.fit(self, "glow", m - Vector2(0, 250), 620, Color(Color(D.GACHA[kind].c), .35 + .1 * sin(clock * 2)))
	Art.put(self, "shade", m, Vector2(8, 6), 0, Color(.1, 0, .1, .35))
	Art.put(self, "b_gacha", m + Vector2(sin(clock * 30) * 1.5 * float(fmod(clock, 3.2) > 2.8), 0), Vector2.ONE * 3.4)
	for i in 5: # 둘레를 도는 상품들
		var a := clock * .5 + i * TAU / 5
		var id: String = {"gear": ["i_o_sword", "i_windblade", "i_popcornhat", "i_a_armor", "i_kingboot"], "fine": ["i_o_sword", "i_a_armor", "i_o_helm", "i_steamboot", "i_windblade"], "pet": ["p_dough_0", "p_cosmos_0", "p_sphinx_0", "p_cookiegolem_0", "egg0"], "relic": ["r_rainbowcake", "r_diamondsugar", "r_grail", "r_pudding", "r_orb"]}[kind][i]
		if Art.has(id): Art.fit(self, id, m - Vector2(0, 250) + Vector2(cos(a) * 265, sin(a) * 120), 62 + 16 * sin(a))
	var s: String = SAY[int(clock / 4) % SAY.size()]
	var w := Ui.F11.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 44
	draw_style_box(Ui.skin("tip", 0), Rect2(m.x - w / 2, 156, w, 52))
	draw_string(Ui.F11, Vector2(m.x - w / 2, 191), s, HORIZONTAL_ALIGNMENT_CENTER, w, 24, Color("fff6ea"))

func show_() -> void:
	var c := front
	if st == "idle": return
	var r := best()
	var now_: int = climb[mini(hop, climb.size() - 1)]
	var jig := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * quake * 26
	c.draw_rect(Rect2(Vector2.ZERO, size), Color(.05, .03, .14, .9 if st == "charge" else .82))
	var q := mid() + jig
	if st == "charge":
		var k := clampf(t / .5, 0, 1)
		var col: Color = D.RCOL[now_]
		if now_ >= 3: rays(c, q, now_, .25 + .35 * k)
		if now_ >= 7: # 온 하늘에 별이 깔린다
			for i in 60: Art.fit(c, "star", Vector2(i * 197 % int(size.x), fmod(i * 131 + clock * (20 + i % 5 * 20), size.y)), 10 + i % 4 * 6, Color(1, 1, .85, .4 + .5 * absf(sin(clock * 3 + i))))
		if now_ >= 5 and int(clock * 14) % 5 == 0: for i in 2: bolt(c, q + Vector2(randf_range(-500, 500), -size.y / 2), q)
		Art.fit(c, "glow", q, 300 + now_ * 46 + sin(clock * 20) * 24, Color(col, .85))
		var drop := 1 - minf(1, t * 4) if hop == 0 else 0.0
		var wob := sin(clock * (22 + now_ * 3)) * (.05 + .02 * now_) * (.4 + k)
		var z := 7.0 + .35 * now_ + .5 * k
		Art.put(c, "cap%d" % now_, q - Vector2(0, drop * drop * 420), Vector2.ONE * z, wob)
		if now_ >= 4: for i in now_: # 금이 가고 빛이 샌다
			var a := i * 2.4 + 1
			var p := q + Vector2.from_angle(a) * 20
			c.draw_line(p, p + Vector2.from_angle(a + .4 * sin(i)) * (46 + 12 * k), Color(1, 1, .9), 5)
			c.draw_polygon(PackedVector2Array([p, p + Vector2.from_angle(a - .07) * 340 * k, p + Vector2.from_angle(a + .07) * 340 * k]), PackedColorArray([Color(1, 1, .85, .9), Color(col, 0), Color(col, 0)]))
		say(c, "두근" + "두근".repeat(mini(now_ / 2, 3)) + "…", q + Vector2(0, 190), 36, Color("fffaf0"))
	elif st == "card" or cut >= 0: big(c, list[maxi(cut, 0)], q)
	elif st in ["grid", "done"]:
		if list.size() == 1: big(c, list[0], q - Vector2(0, 30 if not ui.tall else 0))
		else:
			if r >= 3: rays(c, q, r, .16)
			for i in list.size(): card(c, i, jig * .4)
	for b in bits:
		if b[5]: Art.fit(c, b[5], b[0], b[4] * 2, Color(b[2], minf(1, b[3] * 3)))
		else: c.draw_rect(Rect2(b[0], Vector2.ONE * b[4]), Color(b[2], minf(1, b[3] * 3)))
	if flash > 0: c.draw_rect(Rect2(Vector2.ZERO, size), Color(Color.WHITE.lerp(D.RCOL[now_], .2), minf(1, flash)))
func bolt(c: Control, a: Vector2, b: Vector2) -> void:
	var p := PackedVector2Array([a])
	for i in range(1, 9): p.append(a.lerp(b, i / 9.0) + Vector2(randf_range(-40, 40), randf_range(-14, 14)))
	p.append(b)
	c.draw_polyline(p, Color(.8, .9, 1, .5), 14)
	c.draw_polyline(p, Color.WHITE, 5)
func big(c: Control, o: Dictionary, q: Vector2) -> void: # 하나를 화면 가득
	var r: int = o.r
	var col: Color = D.RCOL[r]
	rays(c, q, r, minf(1, .3 + r * .1))
	if r >= 6: # 무지개 고리와 쏟아지는 별
		for i in 7: c.draw_arc(q, 190 + i * 12 + sin(clock * 4) * 8, 0, TAU, 72, Color.from_hsv(i / 7.0, .6, 1, .75), 8)
		for i in 36: Art.fit(c, "star", Vector2(fmod(i * 211 + clock * 60, size.x), fmod(i * 97 + clock * (160 + i % 6 * 50), size.y)), 20, Color.from_hsv(fmod(i * .13, 1), .4, 1))
	if r >= 7 and int(clock * 12) % 7 == 0: bolt(c, Vector2(randf() * size.x, 0), q)
	var pop_ := 1 + maxf(0, .3 - t) * 5 if st != "done" else 1.0
	var up := absf(sin(clock * 3)) * 10
	Art.fit(c, "glow", q, 330 + r * 30, Color(col.lightened(.2), .9))
	if o.k == "pet": Art.put(c, "p_%s_%d" % [o.id, int(clock * 5) % 2], q + Vector2(0, 80 - up), Vector2.ONE * 7 * pop_)
	else: Art.fit(c, pic(o), q - Vector2(0, up), 190 * pop_)
	if r >= 2: say(c, SHOUT[r], q - Vector2(0, 196), 49 + r * 4, col.lightened(.35) if r < 6 else Color.from_hsv(fmod(clock * .5, 1), .35, 1), size.x, 18)
	say(c, name_of(o), q + Vector2(0, 170), 48, Color("fffaf0"), size.x, 16)
	say(c, under(o), q + Vector2(0, 212), 24, col.lightened(.65), size.x)
	if o.get("new"): Stall.tag(c, q + Vector2(120, -110), "NEW!", Color("ffe070"))
	if o.get("woke"): say(c, "시너지 %s 완성!" % D.COMBO[o.woke[0]].n, q + Vector2(0, 248), 24, Color("ffe070"), size.x)
func card(c: Control, i: int, jig: Vector2) -> void:
	var b := spot(i)
	b.position += jig
	var o: Dictionary = list[i]
	var col: Color = D.RCOL[o.r]
	if turned[i] < 0: # 아직 덮인 카드. 색이 살짝 샌다
		c.draw_style_box(Ui.skin("dark"), b)
		Art.fit(c, "glow", b.get_center(), 100, Color(col, .5 + .2 * sin(clock * 6 + i)))
		Art.fit(c, "cap%d" % mini(o.r, 2), b.get_center(), 66)
		return
	var k := clampf((clock - turned[i]) / .16, 0, 1)
	var z := b.size * Vector2(maxf(.05, absf(1 - 2 * k) if k < 1 else 1.0), 1)
	var f := Rect2(b.get_center() - z / 2, z)
	if o.r >= 3: Art.fit(c, "glow", b.get_center(), b.size.x * (1.5 + .1 * o.r + .1 * sin(clock * 4)), Color(col, .8))
	Cell.frame(c, f, col, o.r)
	if k < 1: return
	Art.fit(c, pic(o), b.get_center() - Vector2(0, 26), minf(b.size.x, b.size.y) * .5)
	var n := name_of(o)
	var wide := Ui.F9.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	if wide > b.size.x - 12: n = n.substr(0, int(n.length() * (b.size.x - 34) / wide)) + "…"
	say(c, n, Vector2(b.get_center().x, b.end.y - 36), 20, Color("fffaf0"), b.size.x + 40, 8)
	say(c, D.RAR[o.r] if o.k != "pet" or o.new else under(o), Vector2(b.get_center().x, b.end.y - 12), 20, col.lightened(.65), b.size.x + 40, 8)
	if o.get("new"): Stall.tag(c, Vector2(b.end.x - 34, b.position.y + 18), "NEW", Color("ffe070"))
