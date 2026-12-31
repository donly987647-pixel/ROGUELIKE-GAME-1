class_name Fx
extends Node3D
# 파편, 번쩍임, 피해 숫자, 화면 흔들림
const N := 420
const STAINS := 96
var bits := []      # [위치, 속도, 색, 남은 시간, 전체 시간, 크기]
var mm := MultiMesh.new()
var flashes := []
var texts: Array[Label3D] = []
var turn := 0
var shake := 0.0
var can_shake := true
var few := false    # 낮은 화질
var blood := MultiMesh.new() # 바닥에 남는 핏자국
var drops := 0
const SHARDS := 150
var bones := []  # 굴러다니는 조각 [자리, 속도, 돌림축, 돌기, 각, 남은 시간, 크기, 색]
var bm := MultiMesh.new()
var font: Font = load("res://fonts/SongMyung-Regular.ttf")

func _ready() -> void:
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = BoxMesh.new()
	mm.mesh.size = Vector3.ONE
	mm.instance_count = N
	mm.visible_instance_count = 0
	var i := MultiMeshInstance3D.new()
	i.multimesh = mm
	i.material_override = Mesher.mat(true)
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	i.custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 30, 80))
	add_child(i)
	blood.transform_format = MultiMesh.TRANSFORM_3D
	blood.use_colors = true
	blood.use_custom_data = true
	var q := PlaneMesh.new()
	q.size = Vector2.ONE
	blood.mesh = q
	blood.instance_count = STAINS
	blood.visible_instance_count = 0
	var j := MultiMeshInstance3D.new()
	j.multimesh = blood
	j.material_override = Mesher.shade("blood", {"tex": "blood"})
	j.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	j.custom_aabb = i.custom_aabb
	add_child(j)
	bm.transform_format = MultiMesh.TRANSFORM_3D
	bm.use_colors = true
	bm.mesh = Models.keep("shardbit", func(m: Mesher): m.tube([Vector3(0, 0, -.5), Vector3(.05, 0, -.36), Vector3(0, .03, .3), Vector3(-.04, 0, .5)], [.16, .1, .12, .2], Color.WHITE, 5))
	bm.instance_count = SHARDS
	bm.visible_instance_count = 0
	var b := MultiMeshInstance3D.new()
	b.multimesh = bm
	b.custom_aabb = i.custom_aabb
	add_child(b)
	for k in 36:
		var l := Label3D.new()
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.font = font
		l.outline_modulate = Color("0a0505")
		l.outline_size = 16
		l.render_priority = 20
		l.outline_render_priority = 19
		l.visible = false
		add_child(l)
		texts.append(l)

# 피해 숫자가 화면을 덮지 않게 줄여 쓴다
static func big(n: float) -> String: return "%.1f억" % (n / 1e8) if n >= 1e8 else "%d만" % int(n / 1e4) if n >= 1e5 else str(maxi(1, roundi(n)))

func splat(p: Vector2, c: Color, z: float) -> void: # 오래된 것부터 덮어쓴다
	var k := drops % STAINS
	drops += 1
	blood.set_instance_transform(k, Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(z, 1, z)), Vector3(p.x, .025 + k * .0002, p.y)))
	blood.set_instance_color(k, c)
	blood.set_instance_custom_data(k, Color(randi() % 4, 0, 0))
	blood.visible_instance_count = mini(drops, STAINS)

func burst(p: Vector2, c: Color, n: int, v := 6.0, y := .8, size := .16, life := .5, fall := 18.0) -> void:
	if few: n = ceili(n * .5)
	for i in n:
		if bits.size() >= N: return
		var a := randf() * TAU
		var s := randf_range(.3, 1.0) * v
		var t := life * randf_range(.6, 1.2)
		bits.append([Vector3(p.x, y, p.y), Vector3(cos(a) * s, randf_range(.2, 1.0) * v * .8, sin(a) * s), c.lightened(randf() * .3), t, t, size * randf_range(.5, 1.2), fall])

# 뼛조각·돌조각·파편. d 쪽으로 쏟아지고 바닥에서 튀며 굴러간다
func chunks(p: Vector2, c: Color, n: int, v: float, d := Vector2.ZERO, z := 1.0) -> void:
	if few: n = ceili(n * .5)
	for i in n:
		if bones.size() >= SHARDS: bones.pop_front()
		var a := Vector2.from_angle(randf() * TAU) * randf() * v * .6 + d * v * randf_range(.3, 1.2)
		bones.append([Vector3(p.x, randf_range(.3, 1.4) * z, p.y), Vector3(a.x, randf_range(2, 7.5), a.y), Vector3(randf() - .5, randf() - .5, randf() - .5).normalized(), randf_range(6, 20), randf() * TAU, randf_range(1.6, 3.2), randf_range(.14, .4) * z, c.lightened(randf() * .2).darkened(randf() * .25)])

func star(p: Vector2, c: Color, z: float, y := 1.0) -> void: # 맞는 순간의 빛살
	var i := MeshInstance3D.new()
	i.mesh = Mesher.flat("star")
	i.material_override = Mesher.veil(c, true, true)
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	i.position = Vector3(p.x, y, p.y)
	i.rotation = Vector3(.6, randf() * TAU, 0)
	add_child(i)
	flashes.append([i, .13, .13, Vector3.ONE * z * .5, Vector3.ONE * z, 1.0])

func flash(mesh: Mesh, p: Vector2, ang: float, c: Color, life: float, s0: Vector3, s1: Vector3, y := .5, tilt := 0.0) -> void:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.material_override = Mesher.veil(c, true, false, mesh.get_meta("tex", "soft" if mesh == Mesher.flat("line") else ""))
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	i.position = Vector3(p.x, y, p.y)
	i.rotation = Vector3(0, ang, tilt)
	i.scale = s0
	add_child(i)
	flashes.append([i, life, life, s0, s1, c.a])

func ring(p: Vector2, r: float, c: Color, life := .35, y := .12) -> void:
	flash(Mesher.flat("ring", TAU, .82), p, 0, c, life, Vector3.ONE * r * .3, Vector3.ONE * r, y)
func disc(p: Vector2, r: float, c: Color, life := .25) -> void:
	flash(Mesher.flat("disc"), p, 0, c, life, Vector3.ONE * r * .7, Vector3.ONE * r, .1)

func bolt(p: Vector2, c := Color("bfe0ff"), r := 2.0) -> void: # 하늘에서 내리꽂는 번개
	var m := Models.keep("bolt", func(q: Mesher):
		q.glow = true
		var a := Vector3(0, 0, 0)
		for i in 7:
			var b := Vector3(.5 * sin(i * 2.3), (i + 1) * 1.6, .4 * cos(i * 3.1))
			q.cone(a, b, .1 + i * .015, .12 + i * .015, Color.WHITE, 4)
			a = b)
	flash(m, p, randf() * TAU, c, .22, Vector3.ONE, Vector3(1.6, 1, 1.6), 0)
	disc(p, r, Color(c, .5))
	burst(p, c, 10, 8)

func link(a: Vector2, b: Vector2, c: Color) -> void:
	flash(Mesher.flat("line"), a, atan2(b.x - a.x, b.y - a.y), c, .18, Vector3(.28, 1, a.distance_to(b)), Vector3(.05, 1, a.distance_to(b)), .9)

func text(p: Vector2, t: String, c: Color, size := 44, y := 2.0) -> void:
	var l := texts[turn % texts.size()]
	turn += 1
	l.text = t
	l.modulate = c
	l.font_size = size
	l.pixel_size = .013
	l.position = Vector3(p.x + randf_range(-.9, .9), y + randf_range(-.3, .5), p.y)
	l.visible = true
	l.set_meta("t", .75)

func jolt(a: float) -> void:
	if can_shake: shake = minf(1.2, maxf(shake, a))

func tick(dt: float) -> void:
	shake = maxf(0, shake - dt * 3.2)
	var k := 0
	for i in range(bits.size() - 1, -1, -1):
		var b: Array = bits[i]
		b[3] -= dt
		if b[3] <= 0:
			bits[i] = bits[-1]
			bits.pop_back()
			continue
		b[1].y -= b[6] * dt
		b[0] += b[1] * dt
		if b[0].y < .06:
			b[0].y = .06
			b[1] *= .4
	for b in bits:
		mm.set_instance_transform(k, streak(b))
		mm.set_instance_color(k, b[2])
		k += 1
	mm.visible_instance_count = k
	k = 0
	for i in range(bones.size() - 1, -1, -1):
		var b: Array = bones[i]
		b[5] -= dt
		if b[5] <= 0:
			bones.remove_at(i)
			continue
		b[1].y -= 22 * dt
		b[0] += b[1] * dt
		b[4] += b[3] * dt
		if b[0].y < b[6] * .2:
			b[0].y = b[6] * .2
			b[1] = Vector3(b[1].x * .55, -b[1].y * .35 if b[1].y < -2 else 0.0, b[1].z * .55)
			b[3] *= .5
	for b in bones:
		bm.set_instance_transform(k, Transform3D(Basis(b[2], b[4]).scaled(Vector3.ONE * b[6] * minf(1, b[5] * 2.5)), b[0]))
		bm.set_instance_color(k, b[7])
		k += 1
	bm.visible_instance_count = k
	for i in range(flashes.size() - 1, -1, -1):
		var f: Array = flashes[i]
		f[1] -= dt
		if f[1] <= 0:
			f[0].queue_free()
			flashes.remove_at(i)
			continue
		var u: float = 1.0 - f[1] / f[2]
		f[0].scale = f[3].lerp(f[4], 1.0 - pow(1.0 - u, 2))
		f[0].material_override.albedo_color.a = f[5] * (1.0 - u)
	for l in texts:
		if not l.visible: continue
		var t: float = l.get_meta("t") - dt
		l.set_meta("t", t)
		l.position.y += dt * 2.2 * maxf(0, t)
		l.scale = Vector3.ONE * (1.0 + maxf(0, t - .6) * 5)
		l.modulate.a = clampf(t * 4, 0, 1)
		l.outline_modulate.a = l.modulate.a
		l.visible = t > 0

func streak(b: Array) -> Transform3D: # 날아가는 쪽으로 길쭉한 불티
	var z: float = b[5] * b[3] / b[4]
	var v: Vector3 = b[1]
	var l := v.length()
	if l < .5 or absf(v.y) > l * .98: return Transform3D(Basis.from_scale(Vector3.ONE * z * .6), b[0])
	return Transform3D(Basis.looking_at(v).scaled_local(Vector3(z * .42, z * .42, z * (.6 + minf(l * .16, 2.0)))), b[0])

func wipe() -> void:
	drops = 0
	blood.visible_instance_count = 0
	bits.clear()
	bones.clear()
	for f in flashes: f[0].queue_free()
	flashes.clear()
	for l in texts: l.visible = false
