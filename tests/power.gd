extends "res://tests/bot.gd"
# 저울: 봇이 똑같은 싸움을 하며 무기 종류와 특수 효과가 실제로 내는 피해와 덜 맞는 정도를 잰다. 전투력 식의 숫자(D.HAND, D.PART_OF, D.WORTH)는 여기서 나온다
# godot --headless --fixed-fps 30 --path . -s tests/power.gd -- <무기> <초> <효과,효과… 또는 base 또는 all:몇/몇> [씨앗]
# 떼 싸움(작은 적 여섯이 늘 있다)과 보스 싸움(쓰러지지 않는 보스)을 따로 재고, 생명력은 가득·반·바닥을 오간다
var jobs := []
var hand := "sword"
var span := 30.0
var t := 0.0
var mode := 0
var lost := 0.0
var gain := 0.0
var held := -1.0
var res := []
var own_st := {}
var base_seed := 1
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	hand = a[0]
	span = float(a[1])
	base_seed = int(a[3]) if a.size() > 3 and a[3].is_valid_int() else 1
	if a[2].begins_with("all:"):
		var p := a[2].substr(4).split("/")
		var l := D.WORTH.keys()
		for i in l.size(): if i % int(p[1]) == int(p[0]): jobs.append(l[i])
	else: jobs = Array(a[2].split(","))
	m = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://test_power_%s%d%s.json" % [hand, base_seed, a[2].replace("/", "_").replace(":", "_").validate_filename().left(30)]
	for e in ["", ".bak", ".old"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	clumsy = true # 사람처럼 공격의 절반쯤을 놓친다
	root.add_child(m)
func set_up() -> void:
	var v: Vault = m.v
	var ar: Arena = m.arena
	seed(base_seed + mode)
	if not v.run:
		v.arm(hand)
		m.on_act("begin", 1)
	v.run.kind = "fight"
	ar.waves.clear()
	ar.gates.clear()
	ar.zones.clear()
	ar.shots.clear()
	ar.drops.clear()
	for f in ar.foes: f.queue_free()
	ar.foes.clear()
	ar.live = false
	v.save.level = 1 # 재는 동안 오른 레벨은 지운다
	v.save.xp = 0
	v.save.train.clear()
	v.run.relics.clear()
	ar.hero.refresh()
	for x in jobs[0].split("+"):
		if ":" in x: ar.hero.st[x.get_slice(":", 0)] += float(x.get_slice(":", 1)) # 능력치도 잰다: aspd:50
		elif x != "base": ar.hero.st.fx[x] = 1
	own_st = ar.hero.st
	ar.hero.p = Vector2.ZERO
	ar.gauge = {"main": 0.0, "skill": 0.0, "ult": 0.0, "etc": 0.0}
	t = 0
	lost = 0
	gain = 0
	held = -1
	ar.paused = false
	m.ui.clear()
func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4: return false
	if t == 0 and held == -1 and lost == 0: 
		set_up()
		t = .0001
		return false
	var ar: Arena = m.arena
	var v: Vault = m.v
	var h: Hero = ar.hero
	var dt := 1.0 / 30
	t += dt
	if m.ui.now: m.ui.clear()
	ar.paused = false
	ar.live = true # 저절로 벌어지는 효과는 싸우는 동안에만 돈다
	ar.waves = [[[D.ACT[0].foes[0], false]]] # 방이 끝나지 않게
	ar.rest = 9
	if held >= 0:
		var d := h.hp - held
		if d < 0: lost -= d
		else: gain += d
	held = h.st.hp * [.96, .96, .96, .96, .96, .65, .65, .65, .3, .3][int(t) % 10]
	h.hp = held
	v.run.gold = 300
	v.run.trophy = 8
	v.run.snow = 10
	v.run.revived = true
	v.run.kind = "fight"
	v.save.xp = 0
	h.st = own_st # 도중에 레벨이 오르거나 갈아입지 않는다
	if mode == 0:
		while ar.foes.size() < 6:
			var ids: Array = D.ACT[0].small + D.ACT[0].foes
			var g := ar.spawn(ids[randi() % ids.size()], ar.fit(h.p + Vector2.from_angle(randf() * TAU) * randf_range(3.5, 6.5), .6))
			g.top = h.st.atk * D.HAND[hand] * randf_range(2.5, 9) # 실제로 두어 대에서 열 대 맞고 쓰러진다
			g.hp = g.top
	elif ar.foes.is_empty():
		var f := ar.spawn("cake", Vector2(0, -5))
		f.top = 1e9
		f.hp = 1e9
	room_t = 1
	play(dt)
	if t < span: return false
	var g := ar.gauge
	res.append([(g.main + g.skill + g.ult + g.etc) / t, lost / t / h.st.hp * 100, gain / t / h.st.hp * 100, g.main / t, g.skill / t, g.ult / t, g.etc / t])
	t = 0
	held = -1
	lost = 0
	mode += 1
	if mode < 2: return false
	print("# %s %s %s" % [hand, jobs[0], " ".join(res.map(func(o): return " ".join(o.map(func(x): return "%.3f" % x))))])
	res.clear()
	mode = 0
	jobs.pop_front()
	if jobs.is_empty():
		quit()
		return true
	return false
