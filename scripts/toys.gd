class_name Toys
extends RefCounted
# 싸우는 방에 놓이는 장치 여덟 가지. 때리거나 밟거나 옆에 서면 듣는다. 모두 주인공 편이고, 다칠 수 있는 것은 터지는 통뿐이다
const KIND := { # 자리 차지, 뽑힐 무게, 처음 보면 띄우는 말
	"mine": [.6, 22, "톡톡캔디 통: 치면 곧 터집니다. 적을 모아 놓고 치고 피하세요"],
	"pad": [0.0, 18, "젤리 발판: 밟으면 튀어 올라 적을 깔아뭉갭니다"],
	"bell": [.8, 14, "주방 종: 치면 적들 머리 위로 별사탕이 쏟아집니다"],
	"spin": [.6, 14, "막대사탕 풍차: 치면 빙글빙글 돌며 적을 날려 버립니다"],
	"belt": [0.0, 10, "쿠키 컨베이어: 위에 있으면 떠밀려 갑니다"],
	"curse": [.9, 9, "저주받은 상자: 옆에 서 있으면 열립니다. 정예가 나오지만 상도 커집니다"],
	"bush": [.8, 14, "딸기 덤불: 치면 생명력을 채워 줄 딸기가 나옵니다"],
	"pig": [.8, 7, "황금 돼지 저금통: 때릴수록 금화가 쏟아집니다"],
	"ore": [.8, 0, "강화석 바위: 몇 번 치면 깨지며 강화석이 나옵니다"],
}
const ARM := 4.8     # 풍차 팔의 길이
const BELT := Vector2(5.5, 1.3) # 컨베이어의 반 크기
const ORES := 6       # 광산의 바위 수
const ORE := 4        # 이만큼 치면 깨진다
var a: Arena
var list := []       # {k 종류, p 자리, t 남은 시간, n 센 것, x 흔들림, dir}
static var force := [] # 시험용

func _init(ar: Arena) -> void: a = ar
func clear() -> void: list.clear()

func set_up(rng: RandomNumberGenerator, kind: String) -> void:
	if force == ["none"]: return
	if kind == "quarry": # 광산: 바위 여섯 덩이
		for i in ORES:
			var q := place(rng, "ore")
			if q != Vector2.INF: add("ore", q, rng)
		return
	var w := {}
	for k in KIND: if KIND[k][1]: w[k] = KIND[k][1]
	if kind == "elite" or kind == "thief": w.erase("curse")
	if kind == "horde": for k in ["curse", "pig", "belt"]: w.erase(k)
	if kind == "rush": for k in ["curse", "pig"]: w.erase(k)
	if kind == "hold" or kind == "trap": for k in ["curse", "pig"]: w.erase(k)
	var l: Array = force.duplicate()
	while l.size() < (2 if kind in ["fight", "elite", "hold"] else 1) + int(rng.randf() < .4) and not force:
		var x: float = rng.randf() * w.values().reduce(func(m, n): return m + n, 0)
		for k in w:
			x -= w[k]
			if x < 0:
				l.append(k)
				w.erase(k)
				break
	for k in l:
		for i in {"mine": rng.randi_range(2, 4), "pad": 2, "bush": rng.randi_range(1, 2)}.get(k, 1):
			var q := place(rng, k)
			if q != Vector2.INF: add(k, q, rng)
func add(k: String, q: Vector2, rng: RandomNumberGenerator) -> void:
	list.append({"k": k, "p": q, "t": 0.0, "n": 0, "x": 0.0, "wait": 0.0, "dir": Vector2(1 if rng.randf() < .5 else -1, 0), "spin": rng.randf() * TAU})
	if KIND[k][0] > 0: a.rocks.append([q, KIND[k][0], ""])
func place(rng: RandomNumberGenerator, k: String) -> Vector2:
	var need: float = 2.8 if KIND[k][0] > 0 else 1.6 # 벽과 장치 사이로 큰 몬스터도 지나간다
	for i in 60:
		var q := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * a.half
		if a.plan.deep(q) < need or q.distance_to(a.plan.into) < 5 or q.distance_to(a.plan.top(a.plan.out)) < 6: continue
		if a.rocks.any(func(o): return o[0].distance_to(q) < o[1] + maxf(2.4, KIND[k][0] + 2.5)) or list.any(func(o): return o.p.distance_to(q) < 4.5): continue
		if k == "belt" and not [-1.0, -.5, 0.0, .5, 1.0].all(func(u): return a.plan.deep(q + Vector2(u * BELT.x, 0)) > BELT.y and not a.rocks.any(func(o): return o[0].distance_to(q + Vector2(u * BELT.x, 0)) < o[1] + 1.8)): continue
		return q
	return Vector2.INF
func gone(o: Dictionary) -> void: # 다 쓴 장치를 치운다
	list.erase(o)
	a.rocks = a.rocks.filter(func(r): return r[2] != "" or r[0] != o.p)

func poke(q: Vector2, r: float) -> void: # 주인공의 공격이 닿았다
	for o in list.duplicate():
		if KIND[o.k][0] <= 0 or o.wait > 0 or o.p.distance_to(q) > r + KIND[o.k][0] + .2: continue
		o.wait = .14
		o.x = .2
		match o.k:
			"mine": if o.n == 0: light(o)
			"bell": if o.t <= 0: ring(o)
			"spin": if o.t <= 0:
				o.t = 6.0
				a.sfx.play("gate", 1.5)
				a.fx.text(o.p, "빙글빙글!", Color("ffb0d8"), 36, 2.6)
			"bush": if o.n == 0:
				o.n = 1
				a.put({"snack": .08}, o.p, 2.0)
				a.fx.burst(o.p, Color("6cd070"), 14, 7)
				a.sfx.play("crack", 1.4)
			"pig": oink(o)
			"ore": dig(o)
func light(o: Dictionary) -> void: # 심지에 불이 붙었다
	o.n = 1
	var q: Vector2 = o.p
	a.zone({"p": q, "r": 3.3, "t": .8, "dmg": 9.0 * D.dmg(a.v.run), "boom": true})
	a.sfx.play("tap", .6)
	a.later(.8, func():
		if o not in list: return
		gone(o)
		a.fx.disc(q, 3.4, Color("ffe070"), .3)
		a.fx.ring(q, 4.2, Color("ff8ac0"), .4)
		a.fx.candy(q, 40, 13)
		a.fx.jolt(.6)
		a.sfx.play("boom", 1.2)
		a.strike(q, 3.4, 4.5, {"sec": true, "push": 12})) # 옆의 통에도 불이 옮는다
func ring(o: Dictionary) -> void:
	o.t = 15.0
	a.sfx.play("clear", 1.3)
	a.fx.ring(o.p, 6, Color("ffe070"), .6)
	a.fx.text(o.p, "댕~", Color("ffe070"), 48, 2.4)
	var l := a.foes.filter(func(f): return not f.gone())
	l.shuffle()
	for i in mini(7, l.size()): a.falls.append([l[i].p, .4 + i * .13])
func oink(o: Dictionary) -> void:
	o.n += 1
	var g: float = D.rich(a.v.run) * (1.0 + a.hero.st.gold / 100.0)
	a.put({"gold": roundi(randf_range(2, 5) * g)}, o.p, 2.6)
	a.sfx.play("coin", .8 + o.n * .05)
	a.fx.burst(o.p, Color("ffd23f"), 6, 7)
	if o.n < 12: return
	gone(o)
	for i in 8: a.put({"gold": roundi(randf_range(4, 8) * g)}, o.p, 4)
	if randf() < .35: a.put({"it": a.v.drop("elite")}, o.p, 2.5)
	a.fx.candy(o.p, 40, 12)
	a.fx.text(o.p, "와장창!", Color("ffd23f"), 48, 2.4)
	a.fx.jolt(.4)
	a.sfx.play("rare")
func dig(o: Dictionary) -> void: # 바위를 캔다
	o.n += 1
	a.sfx.play("forge", 1.2 + o.n * .12)
	a.fx.burst(o.p, Color("8ad0ff"), 8, 8)
	if o.n < ORE: return
	gone(o)
	a.pebbles(1 + D.stones("elite", a.v.run), o.p, 2.0)
	a.fx.ring(o.p, 2.6, Color("bfe8ff"), .35)
	a.fx.burst(o.p, Color("6cb4ff"), 26, 11)
	a.fx.jolt(.25)
	a.sfx.play("crack", 1.2)
func open(o: Dictionary) -> void: # 저주받은 상자: 정예가 튀어나온다. 다 잡으면 장비와 좋은 유물
	o.n = 1
	a.prize = true
	var f: Array = D.here(a.v.run).foes
	for i in 6:
		var q := a.fit(o.p + Vector2.from_angle(i * TAU / 6) * 3.2, .8)
		a.spawn(Run.elite(D.here(a.v.run), a.v.run, a.v.rng) if i == 0 else f[randi() % 2], q, i == 0)
		a.fx.puff(q, Color("b8a0f8"), 4, .7)
	a.fx.ring(o.p, 5, Color("9cf060"), .6)
	a.fx.text(o.p, "저주가 깨어났다!", Color("b8ff80"), 44, 2.8)
	a.fx.jolt(.6)
	a.sfx.play("roar", 1.4)

func tick(dt: float) -> void:
	var h := a.hero
	if h.dead: return
	for o in list.duplicate():
		o.x = maxf(0, o.x - dt)
		o.wait = maxf(0, o.wait - dt)
		o.t = maxf(0, o.t - dt)
		var d: float = h.p.distance_to(o.p)
		if d < 5 and a.live and not o.has("told"):
			o.told = true
			var key := "toy_" + str(o.k)
			if int(a.v.save.n.get(key, 0)) < 2:
				a.v.count(key)
				a.hint = [KIND[o.k][2], 3.6]
		match o.k:
			"pad":
				if o.t <= 0 and d < 1.15 and not h.hop and a.live:
					o.t = 1.2
					var dir: Vector2 = h.dash_dir if h.dash > 0 else a.pad.move.normalized() if a.pad.move.length() > .2 else h.face
					h.leap(dir)
					a.sfx.play("dash", .6)
					a.fx.ring(o.p, 2, Color("a8ffd4"), .3)
			"spin":
				if o.t <= 0: continue
				o.spin += dt * 5.5
				o.n -= 1
				if o.n > 0: continue
				o.n = 8
				a.strike_line(o.p, Vector2.from_angle(o.spin), ARM, 1.7, .8, {"sec": true, "mute": true, "push": 9})
			"belt":
				for f in [h] + a.foes:
					if f is Foe and (f.gone() or f.boss or f.kind == "nest" or f.under > 0) or f == h and h.hop: continue
					var q: Vector2 = f.p - o.p
					if absf(q.x) < BELT.x and absf(q.y) < BELT.y: f.p += o.dir * dt * 3.4
			"curse":
				if o.n: continue
				o.t = 0
				o.gauge = clampf(o.get("gauge", 0.0) + (dt if d < 2.0 and a.live else -dt * 2), 0, 1)
				if o.gauge >= 1: open(o)

const GLOW := Color("ffd84a")
static func fresh(o: Dictionary) -> bool: return o.k != "belt" and (o.k in ["pig", "ore"] or o.n == 0 and o.k in ["mine", "curse", "bush"] or o.k in ["bell", "spin", "pad"] and o.t <= 0) # 지금 쓸 수 있는가
func mark(c: CanvasItem, o: Dictionary) -> void: # 쓸 수 있는 장치는 발밑의 금빛 고리가 돈다. 그냥 장애물에는 없다
	if not fresh(o): return
	var q: Vector2 = o.p * Art.U + Vector2(0, -2)
	var z := 30.0 + sin(a.clock * 3.2 + o.p.x) * 2
	c.draw_set_transform(q, 0, Vector2(1, .62))
	c.draw_circle(Vector2.ZERO, z, Color(GLOW, .2))
	for i in 4:
		var w: float = a.clock * .9 + i * TAU / 4
		c.draw_arc(Vector2.ZERO, z, w, w + 1.1, 10, Arena.INK_, 7)
		c.draw_arc(Vector2.ZERO, z, w + .05, w + 1.05, 10, GLOW, 4)
	c.draw_set_transform(Vector2.ZERO)
func point(c: CanvasItem, o: Dictionary) -> void: # 머리 위에서 까딱이는 화살표
	if not fresh(o): return
	var high: float = {"mine": 38, "bell": 54, "spin": 52, "curse": 46, "bush": 42, "pig": 46, "pad": 26, "ore": 44}[o.k]
	var q: Vector2 = (o.p * Art.U + Vector2(0, -high - absf(sin(a.clock * 3.6 + o.p.x)) * 6)).round()
	c.draw_colored_polygon(PackedVector2Array([q + Vector2(-11, -12), q + Vector2(11, -12), q + Vector2(0, 5)]), Arena.INK_)
	c.draw_colored_polygon(PackedVector2Array([q + Vector2(-7, -10), q + Vector2(7, -10), q + Vector2(0, 1)]), GLOW)
func floor_(c: CanvasItem) -> void: # 바닥에 붙은 것
	for o in list: mark(c, o)
	for o in list:
		var q: Vector2 = o.p * Art.U
		match o.k:
			"belt":
				var z := BELT * Art.U
				c.draw_rect(Rect2(q - z - Vector2(3, 3), z * 2 + Vector2(6, 8)), Arena.INK_)
				c.draw_rect(Rect2(q - z - Vector2(2, 2), z * 2 + Vector2(4, 4)), Color("c88850"))
				c.draw_rect(Rect2(q - z, z * 2), Color("8a5a48"))
				for i in 11: # 흐르는 화살표
					var x := fposmod(i * 16.0 + a.clock * 54 * o.dir.x, 176.0) - z.x
					if x < -z.x + 6 or x > z.x - 6: continue
					var e: Vector2 = q + Vector2(x, 0)
					c.draw_polyline(PackedVector2Array([e + Vector2(-5 * o.dir.x, -11), e + Vector2(3 * o.dir.x, 0), e + Vector2(-5 * o.dir.x, 11)]), Color("ffe0a0"), 3)
			"pad":
				Art.put(c, "toy_pad_x" if o.t > .9 else "toy_pad", q + Vector2(0, 6))
				point(c, o)
			"curse": if o.get("gauge", 0.0) > 0 and o.n == 0: c.draw_arc(q, 27, -PI / 2, -PI / 2 + TAU * o.gauge, 32, Color("b8ff80"), 4)
func draw(c: CanvasItem, o: Dictionary) -> void:
	var q: Vector2 = o.p * Art.U + Vector2(sin(o.x * 60) * 2 if o.x > 0 else 0.0, 0)
	if o.k in ["pad", "belt"]: return
	Art.put(c, "shade", o.p * Art.U, Vector2.ONE * 1.5, 0, Color(.2, .05, .25, .26))
	match o.k:
		"mine": Art.put(c, "toy_mine_x" if o.n and int(a.clock * 16) % 2 else "toy_mine", q, Vector2.ONE * (1.1 if o.n else 1.0))
		"bell": Art.put(c, "toy_bell", q, Vector2.ONE, 0, Color.WHITE if o.t <= 0 else Color(.6, .55, .65))
		"spin":
			Art.put(c, "toy_post", q)
			Art.put(c, "toy_arm", q - Vector2(0, 20), Vector2.ONE, o.spin)
		"curse": Art.put(c, "toy_curse_x" if o.n else "toy_curse", q + Vector2(0, -absf(sin(a.clock * 5)) * 2 if o.n == 0 else 0.0))
		"bush": Art.put(c, "toy_bush_x" if o.n else "toy_bush", q)
		"ore":
			Art.put(c, "toy_ore_x" if o.n * 2 >= ORE else "toy_ore", q)
			if fmod(a.clock * .7 + o.p.x, 1.6) < .3: Art.put(c, "spark", q + Vector2(6 - fmod(o.p.y * 7, 12), -20), Vector2.ONE * .9, a.clock * 4, Color("e0f6ff"))
		"pig": Art.put(c, "toy_pig", q, Vector2(1, 1 + .03 * sin(a.clock * 6)))
	point(c, o)
