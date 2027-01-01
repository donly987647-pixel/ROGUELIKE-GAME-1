extends SceneTree
# 상점, 장비창, 내 정보만 빨리 찍는다: xvfb-run godot --fixed-fps 30 ... -s tests/looks.gd -- <폴더>
var m: Node
var out := ""
func _initialize() -> void: go()
func snap(t: String, n := 14) -> void:
	for i in n: await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, t])
func press(t: String) -> void:
	for b in m.ui.picks(): if b.text.begins_with(t):
		b.pressed.get_connections()[0].callable.call()
		return
	print("  실패 단추 없음: ", t)
func go() -> void:
	out = OS.get_cmdline_user_args()[0]
	m = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://looks%d.json" % root.size.x
	for e in ["", ".bak", ".old"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
	for i in 5: await process_frame
	var v: Vault = m.v
	var ui: Ui = m.ui
	v.save.tier = 3
	v.save.gold = 25210
	v.save.mats = 138
	for i in 36: v.own(Loot.roll(["mob", "elite", "boss"][i % 3], 1 + i % 3, i % 3, 0, 0, v.rng, 6 + i / 2))
	v.best_set()
	for i in 3: v.own(Loot.roll("boss", 3, i, 40, 0, v.rng, 40))
	m.town()
	m.enter("sell")
	await snap("town")
	var st: Stall = ui.get_child(-1)
	st.pick = [2, -1]
	st.build()
	await snap("town2")
	st.purchase()
	await snap("town3", 5)
	ui.gacha(func(): ui.shop())
	await snap("gacha", 24)
	(ui.find_child("gacha", false, false) as Gacha).go(1, false)
	await snap("gacha2", 50)
	press("")
	ui.gear(m.resume, "bag")
	await snap("bag")
	ui.pick = v.save.items[-1].id
	ui.order = "strong"
	ui.redo()
	await snap("bag2")
	ui.gear(m.resume, "me")
	await snap("me")
	ui.gear(m.resume, "bag")
	await snap("bag")
	v.begin(2)
	v.run.act = 1
	v.run.kind = "shop"
	v.run.gold = 900
	v.run.hp = 40
	for id in ["jam", "cherry", "bee", "fondue", "toast"]: if D.RELIC.has(id): v.relic(id)
	v.stock()
	m.play()
	m.hold(m.ui.shop)
	await snap("run")
	st = ui.get_child(-1)
	st.pick = [-1, 0]
	st.build()
	await snap("run2")
	ui.gear(m.resume, "me")
	await snap("me2")
	ui.pick = -1
	ui.gear(m.resume, "bag")
	await snap("runbag")
	m.resume()
	for i in 3:
		var it := Loot.roll("boss", 3, 1, 60, 0, v.rng, 60 + i)
		v.stamp(it)
		v.take(it)
		m.got(it)
	await snap("hud", 6)
	quit()
