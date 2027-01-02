class_name Brawl
extends RefCounted
# 지역마다 넷씩 더 사는 보스들의 공격. 이름은 <보스><번호>이고 4번은 화났을 때만 나온다.
# 예고·탄·돌진 같은 밑천은 Foe에 있고, 여기서는 그것을 엮기만 한다
var f: Foe
var a: Arena
func _init(foe: Foe) -> void:
	f = foe
	a = foe.a
func t(x: float) -> float: return (x + f.late()) / f.fast()
func end(x: float) -> void: f.busy = x / f.fast()
func ball(v: Vector2, o := {}) -> void:
	var s := {"p": f.p, "v": v, "r": .32, "dmg": f.dmg * .75, "life": 3.0, "mesh": "orb0", "src": f}
	s.merge(o, true)
	a.shot(s)
func fan(n: int, v: float, wide: float, turn := 0.0, o := {}) -> void: # 주인공 쪽으로 부채꼴
	var b := f.look().angle() + turn
	f.hop = .2
	for i in n: ball(Vector2.from_angle(b + (i - (n - 1) / 2.0) * wide) * v, o)
	a.sfx.play("cast", randf_range(.95, 1.15))
func gapwave(n: int, v: float, holes := 1) -> void: # 빽빽한 고리. 뚫린 데로 빠져나간다
	var b := f.look().angle() + randf_range(-.9, .9)
	for i in n:
		var g := TAU * i / n
		if range(holes).any(func(k): return absf(angle_difference(g, TAU * k / holes)) < .36): continue
		ball(Vector2.from_angle(b + g) * v, {"life": 3.6})
	a.sfx.play("slam", 1.2)
func bar(q: Vector2, d: Vector2, l: float, w: float, x: float, boom := true) -> void: f.warn({"p": q, "line": l, "w": w, "dir": d, "t": t(x), "boom": boom})
func spot(q: Vector2, r: float, x: float, o := {}) -> void:
	var z := {"p": a.fit(q, .5), "r": r, "t": t(x), "boom": true}
	z.merge(o, true)
	f.warn(z)
func ring(q: Vector2, from: float, to: float, x: float, boom := true) -> void: f.warn({"p": q, "r": to, "in": from, "t": t(x), "boom": boom} if from > 0 else {"p": q, "r": to, "t": t(x), "boom": boom})
func rings(n: int, w: float, x: float, gap: float, back := false) -> void: for i in n: ring(f.p, w * i, w * (i + 1), x + gap * (n - 1 - i if back else i))
func slice(d: float, arc: float, r: float, x: float, boom := true) -> void: f.warn({"p": f.p, "r": r, "arc": arc, "dir": Vector2.from_angle(d), "t": t(x), "boom": boom})
func rush(l: float, w: float, v: float, x: float, bounce := 0) -> void: # 겨누고 들이받는다. bounce만큼 벽에서 튕긴다
	var d := f.look()
	f.swing = 1
	f.warn({"p": f.p, "line": l, "w": w, "dir": d, "t": t(x), "dmg": 0.0})
	f.then(x, func():
		f.mode = "dash"
		f.bit = false
		f.dash_v = f.face * v
		f.bounce = bounce
		f.t = l / v * (1 + bounce)
		f.swing = 0
		a.sfx.play("dash", .6))
func pools(n: int, x: float, r: float, wide: float, stay: float) -> void:
	for i in n: spot(a.hero.p + (Vector2.from_angle(randf() * TAU) * randf_range(2.5, wide) if i else Vector2.ZERO), r, x + randf() * .4 * int(i > 0), {"pool": stay})
func grid(lie: bool, n: int, w: float, x: float, odd := 0, every := 1) -> void: # 나란한 줄. lie면 가로
	var h: Vector2 = a.half
	var z := (h.y if lie else h.x) * 2 / n
	for i in range(odd, n, every):
		var c := -(h.y if lie else h.x) + z * (i + .5)
		bar(Vector2(-h.x, c) if lie else Vector2(c, -h.y), Vector2.RIGHT if lie else Vector2.DOWN, (h.x if lie else h.y) * 2, z * w, x, i == odd)

# ---------- 초원 ----------
func pancake0() -> void: # 엉덩방아와 시럽 파도
	for i in 2: f.then(i * 1.5, func():
		var g: Vector2 = a.fit(a.hero.p, f.r)
		spot(g, 3.4, .85)
		f.then(.4, func(): f.bound(g, .44 / f.fast()))
		f.then(.9, func(): gapwave(30, 7.0)))
	end(3.2)
func pancake1() -> void: # 손바닥 밀치기
	for i in 4: f.then(i * .55, func():
		if i: f.lunge(14, .14)
		f.then(.15 if i else 0.0, func(): f.cleave(5.2, 1.7, .42)))
	f.then(2.5, func(): f.cleave(6.6, TAU, .75))
	end(3.5)
func pancake2() -> void: # 시럽 붓기
	pools(7, .95, 2.3, 9, 6.0)
	f.then(1.0, func(): fan(9, 8.0, .2))
	end(2.1)
func pancake3() -> void: # 굴러가는 팬케이크: 벽에서 튕긴다
	for i in 3: f.then(.3 + i * .5, func(): fan(2, 9.5, .7, 0.0, {"r": .85, "life": 3.4, "bounce": 3}))
	end(2.4)
func pancake4() -> void:
	for i in 3: f.then(.5 + i * .9, func(): gapwave(32, 7.5, 2))
	f.then(1.0, func(): f.rain(6, 1.0, 2.1))
	end(3.6)

func queenbee0() -> void: # 벌집: 가운데들, 그다음 사이들
	var c: Vector2 = a.hero.p
	for w in 2: f.then(w * .95, func():
		for x in range(-3, 4): for y in range(-2, 3):
			if posmod(x + y, 2) != w: continue
			var q := c + Vector2(x * 3.5, y * 3.5)
			if a.plan.deep(q) > .3: spot(q, 1.95, .9, {"boom": x == 0}))
	end(2.3)
func queenbee1() -> void: # 독침 세 다발
	for i in 4: f.then(.25 + i * .42, func(): fan(5 + i % 2, 11.5, .13))
	end(2.3)
func queenbee2() -> void: # 쫓아오는 벌 떼
	a.fx.text(f.p, "붕붕!", Color("ffe070"), 50, 5)
	for i in (16 if f.raged else 12): f.then(.4 + i * .1, func(): ball(Vector2.from_angle(TAU * i / 6.0) * 6.5, {"chase": 1.5, "life": 3.4, "r": .28}))
	end(2.4)
func queenbee3() -> void: # 가로질러 날며 꿀을 흘린다
	for i in 3: f.then(i * 1.05, func():
		rush(13, 2.8, 30, .55)
		for k in 3: f.then(.66 + k * .12, func(): spot(f.p, 2.1, .7, {"pool": 5.0})))
	end(3.5)
func queenbee4() -> void:
	for i in 16: f.then(.3 + i * .14, func(): for j in 6: ball(Vector2.from_angle(TAU * j / 6 + i * .13) * 7.0))
	end(3.1)

func toast0() -> void: # 줄지어 떨어지는 식빵
	for j in 3: f.then(j * .6, func():
		var d := (a.hero.p - f.p).normalized().rotated((j - 1) * .5)
		for i in 7: spot(f.p + d * (2.5 + i * 2.2), 1.45, .75 + i * .1, {"boom": i % 2 == 0}))
	end(2.9)
func toast1() -> void: # 갔다가 돌아오는 식빵
	for i in 3: f.then(.3 + i * .55, func(): fan(3, 13.0, .45, 0.0, {"r": .6, "life": 2.6, "back": .8}))
	end(2.9)
func toast2() -> void: # 빵가루 뿜기
	for i in 22: f.then(.3 + i * .08, func():
		f.look()
		ball(f.face.rotated(sin(i * .55) * .75) * 9.5))
	end(2.5)
func toast3() -> void: # 달아오른 석쇠: 홀수 줄, 짝수 줄
	var lie := randf() < .5
	for j in (3 if f.raged else 2): f.then(j * 1.0, func(): grid(lie, 10, .98, 1.0, j % 2, 2))
	end(2.9)
func toast4() -> void:
	grid(false, 10, .98, 1.2, 0, 2)
	f.then(1.1, func(): grid(true, 6, .98, 1.1, 1, 2))
	for i in 4: f.then(.6 + i * .5, func(): f.radial(12, 6.5, i * .2))
	end(3.2)

func rex0() -> void: # 벽까지 돌진. 들이받으면 어지럽다
	f.crash = true
	rush(24, 3.2, 27, .8)
	end(2.6)
func rex1() -> void: # 꼬리 휘두르기: 뒤, 그리고 앞
	var b := f.look().angle()
	f.swing = 1
	slice(b + PI, PI, 8.0, .6)
	slice(b, PI, 8.0, 1.15)
	f.then(1.2, func(): f.swing = 0)
	end(1.9)
func rex2() -> void: # 쿵쿵 울부짖기
	a.sfx.play("roar", .8)
	rings(4, 3.6, .8, .32)
	f.then(.8, func(): f.rain(7, 1.0, 2.0))
	end(2.7)
func rex3() -> void: # 덥석 세 번
	for i in 3: f.then(i * .7, func():
		if i: f.lunge(17, .18)
		f.then(.2 if i else 0.0, func(): f.cleave(6.4, 1.1, .45)))
	end(2.6)
func rex4() -> void: # 날뛰기
	for i in 4: f.then(i * .85, func(): rush(13, 3.2, 34, .5))
	f.then(3.5, func(): gapwave(26, 7.5))
	end(4.2)

# ---------- 설원 ----------
func hurry() -> void: f.haste = 1.0 + .4 * (1 - f.hp / f.top) # 깨질수록 빨라진다
func snowman0() -> void: # 구르는 눈덩이
	hurry()
	for i in 4: f.then(.3 + i * .45, func(): fan(1 + i % 2, 10.0, .5, 0.0, {"r": .95, "life": 3.2, "bounce": 2}))
	end(2.7)
func snowman1() -> void: # 콩콩 뛰기
	hurry()
	for i in 3: f.then(i * .95, func():
		var g: Vector2 = a.fit(a.hero.p, f.r)
		spot(g, 3.0, .75)
		f.then(.32, func(): f.bound(g, .42 / f.fast()))
		f.then(.78, func(): f.radial(10, 7.0, randf())))
	end(3.2)
func snowman2() -> void: # 던지면 쪼개지는 눈뭉치
	hurry()
	for i in 3: f.then(.3 + i * .6, func(): fan(3, 9.0, .5, 0.0, {"r": .55, "life": .8, "split": 6}))
	end(2.5)
func snowman3() -> void: # 고드름: 여섯 갈래, 사이 여섯 갈래
	hurry()
	var b := f.look().angle()
	for j in 2: f.then(j * .85, func(): for i in 6: bar(f.p, Vector2.from_angle(b + TAU * (i + j * .5) / 6), 20, 1.9, .85, i == 0))
	end(2.3)
func snowman4() -> void:
	hurry()
	rings(4, 3.6, .8, .34, true)
	f.then(1.3, func(): fan(5, 8.5, .55, 0.0, {"r": .55, "life": .9, "split": 7}))
	end(2.9)

func penguin0() -> void: # 배로 미끄러지며 벽마다 튕긴다
	rush(13, 2.8, 24, .75, 3)
	end(4.0)
func penguin1() -> void: # 생선 일제 사격
	for i in 5: f.then(.25 + i * .36, func(): fan(4, 11.0, .22, (i % 2 - .5) * .22))
	end(2.4)
func penguin2() -> void: # 닻 떨구기
	for i in 3: f.then(i * .8, func():
		var g: Vector2 = a.hero.p
		spot(g, 2.4, .85)
		for k in 4: bar(g, Vector2.from_angle(PI / 2 * k + PI / 4 * (i % 2)), 11, 1.5, 1.1, false))
	end(3.0)
func penguin3() -> void: # 위에서 밀려오는 파도
	for j in (3 if f.raged else 2): f.then(j * 1.2, func():
		var gap := clampf(a.hero.p.x + randf_range(-6, 6), -a.half.x + 4, a.half.x - 4)
		var x: float = -a.half.x + .8
		a.sfx.play("slam", 1.2)
		while x < a.half.x:
			if absf(x - gap) > 2.6: ball(Vector2(0, 8.0), {"p": Vector2(x, -a.half.y + .3), "life": a.half.y * 2 / 8.0})
			x += 1.2)
	end(3.1)
func penguin4() -> void:
	f.burst = 8
	rush(13, 2.8, 27, .7, 4)
	f.then(4.2, func(): f.burst = 0)
	end(4.6)

func yeti0() -> void: # 내리친 주먹에서 얼음 기둥이 줄지어 솟는다
	for j in 2: f.then(j * 1.0, func():
		var d := f.look()
		f.swing = 1
		spot(f.p + d * 2.4, 2.6, .7)
		for k in [-.42, 0.0, .42]: for i in 6: spot(f.p + d.rotated(k) * (5.0 + i * 2.1), 1.3, .85 + i * .12, {"boom": i % 2 == 0 and k == 0}))
	end(2.9)
func yeti1() -> void: # 양손 손뼉: 좌우, 그다음 가운데
	var b := f.look().angle()
	f.swing = 1
	for k in [-1, 1]: slice(b + k * 1.1, 1.3, 9.0, .8, k > 0)
	slice(b, .9, 12.0, 1.35)
	f.then(1.4, func(): f.radial(10, 7.5))
	end(2.2)
func yeti2() -> void: # 빙수 그릇 던지기
	for i in 3: f.then(.3 + i * .65, func():
		fan(1, 10.0, 0.0, 0.0, {"r": .9, "life": .95, "split": 12})
		f.rain(3, .9, 1.9, 7))
	end(2.7)
func yeti3() -> void: # 눈보라: 품으로 파고들었다가 달아난다
	ring(f.p, 4.2, 15.0, 1.3)
	f.then(1.35, func(): ring(f.p, 0, 5.2, .8))
	f.then(2.2, func(): gapwave(28, 7.5))
	end(3.1)
func yeti4() -> void:
	for j in 2: f.then(j * 1.2, func(): for k in 8: for i in 5: spot(f.p + Vector2.from_angle(TAU * (k + j * .5) / 8) * (3.0 + i * 2.5), 1.35, .8 + i * .13, {"boom": k == 0}))
	end(3.2)

func harp0() -> void: # 줄이 차례로 울린다
	var n := 11
	var way := randf() < .5
	for i in n: f.then(i * .13, func():
		var x: float = -a.half.x + a.half.x * 2 / n * ((i if way else n - 1 - i) + .5)
		bar(Vector2(x, -a.half.y), Vector2.DOWN, a.half.y * 2, a.half.x * 1.35 / n, .8, i % 3 == 0)
		a.sfx.play("cast", .8 + i * .08))
	end(2.9)
func harp1() -> void: # 겨눈 화음
	for i in 4: f.then(i * .6, func():
		f.hopto(7.0)
		for k in [-.3, 0.0, .3]: bar(f.p, f.face.rotated(k), 22, 1.1, .7, k == 0))
	end(3.1)
func harp2() -> void: # 빠른 음표, 느린 음표
	for i in 5: f.then(.3 + i * .4, func(): f.radial(12, 5.0 if i % 2 else 9.0, i * .17))
	end(2.7)
func harp3() -> void: # 오르내리는 줄
	for j in 2: f.then(j * 1.05, func(): grid(j == 0, 9 if j else 6, .6, .95))
	f.then(1.6, func(): fan(7, 9.0, .22))
	end(2.9)
func harp4() -> void:
	harp0()
	f.then(.9, func(): for i in 6: f.then(i * .18, func(): bar(Vector2(-a.half.x, -a.half.y + a.half.y / 3 * (i + .5)), Vector2.RIGHT, a.half.x * 2, 1.5, .9, i % 2 == 0)))
	end(3.5)

# ---------- 화산 ----------
func golem0() -> void: # 날아갔다 돌아오는 주먹
	for i in 3: f.then(.4 + i * .85, func(): fan(2, 14.0, .5, 0.0, {"r": 1.0, "life": 2.4, "back": .75}))
	end(3.5)
func golem1() -> void: # 네 조각 땅울림
	var b := f.look().angle()
	for j in (4 if f.raged else 3): f.then(j * .8, func(): for i in 2: slice(b + PI * i + PI / 2 * j, PI / 2, 15.0, .85, i == 0))
	end(3.4)
func golem2() -> void: # 온몸으로 넘어진다
	for i in 2: f.then(i * 1.15, func():
		var d := f.look()
		f.swing = 1
		bar(f.p, d, 15, 5.4, 1.0)
		f.then(1.0, func():
			f.swing = 0
			for k in 2: for m in 4: ball((d.orthogonal() * (k * 2 - 1)) * 7.0, {"p": f.p + d * (3 + m * 3.2)})))
	end(2.8)
func golem3() -> void: # 뜨거운 부스러기
	pools(8, 1.0, 2.4, 10, 6.5)
	f.then(1.1, func(): f.cleave(6.4, TAU, .8))
	end(2.4)
func golem4() -> void:
	rings(4, 3.8, .9, .36)
	for i in 2: f.then(.7 + i * 1.1, func(): for k in 4: ball(Vector2.from_angle(PI / 2 * k + i * PI / 4) * 13.0, {"r": .9, "life": 2.3, "back": .75}))
	end(3.3)

func pepper0() -> void: # 한 바퀴 도는 불길
	var b := f.look().angle() + 1.0
	var s := 1 if randf() < .5 else -1
	for i in 20: f.then(i * .13, func(): for j in 2: bar(f.p, Vector2.from_angle(b + s * i * .165 + PI * j), 21, 1.9, .7, j == 0 and i % 4 == 0))
	end(3.8)
func pepper1() -> void: # 매운 입김
	for i in 3: f.then(i * .75, func():
		var d := f.look()
		slice(d.angle(), .85, 11.0, .7)
		f.then(.72, func(): for k in 2: spot(f.p + d.rotated((k - .5) * .5) * (4 + k * 3), 1.9, .5, {"pool": 4.5})))
	end(3.0)
func pepper2() -> void: # 고추 폭탄 십자
	for i in 3: f.then(i * .7, func():
		var g: Vector2 = a.hero.p
		spot(g, 1.6, .75)
		for k in 4: for m in [1, 2, 3]: spot(g + Vector2.from_angle(PI / 2 * k + PI / 4 * (i % 2)) * m * 2.7, 1.3, .75 + m * .1, {"boom": false}))
	end(2.9)
func pepper3() -> void: # 화르르 뛰어다닌다
	for i in 4: f.then(i * .75, func():
		f.hopto(5.0)
		ring(f.p, 0, 3.6, .55)
		f.then(.58, func(): f.radial(9, 7.5, randf())))
	end(3.3)
func pepper4() -> void:
	var b := f.look().angle() + .8
	for i in 18: f.then(i * .15, func(): for j in 2:
		bar(f.p, Vector2.from_angle(b + i * .16 + PI * j), 21, 1.6, .75, j == 0 and i % 4 == 0)
		if i % 3 == 0: ball(Vector2.from_angle(b - i * .3 + PI * j) * 6.0))
	end(3.9)

func train0() -> void: # 기적이 울리면 선로를 가로지른다
	for i in (4 if f.raged else 3): f.then(i * 1.25, func():
		var s := -1 if i % 2 == 0 else 1
		var y: float = clampf(a.hero.p.y, -a.half.y + 2.5, a.half.y - 2.5)
		a.fx.puff(f.p, Color("fff0e0"), 10, 1.4)
		f.p = a.fit(Vector2(s * (a.half.x - 2), y), f.r)
		f.was = f.p
		f.face = Vector2(-s, 0)
		a.sfx.play("roar", 2.0)
		f.swing = 1
		f.warn({"p": f.p, "line": a.half.x * 2, "w": 4.2, "dir": f.face, "t": t(.8), "dmg": 0.0})
		f.then(.8, func():
			f.mode = "dash"
			f.bit = false
			f.swing = 0
			f.dash_v = f.face * 52
			f.t = (a.half.x * 2 - 4) / 52.0
			a.sfx.play("dash", .4)))
	end(4.6 if not f.raged else 5.6)
func train1() -> void: # 석탄 퍼붓기
	for i in 4: f.then(.3 + i * .45, func(): fan(7, 8.5, .24, (i % 2) * .12))
	end(2.5)
func train2() -> void: # 증기 뿜기
	rings(3, 4.2, .8, .42, true)
	f.then(1.9, func(): f.radial(16, 7.5))
	end(2.6)
func train3() -> void: # 선로 셋 가운데 하나만 비어 있다
	var was := -1
	for j in 3: f.then(j * 1.05, func():
		var free := randi() % 3
		var z: float = a.half.y * 2 / 3
		for i in 3: if i != free: bar(Vector2(-a.half.x, -a.half.y + z * (i + .5)), Vector2.RIGHT, a.half.x * 2, z, 1.15, i == (free + 1) % 3))
	end(3.9)
func train4() -> void:
	train0()
	for i in 4: f.then(1.0 + i * 1.1, func(): f.radial(10, 6.0, randf()))
func kraken0() -> void: # 발밑에서 엇갈려 솟는 다리
	for i in 5: f.then(i * .42, func():
		var d := Vector2.from_angle(randf() * PI)
		bar(a.hero.p - d * 9, d, 18, 2.2, .8))
	end(3.0)
func kraken1() -> void: # 먹물 세례
	pools(8, 1.0, 2.5, 9, 7.0)
	f.then(.9, func(): fan(7, 7.5, .26))
	end(2.3)
func kraken2() -> void: # 소용돌이로 끌어당긴다
	a.fx.text(f.p, "꼬르르륵!", Color("c8a8ff"), 54, 6)
	ring(f.p, 0, 6.4, 1.6)
	for i in 30: f.then(.1 + i * .048, func():
		if a.hero.dash <= 0 and not a.hero.dead: a.hero.p = a.fit(a.hero.p.move_toward(f.p, .15), a.hero.r)
		if i % 4 == 0: a.fx.ring(f.p, 9.0 - i * .2, Color(.75, .6, .95, .6), .25))
	f.then(1.7, func(): gapwave(28, 7.0, 2))
	end(2.8)
func kraken3() -> void: # 시계 방향으로 내리치는 다리 여섯
	var b := f.look().angle() - .9
	for i in 8: f.then(i * .24, func(): slice(b + TAU * i / 6, TAU / 6 + .02, 13.0, .75, i % 2 == 0))
	end(3.2)
func kraken4() -> void:
	for j in 2: f.then(j * 1.1, func(): for i in 5: bar(Vector2(-a.half.x + a.half.x * .4 * (i + .5), -a.half.y), Vector2(.35 * (1 - 2 * j), 1).normalized(), a.half.y * 2.4, 2.1, 1.0, i == 0))
	f.then(.6, func(): pools(4, 1.0, 2.2, 8, 5.0))
	end(3.2)

# ---------- 구름섬 ----------
func twice(q: Vector2, r: float, x: float) -> void: # 같은 자리를 두 번 친다
	spot(q, r, x, {"bolt": true})
	f.then(x + .15, func(): spot(q, r, .6, {"bolt": true}))
func eclair0() -> void: # 내리꽂히며 지나간 길에 번개
	for i in 3: f.then(i * 1.1, func():
		rush(13, 2.8, 34, .55)
		for k in 4: f.then(.6 + k * .09, func(): spot(f.p, 1.7, .65, {"bolt": true})))
	end(3.6)
func eclair1() -> void: # 두 번 치는 번개
	for i in 7: f.then(i * .12, func(): twice(a.hero.p + (Vector2.from_angle(randf() * TAU) * randf_range(3, 9) if i % 3 else Vector2.ZERO), 2.0, .8))
	end(2.9)
func eclair2() -> void: # 깃털
	for i in 5: f.then(.25 + i * .34, func(): fan(6, 10.5, .17, (i % 2 - .5) * .17))
	end(2.3)
func eclair3() -> void: # 조여 오는 번개 고리
	var c: Vector2 = a.hero.p
	for j in 3: f.then(j * .55, func():
		var r: float = [7.6, 5.0, 2.4][j]
		var n: int = [12, 8, 4][j]
		for i in n: spot(c + Vector2.from_angle(TAU * i / n + j * .3) * r, 1.6, .85, {"bolt": true}))
	end(2.5)
func eclair4() -> void:
	for i in 4: f.then(i * .7, func():
		f.hopto(7.0)
		f.radial(10, 8.0, randf())
		twice(a.hero.p, 2.4, .7))
	end(3.5)

func clown0() -> void: # 저글링 공
	for i in 6: f.then(.25 + i * .3, func(): ball(f.look().rotated((i % 3 - 1) * .55) * (8.0 + i % 2 * 3), {"r": .5, "life": 4.2, "bounce": 4}))
	end(2.9)
func clown1() -> void: # 모자 속이 안전하다
	a.fx.text(f.p, "모자를 찾아라!", Color("ffe070"), 50, 5)
	for i in 3: f.then(i * 1.25, func(): f.shelter(f.near_(5.5), 2.9, 1.25))
	end(4.1)
func clown2() -> void: # 꽃가루 소용돌이
	for i in 18: f.then(.3 + i * .11, func(): for j in 3: ball(Vector2.from_angle(TAU * j / 3 + i * i * .035) * 7.5))
	end(2.9)
func clown3() -> void: # 깜짝 상자: 터지며 튀어나온다
	for i in 4: f.then(i * .4, func():
		var g: Vector2 = a.hero.p + a.pad.move * 2
		spot(g, 2.1, .85)
		f.then(.86, func(): for k in 6: ball(Vector2.from_angle(TAU * k / 6) * 6.0, {"p": a.fit(g, .5), "life": 1.6})))
	end(2.9)
func clown4() -> void:
	for i in 3: f.then(i * .9, func():
		f.hopto(6.0)
		fan(3, 9.0, .6, 0.0, {"r": .5, "life": 3.6, "bounce": 3})
		ring(f.p, 0, 3.4, .6))
	f.then(2.8, func(): f.shelter(f.near_(5.0), 3.0, 1.3))
	end(4.3)

func genie0() -> void: # 느린 거품, 빠른 병뚜껑
	for i in 3: f.then(.2 + i * .7, func():
		for k in 12: ball(Vector2.from_angle(TAU * k / 12 + i * .25) * 3.8, {"r": .5, "life": 4.5})
		f.then(.35, func(): fan(3, 14.0, .14)))
	end(2.9)
func genie1() -> void: # 소원 뽑기
	var n := randi() % 3
	a.fx.text(f.p, ["소원: 하늘에서 탄산!", "소원: 빙글빙글!", "소원: 커져라!"][n], Color("a8f0ff"), 50, 5)
	match n:
		0: for i in 3: f.then(.3 + i * .6, func(): f.rain(8, .95, 2.0))
		1: for i in 16: f.then(.3 + i * .12, func(): for j in 3: ball(Vector2.from_angle(TAU * j / 3 - i * .3) * 7.5))
		2: rings(4, 3.8, 1.0, .34)
	end(2.8)
func genie2() -> void: # 둘레를 도는 탄산 분수
	var c: Vector2 = a.hero.p
	var b := randf() * TAU
	for j in 2: for i in 9: f.then(i * .1 + j * .9, func(): spot(c + Vector2.from_angle(b + TAU * i / 9 * (1 - 2 * j)) * (4.6 - j * 1.6), 1.7, .85, {"boom": i % 3 == 0}))
	f.then(1.3, func(): spot(c, 2.2, .9))
	end(3.0)
func genie3() -> void: # 커다란 손바닥: 왼쪽, 오른쪽, 가운데
	var d := f.look()
	var n := d.orthogonal()
	for i in 3: f.then(i * .7, func(): bar(f.p + n * [5.0, -5.0, 0.0][i], d, 20, 5.6, .9))
	end(2.9)
func genie4() -> void:
	for i in 4: f.then(.3 + i * .55, func(): fan(3, 7.5, .7, 0.0, {"r": .6, "life": 1.0, "split": 8}))
	f.then(1.2, func(): f.rain(6, 1.0, 2.1))
	end(3.2)

func ballet0() -> void: # 시곗바늘: 째깍째깍 넘어간다
	var b := f.look().angle() + .7
	var s := 1 if randf() < .5 else -1
	for i in 11: f.then(i * .28, func():
		bar(f.p, Vector2.from_angle(b + s * i * TAU / 12), 20, 2.5, .75, i % 2 == 0)
		bar(f.p, Vector2.from_angle(b + PI + s * i * TAU / 12), 9, 2.5, .75, false)
		a.sfx.play("crack", 1.6 if i % 2 else 1.3))
	end(3.9)
func ballet1() -> void: # 별을 그리며 도는 춤
	var c: Vector2 = a.fit(a.hero.p, 1)
	var b := randf() * TAU
	for i in 5: f.then(i * .58, func():
		f.bound(a.fit(c + Vector2.from_angle(b + TAU * i * 2 / 5) * 5.0, f.r), .24 / f.fast())
		f.then(.26, func(): ring(f.p, 0, 3.5, .42)))
	f.then(3.0, func(): gapwave(26, 7.5))
	end(3.8)
func ballet2() -> void: # 꽃잎이 벌어진다
	for i in 3: f.then(.3 + i * .6, func(): for k in 24: ball(Vector2.from_angle(TAU * k / 24 + i * .13) * (6.0 + 2.6 * absf(sin(k * PI / 6))), {"life": 3.2}))
	end(2.7)
func ballet3() -> void: # 똑딱: 안, 밖, 안
	for j in 4: f.then(j * .7, func():
		if j % 2 == 0: ring(f.p, 0, 5.4, .8)
		else: ring(f.p, 5.0, 15.0, .8))
	end(3.5)
func ballet4() -> void: # 긴바늘과 짧은바늘이 거꾸로 돈다
	var b := f.look().angle() + PI / 2
	for i in 13: f.then(i * .25, func():
		bar(f.p, Vector2.from_angle(b + i * TAU / 14), 20, 2.2, .8, i % 2 == 0)
		bar(f.p, Vector2.from_angle(b + PI / 2 - i * TAU / 20), 20, 2.2, .8, false))
	f.then(1.6, func(): f.radial(12, 6.5))
	end(4.2)
