class_name Hero
extends Node
# 주인공. 이동·대시·연타·스킬. 입력은 arena.pad에서 읽는다.
var a: Arena
var st := {}
var p := Vector2.ZERO
var face := Vector2(0, -1)
var hp := 100.0
var ult := 0.0
var r := .5
var look := {}         # 겉모습: 모자, 옷, 장갑, 장화, 목도리의 빛깔과 무기 그림
var left := false      # 왼쪽을 본다
var clock := 0.0
var ghosts := []       # 대시 잔상 [자리, 남은 시간]
var barrier := 0.0     # 마카롱 방패가 다시 차기까지
var spin := 0.0        # 꼬마 도넛
var spin_t := 0.0
var blows := 0         # 공격 횟수
var boost := 0.0      # 대시 뒤에 세진 시간
var jam := 0.0        # 딸기잼을 바른 시간
var mad := 0.0        # 맞고 화난 시간
var stack := 0        # 이 방에서 처치한 수
var hurry := 0.0      # 처치하고 신난 시간
var buzz := 0.0       # 커피로 빨라진 시간
var star := 0.0       # 궁극기 뒤에 세진 시간
var sneak := 0.0      # 반드시 치명타가 나는 시간
var around := 0       # 가까운 적의 수
var taps := 0         # 기본 공격을 맞힌 횟수
var casts := 0        # 기술을 쓴 횟수
var capped := false   # 이 방에서 첫 피해를 이미 막았다
var aided := false    # 이 방에서 응급 처치를 받았다
var cut := []         # 이번 대시로 벤 적
var beat := {}        # 저절로 움직이는 유물의 남은 시간
var cloud := Vector2.INF # 먹구름의 자리
var ball := {}        # 벽에 튕기는 왕사탕
var crush := 0.0      # 다음 호두까기 한 방까지
var plates := 0       # 쿠키 방패 겹
var gritted := false  # 이 방에서 이미 버텼다
var rest_t := 0.0
var pet_t := 0.0
var own := ["spin", "rush"] # 고른 기술 둘
var parry := 0.0       # 설탕 방패를 든 시간
var crew := []         # 세워 둔 포수
var clones := []       # 분신 [자리, 남은 시간, 다음 공격, 보는 쪽]
var rain := 0.0
var grazed := false    # 이번 대시에서 이미 아슬아슬하게 피했다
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
var hit_from := Vector2.ZERO # 맞은 방향
var hit_t := 0.0
var hit_m := 0.0
var land := 0.0        # 대시가 끝나고 눌리는 시간
var foot := 0.0

func setup(ar: Arena) -> void:
	a = ar
	refresh()
	if a.home:
		hp = st.hp
		return
	hp = a.v.run.hp
	ult = a.v.run.ult
	charges = max_charges()

func rearm() -> void: # 싸우다 갈아입어도 휘두르던 것은 끊기지 않는다
	var o := act
	var k := kind
	refresh()
	if k == kind: act = o
func refresh() -> void: # 장비·축복이 바뀔 때마다
	st = a.v.stats()
	hp = minf(a.v.run.hp, st.hp) if not a.home else st.hp
	kind = st.kind
	own = a.v.moves(kind)
	look = dress(a.v)
	act = {}
	charges = mini(charges, max_charges())

static func dress(v: Vault) -> Dictionary: # 지금 찬 장비가 그대로 겉모습이 된다
	var o := {}
	for s in D.SLOTS: if v.at(s): o[s] = D.page(v.at(s))
	return outfit(o)
static func outfit(o: Dictionary) -> Dictionary: # {부위: 그림 이름} → 그릴 모양과 빛깔
	var b: Array = Atlas.WEAR.get(o.get("armor", ""), ["tunic", "4a9cf0", "ffd860", "", "button"])
	var two := func(s: String, c: String) -> Array: # 바탕과 단
		var l: Array = Atlas.WEAR.get(o.get(s, ""), [c])
		return [Color(l[0]), Color(l[1]) if l.size() > 1 else Color(l[0]).darkened(.25)]
	var boot: Array = two.call("boot", "9a5c38")
	var hand: Array = two.call("glove", "ffe3c8")
	var belt: Array = two.call("belt", "") if o.get("belt", "") else []
	var cape := [] # 망토를 걸치지 않았으면 옷에 달린 것
	if o.get("cape", ""):
		var l: Array = Atlas.WEAR[o.cape]
		cape = [l[0], Color(l[1]), Color(l[2])]
	elif b[3]: cape = ["flow", Color(b[3]), Color(b[3]).darkened(.2)]
	var arm: String = o.get("weapon", "sword0")
	return {"hat": o.get("helm", ""), "cut": b[0], "main": Color(b[1]), "trim": Color(b[2]), "badge": b[4], "cape": cape, "belt": belt,
		"boot": boot, "hand": hand, "scarf": two.call("neck", "f04a5c")[0], "arm": "w_" + arm, "kind": kind_of(arm)}
static func kind_of(page: String) -> String: # 그림 이름으로 무기 종류를 안다
	if D.UNIQ.has(page): return D.UNIQ[page].get("k", "sword")
	for k in D.KINDS: if page.begins_with(k): return k
	return "sword"
func fx(id: String) -> bool: return st.fx.has(id)
func max_charges() -> int: return 2 + mini(2, st.fx.get("dash1", 0))
func rate() -> float: return 1.0 + (st.aspd + (60.0 * (1.0 - hp / st.hp) if fx("rage") else 0.0) + (40.0 if buzz > 0 else 0.0) + (20.0 if hurry > 0 else 0.0)) / 100.0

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

func stroll(dt: float) -> void: # 마을에서는 걷고 구르기만 한다
	charges = max_charges()
	want.dash = maxf(0, want.dash - dt)
	evade = 0
	var mv: Vector2 = a.pad.move.limit_length(1)
	if want.dash > 0 and dash <= 0:
		want.dash = 0
		dash_dir = mv.normalized() if mv.length() > .1 else face
		face = dash_dir
		dash = .17
		dash_v = 22.0
		a.fx.puff(p, Color(1, 1, 1, .8), 4, .4)
		a.sfx.play("dash")
	if dash > 0:
		dash -= dt
		p += dash_dir * dash_v * dt
		trail -= dt
		if trail <= 0:
			trail = .03
			ghosts.append([p, .28])
	else:
		p += mv * 10.5 * dt
		if mv.length() > .1: face = mv.normalized()
		walk += mv.length() * dt * 16
	p = a.fit(p, r)
	pose(mv, dt)

func tick(dt: float) -> void:
	for k in want: want[k] = maxf(0, want[k] - dt)
	safe = maxf(0, safe - dt)
	evade = maxf(0, evade - dt)
	boost = maxf(0, boost - dt)
	mad = maxf(0, mad - dt)
	jam = maxf(0, jam - dt)
	sip = minf(st.hp * D.SIP[1], sip + st.hp * D.SIP[0] * dt)
	parry = maxf(0, parry - dt)
	hurt_t = maxf(0, hurt_t - dt)
	hit_t = maxf(0, hit_t - dt)
	link -= dt
	for i in 2: cd[i] = maxf(0, cd[i] - dt)
	if charges < max_charges():
		refill += dt * (1.0 + st.dashr / 100.0) * (.7 if a.v.run.tier >= 12 else 1.0)
		if refill >= .9:
			refill = 0
			charges += 1
	if hop: # 젤리 발판에서 튀어 오른 동안
		hop.t += dt / .5
		p = hop.a.lerp(hop.b, minf(1, hop.t))
		safe = maxf(safe, .12)
		if hop.t >= 1:
			hop = {}
			safe = maxf(safe, .35)
			land = .2
			a.fx.disc(p, 3.0, Color("a8ffd4"), .3)
			a.fx.puff(p, Color.WHITE, 8, 1.4)
			a.fx.jolt(.45)
			a.sfx.play("slam", 1.2)
			a.strike(p, 3.0, 2.4, {"sec": true, "push": 9, "stun": 1.0})
		return pose(Vector2.ZERO, dt)
	var mv: Vector2 = a.pad.move.limit_length(1)
	if want.dash > 0 and charges > 0 and dash <= 0: start_dash(mv)
	if act.get("id", "") == "atk" and act.done and mv.length() > .3 and not a.pad.hold and want.atk <= 0: # 때린 뒤에는 바로 움직일 수 있다
		act = {}
	if act.get("id", "") == "atk" and act.done and ((want.s1 > 0 and cd[0] <= 0) or (want.s2 > 0 and cd[1] <= 0) or (want.ult > 0 and ult >= 100)): act = {} # 때린 뒤 바로 기술로 잇는다
	if dash > 0:
		dash -= dt
		p += dash_dir * dash_v * dt
		Quirk.rush(self)
		if fx("erase"): # 바람 장화가 탄을 쓸어 낸다
			for s in a.shots.duplicate(): if s.has("dmg") and not s.has("roll") and s.p.distance_to(p) < 1.9:
				a.shots.erase(s)
				a.fx.star(s.p, Color("c8f4ff"), .8, .5)
		trail -= dt
		if trail <= 0:
			trail = .03
			ghosts.append([p, .28])
	else:
		if act.is_empty():
			if want.ult > 0 and ult >= 100: begin("ult", .5, .12)
			elif want.s1 > 0 and cd[0] <= 0: skill(0)
			elif want.s2 > 0 and cd[1] <= 0: skill(1)
			elif want.atk > 0 or a.pad.hold: attack()
		var sp: float = 6.6 * (1.0 + st.mspd / 100.0) * (1.2 if hurry > 0 else 1.0)
		if act: sp *= act.get("mv", .25)
		elif a.goo.any(func(o): return p.distance_to(o[0]) < o[1]): sp *= .55 # 끈적한 자국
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
			a.fx.ring(p, 3.2, Color(1, .9, .5, .6), .4)
			for i in 6: a.fx.burst(p + Vector2.from_angle(randf() * TAU) * 2.4, Color("ff8a3a"), 1, 3, .3, 2, .4, -.4)
			a.strike(p, 3.2, .45, {"sec": true, "mute": true})
	relics(dt)
	if a.out <= 0: p = a.fit(p, r)
	pose(mv, dt)

var hop := {}          # 튀어 오르는 중 {a 떠난 자리, b 내릴 자리, t}
func leap(d: Vector2) -> void:
	act = {}
	dash = 0
	face = d
	var to := p + d * 8.0
	for k in 12: # 벽에 막히면 가까이 내린다. 연못은 넘는다
		to = p + d * (8.0 - k * .5)
		if a.plan.deep(to) > .6 and not a.blocked(to, r): break
	hop = {"a": p, "b": a.fit(to, r), "t": 0.0}
func up() -> float: return sin(minf(1, hop.t) * PI) * 40 if hop else 0.0
func start_dash(mv: Vector2) -> void:
	want.dash = 0
	charges -= 1
	if act and not act.done and act.id in ["s1", "s2"]: cd[int(act.id == "s2")] = 0 # 나가기 전에 끊은 기술은 돌려준다
	act = {}
	grazed = false
	dash_dir = mv.normalized() if mv.length() > .1 else face
	face = dash_dir
	dash = .17
	dash_v = 27.0
	safe = maxf(safe, .26)
	evade = .26
	Quirk.dash(self)
	if fx("dashatk"): boost = 1.5
	if fx("mines"):
		var g := p
		a.fx.ring(g, 1.0, Color("c080ff"), .8)
		a.later(.8, func():
			a.fx.disc(g, 3.0, Color("c8a8ff"), .3)
			a.fx.candy(g, 25, 11)
			a.fx.jolt(.3)
			a.sfx.play("boom", 1.3)
			a.strike(g, 3.0, 2.4, {"sec": true, "push": 9}))
	if fx("dashbolt"):
		var q := p
		a.later(.12, func():
			a.fx.bolt(q)
			a.sfx.play("bolt")
			a.strike(q, 2.6, 1.8, {"sec": true}))
	if fx("clone"):
		clones.append([p, 5.0, .15, face])
		if clones.size() > 3: clones.pop_front()
		a.fx.puff(p, Color("ffd0a0"))
	a.fx.puff(p, Color(1, 1, 1, .8), 4, .4)
	a.sfx.play("dash")

func begin(id: String, dur: float, at: float, sp := 1.0, mv := .25) -> void:
	act = {"id": id, "t": 0.0, "dur": dur, "at": at, "done": false, "sp": sp, "mv": mv}

func attack() -> void:
	want.atk = 0
	if link <= 0: step = 0
	var h: Array = D.WEAPON[kind].hits[step]
	face = aim(h[3] if far() else 6.0)
	begin("atk", h[0], h[1], rate(), {"bow": .55, "wand": .6, "dual": .66}.get(kind, .42))
	act.step = step
	slip = face * h[5] if far() else face * reach(h[3])
	step = (step + 1) % 3
	link = h[0] / rate() + .45
	blows += 1
	a.sfx.play({"great": "heavy", "bow": "bow", "wand": "cast"}.get(kind, "swing"), (1.3 if kind == "dual" else 1.0) + act.step * .08)

func far() -> bool: return kind in D.FAR
func reach(z: float) -> float: # 닿지 않는 적에게는 그만큼 파고든다
	var b := 99.0
	for f in a.foes: if not f.gone() and (f.p - p).normalized().dot(face) > .5: b = minf(b, p.distance_to(f.p) - f.r)
	return 5.0 if b > 6 else sqrt(120 * clampf(b - z * .55, .01, 1.7))

func eager() -> bool: # 터치 자동 공격: 적이 닿을 거리에 있고, 달아나는 중이 아닐 때
	var m: Vector2 = a.pad.move
	for f in a.foes:
		if f.gone(): continue
		var d: Vector2 = f.p - p
		if d.length() - f.r < (11.0 if far() else 2.8 if kind == "dual" else 3.2) and (m.length() < .2 or m.normalized().dot(d.normalized()) > .35): return true
	return false

func near() -> float:
	var b := 99.0
	for f in a.foes: if not f.gone(): b = minf(b, p.distance_to(f.p) - f.r)
	return b

func full(i: int) -> float: return D.SKILL[own[i]].cd * (1.0 - st.cdr / 100.0) * (.5 if fx("infinity") else 1.0)
func skill(i: int) -> void:
	want["s%d" % (i + 1)] = 0
	cd[i] = full(i)
	if fx("skillreset") and randf() < .3:
		cd[i] = 0
		a.fx.text(p, "한 번 더!", Color("ffa0ff"), 40, 2.6)
	face = aim(14)
	begin("s%d" % (i + 1), .42, D.SKILL[own[i]].get("at", .05), 1.0, D.SKILL[own[i]].get("mv", .5))

func perform() -> void:
	var w: Dictionary = D.WEAPON[kind]
	if act.id in ["s1", "s2"]: Quirk.skill(self, int(act.id == "s2"))
	if act.id in ["s1", "s2"] and fx("skillnova"):
		a.fx.ring(p, 5, Color(.6, .9, 1, .9), .4)
		a.strike(p, 5, 1.2, {"sec": true, "ice": 3, "skill": true})
	match act.id:
		"atk":
			var h: Array = w.hits[act.step]
			var last: bool = act.step == 2
			if fx("candy") and blows % 3 == 0:
				for i in 4: a.shot({"p": p, "v": Vector2.from_angle(face.angle() + (i - 1.5) * .6) * 13, "r": .4, "m": .9, "life": 2.0, "mesh": "candy", "homing": 10.0, "sec": true, "push": 1.0})
			if last: finish()
			if kind == "bow":
				for k in ([-.13, 0, .13] if last else [0.0]):
					arrow(face.rotated(k), h[2] * (.62 if last else 1.0), {"pierce": 3 if last else 1, "main": true, "push": w.push * (1.6 if last else 1.0)})
				return
			if kind == "wand": # 적을 쫓아가 터지는 마법 구슬
				a.fx.star(p + face * 1.1, Color("ffb0e8"), .8, .6)
				a.shot({"p": p + face * .9, "v": face * (15.0 if last else 18.0), "r": .55 if last else .4, "m": h[2], "life": .85, "mesh": "magic2" if last else "magic", "homing": 6.0 + 5.0 * int(fx("homing")), "main": true, "push": w.push * (2.4 if last else 1.0), "boom": [2.7, 1.1, false] if last else [1.6, .35, false]})
				return
			var s := 1.0 if act.step % 2 == 0 else -1.0
			var c := Color(1, 1, 1, .95) if not last else Color("ffe070")
			if kind == "sword": parry_shots(h[3], h[4])
			a.fx.slash(p, face.angle(), h[3] * 1.05, c, .24 if kind == "great" else .17 if kind == "sword" else .13, s < 0)
			var n := a.strike(p, h[3], h[2], {"arc": h[4], "dir": face, "push": w.push * (1.8 if last else 1.0), "main": true})
			if kind == "dual": # 다른 손이 곧바로 따라 벤다
				if jam > 0 and n > 0: feed(st.hp * .004)
				var d := face
				a.later(.06, func():
					a.fx.slash(p, d.angle(), h[3] * 1.05, Color("ff8ab0") if jam > 0 else c, .13, s > 0)
					a.strike(p, h[3], h[2], {"arc": h[4], "dir": d, "push": 1.0, "sec": true, "jam": true, "mute": true}))
			if n > 0:
				a.freeze(.02 + .035 * int(last) if kind == "dual" else .045 + .035 * int(last) + (.03 if kind == "great" else 0.0))
				a.fx.jolt((.42 if last else .12) * (1.5 if kind == "great" else 1.0))
				a.kick(face * (.5 if last else .22) * (1.5 if kind == "great" else 1.0), .06 if last else .02)
				a.sfx.play("punch", 1.0 + act.step * .08)
				a.buzz(28 if last or kind == "great" else 12)
				if last: a.sfx.play("thud")
		"s1", "s2": Moves.cast(self, own[int(act.id == "s2")])
		"ult": Moves.ult(self)

func parry_shots(l: float, w: float) -> void: # 검은 날아오는 탄을 베어 없앤다
	for s in a.shots.duplicate():
		var d: Vector2 = s.p - p
		if not s.has("dmg") or s.has("roll") or d.length() > l + .5 or absf(face.angle_to(d)) > w / 2 + .2: continue
		a.shots.erase(s)
		a.fx.star(s.p, Color("fff0a0"), .9, .6)
		a.sfx.play("graze", 1.3)
func arrow(d: Vector2, m: float, o: Dictionary) -> void:
	var s := {"p": p + d * .8, "v": d * 27, "r": .35, "m": m, "life": .75, "mesh": {"wand": "magic", "dual": "dagger"}.get(kind, "arrow"), "homing": 7.0 if fx("homing") else 0.0}
	s.merge(o, true)
	a.shot(s)

var last := ["", "", 0]  # 마지막에 맞은 것: 누가, 어떻게, 얼마나
func harm(dmg: float, from: Vector2, by := "", how := "") -> void: # 적에게 맞음
	if dead: return
	if parry > 0: # 막았다! 두 배로 돌려준다
		parry = 0
		safe = .7
		a.fx.text(p, "받아쳤다!", Color("9fe8ff"), 60, 2.4)
		a.slowmo = maxf(a.slowmo, .15)
		return Moves.burst(self, 5.2)
	if safe > 0:
		if evade > 0: graze()
		return
	if plates > 0:
		plates -= 1
		safe = .5
		a.fx.ring(p, 2.4, Color("ffe0a0"), .4)
		a.fx.text(p, "막았다!", Color("ffe0a0"), 40, 2.2)
		a.sfx.play("crack", 1.2)
		return
	if fx("barrier") and barrier <= 0:
		barrier = 9.0
		safe = .5
		a.fx.ring(p, 2.4, Color("ffb0d8"), .4)
		a.fx.candy(p, 15, 7)
		a.fx.text(p, "막았다!", Color("ffb0d8"), 40, 2.2)
		a.sfx.play("crack", 1.4)
		return
	dmg = Quirk.soften(self, dmg)
	if dmg <= 0: return
	var ar: float = st.armor
	dmg *= 1.0 - ar / (ar + 130.0 * D.grow(D.lv(a.v.run)))
	dmg *= 1.0 - st.guard / 100.0
	if kind in ["great", "sword"] and act: dmg *= .7 # 검과 대검은 휘두르는 동안 버틴다
	dmg = maxf(1, dmg * randf_range(.92, 1.08))
	hp -= dmg
	last = [by, how, roundi(dmg)]
	safe = .6
	hurt_t = .35
	hit_from = (from - p).normalized()
	hit_t = .5
	hit_m = clampf(dmg / st.hp * 3, .35, 1)
	if fx("fury"): mad = 4.0
	Quirk.hurt(self)
	slip = (p - from).normalized() * 9
	a.fx.text(p, str(roundi(dmg)), Color("ff5a4a"), 50)
	a.fx.burst(p, Color("ffffff"), 12, 7)
	a.fx.hit(p, (p - from).angle(), Color("ff5070"), 1.3)
	a.fx.jolt(.45 + .35 * hit_m)
	a.freeze(.08)
	a.sfx.play("hurt")
	a.buzz(60)
	a.kick((p - from).normalized() * .7, -.03)
	if a.pad.joy and a.fx.can_shake: Input.start_joy_vibration(0, .3, .7, .18)
	if fx("thorns"):
		a.fx.ring(p, 4, Color(.8, .9, 1, .9))
		a.strike(p, 4, 2.0, {"sec": true, "push": 14})
	if hp <= 0 and fx("grit") and not gritted:
		gritted = true
		hp = 1
		safe = 1.6
		a.fx.ring(p, 5, Color("ffd257"), .5)
		a.fx.text(p, "버텼다!", Color("ffd257"), 60, 2.6)
		a.sfx.play("legend", 1.3)
		return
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
			a.fall()

func charge(n: float) -> void:
	if fx("infinity"): n *= 2
	if ult < 100 and ult + n >= 100: # 다 찬 순간을 알린다
		a.fx.ring(p, 3.5, Color(1, .6, .2, 1), .5)
		a.sfx.play("relic", 1.3)
	ult = minf(100, ult + n)

var sip := INF         # 처치 회복으로 지금 되찾을 수 있는 양
func feed(n: float) -> void: # 처치하거나 베어서 되찾는 생명력. 떼를 쓸어도 한꺼번에 차오르지 않는다
	if sip == INF: sip = st.hp * D.SIP[1]
	n = minf(n, sip)
	sip -= n
	heal(n)
func heal(n: float) -> void:
	if dead or n <= 0: return
	hp = minf(st.hp, hp + n * a.heal_mul)

func finish() -> void: # 연타의 마지막 타격에 딸린 힘
	if fx("wave"): a.shot({"p": p + face, "v": face * 17, "r": 1.3, "m": 1.3, "pierce": 99, "life": .8, "mesh": "wave", "sec": true})
	if fx("hole"): a.holes.append([a.fit(p + face * 3.6, .5), 1.5, 0.0])
	if fx("quake"):
		var d := face
		var o := p
		for i in 4:
			var g := o + d * (3.0 + i * 2.3)
			a.later(.09 * i + .05, func():
				a.fx.disc(g, 2.2, Color("fff0a0"), .3)
				a.fx.candy(g, 15, 9)
				a.fx.jolt(.3)
				a.strike(g, 2.2, 2.2, {"sec": true, "push": 6}))

func graze() -> void: # 아슬아슬하게 피하면 스킬이 빨리 돌아온다
	if fx("timeslow") and a.slow_foes <= 0:
		a.slow_foes = 1.5
		a.fx.text(p, "시간 정지", Color("9fe8ff"), 40, 2.8)
	if grazed: return
	grazed = true
	a.grazes += 1
	for i in 2: cd[i] = maxf(0, cd[i] - D.GRAZE)
	a.v.count("grazes")
	if fx("grazeheal"): heal(st.hp * .05)
	refill += .4
	charge(3)
	a.fx.text(p, "아슬아슬!", Color("8cf0ff"), 40, 2.2)
	a.fx.ring(p, 1.8, Color("8cf0ff"), .3)
	a.sfx.play("graze")
	a.slowmo = maxf(a.slowmo, .08)

func relics(dt: float) -> void:
	barrier = maxf(0, barrier - dt)
	crush = maxf(0, crush - dt)
	Quirk.tick(self, dt)
	if fx("stand"):
		rest_t = 0.0 if a.pad.move.length() > .1 or dash > 0 or act else rest_t + dt
		if rest_t >= 1:
			rest_t = 0
			heal(st.hp * .03)
			a.fx.ring(p, 1.4, Color("8cf0a0"), .5)
	if fx("slowfield"): for f in a.foes: if p.distance_to(f.p) < 5.5: f.slow = maxf(f.slow, .2)
	if fx("pet"):
		pet_t -= dt
		var t := a.closest(p, 11) if pet_t <= 0 else null
		if t:
			pet_t = .9
			var o := p + Vector2(-1.1 if not left else 1.1, -.6)
			a.shot({"p": o, "v": (t.p - o).normalized() * 16, "r": .4, "m": 2.0, "life": 1.6, "mesh": "candy", "homing": 9.0, "sec": true, "push": 1.0})
	if crew: Moves.aid(self, dt)
	if fx("orbit"):
		spin += dt * 3.6
		spin_t -= dt
		if spin_t <= 0:
			spin_t = .22
			for i in 3: a.strike(p + donut(i), .95, .4, {"sec": true, "mute": true, "push": 3})
	for c in clones.duplicate():
		c[1] -= dt
		c[2] -= dt
		if c[1] <= 0:
			clones.erase(c)
			a.fx.puff(c[0], Color("ffd0a0"))
		elif c[2] <= 0:
			c[2] = .45
			var best := a.closest(c[0], 12.0 if far() else 5.0)
			if not best: continue
			var d := (best.p - c[0] as Vector2).normalized()
			c[3] = d
			if far(): a.shot({"p": c[0], "v": d * 27, "r": .35, "m": 1.0, "life": .75, "mesh": "arrow" if kind == "bow" else "magic", "sec": true})
			else:
				if c[0].distance_to(best.p) > 2.2: c[0] = best.p - d * 1.8
				a.fx.slash(c[0], d.angle(), 3.0, Color("ffd0a0"), .18, randf() < .5)
				a.strike(c[0], 3.0, 1.2, {"arc": 2.4, "dir": d, "sec": true, "push": 4})
	if (fx("meteor") or fx("starfall")) and a.live:
		rain -= dt
		if rain <= 0 and a.foes:
			rain = .5 if fx("starfall") else 1.0
			var f: Foe = a.foes.pick_random()
			if not f.gone(): a.falls.append([f.p, .45])
func donut(i: int) -> Vector2: return Vector2.from_angle(spin + TAU * i / 3) * 2.7

func pose(mv: Vector2, dt: float) -> void:
	clock += dt
	if absf(face.x) > .15: left = face.x < 0
	for g in ghosts: g[1] -= dt
	land = maxf(0, land - dt)
	if dash > 0: land = .12
	if moving and dash <= 0: # 달릴 때 발밑에 먼지
		foot += dt
		if foot > .22:
			foot = 0
			a.fx.add({"k": "puff", "p": p - mv * .3, "v": -mv * .8, "c": Color(1, 1, 1, .5), "t": .28})
	ghosts = ghosts.filter(func(g): return g[1] > 0)
	moving = mv.length() > .1 and act.is_empty()
var moving := false

func frame() -> int:
	if dead or hurt_t > .15: return 8
	if dash > 0 or hop: return 3
	if act: return 7 if act.done else 6
	if moving: return 2 + int(walk * .75) % 4
	return 9 if fmod(clock, 2.9) < .13 else int(clock * 2.4) % 2 # 이따금 눈을 깜빡인다

static func doll(c: CanvasItem, q: Vector2, i: int, flip: bool, o: Dictionary, z := 1.0, col := Color.WHITE, sq := Vector2.ONE, rim := true) -> void: # 테두리, 망토, 몸, 장비, 머리, 모자를 겹친다
	var s := Vector2(-z if flip else z, z) * sq
	var top := q + Vector2(0, HEAD[i]) * z * sq
	var face_ := "cap" if o.hat else "head"
	if rim:
		var pale := Color(col, col.a * .6)
		Art.put(c, "hero_back%s_%d" % [face_, i], q, s, 0, pale)
		if o.hat: Art.put(c, "hat_" + o.hat, top, s, 0, pale)
	var lay := func(n: String, k: Color): Art.put(c, "hero_%s_%d" % [n, i], q, s, 0, col * k)
	if o.cape and o.cape[0] != "short":
		lay.call("cape_%s_a" % o.cape[0], o.cape[1])
		lay.call("cape_%s_b" % o.cape[0], o.cape[2])
	lay.call("legs", o.boot[0])
	lay.call("legs_b", o.boot[1])
	var under: bool = o.cut in UNDER
	lay.call("%s_%s" % [o.cut, "b" if under else "a"], o.trim if under else o.main)
	lay.call("%s_%s" % [o.cut, "a" if under else "b"], o.main if under else o.trim)
	lay.call("emb_" + o.badge, o.trim if not under else o.main)
	if o.belt:
		lay.call("belt", o.belt[0])
		lay.call("buckle", o.belt[1])
	lay.call("hand", o.hand[0])
	lay.call("hand_b", o.hand[1])
	if o.cape and o.cape[0] != "wing": lay.call("mantle", o.cape[1] if o.cape[0] != "short" else o.cape[2])
	if o.cape and o.cape[0] == "short": lay.call("capelet", o.cape[1])
	lay.call("scarf", o.scarf)
	Art.put(c, "hero_%s_%d" % [face_, i], q, s, 0, col)
	if o.hat: Art.put(c, "i_" + o.hat, top, s, 0, col)
# 쉬는 자세로 무기를 든 모습: 마을, 내 정보, 이야기. 대검은 어깨에 메고, 활은 옆에 들고, 쌍단검은 두 손에
const GRIP := {"sword": [-.75, 7.5, -7.0, 1.1], "great": [-2.25, 5.5, -8.0, 1.35], "bow": [.15, 7.5, -7.5, 1.15], "wand": [-1.35, 7.5, -7.0, 1.15], "dual": [-.55, 8.0, -6.5, 1.0]}
static func armed(c: CanvasItem, q: Vector2, i: int, flip: bool, o: Dictionary, z := 1.0, col := Color.WHITE, sq := Vector2.ONE) -> void:
	var g: Array = GRIP[o.kind]
	var w := -1.0 if flip else 1.0
	var sway := .04 if i == 1 else 0.0
	var hand := q + Vector2(g[1] * w, g[2] + (1 if i == 1 else 0)) * z * sq
	var turn: float = g[0] + sway
	if flip: turn = PI - turn
	var put := func(at: Vector2, a: float, back: bool): Art.put(c, o.arm, at, Vector2(1, -1 if flip != back else 1) * z * g[3], a, col)
	if o.kind == "great": put.call(hand, turn, false) # 어깨 너머로 넘긴 날은 몸 뒤에
	if o.kind == "dual": put.call(q + Vector2(-8 * w, g[2]) * z * sq, PI - turn, true)
	doll(c, q, i, flip, o, z, col, sq)
	if o.kind != "great": put.call(hand, turn, false)
const UNDER := ["vest", "suit"] # 셔츠를 먼저 그리고 그 위에 걸치는 옷
const HEAD := [-30, -29, -28, -32, -28, -32, -26, -34, -28, -30] # 자세마다 모자가 얹히는 높이

func hold() -> Array: # 무기의 [각도, 뒤집기, 손 자리]
	var side := -1.0 if left else 1.0
	var at := Vector2(6 * side, -8)
	if kind == "bow": return [face.angle() if act or a.live else (0.3 if not left else PI - .3), left, at + face * 3]
	if kind == "wand": # 겨눈 쪽으로 봉을 내민다
		var push := sin(clampf(act.t / .22, 0, 1) * PI) if act else 0.0
		if act and act.id == "ult": return [clock * 9, left, at + Vector2(0, -8)]
		return [face.angle() - .5 * push * side if act or a.live else (-.9 if not left else PI + .9), left, at + face * (3 + 5 * push)]
	if act:
		var u: float = clampf((act.t - act.at * .4) / maxf(.05, act.at + .06), 0, 1)
		var way := 1.0 if act.get("step", 0) % 2 == 0 else -1.0
		if act.id == "ult" or act.id in ["s1", "s2"] and own[int(act.id == "s2")] in ["spin", "whirl", "flit", "dance"]: return [face.angle() + act.t * 26, left, at]
		return [face.angle() + lerpf(-1.9, 1.5, smoothstep(0, 1, u)) * way, way < 0, at + face * 4]
	return [(-1.05 if not left else PI + 1.05) + sin(clock * 3) * .05, left, at]

func draw(c: CanvasItem) -> void:
	var q := p * Art.U
	var i := frame()
	for g in ghosts: doll(c, g[0] * Art.U, 3, left, look, 1.0, Color(.7, .85, 1, g[1] * 1.6), Vector2.ONE, false)
	Art.put(c, "shade", q, Vector2.ONE * 1.15, 0, Color(.16, .03, .2, .46))
	q.y -= up()
	if a.home: return armed(c, q, i, left, look)
	if dead: 
		doll(c, q, 8, left, look)
		for k in 3: Art.put(c, "star", q + Vector2(cos(clock * 5 + k * 2.1) * 13, -32 + sin(clock * 5 + k * 2.1) * 4), Vector2.ONE * .6)
		return
	if safe > 0 and hurt_t > .0 and int(hurt_t * 30) % 2 == 0: return
	var w := hold()
	var behind := face.y < -.35 and not far()
	var g := Color(1.6, 1.6, 1.6) if evade > .16 else Color.WHITE
	if behind: weapon(c, q, w)
	var z := Vector2.ONE
	if dash > 0: z = Vector2(1.22, .84)
	elif land > 0: z = Vector2(1 + land, 1 - land)
	elif act: z = Vector2(.94, 1.06) if not act.done else Vector2(1.08, .94)
	elif not moving: z.y = 1 + .02 * sin(clock * 5)
	drawn = z
	if hurt_t > .2: q.x += sin(clock * 80) * 2
	doll(c, q, i, left, look, 1.0, g if hurt_t < .25 else Color(2.2, 1.2, 1.2), z)
	if not behind: weapon(c, q, w)
	if parry > 0: Art.put(c, "shield", q + Vector2(0, -14), Vector2.ONE * (1.15 + .06 * sin(clock * 30)), 0, Color(.7, .95, 1))
	Quirk.draw(c, self, q)
	if fx("barrier") and barrier <= 0: Art.put(c, "shield", q + Vector2(0, -14), Vector2.ONE * (1.05 + .04 * sin(clock * 5)))
	for k in plates: Art.put(c, "r_platecookie", q + Vector2((k - (plates - 1) / 2.0) * 11, 11), Vector2.ONE * .5)
	if fx("crusher") and crush <= 0: Art.put(c, "glow", q - Vector2(0, 12), Vector2.ONE * 1.5, 0, Color(1, .8, .2, .35 + .15 * sin(clock * 8)))
	if fx("pet"): Art.put(c, "r_bee", q + Vector2((-17 if not left else 17), -26 + sin(clock * 5) * 3), Vector2(.7 if not left else -.7, .7))
	if fx("orbit"): for k in 3: Art.put(c, "donutlet", q + donut(k) * Art.U + Vector2(0, -7), Vector2.ONE, spin * 2)
func top(c: CanvasItem) -> void: # 효과 위에 한 번 더 그려 어디서나 보이게 한다
	if dead or hurt_t > 0 and int(hurt_t * 30) % 2 == 0: return
	var q := p * Art.U - Vector2(0, up())
	var i := frame()
	doll(c, q, i, left, look, 1.0, Color.WHITE, drawn)
	weapon(c, q, hold())
var drawn := Vector2.ONE
func weapon(c: CanvasItem, q: Vector2, w: Array) -> void:
	if kind == "dual": # 왼손의 단검은 거울처럼 움직인다
		var b: float = 2 * face.angle() - w[0] if act else PI - w[0]
		Art.put(c, look.arm, q + Vector2(-w[2].x, w[2].y) if not act else q + Vector2(-6 if not left else 6, -8) + face * 4, Vector2(1, 1 if w[1] else -1), b)
	Art.put(c, look.arm, q + w[2], Vector2(1, -1 if w[1] else 1) * GRIP[kind][3], w[0])
func draw_clone(c: CanvasItem, o: Array) -> void:
	var q: Vector2 = o[0] * Art.U
	Art.put(c, "shade", q, Vector2.ONE * 1.15, 0, Color(.16, .03, .2, .46))
	doll(c, q, 7 if o[2] > .25 else int(clock * 4) % 2, o[3].x < 0, look, 1.0, Color(1.0, .74, .46, minf(1, o[1] * 2) * .9))
	Art.put(c, look.arm, q + Vector2(-6 if o[3].x < 0 else 6, -8), Vector2(1, -1 if o[3].x < 0 else 1), o[3].angle() + (o[2] - .3) * 6, Color(1, .8, .6))
