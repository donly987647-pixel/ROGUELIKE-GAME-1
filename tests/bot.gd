extends SceneTree
# 봇이 실제 게임을 처음부터 끝까지 한다.
# godot --headless --fixed-fps 30 --path . -s tests/bot.gd -- [판 수] [씨앗] [난이도] [god] [up] [clumsy] [sword|great|bow]
var m: Node
var runs := 3
var left := 0
var file := ""
var tier := 1
var god := false
var clumsy := false  # 공격의 절반쯤을 보지 못한다
var only := ""      # 이 무기만 쓴다 (sword great bow)
var up := false     # 열린 가장 높은 난이도에 도전
var frame := 0
var place := ""
var moved := 0
var stuck := 0.0
var clock := 0.0
var room_t := 0.0
var key := ""
var dodge := 0.0
var log_room := []
var tally := {"win": 0, "die": 0}
var side := 1.0
var err := 0
var worst := 0.0
var spent := {}       # 방 종류마다 [싸운 초, 방 수]. 보스는 깨어나서 쓰러질 때까지
var fight := 0.0
var rage_seen := 0    # 두 번째 모습을 본 보스
var lords := 0
var lord := 0         # 1 만났다, 2 두 번째 모습까지 봤다
var coin := {"in": 0.0, "out": 0.0, "loot": 0.0, "bag": 0} # 장비 레벨 1의 값으로 환산한 골드: 주운 것, 가게에서 쓴 것, 주운 장비의 몸값
var purse := -1
var mine := {}        # 떠날 때 가진 장비
var kit := []          # 써 볼 기술 둘 (kit=gale,flit)

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: runs = int(a[0])
	seed(int(a[1]) if a.size() > 1 else 1)
	tier = int(a[2]) if a.size() > 2 else 1
	god = "god" in a
	left = runs
	up = "up" in a
	for k in D.KINDS: if k in a: only = k
	if a.size() > 1 and only: file += "_" + only
	if "tower" in a: file += "_tower"
	clumsy = "clumsy" in a
	for t in a: if t.begins_with("kit="): kit = t.substr(4).split(",")
	m = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://test_bot%s%s.json" % [a[1] if a.size() > 1 else "1", file]
	for e in ["", ".bak"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	for t in a: if t.begins_with("save="): DirAccess.copy_absolute("user://" + t.substr(5), m.file) # tests/farm.gd가 남긴 용사로 시작한다
	root.add_child(m)

func best() -> void: # 전투력이 오르는 장비를 낀다
	var v: Vault = m.v
	var its: Array = (v.run.bag if v.run else []) + v.save.items
	if only and v.at("weapon").kind != only:
		for it in its: if it.slot == "weapon" and it.kind == only: v.equip(it.id)
	for s in D.SLOTS:
		var top := Vault.power(v.stats())
		for it in its:
			if it.slot == s and (s != "weapon" or only in ["", it.kind] and not v.barred(it)) and Vault.power(v.stats(it)) > top:
				top = Vault.power(v.stats(it))
				v.equip(it.id)
	if m.arena.hero and v.run: m.arena.hero.refresh()

func town() -> void:
	var v: Vault = m.v
	if "geared" in OS.get_cmdline_user_args() and v.save.runs == 0: for i in 40: v.own(Loot.roll("boss", 2, 0, 0, v.rng)) # 한두 번 끝낸 사람처럼
	if only: v.arm(only)
	for i in kit.size():
		v.save.skill[kit[i]] = 1
		v.pair(kit[i], i)
	best()
	while v.spend(roundi(D.WARE.stone.cost)): v.save.stone += D.WARE.stone.give # 남는 골드는 강화석으로 바꾼다
	for k in 200: # 가진 강화석으로 두드린다
		var any := false
		for id in v.save.equip.values():
			var it := v.find(id)
			if it and it.plus < (10 if v.save.tier > 2 else 5) and v.enhance(id) >= 0: any = true
		if not any: break
	while v.points() > 0: v.drill(D.TRAIN.keys()[randi() % D.TRAIN.size()], 1)
	v.join_all()
	best()
	v.sell_all(0)
	v.hatch_all()
	best()

func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3: return false
	var at_ := "%s %s %s" % [m.v.save.runs, m.v.run.get("act", -1), m.v.run.get("room", -1)]
	if at_ != place:
		place = at_
		moved = frame
	if frame - moved > 15000: # 어느 창에서든 갇히면 조용히 돌지 않고 알린다
		print("실패: 갇힘 %s 방 %s 창 %s 단추 %s" % [at_, m.v.run.get("kind", ""), m.ui.now, m.ui.find_children("*", "Button", true, false).map(func(x): return x.text)])
		quit(1)
		return true
	var dt := 1.0 / 30
	clock += dt
	var v: Vault = m.v
	var ui: Ui = m.ui
	count_coin(v)
	if v.run and v.points() > 0 and (not m.arena.live or m.arena.gates): # 싸움이 끝나면 바로 찍는다
		v.drill(D.TRAIN.keys()[randi() % D.TRAIN.size()], 1)
		m.arena.hero.refresh()
	if m.arena.home and ui.now in ["", "unlocked", "unfinished"]:
		if left <= 0:
			var g := float(runs)
			for it in v.save.items: if it.id not in mine: coin.loot += v.value(it); coin.bag += 1
			print("골드 셈 주움 %.0f 가게 %.0f 장비값 %.0f (%d개)" % [coin.in / g, coin.out / g, coin.loot / g, coin.bag / runs])
			for s in spent: print("잰 시간 %s %.1f초 (%d번)" % [s, spent[s][0] / spent[s][1], spent[s][1]])
			print("두 번째 모습 %d/%d" % [rage_seen, lords])
			print("결과: 승 %d / 패 %d, 최장 방 %.0f초" % [tally.win, tally.die, worst])
			quit(1 if god and tally.win == 0 else 0)
			return true
		left -= 1
		for it in v.save.items: if it.id not in mine and mine: coin.loot += v.value(it); coin.bag += 1
		town()
		purse = -1
		mine.clear()
		for it in v.save.items: mine[it.id] = 1
		print("판 %d | 난이도 %d 전투력 %d 골드 %d 장비 %d 레벨 %d" % [runs - left, v.save.tier if up else tier, Vault.power(v.stats()), v.save.gold, v.save.items.size(), v.save.level])
		v.save.tier = maxi(v.save.tier, tier)
		if up: tier = v.save.tier
		var w := Vault.might(v.stats())
		print("   공격 %.2f 버팀 %.2f" % [w[0] / D.foe_hp(tier, 2) / 7.2, w[1] / D.foe_dmg(tier, 2) / 52.0]) # 3막의 적과 견준 세기 (tests/farm.gd와 같은 잣대)
		if "sky" in OS.get_cmdline_user_args(): # 구름섬과 숨은 막까지 가 본다
			v.save.wins = maxi(1, v.save.wins)
			v.save.n.erase("sky")
		m.on_act("climb" if "tower" in OS.get_cmdline_user_args() else "begin", tier)
		if "sky" in OS.get_cmdline_user_args(): v.run.moon = 3
	elif ui.now == "relics":
		var l := ui.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("card"))
		if ui.taste: m.on_act("relic", ui.taste)
		else: l[randi() % l.size()].pressed.emit()
	elif ui.now == "shop":
		for i in v.run.wares.size(): if v.run.wares[i].k not in ["stone", "stones", "scroll"] and v.ware_cost(v.run.wares[i]) <= v.run.gold:
			var o := v.buy_ware(i)
			if o.has("it"): m.got(o.it)
			m.arena.hero.refresh()
		m.on_act("close", null)
	elif ui.now == "wheel":
		if not ui.busy: ui.find_children("*", "Button", true, false).filter(func(x): return x.text == "돌리기!")[0].pressed.emit()
	elif ui.now == "event":
		var l := range(D.EVENT[v.run.event].o.size()).filter(func(i): return v.can(D.EVENT[v.run.event].o[i]))
		if l and v.run.hp > v.stats().hp * .4: m.on_act("choose", l[randi() % l.size()])
		else: m.on_act("close", null)
	elif ui.now == "secured":
		print("   %s 확정: 보관 %d개 골드 %d | %.0f초" % [D.where(v.run) if v.run else "3막", v.save.items.size(), v.save.gold, clock])
		if v.moonlit(): m.on_act("moon", null)
		elif v.run: m.on_act("next", null)
		else:
			note(key)
			key = ""
			tally.win += 1
			print("   승리 %.0f초" % clock)
			m.on_act("home", null)
	elif ui.now == "fallen":
		fight = 0 # 지다 만 방은 재지 않는다
		lord = 0
		key = ""
		tally.die += 1
		print("   사망 (%s) %.0f초" % [key, clock])
		m.on_act("home", null)
	elif not m.arena.paused and v.run: play(dt)
	return false

func count_coin(v: Vault) -> void:
	var n := v.purse()
	if purse >= 0: coin["in" if n > purse else "out"] += absi(n - purse)
	purse = n

func note(k: String) -> void: # 방 하나를 끝냈다
	var s := k.get_slice(" ", k.get_slice_count(" ") - 1)
	if s == "보스" or s == "boss": s += k[0] # 막마다 따로
	if k and fight > 0:
		if s not in spent: spent[s] = [0.0, 0]
		spent[s][0] += fight
		spent[s][1] += 1
	lords += int(lord > 0)
	rage_seen += int(lord > 1)
	lord = 0
	fight = 0
func play(dt: float) -> void:
	var a: Arena = m.arena
	var v: Vault = m.v
	var h: Hero = a.hero
	var k := "%s %d방 %s" % [D.where(v.run), v.run.room + 1, v.run.kind]
	if k != key:
		if key: worst = maxf(worst, room_t)
		if god or OS.get_cmdline_user_args().has("say"): print("     %s  생명력 %.0f/%.0f 공격 %.0f  지난 방 %.0f초" % [k, h.hp, h.st.hp, h.st.atk, room_t])
		note(key)
		key = k
		room_t = 0
		best()
		h = a.hero
	room_t += dt
	if a.foes.any(func(f): return f.boss and f.born <= 0 if v.run.kind == "boss" else true): fight += dt
	for f in a.foes: if f.boss and v.run.kind == "boss": lord = maxi(lord, 2 if f.raged else 1)
	if god: h.hp = h.st.hp
	if room_t > 240:
		print("실패: 방에서 막힘 ", k, " 적 ", a.foes.size(), " 물결 ", a.waves.size(), " 문 ", a.gates.size())
		quit(1)
		return
	dodge -= dt
	var pad := a.pad
	pad.hold = false
	var near: Foe = null
	for f in a.foes:
		if f.gone(): continue
		if not near or f.p.distance_to(h.p) < near.p.distance_to(h.p): near = f
	var mv := Vector2.ZERO
	var goal_ := Vector2.INF # 모퉁이를 돌아갈 곳
	if near:
		var d := near.p - h.p
		var reach := 9.0 if h.far() else near.r + 2.0
		if d.length() > reach:
			mv = d.normalized()
			goal_ = near.p
		elif h.far() and d.length() < 5: mv = -d.normalized() + d.normalized().orthogonal() * side * .6
		else: pad.hold = true
		if d.length() < 5.5 or h.far():
			pad.hold = pad.hold or h.far()
			h.want.s1 = .1
			h.want.s2 = .1
			if a.foes.size() > 2 or near.boss: h.want.ult = .1
	elif a.thing and not a.thing_used and v.run.kind not in ["shop", "event"] or (a.thing and v.run.kind in ["shop", "event"] and not a.thing_near and room_t < 3): mv = (Vector2(0, 0) - h.p).normalized()
	elif a.gates and room_t > 2.5:
		goal_ = a.gates[0][1]
		mv = (goal_ - h.p).normalized()
	# 위험한 자리에서 비켜난다
	var plain := mv
	for o in a.zones:
		if not o.has("seen"): o.seen = not clumsy or randf() < .5
		if not o.seen: continue
		if o.t < .55 and (o.dmg > 0 or o.has("line")) and a.inside(o, h.p, h.r + .3):
			var out: Vector2 = h.p - o.p
			if o.has("line"): out = o.dir.orthogonal() * signf(o.dir.orthogonal().dot(out) + .01)
			elif o.has("in") and out.length() < o.r * .6: out = -out
			mv = out.normalized() if out.length() > .1 else Vector2.RIGHT
			pad.hold = false
			if o.t < .22 and dodge <= 0:
				h.want.dash = .1
				dodge = .35
			break
	for s in a.shots:
		if s.has("dmg") and s.p.distance_to(h.p) < 2.4 and s.v.dot(h.p - s.p) > 0:
			mv = s.v.orthogonal().normalized() * side
			if dodge <= 0 and randf() < (.05 if clumsy else .3):
				h.want.dash = .1
				dodge = .6
	if mv != plain: goal_ = Vector2.INF
	if goal_ != Vector2.INF and mv: mv = a.plan.way(h.p, goal_)
	if mv and a.blocked(h.p + mv * 1.4, .5): mv = mv.rotated(1.1 * side)
	if randf() < .01: side = -side
	pad.move = mv
