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
var phase := 0        # 보스의 모습: 0, 1, 2
var moves := 0        # 마지막 모습이 된 뒤 공격한 횟수
var finale: Finale
var turn_t := 0.0     # 다음 모습으로 바뀌는 중. 다치지 않는다
func floor_() -> float: return top * D.TURN[phase] if boss and phase < D.TURN.size() else 0.0 # 아무리 세게 맞아도 여기서 멈추고 모습을 바꾼다
func due() -> bool: return boss and phase < D.TURN.size() and hp <= floor_() + top * .0001 # 이제 바뀔 차례다
var swing := 0.0
var haste := 1.0      # 생명력이 줄수록 빨라지는 보스
var bounce := 0       # 이번 돌진에서 벽에 튕기는 횟수
var burst := 0        # 튕길 때 뿜는 탄의 수
var crash := false    # 벽에 부딪히면 어지러워하는 돌진
var brawl: Brawl      # 지역마다 더 사는 보스들의 공격
var big := 1.0       # 그림 배율
var was := Vector2.ZERO
var pace := 0.0
var clock := randf() * 9
var hop := 0.0       # 공격 직후 몸을 내미는 시간
var last_d := Vector2.ZERO # 마지막에 맞은 방향과 세기
var last_m := 0.0
const JAM := {"dummy": "f0d890", "frog": "f8c850", "shroom": "e8505c", "seal": "e8f0ff", "flake": "a8dcff", "crab": "f0a040", "candle": "ffb060", "brolly": "b480f0", "mouse": "ffe08a", "toadking": "e8a83c", "moose": "a8ecff", "scorpion": "ffc24a", "griffin": "ffb0d8", "ant": "c06a44", "bee": "ffd030", "sprout": "f04868", "snail": "ffa8c4", "ice": "bcecff", "mirror": "d4c8ff", "igloo": "eafaff", "bat": "94a8f4", "chili": "ff6a3c", "smore": "fff0e0", "churro": "e0943c", "volcano": "ff8a2c", "halo": "eee6ff", "teddy": "7cc8fa", "wind": "fff2c8", "ufo": "c8b4f8",
	"antqueen": "d87c50", "honeybear": "ffc23c", "snowroll": "f4fcff", "blender": "a8e8ff", "churroking": "e89a3c", "oven": "ff8a2c", "stargazer": "b49af0", "drum": "ffe070", "nest": "e8b060", "thief": "ffd23f", "jelly": "ff4a70", "cookie": "c88848", "mallow": "ffd0dc", "donut": "ff86b0", "pop": "58b8ec", "cone": "9cf0d8", "macaron": "b888f4", "waffle": "e8ac4a", "choco": "7c4430", "popping": "ff5a4a", "espresso": "8a4a30", "brownie": "ff7a3c", "starlet": "ffe070", "bunny": "f0e4ff", "floaty": "c8b0ff", "thunder": "a8b8e8", "comet": "8cc8ff", "lamb": "e0f0ff", "moon": "f8f0d8", "whale": "a8c4ff", "night": "8a78e0", "cup": "ffd8ec", "roll": "f4c878", "boba": "c88c58", "mochi": "fff0f4", "wisp": "c87848", "fount": "7c4430", "fake": "c8f4ff", "mole": "a86a48", "gelato": "b8a0f8", "fondue": "ffb028", "cake": "ffb0c8", "sundae": "9cf0e0", "dragon": "ff8a3c",
	"pancake": "f0b050", "queenbee": "ffd030", "toast": "c8d0dc", "rex": "ff5a70", "snowman": "f0f8ff", "penguin": "5a78c8", "yeti": "b8e8ff", "harp": "a0d8ff", "golem": "8a5038", "pepper": "ff4a30", "train": "7a4630", "kraken": "8858b8", "eclair": "ffe060", "clown": "ff90c8", "genie": "70e0e8", "ballet": "ffb8d8"} # 터질 때 튀는 색

const NEAR := ["melee", "swarm", "split", "blink"] # 붙어서 때리는 것들
var under := 0.0      # 땅속에 있는 시간
var guard := 1.0     # 받는 피해 배율. 껍질에 숨으면 작아진다
var tail: Array = [] # 뒤따르는 마디의 자리
var trick: Tricks    # 막마다 더 사는 적들의 움직임
var dye := ""        # 색다른 잡몹
func paint(x: String) -> void:
	dye = x
	var o: Array = D.DYE[x]
	top *= o[1]
	hp = top
	big *= o[2]
	r *= o[2]
	speed *= o[3]
func nearest(q: Vector2) -> Vector2: # 마디까지 쳐서 가장 가까운 몸
	var best := p
	for g in tail: if g.distance_to(q) < best.distance_to(q): best = g
	return best
var scar := 0         # 이 적이 맞은 횟수
var primed := false   # 사탕 폭탄이 붙었다
var kid := false      # 갈라져 나온 작은 찰떡
func halve(f: Foe) -> void:
	kid = true
	top = f.top * .4
	hp = top
	dmg = f.dmg * .7
	r = f.r * .66
	big = f.big * .66
	speed *= 1.35
	born = .22
	cool = .7

func setup(ar: Arena, i: String, at: Vector2, is_elite := false) -> void:
	a = ar
	id = i
	p = at
	var tier: int = a.v.run.tier
	var act: int = a.v.run.act
	boss = D.BOSS.has(id)
	if boss:
		var b: Array = D.BOSS[id]
		top = b[0] * D.hp(a.v.run) * D.boss_hp(a.v.run) * (D.SKY_HP[act] if i in D.ACT[D.SKY].boss else 1.0)
		dmg = b[1] * D.dmg(a.v.run)
		speed = b[2]
		r = b[3]
		born = 1.6
		if not has_method(id + "0"): brawl = Brawl.new(self)
		cool = .6
	else:
		var f: Array = D.FOE[id]
		top = f[1] * D.hp(a.v.run) * D.MOB_HP
		dmg = f[2] * D.dmg(a.v.run) * D.MOB_DMG
		if a.v.run.kind == "horde": top *= D.HORDE_HP
		speed = f[3] * randf_range(.92, 1.08)
		r = f[4]
		kind = f[5]
		cool = randf_range(.3, 1.4)
		if is_elite:
			top *= D.ELITE_HP
			dmg *= D.ELITE_DMG
			r *= 1.35
			big = 1.5
			var l := D.ELITE.keys()
			l.shuffle()
			elite = l.slice(0, (2 if act > 0 else 1) + int(tier >= 6) + int(tier >= 15))
			if id in D.CHIEF: elite = elite.slice(0, maxi(1, elite.size() - 1)) # 제 기술이 있는 대신 덤은 하나 적다
			if "swift" in elite: speed *= 1.4
		if kind == "trick": trick = Tricks.new(self)
	hp = top
	home_ = at
	side = 1.0 if randf() < .5 else -1.0
	was = p

func nest(k: float) -> void: # 둥지: 제자리에서 새끼를 쏟아 낸다
	p = home_
	push = Vector2.ZERO
	cool -= k
	swing = 1.0 if cool < .4 else 0.0
	if cool > 0: return
	cool = 2.8 / fast()
	if a.foes.size() > 30: return
	hop = .2
	a.fx.puff(p, Color.WHITE, 6, 1.2)
	var at := (a.hero.p - p).angle()
	for i in 3:
		var g := a.spawn(D.here(a.v.run).small[randi() % 2], a.fit(p + Vector2.from_angle(at + (i - 1) * .8) * 2.0, .5))
		g.kid = true # 하늘에서 떨어지지 않고 둥지에서 튀어나온다
		g.born = .3
		g.cool = randf_range(.2, .7)
var home_ := Vector2.ZERO
var goal := Vector2.ZERO # 뛰어내릴 자리
var air := 0.0       # 공중에 떠 있는 시간
func gone() -> bool: return dead or born > 0 or under > 0
const PACE := [.97, .9] # 잡몹, 정예가 다음 공격을 준비하는 빠르기
func fast() -> float: return a.rate * haste * (1.0 if boss else PACE[1 if elite else 0]) * (1.4 if "swift" in elite else 1.0) * ([1.0, 1.2, 1.3][phase] if boss else 1.25 if raged else 1.0)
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
	turn_t = maxf(0, turn_t - dt)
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
		s -= 4.0 * maxf(0, 2.5 - a.plan.deep(q))
		if s > best:
			best = s
			go = d
	turn(go, minf(1, k * 9))
	move(face * speed * k, k)
	walk += speed * k * 2.6
	if cool <= 0:
		rest(.9)
		a.fx.text(p, "헥헥", Color("fff0b0"), 24, 1.6)

var road := Vector2.ZERO
var road_t := 0.0
func think(k: float) -> void:
	if kind == "thief": return flee(k)
	if kind == "nest": return nest(k)
	if trick: return trick.tick(k)
	var d := a.hero.p - p
	var l := d.length()
	var n := d / maxf(l, .01)
	cool -= k
	match mode:
		"move":
			turn(n, minf(1, k * 8))
			var far := kind in ["shoot", "cast", "fan", "heal", "mine", "march"]
			var go := n
			if far:
				go = n if l > 9 else -n if l < 5.5 else n.orthogonal() * side
				if l < 9 and randf() < k * .4: side = -side
			elif kind in NEAR and l < r + 3.2 and not a.token(self): # 차례가 아니면 빙 돌며 틈을 본다
				go = n.orthogonal() * side * .55 - n * (.5 if l < r + 2.2 else 0.0)
				if randf() < k * .5: side = -side
			elif l < r + 1.0: go = Vector2.ZERO
			if go == n: # 연못과 모퉁이를 돌아서 간다
				road_t -= k
				if road_t <= 0:
					road_t = randf_range(.12, .24)
					road = a.plan.way(p, a.hero.p)
				go = road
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
			var was_ := p
			move(dash_v * k, k)
			walk += k * 20
			if kind == "roll": # 벽에 부딪히면 튕긴다
				var got := p - was_
				var go_ := dash_v * k
				if absf(got.x - go_.x) > absf(go_.x) * .5 + .01: dash_v.x = -dash_v.x
				if absf(got.y - go_.y) > absf(go_.y) * .5 + .01: dash_v.y = -dash_v.y
				if got.distance_to(go_) > .05: a.sfx.play("hit", .6)
				face = dash_v.normalized()
				if bit and p.distance_to(a.hero.p) > r + 2.4: bit = false
			if not bit and p.distance_to(a.hero.p) < r + 1.0:
				bit = true
				a.hero.harm(dmg, p, a.who({"src": self}), "몸통 박치기")
				leech()
			if t <= 0:
				rest(.7 if kind != "roll" else 1.5)
				if kind == "roll": stun = 1.3 # 어지럽다
		"rest":
			t -= k
			swing = 0
			if t <= 0: mode = "move"

func rest(x: float) -> void:
	mode = "rest"
	t = x

const LATE := [.2, .14] # 잡몹과 정예는 치기 전에 이만큼 더 뜸을 들인다. 보고 피할 틈
func late() -> float: return 0.0 if boss else LATE[1 if elite else 0]
func wind(x: float) -> void:
	mode = "wind"
	t = x + late()

func start(l: float, n: Vector2) -> void:
	var f := fast()
	var e := late()
	match kind:
		"melee", "swarm", "split":
			if l > r + 1.5: return
			face = n
			var w := .66 if kind == "melee" else .56
			warn({"p": p, "r": r + 1.9, "arc": 1.7, "dir": n, "t": (w + e) / f, "swing": true})
			wind(w)
		"slam":
			if l > r + 2.6: return
			face = n
			warn({"p": p + n * 1.6, "r": 2.9, "t": (.95 + e) / f, "boom": true})
			wind(.95)
		"shoot":
			if l > 12: return
			face = n
			warn({"p": p, "line": 12.0, "w": .3, "dir": n, "t": (.65 + e) / f, "dmg": 0.0})
			wind(.65)
		"fan":
			if l > 11: return
			face = n
			wind(.7)
			a.fx.ring(p, r * 2, Color(.5, .9, 1, .9), .5)
		"cast":
			if l > 12: return
			face = n
			for i in (1 if id == "macaron" else 2 if a.v.run.act < 2 else 3): warn({"p": a.hero.p + (Vector2.from_angle(randf() * TAU) * randf_range(2.6, 4.2) if i else Vector2.ZERO), "r": 2.0, "t": (1.05 + e) / f, "boom": true, "spare": i > 0})
			wind(.8)
		"charge":
			if l > 10: return
			face = n
			warn({"p": p, "line": 9.5, "w": r * 2.2, "dir": n, "t": (.7 + e) / f, "dmg": 0.0})
			wind(.7)
		"heal": # 다친 친구가 있으면 낫게 하고, 없으면 한 발 쏜다
			var hurt_: Array = a.foes.filter(func(g): return g != self and not g.gone() and not g.boss and g.hp < g.top * .8 and g.p.distance_to(p) < 9)
			mend = hurt_[0] if hurt_ else null
			if mend:
				a.fx.ring(mend.p, 3.5, Color("60e080"), .9)
				a.fx.link(p, mend.p, Color("60e080"))
			else:
				if l > 12: return
				warn({"p": p, "line": 12.0, "w": .3, "dir": n, "t": (.75 + e) / f, "dmg": 0.0})
			face = n
			wind(.9)
		"roll":
			if l > 12: return
			face = n
			warn({"p": p, "line": 12.0, "w": r * 2.2, "dir": n, "t": (.8 + e) / f, "dmg": 0.0})
			wind(.8)
		"mine": # 제자리와 가려는 곳에 펄을 떨군다
			if l > 11: return
			if id != "boba": warn({"p": p, "r": 2.2, "t": (1.7 + e) / f, "boom": true, "own": true})
			warn({"p": a.fit(a.hero.p + a.pad.move * 2.6, .5), "r": 1.8, "t": (1.3 + e) / f, "boom": true, "own": true})
			wind(.4)
		"leap": # 뛰어올라 발밑을 찧는다
			if l > 8.5: return
			face = n
			goal = a.fit(a.hero.p + a.pad.move * 1.2, r)
			warn({"p": goal, "r": 2.1, "t": (.85 + e) / f, "boom": true, "own": true})
			wind(.4)
		"march": # 별이 줄지어 떨어지며 다가온다
			if l > 13: return
			face = n
			for i in (5 if a.v.run.act < 2 else 6): warn({"p": a.fit(p + n * (2.4 + i * 2.3), .5), "r": 1.5, "t": (.75 + i * .2 + e) / f, "boom": true, "spare": i > 0})
			wind(.9)
		"blink": # 사라졌다가 등 뒤에서
			if l > 10: return
			a.fx.puff(p, Color("f0b878"), 6)
			p = a.fit(a.hero.p - a.hero.face * 2.3, r)
			was = p
			a.fx.puff(p, Color("f0b878"), 6)
			a.sfx.play("dash", 1.5)
			face = (a.hero.p - p).normalized()
			warn({"p": p, "r": r + 2.3, "arc": 1.9, "dir": face, "t": (.62 + e) / f, "swing": true})
			wind(.62)
		"spray":
			if l > 16: return
			face = n
			a.fx.ring(p, r * 2.4, Color(1, .6, .3, .9), .7)
			for i in 3: warn({"p": p, "line": 11.0, "w": .64, "dir": n.rotated((i - 1) * .42), "t": (.9 + e) / f, "dmg": 0.0, "path": true})
			wind(.9)
		"bomb":
			if l > 2.0: return
			warn({"p": p, "r": 3.0, "t": (.75 + e) / f, "boom": true, "own": true})
			wind(.75)

func fire(n: Vector2) -> void:
	cool = randf_range(1.0, 2.0) / fast()
	swing = 0
	hop = .25
	match kind:
		"shoot": a.shot({"p": p + face * .8, "v": face * 13, "r": .3, "dmg": dmg, "life": 1.4, "mesh": "orb0", "src": self})
		"slam": pass # 예고한 바닥만 친다
		"fan":
			face = n
			for i in 3: a.shot({"p": p + n * .8, "v": n.rotated((i - 1) * .36) * 9, "r": .3, "dmg": dmg, "life": 1.6, "mesh": "orb0", "src": self})
		"charge":
			mode = "dash"
			t = .42
			bit = false
			dash_v = face * 21
			a.sfx.play("dash", .7)
			return
		"leap":
			mode = "dash"
			t = .45
			kid = true
			bit = true
			hop = .45
			air = .45
			dash_v = (goal - p) / .45
			return
		"heal":
			if is_instance_valid(mend) and not mend.dead:
				a.fx.disc(mend.p, 3.5, Color(.4, .9, .5, .7), .3)
				a.sfx.play("heal", 1.5)
				for g in a.foes:
					if g.gone() or g.boss or g.p.distance_to(mend.p) > 3.5 + g.r: continue
					g.hp = minf(g.top, g.hp + g.top * (.3 if not g.elite else .08))
					a.fx.text(g.p, "+", Color("60e080"), 40, 1.4)
				cool = 2.6 / fast()
			else: a.shot({"p": p + face * .8, "v": face * 11, "r": .3, "dmg": dmg, "life": 1.5, "mesh": "orb0", "src": self})
			mend = null
		"roll":
			mode = "dash"
			t = 2.1
			bit = false
			dash_v = face * 15
			a.sfx.play("dash", .6)
			return
		"blink": cool += .8
		"spray":
			for i in 3: a.shot({"p": p, "v": face.rotated((i - 1) * .42) * 7, "r": .3, "dmg": dmg, "life": 2.0, "mesh": "orb0", "src": self})
			a.sfx.play("cast", .8)
			cool += .7
		"bomb":
			a.kill(self, true)
			return
	rest(.45)

var mend: Foe = null # 낫게 할 친구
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
	if due():
		raged = true
		phase += 1
		moves = 0
		turn_t = D.TURN_T
		plan.clear()
		if under > 0: rise()
		a.calm(self)
		busy = D.TURN_T * fast()
		mode = "move"
		air = 0
		a.fx.ring(p, 9, Color(1, .85, .35, 1) if phase == 1 else Color(1, .4, .45, 1), .8)
		a.fx.ring(p, 14, Color(1, 1, .9, .8), 1.1)
		a.fx.candy(p, 60, 14)
		a.fx.jolt(1.0)
		a.slowmo = maxf(a.slowmo, .25)
		a.sfx.play("roar", 1.0 if phase == 1 else .8)
		a.fx.text(p, "두 번째 모습!" if phase == 1 else "마지막 모습!", Color("ffd040") if phase == 1 else Color("ff7a6a"), 70, r * 3.4)
		if phase == 2: finale = Finale.new(self)
		if id == "dragon" and phase == 1: r *= 1.1
		if phase == 1 and a.v.run.tier >= 7: # 부하를 부른다
			for i in 6: a.spawn(D.here(a.v.run).small[i % 2], a.fit(p + Vector2.from_angle(TAU * i / 6) * 4.5, .5))
	if mode == "dash":
		t -= k
		var from := p
		move(dash_v * k, k)
		if crash or bounce > 0: wall(p - from, dash_v * k)
		if not bit and p.distance_to(a.hero.p) < r + 1.0:
			bit = true
			a.hero.harm(dmg, p, a.who({"src": self}), "몸통 박치기")
		if t <= 0:
			mode = "move"
			crash = false
			bounce = 0
		return
	if under > 0: # 땅속에서 따라온다
		under -= k
		p = a.fit(p.move_toward(a.hero.p, 9.0 * k), .5)
		if randf() < k * 14: a.fx.puff(p, Color("c89068"), 2, .5)
		if under <= 0: rise()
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
	if id == "night": n = 6 if raged else 5
	var i := randi() % n
	if i == last: i = (i + 1) % n
	last = i
	swing = 1
	moves += 1
	if finale and moves % 3 == 1: finale.go() # 마지막 모습이 되면 곧바로, 그 뒤로는 세 번에 한 번
	elif brawl: brawl.call("%s%d" % [id, i])
	else: call("%s%d" % [id, i])
	cool = [.9, .6, .5][phase]

func wall(got: Vector2, go: Vector2) -> void: # 돌진하다 벽에 닿았다
	if got.distance_to(go) < go.length() * .4 or t <= 0: return
	a.fx.jolt(.35)
	a.fx.puff(p, Color.WHITE, 6, 1.0)
	a.sfx.play("slam", 1.2)
	if crash: # 머리를 찧었다
		crash = false
		mode = "move"
		t = 0
		plan.clear()
		busy = .4
		stun = 2.0
		a.fx.text(p, "쿵! 어질어질", Color("ffe070"), 54, r * 3.4)
		return
	bounce -= 1
	if absf(got.x) < absf(go.x) * .6: dash_v.x = -dash_v.x
	if absf(got.y) < absf(go.y) * .6: dash_v.y = -dash_v.y
	face = dash_v.normalized()
	bit = false
	if burst: radial(burst, 6.5, randf())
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
# 탄이 날아갈 길을 바닥에 먼저 보여 주고, 그 길로만 쏜다
func volley(dirs: Array, v: float, x := .8, o := {}, at := []) -> void: # at: 한 자리에서 나가지 않을 때 저마다의 자리
	var s := {"p": p, "r": .32, "dmg": dmg * .75, "life": 3.0, "mesh": "orb0", "src": self}
	s.merge(o, true)
	for i in dirs.size(): warn({"p": at[i] if at else s.p, "line": minf(15, v * s.life) if not at else v * s.life, "w": s.r * 2, "dir": dirs[i], "t": x / fast(), "dmg": 0.0, "path": true})
	then(x, func():
		for i in dirs.size():
			var b := s.duplicate()
			b.v = dirs[i] * v
			if at: b.p = at[i]
			a.shot(b)
		a.sfx.play("cast", randf_range(.95, 1.1)))
	busy = maxf(busy, (x + .3) / fast())
static func around(n: int, b: float) -> Array: return range(n).map(func(i): return Vector2.from_angle(b + TAU * i / n))
static func spread(n: int, b: float, wide: float) -> Array: return range(n).map(func(i): return Vector2.from_angle(b + (i - (n - 1) / 2.0) * wide))
func radial(n: int, v: float, off := 0.0) -> void: # 사방으로. 보스만 쏘고, 정예는 둘레의 땅을 친다
	if not boss: return warn({"p": p, "r": 3.6, "t": (.85 + late()) / fast(), "boom": true})
	volley(around(mini(n, 8), (a.hero.p - p).angle() + off), v)
func spin(waves: int, arms: int, turn_: float, v: float, x := .25, gap := .8) -> void: # 소용돌이: 한 번 쏠 때마다 길이 조금씩 돈다
	var b := (a.hero.p - p).angle()
	for i in waves: then(x + i * gap, func(): volley(around(arms, b + i * turn_), v, .75))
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
	for i in 3: then(.1 + i * .85, func(): radial(8, 7.5, i * PI / 8))
	busy = 2.9 / fast()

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
	for i in 3: then(.1 + i * .8, func(): radial(8, 8.5, i * PI / 8))
	busy = 2.8 / fast()
func sundae3() -> void: # 십자 숟가락
	for j in 2: then(j * .85, func():
		for i in 4: warn({"p": p, "line": 16.0, "w": 2.4, "dir": Vector2.from_angle(PI / 2 * i + PI / 4 * j), "t": .8 / fast(), "boom": i == 0}))
	busy = 2.2 / fast()
func sundae4() -> void: # (화나면) 얼음 고리
	warn({"p": p, "r": 14.0, "in": 4.0, "t": 1.3 / fast(), "boom": true})
	then(1.5, func(): cleave(5.0, TAU, .6))
	busy = 2.5 / fast()

func dragon0() -> void: # 나선 탄막
	var n := 5 if raged else 4
	spin(n, 7, .22, 8)
	busy = (1.1 + n * .8) / fast()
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

func rise() -> void:
	under = 0
	born = 0
	hop = .4
	a.fx.burst(p, Color("a86a48"), 26, 10)
	a.fx.puff(p, Color("e8c8a0"), 8, 1.4)
	a.fx.jolt(.4)
func dive() -> void:
	a.fx.burst(p, Color("a86a48"), 20, 8)
	a.fx.puff(p, Color("e8c8a0"), 8, 1.2)
	a.sfx.play("slam", 1.4)
	under = 99
	swing = 0

func mole0() -> void: # 땅속으로 들어가 발밑에서 솟구친다
	dive()
	for i in (4 if raged else 3): then(.9 + i * 1.35, func():
		var g: Vector2 = a.fit(a.hero.p, r)
		warn({"p": g, "r": 3.3, "t": .75 / fast(), "boom": true})
		then(.74, func():
			p = g
			was = p
			rise()
			if i < (3 if raged else 2): then(.3, dive)
			else: radial(8, 7.0)))
	busy = (.9 + (4 if raged else 3) * 1.35 + .5) / fast()
func mole1() -> void: # 타르트 조각 던지기
	for i in 4: then(.1 + i * .6, func():
		var b := look().angle()
		hop = .2
		volley(spread(6 - i % 2, b, .24), 8.5, .55))
	busy = 2.3 / fast()
func mole2() -> void: # 할퀴며 다가온다
	for i in 4: then(i * .62, func():
		if i: lunge(13, .14)
		then(.15 if i else 0.0, func(): cleave(5.0, 2.1, .42)))
	busy = 3.1 / fast()
func mole3() -> void: # 땅굴이 줄지어 무너진다
	var up := randf() < .5
	for j in 2: then(j * 1.1, func():
		var o := randf_range(-2, 2)
		for i in 5:
			var x: float = o + (i - 2) * 6.4
			var lie := up == (j == 0)
			if lie and absf(x * .62) > a.half.y: continue
			warn({"p": Vector2(-a.half.x, x * .62) if lie else Vector2(x, -a.half.y), "line": (a.half.x if lie else a.half.y) * 2, "w": 2.5, "dir": Vector2.RIGHT if lie else Vector2.DOWN, "t": 1.0 / fast(), "boom": i == 0}))
	busy = 2.6 / fast()
func mole4() -> void: # (화나면) 구르미를 부르고 땅울림
	a.sfx.play("roar", 1.2)
	call_up("roll", 2)
	for i in 3: warn({"p": p, "r": 3.4 * (i + 1), "in": 3.4 * i, "t": (1.0 + (2 - i) * .42) / fast(), "boom": true})
	busy = 2.5 / fast()

func hopto(rr: float) -> void: # 연기와 함께 다른 자리로
	a.fx.puff(p, Color("d8c0ff"), 8, 1.2)
	a.fx.candy(p, 10, 7)
	for i in 8:
		var q: Vector2 = a.fit(a.hero.p + Vector2.from_angle(randf() * TAU) * rr, r)
		if q.distance_to(a.hero.p) > rr * .7:
			p = q
			break
	was = p
	a.fx.puff(p, Color("d8c0ff"), 8, 1.2)
	a.sfx.play("dash", 1.4)
	look()
func gelato0() -> void: # 사라졌다 나타나며 카드를 뿌린다
	for i in (5 if raged else 4): then(i * .72, func():
		hopto(6.5)
		swing = 1
		volley(spread(5, face.angle(), .26), 10, .5)
		then(.5, func(): hop = .25))
	busy = (.3 + (5 if raged else 4) * .72 + .5) / fast()
func gelato1() -> void: # 허상 셋. 진짜는 하나
	for f in a.foes: if f.id == "fake": return gelato0()
	a.sfx.play("roar", 1.8)
	a.fx.text(p, "진짜는 누굴까?", Color("e8d8ff"), 50, 5)
	for i in 3: a.spawn("fake", a.fit(a.hero.p + Vector2.from_angle(TAU * (i + randf() * .5) / 4) * 7, 1)).born = .3
	hopto(7)
	then(.5, func(): radial(10, 6.5))
	busy = 1.4 / fast()
func gelato2() -> void: # 돌아가는 얼음 빛줄기
	var b := look().angle() + .6
	var s := 1 if randf() < .5 else -1
	for i in 12: then(i * .15, func(): for j in 3: warn({"p": p, "line": 20.0, "w": 1.3, "dir": Vector2.from_angle(b + s * i * .17 + TAU * j / 3), "t": .75 / fast(), "boom": j == 0 and i % 3 == 0}))
	busy = 3.0 / fast()
func gelato3() -> void: # 둥글게 에워싸는 사탕. 빈틈으로 빠져나간다
	for k in 2: then(k * 1.15, func():
		var g: Vector2 = a.hero.p
		var gap := randi() % 10
		for i in 10: if i != gap and i != (gap + 1) % 10: warn({"p": g + Vector2.from_angle(TAU * i / 10) * 4.4, "r": 1.75, "t": .95 / fast(), "boom": i % 4 == 0})
		warn({"p": g, "r": 3.0, "t": 1.25 / fast(), "boom": true}))
	busy = 2.9 / fast()
func gelato4() -> void: # (화나면) 눈보라 쇼
	hopto(6)
	for i in 4: warn({"p": p, "r": 3.6 * (i + 1), "in": 3.6 * i, "t": (.9 + (i % 2) * .75) / fast(), "boom": i < 2})
	then(1.9, func(): radial(18, 7.5))
	busy = 2.6 / fast()

func fondue0() -> void: # 끓는 치즈를 던져 웅덩이를 만든다
	for i in 7: then(i * .16, func(): warn({"p": a.fit(a.hero.p + (Vector2.from_angle(randf() * TAU) * randf_range(3, 9) if i % 3 else Vector2.ZERO), .5), "r": 2.4, "t": 1.0 / fast(), "boom": true, "pool": 6.0}))
	busy = 2.4 / fast()
func fondue1() -> void: # 꼬치 세례: 위에서 아래로, 다시 옆으로
	for j in 3: then(j * .8, func():
		var o := randf_range(-1.5, 1.5)
		var lie := j == 1
		for i in 8:
			var x: float = o + (i - 3.5) * (4.9 if not lie else 3.6)
			if absf(x) > (a.half.y if lie else a.half.x): continue
			warn({"p": Vector2(-a.half.x, x) if lie else Vector2(x, -a.half.y), "line": (a.half.x if lie else a.half.y) * 2, "w": 1.6, "dir": Vector2.RIGHT if lie else Vector2.DOWN, "t": .95 / fast(), "boom": i == 0}))
	busy = 3.0 / fast()
func fondue2() -> void: # 국자 휘두르기
	cleave(6.6, 2.7, .75)
	then(1.0, func():
		lunge(12, .2)
		then(.22, func(): cleave(6.6, 2.7, .6)))
	then(1.9, func(): radial(14, 7.5, .2))
	busy = 2.6 / fast()
func fondue3() -> void: # 끓어넘치기: 안에서 밖으로
	for i in 4: warn({"p": p, "r": 3.6 * (i + 1), "in": 3.6 * i, "t": (.8 + i * .38) / fast(), "boom": true})
	then(1.0, func(): for i in 4: warn({"p": a.fit(p + Vector2.from_angle(TAU * i / 4 + randf()) * randf_range(6, 11), 1), "r": 2.3, "t": 1.0 / fast(), "pool": 6.0}))
	busy = 2.6 / fast()
func fondue4() -> void: # (화나면) 톡톡 폭탄과 치즈 소용돌이
	call_up("popping", 4)
	spin(3, 7, -.22, 7.5, .5)
	busy = 3.3 / fast()

func bound(q: Vector2, x := .45) -> void: # 뛰어올라 그 자리에 내려앉는다
	mode = "dash"
	bit = true
	t = x
	air = .45
	hop = x
	dash_v = (q - p) / x
	a.sfx.play("dash", .8)
func shelter(g: Vector2, rr: float, x: float) -> void: # 둥근 자리만 빼고 모두 위험하다
	warn({"p": g, "r": 44.0, "in": rr, "t": x / fast(), "boom": true})
	a.fx.ring(g, rr, Color("fff0a0"), x / fast())
func near_(rr: float) -> Vector2: # 주인공이 달려갈 만한 자리
	for i in 12:
		var q: Vector2 = a.fit((a.hero.p + Vector2.from_angle(randf() * TAU) * rr).clamp(-a.half + Vector2(3, 3), a.half - Vector2(3, 3)), 1)
		if q.distance_to(a.hero.p) > rr * .6: return q
	return a.hero.p

func moon0() -> void: # 떡방아: 세 번 뛰어 내려찍는다
	for i in (4 if raged else 3): then(i * 1.05, func():
		var g: Vector2 = a.fit(a.hero.p, r)
		look()
		swing = 1
		warn({"p": g, "r": 3.2, "t": .8 / fast(), "boom": true})
		then(.36, func(): bound(g, .44 / fast()))
		then(.82, func():
			swing = 0
			warn({"p": p, "r": 5.8, "in": 3.2, "t": .4 / fast(), "boom": true})))
	busy = (.4 + (4 if raged else 3) * 1.05) / fast()
func moon1() -> void: # 온 바닥이 붉어진다. 달빛 원 안으로
	a.sfx.play("roar", 1.4)
	for i in 2: then(i * 1.75, func(): shelter(near_(6.5), 3.4, 1.6))
	then(1.7, func(): radial(10, 6.5))
	busy = 3.6 / fast()
func moon2() -> void: # 찹쌀 반죽 던지기
	for i in 3: then(.3 + i * .6, func():
		hop = .2
		var b := look().angle()
		volley(spread(7 - i % 2, b, .23), 8.2, .6)
		rain(3, .9, 1.9, 6))
	busy = 2.4 / fast()
func moon3() -> void: # 달토끼 병사들과 절굿공이 휘두르기
	call_up("bunny", 3)
	cleave(6.0, 2.6, .8)
	then(1.0, func():
		lunge(12, .18)
		then(.2, func(): cleave(6.0, 2.6, .55)))
	then(2.0, func(): cleave(7.0, TAU, .8))
	busy = 3.0 / fast()
func moon4() -> void: # (화나면) 쿵 짝 쿵 짝
	for i in 4: warn({"p": p, "r": 3.4 * (i + 1), "in": 3.4 * i, "t": (.85 + (i % 2) * .6) / fast(), "boom": i < 2})
	then(1.6, func(): for i in 4: warn({"p": p, "r": 3.4 * (i + 1), "in": 3.4 * i, "t": (.7 + ((i + 1) % 2) * .6) / fast(), "boom": i < 2}))
	then(1.9, func(): radial(16, 7))
	busy = 3.4 / fast()

func whale0() -> void: # 숨을 들이마셨다가 터뜨린다
	a.sfx.play("roar", .7)
	a.fx.text(p, "흐으읍!", Color("d0e4ff"), 60, 6)
	warn({"p": p, "r": 6.6, "t": 1.7 / fast(), "boom": true})
	for i in 34: then(.1 + i * .045, func():
		if a.hero.dash <= 0 and not a.hero.dead: a.hero.p = a.fit(a.hero.p.move_toward(p, .15), a.hero.r)
		if i % 4 == 0: a.fx.ring(p, 9.0 - i * .2, Color(.85, .92, 1, .6), .25))
	then(1.75, func(): radial(18 if raged else 14, 8.0))
	busy = 2.5 / fast()
func whale1() -> void: # 별사탕 물줄기
	spin(3, 6, .3, 7.5, .1)
	for i in 3: then(.3 + i * .6, func(): rain(5, 1.0, 2.1))
	busy = 2.7 / fast()
func whale2() -> void: # 배로 미끄러져 온다
	for i in 3: then(i * 1.05, func():
		var d := look()
		swing = 1
		warn({"p": p, "line": 14.0, "w": 4.2, "dir": d, "t": .65 / fast(), "dmg": 0.0})
		then(.65, func():
			mode = "dash"
			bit = false
			dash_v = face * 30
			t = .44
			swing = 0
			a.sfx.play("dash", .5)))
	busy = 3.4 / fast()
func whale3() -> void: # 벽에서 밀려오는 파도. 빈틈으로 빠져나간다
	for j in (3 if raged else 2): then(j * 1.15, func():
		var left_ := j % 2 == 0
		var gap := randf_range(-a.half.y + 4, a.half.y - 4)
		a.sfx.play("slam", 1.2)
		var y := -a.half.y + .6
		var at := []
		while y < a.half.y:
			if absf(y - gap) > 2.5: at.append(Vector2(-a.half.x + .3 if left_ else a.half.x - .3, y))
			y += 1.15
		volley(at.map(func(_q): return Vector2.RIGHT if left_ else Vector2.LEFT), 8.5, .7, {"r": .36, "dmg": dmg * .8, "life": a.half.x * 2 / 8.5}, at))
	then(.6, func(): cleave(6.4, TAU, .9))
	busy = 3.4 / fast()
func whale4() -> void: # (화나면) 해파리 떼와 물결
	call_up("floaty", 3)
	for i in 4: warn({"p": p, "r": 4.0 * (i + 1), "in": 4.0 * i, "t": (.85 + i * .38) / fast(), "boom": true})
	then(1.5, func(): rain(6, 1.0, 2.2))
	busy = 2.8 / fast()

func night0() -> void: # 달이 셋 뜬다. 빛을 따라 옮겨 다닌다
	a.sfx.play("roar", .6)
	a.fx.text(p, "불을 끄겠습니다", Color("d8ccff"), 56, 5)
	for i in 3: then(i * 1.45, func(): shelter(near_(6.0), 3.1 - i * .15, 1.4))
	then(1.4, func(): radial(10, 6))
	then(2.85, func(): radial(12, 6.5))
	busy = 4.5 / fast()
func night1() -> void: # 케이크 자르기: 여덟 조각을 번갈아
	var b := look().angle() + TAU / 16
	for j in (3 if raged else 2): then(j * .95, func():
		for i in 4: warn({"p": p, "r": 22.0, "arc": TAU / 8 + .02, "dir": Vector2.from_angle(b + TAU * (i * 2 + j) / 8), "t": .95 / fast(), "boom": i == 0}))
	busy = ((3 if raged else 2) * .95 + .5) / fast()
func night2() -> void: # 어둠 속에서 나타나 벤다
	for i in (5 if raged else 4): then(i * .8, func():
		hopto(3.6)
		cleave(5.6, 2.4, .5))
	then((5 if raged else 4) * .8 + .1, func(): cleave(7.4, TAU, .75))
	busy = ((5 if raged else 4) * .8 + 1.2) / fast()
func night3() -> void: # 별똥별 길: 가로, 세로, 대각선
	for j in 3: then(j * .85, func():
		var d: Vector2 = [Vector2.RIGHT, Vector2.DOWN, Vector2(1, 1).normalized()][j]
		var o := randf_range(-1.5, 1.5)
		for i in 7:
			var c: Vector2 = d.orthogonal() * (o + (i - 3) * 5.2)
			warn({"p": c - d * 24, "line": 48.0, "w": 1.9, "dir": d, "t": 1.0 / fast(), "boom": i == 0}))
	then(1.2, func(): radial(14, 7))
	busy = 3.2 / fast()
func night4() -> void: # 두 갈래 소용돌이
	spin(4, 8, .2, 7.5, .1)
	for i in 2: then(.8 + i * 1.0, func(): rain(5, 1.0, 2.0, 8))
	busy = 3.3 / fast()
func night5() -> void: # (화나면) 그믐: 좁아지는 고리와 달빛
	for i in 4: warn({"p": p, "r": 4.0 * (4 - i), "in": 4.0 * (3 - i), "t": (.9 + i * .36) / fast(), "boom": true})
	call_up("starlet", 5)
	then(2.3, func(): shelter(near_(5.5), 3.0, 1.35))
	busy = 4.1 / fast()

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
	air = maxf(0, air - dt)
	pace = lerpf(pace, minf(v, 12), minf(1, dt * 8))
	if absf(face.x) > .12: left = face.x < 0
var left := false

func frame() -> int:
	if stun > 0 or flash > .04 and not boss: return 8
	var k := "hit" if mode == "dash" or hop > 0 else "wind" if mode == "wind" or swing > 0 else "after" if stage == "hit" or stage == "after" and clock - stage_t < .16 else ""
	if k != stage:
		stage = k
		stage_t = clock
	match k: # 웅크리기 → 힘 모으기 → 내지르기 → 거두기
		"hit": return 7
		"wind": return 13 if clock - stage_t < .1 else 6
		"after": return 14
	if pace > .6: return [2, 11, 3, 4, 12, 5][int(walk * 1.35 if not boss else clock * 9) % 6]
	return [0, 9, 1, 10][int(clock * (5.2 if not boss else 4.4)) % 4]
var stage := ""
var stage_t := 0.0

func soon() -> float: # 공격이 나갈 때까지 남은 시간. 칠 생각이 없으면 큰 수
	if mode == "wind": return maxf(0, t / fast())
	if swing <= 0 or plan.is_empty(): return 9.0 if swing <= 0 else 1.0
	return plan.reduce(func(m: float, o: Array) -> float: return minf(m, o[0]), 1.0)
func draw(c: CanvasItem) -> void:
	var q := p * Art.U
	var z := Vector2(big, big)
	var up := 0.0
	var col := Color.WHITE
	if under > 0: # 흙더미가 움직인다
		return Art.put(c, "mound", q + Vector2(sin(clock * 40), 0), Vector2(1, 1 + .1 * sin(clock * 22)))
	if born > 0: # 하늘에서 뚝 떨어져 납작해진다
		var u := clampf(born / (1.6 if boss else .7), 0, 1)
		up = u * u * 150 if not kid else sin(u * PI) * 12
		col.a = clampf((1 - u) * 3, 0, 1)
		Art.put(c, "shade", q, Vector2.ONE * r * 1.7 * (1 - u * .6), 0, Color(.2, .05, .2, .3))
	else:
		Art.put(c, "shade", q, Vector2.ONE * r * 2.0, 0, Color(.16, .03, .2, .46))
		var s := maxf(0, flash) * 2.2
		z *= Vector2(1 + s, 1 - s * .8) # 맞으면 눌렸다 펴진다
		if flash > 0: q += last_d * 3 + Vector2(sin(clock * 90 + Time.get_ticks_msec() * .09) * 2, 0) # 맞은 쪽으로 밀리며 떤다
		var s_ := soon()
		if s_ < 9: # 치기 전: 몸을 웅크리며 뒤로 물러났다가 부르르 떤다
			var e := 1 - smoothstep(0.0, .45, s_)
			var pull := .5 if boss else 1.0
			z *= Vector2(1 + .16 * e * pull, 1 - .2 * e * pull)
			q -= face * e * 4.0 * pull
			q.x += sin(clock * 60) * (.5 + e)
		elif stage == "hit" and clock - stage_t < .16 and hop >= 0 and kind != "roll": # 내지르는 순간 길게 늘어난다
			var e := 1 - (clock - stage_t) / .16
			z *= Vector2(1 - .12 * e, 1 + .2 * e) if absf(face.y) > absf(face.x) else Vector2(1 + .22 * e, 1 - .12 * e)
			q += face * e * 4
		elif pace > .6 and not boss: up = absf(sin(walk * 2.1)) * 1.6 # 걸을 때 통통
	if air > 0: up = sin(clampf(air / .45, 0, 1) * PI) * (26 if not boss else 60)
	if kind == "nest":
		z *= Vector2(1.0 + .04 * sin(clock * 5) + (.1 if hop > 0 else 0.0), 1.0 - .04 * sin(clock * 5))
		return Art.put(c, "nest%d%s" % [mini(a.place, 3), "_x" if hp < top * .5 else ""], q - Vector2(0, up), z, 0, col if flash <= 0 else Color(2, 2, 2))
	if frozen > 0: col = Color(.55, .85, 1.5)
	elif flash > 0: col = Color(3.5, 3.5, 3.5) if not boss else Color(1.45, 1.35, 1.35)
	elif soon() < .18: col = Color(2.3, 1.7, 1.6) # 지금 친다!
	elif mode == "wind" and int(clock * 16) % 2 == 0: col = Color(1.4, 1.05, 1.0) # 곧 때린다
	elif burn > 0 and int(clock * 12) % 3 == 0: col = Color(1.5, .9, .7)
	elif turn_t > 0: col = Color(1.5, 1.4, 1.1) if int(clock * 14) % 2 else Color(1.1, 1.05, .9)
	elif phase > 1: col = Color(1.34, .84, .74).lerp(Color(1.16, .74, .8), .5 + .5 * sin(clock * 5))
	elif raged: col = Color(1.2, .88, .84)
	if dye and flash <= 0 and frozen <= 0: col = D.DYE[dye][0] * (1.15 + .15 * sin(clock * 6) if dye == "gold" else 1.0)
	if dye: col.a = 1
	if tail and born <= 0: # 마디는 머리보다 먼저, 뒤에서부터
		for i in range(tail.size() - 1, -1, -1):
			var g: Vector2 = tail[i] * Art.U
			var s: float = (1.0 - .07 * i) * (big if id == "churro" else 1.25)
			Art.put(c, "shade", g, Vector2.ONE * r * 1.6, 0, Color(.16, .03, .2, .35))
			Art.put(c, ("churrob_0" if id == "churro" else "churrokb_0"), g - Vector2(0, absf(sin(clock * 9 - i)) * 2), Vector2.ONE * s, 0, col)
	if boss and phase > 0 and turn_t <= 0 and frozen <= 0 and not dead: # 모습이 바뀐 보스는 기운을 두른다: 둘째는 금빛, 마지막은 붉은 불티
		var k := Color("ffb040") if phase == 1 else Color("ff4a5c")
		Art.put(c, "pool", q - Vector2(0, r * 9), Vector2(1.5, 1.2) * r * (1.5 + .12 * sin(clock * 4)), 0, Color(k, .3 + .08 * phase))
		if not a.fx.few: for i in 5 * phase:
			var w := fmod(clock * (.5 + .1 * (i % 3)) + i * .37, 1.0)
			var b := (q + Vector2(sin(i * 2.7) * r * 17 + sin(clock * 3 + i) * 3, 6 - w * r * 46)).round()
			c.draw_rect(Rect2(b, Vector2.ONE * (3 if w < .5 else 2)), Color(k.lerp(Color("ffe8a0"), 1 - w), sin(w * PI)))
	if left: z.x = -z.x
	Art.put(c, "%s_%d" % [id, frame() if frozen <= 0 else 8], q - Vector2(0, up), z, 0, col)
	if soon() < .22 and born <= 0 and frozen <= 0 and stun <= 0: # 머리 위에서 번쩍: 이때 피하면 된다
		var e := 1 - soon() / .22
		var g := q - Vector2(0, r * 34 + 6)
		Art.put(c, "spark", g, Vector2.ONE * sin(e * PI) * (1.5 if not boss else 2.4), e * 1.6, Color(1.6, .5, .42))
		Art.put(c, "spark", g, Vector2.ONE * sin(e * PI) * (.8 if not boss else 1.3), e * 1.6, Color(2, 2, 1.8))
	if frozen > 0: Art.put(c, "frost%d" % int(r > .8), q + Vector2(0, 3), Vector2.ONE * r * (2.0 if r <= .8 else 1.15), 0, Color(1, 1, 1, .8)) # 얼음에 갇힌다
	if turn_t <= 0 and raged and boss and frozen <= 0: # 김이 모락모락
		for i in 3:
			var w := fmod(clock * .9 + i / 3.0, 1.0)
			Art.put(c, "steam%d" % int(w * 3.99), (q + Vector2(sin(i * 2.4 + clock) * r * 14, -r * (26 + w * 22))).round(), Vector2.ONE, 0, Color(1, 1, 1, .85 - w * .4))
	if stun > .3: for k in 2: Art.put(c, "star", q + Vector2(cos(clock * 6 + k * PI) * 9, -r * 36 + sin(clock * 6 + k * PI) * 3), Vector2.ONE * .5)
