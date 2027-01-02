class_name Tricks
extends Brawl
# 막마다 더 사는 잡몹과 고유 정예의 움직임. 잡몹은 <이름>(k)로 걷고 준비가 끝나면 <이름>_go()로 친다.
# 정예는 <이름>0 1 2를 번갈아 쓴다. 예고 없이 아픈 것은 없다
var n := Vector2.RIGHT # 주인공 쪽
var l := 1.0           # 주인공까지의 거리
var t_ := 0.0          # 저마다 쓰는 시계
var s_ := 1.5          # 또 하나의 시계
var c_ := 0            # 저마다 쓰는 셈
var d_ := Vector2.ZERO
var pal: Foe = null    # 짝꿍
var chief := false
var turn_ := -1

func _init(foe: Foe) -> void:
	super(foe)
	chief = f.id in D.CHIEF
	t_ = randf() * 2
	c_ = randi() % 4
	d_ = Vector2.from_angle(randi() % 4 * PI / 2)
	if f.id in ["churro", "churroking"]: for i in (4 if not chief else 6): f.tail.append(f.p)

func tick(k: float) -> void:
	var d := a.hero.p - f.p
	l = d.length()
	n = d / maxf(l, .01)
	for i in range(f.plan.size() - 1, -1, -1):
		if i >= f.plan.size(): continue
		f.plan[i][0] -= k
		if f.plan[i][0] <= 0:
			var todo: Callable = f.plan[i][1]
			f.plan.remove_at(i)
			todo.call()
			if f.dead: return
	f.cool -= k
	f.busy -= k
	match f.mode:
		"dash": return dash(k)
		"rest":
			f.t -= k
			f.swing = 0
			if f.t <= 0: f.mode = "move"
			if f.tail: crawl()
			return
		"wind":
			f.t -= k * f.fast()
			f.swing = 1
			if f.t <= 0:
				f.cool = randf_range(1.2, 2.2) / f.fast()
				f.swing = 0
				f.hop = .25
				f.rest(.4)
				call(f.id + "_go")
			return
	if chief: lead(k)
	else: call(f.id, k)
	if f.tail: crawl()

func ready() -> bool: return f.cool <= 0 and f.under <= 0 and not a.hero.dead and a.token(f)
func go(d: Vector2, k: float, m := 1.0) -> void:
	var s := d * f.speed * m * k
	if a.blocked(f.p + d * 1.4, f.r): s = s.rotated(f.side * 1.1)
	f.move(s, k)
	f.walk += s.length() * 2.6
func near(k: float, m := 1.0) -> void: # 모퉁이를 돌아 다가간다
	f.road_t -= k
	if f.road_t <= 0:
		f.road_t = randf_range(.12, .24)
		f.road = a.plan.way(f.p, a.hero.p)
	go(f.road, k, m)
func apart(k: float, lo: float, hi: float, m := 1.0) -> void: # 이만큼 떨어져 맴돈다
	if l > hi: near(k, m)
	else: go(-n if l < lo else n.orthogonal() * f.side, k, m)
	if randf() < k * .4: f.side = -f.side
func shoot(q: Vector2, v: Vector2, o := {}) -> void:
	var s := {"p": q, "v": v, "r": .3, "dmg": f.dmg, "life": 1.6, "mesh": "orb0", "src": f}
	s.merge(o, true)
	a.shot(s)
func aim(len_: float, w: float, x: float, d := n) -> void: # 몸이나 탄이 지나갈 길을 보여 주고 준비한다
	f.face = d
	f.warn({"p": f.p, "line": len_, "w": w, "dir": d, "t": t(x), "dmg": 0.0})
	f.wind(x)
func launch(d: Vector2, v: float, len_: float, bounce := 0) -> void:
	f.mode = "dash"
	f.bit = false
	f.face = d
	f.dash_v = d * v
	f.bounce = bounce
	f.t = len_ / v * (1 + bounce)
	a.sfx.play("dash", .8)
func dash(k: float) -> void:
	f.t -= k
	var from := f.p
	f.move(f.dash_v * k, k)
	f.walk += k * 20
	if f.id == "ice" and s_ > 0 and absf((a.hero.p - f.p).dot(d_)) < .35: f.t = 0
	if f.id == "chili": scorch()
	if f.bounce > 0: f.wall(f.p - from, f.dash_v * k)
	elif from.distance_to(f.p) < f.dash_v.length() * k * .3: f.t = 0
	if f.tail: crawl()
	if not f.bit and l < f.r + 1.0:
		f.bit = true
		a.hero.harm(f.dmg, f.p, a.who({"src": f}), "몸통 박치기")
		f.leech()
	if f.t <= 0:
		f.bounce = 0
		f.rest(.5)
func crawl() -> void: # 마디가 머리를 따라온다
	var gap := .62 if not chief else 1.0
	var q := f.p
	for i in f.tail.size():
		var d: Vector2 = f.tail[i] - q
		if d.length() > gap: f.tail[i] = q + d.normalized() * gap
		q = f.tail[i]
func drip(r: float, life: float, col: Color) -> void: # 끈적한 자국
	a.goo.append([f.p, r, life, col])
	if a.goo.size() > 60: a.goo.pop_front()

# ---------- 딸기 크림 초원 ----------
func ant(k: float) -> void: # 가로세로로만 걷다가 줄이 맞으면 들이받는다
	t_ -= k
	var from := f.p
	go(d_, k)
	f.face = d_
	if t_ <= 0 or from.distance_to(f.p) < f.speed * k * .3:
		t_ = randf_range(.5, 1.3)
		d_ = (Vector2(signf(n.x), 0) if (absf(n.x) > absf(n.y)) == (randf() < .75) else Vector2(0, signf(n.y)))
		if d_ == Vector2.ZERO: d_ = Vector2.RIGHT
	var d := a.hero.p - f.p
	if l < 9 and minf(absf(d.x), absf(d.y)) < .9 and ready():
		d_ = Vector2(signf(d.x), 0) if absf(d.x) > absf(d.y) else Vector2(0, signf(d.y))
		aim(9, 1.1, .5, d_)
func ant_go() -> void: launch(d_, 17, 9)
func bee(k: float) -> void: # 둘레를 빙빙 돌다 침을 세우고 꽂힌다
	t_ += k
	var q := a.hero.p + Vector2.from_angle(t_ * 1.5 * f.side + c_ * 1.6) * (4.6 + sin(t_ * 5) * .8)
	var d := q - f.p
	f.move(d.limit_length(1) * f.speed * 1.4 * k, k)
	f.turn(n, minf(1, k * 8))
	f.walk += k * 9
	if l < 6.5 and ready(): aim(7, .9, .55)
func bee_go() -> void: launch(f.face, 19, 7)
var w_ := 0.0
func sprout(k: float) -> void: # 땅속에서는 맞지 않는다. 나와서 네 갈래로 씨를 뱉고 다시 숨는다
	if f.under > 0:
		f.under -= k
		f.p = a.fit(f.p.move_toward(d_, 8.0 * k), f.r)
		f.was = f.p
		if randf() < k * 10: a.fx.puff(f.p, Color("c89068"), 1, .4)
		if f.under <= 0:
			a.fx.burst(f.p, Color("a86a48"), 10, 6)
			a.sfx.play("slam", 1.7)
			f.cool = .25
			t_ = 1.7
		return
	t_ -= k
	f.turn(n)
	if ready():
		w_ = n.angle() # 한 줄기는 나를 겨눈다
		for i in 4: f.warn({"p": f.p, "line": 6.0, "w": .3, "dir": Vector2.from_angle(w_ + TAU * i / 4), "t": t(.7), "dmg": 0.0})
		return f.wind(.7)
	if t_ <= 0:
		f.under = 1.5
		d_ = a.fit(a.hero.p + Vector2.from_angle(randf() * TAU) * randf_range(3.5, 6), f.r)
		a.fx.puff(f.p, Color("e8c8a0"), 5, .8)
func sprout_go() -> void:
	for i in 4: shoot(f.p, Vector2.from_angle(w_ + TAU * i / 4) * 8)
	a.sfx.play("cast", 1.4)
	t_ = .5
func snail(k: float) -> void: # 지나간 자리에 크림을 남긴다. 반쯤 맞으면 껍질에 숨어 굴러다닌다
	if f.guard < 1: f.guard = 1.0 # 숨으려다 얻어맞았다
	near(k)
	f.turn(n, minf(1, k * 4))
	t_ -= k
	if t_ <= 0:
		t_ = .42
		drip(.95, 5.0, Color("fff2d8"))
	if f.hp < f.top * .6 and c_ < 9 and not a.hero.dead:
		c_ = 9
		f.guard = .3
		a.fx.text(f.p, "쏙!", Color("fff2d8"), 36, 2.2)
		aim(9, 1.3, .7)
	elif l < f.r + 1.5 and ready():
		f.face = n
		f.warn({"p": f.p, "r": f.r + 1.9, "arc": 1.7, "dir": n, "t": t(.5), "swing": true})
		f.wind(.5)
func snail_go() -> void:
	if f.guard >= 1: return
	f.guard = 1.0
	launch(f.face, 13, 9, 4)
func frog(k: float) -> void: # 폴짝폴짝 다가오다가 표시한 자리로 뛰어내린다
	t_ -= k
	f.turn(n, minf(1, k * 6))
	if t_ > 0: near(k, 1.7) # 뛰는 동안
	elif t_ < -.45:
		t_ = .3
		f.hop = .3
	if l < 7.5 and ready():
		d_ = a.fit(f.p + (a.hero.p - f.p).limit_length(6.5), f.r)
		f.warn({"p": d_, "r": 1.7, "t": t(1.0), "boom": true, "own": true})
		f.wind(.6)
func frog_go() -> void:
	f.bound(d_, .4 / f.fast())
	f.cool = 2.4 / f.fast()
func shroom(k: float) -> void: # 느릿느릿 다가와 포자를 뿜는다. 포자 밭에서는 걸음이 느려진다
	near(k)
	f.turn(n, minf(1, k * 5))
	if l < 3.4 and ready():
		f.warn({"p": f.p, "r": 2.7, "t": t(.85), "boom": true, "own": true})
		f.wind(.85)
func shroom_go() -> void:
	f.cool = 3.2 / f.fast()
	for i in 5: a.goo.append([a.fit(f.p + (Vector2.from_angle(TAU * i / 4) * 1.5 if i else Vector2.ZERO), .4), 1.1, 3.6, Color("e0a8c8")])
	a.fx.candy(f.p, 10, 5)

# ---------- 민트 빙수 설원 ----------
func ice(k: float) -> void: # 벽에 닿을 때까지 곧게 미끄러진다
	f.turn(n, minf(1, k * 6))
	t_ -= k
	if t_ > 0 or l > 15 or not ready(): return
	var d := a.hero.p - f.p
	s_ = 1.0 if minf(absf(d.x), absf(d.y)) > .7 else 0.0 # 먼저 줄을 맞추고, 맞으면 끝까지 미끄러진다
	d_ = Vector2(signf(d.x), 0) if (absf(d.x) > absf(d.y)) == (s_ <= 0) else Vector2(0, signf(d.y))
	t_ = .2
	aim(18, 1.3, .55, d_)
func ice_go() -> void: launch(d_, 15, 26)
func mirror(k: float) -> void: # 주인공의 걸음을 좌우로 뒤집어 따라 한다
	var m: Vector2 = a.pad.move.limit_length(1)
	if m.length() > .1: go(Vector2(-m.x, m.y), k, 1.5)
	elif l > 8: near(k, .7)
	f.turn(n)
	if l < 12 and ready(): # 비춘 자리에서도 함께 쏜다
		f.face = n
		d_ = a.fit(a.hero.p * 2 - f.p, .5)
		for q in [f.p, d_]: f.warn({"p": q, "line": 12.0, "w": .3, "dir": (a.hero.p - q).normalized(), "t": t(.8), "dmg": 0.0})
		a.fx.ring(d_, 1.2, Color("d8c8ff"), .8)
		f.wind(.8)
func mirror_go() -> void:
	for q in [f.p, d_]: shoot(q, (a.hero.p - q).normalized() * 9.5)
	a.fx.star(d_, Color("e8dcff"), 1.0, .4)
	a.sfx.play("cast", 1.5)
func igloo(k: float) -> void: # 닫혀 있으면 거의 안 다친다. 문을 연 동안이 기회
	t_ += k
	if c_ < 9: # 닫힘
		f.guard = .2
		near(k, .55 if l > 4 else 0.0)
		f.turn(n)
		if t_ > 1.3 and l < 12 and ready():
			c_ = 9
			f.guard = 1.25
			f.warn({"p": f.p, "line": 11.0, "w": .3, "dir": n, "t": t(.7), "dmg": 0.0})
			f.face = n
			f.wind(.7)
		return
	f.swing = 1.0
	if t_ > 1.9:
		c_ = 0
		t_ = 0
		f.swing = 0
func igloo_go() -> void:
	t_ = 0
	for i in 4: f.then(i * .22, func():
		for j in 3: shoot(f.p + n * .8, n.rotated((j - 1) * .3 + sin(i * 2.0) * .12) * 8.5)
		a.sfx.play("cast", 1.3))
func bat(k: float) -> void: # 머리 위로 날아와 고드름을 떨구고 달아난다
	t_ += k
	var q := a.hero.p if f.cool <= .6 else a.hero.p - n.rotated(sin(t_) * .8) * 6
	f.move((q - f.p).limit_length(1).rotated(sin(t_ * 6) * .7) * f.speed * k, k)
	f.turn(n)
	f.walk += k * 12
	if l < 1.8 and ready():
		for i in 3: f.warn({"p": a.fit(f.p + (Vector2.from_angle(TAU * i / 2 + t_) * 2.1 if i else Vector2.ZERO), .4), "r": 1.35, "t": t(.75 + i * .15), "boom": true, "own": true})
		f.wind(.35)
func bat_go() -> void: f.cool = 2.6 / f.fast()
func seal(k: float) -> void: # 코로 눈공을 굴린다. 눈공은 벽에서 두 번 튕긴다
	apart(k, 4.5, 7.5)
	f.turn(n)
	if l < 10 and ready():
		f.face = n
		f.warn({"p": f.p, "line": 9.0, "w": .9, "dir": n, "t": t(.7), "dmg": 0.0})
		f.wind(.7)
func seal_go() -> void:
	shoot(f.p + f.face * .7, f.face * 8.5, {"r": .5, "bounce": 2, "life": 3.0})
	a.sfx.play("slam", 1.6)
func flake(k: float) -> void: # 여섯 갈래로 얼음 바늘, 다음에는 그 사이로
	t_ += k
	apart(k, 3.5, 6.5)
	f.move(Vector2(0, sin(t_ * 4)) * k, k)
	f.turn(n)
	if l < 8 and ready():
		d_ = n.rotated(PI / 6 * (c_ % 2))
		for i in 6: f.warn({"p": f.p, "line": 4.5, "w": .3, "dir": d_.rotated(TAU * i / 6), "t": t(.75), "dmg": 0.0})
		f.wind(.75)
func flake_go() -> void:
	c_ += 1
	for j in 2: f.then(j * .4, func(): for i in 6: shoot(f.p, d_.rotated(TAU * i / 6 + j * PI / 6) * 6.5, {"life": 1.5}))
	a.sfx.play("cast", 1.6)
	f.rest(.8)

# ---------- 초코 용암 화산 ----------
func chili(k: float) -> void: # 매워서 마구 뛰어다닌다. 지나간 자리가 뜨겁다
	s_ -= k - .016
	t_ -= k
	var from := f.p
	go(d_, k)
	f.face = d_
	if t_ <= 0 or from.distance_to(f.p) < f.speed * k * .3:
		t_ = randf_range(.5, 1.0)
		d_ = n.rotated(randf_range(-1.3, 1.3))
	f.pace = 9
	scorch()
	if l < 6.5 and ready(): aim(7, 1.1, .55)
func scorch() -> void: # 밟을 만큼 가까이에는 갑자기 깔지 않는다
	s_ -= .016
	if s_ > 0 or l < 1.6 or a.pools.size() > 26: return
	s_ = .34
	a.pools.append([f.p, .72, 1.9, f.dmg * .6])
func chili_go() -> void: launch(f.face, 16, 7)
func smore(k: float) -> void: # 둘 사이가 뜨겁게 이어진다. 하나가 쓰러지면 남은 쪽이 울컥한다
	if not is_instance_valid(pal) or pal.dead:
		if c_ < 9:
			c_ = 9
			f.raged = true
			f.speed *= 1.35
			a.fx.text(f.p, "울컥!", Color("ffb060"), 40, 2.4)
		near(k)
		f.turn(n)
		if l < 8 and ready(): aim(8, 1.2, .55)
		return
	var far := f.p.distance_to(pal.p)
	if far > 8: go((pal.p - f.p).normalized(), k)
	else: # 주인공을 사이에 둔다
		var q := a.hero.p + (Vector2.from_angle(a.clock * .5 + (0.0 if f.get_instance_id() < pal.get_instance_id() else PI))) * 3.4
		go((q - f.p).limit_length(1), k)
	f.turn(n)
	if f.get_instance_id() < pal.get_instance_id() and far > 2 and far < 10 and not pal.gone() and ready():
		var d := pal.p - f.p
		f.warn({"p": f.p, "line": d.length(), "w": 1.2, "dir": d.normalized(), "t": t(.95), "boom": true})
		a.fx.link(f.p, pal.p, Color("ffb060"))
		f.wind(.95)
		pal.rest(1.0)
func smore_go() -> void: if c_ >= 9: launch(f.face, 18, 8)
func churro(k: float) -> void: # 꿈틀꿈틀 기다가 몸을 쭉 뻗는다. 맞을 때마다 마디가 떨어진다
	t_ += k
	near(k) if l > 9 else go(n.rotated(sin(t_ * 3) * 1.15), k)
	f.turn(n.rotated(sin(t_ * 3) * 1.15), minf(1, k * 8))
	shed()
	if l < 8 and ready(): aim(9, 1.2, .6)
func shed() -> void:
	if f.tail.is_empty() or f.hp > f.top * f.tail.size() / (c_len() + 1.0): return
	var q: Vector2 = f.tail.pop_back()
	a.fx.burst(q, Color("e0943c"), 10, 7)
	a.sfx.play("crack", 1.3)
func c_len() -> int: return 4 if not chief else 6
func churro_go() -> void: launch(f.face, 17, 9)
func volcano(k: float) -> void: # 빙글빙글 뿜고 나면 지쳐서 더 아파한다
	t_ -= k
	f.turn(n)
	if c_ == 9: # 지침
		f.swing = 0
		if t_ <= 0:
			c_ = 0
			f.guard = 1.0
		return
	if l > 7: near(k, 1.0)
	if l < 10 and ready():
		a.fx.ring(f.p, 2.4, Color(1, .6, .3, .9), .8)
		f.wind(.9)
func volcano_go() -> void:
	d_ = n
	for i in 12: f.then(i * .14, func():
		f.swing = 1.0
		for j in 2: shoot(f.p, d_.rotated(PI * j + i * .36 * f.side) * 6.5, {"life": 2.2})
		if i % 3 == 0: a.sfx.play("cast", .9))
	f.then(1.7, func():
		c_ = 9
		t_ = 2.0
		f.guard = 1.6
		a.fx.text(f.p, "헉헉…", Color("ffe0a0"), 34, 2.4))
	f.rest(1.7)

func crab(k: float) -> void: # 옆걸음으로 다가와 집게를 두 번 휘두른다
	t_ -= k
	if t_ <= 0:
		t_ = randf_range(.7, 1.3)
		f.side = -f.side
	go(n.rotated(f.side * (1.15 if l > 2.4 else 1.5)), k, 1.0 if l > 1.8 else .4)
	f.turn(n, minf(1, k * 8))
	if l < f.r + 1.9 and ready(): claw(.6)
func claw(x: float) -> void:
	f.face = n
	f.warn({"p": f.p, "r": f.r + 2.2, "arc": 2.0, "dir": n, "t": t(x), "swing": true})
	f.wind(x)
func crab_go() -> void:
	c_ += 1
	if c_ % 2 == 0: return f.rest(.9)
	f.rest(.12)
	f.then(.14, func(): claw(.45))
func candle(k: float) -> void: # 발밑에 불씨를 던진다
	apart(k, 5, 8)
	f.turn(n)
	if l < 9 and ready():
		f.face = n
		f.wind(.45)
func candle_go() -> void:
	for i in 2: f.then(i * .35, func():
		f.warn({"p": a.fit(a.hero.p, .5), "r": 1.35, "t": t(.9), "boom": true, "pool": 2.2})
		a.sfx.play("cast", 1.2))

# ---------- 별사탕 구름섬 ----------
func brolly(k: float) -> void: # 우산을 펴면 단단하다. 접고 빙글 돌며 날아든 뒤가 기회
	t_ += k
	f.guard = .35 if f.cool < 1.1 else 1.3
	f.swing = 0
	near(k, .9) if l > 4.5 else go(n.orthogonal() * f.side, k, .8)
	f.turn(n, minf(1, k * 7))
	if l < 7 and ready():
		f.guard = 1.0
		aim(8, 1.1, .6)
func brolly_go() -> void:
	launch(f.face, 17, 8)
	f.cool = 2.8 / f.fast()
func mouse(k: float) -> void: # 쪼르르 달려와 한 번 찌르고 달아난다
	if t_ > 0 and c_ == 9:
		t_ -= k
		go(-n.rotated(sin(a.clock * 6) * .5), k)
		f.turn(-n, minf(1, k * 10))
		if t_ <= 0: c_ = 0
		return
	near(k)
	f.turn(n, minf(1, k * 9))
	if l < f.r + 1.4 and ready():
		f.face = n
		f.warn({"p": f.p, "r": f.r + 1.7, "arc": 1.1, "dir": n, "t": t(.45), "swing": true})
		f.wind(.45)
func mouse_go() -> void:
	c_ = 9
	t_ = 1.4
	f.rest(.1)
func halo(k: float) -> void: # 별 셋이 둘레를 돌며 지키다가 한꺼번에 날아온다
	apart(k, 4.5, 7)
	f.turn(n)
	if c_ >= 0 and f.cool <= .8:
		c_ = -1
		for i in 3: shoot(f.p, Vector2.ZERO, {"ring": TAU * i / 3, "rad": 1.7, "life": 99.0})
	elif c_ < 0 and l < 9 and ready():
		f.face = n
		f.warn({"p": f.p, "line": 10.0, "w": .3, "dir": n, "t": t(.8), "dmg": 0.0})
		f.wind(.8)
func halo_go() -> void:
	c_ = 0
	f.cool = 3.0 / f.fast()
	for s in a.shots: if s.get("src") == f and s.has("ring"):
		s.erase("ring")
		s.v = (a.hero.p - s.p).normalized() * 9
		s.life = 1.8
	a.sfx.play("cast", 1.3)
func teddy(k: float) -> void: # 둥실둥실 다가와 부풀어 터진다. 때리면 멀리 튕겨 나간다
	t_ += k
	go(n.rotated(sin(t_ * 2) * .6), k)
	f.turn(n, minf(1, k * 5))
	if l < 2.1 and ready():
		f.warn({"p": f.p, "r": 2.7, "t": t(.9), "boom": true, "own": true})
		f.wind(.9)
func teddy_go() -> void: a.kill(f, true)
func wind(k: float) -> void: # 밀어내고, 다음에는 빨아들인다. 아프지 않지만 곁의 적이 위험하다
	apart(k, 5, 7.5)
	f.turn(n)
	if l < 9 and ready():
		a.fx.text(f.p, "후우~" if c_ % 2 else "스읍!", Color("e0f4ff"), 36, 2.4)
		f.wind(.6)
func wind_go() -> void:
	c_ += 1
	f.cool = 3.4 / f.fast()
	blow(9.5, 3.4 * (1 if c_ % 2 == 0 else -1), 1.5)
	f.rest(1.5)
func blow(r: float, v: float, x: float) -> void: # v가 음수면 끌어당긴다
	a.gusts.append([f, r, v, x])
	a.sfx.play("dash", .5)
func ufo(k: float) -> void: # 십자 빛줄기를 조금씩 돌려 가며 쏜다
	apart(k, 3.5, 6)
	f.turn(n)
	if l < 9 and ready():
		var g := n.angle() + PI / 4 * (c_ % 2)
		c_ += 1
		for i in 2: f.warn({"p": f.p - Vector2.from_angle(g + PI / 2 * i) * 8, "line": 16.0, "w": 1.0, "dir": Vector2.from_angle(g + PI / 2 * i), "t": t(1.0), "boom": true, "spare": i > 0})
		f.wind(1.0)
func ufo_go() -> void: f.cool = 2.0 / f.fast()

# ---------- 고유 정예 ----------
func lead(k: float) -> void:
	if f.busy > 0: return
	f.swing = 0
	f.turn(n, minf(1, k * 5))
	if f.tail: go(n.rotated(sin(a.clock * 2.4) * 1.1), k)
	elif l > f.r + 2: near(k)
	if not ready(): return
	turn_ = (turn_ + 1) % 3
	f.swing = 1
	call("%s%d" % [f.id, turn_])
	f.cool = 1.1 / f.fast()
func antqueen0() -> void: # 일개미를 부른다
	if a.foes.size() < 26:
		a.fx.ring(f.p, 4, Color("ffe0a0"), .5)
		a.fx.text(f.p, "모여라!", Color("ffe0a0"), 44, 3.4)
		for i in 4:
			var g := a.spawn("ant", a.fit(f.p + Vector2.from_angle(TAU * i / 4) * 2.6, .5))
			g.kid = true
			g.born = .35
	end(.8)
func antqueen1() -> void: # 벽에서 꺾이는 돌진
	rush(13, 2.2, 17, .75, 1)
	end(.9)
func antqueen2() -> void: # 각설탕 부채. 두 번째는 사이를 메운다
	fan(7, 8.5, .24)
	f.then(.5, func(): fan(6, 8.5, .24))
	end(1.1)
func honeybear0() -> void: # 꿀 항아리: 맞으면 아프고, 남은 꿀은 끈적하다
	for i in 5: spot(a.hero.p + (Vector2.from_angle(TAU * i / 4.0) * 3.6 if i else Vector2.ZERO), 1.9, .95 + i * .12, {"goo": Color("ffe9a0")})
	end(1.3)
func honeybear1() -> void: # 뛰어올라 엉덩방아
	var g: Vector2 = a.fit(a.hero.p, f.r)
	spot(g, 3.0, .95)
	f.then(.45, func():
		f.air = .45
		f.lunge(0, .45)
		f.dash_v = (g - f.p) / .45)
	f.then(.95, func(): f.radial(10, 6.5, randf()))
	end(1.5)
func honeybear2() -> void: # 양손 포옹
	for i in 2: f.then(i * .7, func(): f.cleave(f.r + 3.0, 2.2, .6))
	end(1.5)
func snowroll0() -> void: # 구를수록 커지는 눈덩이
	var d := f.look()
	bar(f.p, d, 14, 1.8, .7, false)
	a.zones[-1].dmg = 0.0
	f.then(.7, func():
		f.hop = .25
		ball(d * 10, {"r": .6, "grow": .55, "bounce": 2, "life": 3.4, "dmg": f.dmg})
		a.sfx.play("slam", 1.3))
	end(1.2)
func snowroll1() -> void: # 눈싸움
	for i in 5: f.then(.3 + i * .2, func(): fan(1 + i % 2 * 2, 10.5, .3))
	end(1.6)
func snowroll2() -> void: # 떨어지며 쪼개지는 눈뭉치
	for i in 3: ball(f.look().rotated((i - 1) * .55) * 7, {"r": .42, "life": .95, "split": 6})
	f.hop = .25
	end(1.0)
func blender0() -> void: # 드르르륵: 세 갈래 소용돌이
	var g := randf() * TAU
	a.fx.ring(f.p, 3, Color("a8e8ff"), .5)
	for i in 14: f.then(.5 + i * .12, func(): for j in 3: ball(Vector2.from_angle(g + TAU * j / 3 + i * .27 * f.side) * 6.6))
	end(2.4)
func blender1() -> void: # 빨아들여 갈아 버린다
	a.fx.text(f.p, "위이잉!", Color("a8e8ff"), 44, 4)
	blow(11, -3.0, 1.5)
	ring(f.p, 0, 4.0, 1.7)
	end(1.9)
func blender2() -> void: # 얼음 가루: 안에서 밖으로
	rings(3, 2.3, .8, .45)
	end(2.0)
func churroking0() -> void: # 연달아 휘감는 돌진
	for i in 3: f.then(i * 1.05, func(): rush(11, 2.0, 21, .6))
	end(3.3)
func churroking1() -> void: # 기름이 튄다
	pools(5, .95, 1.9, 6, 3.5)
	end(1.2)
func churroking2() -> void: # 불 뿜기
	for i in 3: f.then(.35 + i * .4, func(): fan(5, 8.5, .22, (i - 1) * .2))
	end(1.6)
func oven0() -> void: # 불길이 부채처럼 쓸고 지나간다
	var g := f.look().angle()
	for i in 4: slice(g + (i - 1.5) * .55 * f.side, .58, 7.5, .75 + i * .24)
	f.side = -f.side
	end(1.8)
func oven1() -> void: # 갓 구운 톡톡 폭탄
	if a.foes.size() < 26:
		a.fx.text(f.p, "다 구웠다!", Color("ffc060"), 44, 4.4)
		for i in 3:
			var g := a.spawn("popping", a.fit(f.p + n.rotated((i - 1) * .9) * 2.8, .5))
			g.kid = true
			g.born = .4
	end(.9)
func oven2() -> void: # 화덕 바닥이 달아오른다
	ring(f.p, 2.6, 6.0, 1.1)
	f.then(.5, func(): fan(8, 6.5, TAU / 8))
	end(1.5)
func stargazer0() -> void: # 별자리를 잇는 선이 차례로 터진다
	var q: Vector2 = a.fit(a.hero.p + Vector2.from_angle(randf() * TAU) * 4.5, .6)
	for i in 5:
		var g: Vector2 = a.fit(a.hero.p + (a.hero.p - q).rotated(randf_range(-.6, .6)).normalized() * randf_range(3.5, 5.5), .6)
		a.fx.star(q, Color("ffe070"), 1.3, 1.0 + i * .2)
		if q.distance_to(g) > 1: bar(q, (g - q).normalized(), q.distance_to(g), 1.1, 1.0 + i * .22)
		q = g
	end(2.1)
func stargazer1() -> void: # 사라졌다 나타나며 별을 흩뿌린다
	a.fx.puff(f.p, Color("c8b4f8"), 10, 1.0)
	f.p = a.fit(a.hero.p + Vector2.from_angle(randf() * TAU) * 6, f.r)
	f.was = f.p
	a.fx.puff(f.p, Color("c8b4f8"), 10, 1.0)
	a.sfx.play("dash", 1.5)
	f.then(.55, func(): gapwave(16, 7, 2))
	end(1.1)
func stargazer2() -> void: # 별똥별 세 줄기
	var g := f.look().angle()
	for j in 3: for i in 4: spot(f.p + Vector2.from_angle(g + (j - 1) * .5) * (2.6 + i * 2.5), 1.25, .8 + i * .2)
	end(1.7)
func drum0() -> void: # 둥! 둥! 둥! 북소리가 퍼진다
	for i in 3: f.then(i * .75, func():
		f.hop = .2
		a.fx.text(f.p, "둥!", Color("ffe070"), 44, 4)
		gapwave(14, 7.5, 2))
	end(2.2)
func drum1() -> void: # 번개 부르기
	for i in 6: spot(a.hero.p + (Vector2.from_angle(i * 2.4) * (1.4 + i * .8) if i else Vector2.ZERO), 1.6, .9 + i * .12, {"bolt": true})
	end(1.6)
func drum2() -> void: # 번갈아 울리는 여덟 조각
	var g := f.look().angle()
	for i in 8: slice(g + TAU * i / 8, TAU / 8, 8.0, .9 + .6 * (i % 2))
	end(1.9)
func toadking0() -> void: # 세 번 뛰어내린다. 내려앉을 때마다 물결이 퍼진다
	for i in 3: f.then(i * 1.05, func():
		var g: Vector2 = a.fit(a.hero.p, f.r)
		spot(g, 2.6, .9)
		f.then(.46, func(): f.bound(g, .42 / f.fast()))
		f.then(.94, func(): f.radial(8, 6.5, randf())))
	end(3.5)
func toadking1() -> void: # 길게 뻗는 혀
	for i in 3: f.then(i * .6, func(): bar(f.p, f.look(), 11, 1.3, .75))
	end(2.3)
func toadking2() -> void: # 꺼억: 튕기는 푸딩 방울
	a.fx.text(f.p, "꺼억!", Color("ffd870"), 44, 4)
	for i in 2: f.then(.5 + i * .7, func(): fan(4, 7.5, .5, (i - .5) * .25, {"r": .5, "bounce": 2, "life": 3.2}))
	end(1.9)
func moose0() -> void: # 뿔 돌진, 멈춘 자리에서 얼음 조각
	rush(15, 2.4, 20, .8)
	f.then(1.7, func(): gapwave(16, 7, 2))
	end(2.7)
func moose1() -> void: # 빙하 도끼: 왼쪽, 오른쪽, 그리고 한 바퀴
	var g := f.look().angle()
	for i in 2: slice(g + (i * 2 - 1) * .8 * f.side, 1.7, 5.6, .7 + i * .5)
	ring(f.p, 0, 4.6, 1.9)
	end(2.5)
func moose2() -> void: # 발을 구르면 고드름이 줄지어 솟는다
	var g := f.look().angle()
	for j in 5: for i in 4: spot(f.p + Vector2.from_angle(g + TAU * j / 5) * (2.4 + i * 2.1), 1.15, .75 + i * .18)
	end(1.8)
func scorpion0() -> void: # 꼬리로 발밑을 찌른다. 찌른 자리가 끓는다
	for i in 5: f.then(i * .42, func(): spot(a.hero.p, 1.35, .8, {"pool": 2.6}))
	end(3.1)
func scorpion1() -> void: # 집게, 집게, 꼬리
	for i in 2: f.then(i * .6, func(): f.cleave(f.r + 2.8, 1.8, .55))
	f.then(1.2, func(): bar(f.p, f.look(), 10, 1.6, .75))
	end(2.3)
func scorpion2() -> void: # 모래 속으로 파고들었다가 솟구친다
	a.fx.puff(f.p, Color("e0b070"), 12, 1.2)
	var g: Vector2 = a.fit(a.hero.p, f.r)
	f.under = 1.1
	spot(g, 2.8, 1.1)
	f.then(.9, func():
		f.p = g
		f.was = g)
	f.then(1.15, func():
		f.under = 0.0
		f.radial(10, 7, randf()))
	end(2.0)
func griffin0() -> void: # 두 번 덮치고, 날아든 자리에 깃털이 퍼진다
	for i in 2: f.then(i * 1.35, func():
		rush(13, 2.2, 24, .7)
		f.then(1.25, func(): f.radial(9, 6.5, randf())))
	end(3.1)
func griffin1() -> void: # 깃털 부채 세 번
	for i in 3: f.then(.35 + i * .42, func(): fan(5 + i % 2, 9.5, .2))
	end(1.9)
func griffin2() -> void: # 날갯짓: 밀어내며 고리가 안에서 밖으로
	a.fx.text(f.p, "휘이잉!", Color("ffd8f0"), 44, 4)
	blow(11, 2.6, 1.3)
	rings(3, 2.5, .85, .4)
	end(2.1)
