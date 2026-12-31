class_name Foe
extends Node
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
var swing := 0.0
var big := 1.0       # 그림 배율
var was := Vector2.ZERO
var pace := 0.0
var clock := randf() * 9
var hop := 0.0       # 공격 직후 몸을 내미는 시간
var last_d := Vector2.ZERO # 마지막에 맞은 방향과 세기
var last_m := 0.0
const JAM := {"thief": "ffd23f", "jelly": "ff4a70", "cookie": "c88848", "mallow": "ffd0dc", "donut": "ff86b0", "pop": "58b8ec", "cone": "9cf0d8", "macaron": "b888f4", "waffle": "e8ac4a", "choco": "7c4430", "popping": "ff5a4a", "espresso": "8a4a30", "brownie": "ff7a3c", "cake": "ffb0c8", "sundae": "9cf0e0", "dragon": "ff8a3c"} # 터질 때 튀는 색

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
		born = 1.6
		cool = .6
	else:
		var f: Array = D.FOE[id]
		top = f[1] * D.foe_hp(tier, act) * .82
		dmg = f[2] * D.foe_dmg(tier, act) * D.MOB_DMG
		if a.v.run.kind == "horde": top *= D.HORDE_HP
		speed = f[3] * randf_range(.92, 1.08)
		r = f[4]
		kind = f[5]
		cool = randf_range(.3, 1.4)
		if is_elite:
			top *= 6.5
			dmg *= 1.35
			r *= 1.35
			big = 1.5
			var l := D.ELITE.keys()
			l.shuffle()
			elite = l.slice(0, (2 if act > 0 else 1) + int(tier >= 6))
			if "swift" in elite: speed *= 1.4
	hp = top
	side = 1.0 if randf() < .5 else -1.0
	was = p

func gone() -> bool: return dead or born > 0
func fast() -> float: return a.rate * (1.4 if "swift" in elite else 1.0) * (1.25 if raged else 1.0)
func ang() -> float: return atan2(face.x, face.y)

func tick(dt: float) -> void:
	flash -= dt
	if born > 0:
		born -= dt
		pose(dt)
		if born <= 0 and boss:
			a.fx.jolt(.8)
		return
	if burn > 0:
		burn -= dt
		burn_t -= dt
		if burn_t <= 0:
			burn_t = .5
			a.fx.burst(p, Color("ff8a2a"), 3, 3, 1.0)
			a.hurt(self, .28, {"sec": true, "mute": true, "dot": true})
			if dead: return
	if frozen > 0:
		frozen -= dt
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

func flee(k: float) -> void: # 황금 도둑: 구석에 몰리지 않게 트인 쪽으로 달아나다 이따금 숨을 고른다
	cool -= k
	if mode == "rest":
		t -= k
		if t <= 0:
			mode = "move"
			cool = randf_range(2.2, 3.2)
		return
	var best := -1e9
	var go := Vector2.ZERO
	for i in 12:
		var d := Vector2.from_angle(TAU * i / 12)
		var q := p + d * 3.0
		var s := minf(q.distance_to(a.hero.p), 12) + d.dot(face) * 1.2 - (9.0 if a.blocked(q, r) else 0.0)
		s -= 4.0 * (maxf(0, absf(q.x) - a.half.x + 2.5) + maxf(0, absf(q.y) - a.half.y + 2.5))
		if s > best:
			best = s
			go = d
	turn(go, minf(1, k * 9))
	move(face * speed * k, k)
	walk += speed * k * 2.6
	if cool <= 0:
		rest(.9)
		a.fx.text(p, "헥헥", Color("fff0b0"), 24, 1.6)

func think(k: float) -> void:
	if kind == "thief": return flee(k)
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
			if cool <= 0 and not a.hero.dead and a.token(self): start(l, n)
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
			for i in (2 if a.v.run.act < 2 else 4): warn({"p": a.hero.p + (Vector2.from_angle(randf() * TAU) * randf_range(1.5, 3.2) if i else Vector2.ZERO), "r": 2.1, "t": 1.05 / f, "boom": true})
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
	hop = .25
	match kind:
		"shoot": a.shot({"p": p + face * .8, "v": face * 13, "r": .3, "dmg": dmg, "life": 1.4, "mesh": "orb%d" % a.v.run.act, "src": self})
		"slam": # 땅을 치면 부스러기가 사방으로 튄다
			var off := randf() * TAU
			for i in 8: a.shot({"p": p + n * 1.6, "v": Vector2.from_angle(TAU * i / 8 + off) * 6.5, "r": .3, "dmg": dmg * .5, "life": 1.3, "mesh": "orb%d" % a.v.run.act, "src": self})
		"fan":
			face = n
			for i in 5: a.shot({"p": p + n * .8, "v": n.rotated((i - 2) * .26) * 9, "r": .3, "dmg": dmg, "life": 1.6, "mesh": "orb1", "src": self})
		"charge":
			mode = "dash"
			t = .42
			bit = false
			dash_v = face * 21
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
	if not raged and hp < top * (.7 if a.v.run.tier >= 4 else .5):
		raged = true
		plan.clear()
		a.calm(self)
		busy = 1.4
		mode = "move"
		a.fx.ring(p, 9, Color(1, .3, .2, 1), .8)
		a.fx.candy(p, 60, 14)
		a.fx.jolt(1.0)
		a.sfx.play("roar")
		a.fx.text(p, "화났다!", Color("ff5a3a"), 70, 4)
		if id == "dragon": r *= 1.1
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
	var n := 5 if raged or a.v.run.tier >= 4 else 4
	var i := randi() % n
	if i == last: i = (i + 1) % n
	last = i
	swing = 1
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
	side = -side
	warn({"p": p, "r": rr, "arc": arc, "dir": look(), "t": x / fast(), "swing": true})
	then(x, func():
		swing = 0
		hop = .3)
func rain(n: int, x: float, rr: float, wide := 13.0) -> void:
	for i in n: warn({"p": a.fit(a.hero.p + (Vector2.from_angle(randf() * TAU) * randf_range(2, wide) if i else Vector2.ZERO), .5), "r": rr, "t": (x + randf() * .5 * int(i > 0)) / fast(), "boom": true})
func radial(n: int, v: float, off := 0.0) -> void:
	for i in n: a.shot({"p": p, "v": Vector2.from_angle(TAU * i / n + off) * v, "r": .32, "dmg": dmg * .75, "life": 3.0, "mesh": "orb%d" % a.v.run.act, "src": self})
	a.sfx.play("cast")
func call_up(i: String, n: int) -> void:
	if a.foes.size() > 9: return
	for k in n: a.spawn(i, a.fit(p + Vector2.from_angle(TAU * k / n + randf()) * 4.5, .6))

func cake0() -> void: # 좌우로 휘두르기
	cleave(6.2, 2.6, .75)
	then(.95, func():
		lunge(10, .15)
		then(.18, func(): cleave(6.2, 2.6, .55)))
	then(1.9, func(): cleave(7.2, TAU, .8))
	busy = 2.9 / fast()
func cake1() -> void: # 땅울림
	for i in 3: warn({"p": p, "r": 3.5 * (i + 1), "in": 3.5 * i, "t": (.8 + i * .45) / fast(), "boom": true})
	busy = 2.0 / fast()
func cake2() -> void: # 젤리 소환
	a.sfx.play("roar", 1.3)
	call_up("jelly", 6)
	then(.5, func(): rain(4, .9, 2.0, 7))
	busy = 1.6 / fast()
func cake3() -> void: # 쫓아오는 포크
	for i in 6: then(i * .28, func(): warn({"p": a.hero.p, "r": 1.7, "t": .7 / fast(), "boom": true}))
	busy = 2.5 / fast()
func cake4() -> void: # (화나면) 크림 발사
	for i in 3: then(.4 + i * .5, func(): radial(14, 7.5, i * .22))
	busy = 2.2 / fast()

func sundae0() -> void: # 세 번 돌진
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
func sundae1() -> void: # 얼음 비
	for i in 2: then(i * .8, func(): rain(9, .95, 2.0))
	busy = 2.3 / fast()
func sundae2() -> void: # 얼음 파편
	for i in 3: then(.35 + i * .45, func(): radial(16, 8.5, i * .2))
	busy = 1.9 / fast()
func sundae3() -> void: # 십자 숟가락
	for j in 2: then(j * .85, func():
		for i in 4: warn({"p": p, "line": 16.0, "w": 2.4, "dir": Vector2.from_angle(PI / 2 * i + PI / 4 * j), "t": .8 / fast(), "boom": i == 0}))
	busy = 2.2 / fast()
func sundae4() -> void: # (화나면) 얼음 고리
	warn({"p": p, "r": 14.0, "in": 4.0, "t": 1.3 / fast(), "boom": true})
	then(1.5, func(): cleave(5.0, TAU, .6))
	busy = 2.5 / fast()

func dragon0() -> void: # 나선 탄막
	var n := 26 if raged else 18
	for i in n: then(.3 + i * .11, func():
		for j in 3: a.shot({"p": p, "v": Vector2.from_angle(TAU * j / 3 + i * .27) * 8, "r": .32, "dmg": dmg * .7, "life": 3.0, "mesh": "orb2", "src": self})
		if i % 3 == 0: a.sfx.play("cast"))
	busy = (.8 + n * .11) / fast()
func dragon1() -> void: # 바닥 붕괴: 절반씩
	var d := Vector2.RIGHT if randf() < .5 else Vector2.LEFT
	for i in 2: then(i * 1.35, func():
		var s := d * (1 if i == 0 else -1)
		warn({"p": Vector2.ZERO, "line": 16.0, "w": 24.0, "dir": s, "t": 1.25 / fast(), "boom": true}))
	busy = 3.0 / fast()
func dragon2() -> void: # 용암 부채
	for j in 2: then(j * .75, func():
		var b := look().angle()
		for i in 7: warn({"p": p, "line": 18.0, "w": 1.5, "dir": Vector2.from_angle(b + TAU * i / 7 + j * TAU / 14), "t": .85 / fast(), "boom": i == 0}))
	busy = 2.1 / fast()
func dragon3() -> void: # 사탕비와 꼬마악마
	call_up("choco", 6)
	for i in 3: then(i * .6, func(): rain(7, 1.0, 2.2))
	busy = 2.6 / fast()
func dragon4() -> void: # (화나면) 붕괴하는 고리
	for i in 4: warn({"p": p, "r": 4.0 * (4 - i), "in": 4.0 * (3 - i), "t": (.9 + i * .4) / fast(), "boom": true})
	then(1.6, func(): radial(20, 7))
	busy = 2.9 / fast()

# ---------- 모습 ----------
func struck() -> void: if not boss or flash < -.12: flash = .1 if not boss else .07 # 보스는 잇달아 맞아도 모습이 보인다
func chill() -> void:
	frozen = 1.4
	a.calm(self)
	if mode == "wind": rest(.3)

func pose(dt: float) -> void:
	var v := p.distance_to(was) / maxf(dt, .001)
	was = p
	clock += dt
	hop = maxf(0, hop - dt)
	pace = lerpf(pace, minf(v, 12), minf(1, dt * 8))
	if absf(face.x) > .12: left = face.x < 0
var left := false

func frame() -> int:
	if stun > 0 or flash > .04 and not boss: return 8
	if mode == "dash" or hop > 0: return 7
	if mode == "wind" or swing > 0: return 6
	if pace > .6: return 2 + int(walk * .9 if not boss else clock * 6) % 4
	return int(clock * 2.6) % 2

func draw(c: CanvasItem) -> void:
	var q := p * Art.U
	var z := Vector2(big, big)
	var up := 0.0
	var col := Color.WHITE
	if born > 0: # 하늘에서 뚝 떨어져 납작해진다
		var u := clampf(born / (1.6 if boss else .7), 0, 1)
		up = u * u * 150
		col.a = clampf((1 - u) * 3, 0, 1)
		Art.put(c, "shade", q, Vector2.ONE * r * 1.7 * (1 - u * .6), 0, Color(.2, .05, .2, .3))
	else:
		Art.put(c, "shade", q, Vector2.ONE * r * 1.7, 0, Color(.2, .05, .2, .28))
		var s := maxf(0, flash) * 2.2
		z *= Vector2(1 + s, 1 - s * .8) # 맞으면 눌렸다 펴진다
		if flash > 0: q += last_d * 3 + Vector2(sin(clock * 90 + Time.get_ticks_msec() * .09) * 2, 0) # 맞은 쪽으로 밀리며 떤다
		if mode == "wind" or swing > 0: q.x += sin(clock * 60) * .9 # 때리기 전에 부르르 떤다
	if elite: c.draw_arc(q, r * 21, 0, TAU, 32, Color(1, .8, .2, .8), 2)
	if frozen > 0: col = Color(.55, .85, 1.5)
	elif flash > 0: col = Color(3.5, 3.5, 3.5) if not boss else Color(1.45, 1.35, 1.35)
	elif mode == "wind" and int(clock * 16) % 2 == 0: col = Color(1.4, 1.05, 1.0) # 곧 때린다
	elif burn > 0 and int(clock * 12) % 3 == 0: col = Color(1.5, .9, .7)
	elif raged: col = Color(1.12, .92, .9)
	if left: z.x = -z.x
	Art.put(c, "%s_%d" % [id, frame() if frozen <= 0 else 8], q - Vector2(0, up), z, 0, col)
	if frozen > 0:
		var w := r * 26
		c.draw_rect(Rect2(q - Vector2(w / 2, w * 1.1), Vector2(w, w * 1.15)), Color(.7, .93, 1, .45))
		c.draw_rect(Rect2(q - Vector2(w / 2, w * 1.1), Vector2(w, w * 1.15)), Color(1, 1, 1, .8), false, 1)
	if shield > 0: c.draw_arc(q - Vector2(0, r * 14), r * 24, 0, TAU, 28, Color(.6, .9, 1, .9), 2)
	if stun > .3: for k in 2: Art.put(c, "star", q + Vector2(cos(clock * 6 + k * PI) * 9, -r * 36 + sin(clock * 6 + k * PI) * 3), Vector2.ONE * .5)
