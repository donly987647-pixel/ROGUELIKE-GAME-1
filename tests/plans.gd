extends SceneTree
# 방 모양이 모두 놀 수 있는지 본다: 이어져 있는지, 문에 닿는지, 끼지 않는지. godot --headless --fixed-fps 60 --path . -s tests/plans.gd
var m: Node
var n := 0
var bad := 0
func ok(c: bool, t: String) -> void:
	print(("  통과 " if c else "  실패 ") + t)
	if not c: bad += 1
func _initialize() -> void:
	seed(4)
	m = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://test_plans.json"
	for e in ["", ".bak"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
func _process(_d: float) -> bool:
	n += 1
	if n < 3: return false
	if n > 3:
		quit(1)
		return true
	for k in 40: # 한 막에서 같은 모양이 다시 나오지 않는다
		var l := []
		for r in 8: l.append(Plan.pick("fight", r, k))
		if l.any(func(x): return l.count(x) > 1): bad += 1
	ok(bad == 0, "한 막의 방 모양은 되풀이되지 않는다")
	m.v.begin(1)
	for name in Plan.BIG: for k in 3: look(name, "fight", k)
	for name in Plan.SMALL: for k in 2: look(name, "shop", k)
	print("결과: ", "모두 통과" if bad == 0 else "실패 %d" % bad)
	quit(bad)
	return true
func look(name: String, kind: String, k: int) -> void:
	Plan.force = name
	m.v.run.kind = kind
	m.v.run.room = k
	m.play()
	var a: Arena = m.arena
	a.set_process(false)
	var p := a.plan
	var why := []
	if p.deep(p.into) < 1: why.append("들어오는 자리")
	a.gates.clear()
	a.open_gates()
	var goals: Array = a.gates.map(func(g): return g[1])
	for x in [0.0, -p.gap, p.gap]: goals.append(p.top(p.out + x))
	for i in 12: goals.append(a.room_for(1.2))
	for g in goals: # 길잡이만 보고 걸어서 닿는다. 큰 몬스터도
		for r in [.45, 1.1]:
			var q := p.into
			var t := 0
			while q.distance_to(g) > 1.45 and t < 900:
				q = a.fit(q + p.way(q, g) * .12, r)
				t += 1
			if t >= 900: why.append("%s에 못 감 (%.1f, 자리 %s)" % [g, r, q])
	for i in 300: # 어디로 밀려나도 바닥 위에, 두 번 재도 그 자리에
		var q := a.fit(Vector2(randf_range(-26, 26), randf_range(-20, 20)), .45)
		if p.deep(q) < .4: why.append("바닥 밖 %s" % q)
		if a.fit(q, .45).distance_to(q) > .02: why.append("떨림 %s" % q)
	var h: Hero = a.hero
	for i in 60: # 아무렇게나 걸어도 끼지 않는다
		h.p = a.room_for(.6)
		var d := Vector2.from_angle(randf() * TAU)
		for t in 90: h.p = a.fit(h.p + d * .13, h.r)
		var was := h.p
		for t in 30: h.p = a.fit(h.p - d * .13, h.r)
		if was.distance_to(h.p) < 1: why.append("낌 %s" % was)
	ok(why.is_empty(), "%s %s %d %s" % [name, kind, k, why.slice(0, 3)])
