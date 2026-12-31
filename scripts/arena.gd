class_name Arena
extends Node3D
# 방 하나의 전투. 피해 계산, 예고 표시, 투사체, 전리품, 문을 맡는다.
signal cleared
signal died
signal boss_down
signal got(it: Dictionary)
signal enter(kind: String)
signal merchant
signal altar
signal opened

var v: Vault
var sfx: Sfx
var pad := {"move": Vector2.ZERO, "aim": Vector2.ZERO, "mouse": false, "hold": false}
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
var look := Vector2.ZERO
var hits := 0
var rest := 0.0

func _ready() -> void:
	add_child(fx)
	cam.fov = 40
	cam.far = 90
	add_child(cam)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 46
	sun.shadow_blur = 1.4
	sun.rotation = Vector3(-1.05, .6, 0)
	add_child(sun)
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.fog_enabled = true
	e.fog_mode = Environment.FOG_MODE_DEPTH
	e.fog_depth_begin = 24
	e.fog_depth_end = 44
	e.glow_enabled = true
	e.glow_intensity = .7
	e.glow_bloom = .04
	e.glow_hdr_threshold = .95
	world.environment = e
	add_child(world)

func quality(low: bool) -> void:
	fx.few = low
	sun.shadow_enabled = not low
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
	fx.wipe()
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
	thing_used = false
	thing_near = false
	if run.phase == "camp" : return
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

func town() -> void: # 모닥불 앞의 사냥꾼
	wipe()
	if hero: hero.queue_free()
	hero = null
	half = Vector2(9, 7)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	build(rng, "town", 0)
	world.environment.ambient_light_energy = .5
	sun.light_energy = .5
	for q in [[-3.6, -3.4, 0], [6.2, -4.2, 1], [3.6, -4.8, 0], [-6.5, -1.5, 1]]: Models.part(room, Models.prop(0, q[2]), Vector3(q[0], 0, q[1])).rotation.y = q[0]
	var f := Models.part(room, Models.keep("fire", func(m: Mesher):
		for i in 5: m.cone(Vector3(.8 * cos(i * 1.26), .05, .8 * sin(i * 1.26)), Vector3(-.15 * cos(i * 1.26), .5, -.15 * sin(i * 1.26)), .12, .09, Color("4a2f20"), 5)
		for i in 9: m.ball(Vector3(1.15 * cos(i * .7), .1, 1.15 * sin(i * .7)), Vector3(.24, .18, .22), Color("5a5a66"), 5)
		m.glow = true
		m.cone(Vector3(0, .15, 0), Vector3(0, 1.5, 0), .42, 0, Color("ff8a2a"), 6)
		m.cone(Vector3(.15, .15, .1), Vector3(.25, 1.0, .1), .25, 0, Color("ffd25a"), 5)), Vector3(3.2, 0, .6))
	f.name = "fire"
	lamp = OmniLight3D.new()
	lamp.light_color = Color("ff9a4a")
	lamp.omni_range = 11
	lamp.position = Vector3(3.2, 1.6, .9)
	room.add_child(lamp)
	dress()

func dress() -> void: # 마을에 서 있는 모습
	if hero or not room: return
	if room.has_node("doll"):
		room.get_node("doll").free()
	var w := v.at("weapon")
	var d := Models.hero(w.kind if w else "sword", D.RCOL[w.r] if w and w.r >= 2 else Color.TRANSPARENT)
	d.name = "doll"
	d.position = Vector3(1.0, 0, .2)
	d.scale = Vector3.ONE * 1.3
	d.rotation.y = .55
	d.get_node("body/armR").rotation.x = -.5
	d.get_node("body/armL").rotation.x = -.35
	room.add_child(d)

var lamp: OmniLight3D

const LOOK := [
	{"sky": "0c0a12", "amb": "6a6888", "sun": "a9b4e8", "sp": .95, "tile": "3a3a44", "alt": "484650", "edge": "2b2a34", "torch": "ff9438"},
	{"sky": "0a111b", "amb": "4d6078", "sun": "a8bfdc", "sp": .75, "tile": "26323f", "alt": "303e4d", "edge": "1e2935", "torch": "ffb070"},
	{"sky": "120608", "amb": "7a5254", "sun": "e8a684", "sp": .95, "tile": "3a2a2e", "alt": "463236", "edge": "261a1e", "torch": "ff5a1a"},
]
func build(rng: RandomNumberGenerator, kind: String, act := -1) -> void:
	if act < 0: act = v.run.act
	var l: Dictionary = LOOK[act]
	var e := world.environment
	e.background_color = Color(l.sky)
	e.fog_light_color = Color(l.sky)
	e.ambient_light_color = Color(l.amb)
	e.ambient_light_energy = .7
	sun.light_color = Color(l.sun)
	sun.light_energy = l.sp
	room = Node3D.new()
	add_child(room)
	var m := Mesher.new()
	var nx := int(ceil(half.x)) + 1
	var ny := int(ceil(half.y)) + 1
	for x in range(-nx / 2 - 1, nx / 2 + 1): # 2칸짜리 돌판
		for y in range(-ny / 2 - 1, ny / 2 + 1):
			var c := Color(l.tile).lerp(Color(l.alt), rng.randf()).darkened(rng.randf() * .12)
			var h := rng.randf() * .05
			var q := Vector3(x * 2 + 1, -.3 - h, y * 2 + 1)
			if absf(q.x) > half.x + 1.4 or absf(q.z) > half.y + 1.4: continue
			m.box(q, Vector3(1.98, .5, 1.98), c, .955)
			if rng.randf() < .1: # 막마다 다른 바닥 흔적
				var o := Vector3(q.x + rng.randf() - .5, -.03 - h, q.z + rng.randf() - .5)
				if act == 0: for i in 4: m.cone(o + Vector3(i * .13 - .2, 0, rng.randf() * .3), o + Vector3(i * .2 - .3, .28, rng.randf() * .3), .05, 0, Color("5d7a4a"), 3)
				elif act == 1: m.cone(o, o + Vector3(0, .05, 0), .6 + rng.randf() * .4, .4, Color("6d8296"), 7)
	m.glow = act == 2
	m.box(Vector3(0, -.2, 0), Vector3(half.x * 2 + 3, .1, half.y * 2 + 3), Color("d8481a") if act == 2 else Color(l.edge).darkened(.5))
	m.glow = false
	# 벽: 뒤쪽은 높고 앞쪽은 낮다
	var ec := Color(l.edge)
	for s in [-1, 1]:
		var x: float = s * (half.x + 1.4)
		var z := -half.y - 1.0
		while z < half.y + 1.4:
			m.box(Vector3(x, .5, z), Vector3(1.3, rng.randf_range(1.6, 2.6), 1.9), ec.lightened(rng.randf() * .1), .9)
			z += 1.95
	var x := -half.x - 1.0
	while x < half.x + 1.4:
		m.box(Vector3(x, 1.0, -half.y - 1.5), Vector3(1.9, rng.randf_range(3.2, 4.4), 1.4), ec.lightened(rng.randf() * .1), .92)
		m.box(Vector3(x, -.1, half.y + 1.4), Vector3(1.9, rng.randf_range(.5, .8), 1.2), ec.lightened(rng.randf() * .1), .9)
		x += 1.95
	Models.part(room, m.done())
	for s in [-1, 1]: # 횃불
		for k in [-.55, .55]:
			var tp := Vector3(s * (half.x + .8), 1.9, k * half.y) if k > 0 else Vector3(s * half.x * .62, 2.6, -half.y - .7)
			var f := Models.part(room, Models.keep("torch%d" % act, func(q: Mesher):
				q.cone(Vector3(0, -.6, 0), Vector3(0, 0, 0), .06, .16, Color("3a2a22"), 5)
				q.glow = true
				q.cone(Vector3.ZERO, Vector3(0, .5, 0), .17, 0, Color(l.torch).lightened(.3), 5)), tp)
			f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var o := OmniLight3D.new()
			o.light_color = Color(l.torch)
			o.light_energy = 5.0
			o.omni_range = 11
			o.position = tp + Vector3(0, .4, .6)
			room.add_child(o)
	if kind in ["fight", "elite", "boss", "horde"]:
		for i in (4 if kind == "boss" else rng.randi_range(3, 5)):
			for tries in 20:
				var q := Vector2(rng.randf_range(-half.x + 3, half.x - 3), rng.randf_range(-half.y + 3.4, half.y - 4.5))
				if kind == "boss": q = Vector2((half.x - 4) * (1 if i % 2 else -1), (half.y - 4.4) * (1 if i < 2 else -1))
				if q.length() < 2.5 or rocks.any(func(o): return o[0].distance_to(q) < 4): continue
				rocks.append([q, 1.0])
				var g := Models.part(room, Models.prop(act, rng.randi() % 2), Vector3(q.x, 0, q.y))
				g.rotation.y = rng.randf_range(-.4, .4)
				break

func open_gates() -> void:
	if gates: return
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
		w.scale = Vector3(2.4, 1, 2.8)
		w.rotation.x = -PI / 2
		w.material_override = Mesher.veil(Color(cols[ks[i]], .65), true)
		var t := Label3D.new()
		t.text = D.ROOM_KO[ks[i]] + "\n" + D.ROOM_GIFT[ks[i]]
		t.font = fx.font
		t.font_size = 52
		t.pixel_size = .013
		t.outline_size = 16
		t.modulate = cols[ks[i]].lightened(.35)
		t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		t.no_depth_test = true
		t.position = Vector3(0, 4.3, 0)
		n.add_child(t)
		n.scale = Vector3.ONE * .01
		create_tween().tween_property(n, "scale", Vector3.ONE, .35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func spawn(id: String, q: Vector2, elite := false) -> Foe:
	var f := Foe.new()
	add_child(f)
	f.setup(self, id, q, elite)
	foes.append(f)
	fx.ring(q, f.r * 2, Color(.8, .3, .9, .8), .7)
	fx.burst(q, Color("4a3a50"), 8, 4, .1, .2, .7)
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

func later(t: float, f: Callable) -> void: events.append([t, f])
func freeze(t: float) -> void: stop = maxf(stop, t)

# ---------- 피해 ----------
# o: arc dir push skill main(기본 공격) sec(딸린 효과) stun slow ice mute dot ult
func strike(q: Vector2, r: float, m: float, o := {}) -> int:
	var n := 0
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
	f.struck()
	fx.text(f.p, Fx.big(x) + ("!" if crit else ""), Color("ffd23f") if crit else Color("ff9a5a") if o.get("dot") else Color("fff4e0") if not o.get("skill") else Color("9fd8ff"), 62 if crit else 42 if not o.get("dot") else 32, 1.6 + f.r)
	if not o.get("mute"):
		fx.burst(f.p, [Color("d8cfb4"), Color("bfe6ff"), Color("ff8a4a")][v.run.act], 7 if crit else 4, 7)
		sfx.play("crit" if crit else "hit", randf_range(.9, 1.1))
	if not f.boss:
		f.push += d * float(o.get("push", 2.0)) / (1.0 + f.r * (1.5 if f.elite else .6))
		if o.has("stun") and not f.elite:
			f.stun = maxf(f.stun, o.stun)
			calm(f)
			if f.mode == "wind": f.rest(.3)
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
	var c: Color = [Color("d8cfb4"), Color("9fd8ff"), Color("ff6a3a")][v.run.act]
	fx.burst(f.p, c, 60 if f.boss else 26 if f.elite else 13, 13 if f.boss else 8, .9, .24, .75)
	fx.disc(f.p, f.r * 2.4, Color(c, .6))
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
		later(1.6, func(): boss_down.emit())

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
		var c: Color = D.RCOL[r]
		var b := Models.part(o.node, Models.gear(o.it), Vector3(0, .5, 0), "b")
		b.scale = Vector3.ONE * (.75 if o.it.slot == "weapon" else 1.1)
		if o.it.slot == "weapon": b.rotation.x = -.5
		var h: float = [0.0, 1.6, 3.2, 7.0, 10.0][r]
		if h > 0: # 등급이 높을수록 높은 빛기둥
			var m := Models.keep("beam", func(k: Mesher):
				k.glow = true
				k.cone(Vector3.ZERO, Vector3(0, 1, 0), 1, .5, Color.WHITE, 8))
			var e := Models.part(o.node, m)
			e.scale = Vector3(.1 + r * .05, h, .1 + r * .05)
			e.material_override = Mesher.veil(Color(c, .4), true)
			e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var d := Models.part(o.node, Mesher.flat("ring", TAU, .75), Vector3(0, .05, 0))
		d.material_override = Mesher.veil(Color(c, .25 + .15 * r), true)
		d.scale = Vector3.ONE * (.45 + .1 * r)
		var l := Label3D.new()
		l.text = o.it.n
		l.modulate = c
		l.font_size = 30
		l.pixel_size = .012
		l.outline_size = 12
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.no_depth_test = true
		l.position.y = 1.7
		o.node.add_child(l)
		if r >= 3:
			slowmo = maxf(slowmo, .7)
			fx.ring(q, 6 + r, c, .9)
			fx.burst(q, c, 40, 11, 1, .2, 1.0)
			fx.jolt(.7)
			fx.text(q, D.RAR[r] + "!", c, 90, 3.4)
			sfx.play("mythic" if r == 4 else "legend")
		elif r == 2: sfx.play("rare")
	else: Models.part(o.node, Models.thing("coin" if o.has("gold") else "shard"), Vector3(0, .25, 0), "b")
	drops.append(o)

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
	var c := Color(1, .22, .12)
	var mesh := Mesher.flat("line") if o.has("line") else Mesher.flat("disc", o.arc) if o.has("arc") else Mesher.flat("disc", TAU, o.get("in", 0.0) / o.r)
	var s := Vector3(o.w, 1, o.line) if o.has("line") else Vector3(o.r, 1, o.r)
	var b := Models.part(n, mesh)
	b.material_override = Mesher.veil(Color(c, .26))
	b.scale = s
	var g := Models.part(n, mesh, Vector3(0, .02, 0))
	g.material_override = Mesher.veil(Color(c, .42), true)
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
func _process(dt: float) -> void:
	dt = minf(dt, .05)
	if not hero:
		if lamp and is_instance_valid(lamp):
			var t := Time.get_ticks_msec() * .001
			lamp.light_energy = 4.5 + sin(t * 9) * .5 + sin(t * 23) * .4
			room.get_node("fire").scale.y = 1.0 + sin(t * 11) * .08
			room.get_node("doll/body").position.y = .55 + sin(t * 1.8) * .015
			if randf() < dt * 14: fx.burst(Vector2(3.2, .6), Color("ff9a3a"), 1, 2.6, 1.2, .1, 1.0)
			fx.tick(dt)
			cam.position = Vector3(1.0 + sin(t * .2) * .3, 3.6, 8.6)
			cam.look_at(Vector3(.2, 1.35, 0))
		return
	if not paused:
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
	for g in gates:
		if hero.p.distance_to(g[1]) < 1.5 and not hero.dead:
			sweep()
			enter.emit(g[0])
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
			fx.burst(q, [Color("6a6a7a"), Color("bfe6ff"), Color("ff7a2a")][v.run.act], 8, 7, .1, .24)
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
	if boss: to = hero.p.lerp(boss.p, .25)
	to = to.clamp(-half * .55, half * .55)
	look = look.lerp(to, minf(1, dt * 6))
	var s := fx.shake * fx.shake * .45
	var asp := get_viewport().get_visible_rect().size.aspect()
	var back := clampf(1.7 / asp, 1.0, 2.2) # 좁은 화면이면 물러난다
	cam.position = Vector3(look.x + randf_range(-s, s), 17.2 * back + randf_range(-s, s), look.y + 11.6 * back)
	cam.look_at(Vector3(look.x + randf_range(-s, s) * .4, 0, look.y - .6))
