extends SceneTree
# 실제 메뉴 단추를 눌러 시즌을 끝까지 진행한다 (화면 전환·저장·이어하기 확인).
# godot --headless --fixed-fps 10 -s tests/flow.gd -- [good|bad]
const Bot := preload("res://tests/bot.gd")
var main
var seen := {}
var good := true
var frames := 0
var reloaded := false

func _initialize() -> void:
	good = not OS.get_cmdline_user_args().has("bad")
	DirAccess.remove_absolute("user://kart.json")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _process(_d: float) -> bool:
	frames += 1
	if frames > 20000:
		print("시간 초과: ", main.mode)
		quit(1)
		return true
	seen[main.mode] = seen.get(main.mode, 0) + 1
	main.set_process(false) # 주행은 아래에서 직접 돌린다 (키 입력 처리와 겹치지 않게)
	if main.mode == "play":
		if good and main.run.stage == 0 and main.run.parts.is_empty(): # 끝까지 가 보려고 강한 부품을 준다
			main.run.parts = {"engine": 4, "gauge": 4, "turbo": 3, "tank": 3}
			main.race.st = main.D.stats(main.run)
		for i in 5: # 한 프레임에 여러 틱을 직접 돌린다
			if good: Bot.drive(main.race, 1.0)
			else: main.race.in_steer = 0.0
			main.race.step(1 / 60.0)
			main.events()
		main.view.sync(.08)
		if main.race.over: main.result()
		return false
	if main.mode == "route" and main.run.stage == 4 and not reloaded: # 앱을 껐다 켠 것처럼
		reloaded = true
		main.free()
		main = load("res://main.tscn").instantiate()
		root.add_child(main)
		return false
	if main.mode == "over":
		print("완료 %s 단계 %d 저장 별 %d 화면 %s" % ["good" if good else "bad", main.run.stage, main.save.stars, seen])
		quit(0 if (main.run.stage == 9) == good and main.save.run.is_empty() else 1)
		return true
	var bs: Array = main.screen.find_children("*", "Button", true, false).filter(func(b): return not b.disabled and not b.is_queued_for_deletion())
	var order := ["이어서", "새 시즌", "시즌 시작", "출발선으로", "부품 고르기", "다시 도전", "계속"]
	for o in order:
		for b in bs:
			if name_of(b).begins_with(o):
				b.pressed.emit()
				return false
	if main.mode == "route": bs = bs.filter(func(b): return ["전", "경주", "난장판", "코인"].any(func(w): return name_of(b).contains(w)))
	bs.pick_random().pressed.emit()
	return false

func name_of(b: Button) -> String: # 카드는 글자가 자식에 있어 이름표를 읽는다
	return b.get_meta("t", b.text)
