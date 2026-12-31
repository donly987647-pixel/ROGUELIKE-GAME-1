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
func power() -> float: return D.pet_num(D.PET[id].pow, lv) / 100.0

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

func prey() -> Variant: # 멀리 떨어진 골드와 재료. 장비는 주인이 보고 줍는다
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
	var t := a.closest(p, 5.0 if o.act == "fire" else 4.5 if o.act == "frost" else 11.0)
	if not t:
		cool = .2
		return
	cool = o.cd
	hop = .3
	var d := (t.p - p).normalized()
	left = d.x < 0
	match o.act:
		"shoot": a.shot({"p": p + Vector2(0, -.3), "v": d * 16, "r": .4, "m": power(), "life": 1.4, "mesh": "candy", "homing": 9.0, "sec": true, "push": 1.0})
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
		var fly: bool = id == "owl"
		var up := absf(sin(clock * 11)) * 4 if run and not fly else 7 + sin(clock * 5) * 2 if fly else 0.0
		if hop > 0: up += sin(hop / .3 * PI) * 6
		var z := Vector2(1, 1 + (.05 * sin(clock * 5) if not run else 0.0))
		if left: z.x = -z.x
		Art.put(c, "shade", q, Vector2.ONE * (.62 - up * .012), 0, Color(.2, .05, .2, .28))
		Art.put(c, "p_%s_%d" % [id, int(clock * (8 if run or fly else 2)) % 2], q - Vector2(0, up), z)])
