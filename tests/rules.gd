extends SceneTree
# godot --headless --path . -s tests/rules.gd
var bad := 0
const F := "user://test_rules.json"

func ok(c: bool, t: String) -> void:
	print(("  통과 " if c else "  실패 ") + t)
	if not c: bad += 1

func fresh() -> Vault:
	for e in ["", ".bak", ".tmp"]:
		if FileAccess.file_exists(F + e): DirAccess.remove_absolute(F + e)
	var v := Vault.new(F)
	v.rng.seed = 7
	return v

func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	for src in D.RELIC_DROP:
		var c := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
		for i in 100000: c[Loot.pull(Loot.relic_odds(src), rng)] += 1
		ok(range(10).all(func(i): return absf(c[i] / 1000.0 - D.RELIC_DROP[src][i]) < .5), "유물 %s %s" % [src, c.map(func(x): return x / 1000.0)])
	print("드랍 확률 (각 10만 회)")
	for src in D.DROP:
		var c := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
		for i in 100000: c[Loot.rarity(src, 0, 0, rng)] += 1
		var good := true
		for i in 10: good = good and absf(c[i] / 1000.0 - D.DROP[src][i]) < .5
		ok(good, "%s %s" % [src, c.map(func(x): return x / 1000.0)])
	for src in ["mob", "elite", "chest"]: ok(range(9).all(func(i): return D.DROP[src][i] > D.DROP[src][i + 1]), "%s: 낮은 등급일수록 자주 나온다" % src)
	for a in [["mob", 9, 300.0, 999], ["boss", 99, 300.0, 999], ["elite", 1, 0.0, 30], ["pull", 9, 300.0, 999]]:
		var o := Loot.odds(a[0], a[2], a[3])
		ok(absf(o.reduce(func(x, y): return x + y) - 100) < .001 and o.min() >= 0, "합계 100: %s" % [o])
	var high := func(p: int) -> float: return Loot.odds("mob", 0, p).slice(4).reduce(func(x, y): return x + y)
	ok(is_equal_approx(high.call(10), high.call(0) + 10 * D.PITY_STEP) and is_equal_approx(high.call(5000), high.call(0) + D.PITY_MAX), "불운 보정 +%.3f%%p, 최대 +%d%%p" % [D.PITY_STEP, D.PITY_MAX])
	for tier_ in [1, 10]: # 유적 등급 이상은 두세 번 모험하면 한 번쯤
		var got_ := 0
		var bad_ := 0
		for i in 2000:
			for src in ["mob", "elite", "chest", "boss"]:
				for k in {"mob": 7, "elite": 4, "chest": 3, "boss": D.BOSS_DROP * 3}[src]:
					var top_ := Loot.rarity(src, 0, bad_, rng) >= 4
					got_ += int(top_)
					bad_ = 0 if top_ else bad_ + 1
		print("     난이도 %d: 유적 이상 %.1f판에 하나" % [tier_, 2000.0 / got_])
		ok(2000.0 / got_ > 1.3 and 2000.0 / got_ < 3.5, "유적 등급 이상은 몇 판에 하나")
	var where := {}
	for src in ["mob", "elite", "chest", "boss", "pull"]:
		for act in 5: # 지역 셋, 구름섬, 숨은 막
			for r in [3, 4, 5, 6, 7, 8, 9]:
				for i in 400:
					for t in [1, 2, 3]:
						var u: String = D.UNIQ[Loot.pick_unique(src, r, act, rng)].src
						if u.begins_with("boss") and (src != "boss" or u != "boss%d" % (act + 1)): where.boss = 1
						if u == "night" and (src != "boss" or act != D.NIGHT or r != 6): where.night = 1
						if u == "shop" and src != "pull": where.shop = 1
						if u.begins_with("set") and (r != 4 or u not in ["set%d" % (act + 1 if act < 3 else 6)] + D.SET_ANY.map(func(x): return "set%d" % x)): where.set = 1
						if (u == "origin") != (r == 9) or (u == "myth") != (r == 8) or (u == "ancient") != (r == 7): where.origin = 1
						if u.begins_with("b_"): where.b = 1
	ok(where.is_empty(), "전용템은 정해진 곳에서만 %s" % where)
	for r in 10:
		var it := Loot.plain("ring", r, rng) if r < 3 else Loot.unique(D.UNIQ.keys().filter(func(k): return D.UNIQ[k].r == r and (D.UNIQ[k].slot == "ring" or r >= 7))[0], rng)
		var ks := {}
		for a in it.aff: ks[a[0]] = 1
		ok(it.aff.size() == D.AFF_N[r] and ks.size() == it.aff.size(), "%s 옵션 %d개, 겹침 없음" % [D.RAR[r], it.aff.size()])
	ok(D.UNIQ.size() > 300 and range(3, 10).all(func(x): return D.UNIQ.values().any(func(u): return u.r == x)), "고유 장비 %d가지" % D.UNIQ.size())

	print("전리품 확정")
	var v := fresh()
	var sword: int = v.save.equip.weapon
	v.begin(1)
	var a := Loot.unique("windblade", rng); v.stamp(a); v.take(a); v.equip(a.id)
	v.run.gold = 100
	var got := v.secure()
	ok(got.gold == 100 and v.save.gold == 100 and v.save.equip.weapon == a.id and v.run.bag.is_empty(), "1막 보스 처치 → 골드와 장비 확정")
	Run.next_act(v)
	var b := Loot.plain("ring", 2, rng); v.stamp(b); v.take(b); v.equip(b.id)
	var bw := Loot.plain("weapon", 2, rng, "bow"); v.stamp(bw); v.take(bw); v.equip(bw.id)
	v.run.gold = 300; v.run.stone = 4
	v.lose()
	ok(v.save.gold == 400 and v.save.stone == 4 and int(v.find(b.id).is_empty()) + int(v.find(bw.id).is_empty()) == 1 and not v.run, "2막 사망 → 골드와 강화석은 들고 오고 2막 장비는 절반만 사라짐")
	ok((v.save.equip.weapon == a.id) == v.find(bw.id).is_empty() and v.save.equip.has("ring") != v.find(b.id).is_empty(), "잃은 장비 대신 원래 장비로, 지킨 것은 그대로 낀다")
	ok(not v.find(sword).is_empty(), "처음부터 있던 장비는 안전")
	for n_ in [0, 1, 5, 8]: # 절반, 홀수면 하나를 더 지킨다
		v = fresh(); v.begin(1); var had_: int = v.save.items.size()
		for i in n_:
			var x_ := Loot.plain("ring", 1, rng); v.stamp(x_); v.take(x_)
		var bag_: int = v.run.bag.size(); var out_ := v.lose()
		ok(out_.items.size() == bag_ / 2 and v.save.items.size() == had_ + bag_ - bag_ / 2 and out_.kept.all(func(i): return not v.find(i.id).is_empty()), "주운 장비 %d개 가운데 %d개만 잃는다" % [bag_, out_.items.size()])
	v = fresh(); sword = v.at("weapon").id
	v.begin(1); v.equip(sword); v.lose()
	ok(v.save.equip.weapon == sword, "판 도중 바꿔 낀 확정 장비는 유지")

	print("불운 보정과 죽음")
	v = fresh(); v.save.pity = 30; v.begin(1); v.run.pity = 0; v.lose()
	ok(v.save.pity == 30, "전설을 잃으면 보정 복구")
	v.begin(1); v.run.pity = 44; v.lose()
	ok(v.save.pity == 44, "전설 없이 죽으면 쌓인 보정 유지")
	v.begin(1); v.run.pity = 2; v.secure()
	ok(v.save.pity == 2, "확정하면 새 값")

	print("저장")
	v = fresh(); v.save.gold = 5000; v.begin(1); v.run.kind = "shop"; v.stock(); v.run.gold = 10; v.checkpoint()
	var at_ := range(v.run.wares.size()).filter(func(i): return v.run.wares[i].k == "stone")[0] as int
	var cost := v.ware_cost(v.run.wares[at_]); var n0: int = v.run.wares[at_].n
	ok(not v.buy_ware(at_).is_empty() and v.save.gold == 5010 - cost and v.run.stone == D.WARE.stone.give and v.save.stone == 0, "모은 골드부터 쓴다. 던전에서 산 강화석은 이번 모험의 것")
	var w := Vault.new(F)
	ok(w.save.gold == 5010 - cost and w.run.stone == D.WARE.stone.give and w.run.wares[at_].n == n0 - 1, "산 뒤 앱을 꺼도 골드와 물건이 맞다")
	w.run.gold += 777; w.write()
	ok(Vault.new(F).run.gold == 0, "방 도중에 끄면 방의 시작 상태로")
	w.write()
	var f := FileAccess.open(F, FileAccess.WRITE); f.store_string("{깨짐"); f.close()
	ok(Vault.new(F).save.gold == 5010 - cost, "저장 파일이 깨지면 백업으로")

	print("보관함·강화")
	v = fresh()
	for i in 185: v.own(Loot.plain("helm", 0 if i < 100 else 2, rng))
	v.save.items[5].lock = true
	var keep: int = v.save.items[5].id
	v.begin(1)
	var top := Loot.unique("doom", rng); v.stamp(top); v.take(top)
	got = v.secure()
	ok(v.save.items.size() == 5 + 185 + 1 and v.find(keep) and v.find(top.id) and v.at("weapon") and v.save.gold == 0, "가방에는 끝이 없다: 하나도 팔리거나 버려지지 않는다")
	v.leave()
	print("분해·코스튬")
	var x: Dictionary = v.save.items.filter(func(i): return not v.safe(i))[0]
	v.save.gold = 0; v.save.stone = 0
	var g := v.melt(x.id)
	ok(g == v.value(x) and v.save.stone == g and v.save.gold == 0 and not v.find(x.id) and v.tally("sold") == 1 and v.melt(v.save.equip.weapon) == 0, "분해하면 강화석을 받고, 입은 장비는 분해하지 못한다")
	ok(not v.has_method("sell") and not v.has_method("rebuy"), "장비를 파는 길은 없다")
	ok(range(8).map(func(q_): return v.value({"r": 0, "q": q_, "plus": 0})) == [1, 3, 9, 27, 81, 243, 729, 2187], "일반 등급 분해: F급 1개, E급 3개, D급 9개 …")
	ok(str(v.news()) == "[\"berry\", \"pudding\"]" and v.news().is_empty() and not v.put_on("dragon"), "1막 보스와 신화 확정으로 둘이 풀리고, 얻지 못한 옷은 못 입는다")
	v.save.n.boss2 = 1
	var atk0: float = v.stats().atk
	ok(v.news() == ["dragon"] and v.put_on("dragon") and v.stats().atk > atk0 and v.stats().fx.has("burn"), "보스를 잡으면 코스튬이 풀리고, 입으면 강해진다")
	v.save.gold = 4000
	ok(v.buy_costume("boba") and v.save.gold == 0 and not v.buy_costume("boba"), "코스튬 구입")
	v.save.costume = "chef"
	ok(D.COSTUME.values().all(func(c): return Atlas.AT.has(c.ic)), "칭호마다 그림이 있다")
	var old_ := FileAccess.open(F, FileAccess.WRITE) # 마을이 없던 때의 저장
	var o_ := v.save.duplicate(true)
	for k in ["costume", "costumes", "n"]: o_.erase(k)
	o_.items = []
	for i in 150: o_.items.append(Loot.plain("ring", 1, rng).merged({"id": 9000 + i}, true))
	for i in o_.items: i.erase("x")
	o_.equip = {}
	o_.run = {}
	o_.wins = 1
	o_.stash = o_.items.slice(100) # 창고가 있던 때의 저장
	o_.items = o_.items.slice(0, 100)
	o_.stash_up = 2
	o_.bag_up = 1
	o_.gold = 0
	old_.store_string(JSON.stringify(o_))
	old_.close()
	var z := Vault.new(F)
	ok(z.save.items.size() == 152 and z.save.items.filter(func(i): return i.id >= 9000).size() == 150 and not z.save.has("stash") and z.save.gold > 0 and "dragon" in z.news() and Atlas.AT.has(Icon.of(z.save.items[0])), "옛 저장: 창고의 것도 하나도 잃지 않고 가방으로 모이고, 칸을 넓힌 골드는 돌아온다"); v.save.gold = 100000000
	var fails := 0
	v.save.stone = 1000000; v.save.scroll = 1000
	var gold9: int = v.save.gold
	var used_ := 0
	for i in 400:
		var p: int = v.find(top.id).plus
		if p >= 10: break
		var r := v.enhance(top.id, p >= 5)
		used_ += int(p >= 5)
		if r == 0:
			fails += 1
			if v.find(top.id).plus != p: bad += 1
	ok(v.find(top.id).plus == 10 and fails > 0 and v.save.gold == gold9, "강화석으로 +10까지, 실패 %d번에도 장비 그대로. 골드는 들지 않는다" % fails)
	ok(v.save.scroll == 1000 - used_ and used_ > 4, "주문서는 성공하든 실패하든 한 장씩 사라진다 (%d장)" % used_)
	top.lock = true
	var g0: int = v.save.stone
	ok(v.risky(top) and v.enhance(top.id) == -1 and v.save.stone == g0, "잠근 장비는 부서질 수 있는 강화를 하지 않는다")
	top.lock = false
	for i in D.PLUS.size():
		if D.PLUS[i][0] + D.PLUS[i][1] > 100 or i and (D.PLUS[i][0] > D.PLUS[i - 1][0] or D.PLUS[i][1] < D.PLUS[i - 1][1] or Vault.fee(top, i) <= Vault.fee(top, i - 1)) or (i < 5) != (D.PLUS[i][1] == 0): bad += 1
	v.save.stone = 1 << 40
	var hit := [0, 0, 0] # 실제로 +15에서 3천 번 두드려 본다
	for i in 3000:
		var q := Loot.plain("ring", 0, rng); q.plus = 15; v.own(q)
		hit[[1, 0, -2].find(v.enhance(q.id))] += 1
		v.save.items.erase(q)
	ok(absf(hit[0] / 30.0 - D.PLUS[15][0]) < 3 and absf(hit[2] / 30.0 - D.PLUS[15][1]) < 2, "+5부터 조금씩 부서질 수 있다. +15에서 성공·실패·파괴 %s%%" % [hit.map(func(n): return n / 30.0)])
	var broke := 0
	var broke0 := v.tally("broken")
	var tops := 0
	for i in 300: # 부서지면 사라지고 강화석 조각을 건진다. 무기를 부숴도 빈손이 되지 않는다
		var axe := Loot.plain("weapon", 1, rng, "bow"); axe.plus = 19; v.own(axe); v.equip(axe.id)
		v.save.stone = 999999
		var m0: int = v.save.stone - v.plus_cost(axe)
		var r := v.enhance(axe.id)
		if r == -2:
			broke += 1
			if v.find(axe.id) or v.save.stone != m0 + v.scrap(axe) or v.at("weapon").get("kind", "") != "bow": bad += 1
		elif r == 1:
			tops += 1
			if axe.plus != 20 or v.enhance(axe.id) != -1: bad += 1
		elif r != 0 or axe.plus != 19: bad += 1
		v.save.items.erase(axe)
	ok(broke > 15 and tops > 15 and v.tally("broken") == broke + broke0 and v.tally("top_plus") == 20, "+20: 300번 중 성공 %d, 파괴 %d" % [tops, broke])
	for r in 10: for n in 20: # 강화한 것을 분해하면 든 강화석의 70%가 돌아온다. 강화석은 단계마다 확 늘어난다
		var w0 := {"r": r, "plus": n}; var w1 := {"r": r, "plus": n + 1}
		var back_ := v.value(w1) - v.scrap(w1)
		if absf(back_ - Vault.spent(w1, n + 1) * .7) > 1 or v.value(w1) <= v.value(w0) or Vault.fee(w1, n + 1) < Vault.fee(w0, n) * 1.3: bad += 1
	var old: Array = v.find(top.id).aff[1].duplicate()
	ok(v.reroll(top.id, 1) and v.find(top.id).aff[1][0] != old[0], "옵션 하나만 다시 뽑기")
	v.begin(1); v.leave(); v.save.n.edge = 0 # 강화 나눔이 섞이지 않게
	var nw := Loot.unique("doom", rng); v.own(nw); v.equip(top.id)
	nw.plus = 10; top.plus = 0; ok(not v.has_method("move_plus"), "강화는 다른 장비로 옮길 수 없다")
	var pw := v.force(v.stats()); v.best_set()
	ok(v.force(v.stats()) > pw and v.best_set() == 0 and v.at("weapon").kind == "great", "가장 강하게 입기: 무기 종류는 그대로")
	v.save.stone = 0
	ok(v.enhance(v.save.items[0].id) == -1 and v.save.stone == 0, "강화석이 없으면 강화 불가")
	ok(v.melt(v.save.equip.weapon) == 0, "착용 장비는 분해할 수 없다")

	print("품질과 무기 돌려 쓰기")
	var qn := [0, 0, 0, 0, 0, 0, 0, 0]
	for i in 80000: qn[Loot.quality(rng)] += 1
	ok(range(8).all(func(i): return absf(qn[i] / 800.0 - D.QUAL[i][2]) < 1.2), "품질 확률이 적힌 대로 나온다 %s" % [qn])
	var f0 := Loot.unique("bloodhelm", rng, 0); var ss := Loot.unique("bloodhelm", rng, 7)
	ok(ss.base.hp > f0.base.hp * 1.6 and v.value(ss) > v.value(f0) * 2, "같은 장비라도 SS급이 F급보다 세고 비싸다")
	v = fresh()
	var old_it := Loot.unique("bloodhelm", rng); old_it.erase("q"); var hp9: int = old_it.base.hp; v.own(old_it); v.reseat()
	ok(D.quality(old_it) == "C급" and old_it.base.hp == hp9, "품질이 없던 때의 장비는 C급이고 그대로다")
	v = fresh(); v.arm("bow"); v.begin(1)
	ok(v.run.rested == 0, "처음에는 쉰 기운이 없다")
	v.run.banked = 1; v.leave()
	ok(v.rested("bow") == 0 and v.rested("sword") == 1 and v.rested("wand") == 1, "쓴 무기 말고 모두 기운이 쌓인다")
	var all0: float = v.stats().all
	v.arm("wand"); v.begin(1)
	ok(v.stats().all == all0 + D.REST_UP.all and v.stats().luck >= D.REST_UP.luck, "쉰 무기를 들면 그 모험 동안 세다")
	v.leave()
	ok(v.rested("wand") == 1, "보스를 못 잡고 나오면 기운이 줄지 않는다")
	var atk1: float = v.stats().atk
	v.save.skilled.great = 3
	ok(v.master("great") == 1 and v.stats().atk > atk1 and D.mastery(9999) > D.MASTERY.size() + 10, "대검 숙련이 마법봉을 들 때도 통한다")
	var hi := Loot.plain("weapon", 2, rng, "great"); hi.plus = 10; v.own(hi); v.save.n.edge = 10
	var lo := Loot.plain("weapon", 2, rng, "bow"); v.own(lo); var price := v.value(lo)
	ok(v.plus_of(lo) == 7, "강화 나눔: +10이면 다른 무기도 +7만큼 낸다")
	v.equip(lo.id)
	ok(lo.plus == 7 and absi(v.value(lo) - price) <= 1, "거저 오른 강화는 분해할 때 쳐주지 않는다")
	v = fresh()
	for i in 60: v.own(Loot.roll("boss", i % 3, 0, 0, rng))
	var mi := {}
	for how in D.AIM: mi[how] = Vault.might(v.stats({}, v.best_kit(how)))
	var shown_ := {}
	for how in D.AIM: v.save.opt.aim = how; shown_[v.force(v.stats())] = 1
	v.save.opt.aim = "even"
	ok(shown_.size() == 1, "입는 방식을 바꿔도 같은 차림의 전투력은 같다")
	ok(mi.fight[0] >= mi.even[0] and mi.even[0] >= mi.live[0] and mi.live[1] >= mi.even[1] and mi.even[1] >= mi.fight[1], "공격형은 더 때리고 생존형은 더 버틴다")
	var eb := v.best_kit("even"); var ep := Vault.power(v.stats({}, eb))
	var beat := 0
	for i in v.save.items: if not (i.slot == "weapon" and i.kind != eb.weapon.kind) and Vault.power(v.stats(i, eb)) > ep: beat += 1
	ok(ep >= Vault.power(v.stats({}, v.best_kit("fight"))) and ep >= Vault.power(v.stats({}, v.best_kit("live"))), "가장 강하게가 전투력도 가장 높다")
	var start_ := fresh(); var even_ := {}
	for k in D.KINDS: start_.arm(k); even_[start_.force(start_.stats())] = 1
	ok(even_.size() == 1 and start_.save.items.size() == 5, "처음 받는 무기 다섯은 전투력이 모두 같다 %s" % [even_.keys()])
	var all_up := true
	for k in [["crit", 20], ["critd", 30], ["aspd", 20], ["skill", 30], ["cdr", 10], ["all", 10], ["armor", 30], ["guard", 10], ["hp", 30], ["atk", 5], ["mspd", 10], ["heal", 1]]:
		var s_ := start_.stats(); var was_p := Vault.power(s_); s_[k[0]] += k[1]; all_up = all_up and Vault.power(s_) > was_p
	ok(all_up, "치명타, 공격 속도, 스킬, 방어력, 받는 피해 감소 모두 전투력을 올린다")
	for k in D.KINDS:
		for r_ in 10: for q_ in 8:
			var a9 := Loot.plain("weapon", mini(r_, 2), rng, k, q_); var b9 := Loot.plain("weapon", mini(r_, 2), rng, "sword", q_)
			all_up = all_up and a9.base == b9.base
	ok(all_up, "등급과 랭크가 같으면 어느 무기든 기본 공격력이 같다")
	ok(beat == 0, "추천한 한 벌은 어느 하나를 바꿔도 더 세지지 않는다")

	print("세트")
	for k in D.SETS:
		v = fresh()
		var ids: Array = D.UNIQ.keys().filter(func(i): return D.UNIQ[i].get("set", "") == k)
		var pow0 := v.force(v.stats())
		var on := []
		for i in ids:
			var it := Loot.unique(i, rng); it.aff = []; v.own(it); v.equip(it.id)
			var st := v.stats()
			on.append(D.SETS[k][2].s.keys().all(func(x): return st[x] >= D.SETS[k][2].s[x]) and D.SETS[k][4].fx.all(func(x): return st.fx.has(x)))
		ok(ids.size() == 5 and on == [false, false, false, true, true] and v.stats().sets[k] == 5 and v.force(v.stats()) > pow0, "%s: 네 개를 모으면 깨어난다" % D.SETS[k].n)
	v = fresh()
	for i in D.UNIQ: if D.UNIQ[i].get("set", "") == "berry": v.own(Loot.unique(i, rng))
	v.best_set()
	ok(v.stats().sets.get("berry", 0) >= 4, "가장 강하게 입기가 세트를 맞춘다")
	print("유물과 도감")
	v = fresh(); v.begin(1)
	var clean := true
	for i in 40:
		var l := v.relic_choices("boss" if i % 9 == 0 else "room")
		if l.size() != (4 if v.run.relics.has("dice") else 3): clean = false
		for a_ in l.size(): if l[a_] in l.slice(a_ + 1) or v.run.relics.has(l[a_]): clean = false
		v.relic(l[0])
	ok(clean, "카드는 겹치지 않고 한도를 넘지 않는다")
	for k_ in D.RELIC: v.run.relics[k_] = 1
	ok(v.relic_choices("room").is_empty() and v.stats().fx.size() > 20, "다 모으면 빈손이고 효과가 모두 켜진다")
	ok(D.RELIC.keys().all(func(id): return Atlas.AT.has("r_" + id)) and Ui.pages().all(func(p): return Atlas.AT.has("i_" + p[0])) and D.RELIC.size() >= 150 and Ui.pages().size() >= 360, "유물 %d개와 장비 %d개에 저마다 그림이 있다" % [D.RELIC.size(), Ui.pages().size()])
	v.save.codex = {}; v.leave(); v.own(Loot.unique("doom", rng)); v.own(Loot.plain("helm", 1, rng))
	ok(v.save.codex.has("doom") and v.save.codex.keys().any(func(i): return i.begins_with("helm1")) and Ui.pages().filter(func(p): return v.save.codex.has(p[0])).size() == 2, "얻은 장비만 도감에 남는다")
	print("방 구성 (300막)")
	var shops := 0; var fine := true
	for i in 300:
		v.begin(1 + i % 4)
		var seen := false
		while true:
			var ds := Run.doors(v.run, rng)
			if ds.size() == 2 and ds[0] == ds[1]: fine = false
			if "shop" in ds: seen = true
			Run.enter(v, ds[rng.randi() % ds.size()])
			if v.run.kind == "boss": break
		if v.run.room != D.ROOMS: fine = false
		if seen: shops += 1
		v.leave()
	ok(fine and shops == 300, "방 3개 뒤 보스, 상점 문은 막마다 나옴")
	v.begin(1); v.secure()
	ok(v.win() and v.save.tier == 2 and not v.win(), "3막 클리어 → 다음 난이도 한 번만 열림")
	print("겉모습")
	for s_ in D.SLOTS: # 장비마다, 등급마다, 랭크마다 그려지는 모습이 달라야 한다
		if s_ == "ring": continue
		var seen_ := {}
		var twin_ := []
		for id_ in D.UNIQ.keys().filter(func(k): return D.UNIQ[k].slot == s_):
			var key_ := str(Hero.outfit({s_: id_}, {s_: [4, 3]}))
			if seen_.has(key_): twin_.append([id_, seen_[key_]])
			seen_[key_] = id_
		ok(twin_.is_empty(), "%s: 이름이 다르면 모습도 다르다 %s" % [s_, twin_])
		var by_ := {}
		for r_ in 10: for q_ in 8: by_[str(Hero.outfit({s_: s_ + "0" if s_ != "weapon" else "sword0"}, {s_: [r_, q_]}))] = 1
		ok(by_.size() == 80, "%s: 등급 10가지와 랭크 8가지가 모두 다르게 보인다 (%d)" % [s_, by_.size()])
	print("레벨")
	v = fresh(); v.begin(1); v.jot("fight"); v.jot("elite"); v.run.gold = 50; v.lose()
	ok(v.save.level == 1 and v.save.xp == D.GAIN.fight + D.GAIN.elite and v.save.gold == 50, "져도 경험과 골드는 남는다")
	v.begin(1); v.jot("fight"); v.checkpoint(); v.jot("fight"); v.write(); w = Vault.new(F)
	ok(w.run.xp == D.GAIN.fight and range(1, w.save.level).reduce(func(s, i): return s + D.xp_need(i), 0) + w.save.xp == D.GAIN.fight * 2 + D.GAIN.elite, "방 도중에 껐다 켜도 경험이 불어나지 않는다")
	w.leave(); v = fresh(); v.begin(1); var bare_ := v.stats(); v.learn(D.xp_need(1) + 5)
	ok(v.save.level == 2 and v.save.xp == 5 and v.stats().atk > bare_.atk and v.study_up() == 1 and v.study_up() == 0 and v.save.xp == 5, "모험 중에 레벨이 바로 오르고, 정산에서 두 번 세지 않는다")
	v.run.erase("ups"); v.run.xp = D.xp_need(2); ok(v.study_up() == 1 and v.save.level == 3, "바로 배우기 전에 시작한 모험의 경험도 정산에서 받는다"); v.leave()
	v = fresh(); v.save.tier = 1
	ok(v.pull_cost("gear") == 1000 and v.pull_cost("gear", 10) == 9000 and [Vault.clean(213), Vault.clean(238), Vault.clean(1130), Vault.clean(2700), Vault.clean(48200)] == [200, 250, 1100, 2500, 50000], "장비 뽑기는 1,000골드이고 값은 언제나 딱 떨어진다")
	v.save.n.erase("wide"); var myth_ := Loot.unique("doom", rng); myth_.base.atk = 1000; v.own(myth_); v.widen(); var did_: int = myth_.base.atk; v.widen()
	v.save.n.erase("par"); v.level(); ok(did_ == roundi(1000 * D.RAR_MUL[myth_.r] / D.WIDER[myth_.r]) and myth_.base.atk == Loot.unique("doom", rng).base.atk, "옛 장비도 지금 나오는 것과 똑같은 힘이 된다")
	v = fresh()
	var s0 := v.stats()
	var need := 0
	for i in range(1, 40): need += D.xp_need(i)
	ok(v.grow(need) >= 39 and v.save.level == 40 and v.points() == 39, "레벨 40까지: 점수 %d" % v.points())
	var s1 := v.stats()
	ok(s1.atk > s0.atk * 1.2 and s1.hp > s0.hp * 1.05 and s1.hp < s0.hp * 1.3 and D.SKILL.keys().all(v.knows), "레벨이 오르면 강해지고 기술을 모두 배운다")
	v.begin(1); ok(v.run.again == D.AGAIN and v.run.lunch == 0, "첫 모험은 바로 싸운다"); v.leave()
	v.save.kills = 9; v.begin(1); ok(v.run.lunch == 1, "다음부터는 유물 하나를 고르고 떠난다"); v.leave()
	print("끝없는 파밍")
	var far_up := true
	for t_ in range(1, 400): far_up = far_up and D.tier_hp(t_ + 1) > D.tier_hp(t_) and D.tier_dmg(t_ + 1) > D.tier_dmg(t_) and D.tier_hp(t_ + 1) / D.tier_hp(t_) < 3.2
	ok(far_up, "난이도 400까지 언제나 적이 더 세진다")
	ok(absf(D.drops_up(10) - 1.135) < .001 and absf(D.gold_up(10) - 1.18) < .001 and D.drops_up(1) == 1.0 and D.gold_up(1) == 1.0, "난이도가 오르면 장비와 골드는 아주 조금만 늘어난다")
	var far_ := Loot.unique("doom", rng, 7); far_.plus = 20
	ok(v.value(far_) > 0 and Vault.fee(far_, 19) > 0 and Loot.odds("boss", 300.0).all(func(x): return x >= 0) and absf(Loot.odds("boss", 300.0).reduce(func(x, y): return x + y, 0.0) - 100) < .1, "숫자가 넘치지 않는다 (난이도 400의 값 %s)" % Ui.num(v.value(far_)))
	print("전리품 천장")
	for src in ["mob", "elite", "chest", "boss", "pull"]:
		var was_ := Loot.odds(src)
		var good_ := true
		for t_ in range(1, 120):
			var o := Loot.odds(src, t_ * 2.0)
			good_ = good_ and Loot.tops(o) <= D.cap(src)[0] + .001 and absf(o.reduce(func(x, y): return x + y, 0.0) - 100) < .001 and o.min() >= 0
			good_ = good_ and o[6] >= was_[6] - .001 and Loot.tops(o) >= Loot.tops(was_) - .001 and o[0] + o[1] + o[2] <= was_[0] + was_[1] + was_[2] + .001
			was_ = o
		ok(good_, "%s: 유적 이상은 %d%%까지, 행운이 늘어 나빠지는 것은 없다" % [src, D.cap(src)[0]])
	print("골드와 강화석의 들고 남")
	var per_ := 0.0
	for i in 4000: per_ += v.value(Loot.roll(D.GACHA.gear.src, rng.randi() % 3, 0, 0, rng))
	per_ /= 4000
	ok(per_ / D.GACHA.gear.cost < D.WARE.stone.give / D.WARE.stone.cost and per_ * 30 < Vault.spent({"r": 4}, 15), "뽑아서 분해하는 것보다 강화석을 사는 것이 싸다: 1,000 G에 강화석 %.0f개, 사면 %.0f개. 유적을 +15까지 올리는 데는 %.0f개가 든다" % [per_, D.GACHA.gear.cost * D.WARE.stone.give / D.WARE.stone.cost, Vault.spent({"r": 4}, 15)])
	ok(D.WARE.scroll.cost == 5000, "파괴방지 주문서는 5,000 G")
	ok(D.lesson(40) > D.lesson(1) and D.lesson(40) < 2, "경험치도 난이도를 따라 조금 늘어난다")
	var made_ := [0, 0]
	for i in 20000: for j in 2: made_[j] += int(Loot.quality(rng, true, 0.0 if j == 0 else 1.5) >= 6)
	ok(made_[1] > made_[0] * 1.4 and Loot.spill("mob", 0.0, 0) == 0, "넘친 행운은 S 이상을 늘린다 (%.1f%% → %.1f%%)" % [made_[0] / 200.0, made_[1] / 200.0])
	v = fresh(); v.save.gold = 100000; v.save.n.erase("flat"); v.save.n.calm = 1; var past_ := Loot.unique("doom", rng, 4); var new_: int = past_.base.atk; past_.ilv = 37; past_.base.atk = roundi(new_ * v.grew(37, 2) * D.QUAL_WAS[4] / D.QUAL[4][1]); v.own(past_); v.write(); w = Vault.new(F)
	ok(absf(w.find(past_.id).base.atk - new_) <= 1 and not w.find(past_.id).has("ilv") and w.save.gold < 100000 and w.save.gold > 0, "옛 저장의 장비 레벨이 사라지고 지금 나오는 것과 같은 힘이 된다 (골드 %d)" % w.save.gold)
	w.write(); var once_: int = w.save.gold; w = Vault.new(F); ok(w.save.gold == once_ and absf(w.find(past_.id).base.atk - new_) <= 1, "그것도 한 번만")
	v = fresh()
	v.save.n.b_cake = 350; ok(v.medal("cake") == D.MEDAL.size() + 2, "토벌 메달은 끝이 없다")
	ok(D.pet_num([10, 2], 50) == 10 + 2 * (9 + 40 * D.PET_SOFT) and D.pet_lv(D.PET_XP[-1]) == D.PET_LV, "펫은 레벨 %d까지 자란다" % D.PET_LV)
	v = fresh(); v.save.mats = 10; v.save.ticket = 2; v.save.quest = [{"q": "kills"}]; v.save.stamps = 3; v.write(); w = Vault.new(F)
	ok(w.save.gold == 430 and not w.save.has("mats") and not w.save.has("ticket") and not w.save.has("quest") and not w.save.has("stamps"), "옛 저장의 재료와 뽑기권은 골드 %d이 되고 의뢰는 사라진다" % w.save.gold)
	w.write(); var gold_: int = w.save.gold; w = Vault.new(F); ok(w.save.gold == gold_, "한 번만 바뀐다")
	print("옛 저장의 조각")
	v = fresh(); v.save.note = 120; v.save.cook = {"rice": 2}; v.save.market = {"shop": [], "sale": 0, "n": 0, "wares": [{"k": "box", "n": 1}]}; v.write()
	w = Vault.new(F)
	ok(w.save.level > 1 and not w.save.has("note") and not w.save.has("cook") and w.stand().wares.all(func(x): return D.WARE.has(x.k)), "배운 것과 남은 조각이 경험이 된다 (레벨 %d)" % w.save.level)
	w.write(); ok(Vault.new(F).save.level == w.save.level, "두 번 바뀌지 않는다")
	print("무기 하나로")
	v = fresh(); v.arm("bow"); ok(v.at("weapon").kind == "bow", "떠나기 전에 고른 종류를 든다")
	var bo1 := Loot.plain("weapon", 2, rng, "bow"); var bo2 := Loot.plain("weapon", 0, rng, "bow"); v.stamp(bo1); v.stamp(bo2); v.save.items.append(bo1); v.save.items.append(bo2)
	v.bear(bo2.id); ok(v.at("weapon").id == bo2.id and bo2 in v.save.items, "가장 센 것이 아니어도 골라 든다")
	v.arm("sword"); v.arm("bow"); ok(v.at("weapon").id == bo2.id, "종류를 바꿨다 돌아와도 고른 무기를 기억한다")
	v.bear(v.armed("bow")[0].id); v.arm("sword"); var bo3 := Loot.plain("weapon", 4, rng, "bow", 5); v.stamp(bo3); v.save.items.append(bo3); v.arm("bow"); ok(v.at("weapon").id == bo3.id, "가장 센 것을 골랐으면 더 센 것이 생겼을 때 그것을 든다")
	v.save.items = v.save.items.filter(func(i): return i.kind != "wand"); v.arm("wand"); ok(v.at("weapon").kind == "wand", "없는 종류는 빌려준다")
	v.begin(1); var axe_ := Loot.unique("doom", rng); v.stamp(axe_); v.take(axe_); v.equip(axe_.id); v.arm("bow")
	ok(v.run.arm == "wand" and v.at("weapon").kind == "wand" and v.barred(axe_) and v.wear(axe_) == 0, "모험 중에는 다른 종류를 못 든다")
	v.save.opt.wear = false; var wand_ := Loot.plain("weapon", 2, rng, "wand"); v.stamp(wand_); v.take(wand_)
	ok(v.wear(wand_) > 0 and v.at("weapon").id == wand_.id, "더 좋은 같은 종류는 저절로 바꿔 든다")
	v.leave(); ok(not v.barred(axe_), "마을에서는 자유롭다")
	print("뽑기")
	v = fresh(); v.save.gold = 100000000
	for k_ in ["gear", "pet"]:
		var g_: Dictionary = D.GACHA[k_]; var low_ := 0; var dry := 0
		for i in 30:
			var left_ := v.pull_left(k_); var l_ := v.pull(k_, 10)
			if l_.size() != 10 or not l_.any(func(o): return o.r >= g_.ten) or left_ <= 10 and not l_.any(func(o): return o.r >= g_.top): low_ += 1
			for o in l_: dry = 0 if o.r >= g_.top else dry + 1
			if dry >= g_.cap: low_ += 1
			v.save.items = v.save.items.slice(0, 5)
		ok(low_ == 0 and v.pull_cost(k_, 10) == 9 * v.pull_cost(k_, 1), "%s: 열 번마다 %s, %d번 안에 %s" % [g_.n, D.RAR[g_.ten], g_.cap, D.RAR[g_.top]])
	ok(v.pull("relic").is_empty(), "유물은 던전에서만 뽑는다")
	v.begin(1); v.run.gold = 1000000; var had1 := {}; var dup := 0
	for i in 60: for o in v.pull("relic"):
		if had1.has(o.id): dup += 1
		had1[o.id] = 1
	ok(dup == 0 and had1.size() > 15 and v.pull("pet").is_empty() and v.pull("gear", 10).size() == 10 and v.run.bag.size() == 10, "던전 뽑기: 유물 %d개가 겹치지 않는다" % had1.size()); v.leave()
	v.restock(); ok(v.stand().wares.all(func(x): return D.WARE.has(x.k)) and v.stand().wares.map(func(x): return x.k).slice(0, 3) == ["stone", "stones", "scroll"], "상점은 강화석과 주문서를 팔고 장비는 팔지 않는다")
	v.save.gold = D.WARE.scroll.cost as int; var sc_: int = v.save.scroll; ok(not v.buy_ware(2).is_empty() and v.save.scroll == sc_ + 1 and v.save.gold == 0 and v.buy_ware(2).is_empty(), "주문서는 아주 비싸다 (%d골드)" % D.WARE.scroll.cost)
	print("강화는 언제나 운에 맡긴다")
	v = fresh(); v.save.stone = 1000000000; var hit_ := 0; var row_ := 0; var most_ := 0
	for i in 600:
		var x_ := Loot.plain("ring", 1, rng); x_.plus = 9; v.own(x_)
		var r_ := v.enhance(x_.id); hit_ += int(r_ == 1); row_ = row_ + 1 if r_ != 1 else 0; most_ = maxi(most_, row_)
	ok(most_ > 4 and absf(hit_ / 6.0 - D.PLUS[9][0]) < 8 and D.PLUS.all(func(x): return x[0] < 100), "연달아 실패해도 보장은 없다 (성공 %.0f%%, 가장 길게 %d번 실패)" % [hit_ / 6.0, most_])
	print("합성")
	for q_ in 7: # 같은 장비, 같은 랭크 셋이면 랭크가 하나 오른다. 희귀, 영웅 같은 등급은 그대로다
		v = fresh(); v.save.items.clear(); v.save.equip.clear(); var l_ := []; var r_: int = q_ % 2 * 6
		for i in 3:
			var x_ := Loot.unique("doom", rng, q_) if r_ else Loot.plain("weapon", 0, rng, "bow", q_, 1)
			x_.plus = 2 * i; v.own(x_); l_.append(x_)
			if i == 1: ok(v.join(l_[0].id).is_empty() and v.save.items.size() == 2, "%s급 둘로는 합쳐지지 않는다" % D.QUAL[q_][0])
		var slot_: String = l_[0].slot; var pow_: int = l_[1].base.values()[0]; var rar_: int = l_[0].r
		l_[0].lock = true; ok(v.join(l_[1].id).is_empty(), "  잠근 것은 재료가 되지 않는다"); l_[0].lock = false
		v.save.equip = {slot_: l_[1].id} # 입은 것은 입은 채로
		var o := v.join(l_[0].id)
		ok(o and v.save.items.size() == 1 and v.find(l_[1].id) == o.it and v.save.equip[slot_] == o.it.id and D.q(o.it) == q_ + 1 and o.it.r == rar_ and o.it.plus == 4 and o.it.base.values()[0] > pow_, "  %s급 셋 → %s급, 등급은 %s 그대로, 강화는 가장 높은 것" % [D.QUAL[q_][0], D.QUAL[q_ + 1][0], D.RAR[rar_]])
		v.write(); var w_ := Vault.new(F); ok(D.q(w_.find(o.it.id)) == q_ + 1 and w_.find(o.it.id).r == rar_, "  껐다 켜도 랭크가 남는다")
	v = fresh(); v.save.items.clear(); v.save.equip.clear()
	v.own(Loot.unique("doom", rng, 3)); v.own(Loot.unique("doom", rng, 3)); v.own(Loot.unique("doom", rng, 4)); v.own(Loot.unique(D.UNIQ.keys().filter(func(k): return k != "doom" and D.UNIQ[k].r == D.UNIQ.doom.r)[0], rng, 3))
	ok(not v.joinable(v.save.items[0]) and v.join_all().is_empty(), "랭크가 다르거나 이름이 다르면 세지 않는다")
	v = fresh(); v.save.items.clear(); v.save.equip.clear()
	for i in 3: v.own(Loot.unique("doom", rng, 7))
	ok(not v.joinable(v.save.items[0]), "SS급이 끝이다")
	v = fresh(); v.save.items.clear(); v.save.equip.clear()
	for i in 9: v.own(Loot.plain("glove", 0, rng, "", 0, 1))
	for i in 2: v.own(Loot.plain("boot", 1, rng, "", 2, 1))
	var all_ := v.join_all(); ok(all_.size() == 1 and D.q(all_[0].it) == 2 and all_[0].it.r == 0 and v.save.items.size() == 3 and v.join_count() == 0, "한꺼번에: F급 9개가 D급 하나가 된다")
	v.save.items.clear(); v.save.stone = 0
	for u_ in ["doom", "phoenix", "nighthat"]: for i in 3:
		var x_ := Loot.unique(u_, rng, 2); x_.plus = 3 if i == 2 else 0; v.own(x_)
	v.own(Loot.unique("doom", rng, 2)); v.save.items[-1].lock = true
	ok(v.join_count() == 3 and v.join_all().size() == 3 and v.save.items.size() == 4 and v.join_count() == 0 and v.save.items.filter(func(i): return D.q(i) == 3 and i.plus == 3).size() == 3, "일괄 합성: 전설도 강화한 것도 한 번에, 잠근 것은 남는다")
	var gain_ := true
	for r_ in 10: for q_ in 7: gain_ = gain_ and v.value({"r": r_, "q": q_ + 1, "plus": 0}) <= v.value({"r": r_, "q": q_, "plus": 0}) * 3
	for r_ in 10: for q_ in 7: gain_ = gain_ and v.value({"r": r_, "q": q_ + 1, "plus": 0}) == v.value({"r": r_, "q": q_, "plus": 0}) * 3
	ok(gain_, "합성한 것을 분해해도 셋을 따로 분해한 것과 꼭 같다")
	for p_ in [[3, 2, 0], [5, 5, 5], [0, 8, 1]]: # 강화한 것을 합쳐도 손해가 없다
		v.save.items.clear(); v.save.stone = 0
		var three_ := []
		for i in 3:
			var g_ := Loot.plain("glove", 1, rng, "", 1, 1); g_.plus = p_[i]; v.own(g_); three_.append(g_)
		var apart_: float = three_.reduce(func(a_, i_): return a_ + v.paid(i_), 0.0)
		var one_: Dictionary = v.join(three_[0].id).it
		ok(one_.plus == p_.max() and absf(v.save.stone + v.paid(one_) - apart_) <= 1, "+%d +%d +%d 합성: +%d이 되고 나머지에 든 강화석 %d개를 돌려받는다" % (p_ + [one_.plus, v.save.stone]))
	v.begin(1); ok(not v.joinable(v.save.items[0]), "합성은 마을에서만"); v.leave()
	print("자동 분해")
	v = fresh(); v.begin(1)
	var low := Loot.plain("weapon", 0, rng, "sword"); low.base = {"atk": 1}; low.aff = []; v.stamp(low)
	ok(v.mince(low) == 0, "처음에는 꺼져 있다")
	v.save.opt.melt = 1
	var myth := Loot.unique("doom", rng); var strong := Loot.plain("ring", 0, rng)
	ok(v.mince(low) == v.value(low) and v.run.stone == v.value(low) and v.run.gold == 0 and v.save.codex.has(D.page(low)) and v.run.bag.is_empty(), "낮은 등급은 강화석이 되고 도감에 남는다")
	ok(v.mince(strong) == 0 and v.mince(myth) == 0, "더 강한 장비와 높은 등급은 남긴다")
	v.save.opt.melt = -1; v.save.opt.weak = true
	var bow1 := Loot.plain("weapon", 2, rng, "bow"); low.r = 2
	ok(v.mince(low) == v.value(low) and v.mince(bow1) == 0, "약한 것만 분해: 다른 종류의 무기는 남긴다")
	g0 = v.run.stone
	ok(v.mince(low) == v.value(low) and v.run.stone == g0 + v.value(low), "강화석으로 분해")
	print("던전에서 분해")
	v.save.opt.weak = false
	for i in 6: v.take(v.drop("elite") if i else Loot.plain("ring", 0, rng).merged({"id": 90001}))
	var one: Dictionary = v.run.bag[0]; g0 = v.run.stone; var h0: int = v.save.stone
	ok(v.melt(one.id) == v.value(one) and v.run.stone == g0 + v.value(one) and v.save.stone == h0 and not v.find(one.id), "주운 것은 이번 막의 강화석이 된다")
	var first: Dictionary = v.save.items.filter(func(i): return Loot.given(i) and i.id != v.save.equip.weapon)[0]
	ok(v.melt(first.id) == 0 and v.find(first.id) and v.kin(first).is_empty(), "처음 받은 무기는 분해하지도 합치지도 못한다")
	ok(v.recipes().all(func(g): return not g.any(func(i): return Loot.given(i))) and v.join_all().all(func(x): return x.has("it")), "한꺼번에 합성해도 처음 받은 무기는 끼지 않는다")
	var mine := Loot.plain("weapon", 0, rng, "bow"); v.own(mine)
	ok(v.melt(v.run.worn.weapon) == 0 and v.melt(mine.id) > 0 and v.save.stone > h0, "내 장비는 가진 강화석이 되고, 입은 것은 분해하지 못한다")
	v.leave(); v = fresh()
	for i in 90: v.own(Loot.plain("helm", i % 4, rng))
	v.save.items[20].lock = true; v.save.items[21].plus = 1
	var keep_: Array = [v.save.items[20].id, v.save.items[21].id, v.save.equip.weapon]
	var gone := v.heap(3); g0 = v.save.stone; var gain := v.melt_all(3)
	ok(gone.size() == 87 and v.save.items.filter(func(i): return i.slot == "weapon").size() == 5 and gain > 0 and v.save.stone == g0 + gain and keep_.all(func(i): return v.find(i)) and v.tally("sold") == gone.size(), "한꺼번에 분해 %d개: 잠근 것, 강화한 것, 입은 것, 더 좋은 것은 남는다" % gone.size())
	v.save.items.clear(); v.save.equip = {}
	for i in 4: v.own(Loot.plain("helm", 1, rng))
	v.save.items[0].lock = true; v.save.equip.helm = v.save.items[1].id; g0 = v.save.stone
	var two_ := v.value(v.save.items[2]) + v.value(v.save.items[3])
	ok(v.melt_these(v.save.items.map(func(i): return i.id) + [-5]) == two_ and v.save.stone == g0 + two_ and v.save.items.size() == 2, "골라 분해: 잠근 것과 입은 것은 골라도 남는다")
	v = fresh(); print("능력치 보너스")
	v.save.level = 61; var b0_ := v.stats(); v.drill("power", 9); var b9_ := v.stats(); v.drill("power", 1); var b10_ := v.stats()
	ok(b9_.all == b0_.all and b10_.all == b0_.all + 1 and v.worth("power") > 0 and v.save.train.power == 10 and v.worth("craft") > 0 and not v.save.train.has("craft"), "한 능력치에 10점을 모으면 보너스가 붙는다")
	v.save.opt.grow = true; v.begin(1); v.learn(D.xp_need(61) + 1); ok(v.save.level == 62 and v.points() == 0 and v.save.train.values().reduce(func(a_, b_): return a_ + b_, 0) == 61, "자동으로 올리기: 레벨이 오르면 바로 나눈다"); v.leave()
	v = fresh(); v.save.gold = 600
	print("완주 기록")
	v.begin(1); v.run.act = 2; v.run.time = 700.0; v.secure()
	ok(v.win() and v.save.won.sword.n == 1 and v.save.won.sword.time == 700 and v.feast.first and v.run.xp >= 200 and v.save.fest == 1 and v.feast.gold > 0, "처음 완주: 기록, 선물, 축제")
	v.leave(); v.begin(2); ok(v.save.fest == 0, "떠나면 축제가 끝난다"); v.run.time = 650.0; v.win()
	ok(v.save.won.sword.n == 2 and v.save.won.sword.time == 650 and v.feast.fast and not v.feast.first and v.save.won.sword.t == [1, 2] and not v.crowned(), "더 빠르면 새 기록")
	v.leave(); v.load_file(); ok(v.save.won.sword.t.max() == 2 and Vault.sound(v.save), "기록은 저장된다")
	print("수상한 만남")
	for k in D.EVENT:
		v = fresh(); v.begin(1); v.run.gold = 100; v.relic("sugar"); v.run.event = k
		var fine_ := Arena.EV.has(k) and Atlas.AT.has(Arena.EV[k])
		for o in D.EVENT[k].o:
			v.run.hp = v.stats().hp
			fine_ = fine_ and v.can(o)
			v.cost(o)
			if o[2].has("swap"):
				var sw := v.swap()
				fine_ = fine_ and D.RELIC[sw[1]].r == D.RELIC[sw[0]].r + 1 and not v.run.relics.has("sugar") and v.run.relics.has(sw[1])
			if o[3].has("mod"): v.bless(o[3].mod)
			fine_ = fine_ and v.run.gold >= 0 and v.run.hp > 0 and v.run.hp <= v.stats().hp + .01
		ok(fine_, "%s: 고를 수 있고 값이 맞다" % D.EVENT[k].n)
	v = fresh(); v.begin(1)
	ok(not v.fits("trader") and not v.fits("fairy") and not v.can(D.EVENT.lost.o[0]), "치를 것이 없으면 나오지 않거나 고를 수 없다")
	print("기술과 보스 고르기")
	v = fresh()
	ok(D.KINDS.all(func(k): return Vault.book(k).size() == 5 and v.moves(k) == Vault.book(k).slice(0, 2) and D.ULT.has(k) and Atlas.AT.has("u_s_ult_" + k)) and D.SKILL.keys().all(func(k): return Atlas.AT.has("u_s_" + k)), "무기마다 기술 다섯, 처음 둘을 안다")
	ok(not v.knows("gale") and not v.pair("gale", 0), "낮은 레벨에서 모르는 기술은 못 끼운다")
	v.save.level = 3; ok(v.knows("gale") and v.pair("gale", 1) and v.moves("sword") == ["spin", "gale"], "레벨이 오르면 배워서 끼운다")
	ok(v.pair("spin", 1) and v.moves("sword") == ["gale", "spin"] and v.moves("bow") == ["fan", "rain"], "자리를 서로 바꾼다")
	ok(Vault.new(F).moves("sword") == ["gale", "spin"], "저장된다")
	v.save.pair = {"sword": ["flit", "spin"], "bow": 3, "great": ["x", "y"]}; v.save.level = 1; ok(D.KINDS.all(func(k): return v.moves(k) == Vault.book(k).slice(0, 2)), "모르는 기술이 적혀 있으면 기본 기술")
	v = fresh(); v.begin(1); ok(v.run.boss == [0, 0, 0] and not v.pair("rush", 0), "첫 모험은 첫 보스, 모험 중에는 못 바꾼다")
	v.leave(); v.save.n = {"b_cake": 1, "b_gelato": 2}; v.begin(1); ok(v.run.boss[0] != 0 and v.run.boss[1] != 1, "덜 잡아 본 보스가 나온다 %s" % [v.run.boss])
	var met_ := {}
	for a_ in 3: for r_ in range(1, 4): for i in 40:
		v.run.act = a_; v.run.room = r_; v.run.kind = "fight"
		for w_ in Run.waves(v.run, v.rng): for e_ in w_: met_[e_[0]] = 1
	ok(range(3).all(func(i): return (D.ACT[i].foes + D.ACT[i].more).all(func(f): return met_.has(f))), "새 적까지 모두 나온다")
	var led_ := {}; var mob_ := 0
	for a_ in 3: for i in 60:
		v.run.act = a_; v.run.room = 2; v.run.kind = "elite"
		for w_ in Run.waves(v.run, v.rng): for e_ in w_: if e_[1]: led_[e_[0]] = 1
		else: mob_ += int(e_[0] in D.CHIEF)
	ok(range(3).all(func(i): return D.ACT[i].chief.all(func(f): return led_.has(f))) and mob_ == 0, "막마다 고유 정예 셋, 잡몹으로는 나오지 않는다")
	ok(Ui.pages().all(func(p): return p[3] != "armor" or Atlas.WEAR.has(p[0])) and Ui.pages().all(func(p): return p[3] != "weapon" or Atlas.AT.has("w_" + p[0])), "옷마다 입은 빛깔이, 무기마다 든 모습이 있다")
	print("구름섬과 숨은 막")
	v = fresh(); v.begin(1); ok(v.run.land == [0, 1, 2] and not v.sky_open(), "첫 완주 전에는 늘 세 지역")
	v.leave(); v.save.wins = 1; v.begin(1); ok(v.run.land.count(D.SKY) == 1 and v.run.land.size() == 3, "완주하면 다음 모험에 구름섬이 반드시 끼어든다 %s" % [v.run.land])
	v.leave(); v.save.n.sky = 1; var skies := 0; var spot := {}
	for i in 400:
		v.begin(1)
		if D.SKY in v.run.land:
			skies += 1
			spot[v.run.land.find(D.SKY)] = 1
		v.leave()
	ok(absf(skies / 400.0 - D.SKY_ODDS) < .08 and spot.size() == 3, "그 뒤로는 %d%%, 어느 막이든 (%d/400)" % [D.SKY_ODDS * 100, skies])
	v.begin(1); v.run.land = [D.SKY, 1, 2]; var skyfoe := {}
	for r_ in range(1, 4): for i in 40:
		v.run.room = r_; v.run.kind = "fight"
		for w_ in Run.waves(v.run, v.rng): for e_ in w_: skyfoe[e_[0]] = 1
	ok(D.ACT[D.SKY].foes.all(func(f): return skyfoe.has(f)) and skyfoe.keys().all(func(f): return D.FOE.has(f) and Atlas.AT.has(f + "_0")), "구름섬의 적 %s" % [skyfoe.keys()])
	for a_ in 3:
		v.run.act = a_; v.run.good = 1; var got_ := v.secure()
		if got_.get("moon", 0) != mini(a_ + 1, D.MOON): ok(false, "달빛 조각 %d" % a_)
	ok(v.run.moon >= D.MOON and v.moonlit() and v.tally("sky") == 2 and v.tally("boss0") == 1, "달빛 조각 둘이면 숨은 문이 열린다")
	var had_: int = v.save.items.size(); v.run.boss = [5, 5, 5]; v.win(); v.into_night(); ok(v.run.secret and D.boss(v.run) == "night" and D.land(v.run) == D.NIGHT and v.save.items.size() == had_, "들어가기 전에 3막 전리품은 이미 내 것")
	var w3 := Vault.new(F); ok(w3.run and w3.run.secret and D.boss(w3.run) == "night", "숨은 막에서도 이어진다")
	var last := v.secure(); ok(v.save.items.size() == had_ and last.get("pet") == "owl" and v.save.pets.has("owl") and v.tally("boss2") == 1 and v.tally("b_night") == 1, "숨은 보스도 전용 장비를 거저 주지는 않는다. 부엉이는 따라온다")
	var legend_ := [0.0, 0.0] # 다른 보스와 똑같은 전설 확률이고, 전설이면 모두 이 보스의 것
	legend_[0] = Loot.odds("boss", 0.0)[6]
	var moons_ := {}
	for i in 60: moons_[Loot.pick_unique("boss", 6, D.NIGHT, v.rng, "night")] = 1
	ok(moons_.size() == 3 and moons_.keys().all(func(u): return D.UNIQ[u].src == "night") and legend_[0] < 1 and Loot.own_rate(6, 0, "cake") == D.BOSS_OWN and Vault.sound(v.save), "밤의 파티셰 세트는 다른 보스처럼 전설이 나올 때만 (%.2f%%)" % legend_[0])
	print("펫")
	v = fresh(); v.begin(1); var g1 := v.secure(); ok(g1.get("egg") and v.save.egg == 1 and v.badge("pet"), "첫 보스는 반드시 알을 준다")
	v.leave(); var born := v.hatch(); ok(born.new and v.save.pets.has(born.id) and v.save.pet == born.id and v.save.egg == 0 and v.hatch().is_empty(), "알을 깨우면 펫이 태어나 따라온다")
	ok(v.bring(born.id) and v.save.pet == "" and v.bring(born.id) and v.save.pet == born.id and not v.bring("없음"), "쉬게 하고 다시 데려간다")
	ok(D.PET.keys().all(func(k): return Atlas.AT.has("p_%s_0" % k) and Atlas.AT.has("p_%s_1" % k) and D.pet_say(k, 1) != D.pet_say(k, 10)) and D.pet_lv(0) == 1 and D.pet_lv(D.PET_XP[8]) == 9 and D.pet_lv(99999) == D.PET_LV, "펫 %d마리: 그림과 단계 설명" % D.PET.size())
	v.save.pets = {"cat": 0, "hamster": 0, "chick": 0}; v.save.pet = "hamster"; var pet0: float = v.stats().gold; v.save.pets.hamster = 999; ok(v.stats().gold > pet0, "자라면 능력이 세진다")
	v.save.pets = {"cat": 0}; v.save.pet = ""; v.save.egg = 40; var l1 := v.hatch_all(); var rise_ := {"cat": 1}; var wrong := 0
	for o in l1:
		if o.new == rise_.has(o.id) or not o.new and not o.has("gold") and o.lv != rise_[o.id] + 1: wrong += 1
		rise_[o.id] = o.lv
	ok(l1.size() == 30 and v.save.egg == 10 and wrong == 0, "한꺼번에 깨우기: 겹치면 레벨이 꼭 1 오른다")
	v.save.pets = {}; for k_ in D.PET: v.save.pets[k_] = 99999
	v.save.egg = 1; g0 = v.save.gold; var full_ := v.hatch(); ok(full_.gold > 0 and v.save.gold == g0 + full_.gold, "다 자란 펫이 또 나오면 골드"); v.save.pets = {}
	var cnt := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]; v.save.egg = 12000
	for i in 12000: cnt[D.PET[v.hatch().id].r] += 1
	ok(range(10).all(func(i): return absf(cnt[i] / 120.0 - D.PET_ODDS[i]) < 2) and v.save.pets.size() >= 35, "부화 확률 %s" % [cnt.map(func(x): return x / 120.0)])
	v.save.egg = 0; v.save.egg_pity = 0
	for i in 1000: v.hatchable({})
	ok(v.save.egg > 130 and v.save.egg < 210 and v.save.egg_pity <= 32, "알은 1000번에 %d개, 못 얻을수록 잘 나온다" % v.save.egg)
	var bad_: Dictionary = v.save.duplicate(true); bad_.pets = {"용": 3}; ok(not Vault.sound(bad_), "모르는 펫이 적힌 기록은 받지 않는다")
	print("유물 조합")
	v = fresh()
	ok(D.COMBO.size() >= 90 and D.COMBO.values().all(func(o): return o.r.size() == 2 and o.r.all(func(r): return D.RELIC.has(r)) and (o.has("s") or o.has("fx"))), "조합 %d개가 모두 있는 유물로 되어 있다" % D.COMBO.size())
	v.begin(1)
	var woke: Array = v.relic("honey") + v.relic("spicy")
	var before: float = v.stats().atk
	ok(woke.is_empty() and v.would("butter") == ["butter"], "짝을 고르기 전에 알려 준다")
	woke = v.relic("butter")
	ok(woke == ["butter"] and v.combos() == ["butter"] and v.stats().atk > before * 1.1 and v.save.combo.butter == 1 and v.relic("butter").is_empty(), "짝이 맞으면 한 번만 깨어나고 강해진다")
	print("난이도")
	ok(absf(D.foe_hp(2, 0) / D.foe_hp(1, 0) - 3) < .001 and absf(D.foe_dmg(2, 0) / D.foe_dmg(1, 0) - 2.5) < .001, "난이도 1에서 2로: 생명력 3배, 공격력 2.5배")
	ok(range(1, 60).all(func(t_): return D.advised(t_ + 1) > D.advised(t_)), "권장 전투력은 난이도마다 오른다 %s" % [range(1, 13).map(func(t_): return D.advised(t_))])
	print("없어진 케이크 탑의 저장")
	v = fresh(); v.begin(1); v.run.gold = 70; v.run.stone = 9; v.take(v.drop("boss")); v.run.deep = 7; v.checkpoint(); var many_: int = v.save.items.size()
	v = Vault.new(F); ok(v.run.is_empty() and v.save.items.size() == many_ + 1 and v.save.gold == 70 and v.save.stone == 9, "탑을 오르던 중이었으면 주운 것을 챙겨 마을에서 시작한다")
	print("예전 강화석")
	v = fresh(); var hi_ := Loot.unique("doom", rng, 2); hi_.plus = 10; v.own(hi_); var hj_ := Loot.unique("doom", rng, 2); hj_.plus = 10; hj_.free = 10; v.own(hj_); v.save.stone = 20; v.save.n.erase("melt"); v.write()
	v = Vault.new(F); hi_ = v.find(hi_.id); hj_ = v.find(hj_.id)
	ok(v.save.stone == 100 and v.value(hi_) > v.scrap(hi_) and v.value(hi_) < v.scrap(hi_) + Vault.spent(hi_, 10) * .7 and v.value(hj_) == v.scrap(hj_), "가진 강화석은 새 눈금으로, 강화한 장비는 그때 쓴 만큼만 쳐준다 (%d, 지금 값 %.0f)" % [v.value(hi_), Vault.spent(hi_, 10)])
	v = Vault.new(F); ok(v.save.stone == 100, "한 번만 옮긴다")
	hi_ = v.find(hi_.id); var v10_ := v.value(hi_); hi_.plus = 11; ok(absf(v.value(hi_) - v10_ - .7 * (Vault.spent(hi_, 11) - Vault.spent(hi_, 10))) <= 1, "그 뒤에 올린 단계는 새 값으로 쳐준다")
	print("장비의 전투력")
	v = fresh(); for i in 40: v.own(Loot.roll("boss", i % 3, 0, 0, rng))
	v.best_set(); var off_ := 0
	for it_ in v.save.items:
		if it_.slot == "weapon" and it_.kind != v.at("weapon").kind: continue
		var on_ := v.at(it_.slot)
		if on_ and v.share(it_) - v.share(on_) != v.force(v.stats(it_)) - v.force(v.stats()): off_ += 1
		if v.share(it_) < 0: off_ += 1
	ok(off_ == 0, "두 장비의 전투력 차이가 바꿔 입을 때 달라지는 전투력과 꼭 같다")
	v = fresh(); var sets_ := true
	for s_ in D.SETS: # 세트를 입으면 세트의 힘도 걸친 장비의 그림으로 비친다
		v.save.items.clear(); v.save.equip.clear()
		for u_ in D.UNIQ: if D.UNIQ[u_].get("set", "") == s_: var g_ := Loot.unique(u_, rng); v.own(g_); v.save.equip[g_.slot] = g_.id
		var who_ := v.givers()
		for n_ in [2, 4]: if v.stats().sets.get(s_, 0) >= n_: for x_ in D.SETS[s_][n_].fx: sets_ = sets_ and who_.get(x_, []).any(func(k): return Atlas.AT.has(k))
	ok(sets_ and v.stats().sets.size() == 1, "세트의 힘이 어느 장비에서 나왔는지 안다")
	print("새로하기와 이전 기록")
	v.save.gold = 4321
	v.save.runs = 3
	v.save.opt.shake = false
	v.write()
	v = Vault.new(F)
	ok(v.had, "이어할 기록을 알아본다")
	v.fresh()
	ok(v.save.gold == 0 and v.save.runs == 0 and v.save.opt.shake == false and v.has_old() and v.save.items.size() == 5, "새로 시작하고 설정과 예전 기록은 남긴다")
	v.fresh()
	ok(v.undo() and v.save.gold == 4321, "빈 기록으로 두 번 새로 시작해도 예전 기록이 돌아온다")
	for e_ in ["", ".bak", ".old"]: if FileAccess.file_exists(F + e_): DirAccess.remove_absolute(F + e_)
	print("저장 옮기기")
	v = fresh(); v.save.gold = 777; v.save.level = 12
	for i in 200: v.own(Loot.roll("boss", i % 3, 0, 0, rng))
	v.write()
	var code := v.export_code()
	print("   장비 200개의 코드 %d글자" % code.length())
	var d_ := Vault.import_code(" " + code.left(500) + "\n" + code.substr(500) + " \n")
	ok(d_.gold == 777 and d_.items.size() == 205 and d_.level == 12, "코드로 꺼냈다 다시 읽는다 (줄바꿈이 섞여도)")
	ok([code.left(code.length() - 9), code.replace("DESSERT1", "X"), "", "안녕", "DESSERT1.99999999999.aaaaaaaa.AAAA", "DESSERT1.50.aaaaaaaa." + Marshalls.raw_to_base64("그냥 글자입니다 아무거나".to_utf8_buffer()), code.substr(0, 60) + ("A" if code[60] != "A" else "B") + code.substr(61)].all(func(t): return Vault.import_code(t).is_empty()), "잘리거나 바뀐 코드는 받지 않는다")
	var odd: Dictionary = d_.duplicate(true); odd.items[0].u = "없는물건"
	var odd2: Dictionary = d_.duplicate(true); odd2.erase("equip")
	ok(not Vault.sound(odd) and not Vault.sound(odd2) and Vault.sound(Vault.blank()), "모르는 장비나 빠진 칸이 있으면 받지 않는다")
	v = fresh(); v.save.gold = 5; v.write()
	ok(v.replace(d_) and v.save.gold == 777 and Vault.new(F).save.gold == 777 and v.undo() and v.save.gold == 5 and v.undo() and v.save.gold == 777, "바꾼 뒤 되돌리고, 다시 바꾼다")
	DirAccess.remove_absolute(F + ".old")
	fresh()
	var lost := []
	for id in D.FOE: for i in 15: if id != "nest" and not Atlas.AT.has("%s_%d" % [id, i]): lost.append("%s_%d" % [id, i])
	ok(not lost, "몬스터와 보스마다 움직임 그림 열다섯 장이 다 있다 %s" % [lost.slice(0, 5)])
	print("결과: ", "모두 통과" if bad == 0 else "실패 %d" % bad)
	quit(bad)
