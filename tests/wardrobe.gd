extends SceneTree
# 차림새, 장비 견주기, 추천 차림, 무기 고르기를 찍는다: xvfb-run godot --fixed-fps 30 ... -s tests/wardrobe.gd -- <폴더> [sheet|ui|play]
var m: Node
var out := ""
func _initialize() -> void: go()
func snap(t: String, n := 8) -> void:
	RenderingServer.render_loop_enabled = false # 기다리는 동안은 그리지 않는다. --fixed-fps가 있어야 한다
	for i in n - 4: await process_frame
	RenderingServer.render_loop_enabled = true
	for i in 4: await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, t])
func own(id: String, lv: int, q: int) -> Dictionary:
	var it := Loot.unique(id, lv, m.v.rng, q)
	m.v.own(it)
	return it
func go() -> void:
	var arg := OS.get_cmdline_user_args()
	out = arg[0]
	m = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://wardrobe%d%s.json" % [root.size.x, arg[1]]
	for e in ["", ".bak", ".old"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
	for i in 4: await process_frame
	if arg[1] == "sheet": await sheet()
	elif arg[1] == "ui": await window()
	else: await play()
	quit()
func sheet() -> void: # 망토와 허리띠와 옷을 입힌 모습
	for k in m.get_children(): if k is CanvasLayer: k.visible = false
	var l := CanvasLayer.new()
	l.layer = 90
	root.add_child(l)
	var c := Control.new()
	l.add_child(c)
	c.draw.connect(func():
		c.draw_rect(Rect2(0, 0, 1400, 1400), Color("9cc878"))
		var capes := Atlas.WEAR.keys().filter(func(k): return k.begins_with("cape") and k.length() < 7 or D.UNIQ.has(k) and D.UNIQ[k].slot == "cape")
		var belts := Atlas.WEAR.keys().filter(func(k): return k.begins_with("belt") or D.UNIQ.has(k) and D.UNIQ[k].slot == "belt")
		var tops := Atlas.WEAR.keys().filter(func(k): return k.begins_with("armor") or D.UNIQ.has(k) and D.UNIQ[k].slot == "armor")
		var arms := ["sword0", "great0", "bow0", "wand0", "dual0", "windblade", "great2", "bow2", "wand2", "dual2", "o_sword", "o_great", "o_bow", "o_wand", "o_dual"]
		for i in 48:
			var o := {"cape": capes[i % capes.size()], "belt": belts[i % belts.size()], "armor": tops[i % tops.size()], "weapon": arms[i % arms.size()], "boot": "boot1", "glove": "glove2"}
			if i % 3 == 0: o.helm = "helm1"
			if i >= 36: o.erase("cape")
			Hero.armed(c, Vector2(70 + i % 12 * 102, 130 + i / 12 * 165), i % 2, i % 12 >= 9, Hero.outfit(o), 3.0))
	c.queue_redraw()
	await snap("sheet")
func window() -> void:
	var v: Vault = m.v
	v.save.tier = 3
	v.save.gold = 25210
	for i in 40: v.own(Loot.roll(["mob", "elite", "boss"][i % 3], 1 + i % 3, i % 3, 0, 0, v.rng, 8))
	for k in ["choco_helm", "choco_armor", "choco_glove", "choco_belt"]: v.equip(own(k, 9, 4).id)
	for k in ["a_cape", "stormring", "hunterneck", "stormboots"]: v.equip(own(k, 9, 5).id)
	var sword := own("windblade", 9, 6)
	sword.plus = 12
	v.equip(sword.id)
	v.save.n.edge = 12
	var helm := own("bloodhelm", 12, 7)
	var great := own("earthrend", 9, 2)
	v.save.skilled = {"sword": 60, "great": 9, "bow": 3}
	v.save.rested = {"great": 1, "bow": 3, "wand": 2}
	m.town()
	await snap("town", 20)
	m.ui.gear(m.resume, "bag")
	await snap("bag")
	m.ui.pick = helm.id
	m.ui.redo()
	await snap("cmp")
	m.ui.pick = great.id
	m.ui.redo()
	await snap("cmpw")
	m.ui.pick = v.save.equip.cape
	m.ui.redo()
	await snap("one")
	m.ui.pick = -1
	var t := Time.get_ticks_msec()
	m.ui.fitting()
	print("추천 차림 %dms" % (Time.get_ticks_msec() - t))
	await snap("fit")
	m.ui.gear(m.resume, "me")
	await snap("me")
	m.resume()
	v.arm("bow")
	m.ui.hunt()
	await snap("hunt")
func play() -> void:
	var v: Vault = m.v
	m.hud.touch = true
	for k in ["a_cape", "stormring", "star_armor", "star_helm", "belt"]: if D.UNIQ.has(k): v.equip(own(k, 9, 5).id)
	for k in D.KINDS:
		v.arm(k)
		v.begin(1)
		m.play()
		m.hud.touch = true
		m.arena.hero.safe = 99
		if k != "sword": m.arena.pad.hold = true
		await snap("fight_" + k, 50 if k != "wand" else 54)
		m.town()
		v.leave()
