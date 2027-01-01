extends SceneTree
# 효과마다 피해가 얼마나 느는지 잰다 (data.gd WORTH의 근거): godot --headless --fixed-fps 60 --path . -s tests/worth.gd -- <무기> <초> [몇째 묶음/묶음 수]
var m: Node
var a: Arena
var h: Hero
var sum := 0.0
const N := 5 # 평범한 방에서 한 번에 얽히는 수
func _initialize() -> void:
	m = load("res://scripts/main.gd").new()
	m.bot = true
	Plan.force = "hall"
	m.file = "user://worth_%s.json" % "_".join(OS.get_cmdline_user_args()).replace("/", "-")
	for e in ["", ".bak"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
func seat(i: int) -> Vector2: return Vector2.from_angle(i * TAU / N + .1) * (1.7 + i % 4 * .8)
func foe(i: int) -> void:
	var f := a.spawn("donut", seat(i), i == 0)
	f.set_meta("i", i)
	f.born = 0
	f.top = 2600.0 * (3 if f.elite else 1)
	f.hp = f.top
	f.stun = 99
func fight(kind: String, fx: String, secs: float) -> float:
	seed(7)
	var v: Vault = m.v
	if v.run: v.leave()
	Toys.force = ["none"]
	v.save.opt.wear = false
	v.arm(kind)
	v.begin(1)
	v.run.relics = {}
	m.play()
	a = m.arena
	a.set_process(false)
	a.live = true
	a.waves.clear()
	a.rocks.clear()
	h = a.hero
	h.p = Vector2.ZERO
	h.st.atk = 100.0
	h.st.crit = 25
	h.st.fx = {fx: 1} if fx else {}
	var st: Dictionary = h.st.duplicate(true)
	sum = 0
	var was := {}
	for i in N: foe(i)
	for i in int(secs * 60):
		h.st = st # 주운 것이나 레벨업이 시험을 흐리지 않게
		h.hp = h.st.hp
		a.drops.clear()
		h.want.atk = .2
		if i % 6 == 0:
			h.want.s1 = .1
			h.want.s2 = .1
			h.want.ult = .1
		if i % 150 == 149: h.want.dash = .1
		for f in a.foes:
			f.stun = 9
			if not was.has(f): was[f] = f.hp
		a.pad.move = Vector2.ZERO
		a.step(1 / 60.0)
		for f in was.keys():
			var now := maxf(0, f.hp) if is_instance_valid(f) and f in a.foes else 0.0
			sum += maxf(0, was[f] - now)
			if now <= 0: was.erase(f)
			else: was[f] = now
		if i % 30 == 0: # 밀려나거나 흩어져 값이 흔들리지 않게 자리를 되돌리고 빈자리를 채운다
			h.p = Vector2.ZERO
			var full := {}
			for f in a.foes: if not f.gone() and f.has_meta("i"):
				f.p = seat(f.get_meta("i"))
				full[f.get_meta("i")] = 1
			for k in N: if not full.has(k): foe(k)
	return sum / secs
var tick := 0
func _process(_d: float) -> bool:
	tick += 1
	if tick < 4: return false
	var arg := OS.get_cmdline_user_args()
	var part := (arg[2] if arg.size() > 2 else "0/1").split("/")
	var base := fight(arg[0], "", float(arg[1]))
	print("%s 바탕 %.0f" % [arg[0], base])
	var l := D.WORTH.keys().filter(func(k): return D.WORTH[k][0] > 0)
	for i in l.size(): if i % int(part[1]) == int(part[0]): print("%s %s %.2f" % [arg[0], l[i], fight(arg[0], l[i], float(arg[1])) / base - 1])
	return true
