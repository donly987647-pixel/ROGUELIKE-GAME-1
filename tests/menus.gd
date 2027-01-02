extends SceneTree
# 창 시험: 단추가 화면 밖으로 나가지 않는가, 칸 어디를 밀어도 굴러가는가, 단추 빛깔이 하는 일과 맞는가
# godot --headless --fixed-fps 60 --path . -s tests/menus.gd [-- 1280x720]
var m
var bad := 0
func ok(x: bool, t: String) -> void:
	if not x: bad += 1
	print("통과  " if x else "실패  ", t)
func _initialize() -> void: go()
func wait(n: int) -> void: for i in n: await process_frame
func mouse(p: Vector2, down) -> void:
	var e: InputEvent
	if down == null: e = InputEventMouseMotion.new(); e.button_mask = 1
	else: e = InputEventMouseButton.new(); e.button_index = 1; e.pressed = down
	p = p * Vector2(root.size) / root.get_visible_rect().size
	e.position = p; e.global_position = p
	root.push_input(e, false)
	await process_frame
func press_(a: Vector2, b: Vector2) -> void: # 눌러서 밀고 뗀다
	await mouse(a, null)
	await mouse(a, true)
	await mouse(b, null)
	await mouse(b, false)
func inside(ui: Ui, n: String) -> void: # 굴러가는 칸 밖의 단추는 모두 화면 안에
	await wait(4)
	var all := root.get_visible_rect().grow(1)
	for b: Button in ui.find_children("*", "Button", true, false):
		var q := b.get_parent()
		while q and not q is ScrollContainer: q = q.get_parent()
		if b.is_visible_in_tree() and not q and not all.encloses(b.get_global_rect()): return ok(false, "%s %s: '%s' 단추가 화면 밖 %s" % [root.size, n, b.text, b.get_global_rect()])
	ok(true, "%s %s: 단추가 모두 화면 안" % [root.size, n])
func ends(ui: Ui, v: Vault, n: String, l: Array) -> void: # 결과 화면: 안내와 장비가 아무리 많아도 나갈 단추는 화면 안에 온전히, 굴러가는 칸 밖에
	await inside(ui, n)
	var all := root.get_visible_rect()
	for t in l:
		var b: Array = ui.find_children("*", "Button", true, false).filter(func(x): return x.text.begins_with(t))
		var q: Node = b[0] if b else null
		while q and not q is ScrollContainer: q = q.get_parent()
		ok(b.size() == 1 and not q and all.encloses(b[0].get_global_rect()) and b[0].size.y >= 50, "%s %s: '%s' 단추가 늘 보인다 %s" % [root.size, n, t, b[0].get_global_rect() if b else ""])
	var s: ScrollContainer = ui.find_child("story", true, false)
	ok(s.size.y >= 150 and (s.get_child(0).size.y <= s.size.y + 1 or s.get_v_scroll_bar().max_value > s.size.y), "%s %s: 내용은 줄거나 밀어서 본다 (%d / %d)" % [root.size, n, s.size.y, s.get_child(0).size.y])
func results(ui: Ui, v: Vault) -> void:
	var some := func(k: int) -> Array: return range(k).map(func(i):
		var o := Loot.roll("boss", i % 3, 60, 0, v.rng)
		v.stamp(o)
		return o)
	v.begin(3)
	v.save.pet = "fox"
	for i in [4, 12, 30]: for a in [0, 1, 2]:
		v.run.act = a
		v.run.moon = D.MOON if a == 2 else 0
		v.run.done = a == 2
		var got := {"gold": 123456, "xp": 4321, "stone": 2345, "items": some.call(i), "melted": 0, "boss": "penguin", "pet": "fox", "egg": 1, "grew": 1, "medal": 1, "master": ["sword", 7], "wanted": Loot.unique("phoenix", v.rng), "level": 2, "moon": 2}
		for s in D.SLOTS: v.save.equip[s] = ([v.save.items.filter(func(x): return x.slot == s and x.r < 9).reduce(func(p, q): return p if p.r < q.r else q)][0]).id # 일부러 약하게 입혀 '바로 입기'까지 나오게
		v.run.worn = v.save.equip.duplicate()
		ui.secured(got, a, true)
		await ends(ui, v, "%d막 클리어, 장비 %d개" % [a + 1, i], (["더 강한 장비"] if v.stronger() else []) + (["여기서 마치기", "달빛 문"] if a == 2 and v.moonlit() else ["계속"] if a == 2 else ["마을로 귀환", "다음 막"]))
		ok(v.stronger(), "바로 입기까지 모두 나온 화면")
	v.leave()
	for i in [0, 12, 30]: for quit_ in [false, true]:
		var won: Array = some.call(i)
		ui.fallen({"gold": 99999, "stone": 888, "items": some.call(i), "kept": won}, {"tier": 12, "where": "3막 초코 용암 화산", "kills": 1234, "time": 1999.0, "by": ["초코 드래곤", "불 뿜기", 12345], "won": [], "wong": 5000, "xp": 9999, "level": v.save.level - 1, "land": 2, "quit": quit_})
		await ends(ui, v, "%s, 장비 %d+%d개" % ["귀환" if quit_ else "쓰러짐", i, i], ["마을로", "다시 모험" if quit_ else "바로 다시 도전"])
func colors_ok() -> void: # 용사 명부(웹)의 등급 빛깔도 게임과 수와 차례가 같다
	var t := FileAccess.get_file_as_string("res://web/account.js")
	var l := t.substr(t.find("const RC = [")).get_slice("]", 0).split("'").slice(1)
	var c := range(0, l.size(), 2).map(func(i): return Color(l[i]))
	ok(c.size() == D.RCOL.size() and range(c.size()).all(func(i): return absf(c[i].h - D.RCOL[i].h) < .09 or c[i].s < .2), "용사 명부의 등급 빛깔 %d가지" % c.size())
func marks_ok(v: Vault) -> void: # 강화 수치와 랭크 글자는 어느 크기의 칸에서도 겹치지 않는다
	var bad_ := []
	for z in [50, 54, 56, 60, 62, 66, 70, 72, 76, 78, 84]: for p in [0, 5, 12, 20]: for q in D.QUAL.size(): for on in [false, true]:
		var c := Cell.make(Loot.plain("ring", 1, v.rng, "", q), z)
		c.it.plus = p
		c.on = on and z >= 70 # 띠는 큰 칸에만 있다
		c.size = Vector2(z, z)
		var l := c.marks()
		var box := Rect2(4, 4, z - 8, z - 8 - (21 if c.on else 0))
		for o in l: if not box.encloses(o[0]): bad_.append([z, p, q, o[0]])
		if l.size() > 1 and l[0][0].grow(2).intersects(l[1][0].grow(1.5)): bad_.append([z, p, q])
		c.free()
	ok(bad_.is_empty(), "칸의 강화 수치와 랭크가 겹치지 않는다 %s" % [bad_.slice(0, 5)])
func words_ok(ui: Ui) -> void: # 칭호 얻는 법과 보스 등장 글이 끝까지 보인다
	Hall.tab = "title"; Hall.open(ui); await wait(4)
	var row: Control = ui.find_child("hall", true, false).find_children("*", "Button", true, false)[0]
	var titles_w: float = row.size.x - 82
	var w := 0.0
	for id in D.COSTUME: for x in Hall.lines(D.COSTUME[id].how, titles_w): w = maxf(w, Notice.wide(Ui.F9, x, 20))
	ok(w <= titles_w and D.COSTUME.values().all(func(x): return Hall.lines(x.how, titles_w).size() <= (2 if ui.tall else 1)), "칭호 글이 칸 안에 (%d / %d)" % [w, titles_w])
	m.hud.touch = true
	var z: Vector2 = m.hud.size
	var y: float = m.hud.card_y()
	var hit := []
	for b in D.BOSS: for o in [[D.BOSS_SAY[b], y + 40], [D.RIG[b][1], y + 94]]:
		var n := Notice.wide(Ui.F11, o[0], 24)
		var r := Rect2((z.x - n) / 2, o[1] - 24, n, 30)
		if r.position.x < 8: hit.append([b, "화면 밖"])
		for k in m.hud.buttons(): if r.grow(m.hud.buttons()[k][1]).has_point(m.hud.buttons()[k][0]): hit.append([b, k])
	ok(hit.is_empty() and y > z.y * .4, "보스 등장 글이 기술 단추에 가리지 않는다 %s (높이 %d)" % [hit, y])
func go() -> void:
	var a := OS.get_cmdline_user_args()
	for r in [a[0]] if a else ["1280x720", "720x1280", "720x1560", "1560x720"]:
		await process_frame # 창이 뜬 다음이라야 크기가 먹는다
		root.size = Vector2i(int(r.split("x")[0]), int(r.split("x")[1]))
		var f := "user://menus%s.json" % r # 크기마다 따로라서 나란히 돌려도 섞이지 않는다
		for x in DirAccess.get_files_at("user://"): if x.begins_with(f.get_file()): DirAccess.remove_absolute("user://" + x)
		m = load("res://scripts/main.gd").new(); m.bot = true; m.file = f; root.add_child(m)
		await wait(20)
		ok(root.get_visible_rect().size.x >= 700, "화면 크기 %s" % root.get_visible_rect().size)
		var v: Vault = m.v
		var ui: Ui = m.ui
		v.save.tier = 40; v.save.gold = 90000000; ui.tier = 40
		for i in 60: v.own(Loot.roll(["mob", "elite", "boss"][i % 3], i % 3, 0, 0, v.rng))
		for s in D.SLOTS: for i in v.save.items: if i.slot == s: v.equip(i.id); break
		for i in v.save.items: if i.id in v.worn().values(): i.plus = 9
		var it: Dictionary = {}
		for i in v.save.items: if it.is_empty() and i.id not in v.worn().values() and i.slot == "weapon" and i.aff.size() > 2: it = i
		while it.is_empty(): # 운이 나빠 마땅한 무기가 없으면 나올 때까지
			var w_ := Loot.roll("boss", 2, 60, 0, v.rng)
			if w_.slot == "weapon" and w_.aff.size() > 2: v.own(w_); it = w_
		ui.hunt(); await inside(ui, "던전 입구")
		v.save.opt.aim = {}; v.save.opt.erase("aim")
		ui.shop(); await inside(ui, "상점")
		ui.fitting(); await inside(ui, "어떻게 입을까")
		ui.options(m.resume); await inside(ui, "설정")
		var see: Control = ui.find_child("view", true, false); var sr := see.get_global_rect()
		for i in [4, 0, 3]: # 밀어서 고른다
			await press_(Vector2(lerpf(sr.position.x + 56, sr.end.x - 56, .5), sr.position.y + 62), Vector2(lerpf(sr.position.x + 56, sr.end.x - 56, i / 4.0), sr.position.y + 62))
			ok(v.save.opt.view == i, "시점 %s: %s" % [Arena.VIEW[i][0], v.save.opt.view])
		await wait(2); var far_: float = m.arena.kl; v.save.opt.view = 0; m.arena.frame(); ok(m.arena.kl < far_, "멀리 보면 작게 보인다"); v.save.opt.view = 2
		ui.guide(); await inside(ui, "마을 지도")
		ui.reroll(it); await inside(ui, "옵션 뽑기")
		var o: Array = it.aff[1].duplicate(); var gold: int = v.save.gold
		ui.find_child("opt1", true, false).pressed.emit(); await wait(2)
		ui.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with("옵션 뽑기"))[0].pressed.emit(); await wait(3)
		ok(it.aff[1][0] != o[0] and v.save.gold < gold and it.aff[0][0] != o[0], "고른 줄만 다른 옵션으로 바뀐다")
		await inside(ui, "옵션 뽑은 뒤")
		var two_: Array = [] # 합성: 모자라면 단추가 잠기고, 다 모으면 장비창에서도 합성 쪽에서도 오른다
		v.save.items = v.save.items.filter(func(x): return x.slot != "glove" or x.r != 2)
		for i in 2: two_.append(Loot.plain("glove", 2, v.rng, "", 5, 1)); v.own(two_[i])
		ui.gear(m.resume, "bag"); ui.pick = two_[0].id; ui.redo(); await inside(ui, "합성 전의 장비")
		ok(ui.find_child("join", true, false).text == "합성 2/3" and ui.find_child("join", true, false).disabled, "같은 장비가 몇 개인지 보인다")
		v.own(Loot.plain("glove", 2, v.rng, "", 5, 1)); var n_: int = v.save.items.size()
		ui.redo(); await wait(2); ui.find_child("join", true, false).pressed.emit(); await inside(ui, "합성할까요")
		ui.find_children("*", "Button", true, false).filter(func(b): return b.text == "합성")[0].pressed.emit(); await inside(ui, "합성 결과")
		ok(v.save.items.size() == n_ - 2 and v.save.items.any(func(x): return x.slot == "glove" and x.r == 2 and D.q(x) == 6), "누르면 같은 등급 그대로 랭크가 하나 오른다")
		for i in 7: v.own(Loot.plain("boot", i % 2, v.rng, "", 1, 1)); v.own(Loot.unique("doom", v.rng))
		ui.gear(m.resume, "fuse"); await inside(ui, "합성 쪽"); ui.find_child("all", true, false).pressed.emit(); await inside(ui, "한꺼번에 합성")
		ok(v.join_count() == 0, "한꺼번에 합친다"); ui.redo(); await wait(2); ui.intro(); await inside(ui, "첫 화면")
		var card: Control = ui.find_child("passport", true, false); v.had = true; ui.intro(); await wait(60); card = ui.find_child("passport", true, false)
		var keep := var_to_str(v.save) # 뒤에서 도는 전투는 내 기록을 건드리지 않는다
		for s_ in D.SLOTS + ["pet"]:
			ui.find_child("worn_" + s_, true, false).pressed.emit(); await wait(12)
			var note: Control = ui.find_child("about", true, false); var at_ := note.get_global_rect() if note else Rect2()
			if not note or not Rect2(Vector2.ZERO, ui.size).grow(1).encloses(at_): ok(false, "첫 화면: %s의 정보가 화면 안에 뜬다 %s" % [s_, at_])
			ui.drop_note(); await wait(2)
		await wait(900); ok(var_to_str(v.save) == keep, "첫 화면의 전투는 기록을 건드리지 않는다")
		for b_ in ui.find_children("*", "Button", true, false): if b_.is_visible_in_tree() and not Rect2(Vector2.ZERO, ui.size).encloses(b_.get_global_rect()): ok(false, "첫 화면의 단추가 잘리지 않는다: " + b_.text)
		ok(card and root.get_visible_rect().grow(2).encloses(card.get_global_rect().grow(-2)) and not ui.find_children("*", "Button", true, false).any(func(b): return b.is_visible_in_tree() and not card.is_ancestor_of(b) and b.get_global_rect().intersects(card.get_global_rect())), "첫 화면의 내 정보가 화면 안에 있고 단추를 가리지 않는다 %s" % [card.get_global_rect() if card else "없음"])
		ui.gear(m.resume, "bag"); await inside(ui, "장비창")
		var all_was: Array = v.save.items.duplicate() # 골라 분해와 X
		var junk_: Array = []
		for i in 5: junk_.append(Loot.plain("ring", 1, v.rng, "", 0, 1)); v.own(junk_[i])
		ui.pick = junk_[0].id; ui.redo(); await inside(ui, "X가 있는 정보"); ui.find_child("cross", true, false).pressed.emit(); await wait(3)
		ok(ui.pick < 0 and not ui.find_child("cross", true, false), "X를 누르면 정보가 닫힌다")
		ui.find_child("sift", true, false).pressed.emit(); await inside(ui, "골라 분해")
		for c_ in ui.find_children("*", "Button", true, false): if c_ is Cell and c_.it and (c_.it.id in [junk_[1].id, junk_[2].id] or c_.on and c_.get_parent() is FlowContainer): c_.pressed.emit()
		await wait(3); ok(ui.sift.size() == 2 and not ui.find_child("sift_go", true, false).disabled, "누른 것만 골라지고 입은 것은 안 골라진다 %s" % ui.sift.size())
		ui.find_child("sift_go", true, false).pressed.emit(); await wait(4)
		ok(not v.find(junk_[1].id) and not v.find(junk_[2].id) and v.find(junk_[3].id) and not ui.sifting and ui.now == "gear", "고른 것만 한 번에 분해된다")
		ui.pick = junk_[3].id; ui.redo(); await wait(3); ui.find_children("*", "Button", true, false).filter(func(b): return b.text == "분해")[0].pressed.emit(); await wait(3)
		ok(not v.find(junk_[3].id) and v.find(ui.pick) and not v.safe(v.find(ui.pick)), "하나를 분해하면 다음 장비가 이어서 뜬다")
		ui.pick = -1; v.save.items = all_was; v.save.level += 30; ui.sprout(); await inside(ui, "능력치 올리기"); ui.find_child("up10", true, false).pressed.emit(); await inside(ui, "능력치를 올린 뒤"); v.save.level -= 30; v.save.train = {}
		ui.gear(m.resume, "bag"); await inside(ui, "장비창 다시")
		var few: Array = v.save.items.duplicate() # 끝없는 가방: 천 개가 넘어도 보이는 만큼만 만들고, 내리면 이어진다
		for i in 1200: v.own(Loot.plain("ring", i % 4, v.rng))
		ui.pick = -1; ui.gear(m.resume, "bag"); await inside(ui, "아주 큰 가방")
		var count_ := func() -> int: return ui.find_child("grid", true, false).find_children("*", "Cell", true, false).size()
		var n0: int = count_.call()
		for i in 30:
			var sb: ScrollBar = ui.find_child("grid", true, false).get_v_scroll_bar()
			sb.value = sb.max_value; await wait(2)
		ok(n0 < 400 and count_.call() == v.save.items.size(), "큰 가방: 처음에는 %d칸, 끝까지 내리면 %d칸 모두 (%d개)" % [n0, count_.call(), v.save.items.size()])
		v.save.items = few; ui.gear(m.resume, "bag"); await wait(2)
		ui.only = "weapon"; ui.redo(); await inside(ui, "무기 모아 보기")
		for k in D.KINDS:
			ui.find_child("arm_" + k, true, false).pressed.emit(); await wait(3)
			var cells := ui.find_child("grid", true, false).find_children("*", "Button", true, false).filter(func(c): return c is Cell)
			var mine: Array = v.save.items.filter(func(i): return i.slot == "weapon" and i.kind == k)
			ok(cells.size() == mine.size() and cells.all(func(c): return c.it.kind == k) and (mine.is_empty() or cells.filter(func(c): return c.best).size() == 1), "%s만 %d개, 가장 센 것 하나에 표시" % [D.KIND_KO[k], mine.size()])
		ui.only = ""; ui.arm = ""; ui.order = "part"; ui.redo(); await inside(ui, "부위별")
		ui.order = "rank"
		for p in D.PET: v.save.pets[p] = 30
		var spots := {}
		for p in D.PET:
			ui.pal = p; ui.ranch(); await wait(3)
			spots[[ui.find_child("pets", true, false).get_global_rect(), ui.find_children("*", "Button", true, false).filter(func(b): return b.text in ["함께 가기", "쉬게 하기"])[0].get_global_rect()]] = 1
		ok(spots.size() == 1, "펫 %d마리 어느 것을 골라도 창과 단추의 자리가 같다" % D.PET.size())
		await inside(ui, "펫 목장")
		ui.gear(m.resume, "bag"); await wait(3)
		ui.pick = v.at("weapon").id; ui.redo(); await inside(ui, "입은 장비")
		ui.pick = it.id; ui.redo(); await inside(ui, "견주기")
		var tone := {}
		for b: Button in ui.find_children("*", "Button", true, false): if b.has_meta("tone"): tone[b.text.split(" ")[0]] = b.get_meta("tone")
		ok(tone.get("착용") == "red" and tone.get("강화") == "blue" and tone.get("분해") == "gold" and tone.get("옵션") == "grape" and tone.get("잠금") == "gray", "하는 일마다 단추 빛깔이 다르다 %s" % tone)
		var sc: ScrollContainer = ui.find_children("*", "ScrollContainer", true, false)[-1]
		var wear: Button = ui.find_children("*", "Button", true, false).filter(func(b): return b.text == "착용")[0]
		var bar := sc.get_v_scroll_bar()
		if bar.max_value <= bar.page: # 다 보이면 밀 것이 없다. 낮은 칸으로 줄여 놓고 민다
			ok(sc.get_child(0).size.y <= sc.size.y + 1, "설명이 한눈에 다 보인다")
			var pan: Control = sc.get_parent().get_parent()
			pan.custom_minimum_size.y = 0
			sc.size_flags_vertical = 0
			sc.custom_minimum_size.y = 200
			await wait(4)
		for w in [["글 위", sc.get_global_rect().get_center()], ["장비 그림 위", sc.find_children("*", "Button", true, false)[-1].get_global_rect().get_center()], ["착용 단추 위", wear.get_global_rect().get_center()]]:
			sc.scroll_vertical = 0
			var worn: Dictionary = v.worn().duplicate()
			await mouse(w[1], true)
			for i in 8: await mouse(w[1] - Vector2(0, 12 * (i + 1)), null)
			await mouse(w[1] - Vector2(0, 96), false)
			await wait(30)
			ok(sc.scroll_vertical > minf(40, (bar.max_value - bar.page) * .8) and worn == v.worn() and ui.pick == it.id and wear.scale == Vector2.ONE, "%s 밀면 설명이 굴러가고 아무것도 눌리지 않는다 (%d)" % [w[0], sc.scroll_vertical])
		await mouse(wear.get_global_rect().get_center(), true); await mouse(wear.get_global_rect().get_center(), false); await wait(4)
		ok(v.at("weapon").id == it.id, "밀지 않고 누르면 입는다")
		marks_ok(v)
		colors_ok()
		await words_ok(ui)
		await results(ui, v)
		m.queue_free(); await wait(4)
	print("모두 통과" if bad == 0 else "실패 %d" % bad)
	quit(bad)
