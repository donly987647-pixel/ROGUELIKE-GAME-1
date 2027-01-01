extends SceneTree
# 오래 파밍하면 어디까지 가는가: 싸움은 셈으로 대신하고, 줍고 팔고 두드리고 레벨을 올리는 일은 진짜 규칙으로 한다.
# godot --headless --path . -s tests/farm.gd -- [모험 수] [씨앗] [이기는 문턱]. 지나온 난이도마다 user://kit<난이도>.json을 남긴다 (tests/bot.gd의 save=)
# 세기 = 내 공격 / 적 생명력, 버팀 = 내 튼튼함 / 적 공격력. 난이도 1을 처음 깰 때를 1로 놓는다
var book := {}   # 난이도 묶음마다 [모험 수, {들고 난 골드}] (장비 레벨 1의 값으로)
var was := 0
var unit := 1.0
func log_(v: Vault, k: String) -> void: # 지난번 뒤로 늘거나 준 골드를 k로 적는다
	var b: Array = book.get_or_add([1, 4, 8, 16, 32, 64, 999].filter(func(x): return x <= v.save.last)[-1], [0, {}])
	if k == "": b[0] += 1
	else: b[1][k] = b[1].get(k, 0.0) + (v.save.gold - was) / unit
	was = v.save.gold
var since := {}   # 부위마다 [장비 번호, 낀 모험, 등급]
var made := [0, 0, 0, 0, 0, 0, 0, 0, 0] # 합성으로 얻은 등급마다의 수
var still := false
var worn_ := {}   # 아직 끼고 있는 것
var lived := {}   # 등급마다 [낀 모험 수의 합, 바꾼 횟수] (난이도 1~10)
func age(v: Vault, i: int) -> void: # 한 점을 몇 판이나 입는가
	for s in v.save.equip:
		var it := v.find(v.save.equip[s])
		if not it or since.get(s, [-1])[0] == it.id: continue
		if s in since and v.save.tier <= 10:
			var o: Array = lived.get_or_add(since[s][2], [0, 0])
			o[0] += i - since[s][1]
			o[1] += 1
		since[s] = [it.id, i, it.r]
	if v.save.tier >= 10 and not still: # 난이도 10에 닿을 때까지 끼고 있는 것도 센다
		still = true
		for s in since:
			var o: Array = worn_.get_or_add(since[s][2], [0, 0])
			o[0] += i - since[s][1]
			o[1] += 1
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a else 200
	var v := Vault.new("user://farm%s.json" % (a[1] if a.size() > 1 else "1"))
	DirAccess.remove_absolute(v.path)
	DirAccess.remove_absolute(v.path + ".bak")
	v.load_file()
	v.rng.seed = int(a[1]) if a.size() > 1 else 1
	var bar := float(a[2]) if a.size() > 2 else 1.0
	var tier := 1
	var seen := {}
	var shown := 0
	for i in n:
		var k: String = D.KINDS[i % 3] if i % 4 == 0 else D.KINDS[0]
		v.arm(k)
		v.begin(tier)
		unit = D.grow(D.ilv(tier, 1))
		was = v.save.gold
		log_(v, "")
		var won := true
		var s := 0.0
		for act in 3:
			v.run.act = act
			for j in 72 + act * 8: if v.rng.randf() < D.MOB_DROP: v.take(v.drop("mob"))
			for src in ["elite", "elite", "chest"]: if src == "chest" or v.rng.randf() < D.ELITE_DROP: v.take(v.drop(src))
			for r in ["fight", "elite", "horde", "event"]: v.jot(r)
			v.learn(roundi(110 * D.lesson(tier)))
			v.run.gold += roundi(900 * D.grow(D.lv(v.run)) * (1 + v.stats().gold / 100.0))
			wear(v)
			s = edge(v, act)
			if s * v.rng.randf_range(.85, 1.15) < bar:
				v.lose()
				won = false
				break
			for j in D.BOSS_DROP: v.take(v.drop("boss"))
			v.secure()
			v.run.hp = 1
		log_(v, "주움")
		if won:
			v.win()
			log_(v, "완주")
			v.study_up()
			v.leave()
		town(v)
		age(v, i)
		if won: tier = v.save.tier if edge_at(v, v.save.tier) > bar * .8 else tier
		else: tier = maxi(1, tier - 1)
		if v.save.tier not in seen: # 봇에게 물려줄 용사
			seen[v.save.tier] = 1
			v.write()
			if v.save.tier in [2, 4, 5, 7, 9, 11, 16, 20, 30, 40]: DirAccess.copy_absolute(v.path, "user://%s%d_%s.json" % [a[3] if a.size() > 3 else "kit", v.save.tier, a[1] if a.size() > 1 else "1"])
		if v.save.tier > shown and v.save.tier % (1 if v.save.tier < 12 else 5) == 0:
			shown = v.save.tier
			var g := v.at("weapon")
			print("모험 %4d | 난이도 %3d 레벨 %3d 전투력 %s 골드 %s | 무기 %s %s급 +%d ilv %d | 공격 %.2f 버팀 %.2f 행운 %d" % [i + 1, v.save.tier, v.save.level, Ui.num(v.force(v.stats())), Ui.num(v.save.gold), D.RAR[g.r], D.QUAL[D.q(g)][0], g.plus, g.ilv, part(v, v.save.tier, 2)[0], part(v, v.save.tier, 2)[1], v.stats().luck])
	for r in worn_: print("아직 %s %.1f판째 (%d번)" % [D.RAR[r], worn_[r][0] / float(worn_[r][1]), worn_[r][1]])
	for r in lived: print("수명 %s %.1f판 (%d번)" % [D.RAR[r], lived[r][0] / float(lived[r][1]), lived[r][1]])
	for b in book: print("장부 난이도 %d~ 모험 %d: %s" % [b, book[b][0], ", ".join(book[b][1].keys().map(func(k): return "%s %.0f" % [k, book[b][1][k] / book[b][0]]))])
	print("남은 골드 %.0f" % (v.save.gold / D.grow(D.ilv(v.save.tier, 1))))
	print("맞추기 대신 합성: %s" % [made.map(func(x): return snappedf(x / float(n), .01))])
	print("끝 %d번 | 난이도 %d 레벨 %d 골드 %s 강화 %s 등급 %s" % [n, v.save.tier, v.save.level, Ui.num(v.save.gold), v.save.equip.values().map(func(x): return v.find(x).plus), v.save.equip.values().map(func(x): return D.RAR[v.find(x).r] + D.QUAL[D.q(v.find(x))][0])])
	quit()
func part(v: Vault, tier: int, act: int) -> Array:
	var m := Vault.might(v.stats())
	return [m[0] / D.foe_hp(tier, act) / 7.2 * [.42, .65, 1.0][act], m[1] / D.foe_dmg(tier, act) / 52.0 * [.55, .78, 1.0][act]]
func edge(v: Vault, act: int) -> float:
	var p := part(v, v.run.tier, act)
	return pow(p[0], .55) * pow(p[1], .45)
func edge_at(v: Vault, tier: int) -> float:
	var p := part(v, tier, 1)
	return pow(p[0], .55) * pow(p[1], .45)
func wear(v: Vault) -> void:
	for s in D.SLOTS:
		var top := v.force(v.stats())
		for it in v.run.bag + v.save.items if v.run else v.save.items:
			if it.slot != s or s == "weapon" and it.kind != v.at("weapon").kind: continue
			var p := v.force(v.stats(it))
			if p > top:
				top = p
				v.equip(it.id)
func town(v: Vault) -> void:
	v.best_set()
	for o in v.join_all(): made[o.r] += 1
	for x in v.recipes(): if Vault.ready(x) and x[0].r >= 3: made[v.join(x[0].id).r] += 1
	v.best_set()
	var new := D.ilv(v.save.tier, 0) - 10
	for it in v.heap(3): if it.ilv < new: v.sell(it.id, false) # 재료로 모으다가 낡으면 판다
	log_(v, "팔기")
	while v.points() > 0: v.drill(["power", "body", "edge", "craft", "rich"][v.rng.randi() % 5], mini(v.points(), 3))
	v.hatch_all()
	log_(v, "펫")
	if v.save.pets:
		for p in v.save.pets: if not v.save.pet or D.PET[p].r > D.PET[v.save.pet].r: v.save.pet = p
	for turn in 400: # 가장 싼 강화부터. +10 뒤로는 부서질 수 있어 조심한다
		var l: Array = v.save.equip.values().map(func(x): return v.find(x)).filter(func(x): return x and x.plus < (10 if x.r < 5 else 15) and not x.lock)
		if l.is_empty(): break
		l.sort_custom(func(x, y): return v.plus_cost(x) < v.plus_cost(y))
		if v.enhance(l[0].id) == -1: break
	log_(v, "강화")
	if v.pull_cost("gear", 10) * 3 < v.save.gold:
		v.pull("gear", 10)
		v.best_set()
	log_(v, "뽑기")
