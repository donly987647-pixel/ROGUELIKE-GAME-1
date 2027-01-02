class_name Hud
extends Control
# 전투 중 계기판과 터치 조작
signal map
signal pause
signal bag
signal leave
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
var jack := []           # 유적 등급 이상 획득 [아이템, 남은 시간]
var gold_was := 0
var gold_show := 0.0     # 지갑의 숫자가 굴러 올라간다
var flights := []        # 지갑, 가방, 경험 막대로 날아가는 것 {k, ic, a 떠난 곳, b 굽은 곳, t, all, c, z}
var thump := {}          # 도착한 곳이 통통 뛴다
func fly(k: String, at: Vector2, c: Color, ic := "", n := 1) -> void:
	if a.home or not a.hero: return
	var from := a.to_screen(at, .6)
	for i in mini(n, (12 if k == "xp" else 4) if not a.fx.few else 2):
		if flights.size() > 30: return
		var s := Vector2.from_angle(randf() * TAU) * (randf_range(30, 90) if k != "bag" else 40.0)
		flights.append({"k": k, "ic": ic, "a": from, "b": from + s + Vector2(0, -60), "t": -.045 * i, "all": randf_range(.5, .68), "c": c, "z": 46.0 if k == "bag" else 26.0})
func goal(k: String) -> Vector2:
	var r := purse()
	match k:
		"gold": return r.position + Vector2(24, 20)
		"stone": return Vector2(r.end.x - 52, r.position.y + 20)
		"bag": return corner().bag.get_center()
	return Vector2(80 + 226 * clampf(xp_show, 0, 1), 84 + TOP)
func flying(dt: float) -> void:
	for o in flights.duplicate():
		o.t += dt
		if o.t < o.all: continue
		flights.erase(o)
		thump[o.k] = 1.0
	for k in thump: thump[k] = maxf(0, thump[k] - dt * 5)
func flown() -> void:
	for o in flights:
		if o.t < 0: continue
		var to := goal(o.k)
		for i in range(4, -1, -1): # 꼬리부터
			var u := clampf(o.t / o.all - i * .035, 0, 1)
			u = u * u * (1.6 - .6 * u) # 머뭇거리다 빨려 든다
			var q: Vector2 = o.a.lerp(o.b, u).lerp(o.b.lerp(to, u), u)
			if i: draw_rect(Rect2((q - Vector2.ONE * (5 - i)).round(), Vector2.ONE * (10 - 2 * i)), Color(o.c, .5 - .09 * i))
			elif o.k == "xp":
				draw_rect(Rect2((q - Vector2(6, 6)).round(), Vector2(12, 12)), Color(INK, .7))
				draw_rect(Rect2((q - Vector2(4, 4)).round(), Vector2(8, 8)), Color("c8ecff"))
			elif o.k == "gold": pic("coin_%d" % (int(o.t * 24) % 6), q, 36)
			else:
				if o.k == "bag": pic("glow", q, 40, Color(o.c, .8))
				pic(o.ic, q, o.z * (1 - .35 * u))
var ui: Ui
var intro := 0.0         # 보스 등장 연출
var card := 9.0          # 방 이름표가 나온 뒤 지난 시간
var ping := {}           # 기술 → 다시 쓸 수 있게 된 뒤 지난 시간
var was := {}
const FEST := ["축제다! 오늘은 다 같이 놀자!", "왕국을 구해 줘서 고마워요!", "케이크 먹고 가!", "보스들도 사과하러 왔대요", "불꽃놀이 좀 봐!"]
const FULL := ["gear", "wear", "codex", "shop", "gacha", "join", "ranch", "dojo", "drops", "help", "hunt"] # 화면을 다 덮는 메뉴
var bump := {}           # 방금 얻은 유물 → 남은 시간
const INK := Color("1f1830")
const CREAM := Color("f9f0de")

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func note(o: Dictionary) -> void: # 왼쪽에 쌓이는 카드 하나
	o.merge({"s": "", "r": -1, "t": 0.0, "all": 4.0, "tag": [], "big": true, "y": shore()})
	toasts.push_front(o)
	if toasts.size() > (3 if touch or tall else 4): toasts.pop_back()
	if tall and a and not a.home: o.all = minf(o.all, 2.8)
func shore() -> float: # 카드가 쌓이기 시작하는 높이. 주인공이 왼쪽 아래에 있으면 위로 비켜 준다
	var at := a.to_screen(a.hero.p, .6) if a.hero else Vector2.INF
	if sill(): return minf(size.y * .53 if touch else INF, size.y - sill() - 60)
	return size.y * .53 if touch or at.x < 540 and at.y > size.y * .55 else size.y - 100
func gift(id: String) -> void: note({"ic": "r_" + id, "n": D.RELIC[id].n, "s": D.RAR[D.RELIC[id].r] + " 등급 유물", "c": D.RCOL[D.RELIC[id].r], "r": D.RELIC[id].r})
func toast(it: Dictionary, up: bool, gain := 0) -> void: # gain: 자동으로 입어 오른 전투력
	var same := 0 if D.q(it) >= D.QUAL.size() - 1 else v.like(it) # 같은 장비가 모이고 있으면 알려 준다
	note({"ic": Icon.of(it), "n": it.n, "s": "%s · %s" % [D.rank(it), D.quality(it)], "c": D.tint(it), "r": it.r, "big": it.r >= 3 or gain > 0, "all": 5.0 if gain else 4.0 if it.r >= 3 else 2.6,
		"tag": ["착용 ▲" + Ui.num(gain), Notice.GREEN] if gain else ["더 강함 ▲", Notice.BLUE] if up else ["합성 준비!", Color("d86a00")] if same >= D.JOIN else ["합성 %d/%d" % [same, D.JOIN], Color("b08a60")] if same > 1 else []})
func junk(it: Dictionary, n: int) -> void: # 자동 분해. 잇달아 나오면 한 장에 더한다
	for o in toasts: if o.has("sold") and o.t < o.all - .3:
		o.sold[0] += 1
		o.sold[1] += n
		o.n = "장비 %d개 분해" % o.sold[0]
		o.tag = ["강화석 +%s" % Ui.num(o.sold[1]), Notice.BLUE]
		o.t = .29
		return
	note({"ic": "u_stone", "n": it.n + " 분해", "c": Color("4a90d8"), "big": false, "all": 2.6, "tag": ["강화석 +%s" % Ui.num(n), Notice.BLUE], "sold": [1, n]})
func level_up(n: int) -> void:
	lv_pop = 1.0
	note({"ic": "u_xp", "n": "레벨 %d 달성!" % v.save.level, "s": "공격력 +%s%% · 생명력 +%s%% · 점수 %d점" % [("%.1f" % (D.GROWN.atkp * n)).trim_suffix(".0"), ("%.1f" % (D.GROWN.hpp * n)).trim_suffix(".0"), n], "c": Notice.BLUE, "all": 5.0})
func say(t: String, s: String, ic := "", c := Color("2aa09a")) -> void: banner = [t, s, 2.4, ic, c]
func wow(it: Dictionary) -> void: # 멈춘 동안만 화면을 가린다
	var t := a.hush + .1 if a.hush > 0 else 2.0
	jack = [it, t, t]

func buttons() -> Dictionary: # 이름 → [가운데, 반지름]
	var s := size - Vector2(0, 60 if tall else 0)
	s.y -= sill() - (40.0 if sill() and tall else 0.0)
	if a.home and not a.yard: return {} if not touch else {"atk": [s + Vector2(-124, -124), 80.0], "dash": [s + Vector2(-276, -84), 56.0]}
	if touch: return {"atk": [s + Vector2(-134, -132), 80.0], "dash": [s + Vector2(-298, -92), 60.0], "s1": [s + Vector2(-276, -228), 55.0], "s2": [s + Vector2(-150, -306), 55.0], "ult": [s + Vector2(-398, -196), 53.0]}
	var c := Vector2(s.x / 2, size.y - 62)
	return {"atk": [c + Vector2(-184, 0), 38.0], "dash": [c + Vector2(-92, 0), 34.0], "s1": [c, 38.0], "s2": [c + Vector2(92, 0), 38.0], "ult": [c + Vector2(188, 0), 42.0]}
func auto_at() -> Rect2: # 자동 공격 단추: 터치는 공격 단추 바로 아래, 아니면 공격 단추 왼쪽
	if a.home and not a.yard or not buttons().has("atk"): return Rect2()
	var b: Array = buttons().atk
	if touch: return Rect2(b[0].x - 62, b[0].y + b[1] + 9, 124, 38)
	if tall: return Rect2(b[0].x - 62, b[0].y - b[1] - 54, 132, 38)
	return Rect2(b[0].x - b[1] - 148, b[0].y - 19, 132, 38)
var auto_t := 9.0
func flip_auto() -> void:
	v.save.opt.auto = not v.save.opt.auto
	v.write()
	auto_t = 0.0
	a.buzz(8)
	a.sfx.play("pick", 1.3 if v.save.opt.auto else .9)
	if a.hero: a.fx.text(a.hero.p, "자동 공격 켬" if v.save.opt.auto else "자동 공격 끔", Color("9cf0a0") if v.save.opt.auto else Color("e0d4ea"), 24, 2.6)
func auto_button() -> void: # 밀어서 켜고 끄는 스위치 모양
	var r := auto_at()
	if not r.size: return
	var on: bool = v.save.opt.auto
	r = r.grow(3 * maxf(0, 1 - auto_t / .15))
	Notice.pill(self, r, Color("2f9a58") if on else Color("463c58"), 1.0, 3.0)
	var s := Rect2(r.position + Vector2(9, 10), Vector2(36, r.size.y - 20))
	Notice.stairs(self, s, INK, 2.0)
	Notice.stairs(self, s.grow(-2), Color("8af0a8") if on else Color("7a6c90"), 2.0)
	var z := s.size.y + 2
	Notice.stairs(self, Rect2(Vector2(s.end.x - z + 2 if on else s.position.x - 2, s.position.y - 1), Vector2(z, z)), INK, 2.0)
	Notice.stairs(self, Rect2(Vector2(s.end.x - z + 4 if on else s.position.x, s.position.y + 1), Vector2(z - 4, z - 4)), Color.WHITE if on else Color("cfc4de"), 2.0)
	var t := "AUTO" if touch or a.pad.joy else "AUTO V"
	draw_string(Ui.F9, Vector2(s.end.x + 6, Ui.base(r, 20)), t, HORIZONTAL_ALIGNMENT_CENTER, r.end.x - s.end.x - 12, 20, Color.WHITE if on else Color("cfc4de"))
func corner() -> Dictionary: # 오른쪽 위 단추: 멈춤, 가방
	var z := 66.0 if touch else 56.0
	var o := {}
	for k in ["pause", "bag"]: o[k] = Rect2(size.x - (o.size() + 1) * (z + 10) - 4, 14, z, z)
	if a.home and a.yard: o.leave = Rect2(size.x - 2 * (z + 10) - 4, 24 + z, 2 * z + 10, 50)
	return o
func corners() -> void:
	var o := corner()
	for k in ["pause", "bag"]:
		plate("btn", o[k])
		pic("u_" + k, o[k].get_center() - Vector2(0, 2 + 5 * thump.get(k, 0.0)), 36 + 16 * thump.get(k, 0.0))
	if o.has("leave"): # 훈련장에서 나가기
		plate("red", o.leave)
		txt(Vector2(o.leave.position.x, Ui.base(o.leave, 24) - 2), "나가기", 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, o.leave.size.x)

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
			if d > -.5: m.set_pixel(x, y, Color("e8dce8") if d < .3 else Color("4c8cc0") if a.plan.pits and a.plan.deep(q) < 0 else Color("4c3c54"))
		chart = ImageTexture.create_from_image(m)
	var top: float = 152 + TOP if tall else corner().bag.end.y + 10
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
	var q := Vector2(14, (170 if tall else 106) + TOP) # 세로에서는 막 이름이 한 줄을 더 쓴다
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

func dock() -> Dictionary: return Dock.spots(size) if a.home else {} # 마을의 아래쪽 탭: 이름 → 자리
func sill() -> float: return Dock.high(size) if a.home and not a.yard else 0.0 # 탭 줄이 차지한 높이
var sink := 0.0          # 연습장에 들어서면 탭 줄이 아래로 내려간다
func purse_at() -> Dictionary: # 마을 왼쪽 위: 누르는 것 → 자리
	return {"u_gold": Rect2(INFO.end.x - 160, 14, 160, 40), "u_stone": Rect2(14, 78, INFO.size.x, LINE)}
const INFO := Rect2(14, 14, 364, 172)
const LINE := 31 # 내 정보 한 줄의 높이
signal about(id: String)
signal visit(id: String)
signal grow
var still := Callable()  # 이 단추의 자판을 아직 누르고 있나
# 레벨이 오르고 싸움이 끝나면 머리 위에 뜨는 말풍선. 누르면 그 자리에서 능력치를 올린다
func bubble() -> Rect2:
	if not v.run or a.home or a.live or not a.hero or a.hero.dead or a.out > 0 or v.points() < 1: return Rect2()
	var p := a.to_screen(a.hero.p, 3.9)
	var w := Notice.wide(Ui.F11, "능력치 +%d" % v.points(), 24) + 66
	return Rect2(clampf(p.x - w / 2, 8, size.x - w - 8), maxf(150, p.y - 50 + sin(a.clock * 5) * 4), w, 46)
func draw_bubble() -> void:
	var r := bubble()
	if not r: return
	var c := Color("ffd23f").lerp(Color("fff3b0"), .5 + .5 * sin(a.clock * 5))
	Notice.pill(self, r, c, 1.0, 5.0)
	var q := Vector2(clampf(a.to_screen(a.hero.p, 0).x, r.position.x + 20, r.end.x - 20), r.end.y)
	draw_colored_polygon(PackedVector2Array([q + Vector2(-13, -2), q + Vector2(13, -2), q + Vector2(0, 17)]), INK)
	draw_colored_polygon(PackedVector2Array([q + Vector2(-8, -5), q + Vector2(8, -5), q + Vector2(0, 10)]), c)
	pic("u_xp", r.position + Vector2(28, 23), 32)
	draw_string(Ui.F11, Vector2(r.position.x + 48, Ui.base(r, 24)), "능력치 +%d" % v.points(), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK)
	if not touch: txt(Vector2(r.position.x, r.position.y - 8), "방향 ↑" if a.pad.joy else "T", 20, Color("fff3c0"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
func grown(p: Vector2) -> bool:
	if not bubble() or not bubble().grow(14).has_point(p): return false
	get_viewport().set_input_as_handled()
	grow.emit()
	return true
func suit_tag() -> Rect2: # 마을에서 용사 발밑에 다는 칭호 이름표. 누르면 칭호 창이 열린다
	if not a.home or not a.hero or a.yard: return Rect2()
	var p := a.to_screen(a.hero.p, 0)
	var w := Notice.wide(Ui.F9, D.COSTUME[v.save.costume].n, 20) + 54
	return Rect2(clampf(p.x - w / 2, 8, size.x - w - 8), minf(p.y + 12, size.y - sill() - 46), w, 34)
func tap(p: Vector2) -> bool: # 마을에서 화면을 톡 눌렀다
	if not suit_tag().grow(6).has_point(p): return a.poke(p)
	Hall.tab = "title"
	visit.emit("wear")
	return true
func hop(p: Vector2) -> bool: # 아래쪽 탭이나 왼쪽 위의 내 정보, 골드, 강화석을 눌렀다
	if not a.home: return false
	for id in purse_at(): if purse_at()[id].has_point(p):
		get_viewport().set_input_as_handled()
		about.emit(id)
		return true
	if INFO.has_point(p):
		get_viewport().set_input_as_handled()
		visit.emit("me")
		return true
	if a.yard: return false
	for id in dock(): if dock()[id].has_point(p):
		get_viewport().set_input_as_handled()
		if id == "bag": bag.emit()
		elif id != "town": visit.emit(id)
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
			if auto_at().grow(6).has_point(p):
				get_viewport().set_input_as_handled()
				return flip_auto()
			if hop(p) or pick_relic(p) or grown(p): return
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
		if e.button_index == MOUSE_BUTTON_LEFT and auto_at().has_point(t * (e.position as Vector2)):
			get_viewport().set_input_as_handled()
			return flip_auto()
		if e.button_index == MOUSE_BUTTON_LEFT and (hop(t * (e.position as Vector2)) or pick_relic(t * (e.position as Vector2)) or grown(t * (e.position as Vector2))): return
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
	if a.home and not a.yard and k != "dash": return a.use()
	if calm() or a.yard:
		pend = k
		pend_t = 0
		sent = not (calm() and k in ["s1", "s2", "ult"])
		if not sent: return # 싸우지 않을 때의 기술은 손을 뗄 때 나간다. 꾹 누르면 설명만 본다
	send(k)
func send(k: String) -> void:
	if a.hero: a.hero.want[k] = .42 if k in ["s1", "s2", "ult"] else .34 if touch else .22 if k == "dash" else .3
	if touch: a.buzz(8)
# ---------- 꾹 눌러 기술 설명 보기 ----------
const LONG := .38
var pend := ""           # 지켜보는 단추
var pend_t := 0.0
var sent := true
var note_ := ""          # 지금 설명이 떠 있는 단추
var note_box: Control
func calm() -> bool: return not a.home and not a.live and a.out <= 0 and a.into <= 0
func explain(dt: float) -> void:
	var ok: bool = a.hero and not a.paused and (calm() or a.yard)
	if pend:
		var on: bool = pend in held.values() or still.is_valid() and still.call(pend)
		if on and ok:
			pend_t += dt
			if pend_t > LONG and not (a.yard and pend == "atk"): show_note(pend)
		else:
			if ok and not sent and note_ == "": send(pend)
			pend = ""
	var hover := ""
	if ok and pend == "" and not touch and not a.pad.joy:
		var p := get_local_mouse_position()
		for k in buttons(): if p.distance_to(buttons()[k][0]) < buttons()[k][1]: hover = k
	if hover: show_note(hover)
	elif pend == "" and note_: show_note("")
func show_note(k: String) -> void:
	if k == note_ and (k == "" or is_instance_valid(note_box)): return
	if is_instance_valid(note_box): note_box.queue_free()
	note_ = k
	if k == "": return
	v.save.n.noted = 1
	var h := a.hero
	var id: String = "" if k in ["atk", "dash", "ult"] else h.own[int(k == "s2")]
	var w: Array = D.WEAPON[h.kind].hits
	var o: Array = {"atk": ["%s 공격" % D.KIND_KO[h.kind], "연달아 3번 이어진다", "%d%%, %d%%, 마지막은 %d%% 피해.%s" % [roundi(w[0][2] * 100), roundi(w[1][2] * 100), roundi(w[2][2] * 100), " 양손으로 두 번씩 벤다" if h.kind == "dual" else ""]],
		"dash": ["대시", "%d번까지 이어 쓴다" % h.max_charges(), "0.26초 동안 무적으로 미끄러진다. 적의 공격을 아슬아슬하게 피하면 기술이 더 빨리 돌아온다"],
		"ult": [D.ULT[h.kind].n, "필살기 · 적을 때리면 찬다", D.ULT[h.kind].d]}.get(k, [])
	if id: o = [D.SKILL[id].n, "다시 쓰기까지 %s초" % Ui.num(snappedf(h.full(int(k == "s2")), .1)), D.SKILL[id].d]
	var p := ui.panel(self, 14, "dark")
	note_box = p
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var z := minf(430, size.x - 32)
	p.custom_minimum_size.x = z
	var c := ui.row(ui.col(p, 6), 12)
	c.add_child(Icon.make(art_of(k), 56, Color.WHITE))
	var t := ui.col(c, 0)
	ui.label(t, o[0], 24, Color("ffe9a0"))
	ui.label(t, o[1], 20, Color("a8ecff"))
	ui.rich(c.get_parent(), o[2], 20, Color.WHITE, false)
	for n in p.find_children("*", "Control", true, false): n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.modulate.a = 0
	p.reset_size()
	var put := func():
		if not is_instance_valid(p): return
		p.reset_size()
		var at: Vector2 = buttons()[k][0] if buttons().has(k) else size / 2
		var top: float = buttons().values().reduce(func(m, b): return minf(m, b[0].y - b[1]), INF) - 18
		p.position = Vector2(clampf(at.x - p.size.x / 2, 16, size.x - p.size.x - 16), top - p.size.y)
		p.modulate.a = 1
	put.call_deferred()
	get_tree().process_frame.connect(put, CONNECT_ONE_SHOT)
	a.sfx.play("tap", 1.3)
func art_of(k: String) -> String: return "i_" + a.hero.look.arm.substr(2) if k == "atk" else "u_s_" + (k if k == "dash" else "ult_" + a.hero.kind if k == "ult" else a.hero.own[int(k == "s2")])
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
	explain(dt)
	for k in tapped: tapped[k] += dt
	auto_t += dt
	for k in ping: ping[k] += dt
	if not a.paused:
		intro = maxf(0, intro - dt)
		card += dt
		if a.hero and (v.run or a.yard):
			for k in ["s1", "s2", "ult"]: # 다시 쓸 수 있게 되면 반짝인다
				var ok: bool = a.hero.ult >= 100 if k == "ult" else a.hero.cd[int(k == "s2")] <= 0
				if ok and not was.get(k, true): ping[k] = 0.0
				was[k] = ok
	for t in toasts: t.t += dt
	toasts = toasts.filter(func(t): return t.t < t.all)
	study(dt)
	if banner:
		banner[2] -= dt * (1.0 if banner[2] > 1.1 or not a.foes.any(func(f): return f.born <= 0) else 3.0) # 적이 나오면 얼른 비켜 준다
		if banner[2] <= 0: banner = []
	if jack:
		jack[1] -= dt
		if jack[1] <= 0 or a.hush <= 0 and jack[2] < 2.0: jack = []
	for k in bump.keys():
		bump[k] -= dt
		if bump[k] <= 0: bump.erase(k)
	flying(dt)
	if v.run: gold_show = move_toward(gold_show, v.run.gold, dt * maxf(20, absf(v.run.gold - gold_show) * 7))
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
	draw_rect(Rect2(q.position, Vector2(w, q.size.y)), Color("4aa8ff").lerp(Color.WHITE, maxf(maxf(xp_pop * .7, lv_pop), thump.get("xp", 0.0))))
	draw_rect(Rect2(q.position, Vector2(w, 3)), Color("b8e4ff"))
const TOP := 34 # 맨 윗줄(레벨과 골드)의 높이
func worth(p: Vector2) -> void: # 맨 왼쪽 위: 레벨과 이름, 그 오른쪽에 가진 골드
	lv_tag(p)
	var x := p.x + Notice.wide(Ui.F9, "Lv %d" % lv_show, 20) + 26
	txt(Vector2(x, p.y + 20), Porter.who(), 20, Ui.CREAM)
	x += Notice.wide(Ui.F9, Porter.who(), 20) + 24
	pic("u_gold", Vector2(x, p.y + 13), 30)
	var room := (purse().position.x if not a.home else size.x) - x - 34 # 오른쪽 칸에 닿으면 짧게 줄여 쓴다
	var t := Ui.gp(v.purse())
	if Notice.wide(Ui.F11, t, 24) > room and v.purse() >= 10000: t = "%s만 G" % Ui.num(v.purse() / 10000)
	txt(Vector2(x + 22, p.y + 22), t, 24 if Notice.wide(Ui.F11, t, 24) <= room else 20, Color("ffe070"))
	if not a.home: return
	x += Notice.wide(Ui.F11, t, 24) + 46
	pic("u_stone", Vector2(x, p.y + 13), 30)
	txt(Vector2(x + 20, p.y + 22), Ui.num(v.save.stone), 24, Color("a8dcff"))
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

static func boss_hp(hp: float, top: float) -> String: return "%s / %s" % [Ui.num(ceili(maxf(0, hp))), Ui.num(ceili(top))] # 남은 생명력 / 전체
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
	if a.locked: far.append([Vector2(0, -1.5), Color("d8a0ff")])
	for q in far:
		var p := a.to_screen(q[0], .8)
		var rc := Rect2(Vector2.ZERO, size).grow(-8)
		if rc.has_point(p): continue
		var e := p.clamp(rc.position + Vector2(26, 26), rc.end - Vector2(26, 26))
		var n := (p - size / 2).normalized()
		draw_colored_polygon(PackedVector2Array([e + n * 20, e + n.orthogonal() * 14 - n * 9, e - n.orthogonal() * 14 - n * 9]), INK)
		draw_colored_polygon(PackedVector2Array([e + n * 13, e + n.orthogonal() * 8 - n * 5, e - n.orthogonal() * 8 - n * 5]), q[1])
	# 얼굴, 생명력, 궁극기
	worth(Vector2(14, 14))
	var down := Vector2(0, TOP) + (Vector2(sin(a.clock * 90), cos(a.clock * 70)) * (h.hit_t - .2) * 26 * h.hit_m if h.hit_t > .2 and a.fx.can_shake else Vector2.ZERO)
	draw_set_transform(down)
	draw_rect(Rect2(14, 14, 68, 68), INK)
	draw_rect(Rect2(17, 17, 62, 62), Color("8c9cc0"))
	draw_rect(Rect2(20, 20, 56, 56), Color("3a2636"))
	Hero.doll(self, down + Vector2(48, 74), 8 if h.hurt_t > 0 or h.dead else 9 if fmod(a.clock, 2.9) < .13 else 0, false, h.look, 2.0, Color.WHITE, Vector2.ONE, true, true)
	draw_set_transform(down) # 그림을 찍고 나면 풀린다
	gauge(Rect2(80, 16, 272, 34), u, lag, Color("ff4f7a") if u >= .3 else Color("ff2a3a"))
	pic("u_heart", Vector2(84, 33), 36)
	txt(Vector2(80, 42), "%d / %d" % [mini(ceili(h.hp), roundi(h.st.hp)), roundi(h.st.hp)], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 272)
	var full: bool = h.ult >= 100
	gauge(Rect2(80, 50, 226, 26), h.ult / 100.0, 0, Color("ffb62e") if not full or fmod(a.clock, .4) < .2 else Color("fff09a"))
	txt(Vector2(80, 72), "궁극기 준비!" if full else "궁극기 %d%%" % int(h.ult), 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 226)
	xp_bar(Rect2(80, 76, 226, 15))
	draw_set_transform(Vector2.ZERO)
	# 가진 유물
	if not run.secret and (run.moon or run.good): # 달빛 조각
		for i in D.MOON:
			var pop: float = 1.0 + .5 * sin(minf(1, bump.get("moon", 0.0)) * PI) * int(i == run.moon)
			var lit: bool = i < run.moon
			pic("moonbit", Vector2(332 + i * 30, 64 + TOP) if not tall else Vector2(32 + i * 30, 112 + TOP), 30 * pop, Color.WHITE if lit else Color(.75, .7, 1, .75) if i == run.moon and run.good else Color(.2, .12, .3, .5))
	var own := shelf()
	for b in own:
		var pop: float = 1.0 + .5 * sin(minf(1, bump.get(b, 0.0)) * PI)
		var r: Rect2 = own[b].grow((pop - 1) * 20)
		Cell.frame(self, r, D.RCOL[D.RELIC[b].r], D.RELIC[b].r)
		pic("r_" + b, r.get_center(), 48 * pop)
		if run.relics[b] > 1: txt(own[b].position + Vector2(34, 50), str(int(run.relics[b])), 20, Color("ffe070"))
	if boss:
		draw_set_transform(Vector2(0, 78 + TOP if tall else 0))
		var w := minf(620, size.x - (780 if not tall else 100))
		if not tall: # 왼쪽의 이름과 골드, 오른쪽의 이번 막 골드 사이에
			var to := purse().position.x - 12
			w = minf(w, to - 424)
			cx = clampf(cx, 424 + w / 2, to - w / 2)
		blag = maxf(boss.hp / boss.top, lerpf(blag, boss.hp / boss.top, .05))
		gauge(Rect2(cx - w / 2, 12, w, 32), boss.hp / boss.top, blag, [Color("c060f0"), Color("ff3a4a")][boss.phase])
		for i in range(boss.phase, D.TURN.size()): # 여기서 다음 모습이 된다
			draw_rect(Rect2(cx - w / 2 + w * D.TURN[i] - 4, 14, 8, 28), INK)
			draw_rect(Rect2(cx - w / 2 + w * D.TURN[i] - 1, 16, 2, 24), Color("ffe070"))
		pic("u_boss", Vector2(cx - w / 2, 27), 48)
		txt(Vector2(cx - w / 2 + 30, 37), D.BOSS_KO[D.boss(run)], 20, Color.WHITE)
		var hp_ := boss_hp(boss.hp, boss.top)
		if Notice.wide(Ui.F9, D.BOSS_KO[D.boss(run)] + hp_, 20) > w - 60: hp_ = "%s / %s" % [Stall.short(ceili(maxf(0, boss.hp))), Stall.short(ceili(boss.top))]
		txt(Vector2(cx - w / 2, 37), hp_, 20, Color("fff3c0"), HORIZONTAL_ALIGNMENT_RIGHT, w - 12)
		Notice.tier(self, Vector2(cx, 64), run.tier)
	else: # 막과 방
		draw_set_transform(Vector2(0, 78 + TOP if tall else 0))
		var act := "%s %s" % [D.where(run), D.here(run).n]
		var tw := Notice.tier_wide(run.tier) # 난이도 표와 막 이름을 나란히 가운데에
		var aw := Notice.wide(Ui.face(24), act, 24)
		var ax := cx - (tw + 10 + aw) / 2
		Notice.tier(self, Vector2(ax + tw / 2, 27), run.tier)
		txt(Vector2(ax + tw + 10, 36), act, 24)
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
			gauge(Rect2(gp, Vector2(292, 30)), a.timer / a.timer_all, 0, Color("7ad86a") if hold else Color("ff7a50") if run.kind == "rush" else Color("ffc030"))
			pic(Arena.SIGN[run.kind], gp + Vector2(0, 14), 42)
			txt(gp + Vector2(0, 24), "%d초   %d / %d마리" % [ceili(a.timer), a.eaten, D.RUSH_N] if run.kind == "rush" else "%s %d초" % ["버티기" if hold else "도망까지", ceili(a.timer)], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 292)
	cx = size.x / 2
	draw_set_transform(Vector2.ZERO)
	if intro > 0:
		boss_card()
		if touch: skills(h)
		return
	var tip_ := tip_text()
	if not tip_ and a.hint[1] > 0 and not a.gates: tip_ = a.hint[0] # 문이 열리면 문 이름표가 먼저다
	if not tip_ and a.locked and not a.thing_near: tip_ = {"chest": "상자를 열면 다음 문이 열립니다", "wheel": "돌림판을 돌리면 다음 문이 열립니다", "spring": "샘물을 마시면 다음 문이 열립니다"}.get(run.kind, "여기서 볼일을 마치면 다음 문이 열립니다")
	if tip_ and not banner and not jack:
		Notice.tip(self, tip_, 200.0 if not tall else 388.0)
	if card < 1.7 and not banner: room_card()
	# 이번 막에서 모은 것
	if run.gold < gold_was or absf(run.gold - gold_was) > 1e5: gold_show = run.gold # 썼거나 새 모험이다
	gold_was = run.gold
	var r := purse()
	draw_style_box(Ui.skin("dark", 0, Color(1, 1, 1, .85)), r)
	txt(r.position + Vector2(12, 54), "이번 막", 20, Color("ffb890"))
	var gp_: float = thump.get("gold", 0.0)
	pic("u_gold", r.position + Vector2(24, 20 - 3 * gp_), 24 + gp_ * 12)
	txt(r.position + Vector2(42, 27 - 2 * gp_), Stall.short(roundi(gold_show)) + " G", 20, Color("ffe070").lerp(Color.WHITE, gp_))
	if run.stone:
		pic("u_stone", Vector2(r.end.x - 52, r.position.y + 20), 24 + 12 * float(thump.get("stone", 0.0)))
		txt(Vector2(r.end.x - 39, r.position.y + 27), str(int(run.stone)), 20, Color("a8dcff"))
	var n := D.RAR.map(func(_r): return 0)
	for it in run.bag: n[it.r] += 1
	var show := range(D.RAR.size() - 1, -1, -1).filter(func(i): return n[i]).slice(0, 3 if tall else 4) # 주운 장비는 귀한 등급부터
	if tall: gains(r)
	for i in show.size():
		var q := r.position + Vector2(90 + i * 38, 46)
		draw_rect(Rect2(q - Vector2(8, 8), Vector2(16, 16)), INK)
		draw_rect(Rect2(q - Vector2(5, 5), Vector2(10, 10)), D.RCOL[show[i]])
		txt(q + Vector2(10, 7), str(n[show[i]]), 20, Color.WHITE)
	minimap()
	corners()
	draw_bubble()
	skills(h)
	flown()
	if (calm() or a.yard) and touch and not v.save.n.has("noted"): # 한 번 보고 나면 더 알려 주지 않는다
		txt(Vector2(size.x - 470, buttons().s2[0].y - 74), "꾹 누르면 기술 설명", 20, Color("fff3c0"), HORIZONTAL_ALIGNMENT_RIGHT, 450)
	# 주운 장비
	stack()
	if jack: wow_draw()
	elif banner: Notice.ribbon(self, size.y * (.24 if not tall else .27), banner[0], banner[1], banner[3], banner[4], 2.4 - banner[2], banner[2])
var earned := [0.0, 0.0, 0, 0] # 방금 번 골드와 그 나이, 지난번 골드와 강화석
func gains(r: Rect2) -> void: # 좁은 화면: 번 만큼이 지갑 밑에 떴다 사라진다
	var g := roundi(v.run.gold)
	if g > earned[2] and g - earned[2] < 1e5 and earned[2] >= 0:
		earned[0] = (earned[0] if earned[1] > 0 else 0.0) + g - earned[2]
		earned[1] = 1.1
	earned[2] = g
	if earned[1] <= 0: return
	earned[1] -= get_process_delta_time()
	var k := clampf(earned[1] * 3, 0, 1)
	txt(Vector2(r.position.x + 24, r.end.y + 24 - 6 * k), "+%s G" % Ui.num(roundi(earned[0])), 20, Color(1, .9, .45, k))
func stack() -> void: # 왼쪽에 쌓이는 카드
	if tall and not a.home: # 좁은 화면의 전투: 유물 줄 밑에 얇은 한 줄로. 가운데의 용사를 가리지 않는다
		var top := 184.0 + TOP
		for q in shelf().values(): top = maxf(top, q.end.y + 10)
		for t in toasts:
			if t.t <= get_process_delta_time() * 2: t.y = top + 30
			t.y = lerpf(t.y, top + 38, .25)
			var big: bool = t.big
			t.big = false
			Notice.card(self, t, 10)
			t.big = big
			top += 44
		return
	var y := shore()
	for t in toasts:
		t.y = lerpf(t.y, y, .25)
		Notice.card(self, t, 14)
		y -= Notice.tall(t) + 8

func card_y() -> float: # 보스 이름이 놓이는 높이. 세로에서는 오른쪽 아래의 기술 단추 위로 비켜난다
	var y := size.y * (.72 if not tall else .68)
	if tall and touch: for b in buttons().values(): y = minf(y, b[0].y - b[1] - 120)
	return y
func boss_card() -> void: # 위아래가 좁아지고 보스 이름이 미끄러져 들어온다
	var t := 2.3 - intro
	var k := clampf(minf(t * 4, intro * 4), 0, 1)
	var b := size.y * .11 * k
	draw_rect(Rect2(0, 0, size.x, b), INK)
	draw_rect(Rect2(0, size.y - b, size.x, b), INK)
	if t < .35: return
	var e := 1 - pow(1 - clampf((t - .35) * 3, 0, 1), 3)
	var y := card_y()
	draw_polygon(PackedVector2Array([Vector2(0, y - 56), Vector2(size.x * e, y - 72), Vector2(size.x * e, y + 48), Vector2(0, y + 60)]), PackedColorArray([Color(INK, .9 * k)]))
	for i in 2: draw_line(Vector2(0, y - 56 + i * 116), Vector2(size.x * e, y - 72 + i * 120), Color(D.RCOL[5], k), 6)
	txt(Vector2((1 - e) * -500, y + 6), D.BOSS_KO[D.boss(v.run)], 72 if not tall else 60, Color(1, .9, .6, k), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	txt(Vector2((1 - e) * 500, y + 40), D.BOSS_SAY[D.boss(v.run)], 24, Color(1, 1, 1, k), HORIZONTAL_ALIGNMENT_CENTER, size.x)
	txt(Vector2((1 - e) * -500, y + 94), D.RIG[D.boss(v.run)][1], 24, Color(1, .9, .45, k), HORIZONTAL_ALIGNMENT_CENTER, size.x)
func room_card() -> void: # 방에 들어서면 어떤 방인지 잠깐 보여 준다
	Notice.ribbon(self, size.y * (.2 if not tall else .25), D.ROOM_KO[v.run.kind], "", Arena.SIGN[v.run.kind], ROOM_C.get(v.run.kind, Color("2aa09a")), card, 1.7 - card, false)
const ROOM_C := {"fight": Color("3a86d8"), "elite": Color("e08a18"), "boss": Color("8a4ad8"), "horde": Color("d8701c"), "hold": Color("2f9a48"), "thief": Color("d89a10"), "trap": Color("2a8ac8"), "shop": Color("2f9a48"), "chest": Color("c8861c"), "spring": Color("2a9ab8"), "quarry": Color("3a78c8"), "dark": Color("4a3a88"), "rush": Color("d8503c"), "wheel": Color("c8448c"), "event": Color("6a5ad0")}

func veil(r: Rect2) -> float: # 용사를 가리면 비쳐 보인다
	var q := a.to_screen(a.hero.p, .9)
	return .22 if r.grow(6).intersects(Rect2(q - Vector2(34, 46), Vector2(68, 92))) else 1.0
func range_sign(h: Hero) -> void: # 허수아비 위의 팻말: 평소엔 이름, 때리면 초당 피해. 뒤가 비쳐 보인다
	var p := a.to_screen(Arena.RANGE if a.yard else Vector2(0, Arena.FIELD.position.y), 3.9 if a.yard else 5.6)
	if p.x < -200 or p.x > size.x + 200 or p.y < 130 or p.y > size.y - sill() - 12: return
	var s := a.score
	var on: bool = a.yard and a.clock - s.last < 6
	if not on:
		var w := Ui.B11.get_string_size("허수아비 훈련장", HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 32
		var r := Rect2(p.x - w / 2, p.y - 32, w, 40)
		var u := veil(r) * (.7 if a.yard else 1.0)
		Notice.pill(self, r, Color("ffcf4a") if a.yard else Notice.PLATE, u)
		draw_string(Ui.B11, p - Vector2(100, 1), "허수아비 훈련장", HORIZONTAL_ALIGNMENT_CENTER, 200, 24, Color(INK if a.yard else Notice.PALE, u))
		return
	var r := Rect2(p.x - 112, p.y - 78, 224, 78)
	var u := veil(r)
	Notice.stairs(self, r, Color(INK, .42 * u))
	txt(r.position + Vector2(0, 40), Ui.num(roundi(a.dps())), 36, Color(Color("ffd23f"), minf(1, u * 1.6) * .9), HORIZONTAL_ALIGNMENT_CENTER, 224)
	txt(r.position + Vector2(0, 68), "초당 피해 · 최고 %s" % Ui.num(roundi(s.top)), 20, Color(1, 1, 1, minf(1, u * 1.6) * .85), HORIZONTAL_ALIGNMENT_CENTER, 224)
func info(h: Hero) -> void: # 마을 왼쪽 위의 내 정보: 레벨과 골드, 경험 막대, 그 아래로 한 줄에 하나씩
	draw_style_box(Ui.skin("dark", 0, Color(1, 1, 1, .92)), INFO)
	lv_tag(Vector2(26, 24))
	var g := Ui.num(v.purse())
	var gw := Notice.wide(Ui.F11, g, 24)
	var x := INFO.end.x - 14 - 16
	var nx := 26 + Notice.wide(Ui.F9, "Lv %d" % lv_show, 20) + 26 # 레벨 옆에 이름
	txt(Vector2(nx, 46), Porter.who(), 20, Ui.CREAM)
	if x - gw - 40 < nx + Notice.wide(Ui.F9, Porter.who(), 20) and v.purse() >= 10000: # 이름에 닿으면 짧게 줄여 쓴다
		g = "%s만" % Ui.num(v.purse() / 10000)
		gw = Notice.wide(Ui.F11, g, 24)
	txt(Vector2(x, 46), "G", 20, Color("d8c8a0"))
	txt(Vector2(x - gw - 5, 46), g, 24, Color("ffe070"))
	pic("u_gold", Vector2(x - gw - 24, 37), 28)
	xp_bar(Rect2(26, 58, INFO.size.x - 24, 14))
	var l := [["u_stone", "강화석", Ui.num(v.save.stone), "개", Color("a8dcff")], ["u_power", "전투력", Ui.num(v.force(h.st)), "", Color("ffb0a0")], ["q_gate", "난이도", str(v.save.tier), "", Color("d8b0ff")]]
	for i in l.size():
		var r := Rect2(22, 78 + i * (LINE + 2), INFO.size.x - 16, LINE)
		draw_rect(r, Color(1, 1, 1, .07 if i % 2 == 0 else .03))
		pic(l[i][0], Vector2(r.position.x + 17, r.get_center().y), 26)
		txt(Vector2(r.position.x + 38, Ui.base(r, 20)), l[i][1], 20, Color("d8ccdc"))
		var end := r.end.x - 8
		if l[i][3]:
			txt(Vector2(end - 18, Ui.base(r, 20)), l[i][3], 20, Color("b8a8c0"))
			end -= 23
		if l[i][0] == "q_gate": # 난이도 숫자는 어디서나 같은 통통한 글씨
			var at := Vector2(end - 160, r.get_center().y + 9)
			draw_string_outline(Ui.LOGO, at, l[i][2], HORIZONTAL_ALIGNMENT_RIGHT, 160, 26, 6, INK)
			draw_string(Ui.LOGO, at, l[i][2], HORIZONTAL_ALIGNMENT_RIGHT, 160, 26, Notice.heat(v.save.tier))
			continue
		txt(Vector2(end - 160, Ui.base(r, 24)), l[i][2], 24, l[i][4], HORIZONTAL_ALIGNMENT_RIGHT, 160)
func town(h: Hero) -> void: # 마을에서 보이는 것
	var cx := size.x / 2
	var bars := dock()
	var low: float = INFO.end.y + 46
	for id in Arena.PLACES: # 건물 이름표
		var o: Dictionary = Arena.PLACES[id]
		var p := a.to_screen(o.p, o.h + .5)
		if p.x < -90 or p.x > size.x + 90 or a.to_screen(o.p, 0).y < (low if p.x - 70 < INFO.end.x else 60.0) + 20: continue
		var on: bool = a.spot == id
		var w := Ui.B11.get_string_size(o.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 32
		p.y = maxf(p.y, low if p.x - w / 2 < INFO.end.x + 8 else 60.0)
		var hop_ := sin(a.clock * 6) * 2 if on else 0.0
		p.y += hop_
		var see := veil(Rect2(p.x - w / 2, p.y - 32, w, 40))
		Notice.pill(self, Rect2(p.x - w / 2, p.y - 32, w, 40), Color("ffcf4a") if on else Color("b83c4c") if id == "gate" else Notice.PLATE, see)
		if v.badge(id): # 배울 수 있는 레시피가 있다
			var b := p + Vector2(w / 2 + 2, -34 + sin(a.clock * 5) * 4)
			draw_circle(b, 16, INK)
			draw_circle(b, 12, Color("ffd23f"))
			draw_string(Ui.B11, b + Vector2(-20, 9), "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 24, INK)
		if id == "gate" and not on: txt(p - Vector2(100, 1), o.n, 24, Color(1, 1, 1, see), HORIZONTAL_ALIGNMENT_CENTER, 200)
		else: draw_string(Ui.B11, p - Vector2(100, 1), o.n, HORIZONTAL_ALIGNMENT_CENTER, 200, 24, Color(INK if on else Notice.PALE, see))
	var tag := suit_tag() # 지금 쓰는 칭호
	if tag: Notice.pill(self, tag, Color("6a3f8f"), 1.0, 3.0)
	if tag: pic(D.COSTUME[v.save.costume].ic, tag.position + Vector2(24, 17), 26)
	if tag: draw_string(Ui.F9, Vector2(tag.position.x + 42, Ui.base(tag, 20)), D.COSTUME[v.save.costume].n, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("ffe9a0"))
	info(h)
	corners()
	var mouse := get_local_mouse_position()
	sink = move_toward(sink, 1.0 if a.yard else 0.0, get_process_delta_time() * 4)
	if sink < 1: # 아래쪽 탭
		var y := sink * (Dock.high(size) + 30)
		Dock.back(self, size, y)
		if not a.paused: Dock.glide(a.spot if Dock.TABS.has(a.spot) else "town", get_process_delta_time())
		Dock.pick(self, bars, y)
		for id in bars:
			var r: Rect2 = bars[id]
			r.position.y += y
			Dock.cell(self, id, r, id == "town" and a.spot == "" or a.spot == id, not touch and bars[id].has_point(mouse), v.badge(id), a.clock)
	if touch or a.yard: skills(h)
	range_sign(h)
	if v.save.kills == 0 and a.spot != "gate" and not a.yard: # 처음이면 던전 쪽을 가리킨다
		var p: Vector2
		p = Vector2(bars.gate.get_center().x, bars.gate.position.y - 22 - absf(sin(a.clock * 4)) * 10) # 던전 탭을 가리킨다
		draw_colored_polygon(PackedVector2Array([p + Vector2(-26, -34), p + Vector2(26, -34), p + Vector2(0, 6)]), INK)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-17, -28), p + Vector2(17, -28), p + Vector2(0, -2)]), Color("ffe070"))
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
			Notice.pill(self, r.grow(3), Notice.PALE)
			var q := Vector2(clampf(p.x, r.position.x + 20, r.end.x - 20), r.end.y) # 말풍선 꼬리
			draw_colored_polygon(PackedVector2Array([q + Vector2(-12, 2), q + Vector2(12, 2), q + Vector2(0, 17)]), INK)
			draw_colored_polygon(PackedVector2Array([q + Vector2(-8, -2), q + Vector2(8, -2), q + Vector2(0, 11)]), Notice.PALE)
			draw_string(Ui.F9, Vector2(r.position.x, Ui.base(r, 20)), s, HORIZONTAL_ALIGNMENT_CENTER, w, 20, INK)
	else: t = v.todo()
	var ty := minf(size.y * (.74 if tall else .64 if touch else .87), size.y - sill() - 74)
	if Rect2(0, ty - 10, size.x, 80).intersects(Rect2(tag.position.x, tag.position.y - 110, tag.size.x, 150)): ty = tag.position.y - 200 # 용사와 이름표를 가리지 않는다
	if t and not a.yard: Notice.tip(self, t, ty, ("빨간 단추" if touch else "X" if a.pad.joy else "E") if a.spot else "", Arena.PLACES[a.spot].i if a.spot else "")
	stack()

func wow_draw() -> void: # 유적 등급 이상이 나온 순간: 번쩍, 돌아가는 햇살, 아이템 그림과 이름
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
	Notice.ribbon(self, o.y + 128, D.rank(it) + "!", "%s · %s" % [it.n, D.quality(it)], "", D.tint(it).darkened(.18), t, jack[1])
static func rays(c: CanvasItem, o: Vector2, r: float, k: Color, spin: float, n: int) -> void:
	for i in n:
		var g := spin + TAU * i / n
		c.draw_polygon(PackedVector2Array([o, o + Vector2.from_angle(g) * r, o + Vector2.from_angle(g + PI / n * .9) * r]), PackedColorArray([k, Color(k, 0), Color(k, 0)]))

const DOOR := {"elite": Color("e09a10"), "shop": Color("2f9a48"), "chest": Color("e09a10"), "spring": Color("e8508a"), "quarry": Color("3a78c8"), "dark": Color("4a3a88"), "rush": Color("d8503c"), "wheel": Color("c8448c"), "event": Color("8a4ad8"), "horde": Color("d8402c"), "boss": Color("d8402c")}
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
		Notice.stairs(self, r.grow(-3), Color(Notice.PLATE, u), 2.0)
		var head := Rect2(r.position + Vector2(5, 3), Vector2(w - 10, 28))
		draw_rect(head, Color(k, u))
		draw_string(Ui.B11, Vector2(r.position.x, Ui.base(head, 24)), n, HORIZONTAL_ALIGNMENT_CENTER, w, 24, Color(1, 1, 1, u))
		draw_string(Ui.F9, Vector2(r.position.x, r.end.y - 7), s, HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(Notice.PALE, u))

func loot() -> void: # 바닥 장비의 이름표. 겹치면 위로 쌓는다
	var put: Array[Rect2] = []
	for o in a.drops:
		if not o.has("it") or o.t < .45: continue
		var p := a.to_screen(o.at, 1.5)
		var near: float = a.hero.p.distance_to(o.at)
		if o.it.r < 3 and near > 4.5 and a.live and not v.save.opt.get("names", true): # 이름을 꺼 두면 먼 것은 등급 빛깔만
			p = a.to_screen(o.at, 1.7)
			for j in 2: draw_colored_polygon(PackedVector2Array([p + Vector2(0, -9 + j * 3), p + Vector2(9 - j * 3, 0), p + Vector2(0, 9 - j * 3), p + Vector2(-9 + j * 3, 0)]), [INK, D.tint(o.it)][j])
			continue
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
		var see := minf(1, (o.t - .45) * 6) * (.3 if veil(r) < 1 else .72 if a.live and o.it.r < 3 else 1.0) # 용사를 덮으면 비쳐 보인다. 싸우는 동안 흔한 것은 옅게
		Notice.stairs(self, r.grow(2), Color(INK, see), 2.0)
		Notice.stairs(self, r, Color(c.darkened(.1), see), 2.0)
		draw_rect(r.grow(-3), Color(Color("1e1a30"), see))
		draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(qw - 1, 22)), Color(ql[3], see))
		draw_string(Ui.F9, r.position + Vector2(8, 23), ql[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, see))
		draw_string(Ui.F9, r.position + Vector2(qw, 23), o.it.n, HORIZONTAL_ALIGNMENT_CENTER, w - qw, 20, Color(c.lightened(.4), see))

const KNOB := {"sword": Color("d85060"), "great": Color("ff9a44"), "bow": Color("62c878"), "wand": Color("a884ff"), "dual": Color("44c0d8")}
func skills(h: Hero) -> void:
	var keys := {"atk": "J", "dash": "Space", "s1": "K", "s2": "L", "ult": "I"} if not a.pad.joy else {"atk": "X", "dash": "A", "s1": "Y", "s2": "B", "ult": "RB"}
	var walk := a.home and not a.yard
	var bs := buttons()
	for k in bs:
		var o := {"p": bs[k][0], "r": bs[k][1], "form": "round", "ready": true, "on": k in held.values() or (k == "atk" and h.act.get("id", "") == "atk"), "tap": tapped.get(k, 9.0), "ping": ping.get(k, 9.0),
			"c": {"atk": KNOB[h.kind], "dash": Color("3f9cf0"), "ult": Color("f0a81e")}.get(k, Color("9a62e8")), "key": "" if touch else keys[k],
			"hold": pend_t / LONG if pend == k and note_ == "" and not (a.yard and k == "atk") else 0.0, "ic": "u_s_atk" if k == "atk" and walk else art_of(k)}
		match k:
			"atk": if walk: o.c = Color("d85060")
			else: o.form = h.kind
			"dash":
				o.ready = h.charges > 0
				o.pips = [h.charges, h.max_charges(), h.refill / .9]
			"ult":
				o.ready = h.ult >= 100
				o.fill = h.ult / 100.0
			_:
				var i := int(k == "s2")
				o.ready = h.cd[i] <= 0
				o.cool = h.cd[i] / maxf(.1, h.full(i))
				o.left = h.cd[i]
		Knob.draw(self, o)
	auto_button()
	if touch:
		var s0 := stick0 if stick >= 0 else Vector2(180, size.y - sill() * .8 - (165 if not tall else 235))
		var lit := .8 if stick >= 0 else .45
		draw_circle(s0, 78, Color(INK, .3))
		draw_arc(s0, 78, 0, TAU, 40, Color(1, 1, 1, lit), 6)
		if stick >= 0 and move(): draw_arc(s0, 78, move().angle() - .5, move().angle() + .5, 12, Color("ffe070"), 10)
		var t := stick1 if stick >= 0 else s0
		draw_circle(t, 36, Color(INK, .9))
		draw_circle(t, 30, Color("d8a048"))
		draw_circle(t - Vector2(6, 8), 10, Color(1, 1, 1, .6))
