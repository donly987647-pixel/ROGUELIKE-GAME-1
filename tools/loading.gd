extends SceneTree
# 로딩 화면(web/shell.html)에 쓰는 그림을 게임의 그림으로 굽는다 → web/load/*.png
# xvfb-run -a godot --path . -s tools/loading.gd  (제목 그림은 그 뒤 128색으로 줄여 두었다)
const CELL := Vector2i(104, 104)
var view: SubViewport
func _initialize() -> void: go()
func shot(size: Vector2i, name: String, f: Callable) -> void:
	view.size = size
	var c := Control.new()
	c.size = size
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	c.draw.connect(f.bind(c))
	view.add_child(c)
	for i in 3: await process_frame
	view.get_texture().get_image().save_png("res://web/load/" + name + ".png")
	c.free()
func go() -> void:
	DirAccess.make_dir_recursive_absolute("res://web/load")
	FileAccess.open("res://web/load/.gdignore", FileAccess.WRITE)
	view = SubViewport.new()
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	await process_frame
	# 차림새 일곱 줄, 달리는 모습 네 칸
	await shot(Vector2i(CELL.x * 4, CELL.y * (Opening.ACT.size() + 1)), "hero", func(c: Control):
		var gear := {"weapon": "sword0"}
		for n in Opening.ACT.size() + 1:
			if n: for k in Opening.ACT[n - 1][2]: gear[k[0]] = k[1]
			var look := Hero.outfit(gear)
			for i in 4:
				var q := Vector2(CELL.x * i + 46, CELL.y * n + 98)
				Hero.doll(c, q, 2 + i, false, look, 2.0)
				Art.put(c, look.arm, q + Vector2(12, -16), Vector2(2, 2), -1.05 + [0.0, .08, 0.0, -.08][i]))
	# 길에 놓인 장비
	await shot(Vector2i(48 * Opening.ACT.size(), 48), "loot", func(c: Control):
		for n in Opening.ACT.size(): Art.fit(c, "i_" + Opening.ACT[n][2][0][1], Vector2(48 * n + 24, 24), 44))
	await shot(Vector2i(1280, 260), "logo", func(c: Control): Ui.logo(c, 20.0, false))
	await shot(Vector2i(720, 340), "logo_tall", func(c: Control): Ui.logo(c, 20.0, true))
	# 배경: 비어 있는 진짜 방. 도트 하나가 화면의 점 하나가 되게 3분의 1로 줄인다
	for o in [["room", Vector2i(1280, 720)], ["room_tall", Vector2i(720, 1280)]]:
		root.size = o[1]
		root.content_scale_size = o[1]
		var a := Arena.new()
		a.v = Opening.Shadow.new()
		a.sfx = Sfx.new()
		root.add_child(a)
		seed(4)
		a.v.rng.seed = 4
		a.v.begin(1)
		a.start()
		a.paused = true
		for f in a.foes: f.p = Vector2(99, 99)
		for i in 30: await process_frame
		a.hero.p = Vector2(0, 99) # 그림에는 방만 남긴다
		a.look = Vector2.ZERO
		a.set_process(false)
		for i in 4:
			a.look = Vector2.ZERO
			a.frame()
			await process_frame
		var im := root.get_texture().get_image()
		im.resize(o[1].x / 3, o[1].y / 3, Image.INTERPOLATE_NEAREST)
		im.save_png("res://web/load/%s.png" % o[0])
		a.free()
	quit()
