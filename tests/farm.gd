extends SceneTree
# 오래 파밍하면 어디까지 가는가: 싸움은 셈으로 대신하고, 줍고 팔고 두드리고 레벨을 올리는 일은 진짜 규칙으로 한다.
# godot --headless --path . -s tests/farm.gd -- [모험 수] [씨앗] [이기는 문턱]. 지나온 난이도마다 user://kit<난이도>.json을 남긴다 (tests/bot.gd의 save=)
# 세기 = 내 공격 / 적 생명력, 버팀 = 내 튼튼함 / 적 공격력. 난이도 1을 처음 깰 때를 1로 놓는다
var book := {}   # 난이도 묶음마다 [모험 수, {들고 난 골드}] 
var was := 0
const WALL := [1.5, 1.2, 1.5, 1.5, 1.75] # 봇으로 잰, 깨는 데 드는 세기 (tests/bot.gd)
var per := {}
func log_(v: Vault, k: String) -> void: # 지난번 뒤로 늘거나 준 골드를 k로 적는다
	var b: Array = book.get_or_add([1, 4, 8, 16, 32, 64, 999].filter(func(x): return x <= v.save.last)[-1], [0, {}])
	if k == "": b[0] += 1
	else: b[1][k] = b[1].get(k, 0.0) + (v.save.gold - was)
	was = v.save.gold
var since := {}   # 부위마다 [장비 번호, 낀 모험, 등급]
var made := [0, 0, 0, 0, 0, 0, 0, 0, 0] # 합성으로 얻은 랭크마다의 수
var still := false
var got_stone := 0 # 분해로 얻은 강화석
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
		was = v.save.gold
		log_(v, "")
		var won := true
		var s := 0.0
		for act in 3:
			v.run.act = act
			for j in 72 + act * 8: if v.rng.randf() < D.MOB_DROP * D.drops_up(tier): v.take(v.drop("mob"))
			for src in ["elite", "elite", "chest"]: if src == "chest" or v.rng.randf() < D.ELITE_DROP * D.drops_up(tier): v.take(v.drop(src))
			for r in ["fight", "elite", "horde", "event"]: v.jot(r)
			v.learn(roundi((160 * D.XP.mob + 4 * D.XP.elite) * D.lesson(tier))) # 막마다 잡는 수
			v.run.gold += roundi(900 * D.rich(v.run) * (1 + v.stats().gold / 100.0))
			wear(v)
			s = edge(v, act)
			if s * v.rng.randf_range(.8, 1.2) < WALL[mini(tier, WALL.size()) - 1] * bar:
				v.lose()
				won = false
				break
			v.run.stone += D.stones("elite", v.run) * 2 + D.stones("chest", v.run) + D.stones("boss", v.run)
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
		per[tier] = per.get(tier, 0) + 1
		tier = v.save.tier
		if v.save.tier not in seen: # 봇에게 물려줄 용사
			seen[v.save.tier] = 1
			v.write()
			if v.save.tier in [2, 4, 5, 7, 9, 11, 16, 20, 30, 40]: DirAccess.copy_absolute(v.path, "user://%s%d_%s.json" % [a[3] if a.size() > 3 else "kit", v.save.tier, a[1] if a.size() > 1 else "1"])
		if v.save.tier > shown and v.save.tier % (1 if v.save.tier < 12 else 5) == 0:
			shown = v.save.tier
			var g := v.at("weapon")
			print("모험 %4d | 난이도 %3d 레벨 %3d 전투력 %s 골드 %s 강화석 %s | 무기 %s %s급 +%d | 공격 %.2f 버팀 %.2f 행운 %d" % [i + 1, v.save.tier, v.save.level, Ui.num(v.force(v.stats())), Ui.num(v.save.gold), Ui.num(v.save.stone), D.RAR[g.r], D.QUAL[D.q(g)][0], g.plus, part(v, v.save.tier, 2)[0], part(v, v.save.tier, 2)[1], v.stats().luck])
	for r in worn_: print("아직 %s %.1f판째 (%d번)" % [D.RAR[r], worn_[r][0] / float(worn_[r][1]), worn_[r][1]])
	for r in lived: print("수명 %s %.1f판 (%d번)" % [D.RAR[r], lived[r][0] / float(lived[r][1]), lived[r][1]])
	for b in book: print("장부 난이도 %d~ 모험 %d: %s" % [b, book[b][0], ", ".join(book[b][1].keys().map(func(k): return "%s %.0f" % [k, book[b][1][k] / book[b][0]]))])
	print("난이도마다 든 판 수: %s" % [per.keys().map(func(k): return "%d:%d" % [k, per[k]])])
	print("남은 골드 %.0f 강화석 %d, 분해로 한 판에 %d개, 가장 싼 다음 강화 %d" % [v.save.gold, v.save.stone, got_stone / n, v.save.equip.values().map(func(x): return v.plus_cost(v.find(x))).min()])
	print("합성으로 만든 것 (한 판마다, F부터): %s" % [made.map(func(x): return snappedf(x / float(n), .01))])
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
	for o in v.join_all(): made[D.q(o.it)] += 1
	for x in v.recipes(): if Vault.ready(x): made[D.q(v.join(x[0].id).it)] += 1
	v.best_set()
	for it in v.heap(9): # 낀 것보다 등급이 낮은 것은 분해한다. 같은 등급부터는 합성하려고 모은다
		if it.r < v.at(it.slot).get("r", 0): got_stone += v.melt(it.id, false)
	while v.points() > 0: v.drill(["power", "body", "edge", "craft", "rich"][v.rng.randi() % 5], mini(v.points(), 3))
	v.hatch_all()
	log_(v, "펫")
	if v.save.pets:
		for p in v.save.pets: if not v.save.pet or D.PET[p].r > D.PET[v.save.pet].r: v.save.pet = p
	while v.save.gold > D.WARE.scroll.cost * 2 and v.save.scroll < 3 and v.save.tier > 5: v.save.scroll += 1; v.spend(roundi(D.WARE.scroll.cost))
	while v.save.gold > v.pull_cost("gear", 10) * 1.5 and v.spend(roundi(D.WARE.stones.cost)): v.save.stone += D.WARE.stones.give
	while v.save.tier < 6 and v.spend(roundi(D.WARE.stone.cost)): v.save.stone += D.WARE.stone.give
	log_(v, "강화석")
	for turn in 400: # 가장 싼 강화부터. +10 뒤로는 부서질 수 있어 조심한다
		var l: Array = v.save.equip.values().map(func(x): return v.find(x)).filter(func(x): return x and x.plus < (10 if x.r < 6 else 12) and not x.lock)
		if l.is_empty(): break
		l.sort_custom(func(x, y): return v.plus_cost(x) < v.plus_cost(y))
		if v.enhance(l[0].id, v.save.scroll > 0 and l[0].plus >= 9) == -1: break
	if v.pull_cost("gear", 10) * 3 < v.save.gold:
		v.pull("gear", 10)
		v.best_set()
	log_(v, "뽑기")
