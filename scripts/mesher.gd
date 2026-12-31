class_name Mesher
extends RefCounted
# 도형을 모아 메시 하나로 만든다. glow를 켜면 스스로 빛나는 면이 된다.
var lit := [PackedVector3Array(), PackedVector3Array(), PackedColorArray()]
var bright := [PackedVector3Array(), PackedVector3Array(), PackedColorArray()]
var glow := false
var tag := 0 # 1이면 머리에 붙는다 (뼈대 모형)
var tags := [PackedByteArray(), PackedByteArray()]
var metal := 0.0 # 0 천·돌·뼈, 1 쇠
var at := Transform3D.IDENTITY # 앞으로 그릴 도형의 자리
static var mats := {}

func tri(a: Vector3, b: Vector3, c: Vector3, col: Color, out: Vector3, ns := []) -> void:
	var n := (b - a).cross(c - a)
	var swap := n.dot(out) > 0 # Godot은 시계 방향이 앞면
	if swap: n = -n
	n = (at.basis * -n).normalized()
	var s := bright if glow else lit
	s[0].append_array([at * a, at * c, at * b] if swap else [at * a, at * b, at * c])
	if ns: s[1].append_array([(at.basis * ns[0]).normalized(), (at.basis * ns[2 if swap else 1]).normalized(), (at.basis * ns[1 if swap else 2]).normalized()])
	else: s[1].append_array([n, n, n])
	var k := col if glow else Color(col, 1.0 - metal)
	s[2].append_array([k, k, k])
	if tag: # 앞쪽의 빈칸은 0으로 둔다
		var g: PackedByteArray = tags[int(glow)]
		g.resize(s[0].size())
		for i in 3: g[-1 - i] = tag
		tags[int(glow)] = g

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, out: Vector3, ns := []) -> void:
	tri(a, b, c, col, out, [ns[0], ns[1], ns[2]] if ns else [])
	tri(a, c, d, col, out, [ns[0], ns[2], ns[3]] if ns else [])

func sheet(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, back := .5) -> void: # 앞뒤가 보이는 천
	var n := (b - a).cross(c - a)
	quad(a, b, c, d, col, n)
	quad(a, b, c, d, col.darkened(back), -n)

func box(p: Vector3, s: Vector3, col: Color, taper := 1.0) -> void: # p 가운데, taper 윗면 비율
	var h := s / 2
	var q := []
	for y in [-1, 1]:
		var k := taper if y > 0 else 1.0
		for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: q.append(p + Vector3(e[0] * h.x * k, y * h.y, e[1] * h.z * k))
	quad(q[4], q[5], q[6], q[7], col, Vector3.UP)
	quad(q[0], q[1], q[2], q[3], col, Vector3.DOWN)
	for i in 4:
		var j := (i + 1) % 4
		quad(q[i], q[j], q[j + 4], q[i + 4], col, (q[i] + q[j]) / 2 - p + Vector3(0, h.y, 0))

# 둥근 통·뿔. deep은 납작한 정도 (몸통처럼 앞뒤가 얇을 때)
func cone(a: Vector3, b: Vector3, r0: float, r1: float, col: Color, seg := 8, deep := 1.0, caps := true) -> void:
	var ax := (b - a).normalized()
	var x := ax.cross(Vector3.FORWARD if absf(ax.y) > .7 else Vector3.UP).normalized()
	var y := ax.cross(x)
	var slope := (r0 - r1) / maxf(.01, a.distance_to(b))
	for i in seg:
		var u := TAU * i / seg
		var w := TAU * (i + 1) / seg
		var d0 := x * cos(u) + y * sin(u) * deep
		var d1 := x * cos(w) + y * sin(w) * deep
		var n0 := (x * cos(u) * deep + y * sin(u)).normalized() + ax * slope
		var n1 := (x * cos(w) * deep + y * sin(w)).normalized() + ax * slope
		if r1 > 0: quad(a + d0 * r0, a + d1 * r0, b + d1 * r1, b + d0 * r1, col, d0 + d1, [n0, n1, n1, n0])
		else: tri(a + d0 * r0, a + d1 * r0, b, col, d0 + d1, [n0, n1, n0 + n1])
		if caps and r0 > .03: tri(a, a + d0 * r0, a + d1 * r0, col, -ax)
		if caps and r1 > .03: tri(b, b + d0 * r1, b + d1 * r1, col, ax)

func tube(ps: Array, rs: Array, col: Color, seg := 6, deep := 1.0) -> void: # 이어진 통: 뿔, 꼬리, 사슬
	for i in ps.size() - 1: cone(ps[i], ps[i + 1], rs[i], rs[i + 1], col, seg, deep, i == 0 or i == ps.size() - 2)

func ball(p: Vector3, s: Vector3, col: Color, seg := 9, rows := 6) -> void:
	var f := func(i: int, j: int) -> Vector3:
		var a := PI * i / rows
		var b := TAU * j / seg
		return Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
	for i in rows:
		for j in seg:
			var q := [f.call(i, j), f.call(i, j + 1), f.call(i + 1, j + 1), f.call(i + 1, j)]
			var n := q.map(func(v): return v / s)
			var o: Vector3 = q[0] + q[2]
			if i > 0: tri(p + q[0] * s, p + q[1] * s, p + q[3] * s, col, o, [n[0], n[1], n[3]])
			if i < rows - 1: tri(p + q[1] * s, p + q[2] * s, p + q[3] * s, col, o, [n[1], n[2], n[3]])

func done(kind := "body") -> ArrayMesh:
	var m := ArrayMesh.new()
	for g in [false, true]:
		var s := bright if g else lit
		if s[0].is_empty(): continue
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = s[0]
		a[Mesh.ARRAY_NORMAL] = s[1]
		a[Mesh.ARRAY_COLOR] = s[2]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		m.surface_set_material(m.get_surface_count() - 1, mat(true) if g else solid(kind))
		tags[int(g)].resize(s[0].size())
		m.set_meta("tag%d" % (m.get_surface_count() - 1), tags[int(g)])
	return m

static func mat(_g := true) -> StandardMaterial3D: # 스스로 빛나는 면
	if not mats.has("glow"):
		var q := StandardMaterial3D.new()
		q.vertex_color_use_as_albedo = true
		q.vertex_color_is_srgb = true
		q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mats.glow = q
	return mats.glow

static func shade(file: String, o := {}) -> ShaderMaterial:
	var q := ShaderMaterial.new()
	q.shader = load("res://shaders/%s.gdshader" % file)
	for k in o: q.set_shader_parameter(k, load("res://art/%s.png" % o[k]) if o[k] is String else o[k])
	return q
static func solid(kind: String) -> ShaderMaterial:
	if not mats.has(kind):
		mats[kind] = shade("solid", {
			"body": {"tex": "detail", "size": 1.5, "bump": .9, "rim": .75, "gain": 2.5},
			"skin": {"tex": "detail", "size": 1.5, "bump": .9, "rim": 1.9, "gain": 3.1, "skin": 1.0},
			"wall": {"tex": "wall", "size": .3, "bump": 1.5, "top": 6.4},
			"rock": {"tex": "detail", "size": .5, "bump": 1.6, "rim": .3, "gain": 2.6}}[kind])
	return mats[kind]

# 바닥 표시와 번쩍임에 쓰는 납작한 도형 (반지름 1, 앞쪽은 +Z)
static func flat(id: String, arc := TAU, inner := 0.0) -> ArrayMesh:
	var k := "%s%.2f%.2f" % [id, arc, inner]
	if mats.has(k): return mats[k]
	var vs := PackedVector3Array()
	var cs := PackedColorArray()
	var uv := PackedVector2Array() # x 호를 따라, y 안쪽 0 → 바깥 1
	if id == "line": # 폭 1, 길이 1
		for p in [[-.5, 0], [.5, 0], [.5, 1], [-.5, 0], [.5, 1], [-.5, 1]]:
			vs.append(Vector3(p[0], 0, p[1]))
			cs.append(Color.WHITE)
			uv.append(Vector2(p[1], p[0] + .5))
	elif id == "star": # 가운데가 하얀 네 갈래 빛살
		for i in 16:
			var a := TAU * i / 16
			var b := TAU * (i + 1) / 16
			var f := func(j: int) -> float: return [1.0, .16, .42, .16][j % 4]
			vs.append_array([Vector3.ZERO, Vector3(sin(a), 0, cos(a)) * f.call(i), Vector3(sin(b), 0, cos(b)) * f.call(i + 1)])
			cs.append_array([Color.WHITE, Color(1, 1, 1, .0 if i % 2 == 0 else .5), Color(1, 1, 1, .0 if i % 2 else .5)])
			for k2 in 3: uv.append(Vector2.ZERO)
	else:
		var n := maxi(6, int(arc / TAU * 40))
		for i in n:
			var a := -arc / 2 + arc * i / n
			var b := a + arc / n
			var p := Vector3(sin(a), 0, cos(a))
			var q := Vector3(sin(b), 0, cos(b))
			vs.append_array([p * inner, p, q, p * inner, q, q * inner])
			for k2 in 6: cs.append(Color.WHITE)
			var e := 1.0 if id == "slash" else arc / TAU * 3.0
			var u0 := e * i / n
			var u1 := e * (i + 1) / n
			var v0 := inner if id == "disc" else 0.0
			uv.append_array([Vector2(u0, v0), Vector2(u0, 1), Vector2(u1, 1), Vector2(u0, v0), Vector2(u1, 1), Vector2(u1, v0)])
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = vs
	ar[Mesh.ARRAY_COLOR] = cs
	ar[Mesh.ARRAY_TEX_UV] = uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	if id not in ["line", "star"]: m.set_meta("tex", "slash" if id == "slash" else "zone")
	mats[k] = m
	return m

static func veil(c: Color, add := false, over := false, tex := "") -> StandardMaterial3D: # 투명한 색판
	var q := StandardMaterial3D.new()
	q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.vertex_color_use_as_albedo = true
	q.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.albedo_color = c
	q.disable_fog = true
	if tex: q.albedo_texture = load("res://art/%s.png" % tex)
	if add: q.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if over: q.no_depth_test = true
	return q
