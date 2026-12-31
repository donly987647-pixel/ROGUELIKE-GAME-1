class_name Trail
extends MeshInstance3D
# 칼날이 지나간 자리에 남는 빛의 띠
const LIFE := .15
var ps := [] # [안쪽, 바깥쪽, 나이]
var im := ImmediateMesh.new()
var hue := Color(1, .78, .5)

func _init() -> void:
	mesh = im
	material_override = Mesher.veil(Color.WHITE, true)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 20, 80))

func tone(c: Color) -> void: hue = Color(1, .78, .5) if c.a <= 0 else c.lerp(Color.WHITE, .25)
func add(a: Vector3, b: Vector3) -> void:
	if ps and ps[-1][1].distance_to(b) > 5: ps.clear()
	ps.append([a, b, 0.0])

func tick(dt: float) -> void:
	for q in ps: q[2] += dt
	while ps and ps[0][2] > LIFE: ps.pop_front()
	im.clear_surfaces()
	if ps.size() < 2: return
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in ps.size() - 1:
		var k0: float = pow(1.0 - ps[i][2] / LIFE, 1.5)
		var k1: float = pow(1.0 - ps[i + 1][2] / LIFE, 1.5)
		for band in [[0.0, .62, 0.0, .35], [.62, .93, .35, 1.0], [.93, 1.0, 1.0, .0]]: # 끝으로 갈수록 밝다
			var a0: Vector3 = ps[i][0].lerp(ps[i][1], band[0])
			var a1: Vector3 = ps[i][0].lerp(ps[i][1], band[1])
			var b0: Vector3 = ps[i + 1][0].lerp(ps[i + 1][1], band[0])
			var b1: Vector3 = ps[i + 1][0].lerp(ps[i + 1][1], band[1])
			var hot := hue.lerp(Color.WHITE, .6 if band[0] > .5 else .0)
			for q in [[a0, band[2] * k0], [a1, band[3] * k0], [b1, band[3] * k1], [a0, band[2] * k0], [b1, band[3] * k1], [b0, band[2] * k1]]:
				im.surface_set_color(Color(hot, q[1]))
				im.surface_add_vertex(q[0])
	im.surface_end()
