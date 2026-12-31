class_name Arena
extends Node3D
# 방 하나의 전투. 피해 계산, 예고 표시, 투사체, 전리품, 문을 맡는다.
signal cleared
signal died
signal boss_down
signal boss_dead
signal leave
signal got(it: Dictionary)
signal enter(kind: String)
signal merchant
signal altar
signal opened

var v: Vault
var sfx: Sfx
var pad := {"move": Vector2.ZERO, "aim": Vector2.ZERO, "mouse": false, "hold": false, "joy": false}
var half := Vector2(15, 11)
var hero: Hero
var foes: Array[Foe] = []
var shots := []
var zones := []
var drops := []
var rocks := []       # [자리, 반지름]
var waves := []
var gates := []       # [종류, 자리]
var events := []      # [남은 시간, 할 일]
var fx := Fx.new()
var cam := Camera3D.new()
var world := WorldEnvironment.new()
var sun := DirectionalLight3D.new()
var room: Node3D      # 방마다 새로 만드는 것들
var thing: Node3D     # 상인·상자·샘
var thing_used := false
var thing_near := false
var live := false     # 전투 진행 중
var paused := true
var stop := 0.0
var slow_foes := 0.0
var slowmo := 0.0
var rate := 1.0
var heal_mul := 1.0
var glim := OmniLight3D.new() # 주인공이 든 불빛
var soot: TextureRect    # 화면 가장자리 어둠
var flames := []         # [빛, 세기]
var look := Vector2.ZERO
var bodies := []      # 쓰러진 몸 [모형, 속도, 높이 속도, 시간]
var pots := []        # 부서지는 항아리와 궤짝 [자리, 모형, 종류]
var jab := Vector2.ZERO # 때린 쪽으로 밀리는 카메라
var punch := 0.0
var near := 1.0       # 화면 거리 (휴대폰은 가깝게)
const EXIT := .45
var out := 0.0         # 문으로 나가는 중
var going := ""
var shown := 0.0      # 방에 들어온 뒤 지난 시간
var hits := 0
var rest := 0.0

func _ready() -> void:
	add_child(fx)
	cam.fov = 40
	cam.far = 90
	cam.near = 1.0
	add_child(cam)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 46
	sun.shadow_blur = 1.4
	sun.rotation = Vector3(-1.0, .7, 0)
	add_child(sun)
	glim.light_color = Color("ffbf85")
	glim.omni_range = 13.0
	glim.omni_attenuation = 1.1
	glim.light_specular = .6
	add_child(glim)
	var gr := Gradient.new()
	gr.offsets = [.42, .75, 1.0]
	gr.colors = [Color(0, 0, 0, 0), Color(.01, 0, 0, .42), Color(.01, 0, 0, .88)]
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(.5, .5)
	gt.fill_to = Vector2(1.12, .5)
	soot = TextureRect.new()
	soot.texture = gt
	soot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	soot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cl := CanvasLayer.new()
	cl.layer = -1
	add_child(cl)
	cl.add_child(soot)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_depth_begin = 20
	e.fog_depth_end = 40
	e.glow_enabled = true
	e.glow_intensity = .9
	e.glow_bloom = .06
	e.glow_hdr_threshold = .85
	world.environment = e
	add_child(world)

func quality(low: bool) -> void:
	fx.few = low
	if room and room.has_node("mist"): room.get_node("mist").visible = not low
	sun.shadow_enabled = not low
	for f in flames: if f[0] is OmniLight3D: f[0].visible = not low # 횃불은 그림만 남기고 주인공 불빛 하나로
	world.environment.glow_enabled = not low
	if is_inside_tree(): 
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED if low else Viewport.MSAA_2X
		get_viewport().scaling_3d_scale = .7 if low else 1.0

# ---------- 방 ----------
func wipe() -> void:
	for f in foes: f.queue_free()
	foes.clear()
	for l in [shots, zones, drops]:
		for x in l: x.node.queue_free()
		l.clear()
	events.clear()
	gates.clear()
	waves.clear()
	rocks.clear()
	bodies.clear()
	pots.clear()
	fx.wipe()
	flames.clear()
	if room: room.queue_free()
	room = null
	thing = null
	live = false
	stop = 0
	slow_foes = 0
	slowmo = 0

func start() -> void:
	wipe()
	var run := v.run
	var kind: String = run.kind
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run.act, run.room, run.tier, v.save.runs])
	half = Vector2(17, 13) if kind == "boss" else Vector2(11, 8) if kind in ["shop", "chest", "spring", "altar"] else Vector2(rng.randf_range(13, 16), rng.randf_range(9.5, 12))
	rate = 1.2 if run.tier >= 3 else 1.0
	heal_mul = .5 if run.tier >= 5 else 1.0
	build(rng, kind)
	if hero: hero.queue_free()
	hero = Hero.new()
	add_child(hero)
	hero.setup(self)
	hero.p = Vector2(0, half.y - 2.5)
	look = hero.p
	shown = 0
	out = 0
	thing_used = false
	thing_near = false
	if run.phase == "camp" : return
	if kind != "boss": clutter(rng)
	if kind == "boss":
		waves = [[[D.ACT[run.act].boss, false]]]
		sfx.play("roar")
	elif kind in ["fight", "elite", "horde"]: waves = Run.waves(run, v.rng)
	if waves:
		live = true
		rest = .5
	else:
		thing = Node3D.new()
		thing.position = Vector3(0, 0, -1.5)
		room.add_child(thing)
		Models.part(thing, Models.thing({"shop": "merchant", "chest": "chest", "spring": "spring", "altar": "altar"}[kind]))
		rocks.append([Vector2(0, -1.5), 1.3])
		open_gates()

func clutter(rng: RandomNumberGenerator) -> void: # 벽 가까이에 모아 둔 항아리와 궤짝. 부수면 이따금 골드가 나온다
	for i in rng.randi_range(4, 6):
		var side := rng.randi() % 3
		var c := Vector2(rng.randf_range(-half.x + 2, half.x - 2), -half.y + 1.1) if side == 0 else Vector2((half.x - 1.2) * (1 if side == 1 else -1), rng.randf_range(-half.y + 2, half.y - 3))
		for j in rng.randi_range(2, 4):
			var q := fit(c + Vector2.from_angle(j * 2.2 + i) * .85 * minf(1, j), .5)
			if q.distance_to(hero.p) < 3 or gates.any(func(g): return g[1].distance_to(q) < 2.5): continue
			var box := rng.randf() < .3
			var n := Models.part(room, Models.thing("crate" if box else "urn"), Vector3(q.x, 0, q.y))
			n.rotation.y = rng.randf() * TAU
			n.scale = Vector3.ONE * rng.randf_range(.9, 1.25)
			pots.append([q, n, box])

func town() -> void: # 폐허가 된 성당의 모닥불 앞
	wipe()
	if hero: hero.queue_free()
	hero = null
	half = Vector2(9, 6)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	build(rng, "town", 0)
	world.environment.ambient_light_energy = .5
	world.environment.fog_depth_begin = 11
	world.environment.fog_depth_end = 26
	sun.light_energy = .9
	for q in [[-4.6, -4.0, 0], [7.4, -3.4, 1]]: Models.part(room, Models.prop(0, q[2]), Vector3(q[0], 0, q[1])).rotation.y = q[0] * .1
	Models.part(room, Models.thing("chest"), Vector3(5.6, 0, -1.6)).rotation.y = -.5
	Models.part(room, Models.litter(0, 0), Vector3(-1.3, 0, 1.6))
	Models.part(room, Models.litter(0, 1), Vector3(4.9, 0, 1.7))
	var f := Models.part(room, Models.keep("fire", func(m: Mesher):
		for i in 7: m.cone(Vector3(.8 * cos(i * .9), .05, .8 * sin(i * .9)), Vector3(-.12 * cos(i * .9), .5, -.12 * sin(i * .9)), .09, .06, Color("2a1a12"), 6)
		for i in 11: m.ball(Vector3(1.05 * cos(i * .571), .08, 1.05 * sin(i * .571)), Vector3(.22, .17, .2), Color("4a4642"), 6, 4)
		m.glow = true
		for i in 9: m.cone(Vector3(.4 * cos(i * .9), .12, .4 * sin(i * .9)), Vector3(.1 * cos(i * .9), .16, .1 * sin(i * .9)), .07, .05, Color("ff4a10"), 5)), Vector3(3.0, 0, .7))
	f.name = "fire"
	blaze(Vector3(3.0, .1, .7), 1.5, "ff8a3a")
	lamp = OmniLight3D.new()
	lamp.light_color = Color("ff8a42")
	lamp.omni_range = 12
	lamp.position = Vector3(3.0, 1.5, 1.2)
	room.add_child(lamp)
	dress()

func dress() -> void: # 마을에 서 있는 모습
	if hero or not room: return
	if room.has_node("doll"):
		room.get_node("doll").free()
	var w := v.at("weapon")
	var d := Models.hero(w.kind if w else "sword", Models.shine(w), v.kit())
	d.name = "doll"
	d.position = Vector3(1.0, 0, .2)
	d.scale = Vector3.ONE * 1.35
	d.rotation.y = .55
	d.wind = .12
	d.loop("ready" if w and w.kind == "great" else "idle")
	room.add_child(d)

var lamp: OmniLight3D

const LOOK := [
	{"sky": "050506", "amb": "4a5266", "sun": "8ea4d4", "sp": .5, "wall": "6b6458", "torch": "ff8a3a", "mist": "5a6272", "bright": .8, "wet": .12},
	{"sky": "04070b", "amb": "4a6480", "sun": "9cc4ec", "sp": .65, "wall": "586878", "torch": "6cc8ff", "mist": "7a94ac", "bright": .5, "wet": .1},
	{"sky": "080303", "amb": "5a3c38", "sun": "d47a5a", "sp": .5, "wall": "4a3a38", "torch": "ff5a1a", "mist": "6a2a1a", "bright": 1.0, "wet": 0.0},
]
static var fire_mat := {}
func blaze(p: Vector3, z: float, c: String) -> void: # 흔들리는 불꽃: 겹친 빛 조각
	if not fire_mat.has(c):
		var q := StandardMaterial3D.new()
		q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		q.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		q.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		q.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		q.billboard_keep_scale = true
		q.albedo_texture = load("res://art/soft.png")
		q.albedo_color = Color(c, .62)
		q.disable_fog = true
		fire_mat[c] = q
	for i in 5:
		var m := Models.part(room, QUAD, p + Vector3(0, (.1 + i * .22) * z, 0), "")
		m.scale = Vector3((.95 - i * .16) * z, (1.0 - i * .09) * z, 1)
		if i == 4: 
			m.position = p + Vector3(0, .4 * z, 0)
			m.scale = Vector3.ONE * 3.4 * z
			m.transparency = .72
		m.material_override = fire_mat[c]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if i < 4: flames.append([m, m.scale, m.position, randf() * 9, z])
static var QUAD := QuadMesh.new()

func build(rng: RandomNumberGenerator, kind: String, act := -1) -> void:
	if act < 0: act = v.run.act
	var l: Dictionary = LOOK[act]
	var e := world.environment
	e.background_color = Color(l.sky)
	e.fog_light_color = Color(l.sky)
	e.fog_depth_begin = 21
	e.fog_depth_end = 40
	e.ambient_light_color = Color(l.amb)
	e.ambient_light_energy = .75
	sun.light_color = Color(l.sun)
	sun.light_energy = l.sp
	room = Node3D.new()
	add_child(room)
	var fl := PlaneMesh.new()
	fl.size = half * 2 + Vector2(4, 4)
	var g := Models.part(room, fl)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.material_override = Mesher.shade("floor", {"tex": "floor%d" % act, "nrm": "floor%d_n" % act, "stain": "blood", "room": half, "bright": l.bright, "wet": l.wet, "lava": 1.0 if act == 2 else 0.0, "shift": Vector2(rng.randf(), rng.randf())})
	var mist := Models.part(room, fl, Vector3(0, .5, 0), "mist")
	mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist.visible = not fx.few
	mist.material_override = Mesher.shade("mist", {"tex": "detail", "tint": Color(l.mist, .22)})
	walls(rng, act, Color(l.wall))
	for s in [-1, 1]: # 횃불
		for k in [-.45, .5]:
			var tp := Vector3(s * (half.x + .7), 2.2, k * half.y) if k > 0 else Vector3(s * half.x * .55, 2.7, -half.y - .55)
			var f := Models.part(room, Models.keep("torch", func(q: Mesher):
				q.metal = .8
				q.cone(Vector3(0, -.75, 0), Vector3(0, -.1, 0), .035, .06, Models.DARK, 6)
				for i in 6: q.tube([Vector3(0, -.2, 0), Vector3(cos(i * 1.05) * .17, -.05, sin(i * 1.05) * .17), Vector3(cos(i * 1.05) * .14, .2, sin(i * 1.05) * .14)], [.03, .025, .008], Models.DARK, 4)
				q.metal = 0.0
				q.glow = true
				q.ball(Vector3(0, -.02, 0), Vector3(.1, .07, .1), Color("ffb060"), 6, 4)), tp)
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			blaze(tp + Vector3(0, .05, 0), .62, l.torch)
			var o := OmniLight3D.new()
			o.light_color = Color(l.torch)
			o.light_energy = 4.2
			o.omni_range = 10
			o.position = tp + (Vector3(-s * .9, .3, 0) if k > 0 else Vector3(0, .3, .9))
			o.visible = not fx.few
			room.add_child(o)
			flames.append([o, 4.2, Vector3.ZERO, randf() * 9, 0.0])
	if kind in ["fight", "elite", "boss", "horde"]:
		for i in (4 if kind == "boss" else rng.randi_range(3, 5)):
			for tries in 20:
				var q := Vector2(rng.randf_range(-half.x + 3, half.x - 3), rng.randf_range(-half.y + 3.4, half.y - 4.5))
				if kind == "boss": q = Vector2((half.x - 4) * (1 if i % 2 else -1), (half.y - 4.4) * (1 if i < 2 else -1))
				if q.length() < 2.5 or rocks.any(func(o): return o[0].distance_to(q) < 4): continue
				rocks.append([q, 1.0])
				Models.part(room, Models.prop(act, rng.randi() % 2), Vector3(q.x, 0, q.y)).rotation.y = rng.randf_range(-.4, .4)
				break
	for i in 9: # 벽 밑 잡동사니
		var s := rng.randi() % 3
		var q := Vector3(rng.randf_range(-half.x, half.x), 0, -half.y + .1) if s == 0 else Vector3((half.x - .1) * (1 if s == 1 else -1), 0, rng.randf_range(-half.y, half.y - 1))
		if s == 0 and (absf(absf(q.x) - minf(5.5, half.x * .5)) < 2.6 or absf(q.x) < 2.6): continue # 문 자리는 비운다
		Models.part(room, Models.litter(act, rng.randi() % 4), q).rotation.y = rng.randf() * TAU

func walls(rng: RandomNumberGenerator, act: int, c: Color) -> void: # 고딕 벽: 벽기둥, 뾰족 벽감, 깃발, 사슬
	var m := Mesher.new()
	var z := -half.y - 1.3
	var hi := 6.0
	m.box(Vector3(0, hi / 2, z - .6), Vector3(half.x * 2 + 6, hi, 1.2), c)
	for s in [-1, 1]: m.box(Vector3(s * (half.x + 1.9), hi / 2 - .6, 0), Vector3(1.2, hi - 1.2, half.y * 2 + 4), c)
	m.box(Vector3(0, .22, z + .1), Vector3(half.x * 2 + 4, .44, .5), c.lightened(.08))
	var arch := func(x: float, w: float, y: float, hh: float) -> void:
		for s in [-1, 1]:
			m.cone(Vector3(x + w * s, .4, z + .12), Vector3(x + w * s, y, z + .12), .11, .1, c.lightened(.12), 7)
			for i in 6:
				var f := func(k: float): return Vector3(x + (w - w * pow(k, 1.6)) * s, y + hh * sin(k * PI / 2), z + .1)
				m.cone(f.call(i / 6.0), f.call((i + 1) / 6.0), .15, .15, c.lightened(.1), 5)
	var n := int(half.x * 2 / 3.6) + 1
	var step := (half.x * 2 + 2) / n
	var cloth := [Color("4a1210"), Color("1c2f4a"), Color("3a0d0a")][act] as Color
	var d := Mesher.new() # 천·쇠·뼈는 다른 재질
	for i in n + 1:
		var x := -half.x - 1 + i * step
		m.box(Vector3(x, 2.4, z + .25), Vector3(.7, 4.8, .8), c.lightened(.05), .88)
		m.box(Vector3(x, .4, z + .35), Vector3(1.0, .8, 1.1), c, .85)
		m.box(Vector3(x, 4.6, z + .35), Vector3(1.0, .3, 1.1), c.lightened(.1))
		if i == n: continue
		var u := x + step / 2
		arch.call(u, step * .3, 2.5, 1.4)
		var k := rng.randi() % 5
		if k == 0: # 찢어진 깃발
			for j in 4: d.sheet(Vector3(u - .6 + j * .3, 3.6, z + .16), Vector3(u - .3 + j * .3, 3.6, z + .16), Vector3(u - .3 + j * .3, 1.3 + rng.randf() * .6, z + .3), Vector3(u - .6 + j * .3, 1.2 + rng.randf() * .6, z + .26), cloth.darkened(.12 * (j % 2)))
			d.cone(Vector3(u - .75, 3.62, z + .16), Vector3(u + .75, 3.62, z + .16), .04, .04, Models.LEATHER, 5)
		elif k == 1: # 쇠창살 너머의 빛
			d.box(Vector3(u, 1.9, z + .02), Vector3(step * .5, 2.7, .06), Color("0a0808"))
			d.metal = .8
			for j in 5: d.cone(Vector3(u + (j - 2) * step * .11, .5, z + .12), Vector3(u + (j - 2) * step * .11, 3.3, z + .12), .035, .035, Models.DARK, 5)
			for y in [1.2, 2.4]: d.box(Vector3(u, y, z + .12), Vector3(step * .52, .07, .06), Models.DARK)
			d.metal = 0.0
		elif k == 2: # 사슬에 매달린 해골
			d.metal = .7
			for s in [-1, 1]: for j in 9: d.ball(Vector3(u + .35 * s, 3.6 - j * .16, z + .22), Vector3(.03, .075, .05) if j % 2 else Vector3(.055, .075, .025), Models.IRON, 5, 4)
			d.metal = 0.0
			d.at = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.15), Vector3(u, 1.45, z + .28))
			Models.ribs(d, Models.BONE.darkened(.2))
			Models.skull(d, Vector3(0, .72, .08), 1.1, Models.BONE.darkened(.15), Color("0c0808"))
			for s in [-1, 1]: d.cone(Vector3(.22 * s, .55, 0), Vector3(.3 * s, .82, -.02), .03, .025, Models.BONE.darkened(.2), 5)
			d.at = Transform3D.IDENTITY
		elif k == 3: # 해골 벽감
			d.box(Vector3(u, 2.1, z + .02), Vector3(step * .5, 2.4, .06), Color("0a0808"))
			for y in 3:
				d.box(Vector3(u, 1.25 + y * .7, z + .2), Vector3(step * .52, .08, .35), Color("3a332c"))
				for j in 4: Models.skull(d, Vector3(u + (j - 1.5) * step * .12, 1.44 + y * .7, z + .24), 1.1, Models.BONE.darkened(.1 + .1 * rng.randf()), Color("0c0808"))
	for s in [-1, 1]:
		var y := -half.y + 2.0
		while y < half.y + 1:
			m.box(Vector3(s * (half.x + 1.3), 2.0, y), Vector3(.8, 4.0, .8), c.lightened(.05), .88)
			m.box(Vector3(s * (half.x + 1.25), .35, y), Vector3(1.1, .7, 1.1), c, .85)
			y += 3.6
	var x := -half.x - 1.5
	while x < half.x + 2: # 앞쪽은 무너진 낮은 턱
		m.box(Vector3(x, .02, half.y + 1.7), Vector3(1.55, rng.randf_range(.3, .7), .9), c.darkened(.45), .9)
		x += 1.6
	Models.part(room, m.done("wall"))
	Models.part(room, d.done("body"))

func open_gates() -> void:
	if gates: return
	if v.run.phase != "camp": sfx.play("gate", 1.2)
	var ks := Run.doors(v.run, v.rng)
	var cols := {"fight": Color("ff9a4a"), "elite": Color("ff4a4a"), "shop": Color("f2cf45"), "chest": Color("6fd8a0"), "spring": Color("ff8fa0"), "horde": Color("c98aff"), "altar": Color("e0344a"), "boss": Color("ff3d74")}
	for i in ks.size():
		var q := Vector2(0 if ks.size() == 1 else (i * 2 - 1) * minf(5.5, half.x * .5), -half.y + .2)
		gates.append([ks[i], q])
		var n := Node3D.new()
		n.position = Vector3(q.x, 0, q.y - .9)
		room.add_child(n)
		Models.part(n, Models.thing("gate"))
		var w := Models.part(n, Mesher.flat("line"), Vector3(0, .1, .1))
		w.scale = Vector3(4.2, 1, 5.0)
		w.position.y = -.9
		w.rotation.x = -PI / 2
		w.material_override = Mesher.veil(Color(cols[ks[i]], .8), true, false, "soft")
		var t := Label3D.new()
		t.text = D.ROOM_KO[ks[i]] + "\n" + D.ROOM_GIFT[ks[i]]
		t.font = fx.font
		t.font_size = 56
		t.pixel_size = .013
		t.outline_size = 20
		t.outline_modulate = Color("0a0505")
		t.modulate = cols[ks[i]].lightened(.45)
		t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		t.no_depth_test = true
		t.position = Vector3(0, 2.0, 1.2)
		n.add_child(t)
		n.scale = Vector3.ONE * .01
		create_tween().tween_property(n, "scale", Vector3.ONE, .35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func spawn(id: String, q: Vector2, elite := false) -> Foe:
	var f := Foe.new()
	add_child(f)
	f.setup(self, id, q, elite)
	foes.append(f)
	fx.ring(q, f.r * 2, Color(.8, .1, .05, .8), .7)
	fx.burst(q, Color("2a2420"), 12, 5, .1, .24, .8)
	return f

func next_wave() -> void:
	for e in waves.pop_front():
		var q := Vector2(0, -half.y * .45)
		if not D.BOSS.has(e[0]):
			for i in 12:
				q = fit(Vector2(randf_range(-half.x + 1.5, half.x - 1.5), randf_range(-half.y + 1.5, half.y - 1.5)), .8)
				if q.distance_to(hero.p) > 6: break
		spawn(e[0], q, e[1])

# ---------- 자리 ----------
func fit(q: Vector2, r: float) -> Vector2:
	for o in rocks:
		var d: Vector2 = q - o[0]
		if d.length() < o[1] + r: q = o[0] + (d.normalized() if d.length() > .01 else Vector2.RIGHT) * (o[1] + r)
	return q.clamp(-half + Vector2(r, r), half - Vector2(r, r))
func blocked(q: Vector2, r: float) -> bool: return rocks.any(func(o): return q.distance_to(o[0]) < o[1] + r)

# 카메라가 때린 쪽으로 튀었다 돌아온다. z는 당김
func kick(d: Vector2, z := 0.0) -> void:
	if not fx.can_shake: return
	jab = (jab + d).limit_length(1.2)
	punch = clampf(punch + z, -.08, .12)
func buzz(ms: int) -> void: # 휴대폰 진동
	if touch and fx.can_shake and not Engine.is_editor_hint(): Input.vibrate_handheld(ms)
var touch := false
func token(f: Foe) -> bool: # 한꺼번에 달려들 수 있는 수를 묶어 피할 틈을 준다
	var n := 0
	for g in foes: if g != f and g.mode == "wind" and g.kind in ["melee", "swarm"]: n += 1
	return n < 3 + v.run.act + int(v.run.tier >= 4) + 2 * int(v.run.kind == "horde")

func smash(q: Vector2, r: float) -> void: # 항아리를 부순다
	for o in pots.duplicate():
		if o[0].distance_to(q) > r + .5: continue
		pots.erase(o)
		o[1].queue_free()
		fx.chunks(o[0], Color("6a4a34") if o[2] else Color("7a5a44"), 9, 5, (o[0] - q).normalized())
		fx.burst(o[0], Color("8a7a68"), 8, 4, .4, .2)
		sfx.play("crack", randf_range(.9, 1.2))
		if randf() < .4: put({"gold": roundi(randf_range(1, 4) * D.grow(D.ilv(v.run.tier, v.run.act)))}, o[0], 1.5)

func later(t: float, f: Callable) -> void: events.append([t, f])
func freeze(t: float) -> void: stop = maxf(stop, t)

# ---------- 피해 ----------
# o: arc dir push skill main(기본 공격) sec(딸린 효과) stun slow ice mute dot ult
func strike(q: Vector2, r: float, m: float, o := {}) -> int:
	var n := 0
	smash(q + o.dir * r * .5 if o.has("arc") else q, r * (.6 if o.has("arc") else 1.0))
	for f in foes.duplicate():
		if f.gone(): continue
		var d: Vector2 = f.p - q
		if d.length() > r + f.r: continue
		if o.has("arc") and d.length() > f.r + .6 and absf(o.dir.angle_to(d)) > o.arc / 2 + f.r / maxf(d.length(), .1): continue
		hurt(f, m, o, d.normalized() if d.length() > .1 else hero.face)
		n += 1
	return n

func strike_line(q: Vector2, d: Vector2, l: float, w: float, m: float, o := {}) -> int:
	var n := 0
	for f in foes.duplicate():
		if f.gone(): continue
		var e: Vector2 = f.p - q
		var u := e.dot(d)
		if u < -f.r or u > l + f.r or absf(e.cross(d)) > w / 2 + f.r: continue
		hurt(f, m, o, d)
		n += 1
	return n

const GORE := {"skel": "9a8c6c", "archer": "8a7e64", "golem": "5a5650", "keeper": "9a8c6c", "larva": "c0480c"} # 나머지는 피
static func gore(f: Foe) -> Color: return Color(GORE.get(f.id, "7a0a08"))

func hurt(f: Foe, m: float, o := {}, d := Vector2.ZERO) -> void:
	if f.gone(): return
	var st := hero.st
	var x: float = st.atk * m * randf_range(.92, 1.08)
	if o.get("skill"): x *= 1.0 + st.skill / 100.0
	if hero.fx("giant") and (f.boss or f.elite): x *= 1.35
	if hero.fx("midas"): x *= 1.0 + minf(.5, v.run.gold / (400.0 * D.grow(D.ilv(v.run.tier, 0))) * .5)
	if hero.fx("gamble"): x *= randf_range(.6, 2.2)
	var crit: bool = not o.get("dot") and randf() * 100 < st.crit
	if crit: x *= 1.0 + st.critd / 100.0
	if f.shield > 0:
		f.shield -= x
		x *= .25
	f.hp -= x
	f.last_d = d
	f.last_m = x / f.top
	f.struck()
	if f.doll and not o.get("dot"): f.doll.lean = Vector2(-.45 if d.dot(f.face) < 0 else .45, d.cross(f.face) * .4) * (.35 if f.boss else 1.0)
	fx.text(f.p, Fx.big(x) + ("!" if crit else ""), Color("ffd23f") if crit else Color("ff9a5a") if o.get("dot") else Color("fff4e0") if not o.get("skill") else Color("9fd8ff"), 62 if crit else 42 if not o.get("dot") else 32, 1.6 + f.r)
	if not o.get("mute"):
		fx.burst(f.p, gore(f), 11 if crit else 6, 7, 1.0, .15)
		fx.burst(f.p, Color("ffd9a0"), 7 if crit else 3, 12, 1.1, .07, .25)
		fx.star(f.p - d * f.r * .6, Color(1, .82, .5) if not crit else Color(1, .6, .25), 1.1 if not crit else 1.9, .9 + f.r * .4)
		if crit: kick(d * .25, .03)
		if crit or randf() < .35: fx.splat(f.p + d * randf_range(.5, 1.6), Color(gore(f).darkened(.55), .85), randf_range(1.0, 1.9))
		sfx.play("crit" if crit else "hit", randf_range(.9, 1.1))
	if not f.boss:
		f.push += d * float(o.get("push", 2.0)) / (1.0 + f.r * (1.5 if f.elite else .6))
		if o.has("stun") and not f.elite:
			f.stun = maxf(f.stun, o.stun)
			calm(f)
			if f.mode == "wind": f.rest(.3)
		elif not f.elite and f.r < .75 and o.get("main") and f.mode != "dash": # 가벼운 적은 맞으면 끊긴다. 준비 동작은 마지막 타격만 끊는다
			if f.mode != "wind" or float(o.get("push", 0)) > hero_push() * 1.5:
				f.stun = maxf(f.stun, .2)
				if f.mode == "wind":
					calm(f)
					f.rest(.35)
	if o.has("slow"): f.slow = maxf(f.slow, o.slow)
	if not o.get("dot") and not o.get("ult"): hero.charge((1.1 if o.get("main") else .35) * (1.6 if hero.fx("ult") else 1.0))
	if o.get("main") or o.get("skill"):
		if hero.fx("burn"): f.burn = 3.0
		if hero.fx("frost"):
			f.slow = 1.5
			f.ice += 1
	f.ice += o.get("ice", 0)
	if f.ice >= 6 or (o.get("ice", 0) >= 3 and not f.boss):
		f.ice = 0
		if f.boss: f.slow = 2.5
		else: f.chill()
		fx.burst(f.p, Color("bfeeff"), 10, 6)
	if not o.get("sec") and not o.get("dot"):
		hits += 1
		if hero.fx("chain") and hits % 5 == 0: chain(f)
		if crit and hero.fx("critarrow") and o.get("main"):
			var who := f.get_instance_id() # 그사이 죽어 사라질 수 있다
			for i in 3: later(.05 + i * .05, func(): if is_instance_id_valid(who): hero.arrow((instance_from_id(who).p - hero.p).normalized().rotated((i - 1) * .2), .5, {"pierce": 1, "sec": true}))
		if crit and hero.fx("critboom"):
			fx.disc(f.p, 2.6, Color(1, .35, .2, .8), .3)
			strike(f.p, 2.6, .8, {"sec": true, "mute": true})
	if f.hp <= 0: kill(f)

func hero_push() -> float: return D.WEAPON[hero.kind].push

func chain(f: Foe) -> void:
	var at := f.p
	var seen := [f]
	for i in 4:
		var best: Foe = null
		for g in foes:
			if g.gone() or g in seen or g.p.distance_to(at) > 7: continue
			if not best or g.p.distance_to(at) < best.p.distance_to(at): best = g
		if not best: break
		fx.link(at, best.p, Color(.6, .85, 1, 1))
		at = best.p
		seen.append(best)
	sfx.play("bolt", 1.3)
	for g in seen: hurt(g, 1.1, {"sec": true, "mute": true})

func kill(f: Foe, own := false) -> void: # own: 스스로 터짐
	if f.dead: return
	f.dead = true
	foes.erase(f)
	calm(f, own)
	v.run.kills += 1
	var c := gore(f)
	for i in (6 if f.boss else 2): fx.splat(f.p + Vector2.from_angle(randf() * TAU) * randf() * f.r * (2.5 if f.boss else 1.0), Color(c.darkened(.55), .92), f.r * randf_range(3.2, 5.0))
	drop_body(f, own, c)
	fx.burst(f.p, c, 70 if f.boss else 34 if f.elite else 20, 13 if f.boss else 8, .9, .24, .75)
	if not f.boss and live and foes.is_empty() and waves.is_empty(): # 방의 마지막 적
		slowmo = .55
		kick(f.last_d * .8, .1)
		sfx.play("thud", .7)
	sfx.play("die", randf_range(.9, 1.15))
	if "volatile" in f.elite: zone({"p": f.p, "r": 3.4, "t": .9, "dmg": f.dmg, "boom": true})
	if not own:
		hero.heal(hero.st.heal)
		if hero.fx("feast"): hero.heal(hero.st.hp * .02)
		if hero.fx("reset"): for i in 2: hero.cd[i] = maxf(0, hero.cd[i] - 1)
		if hero.fx("souls"): shot({"p": f.p, "v": Vector2.from_angle(randf() * TAU) * 12, "r": .5, "m": 1.6, "life": 2.5, "mesh": "soul", "homing": 9.0, "pierce": 1, "sec": true})
	spill(f)
	f.queue_free()
	if f.boss:
		for g in foes.duplicate(): kill(g, true)
		for s in shots.duplicate(): if s.has("dmg"): s.life = 0
		live = false
		waves.clear()
		hero.safe = 99
		slowmo = 1.6
		fx.jolt(1.2)
		sfx.play("roar", .7)
		var q := f.p
		boss_dead.emit()
		kick(f.last_d, .12)
		buzz(200)
		for i in 7: later(.25 + i * .16, func(): # 몸에서 빛이 새어 나오다 터진다
			fx.ring(q, 1.5 + i * .5, Color(1, .75, .35, .8), .5)
			fx.burst(q + Vector2.from_angle(randf() * TAU) * .9, Color("ffb050"), 12, 7, 1.0, .16)
			fx.jolt(.25)
			sfx.play("crack", .6 + i * .07))
		later(1.45, func():
			fx.disc(q, 9, Color(1, .8, .45, .8), .7)
			fx.ring(q, 12, Color(1, .6, .2, 1), .8)
			fx.burst(q, Color("ffb050"), 60, 15, 1.0, .22, .9)
			fx.jolt(1.0)
			sfx.play("boom", .8))
		later(2.7, func(): boss_down.emit())

const BONY := ["skel", "archer", "golem", "keeper"]
func drop_body(f: Foe, own: bool, c: Color) -> void: # 뼈는 흩어지고, 몸은 맞은 쪽으로 날아가 쓰러진다
	var d := f.last_d if f.last_d.length() > .1 else -f.face
	var hard := f.last_m > .45 or own
	if f.boss: fx.chunks(f.p, c.lightened(.1), 40, 9, Vector2.ZERO, 2.0)
	elif f.id in BONY or not f.doll or (hard and randf() < .5):
		fx.chunks(f.p, c.lightened(.15) if f.id in BONY else c, 14 if f.r < .8 else 24, 7, d, .8 + f.r)
		if not (f.id in ["skel", "archer"] and not hard): return
	if bodies.size() > 14:
		var o: Array = bodies.pop_front()
		if is_instance_valid(o[0]): o[0].queue_free()
	var r: Node3D = f.rig
	f.overlay(null)
	r.scale = f.big
	r.reparent(room)
	r.position = Vector3(f.p.x, 0, f.p.y)
	r.rotation.y = atan2(-d.x, -d.y)
	f.doll.free_up()
	f.doll.shot("die" if not f.boss else "die2", .55 if not f.boss else 2.2, .06)
	bodies.append([r, d * (0.0 if f.boss else 11.0 / (.6 + f.r)), 0.0 if f.boss else 5.0, 0.0])

func tick_bodies(dt: float) -> void:
	for o in bodies.duplicate():
		var r: Doll = o[0]
		o[3] += dt
		if o[3] > 1.9 and o[3] < 90 and not r.get_meta("boss", false): r.position.y -= dt * .7 # 땅으로 꺼진다
		else:
			o[2] -= dt * 24
			r.position.y = maxf(0, r.position.y + o[2] * dt)
			if r.position.y <= 0: o[1] *= maxf(0, 1 - dt * 7)
		var q := fit(Vector2(r.position.x, r.position.z) + o[1] * dt, .4)
		r.position.x = q.x
		r.position.z = q.y
		if o[3] < 2.5: r.drive(dt)
		if o[3] > 3.6:
			r.queue_free()
			bodies.erase(o)

func fall() -> void:
	slowmo = 1.2
	live = false
	sfx.play("fall")
	later(1.0, func(): died.emit())

# ---------- 전리품 ----------
func spill(f: Foe) -> void:
	var g: float = D.grow(D.ilv(v.run.tier, v.run.act)) * (1.0 + hero.st.gold / 100.0)
	if f.boss:
		for i in 14: put({"gold": roundi(randf_range(9, 15) * g)}, f.p, 6)
		put({"mats": 4 + v.run.act * 2 + v.run.tier}, f.p, 4)
		for i in 3: put({"it": v.drop("boss")}, f.p, 5)
	elif f.elite:
		for i in 5: put({"gold": roundi(randf_range(5, 9) * g)}, f.p, 4)
		put({"mats": randi_range(1, 2)}, f.p, 3)
		put({"it": v.drop("elite")}, f.p, 3)
	else:
		if randf() < .55: put({"gold": roundi(randf_range(3, 7) * g)}, f.p, 2.5)
		if randf() < D.MOB_DROP: put({"it": v.drop("mob")}, f.p, 2.5)

func put(o: Dictionary, q: Vector2, wide: float) -> void:
	o.p = q
	o.to = fit(q + Vector2.from_angle(randf() * TAU) * randf_range(.6, wide), .6)
	o.t = 0.0
	o.node = Node3D.new()
	add_child(o.node)
	if o.has("it"):
		var r: int = o.it.r
		var c: Color = D.tint(o.it)
		var b := Models.part(o.node, Models.gear(o.it), Vector3(0, .5, 0), "b")
		b.scale = Vector3.ONE * (.75 if o.it.slot == "weapon" else 1.1)
		if o.it.slot == "weapon": b.rotation.x = -.5
		var h: float = [0.0, 1.6, 3.2, 7.0, 10.0][r]
		if h > 0: # 등급이 높을수록 높은 빛기둥
			for k in 2:
				var e := Models.part(o.node, QUAD, Vector3(0, .1, 0))
				e.material_override = beam(c)
				e.scale = Vector3((.7 + r * .22) * (1.0 if k else .28), h * 2, 1)
				e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if r >= 1:
			var d := Models.part(o.node, Mesher.flat("line"), Vector3(0, .05, 0))
			d.material_override = Mesher.veil(Color(c, .35 + .12 * r), true, false, "soft")
			d.scale = Vector3(1.6 + .5 * r, 1, 1.6 + .5 * r)
			d.position.z = -d.scale.z / 2
		if r >= 3:
			slowmo = maxf(slowmo, .7)
			fx.ring(q, 6 + r, c, .9)
			fx.burst(q, c, 40, 11, 1, .2, 1.0)
			fx.jolt(.7)
			fx.text(o.to, D.rank(o.it) + "!", c, 90, 3.4)
			sfx.play("mythic" if r == 4 else "legend")
		elif r == 2: sfx.play("rare")
	else: Models.part(o.node, Models.thing("coin" if o.has("gold") else "shard"), Vector3(0, .25, 0), "b")
	drops.append(o)

func beam(c: Color) -> StandardMaterial3D:
	var q := Mesher.veil(Color(c, .75), true, false, "soft")
	q.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	q.billboard_keep_scale = true
	return q

func gather(o: Dictionary) -> void:
	if o.has("gold"):
		v.run.gold += o.gold
		sfx.play("coin", randf_range(.95, 1.1))
	elif o.has("mats"):
		v.run.mats += o.mats
		sfx.play("coin", .7)
	else:
		v.take(o.it)
		sfx.play("pick")
		got.emit(o.it)
	o.node.queue_free()
	drops.erase(o)

func sweep() -> void: # 바닥에 남은 것까지 모두 줍는다
	for o in drops.duplicate(): gather(o)

# ---------- 예고와 투사체 ----------
# p, r + (arc, dir | in) 또는 line + w + dir. t초 뒤 dmg. src가 죽으면 사라진다
func zone(o: Dictionary) -> void:
	var n := Node3D.new()
	n.position = Vector3(o.p.x, .05 + randf() * .02, o.p.y)
	if o.has("dir"): n.rotation.y = atan2(o.dir.x, o.dir.y)
	add_child(n)
	var c := Color(.95, .07, .03)
	var mesh := Mesher.flat("line") if o.has("line") else Mesher.flat("disc", o.arc) if o.has("arc") else Mesher.flat("disc", TAU, o.get("in", 0.0) / o.r)
	var s := Vector3(o.w, 1, o.line) if o.has("line") else Vector3(o.r, 1, o.r)
	var b := Models.part(n, mesh)
	b.material_override = Mesher.veil(Color(c, .4), false, false, mesh.get_meta("tex", ""))
	if o.has("line"): b.material_override = Mesher.veil(Color(c, .42), false, false, "lane")
	b.scale = s
	var g := Models.part(n, mesh, Vector3(0, .02, 0))
	g.material_override = Mesher.veil(Color(1, .16, .04, .26), true, false, mesh.get_meta("tex", ""))
	g.scale = s
	o.g = g
	o.s = s
	o.node = n
	o.all = o.t
	zones.append(o)

func calm(f: Foe, own := false) -> void: # 이 적의 예고를 거둔다
	for i in range(zones.size() - 1, -1, -1):
		if zones[i].get("src") == f and not (own and zones[i].has("own")):
			zones[i].node.queue_free()
			zones.remove_at(i)

func inside(o: Dictionary, q: Vector2, r: float) -> bool:
	var d: Vector2 = q - o.p
	if o.has("line"): return d.dot(o.dir) > -r and d.dot(o.dir) < o.line + r and absf(d.cross(o.dir)) < o.w / 2 + r * .6
	if d.length() > o.r + r * .5 or d.length() < o.get("in", 0.0) - r * .5: return false
	return not o.has("arc") or d.length() < 1.0 or absf(o.dir.angle_to(d)) < o.arc / 2

func shot(o: Dictionary) -> void:
	o.node = Models.part(self, Models.thing(o.mesh))
	o.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if o.mesh != "arrow" and o.mesh != "wave": # 둘레의 빛무리
		var g := Models.part(o.node, QUAD)
		var c: Color = {"orb0": Color("6ac040"), "orb1": Color("4aa0e0"), "orb2": Color("ff6a1a"), "soul": Color("7fd060")}.get(o.mesh, Color.WHITE)
		g.material_override = beam(c)
		g.scale = Vector3.ONE * 1.7
	o.seen = []
	shots.append(o)

func tick_shots(dt: float, slow: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		if i >= shots.size(): continue
		var s: Dictionary = shots[i]
		var bad: bool = s.has("dmg")
		var k := dt * (slow if bad else 1.0)
		if s.get("homing", 0.0) > 0:
			var best: Foe = null
			for f in foes:
				if f.gone() or f in s.seen: continue
				if not best or f.p.distance_to(s.p) < best.p.distance_to(s.p): best = f
			if best: s.v = Vector2.from_angle(rotate_toward(s.v.angle(), (best.p - s.p).angle(), s.homing * k)) * s.v.length()
		s.p += s.v * k
		s.life -= k
		s.node.position = Vector3(s.p.x, .9, s.p.y)
		s.node.rotation.y = atan2(s.v.x, s.v.y)
		if bad:
			if s.p.distance_to(hero.p) < s.r + hero.r * .8:
				hero.harm(s.dmg, s.p - s.v * .1)
				if is_instance_valid(s.get("src")): s.src.leech()
				s.life = 0
		else:
			if pots: smash(s.p, s.r * .5)
			for f in foes.duplicate():
				if f.gone() or f in s.seen or s.p.distance_to(f.p) > s.r + f.r + .15: continue
				s.seen.append(f)
				hurt(f, s.m, {"push": s.get("push", 3.0), "main": s.get("main", false), "sec": s.get("sec", false), "skill": s.get("skill", false)}, s.v.normalized())
				if s.get("main"): freeze(.012)
				if s.seen.size() >= s.get("pierce", 1):
					s.life = 0
					break
		if s.r < 1 and blocked(s.p, 0) or absf(s.p.x) > half.x + .5 or absf(s.p.y) > half.y + .5: s.life = 0
		if s.life <= 0:
			fx.burst(s.p, Color("ffd9a0") if not bad else Color("ff9a7a"), 3, 3)
			s.node.queue_free()
			shots.erase(s)

# ---------- 매 프레임 ----------
func flicker() -> void: # 횃불이 일렁인다
	var t := Time.get_ticks_msec() * .001
	for f in flames:
		var q: float = t * 7.0 + f[3]
		if f[0] is OmniLight3D: f[0].light_energy = f[1] * (1.0 + .1 * sin(q) + .08 * sin(q * 2.7))
		else:
			f[0].scale = f[1] * Vector3(1.0 + .12 * sin(q * 1.3), 1.0 + .2 * sin(q * 1.9), 1)
			f[0].position = f[2] + Vector3(sin(q) * .05, absf(sin(q * 1.4)) * .1, 0) * f[4]

func _process(dt: float) -> void:
	dt = minf(dt, .05)
	flicker()
	glim.visible = hero != null
	if not hero:
		if lamp and is_instance_valid(lamp):
			var t := Time.get_ticks_msec() * .001
			lamp.light_energy = 5.5 + sin(t * 9) * .5 + sin(t * 23) * .4
			room.get_node("doll").drive(dt)
			if randf() < dt * 22: fx.burst(Vector2(3.0, .7) + Vector2(randf() - .5, randf() - .5), Color("ff7a2a"), 1, 1.4, .8, .05, 2.4, -1.4)
			fx.tick(dt)
			cam.position = Vector3(1.0 + sin(t * .2) * .25, 2.7, 7.6)
			cam.look_at(Vector3(.1, 1.55, 0))
		return
	glim.position = Vector3(hero.p.x, 3.4, hero.p.y + .9)
	glim.light_energy = 4.6 + .12 * sin(Time.get_ticks_msec() * .011)
	if not paused:
		if randf() < dt * 7: fx.burst(hero.p + Vector2(randf_range(-11, 11), randf_range(-8, 8)), [Color("c8803a"), Color("a8c8dc"), Color("ff6a1a")][v.run.act], 1, .8, randf_range(.2, 2.0), .05, 3.0, -.7)
		fx.tick(dt)
		if stop > 0: stop -= dt
		else:
			if slowmo > 0:
				slowmo -= dt
				dt *= .3
			step(dt)
	follow(dt)

func step(dt: float) -> void:
	v.run.time += dt
	for i in range(events.size() - 1, -1, -1): events[i][0] -= dt
	var due := events.filter(func(e): return e[0] <= 0)
	events = events.filter(func(e): return e[0] > 0)
	for e in due:
		e[1].call()
		if paused or not hero: return
	if not hero.dead: hero.tick(dt)
	else: hero.pose(Vector2.ZERO, dt)
	v.run.hp = hero.hp
	v.run.ult = hero.ult
	var k := .3 if slow_foes > 0 else 1.0
	slow_foes -= dt
	for f in foes.duplicate(): if is_instance_valid(f) and not f.dead: f.tick(dt * k)
	for i in foes.size(): # 서로 겹치지 않게
		for j in range(i + 1, foes.size()):
			var a := foes[i]
			var b := foes[j]
			var d := b.p - a.p
			var o := a.r + b.r - d.length()
			if o > 0 and d.length() > .01:
				d = d.normalized() * o * .5
				if not a.boss: a.p -= d
				if not b.boss: b.p += d
	for o in zones.duplicate():
		if o not in zones: continue
		o.t -= dt * k * (.5 if is_instance_valid(o.get("src")) and o.src.slow > 0 else 1.0)
		var u := clampf(1.0 - o.t / o.all, 0, 1)
		o.g.scale = Vector3(o.s.x, 1, o.s.z * u) if o.has("line") else o.s * (u if not o.has("in") else 1.0)
		if o.has("in"): o.g.material_override.albedo_color.a = .45 * u
		if o.t <= 0:
			zones.erase(o)
			o.node.queue_free()
			land(o)
	tick_shots(dt, k)
	tick_bodies(dt)
	if hero.dash > 0: smash(hero.p, .7)
	for o in drops.duplicate():
		o.t += dt
		var u := minf(1, o.t / .45)
		if o.t < .5:
			var q: Vector2 = o.p.lerp(o.to, u)
			o.node.position = Vector3(q.x, sin(u * PI) * 2.0, q.y)
			if u >= 1: o.p = o.to
			continue
		var d := hero.p.distance_to(o.p)
		if hero.dead: continue
		if d < (3.6 if not o.has("it") else 1.7) or (not live and o.t > 1.2 and not hero.dead):
			o.p = o.p.move_toward(hero.p, dt * (10 + o.t * 6))
			if d < .8:
				gather(o)
				continue
		o.node.position = Vector3(o.p.x, .1 + sin(o.t * 3) * .06, o.p.y)
		o.node.get_node("b").rotation.y += dt * 2
	if live and foes.size() <= (4 if waves and v.run.kind == "horde" else 0): # 소굴은 다 잡기 전에 다음 떼가 온다
		rest -= dt
		if rest <= 0:
			if waves:
				next_wave()
				rest = .45
			elif v.run.kind != "boss":
				live = false
				sfx.play("clear")
				fx.ring(hero.p, 12, Color(1, .8, .4, .8), .8)
				if v.run.kind == "horde": put({"it": v.drop("chest")}, hero.p, 3)
				later(.9, func(): cleared.emit())
	if thing: visit()
	if out > 0: # 문 안으로 걸어 들어간다
		out -= dt
		pad.move = Vector2(0, -1)
		pad.hold = false
		if out <= 0: enter.emit(going)
		return
	for g in gates:
		if hero.p.distance_to(g[1]) < 1.5 and not hero.dead:
			sweep()
			going = g[0]
			out = EXIT
			hero.safe = 99
			leave.emit()
			return

func land(o: Dictionary) -> void:
	var q: Vector2 = o.p
	if o.has("bolt"):
		fx.bolt(q, Color("ffe08a"), o.r)
		sfx.play("bolt")
	elif o.has("boom"):
		sfx.play("slam")
		fx.jolt(.22)
	var c := Color(1, .45, .2, .7)
	if o.dmg > 0:
		if o.has("line"): fx.flash(Mesher.flat("line"), q, atan2(o.dir.x, o.dir.y), c, .25, Vector3(o.w, 1, o.line), Vector3(o.w * .6, 1, o.line), .12)
		elif o.has("arc"): fx.flash(Mesher.flat("slash", o.arc, .5), q, atan2(o.dir.x, o.dir.y), c, .22, Vector3.ONE * o.r * .8, Vector3.ONE * o.r, .8)
		elif not o.has("in"):
			fx.disc(q, o.r, c)
			fx.burst(q, [Color("4a443c"), Color("9fc4d8"), Color("ff6a1a")][v.run.act], 12, 8, .1, .2)
		else: fx.flash(Mesher.flat("disc", TAU, o.in / o.r), q, 0, c, .3, Vector3.ONE * o.r, Vector3.ONE * o.r, .12)
		if inside(o, hero.p, hero.r):
			hero.harm(o.dmg, q)
			if is_instance_valid(o.get("src")): o.src.leech()

func offer() -> void: # 제단에 피를 바친다
	thing_used = true
	hero.hp -= hero.st.hp * D.ALTAR_HP
	v.run.hp = hero.hp
	put({"it": v.drop("altar")}, Vector2(0, .5), 3)
	fx.burst(hero.p, Color("c02a2a"), 40, 7)
	fx.jolt(.7)
	sfx.play("roar", 1.4)

func visit() -> void: # 상인·상자·샘에 다가감
	var near := hero.p.distance_to(Vector2(0, -1.5)) < 3.0
	if near and not thing_near:
		match v.run.kind:
			"shop": merchant.emit()
			"altar": if not thing_used: altar.emit()
			"spring":
				if not thing_used:
					thing_used = true
					hero.heal(hero.st.hp * .4)
					thing.get_child(0).mesh = Models.thing("springdry")
					fx.burst(hero.p, Color("ff8fa0"), 40, 7)
					fx.text(hero.p, "생명력 회복", Color("ff9aa4"), 50, 2.6)
					sfx.play("heal")
			"chest":
				if not thing_used:
					thing_used = true
					thing.get_child(0).mesh = Models.thing("chestopen")
					var g: float = D.grow(D.ilv(v.run.tier, v.run.act)) * (1.0 + hero.st.gold / 100.0)
					for i in 10: put({"gold": roundi(randf_range(7, 12) * g)}, Vector2(0, .5), 4)
					put({"it": v.drop("chest")}, Vector2(0, .5), 3)
					fx.burst(Vector2(0, -1), Color("ffcf5a"), 40, 9)
					sfx.play("rare")
					opened.emit()
	thing_near = near

func follow(dt: float) -> void:
	var to := hero.p
	var boss: Foe = null
	for f in foes: if f.boss: boss = f
	if boss: to = hero.p.lerp(boss.p, .3) + Vector2(0, -1.2)
	to = to.clamp(-half * .55, half * .55)
	look = look.lerp(to, minf(1, dt * 6))
	var s := fx.shake * fx.shake * .3
	jab = jab.lerp(Vector2.ZERO, minf(1, dt * 11))
	punch = lerpf(punch, 0, minf(1, dt * 7))
	shown += dt
	var asp := get_viewport().get_visible_rect().size.aspect()
	var back := clampf(1.7 / asp, 1.0, 2.2) * near # 좁은 화면이면 물러난다
	back *= 1.0 - punch + .35 * pow(maxf(0, 1.0 - shown / 1.1), 3) # 방에 들어서면 다가간다
	cam.position = Vector3(look.x + jab.x + randf_range(-s, s), 15.4 * back + randf_range(-s, s), look.y + jab.y + 10.8 * back)
	cam.look_at(Vector3(look.x + jab.x * .8 + randf_range(-s, s) * .4, 0, look.y + jab.y * .8 - .6))
