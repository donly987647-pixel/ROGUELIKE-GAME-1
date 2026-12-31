class_name Hero
extends Node3D
# 주인공. 이동·대시·연타·스킬. 입력은 arena.pad에서 읽는다.
var a: Arena
var st := {}
var p := Vector2.ZERO
var face := Vector2(0, -1)
var hp := 100.0
var ult := 0.0
var r := .5
var rig: Doll
var edge := Trail.new() # 칼이 지나간 자취
var tilt := 0.0
var kind := "sword"
var charges := 2
var refill := 0.0
var dash := 0.0        # 남은 대시 시간
var dash_dir := Vector2.ZERO
var dash_v := 0.0
var safe := 0.0        # 무적
var evade := 0.0       # 방금 시작한 대시의 회피 시간
var hurt_t := 0.0
var slip := Vector2.ZERO # 공격할 때 밀려 나가는 속도
var act := {}          # 진행 중인 동작 {id, t, dur, at, done, step}
var step := 0
var link := 0.0        # 연타가 이어지는 시간
var cd := [0.0, 0.0]
var want := {"dash": 0.0, "atk": 0.0, "s1": 0.0, "s2": 0.0, "ult": 0.0} # 선입력
var hits := 0
var walk := 0.0
var swing := 0.0
var trail := 0.0
var aura := 0.0
var dead := false

func setup(ar: Arena) -> void:
	a = ar
	a.add_child(edge)
	tree_exiting.connect(edge.queue_free)
	refresh()
	hp = a.v.run.hp
	ult = a.v.run.ult
	charges = max_charges()

func refresh() -> void: # 장비·축복이 바뀔 때마다
	st = a.v.stats()
	hp = minf(a.v.run.hp, st.hp)
	kind = st.kind
	if rig: rig.queue_free()
	var w := a.v.at("weapon")
	rig = Models.hero(kind, Models.shine(w), a.v.kit())
	rig.scale = Vector3.ONE * 1.38
	add_child(rig)
	edge.tone(Models.shine(w))
	act = {}
	charges = mini(charges, max_charges())

func fx(id: String) -> bool: return st.fx.has(id)
func max_charges() -> int: return 2 + mini(2, st.fx.get("dash1", 0))
func rate() -> float: return 1.0 + (st.aspd + (60.0 * (1.0 - hp / st.hp) if fx("rage") else 0.0)) / 100.0

func aim(reach: float) -> Vector2: # 마우스 방향, 아니면 가까운 적
	if a.pad.mouse and a.pad.aim.length() > .3: return a.pad.aim.normalized()
	var best: Foe = null
	var bs := 1e9
	var d: Vector2 = a.pad.move
	for f in a.foes:
		if f.gone(): continue
		var o: Vector2 = f.p - p
		var s := o.length() - f.r
		if s > reach: continue
		if d.length() > .3: s += (1.0 - o.normalized().dot(d.normalized())) * 3.0
		if s < bs:
			bs = s
			best = f
	if best: return (best.p - p).normalized()
	return d.normalized() if d.length() > .3 else face

func spot(reach: float) -> Vector2: # 스킬이 떨어질 자리
	if a.pad.mouse: return p + a.pad.aim.limit_length(reach)
	var best: Foe = null
	var bs := reach
	for f in a.foes:
		if f.gone(): continue
		if p.distance_to(f.p) < bs:
			bs = p.distance_to(f.p)
			best = f
	return best.p if best else p + face * 4.0

func tick(dt: float) -> void:
	for k in want: want[k] = maxf(0, want[k] - dt)
	safe = maxf(0, safe - dt)
	evade = maxf(0, evade - dt)
	hurt_t = maxf(0, hurt_t - dt)
	link -= dt
	for i in 2: cd[i] = maxf(0, cd[i] - dt)
	if charges < max_charges():
		refill += dt
		if refill >= .9:
			refill = 0
			charges += 1
	var mv: Vector2 = a.pad.move.limit_length(1)
	if want.dash > 0 and charges > 0 and dash <= 0: start_dash(mv)
	if act.get("id", "") == "atk" and act.done and mv.length() > .3 and not a.pad.hold and want.atk <= 0: # 때린 뒤에는 바로 움직일 수 있다
		act = {}
		rig.free_up()
	if act.get("id", "") == "atk" and act.done and ((want.s1 > 0 and cd[0] <= 0) or (want.s2 > 0 and cd[1] <= 0) or (want.ult > 0 and ult >= 100)): act = {} # 때린 뒤 바로 기술로 잇는다
	if dash > 0:
		dash -= dt
		p += dash_dir * dash_v * dt
		trail -= dt
		if trail <= 0:
			trail = .03
			a.fx.flash(Mesher.flat("disc"), p, 0, Color(1, .55, .25, .35), .25, Vector3.ONE * .6, Vector3.ONE * .2, .6)
	else:
		if act.is_empty():
			if want.ult > 0 and ult >= 100: begin("ult", .5, .12)
			elif want.s1 > 0 and cd[0] <= 0: skill(0)
			elif want.s2 > 0 and cd[1] <= 0: skill(1)
			elif want.atk > 0 or a.pad.hold: attack()
		var sp: float = 6.6 * (1.0 + st.mspd / 100.0)
		if act: sp *= act.get("mv", .25)
		p += mv * sp * dt + slip * dt
		if act.is_empty() and mv.length() > .1: face = face.slerp(mv.normalized(), minf(1, dt * 18)).normalized() if absf(face.angle_to(mv)) < 3.1 else mv.normalized()
		walk += mv.length() * dt * 13
	slip = slip.move_toward(Vector2.ZERO, dt * 60)
	if act:
		act.t += dt * act.sp
		if not act.done and act.t >= act.at:
			act.done = true
			perform()
		if act and act.t >= act.dur:
			act = {}
	if fx("aura"):
		aura -= dt
		if aura <= 0:
			aura = .4
			a.fx.ring(p, 3.2, Color(1, .45, .15, .5), .4)
			a.strike(p, 3.2, .45, {"sec": true, "mute": true})
	if a.out <= 0: p = a.fit(p, r)
	pose(mv, dt)

func start_dash(mv: Vector2) -> void:
	want.dash = 0
	charges -= 1
	if act and not act.done and act.id in ["s1", "s2"]: cd[int(act.id == "s2")] = 0 # 나가기 전에 끊은 기술은 돌려준다
	act = {}
	rig.free_up()
	rig.shot("dodge", .3, .04)
	dash_dir = mv.normalized() if mv.length() > .1 else face
	face = dash_dir
	dash = .17
	dash_v = 27.0
	safe = maxf(safe, .26)
	evade = .26
	if fx("dashbolt"):
		var q := p
		a.later(.12, func():
			a.fx.bolt(q)
			a.sfx.play("bolt")
			a.strike(q, 2.6, 1.8, {"sec": true}))
	a.fx.burst(p, Color("b9a58c"), 7, 4, .2, .16, .4)
	a.sfx.play("dash")

func begin(id: String, dur: float, at: float, sp := 1.0, mv := .25) -> void:
	act = {"id": id, "t": 0.0, "dur": dur, "at": at, "done": false, "sp": sp, "mv": mv}

func attack() -> void:
	want.atk = 0
	if link <= 0: step = 0
	var h: Array = D.WEAPON[kind].hits[step]
	face = aim(16.0 if kind == "bow" else 6.0)
	begin("atk", h[0], h[1], rate(), .45 if kind == "bow" else .25)
	act.step = step
	rig.act(["cut1", "cut2", "cut3"][step] if kind == "sword" else ["big1", "cut2", "big3"][step] if kind == "great" else "draw", h[1] / rate(), (h[0] - h[1]) / rate() + .12, .05)
	slip = face * h[5] if kind == "bow" else face * reach(h[3])
	step = (step + 1) % 3
	link = h[0] / rate() + .45
	a.sfx.play("heavy" if kind == "great" else "bow" if kind == "bow" else "swing", 1.0 + act.step * .08)

func reach(z: float) -> float: # 닿지 않는 적에게는 그만큼 파고든다
	var b := 99.0
	for f in a.foes: if not f.gone() and (f.p - p).normalized().dot(face) > .5: b = minf(b, p.distance_to(f.p) - f.r)
	return 5.0 if b > 6 else sqrt(120 * clampf(b - z * .55, .01, 1.7))

func eager() -> bool: # 터치 자동 공격: 적이 닿을 거리에 있고, 달아나는 중이 아닐 때
	var m: Vector2 = a.pad.move
	for f in a.foes:
		if f.gone(): continue
		var d: Vector2 = f.p - p
		if d.length() - f.r < (11.0 if kind == "bow" else 3.2) and (m.length() < .2 or m.normalized().dot(d.normalized()) > .35): return true
	return false

func near() -> float:
	var b := 99.0
	for f in a.foes: if not f.gone(): b = minf(b, p.distance_to(f.p) - f.r)
	return b

func skill(i: int) -> void:
	want["s%d" % (i + 1)] = 0
	cd[i] = D.WEAPON[kind]["s%d" % (i + 1)][1] * (1.0 - st.cdr / 100.0)
	face = aim(14)
	if kind == "sword": rig.shot("spin", .5, .05) if i == 0 else rig.act("cut2", .05, .4, .03)
	elif kind == "great": rig.act("big3" if i == 0 else "leap", .22 if i == 0 else .44, .4, .05)
	else: rig.act("draw", .05 if i == 0 else .12, .4, .04)
	begin("s%d" % (i + 1), .42, .22 if kind == "great" else .05, 1.0, .5 if kind != "great" else .1)

func perform() -> void:
	var w: Dictionary = D.WEAPON[kind]
	if act.id in ["s1", "s2"] and fx("skillnova"):
		a.fx.ring(p, 5, Color(.6, .9, 1, .9), .4)
		a.strike(p, 5, 1.2, {"sec": true, "ice": 3, "skill": true})
	match act.id:
		"atk":
			var h: Array = w.hits[act.step]
			var last: bool = act.step == 2
			if kind == "bow":
				for k in ([-.13, 0, .13] if last else [0.0]):
					arrow(face.rotated(k), h[2] * (.62 if last else 1.0), {"pierce": 3 if last else 1, "main": true, "push": w.push * (1.6 if last else 1.0)})
				return
			var s := 1.0 if act.step % 2 == 0 else -1.0
			var c := Color(1, .86, .6, .4) if not last else Color(1, .6, .3, .6)
			a.fx.flash(Mesher.flat("slash", h[4], .45), p, atan2(face.x, face.y), c, .2 if kind == "sword" else .28, Vector3.ONE * h[3] * .75, Vector3.ONE * h[3], .8, .12 * s)
			var n := a.strike(p, h[3], h[2], {"arc": h[4], "dir": face, "push": w.push * (1.8 if last else 1.0), "main": true})
			if n > 0:
				a.freeze(.045 + .035 * int(last) + (.03 if kind == "great" else 0.0))
				a.fx.jolt((.42 if last else .12) * (1.5 if kind == "great" else 1.0))
				a.kick(face * (.5 if last else .22) * (1.5 if kind == "great" else 1.0), .06 if last else .02)
				a.buzz(28 if last or kind == "great" else 12)
				if last: a.sfx.play("thud")
			if last:
				if fx("wave"): a.shot({"p": p + face, "v": face * 17, "r": 1.3, "m": 1.3, "pierce": 99, "life": .8, "mesh": "wave", "sec": true})
				if fx("quake"):
					for i in 4:
						var g := p + face * (3.0 + i * 2.3)
						a.later(.09 * i + .05, func():
							a.fx.disc(g, 2.2, Color(1, .5, .2, .8), .35)
							a.fx.burst(g, Color("5a4a3c"), 12, 8, .2, .28)
							a.fx.jolt(.3)
							a.strike(g, 2.2, 2.2, {"sec": true, "push": 6}))
		"s1":
			a.sfx.play("skill")
			if kind == "sword":
				act.dur = .5
				act.mv = .9
				for i in 4: a.later(i * .11, func():
					a.fx.flash(Mesher.flat("slash", TAU * .95, .5), p, i * 1.9, Color(1, .75, .4, .9), .2, Vector3.ONE * 3.2, Vector3.ONE * 4.2, .8)
					if a.strike(p, 4.2, 1.15, {"skill": true, "push": 5}) > 0: a.freeze(.02)
					a.sfx.play("swing", 1.2))
			elif kind == "great":
				var g := p + face * 2.6
				a.fx.disc(g, 5, Color(1, .55, .2, .9), .4)
				a.fx.ring(g, 6, Color(1, .8, .5, .9), .45)
				a.fx.burst(g, Color("5a4a3c"), 34, 11, .2, .32, .7)
				a.fx.jolt(.8)
				a.sfx.play("boom")
				if a.strike(g, 5, 4.6, {"skill": true, "push": 16, "stun": .8}) > 0: a.freeze(.09)
			else:
				for i in 9: arrow(face.rotated((i - 4) * .13), 1.15, {"pierce": 4, "skill": true, "push": 6})
				slip = -face * 12
		"s2":
			a.sfx.play("skill", .85)
			if kind == "sword":
				dash_dir = face
				dash = .2
				dash_v = 42
				safe = .4
				a.fx.flash(Mesher.flat("line"), p, atan2(face.x, face.y), Color(1, .8, .5, .9), .3, Vector3(2.4, 1, 8.5), Vector3(.2, 1, 8.5), .7)
				if a.strike_line(p, face, 9, 1.8, 3.6, {"skill": true, "push": 4, "stun": .5}) > 0: a.freeze(.07)
				a.fx.jolt(.4)
			elif kind == "great":
				var g := a.fit(spot(8), r)
				dash_dir = (g - p).normalized()
				dash = .26
				dash_v = p.distance_to(g) / .26
				safe = .5
				a.later(.26, func():
					a.fx.disc(p, 4, Color(1, .4, .2, .9), .4)
					a.fx.burst(p, Color("5a4a3c"), 28, 10, .2, .3)
					a.fx.jolt(.7)
					a.sfx.play("boom")
					if a.strike(p, 4, 4.2, {"skill": true, "push": 12, "stun": .6}) > 0: a.freeze(.08))
			else:
				var g := spot(13)
				a.fx.ring(g, 3.4, Color(1, .85, .5, .8), 1.6)
				for i in 10: a.later(.15 + i * .14, func():
					var o := g + Vector2.from_angle(randf() * TAU) * randf() * 2.4
					a.fx.flash(Models.thing("arrow"), o, 0, Color(1, .9, .6, 1), .15, Vector3(1, 1, 1), Vector3(1, 1, 1), .5)
					a.fx.disc(o, 1.4, Color(1, .8, .4, .6))
					a.strike(g, 3.4, .75, {"skill": true, "slow": .6, "mute": i % 2 == 0}))
		"ult":
			ult = 0
			rig.shot("spin", .36, .05)
			for i in [1, 2]: a.later(i * .36, func(): rig.shot("spin", .36, .0))
			want.ult = 0
			safe = 1.4
			a.slow_foes = 1.6
			a.sfx.play("ult")
			a.fx.jolt(.6)
			for i in 9: a.later(i * .12, func():
				a.fx.ring(p, 9.5, Color(1, .5 + .04 * i, .2, .9), .35)
				for k in 3: a.fx.flash(Mesher.flat("slash", 1.6, .8), p + Vector2.from_angle(randf() * TAU) * randf_range(1, 6), randf() * TAU, Color(1, .8, .5, 1), .22, Vector3.ONE * 2.5, Vector3.ONE * 4, randf_range(.4, 1.6), randf_range(-.6, .6))
				a.fx.jolt(.35 if i < 8 else 1.0)
				a.sfx.play("swing" if i < 8 else "boom", .8 + i * .08)
				a.strike(p, 9.5, 1.5 if i < 8 else 5.0, {"skill": true, "push": 0 if i < 8 else 18, "ult": true}))

func arrow(d: Vector2, m: float, o: Dictionary) -> void:
	var s := {"p": p + d * .8, "v": d * 27, "r": .35, "m": m, "life": .75, "mesh": "arrow", "homing": 7.0 if fx("homing") else 0.0}
	s.merge(o, true)
	a.shot(s)

func harm(dmg: float, from: Vector2) -> void: # 적에게 맞음
	if dead: return
	if safe > 0:
		if evade > 0 and fx("timeslow") and a.slow_foes <= 0:
			a.slow_foes = 1.5
			a.fx.text(p, "시간 정지", Color("9fd8ff"), 40, 2.6)
		return
	var ar: float = st.armor
	dmg *= 1.0 - ar / (ar + 130.0 * D.grow(D.ilv(a.v.run.tier, a.v.run.act)))
	dmg *= 1.0 - minf(.6, st.guard / 100.0)
	if kind == "great" and act: dmg *= .7 # 대검은 휘두르는 동안 버틴다
	dmg = maxf(1, dmg * randf_range(.92, 1.08))
	hp -= dmg
	safe = .45
	hurt_t = .35
	slip = (p - from).normalized() * 9
	a.fx.text(p, str(roundi(dmg)), Color("ff5a4a"), 50)
	a.fx.burst(p, Color("c02a2a"), 12, 6)
	a.fx.jolt(.6)
	a.freeze(.05)
	a.sfx.play("hurt")
	a.buzz(60)
	a.kick((p - from).normalized() * .7, -.03)
	rig.lean = Vector2(-.5, 0) if (from - p).dot(face) > 0 else Vector2(.5, 0)
	if a.pad.joy and a.fx.can_shake: Input.start_joy_vibration(0, .3, .7, .18)
	if fx("thorns"):
		a.fx.ring(p, 4, Color(.8, .9, 1, .9))
		a.strike(p, 4, 2.0, {"sec": true, "push": 14})
	if hp <= 0:
		if fx("revive") and not a.v.run.revived:
			a.v.run.revived = true
			hp = st.hp * .4
			safe = 2.0
			a.fx.ring(p, 7, Color(1, .85, .4, 1), .7)
			a.fx.burst(p, Color("ffd257"), 50, 10)
			a.fx.text(p, "부활!", Color("ffd257"), 60, 2.6)
			a.strike(p, 6, 3, {"sec": true, "push": 18})
			a.sfx.play("legend")
		else:
			hp = 0
			dead = true
			rig.shot("die2", 1.6, .1)
			a.fall()

func charge(n: float) -> void:
	if ult < 100 and ult + n >= 100: # 다 찬 순간을 알린다
		a.fx.ring(p, 3.5, Color(1, .6, .2, 1), .5)
		a.sfx.play("boon", 1.3)
	ult = minf(100, ult + n)

func heal(n: float) -> void:
	if dead or n <= 0: return
	hp = minf(st.hp, hp + n * a.heal_mul)

func pose(mv: Vector2, dt: float) -> void:
	position = Vector3(p.x, 0, p.y)
	var was := rig.rotation.y
	rig.rotation.y = lerp_angle(was, atan2(face.x, face.y), minf(1, dt * (40 if act else 20)))
	var sp: float = mv.length() * (1.0 + st.mspd / 100.0)
	if dash <= 0 and not dead:
		if sp > .1: rig.loop("run" if kind != "great" else "run2", (1.25 if kind != "great" else 1.6) * maxf(.6, sp), .1)
		else: rig.loop("idle" if kind != "great" else "idle2", 1.0, .18)
	tilt = lerpf(tilt, clampf(wrapf(rig.rotation.y - was, -PI, PI) / maxf(dt, .001) * .03, -.22, .22) if not act else 0.0, minf(1, dt * 10)) # 돌 때 안쪽으로 기운다
	rig.rotation.z = tilt
	rig.wind = 1.0 if dash > 0 else .75 if act else sp * .6
	var cut: bool = act and kind != "bow" and (act.id != "atk" or (act.t > act.at * .35 and act.t < act.at + .12))
	var n := 5 if cut else 1 # 휘두르는 동안은 잘게 나눠 매끈한 자취를 남긴다
	for i in n:
		rig.drive(dt / n)
		if cut: edge.add(rig.hand(.35), rig.hand(2.15 if kind == "great" else 1.45))
	edge.tick(dt)
	rig.visible = safe <= 0 or hurt_t <= .2 or int(hurt_t * 24) % 2 == 0
