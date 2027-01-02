class_name Rigs
extends RefCounted
# 보스 무대의 장치 넷. 보스가 가까이 있을 때 때리거나, 돌진하는 보스가 들이받으면 터진다.
# 보스는 잠깐 비틀거리고, 보스마다 딸린 효과가 다르다. 쓰고 나면 한참 뒤에 다시 선다
const NEAR := 7.5   # 보스가 이 안에 있어야 듣는다
const HURT := .035  # 보스 생명력에서 깎는 몫
const REST := 9.0   # 한 번 터진 뒤 다른 장치가 들을 때까지
const BACK := 26.0  # 쓴 장치가 다시 설 때까지
const AT := [Vector2(-10.5, -5.6), Vector2(10.5, -5.6), Vector2(-10.5, 6.0), Vector2(10.5, 6.0)]
var a: Arena
var id := ""        # 보스. 비어 있으면 장치가 없는 방
var list := []      # [자리, 다시 서기까지, 흔들림]
var cool := 0.0
var used := 0

func _init(ar: Arena) -> void: a = ar
func clear() -> void:
	id = ""
	list.clear()
	cool = 0
	used = 0
func set_up(boss: String) -> void:
	id = boss
	for q in AT:
		list.append([q, 0.0, 0.0])
		a.rocks.append([q, .8, ""])
func boss() -> Foe:
	for f in a.foes: if f.boss and not f.dead and f.born <= 0: return f
	return null
func ready(o: Array) -> bool:
	if o[1] > 0 or cool > 0: return false
	var b := boss()
	return b != null and b.p.distance_to(o[0]) < NEAR
func tick(dt: float) -> void:
	if not id: return
	cool -= dt
	for o in list:
		o[2] = maxf(0, o[2] - dt)
		if o[1] <= 0: continue
		o[1] -= dt
		if o[1] <= 0: a.fx.puff(o[0], Color.WHITE, 6, .8)
	var b := boss()
	if b and b.mode == "dash": for o in list: if b.p.distance_to(o[0]) < b.r + 1.5 and ready(o): return burst(o)
func poke(q: Vector2, r: float) -> void: # 주인공의 공격이 닿았다
	for o in list:
		if o[0].distance_to(q) > r + .9: continue
		if ready(o): return burst(o)
		if o[1] <= 0: o[2] = .2
func burst(o: Array) -> void:
	var b := boss()
	var q: Vector2 = o[0]
	o[1] = BACK
	cool = REST
	used += 1
	a.calm(b)
	b.plan.clear()
	if b.under > 0: b.rise()
	b.mode = "move"
	b.busy = .5
	b.stun = 2.2
	var d := (b.p - q).normalized()
	match id:
		"cake":
			a.fx.lane(q, d, b.p.distance_to(q), 2.0, Color("ffd060"), .4)
			b.burn = 4.0
		"mole":
			a.fx.ring(q, NEAR, Color("ffe070"), .6)
			a.sfx.play("bolt", .5)
			b.stun = 3.0
		"sundae":
			a.fx.link(q, b.p, Color("d8f6ff"))
			b.slow = 6.0
		"gelato":
			for f in a.foes.duplicate(): if f.id == "fake": a.kill(f, true)
			for s in a.shots.duplicate(): if s.has("dmg"): # 탄을 되돌린다
				a.shots.erase(s)
				a.shot({"p": s.p, "v": (b.p - s.p).normalized() * 15, "r": .4, "m": .6, "life": 1.6, "mesh": "candy", "homing": 9.0, "sec": true, "push": 0.0})
			a.fx.link(q, b.p, Color("fff0a0"))
		"dragon":
			a.zones.clear()
			for i in 5: a.fx.disc(q + d * i * 1.5, 1.8, Color("fffdf6"), .5)
			a.hero.heal(a.hero.st.hp * .08)
		"fondue":
			a.pools.clear()
			a.fx.link(q, b.p, Color("c4f0ff"))
			b.slow = 4.0
		"moon":
			a.fx.link(q, b.p, Color("fffaf0"))
			b.slow = 5.0
			b.stun = 2.8
		"whale": # 바람이 고래를 돌려세우고 탄을 날려 버린다
			for s in a.shots.duplicate(): if s.has("dmg"): a.shots.erase(s)
			for i in 3: a.fx.ring(b.p, 3.0 + i * 2, Color("d8ecff"), .5 + i * .15)
			b.stun = 3.2
		"pancake", "penguin", "train": # 미끄러져 넘어진다
			a.zones.clear()
			for i in 4: a.fx.disc(q + d * i * 1.8, 1.6, Color("fff0b0"), .5)
			b.stun = 3.2
		"queenbee", "clown", "genie", "ballet": # 날리던 것이 모두 멎는다
			for s in a.shots.duplicate(): if s.has("dmg"): a.shots.erase(s)
			for i in 3: a.fx.ring(q, 3.0 + i * 2.5, Color("fff6d0"), .5 + i * .15)
			b.slow = 4.0
			b.stun = 2.8
		"toast":
			a.zones.clear()
			a.fx.link(q, b.p, Color("fff070"))
			b.stun = 3.2
		"rex":
			a.hero.heal(a.hero.st.hp * .06)
			b.slow = 6.0
			b.stun = 2.6
		"snowman", "yeti", "golem": # 녹거나 그을린다
			a.pools.clear()
			a.fx.lane(q, d, b.p.distance_to(q), 2.0, Color("ffd060"), .4)
			b.burn = 6.0
		"harp", "eclair": # 쏘던 빛이 되돌아간다
			for s in a.shots.duplicate(): if s.has("dmg"):
				a.shots.erase(s)
				a.shot({"p": s.p, "v": (b.p - s.p).normalized() * 15, "r": .4, "m": .6, "life": 1.6, "mesh": "candy", "homing": 9.0, "sec": true, "push": 0.0})
			a.fx.link(q, b.p, Color("fff0a0"))
			a.fx.bolt(b.p)
			b.stun = 2.6
		"pepper":
			a.zones.clear()
			a.pools.clear()
			for i in 5: a.fx.disc(q + d * i * 1.5, 1.8, Color("fffdf6"), .5)
			b.slow = 6.0
		"kraken":
			a.pools.clear()
			a.fx.link(q, b.p, Color("e8f0ff"))
			b.stun = 3.6
		"night":
			for s in a.shots.duplicate(): if s.has("dmg"): a.shots.erase(s)
			a.zones.clear()
			a.fx.lane(q, d, b.p.distance_to(q), 2.0, Color("fff0a0"), .4)
			b.burn = 4.0
	a.fx.disc(q, 2.6, Color("fff6d0"), .35)
	a.fx.candy(q, 30, 11)
	a.fx.candy(b.p, 20, 9)
	a.fx.text(b.p, "비틀비틀!", Color("ffe070"), 60, b.r * 3.4)
	a.fx.jolt(.7)
	a.slowmo = maxf(a.slowmo, .2)
	a.sfx.play("boom", 1.2)
	b.struck()
	b.hp = maxf(1 if b.raged else b.top * D.TURN, b.hp - b.top * HURT) # 숨통은 직접 끊는다
func draw(c: CanvasItem, o: Array) -> void:
	var q: Vector2 = o[0] * Art.U
	Art.put(c, "shade", q, Vector2.ONE * 1.6, 0, Color(.2, .05, .25, .26))
	Art.put(c, "rig_" + D.RIG[id][0] + ("_x" if o[1] > 0 else ""), q + Vector2(sin(o[2] * 60) * 2 if o[2] > 0 else 0.0, 0))
	if ready(o): Art.put(c, "rigmark", q - Vector2(0, 70 + 4 * absf(sin(a.clock * 6))), Vector2.ONE * 1.2)
