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
func inside(ui: Ui, n: String) -> void: # 굴러가는 칸 밖의 단추는 모두 화면 안에
	await wait(4)
	var all := root.get_visible_rect().grow(1)
	for b: Button in ui.find_children("*", "Button", true, false):
		var q := b.get_parent()
		while q and not q is ScrollContainer: q = q.get_parent()
		if b.is_visible_in_tree() and not q and not all.encloses(b.get_global_rect()): return ok(false, "%s %s: '%s' 단추가 화면 밖 %s" % [root.size, n, b.text, b.get_global_rect()])
	ok(true, "%s %s: 단추가 모두 화면 안" % [root.size, n])
func go() -> void:
	var a := OS.get_cmdline_user_args()
	for r in [a[0]] if a else ["1280x720", "720x1280", "720x1560"]:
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
		ui.hunt(); await inside(ui, "던전 입구")
		ui.tower(); await inside(ui, "탑")
		v.save.opt.aim = {}; v.save.opt.erase("aim")
		ui.shop(); await inside(ui, "상점")
		ui.fitting(); await inside(ui, "어떻게 입을까")
		ui.options(m.resume); await inside(ui, "설정")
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
		ok(tone.get("착용") == "red" and tone.get("강화") == "blue" and tone.get("팔기") == "gold" and tone.get("옵션") == "grape" and tone.get("잠금") == "gray", "하는 일마다 단추 빛깔이 다르다 %s" % tone)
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
		m.queue_free(); await wait(4)
	print("모두 통과" if bad == 0 else "실패 %d" % bad)
	quit(bad)
