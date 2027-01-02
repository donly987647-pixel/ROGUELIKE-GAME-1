class_name Arena
extends Node
# 방 하나의 전투와 그 그림. 피해 계산, 예고 표시, 투사체, 전리품, 문을 맡는다.
# 자리는 모두 땅 칸(Vector2)이고 1칸이 16도트다. 낮은 해상도 화면(vp)에 그려 정수 배로 키운다.
signal cleared
signal died
signal falling
signal boss_down
signal boss_dead
signal taken(kind: String, at: Vector2, c: Color, ic: String, n: int) # 계기판으로 날아간다
signal leave
signal got(it: Dictionary)
signal jackpot(it: Dictionary)
signal enter(kind: String)
signal merchant
signal wheel
signal event
signal junked(it: Dictionary, n: int) # 자동 정리로 받은 골드
signal leveled(n: int)
signal visited(id: String) # 마을 건물에 들어감

var v: Vault
var sfx: Sfx
var pad := {"move": Vector2.ZERO, "aim": Vector2.ZERO, "mouse": false, "hold": false, "hand": false, "joy": false} # hand: 손으로 직접 누르는 공격
var half := Vector2(15, 11)
var hero: Hero
var foes: Array[Foe] = []
var shots := []
var zones := []
var drops := []
var rocks := []       # [자리, 반지름, 그림]
var waves := []
var gates := []       # [종류, 자리, 솟은 때]
var door_at := Vector2.ZERO # 들어가는 문
var events := []      # [남은 시간, 할 일]
var bodies := []      # 날아가는 몸 {id p v h vh t rot flip z}
var pots := []        # 부서지는 병과 상자 [자리, 그림]
var opening := 0.0     # 싸움이 막 시작됐을 때 (알람시계)
var falls := []       # 떨어지는 별똥별 [자리, 남은 시간]
var pools := []       # 뜨거운 웅덩이 [자리, 반지름, 남은 시간, 피해]
var goo := []         # 끈적한 자국 [자리, 반지름, 남은 시간, 빛깔]. 아프지 않고 느려진다
var gusts := []       # 바람 [부는 이, 닿는 거리, 세기(음수면 끌어당김), 남은 시간]
var holes := []       # 블랙홀 [자리, 남은 시간, 다음 피해]
var gags := []        # 고유 능력이 부른 것들 (own.gd)
var said := 0.0       # 고유 능력의 이름을 다시 띄울 수 있는 때
var rigs := Rigs.new(self) # 보스 무대의 장치
var toys := Toys.new(self) # 싸우는 방의 장치
var hint := ["", 0.0] # 처음 보는 장치를 알려 주는 말과 남은 시간
var tight_ := false    # 피할 틈이 모자라다
var tight_t := 0.0
var decor := []       # 바닥 장식과 울타리 밖 나무 [그림, 자리]
var fx := Fx.new()
var pet := Pet.new(self) # 따라다니는 펫
var thing := ""       # 상인·상자·샘·돌림판의 그림
var thing_used := false
var owed := false        # 이 방이 줄 유물을 아직 주지 않았다
var owe := 0.0           # 조금 뒤에 유물을 고르게 한다
signal treat
var locked := false      # 상자, 돌림판, 만남을 마쳐야 문이 열리는 방
var thing_near := false
var live := false     # 전투 진행 중
var paused := true
var stop := 0.0
var slow_foes := 0.0
var slowmo := 0.0
var hush := 0.0       # 유물을 보여 주느라 멈춘 시간
var showy := true      # 유물이 나오면 멈출지. 봇은 멈추지 않는다
var rate := 1.0
var look := Vector2.ZERO
var lean := Vector2(.5, .5) # 카메라가 보는 자리를 화면 어디에 둘까
var jab := Vector2.ZERO # 때린 쪽으로 밀리는 카메라
var punch := 0.0
var touch := false      # 휴대폰은 조금 가깝게
const EXIT := .4
var out := 0.0          # 문으로 나가는 중
var going := ""
var shown := 0.0        # 방에 들어온 뒤 지난 시간
var hits := 0
var grazes := 0
var rest := 0.0
var place := 0        # 지역
var skin := 0        # 풀과 돌의 생김새. 달빛 주방은 구름섬 것을 쓴다
var home := false       # 마을
var walls: Array[Rect2] = [] # 건물 자리
var plan := Plan.box(Vector2(20, 14)) # 방의 생김새
var wood := []          # 벽 너머의 숲
var lane := []          # 문에서 문으로 난 길
var fires := []         # [자리, 그림] 횃불과 화로
var slab := SubViewport.new() # 바닥 그림을 한 번 그려 두는 곳
var slate := ColorRect.new()
var spot := ""          # 문 앞에 선 건물
var goal := ""          # 눌러서 찾아가는 건물
var goal_t := 0.0
var clock := 0.0
var into := 0.0         # 방에 걸어 들어오는 중
var timer := 0.0        # 버티기와 도둑의 남은 시간
var timer_all := 0.0
var thief: Foe
var prize := false      # 결투에서 이기면 상이 있다
var roll_t := 0.0       # 다음 사탕이 굴러올 때까지
var hot := false        # 곧 터질 자리에 서 있다
const DUST := [Color("fff0d8"), Color("e8f8ff"), Color("ff9a4a"), Color("fff6ff"), Color("c8c4ff")]
const VOID := [Color("1c2a26"), Color("1a2036"), Color("1a0e18"), Color("3c4878"), Color("100c1c")] # 벽 너머
const DIM := [Color(.36, .44, .5), Color(.36, .42, .58), Color(.5, .36, .42), Color(.62, .66, .86), Color(.3, .26, .42)]
const GLOW := [Color(1, .62, .25), Color(.5, .8, 1), Color(1, .42, .16), Color(.7, .68, 1), Color(1, .8, .45)] # 등불 빛

# ---------- 화면 ----------
var vp := SubViewport.new()
var glass := TextureRect.new()
var ground := Node2D.new()
var stains := Node2D.new()
var under := Node2D.new()
var alarm := Node2D.new()      # 적의 공격 예고 한 겹
var ovp := SubViewport.new()  # 예고만 따로 그리는 화면
var danger := Node2D.new()
var low := Node2D.new()   # 땅에 퍼지는 효과
var high := Node2D.new()  # 몸 위의 효과
var edges := Node2D.new() # 겨누는 선과 돌진 화살표
var mood := ColorRect.new()
var actors := Node2D.new()
var over := Node2D.new()
var shine := Node2D.new() # 더해지는 빛
var words := Node2D.new()
var kl := 3.0           # 도트 하나의 화면 크기
var origin := Vector2.ZERO # 화면 왼쪽 위의 도트 자리

func _ready() -> void:
	var l := CanvasLayer.new()
	l.layer = -1
	add_child(l)
	l.add_child(glass)
	mood.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mood.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mood.material = ShaderMaterial.new()
	mood.material.shader = load("res://shaders/mood.gdshader")
	l.add_child(mood)
	add_child(vp)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	vp.disable_3d = true
	vp.gui_disable_input = true
	glass.texture = vp.get_texture()
	glass.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	glass.material = ShaderMaterial.new()
	glass.material.shader = load("res://shaders/glass.gdshader")
	glass.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	shine.material = add
	low.material = ShaderMaterial.new()
	low.material.shader = load("res://shaders/blast.gdshader")
	high.material = low.material
	slab.transparent_bg = true
	slab.disable_3d = true
	slab.gui_disable_input = true
	slab.render_target_update_mode = SubViewport.UPDATE_DISABLED
	slate.material = ShaderMaterial.new()
	slate.material.shader = load("res://shaders/slab.gdshader")
	slab.add_child(slate)
	add_child(slab)
	alarm.material = ShaderMaterial.new()
	alarm.material.shader = load("res://shaders/danger.gdshader")
	ovp.transparent_bg = true
	ovp.disable_3d = true
	ovp.gui_disable_input = true
	vp.add_child(ovp)
	ovp.add_child(danger)
	danger.draw.connect(draw_danger)
	for o in [[ground, draw_ground], [stains, func(): fx.draw_marks(stains)], [under, draw_under], [low, draw_low], [alarm, func(): alarm.draw_texture_rect(ovp.get_texture(), Rect2(origin.floor(), Vector2(ovp.size)), false)], [edges, draw_edges], [actors, draw_actors], [shine, draw_shine], [high, draw_high], [over, draw_over], [words, func(): fx.draw_text(words, hero.p if hero and not home else Vector2.INF, origin.y + 130 / kl)]]:
		vp.add_child(o[0])
		o[0].draw.connect(o[1])

const BEAM := [0, 26, 48, 76, 110, 150, 200, 260, 310, 380] # 등급마다 떨어진 장비의 빛기둥 높이
const FAR := .9         # 싸울 때는 마을보다 조금 멀리서 본다
const NEAR := 1.05      # 마을의 크기
const VIEW := [["더 멀리", .8], ["멀리", .9], ["기본", 1.0], ["가까이", 1.12], ["더 가까이", 1.25]] # 설정의 시점
func frame() -> void: # 화면 크기에 맞는 배율과 카메라
	var win := Vector2(get_window().size)
	var view := get_viewport().get_visible_rect().size
	var px := win.y / view.y # 화면 1칸의 실제 픽셀
	fx.slim = view.x < view.y
	var k := maxf(1, maxf(roundf(win.y / 345.0), ceilf(win.x / 900)) if win.x > win.y else maxf(roundf(win.x / 285.0), ceilf(win.y / 900)))
	k = maxf(1, k * (NEAR if home else FAR) * VIEW[clampi(int(v.save.opt.get("view", 2)), 0, VIEW.size() - 1)][1])
	glass.material.set_shader_parameter("k", k)
	kl = k / px
	var z := Vector2i((view / kl).ceil()) + Vector2i(2, 2)
	if vp.size != z: vp.size = z
	var s := fx.shake * fx.shake * 5
	var c := (look + jab) * Art.U + Vector2(randf_range(-s, s), randf_range(-s, s) - 4)
	origin = c - view / kl * lean
	var whole := origin.floor()
	vp.canvas_transform = Transform2D(0, -whole)
	glass.size = Vector2(vp.size) * kl
	glass.position = -(origin - whole) * kl
	alarm.visible = not zones.is_empty()
	if alarm.visible:
		if ovp.size != vp.size: ovp.size = vp.size
		ovp.canvas_transform = vp.canvas_transform
		alarm.material.set_shader_parameter("from", whole)
	ovp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if alarm.visible else SubViewport.UPDATE_DISABLED
	for n in [under, low, alarm, danger, edges, actors, shine, high, over, words]: n.queue_redraw()
	if fx.fresh:
		stains.queue_redraw()
		fx.fresh = false
func sleep(on: bool) -> void: # 첫 화면이 다른 전투를 보여 주는 동안 쉰다
	set_process(not on)
	glass.visible = not on
	mood.visible = not on
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED if on else SubViewport.UPDATE_ALWAYS
func to_screen(p: Vector2, h := 0.0) -> Vector2: return (p * Art.U - Vector2(0, h * Art.U) - origin) * kl
func seen(p: Vector2) -> bool: return Rect2(origin, Vector2(get_viewport().get_visible_rect().size) / kl).grow(-4).has_point(p * Art.U) if kl else true # 지금 화면 안인가
func shut(p: Vector2, q: Vector2) -> bool: # 바위가 탄을 막나
	for o in rocks: if Geometry2D.get_closest_point_to_segment(o[0], p, q).distance_to(o[0]) < o[1] * .8: return true
	return false
func to_ground(q: Vector2) -> Vector2: return (q / kl + origin) / Art.U

func quality(low: bool) -> void: fx.few = low

# ---------- 방 ----------
func wipe() -> void:
	for f in foes: f.queue_free()
	for l in [foes, shots, walls, zones, drops, events, gates, waves, rocks, bodies, pots, falls, holes, gags, decor, goo, gusts]: l.clear()
	fx.wipe()
	rigs.clear()
	toys.clear()
	hint = ["", 0.0]
	tight_ = false
	thing = ""
	timer = 0
	thief = null
	prize = false
	live = false
	stop = 0
	slow_foes = 0
	slowmo = 0
	hush = 0

func start() -> void:
	wipe()
	home = false
	var run := v.run
	lv_was = v.save.level if run.room == 0 else mini(lv_was, v.save.level)
	place = D.land(run)
	skin = mini(place, D.SKY)
	var kind: String = run.kind
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([run.act, run.room, run.tier, v.save.runs])
	var name := D.boss(run) if kind == "boss" else Plan.pick(kind, run.room, hash([run.act, run.tier, v.save.runs, "plan"]))
	plan = Plan.make(name, kind in D.CALM, rng.randf() < .5 and kind != "boss")
	half = plan.half
	rate = D.RATE[3 if run.tier >= 20 else 2 if run.tier >= 10 else 1 if run.tier >= 3 else 0]
	build(rng, kind)
	if hero: hero.queue_free()
	hero = Hero.new()
	add_child(hero)
	hero.setup(self)
	hero.p = plan.into
	pet.set_up()
	look = hero.p
	mood.material.set_shader_parameter("tint", [Color(.16, .22, .42, .22), Color(.16, .2, .5, .25), Color(.16, .02, .08, .38), Color(.2, .14, .46, .22), Color(.05, .03, .2, .4)][place])
	shown = 0
	out = 0
	thing_used = false
	owed = false
	owe = 0
	locked = false
	thing_near = false
	if run.phase == "camp": return
	if hero.fx("roomult"): hero.ult = minf(100, hero.ult + 35)
	if hero.st.rest: hero.heal(hero.st.hp * hero.st.rest / 100.0)
	Quirk.room(self)
	opening = 4.0 if hero.fx("enter") and (kind in D.FIGHTS or kind == "boss") else 0.0
	if kind != "boss": clutter(rng)
	if kind == "boss":
		waves = [[[D.boss(run), false]]]
		sfx.play("roar")
	elif kind in D.FIGHTS:
		waves = Run.waves(run, v.rng)
		toys.set_up(rng, kind)
	if kind == "hold": timer = D.HOLD
	elif kind == "thief":
		timer = D.THIEF
		thief = spawn("thief", fit(Vector2(plan.out, -half.y * .4), 1))
	elif kind == "trap": roll_t = 1.6
	elif kind == "rush": timer = D.RUSH
	eaten = 0
	timer_all = timer
	if waves:
		live = true
		rest = .35
	else:
		thing = "ev_wheel" if kind == "wheel" else kind if kind != "event" else EV[run.event] if run.event else "ev_cake"
		thing_used = kind == "event" and not run.event
		rocks.append([Vector2(0, -1.5), 1.2, ""])
		locked = kind in D.MUST and not thing_used # 볼일을 마쳐야 다음 문이 열린다
		owed = locked
		if not locked: open_gates()
	plan.chart(rocks) # 좌판과 보스 장치까지 넣어 길을 다시 잰다

func clutter(rng: RandomNumberGenerator) -> void: # 벽 가까이에 모아 둔 잼 병과 상자. 부수면 이따금 골드가 나온다
	for i in rng.randi_range(6, 9):
		var c := plan.hold(Vector2.from_angle(rng.randf() * TAU) * 30, 1.2)
		for j in rng.randi_range(2, 4):
			var q := fit(c + Vector2.from_angle(j * 2.2 + i) * .9 * minf(1, j), .5)
			if q.distance_to(plan.into) < 3 or [0.0, -plan.gap, plan.gap].any(func(x): return q.distance_to(plan.top(plan.out + x)) < 2.8): continue
			pots.append([q, "box" if rng.randf() < .3 else "jar%d" % (rng.randi() % 3)])

func build(rng: RandomNumberGenerator, kind: String) -> void:
	lane = []
	fires = []
	wood = []
	if kind in ["fight", "elite", "horde", "hold", "thief", "quarry", "dark", "rush"]: # 기둥이 서는 꼴도 방마다 다르다
		var l := []
		match rng.randi() % 4:
			0: for i in 40: l.append(Vector2(rng.randf_range(-half.x, half.x), rng.randf_range(-half.y, half.y))) # 흩어져
			1: for x in range(-2, 3): for y in range(-1, 2): l.append(Vector2(x * 7, y * 7)) # 줄지어
			2: for i in 8: l.append(Vector2.from_angle(i * TAU / 8 + .39) * Vector2(9, 7)) # 둥글게
			3: for y in range(-2, 3): for x in [-5, 5]: l.append(Vector2(x, y * 5)) # 가로수길
		var same := rng.randi() % 3
		for q in l:
			if rocks.size() >= 8: break
			if plan.deep(q) < 3.4 or q.distance_to(plan.into) < 4 or q.length() < 2.5 or rocks.any(func(o): return o[0].distance_to(q) < 4.3): continue
			var tall := rng.randf() < .55 if l.size() == 40 else true
			rocks.append([q, .7 if tall else .9, ("big%d_%d" % [skin, rng.randi() % 3 if l.size() == 40 else same]) if tall else "rock%d_%d" % [skin, rng.randi() % 2]])
	if kind == "boss": rigs.set_up(D.boss(v.run))
	elif kind != "home":
		plan.chart(rocks)
		var l := plan.trail(plan.into, plan.top(plan.out)) # 문에서 문으로 이어지는 길
		for i in 23: lane.append(l[mini(l.size() - 1, roundi(i / 22.0 * (l.size() - 1)))] if i else l[0] + Vector2(0, 3))
		for i in 30: # 풀과 꽃은 벽을 따라 무더기로 피고, 싸우는 가운데는 비워 둔다
			var c := plan.hold(Vector2(rng.randf_range(-1.3, 1.3), rng.randf_range(-1.3, 1.3)) * half, 1.0)
			for j in 3:
				var q := c + Vector2(rng.randf_range(-1.3, 1.3), rng.randf_range(-.6, .6))
				if plan.deep(q) > .6: decor.append(["dec%d_%d" % [skin, rng.randi() % 3], q])
		for i in 14:
			var q := Vector2(rng.randf_range(-half.x, half.x), rng.randf_range(-half.y, half.y))
			if plan.deep(q) > 1.5: decor.append(["dec%d_0" % skin, q])
	if kind != "home":
		var x := -half.x + 2
		while x < half.x: # 뒷벽의 횃불은 곧은 벽에만
			var q := plan.top(x)
			if absf(plan.top(x - .6).y - q.y) < .3 and absf(plan.top(x + .6).y - q.y) < .3 and absf(x - plan.out) > 2.4 and absf(absf(x - plan.out) - plan.gap) > 2.4: fires.append([q - Vector2(0, .35), "wall%d" % place])
			x += 5.5
		for q in [Vector2(-half.x, half.y), half]: # 앞쪽 두 구석의 화로
			var c := plan.hold(q, 1.2)
			if plan.deep(c) > .8 and not rocks.any(func(o): return o[0].distance_to(c) < 2.5): fires.append([c, "fire"])
	# 바닥 밖의 숲. 모양이 움푹한 곳까지 채운다
	for y in range(int(-half.y) - 11, int(half.y) + 16, 2): for x in range(int(-half.x) - 15, int(half.x) + 16, 2):
		var q := Vector2(x + rng.randf_range(-.7, .7) + (y / 2) % 2, y + rng.randf_range(-.6, .6))
		if plan.ground(q) > (-2.2 if q.y < half.y else -2.6) or plan.ground(q - Vector2(0, 1.6)) > -.6: continue
		var low := home and q.y > half.y
		wood.append([("big%d_%d" % [skin, rng.randi() % 3]) if rng.randf() < .55 and not low else "rock%d_%d" % [skin, rng.randi() % 2] if rng.randf() < .5 else "dec%d_%d" % [skin, rng.randi() % 3], q])
	wood.sort_custom(func(p, q): return p[1].y < q[1].y)
	if not home: bake(rng, kind)
	ground.queue_redraw()
const ROAD := [[Color("8c6244"), Color("5c3c30"), 1.0], [Color("a8b8d8"), Color("7486ac"), 1.0], [Color("6c5054"), Color("38222c"), 1.0], [Color("c8c4e4"), Color("8c86b8"), .6], [Color("8c2c44"), Color("3c1830"), 0.0]] # 길의 빛깔, 가장자리, 들쭉날쭉한 정도
const MOSS := [Color("3c6048"), Color("dce8fa"), Color("2c1a26"), Color("9ca4d4"), Color("2a2448")]
const WATER := [Color("4484a8"), Color("3c70b0"), Color("e0602c"), Color("5d6d8b"), Color("40246c")]
const RIM := 48 # 바닥 그림의 여백 (도트)
func bake(rng: RandomNumberGenerator, kind: String) -> void: # 바닥 그림을 한 번만 그려 둔다
	var z := Vector2i((half * Art.U * 2).ceil()) + Vector2i(RIM, RIM) * 2
	slab.size = z
	var m: ShaderMaterial = slate.material
	slate.size = z
	var put_ := func(name: String, rs: String, l: Array, n: int):
		var p := PackedVector4Array()
		var r := PackedFloat32Array()
		for i in n:
			var o: Array = l[i] if i < l.size() else [Vector2.ZERO, Vector2.ONE, 0.0]
			p.append(Vector4(o[0].x, o[0].y, o[1].x, o[1].y) * Art.U)
			r.append(o[2] * Art.U)
		m.set_shader_parameter(name, p)
		m.set_shader_parameter(rs, r)
	put_.call("part", "round_", plan.parts, 10)
	put_.call("pit", "pitr", plan.pits, 4)
	for e in [["size", Vector2(z)], ["parts", plan.parts.size()], ["pits", plan.pits.size()], ["tiles", Ui.art("floor%d" % place)], ["bricks", Ui.art("side%d" % place)], ["ways", lane.size() if kind != "boss" else 0], ["way", PackedVector2Array(lane.map(func(q): return q * Art.U))], ["road", ROAD[place][0]], ["curb", ROAD[place][1]], ["rough", ROAD[place][2]],
		["moss", MOSS[place]], ["seed", float(rng.randi() % 97)], ["water", WATER[place]], ["empty", place == D.SKY], ["stage", Ui.art("stage_" + rigs.id) if rigs.id else null], ["stage_half", Vector2(20, 14) * Art.U if rigs.id else Vector2.ZERO]]: m.set_shader_parameter(e[0], e[1])
	slab.render_target_update_mode = SubViewport.UPDATE_ONCE

func town() -> void:
	wipe()
	home = true
	place = 0
	skin = 0
	half = Vector2(20, 29)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	plan = Plan.box(half)
	build(rng, "home")
	for id in PLACES:
		var o: Dictionary = PLACES[id]
		var b := Rect2(o.p.x - o.w + .15, o.p.y - 2.4, o.w * 2 - .3, 2.5) # 건물 사이는 어디든 지나다닌다
		if b.end.x > half.x - 1.5: b = b.grow_side(SIDE_RIGHT, 6) # 울타리와의 좁은 틈에는 끼지 않게 막는다
		if b.position.x < 1.5 - half.x: b = b.grow_side(SIDE_LEFT, 6)
		walls.append(b)
	walls.append(Rect2(-30, -40, 60, 40.0 - NORTH)) # 북쪽은 여기까지
	var f4 := FIELD # 훈련장 울타리. 위쪽 가운데만 열려 있다
	for w in [Rect2(f4.position + Vector2(-1, -.9), Vector2(f4.size.x / 2 + 1 - GAP, .9)), Rect2(Vector2(GAP, f4.position.y - .9), Vector2(f4.size.x / 2 + 1 - GAP, .9)),
		Rect2(f4.position + Vector2(-1, 0), Vector2(1, f4.size.y + 1)), Rect2(Vector2(f4.end.x, f4.position.y), Vector2(1, f4.size.y + 1)), Rect2(Vector2(f4.position.x, f4.end.y), Vector2(f4.size.x, 1))]: walls.append(w)
	for o in YARD: rocks.append([o[1], o[2], o[0]])
	for o in POSTS:
		var f := Dummy.new()
		add_child(f)
		f.stand(self, o[0], o[1])
		foes.append(f)
		rocks.append([f.p, f.r, ""])
	yard = false
	for i in 46: # 남쪽 울타리 너머의 숲. 세로 화면에서 훈련장을 올려 보일 때 드러난다
		var q := Vector2(-22 + (i % 23) * 2 + (i / 23) * 1.0, half.y + 1.9 + (i / 23) * 2.6)
		wood.append(["big0_%d" % (rng.randi() % 3), q + Vector2(rng.randf() * .5, rng.randf() * .5)])
	shores()
	chart()
	if hero: hero.queue_free()
	hero = Hero.new()
	add_child(hero)
	hero.setup(self)
	hero.p = Vector2(0, -4.9)
	mood.material.set_shader_parameter("tint", Color(.2, .1, .5, .42) if v.save.fest else Color(.3, .16, .4, .2))
	hero.left = false
	look = Vector2(0, -5.8)
	spot = ""
	goal = ""
	out = 0
	shown = 0
# 마을 건물: 바닥 가운데 자리, 반너비, 이름표 높이(칸), 이름, 바로 가기 이름과 그림, 하는 일, 지키는 이
# 가게가 두 줄로 나란히 서고, 줄마다 앞으로 곧은 길이 지난다. 왼쪽은 장비, 오른쪽은 준비, 아래는 쉬는 공원. 순서는 바로 가기 줄의 순서다
const PLACES := {
	"gate": {"p": Vector2(0, -6.6), "w": 4.7, "h": 5.3, "n": "디저트 던전", "s": "던전", "i": "q_gate", "d": "모험을 떠난다", "who": "", "say": ["보라색 문 너머가 던전이에요"]},
	"smith": {"p": Vector2(-9.1, 3.1), "w": 3.1, "h": 3.1, "n": "대장간", "s": "강화", "i": "u_hammer", "d": "강화 · 합성 · 분해", "who": "npc_smith", "say": ["단단하게 구워 줄게!", "같은 장비를 모으면 한 등급 위로!", "+4까지는 마음 놓고 두드려", "+5부터는 부서질 수도 있어!", "주문서는 아껴 쓰는 게 좋아"]},
	"sell": {"p": Vector2(-9.3, -6.6), "w": 3.1, "h": 3.15, "n": "상점", "s": "상점", "i": "u_shop", "d": "강화석과 물건 사기 · 뽑기", "who": "npc_sell", "say": ["강화석 있어요, 강화석!", "필요 없는 장비는 내가 살게", "뽑기 한번 해 볼래?"]},
	"dojo": {"p": Vector2(9, 3.1), "w": 3.6, "h": 3.0, "n": "수련장", "s": "수련", "i": "q_dojo", "d": "레벨업 · 무기 기술", "who": "npc_dojo", "say": ["하나, 둘, 쫀득!", "기술은 둘까지 가져간다", "무기마다 필살기가 달라"]},
	"wear": {"p": Vector2(9.3, -6.6), "w": 3.0, "h": 3.55, "n": "명예의 전당", "s": "기록", "i": "q_wear", "d": "칭호 · 현상수배 · 도감", "who": "npc_wear", "say": ["용사님의 업적을 새겨 드려요!", "오늘의 수배범을 확인하세요"]},
}
# 연습장: 고리 길 안의 허수아비 셋. 둘레에 들어서면 싸울 때와 똑같이 움직인다
const NORTH := 16.0
const FIELD := Rect2(-13, 10, 26, 17) # 훈련장. realm.py의 YARD와 같다
const GAP := 2.7 # 훈련장 문의 반너비
const RANGE := Vector2(0, 16.2) # 한가운데 허수아비
# 허수아비 [자리, 크기]: 가운데 큰 것, 한꺼번에 휩쓸 무리, 꿰뚫기 좋은 줄, 보스만 한 것
const POSTS := [[RANGE, 1.35], [Vector2(-3, 17.6), 1.0], [Vector2(3, 17.6), 1.0],
	[Vector2(-8.6, 16.9), 1.0], [Vector2(-10.3, 17.5), .9], [Vector2(-6.9, 17.5), .9], [Vector2(-9.6, 15.5), .9], [Vector2(-7.6, 15.5), .9],
	[Vector2(8.6, 14.2), .95], [Vector2(8.6, 15.9), .95], [Vector2(8.6, 17.6), .95], [Vector2(8.6, 19.3), .95], [Vector2(0, 23.6), 2.0]]
var yard := false
var score := {"sum": 0.0, "top": 0.0, "t0": 0.0, "last": -9.0, "n": 0} # 맞은 피해, 가장 센 한 방, 때리기 시작한 때, 마지막으로 때린 때
var gauge := {} # 시험(tests/power.gd)이 무엇으로 얼마나 때렸는지 잴 때만 채운다
func tally(x: float) -> void:
	if clock - score.last > 3: score = {"sum": 0.0, "top": 0.0, "t0": clock, "last": clock, "n": 0}
	score.sum += x
	score.top = maxf(score.top, x)
	score.last = clock
	score.n += 1
func dps() -> float: return score.sum / maxf(1, score.last - score.t0) # 초당 피해
func spar(dt: float) -> void: # 연습장 안. 모험 중인 것처럼 꾸며 놓고 한 틱만 돌린다. 얻는 것도 잃는 것도 없다
	if stop > 0:
		stop -= dt
		hero.glide(dt)
		return
	if slowmo > 0:
		slowmo -= dt
		dt *= .3
	v.run = {"tier": v.save.tier, "act": 0, "kind": "yard", "relics": [], "gold": 0, "kills": 0, "revived": true, "trophy": 0, "room": 0, "stone": 0, "mod": {}, "arm": hero.kind}
	live = true
	for e in events: e[0] -= dt
	var due := events.filter(func(e): return e[0] <= 0)
	events = events.filter(func(e): return e[0] > 0)
	for e in due: e[1].call()
	hero.tick(dt)
	hero.hp = hero.st.hp
	pet.tick(dt)
	for f in foes.duplicate(): f.tick(dt)
	tick_shots(dt, 1)
	magic(dt)
	live = false
	v.run = {}
func step_in(on: bool) -> void: # 연습장에 들어서거나 나간다
	yard = on
	hero.act = {}
	hero.cd = [0.0, 0.0]
	hero.ult = 100.0 if on else 0.0
	hero.charges = hero.max_charges()
	for k in hero.want: hero.want[k] = 0.0
	for l in [events, shots, falls, holes, gags, zones, hero.clones, hero.crew]: l.clear()
	stop = 0
	slowmo = 0
	pad.hold = false
	if on:
		score.last = -9.0
		goal = ""
const POND := [Vector2(-16.7, 14.4), Vector2(2.7, 4.2)] # realm.py의 POND와 같다
const RIDE := Vector2(16.7, 13.6) # 회전목마
const YARD := [["fountain", Vector2(0, 1.1), 1.9], ["carousel", RIDE, 2.2],
	["lamp", Vector2(-4.7, -2.7), .3], ["lamp", Vector2(4.7, -2.7), .3], ["lamp", Vector2(-4.7, 6.8), .3], ["lamp", Vector2(4.7, 6.8), .3],
	["big0_1", Vector2(-15.2, -7.4), .7], ["big0_0", Vector2(-17.6, -6.2), .7], ["bench", Vector2(-15.4, -4.6), .8], ["big0_2", Vector2(15.4, -7.4), .7], ["big0_1", Vector2(17.7, -6.4), .7],
	["big0_2", Vector2(-15.2, 2.2), .7], ["big0_0", Vector2(-17.7, 3.4), .7], ["bench", Vector2(-16.8, 8.6), .8], ["bench", Vector2(16.6, 17.2), .8], ["bench", Vector2(16, 3.6), .8], ["big0_2", Vector2(14.4, 1.4), .7], ["big0_1", Vector2(17.8, 1.9), .7],
	["big0_0", Vector2(-17.9, 21), .7], ["big0_1", Vector2(-15.6, 23.4), .7], ["big0_2", Vector2(-17.6, 26.6), .7], ["big0_0", Vector2(17.8, 9), .7], ["big0_1", Vector2(18, 20.6), .7], ["big0_2", Vector2(15.8, 23), .7], ["big0_0", Vector2(17.5, 26.4), .7],
	["arms", Vector2(-10.6, 11.9), .9], ["arms", Vector2(10.6, 11.9), .9], ["bags", Vector2(-11.6, 25.8), .9], ["bags", Vector2(11.6, 25.8), .9], ["bags", Vector2(-9.7, 26.2), .8]]
const FOLK := [["jelly", Vector2(3.4, 4.6), 0.0], ["mallow", Vector2(-10.6, -4.4), 1.4], ["choco", Vector2(11.4, -4.4), 2.3], ["pop", Vector2(-13.4, 5), 3.6], ["popping", Vector2(12.6, 7.6), 5.2]]
func shores() -> void: # 연못에는 못 들어간다
	for i in 7: rocks.append([POND[0] + Vector2(0, (i - 3) * .95), POND[1].x + .3 - absf(i - 3) * .32, ""])
var route: PackedVector2Array = []
var maze := AStarGrid2D.new()
func chart() -> void: # 건물과 강을 돌아가는 길을 찾을 지도. 마을에 올 때 한 번 그린다
	maze.region = Rect2i(-half * 2, half * 4)
	maze.cell_size = Vector2(.5, .5)
	maze.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	maze.update()
	maze.fill_solid_region(maze.region, false)
	for o in rocks:
		var c := Vector2i((o[0] * 2).round())
		var n := ceili((o[1] + .5) * 2)
		for x in range(-n, n + 1): for y in range(-n, n + 1):
			var k := c + Vector2i(x, y)
			if maze.region.has_point(k) and (Vector2(k) / 2).distance_to(o[0]) < o[1] + .5: maze.set_point_solid(k)
	for w in walls:
		var g: Rect2 = w.grow(.5)
		for x in range(ceili(g.position.x * 2), floori(g.end.x * 2) + 1): for y in range(ceili(g.position.y * 2), floori(g.end.y * 2) + 1):
			if maze.region.has_point(Vector2i(x, y)): maze.set_point_solid(Vector2i(x, y))
func path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var lim := func(q: Vector2) -> Vector2i: return Vector2i((q * 2).round()).clamp(maze.region.position, maze.region.end - Vector2i.ONE)
	var a: Vector2i = lim.call(from)
	if maze.is_point_solid(a): # 벽에 붙어 섰으면 가장 가까운 빈 칸에서 시작한다
		var best := 99.0
		var near := a
		for x in range(-3, 4): for y in range(-3, 4):
			var k := a + Vector2i(x, y)
			var d := (Vector2(k) / 2).distance_to(from)
			if maze.region.has_point(k) and not maze.is_point_solid(k) and d < best:
				best = d
				near = k
		a = near
	var l := maze.get_point_path(a, lim.call(to), true)
	l.append(to)
	return l
func door(id: String) -> Vector2: return PLACES[id].p + Vector2(0, 1.2) if PLACES.has(id) else Vector2(0, FIELD.position.y + (1.7 if id == "yard" else -2.2))
func stroll(dt: float) -> void: # 마을 걷기
	var own: Vector2 = pad.move
	if goal: # 누른 건물로 걸어간다
		goal_t -= dt
		if own.length() > .1 or goal_t < 0: goal = ""
		elif hero.p.distance_to(door(goal)) < .5:
			var id := goal
			goal = ""
			if PLACES.has(id): visited.emit(id)
			return
		else:
			if route.is_empty(): route = path(hero.p, door(goal))
			while route.size() > 1 and hero.p.distance_to(route[0]) < .5: route.remove_at(0)
			var d := route[0] - hero.p
			pad.move = d.normalized()
	hero.stroll(dt)
	pet.tick(dt)
	pad.move = own
	spot = ""
	for id in PLACES: if hero.p.distance_to(door(id)) < 2.4 and (spot == "" or hero.p.distance_to(door(id)) < hero.p.distance_to(door(spot))): spot = id
func use() -> void: if spot: visited.emit(spot)
func poke(q: Vector2) -> bool: # 화면에서 건물을 눌렀다
	var g := to_ground(q)
	for id in PLACES:
		var o: Dictionary = PLACES[id]
		if not Rect2(o.p.x - o.w, o.p.y - o.h - .8, o.w * 2, o.h + 2.6).has_point(g): continue
		if spot == id: visited.emit(id)
		else:
			goal = id
			goal_t = 14.0
			route.clear()
			sfx.play("tap")
		return true
	if not yard and FIELD.grow(1).has_point(g): return walk_to("yard")
	return false
func walk_to(id: String) -> bool:
	goal = id
	goal_t = 14.0
	route.clear()
	sfx.play("tap")
	return true

func open_gates() -> void:
	if gates: return
	if v.run.phase != "camp": sfx.play("gate", 1.2)
	var ks := Run.doors(v.run, v.rng)
	frame() # 배율과 화면이 지금 것이어야 한다
	var at := spots(ks.size())
	for i in ks.size():
		gates.append([ks[i], at[i], clock])
		pots = pots.filter(func(o): return o[0].distance_to(at[i]) > 1.9)
		fx.puff(at[i], Color.WHITE, 12, 1.4)
		fx.add({"k": "pillar", "p": at[i], "c": Hud.DOOR.get(ks[i], Color("6ab0ff")).lightened(.25), "t": .9})
		fx.ring(at[i], 2.6, Color("ffe9b0"), .45)
func spots(n: int) -> Array: # 문이 솟을 자리. 지금 보이는 화면 안, 주인공 앞쪽에 나란히 선다. 문을 찾아 걸어 다니지 않게
	var view := get_viewport().get_visible_rect().size / kl / Art.U
	var slim := view.x < view.y
	var eye := gaze(hero.p)
	var px := 1 / kl / Art.U
	var lo := eye - view / 2 + Vector2(3.2, (300 if slim else 150) * px + 3.6) # 위쪽 계기판과 문 이름표만큼 비운다
	var hi := eye + view / 2 - Vector2(3.2, 8.0 if slim else 4.5) # 아래쪽은 단추 자리
	var map := eye + Vector2(view.x / 2 - 210 * px, -view.y / 2 + (340 if slim else 330) * px + 3) # 미니맵에 가리지 않게
	var thumb := eye + view / 2 - Vector2(450, 380 + (60 if slim else 0)) * px # 손가락 단추가 모인 오른쪽 아래
	var l := []
	for loose in [0.0, 1.0]: # 좁은 구석이라 자리가 없으면 조금 너그럽게 다시 찾는다
		var best := {}
		for y in range(ceili(lo.y - loose * 2), floori(hi.y + loose * 2) + 1): for x in range(ceili(lo.x - loose), floori(hi.x + loose) + 1):
			var q := Vector2(x, y)
			if plan.deep(q) < 1.5 - loose * .5 or plan.free and not plan.free[plan.cell(q)]: continue
			if q.distance_to(hero.p) < 3.6 - loose * .8 or thing and absf(x) < 4.5 and y > -6 and y < 7: continue # 좌판과 그 앞길은 비운다
			if rocks.any(func(o): return o[0].distance_to(q) < o[1] + 1.8 - loose) or toys.list.any(func(o): return o.p.distance_to(q) < 2.6 - loose): continue
			best[Vector2i(x, y)] = absf(x - hero.p.x) * .5 + absf(y - hero.p.y + 5) + (4.0 if y > hero.p.y - 1 else 0.0) + (0.0 if plan.clear(hero.p, q) else 5.0) + (6.0 if q.x > map.x and q.y < map.y else 0.0) + (14.0 if (touch or slim) and q.x > thumb.x and q.y > thumb.y else 0.0)
		var top := INF
		for k in best:
			if n == 1:
				if best[k] < top:
					top = best[k]
					l = [Vector2(k)]
				continue
			for g in [8, 10, 7, 6] if loose == 0 else [8, 6, 5, 4, 3, 0]: for dy in [0, -1, 1, -2, 2, -4, 4] if loose == 0 else [0, -2, 2, -4, 4, -6, 6, 8]: # 왼쪽 문에서 오른쪽 문까지
				if g * g + dy * dy < 30: continue
				var e: Vector2i = k + Vector2i(g, dy)
				if not best.has(e): continue
				var s: float = best[k] + best[e] + absi(dy) * .8 + absi(g - (8 if slim and not thing else 10)) * .9
				if s < top:
					top = s
					l = [Vector2(k), Vector2(e)]
		if l: return l
	for i in n: l.append(plan.top(plan.out + (0.0 if n == 1 else (i * 2 - 1) * minf(plan.gap, 4.5)))) # 설 자리가 없으면 벽에
	return l

func spawn(id: String, q: Vector2, elite := false) -> Foe:
	var f := Foe.new()
	add_child(f)
	f.setup(self, id, q, elite)
	foes.append(f)
	return f

const EV := {"fairy": "ev_fairy", "oven": "ev_oven", "twins": "ev_twins", "trader": "ev_trader", "cake": "ev_cake", "duel": "waffle_0", "lost": "jelly_0",
	"peddler": "ev_peddler", "coin": "ev_coin", "well": "ev_well", "statue": "ev_statue", "brood": "ev_brood", "library": "ev_library", "melter": "ev_melter"}
func duel(n: int, win: bool) -> void: # 만남이 싸움으로 바뀐다
	gates.clear()
	locked = false # 이기면 열린다
	prize = win
	for i in n:
		var f := spawn(Run.elite(D.ACT[place], v.run, v.rng), Vector2((i * 2 - n + 1) * 4.0, -half.y * .55), true)
		f.top *= .7
		f.hp = f.top
	live = true
	rest = .35
	sfx.play("roar", 1.3)

func ticking(dt: float) -> void: # 시간이 흐르는 방들
	if not live: return
	if v.run.kind == "trap":
		roll_t -= dt
		if roll_t <= 0:
			roll_t = maxf(1.5, 2.5 - .2 * v.run.act)
			bowl()
	if timer <= 0: return
	timer -= dt
	if v.run.kind == "hold":
		if timer > 0: # 다 잡아도 끝나지 않는다
			if waves.is_empty(): waves = Run.waves(v.run, v.rng)
			return
		waves.clear()
		fx.disc(hero.p, 14, Color("fff4c0"), .5)
		for f in foes.duplicate(): kill(f, true)
	elif v.run.kind == "rush":
		if timer > 0:
			if waves.is_empty(): waves = Run.waves(v.run, v.rng)
			return
		waves.clear()
		fx.text(hero.p, "시간 끝!", Color("b8c0d8"), 60, 3.0)
		for f in foes.duplicate(): # 남은 것은 배를 두드리며 돌아간다
			fx.puff(f.p, Color.WHITE, 5, .7)
			calm(f)
			foes.erase(f)
			f.queue_free()
		sfx.play("fall", 1.5)
	elif thief:
		if timer > 0: return
		if is_instance_valid(thief) and not thief.dead:
			fx.puff(thief.p, Color.WHITE, 12, 1.2)
			fx.text(thief.p, "도망쳤다!", Color("ffd23f"), 48, 2.4)
			calm(thief)
			foes.erase(thief)
			thief.queue_free()
			sfx.play("fall", 1.5)
		thief = null
func bowl() -> void: # 커다란 사탕이 방을 가로질러 굴러온다
	for i in 1 + int(v.run.act > 0) + int(randf() < .5):
		var up := randf() < .4
		var k := 1 if randf() < .5 else -1
		var at := hero.p if i == 0 else Vector2(randf_range(-half.x + 2, half.x - 2), randf_range(-half.y + 2, half.y - 2))
		var q := Vector2(clampf(at.x, -half.x + 1.2, half.x - 1.2), -half.y * k) if up else Vector2(-half.x * k, clampf(at.y, -half.y + 1.4, half.y - 1.2))
		var d := Vector2(0, k) if up else Vector2(k, 0)
		zone({"p": q, "line": half.y * 2 if up else half.x * 2, "w": 2.1, "dir": d, "t": 1.15 + i * .25, "dmg": 0.0, "roll": 12.0 * D.dmg(v.run)})

var nests := 0
var eaten := 0         # 빨리 먹기 대회에서 먹어 치운 수
func next_wave() -> void:
	for e in waves.pop_front():
		var q := Vector2(0, -half.y * .45)
		if e[0] == "nest": # 둥지는 흩어 놓는다
			nests += 1
			var far := -1.0
			for i in 24: # 주인공과 다른 둥지에서 먼 자리
				var c := room_for(2.6)
				var d := c.distance_to(hero.p)
				for f in foes: if f.kind == "nest": d = minf(d, c.distance_to(f.p))
				if d > far:
					far = d
					q = c
		elif not D.BOSS.has(e[0]):
			for i in 16:
				q = room_for(1.2)
				var d := q.distance_to(hero.p)
				if d > 7 and d < 18: break # 넓은 방에서 찾아다니지 않게 멀지 않은 곳에서 나온다
		var f := spawn(e[0], q, e[1])
		if e[0] == "smore" and not e[1]: # 늘 둘이서 다닌다
			var g := spawn("smore", fit(q + Vector2(2.5, 0), .6))
			f.trick.pal = g
			g.trick.pal = f
		elif not e[1] and f.kind not in ["nest", "thief"] and not f.boss and v.run.kind not in ["horde", "rush"] and v.run.room + v.run.act > 0 and randf() < D.DYE_ODDS: f.paint(D.DYE.keys()[randi() % D.DYE.size()])
		tell(f)
func tell(f: Foe) -> void: # 처음 보는 적의 버릇을 알려 준다
	if not D.TIP.has(f.id): return
	if f.id in D.CHIEF: later(.75, func(): if is_instance_valid(f) and not f.dead: fx.text(f.p, "정예 · " + D.FOE[f.id][0], Color("ffe070"), 52, 4.0))
	var key := "foe_" + f.id
	if int(v.save.n.get(key, 0)) >= 2 or hint[1] > 0: return
	v.count(key)
	hint = [D.TIP[f.id] if f.id not in D.CHIEF else "%s: %s" % [D.FOE[f.id][0], D.TIP[f.id]], 3.8]

# ---------- 자리 ----------
func room_for(r: float) -> Vector2: # 벽과 연못에서 r만큼 떨어진 아무 자리
	var q := Vector2.ZERO
	for i in 20:
		q = Vector2(randf_range(-half.x, half.x), randf_range(-half.y, half.y))
		if plan.deep(q) >= r: break
	return fit(q, r)
func fit(q: Vector2, r: float) -> Vector2:
	for i in 2:
		for o in rocks:
			var d: Vector2 = q - o[0]
			if d.length() < o[1] + r: q = o[0] + (d.normalized() if d.length() > .01 else Vector2.RIGHT) * (o[1] + r)
		if plan.pits.is_empty(): break
		q = plan.hold(plan.shove(q, r), r)
	for w in walls + walls: # 한 벽이 다른 벽 속으로 밀어 넣을 수 있어 두 번 본다
		var b := w.grow(r)
		if not b.has_point(q): continue
		var l := [q.x - b.position.x, b.end.x - q.x, q.y - b.position.y, b.end.y - q.y]
		match l.find(l.min()):
			0: q.x = b.position.x
			1: q.x = b.end.x
			2: q.y = b.position.y
			3: q.y = b.end.y
	return plan.hold(q, r)
func blocked(q: Vector2, r: float) -> bool: return plan.wet(q, r) and r > 0 or rocks.any(func(o): return q.distance_to(o[0]) < o[1] + r)

# 카메라가 때린 쪽으로 튀었다 돌아온다
func kick(d: Vector2, _z := 0.0) -> void:
	if fx.can_shake: jab = (jab + d).limit_length(1.0)
func buzz(ms: int) -> void: # 휴대폰 진동
	if touch and fx.can_shake: Input.vibrate_handheld(ms)
func token(f: Foe) -> bool: # 한꺼번에 공격할 수 있는 수를 묶어 피할 틈을 준다
	var n := 0
	if tight_ and f.kind not in ["melee", "swarm", "split", "bomb"]: return false
	if f.kind not in Foe.NEAR: # 넓은 예고는 화면을 뒤덮지 않게 더 적게
		for g in foes: if g != f and g.mode == "wind" and g.kind not in Foe.NEAR: n += 1
		return n < 3 + D.TOKEN + int(v.run.act > 0) + int(v.run.tier >= 4)
	for g in foes: if g != f and g.mode == "wind" and g.kind in Foe.NEAR: n += 1
	return n < 5 + D.TOKEN + v.run.act + int(v.run.tier >= 4) + 4 * int(v.run.kind == "horde")

func gaps() -> int: # 주인공 둘레의 24자리 가운데 곧 맞지 않을 자리의 수
	var l := zones.filter(func(o): return o.dmg > 0 or o.get("w", 0.0) > 1)
	var n := 0
	for i in 24:
		var q := hero.p + Vector2.from_angle(i * TAU / 12) * (2.2 if i < 12 else 4.0)
		if plan.deep(q) < 0: continue
		if not l.any(func(o): return inside(o, q, hero.r)): n += 1
	return n

func nudge(q: Vector2, r: float) -> void: # 공격이 장치에 닿았다
	rigs.poke(q, r)
	toys.poke(q, r)
func smash(q: Vector2, r: float) -> void: # 병과 상자를 부순다
	for o in pots.duplicate():
		if o[0].distance_to(q) > r + .5: continue
		pots.erase(o)
		fx.burst(o[0], Color("ff5a7a") if o[1] == "jar0" else Color("c88a50") if o[1] == "box" else Color("8ad0f0"), 22, 8, .6)
		fx.puff(o[0], Color.WHITE, 5)
		sfx.play("crack", randf_range(.9, 1.2))

func later(t: float, f: Callable) -> void: events.append([t, f])
func freeze(t: float) -> void: stop = maxf(stop, t)

# ---------- 피해 ----------
# o: arc dir push skill main(기본 공격) sec(딸린 효과) stun slow ice mute dot ult
func strike(q: Vector2, r: float, m: float, o := {}) -> int:
	var n := 0
	nudge(q + o.dir * r * .5 if o.has("arc") else q, r * (.5 if o.has("arc") else 1.0))
	smash(q + o.dir * r * .5 if o.has("arc") else q, r * (.6 if o.has("arc") else 1.0))
	for f in foes.duplicate():
		if f.gone(): continue
		var d: Vector2 = f.nearest(q) - q
		if d.length() > r + f.r: continue
		if o.has("arc") and d.length() > f.r + .6 and absf(o.dir.angle_to(d)) > o.arc / 2 + f.r / maxf(d.length(), .1): continue
		hurt(f, m, o, d.normalized() if d.length() > .1 else hero.face)
		n += 1
	return n

func strike_line(q: Vector2, d: Vector2, l: float, w: float, m: float, o := {}) -> int:
	var n := 0
	for g in toys.list: if (g.p - q).dot(d) > 0 and (g.p - q).dot(d) < l and absf((g.p - q).cross(d)) < w / 2 + .6: toys.poke(g.p, 0)
	for g in rigs.list: if (g[0] - q).dot(d) > 0 and (g[0] - q).dot(d) < l and absf((g[0] - q).cross(d)) < w / 2 + .8: nudge(g[0], 0)
	for f in foes.duplicate():
		if f.gone(): continue
		var e: Vector2 = f.p - q
		var u := e.dot(d)
		if u < -f.r or u > l + f.r or absf(e.cross(d)) > w / 2 + f.r: continue
		hurt(f, m, o, d)
		n += 1
	return n

static func jam(f: Foe) -> Color: return Color(Foe.JAM[f.id])
func hurt(f: Foe, m: float, o := {}, d := Vector2.ZERO) -> void:
	if f.gone(): return
	if f.turn_t > 0 or f.due(): # 모습을 바꾸는 보스에게는 통하지 않는다
		if not o.get("dot") and not o.get("mute") and randf() < .25: fx.text(f.p, "팅!", Color("ffe070"), 30, 2.4)
		return
	var st := hero.st
	var x: float = st.atk * D.HAND[hero.kind] * m * randf_range(.92, 1.08)
	if hero.boost > 0: x *= 1.6
	if hero.mad > 0: x *= 1.5
	if hero.jam > 0 and (o.get("main") or o.get("jam")): x *= 1.4
	if hero.fx("combo"): x *= 1.0 + minf(.5, .02 * hero.stack)
	if hero.fx("first") and f.hp >= f.top: x *= 1.8
	if o.get("skill"): x *= 1.0 + st.skill / 100.0
	if hero.fx("giant") and (f.boss or f.elite): x *= 1.35
	if hero.fx("midas"): x *= 1.0 + minf(.5, v.run.gold / 400.0 * .5)
	if hero.fx("gamble"): x *= randf_range(.6, 2.2)
	x *= 1.0 + st.all / 100.0
	if opening > 0: x *= 1.6
	if hero.fx("hoard"): x *= 1.0 + minf(.6, .02 * v.run.relics.size())
	if hero.fx("trophy"): x *= 1.0 + minf(.8, .04 * v.run.get("trophy", 0))
	x *= Quirk.power(self, f, o)
	if hero.fx("crusher") and hero.crush <= 0 and o.get("main") and not o.get("sec"): # 호두까기
		hero.crush = 8.0
		x *= 4
		fx.disc(f.p, 2.2, Color("ffe070"), .25)
		fx.text(f.p, "쾅!", Color("ffe070"), 54, 2.6)
		fx.jolt(.4)
		sfx.play("punch", .7)
	if hero.fx("berserk") and hero.hp < st.hp * .4: x *= 2
	var crit: bool = not o.get("dot") and (randf() * 100 < st.crit or hero.sneak > 0 and o.get("main", false))
	if crit: x *= 1.0 + st.critd / 100.0
	if f.shield > 0:
		f.shield -= x
		x *= .25
	if f.guard < 1:
		x *= f.guard
		if not o.get("dot") and not o.get("mute") and randf() < .4: fx.text(f.p, "팅!", Color("d0ecff"), 30, 2.0)
	elif f.guard > 1: x *= f.guard
	if f.boss and f.floor_() > 0 and f.hp - x <= f.floor_(): # 아무리 세게 때려도 다음 모습을 건너뛰지 못한다
		x = maxf(0, f.hp - f.floor_())
		f.stun = 0
		f.slow = 0
	if gauge: gauge["ult" if o.get("ult") else "skill" if o.get("skill") else "etc" if o.get("sec") or o.get("dot") else "main"] += clampf(x, 0, f.hp) / st.atk
	f.hp -= x
	if f.boss and f.floor_() > 0 and f.hp - f.floor_() < .01: f.hp = f.floor_()
	if f == thief and randf() < .5: put({"gold": roundi(randf_range(2, 5) * D.rich(v.run))}, f.p, 2.0) # 맞을 때마다 금화를 흘린다
	f.last_d = d
	f.last_m = x / f.top
	f.struck()
	fx.num(f.get_instance_id(), f.p, x, crit, Color("ffd23f") if crit else Color("ffa860") if o.get("dot") else Color.WHITE if not o.get("skill") else Color("a8ecff"), 1.6 + f.r * 1.6)
	if not o.get("mute"):
		fx.burst(f.p, jam(f), 9 if crit else 4, 7, .9)
		fx.hit(f.p - d * f.r * .5, d.angle() + randf_range(-.25, .25), Color.WHITE if not crit else Color("ffe070"), (.8 if not crit else 1.25) * (1.3 if f.boss else 1.0), .6 + f.r * .5)
		if crit: kick(d * .25, .03)
		if crit or randf() < .3: fx.splat(f.p + d * randf_range(.5, 1.6), Color(jam(f).lerp(Color("fff0e0"), .5), .3), randf_range(.7, 1.0))
		sfx.play("crit" if crit else "hit", randf_range(.9, 1.1))
	if not f.boss:
		f.push += d * float(o.get("push", 2.0)) * (3.5 if f.id == "teddy" else 1.0) / (1.0 + f.r * (1.5 if f.elite else .6))
		if o.has("stun") and not f.elite:
			f.stun = maxf(f.stun, o.stun)
			calm(f)
			if f.mode == "wind": f.rest(.3)
		elif not f.elite and f.r < .75 and o.get("main") and f.mode != "dash": # 가벼운 적은 맞으면 끊긴다. 준비 동작은 마지막 타격만 끊는다
			if f.mode != "wind" or float(o.get("push", 0)) > hero_push() * 1.5:
				f.stun = maxf(f.stun, .2)
				if f.mode == "wind":
					calm(f)
					f.rest(.35)
	if o.has("slow"): f.slow = maxf(f.slow, o.slow)
	if not o.get("dot") and not o.get("ult"): hero.charge((1.1 if o.get("main") else .35) * (1.6 if hero.fx("ult") else 1.0))
	if o.get("main") or o.get("skill"):
		if hero.fx("burn"): f.burn = 3.0
		if hero.fx("frost"):
			f.slow = 1.5
			f.ice += 1
	f.ice += o.get("ice", 0)
	if f.ice >= 6 or (o.get("ice", 0) >= 3 and not f.boss):
		f.ice = 0
		if f.boss: f.slow = 2.5
		else: f.chill()
		fx.burst(f.p, Color("bfeeff"), 10, 6)
	if o.get("main") and hero.fx("double") and randf() < .25 and hero.wake("double"):
		var twin := f.get_instance_id()
		later(.09, func(): if is_instance_id_valid(twin): hurt(instance_from_id(twin), m, {"sec": true}, d))
	if not o.get("sec") and not o.get("dot"):
		hits += 1
		Quirk.hit(self, f, o, crit)
		if hero.fx("chain") and hits % 5 == 0 and hero.wake("chain"): chain(f)
		if hero.fx("pulse") and hits % 12 == 0 and hero.wake("pulse"): # 북소리
			fx.ring(hero.p, 5.2, Color("ffd860"), .4)
			fx.disc(hero.p, 5.0, Color(1, .9, .5, .5), .25)
			sfx.play("slam", 1.5)
			strike(hero.p, 5.2, 2.4, {"sec": true, "mute": true, "push": 7})
		if crit and hero.fx("critarrow") and o.get("main") and hero.wake("critarrow"):
			var who := f.get_instance_id() # 그사이 죽어 사라질 수 있다
			for i in 3: later(.05 + i * .05, func(): if is_instance_id_valid(who): hero.arrow((instance_from_id(who).p - hero.p).normalized().rotated((i - 1) * .2), .5, {"pierce": 1, "sec": true}))
		if crit and hero.fx("critboom") and hero.wake("critboom"):
			fx.disc(f.p, 2.6, Color("b8f0ff"), .3)
			fx.candy(f.p, 8, 7)
			strike(f.p, 2.6, .62, {"sec": true, "mute": true})
	if hero.fx("execute") and not f.boss and not f.elite and f.hp > 0 and f.hp < f.top * .25 and hero.wake("execute"):
		f.hp = 0
		fx.text(f.p, "싹둑!", Color("ff90c0"), 40, 2.4)
	if f.hp <= 0: kill(f)

func hero_push() -> float: return D.WEAPON[hero.kind].push
func closest(q: Vector2, reach: float) -> Foe:
	var best: Foe = null
	for f in foes:
		if f.gone() or f.p.distance_to(q) > reach: continue
		if not best or f.p.distance_to(q) < best.p.distance_to(q): best = f
	return best

func chain(f: Foe) -> void:
	var at := f.p
	var seen := [f]
	for i in 4:
		var best: Foe = null
		for g in foes:
			if g.gone() or g in seen or g.p.distance_to(at) > 7: continue
			if not best or g.p.distance_to(at) < best.p.distance_to(at): best = g
		if not best: break
		fx.link(at, best.p, Color("ffe850"))
		at = best.p
		seen.append(best)
	sfx.play("bolt", 1.3)
	for g in seen: hurt(g, .85, {"sec": true, "mute": true})

func kill(f: Foe, own := false) -> void: # own: 스스로 터짐
	if f.dead: return
	f.dead = true
	foes.erase(f)
	calm(f, own)
	if f.kind == "split" and not f.kid and not own: # 찰떡은 둘로 갈라진다
		for i in 2:
			var g := spawn(f.id, fit(f.p + Vector2(i * 2 - 1, .3) * .9, .4))
			g.halve(f)
	if not own or f.id == "teddy": shatter(f)
	v.run.kills += 1
	var c := jam(f)
	for i in (8 if f.boss else 1): fx.splat(f.p + Vector2.from_angle(randf() * TAU) * randf() * f.r * (2.5 if f.boss else .6), Color(c.lerp(Color("fff0e0"), .5), .38), randf_range(1.0, 1.4) * (1.5 if f.elite else 1.0))
	drop_body(f)
	fx.burst(f.p, c, 40 if f.boss else 26 if f.elite else 12, 12 if f.boss else 8, .8, 3)
	fx.candy(f.p, 60 if f.boss else 20 if f.elite else 5, 10)
	if not f.boss and live and foes.is_empty() and waves.is_empty(): # 방의 마지막 적
		slowmo = .55
		kick(f.last_d * .8, .1)
		sfx.play("thud", .7)
	sfx.play("die", randf_range(.9, 1.15))
	if "volatile" in f.elite: zone({"p": f.p, "r": 3.4, "t": .9, "dmg": f.dmg, "boom": true})
	if not own:
		taken.emit("xp", f.p - Vector2(0, .5), Color("7ac8ff"), "", 12 if f.boss else 5 if f.elite else 1 + randi() % 2)
		v.learn(roundi((D.XP.boss if f.boss else D.XP.elite if f.elite else D.XP.mob) * D.lesson(v.run.tier)))
		if f.boss or f.elite: v.run.trophy = int(v.run.get("trophy", 0)) + 1
	if f.elite and not own:
		v.count("elites")
		if f.id in D.CHIEF: v.count("e_" + f.id)
	if f == thief and not own: v.count("thieves")
	if v.run.kind == "rush" and not own and live and timer > 0:
		eaten += 1
		if eaten >= D.RUSH_N: # 다 먹어 치웠다
			timer = 0
			prize = true
			waves.clear()
			fx.text(hero.p, "우승!", Color("ffe070"), 72, 3.0)
			fx.candy(hero.p, 60, 14)
			sfx.play("jackpot")
			later(.05, func(): for g in foes.duplicate(): kill(g, true))
	if not own:
		hero.feed(hero.st.heal + hero.st.hp * (hero.st.kill / 100.0 + (D.FEAST if hero.fx("feast") else 0.0)))
		hero.stack += 1
		Quirk.kill(self, f)
		if hero.fx("plate") and hero.stack % 12 == 0 and hero.plates < 3 and hero.wake("plate"):
			hero.plates += 1
			fx.text(hero.p, "방패 +1", Color("ffe0a0"), 40, 2.4)
			fx.ring(hero.p, 2.2, Color("ffe0a0"), .4)
			sfx.play("crack", 1.6)
		if hero.fx("goldkill") and randf() < .15 and hero.wake("goldkill"):
			for i in 4: put({"gold": roundi(randf_range(4, 8) * D.rich(v.run))}, f.p, 3)
			sfx.play("coin", 1.3)
		if hero.fx("popkill") and hero.wake("popkill"):
			var g := f.p
			later(.08, func():
				fx.disc(g, 2.4, Color("fff0b0"), .28)
				fx.burst(g, Color("fffbe0"), 10, 9)
				sfx.play("crack", 1.5)
				strike(g, 2.4, .9, {"sec": true, "mute": true, "push": 3}))
		if hero.fx("reset"): for i in 2: hero.cd[i] = maxf(0, hero.cd[i] - 1)
		if hero.fx("souls") and hero.wake("souls"): shot({"p": f.p, "v": Vector2.from_angle(randf() * TAU) * 12, "r": .5, "m": 1.6, "life": 2.5, "mesh": "soul", "homing": 9.0, "pierce": 1, "sec": true})
	if f.kind == "nest":
		fx.disc(f.p, 3.0, Color("fff0b0"), .4)
		fx.candy(f.p, 40, 12)
		fx.jolt(.6)
		sfx.play("boom", 1.3)
		fx.text(f.p, "둥지가 무너졌다!", Color("ffe070"), 40, 3.4)
	spill(f)
	f.queue_free()
	if f.boss:
		for g in foes.duplicate(): kill(g, true)
		for s in shots.duplicate(): if s.has("dmg"): s.life = 0
		live = false
		waves.clear()
		hero.safe = 99
		slowmo = 1.6
		fx.jolt(1.2)
		sfx.play("roar", .7)
		var q := f.p
		boss_dead.emit()
		kick(f.last_d, .12)
		buzz(200)
		for i in 8: later(.2 + i * .15, func(): # 여기저기 터지다가 사탕이 쏟아진다
			var o := q + Vector2.from_angle(randf() * TAU) * randf() * 1.8
			fx.disc(o, 1.6, Color("fff0b0"), .25)
			fx.candy(o, 15, 9)
			fx.jolt(.25)
			sfx.play("crack", .7 + i * .08))
		later(1.45, func():
			fx.disc(q, 9, Color("fff4c0"), .7)
			fx.ring(q, 12, Color("ff90b8"), .8)
			fx.candy(q, 120, 17)
			fx.jolt(1.0)
			sfx.play("boom", .8))
		later(2.7, func(): boss_down.emit())

func shatter(f: Foe) -> void: # 쓰러지며 남기는 것
	var m: float = {"ice": 1.7, "teddy": 2.2}.get(f.id, 2.0 if f.dye == "burst" else 0.0)
	if m: zone({"p": f.p, "r": m, "t": .9, "dmg": f.dmg * .7, "boom": true, "by": f.id}) # 탄이 튀지 않고, 그 자리가 붉어졌다가 터진다
	if f.dye == "sticky": goo.append([f.p, 1.9, 6.0, Color("ffd070")])
	if f.dye == "gold" and v.run:
		for i in 6: put({"gold": roundi(randf_range(5, 9) * D.rich(v.run))}, f.p, 3)
		fx.text(f.p, "반짝!", Color("ffd23f"), 40, 2.4)
		sfx.play("coin", 1.3)
func drop_body(f: Foe) -> void: # 맞은 쪽으로 빙글빙글 날아가다 펑
	if f.boss or f.kind == "nest": return
	var d := f.last_d if f.last_d.length() > .1 else -f.face
	bodies.append({"id": f.id, "p": f.p, "v": d * 9.0 / (.6 + f.r), "h": .2, "vh": 6.0, "t": 0.0, "rot": 0.0, "flip": f.left, "z": f.big, "c": jam(f)})
	if bodies.size() > 24: bodies.pop_front()
func tick_bodies(dt: float) -> void:
	for o in bodies.duplicate():
		o.t += dt
		o.vh -= dt * 26
		o.h = maxf(0, o.h + o.vh * dt)
		o.p = fit(o.p + o.v * dt, .4)
		o.rot += dt * 13 * (1 if o.v.x > 0 else -1)
		if o.t > .5:
			fx.pop(o.p, .9 + o.z * .5, o.c, .3, .4)
			fx.burst(o.p, o.c, 6, 6, .5, 2, .45)
			bodies.erase(o)

func magic(dt: float) -> void: # 별똥별과 블랙홀
	Own.step(self, dt)
	for o in falls.duplicate():
		o[1] -= dt
		if o[1] > 0: continue
		falls.erase(o)
		fx.disc(o[0], 2.8, Color("ffd060"), .35)
		fx.candy(o[0], 20, 10)
		fx.jolt(.25)
		sfx.play("boom", 1.4)
		strike(o[0], 2.8, 3.2, {"sec": true, "push": 6})
	for o in holes.duplicate():
		o[1] -= dt
		o[2] -= dt
		for f in foes:
			var d: Vector2 = o[0] - f.p
			if not f.gone() and not f.boss and f.kind != "nest" and d.length() < 6 and d.length() > .4: f.p += d.normalized() * minf(d.length(), dt * (11.0 - d.length()))
		if o[2] <= 0:
			o[2] = .2
			strike(o[0], 3.0, .5, {"sec": true, "mute": true, "push": 0})
		if o[1] <= 0:
			holes.erase(o)
			fx.disc(o[0], 3.4, Color("c080ff"), .3)
			strike(o[0], 3.4, 1.8, {"sec": true, "push": 9})

func fall() -> void:
	slowmo = 1.2
	live = false
	sfx.play("fall")
	falling.emit()
	later(1.0, func(): died.emit())

# ---------- 전리품 ----------
func grow() -> void: # 펫의 단계가 올랐다
	fx.text(pet.p, "성장!", Color("b8f0a8"), 40, 1.6)
	fx.candy(pet.p, 24, 8)
	fx.ring(pet.p, 2.4, Color("b8f0a8"), .5)
	sfx.play("legend", 1.3)
	hero.refresh()
	pet.set_up()

func spill(f: Foe) -> void:
	var g: float = D.rich(v.run) * (1.0 + hero.st.gold / 100.0)
	if f.boss:
		for i in 18: put({"gold": roundi(randf_range(10, 16) * g)}, f.p, 6)
		for i in D.BOSS_DROP: put({"it": v.drop("boss")}, f.p, 5)
		pebbles(D.stones("boss", v.run), f.p, 5)
	elif f.id == "thief":
		for i in 12: put({"gold": roundi(randf_range(7, 12) * g)}, f.p, 4)
		put({"it": v.drop("chest")}, f.p, 3)
		pebbles(D.stones("chest", v.run), f.p, 3)
		fx.text(f.p, "잡았다!", Color("ffd23f"), 60, 2.6)
		fx.candy(f.p, 40, 12)
		sfx.play("rare")
		thief = null
		timer = 0
	elif f.elite:
		for i in 7: put({"gold": roundi(randf_range(6, 10) * g)}, f.p, 4)
		pebbles(D.stones("elite", v.run), f.p, 3)
		if randf() < D.ELITE_DROP * D.drops_up(v.run.tier): put({"it": v.drop("elite", f.id)}, f.p, 3)
	else:
		if randf() < .75: put({"gold": roundi(randf_range(2, 5) * g)}, f.p, 2.5) # 골드는 몬스터에게서만 나온다
		if randf() < D.MOB_DROP * D.drops_up(v.run.tier): put({"it": v.drop("mob")}, f.p, 2.5)

func pebbles(n: int, q: Vector2, wide: float) -> void: # 강화석을 몇 덩이로 나눠 떨군다
	var m := mini(n, 6)
	for i in m: put({"stone": n / m + int(i < n % m)}, q, wide)
func put(o: Dictionary, q: Vector2, wide: float) -> void:
	o.p = q
	o.to = fit(q + Vector2.from_angle(randf() * TAU) * randf_range(.6, wide), .6)
	o.t = 0.0
	o.at = q
	o.h = 0.0
	if o.has("gold"): # 많은 골드는 더미나 주머니로
		var n: float = o.gold / maxf(.1, D.rich(v.run) * (1.0 + hero.st.gold / 100.0))
		o.heap = 0 if n < 5.5 else 1 if n < 9.5 else 2 if n < 13 else 3
	if o.has("it"):
		var r: int = o.it.r
		var c: Color = D.tint(o.it)
		var e := r - 1
		if r >= 4: # 유적 등급부터는 온 세상이 잠깐 멈춘다
			if showy and live and (foes or shots or zones): # 싸우는 중이면 다 보여 줄 때까지 멈춘다. 대시를 누르면 바로 이어진다
				hush = maxf(hush, 1.0 + .2 * (r - 4))
				hero.want.erase("dash")
			else: slowmo = maxf(slowmo, .5 + .15 * e)
			fx.ring(q, 7 + e, c, .9)
			fx.ring(q, 4 + e, Color.WHITE, .6)
			fx.disc(q, 5, c, .5)
			fx.burst(q, c, 40, 14, 1, 3, 1.0)
			fx.candy(q, 20 * (e - 2), 13)
			fx.jolt(.4 + .15 * e)
			buzz(60 * e)
			sfx.play(["legend", "unique", "mythic", "mythic", "mythic", "mythic"][r - 4], [1.0, 1.0, 1.0, .85, .75, .62][r - 4])
			jackpot.emit(o.it)
		elif r == 3: # 고대: 멈추지는 않지만 반짝 터진다
			sfx.play("legend", 1.5)
			fx.ring(q, 5, c, .6)
			fx.burst(q, c, 22, 10)
			fx.candy(q, 14, 9)
		elif r == 2:
			sfx.play("rare")
			fx.ring(q, 3, c, .5)
		elif r == 1: sfx.play("pick", 1.3)
	drops.append(o)

func hue(o: Dictionary) -> Color: return D.tint(o.it) if o.has("it") else Color("ffd84a") if o.has("gold") else Color("8ad0ff") if o.has("stone") else Color("ff9aa4")
func touch_down(o: Dictionary) -> void: # 땅에 닿는 순간
	o.down = o.t
	if o.has("it"):
		fx.ring(o.to, .9 + .22 * o.it.r, Color(hue(o), .9), .28)
		fx.burst(o.to, hue(o), 4 + o.it.r * 2, 4, .1, 2, .4)
		fx.puff(o.to, Color(DUST[place], .6), 3, .5)
		sfx.play("thud", 1.5)
	elif o.get("heap", 0) > 0 or randf() < .4: fx.burst(o.to, hue(o), 2 + int(o.get("heap", 0)), 3, .1, 1, .3)
func gather(o: Dictionary) -> void:
	if o.has("gold"):
		v.run.gold += o.gold
		taken.emit("gold", o.at, Color("ffd84a"), "", o.get("heap", 0) + 1)
		if not fx.slim: fx.coin(hero.p, o.gold) # 좁은 화면에서는 지갑 밑에만 뜬다
		sfx.play("coin", randf_range(.95, 1.1))
	elif o.has("stone"):
		v.run.stone += o.stone
		taken.emit("stone", o.at, Color("8ad0ff"), "stone", mini(o.stone, 3))
		if not fx.slim: fx.text(hero.p, "강화석 +%d" % o.stone, Color("8ad0ff"), 26, 2.1)
		sfx.play("crack", 1.9)
	elif o.has("snack"):
		hero.heal(hero.st.hp * o.snack)
		fx.text(hero.p, "냠!", Color("ff9aa4"), 36, 2.4)
		fx.burst(hero.p, Color("ff8fa0"), 14, 6)
		sfx.play("heal")
	else:
		var n := v.mince(o.it)
		if n: # 자동 정리
			sfx.play("coin", .7)
			junked.emit(o.it, n)
		else:
			v.take(o.it)
			sfx.play("pick")
			fx.ring(hero.p, 2, D.tint(o.it), .3)
			taken.emit("bag", o.at, D.tint(o.it), Icon.of(o.it), 1)
			got.emit(o.it)
	drops.erase(o)

func sweep() -> void: # 바닥에 남은 것까지 모두 줍는다
	for o in drops.duplicate(): gather(o)

# ---------- 예고와 투사체 ----------
# p, r + (arc, dir | in) 또는 line + w + dir. t초 뒤 dmg. src가 죽으면 사라진다
func zone(o: Dictionary) -> void:
	if o.get("spare") and tight_: return # 덤으로 붙는 예고는 틈이 없으면 뺀다
	o.all = o.t
	o.u = 0.0
	zones.append(o)
func calm(f: Foe, own := false) -> void: # 이 적의 예고를 거둔다
	zones = zones.filter(func(o): return o.get("src") != f or (own and o.has("own")))
func inside(o: Dictionary, q: Vector2, r: float) -> bool:
	var d: Vector2 = q - o.p
	if o.has("line"): return d.dot(o.dir) > -r and d.dot(o.dir) < o.line + r and absf(d.cross(o.dir)) < o.w / 2 + r * .6
	if d.length() > o.r + r * .5 or d.length() < o.get("in", 0.0) - r * .5: return false
	return not o.has("arc") or d.length() < 1.0 or absf(o.dir.angle_to(d)) < o.arc / 2
func shot(o: Dictionary) -> void:
	o.seen = []
	shots.append(o)

func tick_shots(dt: float, slow: float) -> void:
	for i in range(shots.size() - 1, -1, -1):
		if i >= shots.size(): continue
		var s: Dictionary = shots[i]
		var bad: bool = s.has("dmg")
		var k := dt * (slow if bad else 1.0)
		if s.get("homing", 0.0) > 0:
			var best: Foe = null
			for f in foes:
				if f.gone() or f in s.seen: continue
				if not best or f.p.distance_to(s.p) < best.p.distance_to(s.p): best = f
			if best: s.v = Vector2.from_angle(rotate_toward(s.v.angle(), (best.p - s.p).angle(), s.homing * k)) * s.v.length()
		if bad: bend(s, k)
		s.p += s.v * k
		s.life -= k
		if s.has("again"): # 지나는 동안 되풀이해서 친다
			s.tick = s.get("tick", s.again) - k
			if s.tick <= 0:
				s.tick = s.again
				s.seen.clear()
		if bad:
			if s.p.distance_to(hero.p) < s.r + hero.r * .8:
				hero.harm(s.dmg, s.p - s.v * .1, who(s), "날아온 탄")
				if is_instance_valid(s.get("src")): s.src.leech()
				if not s.has("roll"): s.life = -9
			if s.has("roll"): # 굴러가는 사탕은 적도 친다
				smash(s.p, 1.0)
				for f in foes.duplicate():
					if f.gone() or f in s.seen or s.p.distance_to(f.p) > s.r + f.r: continue
					s.seen.append(f)
					hurt(f, 2.2, {"sec": true, "push": 9}, s.v.normalized())
		else:
			if pots: smash(s.p, s.r * .5)
			nudge(s.p, s.r)
			for f in foes.duplicate():
				if f.gone() or f in s.seen or s.p.distance_to(f.nearest(s.p)) > s.r + f.r + .15: continue
				s.seen.append(f)
				hurt(f, s.m, {"push": s.get("push", 3.0), "main": s.get("main", false), "sec": s.get("sec", false), "skill": s.get("skill", false), "mute": s.get("mute", false), "ice": s.get("ice", 0)}, s.v.normalized())
				if s.get("elem", "") == "f": f.burn = maxf(f.burn, 2.0)
				elif s.get("elem", "") == "p": f.slow = maxf(f.slow, 1.5)
				if s.get("main"): freeze(.012)
				if s.seen.size() >= s.get("pierce", 1):
					s.life = 0
					break
		if s.get("bounce", 0) > 0 and (absf(s.p.x) > half.x - .3 or absf(s.p.y) > half.y - .3): # 벽에서 튕기는 공
			s.bounce -= 1
			if absf(s.p.x) > half.x - .3: s.v.x = -signf(s.p.x) * absf(s.v.x)
			if absf(s.p.y) > half.y - .3: s.v.y = -signf(s.p.y) * absf(s.v.y)
			fx.puff(s.p, Color.WHITE, 2, .4)
		if s.r < .8 and not s.has("bounce") and not s.has("ring") and blocked(s.p, 0) or absf(s.p.x) > half.x + .5 or absf(s.p.y) > half.y + .5: s.life = 0
		if s.life <= 0:
			fx.burst(s.p, Color("fff0c0") if not bad else Color("ffb0a0"), 3, 4)
			shots.erase(s)
			if s.has("split") and s.life > -5: # 떨어져 터지는 눈뭉치
				zone({"p": fit(s.p, .3), "r": 1.3 + .07 * s.split, "t": .75, "dmg": s.dmg, "boom": true, "src": s.src}) # 떨어진 자리가 터진다
				sfx.play("crack", 1.2)
			if s.has("boom"): # 터지는 구슬
				fx.disc(s.p, s.boom[0], Color("ffb0e8"), .2)
				if s.boom[0] > 2: fx.candy(s.p, 10, 8)
				sfx.play("crack", 1.6 if s.boom[0] < 2 else 1.1)
				strike(s.p, s.boom[0], s.boom[1], {"sec": not s.boom[2], "skill": s.boom[2], "mute": true, "push": 4})

func bend(s: Dictionary, k: float) -> void: # 적의 탄이 휘거나 되돌아온다
	if s.has("ring"): # 주인 둘레를 돈다
		if not is_instance_valid(s.src) or s.src.dead:
			s.life = 0
			return
		s.ring += k * 2.6
		s.p = s.src.p + Vector2.from_angle(s.ring) * s.rad
		s.v = Vector2.from_angle(s.ring + PI / 2) * .01
		return
	if s.has("grow"): s.r = minf(1.4, s.r + s.grow * k)
	if s.has("chase"): s.v = Vector2.from_angle(rotate_toward(s.v.angle(), (hero.p - s.p).angle(), s.chase * k)) * s.v.length()
	if not s.has("back"): return
	s.back -= k
	if s.back > 0: return
	s.erase("back")
	if is_instance_valid(s.get("src")): s.v = (s.src.p - s.p).normalized() * s.v.length() * .9

# ---------- 매 프레임 ----------
func _process(dt: float) -> void:
	dt = minf(dt, .05)
	clock += dt
	if home and hero:
		fx.tick(dt)
		if not paused:
			if yard != (FIELD.grow(.5 if yard else 0.0).has_point(hero.p) and goal in ["", "yard"]): step_in(not yard)
			if yard and goal == "": spar(dt)
			else: stroll(dt)
		follow(dt)
	elif hero:
		if not paused:
			fx.tick(dt)
			if hush > 0:
				hush -= dt
				if hero.want.get("dash", 0.0) > 0: hush = 0
				if hush <= 0: # 다시 움직일 때 바로 맞지 않게
					hero.safe = maxf(hero.safe, .9)
					slowmo = maxf(slowmo, .3)
			elif stop > 0:
				stop -= dt
				hero.glide(dt)
			else:
				if slowmo > 0:
					slowmo -= dt
					dt *= .3
				step(dt)
		if hero: follow(dt)
	frame()

var lv_was := 1 << 30  # 이 모험에서 알고 있는 레벨
func level_up() -> void: # 그 자리에서 강해지고 숨을 돌린다
	var n: int = v.save.level - lv_was
	lv_was = v.save.level
	hero.st = v.stats()
	hero.heal(hero.st.hp * D.LEVEL_HEAL)
	for i in 3: later(i * .13, func(): fx.ring(hero.p, 2.4 + i * 1.3, [Color("8ad0ff"), Color("ffe070"), Color.WHITE][i], .5)) # 발밑의 고리는 몸을 가리지 않는다
	for i in 10: fx.burst(hero.p + Vector2.from_angle(TAU * i / 10) * 1.5, [Color("8ad0ff"), Color("ffe070")][i % 2], 1, .6, .2, 2, .8, -.55) # 둘레에서만 떠오른다
	if not fx.slim: fx.candy(hero.p, 18, 11)
	fx.text(hero.p, "레벨 업!", Color("ffe878"), 42 if fx.slim else 60, 4.4)
	sfx.play("level")
	buzz(30)
	leveled.emit(n)
func step(dt: float) -> void:
	v.run.time += dt
	for i in range(events.size() - 1, -1, -1): events[i][0] -= dt
	var due := events.filter(func(e): return e[0] <= 0)
	for e in due: # 하나가 화면을 멈추면 나머지는 남겨 두었다가 이어서 한다
		if e not in events: continue
		events.erase(e)
		e[1].call()
		if paused or not hero: return
	pet.tick(dt)
	if v.save.level > lv_was and not hero.dead: level_up()
	if not hero.dead: hero.tick(dt)
	else: hero.pose(Vector2.ZERO, dt)
	v.run.hp = hero.hp
	v.run.ult = hero.ult
	var k := .3 if slow_foes > 0 else 1.0
	slow_foes -= dt
	for f in foes.duplicate(): if is_instance_valid(f) and not f.dead: f.tick(dt * k)
	for i in foes.size(): # 서로 겹치지 않게
		for j in range(i + 1, foes.size()):
			var a := foes[i]
			var b := foes[j]
			var d := b.p - a.p
			var o := a.r + b.r - d.length()
			if o > 0 and d.length() > .01:
				d = d.normalized() * o * .5
				if a.under > 0 or b.under > 0: continue
				if not a.boss and a.kind != "nest": a.p -= d
				if not b.boss and b.kind != "nest": b.p += d
	for o in zones.duplicate():
		if o not in zones: continue
		o.t -= dt * k * (.5 if is_instance_valid(o.get("src")) and o.src.slow > 0 else 1.0)
		var u := clampf(1.0 - o.t / o.all, 0, 1)
		o.u = u
		if o.t <= 0:
			zones.erase(o)
			land(o)
	tight_t -= dt
	if tight_t <= 0:
		tight_t = .1
		tight_ = zones.size() > 2 and gaps() < 8
	if opening > 0 and live and foes: # 알람이 울리는 동안
		opening -= dt
		for f in foes: f.slow = maxf(f.slow, .15)
	rigs.tick(dt)
	toys.tick(dt)
	tick_shots(dt, k)
	stew(dt)
	magic(dt)
	tick_bodies(dt)
	if hero.dash > 0: smash(hero.p, .7)
	for o in drops.duplicate():
		o.t += dt
		var u := minf(1, o.t / .45)
		if o.t < .5:
			var q: Vector2 = o.p.lerp(o.to, u)
			o.at = q
			o.h = sin(u * PI) * 2.2
			if u >= 1:
				o.p = o.to
				if not o.has("down"): touch_down(o)
			continue
		var d := hero.p.distance_to(o.p)
		if hero.dead: continue
		if d < (3.6 if not o.has("it") else 1.7) or (not live and o.t > 1.2 and not hero.dead):
			o.p = o.p.move_toward(hero.p, dt * (10 + o.t * 6))
			if randf() < dt * 32: fx.burst(o.p, hue(o), 1, .8, .5, 1, .28, 0) # 끌려오며 꼬리를 남긴다
			if d < .8:
				gather(o)
				continue
		o.at = o.p
		o.h = .12 + sin(o.t * 4) * .1 + (sin((o.t - .5) / .22 * PI) * .55 if o.t < .72 else 0.0) # 한 번 더 튄다
	ticking(dt)
	if live and foes.size() <= (0 if not waves else 14 if v.run.kind == "horde" else 20 if v.run.kind == "rush" else 9 if v.run.kind == "hold" else 5): # 소굴은 다 잡기 전에 다음 떼가 온다
		rest -= dt
		if rest <= 0:
			if waves:
				next_wave()
				rest = 2.6 if v.run.kind == "horde" else .7 if v.run.kind == "rush" else .45 if v.run.kind != "hold" else 1.3
			elif v.run.kind != "boss" and (v.run.kind != "hold" or timer <= 0):
				live = false
				sfx.play("clear")
				fx.ring(hero.p, 13, Color("ffe070"), .8)
				fx.ring(hero.p, 8, Color.WHITE, .5)
				fx.candy(hero.p, 46, 14)
				fx.text(hero.p, "정리 완료!", Color("ffe878"), 60, 3.4)
				for s in shots.duplicate(): if s.has("roll"): s.life = 0
				zones = zones.filter(func(o): return not o.has("roll"))
				if v.run.kind in ["horde", "trap"] or prize: put({"it": v.drop("chest")}, hero.p, 3)
				later(.9, func(): cleared.emit())
	hint[1] -= dt
	hot = false
	for o in zones: if (o.dmg > 0 or o.get("w", 0.0) > 1 or o.has("path")) and o.t < .8 and inside(o, hero.p, hero.r): hot = true
	for o in pools: if hero.p.distance_to(o[0]) < o[1]: hot = true
	if thing: visit()
	if owe > 0 and not live:
		owe -= dt
		if owe <= 0:
			owed = false
			treat.emit()
			return
	if locked and thing_used and not owed and not live:
		locked = false
		later(.55, open_gates)
	if into > 0: # 문에서 걸어 들어온다
		into -= dt
		if into > .15:
			for w in hero.want: hero.want[w] = 0.0 # 앞 화면을 넘기던 단추가 대시로 새지 않게
		pad.move = Vector2(0, -1)
		pad.hold = false
	if out > 0: # 문 안으로 걸어 들어간다
		out -= dt
		pad.move = (door_at - hero.p).limit_length(1)
		pad.hold = false
		if out <= 0: enter.emit(going)
		return
	for g in gates:
		if hero.p.distance_to(g[1]) < 1.5 and not hero.dead and clock - g[2] > .5:
			door_at = g[1] - Vector2(0, .4)
			sweep()
			going = g[0]
			out = EXIT
			hero.safe = 99
			leave.emit()
			return

func stew(dt: float) -> void: # 바닥에 고인 뜨거운 웅덩이
	for o in goo.duplicate():
		o[2] -= dt
		if o[2] <= 0: goo.erase(o)
	for o in gusts.duplicate():
		o[3] -= dt
		if o[3] <= 0 or not is_instance_valid(o[0]) or o[0].dead or o[0].stun > 0 or o[0].frozen > 0:
			gusts.erase(o)
			continue
		var d: Vector2 = hero.p - o[0].p
		if d.length() < o[1] and d.length() > .6 and hero.dash <= 0 and not hero.dead: hero.p = fit(hero.p + d.normalized() * o[2] * dt, hero.r)
	for o in pools.duplicate():
		o[2] -= dt
		if o[2] <= 0: pools.erase(o)
		elif hero.safe <= 0 and not hero.dead and hero.p.distance_to(o[0]) < o[1] - .1: hero.harm(o[3], o[0], "", "뜨거운 웅덩이")

func who(o) -> String: # 쓰러졌을 때 알려 줄 이름
	if o.has("by"): return D.FOE[o.by][0]
	var f = o.get("src")
	return D.BOSS_KO.get(f.id, D.FOE[f.id][0] if D.FOE.has(f.id) else "") if is_instance_valid(f) and f is Foe else ""
func land(o: Dictionary) -> void:
	var q: Vector2 = o.p
	if o.has("roll"):
		shot({"p": q, "v": o.dir * 15.0, "r": 1.05, "dmg": o.roll, "life": (o.line + 2) / 15.0, "mesh": "roll%d" % skin, "roll": true})
		sfx.play("slam", 1.3)
	if o.has("bolt"):
		fx.bolt(q, Color("ffe850"), o.r)
		sfx.play("bolt")
	elif o.has("boom"):
		sfx.play("slam")
		fx.jolt(.22)
	var c := Color(1, .2, .35, .85)
	if o.dmg > 0:
		if o.has("goo"): goo.append([q, o.r, 6.0, o.goo])
		if o.has("pool"): pools.append([q, o.r * .85, o.pool, o.dmg * .45])
		if o.has("line"): fx.lane(q, o.dir, o.line, o.w, c)
		elif o.has("arc"): fx.slash(q, o.dir.angle(), o.r, Color("ff9a8a"), .2)
		elif not o.has("in"):
			fx.disc(q, o.r, c)
			fx.ring(q, o.r * 1.1, Color(1, .95, .95, .9), .22)
			fx.burst(q, DUST[place], 10, 7, .1)
			fx.puff(q, Color(DUST[place], .8), 5, o.r * .7)
		else: fx.ring(q, o.r, c, .35)
		if inside(o, hero.p, hero.r):
			hero.harm(o.dmg, q, who(o), "붉은 바닥 공격")
			if is_instance_valid(o.get("src")): o.src.leech()


func visit() -> void: # 상인·상자·샘에 다가감
	var near := hero.p.distance_to(Vector2(0, -1.5)) < 3.0
	if near and not thing_near:
		match v.run.kind:
			"shop": merchant.emit()
			"wheel": if not thing_used: wheel.emit()
			"event": if not thing_used: event.emit()
			"spring":
				if not thing_used:
					thing_used = true
					hero.heal(hero.st.hp * .4)
					thing = "springdry"
					fx.burst(hero.p, Color("ff8fa0"), 40, 7)
					fx.text(hero.p, "생명력 회복", Color("ff9aa4"), 50, 2.6)
					sfx.play("heal")
					owe = 1.1
			"chest":
				if not thing_used:
					thing_used = true
					thing = "chestopen"
					var g: float = D.rich(v.run) * (1.0 + hero.st.gold / 100.0)
					for i in 10: put({"gold": roundi(randf_range(7, 12) * g)}, Vector2(0, .5), 4)
					put({"it": v.drop("chest")}, Vector2(0, .5), 3)
					pebbles(D.stones("chest", v.run), Vector2(0, .5), 3)
					fx.burst(Vector2(0, -1), Color("ffcf5a"), 40, 9)
					sfx.play("rare")
					owe = 1.1
	thing_near = near

func gaze(to: Vector2) -> Vector2: # 방 밖이 너무 많이 보이지 않게 잡은 화면 가운데
	var room := (half + (Vector2(0, 1) if home else Vector2(2, 2.5)) - get_viewport().get_visible_rect().size / kl / Art.U / 2).max(Vector2.ZERO)
	var far := room
	if home: room.y = clampf(NORTH + 1 - (half.y + 1 - room.y), 0, room.y) if room.y > 0 else 0.0
	var view := get_viewport().get_visible_rect().size
	if (not home or yard) and (touch or view.x < view.y): far.y = maxf(far.y, half.y - (view.y / 2 - (480 if view.x < view.y else 250)) / kl / Art.U) # 아래쪽에 서도 손가락 단추에 가리지 않게
	return to.clamp(-room, far)
func follow(dt: float) -> void:
	var to := hero.p
	for f in foes: if f.boss: to = hero.p.lerp(f.p - Vector2(0, 1.2), lerpf(.3, .5, smoothstep(5, 9, absf(f.p.y - hero.p.y))) if f.born <= 0 else .75) # 보스가 나타날 때는 보스를 비춘다
	if home: to.y -= 2.0 if not yard else 0.0
	look = look.lerp(gaze(to), minf(1, dt * 7))
	jab = jab.lerp(Vector2.ZERO, minf(1, dt * 11))
	shown += dt

# ---------- 그리기 ----------
func draw_ground() -> void:
	var h := half * Art.U
	ground.draw_rect(Rect2(-h - Vector2(700, 700), h * 2 + Vector2(1400, 1400)), VOID[place] if not home else Color("3c5c40"))
	if home:
		ground.draw_texture(Ui.art("town"), Vector2(-h.x, -NORTH * Art.U))
		for d in wood: Art.put(ground, d[0], d[1] * Art.U)
		return
	for d in wood:
		Art.put(ground, d[0], d[1] * Art.U, Vector2.ONE, 0, DIM[place]) # 벽 너머는 어둠에 잠긴다
	ground.draw_texture(slab.get_texture(), -Vector2(slab.size) / 2)
	for d in decor: Art.put(ground, d[0], d[1] * Art.U, Vector2.ONE, 0, Color(1, 1, 1, .8))

func shape(o: Dictionary, z: float) -> PackedVector2Array: # 예고 모양
	var p: Vector2 = o.p * Art.U
	var v2 := PackedVector2Array()
	if o.has("line"):
		var n: Vector2 = o.dir.orthogonal() * o.w * Art.U / 2
		var e: Vector2 = p + o.dir * maxf(.1, o.line * Art.U * z)
		return PackedVector2Array([p - n, p + n, e + n, e - n])
	var arc: float = o.get("arc", TAU)
	var m := maxi(6, int(arc * 6))
	var r: float = maxf(1, o.r * Art.U * z)
	var a0: float = (o.dir.angle() if o.has("dir") else 0.0) - arc / 2
	for i in m + (0 if arc >= TAU else 1): v2.append(p + Vector2.from_angle(a0 + arc * i / m) * r)
	if o.has("in"):
		for i in range(m, -1, -1): v2.append(p + Vector2.from_angle(a0 + arc * i / m) * o.in * Art.U)
	elif arc < TAU: v2.append(p)
	return v2

func draw_under() -> void:
	if not fx.few and not home: # 구름 그림자가 천천히 지나간다
		for i in 3: Art.put(under, "cloud", Vector2(fmod(clock * 9 + i * 310, 930) - 465, (i - 1) * 150 + sin(i * 4.0) * 40), Vector2(1.5, 1.4), 0, Color(.2, .1, .35, .07))
	toys.floor_(under)
	for o in drops:
		if o.has("it") and o.it.r >= 1: Art.put(under, "glow", o.at * Art.U, Vector2(1, .6) * (.5 + .13 * o.it.r), 0, Color(D.tint(o.it), .55))
	for o in gusts: if is_instance_valid(o[0]): # 바람결
		for i in 18:
			var u := fmod(clock * 1.5 + i * .31, 1.0)
			if o[2] < 0: u = 1 - u
			var w := Vector2.from_angle(i * 2.4)
			under.draw_line((o[0].p + w * o[1] * u) * Art.U, (o[0].p + w * (o[1] * u + .9)) * Art.U, Color(1, 1, 1, .75 * sin(u * PI)), 2)
	for o in holes:
		Art.put(under, "hole", o[0] * Art.U, Vector2.ONE * minf(1.6, o[1] * 6) * (1 + .06 * sin(clock * 20)), -clock * 5)
	Own.low(under, self)
	for o in falls: under.draw_circle(o[0] * Art.U, 34 * (1 - o[1] / .5), Color(1, .8, .3, .35))
	if hero and not hero.dead and not home: # 발밑의 고리: 위험하면 붉게 뛰고, 점은 남은 대시
		var q := hero.p * Art.U
		var beat := .5 + .5 * sin(clock * 26)
		under.draw_arc(q, 11, 0, TAU, 24, Color(INK_, .55), 3)
		under.draw_arc(q, 11 + (beat * 2 if hot else 0.0), 0, TAU, 24, Color(1, .95, .4, 1) if hot else Color(1, 1, 1, .85), 2 if hot else 1)

func draw_low() -> void: # 웅덩이, 정예의 발밑, 충격파
	for k in 2: for o in goo: Fx.round_(low, o[0] * Art.U, o[1] * Art.U + 2, Fx.GOO_IN if k else Fx.GOO, minf(1, o[2] * 1.4), int(absf(o[0].x * 3 + o[0].y * 5)), Color(Color(o[3]).lerp(Color("b4987c"), .38), .95))
	for o in pools: Fx.round_(low, o[0] * Art.U, o[1] * Art.U + 3, Fx.POOL, minf(1, o[2] * 1.6), int(absf(o[0].x * 3 + o[0].y * 5)), Color.WHITE)
	for f in foes: if f.elite and not f.gone(): Fx.round_(low, f.p * Art.U, f.r * 25, Fx.ELITE, 0, 0, Color("ffcc40"), .72)
	fx.draw_low(low)
const TAIL := {"arrow": Color("ffe9a8"), "bigarrow": Color("ffd860"), "dagger": Color("bfeaff"), "magic": Color("ff9ade"), "magic2": Color("ffb0e8"), "candy": Color("ffb0c8"), "soul": Color("b8f0ff"), "roller": Color("d8a0ff"), "wave": Color("ffc0d8")}
func draw_high() -> void: # 꼬리, 보호막, 칼 궤적과 타격
	for s in shots:
		if s.has("roll"): continue
		var k: Color = Color("ff2c64") if s.has("dmg") else TAIL.get(s.mesh, Color("fff0c0"))
		var d: Vector2 = s.v.normalized()
		var w: float = (5.0 * (s.r / .32) if s.has("dmg") else clampf(s.r * 9, 3, 11))
		var l := minf(s.v.length() * 1.5, 34) * (.62 if s.has("dmg") else 1.0) * .5 + w * .5
		Fx.quad(high, s.p * Art.U - Vector2(0, 9) - d * l, d * l, d.orthogonal() * w, Fx.TAIL, 0, int(s.r * 10), Color(k, .8))
	for f in foes:
		if f.gone(): continue
		var q: Vector2 = f.p * Art.U - Vector2(0, f.r * 14)
		if f.turn_t > 0: Fx.round_(high, q, f.r * (30 + 2 * sin(clock * 14)), Fx.BUBBLE, 0, 0, Color("ffe070"))
		elif f.shield > 0: Fx.round_(high, q, f.r * 25, Fx.BUBBLE, 0, 0, Color("8fe4ff"))
	fx.draw_top(high)
const INK_ := Color("1b1428")
func rush(o: Dictionary) -> bool: return o.dmg <= 0 # 몸이나 탄이 지나갈 길
func order() -> Array: # 급한 것이 위로
	var l := zones.duplicate()
	l.sort_custom(func(x, y): return x.t > y.t)
	return l
func heat(o: Dictionary) -> float: return clampf(1.0 - o.t / .9, 0, 1)
func draw_danger() -> void:
	for o in order():
		if o.has("line") and o.w < 1 and not o.has("path"): continue
		var h := heat(o)
		var lo := Color(1, .32 + .14 * h, h) # 셰이더와 약속한 색
		var hi := Color(1, .54 + .22 * h, h)
		if o.t < .09: # 터지기 직전에 하얗게 번쩍인다
			lo = Color(1, 1, h)
			hi = lo
		if o.has("in"):
			var w: float = (o.r - o.in) * Art.U
			danger.draw_arc(o.p * Art.U, o.in * Art.U + w / 2, 0, TAU, 56, lo, w)
			if o.u > .03: danger.draw_arc(o.p * Art.U, o.in * Art.U + w * o.u / 2, 0, TAU, 56, hi, w * o.u)
			continue
		danger.draw_colored_polygon(shape(o, 1), lo)
		if o.u > .03 and not rush(o): danger.draw_colored_polygon(shape(o, o.u), hi)
func draw_edges() -> void:
	for o in order():
		var h := heat(o)
		var q: Vector2 = o.p * Art.U
		if o.has("line") and o.w < 1 and not o.has("path"): # 겨누는 선: 짧은 점선이 뻗어 나간다
			for i in 7:
				var u := fmod(i / 7.0 + clock * 1.6, 1.0)
				edges.draw_line(q + o.dir * (14 + u * 96), q + o.dir * (21 + u * 96), Color(1, .12, .3, (1 - u) * (.4 + .6 * h)), 3)
			continue
		if o.has("line") and rush(o): # 돌진: 달려올 방향으로 화살표가 흐른다
			var n: Vector2 = o.dir.orthogonal() * maxf(o.w * Art.U * .28, 4)
			var m := int(o.line / 2)
			for i in m:
				var u := fmod((i + clock * 5) / m, 1.0)
				var e: Vector2 = q + o.dir * u * o.line * Art.U
				edges.draw_polyline(PackedVector2Array([e - n - o.dir * 8, e, e + n - o.dir * 8]), Color(1, .95, .8, .9 * sin(u * PI)), 3)
func draw_over() -> void:
	if not fx.few: weather()
	fx.draw(over)
	if hero and (not home or yard): hero.top(over)
	for s in shots: # 적의 탄은 무엇에도 가리지 않는다
		if not s.has("dmg") or s.has("roll"): continue
		var q: Vector2 = s.p * Art.U - Vector2(0, 9)
		Art.put(over, "glow", q, Vector2.ONE * .7, 0, Color(1, .2, .45, .55))
		Art.put(over, s.mesh, q, Vector2.ONE * (1 + .1 * sin(clock * 18)) * (s.r / .32))
	if hot and hero and not hero.dead: Art.put(over, "bang", hero.p * Art.U - Vector2(0, 30 + 2 * absf(sin(clock * 14))))
	if hero and not hero.dead and (not home or yard): # 남은 대시
		for i in hero.max_charges():
			var q := (hero.p * Art.U + Vector2((i - (hero.max_charges() - 1) / 2.0) * 7, 9)).round()
			over.draw_rect(Rect2(q - Vector2(3, 3), Vector2(6, 5)), INK_)
			over.draw_rect(Rect2(q - Vector2(2, 2), Vector2(4, 3)), Color("8ae8ff") if i < hero.charges else Color("7a5a6a"))
func weather() -> void: # 꽃잎, 눈, 재
	var z := Vector2(vp.size)
	for i in 34:
		var s := .5 + fmod(i * .37, .5)
		var fall_ := Vector2(sin(clock * .8 + i) * 10 + clock * [7, 14, 7, 5, 3][place] * s, clock * [13, 26, -16, 9, -8][place] * s)
		var q := (Vector2(i * 97.3, i * 61.7) + fall_ - origin * (.9 + .2 * s)).posmodv(z) + origin
		over.draw_rect(Rect2(q.round(), Vector2(2, 2) if i % 3 == 0 else Vector2.ONE), Color([Color("fffbe0"), Color.WHITE, Color("e8c090"), [Color("fff09a"), Color("c8f0ff"), Color("e8d0ff")][i % 3], Color("e8e4ff")][place], .35 + .35 * s))

const SIGN := {"fight": "u_fight", "elite": "u_elite", "shop": "u_shop", "chest": "u_chest", "spring": "u_spring", "horde": "u_horde", "quarry": "u_quarry", "dark": "u_dark", "rush": "u_rush", "wheel": "u_wheel", "boss": "u_boss", "hold": "u_hold", "thief": "u_thief", "trap": "u_trap", "event": "u_event"}
const DULL := Color(.86, .84, .9)
func missiles(l: Array, c: CanvasItem) -> void: # 내가 부른 것과 쏜 것
	for o in hero.crew: l.append([o.p.y, func():
		Art.put(c, "shade", o.p * Art.U, Vector2.ONE * .8, 0, Color(.2, .05, .2, .28))
		Art.put(c, "buddy%d" % (int(clock * 4) % 2 if o.next < .15 else 0), o.p * Art.U, Vector2(-1 if o.d.x < 0 else 1, 1), 0, Color(1, 1, 1, minf(1, o.t * 2)))])
	for o in hero.clones: l.append([o[0].y, func(): hero.draw_clone(c, o)])
	for s in shots: if not s.has("dmg"): l.append([s.p.y, func():
		var q: Vector2 = s.p * Art.U - Vector2(0, 9)
		if s.has("turn"): Art.put(c, "shade", s.p * Art.U, Vector2.ONE * .5 * s.get("z", 1.0), 0, Color(.2, .05, .2, .25))
		Art.put(c, s.mesh, q, Vector2.ONE * s.get("z", 1.0), clock * s.turn if s.has("turn") else clock * 9 if s.mesh in ["candy", "roller", "magic", "magic2"] else 0.0 if s.mesh == "soul" else s.v.angle())])
func draw_actors() -> void:
	var c := actors
	if home: return draw_home()
	if not hero: return
	var l := [] # [발 높이, 그리기]
	for o in rocks: if o[2]: l.append([o[0].y, func():
		Art.put(c, "shade", o[0] * Art.U + Vector2(3, 0), Vector2.ONE * (o[1] * 1.9), 0, Color(.2, .05, .25, .26))
		Art.put(c, o[2], o[0] * Art.U, Vector2.ONE, 0, DULL)]) # 장애물은 가라앉은 빛깔로
	for o in fires: l.append([o[0].y, func():
		if o[1] == "fire": Art.put(c, "shade", o[0] * Art.U, Vector2.ONE, 0, Color(.1, .04, .18, .5))
		Art.put(c, "%s%s%d" % [o[1], "" if o[1] == "fire" else "_", posmod(int(clock * 8 + o[0].x), 3)], o[0] * Art.U)])
	for o in rigs.list: l.append([o[0].y, func(): rigs.draw(c, o)])
	for o in toys.list: l.append([o.p.y, func(): toys.draw(c, o)])
	for o in pots: l.append([o[0].y, func(): Art.put(c, o[1], o[0] * Art.U)])
	for g in gates: l.append([g[1].y - .7, func():
		var q: Vector2 = g[1] * Art.U
		var up := minf(1, (clock - g[2]) * 3.4) # 바닥에서 쑥 솟는다
		up = 1 + 2.2 * pow(up - 1, 3) + 1.2 * pow(up - 1, 2)
		Art.put(c, "shade", q + Vector2(0, 2), Vector2(3.2, 2.2) * up, 0, Color(.2, .05, .25, .3))
		Art.put(c, "door", q + Vector2(0, 4), Vector2(1, up))
		if up < .9: return
		Art.put(c, SIGN[g[0]], q + Vector2(0, -26 + sin(clock * 4) * 2))])
	if thing: l.append([-1.2, func(): Art.put(c, thing, Vector2(0, -1.5) * Art.U + Vector2(0, 10))])
	for f in foes: l.append([f.p.y, f.draw.bind(c)])
	pet.show(l, c)
	l.append([hero.p.y, hero.draw.bind(c)])
	for o in drops: l.append([o.at.y, func():
		var q: Vector2 = o.at * Art.U
		Art.put(c, "shade", q, Vector2.ONE * (.55 - .1 * minf(1, o.h)), 0, Color(.2, .05, .2, .3))
		var s: float = maxf(0, 1 - (o.t - o.down) / .16) if o.has("down") else 0.0 # 닿는 순간 납작해진다
		var z := Vector2(1 + .3 * s, 1 - .3 * s)
		if o.has("it"):
			if o.it.r: Art.put(c, "glow", q - Vector2(0, 9 + o.h * Art.U), Vector2.ONE * (.62 + .05 * o.it.r + .05 * sin(o.t * 5)), 0, Color(hue(o), .5))
			Art.put(c, Icon.of(o.it), q - Vector2(0, 9 + o.h * Art.U), z, o.t * 14 if o.t < .45 else 0.0)
		elif o.has("gold"):
			var up := q - Vector2(0, 6 + o.h * Art.U)
			if o.heap: Art.put(c, "gold_%d" % o.heap, up - Vector2(0, 2), z)
			else: Art.put(c, "coin_%d" % posmod(int(o.t * (22 if o.t < .5 else 9) + o.to.x * 3), 6), up, z)
			var w := fmod(o.t + o.to.y * .7, 1.7) / .3 # 이따금 반짝인다
			if w < 1: Art.put(c, "twinkle", up + Vector2(3, -4), Vector2.ONE * sin(w * PI), 0, Color(1, 1, .85))
		elif o.has("snack"): Art.put(c, "strawb", q - Vector2(0, 9 + o.h * Art.U))
		elif o.has("stone"):
			Art.put(c, "glow", q - Vector2(0, 7 + o.h * Art.U), Vector2.ONE * (.5 + .05 * sin(o.t * 5)), 0, Color(.4, .75, 1, .6))
			Art.put(c, "stone", q - Vector2(0, 7 + o.h * Art.U))])
	for o in bodies: l.append([o.p.y, func(): Art.put(c, o.id + "_8", (o.p - Vector2(0, o.h + .5)) * Art.U, Vector2(-o.z if o.flip else o.z, o.z) * (1.15 - o.t * .5), o.rot, Color(4, 4, 4) if o.t < .07 or o.t > .44 else Color.WHITE)])
	for s in shots: if s.has("roll"): l.append([s.p.y + .6, func():
		Art.put(c, "shade", s.p * Art.U + Vector2(0, 9), Vector2.ONE * 2.1, 0, Color(.2, .05, .2, .3))
		Art.put(c, s.mesh, s.p * Art.U - Vector2(0, 8), Vector2.ONE, clock * 8 * (-1 if s.v.x < 0 or s.v.y < 0 else 1))])
	missiles(l, c)
	l.sort_custom(func(a, b): return a[0] < b[0])
	for o in l: o[1].call()
	for o in falls: Art.put(c, "meteor", o[0] * Art.U + Vector2(150, -300) * o[1], Vector2.ONE * 1.4)
	Own.high(c, self)
	hero.signs_(c)
	if v.run.get("kind", "") == "dark" and not gates: gloom(c)
	for f in foes: # 생명력 막대
		if v.run.get("kind", "") == "dark" and not gates and f.p.distance_to(hero.p) > D.SIGHT: continue
		if f.boss or f.hp >= f.top or f.born > 0 or f.under > 0: continue
		var w := 26 if f.elite or f.kind == "nest" else 14
		var q := (f.p * Art.U + Vector2(-w / 2.0, 5)).round()
		c.draw_rect(Rect2(q - Vector2(1, 1), Vector2(w + 2, 4)), Color("1b1428"))
		c.draw_rect(Rect2(q, Vector2(w * clampf(f.hp / f.top, 0, 1), 2)), Color("ffb030") if f.elite else Color("ff5070"))
		if f.shield > 0: c.draw_rect(Rect2(q + Vector2(0, 4), Vector2(w * f.shield / (f.top * .15), 2)), Color("90e0ff"))

func gloom(c: CanvasItem) -> void: # 깜깜한 창고: 주인공 둘레만 환하다. 어둠 속의 적은 눈만 반짝인다
	var q: Vector2 = hero.p * Art.U - Vector2(0, 8)
	var far := maxf(vp.size.x, vp.size.y) * 1.6
	var z := [D.SIGHT * Art.U * (.62 + .015 * sin(clock * 7)), D.SIGHT * Art.U * 1.12, far]
	var k := [Color(.03, .02, .09, 0), Color(.03, .02, .09, .9), Color(.03, .02, .09, .94)]
	for i in 48:
		var u := Vector2.from_angle(i * TAU / 48)
		var w := Vector2.from_angle((i + 1) * TAU / 48)
		for j in 2: c.draw_polygon(PackedVector2Array([q + u * z[j], q + u * z[j + 1], q + w * z[j + 1], q + w * z[j]]), PackedColorArray([k[j], k[j + 1], k[j + 1], k[j]]))
	for f in foes:
		if f.born > 0 or f.under > 0 or f.p.distance_to(hero.p) < D.SIGHT or fmod(clock + f.p.x, 3.1) < .13: continue
		var e: Vector2 = (f.p * Art.U - Vector2(0, 10 + f.r * 5)).round()
		for s in [-3, 3]: c.draw_rect(Rect2(e + Vector2(s - 1, -1), Vector2(3, 3)), Color("ffd84a") if f.elite else Color("ff6a78"))

func draw_shine() -> void: # 횃불의 불빛과 전리품 빛기둥
	fx.draw_light(shine)
	if not home:
		for o in fires: # 일렁이는 빛 웅덩이
			var u := 1.0 + .05 * sin(clock * 9 + o[0].x * 3) + .03 * sin(clock * 23 + o[0].x)
			var q: Vector2 = o[0] * Art.U + Vector2(0, 2 if o[1] == "fire" else 12)
			for z in [[4.6, .16], [2.8, .2], [1.3, .24]]: Art.put(shine, "pool", q, Vector2(1.15, .85) * z[0] * u, 0, Color(GLOW[place] if o[1] != "fire" else GLOW[0], z[1]))
		if hero and not hero.dead: Art.put(shine, "pool", hero.p * Art.U - Vector2(0, 6), Vector2.ONE * 3.4, 0, Color(1, .86, .68, .12))
	for o in drops:
		if not o.has("it") or o.it.r < 1 or o.t < .2: continue
		var r: int = o.it.r
		var h: float = BEAM[r] * minf(1, (o.t - .2) * 4)
		var w: float = 5 + r * 2 + sin(clock * 6) * 1.5
		var k: Color = D.tint(o.it)
		var q: Vector2 = o.at * Art.U
		for j in (2 if r < 3 else 3):
			var x: float = w * [1.0, .5, .2][j]
			shine.draw_polygon(PackedVector2Array([q + Vector2(-x, 0), q + Vector2(x, 0), q + Vector2(x * .7, -h), q + Vector2(-x * .7, -h)]), PackedColorArray([Color(k, .55), Color(k, .55), Color(k, 0), Color(k, 0)]))
		if r >= 2: # 발치에서 도는 빛고리
			shine.draw_set_transform(q, 0, Vector2(1, .42))
			for j in 3: shine.draw_arc(Vector2.ZERO, w * 1.5 + 5, clock * 2.2 + TAU * j / 3, clock * 2.2 + TAU * j / 3 + 1.3, 8, Color(k.lightened(.3), .85), 2)
			shine.draw_set_transform(Vector2.ZERO)
		if r >= 2:
			for j in (5 if r >= 4 else 3): # 기둥을 따라 오르는 별
				var u := fmod(clock * .7 + j * .2, 1.0)
				Art.put(shine, "spark", q + Vector2(sin(clock * 3 + j * 2) * w, -u * h * .8), Vector2.ONE * (1.2 - u), clock * 3, Color(k.lightened(.5), 1 - u))

func life(l: Array, c: CanvasItem) -> void: # 마을에서 움직이는 것들
	for i in 3: # 우유 연못의 물결
		var u := fmod(clock * .3 + i / 3.0, 1.0)
		c.draw_set_transform((POND[0] + Vector2(.5 - i * .5, 1.8 - i * 1.6)) * Art.U, 0, Vector2(1, .4))
		c.draw_arc(Vector2.ZERO, 6 + u * 24, 0, TAU, 24, Color(1, 1, 1, .9 * (1 - u)), 2)
		c.draw_set_transform(Vector2.ZERO)
	for i in 3: # 연못 위 오리 가족
		var g := clock * .35 - i * .42
		var q: Vector2 = POND[0] + Vector2(cos(g) * 1.5, .4 + sin(g) * 2.5)
		l.append([q.y, func(): Art.put(c, "duck", q * Art.U + Vector2(0, sin(clock * 3 + i)), Vector2(-1 if sin(g) > 0 else 1, 1) * (1.0 if i == 0 else .65))])
	for i in 6: # 회전목마
		var g := clock * .8 + TAU * i / 6
		var q := (RIDE - Vector2(0, .7)) * Art.U + Vector2(cos(g) * 28, sin(g) * 6 - 3 - 4 * sin(clock * 3 + i * 2))
		l.append([RIDE.y + (.01 if sin(g) > 0 else -.01), func(): Art.put(c, "horse", q, Vector2(-1 if sin(g) > 0 else 1, 1))])
const RING := ["jelly_0", "cone_0", "waffle_0", "donut_0", "mallow_0", "choco_0", "pop_0", "cookie_0", "macaron_0", "mochi_0"]
const PEN := [Color("ffe070"), Color("ff9ad0"), Color("8ae0ff"), Color("a8f0a0"), Color("c8a8ff"), Color.WHITE]
func festival(l: Array, c: CanvasItem) -> void: # 완주한 뒤의 마을: 등불, 큰 케이크, 춤추는 이웃과 화해한 보스들
	for i in 9: # 광장 위에 매단 등불
		var u := i / 8.0
		for s in [0, 1]:
			var a := Vector2(-4.7, -2.7 + s * 9.5)
			var b := Vector2(4.7, -2.7 + s * 9.5)
			var q := (a.lerp(b, u) - Vector2(0, 2.7)) * Art.U + Vector2(0, sin(u * PI) * 14)
			l.append([a.y + .3, func():
				if i: c.draw_line(q, (a.lerp(b, u - .125) - Vector2(0, 2.7)) * Art.U + Vector2(0, sin((u - .125) * PI) * 14), Color("1b1428"), 1)])
	l.append([7.8, func():
		Art.put(c, "shade", Vector2(0, 7.8) * Art.U, Vector2(4.4, 3), 0, Color(.2, .1, .2, .28))
		Art.put(c, "feast", Vector2(0, 7.8) * Art.U)])
	for i in RING.size(): # 분수를 도는 춤
		var g := clock * .55 + TAU * i / RING.size()
		var q := Vector2(cos(g) * 3.7, .8 + sin(g) * 2.5)
		var hop := absf(sin(clock * 6 + i * PI / 2))
		l.append([q.y, func():
			Art.put(c, "shade", q * Art.U, Vector2.ONE * (.75 - hop * .2), 0, Color(.2, .1, .2, .28))
			Art.put(c, "%s_%d" % [RING[i].trim_suffix("_0"), int(clock * 4 + i) % 2], q * Art.U - Vector2(0, hop * 7), Vector2(-1 if sin(g) > 0 else 1, 1), sin(clock * 6 + i) * .12)])
	for i in (3 if not v.save.n.get("sky", 0) else 4): # 물리친 보스들도 손님으로 왔다
		var id: String = D.ACT[i].boss[int(clock / 20) % 2 if v.save.n.get("b_" + D.ACT[i].boss[1], 0) else 0]
		var q := Vector2([-6.6, 6.6, -14.6, 14.6][i], [9.0, 9.0, 8.4, 8.0][i])
		l.append([q.y, func():
			Art.put(c, "shade", q * Art.U, Vector2.ONE * 1.6, 0, Color(.2, .1, .2, .28))
			Art.put(c, "%s_0" % id, q * Art.U, Vector2(1 + .04 * sin(clock * 5 + i), 1 - .04 * sin(clock * 5 + i)) * .62)])
static func sparks(c: CanvasItem, area: Rect2, t: float, z: float, n := 4) -> void: # 불꽃놀이와 색종이
	for i in n:
		var life_ := t * .55 + i * .37
		var u := fmod(life_, 1.0)
		var s := int(life_) * 7 + i * 13
		var q := area.position + Vector2(fmod(s * .618, 1.0), fmod(s * .377, 1.0)) * area.size
		if u < .25: # 솟아오른다
			c.draw_line(q + Vector2(0, (1 - u * 4) * 130 * z), q + Vector2(0, ((1 - u * 4) * 130 + 16) * z), Color(1, .95, .7, .9), 2 * z)
			continue
		var k := (u - .25) / .75
		var r := (1 - pow(1 - k, 3)) * 56 * z
		for j in 18: for w in 2:
			var d := Vector2.from_angle(j * TAU / 18 + w * .17) * r * (1.0 - w * .42) + Vector2(0, 22 * k * k * z)
			c.draw_rect(Rect2(q + d - Vector2.ONE * 1.5 * z, Vector2.ONE * 3 * z * (1.2 - k)), Color(PEN[(s + w) % PEN.size()], 1 - k * k))
func sky_life(c: CanvasItem) -> void: # 굴뚝 연기, 나비, 열기구
	for o in [[Vector2(-7.15, -1.9), 0.0]]:
		for i in 4:
			var u := fmod(clock * .28 + i * .25 + o[1], 1.0)
			Art.put(c, "steam%d" % int(u * 3.99), (o[0] * Art.U + Vector2(sin(u * 5 + i) * 5 + u * 9, -u * 34)).round(), Vector2.ONE, 0, Color(1, 1, 1, .9 - u * .5))
	for i in 3:
		var t := clock * .5 + i * 1.9
		var q := Vector2([-13, 5, 13][i] + sin(t) * 3, [9, 9, 10][i] + cos(t * 1.3) * 1.4) * Art.U - Vector2(0, 14)
		var w := 1.5 + 2.5 * absf(sin(clock * 11 + i))
		for s in [-1, 1]: c.draw_circle(q + Vector2(s * w * .7, 0), maxf(1, w * .7), [Color("ff8ac0"), Color("ffe070"), Color("9a8cff")][i % 3])

func draw_home() -> void: # 마을: 건물, 가게 주인, 놀러 나온 젤리들, 나
	var c := actors
	var l := []
	for id in PLACES:
		var o: Dictionary = PLACES[id]
		l.append([o.p.y, func():
			var tall: float = Atlas.AT["b_" + id][3] / float(Art.U)
			var hid: bool = hero.p.y < o.p.y - 2 and hero.p.y > o.p.y - tall - .3 and absf(hero.p.x - o.p.x) < o.w + .5 # 뒤로 돌아가면 비쳐 보인다
			Art.put(c, "b_" + id, o.p * Art.U, Vector2.ONE, 0, Color(1, 1, 1, .45 if hid else 1.0))
			if id == "gate": # 소용돌이치는 문
				for i in 7:
					var u := fmod(clock * .5 + i / 7.0, 1.0)
					Art.put(c, "spark", o.p * Art.U + Vector2(0, -24) + Vector2.from_angle(clock * 2 + i * .9) * (1 - u) * 17, Vector2.ONE * (.4 + u * .8), clock * 3, Color(1, .8, 1, u))])
		if o.who: l.append([o.p.y + .7, func():
			var q: Vector2 = (o.p + Vector2(o.w * .62, .7)) * Art.U
			Art.put(c, "shade", q, Vector2.ONE * .9, 0, Color(.2, .1, .2, .28))
			Art.put(c, "%s_%d" % [o.who, 2 if fmod(clock + absf(o.p.x), 3.7) < .14 else int(clock * 1.6 + absf(o.p.x)) % 2], q, Vector2(-1 if hero.p.x < o.p.x + o.w * .62 else 1, 1))])
	for o in rocks: if o[2]: l.append([o[0].y, func(): Art.put(c, o[2], o[0] * Art.U)])
	life(l, c)
	pet.show(l, c)
	if v.save.fest: festival(l, c)
	for o in FOLK:
		var t: float = clock * .35 + o[2]
		var p: Vector2 = o[1] + Vector2(sin(t) * 1.7, cos(t * 1.7) * .6)
		var u := absf(sin(clock * 5 + o[2]))
		l.append([p.y, func():
			Art.put(c, "shade", p * Art.U, Vector2.ONE * (.75 - u * .2), 0, Color(.2, .1, .2, .28))
			Art.put(c, "%s_%d" % [o[0], int(clock * 2.6 + o[2]) % 2], p * Art.U - Vector2(0, u * 5), Vector2(-1 if cos(t) < 0 else 1, 1))])
	l.append([hero.p.y, hero.draw.bind(c)])
	for f in foes: l.append([f.p.y, f.draw.bind(c)])
	var b := FIELD
	for i in 5: for s in [-1, 1]: # 앞뒤 울타리
		var x: float = s * (b.end.x - .9 - i * 2.12)
		if absf(x) > GAP + .7: l.append([b.position.y, func(): Art.put(c, "fence", Vector2(x, b.position.y) * Art.U)])
	for i in 13: l.append([b.end.y + .5, func(): Art.put(c, "fence", Vector2(b.position.x + .9 + i * 2.02, b.end.y + .5) * Art.U)])
	for i in 11: for s in [-1, 1]: l.append([b.position.y + 1.6 + i * 1.6, func(): Art.put(c, "fencev", Vector2(s * (b.end.x + .3), b.position.y + 1.6 + i * 1.6) * Art.U)])
	l.append([b.position.y + .1, func(): Art.put(c, "arch", Vector2(0, b.position.y + .1) * Art.U)])
	missiles(l, c)
	l.sort_custom(func(a, b): return a[0] < b[0])
	for o in l: o[1].call()
	for o in falls: Art.put(c, "meteor", o[0] * Art.U + Vector2(150, -300) * o[1], Vector2.ONE * 1.4)
	Own.high(c, self)
	hero.signs_(c)
	sky_life(c)
	if v.save.fest: # 어스름 위로 등불과 불꽃만 빛난다
		c.draw_rect(Rect2(-half * Art.U * 2, half * Art.U * 4), Color(.17, .07, .4, .4))
		for o in YARD: if o[0] == "lamp": Art.put(c, "glow", o[1] * Art.U - Vector2(0, 34), Vector2.ONE * 1.5, 0, Color(1, .85, .5, .75))
		for i in 9: for s in 2:
			var q := Vector2(lerpf(-4.7, 4.7, i / 8.0), -5.4 + s * 9.5) * Art.U + Vector2(0, sin(i / 8.0 * PI) * 14 + 11)
			Art.put(c, "lantern%d" % ((i + s) % 4), q + Vector2(0, 10), Vector2.ONE, sin(clock * 1.6 + i) * .12)
			Art.put(c, "glow", q, Vector2.ONE * (.9 + .1 * sin(clock * 3 + i)), 0, Color(1, .8, .4, .6))
		for i in 3: Art.put(c, "glow", Vector2(0, 7.8) * Art.U + Vector2(i * 7 - 7, -74), Vector2.ONE * (.4 + .06 * sin(clock * 11 + i * 2)), 0, Color(1, .8, .3, .9))
		Art.put(c, "glow", hero.p * Art.U - Vector2(0, 12), Vector2.ONE * 1.6, 0, Color(1, .9, .7, .35))
		sparks(c, Rect2(hero.p * Art.U - Vector2(300, 190), Vector2(600, 260)), clock, 1.0)
