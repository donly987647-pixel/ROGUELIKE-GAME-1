class_name Mesher
extends RefCounted
# 각진 로우폴리 도형을 모아 메시 하나로 만든다. glow를 켜면 스스로 빛나는 면이 된다.
var lit := [PackedVector3Array(), PackedVector3Array(), PackedColorArray()]
var bright := [PackedVector3Array(), PackedVector3Array(), PackedColorArray()]
var glow := false
var at := Transform3D.IDENTITY # 앞으로 그릴 도형의 자리
static var mats := {}

func tri(a: Vector3, b: Vector3, c: Vector3, col: Color, out: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.dot(out) > 0: # Godot은 시계 방향이 앞면
		var t := b
		b = c
		c = t
		n = -n
	n = (at.basis * -n).normalized()
	var s := bright if glow else lit
	s[0].append_array([at * a, at * b, at * c])
	s[1].append_array([n, n, n])
	s[2].append_array([col, col, col])

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, out: Vector3) -> void:
	tri(a, b, c, col, out)
	tri(a, c, d, col, out)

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

func cone(a: Vector3, b: Vector3, r0: float, r1: float, col: Color, seg := 6) -> void: # 통·뿔
	var ax := (b - a).normalized()
	var x := ax.cross(Vector3.UP if absf(ax.y) < .9 else Vector3.RIGHT).normalized()
	var y := ax.cross(x)
	for i in seg:
		var d0 := x * cos(TAU * i / seg) + y * sin(TAU * i / seg)
		var d1 := x * cos(TAU * (i + 1) / seg) + y * sin(TAU * (i + 1) / seg)
		if r1 > 0: quad(a + d0 * r0, a + d1 * r0, b + d1 * r1, b + d0 * r1, col, d0 + d1)
		else: tri(a + d0 * r0, a + d1 * r0, b, col, d0 + d1)
		if r0 > 0: tri(a, a + d0 * r0, a + d1 * r0, col, -ax)
		if r1 > 0: tri(b, b + d0 * r1, b + d1 * r1, col, ax)

func ball(p: Vector3, s: Vector3, col: Color, seg := 7) -> void:
	var f := func(i: int, j: int) -> Vector3:
		var a := PI * i / 5
		var b := TAU * j / seg + i * .4
		return Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b)) * s
	for i in 5:
		for j in seg:
			var o: Vector3 = f.call(i, j) + f.call(i + 1, j + 1)
			if i > 0: tri(p + f.call(i, j), p + f.call(i, j + 1), p + f.call(i + 1, j), col, o)
			if i < 4: tri(p + f.call(i, j + 1), p + f.call(i + 1, j + 1), p + f.call(i + 1, j), col, o)

func done() -> ArrayMesh:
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
		m.surface_set_material(m.get_surface_count() - 1, mat(g))
	return m

static func mat(g: bool) -> StandardMaterial3D:
	if not mats.has(g):
		var q := StandardMaterial3D.new()
		q.vertex_color_use_as_albedo = true
		q.vertex_color_is_srgb = true
		q.roughness = .75
		if g: q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		else:
			q.rim_enabled = true
			q.rim = .5
			q.rim_tint = .4
		mats[g] = q
	return mats[g]

# 바닥 표시와 번쩍임에 쓰는 납작한 도형 (반지름 1, 앞쪽은 +Z)
static func flat(id: String, arc := TAU, inner := 0.0) -> ArrayMesh:
	var k := "%s%.2f%.2f" % [id, arc, inner]
	if mats.has(k): return mats[k]
	var vs := PackedVector3Array()
	var cs := PackedColorArray()
	if id == "line": # 폭 1, 길이 1
		for p in [[-.5, 0], [.5, 0], [.5, 1], [-.5, 0], [.5, 1], [-.5, 1]]:
			vs.append(Vector3(p[0], 0, p[1]))
			cs.append(Color.WHITE)
	else:
		var n := maxi(6, int(arc / TAU * 40))
		for i in n:
			var a := -arc / 2 + arc * i / n
			var b := a + arc / n
			var p := Vector3(sin(a), 0, cos(a))
			var q := Vector3(sin(b), 0, cos(b))
			vs.append_array([p * inner, p, q, p * inner, q, q * inner])
			var lo := Color(1, 1, 1, 0 if id == "slash" else 1) # 칼자국은 안쪽이 옅다
			var u := sin(PI * float(i) / n) if id == "slash" else 1.0
			var w := sin(PI * float(i + 1) / n) if id == "slash" else 1.0
			cs.append_array([lo, Color(1, 1, 1, u), Color(1, 1, 1, w), lo, Color(1, 1, 1, w), lo])
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = vs
	ar[Mesh.ARRAY_COLOR] = cs
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	mats[k] = m
	return m

static func veil(c: Color, add := false, over := false) -> StandardMaterial3D: # 투명한 색판
	var q := StandardMaterial3D.new()
	q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	q.vertex_color_use_as_albedo = true
	q.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.albedo_color = c
	q.disable_fog = true
	if add: q.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if over: q.no_depth_test = true
	return q
