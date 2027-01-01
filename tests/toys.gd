extends SceneTree
# 방 장치 여덟 가지가 제 일을 하는지: godot --headless --fixed-fps 60 --path . -s tests/toys.gd  (뒤에 -- <폴더>를 붙이고 화면을 켜면 그림도 남긴다)
var m: Node
var fails := 0
func ok(b: bool, t: String) -> void:
	print("  통과 " if b else "  실패 ", t)
	if not b: fails += 1
func _initialize() -> void: go()
func room(k: String, kind := "fight") -> Dictionary: # 장치 하나만 있는 방에 들어간다
	Toys.force = [k]
	m.v.run.act = 0
	m.v.run.room = 1
	m.v.run.kind = kind
	m.play()
	var a: Arena = m.arena
	a.waves = [[["jelly", false]]]
	a.into = 0
	a.rest = 99
	await wait(20)
	var l := a.toys.list.filter(func(o): return o.k == k)
	ok(not l.is_empty(), "%s 놓임" % k)
	if l.is_empty(): return {}
	a.hero.p = a.fit(l[0].p + Vector2(0, 2.5), .5)
	a.hero.safe = 9
	return l[0]
func mob(q: Vector2) -> Foe:
	var f: Foe = m.arena.spawn("jelly", m.arena.fit(q, .5))
	f.born = 0
	f.top = 1e6
	f.hp = 1e6
	return f
func wait(n: int) -> void: for i in n: await process_frame
func snap(t: String) -> void:
	var g := OS.get_cmdline_user_args()
	if g.is_empty(): return
	await process_frame
	root.get_texture().get_image().save_png("%s/%s.png" % [g[0], t])
func go() -> void:
	m = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://test_toys.json"
	for e in ["", ".bak", ".old"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
	Plan.force = "hall"
	await wait(10)
	m.v.begin(1)
	m.v.save.seen = true
	var a: Arena = m.arena
	var o: Dictionary = await room("mine")
	var f := mob(o.p + Vector2(1.5, 0))
	a.strike(o.p, .5, .1, {"sec": true})
	await wait(20)
	await snap("mine")
	ok(o.n == 1 and a.zones.size() > 0, "통: 붉은 예고가 먼저 보인다")
	await wait(50)
	ok(f.hp < 1e6 - 20 and o not in a.toys.list and not a.rocks.any(func(r): return r[0] == o.p), "통: 터져서 적을 치고 사라진다")
	o = await room("pad")
	a.hero.p = o.p
	a.pad.move = Vector2(-signf(o.p.x), 0)
	await wait(3)
	a.pad.move = Vector2.ZERO
	ok(not a.hero.hop.is_empty() and a.hero.up() > 0, "발판: 튀어 오른다")
	f = mob(a.hero.hop.b)
	await wait(12)
	await snap("pad")
	await wait(30)
	ok(a.hero.hop.is_empty() and a.hero.p.distance_to(o.p) > 3 and a.plan.deep(a.hero.p) >= 0 and f.hp < 1e6, "발판: 바닥 안에 내려 적을 친다")
	o = await room("bell")
	for i in 5: mob(o.p + Vector2(i * 2 - 4, 4))
	a.strike(o.p, .5, .1)
	ok(a.falls.size() == 5 and o.t > 10, "종: 적마다 별사탕")
	await wait(16)
	await snap("bell")
	await wait(70)
	ok(a.foes.any(func(x): return x.hp < 1e6) and a.falls.is_empty(), "종: 맞는다")
	o = await room("spin")
	f = mob(o.p + Vector2(2.6, 0))
	a.strike(o.p, .5, .1)
	await wait(24)
	await snap("spin")
	await wait(50)
	ok(f.hp < 1e6, "풍차: 돌며 친다")
	o = await room("belt")
	a.hero.p = o.p
	var x: float = a.hero.p.x
	await wait(20)
	await snap("belt")
	ok((a.hero.p.x - x) * o.dir.x > .6, "컨베이어: 떠밀린다")
	o = await room("curse")
	a.hero.p = a.fit(o.p + Vector2(0, 1.5), .5)
	await wait(30)
	await snap("curse")
	ok(o.gauge > .3 and o.n == 0, "저주 상자: 잠깐 서 있어야 한다")
	await wait(50)
	ok(a.prize and a.foes.any(func(x): return x.elite) and a.foes.size() == 6, "저주 상자: 정예와 무리, 그리고 상")
	await snap("curse2")
	o = await room("bush")
	a.hero.safe = 0
	a.hero.hp = a.hero.st.hp * .5
	a.strike(o.p, .5, .1)
	ok(a.drops.any(func(d): return d.has("snack")), "덤불: 딸기가 나온다")
	await wait(10)
	await snap("bush")
	a.hero.p = a.drops[0].to
	await wait(40)
	ok(a.hero.hp > a.hero.st.hp * .55, "덤불: 먹으면 낫는다")
	o = await room("pig")
	for i in 12:
		a.strike(o.p, .5, .1)
		await wait(10)
		if i == 6: await snap("pig")
	await wait(100)
	ok(o not in a.toys.list and m.v.run.gold > 20, "돼지: 금화가 쏟아지고 깨진다 (%d)" % m.v.run.gold)
	Toys.force = []
	Plan.force = ""
	var n := {}
	var bad := 0
	for i in 60: # 어느 방 모양에서도 벽 속이나 문 앞에 놓이지 않는다
		m.v.run.act = i % 3
		m.v.run.room = i % 4
		m.v.run.kind = ["fight", "elite", "horde", "hold", "thief", "trap"][i % 6]
		m.v.save.runs = i
		m.play()
		for t in a.toys.list:
			n[t.k] = n.get(t.k, 0) + 1
			if a.plan.deep(t.p) < 1.5 or t.p.distance_to(a.plan.into) < 5: bad += 1
	ok(bad == 0 and n.size() == Toys.KIND.size(), "방 60개에 고루 놓인다 %s" % n)
	# 처치 회복은 한꺼번에 차오르지 않는다
	a.hero.st.kill = 50.0
	a.hero.hp = 1
	for i in 20: a.hero.feed(a.hero.st.hp * .5)
	ok(a.hero.hp <= 1 + a.hero.st.hp * D.SIP[1] + .01, "처치 회복의 한도")
	# 자동 장착
	var v: Vault = m.v
	var r := Loot.plain("ring", 2, 9, v.rng)
	v.stamp(r)
	v.take(r)
	m.got(r)
	ok(v.worn().ring == r.id, "주우면 바로 입는다")
	r.lock = true
	var r2 := Loot.plain("ring", 5, 20, v.rng)
	v.stamp(r2)
	v.take(r2)
	m.got(r2)
	ok(v.worn().ring == r.id, "잠근 장비는 벗지 않는다")
	r.lock = false
	v.save.opt.wear = false
	m.got(r2)
	ok(v.worn().ring == r.id, "끄면 그대로")
	v.save.opt.wear = true
	var w := Loot.plain("weapon", 5, 20, v.rng, "bow")
	v.stamp(w)
	v.take(w)
	m.got(w)
	ok(v.at("weapon").kind == "sword", "무기 종류는 멋대로 바꾸지 않는다")
	# 마을 상점, 뽑기, 옛 저장의 처치 회복
	a.paused = true
	v.leave()
	v.save.gold = 100000
	var had: int = v.save.items.size()
	var st := v.stand()
	var half: int = v.price(st.shop[st.sale])
	var full: int = st.shop[st.sale].ilv
	ok(st.shop.size() == 3 and st.shop.all(func(i): return i.r >= 3) and half < roundi(D.PRICE[st.shop[st.sale].r] * D.SHOP_UP * D.grow(full) * .51), "마을 상점: 영웅 이상 세 벌, 하나는 반값")
	var paid: int = v.save.gold
	ok(v.buy(st.sale) and v.save.gold == paid - half and v.save.items.size() == had + 1 and st.shop[st.sale].is_empty(), "마을 상점: 산 값만큼 줄고 가방에 들어온다")
	v.save.gold = 10000000
	for k in D.WARE: # 물건마다 정말로 무언가를 준다
		st.wares = [{"k": k, "n": 2}]
		var cost := v.ware_cost(st.wares[0]); var purse: int = v.save.gold
		if k in D.TREATS or k == "snack": continue
		var gain_ := v.buy_ware(0)
		ok(not gain_.is_empty() and v.save.gold <= purse - cost + 1 and st.wares[0].n == 1, "마을 물건: " + D.WARE[k].n)
	v.save.gold = 0
	ok(not v.buy((st.sale + 1) % 3) and v.buy_ware(0).is_empty(), "골드가 없으면 사지 못한다")
	var h: Dictionary = v.save.items[0]
	h.aff = [["heal", 6]]
	v.soften()
	ok(h.aff[0][1] == 3, "옛 장비의 처치 회복은 절반")
	print("결과: ", "모두 통과" if fails == 0 else "실패 %d" % fails)
	quit(1 if fails else 0)
