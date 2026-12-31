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
func _process(_d: float) -> bool:
	n += 1
	if n == 59 and (m.arena.hero == null or m.arena.paused) and late < 600: # 막 소개를 A로 넘기고 방에 들어설 때까지
		n = 58
		late += 1
		if m.ui.now == "voyage" and late % 20 == 0:
			seen = true
			hit(JOY_BUTTON_A)
			hit(JOY_BUTTON_A, false)
	var who := root.gui_get_focus_owner()
	match n:
		10: hit(JOY_BUTTON_DPAD_DOWN); hit(JOY_BUTTON_DPAD_DOWN, false)
		14: ok(m.ui.pad and who is Button, "패드를 만지면 단추가 골라진다 (%s)" % (who.text if who else "없음"))
		15: m.ui.focus()
		16: hit(JOY_BUTTON_A)
		18: hit(JOY_BUTTON_A, false)
		24: ok(m.ui.now == "hunt" and who and who.text == "출발", "A로 사냥 시작, 출발에 놓인다")
		25: hit(JOY_BUTTON_B); hit(JOY_BUTTON_B, false)
		30: ok(m.ui.now == "town", "B로 뒤로"); m.ui.gear(m.ui.town)
		34: hit(JOY_BUTTON_DPAD_DOWN); hit(JOY_BUTTON_DPAD_DOWN, false)
		38: ok(who != null and m.ui.now == "gear", "장비창에서도 움직인다"); m.ui.town()
		44: hit(JOY_BUTTON_A); hit(JOY_BUTTON_A, false)
		50: hit(JOY_BUTTON_A); hit(JOY_BUTTON_A, false)
		60: ok(m.arena.hero != null and not m.arena.paused and seen, "막 소개를 넘기고 판이 시작된다"); x0 = m.arena.hero.p.x; tilt(JOY_AXIS_LEFT_X, 1.0)
		80: ok(m.arena.hero.p.x > x0 + .5, "스틱으로 이동"); hit(JOY_BUTTON_A)
		82: ok(m.arena.hero.dash > 0, "A로 대시"); hit(JOY_BUTTON_A, false); tilt(JOY_AXIS_LEFT_X, 0.0)
		110: hit(JOY_BUTTON_X)
		114: ok(m.arena.hero.act.get("id", "") == "atk", "X로 공격"); hit(JOY_BUTTON_X, false)
		170: hit(JOY_BUTTON_Y)
		173: ok(m.arena.hero.cd[0] > 0, "Y로 기술"); hit(JOY_BUTTON_Y, false); hit(JOY_BUTTON_START)
		180: ok(m.arena.paused and m.ui.now == "paused" and who, "START로 멈춤"); hit(JOY_BUTTON_START, false); hit(JOY_BUTTON_B)
		186: ok(not m.arena.paused, "B로 계속"); hit(JOY_BUTTON_B, false); m.hold(func(): m.ui.boons(m.v.boon_choices()))
		192: hit(JOY_BUTTON_A); hit(JOY_BUTTON_A, false)
		196: ok(m.ui.now == "boons" and m.v.run.boons.is_empty(), "축복은 잠깐 눌리지 않는다")
		260: hit(JOY_BUTTON_A); hit(JOY_BUTTON_A, false)
		270:
			ok(m.v.run.boons.size() == 1, "그 뒤에는 골라진다")
			print("결과: ", "모두 통과" if bad == 0 else "실패 %d" % bad)
			quit(bad)
	return false
