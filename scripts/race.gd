class_name Race
extends RefCounted
# 경기 한 판의 계산. 화면 없이 step()만으로 돌아간다(tests/bot.gd).

const D := preload("res://scripts/data.gd")
const AIR := .78

class Kart:
	var id := 0
	var name := ""
	var player := false
	var boss := -1
	var col := Color.WHITE
	var body := Color.WHITE
	var kind := "duck"
	var pos := Vector2.ZERO
	var s := 0.0        # 트랙 위 거리
	var prog := 0.0     # 누적 거리
	var lat := 0.0
	var th := 0.0       # 차체 방향
	var va := 0.0       # 실제 진행 방향
	var v := 0.0
	var steer := 0.0
	var drift := 0      # -1, 0, 1
	var drift_t := 0.0
	var combo := false
	var since := 9.0    # 마지막 드리프트 뒤 지난 시간
	var gauge := 0.0
	var stock := 0
	var boost := 0.0
	var snap := 0.0
	var item := ""
	var item_t := 0.0
	var spin := 0.0
	var safe := 0.0
	var slow := 0.0
	var pull := 0.0
	var shield := 0.0
	var guard := 0
	var coins := 0
	var draft := 0.0
	var skill := 1.0
	var line := 0.0
	var think := 0.0
	var rank := 1
	var done := 0
	var finish := 0.0
	var bump := 0.0
	var air := 0.0      # 점프 남은 시간
	var wrong := 0.0    # 거꾸로 달린 시간

var track: Track
var conf := {}
var st := {}
var karts: Array[Kart] = []
var me: Kart
var laps := 2
var count := 3.2
var time := 0.0
var over := false
var after := 0.0
var finished := 0
var demo := false
var boxes := []   # {s, lat, off}
var coins := []   # {s, lat, got}
var traps := []   # {s, lat, k, by, t}
var looks := {}   # 내 카트에 붙여 보일 부품
var pads := []    # 가속 발판 {s, lat}
var ramps := []   # 점프대 {s} (도약하는 끝 지점)
var rockets := [] # {s, lat, to, by, t}
var ev := []      # 화면·소리로 보낼 사건 [이름, 카트, 글]
var stage := 0
var early := -9.0
# 입력
var in_steer := 0.0
var in_drift := false
var in_boost := false
var in_item := false

func setup(run: Dictionary, kind: String, is_demo := false) -> void:
	stage = run.stage
	demo = is_demo
	conf = D.RACES[kind].duplicate()
	conf.kind = kind
	laps = conf.laps
	st = D.stats(run)
	track = Track.new(6 + mini(3, int(stage / 2.0)) + randi() % 2, .3 + .07 * stage)
	var n: int = conf.n + 1
	var order := range(D.RIVALS.size())
	order.shuffle()
	for i in n:
		var k := Kart.new()
		k.id = i
		k.player = i == n - 1 and not demo
		if k.player:
			var q: Dictionary = D.KARTS[run.kart]
			k.name = "나"
			k.kind = run.kart
			k.col = Color(q.col)
			k.body = Color(q.body)
			me = k
		elif kind == "boss":
			k.boss = int(stage / 3.0)
			var q: Dictionary = D.BOSSES[k.boss]
			k.name = q.name
			k.col = Color(q.col)
			k.body = Color(q.body)
			k.kind = "boss"
		else:
			var q: Array = D.RIVALS[order[i % order.size()]]
			k.name = q[0]
			k.col = Color(q[1])
			k.body = Color(q[2])
			k.kind = ["rabbit", "frog", "penguin", "fox", "pig", "octo", "ham"][order[i % order.size()]]
		var spread := float(i) / maxf(1, n - 2)
		k.skill = .92 + .026 * stage + conf.get("hard", 0.0) + (-.005 if k.boss >= 0 else lerpf(.035, -.045, spread))
		k.prog = -5.0 - i * 5.0
		k.lat = -3.8 if i % 2 else 3.8
		k.line = randf_range(-1, 1)
		k.think = randf_range(3, 8)
		place(k)
		karts.append(k)
	if me == null: me = karts[0]
	else:
		me.guard = st.guard
		me.stock = st.rack - 2
		if st.bag: me.item = roll_item(me)
	for i in range(1, int(track.length / 190) + 1):
		var s := i * track.length / (int(track.length / 190) + 1)
		if conf.get("items", false):
			for j in 4: boxes.append({"s": s, "lat": -6 + j * 4.0, "off": 0.0})
	place_gimmicks()
	var c := 60.0
	while c < track.length - 30:
		var a := randf_range(-6, 6)
		for j in 5: coins.append({"s": c + j * 5, "lat": clampf(a + track.bend(c, 30) * 60 * j / 4.0, -7, 7), "off": 0.0})
		c += randf_range(75, 120) / conf.coin
	rank()

func place_gimmicks() -> void:
	var spots := []
	for i in range(30, track.n - 12, 3): # 앞뒤로 곧은 자리만 고른다
		var s := i * Track.DS
		var worst := 0.0
		for j in range(-4, 17): worst = maxf(worst, absf(track.curv[(i + j) % track.n]))
		if worst < .012: spots.append(s)
	spots.shuffle()
	var used := []
	for s in spots:
		if used.any(func(u): return absf(u - s) < 46): continue
		used.append(s)
		if ramps.size() < 1 + int(stage >= 3): ramps.append({"s": s})
		elif pads.size() < 4:
			var side: float = [-4.5, 0.0, 4.5].pick_random()
			pads.append({"s": s, "lat": side})
	for i in range(20, track.n, 5): # 곧은 길이 모자라면 코너 출구에 발판을 놓는다
		var s := i * Track.DS
		if pads.size() < 3 and absf(track.bend(s, 14)) < .02 and absf(track.bend(s - 20, 16)) > .022 and used.all(func(u): return absf(u - s) > 46):
			used.append(s)
			pads.append({"s": s, "lat": 0.0})

func place(k: Kart) -> void:
	k.s = fposmod(k.prog, track.length)
	k.pos = track.at(k.s, k.lat)
	k.th = track.angle(k.s)
	k.va = k.th

func step(dt: float) -> void:
	if over: return
	if count > 0:
		var b := count
		count -= dt
		if ceili(count) != ceili(b) and count < 3: ev.append(["go" if count <= 0 else "count", me, ""])
		if in_boost: early = count
		in_boost = false
		if count > 0: return
		if early > 0 and early < .45 and me.player:
			me.snap = .9
			ev.append(["snap", me, "출발 부스터!"])
	time += dt
	for k in karts:
		k.safe -= dt; k.slow -= dt; k.pull -= dt; k.shield -= dt; k.boost -= dt; k.snap -= dt; k.bump -= dt; k.air -= dt
		if k.spin > 0:
			k.spin -= dt
			if k.spin <= 0: k.safe = 1.6
		if k.player and k.done == 0: step_me(k, dt)
		else: step_ai(k, dt)
	touch(dt)
	things(dt)
	rank()
	in_boost = false
	in_item = false
	if me.done > 0 and not demo:
		after += dt
		if after > 1.6: over = true
	elif finished >= karts.size() - 1 and not demo:
		after += dt
		if after > 12: # 너무 늦으면 완주하지 못한 것으로 친다
			me.done = karts.size()
			over = true

func ranked() -> Array:
	var a := karts.duplicate()
	a.sort_custom(func(x, y): return x.done < y.done if x.done > 0 and y.done > 0 else x.done > 0 if x.done != y.done else x.prog > y.prog)
	return a

func rank() -> void:
	var a := ranked()
	for i in a.size(): a[i].rank = i + 1

func lap_of(k: Kart) -> int:
	return clampi(int(floorf(k.prog / track.length)) + 1, 1, laps)

func pass_line(k: Kart, before: float) -> void:
	if floorf(before / track.length) == floorf(k.prog / track.length) or k.prog < track.length: return
	if k.prog >= laps * track.length:
		if k.done == 0 and not demo:
			finished += 1
			k.done = finished
			k.finish = time
			if k == me: ev.append(["finish", k, ""])
	elif k == me and not demo:
		if st.lap: k.stock = mini(st.rack, k.stock + 1)
		ev.append(["lap", k, "마지막 바퀴!" if lap_of(k) == laps else "%d바퀴째" % lap_of(k)])

func step_me(k: Kart, dt: float) -> void:
	var rain: float = .72 if conf.get("rain", false) else 1.0
	k.steer = move_toward(k.steer, in_steer, dt * (7.0 if in_steer != 0 else 10.0))
	k.since += dt
	var top: float = st.top * (1 + .0025 * st.greed * k.coins)
	if st.late and k.rank >= 4: top *= 1 + .05 * st.late
	if k.draft > .5: top *= 1.04 + .03 * st.draft
	var pw := 1.0
	if k.snap > 0: pw = 1.2 + .04 * st.snap
	if k.boost > 0: pw = maxf(pw, st.turbo)
	if k.pull > 0: pw = maxf(pw, 1.25)
	top *= pw
	if k.slow > 0: top *= .62
	if k.spin > 0: top *= .2
	var slip := angle_difference(k.va, k.th)
	k.v += (top - k.v) * dt * ((1.0 * st.acc if k.v < top else 1.1) + (2.2 if pw > 1 and k.v < top else 0.0) + (2.5 if k.spin > 0 else 0.0))
	var u := clampf(k.v / 12, 0, 1)
	# 드리프트 시작과 끝
	var fly := k.air > 0
	if in_drift and not fly and k.drift == 0 and absf(k.steer) > .3 and k.v > 14 and k.spin <= 0:
		k.drift = 1 if k.steer > 0 else -1
		k.drift_t = 0
		k.combo = k.since < 1.0
		ev.append(["drift", k, ""])
	if k.drift != 0:
		k.drift_t += dt
		var q := k.steer * k.drift # 안쪽으로 꺾으면 +
		k.th += k.drift * (1.25 + q * 1.0) * st.turn * u * dt
		var rate := 2.5 * lerpf(1, rain, .6)
		k.va += slip * rate * dt
		k.v -= k.v * absf(slip) * .13 * dt
		slip = angle_difference(k.va, k.th)
		var add: float = clampf(absf(slip), 0, .85) * .95 * st.gauge * dt * k.v / D.TOP
		if st.chain and k.combo: add *= 1 + .6 * st.chain
		charge(k, add)
		if not in_drift or k.spin > 0 or slip * k.drift < -.05:
			if k.drift_t > .4 and k.spin <= 0:
				k.snap = [.45, .75, 1.05][level(k)] + .14 * st.snap # 길게 끌수록 오래 간다
				ev.append(["snap", k, ["", "좋은 드리프트!", "완벽한 드리프트!"][level(k)]])
			k.drift = 0
			k.since = 0
	else:
		k.th += k.steer * lerpf(1.7, 1.12, clampf(k.v / D.TOP, 0, 1)) * st.turn * u * dt
		if not fly: k.va += angle_difference(k.va, k.th) * minf(1, dt * lerpf(4, 9, clampf(k.since * 2.5, 0, 1)) * rain)
		if in_drift and in_steer == 0: k.v -= k.v * .5 * dt # 드리프트만 누르면 제동
	k.pos += Vector2.from_angle(k.va) * k.v * dt
	var q2 := track.locate(k.pos, k.s)
	var before := k.prog
	k.prog += wrapf(q2.x - k.s, -track.length / 2, track.length / 2)
	k.s = q2.x
	k.lat = q2.y
	var lim := D.HALF - 1.1
	if absf(k.lat) > lim: # 벽
		var ta := track.angle(k.s)
		var into := angle_difference(ta, k.va) * signf(k.lat)
		k.lat = lim * signf(k.lat)
		k.pos = track.at(k.s, k.lat)
		if into > 0:
			if k.bump <= 0 and into > .12:
				ev.append(["wall", k, ""])
				k.bump = .3
			k.v *= 1 - clampf(into * .85, .01, .55) * st.wall
			k.va = ta - signf(k.lat) * minf(into * .35, .2)
			k.th = lerp_angle(k.th, k.va, .5)
			if into > .45: k.drift = 0
	pass_line(k, before)
	var off := angle_difference(track.angle(k.s), k.th)
	k.wrong = k.wrong + dt if absf(off) > 2.0 and k.spin <= 0 else 0.0
	if k.wrong > 1.0: # 거꾸로 달리면 바로 돌려세운다
		k.wrong = 0
		k.th = track.angle(k.s)
		k.va = k.th
		k.drift = 0
		ev.append(["turn", k, "이쪽이야!"])
	# 버튼
	if in_boost and k.stock > 0 and k.boost <= 0 and k.spin <= 0:
		k.stock -= 1
		k.boost = st.tank
		ev.append(["boost", k, ""])
	if in_item and k.item != "" and k.spin <= 0: use(k)
	# 꼬리물기
	var tail := false
	for o in karts:
		var gap := o.prog - k.prog
		if o != k and gap > 3 and gap < 20 and absf(o.lat - k.lat) < 2.6: tail = true
	k.draft = minf(1, k.draft + dt * 1.3) if tail and k.v > 22 else maxf(0, k.draft - dt * 2)
	if k.draft > .5 and st.draft: charge(k, .09 * st.draft * dt)

# 드리프트 단계: 0 기본, 1 파란 불꽃, 2 주황 불꽃
func level(k: Kart) -> int:
	return 2 if k.drift_t > 1.7 else 1 if k.drift_t > .95 else 0

func charge(k: Kart, x: float) -> void:
	k.gauge += x
	if k.gauge >= 1:
		if k.stock < st.rack:
			k.gauge -= 1
			k.stock += 1
			ev.append(["stock", k, ""])
		else: k.gauge = 1

func step_ai(k: Kart, dt: float) -> void:
	var b := track.bend(k.s + k.v * .25, 26)
	var skill := k.skill
	if k == me: skill = 1.0
	var top := D.TOP * skill
	var corner := sqrt(43.0 * skill * skill / maxf(absf(b), .001))
	if not demo and k != me and me.done == 0: # 너무 벌어지지 않게 살짝 맞춘다
		top *= 1 + clampf((me.prog - k.prog) / 900, -.05, .05)
	if k.boost > 0: top *= 1.25
	top = minf(top, corner * (1.12 if k.boost > 0 else 1.0))
	if k.pull > 0: top *= 1.22
	if k.slow > 0: top *= .62
	if k.spin > 0: top *= .15
	if conf.get("rain", false): top *= .97
	k.v += (top - k.v) * dt * (1.0 if k.v < top else 3.0)
	k.drift = int(signf(b)) if absf(b) > .026 and k.v > 16 else 0
	k.think -= dt
	if k.think <= 0:
		k.line = randf_range(-1, 1)
		k.think = randf_range(5, 10)
		if absf(b) < .02: k.boost = 1.6
		if k.boss >= 0 and time > 4:
			k.think = randf_range(4.5, 6.5)
			if k.boss == 0: for i in 3: traps.append({"s": k.s - 4 - i, "lat": clampf(k.lat + (i - 1) * 4, -7, 7), "k": "peel", "by": k, "t": 25.0})
			elif k.boss == 1: traps.append({"s": k.s - 5, "lat": k.lat, "k": "oil", "by": k, "t": 25.0})
			else:
				k.boost = 2.2
				if me.prog > k.prog: fire(k)
	var want := clampf(k.line * 5.0 + b * 170, -6.6, 6.6)
	for t in traps: # 함정 피하기
		var gap := fposmod(t.s - k.s, track.length)
		if gap < 24 and absf(t.lat - k.lat) < 2.6 and (k.id * 7 + int(t.s)) % 10 < 7: want = t.lat + (4 if k.lat > t.lat else -4)
	k.lat = clampf(k.lat + clampf(want - k.lat, -1, 1) * dt * 4.5 * clampf(k.v / 15, 0, 1), -7.6, 7.6)
	var before := k.prog
	k.prog += k.v * dt / maxf(.5, 1 - k.lat * track.curv[track.idx(k.s)])
	k.s = fposmod(k.prog, track.length)
	k.pos = track.at(k.s, k.lat)
	var ta := track.angle(k.s)
	k.va = ta
	k.th = lerp_angle(k.th, ta + clampf(b * 14, -.65, .65), minf(1, dt * 6))
	pass_line(k, before)
	if k.item != "":
		k.item_t -= dt
		if k.item_t <= 0: use(k)

func touch(dt: float) -> void: # 카트끼리 부딪힘
	for i in karts.size():
		for j in range(i + 1, karts.size()):
			var a := karts[i]
			var b := karts[j]
			var d := a.pos - b.pos
			var l := d.length()
			if l > 2.7 or l < .01: continue
			for p in [[a, b], [b, a]]:
				var k: Kart = p[0]
				var o: Kart = p[1]
				var side := signf(k.lat - o.lat) if absf(k.lat - o.lat) > .1 else 1.0
				if k.player and k.done == 0:
					k.pos += (k.pos - o.pos) / l * (2.7 - l) * .4
					if k.prog < o.prog and absf(k.lat - o.lat) < 1.6: k.v = minf(k.v, maxf(o.v * 1.03, k.v - 14 * dt))
					if k.bump <= 0:
						k.bump = .5
						ev.append(["bump", k, ""])
				else: k.lat = clampf(k.lat + side * dt * 9, -7.6, 7.6)
			for p in [[a, b], [b, a]]:
				if p[0] == me and me.player and st.bumper and me.boost > 0: hit(p[1], "범퍼")
	if me.player and st.flame and me.boost > 0:
		for k in karts:
			if k != me and me.prog - k.prog > 0 and me.prog - k.prog < 14 and absf(k.lat - me.lat) < 3.5: k.slow = maxf(k.slow, .8)

func hit(k: Kart, why: String) -> void:
	if k.safe > 0 or k.spin > 0: return
	if k.shield > 0 or k.guard > 0:
		if k.shield <= 0: k.guard -= 1
		k.shield = 0
		k.safe = 1.0
		ev.append(["block", k, "막았다!" if k == me else ""])
		return
	k.spin = 1.05
	k.boost = 0
	k.snap = 0
	k.drift = 0
	ev.append(["hit", k, why])

func roll_item(k: Kart) -> String:
	var far := float(k.rank - 1) / maxf(1, karts.size() - 1) # 뒤처질수록 공격 아이템
	var w := {"rocket": .5 + far, "peel": 1.2 - far, "shield": 1.1 - far * .6, "magnet": .3 + far, "storm": .05 + far * .6, "boost": .7}
	var x := randf() * float(w.values().reduce(func(a, b): return a + b))
	for i in w:
		x -= w[i]
		if x <= 0: return i
	return "boost"

func fire(k: Kart) -> void:
	var to: Kart = null
	for o in karts:
		if o.rank == k.rank - 1: to = o
	if to == null: return
	rockets.append({"s": k.prog + 3, "lat": k.lat, "to": to, "by": k, "t": 6.0})
	ev.append(["rocket", to, "로켓이 온다!" if to == me else ""])

func use(k: Kart) -> void:
	var i := k.item
	if i == "rocket" and k.rank == 1: i = "shield"
	k.item = ""
	k.item_t = 0
	match i:
		"rocket": fire(k)
		"peel": traps.append({"s": k.s - 3.5, "lat": k.lat, "k": "peel", "by": k, "t": 40.0})
		"shield": k.shield = 5.0
		"magnet": k.pull = 2.4
		"boost": k.boost = st.tank if k == me else 2.0
		"storm":
			for o in karts:
				if o.rank < k.rank and o.done == 0:
					if o.shield > 0 or o.guard > 0: hit(o, "")
					else: o.slow = 2.0
					if o == me: ev.append(["storm", o, "먹구름!"])
	ev.append(["use", k, i])

func things(dt: float) -> void:
	for k in karts:
		if k.air > 0 or k.spin > 0: continue
		for p in pads:
			if near(k, p.s, p.lat, 2.3) and k.snap < .5:
				k.snap = .95
				if k != me or not me.player: k.boost = maxf(k.boost, .8)
				ev.append(["pad", k, ""])
		for r in ramps:
			if near(k, r.s, 0, 3.4) and k.v > 16:
				k.air = AIR
				k.drift = 0
				ev.append(["jump", k, ""])
	for b in boxes:
		b.off -= dt
		if b.off > 0: continue
		for k in karts:
			if near(k, b.s, b.lat, 2.0):
				b.off = 3.5
				if k.item == "" and k.done == 0:
					k.item = roll_item(k)
					k.item_t = randf_range(1.2, 4)
					ev.append(["box", k, ""])
				break
	if me.player and me.done == 0:
		for c in coins:
			c.off -= dt
			if c.off <= 0 and near(me, c.s, c.lat, 1.9 + 1.8 * st.magnet):
				c.off = 14.0
				me.coins += 1
				ev.append(["coin", me, ""])
	for t in traps:
		t.t -= dt
		for k in karts:
			if k.safe <= 0 and k.spin <= 0 and k.air <= 0 and near(k, t.s, t.lat, 1.7 if t.k == "peel" else 2.9) and not (k == t.by and t.k == "oil") and time > 1:
				if k == t.by and t.t > 38.5: continue
				hit(k, "바나나" if t.k == "peel" else "기름")
				t.t = 0
	traps = traps.filter(func(t): return t.t > 0)
	for r in rockets:
		r.t -= dt
		r.s += dt * 62
		r.lat = lerpf(r.lat, r.to.lat, minf(1, dt * 4))
		if r.s >= r.to.prog - 1.5:
			hit(r.to, "로켓")
			r.t = 0
	rockets = rockets.filter(func(r): return r.t > 0)

func near(k: Kart, s: float, lat: float, r: float) -> bool:
	return absf(k.lat - lat) < r and absf(wrapf(k.s - s, -track.length / 2, track.length / 2)) < 1.6
