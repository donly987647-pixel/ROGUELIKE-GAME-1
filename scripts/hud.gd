class_name Hud
extends Control
# 전투 중 계기판과 터치 조작
signal map
signal pause
signal bag
signal relic(id: String)
var a: Arena
var v: Vault
var touch := false
var tall := false        # 세로 화면
var tap_t := 0           # 짧게 톡 누른 것인지
var tap_p := Vector2.ZERO
var stick := -1          # 이동 손가락
var stick0 := Vector2.ZERO
var stick1 := Vector2.ZERO
var held := {}           # 손가락 → 단추
var lag := 1.0           # 뒤따라 줄어드는 생명력
var blag := 1.0
var toasts := []
var banner := []         # [큰 글, 작은 글, 남은 시간, 그림, 빛깔]
var xp_show := 0.0       # 막대가 뒤따라 차오른다
var xp_was := -1         # 지난번 레벨과 경험
var lv_show := 0
var xp_pop := 0.0
var lv_pop := 0.0
var jack := []           # 전설 이상 획득 [아이템, 남은 시간]
var gold_pop := 0.0
var gold_was := 0
var ui: Ui
var intro := 0.0         # 보스 등장 연출
var card := 9.0          # 방 이름표가 나온 뒤 지난 시간
var ping := {}           # 기술 → 다시 쓸 수 있게 된 뒤 지난 시간
var was := {}
const FEST := ["축제다! 오늘은 다 같이 놀자!", "왕국을 구해 줘서 고마워요!", "케이크 먹고 가!", "보스들도 사과하러 왔대요", "불꽃놀이 좀 봐!"]
const FULL := ["gear", "wear", "codex", "shop", "gacha", "join", "ranch", "dojo", "board", "drops", "help"] # 화면을 다 덮는 메뉴
var bump := {}           # 방금 얻은 유물 → 남은 시간
const INK := Color("1f1830")
const CREAM := Color("f9f0de")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func note(o: Dictionary) -> void: # 왼쪽에 쌓이는 카드 하나
	o.merge({"s": "", "r": -1, "t": 0.0, "all": 4.0, "tag": [], "big": true, "y": shore()})
	toasts.push_front(o)
	if toasts.size() > (3 if touch and not tall else 4): toasts.pop_back()
func shore() -> float: # 카드가 쌓이기 시작하는 높이. 주인공이 왼쪽 아래에 있으면 위로 비켜 준다
	var at := a.to_screen(a.hero.p, .6) if a.hero else Vector2.INF
	return size.y * .53 if touch or at.x < 540 and at.y > size.y * .55 else size.y - 100
func gift(id: String) -> void: note({"ic": "r_" + id, "n": D.RELIC[id].n, "s": D.RAR[D.RELIC[id].r] + " 유물", "c": D.RCOL[D.RELIC[id].r], "r": D.RELIC[id].r})
func toast(it: Dictionary, up: bool, gain := 0) -> void: # gain: 자동으로 입어 오른 전투력
	var same := 0 if it.r > 7 else v.like(it) # 같은 장비가 모이고 있으면 알려 준다
	note({"ic": Icon.of(it), "n": it.n, "s": "%s · 품질 %s" % [D.rank(it), D.QUAL[D.q(it)][0]], "c": D.tint(it), "r": it.r, "big": it.r >= 3 or gain > 0, "all": 5.0 if gain else 4.0 if it.r >= 3 else 2.6,
		"tag": ["착용 ▲" + Ui.num(gain), Notice.GREEN] if gain else ["더 강함 ▲", Notice.BLUE] if up else ["합성 준비!", Color("d86a00")] if same >= D.JOIN[it.r] else ["합성 %d/%d" % [same, D.JOIN[it.r]], Color("b08a60")] if same > 1 else []})
func junk(it: Dictionary, n: int) -> void: # 자동 정리. 잇달아 팔면 한 장에 더한다
	for o in toasts: if o.has("sold") and o.t < o.all - .3:
		o.sold[0] += 1
		o.sold[1] += n
		o.n = "장비 %d개 정리" % o.sold[0]
		o.tag = ["골드 +" + Ui.num(o.sold[1]), Notice.GOLD]
		o.t = .29
		return
	note({"ic": "u_gold", "n": it.n + " 정리", "c": Color("e0a838"), "big": false, "all": 2.6, "tag": ["골드 +" + Ui.num(n), Notice.GOLD], "sold": [1, n]})
func level_up(n: int) -> void:
	lv_pop = 1.0
	note({"ic": "u_xp", "n": "레벨 %d 달성!" % v.save.level, "s": "공격력 +%s%% · 생명력 +%s%% · 점수 %d점" % [("%.1f" % (D.GROWN.atkp * n)).trim_suffix(".0"), ("%.1f" % (D.GROWN.hpp * n)).trim_suffix(".0"), n], "c": Notice.BLUE, "all": 5.0})
func say(t: String, s: String, ic := "", c := Color("2aa09a")) -> void: banner = [t, s, 2.4, ic, c]
func wow(it: Dictionary) -> void: # 멈춘 동안만 화면을 가린다
	var t := a.hush + .1 if a.hush > 0 else 2.0
	jack = [it, t, t]

func buttons() -> Dictionary: # 이름 → [가운데, 반지름]
	var s := size - Vector2(0, 60 if tall else 0)
	if touch and a.home: return {"atk": [s + Vector2(-124, -124), 80.0], "dash": [s + Vector2(-276, -84), 56.0]}
	if touch: return {"atk": [s + Vector2(-134, -132), 80.0], "dash": [s + Vector2(-298, -92), 60.0], "s1": [s + Vector2(-274, -226), 53.0], "s2": [s + Vector2(-152, -306), 53.0], "ult": [s + Vector2(-392, -190), 50.0]}
	var c := Vector2(s.x / 2, size.y - 50)
	if a.home: return {}
	return {"atk": [c + Vector2(-152, 0), 34.0], "dash": [c + Vector2(-76, 0), 34.0], "s1": [c, 34.0], "s2": [c + Vector2(76, 0), 34.0], "ult": [c + Vector2(152, 0), 34.0]}
func corner() -> Dictionary: # 오른쪽 위 단추: 멈춤, 가방
	var z := 66.0 if touch else 56.0
	var o := {}
	for k in ["pause", "bag"]: o[k] = Rect2(size.x - (o.size() + 1) * (z + 10) - 4, 14, z, z)
	return o

func purse() -> Rect2: # 맨 윗줄: 이번 모험에서 번 것
	var w := 204.0 if tall else 244.0
	return Rect2(corner().bag.position.x - w - 8, 14, w, 64)
var map_of: Plan            # 지금 그려 둔 방
var chart: ImageTexture
var map_r := Rect2()
func minimap() -> void: # 방의 생김새와 적, 문의 자리
	var z := 4.0 if tall or touch else 5.0 # 바닥 한 칸의 크기
	var h: Vector2 = a.plan.half + Vector2(1, 1)
	z = minf(z, (176 if tall or touch else 216) / h.x / 2) # 넓은 방이라고 지도가 화면을 더 가리지 않게
	if map_of != a.plan: # 방마다 한 번만 그려 둔다
		map_of = a.plan
		var m := Image.create(ceili(h.x * 4), ceili(h.y * 4), false, Image.FORMAT_RGBA8)
		for y in m.get_height(): for x in m.get_width():
			var q := Vector2(x + .5, y + .5) / 2 - h
			var d := a.plan.ground(q)
			if d > -.5: m.set_pixel(x, y, Color("f9f0de") if d < .3 else Color("7cc4f0") if a.plan.pits and a.plan.deep(q) < 0 else Color("b8a48c"))
		chart = ImageTexture.create_from_image(m)
	var top: float = 152 if tall else corner().bag.end.y + 10
	map_r = Rect2(size.x - 14 - h.x * 2 * z - 12, top, h.x * 2 * z + 12, h.y * 2 * z + 12)
	var veil := 1.0 # 문이나 주인공이 뒤에 있으면 옅어진다
	for q in a.gates.map(func(g): return g[1]) + [a.hero.p]: if map_r.grow(44).has_point(a.to_screen(q, .5)): veil = .35
	draw_style_box(Ui.skin("dark", 0, Color(1, 1, 1, .8 * veil)), map_r)
	var c := map_r.get_center()
	draw_texture_rect(chart, Rect2(c - h * z, h * 2 * z), false, Color(1, 1, 1, .85 * veil))
	var dot := func(p: Vector2, s: float, col: Color):
		p = (c + p.clamp(-h, h) * z).round()
		draw_rect(Rect2(p - Vector2(s, s) / 2 - Vector2(2, 2), Vector2(s + 4, s + 4)), Color(INK, veil))
		draw_rect(Rect2(p - Vector2(s, s) / 2, Vector2(s, s)), Color(col, maxf(veil, .6)))
	if a.thing and not a.thing_used: dot.call(Vector2(0, -1.5), 8, Color("c080ff"))
	for o in a.drops: if o.get("it") and o.it.r >= 4: dot.call(o.p, 6, D.RCOL[o.it.r])
	for g in a.gates: dot.call(g[1], 10, Color("ffe070"))
	for f in a.foes: if f.born <= 0: dot.call(f.p, 14 if f.boss else 8 if f.elite else 4, Color("ffe070") if f == a.thief else Color("ffb030") if f.elite and not f.boss else Color("ff4060"))
	dot.call(a.hero.p, 8, Color("58e070") if fmod(a.clock, .8) < .6 else Color.WHITE)

func shelf() -> Dictionary: # 가진 유물 → 자리
	var o := {}
	var q := Vector2(14, 170 if tall else 106) # 세로에서는 막 이름이 한 줄을 더 쓴다
	if v.run and not a.home: for id in v.run.relics:
		o[id] = Rect2(q, Vector2(52, 52))
		q.x += 56
		if q.x > 340: q = Vector2(14, q.y + 56)
	return o
func pick_relic(p: Vector2) -> bool:
	for id in shelf(): if shelf()[id].grow(2).has_point(p):
		get_viewport().set_input_as_handled()
		relic.emit(id)
		return true
	return false

func dock() -> Dictionary: # 마을의 바로 가기 줄: 건물 이름 → 자리. 넓으면 맨 윗줄 가운데, 좁으면 그 아랫줄
	var o := {}
	if not a.home: return o
	var left := 444.0
	var right: float = corner().bag.position.x - 10
	var y := 14.0
	if right - left < 640:
		left = 6
		right = size.x - 6
		y = 114
	var w := minf(76, (right - left) / Arena.PLACES.size())
	var x := (left + right - w * Arena.PLACES.size()) / 2
	for id in Arena.PLACES: o[id] = Rect2(x + o.size() * w + 2, y, w - 4, 84)
	return o
signal visit(id: String)
func suit_tag() -> Rect2: # 마을에서 용사 발밑에 다는 칭호 이름표. 누르면 칭호 창이 열린다
	if not a.home or not a.hero: return Rect2()
	var p := a.to_screen(a.hero.p, 0)
	var w := Notice.wide(Ui.F9, D.COSTUME[v.save.costume].n, 20) + 54
	return Rect2(clampf(p.x - w / 2, 8, size.x - w - 8), minf(p.y + 12, size.y - 42), w, 34)
func tap(p: Vector2) -> bool: # 마을에서 화면을 톡 눌렀다
	if not suit_tag().grow(6).has_point(p): return a.poke(p)
	Hall.tab = "title"
	visit.emit("wear")
	return true
func hop(p: Vector2) -> bool: # 바로 가기를 눌렀다
	for id in dock(): if dock()[id].has_point(p):
		get_viewport().set_input_as_handled()
		visit.emit(id)
		return true
	return false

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
			if hop(p) or pick_relic(p): return
			var k := under(p, 34)
			if k:
				held[e.index] = k
				press(k)
			elif p.x < size.x * .5: # 어디를 짚든 그 자리가 스틱이 된다
				stick = e.index
				stick0 = p
				stick1 = p
				tap_t = Time.get_ticks_msec()
				tap_p = p
			elif a.home: tap(p)
		else:
			if a.home and e.index == stick and Time.get_ticks_msec() - tap_t < 260 and p.distance_to(tap_p) < 16: tap(p) # 건물을 톡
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
		if e.button_index == MOUSE_BUTTON_LEFT and (hop(t * (e.position as Vector2)) or pick_relic(t * (e.position as Vector2))): return
		if e.button_index == MOUSE_BUTTON_LEFT and a.home and suit_tag().has_point(t * (e.position as Vector2)):
			get_viewport().set_input_as_handled()
			tap(t * (e.position as Vector2))
			return
		for k in corner():
			if corner()[k].has_point(t * (e.position as Vector2)):
				get_viewport().set_input_as_handled()
				emit_signal(k)
				return

# 처음 하는 사람에게 딱 세 가지만 알려 준다. 해 보면 다음으로 넘어간다
var tip := 0
var tip_t := 0.0
func guide(dt: float) -> void:
	if v.save.seen or not a.hero or a.paused or a.home: return
	var h := a.hero
	tip_t += dt
	if [a.pad.move.length() > .3, h.dash > 0, tip_t > 6][tip] and tip_t > 1.5:
		tip += 1
		tip_t = 0
		if tip > 2:
			v.save.seen = true
			v.write()
func tip_text() -> String:
	if v.save.seen or a.paused or a.gates: return ""
	return [["WASD로 움직이고, 왼클릭을 누르고 있으면 공격합니다", "왼쪽 스틱으로 움직이고, X를 누르고 있으면 공격합니다", "왼쪽 화면을 끌어 움직이세요. 공격은 저절로 합니다" if v.save.opt.auto else "왼쪽 화면을 끌어 움직이고, 빨간 단추로 공격하세요"],
		["빨간 바닥은 위험! Space로 피하세요", "빨간 바닥은 위험! A로 피하세요", "빨간 바닥은 위험! 파란 단추로 피하세요"],
		["떨어진 건 다 주우세요. 보스를 잡으면 모두 내 것이 됩니다", "떨어진 건 다 주우세요. 보스를 잡으면 모두 내 것이 됩니다", "떨어진 건 다 주우세요. 보스를 잡으면 모두 내 것이 됩니다"]][tip][2 if touch else 1 if a.pad.joy else 0]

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
	if a.home and k != "dash": return a.use()
	if a.hero: a.hero.want[k] = .42 if k in ["s1", "s2", "ult"] else .34 if touch else .22 if k == "dash" else .3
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
	for k in ping: ping[k] += dt
	if not a.paused:
		intro = maxf(0, intro - dt)
		card += dt
		if a.hero and v.run:
			for k in ["s1", "s2", "ult"]: # 다시 쓸 수 있게 되면 반짝인다
				var ok: bool = a.hero.ult >= 100 if k == "ult" else a.hero.cd[int(k == "s2")] <= 0
				if ok and not was.get(k, true): ping[k] = 0.0
				was[k] = ok
	for t in toasts: t.t += dt
	toasts = toasts.filter(func(t): return t.t < t.all)
	study(dt)
	if banner:
		banner[2] -= dt
		if banner[2] <= 0: banner = []
	if jack:
		jack[1] -= dt
		if jack[1] <= 0 or a.hush <= 0 and jack[2] < 2.0: jack = []
	for k in bump.keys():
		bump[k] -= dt
		if bump[k] <= 0: bump.erase(k)
	gold_pop = maxf(0, gold_pop - dt * 4)
	queue_redraw()

func study(dt: float) -> void: # 경험 막대: 얻으면 반짝이며 차오르고, 레벨이 오르면 끝까지 찼다가 처음부터
	var now: int = v.save.xp + v.save.level * 1000003
	if xp_was < 0 or a.home or v.save.level < lv_show:
		lv_show = v.save.level
		xp_show = float(v.save.xp) / D.xp_need(v.save.level)
	elif now != xp_was: xp_pop = 1.0
	xp_was = now
	xp_pop = maxf(0, xp_pop - dt * 3)
	lv_pop = maxf(0, lv_pop - dt * .8)
	var to := 1.0 if lv_show < v.save.level else float(v.save.xp) / D.xp_need(v.save.level)
	xp_show = move_toward(xp_show, to, dt * maxf(.25, absf(to - xp_show) * 5))
	if lv_show < v.save.level and xp_show >= 1:
		lv_show += 1
		xp_show = 0
func xp_bar(r: Rect2) -> void: # 파란 경험 막대와 레벨 딱지
	draw_rect(r, INK)
	var q := r.grow(-3)
	draw_rect(q, Color("4a4a78"))
	var w := q.size.x * clampf(xp_show, 0, 1)
	draw_rect(Rect2(q.position, Vector2(w, q.size.y)), Color("4aa8ff").lerp(Color.WHITE, maxf(xp_pop * .7, lv_pop)))
	draw_rect(Rect2(q.position, Vector2(w, 3)), Color("b8e4ff"))
func lv_tag(p: Vector2) -> void: # p는 왼쪽 위
	var t := "Lv %d" % lv_show
	var w := Notice.wide(Ui.F9, t, 20) + 18
	var g := sin(lv_pop * PI) * 8
	Notice.pill(self, Rect2(p - Vector2(0, 2), Vector2(w, 30)).grow(g * .5), Notice.BLUE.lerp(Color("ffc23a"), minf(1, lv_pop * 2)), 1.0, 0.0)
	txt(p + Vector2(9, 22), t, 20)

func txt(p: Vector2, t: String, z: int, c := Color.WHITE, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	var f := Ui.face(z)
	draw_string_outline(f, p, t, al, w, z, 8 if z < 30 else 11, Color(INK, c.a))
	draw_string(f, p, t, al, w, z, c)
func pic(n: String, p: Vector2, z: float, c := Color.WHITE) -> void: Art.fit(self, n, p, z, c)
func plate(n: String, r: Rect2) -> void: draw_style_box(Ui.skin(n), r)
func gauge(r: Rect2, u: float, l: float, c: Color) -> void: # 도트 막대: 짙은 테, 밝은 윗줄
	draw_rect(r, INK)
	var q := r.grow(-4)
	draw_rect(q, Color("4a3a58"))
	draw_rect(Rect2(q.position, Vector2(q.size.x * clampf(l, 0, 1), q.size.y)), Color("ffe9a0"))
	var w := q.size.x * clampf(u, 0, 1)
	draw_rect(Rect2(q.position, Vector2(w, q.size.y)), c)
	draw_rect(Rect2(q.position, Vector2(w, 4)), c.lightened(.45))
	draw_rect(Rect2(q.position + Vector2(0, q.size.y - 4), Vector2(w, 4)), c.darkened(.18))

func _draw() -> void:
	var h := a.hero
	if a.paused and ui and ui.now in FULL: return
	if h and a.home:
		if not a.paused: town(h)
		return
	if not h or not v.run: return
	var run := v.run
	var cx := size.x / 2
	var u: float = h.hp / h.st.hp
	lag = maxf(u, lerpf(lag, u, .06))
	if h.hit_t > 0 and not a.paused: # 맞은 쪽을 붉은 활로 알려 준다
		var k: float = h.hit_t * 2
		var o := a.to_screen(h.p, .8)
		var g: float = h.hit_from.angle()
		draw_arc(o, 118 + 20 * (1 - k), g - .55, g + .55, 18, Color(INK, .5 * k), 20)
		draw_arc(o, 118 + 20 * (1 - k), g - .5, g + .5, 18, Color(1, .2, .35, k), 12)
	if (u < .3 or h.hit_t > .2) and not h.dead: # 맞거나 위험할 때 가장자리가 붉어진다
		var k: float = maxf(.4 + .2 * sin(Time.get_ticks_msec() * .008) if u < .3 else 0.0, (h.hit_t - .2) * 2.6 * h.hit_m)
		var red := Color(1, .1, .25, k)
		var no := Color(1, .1, .25, 0)
		var w := size.y * .22
		for e in [[Vector2.ZERO, Vector2(size.x, 0), Vector2(0, w)], [Vector2(0, size.y), size, Vector2(0, -w)], [Vector2.ZERO, Vector2(0, size.y), Vector2(w, 0)], [Vector2(size.x, 0), size, Vector2(-w, 0)]]:
			draw_polygon(PackedVector2Array([e[0], e[1], e[1] + e[2], e[0] + e[2]]), PackedColorArray([red, red, no, no]))
	doors()
	loot()
	var boss: Foe = null
	for f in a.foes: if f.boss and f.born <= 0: boss = f
	# 화면 밖의 적과 문
	var far := []
	for f in a.foes: if f.born <= 0: far.append([f.p, Color("ffe070") if f == a.thief else Color("ff5070") if not f.elite else Color("ffb030")])
	for g in a.gates: far.append([g[1], Color("ffe070")])
	for q in far:
		var p := a.to_screen(q[0], .8)
		var rc := Rect2(Vector2.ZERO, size).grow(-8)
		if rc.has_point(p): continue
		var e := p.clamp(rc.position + Vector2(26, 26), rc.end - Vector2(26, 26))
		var n := (p - size / 2).normalized()
		draw_colored_polygon(PackedVector2Array([e + n * 20, e + n.orthogonal() * 14 - n * 9, e - n.orthogonal() * 14 - n * 9]), INK)
		draw_colored_polygon(PackedVector2Array([e + n * 13, e + n.orthogonal() * 8 - n * 5, e - n.orthogonal() * 8 - n * 5]), q[1])
	# 얼굴, 생명력, 궁극기
	if h.hit_t > .2 and a.fx.can_shake: draw_set_transform(Vector2(sin(a.clock * 90), cos(a.clock * 70)) * (h.hit_t - .2) * 26 * h.hit_m)
	draw_rect(Rect2(14, 14, 68, 68), INK)
	draw_rect(Rect2(18, 18, 60, 60), Color("c8b088"))
	var head: Array = Atlas.AT["hero_cap_8" if h.look.hat else "hero_head_8"] if h.hurt_t > 0 or h.dead else Atlas.AT["hero_cap_0" if h.look.hat else "hero_head_0"]
	draw_texture_rect_region(Art.tex, Rect2(20, 20, 56, 58), Rect2(head[0] + head[4] - 13, head[1] + head[5] - 35, 28, 29)) # 얼굴만 크게
	if h.look.hat: pic("i_" + h.look.hat, Vector2(48, 30), 46)
	gauge(Rect2(80, 16, 272, 34), u, lag, Color("ff4f7a") if u >= .3 else Color("ff2a3a"))
	pic("u_heart", Vector2(84, 33), 36)
	txt(Vector2(80, 42), "%d / %d" % [mini(ceili(h.hp), roundi(h.st.hp)), roundi(h.st.hp)], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 272)
	var full: bool = h.ult >= 100
	gauge(Rect2(80, 50, 226, 26), h.ult / 100.0, 0, Color("ffb62e") if not full or fmod(a.clock, .4) < .2 else Color("fff09a"))
	txt(Vector2(80, 72), "궁극기 준비!" if full else "궁극기 %d%%" % int(h.ult), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 226)
	xp_bar(Rect2(80, 76, 226, 15))
	lv_tag(Vector2(10, 72))
	draw_set_transform(Vector2.ZERO)
	# 가진 유물
	if not run.get("deep", 0) and not run.secret and (run.moon or run.good): # 달빛 조각
		for i in D.MOON:
			var pop: float = 1.0 + .5 * sin(minf(1, bump.get("moon", 0.0)) * PI) * int(i == run.moon)
			var lit: bool = i < run.moon
			pic("moonbit", Vector2(332 + i * 30, 64) if not tall else Vector2(32 + i * 30, 112), 30 * pop, Color.WHITE if lit else Color(.75, .7, 1, .75) if i == run.moon and run.good else Color(.2, .12, .3, .5))
	var own := shelf()
	for b in own:
		var pop: float = 1.0 + .5 * sin(minf(1, bump.get(b, 0.0)) * PI)
		var r: Rect2 = own[b].grow((pop - 1) * 20)
		Cell.frame(self, r, D.RCOL[D.RELIC[b].r], D.RELIC[b].r)
		pic("r_" + b, r.get_center(), 48 * pop)
		if run.relics[b] > 1: txt(own[b].position + Vector2(34, 50), str(int(run.relics[b])), 20, Color("ffe070"))
	if boss:
		draw_set_transform(Vector2(0, 78 if tall else 0))
		var w := minf(620, size.x - (780 if not tall else 100))
		if not tall: cx = minf(cx, purse().position.x - w / 2 - 12)
		blag = maxf(boss.hp / boss.top, lerpf(blag, boss.hp / boss.top, .05))
		gauge(Rect2(cx - w / 2, 12, w, 32), boss.hp / boss.top, blag, Color("c060f0") if not boss.raged else Color("ff4a3a"))
		pic("u_boss", Vector2(cx - w / 2, 27), 48)
		txt(Vector2(cx - w / 2, 37), D.BOSS_KO[D.boss(run)], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, w)
	else: # 막과 방
		draw_set_transform(Vector2(0, 78 if tall else 0))
		txt(Vector2(cx - 300, 36), "%s %s" % [D.where(run), D.here(run).n], 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 600)
		var last := D.rooms(run)
		draw_rect(Rect2(cx - last * 22, 57, last * 44, 8), INK)
		for i in last + 1:
			var p := Vector2(cx - last * 22 + i * 44, 61)
			if i == last: pic("u_boss", p, 48 if run.room == i else 36)
			else:
				var z := 13.0 if i == run.room else 10.0
				draw_rect(Rect2(p - Vector2(z, z), Vector2(z, z) * 2), INK)
				z -= 4
				draw_rect(Rect2(p - Vector2(z, z), Vector2(z, z) * 2), Color("e05058") if i == run.room else Color("ffe070") if i < run.room else Color("8c84a0"))
		if a.timer > 0 and a.live: # 버티기와 도둑의 남은 시간
			var hold: bool = run.kind == "hold"
			var gp := Vector2(cx - 150, 82) if not tall else Vector2(size.x - 306, map_r.end.y + 12) # 세로에서는 미니맵 아래
			gauge(Rect2(gp, Vector2(292, 30)), a.timer / a.timer_all, 0, Color("7ad86a") if hold else Color("ffc030"))
			pic(Arena.SIGN[run.kind], gp + Vector2(0, 14), 42)
			txt(gp + Vector2(0, 24), "%s %d초" % ["버티기" if hold else "도망까지", ceili(a.timer)], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 292)
	cx = size.x / 2
	draw_set_transform(Vector2.ZERO)
	if intro > 0:
		boss_card()
		if touch: skills(h)
		return
	var tip_ := tip_text()
	if not tip_ and a.hint[1] > 0 and not a.gates: tip_ = a.hint[0] # 문이 열리면 문 이름표가 먼저다
	if tip_ and not banner and not jack:
		Notice.tip(self, tip_, 200.0 if not tall else 354.0)
	if card < 1.7 and not banner: room_card()
	# 미확정 전리품
	if run.gold != gold_was:
		if run.gold > gold_was: gold_pop = 1
		gold_was = run.gold
	var r := purse()
	draw_style_box(Ui.skin("dark", 0, Color(1, 1, 1, .85)), r)
	txt(r.position + Vector2(12, 27), "미확정", 20, Color("ffb890"))
	pic("u_gold", r.position + Vector2(86, 20), 24 + gold_pop * 12)
	txt(r.position + Vector2(101, 27), Ui.num(run.gold), 20, Color("ffe070"))
	var n := D.RAR.map(func(_r): return 0)
	for it in run.bag: n[it.r] += 1
	var show := range(D.RAR.size() - 1, -1, -1).filter(func(i): return n[i]).slice(0, 3 if tall else 4) # 주운 장비는 귀한 등급부터
	for i in show.size():
		var q := r.position + Vector2(90 + i * 38, 46)
		draw_rect(Rect2(q - Vector2(8, 8), Vector2(16, 16)), INK)
		draw_rect(Rect2(q - Vector2(5, 5), Vector2(10, 10)), D.RCOL[show[i]])
		txt(q + Vector2(10, 7), str(n[show[i]]), 20, Color.WHITE)
	minimap()
	for k in corner():
		plate("btn", corner()[k])
		pic("u_" + k, corner()[k].get_center() - Vector2(0, 2), 36)
	skills(h)
	# 주운 장비
	stack()
	if jack: wow_draw()
	elif banner: Notice.ribbon(self, size.y * (.24 if not tall else .27), banner[0], banner[1], banner[3], banner[4], 2.4 - banner[2], banner[2])
func stack() -> void: # 왼쪽에 쌓이는 카드
	var y := shore()
	for t in toasts:
		t.y = lerpf(t.y, y, .25)
		Notice.card(self, t, 14)
		y -= Notice.tall(t) + 8

func boss_card() -> void: # 위아래가 좁아지고 보스 이름이 미끄러져 들어온다
	var t := 2.3 - intro
	var k := clampf(minf(t * 4, intro * 4), 0, 1)
	var b := size.y * .11 * k
	draw_rect(Rect2(0, 0, size.x, b), INK)
	draw_rect(Rect2(0, size.y - b, size.x, b), INK)
	if t < .35: return
	var e := 1 - pow(1 - clampf((t - .35) * 3, 0, 1), 3)
	var y := size.y * (.72 if not tall else .68)
	draw_polygon(PackedVector2Array([Vector2(0, y - 56), Vector2(size.x * e, y - 72), Vector2(size.x * e, y + 48), Vector2(0, y + 60)]), PackedColorArray([Color(INK, .9 * k)]))
	for i in 2: draw_line(Vector2(0, y - 56 + i * 116), Vector2(size.x * e, y - 72 + i * 120), Color(D.RCOL[5], k), 6)
	txt(Vector2((1 - e) * -500, y + 6), D.BOSS_KO[D.boss(v.run)], 72 if not tall else 60, Color(1, .9, .6, k), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	txt(Vector2((1 - e) * 500, y + 40), D.BOSS_SAY[D.boss(v.run)], 24, Color(1, 1, 1, k), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	txt(Vector2((1 - e) * -500, y + 94), D.RIG[D.boss(v.run)][1], 24, Color(1, .9, .45, k), HORIZONTAL_ALIGNMENT_CENTER, size.x)
func room_card() -> void: # 방에 들어서면 어떤 방인지 잠깐 보여 준다
	Notice.ribbon(self, size.y * (.2 if not tall else .25), D.ROOM_KO[v.run.kind], "", Arena.SIGN[v.run.kind], ROOM_C.get(v.run.kind, Color("2aa09a")), card, 1.7 - card, false)
const ROOM_C := {"fight": Color("3a86d8"), "elite": Color("e08a18"), "boss": Color("8a4ad8"), "horde": Color("d8701c"), "hold": Color("2f9a48"), "thief": Color("d89a10"), "trap": Color("2a8ac8"), "shop": Color("2f9a48"), "chest": Color("c8861c"), "spring": Color("2a9ab8"), "altar": Color("8a4ad8"), "event": Color("6a5ad0")}

func town(h: Hero) -> void: # 마을에서 보이는 것
	var cx := size.x / 2
	var bars := dock()
	var low: float = bars.gate.end.y + 46
	for id in Arena.PLACES: # 건물 이름표
		var o: Dictionary = Arena.PLACES[id]
		var p := a.to_screen(o.p, o.h + .5)
		if p.x < -90 or p.x > size.x + 90 or a.to_screen(o.p, 0).y < low + 20: continue
		var on: bool = a.spot == id
		p.y = maxf(p.y, low)
		var w := Ui.B11.get_string_size(o.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 32
		var hop_ := sin(a.clock * 6) * 2 if on else 0.0
		p.y += hop_
		Notice.pill(self, Rect2(p.x - w / 2, p.y - 32, w, 40), Color("ffcf4a") if on else Color("e05058") if id == "gate" else Notice.CREAM)
		if v.badge(id): # 배울 수 있는 레시피가 있다
			var b := p + Vector2(w / 2 + 2, -34 + sin(a.clock * 5) * 4)
			draw_circle(b, 16, INK)
			draw_circle(b, 12, Color("ffd23f"))
			draw_string(Ui.B11, b + Vector2(-20, 9), "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 24, INK)
		if id == "gate" and not on: txt(p - Vector2(100, 1), o.n, 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 200)
		else: draw_string(Ui.B11, p - Vector2(100, 1), o.n, HORIZONTAL_ALIGNMENT_CENTER, 200, 24, INK)
	var tag := suit_tag() # 지금 쓰는 칭호
	Notice.pill(self, tag, Color("6a3f8f"), 1.0, 3.0)
	pic(D.COSTUME[v.save.costume].ic, tag.position + Vector2(24, 17), 26)
	draw_string(Ui.F9, Vector2(tag.position.x + 42, Ui.base(tag, 20)), D.COSTUME[v.save.costume].n, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("ffe9a0"))
	draw_style_box(Ui.skin("dark", 0, Color(1, 1, 1, .88)), Rect2(14, 14, 420, 92))
	pic("u_gold", Vector2(44, 42), 36)
	txt(Vector2(68, 50), Ui.num(v.save.gold), 24, Color("ffe070"))
	txt(Vector2(34, 86), "전투력 %s · 난이도 %d" % [Ui.num(v.force(h.st)), v.save.tier], 20, Color.WHITE)
	lv_tag(Vector2(232, 28))
	var lx := 232 + Notice.wide(Ui.F9, "Lv %d" % lv_show, 20) + 24
	xp_bar(Rect2(lx, 33, 420 - lx, 17))
	for k in corner():
		plate("btn", corner()[k])
		pic("u_" + k, corner()[k].get_center() - Vector2(0, 2), 36)
	var mouse := get_local_mouse_position()
	for id in bars: # 바로 가기 줄
		var r: Rect2 = bars[id]
		var o: Dictionary = Arena.PLACES[id]
		var on: bool = not touch and r.has_point(mouse)
		draw_rect(r, INK)
		draw_rect(r.grow(-3), Color("e05058") if id == "gate" else Color("ffe9a8") if on or a.spot == id else CREAM)
		draw_rect(Rect2(r.position + Vector2(3, r.size.y - 9), Vector2(r.size.x - 6, 6)), Color("d83a6c") if id == "gate" else Color("e8c8a0"))
		pic(o.i, r.position + Vector2(r.size.x / 2, 30), 40)
		draw_string(Ui.F9, r.position + Vector2(0, 70), o.s, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 20, Color.WHITE if id == "gate" else INK)
		if v.badge(id):
			var b := Vector2(r.end.x - 8, r.position.y + 8 + sin(a.clock * 5) * 2)
			draw_circle(b, 13, INK)
			draw_circle(b, 10, Color("ffd23f"))
			draw_string(Ui.F9, b + Vector2(-20, 7), "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 20, INK)
	if touch: skills(h)
	if v.save.kills == 0 and a.spot != "gate": # 처음이면 던전 쪽을 가리킨다
		var p: Vector2
		p = Vector2(bars.gate.get_center().x, bars.gate.end.y + 12 + absf(sin(a.clock * 4)) * 10) # 바로 가기의 던전 단추를 가리킨다
		draw_colored_polygon(PackedVector2Array([p + Vector2(-26, 34), p + Vector2(26, 34), p + Vector2(0, -6)]), INK)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-17, 28), p + Vector2(17, 28), p + Vector2(0, 2)]), Color("ffe070"))
	var t := ""
	if a.spot:
		var o: Dictionary = Arena.PLACES[a.spot]
		t = o.d
		if o.who: # 가게 주인이 한마디 한다
			var p := a.to_screen(o.p + Vector2(o.w * .62, .7), 2.7)
			var talk: Array = FEST if v.save.fest else o.say
			var s: String = talk[int(a.clock / 4 + (o.p.x if v.save.fest else 0)) % talk.size()]
			var w := Ui.F9.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 24
			var r := Rect2(clampf(p.x - w / 2, 8, size.x - w - 8), p.y - 36, w, 34)
			Notice.pill(self, r.grow(3), Notice.CREAM)
			var q := Vector2(clampf(p.x, r.position.x + 20, r.end.x - 20), r.end.y) # 말풍선 꼬리
			draw_colored_polygon(PackedVector2Array([q + Vector2(-12, 2), q + Vector2(12, 2), q + Vector2(0, 17)]), INK)
			draw_colored_polygon(PackedVector2Array([q + Vector2(-8, -2), q + Vector2(8, -2), q + Vector2(0, 11)]), Notice.CREAM)
			draw_string(Ui.F9, Vector2(r.position.x, Ui.base(r, 20)), s, HORIZONTAL_ALIGNMENT_CENTER, w, 20, INK)
	else: t = v.todo()
	var ty := size.y * (.74 if tall else .64 if touch else .87)
	if Rect2(0, ty - 10, size.x, 80).intersects(Rect2(tag.position.x, tag.position.y - 110, tag.size.x, 150)): ty = tag.position.y - 200 # 용사와 이름표를 가리지 않는다
	if t: Notice.tip(self, t, ty, ("빨간 단추" if touch else "X" if a.pad.joy else "E") if a.spot else "", Arena.PLACES[a.spot].i if a.spot else "")
	stack()

func wow_draw() -> void: # 전설 이상이 나온 순간: 번쩍, 돌아가는 햇살, 아이템 그림과 이름
	var it: Dictionary = jack[0]
	var t: float = jack[2] - jack[1]
	var k := clampf(minf(t * 7, jack[1] * 4), 0, 1)
	var c: Color = D.tint(it)
	if it.r >= 6: c = Color.from_hsv(fmod(a.clock * .9, 1), .6, 1)
	if t < .16: draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, .75 * (1 - t / .16)))
	draw_rect(Rect2(Vector2.ZERO, size), Color(.05, .04, .12, .55 * k))
	var o := Vector2(size.x / 2, size.y * .36)
	rays(self, o, 360 + 60 * it.r, Color(c, .5 * k), a.clock * .7, 8 + it.r)
	var z := 144.0 * (1 + .7 * pow(1 - minf(1, t * 4), 2))
	pic("glow", o, z * 1.5, Color(c.lightened(.3), .8 * k))
	pic(Icon.of(it), o, snappedf(z, 24) if t > .3 else z, Color(1, 1, 1, k))
	Notice.ribbon(self, o.y + 128, D.rank(it) + "!", "%s · 품질 %s" % [it.n, D.QUAL[D.q(it)][0]], "", D.tint(it).darkened(.18), t, jack[1])
static func rays(c: CanvasItem, o: Vector2, r: float, k: Color, spin: float, n: int) -> void:
	for i in n:
		var g := spin + TAU * i / n
		c.draw_polygon(PackedVector2Array([o, o + Vector2.from_angle(g) * r, o + Vector2.from_angle(g + PI / n * .9) * r]), PackedColorArray([k, Color(k, 0), Color(k, 0)]))

const DOOR := {"elite": Color("e09a10"), "shop": Color("2f9a48"), "chest": Color("e09a10"), "spring": Color("e8508a"), "altar": Color("8a4ad8"), "event": Color("8a4ad8"), "horde": Color("d8402c"), "boss": Color("d8402c")}
func doors() -> void: # 문 이름표: 종류와 얻는 것
	for g in a.gates:
		var u := clampf((a.clock - g[2] - .2) * 5, 0, 1)
		if u <= 0: continue
		var p := a.to_screen(g[1], 3.9)
		var k: Color = DOOR.get(g[0], Color("2f7de8"))
		var n: String = D.ROOM_KO[g[0]]
		var s: String = D.ROOM_GIFT[g[0]]
		var w := maxf(Notice.wide(Ui.B11, n, 24), Notice.wide(Ui.F9, s, 20)) + 26
		var r := Rect2(roundf(clampf(p.x - w / 2, 8, size.x - w - 8)), roundf(maxf(p.y, 158 if not tall else 306) - 58 + (1 - u) * 14), w, 58)
		if r.intersects(map_r.grow(6)): r.position.x = map_r.position.x - w - 8 # 미니맵에 가리지 않게
		Notice.stairs(self, Rect2(r.position + Vector2(0, 4), r.size), Color(.06, .05, .12, .3 * u))
		Notice.stairs(self, r, Color(INK, u))
		Notice.stairs(self, r.grow(-3), Color(Notice.CREAM, u), 2.0)
		var head := Rect2(r.position + Vector2(5, 3), Vector2(w - 10, 28))
		draw_rect(head, Color(k, u))
		draw_string(Ui.B11, Vector2(r.position.x, Ui.base(head, 24)), n, HORIZONTAL_ALIGNMENT_CENTER, w, 24, Color(1, 1, 1, u))
		draw_string(Ui.F9, Vector2(r.position.x, r.end.y - 7), s, HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(INK, u))

func loot() -> void: # 바닥 장비의 이름표. 겹치면 위로 쌓는다
	var put: Array[Rect2] = []
	for o in a.drops:
		if not o.has("it") or o.t < .45: continue
		var p := a.to_screen(o.at, 1.5)
		var ql: Array = D.QUAL[D.q(o.it)]
		var qw := Ui.F9.get_string_size(ql[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 12
		var w := Ui.F9.get_string_size(o.it.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 20 + qw
		var r := Rect2(p.x - w / 2, p.y - 28, w, 28)
		for k in 8:
			var hit := put.filter(func(q): return q.intersects(r))
			if hit.is_empty(): break
			r.position.y = hit[0].position.y - 30
		put.append(r)
		var c: Color = D.tint(o.it)
		Notice.stairs(self, r.grow(2), INK, 2.0)
		Notice.stairs(self, r, c.darkened(.1), 2.0)
		draw_rect(r.grow(-3), Color("1e1a30"))
		draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(qw - 1, 22)), ql[3])
		draw_string(Ui.F9, r.position + Vector2(8, 23), ql[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
		draw_string(Ui.F9, r.position + Vector2(qw, 23), o.it.n, HORIZONTAL_ALIGNMENT_CENTER, w - qw, 20, c.lightened(.4))

const KNOB := {"sword": Color("d85060"), "great": Color("ff9a44"), "bow": Color("62c878"), "wand": Color("a884ff"), "dual": Color("44c0d8")}
func candy(p: Vector2, r: float, c: Color, kind: String) -> void: # 검 동그라미, 대검 네모, 활 나뭇잎, 마법봉 꽃, 쌍단검 땅콩
	if kind == "sword": return draw_circle(p, r, c)
	var l := PackedVector2Array()
	for i in 64:
		var g := TAU * i / 64
		var z := 1.0
		match kind:
			"great": z = 1.0 / pow(pow(absf(cos(g)), 5) + pow(absf(sin(g)), 5), .2) * .92
			"bow": z = 1.0 / pow(pow(absf(cos(g)), 1.45) + pow(absf(sin(g)), 1.45), 1 / 1.45) * 1.12
			"wand": z = .98 + .08 * cos(g * 7 + PI / 2)
			"dual": z = .94 + .13 * cos(g * 2 - .9)
		l.append(p + Vector2.from_angle(g) * r * z)
	draw_colored_polygon(l, c)
func skills(h: Hero) -> void:
	var keys := {"atk": "J", "dash": "Space", "s1": "K", "s2": "L", "ult": "I"} if not a.pad.joy else {"atk": "X", "dash": "A", "s1": "Y", "s2": "B", "ult": "RB"}
	var bs := buttons()
	for k in bs:
		var p: Vector2 = bs[k][0]
		var r: float = bs[k][1]
		var on: bool = k in held.values() or (k == "atk" and h.act.get("id", "") == "atk")
		var cd := 0.0
		var ic: String = "i_" + h.look.arm.substr(2) if k == "atk" and not a.home else "u_s_" + (k if k in ["atk", "dash"] else "ult_" + h.kind if k == "ult" else h.own[int(k == "s2")])
		var ready := true
		if k == "s1" or k == "s2":
			var i := 0 if k == "s1" else 1
			cd = h.cd[i] / maxf(.1, h.full(i))
			ready = h.cd[i] <= 0
		elif k == "ult":
			ready = h.ult >= 100
			cd = 1.0 - h.ult / 100.0
		elif k == "dash": ready = h.charges > 0
		var hit: float = tapped.get(k, 9.0)
		if touch and hit < .25: r *= 1.0 - .12 * (1 - hit * 4)
		var c: Color = {"atk": Color("d85060"), "dash": Color("6ac8ff"), "ult": Color("ffc23a")}.get(k, Color("b890ff"))
		var form: String = h.kind if k == "atk" and not a.home else "sword"
		if k == "atk" and not a.home: c = KNOB[h.kind]
		if touch: # 동글동글한 사탕 단추. 공격 단추는 무기마다 모양과 빛깔이 다르다
			candy(p + Vector2(0, 6), r + 4, Color(INK, .5), form)
			candy(p, r + 4, Color(INK, .85), form)
			candy(p, r - 2, Color(c if ready else Color("a08898"), .8), form)
			candy(p - Vector2(0, r * .12), r * .82, Color(c.lightened(.3) if ready else Color("b8a4b0"), .75), form)
			if cd > .02 and k != "atk": draw_arc(p, r + 1, -PI / 2, -PI / 2 + TAU * (1 - minf(cd, 1)), 48, Color("ffe070"), 7)
		else:
			var q := Rect2(p - Vector2(r, r), Vector2(r, r) * 2)
			draw_rect(q, INK)
			draw_rect(q.grow(-4), c if ready else Color("a08898"))
			draw_rect(Rect2(q.position + Vector2(4, 4), Vector2(r * 2 - 8, 8)), Color(1, 1, 1, .35))
			if cd > .02: draw_rect(Rect2(q.position + Vector2(4, 4), Vector2(r * 2 - 8, (r * 2 - 8) * minf(cd, 1))), Color(INK, .55))
		if k == "ult" and ready: draw_arc(p, r + 9, 0, TAU, 40, Color(1, .95, .5, .5 + .5 * sin(a.clock * 9)), 6)
		var pn: float = ping.get(k, 9.0)
		if pn < .45: draw_arc(p, r * (1 + pn * 1.6), 0, TAU, 40, Color(1, .95, .55, 1 - pn / .45), 8)
		if hit < .25: draw_arc(p, r * (1.05 + hit * 2), 0, TAU, 40, Color(1, 1, 1, 1 - hit * 4), 5)
		pic(ic, p - Vector2(0, 4 if on else 0), 48 if not touch else 96 if k == "atk" else 72 if r > 45 else 60, Color.WHITE if ready else Color(.75, .7, .75, .7))
		if k == "dash":
			for j in h.max_charges():
				var g := p + Vector2((j - (h.max_charges() - 1) / 2.0) * 18, -r - 6)
				draw_rect(Rect2(g - Vector2(8, 8), Vector2(16, 16)), INK)
				draw_rect(Rect2(g - Vector2(5, 5), Vector2(10, 10)), Color("8ae0ff") if j < h.charges else Color("4a4260"))
		elif cd > 0 and k != "ult" and k != "atk": txt(p + Vector2(-40, 10), "%.1f" % h.cd[0 if k == "s1" else 1], 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 80)
		if not touch: txt(p + Vector2(-34, r + 8), keys[k], 20, Color("ffe9c0"), HORIZONTAL_ALIGNMENT_CENTER, 68)
	if touch:
		var s0 := stick0 if stick >= 0 else Vector2(180, size.y - (165 if not tall else 235))
		var lit := .8 if stick >= 0 else .45
		draw_circle(s0, 78, Color(INK, .3))
		draw_arc(s0, 78, 0, TAU, 40, Color(1, 1, 1, lit), 6)
		if stick >= 0 and move(): draw_arc(s0, 78, move().angle() - .5, move().angle() + .5, 12, Color("ffe070"), 10)
		var t := stick1 if stick >= 0 else s0
		draw_circle(t, 36, Color(INK, .9))
		draw_circle(t, 30, Color("d8a048"))
		draw_circle(t - Vector2(6, 8), 10, Color(1, 1, 1, .6))
