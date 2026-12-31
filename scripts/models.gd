class_name Models
extends RefCounted
# 사람·괴물·소품 모형. 모두 코드로 만든다. 앞쪽은 +Z.
static var kept := {}

static func keep(id: String, f: Callable) -> ArrayMesh:
	if not kept.has(id):
		var m := Mesher.new()
		f.call(m)
		kept[id] = m.done()
	return kept[id]

static func part(to: Node3D, mesh: Mesh, p := Vector3.ZERO, n := "") -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.position = p
	if n: i.name = n
	to.add_child(i)
	return i

static func weapon(kind: String, glow := Color.TRANSPARENT) -> ArrayMesh:
	return keep("w" + kind + glow.to_html(), func(m: Mesher):
		var steel := Color("c9d2dc")
		var g := glow.a > 0
		if kind == "bow": # 세로로 든 활
			for s in [-1, 1]:
				m.cone(Vector3(0, 0, 0), Vector3(0, .5 * s, .22), .06, .05, Color("6b4128"), 5)
				m.glow = g
				m.cone(Vector3(0, .5 * s, .22), Vector3(0, .95 * s, -.05), .05, .015, glow if g else Color("9a6a3e"), 5)
				m.glow = false
				m.cone(Vector3(0, .95 * s, -.05), Vector3(0, 0, -.12), .012, .012, Color("e8dcc4"), 3)
			return
		var big := kind == "great"
		var l := 2.0 if big else 1.35
		m.cone(Vector3(0, 0, -.28), Vector3(0, 0, .14), .05, .05, Color("4a3020"), 5)
		m.box(Vector3(0, 0, .16), Vector3(.62 if big else .42, .1, .1), Color("d9a441"))
		m.at = Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 0, .2 + l / 2))
		m.box(Vector3.ZERO, Vector3(.34 if big else .16, l, .07), steel, .75)
		m.glow = g
		m.box(Vector3(0, 0, 0), Vector3(.1 if big else .05, l * .92, .1), glow if g else Color("8b95a3"), .6)
		m.at = Transform3D.IDENTITY)

static func leg(id: String, col: Color, h := .55, w := .15) -> ArrayMesh:
	return keep("leg" + id, func(m: Mesher):
		m.cone(Vector3.ZERO, Vector3(0, -h * .8, 0), w, w * .7, col, 5)
		m.box(Vector3(0, -h * .9, .06), Vector3(w * 1.8, h * .25, w * 2.8), col.darkened(.35)))

static func arm(id: String, col: Color, skin: Color, w := .12, l := .5) -> ArrayMesh:
	return keep("arm" + id, func(m: Mesher):
		m.cone(Vector3.ZERO, Vector3(0, -l * .7, .08), w * 1.15, w * .8, col, 5)
		m.ball(Vector3(0, -l * .85, .12), Vector3.ONE * w, skin, 5))

# 뼈대: 몸통, 다리 둘, 팔 둘. armR에 무기를 붙인다
static func rig(id: String, body: Callable, legs: Color, arms: Color, skin: Color, size := 1.0, wide := .3) -> Node3D:
	var r := Node3D.new()
	var b := part(r, keep(id, body), Vector3(0, .55, 0), "body")
	part(r, leg(id, legs), Vector3(-.16, .58, 0), "legL")
	part(r, leg(id, legs), Vector3(.16, .58, 0), "legR")
	part(b, arm(id, arms, skin), Vector3(wide + .06, .62, 0), "armL")
	part(b, arm(id, arms, skin), Vector3(-wide - .06, .62, 0), "armR")
	r.scale = Vector3.ONE * size
	return r

static func hold(r: Node3D, mesh: Mesh, right := true) -> MeshInstance3D:
	return part(r.get_node("body/armR" if right else "body/armL"), mesh, Vector3(0, -.42, .12), "weapon")

static func hero(kind: String, glow := Color.TRANSPARENT) -> Node3D:
	var cloth := Color("8e2f24")
	var r := rig("hero", func(m: Mesher):
		m.cone(Vector3(0, 0, 0), Vector3(0, .68, 0), .3, .27, Color("3a3442"), 7)
		m.box(Vector3(0, .06, 0), Vector3(.62, .1, .5), Color("6b4128"))
		m.box(Vector3(0, .06, .26), Vector3(.14, .13, .05), Color("d9a441"))
		m.box(Vector3(0, .42, .2), Vector3(.38, .36, .14), Color("7d8594"), .8)
		for s in [-1, 1]: m.ball(Vector3(.33 * s, .66, 0), Vector3(.17, .14, .18), Color("7d8594"), 6)
		m.cone(Vector3(0, .62, -.02), Vector3(0, .8, 0), .3, .2, cloth, 7)
		m.ball(Vector3(0, .95, .02), Vector3(.2, .22, .2), Color("1b1520"), 7)
		m.cone(Vector3(0, .78, -.04), Vector3(0, 1.3, -.16), .28, .03, cloth, 7) # 두건
		m.box(Vector3(0, .94, .15), Vector3(.3, .2, .1), Color("1b1520"))
		m.glow = true
		for s in [-1, 1]: m.box(Vector3(.075 * s, .96, .215), Vector3(.07, .035, .02), Color("ffb14a"))
		m.glow = false
		, Color("2b2733"), Color("3a3442"), Color("c98f6b"))
	var cape := part(r.get_node("body"), keep("cape", func(m: Mesher):
		for i in 4: # 접힌 망토
			var x0 := -.3 + i * .15
			var z := .05 if i % 2 else 0.0
			m.quad(Vector3(x0, 0, -z), Vector3(x0 + .15, 0, z - .05), Vector3((x0 + .15) * 1.6, -1.0, z - .28), Vector3(x0 * 1.6, -1.0 + (i % 2) * .08, -.23 - z), cloth.darkened(.12 * (i % 2)), Vector3(0, 0, -1))
			m.quad(Vector3(x0, 0, -z), Vector3(x0 + .15, 0, z - .05), Vector3((x0 + .15) * 1.6, -1.0, z - .28), Vector3(x0 * 1.6, -1.0 + (i % 2) * .08, -.23 - z), cloth.darkened(.4), Vector3(0, 0, 1))), Vector3(0, .72, -.2), "cape")
	cape.rotation.x = .1
	hold(r, weapon(kind, glow), kind != "bow")
	return r

static func eyes(m: Mesher, y: float, z: float, c: Color, gap := .08, s := .06) -> void:
	m.glow = true
	for k in [-1, 1]: m.box(Vector3(gap * k, y, z), Vector3(s, s * .7, .03), c)
	m.glow = false

static func bones(m: Mesher, c: Color) -> void:
	m.box(Vector3(0, .05, 0), Vector3(.34, .12, .2), c)
	m.cone(Vector3(0, .05, 0), Vector3(0, .7, 0), .06, .06, c, 5)
	for i in 3: m.box(Vector3(0, .3 + i * .14, .03), Vector3(.4 - i * .02, .07, .26), c)
	m.ball(Vector3(0, .92, .03), Vector3(.2, .21, .21), c, 7)
	m.box(Vector3(0, .77, .1), Vector3(.2, .1, .16), c.darkened(.1))

static func foe(id: String) -> Node3D:
	var bone := Color("a89f86")
	var r: Node3D
	match id:
		"skel":
			r = rig(id, func(m: Mesher):
				bones(m, bone)
				eyes(m, .95, .22, Color("7dff9a"))
				m.box(Vector3(.3, .66, 0), Vector3(.26, .12, .3), Color("5c4a3a")), bone, bone, bone, 1.0)
			hold(r, weapon("sword"))
		"archer":
			r = rig(id, func(m: Mesher):
				bones(m, bone.darkened(.12))
				eyes(m, .95, .22, Color("7dff9a"))
				m.cone(Vector3(0, .82, -.03), Vector3(0, 1.3, -.12), .28, .02, Color("3f4d3a"), 6)
				m.cone(Vector3(.12, .2, -.2), Vector3(-.14, .8, -.24), .08, .09, Color("6b4128"), 5), bone, bone, bone, .95)
			hold(r, weapon("bow"), false)
		"ghoul":
			r = rig(id, func(m: Mesher):
				var c := Color("7b9a7c")
				m.cone(Vector3(0, -.05, -.05), Vector3(0, .5, .16), .2, .28, c, 6)
				m.ball(Vector3(0, .62, .34), Vector3(.21, .19, .24), c.lightened(.08), 6)
				m.box(Vector3(0, .52, .5), Vector3(.24, .06, .12), Color("30202a"))
				eyes(m, .68, .54, Color("ffe36b")), Color("5d7a62"), Color("6b8a6c"), Color("a8c09a"), .85)
		"golem":
			r = rig(id, func(m: Mesher):
				var c := Color("77788a")
				m.box(Vector3(0, .42, 0), Vector3(.95, .95, .6), c, .86)
				m.cone(Vector3(0, .85, 0), Vector3(0, 1.15, 0), .4, .24, c.lightened(.1), 6)
				m.box(Vector3(0, .5, .3), Vector3(.12, .5, .06), c.darkened(.45))
				m.box(Vector3(0, .62, .3), Vector3(.34, .12, .06), c.darkened(.45))
				for s in [-1, 1]: m.ball(Vector3(.6 * s, .72, 0), Vector3(.28, .28, .28), Color("5a6b52"), 6)
				eyes(m, .95, .3, Color("7dff9a"), .13, .09), Color("5f6070"), Color("6a6b7c"), Color("8a8b9c"), 1.55, .55)
		"wolf":
			r = rig(id, func(m: Mesher):
				var c := Color("a9c4dc")
				m.cone(Vector3(0, .2, -.5), Vector3(0, .32, .35), .2, .29, c, 6)
				m.ball(Vector3(0, .5, .55), Vector3(.2, .19, .24), c.lightened(.15), 6)
				m.box(Vector3(0, .42, .8), Vector3(.17, .14, .28), c, .8)
				for s in [-1, 1]: m.cone(Vector3(.12 * s, .62, .48), Vector3(.17 * s, .92, .4), .08, 0, c.darkened(.2), 4)
				for i in 4: m.cone(Vector3(0, .42, .25 - i * .22), Vector3(0, .85 - i * .08, .08 - i * .22), .09, 0, Color("e4f6ff"), 4)
				m.cone(Vector3(0, .25, -.48), Vector3(0, .5, -1.0), .1, 0, c, 5)
				eyes(m, .55, .74, Color("5fd4ff"), .1), Color("7f9cb8"), Color("7f9cb8"), Color("e4f6ff"), 1.05, .2)
		"shaman", "priest":
			var fire := id == "priest"
			r = rig(id, func(m: Mesher):
				var c := Color("6a2a3c") if fire else Color("35568a")
				m.cone(Vector3(0, -.5, 0), Vector3(0, .7, 0), .42, .2, c, 7)
				m.cone(Vector3(0, .6, 0), Vector3(0, .78, 0), .34, .24, c.lightened(.2), 7)
				m.ball(Vector3(0, .92, .02), Vector3(.19, .2, .19), Color("120e18"), 6)
				for s in [-1, 1]: m.cone(Vector3(.14 * s, 1.0, 0), Vector3(.34 * s, 1.42, -.05), .07, 0, Color("ff8a3a") if fire else Color("c9f0ff"), 4)
				eyes(m, .95, .2, Color("ffb347") if fire else Color("7fe3ff")), Color("201824"), Color("4a2030") if fire else Color("28406a"), Color("b5a090"), 1.05)
			part(r.get_node("body/armR"), keep("staff" + id, func(m: Mesher):
				m.cone(Vector3(0, -.6, 0), Vector3(0, .8, 0), .035, .045, Color("5a4030"), 5)
				m.glow = true
				m.ball(Vector3(0, .95, 0), Vector3(.14, .18, .14), Color("ff9a3a") if fire else Color("8feaff"), 6)), Vector3(0, -.4, .15), "weapon")
		"icer":
			r = rig(id, func(m: Mesher):
				m.cone(Vector3.ZERO, Vector3(0, .68, 0), .24, .28, Color("4a6a92"), 6)
				m.ball(Vector3(0, .92, .02), Vector3(.2, .21, .2), Color("cfe6f5"), 6)
				m.cone(Vector3(0, .95, 0), Vector3(0, 1.3, -.05), .22, .05, Color("2c4468"), 6)
				for i in 3: m.cone(Vector3((i - 1) * .16, .6, -.18), Vector3((i - 1) * .3, 1.1, -.42), .07, 0, Color("bfeeff"), 4)
				eyes(m, .93, .21, Color("5fd4ff")), Color("2c4468"), Color("4a6a92"), Color("cfe6f5"), 1.0)
			hold(r, weapon("bow", Color("8feaff")), false)
		"guard":
			r = rig(id, func(m: Mesher):
				var c := Color("5d7390")
				m.cone(Vector3.ZERO, Vector3(0, .72, 0), .34, .4, c, 6)
				m.box(Vector3(0, .4, .3), Vector3(.5, .5, .14), c.lightened(.2), .8)
				m.box(Vector3(0, .95, .02), Vector3(.38, .42, .4), c.lightened(.1), .85)
				m.cone(Vector3(0, 1.15, 0), Vector3(0, 1.45, -.1), .06, 0, Color("bfeeff"), 4)
				eyes(m, .97, .23, Color("7fe3ff"), .09, .08), Color("38485e"), c_dark(Color("5d7390")), Color("8fa5bf"), 1.35, .4)
			hold(r, keep("mace", func(m: Mesher):
				m.cone(Vector3(0, 0, -.2), Vector3(0, 0, .9), .05, .05, Color("4a3020"), 5)
				m.ball(Vector3(0, 0, 1.0), Vector3(.24, .24, .24), Color("8fa5bf"), 6)))
			part(r.get_node("body/armL"), keep("shield", func(m: Mesher):
				m.box(Vector3(0, 0, .1), Vector3(.66, .9, .1), Color("41566f"), .85)
				m.glow = true
				m.box(Vector3(0, .02, .16), Vector3(.1, .5, .04), Color("7fe3ff"))), Vector3(.05, -.25, .15), "shield")
		"imp":
			r = rig(id, func(m: Mesher):
				var c := Color("d8472b")
				m.ball(Vector3(0, .25, 0), Vector3(.26, .3, .24), c, 6)
				m.ball(Vector3(0, .68, .06), Vector3(.24, .22, .22), c.lightened(.1), 6)
				for s in [-1, 1]:
					m.cone(Vector3(.14 * s, .82, .05), Vector3(.3 * s, 1.15, .1), .07, 0, Color("2a1a1a"), 4)
					m.tri(Vector3(.1 * s, .4, -.18), Vector3(.75 * s, .8, -.35), Vector3(.5 * s, .15, -.35), Color("7a1f1a"), Vector3(0, 0, -1))
					m.tri(Vector3(.1 * s, .4, -.18), Vector3(.75 * s, .8, -.35), Vector3(.5 * s, .15, -.35), Color("a02a20"), Vector3(0, 0, 1))
				eyes(m, .72, .27, Color("ffe36b"), .1, .08), Color("a8321f"), Color("d8472b"), Color("ffb347"), .85, .22)
		"larva":
			r = Node3D.new()
			var b := part(r, keep(id, func(m: Mesher):
				for i in 4: m.ball(Vector3(0, .32 + .04 * sin(i), .4 - i * .3), Vector3(.36 - i * .05, .34 - i * .05, .28), Color("5a2430").lightened(.08 * (i % 2)), 7)
				m.glow = true
				for i in 5: m.ball(Vector3(.22 * sin(i * 2.4), .58, .35 - i * .2), Vector3.ONE * .11, Color("ff8a2a"), 5)
				m.glow = false
				eyes(m, .4, .68, Color("ffe36b"), .13, .09)), Vector3.ZERO, "body")
			b.position.y = 0
		"hellk":
			r = rig(id, func(m: Mesher):
				var c := Color("3a2a30")
				m.cone(Vector3.ZERO, Vector3(0, .72, 0), .3, .42, c, 6)
				m.box(Vector3(0, .42, .28), Vector3(.5, .46, .14), c.lightened(.14), .8)
				m.ball(Vector3(0, .95, .02), Vector3(.23, .24, .23), c.lightened(.1), 6)
				for s in [-1, 1]:
					m.cone(Vector3(.18 * s, 1.05, 0), Vector3(.45 * s, 1.35, .2), .09, 0, Color("e8dcc4"), 5)
					m.ball(Vector3(.42 * s, .72, 0), Vector3(.22, .17, .22), c.lightened(.18), 6)
				m.glow = true
				m.box(Vector3(0, .42, .36), Vector3(.07, .34, .03), Color("ff7a2a"))
				m.glow = false
				eyes(m, .97, .24, Color("ff7a2a"), .09, .08), Color("2a1e22"), Color("3a2a30"), Color("6a4a4a"), 1.4, .42)
			hold(r, weapon("great", Color("ff7a2a")))
	return r

static func c_dark(c: Color) -> Color: return c.darkened(.15)

static func boss(id: String) -> Node3D:
	var r: Node3D
	match id:
		"keeper":
			r = rig(id, func(m: Mesher):
				var c := Color("3d4a45")
				m.cone(Vector3(0, -.5, 0), Vector3(0, .75, 0), .55, .32, c, 8)
				for i in 6: m.cone(Vector3(.45 * cos(i * 1.05), -.4, .45 * sin(i * 1.05)), Vector3(.6 * cos(i * 1.05), -.62, .6 * sin(i * 1.05)), .12, 0, c.darkened(.2), 4)
				m.cone(Vector3(0, .62, 0), Vector3(0, .85, 0), .5, .26, Color("56645a"), 8)
				m.ball(Vector3(0, 1.05, .04), Vector3(.24, .27, .24), Color("d8cfb4"), 7)
				m.box(Vector3(0, .86, .14), Vector3(.24, .12, .18), Color("c4ba9c"))
				m.cone(Vector3(0, .85, -.08), Vector3(0, 1.6, -.25), .34, .02, c.lightened(.1), 8)
				eyes(m, 1.08, .27, Color("7dff9a"), .1, .09)
				m.glow = true
				m.ball(Vector3(.36, .1, .36), Vector3(.1, .14, .1), Color("a6ffb0"), 6), Color("2a332f"), Color("3d4a45"), Color("d8cfb4"), 2.3, .42)
			hold(r, keep("scythe", func(m: Mesher):
				m.cone(Vector3(0, 0, -.8), Vector3(0, 0, 1.3), .045, .045, Color("5a4030"), 5)
				var p := [Vector3(0, 0, 1.3), Vector3(.45, 0, 1.38), Vector3(.85, 0, 1.15), Vector3(1.1, 0, .75)]
				for i in 3:
					m.box((p[i] + p[i + 1]) / 2, Vector3(.42, .06, .28 - i * .06), Color("c9d2dc"))
				m.glow = true
				m.box(Vector3(.5, 0, 1.18), Vector3(.8, .07, .05), Color("7dff9a"))))
		"knight":
			r = rig(id, func(m: Mesher):
				var c := Color("8fb2d4")
				m.cone(Vector3(0, -.1, 0), Vector3(0, .75, 0), .36, .42, c.darkened(.35), 8)
				m.box(Vector3(0, .45, .28), Vector3(.55, .5, .16), c, .75)
				m.box(Vector3(0, 1.0, .02), Vector3(.36, .42, .38), c.lightened(.1), .7)
				for s in [-1, 1]:
					m.ball(Vector3(.46 * s, .76, 0), Vector3(.25, .2, .25), c, 6)
					for i in 3: m.cone(Vector3(.46 * s, .85, 0), Vector3((.6 + i * .1) * s, 1.35 - i * .2, -.2 - i * .1), .09, 0, Color("dff7ff"), 4)
				m.cone(Vector3(0, 1.2, .05), Vector3(0, 1.75, -.15), .09, 0, Color("dff7ff"), 4)
				m.glow = true
				m.box(Vector3(0, 1.0, .23), Vector3(.26, .05, .03), Color("5fd4ff"))
				m.box(Vector3(0, .5, .37), Vector3(.12, .2, .03), Color("5fd4ff")), Color("4a6a92"), Color("6d8fb3"), Color("bcd9f0"), 2.1, .44)
			hold(r, weapon("great", Color("7fe3ff")))
			part(r.get_node("body"), keep("kcape", func(m: Mesher):
				for z in [1, -1]: m.quad(Vector3(-.4, 0, 0), Vector3(.4, 0, 0), Vector3(.62, -1.15, -.35), Vector3(-.62, -1.15, -.35), Color("24406b").darkened(.2 if z > 0 else 0.0), Vector3(0, 0, z))), Vector3(0, .78, -.3), "cape")
		"lord":
			r = rig(id, func(m: Mesher):
				var c := Color("2c1a24")
				m.cone(Vector3(0, -.15, 0), Vector3(0, .75, 0), .34, .52, c, 7)
				m.ball(Vector3(0, 1.0, .1), Vector3(.27, .27, .28), c.lightened(.08), 7)
				m.box(Vector3(0, .84, .3), Vector3(.26, .1, .2), c.lightened(.15))
				for s in [-1, 1]:
					m.cone(Vector3(.2 * s, 1.15, .05), Vector3(.62 * s, 1.45, .05), .12, .09, Color("e8dcc4"), 6)
					m.cone(Vector3(.62 * s, 1.45, .05), Vector3(.5 * s, 1.95, .25), .09, 0, Color("e8dcc4"), 6)
					m.ball(Vector3(.52 * s, .75, 0), Vector3(.26, .22, .26), c.lightened(.12), 6)
					for z in [1, -1]:
						m.quad(Vector3(.2 * s, .7, -.3), Vector3(1.5 * s, 1.5, -.7), Vector3(1.9 * s, .5, -.8), Vector3(.9 * s, .1, -.5), Color("5a1a20") if z > 0 else Color("3a1218"), Vector3(0, 0, z))
						m.tri(Vector3(.2 * s, .7, -.3), Vector3(.9 * s, .1, -.5), Vector3(.25 * s, -.2, -.35), Color("4a161c"), Vector3(0, 0, z))
				m.glow = true
				for i in 4: m.box(Vector3(0, .1 + i * .16, .3 + i * .05), Vector3(.34 - i * .05, .04, .1), Color("ff6a1f"))
				m.glow = false
				eyes(m, 1.05, .37, Color("ffd23f"), .11, .09), Color("1e1218"), Color("2c1a24"), Color("ff6a1f"), 2.6, .5)
			hold(r, weapon("great", Color("ff5a1f")))
	return r

# ---------- 소품 ----------
static func prop(act: int, i: int) -> ArrayMesh:
	return keep("prop%d_%d" % [act, i], func(m: Mesher):
		if act == 0:
			if i == 0: # 비석
				m.box(Vector3(0, .1, 0), Vector3(1.5, .2, 1.0), Color("4a4b55"))
				m.box(Vector3(0, .85, 0), Vector3(1.1, 1.4, .4), Color("73747f"), .92)
				m.cone(Vector3(0, 1.5, -.2), Vector3(0, 1.5, .2), .5, .5, Color("7d7e8a"), 8)
				m.box(Vector3(0, 1.0, .21), Vector3(.1, .6, .05), Color("3a3b44"))
				m.box(Vector3(0, 1.12, .21), Vector3(.36, .1, .05), Color("3a3b44"))
			else: # 마른 나무
				m.cone(Vector3.ZERO, Vector3(.1, 1.8, 0), .3, .16, Color("4a3a34"), 6)
				for k in 4: m.cone(Vector3(.08, 1.0 + k * .25, 0), Vector3(1.0 * cos(k * 2.0), 1.9 + k * .3, .9 * sin(k * 2.0)), .11, 0, Color("3f312c"), 4)
		elif act == 1:
			if i == 0: # 얼음 기둥
				for k in 5: m.cone(Vector3(.45 * cos(k * 1.3), 0, .45 * sin(k * 1.3)), Vector3(.7 * cos(k * 1.3), 1.3 + (k % 3) * .5, .7 * sin(k * 1.3)), .32, 0, Color("8fd0ee").lightened(.1 * (k % 3)), 5)
				m.cone(Vector3.ZERO, Vector3(0, 2.6, 0), .45, 0, Color("c2ecff"), 6)
			else: # 부러진 기둥
				m.box(Vector3(0, .15, 0), Vector3(1.6, .3, 1.6), Color("4d6078"))
				m.cone(Vector3(0, .3, 0), Vector3(0, 1.9, 0), .55, .5, Color("7088a4"), 8)
				m.cone(Vector3(0, 1.9, 0), Vector3(.1, 2.2, 0), .5, .2, Color("dff0fa"), 7)
		else:
			if i == 0: # 흑요석
				for k in 4: m.cone(Vector3(.4 * cos(k * 1.6), 0, .4 * sin(k * 1.6)), Vector3(.6 * cos(k * 1.6), 1.2 + (k % 2) * .8, .6 * sin(k * 1.6)), .38, 0, Color("3a2830").lightened(.05 * k), 5)
				m.glow = true
				m.cone(Vector3(0, .02, 0), Vector3(0, .1, 0), .95, .8, Color("ff5a1a"), 9)
			else: # 뼈 기둥
				m.cone(Vector3.ZERO, Vector3(0, .4, 0), .7, .5, Color("33222a"), 7)
				for k in 5: m.cone(Vector3(0, .4 + k * .36, 0), Vector3(0, .72 + k * .36, 0), .34 - k * .03, .24 - k * .03, Color("b8a68c").darkened(.1 * (k % 2)), 6))

static func thing(id: String) -> ArrayMesh:
	return keep(id, func(m: Mesher):
		match id:
			"coin": m.cone(Vector3(0, -.03, 0), Vector3(0, .03, 0), .15, .15, Color("ffd257"), 7)
			"shard": m.cone(Vector3(0, 0, 0), Vector3(0, .26, 0), .1, 0, Color("8fe0d0"), 4)
			"arrow":
				m.glow = true
				m.cone(Vector3(0, 0, -.5), Vector3(0, 0, .35), .035, .05, Color("fff0c8"), 4)
				m.cone(Vector3(0, 0, .3), Vector3(0, 0, .65), .12, 0, Color("ffd98a"), 4)
			"wave":
				m.glow = true
				for i in 7:
					var a := -1.0 + i / 3.0
					m.box(Vector3(sin(a) * 1.5, 0, cos(a) * 1.0 - .5), Vector3(.5, .06, .34 - absf(a) * .2), Color("bfe9ff"))
			"soul":
				m.glow = true
				m.ball(Vector3.ZERO, Vector3(.2, .2, .26), Color("a6ffb0"), 6)
				m.cone(Vector3(0, 0, -.1), Vector3(0, .05, -.7), .15, 0, Color("5fd07a"), 5)
			"orb0", "orb1", "orb2":
				var c := [Color("9dff8a"), Color("8feaff"), Color("ff8a3a")][int(id[3])] as Color
				m.glow = true
				m.ball(Vector3.ZERO, Vector3.ONE * .16, Color.WHITE, 6)
				m.ball(Vector3(0, 0, 0), Vector3(.24, .13, .24), c, 7)
				m.cone(Vector3(0, 0, -.12), Vector3(0, 0, -.6), .17, 0, c, 5)
			"chest", "chestopen":
				m.box(Vector3(0, .4, 0), Vector3(1.6, .8, 1.0), Color("6b3f26"))
				for x in [-.6, 0, .6]: m.box(Vector3(x, .41, 0), Vector3(.14, .84, 1.06), Color("d9a441"))
				if id == "chest": m.cone(Vector3(-.8, .8, 0), Vector3(.8, .8, 0), .5, .5, Color("7d4a2c"), 8)
				else:
					m.box(Vector3(0, 1.2, -.6), Vector3(1.6, .8, .2), Color("7d4a2c"))
					m.glow = true
					m.box(Vector3(0, .8, 0), Vector3(1.4, .04, .8), Color("ffcf5a"))
			"spring", "springdry":
				m.cone(Vector3.ZERO, Vector3(0, .5, 0), 1.6, 1.45, Color("6b7280"), 10)
				m.cone(Vector3(0, .4, 0), Vector3(0, 1.4, 0), .3, .22, Color("8a92a0"), 7)
				m.cone(Vector3(0, 1.3, 0), Vector3(0, 1.5, 0), .4, .7, Color("8a92a0"), 9)
				m.glow = id == "spring"
				m.cone(Vector3(0, .5, 0), Vector3(0, .53, 0), 1.3, 1.3, Color("ff6f7d") if m.glow else Color("3a3b44"), 10)
				m.cone(Vector3(0, 1.5, 0), Vector3(0, 1.53, 0), .6, .6, Color("ff9aa4") if m.glow else Color("3a3b44"), 9)
			"merchant":
				m.box(Vector3(0, .5, .9), Vector3(2.8, 1.0, .8), Color("5a3a26"))
				m.box(Vector3(0, 1.04, .9), Vector3(3.0, .1, 1.0), Color("a03a2c"))
				m.cone(Vector3(0, 0, -.2), Vector3(0, 1.5, -.2), .55, .3, Color("5b4a78"), 8)
				m.ball(Vector3(0, 1.75, -.15), Vector3(.28, .28, .28), Color("c98f6b"), 7)
				m.cone(Vector3(0, 1.85, -.2), Vector3(0, 1.95, -.2), .55, .5, Color("d9a441"), 9)
				m.cone(Vector3(0, 1.95, -.2), Vector3(.1, 2.4, -.25), .3, .1, Color("d9a441"), 7)
				for x in [-1.3, 1.3]: m.cone(Vector3(x, 1, .9), Vector3(x, 2.7, .9), .06, .06, Color("4a3020"), 5)
				m.glow = true
				for x in [-1.3, 1.3]: m.ball(Vector3(x, 2.7, .9), Vector3(.17, .22, .17), Color("ffb14a"), 6)
				m.ball(Vector3(-.8, 1.25, .9), Vector3(.14, .18, .14), Color("ff3d74"), 5)
				m.ball(Vector3(0, 1.25, .9), Vector3(.14, .18, .14), Color("f2cf45"), 5)
				m.ball(Vector3(.8, 1.25, .9), Vector3(.14, .18, .14), Color("5f9dff"), 5)
			"altar":
				m.cone(Vector3.ZERO, Vector3(0, .35, 0), 1.7, 1.5, Color("3a3440"), 8)
				m.box(Vector3(0, .75, 0), Vector3(1.7, .8, 1.0), Color("4a4250"), .85)
				m.box(Vector3(0, 1.2, 0), Vector3(2.1, .16, 1.3), Color("5a5062"))
				for x in [-1.25, 1.25]: m.cone(Vector3(x, .3, -.3), Vector3(x * .8, 2.6, -.5), .2, .02, Color("d8cfb4"), 5)
				m.glow = true
				m.cone(Vector3(0, 1.28, 0), Vector3(0, 1.31, 0), .6, .6, Color("e0344a"), 9)
				m.cone(Vector3(0, 1.7, 0), Vector3(0, 2.2, 0), .18, 0, Color("ff5a6a"), 4)
				m.cone(Vector3(0, 1.7, 0), Vector3(0, 1.45, 0), .18, 0, Color("ff5a6a"), 4)
			"gate":
				for x in [-1.5, 1.5]:
					m.box(Vector3(x, 1.5, 0), Vector3(.6, 3.0, .7), Color("565464"), .85)
					m.box(Vector3(x, .2, 0), Vector3(.9, .4, 1.0), Color("454352"))
				m.box(Vector3(0, 3.1, 0), Vector3(3.9, .5, .8), Color("62607a"), .92)
	)

static func gear(it: Dictionary) -> ArrayMesh: # 바닥에 떨어진 장비
	var c: Color = D.RCOL[it.r]
	if it.slot == "weapon": return weapon(it.kind, c)
	return keep("g%s%d" % [it.slot, it.r], func(m: Mesher):
		var s := Color("8b8894")
		match it.slot:
			"helm":
				m.ball(Vector3(0, .3, 0), Vector3(.32, .36, .34), s, 8)
				m.box(Vector3(0, .22, .27), Vector3(.4, .12, .14), Color("1b1520"))
				m.glow = true
				m.cone(Vector3(0, .6, .1), Vector3(0, .9, -.2), .09, .02, c, 4)
			"armor":
				m.cone(Vector3(0, 0, 0), Vector3(0, .7, 0), .3, .42, s, 7)
				m.glow = true
				m.box(Vector3(0, .42, .34), Vector3(.2, .28, .08), c)
			"glove":
				for x in [-.2, .2]: m.cone(Vector3(x, 0, 0), Vector3(x, .45, 0), .12, .18, s, 6)
				m.glow = true
				for x in [-.2, .2]: m.box(Vector3(x, .3, .16), Vector3(.16, .08, .06), c)
			"boot":
				for x in [-.2, .2]:
					m.cone(Vector3(x, .1, -.05), Vector3(x, .55, -.05), .12, .17, s, 6)
					m.box(Vector3(x, .09, .08), Vector3(.22, .18, .44), s.darkened(.2))
				m.glow = true
				for x in [-.2, .2]: m.box(Vector3(x, .45, .1), Vector3(.18, .07, .07), c)
			_:
				for i in 10:
					var a := TAU * i / 10
					m.box(Vector3(cos(a) * .28, .35 + sin(a) * .28, 0), Vector3.ONE * .11, Color("d9a441"))
				m.glow = true
				m.ball(Vector3(0, .68 if it.slot == "ring" else .06, 0), Vector3.ONE * .15, c, 5)
	)
