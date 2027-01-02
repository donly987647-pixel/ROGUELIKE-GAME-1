class_name Pet
extends RefCounted
# 주인공을 따라다니는 펫. 다치지 않고, 적의 눈길도 끌지 않는다. 숫자는 D.PET에 있다
var a: Arena
var id := ""
var lv := 1
var p := Vector2.ZERO
var pace := 0.0
var left := false
var cool := 1.0
var hop := 0.0    # 무언가 하는 몸짓
var clock := 0.0
var bag: Variant = null # 물어 오려는 것

func _init(ar: Arena) -> void: a = ar
func set_up() -> void: # 방에 들어서거나 펫을 바꿨을 때
	var new: String = a.v.save.pet if D.PET.has(a.v.save.pet) else ""
	lv = maxi(1, a.v.pet_level(new)) if new else 1
	if new != id or p.distance_to(a.hero.p) > 6: p = a.hero.p + Vector2(-1.3, .5)
	id = new
	bag = null
	cool = minf(cool, 1.0)
func power() -> float: return D.pet_num(D.PET[id].pow, lv) / 100.0 * (2.0 if a.hero.fx("petpow") else 1.0)

func tick(dt: float) -> void:
	if not id: return
	clock += dt
	hop = maxf(0, hop - dt)
	var h := a.hero
	var to: Vector2 = h.p + Vector2(1.35 if h.left else -1.35, .45)
	var go := 9.0
	if D.PET[id].get("act", "") == "fetch" and not a.home:
		if bag == null or bag not in a.drops: bag = prey()
		if bag != null:
			to = bag.at
			go = 13.0
			if p.distance_to(to) < .7:
				hop = .25
				a.gather(bag)
				bag = null
	var d := to - p
	var v := Vector2.ZERO
	if d.length() > 14: p = to # 너무 멀어지면 곁으로
	elif d.length() > .35: v = d.normalized() * minf(go * (1.6 if d.length() > 4 else 1.0), d.length() * 6)
	p += v * dt
	pace = lerpf(pace, v.length(), minf(1, dt * 10))
	if absf(v.x) > .8: left = v.x < 0
	elif pace < 1: left = h.left
	if a.home or h.dead or not D.PET[id].has("pow"): return
	cool -= dt
	if cool <= 0: work()

func prey() -> Variant: # 멀리 떨어진 골드. 장비는 주인이 보고 줍는다
	var best: Variant = null
	var far := 14.0
	for o in a.drops:
		if o.has("it") or o.t < .6: continue
		var k: float = o.at.distance_to(p)
		if k < far:
			far = k
			best = o
	return best

func work() -> void:
	var o: Dictionary = D.PET[id]
	if o.act == "heal": # 물을 뿜어 낫게 한다
		cool = o.cd
		if not a.live: return
		hop = .3
		a.hero.heal(a.hero.st.hp * .03 / D.MILD) # 적힌 그대로 3%
		a.fx.burst(a.hero.p, Color("a8e0ff"), 16, 6, 1.4)
		a.fx.ring(a.hero.p, 1.8, Color("a8f0c0"), .4)
		a.sfx.play("heal", 1.4)
		return
	var t := a.closest(p, {"fire": 5.0, "frost": 4.5, "stomp": 4.5, "nova": 5.0, "spike": 7.0}.get(o.act, 11.0))
	if not t:
		cool = .2
		return
	cool = o.cd
	hop = .3
	var d := (t.p - p).normalized()
	left = d.x < 0
	match o.act:
		"shoot": a.shot({"p": p + Vector2(0, -.3), "v": d * 16, "r": .4, "m": power(), "life": 1.4, "mesh": "candy", "homing": 9.0, "sec": true, "push": 1.0})
		"spike": for i in 8: a.shot({"p": p + Vector2(0, -.3), "v": Vector2.from_angle(TAU * i / 8 + d.angle()) * 15, "r": .35, "m": power(), "life": .7, "mesh": "candy", "sec": true, "push": 1.5})
		"bolt":
			var seen := []
			var at := p
			for i in 5:
				var best: Foe = null
				for f in a.foes: if not f.gone() and f not in seen and f.p.distance_to(at) < (11.0 if i == 0 else 6.0) and (not best or f.p.distance_to(at) < best.p.distance_to(at)): best = f
				if not best: break
				a.fx.link(at, best.p, Color("ffe850"))
				at = best.p
				seen.append(best)
			for f in seen: a.hurt(f, power(), {"sec": true, "push": 1.0}, d)
			a.sfx.play("bolt", 1.5)
		"bomb":
			var g := t.p
			a.fx.add({"k": "fall", "p": g, "c": Color.WHITE, "t": .4, "n": "r_acorn"})
			a.later(.4, func():
				a.fx.disc(g, 2.6, Color("ffd080"), .3)
				a.fx.candy(g, 14, 9)
				a.sfx.play("boom", 1.6)
				a.strike(g, 2.6, power(), {"sec": true, "push": 7}))
		"stomp":
			a.fx.disc(p, 4.5, Color(1, 1, 1, .5), .3)
			a.fx.ring(p, 4.6, Color("fff0f4"), .4)
			a.fx.jolt(.25)
			a.strike(p, 4.6, power(), {"sec": true, "stun": 1.0, "push": 6})
			a.sfx.play("slam", 1.5)
		"nova":
			a.fx.ring(p, 5.0, Color("ffb050"), .45)
			a.fx.disc(p, 4.8, Color(1, .75, .3, .5), .3)
			for f in a.foes: if not f.gone() and f.p.distance_to(p) < 5.0 + f.r: f.burn = maxf(f.burn, 3.0)
			a.strike(p, 5.0, power(), {"sec": true, "push": 4})
			a.sfx.play("boom", 1.7)
		"soul": for i in 2: a.shot({"p": p, "v": d.rotated(i * 1.2 - .6) * 11, "r": .45, "m": power(), "life": 2.2, "mesh": "soul", "homing": 9.0, "pierce": 2, "sec": true})
		"stars", "stars3":
			var m := power()
			for i in (3 if o.act == "stars3" else 2):
				var g: Foe = t if i == 0 else a.foes.pick_random()
				if g.gone(): continue
				var q := g.p
				a.later(.18 * i, func():
					a.fx.add({"k": "fall", "p": q, "c": Color.WHITE, "t": .35, "n": "meteor"})
					a.later(.35, func():
						a.fx.disc(q, 2.2, Color("ffe070"), .3)
						a.sfx.play("boom", 1.9)
						a.strike(q, 2.2, m, {"sec": true, "push": 3})))
		"moon":
			a.fx.lane(p, d, 11.0, 1.0, Color("e8e0ff"), .3)
			var n := 0
			for f in a.foes.duplicate():
				var e: Vector2 = f.p - p
				if n >= 3 or f.gone() or e.dot(d) < 0 or e.dot(d) > 11 or absf(e.cross(d)) > .7 + f.r: continue
				n += 1
				a.hurt(f, power(), {"sec": true, "push": 2.0}, d)
			a.sfx.play("cast", 1.5)
		"frost":
			a.fx.ring(p, 3.6, Color("bfeeff"), .4)
			a.fx.burst(p, Color("d8f6ff"), 14, 8)
			a.strike(p, 3.6, power(), {"sec": true, "slow": 2.5, "push": 4})
			a.sfx.play("cast", 1.3)
		"fire":
			for i in 4: a.fx.disc(p + d * (1.1 + i * 1.0), .7 + i * .2, Color("ffb050"), .22 + i * .05)
			for f in a.foes.duplicate():
				var e: Vector2 = f.p - p
				if f.gone() or e.length() > 5 + f.r or absf(d.angle_to(e)) > .55: continue
				a.hurt(f, power(), {"sec": true, "push": 3.0}, d)
				f.burn = maxf(f.burn, 3.0)
			a.sfx.play("dash", .7)

func show(l: Array, c: CanvasItem) -> void: # 발 높이에 맞춰 그릴 목록에 끼운다
	if not id: return
	l.append([p.y, func():
		var q := (p * Art.U).round()
		var run := pace > .8
		var fly: bool = D.PET[id].get("fly", false)
		var up := absf(sin(clock * 11)) * 4 if run and not fly else 7 + sin(clock * 5) * 2 if fly else 0.0
		if hop > 0: up += sin(hop / .3 * PI) * 6
		var z := Vector2(1, 1 + (.05 * sin(clock * 5) if not run else 0.0))
		if left: z.x = -z.x
		Art.put(c, "shade", q, Vector2.ONE * (.62 - up * .012), 0, Color(.2, .05, .2, .28))
		Art.put(c, "p_%s_%d" % [id, int(clock * (8 if run or fly else 2)) % 2], q - Vector2(0, up), z)])
