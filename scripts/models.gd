class_name Models
extends RefCounted
# 카트, 운전사, 소품 모형. 카트는 -Z를 바라본다.

static func wheel(m: Mesher, p: Vector3, r: float, w: float, hub := Color("c9ced8"), ring := Color.TRANSPARENT) -> void:
	m.fin = Vector2(.12, 0)
	m.tube(p - Vector3(w / 2, 0, 0), p + Vector3(w / 2, 0, 0), r, r, Color("1a1b22"), 18, Color("3b3f4c"))
	m.fin = Vector2(2, 0)
	for s in [-1, 1]:
		var q := p + Vector3(s * w * .51, 0, 0)
		m.tube(q, q + Vector3(s * .03, 0, 0), r * .56, r * .5, hub, 10)
		if ring.a > 0: # 끈끈이 타이어의 초록 띠
			m.fin = Vector2(.2, .5)
			m.tube(q - Vector3(s * .02, 0, 0), q + Vector3(s * .012, 0, 0), r * .86, r * .86, ring, 16)
			m.fin = Vector2(2, 0)
	m.fin = Vector2.ZERO

static func kart(kind: String, col: Color, body: Color, parts := {}) -> ArrayMesh:
	var m := Mesher.new()
	var lv := func(id: String) -> int: return int(parts.get(id, 0))
	var dark := body.darkened(.35)
	m.fin = Vector2(.9, 0) # 반짝이는 도장
	m.box(Vector3(0, .42, .1), Vector3(1.5, .34, 2.7), dark)
	m.box(Vector3(0, .68, -.95), Vector3(1.25, .42, 1.1), body, .72)
	m.box(Vector3(0, .5, -1.62), Vector3(1.9, .2, .42), Color("f4f6fa"), .9)
	m.box(Vector3(0, .62, -1.66), Vector3(1.0, .14, .2), Color("ffc928"))
	for s in [-1, 1]:
		m.box(Vector3(s * .82, .62, .25), Vector3(.42, .44, 1.5), body, .8)
		m.box(Vector3(s * .82, .87, .2), Vector3(.2, .06, 1.2), Color("f4f6fa"))
		m.fin = Vector2(.6, .5)
		m.ball(Vector3(s * .42, .84, -1.3), Vector3(.17, .15, .17), Color("fff7c8"), 10)
		m.fin = Vector2(2, 0)
		var tb: int = lv.call("turbo")
		m.tube(Vector3(s * .42, .74, 1.3), Vector3(s * .42, .8, 1.75 + tb * .05), .17, .2 + tb * .05, Color("9aa4b4"), 8, Color("14151a"))
		m.fin = Vector2(.9, 0)
	m.fin = Vector2(.15, 0)
	m.box(Vector3(0, .82, .95), Vector3(1.1, .7, .3), Color("33363f"), .85)
	m.fin = Vector2(.9, 0)
	m.box(Vector3(0, 1.32, 1.42), Vector3(1.8, .1, .42), body)
	m.fin = Vector2(.4, 1.0) # 뒷등
	for s in [-1, 1]: m.box(Vector3(s * .62, .86, 1.12), Vector3(.24, .12, .06), Color("ff2a20"))
	m.fin = Vector2(.9, 0)
	for s in [-1, 1]: m.box(Vector3(s * .72, 1.06, 1.42), Vector3(.1, .5, .3), dark)
	for p in [[-.92, -1.02, .4], [.92, -1.02, .4], [-1.0, 1.02, .5], [1.0, 1.02, .5]]: wheel(m, Vector3(p[0] + signf(p[0]) * lv.call("tire") * .03, p[2], p[1]), p[2], .42 + lv.call("tire") * .06, Color("ffc928") if lv.call("gear") > 0 else Color("c9ced8"), Color("4fd86a") if lv.call("tire") > 0 else Color.TRANSPARENT)
	m.fin = Vector2(.15, 0)
	m.tube(Vector3(0, .95, -.5), Vector3(0, 1.12, -.3), .24, .24, Color("33363f"), 10)
	m.fin = Vector2.ZERO
	# 운전사
	var lite := col.lightened(.35)
	m.ball(Vector3(0, 1.15, .4), Vector3(.46, .5, .4), col, 14)
	m.ball(Vector3(0, 1.1, .2), Vector3(.3, .34, .28), lite)
	for s in [-1, 1]: m.ball(Vector3(s * .38, 1.2, .02), Vector3(.14, .14, .3), col, 8)
	var h := Vector3(0, 1.92, .3)
	m.ball(h, Vector3(.6, .55, .55), col, 20)
	for s in [-1, 1]:
		m.fin = Vector2(.9, .15)
		m.ball(h + Vector3(s * .22, .08, -.47), Vector3(.13, .16, .08), Color.WHITE, 8)
		m.ball(h + Vector3(s * .21, .07, -.54), Vector3(.07, .1, .05), Color("1b1d26"), 8)
		m.ball(h + Vector3(s * .21 + .03, .12, -.585), Vector3(.025, .03, .015), Color.WHITE, 6)
	m.fin = Vector2.ZERO
	match kind:
		"duck":
			m.ball(h + Vector3(0, -.13, -.58), Vector3(.26, .09, .24), Color("ff8a1e"), 10)
			m.tube(h + Vector3(0, .5, 0), h + Vector3(.08, .85, .12), .1, .02, col)
		"cat", "fox", "raccoon":
			for s in [-1, 1]:
				m.tube(h + Vector3(s * .34, .36, 0), h + Vector3(s * .46, .84, 0), .2, .01, col, 4)
				m.tube(h + Vector3(s * .35, .4, -.06), h + Vector3(s * .45, .74, -.06), .11, .01, Color("ff9ab0"), 4)
			m.ball(h + Vector3(0, -.14, -.5), Vector3(.2, .13, .14), Color.WHITE, 8)
			m.ball(h + Vector3(0, -.07, -.63), Vector3(.06, .05, .04), Color("ff6a80"), 6)
			m.tube(Vector3(.1, 1.0, .75), Vector3(.7, 1.7, 1.0), .14, .1, col)
		"bear", "ham":
			for s in [-1, 1]: m.ball(h + Vector3(s * .42, .42, .05), Vector3(.2, .2, .12), col, 8)
			m.ball(h + Vector3(0, -.13, -.48), Vector3(.24, .18, .17), lite, 8)
			m.ball(h + Vector3(0, -.05, -.64), Vector3(.09, .07, .05), Color("1b1d26"), 6)
		"rabbit":
			for s in [-1, 1]: m.ball(h + Vector3(s * .2, .85, .08), Vector3(.13, .46, .1), col, 8)
			m.ball(h + Vector3(0, -.1, -.54), Vector3(.07, .05, .05), Color("ff6a80"), 6)
		"frog":
			for s in [-1, 1]:
				m.ball(h + Vector3(s * .3, .5, -.12), Vector3(.2, .2, .2), col, 8)
				m.ball(h + Vector3(s * .3, .53, -.29), Vector3(.1, .11, .06), Color("1b1d26"), 6)
			m.ball(h + Vector3(0, -.2, -.45), Vector3(.32, .05, .12), Color("2c5a1e"), 8)
		"penguin":
			m.ball(h + Vector3(0, -.12, -.2), Vector3(.45, .36, .37), Color.WHITE, 10)
			m.tube(h + Vector3(0, -.1, -.5), h + Vector3(0, -.13, -.85), .12, .01, Color("ff9a2e"), 6)
		"pig":
			m.tube(h + Vector3(0, -.1, -.4), h + Vector3(0, -.1, -.68), .19, .18, Color("ff8090"), 10)
			for s in [-1, 1]: m.tube(h + Vector3(s * .36, .36, 0), h + Vector3(s * .5, .62, -.1), .18, .02, col, 4)
		"octo":
			m.ball(h + Vector3(0, .32, .1), Vector3(.55, .55, .52), col, 12)
			for i in 6: m.ball(Vector3(cos(i * TAU / 6) * .5, 1.0, .4 + sin(i * TAU / 6) * .45), Vector3(.13, .3, .13), col, 6)
		"boss":
			for s in [-1, 1]: m.tube(h + Vector3(s * .32, .34, 0), h + Vector3(s * .62, .95, .1), .16, .01, Color("ffc928"), 6)
			m.box(h + Vector3(0, .24, -.42), Vector3(.95, .14, .3), Color("1b1d26"))
			m.box(h + Vector3(0, -.24, -.5), Vector3(.4, .07, .1), Color("ff4b3e"))
			m.box(Vector3(0, 1.62, 1.44), Vector3(2.3, .1, .5), Color("ffc928"))
			for s in [-1, 1]: m.box(Vector3(s * 1.1, 1.5, 1.44), Vector3(.1, .7, .6), Color("ffc928"))
	if not parts.is_empty(): gear_up(m, parts)
	if kind != "boss": # 안전모 띠
		m.tube(h + Vector3(0, .2, .06), h + Vector3(0, .36, .1), .575, .5, body, 14)
	return m.done()

# 단 부품을 카트에 붙인다. 달릴 때 보이는 뒤쪽을 우선으로 자리를 나눴다
static func gear_up(m: Mesher, parts: Dictionary) -> void:
	var gold := Color("ffc02e")
	var steel := Color("c9ced8")
	for id in parts:
		var l := int(parts[id])
		if l <= 0: continue
		match id:
			"engine": # 단계마다 굴뚝이 늘어난다
				m.fin = Vector2(2, 0)
				m.box(Vector3(0, 1.22, .98), Vector3(1.0, .18, .4), steel)
				for i in l:
					var x := (i - (l - 1) / 2.0) * .22
					m.tube(Vector3(x, 1.25, 1.0), Vector3(x * 1.5, 1.72, 1.2), .07, .1, Color("f0f3f8"), 8, Color("14151a"))
			"gauge": # 뒤판의 파란 충전등
				m.fin = Vector2(0, 1.0)
				for i in l: m.box(Vector3((i - (l - 1) / 2.0) * .13, .72, 1.13), Vector3(.08, .3, .06), Color("36c5ff"))
			"snap":
				m.fin = Vector2(0, .8)
				for s in [-1, 1]: m.tube(Vector3(s * .42, .775, 1.55), Vector3(s * .42, .785, 1.55 + .05 * l), .26, .26, Color("ff7a1e"), 12)
			"tank":
				m.fin = Vector2(.9, 0)
				for s in [-1, 1]:
					m.tube(Vector3(s * .82, 1.06, -.2 - l * .08), Vector3(s * .82, 1.06, .5 + l * .08), .15 + l * .025, .15 + l * .025, Color("2f8cf0"), 12, steel)
			"rack":
				m.fin = Vector2(.9, 0)
				m.box(Vector3(0, 1.41, 1.42), Vector3(1.0, .06, .3), Color("33363f"))
				for i in 1 + l: m.tube(Vector3((i - l / 2.0) * .3, 1.44, 1.42), Vector3((i - l / 2.0) * .3, 1.78, 1.42), .11, .09, Color("f03d30"), 10, steel)
			"chain":
				m.fin = Vector2(2, 0)
				for s in [-1, 1]:
					for i in 7: m.ball(Vector3(s * 1.08, .52 + .07 * (i % 2), -.46 + i * .16), Vector3(.07, .12, .13), gold if l > 1 else steel, 6)
			"draft":
				m.fin = Vector2(.9, .1)
				for s in [-1, 1]:
					for i in l: m.box(Vector3(s * (1.02 + i * .1), .72 + i * .14, -1.62), Vector3(.05, .3, .5), Color("36c5ff"), .6)
			"bumper":
				m.fin = Vector2(2, 0)
				for y in [.48, .8]: m.tube(Vector3(-.85, y, -1.98), Vector3(.85, y, -1.98), .07, .07, steel, 8)
				for s in [-1, 1]:
					m.tube(Vector3(s * .5, .4, -1.98), Vector3(s * .5, .95, -1.98), .06, .06, steel, 8)
					m.tube(Vector3(s * .72, .85, -1.98), Vector3(s * 1.0, 1.25, -2.15), .11, .01, Color("fff4dc"), 8)
			"wall":
				m.fin = Vector2(.15, 0)
				for s in [-1, 1]:
					for i in l: m.tube(Vector3(s * 1.2, .42 + i * .24, -.5), Vector3(s * 1.2, .42 + i * .24, .5), .12, .12, Color("ff8a1e") if i % 2 else Color("23252e"), 10, gold)
			"magnet":
				m.fin = Vector2(.7, .1)
				for s in [-1, 1]:
					m.tube(Vector3(s * .16 * l, .95, -.95), Vector3(s * .16 * l, 1.0, -1.35), .08, .08, Color("f03d30"), 8)
					m.tube(Vector3(s * .16 * l, 1.0, -1.35), Vector3(s * .16 * l, 1.02, -1.5), .08, .08, Color.WHITE, 8)
				m.tube(Vector3(-.16 * l - .07, .95, -.95), Vector3(.16 * l + .07, .95, -.95), .08, .08, Color("f03d30"), 8)
			"greed":
				m.fin = Vector2(2, .15)
				m.box(Vector3(0, 1.33, 1.66), Vector3(1.86, .14, .06), gold)
				m.box(Vector3(0, .9, -.95), Vector3(.24, .04, 1.0), gold)
				if l > 1: for s in [-1, 1]: m.box(Vector3(s * .82, .9, .2), Vector3(.26, .06, 1.25), gold)
			"lap":
				m.fin = Vector2(2, 0)
				m.tube(Vector3(-.98, .9, 1.25), Vector3(-1.02, 2.75, 1.4), .025, .02, steel, 6)
				m.fin = Vector2.ZERO
				for i in 4:
					for j in 3: m.box(Vector3(-1.02, 2.62 - j * .16, 1.48 + i * .16), Vector3(.03, .16, .16), Color.WHITE if (i + j) % 2 else Color("1b1d26"))
			"guard":
				for s in ([-1] if l == 1 else [-1, 1]):
					m.fin = Vector2(2, 0)
					m.tube(Vector3(s * .82, .88, .95), Vector3(s * .82, 1.12, .95), .13, .13, steel, 10)
					m.fin = Vector2(.8, .7)
					m.ball(Vector3(s * .82, 1.16, .95), Vector3(.14, .16, .14), Color("4fe0ff"), 10)
			"bag":
				m.fin = Vector2(.5, 0)
				m.box(Vector3(.62, 1.6, 1.4), Vector3(.42, .4, .4), Color("8f5be8"))
				m.box(Vector3(.62, 1.6, 1.4), Vector3(.1, .42, .42), gold)
				for s in [-1, 1]: m.ball(Vector3(.62 + s * .1, 1.86, 1.4), Vector3(.11, .07, .06), gold, 8)
			"late":
				m.fin = Vector2(.9, .1)
				for s in [-1, 1]: m.box(Vector3(s * .95, 1.38 + l * .08, 1.45), Vector3(.07, .5 + l * .16, .62), Color("3fbf5a"), .55)
			"flame":
				for s in [-1, 1]:
					for i in 3:
						m.fin = Vector2(0, .7)
						var z := -.45 + i * .42
						m.tri(Vector3(s * 1.05, .48, z), Vector3(s * 1.05, .78, z), Vector3(s * 1.05, .66, z + .62), Color("ff7a1e") if i % 2 == 0 else Color("ffc928"), Vector3(s, 0, 0))
				for s in [-1, 1]: m.box(Vector3(s * .55, 1.38, 1.5), Vector3(.5, .03, .24), Color("ff7a1e"))
			"sticker":
				m.fin = Vector2(.5, .1)
				for s in ([1] if l == 1 else [-1, 1]):
					m.tube(Vector3(s * .7, 1.32, 1.6), Vector3(s * .7, 1.32, 1.66), .19, .19, Color("ff7fae"), 12)
					m.tube(Vector3(s * .7, 1.32, 1.66), Vector3(s * .7, 1.32, 1.68), .1, .1, Color.WHITE, 5)
	m.fin = Vector2.ZERO

static func flame() -> ArrayMesh:
	var m := Mesher.new()
	for i in 5: # 배가 부른 불꽃 모양. 색과 흔들림은 셰이더가 맡는다
		var z := [0.0, .3, .8, 1.5, 2.1, 2.5]
		var r := [.2, .34, .36, .24, .1, .01]
		for j in 14: # 안팎이 비치므로 마개 없는 통으로 만든다
			var a := Vector3(cos(j * TAU / 14), sin(j * TAU / 14), 0)
			var b := Vector3(cos((j + 1) * TAU / 14), sin((j + 1) * TAU / 14), 0)
			var p0 := Vector3(0, 0, z[i])
			var p1 := Vector3(0, 0, z[i + 1])
			m.tri(p0 + a * r[i], p0 + b * r[i], p1 + b * r[i + 1], Color.WHITE, a, b, b)
			m.tri(p0 + a * r[i], p1 + b * r[i + 1], p1 + a * r[i + 1], Color.WHITE, a, b, a)
	return m.done(false, "flame")

static func prop(kind: String, v: int) -> ArrayMesh:
	var m := Mesher.new()
	match kind:
		"palm":
			if v == 0:
				var p := Vector3.ZERO
				for i in 5:
					var q := p + Vector3(.28 + i * .06, 1.7, 0)
					m.tube(p, q, .34 - i * .03, .31 - i * .03, Color("a8713c") if i % 2 else Color("8d5a2c"), 7)
					p = q
				for i in 7:
					var d := Vector3(cos(i * TAU / 7), 0, sin(i * TAU / 7))
					var a := p + d * 1.8 + Vector3(0, .6, 0)
					var b := p + d * 3.7 + Vector3(0, -.9, 0)
					var w := d.cross(Vector3.UP) * .55
					var col := Color("2f9e4f") if i % 2 else Color("55bd52")
					for f in [1, -1]:
						m.quad(p, a + w, b, a - w, col, Vector3.UP * f)
				for i in 3: m.ball(p + Vector3(cos(i * 2.1) * .3, -.2, sin(i * 2.1) * .3), Vector3(.24, .26, .24), Color("6d4420"), 6)
			elif v == 1: # 파라솔
				m.tube(Vector3.ZERO, Vector3(0, 3, 0), .07, .07, Color.WHITE, 6)
				for i in 10:
					var a := Vector3(cos(i * TAU / 10) * 2, 2.5, sin(i * TAU / 10) * 2)
					var b := Vector3(cos((i + 1) * TAU / 10) * 2, 2.5, sin((i + 1) * TAU / 10) * 2)
					var n := (a + b).normalized() + Vector3.UP
					m.tri(Vector3(0, 3.4, 0), a, b, Color("ff4b3e") if i % 2 else Color.WHITE, n.normalized())
					m.tri(Vector3(0, 3.4, 0), a, b, Color("c9b8a0"), Vector3.DOWN)
				m.box(Vector3(1.4, .25, .6), Vector3(.9, .16, 2.2), Color("1fb5c9"))
			else: # 바위섬
				m.ball(Vector3(0, .4, 0), Vector3(2.0, 1.5, 1.6), Color("b9a58c"), 7)
				m.ball(Vector3(1.5, .2, .8), Vector3(1.1, .9, 1.0), Color("a08c74"), 6)
		"maple":
			if v < 2:
				var cs: Array = [["d9472b", "ee6a34"], ["f0a02c", "ffc64a"]][v]
				m.tube(Vector3.ZERO, Vector3(0, 2.6, 0), .34, .24, Color("6b4128"), 7)
				for e in [[0, 4.0, 0, 1.9], [1.1, 3.4, .4, 1.3], [-1.0, 3.5, -.3, 1.4], [.1, 3.3, -1.1, 1.2], [.2, 5.2, .1, 1.2]]: m.ball(Vector3(e[0], e[1], e[2]), Vector3.ONE * e[3], Color(cs[int(e[1] > 3.6)]), 8)
			else: # 기와 정자
				for x in [-1, 1]:
					for z in [-1, 1]: m.tube(Vector3(x * 1.6, 0, z * 1.6), Vector3(x * 1.6, 2.8, z * 1.6), .17, .17, Color("a83a26"), 7)
				m.box(Vector3(0, .3, 0), Vector3(4.2, .4, 4.2), Color("8a6a4c"))
				m.box(Vector3(0, 2.95, 0), Vector3(4.0, .3, 4.0), Color("2f7a6b"))
				m.box(Vector3(0, 3.7, 0), Vector3(6.0, 1.3, 6.0), Color("3a3f4c"), .2)
		"tower":
			var h: float = [15.0, 9.0, 21.0][v]
			var cs: Array = [["3a2f78", "ff3f9a"], ["274a86", "ffe94a"], ["4a2a70", "28e0d8"]][v]
			var w: float = [6.5, 8.0, 5.5][v]
			m.fin = Vector2(.45, .12)
			m.box(Vector3(0, h / 2, 0), Vector3(w, h, w), Color(cs[0]))
			m.fin = Vector2(.3, 1.3)
			m.box(Vector3(0, h + .3, 0), Vector3(w + .5, .6, w + .5), Color(cs[1]))
			for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: m.box(Vector3(e[0] * w / 2, h / 2, e[1] * w / 2), Vector3(.16, h, .16), Color(cs[1]))
			m.fin = Vector2(.2, .9)
			for y in range(2, int(h) - 1, 2):
				for s in 4:
					for i in 3:
						if (y * 3 + s * 5 + i * 7 + v) % 4 == 0: continue
						var d := Vector3(0, 0, 1).rotated(Vector3.UP, s * PI / 2)
						m.box(d * (w / 2 + .03) + Vector3(0, y, 0) + d.cross(Vector3.UP) * (i - 1) * w * .28, Vector3(w * .17, 1.0, .1), Color("fff3b0") if (y + i) % 3 else Color(cs[1]), 1.0, s * PI / 2)
			m.fin = Vector2(0, 1.6)
			if v == 2: m.tube(Vector3(0, h, 0), Vector3(0, h + 5, 0), .2, .04, Color("ff3f9a"), 6)
	return m.done()

static func thing(k: String) -> ArrayMesh:
	var m := Mesher.new()
	match k:
		"coin":
			m.fin = Vector2(2, .25)
			m.tube(Vector3(0, 0, -.1), Vector3(0, 0, .1), .62, .62, Color("d98a0c"), 14, Color("ffc928"))
			m.tube(Vector3(0, 0, -.13), Vector3(0, 0, .13), .36, .36, Color("fff0a8"), 8)
		"box":
			m.fin = Vector2(.8, .25)
			m.box(Vector3.ZERO, Vector3(1.7, 1.7, 1.7), Color("8f5be8"))
			for s in 4: # 물음표
				var d := Vector3(0, 0, 1).rotated(Vector3.UP, s * PI / 2)
				var x := Vector3.UP.cross(d)
				m.fin = Vector2(0, .8)
				for q in [[-.22, .42], [0, .52], [.24, .42], [.28, .2], [.1, .02], [0, -.16], [0, -.5]]: m.box(d * .88 + x * q[0] + Vector3(0, q[1], 0), Vector3(.26, .22, .08), Color("ffe94a"), 1.0, s * PI / 2)
			for y in [-1, 1]:
				for s in 4: m.box(Vector3(0, y * .85, .85).rotated(Vector3.UP, s * PI / 2), Vector3(1.84, .14, .14) if s % 2 == 0 else Vector3(1.84, .14, .14), Color.WHITE, 1.0, s * PI / 2)
		"peel":
			m.tube(Vector3(0, .3, 0), Vector3(0, .85, 0), .2, .08, Color("ffd02e"), 6, Color("6b4a1c"))
			for i in 4:
				var d := Vector3(cos(i * PI / 2), 0, sin(i * PI / 2))
				m.tube(Vector3(0, .5, 0), d * .95 + Vector3(0, .08, 0), .24, .05, Color("ffd02e") if i % 2 else Color("f2b815"), 5)
		"oil":
			m.fin = Vector2(1, 0)
			for i in 14:
				var a := i * TAU / 14
				var b := (i + 1) * TAU / 14
				m.tri(Vector3(0, .07, 0), Vector3(cos(a), 0, sin(a)) * (2.6 + sin(i * 2.0) * .4) + Vector3(0, .07, 0), Vector3(cos(b), 0, sin(b)) * (2.6 + sin((i + 1) % 14 * 2.0) * .4) + Vector3(0, .07, 0), Color("1c1430"), Vector3.UP)
			m.ball(Vector3(.6, .08, .4), Vector3(.7, .03, .3), Color("8a5ae0"), 8)
		"rocket":
			m.fin = Vector2(.9, .1)
			m.tube(Vector3(0, 0, 1), Vector3(0, 0, -.6), .34, .38, Color("f4f6fa"), 10)
			m.tube(Vector3(0, 0, -.6), Vector3(0, 0, -1.4), .38, .02, Color("ff4b3e"), 10)
			for i in 3: m.box(Vector3(0, .5, .8).rotated(Vector3.BACK, i * TAU / 3), Vector3(.1, .5, .5), Color("ff4b3e"))
	return m.done()
