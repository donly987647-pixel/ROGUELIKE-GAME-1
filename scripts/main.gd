extends Node
# 화면 전환, 입력, 저장
const D := preload("res://scripts/data.gd")
const SAVE := "user://kart.json"
const INK := Color("17223d")
const PAPER := Color("ffffff")
const RED := Color("f03d30")
const BLUE := Color("1668c4")
const PURPLE := Color("7440c8")

var save := {"stars": 0, "meta": {}, "karts": ["duck"], "kart": "duck", "best": 0, "runs": 0, "wins": 0, "run": {}, "mute": false, "gfx": "auto", "tier": -1, "seen": false}
var run := {}
var race: Race
var view: View
var hud: Hud
var sfx: Sfx
var layer: CanvasLayer
var screen: Control
var font: Font = load("res://fonts/Jua.ttf")
var mode := "title"
var acc := 0.0

func _ready() -> void:
	load_save()
	sfx = Sfx.new()
	sfx.mute = save.mute
	add_child(sfx)
	view = View.new()
	add_child(view)
	apply_gfx()
	layer = CanvasLayer.new()
	add_child(layer)
	hud = Hud.new()
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.touch = DisplayServer.is_touchscreen_available()
	get_window().size_changed.connect(fit)
	fit()
	show_title()

func fit() -> void: # 세로·가로 어느 쪽으로 들어도 글자 크기가 맞게
	var s := get_window().size
	var want := Vector2i(720, 1280) if s.y > s.x else Vector2i(1280, 720)
	if get_window().content_scale_size != want: get_window().content_scale_size = want

func wide() -> bool:
	return get_window().size.x > get_window().size.y

# --- 저장 ---
func load_save() -> void:
	if not FileAccess.file_exists(SAVE): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	if d is Dictionary: save.merge(d, true)
	if not save.run.is_empty(): # JSON은 모든 수를 실수로 읽는다
		for k in ["stage", "coins", "lives", "stars", "rerolls", "wins", "races"]: save.run[k] = int(save.run[k])

func store() -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(save))

# --- 화질 ---
const TIERS := {"low": 0, "mid": 1, "high": 2}
var slow := 0.0  # 최근 화면 간격의 평균(초)
var watch := 0.0

func apply_gfx() -> void:
	watch = -1.5 # 바꾼 직후의 끊김은 재지 않는다
	slow = 1 / 60.0
	if save.gfx != "auto":
		view.set_quality(TIERS[save.gfx])
		return
	view.set_quality(clampi(int(save.tier), 0, 2) if save.tier >= 0 else 1 if DisplayServer.is_touchscreen_available() else 2)

func gfx_name() -> String:
	return "화질: " + {"auto": "자동", "low": "낮음", "mid": "보통", "high": "높음"}[save.gfx]

func next_gfx() -> void:
	var l := ["auto", "high", "mid", "low"]
	save.gfx = l[(l.find(save.gfx) + 1) % 4]
	save.tier = -1
	apply_gfx()
	store()

# 자동: 느리면 한 단계 낮추고, 처음 한동안 매끄러우면 한 번 올려 본다
func tune_gfx(real: float) -> void:
	if save.gfx != "auto" or real > .5: return
	watch += real
	if watch < 0: return
	slow = lerpf(slow, real, minf(1, real * 1.5))
	if watch > 1.5 and slow > 1 / 45.0 and view.quality > 0:
		save.tier = view.quality - 1
		apply_gfx()
		store()
	elif watch > 6 and slow < 1 / 56.0 and save.tier < 0:
		if view.quality < 2:
			view.set_quality(view.quality + 1)
			watch = -1.5
		else:
			save.tier = view.quality
			store()

# --- 진행 ---
func _process(dt: float) -> void:
	if race and (mode == "play" or race.demo): tune_gfx(dt)
	dt = minf(dt, .1)
	var live := mode == "play" or (race and race.demo)
	if live and race:
		if mode == "play": read_input()
		acc += dt
		while acc >= 1 / 60.0:
			acc -= 1 / 60.0
			race.step(1 / 60.0)
			if race.demo: race.ev.clear()
			else: events()
		view.sync(dt)
		if mode == "play" and race.over: result()
	var k := race.me if race else null
	sfx.drive(mode == "play" and k != null and race.count < 3, k.v if k else 0.0, k != null and k.drift != 0, k != null and k.boost > 0)

func read_input() -> void:
	var h := hud.held.values()
	var l := h.has("left") or Input.is_key_pressed(KEY_LEFT) or Input.is_physical_key_pressed(KEY_A)
	var r := h.has("right") or Input.is_key_pressed(KEY_RIGHT) or Input.is_physical_key_pressed(KEY_D)
	race.in_steer = float(r) - float(l)
	race.in_drift = h.has("drift") or Input.is_key_pressed(KEY_SHIFT)

func events() -> void:
	for e in race.ev:
		var mine: bool = e[1] == race.me
		match e[0]:
			"wall": if mine: view.shake = .5
			"lap": if mine and race.lap_of(race.me) == race.laps: tune(1.07) # 마지막 바퀴는 빠르게
			"hit":
				if mine:
					view.shake = 1.2
					hud.note("%s에 맞았다!" % e[2], Color("ff8a7c"))
			"use": if mine: hud.note(D.ITEMS[e[2]] + "!", Color("d8c0ff"))
		if e[2] != "" and mine and e[0] in ["lap", "snap", "block", "rocket", "storm", "turn"]: hud.note(e[2], Color("ffc928"))
		if mine or (e[0] == "hit" and absf(e[1].prog - race.me.prog) < 40): sfx.play(e[0], 1.0 + mini(race.me.coins % 10, 9) * .04 if e[0] == "coin" else 1.0)
	race.ev.clear()

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE or e.physical_keycode == KEY_P:
			if mode == "play": show_pause()
			elif mode == "pause": play()
		elif mode == "play":
			if e.keycode == KEY_CTRL or e.physical_keycode == KEY_X: race.in_boost = true
			elif e.physical_keycode == KEY_Z or e.keycode == KEY_SPACE: race.in_item = true
		if e.keycode in [KEY_LEFT, KEY_RIGHT, KEY_SHIFT]: hud.touch = false
	if mode != "play": return
	if e is InputEventScreenTouch:
		hud.touch = true
		press(e.index, e.position, e.pressed)
	elif e is InputEventScreenDrag: slide(e.index, e.position)
	elif e is InputEventMouseButton and e.device != InputEvent.DEVICE_ID_EMULATION and e.button_index == MOUSE_BUTTON_LEFT: press(99, e.position, e.pressed)
	elif e is InputEventMouseMotion and e.device != InputEvent.DEVICE_ID_EMULATION: slide(99, e.position)

func press(i: int, p: Vector2, down: bool) -> void:
	if not down:
		hud.held.erase(i)
		return
	var k := hud.pad_at(p)
	if k == "": return
	hud.held[i] = k
	match k:
		"boost": race.in_boost = true
		"item": race.in_item = true
		"pause": show_pause()

func slide(i: int, p: Vector2) -> void: # 방향 단추 사이는 손가락을 밀어서 바꾼다
	if hud.held.get(i, "") in ["left", "right"]:
		var k := hud.pad_at(p)
		if k in ["left", "right"]: hud.held[i] = k

func _notification(what: int) -> void:
	if (what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT) and mode == "play": show_pause()

func play() -> void:
	clear("play")

func start_race(kind: String) -> void:
	run.next = kind
	race = Race.new()
	race.setup(run, kind)
	view.setup(race)
	hud.setup(race)
	hud.run = run
	tune()
	play()

func tune(pitch := 1.0) -> void:
	sfx.song(["beach", "maple", "neon"][clampi(int(race.stage / 3.0), 0, 2)], pitch)

func demo() -> void:
	var r := D.new_run(save.kart, {})
	r.stage = [0, 3, 6].pick_random()
	race = Race.new()
	race.setup(r, "speed", true)
	race.count = .01
	view.setup(race)
	tune()

func result() -> void:
	var k := race.me
	var ok: bool = k.done <= race.conf.need
	run.races += 1
	run.time += race.time
	var mul: float = 1 + .3 * int(run.parts.get("sticker", 0))
	var prize := int(([50, 36, 26, 18, 8, 8, 8, 8][k.done - 1] * minf(race.conf.coin, 1.5) + k.coins * 1.5) * mul)
	var stars := maxi(0, 4 - k.done) + (6 if race.conf.kind == "boss" and ok else 0)
	run.coins += prize
	run.stars += stars
	if k.done == 1: run.wins += 1
	var boss: bool = race.conf.kind == "boss"
	var rare: bool = race.conf.get("rare", false)
	if ok: run.stage += 1
	else: run.lives -= 1
	sfx.play("finish" if ok else "over")
	if run.stage >= D.STAGES or run.lives <= 0:
		finish(run.stage >= D.STAGES)
		return
	checkpoint(rare if ok else false, ok)
	var b := panel("result")
	head(b, ("숙적을 꺾었다!" if boss else "%d등으로 통과!" % k.done) if ok else ("%s에게 졌다" % race.karts[0].name if boss else "%d등, 탈락" % k.done))
	var rows := race.ranked()
	var tx := ""
	for i in mini(rows.size(), 8):
		var o: Race.Kart = rows[i]
		var left: float = race.laps * race.track.length - o.prog
		var sec: float = o.finish if o.done > 0 and o.finish > 0 else race.time + maxf(0, left) / maxf(20, o.v) # 아직 달리는 카트는 예상 기록
		tx += "%d  %s  %d:%04.1f\n" % [i + 1, o.name, int(sec / 60), fmod(sec, 60)]
	label(b, tx.strip_edges(), 28)
	label(b, "코인 +%d  /  별 +%d" % [prize, stars], 34, BLUE)
	if not ok: label(b, "남은 도전 기회 %d번. 같은 단계를 새 트랙에서 다시 달린다." % run.lives, 26, RED)
	button(b, "부품 고르기" if ok else "다시 도전 준비", func(): next_step())

# 경기 사이 상태를 저장해, 껐다 켜도 같은 자리에서 잇는다
func checkpoint(rare: bool, pick: bool) -> void:
	run.pick = pick
	run.rare = rare
	save.run = run.duplicate(true)
	store()

func next_step() -> void:
	if run.get("pick", false):
		show_pick("부품을 하나 달자", run.get("rare", false), func():
			checkpoint(false, false)
			show_route())
	else: show_route()

func finish(win: bool) -> void:
	save.stars += run.stars + (15 if win else 0)
	save.best = maxi(int(save.best), run.stage)
	save.runs += 1
	save.wins += int(win)
	save.run = {}
	store()
	var b := panel("over")
	head(b, "시즌 챔피언!" if win else "시즌 종료")
	label(b, "세 대륙의 숙적을 모두 꺾었다." if win else "%s %d번째 경기에서 멈췄다." % [D.WORLDS[int(run.stage / 3.0)].name, run.stage % 3 + 1], 28)
	label(b, "달린 경기 %d  /  1등 %d번  /  부품 %d개\n주행 시간 %d분 %02d초" % [run.races, run.wins, run.parts.values().reduce(func(x, y): return x + int(y), 0), int(run.time / 60), int(run.time) % 60], 28)
	label(b, "별 +%d  (모두 %d)" % [run.stars + (15 if win else 0), save.stars], 40, BLUE)
	button(b, "새 시즌 시작", show_garage)
	button(b, "별로 강화하기", show_meta, BLUE)
	button(b, "처음으로", show_title, BLUE)

# --- 화면 ---
func clear(m: String) -> void:
	mode = m
	if screen: screen.queue_free()
	screen = null
	hud.held.clear()
	hud.visible = m in ["play", "pause"]

func panel(m: String, bare := false) -> VBoxContainer:
	clear(m)
	screen = Control.new()
	layer.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if not bare:
		var bg := ColorRect.new()
		bg.color = Color(INK, .55)
		screen.add_child(bg)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sc := ScrollContainer.new()
	screen.add_child(sc)
	sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var cen := CenterContainer.new()
	cen.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.add_child(cen)
	var p := PanelContainer.new()
	var s := StyleBoxFlat.new()
	s.bg_color = PAPER
	s.set_corner_radius_all(22)
	s.set_content_margin_all(24)
	s.border_width_top = 14
	s.border_color = Color("ffc928")
	p.add_theme_stylebox_override("panel", StyleBoxEmpty.new() if bare else s)
	p.custom_minimum_size.x = 980 if wide() else 668
	cen.add_child(p)
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", 14)
	p.add_child(b)
	return b

func row(b: Control) -> BoxContainer: # 가로 화면이면 옆으로, 세로면 아래로
	var r := BoxContainer.new()
	r.vertical = not wide()
	r.add_theme_constant_override("separation", 14)
	b.add_child(r)
	return r

func label(b: Control, t: String, z := 28, c := INK, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = t
	l.horizontal_alignment = align
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", z)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	return l

func head(b: Control, t: String) -> void:
	label(b, t, 50)

func box(c: Color, edge: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(14)
	s.set_content_margin_all(14)
	s.border_width_bottom = 8
	s.border_color = edge
	return s

func button(b: Control, t: String, f: Callable, c := RED, off := false, z := 32, h := 80) -> Button:
	var q := Button.new()
	q.text = t
	q.disabled = off
	q.custom_minimum_size.y = h
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.mouse_filter = Control.MOUSE_FILTER_PASS # 단추 위에서도 목록을 밀 수 있게
	q.add_theme_font_override("font", font)
	q.add_theme_font_size_override("font_size", z)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: q.add_theme_color_override(k, Color.WHITE)
	q.add_theme_color_override("font_disabled_color", Color("e4e8f0"))
	q.add_theme_stylebox_override("normal", box(c, c.darkened(.35)))
	q.add_theme_stylebox_override("hover", box(c.lightened(.08), c.darkened(.35)))
	q.add_theme_stylebox_override("pressed", box(c.darkened(.15), c.darkened(.15)))
	q.add_theme_stylebox_override("disabled", box(Color("6f7a90"), Color("5a6478")))
	var foc := StyleBoxFlat.new()
	foc.draw_center = false
	foc.set_border_width_all(4)
	foc.set_corner_radius_all(14)
	foc.border_color = Color("ffc928")
	q.add_theme_stylebox_override("focus", foc)
	q.pressed.connect(func():
		sfx.play("tap")
		f.call())
	b.add_child(q)
	return q

func show_title() -> void:
	if race == null or not race.demo: demo()
	var b := panel("title", true)
	var h := label(b, "뱅글카트 런", 92 if not wide() else 84, Color("ffc928"))
	h.add_theme_constant_override("outline_size", 26)
	h.add_theme_color_override("font_outline_color", INK)
	var s := label(b, "드리프트로 부스터를 모아 아홉 경기를 살아남아라", 30, Color.WHITE)
	s.add_theme_constant_override("outline_size", 12)
	s.add_theme_color_override("font_outline_color", INK)
	var gap := Control.new()
	gap.custom_minimum_size.y = 150 if wide() else clampf(get_viewport().get_visible_rect().size.y - 740, 140, 700)
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(gap)
	var r := row(b)
	if not save.run.is_empty():
		button(r, "이어서 달리기 (%d번째 경기)" % (save.run.stage + 1), func():
			run = save.run.duplicate(true)
			next_step())
	button(r, "새 시즌", show_garage, RED if save.run.is_empty() else BLUE)
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 14)
	b.add_child(r2)
	button(r2, "강화 (별 %d)" % save.stars, show_meta, BLUE)
	button(r2, "조작법", show_help.bind("title"), BLUE)
	button(r2, "소리 켜기" if save.mute else "소리 끄기", func():
		toggle_mute()
		show_title(), BLUE)
	button(b, gfx_name(), func():
		next_gfx()
		show_title(), BLUE, false, 26, 64)

func toggle_mute() -> void:
	save.mute = not save.mute
	sfx.mute = save.mute
	tune()
	store()

func show_garage() -> void:
	var b := panel("garage")
	head(b, "누구와 달릴까?")
	showroom(b)
	var r := row(b)
	for id in D.KARTS:
		var k: Dictionary = D.KARTS[id]
		var own: bool = save.karts.has(id)
		var t: String = "%s%s\n%s" % [k.name, "  (선택됨)" if save.kart == id else "" if own else "  별 %d개" % k.cost, k.t]
		button(r, t, func():
			if not own:
				save.stars -= k.cost
				save.karts.append(id)
			save.kart = id
			store()
			show_garage(), RED if save.kart == id else BLUE, not own and save.stars < k.cost, 25 if wide() else 29, 130)
	button(b, "시즌 시작", func():
		run = D.new_run(save.kart, save.meta)
		save.run = {}
		var go := func():
			if save.seen: start_race("speed")
			else:
				save.seen = true
				store()
				show_help("first")
		if int(save.meta.get("start", 0)) > 0: show_pick("후원사의 선물", false, go)
		else: go.call())
	button(b, "돌아가기", show_title, BLUE)

# 카트 3대를 돌려 보여 주는 작은 3D 전시대
func showroom(b: Control) -> void:
	var c := SubViewportContainer.new()
	c.stretch = true
	c.custom_minimum_size.y = 170 if wide() else 250
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)
	var v := SubViewport.new()
	v.own_world_3d = true
	v.transparent_bg = true
	c.add_child(v)
	var cam := Camera3D.new()
	cam.fov = 32
	cam.keep_aspect = Camera3D.KEEP_WIDTH if not wide() else Camera3D.KEEP_HEIGHT
	v.add_child(cam)
	cam.position = Vector3(0, 3.6, 15.5 if not wide() else 7.6)
	cam.rotation.x = -.17 if not wide() else -.28
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-.8, .5, 0)
	sun.light_energy = 1.3
	v.add_child(sun)
	var fill := DirectionalLight3D.new()
	fill.rotation = Vector3(-.3, -1.2, 0)
	fill.light_energy = .5
	v.add_child(fill)
	var i := 0
	for id in D.KARTS:
		var k: Dictionary = D.KARTS[id]
		var n := MeshInstance3D.new()
		n.mesh = Models.kart(id, Color(k.col), Color(k.body))
		n.position.x = (i - 1) * 3.0 * (1.0 if not wide() else 1.75)
		n.rotation.y = PI - .5
		n.scale = Vector3.ONE * (1.12 if save.kart == id else .85)
		v.add_child(n)
		if save.kart == id: n.create_tween().set_loops().tween_property(n, "rotation:y", TAU, 5.0).as_relative()
		i += 1

func show_help(back: String) -> void:
	var b := panel("help")
	head(b, "달리는 법")
	for t in ["가속은 저절로 된다. 왼손으로 방향만 잡자.", "코너에서 방향을 누른 채 [드리프트]를 누르고 있으면 미끄러지며 게이지가 찬다.", "코너가 끝날 때 드리프트를 놓으면 순간 부스터! 길게 끌면 불꽃이 파랑, 주황으로 바뀌며 더 세진다.", "파란 발판은 가속, 줄무늬 점프대는 도약.", "게이지가 가득 차면 부스터 하나. 직선에서 터뜨리자.", "출발 신호 직전에 부스터를 누르면 출발 부스터!", "경기마다 부품을 골라 카트를 키운다. 도전 기회가 다 떨어지면 시즌이 끝난다."]:
		label(b, t, 28, INK, HORIZONTAL_ALIGNMENT_LEFT)
	label(b, "키보드: 방향키  /  Shift 드리프트  /  Ctrl/X 부스터  /  Z 아이템", 24, BLUE)
	button(b, "출발선으로" if back == "first" else "알겠다", start_race.bind("speed") if back == "first" else show_title if back == "title" else show_pause)

func show_meta() -> void:
	var b := panel("meta")
	head(b, "별로 강화하기")
	label(b, "가진 별 %d개  /  시즌이 끝나도 남는 힘" % save.stars, 28, BLUE)
	var g := GridContainer.new()
	g.columns = 2 if wide() else 1
	g.add_theme_constant_override("h_separation", 14)
	g.add_theme_constant_override("v_separation", 12)
	b.add_child(g)
	for id in D.META:
		var m: Dictionary = D.META[id]
		var l := int(save.meta.get(id, 0))
		var c: int = m.cost * (l + 1)
		var full: bool = l >= m.max
		button(g, "%s %d/%d  /  %s\n%s" % [m.name, l, m.max, "완성" if full else "별 %d" % c, m.t], func():
			save.stars -= c
			save.meta[id] = l + 1
			store()
			sfx.play("pick")
			show_meta(), BLUE, full or save.stars < c, 27, 104)
	button(b, "돌아가기", show_title)

func part_text(id: String) -> String:
	var p: Dictionary = D.PARTS[id]
	var lv := int(run.parts.get(id, 0))
	return "%s%s%s\n%s" % [p.name, " %d단계" % (lv + 1) if p.max > 1 else "", "  (희귀)" if p.has("rare") else "", p.t]

func add_part(id: String) -> void:
	run.parts[id] = int(run.parts.get(id, 0)) + 1
	sfx.play("pick")

func show_pick(t: String, rare: bool, done: Callable) -> void:
	var ids := D.roll_parts(run, 3, rare)
	if ids.is_empty():
		run.coins += 50
		done.call()
		return
	var b := panel("pick")
	head(b, t)
	var r := row(b)
	for id in ids:
		button(r, part_text(id), func():
			add_part(id)
			done.call(), PURPLE if D.PARTS[id].has("rare") else BLUE, false, 29, 150)
	if run.rerolls > 0:
		button(b, "다시 뽑기 (%d번 남음)" % run.rerolls, func():
			run.rerolls -= 1
			save.run = run.duplicate(true)
			store()
			show_pick(t, rare, done), Color("56617a"))

func show_route() -> void:
	var kinds := ["boss"]
	if run.stage % 3 != 2:
		kinds = ["speed", "item", "rain", "gold", "crowd"]
		kinds.shuffle()
		kinds = kinds.slice(0, 2)
	var shop := D.roll_parts(run, 1, randf() < .3)
	draw_route(kinds, {"id": shop[0] if shop else "", "sold": shop.is_empty()})

func draw_route(kinds: Array, shop: Dictionary) -> void:
	var b := panel("route")
	var W: Dictionary = D.WORLDS[int(run.stage / 3.0)]
	head(b, "%s %d/3" % [W.name, run.stage % 3 + 1])
	label(b, "도전 기회 %d  /  코인 %d  /  시즌 %d/%d" % [run.lives, run.coins, run.stage + 1, D.STAGES], 27, BLUE)
	var r := row(b)
	for k in kinds:
		var q: Dictionary = D.RACES[k]
		var t: String = "%s\n%s" % [q.name, q.t]
		if k == "boss": t = "숙적전: %s\n%s. 먼저 들어와야 이긴다" % [D.BOSSES[int(run.stage / 3.0)].name, D.BOSSES[int(run.stage / 3.0)].t]
		button(r, t, start_race.bind(k), RED, false, 30, 140)
	label(b, "정비 (코인으로)", 26)
	var g := row(b)
	if shop.id != "":
		var c := 95 if D.PARTS[shop.id].has("rare") else 65
		button(g, "팔림" if shop.sold else "%s\n코인 %d" % [part_text(shop.id), c], func():
			run.coins -= c
			shop.sold = true
			add_part(shop.id)
			checkpoint(false, false)
			draw_route(kinds, shop), PURPLE if D.PARTS[shop.id].has("rare") else BLUE, shop.sold or run.coins < c, 26, 130)
	button(g, "도전 기회 +1\n코인 110", func():
		run.coins -= 110
		run.lives += 1
		sfx.play("pick")
		checkpoint(false, false)
		draw_route(kinds, shop), BLUE, run.coins < 110, 26, 100)

func show_pause() -> void:
	var b := panel("pause")
	head(b, "잠깐 멈춤")
	if run.parts.is_empty(): label(b, "아직 단 부품이 없다", 26)
	for id in run.parts: label(b, "%s %d  /  %s" % [D.PARTS[id].name, run.parts[id], D.PARTS[id].t], 24, INK, HORIZONTAL_ALIGNMENT_LEFT)
	button(b, "계속 달리기", play)
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", 14)
	b.add_child(r)
	button(r, "조작법", show_help.bind("pause"), BLUE)
	button(r, "소리 켜기" if save.mute else "소리 끄기", func():
		toggle_mute()
		show_pause(), BLUE)
	button(b, gfx_name(), func():
		next_gfx()
		show_pause(), BLUE, false, 26, 64)
	button(b, "처음 화면으로 (이 경기는 다시 달림)" if not save.run.is_empty() else "처음 화면으로 (첫 경기는 저장되지 않음)", show_title, BLUE)
