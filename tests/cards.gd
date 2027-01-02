extends SceneTree
# 유물 카드의 글이 하나도 잘리지 않는가, 전설이 떨어지면 세상이 멈추는가
# godot --headless --fixed-fps 60 --path . -s tests/cards.gd -- 1280x720 [몇 번째/몇 묶음]
var bad := 0
func ok(x: bool, t: String) -> void:
	if not x: bad += 1
	print("통과  " if x else "실패  ", t)
func _initialize() -> void: go()
func wait(n: int) -> void: for i in n: await process_frame
func go() -> void:
	var z := (OS.get_cmdline_user_args() + PackedStringArray(["1280x720"]))[0]
	await process_frame
	root.size = Vector2i(int(z.split("x")[0]), int(z.split("x")[1]))
	var m = load("res://scripts/main.gd").new(); m.bot = true; m.file = "user://cards%s.json" % z
	for x in ["", ".bak"]: if FileAccess.file_exists(m.file + x): DirAccess.remove_absolute(m.file + x)
	root.add_child(m)
	await wait(10)
	var v: Vault = m.v
	var ui: Ui = m.ui
	v.begin(1); m.play(); await wait(3); m.arena.paused = true; m.arena.set_process(false) # 카드를 넘기는 동안 쓰러지지 않게
	var ids: Array = D.RELIC.keys()
	for n in [3, 4]:
		var cut := []
		for i in range(0, ids.size(), n):
			var l: Array = ids.slice(i, i + n)
			while l.size() < n: l.append(ids[l.size()])
			ui.relics(l, "room"); await wait(3)
			var j := 0
			for q: Control in ui.find_children("*", "VBoxContainer", true, false).filter(func(x): return x.has_meta("words")):
				var card: Rect2 = q.get_parent().get_global_rect()
				for c: Control in q.get_children():
					if c.get_global_rect().end.y > card.end.y - 14 or c.get_global_rect().position.y < card.position.y + 16: cut.append(l[j]); break
				j += 1
			if j != n: cut.append("카드 %d장" % j)
		ok(cut.is_empty(), "%s 카드 %d장씩: 유물 %d개의 글이 모두 카드 안에 들어간다 %s" % [z, n, ids.size(), cut.slice(0, 12)])
	# 전설이 떨어지면 멈춘다
	ui.clear(""); m.play(); m.bot = false
	var a: Arena = m.arena
	a.set_process(false); a.live = true; a.showy = true; a.waves.clear(); a.foes.clear(); a.shots.clear(); a.zones.clear()
	a.hero.p = a.hero.p; a.paused = false; a.stop = 0; a.slowmo = 0
	a.spawn(D.FOE.keys()[0], a.hero.p + Vector2(1.5, 0))
	a.put({"it": Loot.unique("doom", v.rng)}, a.hero.p + Vector2(3, 0), 1.0)
	ok(a.hush >= 1.0, "싸우는 중에 전설 이상이 떨어지면 멈춘다 (%.1f초)" % a.hush)
	var hp: float = a.hero.hp; var at: Vector2 = a.hero.p; var t := 0
	while a.hush > 0 and t < 300: a._process(1 / 60.0); t += 1
	ok(t >= 55 and a.hero.hp == hp and a.hero.p == at and a.hero.safe > .5, "멈춘 동안 다치지 않고, 다시 움직일 때 잠깐 안전하다 (%d장면)" % t)
	a.put({"it": Loot.unique("doom", v.rng)}, a.hero.p + Vector2(3, 0), 1.0)
	a.hero.want.dash = .2; a._process(1 / 60.0)
	ok(a.hush <= 0, "대시를 누르면 바로 이어진다")
	a.hero.want.erase("dash"); a.put({"it": Loot.plain("ring", 2, v.rng)}, a.hero.p, 1.0)
	ok(a.hush <= 0, "낮은 등급에는 멈추지 않는다")
	print("모두 통과" if bad == 0 else "실패 %d" % bad)
	quit(mini(bad, 1))
