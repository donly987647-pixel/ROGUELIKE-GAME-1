class_name Opening
extends Control
# 첫 화면: 진짜 전투를 그대로 돌린다. 용사가 방을 돌며 저절로 싸우고 줍는다. 기록은 복사본이라 아무것도 남지 않는다.
# 처음 온 사람에게는 맨몸에서 주워 입으며 강해지는 모습을, 기록이 있으면 지금 내 용사와 펫을 그대로 보여 준다
# 로딩 화면(tools/loading.gd)이 쓰는 차림새 [적, 크기, [[부위, 그림]…], 등급, 이름, 전투력]
const ACT := [
	["jelly", 4, [["weapon", "sword1"]], 1, "딸기 막대 검", 340],
	["cookie", 4, [["armor", "armor2c"]], 2, "소다 갑옷", 1280],
	["cone", 4, [["weapon", "windblade"]], 4, "솜사탕 바람검", 5600],
	["macaron", 4, [["helm", "popcornhat"]], 5, "팝콘 통 모자", 14900],
	["donut", 4, [["armor", "a_armor"], ["cape", "a_cape"]], 7, "고대 황금 누가 갑옷", 48200],
	["cake", 4, [["helm", "o_helm"], ["weapon", "o_sword"], ["armor", "o_armor"], ["cape", "o_cape"]], 8, "태초의 장비", 999999]]
const ROOMS := ["fight", "horde", "boss"] # 돌아가며 보여 주는 방
const LONG := 34.0 # 방 하나에 머무는 시간
class Shadow extends Vault: # 보여 주기만 하는 기록
	func _init() -> void: super("user://opening")
	func write() -> void: pass
var u: Ui
var v := Shadow.new()
var a: Arena
var mute := Sfx.new()
var tall := false
var mine := false    # 내 용사로 싸운다
var t := 0.0
var n := -1          # 몇 번째 방
var room_t := 0.0
var done := 0.0      # 방을 치운 뒤 지난 시간
var dark := 1.0      # 방이 바뀔 때의 어둠
var gift := 2.0      # 다음 좋은 전리품까지
var step_ := 0       # 처음 온 사람이 주운 좋은 장비 수
var dodge := 0.0
var side := 1.0

static func make(ui: Ui) -> Opening:
	var o := Opening.new()
	o.u = ui
	o.tall = ui.tall
	o.mine = ui.v.had
	o.t = 3.0 if OS.has_feature("web") else 0.0 # 웹에서는 로딩 화면의 제목이 그대로 이어진다
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return o
func _ready() -> void:
	if mine:
		v.save = u.v.save.duplicate(true)
		v.save.merge({"run": {}, "aim": "", "pack": ""}, true)
	v.run = {}
	v.save.opt.melt = -1 # 줍는 것마다 보이게
	v.save.opt.weak = false
	mute.on = false
	n = randi() % 4 * ROOMS.size() - 1 # 땅은 그때그때 다르게
	a = Arena.new()
	a.v = v
	a.sfx = mute
	a.showy = false
	a.lean = Vector2(.5, .5) if tall else Vector2(.62 if mine else .5, .62)
	a.got.connect(got)
	a.cleared.connect(func(): done = maxf(done, .01))
	a.boss_down.connect(func(): done = maxf(done, .01))
	a.died.connect(room)
	add_child(a)
	move_child(a, 0)
	a.fx.can_shake = u.v.save.opt.shake
	a.fx.few = u.v.save.opt.low
	room()
func _exit_tree() -> void: mute.queue_free()
func room() -> void:
	n += 1
	room_t = 0
	done = 0
	dark = 1
	var kind: String = ROOMS[n % ROOMS.size()]
	var place := n / ROOMS.size() % 4
	v.begin(1)
	v.run.merge({"land": [place, place, place], "act": mini(place, 2), "kind": kind, "room": D.ROOMS if kind == "boss" else 1 + n % 3, "boss": [randi(), randi(), randi()].map(func(x): return x % 6)}, true)
	if mine or step_ > 2:
		var l := D.RELIC.keys().filter(func(k): return D.RELIC[k].r in [3, 4, 5])
		for i in 3: v.relic(l[randi() % l.size()])
	v.extra.clear()
	a.start()
	a.into = .34
	a.paused = false

# ---------- 저절로 싸우기 ----------
func _process(dt: float) -> void:
	t += dt
	room_t += dt
	dark = move_toward(dark, 1.0 if done > 2.2 or room_t > LONG else 0.0, dt * 3)
	if done > 0: done += dt
	if (done > 2.2 or room_t > LONG) and dark >= 1: room()
	elif a.hero: fight(minf(dt, .05))
	queue_redraw()
func fight(dt: float) -> void:
	var h := a.hero
	h.hp = h.st.hp
	h.ult = minf(h.ult + dt * 9, 100) if h.ult < 100 else h.ult
	dodge -= dt
	a.pad.hold = false
	var near: Foe = null
	for f in a.foes: if not f.gone() and (not near or f.p.distance_to(h.p) < near.p.distance_to(h.p)): near = f
	var mv := Vector2.ZERO
	var goal := Vector2.INF
	if near:
		h.st.atk = near.top / (26.0 if near.boss else 5.0 if near.elite else maxf(1.3, 2.4 - step_ * .2)) # 어느 땅에서나 보기 좋은 빠르기로 쓸어 버린다
		var d := near.p - h.p
		if d.length() > (9.0 if h.far() else near.r + 2.0):
			mv = d.normalized()
			goal = near.p
		elif h.far() and d.length() < 5: mv = -d.normalized() + d.normalized().orthogonal() * side * .6
		else: a.pad.hold = true
		if d.length() < 5.5 or h.far():
			a.pad.hold = true
			h.want.s1 = .1
			h.want.s2 = .1
			if a.foes.size() > 5 or near.boss: h.want.ult = .1
		gift -= dt
		if gift <= 0 and near.born <= 0:
			gift = 4.2
			a.put({"it": prize()}, near.p, 2.5)
	elif a.drops: mv = (a.drops[0].at - h.p).normalized() if a.drops[0].at.distance_to(h.p) > .4 else Vector2.ZERO
	for o in a.zones:
		if o.t < .55 and (o.dmg > 0 or o.has("line")) and a.inside(o, h.p, h.r + .3):
			var out: Vector2 = h.p - o.p
			if o.has("line"): out = o.dir.orthogonal() * signf(o.dir.orthogonal().dot(out) + .01)
			elif o.has("in") and out.length() < o.r * .6: out = -out
			mv = out.normalized() if out.length() > .1 else Vector2.RIGHT
			goal = Vector2.INF
			a.pad.hold = false
			if o.t < .22 and dodge <= 0:
				h.want.dash = .1
				dodge = .35
			break
	if goal != Vector2.INF and mv: mv = a.plan.way(h.p, goal)
	if mv and a.blocked(h.p + mv * 1.4, .5): mv = mv.rotated(1.1 * side)
	if randf() < .01: side = -side
	a.pad.move = mv
func prize() -> Dictionary: # 가끔 눈이 번쩍 뜨이는 것이 떨어진다
	var r: int = [3, 3, 4, 4, 5, 6, 7, 8][randi() % 8] if mine else clampi(2 + step_, 3, 8)
	var l := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].r == r and (mine or D.UNIQ[k].slot in ["weapon", "helm", "armor", "cape"] and D.UNIQ[k].get("k", "sword") == "sword"))
	var it := Loot.unique(l[randi() % l.size()], v.rng, 3 + randi() % 5)
	v.stamp(it)
	return it
func got(it: Dictionary) -> void:
	if it.r >= 3: a.fx.text(a.hero.p, "%s! %s" % [D.RAR[it.r], it.n], D.tint(it).lightened(.3), 30, 3.4)
	if mine: return
	if it.r >= 3: step_ = (step_ + 1) % 8
	if v.wear(it): a.hero.rearm()

# ---------- 덧그리기 ----------
func _draw() -> void:
	var z := size
	var top := 330.0 if not tall else 430.0
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(z.x, 0), Vector2(z.x, top), Vector2(0, top)]), PackedColorArray([Color(.06, .04, .12, .78), Color(.06, .04, .12, .78), Color(.06, .04, .12, 0), Color(.06, .04, .12, 0)])) # 제목 뒤를 어둡게
	draw_polygon(PackedVector2Array([Vector2(0, z.y - 210), Vector2(z.x, z.y - 210), z, Vector2(0, z.y)]), PackedColorArray([Color(.06, .04, .12, 0), Color(.06, .04, .12, 0), Color(.06, .04, .12, .8), Color(.06, .04, .12, .8)]))
	if not mine and a.hero:
		var q := a.to_screen(a.hero.p, 2.1)
		var s := "전투력 " + Ui.num(v.force(v.stats()))
		var w := Ui.BIG.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		draw_string_outline(Ui.BIG, q - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, 10, Color("2a2440"))
		draw_string(Ui.BIG, q - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("ffe680"))
	if dark > 0: draw_rect(Rect2(Vector2.ZERO, z), Color(.05, .03, .1, dark))
	Ui.logo(self, t, tall, 168.0 if mine and not tall else 0.0)
