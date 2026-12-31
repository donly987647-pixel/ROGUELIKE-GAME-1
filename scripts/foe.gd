class_name Foe
extends Node3D
# 적 한 마리. 행동은 kind마다 다르고 보스는 정해진 공격 묶음을 돌려 쓴다.
var a: Arena
var id := ""
var kind := ""
var p := Vector2.ZERO
var face := Vector2(0, 1)
var hp := 1.0
var top := 1.0
var dmg := 1.0
var speed := 3.0
var r := .5
var elite: Array = []
var boss := false
var rig: Node3D
var meshes: Array = []
var hit_mat: StandardMaterial3D = Mesher.veil(Color(1, .95, .85, .85))
var flash := 0.0
var born := .7
var mode := "move"   # move wind dash rest
var t := 0.0
var cool := 1.0
var push := Vector2.ZERO
var slow := 0.0
var ice := 0.0       # 서리 겹침
var frozen := 0.0
var stun := 0.0
var burn := 0.0
var burn_t := 0.0
var shield := 0.0
var shield_t := 3.0
var storm := 2.0
var walk := 0.0
var side := 1.0
var dash_v := Vector2.ZERO
var bit := false     # 이번 돌진에서 이미 때렸는지
var dead := false
var plan: Array = [] # 보스의 예약 행동 [남은 시간, 할 일]
var busy := 0.0
var last := -1
var raged := false
var tag: Label3D
var swing := 0.0
var doll: Doll       # 뼈대가 있으면
var big := Vector3.ONE # 본디 크기
var was := Vector2.ZERO
var pace := 0.0
var last_d := Vector2.ZERO # 마지막에 맞은 방향과 세기
var last_m := 0.0
const CLIP := { # 서 있기, 걷기, 공격, 걷기 빠르기
	"skel": ["ready", "walk", "cut1", .55], "archer": ["ready", "walk", "draw", .5], "ghoul": ["bare", "run2", "claw1", .32], "golem": ["bare", "walk2", "big3", .62],
	"shaman": ["idle2", "walk", "cast", .5], "icer": ["ready", "walk", "draw", .5], "guard": ["block", "walk", "cut3", .5], "imp": ["bare", "run3", "throw", .3],
	"hellk": ["idle2", "walk", "big3", .5], "priest": ["idle2", "walk", "raise", .5],
	"keeper": ["idle2", "walk2", "big1", .5], "knight": ["idle2", "walk", "big1", .4], "lord": ["bare", "walk2", "big1", .45],
}
const SIGN := {"keeper": ["", "big3", "summon", "cast", "raise"], "knight": ["thrust", "raise", "cast", "cut2", "big2"], "lord": ["raise", "big3", "cast", "summon", "roar"]} # 보스 공격마다 하는 몸짓

func setup(ar: Arena, i: String, at: Vector2, is_elite := false) -> void:
	a = ar
	id = i
	p = at
	var tier: int = a.v.run.tier
	var act: int = a.v.run.act
	boss = D.BOSS.has(id)
	if boss:
		var b: Array = D.BOSS[id]
		top = b[0] * D.foe_hp(tier, act)
		dmg = b[1] * D.foe_dmg(tier, act)
		speed = b[2]
		r = b[3]
		rig = Models.boss(id)
		born = 1.6
		cool = .6
	else:
		var f: Array = D.FOE[id]
		top = f[1] * D.foe_hp(tier, act)
		dmg = f[2] * D.foe_dmg(tier, act)
		if a.v.run.kind == "horde": top *= D.HORDE_HP
		speed = f[3] * randf_range(.92, 1.08)
		r = f[4]
		kind = f[5]
		rig = Models.foe(id)
		rig.scale *= 1.18
		cool = randf_range(.3, 1.4)
		if is_elite:
			top *= 6.5
			dmg *= 1.35
			r *= 1.35
			rig.scale *= 1.3
			var l := D.ELITE.keys()
			l.shuffle()
			elite = l.slice(0, (2 if act > 0 else 1) + int(tier >= 6))
			if "swift" in elite: speed *= 1.4
			tag = Label3D.new()
			tag.text = " · ".join(elite.map(func(e): return D.ELITE[e]))
			tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tag.no_depth_test = true
			tag.font = a.fx.font
			tag.font_size = 40
			tag.pixel_size = .012
			tag.modulate = Color("ffcf5a")
			tag.outline_size = 12
			tag.position.y = 2.6 + r
			add_child(tag)
	hp = top
	side = 1.0 if randf() < .5 else -1.0
	add_child(rig)
	doll = rig as Doll
	big = rig.scale
	was = p
	if doll: doll.shot("spawn", born, 0)
	for n in rig.find_children("*", "MeshInstance3D", true, false): meshes.append(n)
	if elite: # 정예는 발밑에 금빛 고리
		var g := Models.part(self, Mesher.flat("ring", TAU, .8), Vector3(0, .06, 0))
		g.material_override = Mesher.veil(Color(1, .75, .25, .8), true)
		g.scale = Vector3.ONE * r * 1.6
	pose(0)

func gone() -> bool: return dead or born > 0
func fast() -> float: return a.rate * (1.4 if "swift" in elite else 1.0) * (1.25 if raged else 1.0)
func ang() -> float: return atan2(face.x, face.y)

func tick(dt: float) -> void:
	if flash > 0:
		flash -= dt
		if flash <= 0: overlay(null)
	if born > 0:
		born -= dt
		pose(dt)
		if born <= 0 and boss:
			a.fx.jolt(.8)
			if doll: doll.shot("taunt", .9, .15)
		return
	if burn > 0:
		burn -= dt
		burn_t -= dt
		if burn_t <= 0:
			burn_t = .5
			a.fx.burst(p, Color("ff7a2a"), 3, 3, 1.0, .14)
			a.hurt(self, .28, {"sec": true, "mute": true, "dot": true})
			if dead: return
	if frozen > 0:
		frozen -= dt
		if frozen <= 0: overlay(null)
		move(push * dt, dt)
		push = push.move_toward(Vector2.ZERO, dt * 40)
		return
	slow = maxf(0, slow - dt)
	var k := dt * (.5 if slow > 0 else 1.0)
	specials(dt)
	if stun > 0:
		stun -= dt
		move(push * dt, dt)
		push = push.move_toward(Vector2.ZERO, dt * 40)
		pose(dt)
		return
	if boss: think_boss(k)
	else: think(k)
	move(push * dt, dt)
	push = push.move_toward(Vector2.ZERO, dt * 40)
	pose(dt)

func specials(dt: float) -> void:
	if "shield" in elite and shield <= 0:
		shield_t -= dt
		if shield_t <= 0:
			shield = top * .15
			shield_t = 7
			a.fx.ring(p, r * 2.4, Color(.5, .8, 1, .9))
	if "storm" in elite:
		storm -= dt
		if storm <= 0:
			storm = 2.6
			for i in 3: a.zone({"p": a.hero.p + Vector2.from_angle(randf() * TAU) * randf() * 3.5, "r": 1.6, "t": 1.0, "dmg": dmg * .8, "bolt": true})

func move(d: Vector2, _dt: float) -> void: p = a.fit(p + d, r)

func turn(to: Vector2, k := 1.0) -> void:
	if to.length() > .01: face = Vector2.from_angle(lerp_angle(face.angle(), to.angle(), k))

func warn(o: Dictionary) -> void: # 예고 표시. 죽거나 얼면 취소된다
	o.src = self
	o.dmg = o.get("dmg", dmg)
	a.zone(o)

func think(k: float) -> void:
	var d := a.hero.p - p
	var l := d.length()
	var n := d / maxf(l, .01)
	cool -= k
	match mode:
		"move":
			turn(n, minf(1, k * 8))
			var far := kind in ["shoot", "cast", "fan"]
			var go := n
			if far:
				go = n if l > 9 else -n if l < 5.5 else n.orthogonal() * side
				if l < 9 and randf() < k * .4: side = -side
			elif kind in ["melee", "swarm"] and l < r + 3.2 and not a.token(self): # 차례가 아니면 빙 돌며 틈을 본다
				go = n.orthogonal() * side * .55 - n * (.5 if l < r + 2.2 else 0.0)
				if randf() < k * .5: side = -side
			elif l < r + 1.0: go = Vector2.ZERO
			var step := go * speed * k * (.6 if far and l < 9 else 1.0)
			if a.blocked(p + go * 1.5, r): step = step.rotated(side * 1.1)
			move(step, k)
			walk += step.length() * 2.6
			if cool <= 0 and not a.hero.dead and (kind not in ["melee", "swarm"] or a.token(self)): start(l, n)
		"wind":
			t -= k * fast()
			swing = 1.0
			if t <= 0: fire(n)
		"dash":
			t -= k
			move(dash_v * k, k)
			walk += k * 20
			if not bit and p.distance_to(a.hero.p) < r + 1.0:
				bit = true
				a.hero.harm(dmg, p)
				leech()
			if t <= 0: rest(.7)
		"rest":
			t -= k
			swing = 0
			if t <= 0: mode = "move"

func rest(x: float) -> void:
	mode = "rest"
	t = x

func wind(x: float) -> void:
	mode = "wind"
	t = x
	if doll: doll.act("ready" if kind == "charge" else CLIP[id][2] if kind != "swarm" or randf() < .5 else "claw2", x / fast(), .5, .1, 1.7)

func start(l: float, n: Vector2) -> void:
	var f := fast()
	match kind:
		"melee", "swarm":
			if l > r + 1.5: return
			face = n
			var w := .5 if kind == "melee" else .36
			warn({"p": p, "r": r + 1.9, "arc": 1.7, "dir": n, "t": w / f, "swing": true})
			wind(w)
		"slam":
			if l > r + 2.6: return
			face = n
			warn({"p": p + n * 1.6, "r": 2.9, "t": .95 / f, "boom": true})
			wind(.95)
		"shoot":
			if l > 12: return
			face = n
			warn({"p": p, "line": 12.0, "w": .3, "dir": n, "t": .65 / f, "dmg": 0.0})
			wind(.65)
		"fan":
			if l > 11: return
			face = n
			wind(.7)
			a.fx.ring(p, r * 2, Color(.5, .9, 1, .9), .5)
		"cast":
			if l > 12: return
			face = n
			for i in (1 if a.v.run.act < 2 else 3): warn({"p": a.hero.p + (Vector2.from_angle(randf() * TAU) * randf_range(1.5, 3.2) if i else Vector2.ZERO), "r": 2.1, "t": 1.05 / f, "boom": true})
			wind(.8)
		"charge":
			if l > 10: return
			face = n
			warn({"p": p, "line": 9.5, "w": r * 2.2, "dir": n, "t": .7 / f, "dmg": 0.0})
			wind(.7)
		"bomb":
			if l > 2.0: return
			warn({"p": p, "r": 3.0, "t": .75 / f, "boom": true, "own": true})
			wind(.75)

func fire(n: Vector2) -> void:
	cool = randf_range(1.0, 2.0) / fast()
	swing = 0
	match kind:
		"shoot": a.shot({"p": p + face * .8, "v": face * 13, "r": .3, "dmg": dmg, "life": 1.4, "mesh": "orb%d" % a.v.run.act, "src": self})
		"fan":
			face = n
			for i in 3: a.shot({"p": p + n * .8, "v": n.rotated((i - 1) * .28) * 10, "r": .3, "dmg": dmg, "life": 1.6, "mesh": "orb1", "src": self})
		"charge":
			mode = "dash"
			t = .42
			bit = false
			dash_v = face * 21
			if doll:
				doll.free_up()
				doll.loop("run", 2.2, .05)
			a.sfx.play("dash", .7)
			return
		"bomb":
			a.kill(self, true)
			return
	rest(.45)

func leech() -> void:
	if "vampire" in elite and not dead:
		hp = minf(top, hp + top * .08)
		a.fx.text(p, "흡혈", Color("ff7a8a"), 36, 2.6)

# ---------- 보스 ----------
func then(x: float, f: Callable) -> void: plan.append([x / fast(), f])

func think_boss(k: float) -> void:
	var d := a.hero.p - p
	for i in range(plan.size() - 1, -1, -1):
		plan[i][0] -= k
		if plan[i][0] <= 0:
			var f: Callable = plan[i][1]
			plan.remove_at(i)
			f.call()
			if dead: return
	if not raged and hp < top * .5:
		raged = true
		plan.clear()
		a.calm(self)
		busy = 1.4
		mode = "move"
		if doll: doll.shot("roar", 1.4, .15, .6)
		a.fx.ring(p, 9, Color(1, .3, .2, 1), .8)
		a.fx.burst(p, Color("ff4a2a"), 60, 12)
		a.fx.jolt(1.0)
		a.sfx.play("roar")
		a.fx.text(p, "격노", Color("ff5a3a"), 70, 4)
		if id == "lord":
			big *= 1.18
			r *= 1.1
	if mode == "dash":
		t -= k
		move(dash_v * k, k)
		if not bit and p.distance_to(a.hero.p) < r + 1.0:
			bit = true
			a.hero.harm(dmg, p)
		if t <= 0: mode = "move"
		return
	busy -= k
	if busy > 0: return
	swing = 0
	if d.length() > r + 2.5:
		turn(d, minf(1, k * 5))
		move(d.normalized() * speed * fast() * k, k)
		walk += speed * k * 1.6
	cool -= k
	if cool > 0 or a.hero.dead: return
	var n := 5 if a.v.run.tier >= 4 else 4
	var i := randi() % n
	if i == last: i = (i + 1) % n
	last = i
	if doll and SIGN[id][i]: doll.act(SIGN[id][i], .75 / fast(), .7, .15, 1.5)
	call("%s%d" % [id, i])
	cool = .5 if raged else .9

func look() -> Vector2:
	var d := (a.hero.p - p).normalized()
	face = d
	return d
func lunge(v: float, x: float) -> void:
	mode = "dash"
	bit = true
	dash_v = face * v
	t = x
func cleave(rr: float, arc: float, x: float) -> void:
	swing = 1
	if doll: doll.act("big2" if arc > 6 else "big1" if side > 0 else "cut2", x / fast(), .5, .12, 1.7)
	side = -side
	warn({"p": p, "r": rr, "arc": arc, "dir": look(), "t": x / fast(), "swing": true})
	then(x, func(): swing = 0)
func rain(n: int, x: float, rr: float, wide := 13.0) -> void:
	for i in n: warn({"p": a.fit(a.hero.p + (Vector2.from_angle(randf() * TAU) * randf_range(2, wide) if i else Vector2.ZERO), .5), "r": rr, "t": (x + randf() * .5 * int(i > 0)) / fast(), "boom": true})
func radial(n: int, v: float, off := 0.0) -> void:
	for i in n: a.shot({"p": p, "v": Vector2.from_angle(TAU * i / n + off) * v, "r": .32, "dmg": dmg * .75, "life": 3.0, "mesh": "orb%d" % a.v.run.act, "src": self})
	a.sfx.play("cast")
func call_up(i: String, n: int) -> void:
	if a.foes.size() > 6: return
	for k in n: a.spawn(i, a.fit(p + Vector2.from_angle(TAU * k / n + randf()) * 4.5, .6))

func keeper0() -> void: # 좌우로 휘두르기
	cleave(6.2, 2.6, .75)
	then(.95, func():
		lunge(10, .15)
		then(.18, func(): cleave(6.2, 2.6, .55)))
	then(1.9, func(): cleave(7.2, TAU, .8))
	busy = 2.9 / fast()
func keeper1() -> void: # 땅울림
	for i in 3: warn({"p": p, "r": 3.5 * (i + 1), "in": 3.5 * i, "t": (.8 + i * .45) / fast(), "boom": true})
	busy = 2.0 / fast()
func keeper2() -> void: # 해골 소환
	a.sfx.play("roar", 1.3)
	call_up("skel", 3)
	then(.5, func(): rain(4, .9, 2.0, 7))
	busy = 1.6 / fast()
func keeper3() -> void: # 무덤의 손
	for i in 6: then(i * .28, func(): warn({"p": a.hero.p, "r": 1.7, "t": .7 / fast(), "boom": true}))
	busy = 2.5 / fast()
func keeper4() -> void: # (난이도 4) 원혼 방출
	for i in 3: then(.4 + i * .5, func(): radial(14, 7.5, i * .22))
	busy = 2.2 / fast()

func knight0() -> void: # 세 번 돌진
	for i in 3: then(i * .95, func():
		var d := look()
		swing = 1
		warn({"p": p, "line": 12.0, "w": 2.8, "dir": d, "t": .55 / fast(), "dmg": 0.0})
		then(.55, func():
			mode = "dash"
			bit = false
			dash_v = face * 32
			t = .36
			swing = 0
			a.sfx.play("dash", .6)))
	busy = 3.1 / fast()
func knight1() -> void: # 고드름 비
	for i in 2: then(i * .8, func(): rain(9, .95, 2.0))
	busy = 2.3 / fast()
func knight2() -> void: # 얼음 파편
	for i in 3: then(.35 + i * .45, func(): radial(16, 8.5, i * .2))
	busy = 1.9 / fast()
func knight3() -> void: # 십자 참격
	for j in 2: then(j * .85, func():
		for i in 4: warn({"p": p, "line": 16.0, "w": 2.4, "dir": Vector2.from_angle(PI / 2 * i + PI / 4 * j), "t": .8 / fast(), "boom": i == 0}))
	busy = 2.2 / fast()
func knight4() -> void: # (난이도 4) 얼음 고리
	warn({"p": p, "r": 14.0, "in": 4.0, "t": 1.3 / fast(), "boom": true})
	then(1.5, func(): cleave(5.0, TAU, .6))
	busy = 2.5 / fast()

func lord0() -> void: # 나선 탄막
	var n := 26 if raged else 18
	for i in n: then(.3 + i * .11, func():
		for j in 3: a.shot({"p": p, "v": Vector2.from_angle(TAU * j / 3 + i * .27) * 8, "r": .32, "dmg": dmg * .7, "life": 3.0, "mesh": "orb2", "src": self})
		if i % 3 == 0: a.sfx.play("cast"))
	busy = (.8 + n * .11) / fast()
func lord1() -> void: # 바닥 붕괴: 절반씩
	var d := Vector2.RIGHT if randf() < .5 else Vector2.LEFT
	for i in 2: then(i * 1.35, func():
		var s := d * (1 if i == 0 else -1)
		warn({"p": Vector2.ZERO, "line": 16.0, "w": 24.0, "dir": s, "t": 1.25 / fast(), "boom": true}))
	busy = 3.0 / fast()
func lord2() -> void: # 불기둥 부채
	for j in 2: then(j * .75, func():
		var b := look().angle()
		for i in 7: warn({"p": p, "line": 18.0, "w": 1.5, "dir": Vector2.from_angle(b + TAU * i / 7 + j * TAU / 14), "t": .85 / fast(), "boom": i == 0}))
	busy = 2.1 / fast()
func lord3() -> void: # 유성과 임프
	call_up("imp", 3)
	for i in 3: then(i * .6, func(): rain(7, 1.0, 2.2))
	busy = 2.6 / fast()
func lord4() -> void: # (난이도 4) 붕괴하는 고리
	for i in 4: warn({"p": p, "r": 4.0 * (4 - i), "in": 4.0 * (3 - i), "t": (.9 + i * .4) / fast(), "boom": true})
	then(1.6, func(): radial(20, 7))
	busy = 2.9 / fast()

# ---------- 모습 ----------
func overlay(m: Material) -> void:
	for i in meshes: if is_instance_valid(i): i.material_overlay = m
func struck() -> void:
	if frozen > 0: return
	flash = .09
	hit_mat.albedo_color = Color(1, .95, .85, .85)
	overlay(hit_mat)
	if doll and not doll.acting and not boss: doll.shot(["hit", "hit2"][randi() % 2], .4, .04)
func chill() -> void:
	frozen = 1.4
	hit_mat.albedo_color = Color(.45, .8, 1, .6)
	overlay(hit_mat)
	a.calm(self)
	if mode == "wind": rest(.3)

func pose(dt: float) -> void:
	position = Vector3(p.x, 0, p.y)
	var v := p.distance_to(was) / maxf(dt, .001)
	was = p
	pace = lerpf(pace, minf(v, 12), minf(1, dt * 8))
	var pop := maxf(0, flash) * 1.6
	rig.scale = big * Vector3(1 + pop, 1 - pop * .5, 1 + pop) # 맞으면 눌렸다 펴진다
	if doll:
		rig.rotation.y = lerp_angle(rig.rotation.y, ang(), minf(1, dt * 14))
		if mode == "dash": doll.loop("run", 2.0, .05)
		elif stun <= 0:
			var c: Array = CLIP[id]
			if pace > .5: doll.loop(c[1], clampf(pace * c[3] / big.y, .5, 2.4))
			else: doll.loop(c[0])
		doll.wind = minf(1, pace * .15) + (.5 if mode == "dash" else 0.0)
		doll.drive(dt)
		return
	if born > 0: position.y = -born * 2.6
	rig.rotation.y = ang()
	var b: Node3D = rig.get_node("body")
	var h: float = rig.get_meta("hip")
	if rig.get_node_or_null("body/leg0"): # 네발: 앞뒤가 엇갈려 뛴다
		var g := sin(walk * .8)
		var run := clampf(pace * .3, 0, 1) if mode != "dash" else 1.4
		for i in 4: b.get_node("leg%d" % i).rotation.x = (sin(walk * .8 + (0.0 if i < 2 else 2.4) + .5 * (i % 2)) * .8 * run) if mode != "wind" else (.5 if i < 2 else -.5)
		b.position.y = lerpf(b.position.y, h + absf(g) * .16 * run - (.14 if mode == "wind" else 0.0), minf(1, dt * 16))
		b.rotation.x = lerpf(b.rotation.x, .24 if mode == "wind" else -.2 if mode == "dash" else g * .14 * run, minf(1, dt * 12))
	else: # 벌레: 몸을 늘였다 줄이며 긴다
		var g := sin(walk * 1.6)
		b.scale = Vector3(1 - g * .08, 1 + g * .12, 1 - g * .14)
		if kind == "bomb" and mode == "wind": b.scale = Vector3.ONE * (1.25 + sin(t * 50) * .12)
