class_name Stall
extends Control
# 솜사탕 양의 가게: 진열장에서 물건을 골라 값표를 보고 산다. 던전의 떠돌이 가게와 마을 상점이 같이 쓴다
const INK := Color("4a2036")
const HI := ["어서 와! 막 구운 물건이야", "천천히 골라. 반값도 있어!", "모험가는 언제나 환영이야"]
const HI_TOWN := ["어서 와! 오늘 들어온 물건이야", "모험을 다녀오면 물건이 바뀌어", "필요 없는 장비는 내가 사 줄게"]
const THANKS := ["고마워! 잘 쓰면 좋겠다", "좋은 눈이야!", "헤헤, 또 와 줘!"]
const POOR := ["앗, 골드가 모자라…", "조금만 더 모아 올래?"]
const RARE := ["그건 정말 귀한 거야!", "나도 아끼던 물건인데…"]
const WARE := {"snack": ["솜사탕 컵케이크", "u_snack"], "box": ["두근두근 뽑기", "u_gacha"], "mats": ["재료 꾸러미", "u_pack"], "egg": ["펫의 알", "egg0"]}
var ui: Ui
var v: Vault
var pick := [-1, -1]   # [장비 칸, 물건 칸]
var words := ""
var mood := 0          # 0 평소 2 기쁨 3 시무룩
var mood_t := 0.0
var clock := 0.0
var sparks := []       # [자리, 속도, 색, 남은 시간]
var flies := []        # [그림, 떠난 자리, 흐른 시간]
var popped := {}       # 뽑기에서 나온 것
var pop_t := 0.0
var won := ""          # 산 뒤 한 줄
var won_col := Color.WHITE
# 자리
var L := Rect2()       # 주인
var C := Rect2()       # 진열장
var R := Rect2()       # 설명
var rows := [0.0, 0.0] # 선반의 높이
var top: Control       # 맨 위에 그리는 것

func _init(u: Ui) -> void:
	ui = u
	v = u.v
	words = (HI if v.run else HI_TOWN).pick_random()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
func _ready() -> void:
	resized.connect(build)
	build()
func _process(dt: float) -> void:
	clock += dt
	mood_t -= dt
	if mood_t <= 0: mood = 0
	if popped: pop_t += dt
	for s in sparks:
		s[1].y += 900 * dt
		s[0] += s[1] * dt
		s[3] -= dt
	sparks = sparks.filter(func(s): return s[3] > 0)
	for f in flies: f[2] += dt
	flies = flies.filter(func(f): return f[2] < .6)
	queue_redraw()
	if is_instance_valid(top): top.queue_redraw()

func speak(l: Array, m := 0) -> void:
	words = l.pick_random()
	mood = m
	mood_t = 2.2

func build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var s := size
	if ui.tall:
		L = Rect2(12, 96, s.x - 24, 260)
		C = Rect2(12, 372, s.x - 24, 416)
		R = Rect2(12, 802, s.x - 24, s.y - 802 - 14)
	else:
		var side := clampf(s.x * .25, 300, 380)
		L = Rect2(10, 100, side - 10, s.y - 100)
		R = Rect2(s.x - 372, 122, 356, s.y - 136)
		C = Rect2(side + 6, 138, R.position.x - side - 20, 490)
	rows = [C.position.y + 172, C.position.y + 352]
	if not ui.tall: rows = [C.position.y + 186, C.position.y + 404]
	var o := v.stand()
	# 위 줄: 돈과 나가기
	var h := ui.row(self, 12)
	h.position = Vector2(14, 12)
	h.size = Vector2(s.x - 28, 58)
	var pr := ui.row(ui.panel(h, 10, "card"), 8)
	if v.run: ui.label(pr, "미확정", 20, Ui.BAD).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ui.money(pr, v.run.gold if v.run else v.save.gold, v.run.mats if v.run else v.save.mats)
	if v.run: ui.label(pr, "확정 %s" % Ui.num(v.save.gold), 20, Ui.DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ui.gap(h)
	ui.helper(h, "sell")
	ui.button(h, "나가기", ui.leave_shop).custom_minimum_size.x = 120
	# 진열
	for i in o.shop.size(): good(0, i, o.shop.size())
	for i in o.wares.size(): good(1, i, o.wares.size())
	# 진열장 아래(세로는 주인 옆) 단추
	var b := ui.row(self, 10)
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	if ui.tall:
		b.position = Vector2(300, 288)
		b.size = Vector2(s.x - 316, 56)
	else:
		b.position = Vector2(C.position.x, C.end.y + 14)
		b.size = Vector2(C.size.x, 56)
	var rc := v.restock_cost()
	ui.button(b, "다시 진열  %s" % Ui.num(rc), func():
		if v.restock():
			pick = [-1, -1]
			won = ""
			speak(["짜잔! 새 물건이야", "아껴 둔 걸 꺼냈어!"], 2)
			ui.sfx.play("coin")
			burst(C.get_center(), 26)
			build(), false, v.purse() < rc, 20).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not v.run: ui.button(b, "내 장비 팔기", func():
		ui.pick = -1
		ui.gear(ui.back, "bag"), false, false, 20).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# 설명
	var p := ui.panel(self, 18, "card")
	p.position = R.position
	p.size = R.size
	paper(ui.col(p, 8))
	top = Control.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.draw.connect(over)
	add_child(top)
	if popped: unwrap()
	if ui.pad: ui.focus.call_deferred(-1)

func spot(r: int, i: int, n: int) -> Vector2: # 물건이 놓인 자리 (밑면 가운데)
	var w := C.size.x - 24
	return Vector2(C.position.x + 12 + w * (i + .5) / n, rows[r])
func name_of(w: Dictionary) -> String: return D.RELIC[w.id].n if w.k == "relic" else WARE[w.k][0]
func pic_of(w: Dictionary) -> String: return "r_" + w.id if w.k == "relic" else WARE[w.k][1]

func good(r: int, i: int, n: int) -> void: # 선반 위 물건 하나. 값표까지 통째로 누를 수 있다
	var o := v.stand()
	var it: Dictionary = o.shop[i] if r == 0 else o.wares[i]
	var left: bool = not it.is_empty() if r == 0 else it.n > 0
	var cost := 0 if not left else v.price(it) if r == 0 else v.ware_cost(it)
	var gain := 0
	if left and r == 0 and v.better(it, v.kit(), Vault.power(v.stats())): gain = Vault.power(v.stats(it)) - Vault.power(v.stats())
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.disabled = not left
	var w := minf((C.size.x - 24) / n, 150)
	b.size = Vector2(w, 176)
	b.position = spot(r, i, n) - Vector2(w / 2, 126)
	var poor := cost > v.purse()
	var col: Color = Color("c8b0a8") if not left else D.tint(it) if r == 0 else D.RCOL[D.RELIC[it.id].r] if it.k == "relic" else Color("ff9ab8")
	var id := "" if not left else Icon.of(it) if r == 0 else pic_of(it)
	b.draw.connect(func():
		var m := Vector2(w / 2, 126)
		var sel: bool = pick[r] == i
		if sel: b.draw_rect(Rect2(2, 6, w - 4, 168), Color(1, .95, .6, .32))
		# 방석
		b.draw_colored_polygon(PackedVector2Array([m + Vector2(-46, 0), m + Vector2(-37, -20), m + Vector2(37, -20), m + Vector2(46, 0)]), INK)
		b.draw_colored_polygon(PackedVector2Array([m + Vector2(-41, -3), m + Vector2(-34, -17), m + Vector2(34, -17), m + Vector2(41, -3)]), col)
		b.draw_rect(Rect2(m + Vector2(-33, -17), Vector2(66, 4)), col.lightened(.4))
		if left:
			var up := absf(sin(clock * 3.4)) * 7 if sel else 0.0
			var hot: bool = r == 0 and it.r >= 3 or r == 1 and it.k == "relic" and D.RELIC[it.id].r >= 3
			if hot:
				for k in 8: # 귀한 것은 빛살이 돈다
					var a := k * TAU / 8 + clock * .5
					b.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -60), m + Vector2(0, -60) + Vector2.from_angle(a - .12) * 60, m + Vector2(0, -60) + Vector2.from_angle(a + .12) * 60]), Color(col, .38))
				Art.fit(b, "glow", m + Vector2(0, -60), 70, Color(col, .7))
			Art.fit(b, id, m + Vector2(0, -60 - up), 96)
			if r == 1 and it.n > 1: tag(b, m + Vector2(30, -26), "×%d" % it.n, Color.WHITE)
			if gain: # 입으면 강해진다
				tag(b, m + Vector2(-10, -112), "▲" + short(gain), Color("7af08a"))
		else:
			b.draw_set_transform(m + Vector2(0, -44), -.12)
			b.draw_rect(Rect2(-36, -16, 72, 32), INK)
			b.draw_rect(Rect2(-33, -13, 66, 26), Color("e8dcd8"))
			b.draw_string(Ui.F9, Vector2(-33, 8), "품절", HORIZONTAL_ALIGNMENT_CENTER, 66, 20, Color("a0606c"))
			b.draw_set_transform(Vector2.ZERO)
			return
		# 끈에 매달린 값표
		var t := Ui.num(cost)
		var tw := maxf(74, Ui.F9.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 40)
		b.draw_line(m + Vector2(0, 4), m + Vector2(0, 20), INK, 2)
		var half: bool = r == 0 and o.sale == i
		b.draw_rect(Rect2(m + Vector2(-tw / 2, 18), Vector2(tw, 30)), INK)
		b.draw_rect(Rect2(m + Vector2(-tw / 2 + 3, 21), Vector2(tw - 6, 24)), Color("ffd84a") if half else Color("fffaf0"))
		Art.fit(b, "u_gold", m + Vector2(-tw / 2 + 17, 33), 24)
		b.draw_string(Ui.F9, m + Vector2(-tw / 2 + 30, 41), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("d8203c") if poor else Color("4a2036"))
		if half: # 반값 딱지
			var q := m + Vector2(32, -92)
			var star := PackedVector2Array()
			for k in 20: star.append(q + Vector2.from_angle(k * TAU / 20 + clock * .4) * (27 if k % 2 else 22))
			b.draw_colored_polygon(star, Color("e8204a"))
			b.draw_string(Ui.F9, q + Vector2(-26, 8), "반값", HORIZONTAL_ALIGNMENT_CENTER, 52, 20, Color.WHITE))
	b.pressed.connect(func():
		pick = [-1, -1]
		pick[r] = i
		won = ""
		ui.sfx.play("tap")
		var fine: bool = r == 0 and it.r >= 3 or r == 1 and it.k == "relic" and D.RELIC[it.id].r >= 3
		if poor: speak(POOR, 3)
		elif fine: speak(RARE, 2)
		elif r == 0 and o.sale == i: speak(["그건 오늘만 반값!"], 2)
		elif gain: speak(["너한테 딱이야!", "입으면 훨씬 세지겠는걸"], 2)
		elif r == 1 and it.k == "box": speak(["뭐가 나올지 나도 몰라!"], 2)
		build(), CONNECT_DEFERRED)
	b.set_meta("good", true)
	add_child(b)
	if left: # 움직이는 것만 다시 그린다
		var tm := b.create_tween().set_loops()
		tm.tween_callback(b.queue_redraw).set_delay(.04)
static func short(n: int) -> String: return Ui.num(n) if n < 10000 else "%.1f만" % (n / 10000.0) if n < 1000000 else Ui.num(n)
static func tag(b: CanvasItem, q: Vector2, t: String, c: Color) -> void:
	b.draw_string_outline(Ui.F9, q + Vector2(-60, 8), t, HORIZONTAL_ALIGNMENT_CENTER, 120, 20, 8, INK)
	b.draw_string(Ui.F9, q + Vector2(-60, 8), t, HORIZONTAL_ALIGNMENT_CENTER, 120, 20, c)

func paper(d: VBoxContainer) -> void: # 고른 물건의 설명과 사기 단추
	var o := v.stand()
	var mid := HORIZONTAL_ALIGNMENT_CENTER
	var it := {}
	if pick[0] >= 0: it = o.shop[pick[0]]
	elif pick[1] >= 0 and o.wares[pick[1]].n > 0: it = o.wares[pick[1]]
	if it.is_empty():
		pick = [-1, -1]
		if won:
			ui.label(d, won, 24, won_col, mid, true)
			ui.rule(d)
		var s := ui.col(ui.scroll(d), 6)
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ui.label(s, "물건을 눌러 살펴보세요", 24, Ui.ROSE, mid, true)
		ui.label(s, "여기서 산 장비도 보스를 잡아야 내 것이 됩니다. 유물은 바로 힘을 냅니다." if v.run else "산 물건은 바로 내 것입니다. 모험을 다녀오면 물건이 새로 들어옵니다.", 20, Ui.DIM, mid, true)
		ui.rule(s)
		ui.label(s, "진열 장비가 나올 확률", 20, Ui.ROSE)
		odds(s, Loot.odds("shop", v.run.tier if v.run else v.save.tier, v.stats().luck, 0))
		return
	var s := ui.col(ui.scroll(d), 5)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cost := 0
	if pick[0] >= 0:
		cost = v.price(it)
		ui.info(s, it, v.stats())
	else:
		cost = v.ware_cost(it)
		if it.k == "relic": ui.relic_info(s, it.id)
		else:
			var ic := Icon.make(WARE[it.k][1], 120, Color.WHITE, Color(1, .8, .4, .5))
			ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			s.add_child(ic)
			ui.label(s, WARE[it.k][0], 24, Ui.ROSE, mid, true).add_theme_font_override("font", Ui.B11)
			ui.rich(s, {"snack": "먹는 즉시 생명력 %d%% 회복" % (20 if v.run and v.run.tier >= 5 else 40), "box": "무엇이 나올지 모르는 장비 1개.\n뽑을 때마다 값이 오릅니다.", "mats": "대장간에서 쓰는 재료 10개", "egg": "펫 목장에서 깨우면 새 친구가 나옵니다"}[it.k])
			if it.k == "box":
				ui.rule(s)
				odds(s, Loot.odds("chest", v.run.tier if v.run else v.save.tier, v.stats().luck, 0))
			if it.k == "snack" and v.run and v.run.hp >= v.stats().hp - 1: ui.label(s, "지금은 배가 부릅니다", 20, Ui.DIM, mid)
	var full: bool = not v.run and v.save.items.size() >= v.pocket() and (pick[0] >= 0 or it.k == "box")
	if full: ui.label(d, "가방이 가득 찼습니다", 20, Ui.BAD, mid)
	var off: bool = full or v.purse() < cost or it.get("k", "") == "snack" and v.run and v.run.hp >= v.stats().hp - 1
	ui.button(d, "%s  %s 골드" % ["뽑기" if it.get("k", "") == "box" else "사기", Ui.num(cost)], purchase, true, off, 24)
func odds(to: Node, l: Array) -> void:
	for i in range(l.size() - 1, -1, -1): if l[i] > 0: ui.line(to, D.RAR[i], ui.pct(l[i]), D.RCOL[i].darkened(.12), 20, D.RCOL[i].darkened(.12))

func purchase() -> void:
	var o := v.stand()
	var r := 0 if pick[0] >= 0 else 1
	var i: int = pick[r]
	if i < 0: return
	var at := spot(r, i, (o.shop if r == 0 else o.wares).size()) - Vector2(0, 52)
	var it: Dictionary = o.shop[i] if r == 0 else o.wares[i]
	var id := Icon.of(it) if r == 0 else pic_of(it)
	var got := {}
	if r == 0:
		if not v.buy(i): return
		got = it
	else:
		var w := v.buy_ware(i)
		if w.is_empty(): return
		match w.k:
			"box": popped = w.it
			"relic": cheer("%s 획득!" % D.RELIC[w.id].n + (" 시너지 %s 완성!" % D.COMBO[w.woke[0]].n if w.woke else ""), D.RCOL[D.RELIC[w.id].r].darkened(.15))
			"snack": cheer("냠냠! 생명력을 채웠습니다", Ui.GOOD)
			"mats": cheer("재료 10개를 얻었습니다", Ui.JADE)
			"egg": cheer("알을 얻었습니다. 펫 목장에서 깨워 주세요", Ui.JADE)
	ui.sfx.play("coin")
	flies.append([id, at, 0.0])
	burst(at, 16)
	speak(THANKS, 2)
	if r == 0: pick = [-1, -1]
	if popped:
		pop_t = 0
		ui.sfx.play("gate")
	elif got: worn(got)
	if v.run: ui.act.emit("wear", null)
	build()
func worn(it: Dictionary) -> void: # 산 장비가 더 강하면 바로 입는다
	var n := Vault.power(v.stats())
	ui.act.emit("bought", it)
	n = Vault.power(v.stats()) - n
	cheer("%s 착용! 전투력 ▲ %s" % [it.n, Ui.num(n)] if n > 0 else "%s 획득! 가방에 넣었습니다" % it.n, Ui.GOOD if n > 0 else D.tint(it).darkened(.15))
func cheer(t: String, c: Color) -> void:
	won = t
	won_col = c
func burst(q: Vector2, n: int) -> void:
	for i in n: sparks.append([q, Vector2(randf_range(-260, 260), randf_range(-460, -120)), [Color("ffd23f"), Color("ff8ab8"), Color("8ae0ff"), Color("fff6ea")].pick_random(), randf_range(.5, .9)])

func unwrap() -> void: # 뽑기 결과: 캡슐이 흔들리다 열린다
	var c := Button.new()
	c.flat = true
	c.focus_mode = Control.FOCUS_NONE
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.set_meta("main", true)
	c.pressed.connect(func():
		if pop_t < 1.1:
			pop_t = 1.1
			return
		if popped.is_empty(): return
		var it := popped
		popped = {}
		worn(it)
		build(), CONNECT_DEFERRED)
	add_child(c)
	move_child(top, -1)
var rang := false
func over() -> void: # 맨 위: 날아가는 물건, 금화, 뽑기 연출
	for f in flies:
		var u: float = f[2] / .6
		var q: Vector2 = f[1].lerp(Vector2(140, 40), u * u) - Vector2(0, sin(u * PI) * 110)
		Art.fit(top, f[0], q, 72 * (1 - u * .6))
	for s in sparks: top.draw_rect(Rect2(s[0].round() - Vector2(4, 4), Vector2(8, 8)), Color(s[2], minf(1, s[3] * 4)))
	if popped.is_empty():
		rang = false
		return
	top.draw_rect(Rect2(Vector2.ZERO, size), Color(.2, .06, .18, .82))
	var m := size / 2 - Vector2(0, 30)
	var col := D.tint(popped)
	if pop_t < 1.1: # 등급 색이 새어 나오며 흔들린다
		var k := pop_t / 1.1
		Art.fit(top, "glow", m, 200 + k * 160, Color(col, k))
		Art.fit(top, "u_gacha", m + Vector2(sin(pop_t * 50) * (3 + k * 12), 0), 192)
		return
	if not rang:
		rang = true
		ui.sfx.play("jackpot" if popped.r >= 3 else "rare")
		burst(m, 30 + popped.r * 20)
	for k in 14:
		var a := k * TAU / 14 + clock * .4
		top.draw_colored_polygon(PackedVector2Array([m, m + Vector2.from_angle(a - .1) * 1500, m + Vector2.from_angle(a + .1) * 1500]), Color(col, .16 + .05 * popped.r))
	var z := 144.0 * (1 + maxf(0, 1.35 - pop_t) * 2)
	Cell.frame(top, Rect2(m - Vector2(z, z) / 2, Vector2(z, z)), col, popped.r)
	Art.fit(top, Icon.of(popped), m, 120 if z < 146 else z * .8)
	for l in [[popped.n, 128, 36, col.lightened(.25)], ["%s %s" % [D.rank(popped), D.KIND_KO[popped.kind] if popped.slot == "weapon" else D.SLOT_KO[popped.slot]], 170, 24, Color("fff6ea")], ["눌러서 받기", 230, 24, Color(1, .95, .85, .5 + .5 * absf(sin(clock * 3)))]]:
		top.draw_string_outline(Ui.BIG, Vector2(0, m.y + l[1]), l[0], HORIZONTAL_ALIGNMENT_CENTER, size.x, l[2], 10, INK)
		top.draw_string(Ui.BIG, Vector2(0, m.y + l[1]), l[0], HORIZONTAL_ALIGNMENT_CENTER, size.x, l[2], l[3])

func _draw() -> void: # 천막 안: 줄무늬 천, 마루, 주인, 진열장
	var s := size
	for x in int(s.x / 80) + 1: draw_rect(Rect2(x * 80, 0, 80, s.y), Color("7a3f66") if x % 2 else Color("8a4a72"))
	var fl := s.y - 96 if not ui.tall else L.end.y - 30
	draw_rect(Rect2(0, fl, s.x, s.y - fl), Color("5e3048"))
	for y in int((s.y - fl) / 32) + 1:
		draw_rect(Rect2(0, fl + y * 32, s.x, 3), Color("4a2036"))
		for x in int(s.x / 180) + 2: draw_rect(Rect2(x * 180 - (y % 2) * 90, fl + y * 32, 3, 32), Color("4a2036"))
	# 꼬마전구
	var px := Vector2(0, 118)
	for i in int(s.x / 46) + 2:
		var q := Vector2(i * 46, 112 + sin(i * .9) * 8)
		draw_line(px, q, Color("3a1830"), 2)
		px = q
		var on := fmod(clock * 1.4 + i * .5, 2) < 1.2
		draw_circle(q + Vector2(0, 7), 9, Color(INK))
		draw_circle(q + Vector2(0, 7), 6, [Color("ffd84a"), Color("ff8ab8"), Color("8ae0ff"), Color("9af0a0")][i % 4] * (1.0 if on else .6))
	keeper()
	cabinet()
	# 차양: 맨 위를 덮는다
	var w := 64.0
	for i in int(s.x / w) + 1:
		var c := Color("ff6a8c") if i % 2 else Color("fff6ea")
		draw_circle(Vector2(i * w + w / 2, 76), w / 2 + 3, INK)
		draw_circle(Vector2(i * w + w / 2, 76), w / 2 - 1, c)
		draw_rect(Rect2(i * w, 0, w, 76), c)
		draw_rect(Rect2(i * w, 66, w, 10), c.darkened(.12))
func keeper() -> void:
	var z := 4.0 if not ui.tall else 3.0
	var foot := Vector2(L.get_center().x if not ui.tall else L.position.x + 134, s_floor())
	var i := mood if mood else 1 if fmod(clock, 3.3) < .14 else 0
	var hop := absf(sin(clock * 9)) * 12 if mood == 2 else sin(clock * 2) * 2
	Art.put(self, "sheep%d" % i, foot - Vector2(0, hop), Vector2(z, z * (1 + sin(clock * 2) * .008)))
	# 계산대
	var top_ := s_floor() - (26 if not ui.tall else 18)
	var cw := L.size.x + 10 if not ui.tall else 268.0
	var ch := size.y - top_ if not ui.tall else 64.0
	draw_rect(Rect2(0, top_, cw + 4, ch), INK)
	draw_rect(Rect2(0, top_ + 4, cw, 18), Color("ffe0a8"))
	draw_rect(Rect2(0, top_ + 22, cw, ch - 26), Color("c88850"))
	for x in int(cw / 44) + 1: if x * 44 < cw - 8: draw_rect(Rect2(x * 44 + 6, top_ + 30, 4, ch - 40), Color("a8683a"))
	if not ui.tall:
		Art.put(self, "jar0", Vector2(L.position.x + 34, top_ + 12), Vector2(3, 3))
		Art.put(self, "jar1", Vector2(L.end.x - 40, top_ + 12), Vector2(3, 3))
		var o := v.stand() # 계산대 앞의 칠판: 오늘의 반값
		var it: Dictionary = o.shop[o.sale] if o.sale >= 0 and o.sale < o.shop.size() else {}
		var k := Rect2(L.position.x + 22, top_ + 42, L.size.x - 44, 78)
		draw_rect(k.grow(5), INK)
		draw_rect(k.grow(2), Color("e0a060"))
		draw_rect(k, Color("2f4a44"))
		draw_string(Ui.F9, k.position + Vector2(0, 30), "오늘의 반값", HORIZONTAL_ALIGNMENT_CENTER, k.size.x, 20, Color("ffd84a"))
		draw_string(Ui.F9, k.position + Vector2(8, 62), it.n if it else "다 팔렸어요!", HORIZONTAL_ALIGNMENT_CENTER, k.size.x - 16, 20, Color("f4fff8"))
	# 말풍선
	var b := Rect2(L.position.x + 6, 142, L.size.x - 12, 84) if not ui.tall else Rect2(290, 124, size.x - 306, 88)
	var tail := Vector2(b.get_center().x + 20, b.end.y) if not ui.tall else Vector2(b.position.x, b.get_center().y)
	draw_style_box(Ui.skin("card", 0), b)
	if ui.tall: draw_colored_polygon(PackedVector2Array([tail + Vector2(6, -12), tail + Vector2(-20, 14), tail + Vector2(6, 12)]), Color("fff6ea"))
	else: draw_colored_polygon(PackedVector2Array([tail + Vector2(-14, -7), tail + Vector2(-26, 20), tail + Vector2(10, -7)]), Color("fff6ea"))
	draw_multiline_string(Ui.F9, b.position + Vector2(14, 34), Ui.whole(words), HORIZONTAL_ALIGNMENT_CENTER, b.size.x - 28, 20, 2, Color("5a2a44"))
func s_floor() -> float: return size.y - 130 if not ui.tall else L.end.y - 14
func cabinet() -> void:
	var wood := Color("b8743c")
	draw_rect(C.grow(5), INK)
	draw_rect(C, wood)
	draw_rect(Rect2(C.position, Vector2(C.size.x, 6)), Color("e0a060"))
	draw_rect(Rect2(C.position + Vector2(12, 30), C.size - Vector2(24, 44)), Color("5a2f3e"))
	for x in int((C.size.x - 24) / 36): if x % 2: draw_rect(Rect2(C.position.x + 12 + x * 36, C.position.y + 30, 36, C.size.y - 44), Color("643646"))
	var plate := Rect2(C.get_center().x - 168, C.position.y - 12, 336, 44)
	draw_rect(plate.grow(4), INK)
	draw_rect(plate, Color("ff7aa0"))
	draw_rect(Rect2(plate.position, Vector2(plate.size.x, 5)), Color("ffb0c8"))
	var t := "솜사탕 양의 떠돌이 가게" if v.run else "솜사탕 양의 상점"
	draw_string_outline(Ui.F11, plate.position + Vector2(0, 32), t, HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, 24, 8, Color("a01c50"))
	draw_string(Ui.F11, plate.position + Vector2(0, 32), t, HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, 24, Color.WHITE)
	for y in rows: # 선반
		draw_rect(Rect2(C.position.x + 4, y - 3, C.size.x - 8, 18), INK)
		draw_rect(Rect2(C.position.x + 6, y, C.size.x - 12, 12), Color("e0a060"))
		draw_rect(Rect2(C.position.x + 6, y, C.size.x - 12, 4), Color("ffcf90"))
	Art.put(self, "lantern0", Vector2(C.position.x + 26, C.position.y + 62), Vector2(2, 2))
	Art.put(self, "lantern1", Vector2(C.end.x - 26, C.position.y + 62), Vector2(2, 2))
