class_name Gate
extends RefCounted
# 디저트 던전의 입구: 왼쪽은 어디로, 오른쪽은 무엇을 들고
const L := HORIZONTAL_ALIGNMENT_LEFT
const R := HORIZONTAL_ALIGNMENT_RIGHT

static func open(u: Ui) -> void:
	var v := u.v
	u.tier = clampi(u.tier, 1, v.save.tier)
	var me := func(): open(u)
	u.again = me
	var all := Desk.open(u, "hunt", "디저트 던전", "gate", func(): u.act.emit("close", null))
	var r := Desk.pair(u, all)
	var l := Desk.pane(u, r, 420, not u.tall)
	step(u, l, me)
	foes(u, l, me)
	if not u.tall: # 가로 화면은 무기 칸이 좁아 난이도 밑에
		if not l.find_child("rules", true, false): stand(u, l)
		suit(u, l, me)
	arms(u, Desk.pane(u, r), me)
	if u.tall: r.move_child(l.get_parent(), -1) # 난이도 화살표도 엄지 가까이
	var b := u.row(all, 10)
	var d := u.button(b, "전리품 표", func(): Hall.drops(u, me), false, false, 22)
	d.custom_minimum_size = Vector2(0 if u.tall else 204, 64)
	if u.tall: d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var go := u.button(b, "출발", func(): u.act.emit("begin", u.tier), true, false, 28)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.size_flags_stretch_ratio = 1.4
	go.custom_minimum_size.y = 64
static func step(u: Ui, to: Node, me: Callable) -> void: # 난이도 고르기
	var r := u.row(to, 8)
	u.button(r, "◀", func():
		u.tier -= 1
		me.call(), false, u.tier <= 1).custom_minimum_size.x = 64
	var t := Control.new() # '난이도'는 고딕, 숫자는 통통한 금빛 글씨로
	t.custom_minimum_size = Vector2(190, 64)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.draw.connect(func(): Notice.tier(t, t.size / 2, u.tier, 54, true))
	r.add_child(t)
	u.button(r, "▶", func():
		u.tier += 1
		me.call(), false, u.tier >= u.v.save.tier).custom_minimum_size.x = 64
static func foes(u: Ui, l: Node, me: Callable) -> void:
	var v := u.v
	var k := u.tier
	var hs := ["적 생명력", "적 공격력", "장비 드롭률", "골드"].map(func(x): return [x if u.tall else x.substr(x.rfind(" ") + 1), 0, HORIZONTAL_ALIGNMENT_CENTER])
	Desk.table(u, l, hs, [{"c": [[Ui.times(D.tier_hp(k) / D.tier_hp(1)), Ui.BAD if k > 1 else Ui.TXT], [Ui.times(D.tier_dmg(k) / D.tier_dmg(1)), Ui.BAD if k > 1 else Ui.TXT], ["+%s%%" % Hall.tidy(snappedf((D.drops_up(k) - 1) * 100, .1)), Ui.GOOD], ["+%d%%" % roundi((D.gold_up(k) - 1) * 100), Ui.GOOD]]}])
	advise(u, l, k)
	if k >= v.save.tier: u.label(l, "3막까지 깨면 난이도 %d이 열립니다" % (k + 1), 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	var who: String = v.save.aim if v.save.aim else v.wanted()
	if who: Desk.item(u, l, {"t": D.BOSS_KO[who], "s": "이 보스를 노리고 있습니다" if who == v.save.aim else "오늘의 수배범: 특별 상자", "c": Ui.ROSE, "h": 66,
		"draw": func(c, p): Hall.face(c, who, p, 50)}, false, func():
			Hall.land = mini(D.region(who), D.NIGHT)
			Hall.foe = who
			Hall.drops(u, me))
	var on := D.TIER_RULE.values().filter(func(x): return k >= D.TIER_RULE.find_key(x))
	if on.is_empty(): return
	on.reverse() # 새로 붙은 것부터
	if u.tall: # 세로 화면은 자리가 모자라 새로 붙은 것 둘만. 모두는 물음표에 있다
		for i in mini(2, on.size()): u.label(l, "· " + on[i], 20, Color("ffa08a"))
		return
	Desk.part(u, l, "이 난이도의 규칙", "%d가지" % on.size())
	var s := Desk.roll(u, l, "rules")
	s.add_theme_constant_override("separation", 4)
	for x in on: u.label(s, "· " + x, 20, Color("ffa08a"), L, true)
static func arms(u: Ui, c: Node, me: Callable) -> void: # 이번 모험에 들고 갈 무기: 숙련과 쉰 기운을 보고 돌려 쓰게 한다
	var v := u.v
	var mine: String = v.at("weapon").get("kind", "")
	Desk.part(u, c, "무기 종류", "모험 중에는 바꿀 수 없습니다")
	var r := u.row(c, 8)
	for k in D.KINDS:
		var it := v.at("weapon") if k == mine else v.arms(k)
		var fresh := v.rested(k)
		var b := Hall.plain(r, Vector2(0, 150))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.draw.connect(func():
			var z := b.size
			var on: bool = k == mine
			b.draw_rect(Rect2(Vector2.ZERO, z), Desk.GOLD if on else Desk.DARK)
			b.draw_rect(Rect2(3, 3, z.x - 6, z.y - 6), Desk.PICK if on else Desk.BAND[1] if b.is_hovered() else Desk.BAND[0])
			Art.fit(b, Icon.of(it) if it else "i_%s0" % k, Vector2(z.x / 2, 44), 58)
			b.draw_string(Ui.F11, Vector2(0, 98), D.KIND_KO[k], HORIZONTAL_ALIGNMENT_CENTER, z.x, 24, Ui.ROSE if on else Ui.TXT)
			b.draw_string(Ui.F9, Vector2(0, 122), "숙련 %d" % v.master(k) if it else "빌려 씀", HORIZONTAL_ALIGNMENT_CENTER, z.x, 20, Color("8ac4ff") if it else Ui.DIM)
			var left := D.mastery_left(int(v.save.skilled.get(k, 0)))
			b.draw_rect(Rect2(14, 131, z.x - 28, 8), Desk.DARK)
			b.draw_rect(Rect2(16, 133, (z.x - 32) * minf(1, left[0] / float(left[1])), 4), Color("58b0ff"))
			if fresh: # 쉬는 동안 쌓인 기운
				Desk.chip(b, Vector2(z.x - 7, 20), "★%d" % fresh, Color("7ad86a"))
			if v.save.won.has(k) and u.tier in v.save.won[k].t: Art.fit(b, "u_medal", Vector2(20, 20), 28)) # 이 난이도를 이 무기로 깼다
		for x in ["mouse_entered", "mouse_exited"]: b.connect(x, b.queue_redraw)
		b.pressed.connect(func():
			v.arm(k)
			u.sfx.play("pick")
			u.act.emit("wear", null)
			me.call(), CONNECT_DEFERRED)
	var n := v.rested(mine)
	if n: u.label(c, "푹 쉰 %s ★%d: %s" % [D.KIND_KO[mine], n, Ui.rest_text(n)], 20, Ui.GOOD, L, true)
	# 고른 종류로 가진 무기 모두. 누르면 바로 손에 든다
	var its := v.armed(mine)
	var held := v.at("weapon")
	Desk.part(u, c, "들고 갈 %s" % D.KIND_KO.get(mine, "무기"), "%d자루" % its.size())
	var f := u.flow(u.scroll(c), 8)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var kit := v.kit()
	var pw := v.force(v.stats())
	for it in its:
		var cell := Cell.make(it, 76)
		cell.sel = it.id == held.get("id", -1)
		cell.on = cell.sel
		cell.gain = 0 if cell.sel else maxi(0, v.force(v.stats(it, kit)) - pw)
		cell.pressed.connect(func():
			v.bear(it.id)
			u.sfx.play("pick")
			u.act.emit("wear", null)
			me.call(), CONNECT_DEFERRED)
		f.add_child(cell)
	if u.tall: suit(u, c, me)
	if held.is_empty(): return
	var h := u.row(c, 8)
	u.seal(h, held)
	u.label(h, "%s%s" % [held.n, " +%d" % held.plus if held.plus else ""], 24, D.tint(held).lightened(.22))
	u.gap(h)
	u.label(h, "전투력 %s" % Ui.num(pw), 24, Ui.GOLD)
	if held.u and not D.UNIQ[held.u].has("set"):
		u.own(c, held.u, 20, false)
		u.rich(c, D.UNIQ[held.u].d, 20, Ui.TXT, false)

static func advise(u: Ui, l: Node, k: int) -> void: # 권장 전투력과 지금 내 전투력
	var need := D.advised(k)
	var mine := u.v.force(u.v.stats())
	var ok := mine >= need
	var c := Color("7ad86a") if ok else Color("ffc850") if mine >= need * .6 else Color("ff8a6a")
	var p := Control.new()
	p.name = "advise"
	p.custom_minimum_size.y = 66
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.draw.connect(func():
		var z := p.size
		p.draw_rect(Rect2(Vector2.ZERO, z), Desk.DARK)
		p.draw_rect(Rect2(3, 3, z.x - 6, z.y - 6), Color("3a2c48"))
		p.draw_string(Ui.F9, Vector2(14, 25), "권장 전투력", L, -1, 20, Ui.DIM)
		p.draw_string(Ui.F9, Vector2(0, 25), "내 전투력", R, z.x - 14, 20, Ui.DIM)
		p.draw_string(Ui.F11, Vector2(14, 53), Ui.num(need), L, -1, 24, Ui.GOLD)
		p.draw_string(Ui.F11, Vector2(0, 53), Ui.num(mine), R, z.x - 14, 24, c)
		p.draw_string(Ui.F9, Vector2(0, 42), "쉽게 깹니다" if ok else "해볼 만합니다" if mine >= need * .6 else "잘 피해야 합니다" if mine >= need * .35 or k == 1 else "아직 벅찹니다", HORIZONTAL_ALIGNMENT_CENTER, z.x, 20, c))
	l.add_child(p)
static func stand(u: Ui, to: Node) -> void: # 남는 자리에는 떠날 채비를 마친 내 용사
	var p := Control.new()
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.clip_contents = true
	var t0 := Time.get_ticks_msec()
	p.draw.connect(func():
		if p.size.y < 130: return
		var q := Vector2(p.size.x / 2, p.size.y / 2 + 76)
		Art.fit(p, "glow", q - Vector2(0, 70), 150, Color(1, .75, .85, .6))
		Art.put(p, "shade", q, Vector2(5, 5), 0, Color(.3, .1, .2, .22))
		u.figure(p, q, (Time.get_ticks_msec() - t0) / 1000.0))
	p.create_tween().set_loops().tween_callback(p.queue_redraw).set_delay(.08)
	to.add_child(p)
static func suit(u: Ui, c: Node, me: Callable) -> void:
	var v := u.v
	var o: Dictionary = D.COSTUME[v.save.costume] # 쓰고 있는 칭호. 여기서 바로 바꾼다
	Desk.part(u, c, "칭호")
	var sr := u.row(c, 10)
	sr.add_child(Icon.make(o.ic, 44, Color.WHITE))
	var sq := u.col(sr, 0)
	sq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sq.alignment = BoxContainer.ALIGNMENT_CENTER
	u.label(sq, o.n, 24, Ui.ROSE)
	u.rich(sq, o.d, 20, Ui.TXT, false)
	var sb := u.button(sr, "칭호 바꾸기", func(): Hall.swap(u, me), false, false, 20)
	sb.name = "suit"
	sb.custom_minimum_size = Vector2(160, 52)
	sb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
