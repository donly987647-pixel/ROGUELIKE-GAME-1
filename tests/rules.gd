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
		var c := [0, 0, 0, 0, 0, 0]
		for i in 100000: c[Loot.pull(Loot.relic_odds(src), rng)] += 1
		ok(range(6).all(func(i): return absf(c[i] / 1000.0 - D.RELIC_DROP[src][i]) < .5), "유물 %s %s" % [src, c.map(func(x): return x / 1000.0)])
	print("드랍 확률 (각 10만 회)")
	for src in D.DROP:
		var c := [0, 0, 0, 0, 0, 0, 0]
		for i in 100000: c[Loot.rarity(src, 1, 0, 0, rng)] += 1
		var good := true
		for i in 7: good = good and absf(c[i] / 1000.0 - D.DROP[src][i]) < .5
		ok(good, "%s %s" % [src, c.map(func(x): return x / 1000.0)])
	for a in [["mob", 9, 300.0, 999], ["boss", 99, 300.0, 999], ["elite", 1, 0.0, 30]]:
		var o := Loot.odds(a[0], a[1], a[2], a[3])
		ok(absf(o.reduce(func(x, y): return x + y) - 100) < .001 and o.min() >= 0, "합계 100: %s" % [o])
	var high := func(p: int) -> float: return Loot.odds("mob", 1, 0, p).slice(3).reduce(func(x, y): return x + y)
	ok(is_equal_approx(high.call(10), 2.0) and is_equal_approx(high.call(500), 6.0), "불운 보정 +0.1%p, 최대 +5%p")
	var where := {}
	for src in ["mob", "elite", "chest", "boss", "shop"]:
		for act in 3:
			for r in [3, 4, 5, 6]:
				for i in 400:
					for t in [1, 2, 3]:
						var u: String = D.UNIQ[Loot.pick_unique(src, r, t, act, rng)].src
						if u.begins_with("boss") and (src != "boss" or u != "boss%d" % (act + 1)): where.boss = 1
						if u == "shop" and src != "shop": where.shop = 1
						if u.begins_with("set") and (src == "shop" or r != 3 or u not in ["set%d" % (act + 1)] + (["set4"] if t >= 2 else []) + (["set5"] if t >= 3 else [])): where.set = 1
						if (u == "origin") != (r == 6): where.origin = 1
						if u == "deep" and t < 3: where.deep = 1
	ok(where.is_empty(), "전용템은 정해진 곳에서만 %s" % where)
	for r in 7:
		var it := Loot.plain("ring", r, 1, rng) if r < 3 else Loot.unique(["deadring", "midas", "stormring", "o_ring"][r - 3], 1, rng)
		var ks := {}
		for a in it.aff: ks[a[0]] = 1
		ok(it.aff.size() == D.AFF_N[r] and ks.size() == it.aff.size(), "%s 옵션 %d개, 겹침 없음" % [D.RAR[r], it.aff.size()])
	ok(D.UNIQ.size() == 75, "고유 아이템 46개 + 세트 20개 + 태초 9개 (%d)" % D.UNIQ.size())

	print("전리품 확정")
	var v := fresh()
	var sword: int = v.save.equip.weapon
	v.begin(1)
	var a := Loot.unique("windblade", 1, rng); v.stamp(a); v.take(a); v.equip(a.id)
	v.run.gold = 100
	var got := v.secure()
	ok(got.gold == 100 and v.save.gold == 100 and v.save.equip.weapon == a.id and v.run.bag.is_empty(), "1막 보스 처치 → 골드와 장비 확정")
	Run.next_act(v)
	var b := Loot.plain("ring", 2, 2, rng); v.stamp(b); v.take(b); v.equip(b.id)
	var bw := Loot.plain("weapon", 2, 2, rng, "bow"); v.stamp(bw); v.take(bw); v.equip(bw.id)
	v.run.gold = 300
	v.lose()
	ok(v.save.gold == 100 and not v.find(b.id) and not v.find(bw.id), "2막 사망 → 2막 것만 사라짐")
	ok(v.save.equip.weapon == a.id and not v.save.equip.has("ring"), "끼고 있던 미확정 장비 대신 원래 장비로")
	ok(not v.find(sword).is_empty(), "처음부터 있던 장비는 안전")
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
	var cost := v.price(v.run.shop[0]); var id: int = v.run.shop[0].id
	ok(v.buy(0) and v.save.gold == 5010 - cost, "미확정 골드부터 쓴다")
	ok(not v.buy(0), "같은 칸은 두 번 못 산다")
	var w := Vault.new(F)
	ok(w.save.gold == 5010 - cost and w.unsafe(id) and w.run.shop[0].is_empty(), "산 뒤 앱을 꺼도 골드와 물건이 맞다")
	w.run.gold += 777; w.write()
	ok(Vault.new(F).run.gold == 0, "방 도중에 끄면 방의 시작 상태로")
	w.write()
	var f := FileAccess.open(F, FileAccess.WRITE); f.store_string("{깨짐"); f.close()
	ok(Vault.new(F).save.gold == 5010 - cost, "저장 파일이 깨지면 백업으로")

	print("보관함·강화")
	v = fresh()
	for i in 125: v.own(Loot.plain("helm", 0 if i < 100 else 2, 1, rng))
	v.save.items[5].lock = true
	var keep: int = v.save.items[5].id
	v.begin(1)
	var top := Loot.unique("doom", 1, rng); v.stamp(top); v.take(top)
	got = v.secure()
	ok(v.save.items.size() == D.BAG and v.save.stash.size() == D.STASH and got.melted == 9 and got.stashed == 60 and v.find(keep) and v.find(top.id) and v.at("weapon"), "가방이 넘치면 창고로, 창고도 차면 분해, 잠금·착용 보호")
	v.leave()
	print("팔기·창고·코스튬")
	var x: Dictionary = v.save.items.filter(func(i): return not v.safe(i))[0]
	v.save.gold = 0
	var g := v.sell(x.id)
	ok(g == v.value(x) and v.save.gold == g and not v.find(x.id) and v.tally("sold") == 1 and v.sell(v.save.equip.weapon) == 0, "팔면 골드를 받고, 입은 장비는 못 판다")
	ok(v.rebuy(0) and v.save.gold == 0 and v.find(x.id) and not v.rebuy(0), "되사기")
	ok(not v.store(x.id) and not v.fetch(v.save.stash[0].id), "가득 찬 창고와 가방에는 못 옮긴다")
	v.save.gold = 1000
	ok(v.widen() and v.save.gold == 600 and v.room() == 80 and v.store(x.id) and not v.find(x.id) and v.seek(x.id) and v.fetch(x.id) and v.find(x.id), "창고 넓히기, 넣고 꺼내기")
	ok(str(v.news()) == "[\"berry\", \"pudding\"]" and v.news().is_empty() and not v.put_on("dragon"), "1막 보스와 신화 확정으로 둘이 풀리고, 얻지 못한 옷은 못 입는다")
	v.save.n.boss2 = 1
	var atk0: float = v.stats().atk
	ok(v.news() == ["dragon"] and v.put_on("dragon") and v.stats().atk > atk0 and v.stats().fx.has("burn"), "보스를 잡으면 코스튬이 풀리고, 입으면 강해진다")
	v.save.gold = 4000
	ok(v.buy_costume("boba") and v.save.gold == 0 and not v.buy_costume("boba"), "코스튬 구입")
	v.save.costume = "chef"
	ok(D.COSTUME.keys().all(func(c): return c == "chef" or range(9).all(func(i): return Atlas.AT.has("c_%s_%d" % [c, i]))), "코스튬마다 동작 그림이 있다")
	var old_ := FileAccess.open(F, FileAccess.WRITE) # 마을이 없던 때의 저장
	var o_ := v.save.duplicate(true)
	for k in ["stash", "stash_up", "costume", "costumes", "n"]: o_.erase(k)
	o_.items = []
	for i in 150: o_.items.append(Loot.plain("ring", 1, 1, rng).merged({"id": 9000 + i}, true))
	for i in o_.items: i.erase("x")
	o_.equip = {}
	o_.run = {}
	o_.wins = 1
	old_.store_string(JSON.stringify(o_))
	old_.close()
	var z := Vault.new(F)
	ok(z.save.items.size() == 60 and z.save.stash.size() == 90 and z.room() >= 90 and "dragon" in z.news() and Atlas.AT.has(Icon.of(z.save.items[0])), "옛 저장: 하나도 잃지 않고 창고로 나뉜다"); v.save.gold = 100000000; v.save.mats = 1000000
	var fails := 0
	for i in 400:
		var p: int = v.find(top.id).plus
		var r := v.enhance(top.id)
		if r == 0:
			fails += 1
			if v.find(top.id).plus != p or p < 5: bad += 1
	ok(v.find(top.id).plus == 10 and fails > 0 and v.enhance(top.id) == -1, "강화 +10까지, 실패 %d번에도 장비 그대로" % fails)
	var old: Array = v.find(top.id).aff[1].duplicate()
	ok(v.reroll(top.id, 1) and v.find(top.id).aff[1][0] != old[0], "옵션 하나만 다시 뽑기")
	v.begin(1); v.leave()
	var nw := Loot.unique("doom", 6, rng); v.own(nw); v.equip(top.id)
	ok(v.move_plus(nw.id) and nw.plus == 10 and v.find(top.id).plus == 0 and not v.move_plus(nw.id), "강화 옮기기: 새 장비 +10, 원래 것 +0")
	var pw := Vault.power(v.stats()); v.best_set()
	ok(Vault.power(v.stats()) > pw and v.best_set() == 0 and v.at("weapon").kind == "great", "가장 강하게 입기: 무기 종류는 그대로")
	v.save.gold = 0
	ok(v.enhance(v.save.items[0].id) == -1 and v.save.gold == 0, "돈이 없으면 강화 불가")
	ok(v.salvage(v.save.equip.weapon) == 0, "착용 장비는 분해 불가")

	print("세트")
	for k in D.SETS:
		v = fresh()
		var ids: Array = D.UNIQ.keys().filter(func(i): return D.UNIQ[i].get("set", "") == k)
		var pow0 := Vault.power(v.stats())
		var on := []
		for i in ids:
			var it := Loot.unique(i, 1, rng); it.aff = []; v.own(it); v.equip(it.id)
			var st := v.stats()
			on.append(D.SETS[k][2].s.keys().all(func(x): return st[x] >= D.SETS[k][2].s[x]) and D.SETS[k][4].fx.all(func(x): return st.fx.has(x)))
		ok(ids.size() == 4 and on == [false, false, false, true] and v.stats().sets[k] == 4 and Vault.power(v.stats()) > pow0, "%s: 네 개를 모으면 깨어난다" % D.SETS[k].n)
	v = fresh()
	for i in D.UNIQ: if D.UNIQ[i].get("set", "") == "berry": v.own(Loot.unique(i, 9, rng))
	v.best_set()
	ok(v.stats().sets.get("berry", 0) == 4, "가장 강하게 입기가 세트를 맞춘다")
	print("유물과 도감")
	v = fresh(); v.begin(1)
	var clean := true
	for i in 40:
		var l := v.relic_choices("boss" if i % 9 == 0 else "room")
		if l.size() != (4 if v.run.relics.has("dice") else 3): clean = false
		for a_ in l.size(): if l[a_] in l.slice(a_ + 1) or int(v.run.relics.get(l[a_], 0)) >= D.RELIC[l[a_]].m: clean = false
		v.relic(l[0])
	ok(clean, "카드는 겹치지 않고 한도를 넘지 않는다")
	for k_ in D.RELIC: v.run.relics[k_] = D.RELIC[k_].m
	ok(v.relic_choices("room").is_empty() and v.stats().fx.size() > 20, "다 모으면 빈손이고 효과가 모두 켜진다")
	ok(D.RELIC.keys().all(func(id): return Atlas.AT.has("r_" + id)) and Ui.pages().all(func(p): return Atlas.AT.has("i_" + p[0])) and D.RELIC.size() == 72 and Ui.pages().size() == 156, "유물 72개와 장비 156개에 저마다 그림이 있다")
	v.save.codex = {}; v.leave(); v.own(Loot.unique("doom", 1, rng)); v.own(Loot.plain("helm", 1, 1, rng))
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
	ok(fine and shops == 300, "방 4개 뒤 보스, 상점 문은 막마다 나옴")
	v.begin(1); v.secure()
	ok(v.win() and v.save.tier == 2 and not v.win(), "3막 클리어 → 다음 난이도 한 번만 열림")
	fresh()
	print("결과: ", "모두 통과" if bad == 0 else "실패 %d" % bad)
	quit(bad)
