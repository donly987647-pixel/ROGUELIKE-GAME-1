extends SceneTree
# 마을 건물 사이를 모두 걸어서 갈 수 있는지: godot --headless --fixed-fps 60 --path . -s tests/town.gd
func _initialize() -> void: go()
func go() -> void:
	var m: Node = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://test_town.json"
	for e in ["", ".bak", ".old"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
	for i in 90: await process_frame
	var fails := 0
	var a: Arena = m.arena
	var got := [""]
	a.visited.disconnect(m.visit) # 창을 열지 않고 걷기만 본다
	a.visited.connect(func(id): got[0] = id)
	var ids := Arena.PLACES.keys()
	for from in ids:
		for to in ids:
			if from == to: continue
			if m.ui.now: m.on_act("close", null)
			a.paused = false
			a.hero.p = a.door(from)
			a.route.clear()
			got[0] = ""
			a.goal = to
			a.goal_t = 14.0 # 게임과 같은 제한 시간
			for i in 900:
				await process_frame
				if got[0]: break
			if got[0] != to:
				fails += 1
				print("  실패 %s → %s (멈춘 곳 %s)" % [from, to, a.hero.p])
	for w in [["pet", "sell"], ["sell", "gate"], ["gate", "gacha"], ["gacha", "wear"], ["codex", "smith"]]: # 나란히 선 건물 사이로 걸어서 지나간다
		var l: Dictionary = Arena.PLACES[w[0]]
		var r: Dictionary = Arena.PLACES[w[1]]
		a.goal = ""
		a.hero.p = Vector2((l.p.x + l.w + r.p.x - r.w) / 2, l.p.y + 1.5)
		a.pad.move = Vector2.UP
		for i in 120:
			a.pad.move = Vector2.UP
			await process_frame
		a.pad.move = Vector2.ZERO
		if a.hero.p.y > l.p.y - 2.9:
			fails += 1
			print("  실패 %s와 %s 사이를 못 지나간다 (%s)" % [w[0], w[1], a.hero.p])
	print("결과: ", "건물 %d곳 사이를 모두 걸어간다" % ids.size() if fails == 0 else "실패 %d" % fails)
	quit(1 if fails else 0)
