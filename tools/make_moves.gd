extends SceneTree
# KayKit(CC0, Kay Lousberg)의 사람 동작을 우리 뼈대로 옮겨 art/moves.res에 담는다.
# godot --headless --path . -s tools/make_moves.gd -- <Skeleton_Warrior.glb 경로>
# 우리 뼈대: 기본 자세가 모두 회전 0. 팔은 아래로 늘어뜨리고 앞은 +Z, 엉덩이 높이를 1로 본다.
const BONES := { # 이름: [부모, 원본 뼈, 기본 자세에서 뻗은 방향, 부모로부터의 자리]
	"hips": ["", "hips", null, Vector3(0, 1, 0)],
	"spine": ["hips", "spine", null, Vector3(0, .12, 0)],
	"chest": ["spine", "chest", null, Vector3(0, .2, 0)],
	"head": ["chest", "head", null, Vector3(0, .36, 0)],
	"uaL": ["chest", "upperarm.l", "lowerarm.l", Vector3(.3, .28, 0)], "laL": ["uaL", "lowerarm.l", "wrist.l", Vector3(0, -.33, 0)], "haL": ["laL", "hand.l", "lowerarm.l>hand.l", Vector3(0, -.26, 0)],
	"uaR": ["chest", "upperarm.r", "lowerarm.r", Vector3(-.3, .28, 0)], "laR": ["uaR", "lowerarm.r", "wrist.r", Vector3(0, -.33, 0)], "haR": ["laR", "hand.r", "lowerarm.r>hand.r", Vector3(0, -.26, 0)],
	"ulL": ["hips", "upperleg.l", "lowerleg.l", Vector3(.13, 0, 0)], "llL": ["ulL", "lowerleg.l", "foot.l", Vector3(0, -.46, 0)], "ftL": ["llL", "foot.l", null, Vector3(0, -.46, 0)],
	"ulR": ["hips", "upperleg.r", "lowerleg.r", Vector3(-.13, 0, 0)], "llR": ["ulR", "lowerleg.r", "foot.r", Vector3(0, -.46, 0)], "ftR": ["llR", "foot.r", null, Vector3(0, -.46, 0)],
	"wpR": ["haR", "handslot.r", "slot", Vector3(0, -.06, .02)], "wpL": ["haL", "handslot.l", "slot", Vector3(0, -.06, .02)],
}
const CLIPS := {
	"idle": "Idle", "idle2": "2H_Melee_Idle", "ready": "Idle_Combat", "bare": "Unarmed_Idle", "run": "Running_A", "run2": "Running_B", "run3": "Running_C", "walk": "Walking_A", "walk2": "Walking_C", "shamble": "Walking_D_Skeletons",
	"cut1": "1H_Melee_Attack_Slice_Diagonal", "cut2": "1H_Melee_Attack_Slice_Horizontal", "cut3": "1H_Melee_Attack_Chop", "leap": "1H_Melee_Attack_Jump_Chop", "stab": "1H_Melee_Attack_Stab",
	"big1": "2H_Melee_Attack_Slice", "big2": "2H_Melee_Attack_Spin", "big3": "2H_Melee_Attack_Chop", "spin": "2H_Melee_Attack_Spinning", "thrust": "2H_Melee_Attack_Stab",
	"dodge": "Dodge_Forward", "hit": "Hit_A", "hit2": "Hit_B", "die": "Death_A", "die2": "Death_B", "crumble": "Death_C_Skeletons", "rise": "Skeletons_Awaken_Floor", "spawn": "Spawn_Ground", "drop": "Spawn_Air",
	"cast": "Spellcast_Shoot", "raise": "Spellcast_Raise", "chant": "Spellcasting", "summon": "Spellcast_Summon", "taunt": "Taunt", "roar": "Taunt_Longer", "cheer": "Cheer", "claw1": "Unarmed_Melee_Attack_Punch_A", "claw2": "Unarmed_Melee_Attack_Punch_B", "kick": "Unarmed_Melee_Attack_Kick", "throw": "Throw", "block": "Blocking", "aim": "2H_Ranged_Aiming",
}
const LOOP := ["idle", "idle2", "ready", "bare", "run", "run2", "run3", "walk", "walk2", "shamble", "spin", "chant", "block", "aim"]
const FPS := 24.0
const UNIT := .52 # 원본의 엉덩이 관절 높이
var sk: Skeleton3D
var fix := {}   # 뼈 → 기본 자세를 맞추는 회전
var rest := {}  # 원본 기본 자세의 역회전

func gb(n: String) -> Transform3D: # 화면에 올리지 않은 뼈대라 직접 이어 계산한다
	var i := sk.find_bone(n)
	var t := sk.get_bone_pose(i)
	while sk.get_bone_parent(i) >= 0:
		i = sk.get_bone_parent(i)
		t = sk.get_bone_pose(i) * t
	return t
func gr(n: String) -> Transform3D: return sk.get_bone_global_rest(sk.find_bone(n))
func low_src(rest_pose := false) -> float: # 원본에서 가장 낮은 곳
	var y := 1e9
	for q in [["foot.l", .0], ["foot.r", .0], ["toes.l", 0.0], ["toes.r", 0.0], ["hips", .1], ["chest", .16], ["head", .1]]:
		var t := gr(q[0]) if rest_pose else gb(q[0])
		y = minf(y, t.origin.y - q[1])
	return y / UNIT
func low_mine(g: Dictionary) -> float:
	var y := 1e9
	for s in ["L", "R"]:
		y = minf(y, g["ft" + s].origin.y - .08)
		y = minf(y, (g["ft" + s] * Vector3(0, -.08, .22)).y)
	for q in [["hips", .15], ["chest", .18], ["head", .1]]: y = minf(y, g[q[0]].origin.y - q[1])
	return y

func _initialize() -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	assert(doc.append_from_file(OS.get_cmdline_user_args()[0], st) == OK)
	var sc := doc.generate_scene(st)
	root.add_child(sc)
	sk = sc.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = sc.find_children("*", "AnimationPlayer", true, false)[0]
	for b in BONES:
		var q: Array = BONES[b]
		var r := gr(q[1]).basis.orthonormalized()
		rest[b] = r.inverse()
		if q[2] == null: fix[b] = Basis.IDENTITY
		elif q[2] == "slot": fix[b] = r * Basis(Vector3.RIGHT, -PI / 2) # 우리 무기는 +Z로 뻗는다
		else:
			var e: PackedStringArray = q[2].split(">")
			var d := (gr(e[-1]).origin - gr(e[0] if e.size() > 1 else q[1]).origin).normalized()
			fix[b] = Basis(Quaternion(Vector3.DOWN, d))
	print("무기 방향(기본 자세) ", (fix.wpR * Vector3(0, 0, 1)).snapped(Vector3.ONE * .01))
	var lib := AnimationLibrary.new()
	var base := low_src(true)
	for c in CLIPS:
		var src := ap.get_animation(CLIPS[c])
		var n := maxi(2, roundi(src.length * FPS) + 1)
		var out := Animation.new()
		out.length = src.length
		out.loop_mode = Animation.LOOP_LINEAR if c in LOOP else Animation.LOOP_NONE
		var tr := {}
		for b in BONES:
			tr[b] = out.add_track(Animation.TYPE_ROTATION_3D)
			out.track_set_path(tr[b], "sk:" + b)
		var pos := out.add_track(Animation.TYPE_POSITION_3D)
		out.track_set_path(pos, "sk:hips")
		var tip := Vector3.ZERO
		var best := 0.0
		var hit := 0.0
		var prev := {}
		for i in n:
			var t := src.length * i / (n - 1)
			for k in src.get_track_count():
				var bn := sk.find_bone(src.track_get_path(k).get_concatenated_subnames())
				if bn < 0: continue
				match src.track_get_type(k):
					Animation.TYPE_ROTATION_3D: sk.set_bone_pose_rotation(bn, src.rotation_track_interpolate(k, t))
					Animation.TYPE_POSITION_3D: sk.set_bone_pose_position(bn, src.position_track_interpolate(k, t))
			var g := {}
			for b in BONES:
				var q: Array = BONES[b]
				var w: Basis = (gb(q[1]).basis.orthonormalized() * rest[b] * fix[b]).orthonormalized()
				if q[0] == "":
					var h: Vector3 = (gb("upperleg.l").origin + gb("upperleg.r").origin) / 2 / UNIT
					g[b] = Transform3D(w, h)
				else: g[b] = Transform3D(w, g[q[0]] * q[3])
			var up := (low_src() - base) - low_mine(g)
			var h2: Vector3 = g.hips.origin + Vector3(0, up, 0)
			out.position_track_insert_key(pos, t, h2)
			for b in BONES:
				var par: Basis = g[BONES[b][0]].basis if BONES[b][0] else Basis.IDENTITY
				var k: Quaternion = (par.inverse() * g[b].basis).orthonormalized().get_rotation_quaternion()
				if prev.has(b) and prev[b].dot(k) < 0: k = -k
				prev[b] = k
				out.rotation_track_insert_key(tr[b], t, k)
			var now: Vector3 = g.wpR * Vector3(0, 0, 1.2)
			if i and now.distance_to(tip) > best and t > .1:
				best = now.distance_to(tip)
				hit = t
			tip = now
		out.set_meta("hit", hit)
		lib.add_animation(c, out)
		print("%-8s %.2f초  가장 빠른 때 %.2f" % [c, src.length, hit])
	bow(lib)
	lib.set_meta("source", "KayKit Character Pack: Skeletons 1.0, Kay Lousberg, CC0")
	ResourceSaver.save(lib, "res://art/moves.res", ResourceSaver.FLAG_COMPRESS)
	quit()

# 활쏘기는 원본에 없어 직접 만든다: 옆으로 서서 왼팔을 뻗고 오른손을 뺨까지 당긴다
func bow(lib: AnimationLibrary) -> void:
	var stand := lib.get_animation("ready")
	var out := Animation.new()
	out.length = .8
	var tr := {}
	for b in BONES:
		tr[b] = out.add_track(Animation.TYPE_ROTATION_3D)
		out.track_set_path(tr[b], "sk:" + b)
	var pos := out.add_track(Animation.TYPE_POSITION_3D)
	out.track_set_path(pos, "sk:hips")
	var to := func(d: Vector3, twist := 0.0) -> Basis: return Basis(d.normalized(), twist) * Basis(Quaternion(Vector3.DOWN, d.normalized()))
	for q in [[0.0, .0, 0.0], [.16, .55, 0.0], [.38, 1.0, 0.0], [.4, 1.0, 1.0], [.5, .9, .6], [.8, .3, 0.0]]: # 때, 당김, 놓음
		var u: float = q[1]
		var g := {}
		for b in BONES: g[b] = Basis.IDENTITY
		g.hips = Basis(Vector3.UP, -.5 * u) * Basis(Vector3.RIGHT, .06)
		g.spine = Basis(Vector3.UP, -.8 * u)
		g.chest = Basis(Vector3.UP, -1.05 * u) * Basis(Vector3.BACK, -.06 * u)
		g.head = Basis(Vector3.UP, -.12 * u)
		g.uaL = to.call(Vector3(.25 - .1 * u, -.9 + .95 * u, .15 + u))
		g.laL = to.call(Vector3(.05, -.6 + .62 * u, .5 + u))
		g.haL = g.laL
		var back: float = q[2]
		g.uaR = to.call(Vector3(-.55 - .3 * u, -.8 + .8 * u, .35 - .85 * u - .2 * back))
		g.laR = to.call(Vector3(.35 + .5 * u - .9 * back, -.3 + .42 * u, .8 - .1 * u - .5 * back))
		g.haR = g.laR
		g.wpL = Basis(Vector3.BACK, -.12)
		g.ulL = to.call(Vector3(.1, -1, .28 * u + .05))
		g.llL = to.call(Vector3(.02, -1, -.1 * u))
		g.ulR = to.call(Vector3(-.16, -1, -.2 * u))
		g.llR = to.call(Vector3(-.05, -1, -.42 * u))
		g.ftR = Basis(Vector3.UP, -.9 * u)
		out.position_track_insert_key(pos, q[0], Vector3(0, .97 - .05 * u, 0))
		for b in BONES:
			var par: Basis = g[BONES[b][0]] if BONES[b][0] else Basis.IDENTITY
			out.rotation_track_insert_key(tr[b], q[0], (par.inverse() * g[b]).orthonormalized().get_rotation_quaternion())
	out.set_meta("hit", .38)
	lib.add_animation("draw", out)
