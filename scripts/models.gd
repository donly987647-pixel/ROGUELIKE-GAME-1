class_name Models
extends RefCounted
# 사람·괴물·소품 모형. 모두 코드로 만든다. 앞쪽은 +Z.
static var kept := {}
const IRON := Color("6b6a6e")
const DARK := Color("35343a")
const BRASS := Color("9a7436")
const BONE := Color("b5a583")
const LEATHER := Color("3b281c")
const BLOOD := Color("5e1410")

static func keep(id: String, f: Callable, kind := "body") -> ArrayMesh:
	if not kept.has(id):
		var m := Mesher.new()
		f.call(m)
		kept[id] = m.done(kind)
	return kept[id]

static func part(to: Node3D, mesh: Mesh, p := Vector3.ZERO, n := "") -> MeshInstance3D:
	var i := MeshInstance3D.new()
	i.mesh = mesh
	i.position = p
	if n: i.name = n
	to.add_child(i)
	return i

static func V(x: float, y: float, z: float) -> Vector3: return Vector3(x, y, z)

# ---------- 무기 ----------
static func blade(m: Mesher, z0: float, l: float, w: float, col: Color, t := .035) -> void: # 가운데가 솟은 칼날
	var tip := V(0, 0, z0 + l)
	var k := z0 + l * .84
	for s in [-1, 1]:
		for u in [-1, 1]:
			var o := V(s, u * 2, 0)
			m.quad(V(s * w, 0, z0), V(0, u * t, z0), V(0, u * t, k), V(s * w * .8, 0, k), col.darkened(.12 if s > 0 else 0.0), o)
			m.tri(V(s * w * .8, 0, k), V(0, u * t, k), tip, col, o)

static func weapon(kind: String, glow := Color.TRANSPARENT) -> ArrayMesh:
	return keep("w" + kind + glow.to_html(), func(m: Mesher):
		var g := glow.a > 0
		if kind == "bow": # 세로로 든 활
			for s in [-1, 1]:
				m.tube([V(0, 0, .02), V(0, .22 * s, .16), V(0, .55 * s, .2), V(0, .85 * s, .02), V(0, 1.0 * s, .1)], [.045, .042, .034, .022, .008], Color("4a2f1c"), 6)
				m.metal = .8
				m.cone(V(0, .3 * s, .18), V(0, .42 * s, .2), .05, .045, BRASS, 6)
				m.metal = 0.0
				m.glow = g
				if g: m.cone(V(0, .5 * s, .245), V(0, .84 * s, .06), .014, .008, glow, 4)
				m.glow = false
				m.cone(V(0, .92 * s, .05), V(0, 0, -.12), .006, .006, Color("cfc3a4"), 3)
			m.cone(V(0, -.1, .02), V(0, .1, .02), .055, .055, LEATHER, 6)
			return
		var big := kind == "great"
		m.cone(V(0, 0, -.42 if big else -.24), V(0, 0, .12), .032, .032, LEATHER, 6)
		m.metal = .9
		m.ball(V(0, 0, -.47 if big else -.28), Vector3.ONE * (.075 if big else .055), BRASS, 7)
		var w := .36 if big else .24
		for s in [-1, 1]: m.tube([V(0, 0, .14), V(w * .6 * s, 0, .15), V(w * s, 0, .24 if big else .1)], [.055, .045, .015], BRASS, 6)
		var c := Color("9aa0a8") if not big else Color("85888f")
		var l := 1.95 if big else 1.3
		blade(m, .16, l, .16 if big else .075, c, .045 if big else .03)
		if big: for s in [-1, 1]: for i in 2: m.tri(V(.14 * s, 0, .3 + i * .16), V(.14 * s, 0, .44 + i * .16), V(.25 * s, 0, .34 + i * .16), c, Vector3.UP)
		m.metal = 0.0
		m.glow = g
		if g: # 홈을 따라 빛나는 문양
			var w2 := .03 if big else .016
			var y := .05 if big else .034
			for u in [-1, 1]:
				m.quad(V(-w2, u * y, .3), V(w2, u * y, .3), V(w2 * .5, u * y, .2 + l * .8), V(-w2 * .5, u * y, .2 + l * .8), glow, V(0, u, 0))
				for i in 4: m.quad(V(-w2 * 2.6, u * y, .38 + i * l * .16), V(0, u * y, .42 + i * l * .16), V(w2 * 2.6, u * y, .38 + i * l * .16), V(0, u * y, .34 + i * l * .16), glow, V(0, u, 0))
		m.glow = false)

# ---------- 팔다리 ----------
static func leg(id: String, col: Color, plate := Color.TRANSPARENT, h := .9, w := .1) -> ArrayMesh:
	return keep("leg" + id, func(m: Mesher):
		var iron := plate.a > 0
		m.cone(V(0, .04, 0), V(0, -h * .46, .02), w * 1.05, w * .75, col, 7)
		m.metal = .8 if iron else 0.0
		var p := plate if iron else col.darkened(.2)
		m.cone(V(0, -h * .44, .02), V(0, -h * .88, -.02), w * .85, w * .6, p, 7)
		if iron:
			m.ball(V(0, -h * .46, .06), V(w * .85, w * .95, w * .8), p.lightened(.12), 7, 4)
			m.cone(V(0, -h * .1, .02), V(0, -h * .36, .03), w * 1.2, w, p, 7)
		m.metal = .5 if iron else 0.0
		m.box(V(0, -h * .94, .06), V(w * 1.5, h * .12, w * 3.1), p.darkened(.25), .75))

static func arm(id: String, col: Color, hand: Color, plate := Color.TRANSPARENT, w := .08, l := .62) -> ArrayMesh:
	return keep("arm" + id, func(m: Mesher):
		var iron := plate.a > 0
		m.cone(V(0, .02, 0), V(0, -l * .48, -.01), w * 1.15, w * .85, col, 7)
		m.metal = .8 if iron else 0.0
		m.cone(V(0, -l * .44, -.01), V(0, -l * .86, .07), w * (1.15 if iron else .85), w * .75, plate if iron else col, 7)
		if iron: m.cone(V(0, -l * .46, -.04), V(0, -l * .5, -.2), w * .6, 0, plate, 5)
		m.metal = .5 if iron else 0.0
		m.ball(V(0, -l * .95, .09), V(w * .85, w * 1.0, w * .85), hand, 6, 4)
		m.metal = 0.0)

static func bone_leg(id: String, c: Color, h := .9) -> ArrayMesh:
	return keep("leg" + id, func(m: Mesher):
		m.tube([V(0, 0, 0), V(0, -.05, .01), V(0, -h * .42, .04), V(0, -h * .47, .04)], [.06, .035, .032, .055], c, 6)
		m.tube([V(0, -h * .47, .04), V(0, -h * .55, .03), V(0, -h * .9, -.02)], [.05, .032, .035], c.darkened(.1), 6)
		for i in 3: m.cone(V((i - 1) * .02, -h * .93, 0), V((i - 1) * .05, -h * .97, .2), .024, .012, c, 4))
static func bone_arm(id: String, c: Color, l := .62) -> ArrayMesh:
	return keep("arm" + id, func(m: Mesher):
		m.tube([V(0, 0, 0), V(0, -.05, 0), V(0, -l * .45, -.02), V(0, -l * .5, -.02)], [.055, .028, .025, .042], c, 6)
		m.cone(V(0, -l * .5, -.02), V(0, -l * .92, .08), .03, .025, c.darkened(.1), 5)
		for i in 3: m.cone(V((i - 1) * .02, -l * .92, .08), V((i - 1) * .035, -l * 1.08, .13), .018, .008, c, 4))

# 뼈대에 얹은 몸: 몸통, 다리 둘, 팔 둘. hip은 허리 높이, al은 팔 길이, neck보다 위는 머리
static func rig(id: String, body: Callable, l: Mesh, r: Mesh, size := 1.0, wide := .27, hip := .9, sh := .54, gap := .12, al := .62, neck := -1.0, cape: Mesh = null) -> Doll:
	var n := Doll.build(id, {"body": keep(id, body), "legL": l, "legR": l, "armL": r, "armR": r, "cape": cape}, {"hip": hip, "wide": wide, "sh": sh, "gap": gap, "al": al, "neck": neck if neck > 0 else sh + .1})
	n.scale = Vector3.ONE * size
	return n

static func hold(r: Doll, mesh: Mesh, right := true) -> MeshInstance3D: return r.attach(mesh, right)

# 네발·벌레처럼 뼈대가 없는 것
static func beast(id: String, body: Callable, l: Mesh, size: float, hip: float, legs: Array) -> Node3D:
	var n := Node3D.new()
	var b := part(n, keep(id, body), V(0, hip, 0), "body")
	for i in legs.size(): part(b, l, legs[i], "leg%d" % i)
	n.set_meta("hip", hip)
	n.scale = Vector3.ONE * size
	return n

static func rags(m: Mesher, y0: float, y1: float, r0: float, r1: float, c: Color, n := 9, seed := 1) -> void: # 찢어진 옷자락
	for i in n:
		var a := TAU * i / n
		var b := TAU * (i + 1) / n
		var f := func(t: float, r: float, y: float): return V(cos(t) * r, y, sin(t) * r * .85)
		var cut := (sin(i * 2.7 + seed) * .5 + .5) * absf(y1 - y0) * .35
		m.sheet(f.call(a, r0, y0), f.call(b, r0, y0), f.call(b - .08, r1, y1 + cut * .4), f.call(a + .1, r1 * .96, y1 + cut), c.darkened(.18 * (i % 3)), .55)

static func cloak(id: String, c: Color, w := .3, l := 1.3) -> ArrayMesh: # 끝이 찢어진 망토
	return keep(id, func(m: Mesher):
		var n := 7
		for i in n:
			var u := lerpf(-1, 1, float(i) / n)
			var v := lerpf(-1, 1, float(i + 1) / n)
			var f := func(t: float, k: float, j: int): return V(t * w * (1 + k * .75), -l * k, -.1 - .28 * k + .07 * cos(t * 1.4) + (.05 if (i + j) % 2 else -.03) * k)
			var c2 := c.darkened(.2 * (i % 2))
			m.sheet(f.call(u, 0, 0), f.call(v, 0, 1), f.call(v, .55, 1), f.call(u, .55, 0), c2, .5)
			m.sheet(f.call(u, .55, 0), f.call(v, .55, 1), f.call(v * .97, 1.0 - .13 * ((i * 5) % 3) * .6, 1), f.call(u * 1.02, .93 - .1 * ((i * 7) % 3) * .6, 0), c2.darkened(.15), .5))

static func eyes(m: Mesher, y: float, z: float, c: Color, gap := .05, s := .035) -> void:
	m.glow = true
	for k in [-1, 1]: m.box(V(gap * k, y, z), V(s, s * .6, .02), c)
	m.glow = false

static func skull(m: Mesher, p: Vector3, z: float, c: Color, eye: Color) -> void:
	m.ball(p + V(0, .03, -.02) * z, V(.125, .125, .145) * z, c, 9, 6)
	m.box(p + V(0, -.07, .07) * z, V(.14, .09, .1) * z, c, 1.15)
	m.box(p + V(0, -.135, .06) * z, V(.12, .045, .11) * z, c.darkened(.25), 1.1)
	for s in [-1, 1]:
		m.ball(p + V(.05 * s, .0, .1) * z, V(.038, .036, .03) * z, Color("0c0808"), 6, 4)
		m.cone(p + V(.09 * s, -.02, .06) * z, p + V(.05 * s, -.05, .11) * z, .022 * z, .018 * z, c, 5)
	m.box(p + V(0, -.045, .125) * z, V(.025, .035, .02) * z, Color("0c0808"))
	for i in 4: m.box(p + V((i - 1.5) * .028, -.112, .118) * z, V(.018, .022, .02) * z, c.lightened(.2))
	eyes(m, p.y + .002 * z, p.z + .131 * z, eye, .05 * z, .03 * z)

static func ribs(m: Mesher, c: Color) -> void:
	m.cone(V(0, 0, 0), V(0, .05, 0), .13, .1, c, 7, .7)
	for i in 6: m.ball(V(0, .06 + i * .095, -.04), V(.04, .042, .045), c.darkened(.1), 5, 4)
	for i in 5:
		var y := .24 + i * .075
		var w := .155 + .02 * sin(i * .8)
		for s in [-1, 1]: m.tube([V(0, y + .03, -.05), V(w * s, y + .02, -.03), V(w * .95 * s, y - .02, .09), V(.03 * s, y - .03, .14)], [.018, .02, .018, .014], c.darkened(.06 * (i % 2)), 4)
	m.box(V(0, .38, .145), V(.045, .28, .02), c)
	for s in [-1, 1]: m.cone(V(0, .57, .06), V(.24 * s, .57, 0), .025, .03, c, 5)

static func pauldron(m: Mesher, s: float, c: Color, x := .27, y := .57, z := 1.0, spikes := 0) -> void: # 겹친 어깨 갑옷
	m.metal = .85
	for i in 3: m.ball(V((x + i * .035) * s, y + .03 - i * .055, 0), V(.135 - i * .012, .09, .15 - i * .01) * z, c.darkened(.12 * i), 8, 5)
	for i in spikes: m.cone(V((x + .02) * s, y + .07, (i - (spikes - 1) / 2.0) * .1), V((x + .13) * s, y + .26, (i - (spikes - 1) / 2.0) * .16), .032, 0, c.lightened(.2), 5)
	m.metal = 0.0

static func cuirass(m: Mesher, cloth: Color, plate: Color, w := .2) -> void: # 갑옷 입은 몸통
	m.cone(V(0, -.04, 0), V(0, .24, 0), w * .92, w * .8, cloth, 9, .7)
	m.metal = .85
	m.cone(V(0, .2, 0), V(0, .46, .01), w * .86, w * 1.15, plate, 10, .74)
	m.cone(V(0, .46, .01), V(0, .6, 0), w * 1.15, w * .55, plate.darkened(.1), 10, .74)
	m.box(V(0, .4, w * .84), V(.02, .3, .03), plate.lightened(.2))
	m.metal = 0.0
	m.cone(V(0, .0, 0), V(0, .055, 0), w * .99, w * .99, LEATHER, 9, .74)
	m.metal = .9
	m.box(V(0, .025, w * .75), V(.09, .08, .03), BRASS)
	m.metal = 0.0

# ---------- 주인공 ----------
# 고유 장비의 생김새: 쇠 색, 장식 색, 빛 색, 덧붙임. tools/make_art.py도 이 표를 읽어 그림을 만든다
const SKIN := {
	"stormboots": ["3f5578", "c0c8d8", "5aa0ff", "wing"],
	"tribow": ["6a2a1c", "b8b0a0", "ff5a3a", "spike"],
	"bloodhelm": ["6a1c18", "b89048", "ff3020", "plain"],
	"stormring": ["8a94b0", "c0c8d8", "6aa8ff", "spike"],
	"hunterneck": ["a08a60", "c8b48c", "ff9a30", "fang"],
	"mirror": ["c8d4e0", "e8eef4", "a8e0ff", "plain"],
	"emberhand": ["3a2a28", "a8622a", "ff6a1a", "spike"],
	"windblade": ["b0c8b8", "9ab0a0", "7af0c0", "wing"],
	"earthrend": ["6a5c4c", "a87838", "ff8a2a", "spike"],
	"reaper": ["4c5048", "8a8468", "8af060", "fang"],
	"deadring": ["b8ac8c", "8a8468", "8af060", "skull"],
	"gravemail": ["5c6054", "a89c78", "8af060", "skull"],
	"frostblade": ["a8c8e0", "d8e4f0", "6ad0ff", "spike"],
	"glacier": ["7aa0c0", "d8e4f0", "6ad0ff", "spike"],
	"everfrost": ["90b4d0", "d8e4f0", "6ad0ff", "spike"],
	"abyssbow": ["2c1c2c", "8a3a2a", "ff5a2a", "wing"],
	"lordhand": ["2c2020", "b8762a", "ff5a1a", "fang"],
	"abysscrown": ["2c2026", "d89a3a", "ff4a1a", "crown"],
	"midas": ["e0a838", "f4d070", "ffd860", "crown"],
	"haggle": ["5a3a5a", "e0b050", "ffd060", "plain"],
	"gambler": ["d8d0c0", "c8963c", "ff4a6a", "plain"],
	"doom": ["24202a", "6a2a4a", "ff2a6a", "spike"],
	"shard": ["6a5a90", "c0b0e0", "b080ff", "spike"],
	"phoenix": ["8a3a1c", "f0b040", "ffa020", "wing"],
	"grave_helm": ["8a8468", "4a5a3a", "8af060", "skull"],
	"grave_armor": ["8a8468", "4a5a3a", "8af060", "skull"],
	"grave_glove": ["8a8468", "4a5a3a", "8af060", "skull"],
	"grave_boot": ["8a8468", "4a5a3a", "8af060", "skull"],
	"frost_helm": ["5a7ca8", "d0e0f0", "6ad0ff", "horn"],
	"frost_armor": ["5a7ca8", "d0e0f0", "6ad0ff", "horn"],
	"frost_glove": ["5a7ca8", "d0e0f0", "6ad0ff", "horn"],
	"frost_boot": ["5a7ca8", "d0e0f0", "6ad0ff", "horn"],
	"abyss_helm": ["33201e", "a8481c", "ff6a1a", "spike"],
	"abyss_armor": ["33201e", "a8481c", "ff6a1a", "spike"],
	"abyss_glove": ["33201e", "a8481c", "ff6a1a", "spike"],
	"abyss_boot": ["33201e", "a8481c", "ff6a1a", "spike"],
}
static func shine(w: Dictionary) -> Color: # 무기 문양의 빛
	return Color.TRANSPARENT if not w or w.r < 2 else Color(SKIN[w.u][2]) if w.u else D.RCOL[2]

# 입은 장비가 그대로 보인다. kit: 부위 → 장비
static func hero(kind: String, glow := Color.TRANSPARENT, kit := {}) -> Doll:
	var id := "hero"
	var tone := {}
	for s in ["helm", "armor", "glove", "boot"]:
		var it: Dictionary = kit.get(s, {})
		var g: int = -1 if not it else it.r
		var u: Array = SKIN[it.u] if it and it.u else []
		tone[s] = {"g": g, "plate": Color(u[0]).lerp(Color("55565c"), .35).darkened(.32) if u else [Color("5f6168"), Color("5a5048"), Color("6c7078"), Color("7a7f88")][g + 1], "trim": Color(u[1]).darkened(.35) if u else BRASS.darkened(.15), "glow": Color(u[2]) if u else Color("ffb040"), "add": u[3] if u else "", "u": not u.is_empty()}
		id += "_" + (it.u if u else str(g))
	var A: Dictionary = tone.armor
	var H: Dictionary = tone.helm
	var cloth: Color = Color(A.glow).darkened(.58).lerp(Color("571511"), .3) if A.u else [Color("571511"), Color("4a3524"), Color("3a3a42"), Color("6a1410")][A.g + 1]
	var plate: Color = A.plate
	var r := rig(id, func(m: Mesher):
		cuirass(m, Color("241c1c"), plate, .21)
		rags(m, .02, -.5, .2, .3, Color("2a1d1a"), 9)
		m.sheet(V(-.09, .02, .16), V(.09, .02, .16), V(.11, -.62, .24), V(-.11, -.55, .24), cloth, .5) # 앞자락
		m.metal = .8
		for s in [-1, 1]:
			m.box(V(.17 * s, -.12, .04), V(.13, .24, .2), plate.darkened(.2), .8)
			m.box(V(.18 * s, .1, .13), V(.06, .09, .05), LEATHER)
		if A.g >= 2: # 가슴 장식
			for s in [-1, 1]: m.tube([V(0, .3, .19), V(.09 * s, .42, .2), V(.17 * s, .5, .12)], [.02, .018, .01], A.trim, 5)
		m.metal = 0.0
		if A.u:
			m.glow = true
			m.ball(V(0, .4, .2), V(.045, .06, .03), A.glow, 6, 4)
			m.glow = false
		pauldron(m, 1, plate, .27, .57, 1.12 + .1 * maxi(0, A.g - 1), 3 if A.g >= 3 else 0)
		pauldron(m, -1, plate, .28, .58, 1.3 + .05 * maxi(0, A.g - 1), 3)
		if A.add == "skull": for s in [-1, 1]: skull(m, V(.33 * s, .66, .1), .9, BONE, A.glow)
		if A.add == "wing": for s in [-1, 1]: for i in 3: m.cone(V(.3 * s, .62, -.08), V((.5 + i * .09) * s, .98 - i * .15, -.24), .045, 0, A.glow.darkened(.25), 4)
		for i in 9: # 털 깃
			var a := TAU * i / 9
			m.cone(V(cos(a) * .13, .58, sin(a) * .11 - .02), V(cos(a) * .24, .6, sin(a) * .2 - .04), .075, .01, Color("2b211b").lightened(.04 * (i % 3)), 5)
		m.ball(V(0, .76, .0), V(.105, .13, .115), Color("120d0d"), 9, 6)
		if H.g < 1: # 두건
			m.cone(V(0, .6, -.02), V(0, .8, -.03), .17, .155, cloth.darkened(.15), 10)
			m.tube([V(0, .79, -.03), V(0, .9, -.05), V(0, .98, -.12), V(0, .97, -.24)], [.16, .125, .06, .01], cloth, 10)
			m.metal = .9
			m.box(V(0, .7, .13), V(.13, .1, .05), H.plate, .8)
		else: # 투구
			m.metal = .88
			m.cone(V(0, .62, -.01), V(0, .84, -.01), .15, .152, H.plate, 10)
			m.ball(V(0, .84, -.01), V(.152, .13, .16), H.plate.lightened(.06), 10, 6)
			m.box(V(0, .87, .12), V(.032, .2, .08), H.trim if H.g >= 2 else H.plate.lightened(.2))
			m.box(V(0, .68, .135), V(.15, .1, .06), H.plate.darkened(.12), .75)
			if H.g >= 2: m.cone(V(0, .835, -.01), V(0, .865, -.01), .162, .162, H.trim, 10)
			m.metal = 0.0
			if H.g == 2 or H.add in ["horn", "plain", "fang", "skull"]:
				m.tag = 1
				for s in [-1, 1]: m.tube([V(.13 * s, .87, 0), V(.27 * s, .9, .0), V(.33 * s, 1.08, .04)], [.045, .034, .004], BONE.darkened(.1), 6)
			m.tag = 1
			if H.add in ["crown", "spike", "horn"]:
				for i in 5: m.cone(V((i - 2) * .06, .93, .06 - absf(i - 2) * .035), V((i - 2) * .09, 1.16 - absf(i - 2) * .05, .06 - absf(i - 2) * .05), .026, 0, H.trim, 4)
			m.metal = .9
		m.box(V(0, .77, .105), V(.17, .06, .1), Color("0b0808"), .7)
		m.metal = 0.0
		m.tag = 0
		eyes(m, .785, .162 if H.g >= 1 else .146, H.glow, .042, .038 if H.u else .034)
		, leg(id, Color("1f1a1b"), tone.boot.plate.darkened(.1)), arm(id, Color("262023"), tone.glove.glow.darkened(.6) if tone.glove.u else LEATHER, tone.glove.plate.darkened(.05)), 1.0, .27, .9, .54, .12, .62, -1.0, cloak("cape" + cloth.to_html(), cloth, .27, 1.3))
	hold(r, weapon(kind, glow), kind != "bow")
	return r

# ---------- 적 ----------
static func robe(m: Mesher, c: Color, hip: float) -> void:
	m.cone(V(0, -.05, 0), V(0, .5, 0), .2, .2, c, 10, .8)
	m.cone(V(0, .48, 0), V(0, .62, 0), .23, .1, c.lightened(.08), 10, .8)
	rags(m, .04, -hip + .06, .2, .42, c, 11, 3)
	rags(m, .3, -hip * .45, .2, .32, c.lightened(.07), 8, 5)

static func foe(id: String) -> Node3D:
	var r: Node3D
	match id:
		"skel":
			r = rig(id, func(m: Mesher):
				ribs(m, BONE)
				skull(m, V(0, .76, .02), 1.12, BONE, Color("ff5a2a"))
				rags(m, .04, -.42, .14, .2, Color("38261c"), 7)
				m.metal = .6
				m.cone(V(0, .82, 0), V(0, .93, -.01), .15, .08, Color("5b4636"), 9) # 녹슨 투구
				m.cone(V(0, .8, 0), V(0, .83, 0), .165, .16, Color("4a3528"), 9)
				m.metal = 0.0
				pauldron(m, 1, Color("5b4636"), .25, .57, .95), bone_leg(id, BONE), bone_arm(id, BONE), 1.0, .25)
			hold(r, weapon("sword"))
		"archer":
			r = rig(id, func(m: Mesher):
				ribs(m, BONE.darkened(.15))
				skull(m, V(0, .75, .02), 1.08, BONE.darkened(.1), Color("9dff6a"))
				var c := Color("2a3224")
				m.cone(V(0, .55, -.02), V(0, .76, -.05), .21, .15, c, 9)
				m.tube([V(0, .76, -.05), V(0, .9, -.05), V(0, .98, -.16)], [.155, .115, .01], c, 9)
				rags(m, .06, -.48, .15, .22, c, 8)
				m.cone(V(.1, .12, -.16), V(-.12, .62, -.2), .055, .065, LEATHER, 7)
				for i in 4: m.cone(V(-.1 - i * .015, .6, -.2), V(-.17 - i * .02, .82, -.22), .01, .02, Color("8a7a60"), 4), bone_leg(id, BONE.darkened(.12)), bone_arm(id, BONE.darkened(.12)), .97, .24)
			hold(r, weapon("bow"), false)
		"ghoul": # 허리가 굽은 식시귀
			r = rig(id, func(m: Mesher):
				var c := Color("7a7a62")
				m.tube([V(0, -.04, 0), V(0, .2, .06), V(0, .42, .2), V(0, .5, .34)], [.13, .12, .19, .09], c, 9, .8)
				for i in 6: m.cone(V(0, .05 + i * .08, -.08 + i * .045), V(0, .1 + i * .085, -.2 + i * .05), .035, 0, c.lightened(.2), 4)
				for s in [-1, 1]: for i in 4: m.cone(V(0, .2 + i * .06, .19 + i * .035), V(.14 * s, .18 + i * .06, .12 + i * .035), .014, .012, c.lightened(.15), 4)
				m.ball(V(0, .56, .46), V(.105, .11, .14), c.lightened(.05), 9, 6)
				m.box(V(0, .47, .54), V(.12, .05, .14), Color("3a0c0a"))
				for i in 5: m.cone(V((i - 2) * .025, .5, .6), V((i - 2) * .027, .45, .61), .01, 0, Color("d8cda8"), 3)
				for s in [-1, 1]: m.cone(V(.09 * s, .58, .42), V(.2 * s, .66, .34), .03, 0, c, 4)
				rags(m, .02, -.3, .13, .18, Color("30221a"), 6)
				eyes(m, .59, .588, Color("ffe08a"), .045, .034), leg(id, Color("6c6c56"), Color.TRANSPARENT, .74, .075), keep("claw", func(m: Mesher):
				var c := Color("6c6c56")
				m.tube([V(0, 0, 0), V(0, -.36, -.04), V(0, -.72, .1)], [.07, .045, .04], c, 6)
				for i in 4: m.cone(V((i - 1.5) * .025, -.72, .1), V((i - 1.5) * .06, -.95, .2), .018, 0, Color("cbbd96"), 4)), 1.0, .2, .74, .42, .12, .84, .46)
		"golem": # 무덤돌을 뭉친 거인
			r = rig(id, func(m: Mesher):
				var c := Color("5d5a55")
				m.ball(V(0, .5, 0), V(.42, .36, .3), c, 8, 5)
				m.ball(V(.1, .15, .02), V(.28, .22, .22), c.darkened(.2), 7, 5)
				m.box(V(-.16, .74, -.05), V(.34, .4, .24), c.lightened(.08), .8)
				m.box(V(.2, .7, -.08), V(.3, .5, .16), c.lightened(.14), .92) # 등에 박힌 묘비
				m.box(V(.2, .78, .02), V(.05, .24, .03), Color("24211f"))
				m.box(V(.2, .82, .02), V(.15, .05, .03), Color("24211f"))
				for s in [-1, 1]: m.ball(V(.45 * s, .6, 0), V(.24, .22, .24), Color("49503c"), 8, 5)
				skull(m, V(0, .62, .26), 1.3, BONE.darkened(.25), Color("9dff6a"))
				m.glow = true
				for q in [[-.2, .42, .24, .3], [.16, .34, .25, -.5], [.0, .24, .24, .2]]: m.cone(V(q[0], q[1], q[2]), V(q[0] + q[3] * .4, q[1] - .14, q[2] + .02), .016, .004, Color("9dff6a"), 4)
				, leg(id, Color("4d4a46"), Color.TRANSPARENT, .62, .17), keep("fist", func(m: Mesher):
				var c := Color("55524d")
				m.cone(V(0, 0, 0), V(0, -.4, 0), .14, .12, c, 7)
				m.cone(V(0, -.36, 0), V(0, -.7, .06), .13, .2, c.lightened(.06), 7)
				m.ball(V(0, -.78, .08), V(.23, .2, .22), c.darkened(.1), 7, 5)), 1.6, .5, .62, .58, .2, .86, 9.0)
		"wolf":
			r = beast(id, func(m: Mesher):
				var c := Color("5a636e")
				m.tube([V(0, .16, -.62), V(0, .2, -.3), V(0, .24, .1), V(0, .3, .36), V(0, .42, .5)], [.1, .17, .2, .22, .14], c, 9)
				m.ball(V(0, .46, .6), V(.13, .125, .17), c.lightened(.05), 8, 6)
				m.box(V(0, .42, .79), V(.1, .07, .2), c.darkened(.1), .8)
				m.box(V(0, .36, .77), V(.08, .035, .17), Color("3a0c0a"))
				for s in [-1, 1]:
					m.cone(V(.07 * s, .54, .55), V(.11 * s, .72, .5), .045, 0, c.darkened(.2), 4)
					for i in 2: m.cone(V(.03 * s, .4, .87 - i * .06), V(.03 * s, .33, .87 - i * .06), .012, 0, Color("e0dcc8"), 3)
				for i in 9: for s in [-1, 0, 1]: m.cone(V(.08 * s, .36, .42 - i * .1), V(.15 * s, .52 - i * .014 - absf(s) * .08, .28 - i * .11), .06, 0, c.lightened(.06 + .1 * (i % 2)), 4)
				m.tube([V(0, .18, -.6), V(0, .22, -.82), V(0, .08, -1.05)], [.07, .09, .01], c.darkened(.1), 6)
				eyes(m, .5, .745, Color("8fdcff"), .055, .035), leg(id, Color("4c545e"), Color.TRANSPARENT, .56, .065), 1.25, .52, [V(-.13, .06, .3), V(.13, .06, .3), V(-.13, .04, -.48), V(.13, .04, -.48)])
		"shaman", "priest":
			var fire := id == "priest"
			var glow := Color("ff8a2a") if fire else Color("8fe4ff")
			r = rig(id, func(m: Mesher):
				var c := Color("45100e") if fire else Color("22303f")
				robe(m, c, .9)
				m.cone(V(0, .56, 0), V(0, .64, 0), .2, .13, BRASS if fire else Color("6a7480"), 9)
				if fire:
					skull(m, V(0, .77, .02), 1.05, Color("8a6a4a"), glow)
					m.metal = .8
					m.cone(V(0, .82, -.01), V(0, 1.2, -.03), .13, .16, Color("5a1512"), 4) # 주교관
					m.cone(V(0, 1.2, -.03), V(0, 1.32, -.03), .16, 0, Color("5a1512"), 4)
					m.metal = 0.0
				else:
					skull(m, V(0, .77, .03), 1.0, Color("a7a28c"), glow)
					m.cone(V(0, .62, -.03), V(0, .84, -.05), .18, .15, c, 9)
					m.tag = 1
					for s in [-1, 1]:
						m.tube([V(.09 * s, .88, 0), V(.22 * s, 1.06, -.02), V(.2 * s, 1.28, .05)], [.035, .026, .006], Color("8a7a60"), 5)
						m.cone(V(.2 * s, 1.03, -.01), V(.36 * s, 1.14, .03), .02, 0, Color("8a7a60"), 4)
				m.tag = 0
				for i in 3: m.ball(V(.1 - i * .1, .12, .2), V(.045, .05, .045), BONE, 6, 4), bone_leg("robe", Color("171112")), arm(id, Color("45100e") if fire else Color("22303f"), Color("6a5a48")), 1.06, .24)
			hold(r, keep("staff" + id, func(m: Mesher):
				m.tube([V(0, -.7, 0), V(.02, 0, 0), V(-.01, .7, .02)], [.022, .028, .03], Color("3a281b"), 6)
				for i in 4: m.tube([V(0, .68, .02), V(cos(i * 1.57) * .13, .82, .02 + sin(i * 1.57) * .13), V(cos(i * 1.57) * .05, 1.06, .02 + sin(i * 1.57) * .05)], [.025, .02, .004], Color("2b2420"), 4)
				m.glow = true
				m.ball(V(0, .88, .02), V(.07, .1, .07), glow, 7, 5)))
		"icer":
			r = rig(id, func(m: Mesher):
				var c := Color("3a4652")
				cuirass(m, Color("1d242c"), c, .18)
				rags(m, .04, -.55, .17, .26, Color("1f2a36"), 8)
				m.cone(V(0, .56, -.02), V(0, .78, -.04), .19, .15, Color("25313e"), 9)
				m.tube([V(0, .78, -.04), V(0, .92, -.05), V(0, 1.0, -.18)], [.155, .11, .01], Color("25313e"), 9)
				m.ball(V(0, .76, .03), V(.1, .12, .1), Color("0c1014"), 8, 5)
				for i in 5: m.cone(V((i - 2) * .1, .56, -.12), V((i - 2) * .19, .95 - absf(i - 2) * .08, -.32), .035, 0, Color("a9d4e6"), 5)
				eyes(m, .78, .125, Color("8fe4ff"), .042, .034), leg(id, Color("1d242c"), Color("3a4652")), arm(id, Color("1d242c"), Color("3a4652"), Color("3a4652")), 1.02, .24)
			hold(r, weapon("bow", Color("8feaff")), false)
		"guard":
			r = rig(id, func(m: Mesher):
				var c := Color("4b5663")
				cuirass(m, Color("1b2129"), c, .27)
				rags(m, .02, -.5, .25, .34, Color("1f2a3a"), 9)
				m.metal = .85
				m.cone(V(0, .6, 0), V(0, .92, .0), .15, .14, c, 10)
				m.cone(V(0, .92, 0), V(0, 1.06, -.02), .14, .02, c.lightened(.1), 10)
				m.box(V(0, .78, .13), V(.035, .28, .05), c.lightened(.2))
				m.metal = 0.0
				for s in [-1, 1]:
					pauldron(m, s, c, .34, .58, 1.5, 2)
					m.tag = 1
					m.tube([V(.12 * s, .92, 0), V(.27 * s, 1.02, 0), V(.3 * s, 1.2, .06)], [.04, .03, .005], Color("8b8f8a"), 6)
					m.tag = 0
				m.glow = true
				m.box(V(0, .82, .155), V(.17, .025, .02), Color("8fe4ff")), leg(id, Color("1b2129"), Color("4b5663"), .9, .13), arm(id, Color("1b2129"), Color("3a434e"), Color("4b5663"), .1), 1.32, .36, .9, .56, .16)
			hold(r, keep("mace", func(m: Mesher):
				m.cone(V(0, 0, -.25), V(0, 0, .8), .03, .035, LEATHER, 6)
				m.metal = .9
				m.ball(V(0, 0, .88), V(.13, .13, .14), Color("5a626c"), 8, 6)
				for i in 8: m.cone(V(cos(i * .785) * .1, sin(i * .785) * .1, .88), V(cos(i * .785) * .23, sin(i * .785) * .23, .88 + .05 * (i % 2)), .035, 0, Color("8c949c"), 4)
				m.cone(V(0, 0, 1.0), V(0, 0, 1.18), .04, 0, Color("8c949c"), 5)))
			r.attach(keep("shield", func(m: Mesher):
				var c := Color("39434f")
				m.metal = .8
				for s in [-1, 1]:
					m.quad(V(0, .42, .14), V(.3 * s, .36, .04), V(.27 * s, -.12, .04), V(0, -.16, .16), c, V(0, 0, 1))
					m.tri(V(0, -.16, .16), V(.27 * s, -.12, .04), V(0, -.62, .08), c.darkened(.15), V(0, 0, 1))
					m.quad(V(0, .42, .1), V(.3 * s, .36, 0), V(.27 * s, -.12, 0), V(0, -.6, .04), c.darkened(.4), V(0, 0, -1))
					m.tube([V(0, .43, .13), V(.3 * s, .37, .03), V(.27 * s, -.12, .03), V(0, -.63, .08)], [.022, .022, .022, .022], Color("7b8590"), 4)
				m.metal = 0.0
				skull(m, V(0, .1, .17), 1.0, Color("8c949c"), Color("8fe4ff"))), false)
		"imp":
			r = rig(id, func(m: Mesher):
				var c := Color("7a1e12")
				m.tube([V(0, -.03, 0), V(0, .16, .03), V(0, .36, .06), V(0, .44, .1)], [.12, .15, .16, .07], c, 8, .85)
				m.ball(V(0, .54, .14), V(.12, .115, .13), c.lightened(.08), 9, 6)
				m.box(V(0, .47, .24), V(.13, .04, .08), Color("1c0605"))
				for i in 5: m.cone(V((i - 2) * .025, .49, .275), V((i - 2) * .027, .45, .28), .01, 0, Color("e0d0a0"), 3)
				for s in [-1, 1]:
					m.tube([V(.07 * s, .62, .12), V(.18 * s, .74, .1), V(.2 * s, .9, .18)], [.035, .026, .004], Color("241512"), 5)
					m.cone(V(.1 * s, .55, .12), V(.26 * s, .62, .04), .035, 0, c, 4)
					var w := [V(.06 * s, .34, -.1), V(.5 * s, .74, -.24), V(.8 * s, .42, -.3), V(.56 * s, .3, -.26), V(.44 * s, .08, -.24)]
					m.sheet(w[0], w[1], w[2], w[3], Color("4a100b"), .3)
					m.sheet(w[0], w[3], w[4], V(.1 * s, .12, -.12), Color("4a100b"), .3)
					for j in [1, 2, 4]: m.cone(w[0], w[j], .022, .006, Color("2c0b08"), 4)
				m.tube([V(0, .0, -.1), V(0, -.1, -.34), V(.1, .06, -.52)], [.04, .025, .01], c, 5)
				eyes(m, .56, .262, Color("ffd24a"), .05, .04), leg(id, Color("6a1a10"), Color.TRANSPARENT, .5, .065), arm(id, Color("6a1a10"), Color("2c0b08"), Color.TRANSPARENT, .05, .46), 1.12, .19, .52, .36, .09, .46, .43)
		"larva":
			r = Node3D.new()
			part(r, keep(id, func(m: Mesher):
				for i in 6:
					var z := .42 - i * .2
					m.ball(V(.05 * sin(i * 1.4), .26 + .03 * cos(i), z), V(.32 - i * .035, .3 - i * .035, .17), Color("4a1c1a").lightened(.05 * (i % 2)), 9, 6)
					for s in [-1, 1]: m.tube([V(.24 * s, .22, z), V(.46 * s, .3, z), V(.52 * s, .0, z + .06)], [.035, .022, .006], Color("1d1010"), 4)
				m.glow = true
				for i in 7: m.ball(V(.17 * sin(i * 2.4), .5 - i * .02, .36 - i * .15), Vector3.ONE * (.085 - .006 * i), Color("ff7a1a"), 6, 4)
				m.glow = false
				for s in [-1, 1]: m.tube([V(.1 * s, .2, .56), V(.2 * s, .16, .76), V(.05 * s, .14, .88)], [.045, .03, .004], Color("1d1010"), 5)
				eyes(m, .34, .585, Color("ffd24a"), .08, .05)), Vector3.ZERO, "body")
			r.set_meta("hip", 0.0)
		"hellk":
			r = rig(id, func(m: Mesher):
				var c := Color("4a3a38")
				cuirass(m, Color("140d0d"), c, .25)
				rags(m, .02, -.6, .24, .36, Color("3a0f0c"), 9)
				m.metal = .85
				m.cone(V(0, .6, 0), V(0, .9, 0), .14, .13, c, 9)
				m.cone(V(0, .9, 0), V(0, 1.0, -.02), .13, .03, c.lightened(.1), 9)
				m.metal = 0.0
				for s in [-1, 1]:
					pauldron(m, s, c.lightened(.05), .33, .58, 1.4, 3)
					m.tag = 1
					m.tube([V(.1 * s, .88, 0), V(.28 * s, .96, .0), V(.36 * s, 1.12, .1), V(.3 * s, 1.26, .2)], [.05, .04, .026, .004], Color("8a7a60"), 6)
					m.tag = 0
				m.glow = true
				m.box(V(0, .77, .135), V(.16, .025, .02), Color("ff6a1a"))
				for q in [[0, .5, .2, .06], [.05, .42, .21, -.08], [-.02, .32, .19, .07]]: m.cone(V(q[0], q[1], q[2]), V(q[0] + q[3], q[1] - .1, q[2]), .014, .006, Color("ff5a12"), 4), leg(id, Color("140d0d"), Color("2f2628"), .9, .12), arm(id, Color("140d0d"), Color("2f2628"), Color("2f2628"), .1), 1.36, .34, .9, .56, .15)
			hold(r, weapon("great", Color("ff5a12")))
	return r

# ---------- 보스 ----------
static func boss(id: String) -> Doll:
	var r: Doll
	match id:
		"keeper": # 무덤지기: 큰 낫을 든 해골
			r = rig(id, func(m: Mesher):
				var c := Color("32352c")
				robe(m, c, 1.0)
				rags(m, .56, -.35, .2, .42, Color("41443a"), 10, 8)
				skull(m, V(0, .8, .06), 1.35, BONE, Color("9dff6a"))
				m.cone(V(0, .54, -.03), V(0, .84, -.06), .27, .2, c, 11)
				m.tube([V(0, .84, -.06), V(0, 1.0, -.06), V(0, 1.1, -.16), V(0, 1.12, -.34)], [.205, .15, .08, .01], c, 11)
				for s in [-1, 1]:
					skull(m, V(.31 * s, .62, .03), .95, BONE.darkened(.2), Color("4a7a30"))
					for i in 4: m.tube([V(.3 * s, .6, -.06), V((.42 + i * .04) * s, .74 + i * .05, -.12 - i * .05), V((.4 + i * .08) * s, 1.0 + i * .04, -.2 - i * .06)], [.03, .024, .004], BONE.darkened(.15), 4)
				for i in 13: # 허리 사슬
					var a := TAU * i / 13
					m.metal = .8
					m.ball(V(cos(a) * .24, .04 - .04 * sin(a), sin(a) * .2), V(.03, .03, .03), IRON, 5, 4)
				m.metal = 0.0
				m.cone(V(.24, -.02, .16), V(.24, -.14, .18), .01, .01, IRON, 4)
				m.box(V(.24, -.22, .19), V(.1, .15, .1), DARK, .8)
				m.glow = true
				m.ball(V(.24, -.22, .2), V(.065, .055, .065), Color("b8ff8a"), 7, 5), bone_leg("robe2", Color("171112"), 1.0), bone_arm(id, BONE), 2.3, .29, 1.0)
			hold(r, keep("scythe", func(m: Mesher):
				m.tube([V(0, 0, -.9), V(.02, 0, 0), V(-.02, 0, .8), V(0, 0, 1.4)], [.025, .03, .03, .035], Color("33241a"), 6)
				m.metal = .9
				m.ball(V(0, 0, 1.36), V(.07, .07, .09), BRASS, 7, 5)
				var n := 8
				for i in n:
					var f := func(k: int, o: float): 
						var t := float(k) / n
						return V(t * 1.15, 0, 1.36 + sin(t * 2.2) * .16 - t * t * .75 - o * (1 - t) * .24)
					for u in [-1, 1]: m.quad(f.call(i, 0) + V(0, u * .02, 0), f.call(i + 1, 0) + V(0, u * .02 * (1 - (i + 1.0) / n), 0), f.call(i + 1, 1), f.call(i, 1), Color("8f949a"), V(0, u, 0))
				m.metal = 0.0
				m.glow = true
				for i in 6: m.cone(V(.1 + i * .13, .024, 1.4 - i * i * .02), V(.2 + i * .13, .022, 1.385 - (i + 1) * (i + 1) * .02), .012, .008, Color("9dff6a"), 4)))
		"knight": # 서리 기사왕
			r = rig(id, func(m: Mesher):
				var c := Color("465466")
				var ice := Color("9cc8dc")
				cuirass(m, Color("161c24"), c, .28)
				rags(m, .02, -.72, .27, .42, Color("16243a"), 11)
				m.metal = .9
				for s in [-1, 1]: for i in 3: m.box(V(.2 * s, -.08 - i * .12, .06), V(.2 + i * .02, .13, .3), c.darkened(.1 * i), .85)
				m.cone(V(0, .58, 0), V(0, .9, .0), .15, .145, c, 10)
				m.box(V(0, .74, .13), V(.04, .3, .06), c.lightened(.2))
				m.metal = 0.0
				m.tag = 1
				for i in 7: # 얼음 왕관
					var a := lerpf(-1.9, 1.9, i / 6.0)
					m.cone(V(sin(a) * .13, .88, cos(a) * .13), V(sin(a) * .22, 1.2 + .16 * cos(a), cos(a) * .15 - .04), .042, 0, ice, 5)
				m.tag = 0
				for s in [-1, 1]:
					pauldron(m, s, c, .37, .58, 1.75, 0)
					for i in 5: m.cone(V((.32 + i * .05) * s, .66 - i * .03, .02 - i * .04), V((.42 + i * .13) * s, 1.12 - i * .13, -.1 - i * .06), .055, 0, ice.darkened(.07 * i), 5)
				m.glow = true
				m.box(V(0, .79, .162), V(.19, .03, .02), Color("9ae8ff"))
				m.box(V(0, .43, .235), V(.05, .1, .02), Color("9ae8ff")), leg(id, Color("161c24"), Color("465466"), .9, .14), arm(id, Color("161c24"), Color("3a4656"), Color("465466"), .11), 2.15, .38, .9, .57, .17, .62, -1.0, cloak("kcape", Color("14233c"), .38, 1.4))
			hold(r, weapon("great", Color("8fe4ff"))).scale = Vector3.ONE * 1.15
		"lord": # 잿불 군주
			r = rig(id, func(m: Mesher):
				var c := Color("3a1a16")
				m.tube([V(0, -.05, 0), V(0, .18, .02), V(0, .42, .05), V(0, .58, .02)], [.22, .23, .36, .2], c, 11, .72)
				for s in [-1, 1]:
					m.ball(V(.15 * s, .42, .2), V(.16, .11, .1), c.lightened(.07), 8, 5)
					for i in 3: m.ball(V(.07 * s, .26 - i * .1, .165), V(.065, .05, .04), c.lightened(.05), 6, 4)
					m.ball(V(.38 * s, .55, 0), V(.19, .17, .19), c.lightened(.05), 8, 6)
					for i in 3: m.cone(V((.36 + i * .05) * s, .66 - i * .03, -.04), V((.46 + i * .1) * s, .9 - i * .07, -.14), .045, 0, Color("1a0f0e"), 5)
					m.tag = 1
					m.tube([V(.1 * s, .84, .08), V(.3 * s, .96, .02), V(.44 * s, 1.14, .1), V(.38 * s, 1.36, .28), V(.26 * s, 1.44, .4)], [.075, .07, .05, .028, .004], Color("2a1c18"), 8)
					m.tag = 0
					var k := [V(.12 * s, .5, -.2), V(.75 * s, 1.35, -.55), V(1.65 * s, 1.1, -.75), V(1.35 * s, .55, -.75), V(1.0 * s, .1, -.7), V(.55 * s, -.25, -.55)]
					for q in [[1, 2, 3], [1, 3, 4], [1, 4, 5]]: # 날개막
						m.sheet(k[q[0]], k[q[1]], k[q[1]].lerp(k[q[2]], .5) + V(-.12 * s, .1, 0), k[q[2]], Color("4a1210").darkened(.1 * q[0]), .3)
					m.sheet(k[0], k[1], k[5], V(.1 * s, .1, -.2), Color("3a0f0d"), .3)
					for j in [2, 3, 4, 5]: m.tube([k[1], k[1].lerp(k[j], .5) + V(0, .05, 0), k[j]], [.035, .025, .006], Color("1a0b0a"), 5)
					m.tube([k[0], V(.4 * s, .8, -.35), k[1], k[1] + V(.03 * s, .2, .05)], [.07, .06, .05, .004], Color("1a0b0a"), 6)
				m.ball(V(0, .78, .12), V(.15, .16, .17), c.lightened(.05), 10, 7)
				m.box(V(0, .68, .25), V(.17, .07, .13), Color("120403"))
				for i in 6: m.cone(V((i - 2.5) * .03, .715, .315), V((i - 2.5) * .032, .65, .325), .014, 0, Color("d8c79a"), 4)
				m.box(V(0, .87, .22), V(.24, .05, .1), c.darkened(.3), .8)
				rags(m, .0, -.5, .24, .34, Color("1a0f0e"), 9)
				m.tube([V(0, -.05, -.15), V(.1, -.4, -.45), V(-.1, -.62, -.8), V(.15, -.5, -1.1)], [.1, .07, .045, .01], c, 7)
				m.glow = true
				for q in [[0, .52, .29, .0, -.16], [.0, .36, .25, .14, -.1], [0, .36, .25, -.14, -.1], [.02, .24, .21, .05, -.2], [.24, .5, .22, .1, .08], [-.24, .5, .22, -.1, .08]]: m.cone(V(q[0], q[1], q[2]), V(q[0] + q[3], q[1] + q[4], q[2] - .02), .018, .005, Color("ff5a12"), 5)
				m.glow = false
				eyes(m, .8, .285, Color("ffb52a"), .065, .05), leg(id, Color("2e1512"), Color.TRANSPARENT, .9, .15), arm(id, Color("3a1a16"), Color("1a0b0a"), Color.TRANSPARENT, .13, .7), 2.5, .42, .9, .54, .17, .7)
			hold(r, weapon("great", Color("ff5a1f"))).scale = Vector3.ONE * 1.2
	return r

# ---------- 소품 ----------
static func candles(m: Mesher, p: Vector3, n := 5, seed := 0) -> void:
	for i in n:
		var a := i * 2.4 + seed
		var q := p + V(cos(a), 0, sin(a)) * (.1 + .045 * i)
		var h := .16 + .2 * absf(sin(i * 1.9 + seed))
		m.cone(q, q + V(0, h, 0), .05, .04, Color("6a5c44"), 6)
		m.glow = true
		m.cone(q + V(0, h + .02, 0), q + V(0, h + .19, 0), .034, 0, Color("ffdf90"), 5)
		m.glow = false

static func pile(m: Mesher, p: Vector3, n: int, seed := 0) -> void: # 해골과 뼈 무더기
	for i in n:
		var a := i * 2.4 + seed
		var q := p + V(cos(a), 0, sin(a)) * (.12 * sqrt(i) + .04)
		if i % 3 == 0:
			m.at = Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, .3), q + V(0, .11, 0))
			skull(m, Vector3.ZERO, .95, BONE.darkened(.12 * (i % 2)), Color("0c0808"))
			m.at = Transform3D.IDENTITY
		else: m.cone(q + V(0, .04, 0), q + V(cos(a * 3) * .4, .07, sin(a * 3) * .4), .032, .026, BONE.darkened(.2), 5)

static func prop(act: int, i: int) -> ArrayMesh: # 0, 1은 길을 막는 것
	return keep("prop%d_%d" % [act, i], func(m: Mesher):
		var st := [Color("5a5750"), Color("56616c"), Color("3a3032")][act] as Color
		if act == 0:
			if i == 0: # 석관과 촛불
				m.box(V(0, .12, 0), V(1.3, .24, 2.1), st.darkened(.25))
				m.box(V(0, .5, 0), V(1.0, .56, 1.8), st)
				m.box(V(.06, .85, .03), V(1.16, .16, 1.96), st.lightened(.08), .9)
				m.ball(V(.06, .98, -.55), V(.16, .1, .19), st.lightened(.12), 8, 5) # 누운 기사
				m.ball(V(.06, .94, .1), V(.24, .1, .55), st.lightened(.1), 8, 5)
				m.box(V(.06, 1.03, .15), V(.05, .05, 1.0), st.lightened(.2))
				candles(m, V(.7, 0, .95), 5)
				pile(m, V(-.8, 0, .7), 5, 2)
			else: # 기운 십자가 묘비
				m.box(V(0, .1, 0), V(1.4, .2, 1.0), st.darkened(.3))
				m.at = Transform3D(Basis(Vector3.BACK, .08), Vector3.ZERO)
				m.box(V(0, 1.05, 0), V(.34, 1.9, .3), st, .85)
				m.box(V(0, 1.45, 0), V(1.1, .3, .26), st, .95)
				for k in 10: m.box(V(cos(k * .628) * .42, 1.45 + sin(k * .628) * .42, 0), V(.2, .2, .2), st.lightened(.06))
				m.at = Transform3D.IDENTITY
				candles(m, V(-.5, .2, .3), 4, 1)
				pile(m, V(.7, 0, .6), 7)
		elif act == 1:
			if i == 0: # 얼음에 갇힌 기사
				for k in 8: m.cone(V(.5 * cos(k * .8), 0, .5 * sin(k * .8)), V(.95 * cos(k * .8), .9 + (k * 5 % 4) * .4, .9 * sin(k * .8)), .27, 0, Color("6fa0b8").darkened(.1 * (k % 3)), 5)
				m.cone(V(0, 0, 0), V(.05, 2.5, 0), .5, .06, Color("8ab8cc"), 7)
			else: # 부러진 기둥
				m.box(V(0, .14, 0), V(1.5, .28, 1.5), st.darkened(.2))
				m.cone(V(0, .28, 0), V(0, .5, 0), .66, .5, st, 12)
				for k in 12: m.cone(V(cos(k * .5236) * .44, .5, sin(k * .5236) * .44), V(cos(k * .5236) * .4, 1.9 + .2 * sin(k * 1.7), sin(k * .5236) * .4), .13, .12, st.lightened(.05 * (k % 2)), 5)
				m.cone(V(0, .5, 0), V(.06, 2.05, 0), .42, .3, st.lightened(.3), 9)
				pile(m, V(.85, 0, .7), 5)
		else:
			if i == 0: # 흑요석
				for k in 7: m.cone(V(.4 * cos(k * .9), 0, .4 * sin(k * .9)), V(.75 * cos(k * .9), .9 + (k * 3 % 4) * .42, .75 * sin(k * .9)), .32, 0, Color("241c20").lightened(.03 * k), 5)
				m.glow = true
				for k in 6: m.cone(V(.62 * cos(k * 1.05), .03, .62 * sin(k * 1.05)), V(.95 * cos(k * 1.05 + .3), .03, .95 * sin(k * 1.05 + .3)), .035, .008, Color("ff5a12"), 4)
			else: # 창에 꿴 해골
				m.cone(V(0, 0, 0), V(0, .35, 0), .75, .5, st, 9)
				pile(m, V(0, .3, 0), 10)
				for k in 4:
					var q := V(.4 * cos(k * 1.6 + .4), .2, .4 * sin(k * 1.6 + .4))
					var t := q * V(1.4, 0, 1.4) + V(0, 1.7 + .35 * (k % 2), 0)
					m.cone(q, t + V(0, .25, 0), .035, .01, Color("2b2220"), 5)
					m.at = Transform3D(Basis(Vector3.UP, k * 1.6), t)
					skull(m, Vector3.ZERO, 1.25, BONE.darkened(.1 * k), Color("ff6a1a"))
					m.at = Transform3D.IDENTITY, "rock")

static func litter(act: int, i: int) -> ArrayMesh: # 벽 밑에 흩어진 것들. 길을 막지 않는다
	var make := func(m: Mesher):
		var st := [Color("5a5750"), Color("5d6a76"), Color("3a3032")][act] as Color
		match i:
			0: candles(m, Vector3.ZERO, 7, act)
			1: pile(m, Vector3.ZERO, 9, act)
			2: for k in 7: m.box(V(cos(k * 2.1) * .13 * k * .7, .08, sin(k * 2.1) * .13 * k * .7), V(.34 - k * .03, .22 - k * .02, .3 - k * .02), st.darkened(.06 * (k % 3)), .7)
			3: # 부서진 궤짝과 창
				m.box(V(0, .22, 0), V(.6, .44, .5), Color("33231a"))
				m.metal = .7
				for x in [-.2, .2]: m.box(V(x, .23, 0), V(.07, .47, .54), DARK)
				m.cone(V(.4, .05, .3), V(-.2, .1, 1.3), .022, .02, LEATHER, 5)
				m.cone(V(-.2, .1, 1.3), V(-.28, .1, 1.5), .05, 0, IRON, 4)
	return keep("lit%d_%d" % [act, i], make, "rock")

static func thing(id: String) -> ArrayMesh:
	var make := func(m: Mesher):
		var st := Color("57534d")
		match id:
			"coin":
				m.metal = .6
				for i in 4: m.cone(V(cos(i * 1.8) * .07 * i, .02 + i * .02, sin(i * 1.8) * .07 * i), V(cos(i * 1.8) * .07 * i, .045 + i * .02, sin(i * 1.8) * .07 * i), .09, .09, Color("e0ac3a"), 8)
			"shard":
				m.glow = true
				for i in 3: m.cone(V((i - 1) * .07, 0, 0), V((i - 1) * .14, .3 - absf(i - 1) * .1, 0), .05, 0, Color("6fd0c0"), 5)
			"urn":
				var c := Color("6e4c36")
				m.tube([V(0, 0, 0), V(0, .12, 0), V(0, .4, 0), V(0, .62, 0), V(0, .72, 0), V(0, .8, 0)], [.17, .25, .33, .2, .14, .2], c, 10)
				m.cone(V(0, .795, 0), V(0, .8, 0), .15, .15, Color("120c0a"), 10)
				m.cone(V(0, .42, 0), V(0, .47, 0), .335, .32, c.lightened(.25), 10)
				for s in [-1, 1]: m.tube([V(.17 * s, .7, 0), V(.33 * s, .68, 0), V(.32 * s, .5, 0)], [.03, .03, .02], c.darkened(.2), 5)
			"crate":
				var w := Color("4a3122")
				m.box(V(0, .36, 0), V(.68, .7, .68), w)
				for s in [-1, 1]:
					for y in [.07, .66]:
						m.box(V(0, y, .35 * s), V(.76, .1, .05), w.lightened(.18))
						m.box(V(.35 * s, y, 0), V(.05, .1, .76), w.lightened(.18))
					for u in [-1, 1]: m.box(V(.35 * s, .36, .35 * u), V(.09, .74, .09), w.lightened(.12))
			"arrow":
				m.cone(V(0, 0, -.55), V(0, 0, .35), .018, .018, Color("6b5238"), 4)
				m.glow = true
				m.cone(V(0, 0, .3), V(0, 0, .68), .06, 0, Color("ffe0a0"), 4)
				m.cone(V(0, 0, -.7), V(0, 0, .3), .008, .045, Color("ffb45a"), 4)
			"wave":
				m.glow = true
				var f := func(t: float, o: float): return V(sin(t) * 1.6, 0, cos(t) * 1.1 - .5 - o * cos(t * 1.25) * .42)
				for i in 16:
					var t := -1.2 + i * .15
					m.quad(f.call(t, 0), f.call(t + .15, 0), f.call(t + .15, 1), f.call(t, 1), Color("bfe4ff"), Vector3.UP)
			"soul":
				m.glow = true
				m.ball(Vector3.ZERO, V(.14, .14, .18), Color("d8ffc0"), 8, 6)
				m.tube([V(0, 0, -.08), V(.05, .03, -.4), V(-.03, .05, -.85)], [.13, .07, .004], Color("7fd060"), 6)
			"orb0", "orb1", "orb2":
				var c := [Color("8fe060"), Color("8fd8ff"), Color("ff7a22")][int(id[3])] as Color
				m.glow = true
				m.ball(Vector3.ZERO, Vector3.ONE * .19, c.lightened(.5), 8, 6)
				m.tube([V(0, 0, -.06), V(.03, .02, -.35), V(-.02, 0, -.75)], [.2, .11, .004], c, 7)
			"chest", "chestopen":
				var w := Color("402a1c")
				m.box(V(0, .1, 0), V(2.0, .2, 1.4), st.darkened(.2))
				m.box(V(0, .55, 0), V(1.5, .75, .95), w)
				m.metal = .8
				for x in [-.62, 0, .62]: m.box(V(x, .56, 0), V(.13, .8, 1.02), BRASS)
				m.box(V(0, .9, 0), V(1.56, .09, 1.02), DARK)
				m.metal = 0.0
				if id == "chest":
					m.cone(V(-.75, .93, 0), V(.75, .93, 0), .48, .48, w.lightened(.05), 14)
					m.metal = .8
					for x in [-.62, 0, .62]: m.cone(V(x - .07, .93, 0), V(x + .07, .93, 0), .52, .52, BRASS, 14)
					m.metal = 0.0
					skull(m, V(0, .85, .56), 1.0, BRASS, Color("ff5a2a"))
				else:
					m.box(V(0, 1.35, -.6), V(1.5, .85, .18), w.lightened(.05))
					m.metal = .6
					for i in 26: m.cone(V(sin(i * 2.4) * .06 * sqrt(i) * 2.2, .92 + .1 * cos(i), cos(i * 2.4) * .35), V(sin(i * 2.4) * .06 * sqrt(i) * 2.2, .96 + .1 * cos(i), cos(i * 2.4) * .35), .1, .1, Color("e0ac3a"), 7)
				m.metal = 0.0
				candles(m, V(-1.0, .0, .8), 5)
				candles(m, V(1.05, .0, .75), 4, 2)
			"spring", "springdry":
				m.cone(V(0, 0, 0), V(0, .18, 0), 1.75, 1.7, st.darkened(.25), 8)
				m.cone(V(0, .18, 0), V(0, .62, 0), 1.35, 1.5, st, 8)
				m.tube([V(0, .4, 0), V(0, .8, 0), V(0, 1.5, 0), V(0, 1.6, 0)], [.34, .2, .22, .55], st.lightened(.08), 10)
				for i in 4:
					m.at = Transform3D(Basis(Vector3.UP, i * PI / 2 + PI / 4), V(0, 1.2, 0))
					skull(m, V(0, 0, .22), 1.3, st.lightened(.15), Color("ff3a2a") if id == "spring" else Color("0c0808"))
				m.at = Transform3D.IDENTITY
				m.glow = id == "spring"
				var c := Color("b01418") if m.glow else Color("1c1a1a")
				m.cone(V(0, .56, 0), V(0, .58, 0), 1.36, 1.36, c, 16)
				m.cone(V(0, 1.6, 0), V(0, 1.63, 0), .47, .47, c.lightened(.1), 12)
				if m.glow: for i in 4: m.tube([V(cos(i * 1.57) * .5, 1.6, sin(i * 1.57) * .5), V(cos(i * 1.57) * .72, 1.3, sin(i * 1.57) * .72), V(cos(i * 1.57) * .78, .58, sin(i * 1.57) * .78)], [.05, .035, .03], c.lightened(.15), 5)
			"merchant":
				var w := Color("33231a")
				m.box(V(0, .5, .9), V(2.8, .95, .7), w)
				m.box(V(0, 1.0, .9), V(3.1, .09, .95), w.lightened(.1))
				m.sheet(V(-1.3, 1.055, 1.42), V(1.3, 1.055, 1.42), V(1.2, .35, 1.46), V(-1.2, .42, 1.46), Color("4a1512"))
				m.at = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.15), V(0, 1.0, -.2))
				robe(m, Color("2f2438"), .85)
				m.cone(V(0, .55, -.02), V(0, .8, -.05), .2, .17, Color("241b2c"), 10)
				m.tube([V(0, .8, -.05), V(0, .95, -.05), V(0, 1.04, -.2)], [.175, .12, .01], Color("241b2c"), 10)
				m.ball(V(0, .77, .03), V(.11, .13, .1), Color("0c0808"), 8, 5)
				eyes(m, .79, .13, Color("ffd24a"), .045, .034)
				for s in [-1, 1]: m.tube([V(.2 * s, .5, 0), V(.32 * s, .2, .22), V(.24 * s, .12, .55)], [.09, .08, .06], Color("2f2438"), 7)
				m.at = Transform3D.IDENTITY
				for x in [-1.45, 1.45]:
					m.cone(V(x, 0, .5), V(x, 3.0, .5), .06, .05, w, 6)
					m.cone(V(x, 2.7, .5), V(x, 2.7, 1.1), .03, .03, w, 5)
					m.metal = .7
					m.box(V(x, 2.3, 1.05), V(.24, .34, .24), DARK, .8)
					m.metal = 0.0
				m.sheet(V(-1.6, 3.1, .2), V(1.6, 3.1, .2), V(1.7, 2.75, 1.0), V(-1.7, 2.75, 1.0), Color("4a1512"), .4)
				m.glow = true
				for x in [-1.45, 1.45]: m.box(V(x, 2.3, 1.05), V(.27, .2, .27), Color("ffb14a"))
				m.ball(V(.95, 1.16, .95), V(.09, .11, .09), Color("ff3a30"), 6, 5)
				m.ball(V(.72, 1.14, 1.05), V(.07, .09, .07), Color("5f8dff"), 6, 5)
				m.glow = false
				m.metal = .8
				for i in 6: m.cone(V(-.2 + i * .1, 1.06, 1.05), V(-.2 + i * .1, 1.08 + .03 * (i % 3), 1.05), .06, .06, Color("d8a23a"), 7)
				m.metal = 0.0
				candles(m, V(-1.0, 1.04, .9), 5)
				skull(m, V(-.55, 1.18, 1.0), 1.0, BONE, Color("0c0808"))
			"altar":
				m.cone(V(0, 0, 0), V(0, .2, 0), 2.0, 1.9, st.darkened(.35), 8)
				m.cone(V(0, .2, 0), V(0, .4, 0), 1.6, 1.5, st.darkened(.25), 8)
				m.box(V(0, .8, 0), V(1.5, .85, .85), st.darkened(.1), .85)
				m.box(V(0, 1.27, 0), V(2.0, .16, 1.15), st, .96)
				skull(m, V(0, .85, .44), 1.7, st.lightened(.2), Color("ff2a1a"))
				for s in [-1, 1]:
					m.tube([V(1.35 * s, .2, -.4), V(1.65 * s, 1.3, -.55), V(1.3 * s, 2.4, -.5), V(.65 * s, 2.95, -.3)], [.2, .17, .11, .01], BONE.darkened(.25), 8)
					candles(m, V(1.0 * s, .4, .85), 6, s)
				m.glow = true
				m.cone(V(0, 1.35, 0), V(0, 1.37, 0), .42, .42, Color("b00c10"), 14)
				for x in [-.5, .15, .62]: m.box(V(x, 1.12 - absf(x) * .1, .585), V(.05, .42 - absf(x) * .2, .02), Color("9a0a0c"))
				m.cone(V(0, 1.75, 0), V(0, 2.15, 0), .12, 0, Color("ff3a3a"), 6)
				m.cone(V(0, 1.75, 0), V(0, 1.55, 0), .12, 0, Color("ff3a3a"), 6)
			"gate": # 뾰족한 아치문
				for s in [-1, 1]:
					m.box(V(1.55 * s, .18, 0), V(.95, .36, .95), st.darkened(.2))
					m.box(V(1.55 * s, 1.4, 0), V(.6, 2.2, .6), st)
					m.cone(V(1.28 * s, .3, .26), V(1.28 * s, 2.5, .26), .09, .09, st.lightened(.1), 7)
					m.box(V(1.5 * s, 2.55, 0), V(.8, .2, .8), st.lightened(.08))
					var n := 6
					for i in n:
						var f := func(k: float): return V((1.55 - 1.55 * pow(k, 1.6)) * s, 2.6 + 1.5 * sin(k * PI / 2), 0)
						var a: Vector3 = f.call(float(i) / n)
						var b: Vector3 = f.call(float(i + 1) / n)
						m.cone(a, b, .34, .34, st.darkened(.06 * (i % 2)), 5, 1.0)
					m.cone(V(1.55 * s, 2.7, 0), V(1.55 * s, 3.9, 0), .22, 0, st.lightened(.05), 6)
				m.cone(V(0, 4.2, 0), V(0, 5.0, 0), .24, 0, st.lightened(.05), 6)
				skull(m, V(0, 4.05, .34), 2.0, BONE, Color("ff5a2a"))
	return keep(id, make, "rock" if id in ["spring", "springdry", "altar", "gate"] else "body")

static func gear(it: Dictionary) -> ArrayMesh: # 바닥에 떨어진 장비
	var c: Color = D.tint(it)
	if it.slot == "weapon": return weapon(it.kind, shine(it))
	return keep("g%s%d%s" % [it.slot, it.r, it.u], func(m: Mesher):
		var s: Color = Color(SKIN[it.u][0]) if it.u else [Color("5a5048"), Color("6c7078"), Color("8a8f98")][mini(it.r, 2)]
		m.metal = .85
		match it.slot:
			"helm":
				m.cone(V(0, .08, 0), V(0, .34, 0), .22, .21, s, 10)
				m.ball(V(0, .34, 0), V(.21, .2, .22), s, 10, 6)
				m.box(V(0, .3, .2), V(.04, .3, .06), s.lightened(.2))
				for k in [-1, 1]: m.tube([V(.18 * k, .42, 0), V(.34 * k, .5, 0), V(.38 * k, .7, .06)], [.05, .035, .005], BONE, 6)
				m.glow = true
				m.box(V(0, .27, .215), V(.28, .035, .03), c)
			"armor":
				m.cone(V(0, 0, 0), V(0, .3, 0), .2, .27, s, 10, .75)
				m.cone(V(0, .3, 0), V(0, .5, 0), .27, .14, s, 10, .75)
				for k in [-1, 1]: m.ball(V(.28 * k, .42, 0), V(.13, .1, .14), s.darkened(.1), 8, 5)
				m.glow = true
				m.box(V(0, .3, .205), V(.09, .16, .03), c)
			"glove":
				for x in [-.16, .16]:
					m.cone(V(x, .4, 0), V(x, .16, 0), .13, .075, s, 8)
					m.ball(V(x, .1, .02), V(.09, .1, .08), LEATHER, 7, 5)
				m.glow = true
				for x in [-.16, .16]: m.box(V(x, .3, .11), V(.1, .06, .02), c)
			"boot":
				for x in [-.14, .14]:
					m.cone(V(x, .5, -.05), V(x, .1, -.05), .12, .075, s, 8)
					m.box(V(x, .06, .05), V(.15, .12, .36), s.darkened(.2), .8)
				m.glow = true
				for x in [-.14, .14]: m.box(V(x, .38, .06), V(.1, .06, .03), c)
			_:
				var n: bool = it.slot == "neck"
				for i in 14:
					var a := TAU * i / 14
					var b := TAU * (i + 1) / 14
					m.cone(V(cos(a) * .22, .32 + sin(a) * .22, 0), V(cos(b) * .22, .32 + sin(b) * .22, 0), .018 if n else .04, .018 if n else .04, Color("d09a3a"), 5)
				m.glow = true
				m.ball(V(0, .04 if n else .56, 0), V(.09, .11, .07), c, 7, 5)
	)
