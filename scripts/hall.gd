class_name Hall
extends RefCounted
# 명예의 전당(칭호, 수련, 현상수배, 수집 보상)과 던전의 전리품 표
const TABS := {"title": "칭호", "medal": "현상수배", "shelf": "수집 보상"}
static var tab := "title"
static var suit := ""     # 보고 있는 칭호
static var land := 0      # 전리품 표에서 보고 있는 지역. 4는 공통
static var foe := ""      # 전리품 표에서 보고 있는 보스

static func open(u: Ui) -> void:
	u.again = func(): open(u)
	var v := u.v
	var keep := u.seen_at("hall")
	var m := u.screen("wear", .6)
	var all := u.col(m, 10)
	var head := u.row(all, 12)
	u.title(head, "명예의 전당", 36)
	u.gap(head)
	if not u.tall: u.money(u.panel(head, 12, "card"), v.save.gold, v.save.mats)
	u.helper(head, "wear")
	u.button(head, "닫기", func(): u.act.emit("close", null)).custom_minimum_size.x = 110
	var tabs := u.row(all, 8)
	for k in TABS:
		var b := u.button(tabs, TABS[k], func():
			tab = k
			open(u), k == tab, false, 22 if not u.tall else 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 50
	match tab:
		"title": titles(u, all, keep)
		"medal": posters(u, all, keep)
		"shelf": rewards(u, all)

static func bar(u: Ui, to: Node) -> void: # 용사 레벨과 경험
	var v := u.v
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 42)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var need := D.xp_need(v.save.level)
		u_bar(c, Rect2(Vector2.ZERO, c.size), float(v.save.xp) / need, Color("ffb02e"), "용사 레벨 %d     경험 %s / %s%s" % [v.save.level, Ui.num(v.save.xp), Ui.num(need), "     남은 점수 %d" % v.points() if v.points() else ""]))
	to.add_child(c)
static func u_bar(c: Control, r: Rect2, k: float, col: Color, t: String, z := 20) -> void:
	c.draw_rect(r, Ui.INK)
	c.draw_rect(r.grow(-4), Color("8a6474"))
	var q := Rect2(r.position + Vector2(4, 4), Vector2((r.size.x - 8) * clampf(k, 0, 1), r.size.y - 8))
	c.draw_rect(q, col)
	c.draw_rect(Rect2(q.position, Vector2(q.size.x, q.size.y * .35)), col.lightened(.35))
	var y := r.position.y + r.size.y / 2 + z * .38
	c.draw_string_outline(Ui.face(z), Vector2(r.position.x, y), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, z, 8, Ui.INK)
	c.draw_string(Ui.face(z), Vector2(r.position.x, y), t, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, z, Color.WHITE)

# ---------- 칭호 ----------
static func titles(u: Ui, all: Node, keep: int) -> void:
	var v := u.v
	if not D.COSTUME.has(suit): suit = v.save.costume
	var r: BoxContainer = u.col(all, 12) if u.tall else u.row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var o: Dictionary = D.COSTUME[suit]
	var got: bool = v.save.costumes.has(suit)
	var lp := u.panel(r, 22)
	lp.custom_minimum_size.x = 0 if u.tall else 400
	var l := u.col(lp, 8)
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	var ic := Icon.make(o.ic, 120, Color.WHITE if got else Icon.DARK, Color(1, .8, .4, .6) if got else Color.TRANSPARENT)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	l.add_child(ic)
	u.title(l, o.n, 34, Ui.ROSE if got else Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	u.rich(l, o.d)
	u.rule(l)
	if got:
		var on: bool = v.save.costume == suit
		u.label(l, "얻은 법: " + o.how, 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		u.button(l, "지금 쓰는 칭호" if on else "이 칭호 쓰기", func():
			v.put_on(suit)
			u.sfx.play("relic")
			u.act.emit("wear", null)
			open(u), true, on)
	elif o.has("cost"): u.button(l, "얻기  %s 골드" % Ui.num(o.cost), func():
		if v.buy_costume(suit):
			u.sfx.play("unique")
			open(u), true, v.save.gold < o.cost)
	else:
		u.label(l, "얻는 법: " + o.how, 24, Ui.TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
		if o.need[1] > 1 and o.need[0] != "tier": u.label(l, "%s / %s" % [Ui.num(mini(v.tally(o.need[0]), o.need[1])), Ui.num(o.need[1])], 24, Ui.JADE, HORIZONTAL_ALIGNMENT_CENTER)
	var side := u.col(r, 8)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	u.label(side, "모은 칭호 %d / %d     겉모습은 입은 장비가 정하고, 칭호는 힘을 줍니다" % [v.save.costumes.size(), D.COSTUME.size()], 20, Ui.CREAM, HORIZONTAL_ALIGNMENT_LEFT, true)
	var pn := u.panel(side, 16)
	pn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sc := u.scroll(pn)
	sc.name = "hall"
	var g := u.shelf(sc, 2)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id in D.COSTUME:
		var x: Dictionary = D.COSTUME[id]
		var has_: bool = v.save.costumes.has(id)
		var b := plain(g, Vector2(0, 78))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.draw.connect(func():
			var on: bool = v.save.costume == id
			Cell.frame(b, Rect2(Vector2.ZERO, b.size), Color("ffc850") if on else Color("ff8ab0"), 1, has_)
			Art.fit(b, x.ic, Vector2(40, 39), 48, Color.WHITE if has_ else Icon.DARK)
			b.draw_string(Ui.F11, Vector2(76, 36), x.n, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 82, 24, Ui.ROSE if has_ else Ui.DIM)
			b.draw_string(Ui.F9, Vector2(76, 62), "쓰는 중" if on else "얻음" if has_ else x.how, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 82, 20, Ui.GOOD if on else Ui.DIM)
			if id == suit: b.draw_rect(Rect2(Vector2(2, 2), b.size - Vector2(4, 4)), Color("ff4a78"), false, 5))
		b.pressed.connect(func():
			suit = id
			u.sfx.play("tap")
			open(u), CONNECT_DEFERRED)
	sc.set_deferred("scroll_vertical", keep)
static func plain(to: Node, z: Vector2) -> Button: # 직접 그리는 단추
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.custom_minimum_size = z
	to.add_child(b)
	return b

# ---------- 레벨업 (수련장의 한 쪽) ----------
static func levels(u: Ui, all: Node, keep: int) -> void:
	var v := u.v
	bar(u, all)
	var r: BoxContainer = u.col(all, 10) if u.tall else u.row(all, 12)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# 왼쪽: 점수 나누기
	var p := u.panel(r, 14)
	for k in ["size_flags_horizontal", "size_flags_vertical"]: p.set(k, Control.SIZE_EXPAND_FILL)
	var s := u.col(p, 6)
	var hd := u.row(s, 8)
	u.label(hd, "남은 점수 %d" % v.points(), 24, Ui.GOOD if v.points() else Ui.DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	u.gap(hd)
	u.button(hd, "되돌리기 (공짜)", func():
		u.ask("나눠 준 점수를 모두 거두어 다시 나눌까요?", "되돌리기", func():
			v.forget()
			u.act.emit("wear", null)
			u.dojo(), u.dojo), false, v.save.train.is_empty(), 20).custom_minimum_size.y = 44
	var sc := u.scroll(s)
	var q := u.col(sc, 6)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in D.TRAIN:
		var o: Dictionary = D.TRAIN[k]
		var n := int(v.save.train.get(k, 0))
		var c := u.panel(q, 6, "card", Color.WHITE.lerp(Color(o.c), .14))
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var w := u.row(c, 10)
		w.add_child(Icon.make(o.ic, 40, Color.WHITE))
		var t := u.col(w, 0)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		u.label(t, "%s  %d" % [o.n, n], 20, Color(o.c))
		u.rich(t, o.d % tidy(o.s.values()[0] * n), 20, Ui.TXT, false)
		for i in [1, 10]:
			var b := u.button(w, "+%d" % i, func():
				if v.drill(k, i): u.sfx.play("stamp", 1.1)
				u.act.emit("wear", null)
				u.dojo(), i == 1, v.points() < 1)
			b.custom_minimum_size = Vector2(68, 48)
	# 오른쪽: 레벨로 열리는 것
	var p2 := u.panel(r, 14)
	for k in ["size_flags_horizontal", "size_flags_vertical"]: p2.set(k, Control.SIZE_EXPAND_FILL)
	var s2 := u.col(p2, 6)
	u.label(s2, "레벨 선물", 24, Ui.ROSE)
	u.rich(s2, "레벨마다 공격력 +%s%%, 생명력 +%s%%, 점수 1점, 뽑기권 1장. 5레벨마다 뽑기권 3장 더!" % [D.GROWN.atkp, D.GROWN.hpp], 20, Ui.TXT, false)
	var sc2 := u.scroll(s2)
	sc2.name = "moves"
	var g := u.col(sc2, 6)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var at := 0
	for o in D.STEP:
		var got: bool = v.save.level >= o.lv
		if got: at += 1
		var c := u.panel(g, 6, "card", Color("fff4c0") if got else Color("e4d4d8"))
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		c.custom_minimum_size.y = 62
		var w := u.row(c, 10)
		w.add_child(Icon.make(o.ic, 40, Color.WHITE if got else Icon.DARK))
		var t := u.col(w, 0)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		u.label(t, "레벨 %d  %s" % [o.lv, o.n], 20, Color("c87400") if got else Ui.DIM)
		u.rich(t, o.d, 20, Ui.TXT if got else Ui.DIM, false)
		if got: u.label(w, "얻음", 20, Ui.GOOD).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sc2.set_deferred("scroll_vertical", keep if keep else maxi(0, at - 2) * 68) # 다음에 열릴 것이 보이게
static func tidy(x: float) -> String: return str(roundi(x)) if absf(x - roundf(x)) < .05 else "%.1f" % x

# ---------- 현상수배 ----------
static func face(c: CanvasItem, b: String, p: Vector2, z: float, col := Color.WHITE) -> void: # 보스 그림을 z 안에
	var r: Array = Atlas.AT[b + "_0"]
	Art.fit(c, b + "_0", p, 24.0 * z / maxf(r[2], r[3]), col)
static func medal_row(c: CanvasItem, p: Vector2, n: int, z := 24.0) -> void:
	for i in D.MEDAL.size(): Art.fit(c, "u_medal", p + Vector2(i * z * 1.05, 0), z, Color.WHITE.lerp(D.MEDAL_COL[i], .75) if i < n else Color(.3, .15, .25, .25))
static func posters(u: Ui, all: Node, keep: int) -> void:
	var v := u.v
	var w := v.wanted()
	var top := u.panel(all, 12, "card", Color("fff0c0") if w else Color.WHITE)
	u.rich(top, "오늘의 수배범: %s. 오늘 처음 잡으면 행운 %d%%가 실린 상자를 하나 더 줍니다." % [D.BOSS_KO[w], D.WANTED_LUCK] if w else "오늘의 수배범을 이미 잡았습니다. 내일 새 얼굴이 걸립니다." if v.save.wanted.get("day", "") == Vault.today() else "보스를 3번 잡으면 날마다 새 수배범이 걸립니다.", 20, Ui.TXT)
	u.label(all, "토벌 보너스: 모든 피해 +%s%%" % tidy(v.medals() * D.MEDAL_UP), 24, Color("ffe070"), HORIZONTAL_ALIGNMENT_CENTER)
	var p := u.panel(all, 16)
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sc := u.scroll(p)
	sc.name = "hall"
	var g := u.shelf(sc, 2 if u.tall else 4)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for b in D.BOSS:
		var n := v.beat(b)
		var o := plain(g, Vector2(0, 196))
		o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		o.draw.connect(func():
			var z := o.size
			Cell.frame(o, Rect2(Vector2.ZERO, z), Color("ffb02e") if b == w else Color("e0b080"), 1, n > 0 or b == w)
			face(o, b, Vector2(z.x / 2, 62), 92, Color.WHITE if n else Icon.DARK)
			o.draw_string(Ui.F11, Vector2(4, 132), D.BOSS_KO[b] if n else "???", HORIZONTAL_ALIGNMENT_CENTER, z.x - 8, 24, Ui.ROSE if n else Ui.DIM)
			medal_row(o, Vector2(z.x / 2 - 50, 152), v.medal(b))
			var to := D.MEDAL.filter(func(x): return x > n)
			o.draw_string(Ui.F9, Vector2(4, 184), "%d회 토벌%s" % [n, " · 다음 %d" % to[0] if to else ""], HORIZONTAL_ALIGNMENT_CENTER, z.x - 8, 20, Ui.DIM)
			if b == w: Stall.tag(o, Vector2(46, 20), "수배!", Color("ffe070")))
		o.pressed.connect(func():
			u.sfx.play("tap")
			land = mini(D.region(b), D.NIGHT)
			foe = b
			drops(u, func(): open(u)), CONNECT_DEFERRED)
	sc.set_deferred("scroll_vertical", keep)

# ---------- 수집 보상 ----------
static func rewards(u: Ui, all: Node) -> void:
	var v := u.v
	var p := u.panel(all, 20)
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var s := u.col(u.scroll(p), 14)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	u.rich(s, "도감에 새로 실릴 때마다 영원한 힘이 쌓입니다. 팔거나 분해해도 기록은 남습니다.", 20, Ui.TXT, false)
	for k in D.SHELF:
		var o: Dictionary = D.SHELF[k]
		var h := v.shelf(k)
		var n: int = h[0] / o.each
		var c := u.panel(s, 14, "card")
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var q := u.col(c, 6)
		u.line(q, "%s  %d / %d" % [o.n, h[0], h[1]], "지금 " + total(o, n), Ui.GOOD if n else Ui.DIM, 24, Ui.ROSE)
		var b := Control.new()
		b.custom_minimum_size.y = 34
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var full: bool = h[0] >= h[1]
		b.draw.connect(func(): u_bar(b, Rect2(Vector2.ZERO, b.size), 1.0 if full else float(h[0] % o.each) / o.each, Color("7ad86a"), "모두 모았습니다!" if full else "%d개만 더 모으면 %s" % [o.each - h[0] % o.each, o.d]))
		q.add_child(b)
static func total(o: Dictionary, n: int) -> String: # 지금까지 쌓인 것
	var k: String = o.s.keys()[0]
	return o.d.substr(0, o.d.find("+") + 1) + "%s%%" % tidy(o.s[k] * n)

# ---------- 던전의 전리품 표 ----------
static func chance(u: Ui, id: String, b: String) -> float: # 이 보스를 한 번 잡을 때 그 장비가 나올 확률(%)
	var x: Dictionary = D.UNIQ[id]
	var o := Loot.odds("boss", u.tier, u.v.stats().luck, u.v.save.pity)
	var mates := D.UNIQ.values().filter(func(q): return q.src == x.src and q.r == x.r).size()
	var p: float = o[x.r] / 100.0 / mates
	var own := Loot.own_rate(x.r, D.region(b), b) if b else 0.0
	if x.r < 7 and x.r > 3 and b != "": p *= own if x.src.begins_with("b") or x.src == "night" else (1 - own) * (D.SET_OWN / (1.0 + D.SET_TIER.values().filter(func(t): return u.tier >= t).size()) if x.src.begins_with("set") else 1.0)
	return (1 - pow(1 - p, 3)) * 100
static func drops(u: Ui, back: Callable) -> void:
	u.again = func(): drops(u, back)
	var v := u.v
	var keep := u.seen_at("hall")
	var m := u.screen("drops", .6)
	var all := u.col(m, 10)
	var head := u.row(all, 12)
	u.title(head, "전리품 표", 36)
	if not u.tall: u.label(head, "난이도 %d 기준" % u.tier, 20, Ui.CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	u.gap(head)
	u.helper(head, "drops")
	u.button(head, "닫기", back).custom_minimum_size.x = 110
	var tabs: Node = u.row(all, 8) if not u.tall else u.shelf(all, 3)
	for i in 6:
		var b := u.button(tabs, D.ACT[i].n.substr(D.ACT[i].n.rfind(" ") + 1) if i < D.NIGHT else "어디서나" if i == 5 else "달빛 주방" if v.beat("night") else "???", func():
			land = i
			foe = ""
			drops(u, back), i == land, i == D.NIGHT and not v.beat("night"), 20)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 50
	var r: BoxContainer = u.col(all, 10) if u.tall else u.row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if land < 5:
		var l: Array = D.ACT[land].boss if land < D.NIGHT else ["night"]
		if foe not in l: foe = v.save.aim if v.save.aim in l else l[0]
		var lp := u.panel(r, 14)
		var g := u.shelf(lp, 6 if u.tall else 2)
		g.add_theme_constant_override("h_separation", 6)
		for b in l:
			var c := plain(g, Vector2(106, 112) if u.tall else Vector2(150, 136))
			c.draw.connect(func():
				var z := c.size
				Cell.frame(c, Rect2(Vector2.ZERO, z), Color("ff8ab0"), 1, true)
				face(c, b, Vector2(z.x / 2, z.y / 2 - 6), 80 if not u.tall else 66, Color.WHITE if v.beat(b) else Color(.45, .3, .42))
				c.draw_string(Ui.F9, Vector2(0, z.y - 8), "%d회 토벌" % v.beat(b), HORIZONTAL_ALIGNMENT_CENTER, z.x, 20, Ui.ROSE if v.beat(b) else Ui.DIM)
				if v.save.aim == b: Stall.tag(c, Vector2(z.x / 2, 16), "노리는 중", Color("ffe070"))
				elif v.wanted() == b: Stall.tag(c, Vector2(z.x / 2, 16), "수배!", Color("ffe070"))
				if b == foe: c.draw_rect(Rect2(Vector2(2, 2), z - Vector2(4, 4)), Color("ff4a78"), false, 5))
			c.pressed.connect(func():
				foe = b
				u.sfx.play("tap")
				drops(u, back), CONNECT_DEFERRED)
	var pn := u.panel(r, 18)
	pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sc := u.scroll(pn)
	sc.name = "hall"
	var s := u.col(sc, 10)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if land < 5: boss(u, s, back)
	else: common(u, s)
	sc.set_deferred("scroll_vertical", keep)
static func boss(u: Ui, s: Node, back: Callable) -> void:
	var v := u.v
	var h := u.row(s, 12)
	var t := u.col(h, 2)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	u.title(t, D.BOSS_KO[foe], 32)
	u.label(t, D.BOSS_SAY[foe], 20, Ui.DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	if land < D.NIGHT and not v.run:
		var on: bool = v.save.aim == foe
		u.button(h, "노리기 그만" if on else "이 보스 노리기", func():
			if v.aim(foe): u.sfx.play("stamp")
			drops(u, back), not on, land == D.SKY and not v.sky_open(), 22).custom_minimum_size = Vector2(190, 60)
	u.rich(s, "노리는 보스는 다음 모험부터 그 지역을 꼭 지킵니다. 보스는 장비를 3개씩 떨어뜨립니다." if land < D.NIGHT else "달빛 조각 %d개를 모으면 만나는 숨은 보스입니다. 전용 신화 장비를 반드시 줍니다." % D.MOON, 20, Ui.TXT, false)
	var mine := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == ("night" if land == D.NIGHT else "b_" + foe))
	if mine: batch(u, s, "%s 전용" % D.BOSS_KO[foe], mine, foe)
	if land < D.NIGHT:
		var local := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == "boss%d" % (land + 1) and not mine.any(func(x): return D.UNIQ[x].r == D.UNIQ[k].r))
		if local: batch(u, s, "%s의 보스 전리품" % D.ACT[land].n, local, foe)
		batch(u, s, "%s의 전설 세트" % D.ACT[land].n, D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == "set%d" % (land + 1 if land < D.SKY else 6)), foe)
	u.title(s, "등급이 나올 확률 (1개마다)", 29)
	grades(u, s, Loot.odds("boss", u.tier, v.stats().luck, v.save.pity))
static func grades(u: Ui, s: Node, o: Array) -> void:
	var f := u.flow(s, 8)
	for i in o.size():
		if o[i] <= 0: continue
		var p := u.panel(f, 10, "card", Color.WHITE.lerp(D.RCOL[i], .2))
		var q := u.col(p, 0)
		u.label(q, D.RAR[i], 20, D.RCOL[i].darkened(.15), HORIZONTAL_ALIGNMENT_CENTER)
		u.label(q, Ui.pct(o[i]), 24, Ui.TXT, HORIZONTAL_ALIGNMENT_CENTER)
static func batch(u: Ui, s: Node, t: String, l: Array, b: String) -> void: # 장비 묶음: 이름과 그림은 보이고 힘은 얻어야 밝혀진다
	u.title(s, t, 29)
	var g := u.shelf(s, 2 if not u.tall else 1)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l = l.duplicate()
	l.sort_custom(func(x, y): return D.UNIQ[x].r > D.UNIQ[y].r)
	for id in l:
		var o: Dictionary = D.UNIQ[id]
		var got: bool = u.v.save.codex.has(id)
		var tone: Color = D.SET_COL if o.has("set") else D.RCOL[o.r]
		var p := u.panel(g, 10, "card", Color.WHITE.lerp(tone, .16))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		var w := u.row(p, 10)
		var ic := Control.new()
		ic.custom_minimum_size = Vector2(64, 64)
		ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.draw.connect(func():
			Cell.frame(ic, Rect2(0, 0, 64, 64), tone, o.r)
			Art.fit(ic, "i_" + id, Vector2(32, 32), 48, Color.WHITE if got else Color(.55, .45, .55, .9)))
		w.add_child(ic)
		var q := u.col(w, 2)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		u.label(q, o.n, 24, tone.darkened(.15), HORIZONTAL_ALIGNMENT_LEFT, true)
		var line := "%s %s" % ["전설 세트" if o.has("set") else D.RAR[o.r], D.KIND_KO[o.k] if o.has("k") else D.SLOT_KO[o.slot]]
		if b: line += " · %s" % ("반드시 하나" if o.src == "night" else Ui.pct(chance(u, id, b)))
		u.label(q, line, 20, Ui.DIM)
		u.rich(q, (D.SETS[o.set][2].d + " (2개)" if o.has("set") else o.d) if got else "아직 못 얻었습니다. 얻으면 힘이 밝혀집니다.", 20, Ui.TXT if got else Ui.DIM, false)
static func common(u: Ui, s: Node) -> void:
	var v := u.v
	u.title(s, "어디서 얼마나 나오나", 29)
	u.table(s, [["작은 적 (장비 %d%%)" % roundi(D.MOB_DROP * 100), "mob"], ["정예", "elite"], ["보물 상자", "chest"], ["마법 솥 (살짝)", "altar"], ["마법 솥 (푹)", "altar2"], ["마법 솥 (바닥까지)", "altar3"], ["막 보스 (3개)", "boss"], ["상점", "shop"]].map(func(o): return [o[0], Loot.odds(o[1], u.tier, v.stats().luck, 0 if o[1] == "shop" else v.save.pity)]))
	var of := func(src: String): return D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == src)
	batch(u, s, "태초: 누구도 본 적 없는 것", of.call("origin"), "")
	batch(u, s, "고대: 전설보다 오래된 것", of.call("ancient"), "")
	batch(u, s, "어디서나", of.call("any"), "")
	batch(u, s, "상점에서만", of.call("shop"), "")
	batch(u, s, "난이도 %d부터" % D.DEEP_TIER, of.call("deep"), "")
