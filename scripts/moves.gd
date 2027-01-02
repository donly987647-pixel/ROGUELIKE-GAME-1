class_name Moves
extends RefCounted
# 무기 기술과 궁극기. 이름·재사용 시간·설명은 D.SKILL과 D.ULT에 있다.
const PINK := Color("ff90b8")
const SUN := Color("ffe070")
const SKY := Color("90e0ff")

static func cast(h: Hero, id: String) -> void:
	h.a.sfx.play("skill", 1.0 if h.act.id == "s1" else .85)
	match id:
		"spin": spin(h)
		"rush": rush(h)
		"gale": gale(h)
		"flit": flit(h)
		"guard": guard(h)
		"slam": slam(h)
		"leap": leap(h)
		"whirl": whirl(h)
		"crack": crack(h)
		"shout": shout(h)
		"fan": fan(h)
		"rain": rain(h)
		"snipe": snipe(h)
		"flip": flip(h)
		"buddy": buddy(h)
		"roller": roller(h)
		"pop": pop(h)
		"hop": hop(h)
		"beam": beam(h)
		"well": well(h)
		"cross": cross(h)
		"toss": toss(h)
		"jam": jam(h)
		"shade": shade(h)
		"dance": dance(h)

# ---------- 검 ----------
static func spin(h: Hero) -> void:
	h.act.dur = .5
	h.act.mv = 1.0
	for i in 4: h.a.later(i * .11, func():
		h.a.fx.slash(h.p, i * 1.9, 4.2, [PINK, SUN, SKY, Color.WHITE][i], .2)
		h.a.fx.slash(h.p, i * 1.9 + PI, 4.2, Color.WHITE, .2)
		if h.a.strike(h.p, 4.2, 1.15, {"skill": true, "push": 5}) > 0: h.a.freeze(.02)
		h.a.sfx.play("swing", 1.2))
static func rush(h: Hero) -> void:
	h.dash_dir = h.face
	h.dash = .2
	h.dash_v = 42
	h.safe = .4
	h.a.fx.lane(h.p, h.face, 8.5, 2.2, Color("c8f4ff"), .3)
	if h.a.strike_line(h.p, h.face, 9, 1.8, 3.6, {"skill": true, "push": 4, "stun": .5}) > 0: h.a.freeze(.07)
	h.a.fx.jolt(.4)
static func gale(h: Hero) -> void: # 커다란 검기 세 줄기
	h.act.dur = .5
	for i in 3: h.a.later(i * .12, func():
		h.a.fx.slash(h.p, h.face.angle(), 3.4, PINK, .18, i == 1)
		h.a.shot({"p": h.p + h.face, "v": h.face.rotated([0, -.22, .22][i]) * 18, "r": 1.4, "m": 1.7, "pierce": 99, "life": .85, "mesh": "wave", "skill": true, "push": 5})
		h.a.sfx.play("swing", 1.1 + i * .1))
static func flit(h: Hero) -> void: # 가까운 적 여섯을 차례로 베고 제자리로
	var home := h.p
	var seen := []
	h.safe = .95
	h.act.dur = .8
	h.act.mv = 0.0
	for i in 6: h.a.later(i * .11, func():
		if h.dead: return
		var best: Foe = null
		for f in h.a.foes:
			if f.gone() or f in seen or f.p.distance_to(h.p) > 9: continue
			if not best or f.p.distance_to(h.p) < best.p.distance_to(h.p): best = f
		if not best: # 적이 모자라면 처음부터 다시
			best = h.a.closest(h.p, 9)
			if not best: return
		seen.append(best)
		var from := h.p
		var d := (best.p - h.p).normalized() if best.p.distance_to(h.p) > .1 else h.face
		h.ghosts.append([h.p, .3])
		h.p = h.a.fit(best.p + d * (best.r + .7), h.r)
		h.face = d
		h.a.fx.lane(from, d, from.distance_to(h.p), .9, SKY, .2)
		h.a.fx.slash(best.p, randf() * TAU, 2.4, [PINK, SUN, SKY][i % 3], .18)
		h.a.sfx.play("swing", 1.3 + i * .08)
		h.a.strike(best.p, 1.7, 2.1, {"skill": true, "push": 1, "stun": .4})
		h.a.freeze(.025))
	h.a.later(.7, func():
		if h.dead: return
		h.ghosts.append([h.p, .3])
		h.p = h.a.fit(home, h.r)
		h.a.fx.puff(h.p))
static func guard(h: Hero) -> void: # 막아 내면 두 배로 돌려준다
	h.act.dur = .75
	h.act.mv = 1.0
	h.safe = maxf(h.safe, .8)
	h.parry = .8
	h.a.fx.ring(h.p, 1.8, SKY, .75)
	h.a.later(.7, func():
		if h.parry <= 0 or h.dead: return
		h.parry = 0
		burst(h, 2.4))
static func burst(h: Hero, m: float) -> void: # 설탕 방패가 깨지며 터진다
	h.a.fx.disc(h.p, 5, SKY, .35)
	h.a.fx.ring(h.p, 6, Color.WHITE, .4)
	h.a.fx.candy(h.p, 25, 11)
	h.a.fx.jolt(.6)
	h.a.sfx.play("crack", .7)
	h.a.sfx.play("boom", 1.4)
	if h.a.strike(h.p, 5, m, {"skill": true, "push": 14, "stun": .6}) > 0: h.a.freeze(.06)

# ---------- 대검 ----------
static func slam(h: Hero) -> void:
	var g := h.p + h.face * 2.6
	h.a.fx.disc(g, 5, Color(1, .86, .4, .8), .35)
	h.a.fx.ring(g, 6, Color(1, .8, .5, .9), .45)
	h.a.fx.candy(g, 40, 12)
	h.a.fx.jolt(.8)
	h.a.sfx.play("boom")
	if h.a.strike(g, 5, 4.6, {"skill": true, "push": 16, "stun": .8}) > 0: h.a.freeze(.09)
static func leap(h: Hero) -> void:
	var g := h.a.fit(h.spot(8), h.r)
	h.dash_dir = (g - h.p).normalized()
	h.dash = .26
	h.dash_v = h.p.distance_to(g) / .26
	h.safe = .5
	h.a.later(.26, func():
		h.a.fx.disc(h.p, 4, Color(1, .86, .4, .8), .35)
		h.a.fx.candy(h.p, 30, 11)
		h.a.fx.jolt(.7)
		h.a.sfx.play("boom")
		if h.a.strike(h.p, 4, 4.2, {"skill": true, "push": 12, "stun": .6}) > 0: h.a.freeze(.08))
static func whirl(h: Hero) -> void: # 걸어 다니며 도는 팽이
	h.act.dur = 1.9
	h.act.mv = 1.0
	for i in 11: h.a.later(i * .165, func():
		if h.dead or h.act.get("id", "") not in ["s1", "s2"]: return # 대시로 끊을 수 있다
		h.a.fx.slash(h.p, i * 2.3, 4.0, SUN if i % 2 else PINK, .2)
		h.a.fx.slash(h.p, i * 2.3 + PI, 4.0, Color.WHITE, .2)
		h.a.sfx.play("heavy", 1.0 + i * .03)
		if h.a.strike(h.p, 4.0, .95, {"skill": true, "push": 3, "mute": i % 2 == 1}) > 0: h.a.freeze(.015))
static func crack(h: Hero) -> void: # 땅이 줄지어 터진다
	var d := h.face
	var o := h.p
	h.a.fx.jolt(.5)
	for i in 6: h.a.later(i * .09, func():
		var g := o + d * (2.0 + i * 2.2)
		h.a.fx.disc(g, 2.5, Color("fff0a0"), .3)
		h.a.fx.candy(g, 15, 10)
		h.a.fx.jolt(.35)
		h.a.sfx.play("boom", 1.0 + i * .08)
		h.a.strike(g, 2.5, 3.0, {"skill": true, "push": 8, "stun": .5}))
static func shout(h: Hero) -> void: # 함성: 굳히고, 힘내고, 조금 회복
	h.mad = maxf(h.mad, 5.0)
	h.heal(h.st.hp * .08)
	h.a.fx.ring(h.p, 8, SUN, .5)
	h.a.fx.ring(h.p, 5, Color.WHITE, .35)
	h.a.fx.text(h.p, "으랏차!", SUN, 60, 2.6)
	h.a.fx.jolt(.7)
	h.a.sfx.play("roar", 1.5)
	h.a.strike(h.p, 7.5, 1.6, {"skill": true, "push": 10, "stun": 1.5})

# ---------- 활 ----------
static func fan(h: Hero) -> void:
	for i in 9: h.arrow(h.face.rotated((i - 4) * .13), 1.15, {"pierce": 4, "skill": true, "push": 6})
	h.slip = -h.face * 12
static func rain(h: Hero) -> void:
	var g := h.spot(13)
	h.a.fx.ring(g, 3.4, Color(1, .85, .5, .8), 1.6)
	for i in 10: h.a.later(.15 + i * .14, func():
		var o := g + Vector2.from_angle(randf() * TAU) * randf() * 2.4
		h.a.fx.candy(o, 5, 5)
		h.a.fx.disc(o, 1.4, Color(.6, .9, 1, .5))
		h.a.strike(g, 3.4, .75, {"skill": true, "slow": .6, "mute": i % 2 == 0}))
static func snipe(h: Hero) -> void: # 모두 꿰뚫는 한 발
	var d := h.face
	h.a.fx.lane(h.p, d, 20, 1.6, SUN, .35)
	h.a.fx.star(h.p + d, SUN, 2.4)
	h.a.fx.jolt(.6)
	h.a.kick(-d * .8)
	h.a.sfx.play("boom", 1.5)
	h.a.shot({"p": h.p + d, "v": d * 44, "r": .8, "m": 7.0, "life": .6, "mesh": "bigarrow", "pierce": 99, "skill": true, "push": 12})
	h.slip = -d * 16
static func flip(h: Hero) -> void: # 뒤로 물러나며 쏘고, 있던 자리에는 폭죽
	var g := h.p
	for i in 5: h.arrow(h.face.rotated((i - 2) * .16), 1.1, {"pierce": 2, "skill": true, "push": 8})
	h.dash_dir = -h.face
	h.dash = .2
	h.dash_v = 28
	h.safe = maxf(h.safe, .35)
	h.a.fx.ring(g, 1.2, PINK, .5)
	h.a.later(.5, func():
		h.a.fx.disc(g, 3.2, PINK, .3)
		h.a.fx.candy(g, 25, 11)
		h.a.fx.jolt(.4)
		h.a.sfx.play("boom", 1.3)
		h.a.strike(g, 3.2, 2.6, {"skill": true, "push": 10}))
static func buddy(h: Hero) -> void: # 젤리 포수를 세워 둔다
	h.crew = h.crew.filter(func(c): return c.k != "buddy" or c.t > .1)
	if h.crew.size() > 1: h.crew.pop_front()
	h.crew.append({"k": "buddy", "p": h.a.fit(h.p + h.face * 1.4, .5), "t": 7.0, "next": .2, "d": h.face})
	h.a.fx.puff(h.p + h.face * 1.4)
static func aid(h: Hero, dt: float) -> void: # 세워 둔 포수가 쏜다
	for c in h.crew.duplicate():
		c.t -= dt
		c.next -= dt
		if c.t <= 0:
			h.crew.erase(c)
			h.a.fx.puff(c.p, PINK)
			continue
		if c.next > 0: continue
		var f := h.a.closest(c.p, 13)
		if not f: continue
		c.next = .3
		c.d = (f.p - c.p as Vector2).normalized()
		h.a.shot({"p": c.p + c.d * .6, "v": c.d * 24, "r": .35, "m": .62, "life": .75, "mesh": "arrow", "skill": true, "push": 2, "pierce": 2})
		h.a.sfx.play("bow", 1.5)

# ---------- 마법봉 ----------
const RAIN := [Color("ff7a9c"), Color("ffb84a"), Color("fff08a"), Color("9cf08a"), Color("8ad8ff")]
static func roller(h: Hero) -> void: # 굴러가는 왕사탕. 벽에 닿거나 멈추면 터진다
	h.a.fx.ring(h.p + h.face, 2, Color("d8a0ff"), .3)
	h.a.shot({"p": h.p + h.face * 1.2, "v": h.face * 9.5, "r": 1.3, "m": 1.3, "pierce": 999, "life": 1.9, "mesh": "roller", "skill": true, "push": 9, "again": .4, "boom": [3.2, 2.0, true]})
	h.slip = -h.face * 6
static func pop(h: Hero) -> void: # 폭죽 셋
	var g := h.spot(12)
	for i in 3: h.a.later(.1 + i * .24, func():
		var o := h.a.fit(g + (Vector2.from_angle(i * 2.6) * 1.3 if i else Vector2.ZERO), .3)
		h.a.fx.disc(o, 2.8, RAIN[i * 2], .3)
		h.a.fx.ring(o, 3.4, Color.WHITE, .3)
		h.a.fx.star(o, RAIN[i * 2], 2.0, .5)
		h.a.fx.candy(o, 22, 11)
		h.a.fx.jolt(.35)
		h.a.sfx.play("crack", .9 + i * .2)
		h.a.sfx.play("boom", 1.5 + i * .15)
		h.a.strike(o, 2.8, 1.7, {"skill": true, "push": 5, "stun": .4}))
static func hop(h: Hero) -> void:
	var from := h.p
	var d: Vector2 = h.a.pad.move.normalized() if h.a.pad.move.length() > .3 else h.face
	h.safe = maxf(h.safe, .45)
	for k in 4: h.ghosts.append([from + d * k * 1.4, .15 + k * .05])
	h.p = h.a.fit(from + d * 6.5, h.r)
	for i in 2: h.a.later(i * .12, func():
		var g: Vector2 = [from, h.p][i]
		h.a.fx.disc(g, 2.7, [Color("d8a0ff"), SUN][i], .3)
		h.a.fx.star(g, SUN, 2.2, .5)
		h.a.fx.candy(g, 14, 9)
		h.a.fx.jolt(.25)
		h.a.sfx.play("crack", 1.2 + i * .2)
		h.a.strike(g, 2.7, 2.0, {"skill": true, "push": 8}))
static func beam(h: Hero) -> void:
	h.act.dur = 1.35
	h.a.sfx.play("ult", 1.8)
	for i in 12: h.a.later(i * .105, func():
		if h.dead or h.act.get("id", "") not in ["s1", "s2"]: return # 대시로 끊을 수 있다
		h.face = Vector2.from_angle(rotate_toward(h.face.angle(), h.aim(14).angle(), .16))
		var side := h.face.orthogonal()
		for k in 5: h.a.fx.lane(h.p + h.face * .9 + side * (k - 2) * .34, h.face, 13, .42, RAIN[k], .13)
		h.a.fx.star(h.p + h.face, Color.WHITE, 1.4, .5)
		h.a.fx.jolt(.12)
		if i % 3 == 0: h.a.sfx.play("bolt", 1.5 + i * .04)
		h.a.strike_line(h.p, h.face, 13.5, 2.0, .75, {"skill": true, "push": 1.5, "mute": i % 2 == 1}))
static func well(h: Hero) -> void:
	var g := h.a.fit(h.spot(12), .5)
	h.a.fx.ring(g, 6, Color("d8a0ff"), .5)
	h.a.holes.append([g, 2.0, 0.0])
	h.a.sfx.play("fall", 1.4)

# ---------- 쌍단검 ----------
static func cross(h: Hero) -> void:
	h.dash_dir = h.face
	h.dash = .15
	h.dash_v = 36
	h.safe = maxf(h.safe, .35)
	var from := h.p
	var d := h.face
	for i in 2: h.a.later(i * .11, func():
		var tilt := d.rotated(.3 if i else -.3)
		h.a.fx.lane(from + d * 2.8 - tilt * 3.2, tilt, 6.4, .8, [SKY, PINK][i], .22)
		h.a.fx.slash(from + d * 3.2, tilt.angle(), 3.2, Color.WHITE, .16, i == 1)
		h.a.sfx.play("swing", 1.3 + i * .2)
		if h.a.strike_line(from, d, 6, 3.2, 1.7, {"skill": true, "push": 3}) > 0: h.a.freeze(.035))
static func toss(h: Hero) -> void:
	var from := h.p
	for i in 7:
		var d := h.face.rotated((i - 3) * .17)
		h.a.shot({"p": from + d * .7, "v": d * 25, "r": .45, "m": .9, "pierce": 99, "life": .4, "mesh": "dagger", "skill": true, "push": 3})
		h.a.later(.42, func(): # 주인에게 돌아온다
			var q := from + d * 10.4
			var back := (h.p - q).normalized()
			h.a.shot({"p": q, "v": back * 28, "r": .45, "m": .9, "pierce": 99, "life": h.p.distance_to(q) / 28, "mesh": "dagger", "skill": true, "push": 2}))
	h.a.sfx.play("bow", 1.4)
static func jam(h: Hero) -> void:
	h.jam = 6.0
	h.a.fx.ring(h.p, 3, Color("ff8ab0"), .4)
	h.a.fx.burst(h.p, Color("ff90b0"), 20, 8)
	h.a.fx.text(h.p, "달콤한 칼날!", Color("ffb0c8"), 48, 2.6)
static func shade(h: Hero) -> void:
	for i in 2:
		var q := h.a.fit(h.p + h.face.orthogonal() * (i * 2 - 1) * 1.6, h.r)
		if h.clones.size() > 3: h.clones.pop_front()
		h.clones.append([q, 2.5, .1 + i * .15, h.face])
		h.a.fx.puff(q, Color("c0a0f0"))
static func dance(h: Hero) -> void:
	h.act.dur = 1.15
	h.safe = maxf(h.safe, 1.1)
	for i in 10: h.a.later(i * .11, func():
		if h.dead: return
		h.a.fx.slash(h.p, i * 2.0, 3.3, [PINK, SUN, SKY][i % 3], .17)
		h.a.fx.slash(h.p, i * 2.0 + PI, 3.3, Color.WHITE, .17, true)
		h.a.sfx.play("swing", 1.2 + i * .05)
		if h.a.strike(h.p, 3.3, .8, {"skill": true, "push": 1, "mute": i % 2 == 1}) > 0: h.a.freeze(.012))

# ---------- 궁극기 ----------
static func ult(h: Hero) -> void:
	h.ult = 35.0 if h.fx("encore") else 0.0
	if h.fx("ultnova"): # 온 방이 숨을 죽인다
		h.heal(h.st.hp * .2)
		h.a.fx.ring(h.p, 10, Color("bfeeff"), .5)
		h.a.strike(h.p, 10, .5, {"sec": true, "mute": true, "stun": 2.0, "ult": true})
	Quirk.ult(h)
	h.a.v.count("ults")
	h.want.ult = 0
	h.a.sfx.play("ult")
	h.a.fx.jolt(.6)
	h.a.fx.text(h.p, D.ULT[h.kind].n, SUN, 60, 3.0)
	match h.kind:
		"great": bigcake(h)
		"bow": stars(h)
		"wand": rainbow(h)
		"dual": blades(h)
		_: frenzy(h)
static func frenzy(h: Hero) -> void: # 검: 달콤한 난무
	h.safe = 1.4
	h.a.slow_foes = 1.6
	for i in 9: h.a.later(i * .12, func():
		h.a.fx.ring(h.p, 9.5, Color(1, .9, .45, .9), .35)
		for k in 3: h.a.fx.slash(h.p + Vector2.from_angle(randf() * TAU) * randf_range(1, 6), randf() * TAU, randf_range(2, 3.4), [PINK, SUN, SKY][k], .2, randf() < .5)
		h.a.fx.candy(h.p + Vector2.from_angle(randf() * TAU) * 5, 5, 8)
		h.a.fx.jolt(.35 if i < 8 else 1.0)
		h.a.sfx.play("swing" if i < 8 else "boom", .8 + i * .08)
		h.a.strike(h.p, 9.5, 1.5 if i < 8 else 5.0, {"skill": true, "push": 0 if i < 8 else 18, "ult": true}))
static func bigcake(h: Hero) -> void: # 대검: 하늘에서 케이크가 떨어진다
	var g := h.a.fit(h.spot(9), 1.0)
	h.safe = 1.5
	h.a.slow_foes = 1.8
	h.a.fx.ring(g, 8, SUN, .8)
	h.a.fx.add({"k": "fall", "p": g, "c": Color.WHITE, "t": .8, "n": "bigcake"})
	h.a.later(.8, func():
		h.a.fx.disc(g, 9, Color("fff0c0"), .5)
		h.a.fx.ring(g, 11, PINK, .6)
		h.a.fx.candy(g, 90, 17)
		h.a.fx.puff(g, Color("fff4e8"), 14, 3.5)
		h.a.fx.jolt(1.2)
		h.a.kick(Vector2(0, .9))
		h.a.sfx.play("boom", .6)
		h.a.sfx.play("slam")
		h.a.buzz(120)
		if h.a.strike(g, 8.5, 12.0, {"skill": true, "push": 16, "stun": 2.0, "ult": true}) > 0: h.a.freeze(.14))
	for i in 3: h.a.later(1.15 + i * .3, func():
		h.a.fx.ring(g, 10, [SUN, SKY, PINK][i], .4)
		h.a.fx.candy(g + Vector2.from_angle(randf() * TAU) * 5, 15, 10)
		h.a.fx.jolt(.4)
		h.a.sfx.play("boom", 1.1 + i * .15)
		h.a.strike(g, 10, 1.8, {"skill": true, "push": 3, "ult": true}))
static func stars(h: Hero) -> void: # 활: 별사탕 유성우. 쏟아지는 동안 마음껏 움직인다
	h.safe = maxf(h.safe, .8)
	h.a.slow_foes = 1.2
	for i in 30: h.a.later(.15 + i * .09, func():
		var l := h.a.foes.filter(func(f): return not f.gone() and f.p.distance_to(h.p) < 17)
		var g: Vector2 = l.pick_random().p if l else h.p + Vector2.from_angle(randf() * TAU) * randf_range(2, 8)
		g += Vector2.from_angle(randf() * TAU) * randf() * .6
		h.a.fx.add({"k": "fall", "p": g, "c": Color.WHITE, "t": .22, "n": "starfall"})
		h.a.later(.22, func():
			h.a.fx.disc(g, 2.3, [SUN, SKY, PINK][i % 3], .25)
			h.a.fx.star(g, SUN, 1.4, .3)
			h.a.fx.candy(g, 5, 8)
			h.a.fx.jolt(.18)
			h.a.sfx.play("crack", 1.2 + randf() * .4)
			h.a.strike(g, 2.3, .85, {"skill": true, "push": 2, "ult": true, "mute": i % 2 == 1})))
static func rainbow(h: Hero) -> void: # 마법봉: 무지개 빛줄기가 돈다
	h.safe = maxf(h.safe, 1.2)
	h.a.slow_foes = 1.8
	for i in 15: h.a.later(i * .13, func():
		if h.dead: return
		var last := i == 14
		for k in 5: h.a.fx.lane(h.p, Vector2.from_angle(i * .23 + k * TAU / 5), 10.5, 1.1, RAIN[k], .2)
		h.a.fx.ring(h.p, 10.5, RAIN[i % 5], .25)
		h.a.fx.jolt(.18 if not last else 1.0)
		h.a.sfx.play("bolt" if not last else "boom", 1.0 + i * .06 if not last else .8)
		if last:
			h.a.fx.disc(h.p, 10, Color("fffbe0"), .4)
			h.a.fx.candy(h.p, 60, 15)
		h.a.strike(h.p, 10.5, 4.0 if last else 1.0, {"skill": true, "push": 16 if last else 0, "ult": true, "mute": i % 2 == 1 and not last}))
static func blades(h: Hero) -> void: # 쌍단검: 보이지 않는 칼날이 적을 찾아 벤다
	h.safe = maxf(h.safe, 1.6)
	h.a.slow_foes = 1.7
	for i in 20: h.a.later(i * .07, func():
		var l := h.a.foes.filter(func(f): return not f.gone() and f.p.distance_to(h.p) < 15)
		if l.is_empty(): return
		var g: Vector2 = l.pick_random().p
		var d := Vector2.from_angle(randf() * TAU)
		h.a.fx.lane(g - d * 3, d, 6, .5, [PINK, SUN, SKY, Color.WHITE][i % 4], .18)
		h.a.fx.star(g, Color.WHITE, 1.2, .5)
		h.a.fx.jolt(.14)
		h.a.sfx.play("swing", 1.2 + randf() * .5)
		h.a.strike(g, 2.0, 1.0, {"skill": true, "push": 0, "ult": true, "mute": i % 2 == 1}))
	h.a.later(1.6, func():
		for k in 6: h.a.fx.lane(h.p - Vector2.from_angle(k * PI / 6) * 12, Vector2.from_angle(k * PI / 6), 24, .7, [PINK, SUN, SKY][k % 3], .35)
		h.a.fx.candy(h.p, 50, 14)
		h.a.fx.jolt(1.0)
		h.a.sfx.play("boom")
		h.a.sfx.play("crit", .7)
		if h.a.strike(h.p, 13, 4.5, {"skill": true, "push": 10, "ult": true}) > 0: h.a.freeze(.1))
