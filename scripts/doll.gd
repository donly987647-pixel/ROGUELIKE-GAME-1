class_name Doll
extends Node3D
# 뼈대가 있는 사람 모형. 부위 메시들을 한 덩어리로 합쳐 관절에서 부드럽게 휘게 하고, art/moves.res의 동작을 튼다.
static var made := {}
static var idx := {}
static var lib: AnimationLibrary
const ORDER := ["hips", "spine", "chest", "head", "uaL", "laL", "haL", "uaR", "laR", "haR", "ulL", "llL", "ftL", "ulR", "llR", "ftR", "wpL", "wpR", "c1", "c2", "c3"]
const UP := {"spine": "hips", "chest": "spine", "head": "chest", "uaL": "chest", "laL": "uaL", "haL": "laL", "uaR": "chest", "laR": "uaR", "haR": "laR", "ulL": "hips", "llL": "ulL", "ftL": "llL", "ulR": "hips", "llR": "ulR", "ftR": "llR", "wpL": "haL", "wpR": "haR", "c1": "chest", "c2": "c1", "c3": "c2"}
var sk: Skeleton3D
var ap: AnimationPlayer
var skin: MeshInstance3D
var now := ""
var acting := false
var hit := 0.0      # 이 동작에서 때리는 순간
var pre := 1.0      # 그 전과 후의 빠르기
var post := 1.0
var stop := 0.0     # 여기까지 틀면 동작이 끝난다
var wind := 0.0     # 망토가 들리는 정도
var sway := 0.0
var clock := randf() * 9.0
var lean := Vector2.ZERO # 맞은 쪽으로 휘청임 (x 앞뒤, y 좌우)

# q: hip 허리 높이, wide·sh 어깨 자리, gap 다리 간격, al 팔 길이, neck 이 위는 머리
static func build(id: String, parts: Dictionary, q: Dictionary) -> Doll:
	if not lib: lib = load("res://art/moves.res")
	var d := Doll.new()
	d.sk = Skeleton3D.new()
	d.sk.name = "sk"
	d.add_child(d.sk)
	var at := seat(q)
	for b in ORDER:
		var i := d.sk.add_bone(b)
		idx[b] = i
		if UP.has(b): d.sk.set_bone_parent(i, idx[UP[b]])
		d.sk.set_bone_rest(i, Transform3D(Basis.IDENTITY, at[b] - (at[UP[b]] if UP.has(b) else Vector3.ZERO)))
	d.sk.reset_bone_poses()
	d.sk.motion_scale = q.hip
	if not made.has(id): made[id] = fuse(parts, q, at)
	d.skin = MeshInstance3D.new()
	d.skin.mesh = made[id][0]
	d.skin.skin = made[id][1]
	d.sk.add_child(d.skin)
	d.skin.skeleton = NodePath("..")
	d.skin.custom_aabb = AABB(Vector3(-1.6, -.3, -1.6), Vector3(3.2, 3.2, 3.2))
	d.ap = AnimationPlayer.new()
	d.add_child(d.ap)
	d.ap.root_node = NodePath("..")
	d.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	d.ap.add_animation_library("", lib)
	d.loop("idle")
	d.ap.advance(randf())
	return d

static func seat(q: Dictionary) -> Dictionary: # 기본 자세에서 관절의 자리
	var h: float = q.hip
	var a := {"hips": Vector3(0, h, 0), "spine": Vector3(0, h + q.sh * .22, 0), "chest": Vector3(0, h + q.sh * .55, 0), "head": Vector3(0, h + q.sh + .08, 0)}
	for s in ["L", "R"]:
		var k := 1.0 if s == "L" else -1.0
		var sh := Vector3(q.wide * k, h + q.sh, 0)
		a["ua" + s] = sh
		a["la" + s] = sh + Vector3(0, -q.al * .48, 0)
		a["ha" + s] = sh + Vector3(0, -q.al * .86, .05)
		a["wp" + s] = sh + Vector3(0, -q.al * .95, .1)
		a["ul" + s] = Vector3(q.gap * k, h, 0)
		a["ll" + s] = Vector3(q.gap * k, h * .54, .02)
		a["ft" + s] = Vector3(q.gap * k, h * .1, -.02)
	for i in 3: a["c%d" % (i + 1)] = Vector3(0, h + q.sh + .06 - .42 * i, -.08 - .1 * i)
	return a

static func fuse(parts: Dictionary, q: Dictionary, at: Dictionary) -> Array:
	var sets := {} # 재질 → 정점 묶음
	for role in parts:
		var mesh: ArrayMesh = parts[role]
		if not mesh: continue
		var o := Vector3.ZERO
		match role:
			"body": o = at.hips
			"armL": o = at.uaL
			"armR": o = at.uaR
			"legL": o = at.ulL
			"legR": o = at.ulR
			"cape": o = at.c1
		for i in mesh.get_surface_count():
			var mt := mesh.surface_get_material(i)
			var glow := mt == Mesher.mat()
			if not sets.has(glow): sets[glow] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), PackedVector2Array(), PackedVector2Array(), PackedInt32Array(), PackedFloat32Array()]
			var s: Array = sets[glow]
			var a := mesh.surface_get_arrays(i)
			var tags: PackedByteArray = mesh.get_meta("tag%d" % i, PackedByteArray())
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			s[2].append_array(a[Mesh.ARRAY_COLOR])
			s[1].append_array(n)
			for j in v.size():
				var p := v[j]
				var e := n[j].abs()
				s[0].append(p + o)
				s[3].append(Vector2(p.x, p.y))
				s[4].append(Vector2(p.z, 0 if e.x > e.y and e.x > e.z else 1 if e.y > e.z else 2))
				var w := weigh(role, p, q, tags[j] if j < tags.size() else 0)
				for k in 4:
					s[5].append(idx[w[k][0]] if k < w.size() else 0)
					s[6].append(w[k][1] if k < w.size() else 0.0)
	var m := ArrayMesh.new()
	for g in sets:
		var s: Array = sets[g]
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = s[0]
		a[Mesh.ARRAY_NORMAL] = s[1]
		a[Mesh.ARRAY_COLOR] = s[2]
		a[Mesh.ARRAY_TEX_UV] = s[3]
		a[Mesh.ARRAY_TEX_UV2] = s[4]
		a[Mesh.ARRAY_BONES] = s[5]
		a[Mesh.ARRAY_WEIGHTS] = s[6]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		m.surface_set_material(m.get_surface_count() - 1, Mesher.mat() if g else Mesher.solid("skin"))
	var sn := Skin.new()
	for b in ORDER: sn.add_bind(idx[b], Transform3D(Basis.IDENTITY, -at[b]))
	return [m, sn]

static func mix(a: String, b: String, k: float) -> Array: return [[a, 1.0 - k], [b, k]]
static func weigh(role: String, p: Vector3, q: Dictionary, tag: int) -> Array: # 정점이 따라갈 뼈
	match role:
		"armL", "armR":
			var s := role[3]
			var y: float = -p.y / q.al
			if y > .8: return mix("la" + s, "ha" + s, smoothstep(.8, .88, y))
			return mix("ua" + s, "la" + s, smoothstep(.4, .56, y))
		"legL", "legR":
			var s := role[3]
			var y: float = -p.y / q.hip
			if y > .82: return mix("ll" + s, "ft" + s, smoothstep(.82, .9, y))
			return mix("ul" + s, "ll" + s, smoothstep(.39, .54, y))
		"cape":
			var y := -p.y / .42
			return mix("c1", "c2", smoothstep(.6, 1.3, y)) if y < 1.4 else mix("c2", "c3", smoothstep(1.5, 2.3, y))
	if tag == 1: return [["head", 1.0]]
	if p.y > q.neck and absf(p.x) < .2: return mix("chest", "head", smoothstep(q.neck, q.neck + .06, p.y))
	if p.y < -.03: # 옷자락은 다리에 조금씩 끌려간다
		var k: float = clampf(-p.y / (q.hip * .7), 0, 1) * .8
		var side := smoothstep(-.14, .14, p.x)
		return [["hips", 1.0 - k], ["ulL", k * side], ["ulR", k * (1 - side)]]
	if absf(p.x) > q.wide * .8 and p.y > q.sh * .75 and p.z > -.25: # 어깨 갑옷
		var s := "L" if p.x > 0 else "R"
		return mix("chest", "ua" + s, .45)
	var u: float = p.y / q.sh
	return mix("hips", "spine", smoothstep(.02, .3, u)) if u < .32 else mix("spine", "chest", smoothstep(.32, .62, u))

func attach(mesh: Mesh, right := true) -> MeshInstance3D:
	var b := BoneAttachment3D.new()
	b.bone_name = "wpR" if right else "wpL"
	sk.add_child(b)
	return Models.part(b, mesh, Vector3.ZERO, "weapon")

# ---------- 동작 ----------
func loop(n: String, speed := 1.0, blend := .16) -> void:
	if acting: return
	if now != n:
		now = n
		ap.play(n, blend)
	ap.speed_scale = speed

# lead초 뒤에 때리는 순간이 오고, 그 뒤 tail초에 걸쳐 마무리한다
func act(n: String, lead := .1, tail := .3, blend := .07, fast := 3.2) -> void:
	var an := lib.get_animation(n)
	hit = an.get_meta("hit", an.length * .4)
	var from := maxf(0, hit - lead * fast)
	pre = (hit - from) / maxf(.01, lead)
	stop = minf(an.length, hit + tail * 1.7)
	post = (stop - hit) / maxf(.01, tail)
	acting = true
	now = n
	ap.stop(true)
	ap.play(n, blend)
	ap.seek(from, false)
	ap.speed_scale = pre

func shot(n: String, dur: float, blend := .08, from := 0.0) -> void: # 처음부터 끝까지 dur초에
	var an := lib.get_animation(n)
	hit = 0
	pre = 1
	post = (an.length - from) / dur
	stop = an.length
	acting = true
	now = n
	ap.stop(true)
	ap.play(n, blend)
	ap.seek(from, false)

func free_up() -> void: acting = false

func drive(dt: float) -> void:
	if acting:
		var t := ap.current_animation_position if ap.is_playing() else stop
		ap.speed_scale = pre if t < hit else post
		if t >= stop - .01: acting = false
	ap.advance(dt)
	clock += dt
	lean = lean.lerp(Vector2.ZERO, minf(1, dt * 9))
	if lean.length() > .01:
		var q := Quaternion.from_euler(Vector3(lean.x, 0, -lean.y))
		sk.set_bone_pose_rotation(idx.spine, q * sk.get_bone_pose_rotation(idx.spine))
	sway = lerpf(sway, wind, minf(1, dt * 7))
	for i in 3:
		var a := .1 + sway * (.55 - i * .14) + sin(clock * (3 + sway * 7) - i * .9) * (.03 + sway * .1)
		sk.set_bone_pose_rotation(idx["c%d" % (i + 1)], Quaternion.from_euler(Vector3(a, sin(clock * 2.3 - i) * .06, 0)))

func hand(z: float, right := true) -> Vector3: # 무기 위의 한 점 (월드 좌표)
	return sk.global_transform * (sk.get_bone_global_pose(idx.wpR if right else idx.wpL) * Vector3(0, 0, z))
