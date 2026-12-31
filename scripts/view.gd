class_name View
extends Node3D
# 경기(Race)를 3D로 보여 준다.
const D := preload("res://scripts/data.gd")
const SMOKE := 90
const SKID := 240
var race: Race
var cam: Camera3D
var sun: DirectionalLight3D
var env: Environment
var root: Node3D
var bodies := []
var pools := {}
var smoke: MultiMesh
var puffs := []
var skid: MultiMesh
var skid_i := 0
var rain: MultiMeshInstance3D
var cam_a := 0.0
var cam_p := Vector3.ZERO
var orbit := 0.0
var shake := 0.0
var t := 0.0

func _ready() -> void:
	cam = Camera3D.new()
	cam.far = 620
	add_child(cam)
	sun = DirectionalLight3D.new()
	sun.rotation = Vector3(-.95, .7, 0)
	add_child(sun)
	var w := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = .62
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 110
	env.fog_depth_end = 520
	env.fog_density = .8
	w.environment = env
	add_child(w)

func add(mesh: Mesh, p := Vector3.ZERO) -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.position = p
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(i)
	return i

func multi(mesh: Mesh, xs: Array) -> MultiMesh:
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.mesh = mesh
	m.instance_count = xs.size()
	for i in xs.size(): m.set_instance_transform(i, xs[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = m
	n.custom_aabb = AABB(Vector3(-900, -50, -900), Vector3(1800, 200, 1800))
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(n)
	return m

func w3(s: float, lat: float, up := 0.0) -> Vector3:
	var p := race.track.at(s, lat)
	return Vector3(p.x, race.track.height(s) + up, p.y)

func setup(r: Race) -> void:
	if root: root.queue_free()
	root = Node3D.new()
	add_child(root)
	race = r
	bodies = []
	pools = {}
	puffs = []
	var W: Dictionary = D.WORLDS[clampi(int(r.stage / 3.0), 0, 2)]
	var wet: bool = r.conf.get("rain", false)
	env.background_color = Color(W.fog)
	env.fog_light_color = Color(W.fog).darkened(.25) if wet else Color(W.fog)
	env.ambient_light_color = Color(W.amb)
	sun.light_energy = W.sun * (.65 if wet else 1.0)
	build_track(W, wet)
	build_world(W)
	for k in r.karts:
		var n := add(Models.kart(k.kind, k.col, k.body))
		var fl := []
		for s in [-1, 1]:
			var f := MeshInstance3D.new()
			f.mesh = Models.flame()
			f.position = Vector3(s * .42, .8, 1.75)
			n.add_child(f)
			fl.append(f)
		var sh := MeshInstance3D.new() # 보호막
		var q := SphereMesh.new()
		q.radius = 2.0
		q.height = 4.0
		q.radial_segments = 16
		q.rings = 8
		var mt := StandardMaterial3D.new()
		mt.albedo_color = Color(.3, .9, 1, .28)
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		q.material = mt
		sh.mesh = q
		sh.position.y = 1
		n.add_child(sh)
		var shadow := add(blob(1.7, Color(0, 0, 0, .32)))
		bodies.append({"n": n, "f": fl, "s": sh, "sh": shadow, "roll": 0.0})
	pools.coin = multi(Models.thing("coin"), blank(r.coins.size()))
	pools.box = multi(Models.thing("box"), blank(r.boxes.size()))
	pools.peel = multi(Models.thing("peel"), blank(24))
	pools.oil = multi(Models.thing("oil"), blank(16))
	pools.rocket = multi(Models.thing("rocket"), blank(6))
	var dot := SphereMesh.new()
	dot.radius = .5; dot.height = 1.0; dot.radial_segments = 14; dot.rings = 7
	dot.material = Mesher.mat(true, true)
	smoke = MultiMesh.new()
	smoke.transform_format = MultiMesh.TRANSFORM_3D
	smoke.use_colors = true
	smoke.mesh = dot
	smoke.instance_count = SMOKE
	skid = MultiMesh.new()
	skid.transform_format = MultiMesh.TRANSFORM_3D
	var strip := Mesher.new()
	strip.quad(Vector3(-.5, 0, -.17), Vector3(.5, 0, -.17), Vector3(.5, 0, .17), Vector3(-.5, 0, .17), Color(.05, .05, .08, .45), Vector3.UP)
	skid.mesh = strip.done(true)
	skid.mesh.surface_set_material(0, Mesher.mat(true, true))
	skid.instance_count = SKID
	for m in [smoke, skid]:
		for i in m.instance_count: m.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .001), Vector3(0, -40, 0)))
		var n := MultiMeshInstance3D.new()
		n.multimesh = m
		n.custom_aabb = AABB(Vector3(-900, -50, -900), Vector3(1800, 200, 1800))
		root.add_child(n)
	if wet: # 빗줄기
		var b := Mesher.new()
		for i in 130: b.box(Vector3(randf_range(-16, 16), randf_range(-8, 12), randf_range(-26, 2)), Vector3(.03, randf_range(.7, 1.5), .03), Color("d5ecff"))
		rain = MultiMeshInstance3D.new()
		var im := MeshInstance3D.new()
		im.mesh = b.done(true)
		im.name = "Rain"
		root.add_child(im)
	build_gimmicks()
	cam_a = r.track.angle(r.me.s)
	cam_p = Vector3.ZERO
	sync(0)

# 바닥에서 떠 있는 높이: 점프대 오르막 + 포물선
func lift(k) -> float:
	if k.air > 0:
		var u: float = 1 - k.air / Race.AIR
		return 1.3 * (1 - u) + 8.0 * u * (1 - u)
	if absf(k.lat) < 3.4:
		for r in race.ramps:
			var g := wrapf(r.s - k.s, -race.track.length / 2, race.track.length / 2)
			if g > 0 and g < 6: return 1.3 * (1 - g / 6)
	return 0.0

func build_gimmicks() -> void:
	var m := Mesher.new()
	for p in race.pads:
		var a := [w3(p.s - 3, p.lat - 2.2, .05), w3(p.s - 3, p.lat + 2.2, .05), w3(p.s + 3, p.lat + 2.2, .05), w3(p.s + 3, p.lat - 2.2, .05)]
		m.quad(a[0], a[1], a[2], a[3], Color("0f78d8"), Vector3.UP)
		for i in 3:
			var s: float = p.s - 2.6 + i * 1.8
			for e in [-1, 1]: m.quad(w3(s, p.lat + e * 1.8, .08), w3(s + .7, p.lat + e * 1.8, .08), w3(s + 1.7, p.lat, .08), w3(s + 1.0, p.lat, .08), Color("fff06a"), Vector3.UP)
	for r in race.ramps:
		for i in 6:
			var h0 := 1.3 * i / 6.0 + .04
			var h1 := 1.3 * (i + 1) / 6.0 + .04
			var s: float = r.s - 6 + i
			m.quad(w3(s, -3.4, h0), w3(s, 3.4, h0), w3(s + 1, 3.4, h1), w3(s + 1, -3.4, h1), Color("ff7a1e") if i % 2 else Color("ffd23e"), Vector3.UP)
			for e in [-1, 1]:
				var n := (w3(s, e * 3.4) - w3(s, 0)).normalized()
				m.quad(w3(s, e * 3.4, 0), w3(s + 1, e * 3.4, 0), w3(s + 1, e * 3.4, h1), w3(s, e * 3.4, h0), Color("a84a10"), n)
	add(m.done(true))

func blank(n: int) -> Array:
	var a := []
	for i in n: a.append(Transform3D(Basis(), Vector3(0, -60, 0)))
	return a

func blob(r: float, c: Color, seg := 14) -> ArrayMesh:
	var m := Mesher.new()
	for i in seg: m.tri(Vector3.ZERO, Vector3(cos(i * TAU / seg), 0, sin(i * TAU / seg)) * r, Vector3(cos((i + 1) * TAU / seg), 0, sin((i + 1) * TAU / seg)) * r, c, Vector3.UP)
	var a := m.done(true)
	a.surface_set_material(0, Mesher.mat(true, true))
	return a

func build_track(W: Dictionary, wet: bool) -> void:
	var T := race.track
	var m := Mesher.new()
	var road := Color(W.road).darkened(.22) if wet else Color(W.road)
	var wa := Color(W.wall[0])
	var wb := Color(W.wall[1])
	var ground := Color(W.ground)
	var H := D.HALF
	for i in T.n:
		var s := i * Track.DS
		var s2 := s + Track.DS
		var c := absf(T.bend(s - 12, 30))
		var up := Vector3.UP
		m.quad(w3(s, -H), w3(s, H), w3(s2, H), w3(s2, -H), road if i % 8 < 4 else road.lightened(.035), up)
		for e in [-1, 1]:
			var stripe := Color.WHITE if int(i / 2.0) % 2 else wb # 연석
			if c > .012: m.quad(w3(s, e * (H - 1.0), .03), w3(s, e * H, .06), w3(s2, e * H, .06), w3(s2, e * (H - 1.0), .03), stripe, up)
			else: m.quad(w3(s, e * (H - .5), .03), w3(s, e * (H - .25), .03), w3(s2, e * (H - .25), .03), w3(s2, e * (H - .5), .03), Color(W.line), up)
			var col := wa if int(i / 3.0) % 2 else wb
			var a := w3(s, e * H)
			var b := w3(s2, e * H)
			var inn := (w3(s, 0) - a).normalized()
			var h := Vector3(0, 1.0, 0)
			m.quad(a, b, b + h, a + h, col, inn)
			m.quad(a + h, b + h, b + h - inn * .5, a + h - inn * .5, col.lightened(.2), up)
			var o1 := a - inn * .5
			var o2 := b - inn * .5
			m.quad(o1 + h, o2 + h, Vector3(o2.x, 0, o2.z) - inn * 5, Vector3(o1.x, 0, o1.z) - inn * 5, ground.darkened(.12), (up - inn).normalized())
		if i % 6 < 3: m.quad(w3(s, -.16, .03), w3(s, .16, .03), w3(s2, .16, .03), w3(s2, -.16, .03), Color(W.line), up)
		# 급코너 바깥 화살표 간판
		var b2 := T.bend(s, 12)
		if absf(b2) > .025 and i % 7 == 0:
			var e2 := -signf(b2)
			var p := w3(s, e2 * (H + .4), 2.0)
			var f := Vector2.from_angle(T.angle(s))
			var fwd := Vector3(f.x, 0, f.y)
			var inw := (w3(s, 0) - w3(s, e2 * H)).normalized()
			m.quad(p - fwd * 2 - Vector3(0, .9, 0), p + fwd * 2 - Vector3(0, .9, 0), p + fwd * 2 + Vector3(0, .9, 0), p - fwd * 2 + Vector3(0, .9, 0), Color("ffc928"), inw)
			var q := p + inw * .06
			for x in [-1.1, .1]:
				m.quad(q + fwd * x + Vector3(0, .7, 0), q + fwd * (x + .5) + Vector3(0, .7, 0), q + fwd * (x + 1.2), q + fwd * (x + .7), Color("1b1d26"), inw)
				m.quad(q + fwd * x - Vector3(0, .7, 0), q + fwd * (x + .5) - Vector3(0, .7, 0), q + fwd * (x + 1.2), q + fwd * (x + .7), Color("1b1d26"), inw)
	for i in 12: # 출발선
		for j in 2: m.quad(w3(j * 1.4, -H + i * 1.5, .05), w3(j * 1.4, -H + i * 1.5 + 1.5, .05), w3(j * 1.4 + 1.4, -H + i * 1.5 + 1.5, .05), w3(j * 1.4 + 1.4, -H + i * 1.5, .05), Color.WHITE if (i + j) % 2 else Color("1b1d26"), Vector3.UP)
	for e in [-1, 1]: m.tube(w3(2, e * (H + 1), -2), w3(2, e * (H + 1), 7.4), .45, .45, wb, 8)
	var rot := -T.angle(2) + PI / 2
	m.box(w3(2, 0, 7), Vector3(H * 2 + 3.4, 2.2, .7), wb, 1.0, rot)
	for i in 16:
		for j in 2:
			var p := w3(1.55, -H + 1.2 + i * 1.05, 6.55 + j * .9)
			m.box(p, Vector3(1.0, .85, .12), Color.WHITE if (i + j) % 2 else Color("1b1d26"), 1.0, rot)
	var mi := add(m.done())
	mi.name = "Track"

func build_world(W: Dictionary) -> void:
	var T := race.track
	var mid := Vector2.ZERO
	for i in range(0, T.n, 5): mid += T.pts[i]
	mid /= ceilf(T.n / 5.0)
	var g := Mesher.new()
	var c3 := Vector3(mid.x, 0, mid.y)
	g.quad(c3 + Vector3(-700, 0, -700), c3 + Vector3(700, 0, -700), c3 + Vector3(700, 0, 700), c3 + Vector3(-700, 0, 700), Color(W.ground), Vector3.UP)
	add(g.done())
	# 하늘 돔: 꼭짓점 색으로 만든 그러데이션
	var sky := Mesher.new()
	for i in 24:
		var a := i * TAU / 24
		var b := (i + 1) * TAU / 24
		for j in 6:
			var h0 := -60 + j * 70.0
			var h1 := h0 + 70
			var r0 := 560.0 * cos(clampf(j / 6.0, 0, 1) * 1.4)
			var r1 := 560.0 * cos(clampf((j + 1) / 6.0, 0, 1) * 1.4)
			var col := Color(W.sky[1]).lerp(Color(W.sky[0]), clampf((j - .6) / 3.0, 0, 1))
			var p := [Vector3(cos(a) * r0, h0, sin(a) * r0), Vector3(cos(b) * r0, h0, sin(b) * r0), Vector3(cos(b) * r1, h1, sin(b) * r1), Vector3(cos(a) * r1, h1, sin(a) * r1)]
			sky.quad(p[0], p[1], p[2], p[3], col, -(p[0] + p[2]).normalized())
	if race.stage < 6:
		for i in 16: # 구름
			var q := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 16 + randf() * .3) * 430 + Vector3(0, randf_range(70, 170), 0)
			for j in 4: sky.ball(q + Vector3(randf_range(-26, 26), randf_range(-3, 6), randf_range(-26, 26)), Vector3(22, 9, 22) * randf_range(.6, 1.1), Color(1, 1, 1).lerp(Color(W.sky[1]), .25), 8)
	else:
		sky.ball(Vector3(180, 220, -380), Vector3(34, 34, 34), Color("ffe9c0"), 14)
		for i in 130: sky.box(Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * 420 + Vector3(0, randf_range(60, 280), 0), Vector3.ONE * randf_range(1, 2.4), Color("fff3d8"))
	for i in 26: # 먼 산
		var q := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 26) * randf_range(380, 440)
		sky.ball(q, Vector3(randf_range(40, 80), randf_range(18, 56), 40), Color(W.sky[1]).lerp(Color(W.ground), .4) if race.stage < 6 else Color("2c1c58"), 8)
	var mt := Mesher.mat(true).duplicate()
	mt.disable_fog = true
	var sm := sky.done(true)
	sm.surface_set_material(0, mt)
	add(sm, c3).name = "Sky"
	# 길가 소품
	var xs := [[], [], []]
	var tries := 0
	while tries < 420:
		tries += 1
		var s := randf() * T.length
		var p := T.at(s, (D.HALF + (9.0 if W.prop == "tower" else 6.5) + pow(randf(), 2) * 55) * (1 if randf() < .5 else -1))
		var ok := true
		for i in range(0, T.n, 3):
			if T.pts[i].distance_squared_to(p) < pow(D.HALF + (7.5 if W.prop == "tower" else 5.5), 2):
				ok = false
				break
		if ok:
			for l in xs:
				for x in l:
					if Vector2(x.origin.x, x.origin.z).distance_squared_to(p) < (80 if W.prop == "tower" else 22): ok = false
		if ok:
			var v := 0 if randf() < .5 else 1 if randf() < .7 else 2
			xs[v].append(Transform3D(Basis(Vector3.UP, randf() * TAU if W.prop != "tower" else randi() % 4 * PI / 2).scaled(Vector3.ONE * randf_range(.85, 1.35)), Vector3(p.x, -.2, p.y)))
	for v in 3: multi(Models.prop(W.prop, v), xs[v])
	if W.prop == "palm": # 바다
		var sea := Mesher.new()
		for i in 40:
			var a := i * TAU / 40
			var b := (i + 1) * TAU / 40
			var f := func(q: float, r: float) -> Vector3: return Vector3(cos(q) * r, .12, sin(q) * r)
			sea.quad(f.call(a, 262 + sin(i * 1.7) * 9), f.call(b, 262 + sin((i + 1) % 40 * 1.7) * 9), f.call(b, 275), f.call(a, 275), Color.WHITE, Vector3.UP)
			sea.quad(f.call(a, 272), f.call(b, 272), f.call(b, 700), f.call(a, 700), Color("18a8c4"), Vector3.UP)
		add(sea.done(), c3)

func puff(p: Vector3, c: Color, v: Vector3, r: float) -> void:
	if puffs.size() >= SMOKE: puffs.pop_front()
	puffs.append({"p": p, "c": c, "v": v, "r": r, "t": 0.0, "T": randf_range(.35, .6)})

func sync(dt: float) -> void:
	if race == null: return
	t += dt
	var T := race.track
	for i in race.karts.size():
		var k := race.karts[i]
		var b: Dictionary = bodies[i]
		var h := T.height(k.s)
		var pitch := atan2(T.height(k.s + 3) - T.height(k.s - 3), 6)
		var spin := (1.05 - k.spin) * 13.0 if k.spin > 0 else 0.0
		b.roll = lerpf(b.roll, clampf(angle_difference(k.va, k.th), -.6, .6) * .22 + k.steer * .05, minf(1, dt * 9))
		var hop := maxf(0, sin(minf(k.drift_t * 14, PI))) * .35 if k.drift != 0 and k.player else 0.0
		var pos := Vector3(k.pos.x, h + .04 + hop + lift(k) + sin(t * 40 + i) * .015 * minf(1, k.v / 10), k.pos.y)
		b.n.transform = Transform3D(Basis(Vector3.UP, -k.th - PI / 2 + spin) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.BACK, -b.roll), pos)
		b.sh.position = Vector3(k.pos.x, h + .09, k.pos.y)
		b.s.visible = k.shield > 0 or (k.guard > 0 and k == race.me)
		var fire := 1.0 if k.boost > 0 else .6 if k.snap > 0 else 0.0
		for f in b.f:
			f.visible = fire > 0
			f.scale = Vector3(1, 1, 1) * fire * randf_range(1.0, 1.5)
		if dt <= 0: continue
		var back := Vector3(-cos(k.th), 0, -sin(k.th))
		var right := Vector3(-sin(k.th), 0, cos(k.th))
		if k.drift != 0 and k.v > 15 and absf(k.prog - race.me.prog) < 70:
			for s in [-1, 1]:
				var wp: Vector3 = pos + back * 1.0 + right * s
				if randf() < dt * 24: puff(wp + Vector3(0, .25, 0), Color(1, 1, 1, .55) if k.gauge < .75 or not k.player else Color(.45, .85, 1, .8), back * 3 + Vector3(randf_range(-1, 1), 1.6, randf_range(-1, 1)), .45)
				if k.player and k.drift_t > .4: # 단계별 불꽃
					var sc: Color = [Color("fff6c0"), Color("4fd0ff"), Color("ff8a2a")][race.level(k)]
					for z in 1 + race.level(k): if randf() < dt * 45: puff(wp + Vector3(0, .15, 0), sc, back * randf_range(3, 7) + right * s * randf_range(0, 3) + Vector3(0, randf_range(2, 5), 0), .13 + .05 * race.level(k))
				if k.player:
					skid.set_instance_transform(skid_i, Transform3D(Basis(Vector3.UP, -k.va).scaled_local(Vector3(k.v * dt * 1.1 + .1, 1, 1)), wp * Vector3(1, 0, 1) + Vector3(0, h + .055, 0)))
					skid_i = (skid_i + 1) % SKID
		if k.slow > 0 and randf() < dt * 14: puff(pos + Vector3(0, 2.8, 0), Color(.25, .28, .4, .7), Vector3.UP, .8)
		if k.boost > 0 and randf() < dt * 20: puff(pos + back * 2.6 + Vector3(0, .7, 0), Color(.4, .8, 1, .5), back * 5, .4)
	for q in puffs:
		q.t += dt
		q.p += q.v * dt
	puffs = puffs.filter(func(q): return q.t < q.T)
	for i in SMOKE:
		if i < puffs.size():
			var q: Dictionary = puffs[i]
			var f: float = q.t / q.T
			smoke.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * q.r * (1 + f * 1.3)), q.p))
			smoke.set_instance_color(i, Color(q.c, q.c.a * (1 - f)))
		else: smoke.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * .001), Vector3(0, -40, 0)))
	var off := Transform3D(Basis(), Vector3(0, -60, 0))
	for i in race.coins.size():
		var c: Dictionary = race.coins[i]
		pools.coin.set_instance_transform(i, off if c.off > 0 else Transform3D(Basis(Vector3.UP, t * 3 + i * .3), w3(c.s, c.lat, 1.0)))
	for i in race.boxes.size():
		var c: Dictionary = race.boxes[i]
		pools.box.set_instance_transform(i, off if c.off > 0 else Transform3D(Basis(Vector3.UP, t * 1.4), w3(c.s, c.lat, 1.3 + sin(t * 3 + i) * .15)))
	for kind in ["peel", "oil"]:
		var l := race.traps.filter(func(q): return q.k == kind)
		for i in pools[kind].instance_count: pools[kind].set_instance_transform(i, Transform3D(Basis(Vector3.UP, i), w3(l[i].s, l[i].lat)) if i < l.size() else off)
	for i in 6:
		if i < race.rockets.size():
			var r: Dictionary = race.rockets[i]
			pools.rocket.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -T.angle(r.s) - PI / 2), w3(r.s, r.lat, 1.0)))
			if randf() < dt * 40: puff(w3(r.s - 1.5, r.lat, 1), Color(1, .6, .2, .8), Vector3.UP, .4)
		else: pools.rocket.set_instance_transform(i, off)
	camera(dt)

func camera(dt: float) -> void:
	var k := race.me
	var h := race.track.height(k.s)
	var p := Vector3(k.pos.x, h, k.pos.y)
	var v := get_viewport().get_visible_rect().size
	var tall := v.y > v.x
	shake = maxf(0, shake - dt * 2.5)
	if race.demo: # 시작 화면: 달리는 카트를 비스듬히 따라간다
		orbit += dt * .22
		var a := k.va + 2.5 + sin(orbit) * .5
		var q := p + Vector3(cos(a), 0, sin(a)) * (11.0 if tall else 8.5) + Vector3(0, 3.4, 0)
		cam_p = q if cam_p == Vector3.ZERO else cam_p.lerp(q, minf(1, dt * 7))
		cam.fov = 58
		cam.look_at_from_position(cam_p, p + Vector3(0, 1.2 if not tall else 1.0, 0))
		if not tall: cam.rotate_object_local(Vector3.UP, .3)
		return
	cam_a = lerp_angle(cam_a, lerp_angle(k.va, k.th, .35), minf(1, dt * 7))
	var d := Vector3(cos(cam_a), 0, sin(cam_a))
	var back := 7.6 if not tall else 9.2
	h += lift(k) * .55
	p.y = h
	var hot := 1.0 if k.boost > 0 else .5 if k.snap > 0 else 0.0
	var up := race.track.height(k.s - back)
	cam_p = p - d * (back + hot * .8)
	cam_p.y = maxf(up, h) + (3.5 if not tall else 4.6)
	var j := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * shake * .3
	cam.look_at_from_position(cam_p + j, p + d * 6 + Vector3(0, 1.2, 0))
	var goal := (68.0 if not tall else 80.0) + hot * 13 + clampf(k.v - 30, 0, 12) * .5
	cam.fov = lerpf(cam.fov, goal, minf(1, dt * 6)) if dt > 0 else goal
	var r := root.get_node_or_null("Rain")
	if r: r.transform = Transform3D(Basis(Vector3.UP, -cam_a - PI / 2), cam_p + Vector3(0, -fposmod(t * 34, 8) + 3, 0))
