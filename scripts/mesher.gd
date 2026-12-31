class_name Mesher
extends RefCounted
# 꼭짓점 색을 쓰는 로우폴리 도형을 하나의 메시로 모은다.
var v := PackedVector3Array()
var nr := PackedVector3Array()
var c := PackedColorArray()
var uv := PackedVector2Array()
var fin := Vector2.ZERO # 지금 그리는 면의 재질감: x 광택(2는 금속), y 빛
var map := []            # 길처럼 무늬 좌표가 필요한 면: 네 꼭짓점의 UV
static var mats := {}

func tri(a: Vector3, b: Vector3, d: Vector3, col: Color, na: Vector3, nb := Vector3.ZERO, nd := Vector3.ZERO, us := []) -> void:
	if nb == Vector3.ZERO:
		nb = na
		nd = na
	if (b - a).cross(d - a).dot(na + nb + nd) > 0: # Godot은 시계 방향이 앞면
		var t := b
		b = d
		d = t
		t = nb
		nb = nd
		nd = t
		if us: us = [us[0], us[2], us[1]]
	v.append_array([a, b, d])
	nr.append_array([na, nb, nd])
	c.append_array([col, col, col])
	uv.append_array(PackedVector2Array(us) if us else PackedVector2Array([fin, fin, fin]))

func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col: Color, n: Vector3) -> void:
	if map:
		tri(a, b, d, col, n, Vector3.ZERO, Vector3.ZERO, [map[0], map[1], map[2]])
		tri(a, d, e, col, n, Vector3.ZERO, Vector3.ZERO, [map[0], map[2], map[3]])
		return
	tri(a, b, d, col, n)
	tri(a, d, e, col, n)

func box(p: Vector3, s: Vector3, col: Color, taper := 1.0, rot := 0.0) -> void: # taper: 윗면 비율
	var h := s / 2
	var q := []
	for y in [-1, 1]:
		var k := taper if y > 0 else 1.0
		for e in [[-1, -1], [1, -1], [1, 1], [-1, 1]]: q.append(p + Vector3(e[0] * h.x * k, y * h.y, e[1] * h.z * k).rotated(Vector3.UP, rot))
	quad(q[4], q[5], q[6], q[7], col.lightened(.08), Vector3.UP)
	quad(q[0], q[1], q[2], q[3], col.darkened(.3), Vector3.DOWN)
	for i in 4:
		var a: Vector3 = q[i]
		var b: Vector3 = q[(i + 1) % 4]
		quad(a, b, q[(i + 1) % 4 + 4], q[i + 4], col, ((a + b) / 2 - (p - Vector3(0, h.y, 0))).normalized())

func ball(p: Vector3, s: Vector3, col: Color, seg := 10) -> void:
	var rings := maxi(4, seg / 2)
	var f := func(i: int, j: int) -> Vector3:
		var a := PI * i / rings
		var b := TAU * j / seg
		return Vector3(sin(a) * cos(b), cos(a), sin(a) * sin(b))
	for i in rings:
		for j in seg:
			var q := [f.call(i, j), f.call(i, j + 1), f.call(i + 1, j + 1), f.call(i + 1, j)]
			if i > 0: tri(p + q[0] * s, p + q[1] * s, p + q[2] * s, col, q[0], q[1], q[2])
			if i < rings - 1: tri(p + q[0] * s, p + q[2] * s, p + q[3] * s, col, q[0], q[2], q[3])

func tube(a: Vector3, b: Vector3, r0: float, r1: float, col: Color, seg := 10, cap := Color.TRANSPARENT) -> void:
	var ax := (b - a).normalized()
	var x := ax.cross(Vector3.UP if absf(ax.y) < .9 else Vector3.RIGHT).normalized()
	var y := ax.cross(x)
	if cap.a == 0: cap = col
	for i in seg:
		var d0 := x * cos(TAU * i / seg) + y * sin(TAU * i / seg)
		var d1 := x * cos(TAU * (i + 1) / seg) + y * sin(TAU * (i + 1) / seg)
		tri(a + d0 * r0, a + d1 * r0, b + d1 * r1, col, d0, d1, d1)
		tri(a + d0 * r0, b + d1 * r1, b + d0 * r1, col, d0, d1, d0)
		tri(a, a + d0 * r0, a + d1 * r0, cap, -ax)
		tri(b, b + d0 * r1, b + d1 * r1, cap, ax)

func done(unshaded := false, look := "lit") -> ArrayMesh:
	var m := ArrayMesh.new()
	if v.is_empty(): return m
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = nr
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_TEX_UV] = uv
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.surface_set_material(0, mat(true) if unshaded else Looks.mat(look))
	return m

static func mat(unshaded := false, alpha := false) -> StandardMaterial3D:
	var k := [unshaded, alpha]
	if not mats.has(k):
		var q := StandardMaterial3D.new()
		q.vertex_color_use_as_albedo = true
		q.vertex_color_is_srgb = true
		if unshaded: q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if alpha:
			q.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			q.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mats[k] = q
	return mats[k]
