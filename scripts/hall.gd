class_name Hall
extends RefCounted
# 명예의 전당(칭호, 수련, 현상수배, 수집 보상)과 던전의 전리품 표
const TABS := {"title": "칭호", "medal": "현상수배", "shelf": "수집 보상"}
static var tab := "title"
static var suit := ""     # 보고 있는 칭호
static var land := 0      # 전리품 표에서 보고 있는 쪽. 지역 다섯, 5는 어디서나, 6은 확률
static var foe := ""      # 전리품 표에서 보고 있는 보스
static var rank := 6      # 어디서나 쪽에서 보고 있는 등급
static var gem := ""      # 오른쪽에 자세히 보고 있는 장비

static func open(u: Ui) -> void:
	u.again = func(): open(u)
	var keep := u.seen_at("hall")
	var all := Desk.open(u, "wear", "명예의 전당", "wear", func(): u.act.emit("close", null), not u.tall)
	Desk.tabs(u, all, TABS.keys().map(func(k): return [k, TABS[k]]), tab, func(k):
		tab = k
		open(u))
	match tab:
		"title": titles(u, all, keep)
		"medal": posters(u, all, keep)
		"shelf": rewards(u, all)
	if u.turned(tab): for c in all.get_children().slice(2): Motion.slide(u, c, Vector2(70, 0))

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
	c.draw_rect(r.grow(-4), Color("2a1c2e"))
	var q := Rect2(r.position + Vector2(4, 4), Vector2((r.size.x - 8) * clampf(k, 0, 1), r.size.y - 8))
	c.draw_rect(q, col)
	c.draw_rect(Rect2(q.position, Vector2(q.size.x, q.size.y * .35)), col.lightened(.35))
	var y := Ui.base(r, z)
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
	lp.custom_minimum_size.x = 0 if u.tall else 380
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
	if not u.tall: r.move_child(side, 0)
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
			Cell.frame(b, Rect2(Vector2.ZERO, b.size), Color("ffc850") if on else Color("d8a048"), 1, has_)
			Art.fit(b, x.ic, Vector2(40, 39), 48, Color.WHITE if has_ else Icon.DARK)
			b.draw_string(Ui.F11, Vector2(76, 36), x.n, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 82, 24, Ui.ROSE if has_ else Ui.DIM)
			b.draw_string(Ui.F9, Vector2(76, 62), "쓰는 중" if on else "얻음" if has_ else x.how, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 82, 20, Ui.GOOD if on else Ui.DIM)
			if id == suit: b.draw_rect(Rect2(Vector2(2, 2), b.size - Vector2(4, 4)), Color("ffd23f"), false, 5))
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
	var p := u.panel(all, 14)
	for k in ["size_flags_horizontal", "size_flags_vertical"]: p.set(k, Control.SIZE_EXPAND_FILL)
	var s := u.col(p, 6)
	var hd := u.row(s, 8)
	u.label(hd, "남은 점수 %d" % v.points(), 24, Ui.GOOD if v.points() else Ui.DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	u.gap(hd)
	u.button(hd, "알아서 나누기", func():
		if v.spread(): u.sfx.play("stamp", 1.1)
		u.act.emit("wear", null)
		u.dojo(), true, v.points() < 1, 20).custom_minimum_size.y = 44
	u.button(hd, "되돌리기", func():
		u.ask("나눠 준 점수를 모두 거두어 다시 나눌까요?", "되돌리기", func():
			v.forget()
			u.act.emit("wear", null)
			u.dojo(), u.dojo), false, v.save.train.is_empty(), 20).custom_minimum_size.y = 44
	u.rich(s, "레벨이 오를 때마다 공격력 +%s%%, 최대 생명력 +%s%%, 점수 1점. 레벨에는 끝이 없습니다. 지금까지 공격력 +%s%%, 최대 생명력 +%s%%" % [tidy(D.GROWN.atkp), tidy(D.GROWN.hpp), tidy(D.GROWN.atkp * (v.save.level - 1)), tidy(D.GROWN.hpp * (v.save.level - 1))], 20, Ui.TXT, false)
	var sc := u.scroll(s)
	var q := u.shelf(sc, 1 if u.tall else 2)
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
static func tidy(x: float) -> String: return str(roundi(x)) if absf(x - roundf(x)) < .05 else "%.1f" % x

# ---------- 현상수배 ----------
static func face(c: CanvasItem, b: String, p: Vector2, z: float, col := Color.WHITE) -> void: # 보스 그림을 z 안에
	var r: Array = Atlas.AT[b + "_0"]
	Art.fit(c, b + "_0", p, 24.0 * z / maxf(r[2], r[3]), col)
static func medal_row(c: CanvasItem, p: Vector2, n: int, z := 24.0) -> void:
	for i in D.MEDAL.size(): Art.fit(c, "u_medal", p + Vector2(i * z * 1.05, 0), z, Color.WHITE.lerp(D.MEDAL_COL[i], .75) if i < n else Color(.3, .15, .25, .25))
	if n > D.MEDAL.size(): c.draw_string(Ui.F9, p + Vector2(D.MEDAL.size() * z * 1.05 - 8, 7), "+%d" % (n - D.MEDAL.size()), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Ui.ROSE)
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
			var to := D.MEDAL.filter(func(x): return x > n) + [n + D.MEDAL_MORE - n % D.MEDAL_MORE]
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
	u.rich(s, "도감에 새로 실릴 때마다 영원한 힘이 쌓입니다. 팔아도 기록은 남습니다.", 20, Ui.TXT, false)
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
	var o := Loot.odds("boss", u.v.stats().luck, u.v.save.pity)
	var mates := D.UNIQ.values().filter(func(q): return q.src == x.src and q.r == x.r).size()
	var p: float = o[x.r] / 100.0 / mates
	var own := Loot.own_rate(x.r, D.region(b), b) if b else 0.0
	if x.r < 7 and x.r > 3 and b != "": p *= own if x.src.begins_with("b") or x.src == "night" else (1 - own) * (D.SET_OWN / (1.0 + D.SET_ANY.size()) if x.src.begins_with("set") else 1.0)
	return (1 - pow(1 - p, 3)) * 100
static func drops(u: Ui, back: Callable) -> void:
	u.again = func(): drops(u, back)
	var v := u.v
	var keep := u.seen_at("hall")
	var side := u.seen_at("foes")
	var all := Desk.open(u, "drops", "전리품 표", "drops", back)
	var l := []
	for i in 7: l.append([i, D.ACT[i].n.substr(D.ACT[i].n.rfind(" ") + 1) if i < D.NIGHT else ("달빛 주방" if v.beat("night") else "???") if i == D.NIGHT else ["어디서나", "확률"][i - 5], i == D.NIGHT and not v.beat("night")])
	Desk.tabs(u, all, l, land, func(k):
		land = k
		foe = ""
		gem = ""
		drops(u, back))
	if land == 6:
		var s := Desk.roll(u, Desk.pane(u, all), "hall", keep)
		odds(u, s)
		return
	var r := Desk.pair(u, all)
	# 왼쪽: 보스 또는 등급
	var lp := Desk.pane(u, r, 304, not u.tall)
	var list: Container = u.shelf(lp, 2 if land < 5 else 3) if u.tall else Desk.roll(u, lp, "foes", side)
	if list is GridContainer: list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else: list.add_theme_constant_override("separation", 6)
	var ids := []
	var mid := Desk.pane(u, r)
	if land < 5:
		var foes: Array = D.ACT[land].boss if land < D.NIGHT else ["night"]
		if foe not in foes: foe = v.save.aim if v.save.aim in foes else foes[0]
		for b in foes:
			var met := v.beat(b) > 0
			Desk.item(u, list, {"t": D.BOSS_KO[b], "s": "%d회 토벌" % v.beat(b) if met else "아직 못 이김", "c": Ui.ROSE, "h": 60 if u.tall else 66,
				"draw": func(c, p): face(c, b, p, 48, Color.WHITE if met else Color(.5, .4, .5)), "tag": "노림" if v.save.aim == b else "수배" if v.wanted() == b else ""}, b == foe, func():
				foe = b
				gem = ""
				drops(u, back))
		top(u, mid, back)
		var mine := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == ("night" if land == D.NIGHT else "b_" + foe))
		ids.append(["이 보스만 주는 장비", mine])
		if land < D.NIGHT:
			ids.append(["이 지역 보스가 주는 장비", D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == "boss%d" % (land + 1) and not mine.any(func(x): return D.UNIQ[x].r == D.UNIQ[k].r))])
			ids.append(["지역 세트", D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == "set%d" % (land + 1 if land < D.SKY else 6))])
	else:
		var any := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src in ["any", "deep", "ancient", "myth", "origin", "shop"])
		for i in range(D.RAR.size() - 1, 2, -1):
			var of := any.filter(func(k): return D.UNIQ[k].r == i)
			if of.is_empty(): continue
			Desk.item(u, list, {"t": D.RAR[i], "s": "%d / %d개 얻음" % [of.filter(func(k): return v.save.codex.has(k)).size(), of.size()], "c": D.RCOL[i].lightened(.25), "h": 60,
				"draw": func(c, p):
					Cell.frame(c, Rect2(p - Vector2(20, 20), Vector2(40, 40)), D.RCOL[i], i)
					Art.fit(c, "i_" + of[0], p, 28)}, i == rank, func():
				rank = i
				gem = ""
				drops(u, back))
		Desk.part(u, mid, D.RAR[rank] + " 장비", "누르면 자세히" if u.tall else "")
		ids = [["", any.filter(func(k): return D.UNIQ[k].r == rank)]]
	var s := Desk.roll(u, mid, "hall", keep)
	for o in ids: if o[1]: loot(u, s, o[0], o[1], foe if land < 5 else "", back)
	if u.tall: return
	# 오른쪽: 고른 장비
	var flat := []
	for o in ids: flat.append_array(ranked(o[1]))
	if gem not in flat: gem = flat[0] if flat else ""
	var dp := Desk.roll(u, Desk.pane(u, r, 290), "gem")
	if gem: gem_info(u, dp, gem)
static func ranked(l: Array) -> Array:
	l = l.duplicate()
	l.sort_custom(func(x, y): return D.UNIQ[x].r > D.UNIQ[y].r)
	return l
static func gem_info(u: Ui, d: Node, id: String) -> void:
	var o: Dictionary = D.UNIQ[id]
	if u.v.save.codex.has(id): return u.gear_leaf(d, [id, o.n, o.r, o.slot, o.get("k", ""), o.src])
	var tone: Color = D.SET_COL if o.has("set") else D.RCOL[o.r]
	var ic := Icon.make("i_" + id, 132, Color(.55, .45, .55, .9), Color(tone, .3))
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	d.add_child(ic)
	u.label(d, o.n, 24, tone.lightened(.22), HORIZONTAL_ALIGNMENT_CENTER, true)
	u.label(d, "%s %s" % ["지역 세트" if o.has("set") else D.RAR[o.r], D.KIND_KO[o.k] if o.has("k") else D.SLOT_KO[o.slot]], 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	u.rule(d)
	u.label(d, "아직 얻지 못했습니다. 한 번 얻으면 효과가 밝혀집니다.", 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	u.origin(d, o.src, o.r)
static func top(u: Ui, to: Node, back: Callable) -> void: # 고른 보스: 얼굴, 이름, 노리기
	var v := u.v
	var h := u.row(to, 12)
	var t := u.col(h, 0)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	u.title(t, D.BOSS_KO[foe], 30)
	u.label(t, "장비를 %d개 떨어뜨립니다%s" % [D.BOSS_DROP, " · 오늘의 수배범!" if v.wanted() == foe else ""] if land < D.NIGHT else "달빛 조각 %d개를 모으면 만납니다" % D.MOON, 20, Ui.DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	if land < D.NIGHT and not v.run:
		var on: bool = v.save.aim == foe
		u.button(h, "노리기 그만" if on else "이 보스 노리기", func():
			if v.aim(foe): u.sfx.play("stamp")
			drops(u, back), not on, land == D.SKY and not v.sky_open(), 20).custom_minimum_size = Vector2(178, 56)
static func loot(u: Ui, s: Node, t: String, l: Array, b: String, back: Callable) -> void: # 장비 표
	if t: Desk.part(u, s, t)
	var v := u.v
	var heads := [["장비", 0, HORIZONTAL_ALIGNMENT_LEFT], ["등급", 62, HORIZONTAL_ALIGNMENT_CENTER], ["부위", 84, HORIZONTAL_ALIGNMENT_CENTER]]
	if b: heads.append(["확률", 100, HORIZONTAL_ALIGNMENT_RIGHT])
	else: heads.append(["얻는 곳", 126, HORIZONTAL_ALIGNMENT_RIGHT])
	var rows := []
	for id in ranked(l):
		var o: Dictionary = D.UNIQ[id]
		var got: bool = v.save.codex.has(id)
		var tone: Color = D.SET_COL if o.has("set") else D.RCOL[o.r]
		var ink := tone.lightened(.25)
		rows.append({"c": [[o.n, ink if got else Ui.DIM], [D.RAR[o.r], D.RCOL[o.r].lightened(.25)], [D.KIND_KO[o.k] if o.has("k") else D.SLOT_KO[o.slot], Ui.TXT],
			[("반드시" if o.src == "night" else Ui.pct(chance(u, id, b))) if b else "뽑기" if o.src == "shop" else "깊은 난이도" if o.src == "deep" else "어디서나", Ui.CREAM]], "on": id == gem and not u.tall,
			"draw": func(c, p, z):
				Cell.frame(c, Rect2(p - Vector2(z, z) / 2, Vector2(z, z)), tone, 0, got)
				Art.fit(c, "i_" + id, p, z - 10, Color.WHITE if got else Color(.55, .45, .55, .9)),
			"f": func():
				gem = id
				if u.tall: u.leaf(func(d): gem_info(u, d, id))
				else: drops(u, back)})
	Desk.table(u, s, heads, rows, 48)
static func odds(u: Ui, s: Node) -> void: # 모든 확률. 도감에도 같은 것이 실린다
	var v := u.v
	var luck: float = v.stats().luck
	var pt: int = v.run.pity if v.run else v.save.pity
	var short := u.tall
	Desk.part(u, s, "장비 등급 확률", "1개마다")
	Desk.odds(u, s, [["작은 적", "mob"], ["정예", "elite"], ["상자" if short else "보물 상자", "chest"], ["보스" if short else "막 보스", "boss"], ["뽑기" if short else "장비 뽑기", "pull"]].map(func(o): return [o[0], Loot.odds(o[1], luck, 0 if o[1] == "pull" else pt)]))
	Desk.part(u, s, "장비가 떨어질 확률")
	var c := HORIZONTAL_ALIGNMENT_CENTER
	Desk.table(u, s, [["작은 적", 0, c], ["정예", 0, c], ["보물 상자", 0, c], ["막 보스", 0, c]], [{"c": ["%s%%" % tidy(D.MOB_DROP * 100), "%s%%" % tidy(D.ELITE_DROP * 100), "반드시", "반드시 %d개" % D.BOSS_DROP]}])
	Desk.part(u, s, "유물 등급 확률", "1장마다")
	Desk.odds(u, s, [["보통 방", Loot.relic_odds("room", luck)], ["정예 · 소굴", Loot.relic_odds("elite", luck)], ["막 보스", Loot.relic_odds("boss", luck)]])
	Desk.part(u, s, "펫 알에서 태어날 확률", "보스가 알을 줄 확률 %d%%" % (mini(100, roundi(D.EGG + D.EGG_UP * v.save.egg_pity)) if v.save.pets or v.save.egg else 100))
	Desk.odds(u, s, [["알 하나", D.PET_ODDS]])
	Desk.part(u, s, "지금 내 보정")
	Desk.table(u, s, [["항목", 0, HORIZONTAL_ALIGNMENT_LEFT], ["지금", 120, HORIZONTAL_ALIGNMENT_RIGHT]], [
		{"c": ["행운: 유물 등급 이상이 나올 확률에 곱합니다", ["+%d%%" % luck, Ui.GOOD]]},
		{"c": ["불운 보정: 안 나올수록 오르고, 나오면 0으로" if not short else "불운 보정: 안 나올수록 오릅니다", ["+%.2f%%" % minf(D.PITY_MAX, pt * D.PITY_STEP), Ui.GOOD]]},
		{"c": ["난이도 %d의 장비 드롭률" % v.save.tier, ["+%s%%" % tidy(snappedf((D.drops_up(v.save.tier) - 1) * 100, .1)), Ui.GOOD]]}])
