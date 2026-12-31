extends SceneTree
# 막 소개 화면의 풍경 그림. 게임 모형을 세워 놓고 찍어 art/vista0~2.webp로 저장한다.
# xvfb-run godot --rendering-driver opengl3 --resolution 1600x900 --path . -s tools/make_vista.gd
var n := 0
var act := 0
var w: Node3D
func _initialize() -> void: stage()
func V(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)
func put(m: Mesh, p: Vector3, z := 1.0, r := 0.0) -> MeshInstance3D:
	var i := Models.part(w, m, p)
	i.scale = Vector3.ONE * z
	i.rotation.y = r
	return i
func light(p: Vector3, c: String, e: float, r := 14.0) -> void:
	var o := OmniLight3D.new()
	o.position = p
	o.light_color = Color(c)
	o.light_energy = e
	o.omni_range = r
	w.add_child(o)
func glow(p: Vector3, c: Color, z: Vector2) -> void: # 빛무리와 안개
	var q := QuadMesh.new()
	q.size = z
	var i := Models.part(w, q, p)
	i.material_override = Mesher.veil(c, true, false, "soft")
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func stage() -> void:
	if w: w.queue_free()
	w = Node3D.new()
	root.add_child(w)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + act
	var sky := [Color("141a22"), Color("16283a"), Color("240a06")][act] as Color
	var c := Camera3D.new()
	c.fov = 38
	w.add_child(c)
	c.look_at_from_position(V(0, 2.3, 12.5), V(0, 3.9, -6))
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = [Color("3c4a5c"), Color("4a6a8c"), Color("5c2c20")][act]
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_light_color = sky.lightened(.08)
	e.fog_depth_begin = 12
	e.fog_depth_end = 58
	e.glow_enabled = true
	e.glow_intensity = 1.0
	e.glow_bloom = .1
	var we := WorldEnvironment.new()
	we.environment = e
	w.add_child(we)
	var s := DirectionalLight3D.new()
	s.rotation = Vector3(-.5, 2.6, 0)
	s.light_color = [Color("9cb8e0"), Color("b8dcff"), Color("ff8a4a")][act]
	s.light_energy = 1.5
	s.shadow_enabled = true
	w.add_child(s)
	var fl := PlaneMesh.new()
	fl.size = Vector2(90, 80)
	var g := Models.part(w, fl, V(0, 0, -20))
	g.material_override = Mesher.shade("floor", {"tex": "floor%d" % act, "nrm": "floor%d_n" % act, "stain": "blood", "room": Vector2(60, 60), "bright": 1.0, "wet": .2, "lava": 1.0 if act == 2 else 0.0, "shift": Vector2(.3, .2)})
	# 하늘의 달·빛
	glow(V([5.0, -7.0, 0][act], [15.0, 16.0, 9.0][act], -44), [Color(.55, .65, .8, .8), Color(.4, .7, 1, .7), Color(1, .3, .06, .9)][act], [Vector2(26, 26), Vector2(30, 30), Vector2(60, 34)][act])
	if act < 2:
		var disk := SphereMesh.new()
		disk.radius = 2.6
		disk.height = 5.2
		var m := Models.part(w, disk, V([5.0, -7.0][act], [15.0, 16.0][act], -46))
		m.material_override = Mesher.veil(Color("d8dcd0"))
		m.material_override.disable_fog = true
	# 멀리 있는 첨탑들
	var far := Mesher.new()
	for i in 15:
		var x := -34.0 + i * 4.9 + rng.randf_range(-1, 1)
		if absf(x) < 6: continue
		var h := rng.randf_range(7, 16) * (1.3 if act == 1 else 1.0)
		var z := -30.0 - rng.randf() * 12
		var col := [Color("2a2e34"), Color("31465c"), Color("1e1210")][act] as Color
		if act == 2: far.cone(V(x, 0, z), V(x + rng.randf_range(-2, 2), h, z), 2.6, 0, col, 5)
		else:
			far.box(V(x, h * .35, z), V(3.0, h * .7, 3.0), col, .85)
			far.cone(V(x, h * .7, z), V(x, h * 1.25, z), 1.9, 0, col.darkened(.2), 6)
			for k in [-1, 1]: far.cone(V(x + 1.4 * k, h * .6, z + 1.4), V(x + 1.4 * k, h * .9, z + 1.4), .35, 0, col, 5)
			far.glow = true
			far.box(V(x, h * .45, z + 1.45), V(.3, .8, .05), Color("ff9a4a") if act == 0 else Color("8fdcff"))
			far.glow = false
	Models.part(w, far.done("rock"))
	put(Models.thing("gate"), V(0, 0, -17), 2.6)
	for i in 16: # 길 양쪽의 소품
		var k := -1.0 if i % 2 else 1.0
		var z := 5.0 - (i / 2) * 3.6
		put(Models.prop(act, rng.randi() % 2), V(k * rng.randf_range(5.0, 8.5), 0, z), rng.randf_range(1.0, 1.7), rng.randf_range(-.5, .5))
		put(Models.litter(act, rng.randi() % 4), V(k * rng.randf_range(3.4, 5), 0, z + 1.5), 1.2, rng.randf() * 6)
	# 우두머리와 마주 선 사냥꾼
	var b := Models.boss(D.ACT[act].boss)
	w.add_child(b)
	b.position = V(.6, 0, -9)
	b.scale *= [1.75, 1.7, 1.75][act]
	b.free_up()
	b.ap.play(["idle2", "idle2", "roar"][act])
	b.ap.seek([.3, .3, 1.35][act], true)
	b.drive(0)
	var h := Models.hero("sword", Color("ffb04a"), {})
	w.add_child(h)
	h.position = V(-1.7, 0, 5.2)
	h.rotation.y = PI + .25
	h.wind = .5
	h.free_up()
	h.loop("ready")
	for i in 12: h.drive(.08)
	light(V(.6, 6, -5), ["9dff9a", "8fd8ff", "ff5a1a"][act], 6, 13)
	light(V(-1.2, 2.6, 7.5), "ffb070", 3.5, 8)
	light(V(4.5, 1.5, 2), ["ff9a4a", "6cc8ff", "ff5a1a"][act], 4, 9)
	light(V(-5.5, 1.5, -2), ["ff9a4a", "6cc8ff", "ff5a1a"][act], 4, 9)
	for i in 10: glow(V(rng.randf_range(-16, 16), rng.randf_range(.2, 1.6), rng.randf_range(-16, 3)), Color(sky.lightened(.35), .22), Vector2(15, 4))
	for i in 60: # 떠다니는 불티
		glow(V(rng.randf_range(-9, 9), rng.randf_range(.3, 8), rng.randf_range(-8, 8)), [Color(.7, 1, .6), Color(.8, .95, 1), Color(1, .5, .15)][act] as Color, Vector2.ONE * rng.randf_range(.05, .16))
func _process(_d: float) -> bool:
	n += 1
	if n < 6: return false
	n = 0
	var i := root.get_texture().get_image()
	i.save_webp("res://art/vista%d.webp" % act, true, .86)
	act += 1
	if act > 2: quit()
	else: stage()
	return false
