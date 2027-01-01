extends SceneTree
# 게임패드 시험: godot --headless --fixed-fps 60 --path . -s tests/pad.gd
var m: Node
var n := 0
var bad := 0
func ok(c: bool, t: String) -> void:
	print(("  통과 " if c else "  실패 ") + t)
	if not c: bad += 1
func hit(b: int, down := true) -> void:
	var e := InputEventJoypadButton.new()
	e.button_index = b
	e.pressed = down
	e.pressure = 1.0 if down else 0.0
	Input.parse_input_event(e)
func tilt(ax: int, x: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = ax
	e.axis_value = x
	Input.parse_input_event(e)
func _initialize() -> void:
	m = load("res://scripts/main.gd").new()
	m.file = "user://test_pad.json"
	for e in ["", ".bak"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
var x0 := 0.0
var late := 0
var seen := false
var hitx := false
var tale := false
func _process(_d: float) -> bool:
	n += 1
	if n == 5: ok(m.ui.now == "intro", "첫 화면이 뜬다")
	if n == 6: hit(JOY_BUTTON_A)
	if n == 7: hit(JOY_BUTTON_A, false)
	if n == 9 and (m.arena.paused or m.ui.now) and late < 200: # 마을로 넘어갈 때까지
		n = 8
		late += 1
		if m.ui.now == "story" and late % 12 == 0: # 시작 이야기도 A로 넘긴다
			tale = true
			hit(JOY_BUTTON_A)
			hit(JOY_BUTTON_A, false)
	if n == 10:
		late = 0
		ok(tale, "시작 이야기를 A로 넘긴다")
	if n == 59 and (m.arena.home or m.arena.paused or m.arena.into > 0) and late < 600: # 막 소개를 A로 넘기고 방에 들어설 때까지
		n = 58
		late += 1
		if m.ui.now == "voyage" and late % 20 == 0:
			seen = true
			hit(JOY_BUTTON_A)
			hit(JOY_BUTTON_A, false)
	var who := root.gui_get_focus_owner()
	if n > 110 and n < 126 and m.arena.hero.act.get("id", "") == "atk": hitx = true # 타격 멈춤과 겹치면 몇 프레임 늦게 나간다
	match n:
		10: m.arena.hero.p = Vector2(0, -4.1); tilt(JOY_AXIS_LEFT_Y, -1.0)
		45: tilt(JOY_AXIS_LEFT_Y, 0.0); ok(m.arena.spot == "gate", "마을에서 스틱으로 던전 문까지 걷는다")
		46: hit(JOY_BUTTON_X); hit(JOY_BUTTON_X, false)
		49: ok(m.ui.now == "hunt" and who and who.text == "출발", "X로 들어가면 출발에 놓인다"); hit(JOY_BUTTON_B); hit(JOY_BUTTON_B, false)
		52: ok(m.ui.now == "" and not m.arena.paused, "B로 뒤로"); hit(JOY_BUTTON_BACK); hit(JOY_BUTTON_BACK, false)
		54: hit(JOY_BUTTON_DPAD_DOWN); hit(JOY_BUTTON_DPAD_DOWN, false)
		55: ok(who != null and m.ui.now == "gear", "가방에서도 움직인다"); hit(JOY_BUTTON_B); hit(JOY_BUTTON_B, false)
		57: hit(JOY_BUTTON_X); hit(JOY_BUTTON_X, false)
		58: if late == 0: # 기다리는 동안 거듭 누르지 않게
			hit(JOY_BUTTON_A)
			hit(JOY_BUTTON_A, false)
		60: ok(not m.arena.home and not m.arena.paused and seen, "막 소개를 넘기고 판이 시작된다"); x0 = m.arena.hero.p.x; tilt(JOY_AXIS_LEFT_X, 1.0)
		80: ok(m.arena.hero.p.x > x0 + .5, "스틱으로 이동"); hit(JOY_BUTTON_A)
		82: ok(m.arena.hero.dash > 0, "A로 대시"); hit(JOY_BUTTON_A, false); tilt(JOY_AXIS_LEFT_X, 0.0)
		110: hit(JOY_BUTTON_X)
		126: ok(hitx, "X로 공격"); hit(JOY_BUTTON_X, false)
		170: hit(JOY_BUTTON_Y)
		195: ok(m.arena.hero.cd[0] > 0, "Y로 기술"); hit(JOY_BUTTON_Y, false); hit(JOY_BUTTON_START)
		202: ok(m.arena.paused and m.ui.now == "paused" and who, "START로 멈춤"); hit(JOY_BUTTON_START, false); hit(JOY_BUTTON_B)
		208: ok(not m.arena.paused, "B로 계속"); hit(JOY_BUTTON_B, false); m.reward("room", m.resume)
		214: hit(JOY_BUTTON_A); hit(JOY_BUTTON_A, false)
		218: ok(m.ui.now == "relics" and m.v.run.relics.is_empty(), "유물은 잠깐 눌리지 않는다")
		282: hit(JOY_BUTTON_A); hit(JOY_BUTTON_A, false)
		286: ok(m.ui.taste != "" and m.v.run.relics.is_empty(), "한 번 누르면 살펴보기만 한다"); hit(JOY_BUTTON_A); hit(JOY_BUTTON_A, false)
		296:
			ok(m.v.run.relics.size() == 1, "먹기를 눌러야 골라진다")
			print("결과: ", "모두 통과" if bad == 0 else "실패 %d" % bad)
			quit(bad)
	return false
