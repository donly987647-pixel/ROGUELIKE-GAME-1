extends SceneTree
# 마을 화면들(가방, 명예의 전당, 전리품 표, 길잡이, 결과)만 빨리 찍는다: ... -s tests/halls.gd -- <폴더>
var m: Node
var out := ""
func _initialize() -> void: go()
func snap(t: String, n := 8) -> void:
	for i in n: await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [out, t])
func go() -> void:
	out = OS.get_cmdline_user_args()[0]
	m = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://halls%d.json" % root.size.x
	for e in ["", ".bak", ".old"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
	for i in 5: await process_frame
	var v: Vault = m.v
	var ui: Ui = m.ui
	ui.intro()
	await snap("intro", 70)
	v.save.tier = 4
	v.save.wins = 2
	v.save.gold = 125210
	v.save.mats = 138
	v.save.level = 23
	v.save.xp = 400
	v.save.train = {"power": 8, "eye": 4}
	for b in ["cake", "mole", "rex", "sundae", "yeti"]: v.save.n["b_" + b] = 7 if b == "cake" else 2
	v.save.n.bosses = 20
	for i in 46: v.own(Loot.roll(["mob", "elite", "boss"][i % 3], 1 + i % 3, i % 3, 0, 0, v.rng, 6 + i / 2, -1, "rex"))
	for id in ["riceblade"]: if D.UNIQ.has(id): v.own(Loot.unique(id, 20, v.rng))
	for r in [6, 7]: v.own(Loot.unique(D.UNIQ.keys().filter(func(k): return D.UNIQ[k].r == r)[0], 20, v.rng))
	v.best_set()
	v.news()
	for i in 3: v.sell(v.save.items.filter(func(i): return not v.safe(i))[0].id)
	m.town()
	await snap("town")
	ui.hunt()
	await snap("hunt")
	ui.tier = 3
	Hall.foe = "rex"
	Hall.drops(ui, ui.hunt)
	await snap("drops")
	Hall.land = 5
	Hall.drops(ui, ui.hunt)
	await snap("common")
	for k in Hall.TABS:
		Hall.tab = k
		Hall.open(ui)
		await snap("hall_" + k)
	ui.gear(m.resume, "bag")
	await snap("bag")
	ui.pick = v.save.items.filter(func(i): return i.r == 7)[0].id
	ui.redo()
	await snap("bag2")
	ui.pick = -1
	ui.gear(m.resume, "smith")
	await snap("smith")
	ui.pick = v.save.items.filter(func(i): return not v.safe(i) and i.slot == "armor")[0].id
	v.at("armor").plus = 8
	ui.redo()
	await snap("smith2")
	for i in v.save.items.filter(func(i): return not v.safe(i)).slice(0, 9): v.store(i.id)
	ui.pick = -1
	ui.gear(m.resume, "stash")
	await snap("stash")
	ui.pick = v.save.stash[0].id
	ui.redo()
	await snap("stash2")
	ui.side = "bag"
	Help.show(ui, "bag", ui.redo)
	await snap("help")
	Help.show(ui, "town", ui.redo)
	await snap("help2")
	ui.guide()
	await snap("map")
	ui.unlocked(v.save.costumes.keys().slice(0, 4))
	await snap("titles")
	ui.codex(m.resume)
	await snap("codex")
	ui.tab = "odds"
	ui.codex(m.resume)
	await snap("odds")
	ui.dojo()
	await snap("dojo")
	m.enter("sell")
	await snap("shop")
	v.begin(3)
	v.run.boss = [5, 0, 0]
	v.run.xp = 900
	v.run.gold = 400
	for i in 4:
		var it := Loot.roll("boss", 3, i % 3, 60, 0, v.rng, 30)
		v.stamp(it)
		v.take(it)
	v.save.n.b_rex = 4
	var got := v.secure()
	got.note = 30
	got.wanted = Loot.unique("phoenix" if D.UNIQ.has("phoenix") else D.UNIQ.keys()[40], 20, v.rng)
	got.level = 2
	ui.secured(got, 0, false)
	await snap("secured", 60)
	quit()
