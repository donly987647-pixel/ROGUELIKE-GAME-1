class_name Quirk
extends RefCounted
# 유물의 색다른 힘. 때릴 때, 처치할 때, 대시할 때마다 무엇이 벌어지는지 한곳에 모았다. 이름은 relics.gd의 fx

static func power(a: Arena, f: Foe, o: Dictionary) -> float: # 이 타격에 곱할 배율
	var h := a.hero
	var x := 1.0
	var d := h.p.distance_to(f.nearest(h.p)) - f.r
	if h.fx("sniper") and d > 5: x *= 1.3
	if h.fx("duel") and d < 2.6: x *= 1.3
	if h.fx("focus"): x *= 1.0 + minf(.4, .04 * f.scar)
	if h.fx("hale") and h.hp >= h.st.hp * .9: x *= 1.3
	if h.fx("crowd"): x *= 1.0 + minf(.6, .06 * h.around)
	if h.fx("lonely") and a.foes.size() == 1 and a.waves.is_empty(): x *= 1.7
	if h.fx("exploit") and (f.slow > 0 or f.burn > 0 or f.frozen > 0): x *= 1.3
	if h.fx("runner") and (a.pad.move.length() > .3 or h.dash > 0): x *= 1.25
	if h.fx("snow"): x *= 1.0 + minf(.6, .03 * int(a.v.run.get("snow", 0)))
	if h.fx("laststand") and h.hp < h.st.hp * .4: x *= 1.4
	if h.fx("elitebane") and (f.boss or f.elite): x *= 1.35
	if h.star > 0: x *= 1.5
	return x

static func hit(a: Arena, f: Foe, o: Dictionary, crit: bool) -> void: # 직접 때렸다
	var h := a.hero
	f.scar += 1
	if o.get("main"):
		Own.on(h, "hit")
		if crit: Own.on(h, "crit")
	if crit and h.fx("critfeed"): h.feed(h.st.hp * .004)
	if h.fx("knock") and randf() < .12 and not f.boss and not f.elite and h.wake("knock"):
		f.stun = maxf(f.stun, .9)
		a.calm(f)
		if f.mode == "wind": f.rest(.3)
		a.fx.text(f.p, "뿅!", Color("ffe070"), 34, 2.2)
	if crit and h.fx("icecrit") and not f.boss and randf() < .25 and h.wake("icecrit"): f.chill()
	if h.fx("tempo") and o.get("main") and not o.get("sec"): # 기본 공격 10번마다
		h.taps += 1
		if h.taps % 10 == 0 and h.wake("tempo"): h.buzz = 3.0
	if crit and h.fx("splinter") and randf() < .25 and h.wake("splinter"): spray(a, f.p, 2, .7, "orb1")
	if h.fx("mark") and not f.primed and h.wake("mark"):
		f.primed = true
		var who := f.get_instance_id()
		a.later(1.5, func():
			if not is_instance_id_valid(who): return
			var g: Foe = instance_from_id(who)
			if g.dead: return
			g.primed = false
			a.fx.disc(g.p, 2.4, Color("ffd060"), .28)
			a.fx.candy(g.p, 10, 8)
			a.sfx.play("boom", 1.5)
			a.strike(g.p, 2.4, 1.6, {"sec": true, "mute": true, "push": 5}))
	if h.fx("pinball") and randf() < .15 and a.shots.size() < 90 and h.wake("pinball"):
		a.shot({"p": h.p, "v": Vector2.from_angle(randf() * TAU) * 17, "r": .45, "m": .8, "life": 2.4, "mesh": "orb%d" % (randi() % 3), "pierce": 8, "bounce": 5, "again": .6, "sec": true, "push": 2.0})

static func spray(a: Arena, at: Vector2, n: int, m: float, mesh: String) -> void: # 적을 쫓아가는 작은 탄
	if a.shots.size() > 90: return
	var t := randf() * TAU
	for i in n: a.shot({"p": at, "v": Vector2.from_angle(t + TAU * i / n) * 13, "r": .4, "m": m, "life": 2.0, "mesh": mesh, "homing": 8.0, "sec": true, "push": 1.0})

static func kill(a: Arena, f: Foe) -> void:
	var h := a.hero
	var at := f.p
	Own.on(h, "kill")
	if h.fx("frostkill") and h.wake("frostkill"): a.later(.06, func():
		a.fx.ring(at, 2.8, Color("bfeeff"), .35)
		a.fx.burst(at, Color("dff6ff"), 10, 8)
		a.strike(at, 2.8, .6, {"sec": true, "mute": true, "ice": 3, "push": 1}))
	if h.fx("burnkill") and h.wake("burnkill"): for g in a.foes: if not g.gone() and g.p.distance_to(at) < 3.4: g.burn = 3.0
	if h.fx("rush") and h.wake("rush"): h.hurry = 3.0
	if h.fx("snackkill") and randf() < .05 and h.wake("snackkill"): a.put({"snack": .06}, at, 2.0)
	if h.fx("swarm") and randf() < .15 and h.wake("swarm"): spray(a, at, 4, .8, "orb1")
	if h.fx("killheal") and a.v.run.kills % 10 == 0 and h.wake("killheal"): h.heal(h.st.hp * .04)
	if h.fx("party") and a.v.run.kills % 25 == 0 and h.wake("party"):
		a.fx.text(h.p, "불꽃놀이!", Color("ffe070"), 50, 3.2)
		a.fx.jolt(.5)
		for i in 5: a.later(i * .12, func():
			var q := h.p + Vector2.from_angle(i * 1.257) * (0.0 if i == 0 else 5.0)
			a.fx.ring(q, 6, [Color("ff8ac0"), Color("ffe070"), Color("8ae0ff")][i % 3], .5)
			a.fx.candy(q, 26, 13)
			a.sfx.play("boom", 1.2 + i * .1)
			a.strike(q, 6, 1.6, {"sec": true, "mute": true, "push": 6}))

static func room(a: Arena) -> void: # 방에 들어섰다
	a.later(1.0, func(): Own.on(a.hero, "room"))
	if a.hero.fx("lunchbox") and a.hero.wake("lunchbox"): a.hero.plates += 1
	if a.hero.fx("barrage"): a.later(.9, func():
		if a.live and a.foes and a.hero.wake("barrage"): spray(a, a.hero.p, 12, 1.0, "candy"))
static func cleared(a: Arena) -> void: # 방을 깼다
	var run := a.v.run
	if a.hero.fx("clearheal") and a.hero.wake("clearheal"): a.hero.heal(a.hero.st.hp * .08)
	if a.hero.fx("snow"): run.snow = int(run.get("snow", 0)) + 1
	if a.hero.fx("interest") and run.gold >= 13 and a.hero.wake("interest"):
		var n := roundi(run.gold * .08)
		run.gold += n
		a.fx.text(a.hero.p, "이자 +%d" % n, Color("ffe070"), 26, 2.0)

static func dash(h: Hero) -> void:
	var a := h.a
	Own.on(h, "dash")
	if h.fx("longdash"): h.dash_v *= 1.3
	if h.fx("ambush"): h.sneak = 1.0
	h.cut.clear()
	if h.fx("frostdash") and h.wake("frostdash"):
		var q := h.p
		a.fx.disc(q, 2.8, Color("bfeeff"), .35)
		a.fx.ring(q, 2.8, Color.WHITE, .3)
		a.strike(q, 2.8, .7, {"sec": true, "mute": true, "ice": 3, "push": 1})
static func rush(h: Hero) -> void: # 대시하는 동안
	if not h.fx("charge"): return
	for f in h.a.foes.duplicate():
		if f.gone() or f in h.cut or h.p.distance_to(f.nearest(h.p)) > f.r + 1.1: continue
		h.cut.append(f)
		h.a.hurt(f, 1.9, {"sec": true, "push": 8}, h.dash_dir)

static func skill(h: Hero, i: int) -> void: # 기술을 썼다
	var a := h.a
	Own.on(h, "skill")
	if h.fx("caffeine") and h.wake("caffeine"): h.buzz = 3.0
	if h.fx("aftershock") and h.wake("aftershock"):
		var q := h.p
		a.later(.45, func():
			if not a.live: return
			a.fx.disc(q, 3.4, Color("ffe0a0"), .3)
			a.fx.ring(q, 3.4, Color("ffb050"), .4)
			a.sfx.play("slam", 1.2)
			a.strike(q, 3.4, 1.5, {"sec": true, "mute": true, "push": 9}))
	if h.fx("skybolt") and h.wake("skybolt"):
		var l := a.foes.filter(func(f): return not f.gone() and f.p.distance_to(h.p) < 14)
		l.shuffle()
		for k in mini(3, l.size()):
			var q: Vector2 = l[k].p
			a.later(.1 + k * .09, func():
				a.fx.bolt(q)
				a.sfx.play("bolt", 1.1)
				a.strike(q, 2.3, 1.6, {"sec": true, "mute": true}))
	if not h.fx("echo"): return
	h.casts += 1
	if h.casts % 3: return
	h.wake("echo")
	a.later(.5, func():
		if h.dead or not a.live: return
		h.begin("s%d" % (i + 1), .3, .0)
		h.act.done = true
		a.fx.text(h.p, "메아리!", Color("d8b8ff"), 40, 2.6)
		Moves.cast(h, h.own[i]))

static func ult(h: Hero) -> void:
	var a := h.a
	Own.on(h, "ult")
	if h.fx("ultbuff") and h.wake("ultbuff"): h.star = 8.0
	if h.fx("ultclone") and h.wake("ultclone"): for i in 3: h.clones.append([h.p + Vector2.from_angle(i * 2.1) * 1.6, 7.0, .2 + i * .12, h.face])
	if h.fx("ultmeteor") and h.wake("ultmeteor"): for i in 14: a.later(.2 + i * .14, func():
		var l := a.foes.filter(func(f): return not f.gone())
		if l: a.falls.append([(l.pick_random() as Foe).p, .45]))

static func soften(h: Hero, dmg: float) -> float: # 맞기 직전. 0이면 피했다
	var a := h.a
	if h.fx("dodge") and randf() < .12 and h.wake("dodge"):
		h.safe = .4
		a.fx.text(h.p, "휙!", Color("fff0a0"), 44, 2.2)
		a.sfx.play("graze")
		return 0.0
	if h.fx("laststand") and h.hp < h.st.hp * .4: dmg *= .75
	if h.fx("helmet") and not h.capped and h.wake("helmet"):
		h.capped = true
		dmg *= .3
		a.fx.ring(h.p, 2, Color.WHITE, .3)
	if h.fx("bribe"):
		var n := roundi(12 * D.rich(a.v.run))
		if a.v.run.gold >= n and h.wake("bribe"):
			a.v.run.gold -= n
			dmg *= .5
			a.fx.burst(h.p, Color("ffd23f"), 12, 7)
			a.sfx.play("coin", .8)
	return dmg
static func hurt(h: Hero) -> void: # 맞았다
	var a := h.a
	Own.on(h, "hurt")
	if h.fx("revenge") and h.wake("revenge"): for i in 8: a.shot({"p": h.p, "v": Vector2.from_angle(TAU * i / 8) * 13, "r": .4, "m": 1.1, "life": 2.0, "mesh": "candy", "homing": 8.0, "sec": true, "push": 1.0})
	if h.fx("emergency") and not h.aided and h.hp > 0 and h.hp < h.st.hp * .3 and h.wake("emergency"):
		h.aided = true
		h.heal(h.st.hp * .25)
		a.fx.ring(h.p, 3, Color("8cf0a0"), .5)
		a.fx.text(h.p, "응급 처치!", Color("a8f0b0"), 44, 2.6)
		a.sfx.play("heal")

static func due(h: Hero, k: String, gap: float, dt: float) -> bool: # gap초마다 한 번
	h.beat[k] = h.beat.get(k, gap * .6) - dt
	if h.beat[k] > 0: return false
	h.beat[k] = gap
	return true
static func tick(h: Hero, dt: float) -> void: # 저절로 벌어지는 일
	var a := h.a
	for k in ["hurry", "buzz", "star", "sneak"]: h.set(k, maxf(0, h.get(k) - dt))
	if h.fx("crowd"): h.around = a.foes.filter(func(f): return not f.gone() and f.p.distance_to(h.p) < 5.5).size()
	Own.tick(h, dt)
	if not a.live or a.foes.is_empty(): return
	if h.fx("toaster") and due(h, "toast", 3, dt) and h.wake("toaster"):
		var t := randf() * TAU
		for i in 6: a.shot({"p": h.p, "v": Vector2.from_angle(t + TAU * i / 6) * 15, "r": .5, "m": 1.1, "life": .9, "mesh": "bread", "pierce": 2, "sec": true, "push": 4.0})
		a.sfx.play("pick", .8)
	if h.fx("bowling") and due(h, "bowling", 5, dt):
		var t := a.closest(h.p, 14)
		if t and h.wake("bowling"):
			a.shot({"p": h.p, "v": (t.p - h.p).normalized() * 13, "r": 1.1, "m": 2.0, "life": 1.8, "mesh": "r_bowling", "pierce": 99, "sec": true, "push": 9.0})
			a.sfx.play("stamp", .7)
	if h.fx("yoyo") and due(h, "yoyo", 2, dt):
		var t := a.closest(h.p, 11)
		if t and h.wake("yoyo"):
			var s := {"p": h.p, "v": (t.p - h.p).normalized() * 19, "r": .7, "m": 1.3, "life": 1.05, "mesh": "r_yoyo", "pierce": 99, "sec": true, "push": 2.0}
			a.shot(s)
			a.later(.5, func():
				s.seen.clear()
				s.v = (h.p - s.p).normalized() * 21)
	if h.fx("speaker") and due(h, "speaker", 5, dt) and h.wake("speaker"):
		a.fx.ring(h.p, 5.5, Color("8cd8ff"), .45)
		a.fx.ring(h.p, 3.5, Color("ffe070"), .35)
		a.sfx.play("slam", 1.4)
		for s in a.shots.duplicate(): if s.has("dmg") and not s.has("roll") and s.p.distance_to(h.p) < 5.5:
			a.shots.erase(s)
			a.fx.star(s.p, Color("c8f4ff"), .8, .5)
		a.strike(h.p, 5.5, 1.5, {"sec": true, "mute": true, "push": 11})
	if h.fx("snowman") and due(h, "snowman", 4, dt):
		var t := a.closest(h.p, 10)
		if t and h.wake("snowman"):
			a.fx.link(h.p, t.p, Color("bfeeff"))
			if t.boss: t.slow = 2.5
			else: t.chill()
			a.fx.burst(t.p, Color("dff6ff"), 14, 7)
			a.sfx.play("crack", 1.7)
	if h.fx("raincloud"):
		var t := a.closest(h.cloud if h.cloud != Vector2.INF else h.p, 16)
		if h.cloud == Vector2.INF: h.cloud = h.p
		if t: h.cloud = h.cloud.move_toward(t.p, dt * 6.5)
		if due(h, "cloud", 1.1, dt) and t and t.p.distance_to(h.cloud) < 2.4:
			a.fx.bolt(h.cloud)
			a.sfx.play("bolt", 1.4)
			a.strike(h.cloud, 2.1, 1.3, {"sec": true, "mute": true})
	if h.fx("billiard") and (not h.ball or h.ball not in a.shots):
		h.ball = {"p": h.p, "v": Vector2.from_angle(randf() * TAU) * 14, "r": .85, "m": 1.2, "life": 99.0, "mesh": "r_billiard", "pierce": 9999, "bounce": 9999, "again": .5, "sec": true, "push": 5.0}
		a.shot(h.ball)

static func draw(c: CanvasItem, h: Hero, q: Vector2) -> void:
	if h.cloud != Vector2.INF and h.a.live:
		var o := h.cloud * Art.U
		Art.put(c, "shade", o, Vector2.ONE, 0, Color(.1, .1, .3, .25))
		Art.put(c, "r_raincloud", o + Vector2(0, -46 + sin(h.clock * 3) * 3), Vector2.ONE * 1.2)
	if h.star > 0: Art.put(c, "glow", q - Vector2(0, 14), Vector2.ONE * 1.9, 0, Color(1, .85, .3, .3 + .15 * sin(h.clock * 9)))
