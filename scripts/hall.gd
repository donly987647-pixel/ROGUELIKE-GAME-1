class_name Hall
extends RefCounted
# 명예의 전당(칭호, 수련, 현상수배, 수집 보상)과 던전의 전리품 표
const TABS := {"title": "칭호", "medal": "현상수배", "book": "도감", "shelf": "수집 보상", "odds": "확률표"}
static var from := Callable()
static var tab := "title"
static var suit := ""     # 보고 있는 칭호
static var land := 0      # 전리품 표에서 보고 있는 쪽. 지역 다섯, 5는 어디서나, 6은 확률
static var foe := ""      # 전리품 표에서 보고 있는 보스
static var rank := 6      # 어디서나 쪽에서 보고 있는 등급
static var gem := ""      # 오른쪽에 자세히 보고 있는 장비
static var at := {}       # 도감: 쪽마다 보고 있는 등급
static var eye := {}      # 도감: 쪽마다 오른쪽에 펼친 것
static var plain_ := {}
static func card(id: String) -> Dictionary: # 고유 장비와 기본 장비를 한 모양으로
	if D.UNIQ.has(id): return D.UNIQ[id]
	if plain_.is_empty(): for p in Ui.pages():
		if p[5] != "plain": continue
		plain_[p[0]] = {"n": p[1], "r": p[2], "slot": p[3], "src": "plain"}
		if p[4]: plain_[p[0]].k = p[4]
	return plain_[id]
static func where(src: String) -> String: # 표에 적는 짧은 얻는 곳
	if src.begins_with("e_"): return "정예"
	if src.begins_with("b_") or src.begins_with("boss") or src == "night": return "보스"
	if src.begins_with("set"): return "지역 세트"
	return {"shop": "뽑기", "pull": "뽑기", "deep": "난이도 3+"}.get(src, "어디서나")

static func open(u: Ui) -> void:
	u.again = func(): open(u)
	var keep := u.seen_at("hall")
	var all := Desk.open(u, "wear", "명예의 전당" if not u.v.run else "도감", "wear", func():
		if from.is_valid(): from.call()
		else: u.act.emit("close", null), false)
	if u.v.run and tab not in ["book", "odds"]: tab = "book" # 모험 중에는 도감만
	Desk.tabs(u, all, TABS.keys().filter(func(k): return not u.v.run or k in ["book", "odds"]).map(func(k): return [k, TABS[k]]), tab, func(k):
		tab = k
		open(u))
	match tab:
		"book":
			var top := all.get_child(1)
			u.book(all)
			u.lower(top) # 큰 갈래가 맨 아래
		"odds": u.page_(all, u.codex_odds)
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
static func swap(u: Ui, done: Callable) -> void: # 던전 입구에서 바로 바꾸는 칭호 쪽지
	var v := u.v
	u.leaf(func(d):
		u.title(d, "칭호 바꾸기", 32, Ui.ROSE, HORIZONTAL_ALIGNMENT_CENTER)
		u.label(d, "얻은 칭호 %d / %d" % [v.save.costumes.size(), D.COSTUME.size()], 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER)
		var s := Desk.roll(u, d, "suits")
		(s.get_parent() as Control).custom_minimum_size.y = minf(v.save.costumes.size() * 84.0, u.get_viewport_rect().size.y - 330)
		for id in D.COSTUME:
			if not v.save.costumes.has(id): continue
			var o: Dictionary = D.COSTUME[id]
			var b := plain(s, Vector2(0, 76))
			b.name = "suit_" + id
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.draw.connect(func():
				var on: bool = v.save.costume == id
				Cell.frame(b, Rect2(Vector2.ZERO, b.size), Color("ffc850") if on else Color("9a7ab8"), 1, true)
				Art.fit(b, o.ic, Vector2(40, 38), 48)
				b.draw_string(Ui.F11, Vector2(76, 32), o.n, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 84, 24, Ui.ROSE if on else Ui.TXT)
				var say: String = o.d
				var w := Ui.F9.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
				if w > b.size.x - 84: say = say.left(int(say.length() * (b.size.x - 100) / w)) + "…"
				b.draw_string(Ui.F9, Vector2(76, 60), say, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("8ae894")))
			b.pressed.connect(func():
				v.put_on(id)
				u.sfx.play("relic")
				u.act.emit("wear", null)
				done.call(), CONNECT_DEFERRED))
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
	elif o.has("cost"): u.fee(u.button(l, "얻기", func():
		if v.buy_costume(suit):
			u.sfx.play("unique")
			open(u), true, v.save.gold < o.cost), o.cost)
	else:
		u.label(l, "얻는 법: " + o.how, 24, Ui.TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
		if o.need[1] > 1 and o.need[0] != "tier": u.label(l, "%s / %s" % [Ui.num(mini(v.tally(o.need[0]), o.need[1])), Ui.num(o.need[1])], 24, Ui.JADE, HORIZONTAL_ALIGNMENT_CENTER)
	var side := u.col(r, 8)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.move_child(side, 0)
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
		var b := plain(g, Vector2(0, 78 if not u.tall else 98)) # 세로에서는 얻는 법이 두 줄까지
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.draw.connect(func():
			var on: bool = v.save.costume == id
			Cell.frame(b, Rect2(Vector2.ZERO, b.size), Color("ffc850") if on else Color("d8a048"), 1, has_)
			Art.fit(b, x.ic, Vector2(40, b.size.y / 2), 48, Color.WHITE if has_ else Icon.DARK)
			var say := lines("쓰는 중" if on else "얻음" if has_ else x.how, b.size.x - 82)
			var y := b.size.y / 2 - (3.0 if say.size() == 1 else 15.0)
			b.draw_string(Ui.F11, Vector2(76, y), x.n, HORIZONTAL_ALIGNMENT_LEFT, b.size.x - 82, 24, Ui.ROSE if has_ else Ui.DIM)
			for i in say.size(): b.draw_string(Ui.F9, Vector2(76, y + 26 + i * 24), say[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Ui.GOOD if on else Ui.DIM)
			if id == suit: b.draw_rect(Rect2(Vector2(2, 2), b.size - Vector2(4, 4)), Color("ffd23f"), false, 5))
		b.pressed.connect(func():
			suit = id
			u.sfx.play("tap")
			open(u), CONNECT_DEFERRED)
	sc.set_deferred("scroll_vertical", keep)
static func lines(t: String, w: float) -> Array: # 폭에 맞춰 낱말 사이에서 줄을 나눈다
	var l := [""]
	for x in t.split(" "):
		var y: String = l[-1] + (" " if l[-1] else "") + x
		if l[-1] and Notice.wide(Ui.F9, y, 20) > w: l.append(x)
		else: l[-1] = y
	return l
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
	u.lower(hd)
	u.label(hd, "남은 점수 %d" % v.points(), 24, Ui.GOOD if v.points() else Ui.DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	u.gap(hd)
	u.button(hd, "알아서 나누기", func():
		if v.spread(): u.sfx.play("stamp", 1.1)
		u.act.emit("wear", null)
		u.dojo(), true, v.points() < 1, 20).custom_minimum_size.y = 44 if not u.tall else 56
	auto(u, hd, u.dojo).custom_minimum_size.y = 44 if not u.tall else 56
	u.button(hd, "되돌리기", func():
		u.ask("나눠 준 점수를 모두 거두어 다시 나눌까요?", "되돌리기", func():
			v.forget()
			u.act.emit("wear", null)
			u.dojo(), u.dojo), false, v.save.train.is_empty(), 20).custom_minimum_size.y = 44 if not u.tall else 56
	u.rich(s, "레벨마다 공격력 +%s%%, 최대 생명력 +%s%%, 점수 1점. 지금까지 공격력 +%s%%, 최대 생명력 +%s%%" % [tidy(D.GROWN.atkp), tidy(D.GROWN.hpp), tidy(D.GROWN.atkp * (v.save.level - 1)), tidy(D.GROWN.hpp * (v.save.level - 1))], 20, Ui.TXT, false)
	var sc := u.scroll(s)
	var q := u.shelf(sc, 1 if u.tall else 2)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if u.tall: q.size_flags_vertical = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
	stats(u, q, u.dojo)
static var got := ""   # 막 보너스를 채운 능력치
static func stats(u: Ui, q: Node, done: Callable) -> void: # 능력치 여섯 줄: 지금과 다음 값, 오르는 전투력, 다음 보너스까지. 수련장과 모험 중의 창이 같이 쓴다
	var v := u.v
	var left := v.points()
	for k in D.TRAIN:
		var o: Dictionary = D.TRAIN[k]
		var n := int(v.save.train.get(k, 0))
		var one: float = o.s.values()[0]
		var c := u.panel(q, 6, "card", Color.WHITE.lerp(Color(o.c), .14))
		c.name = "stat_" + k
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var w := u.row(c, 10)
		var ic := Icon.make(o.ic, 44, Color.WHITE)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		w.add_child(ic)
		var t := u.col(w, 2)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		var hd := u.row(t, 8)
		u.label(hd, "%s %d" % [o.n, n], 24, Color(o.c))
		var up := v.worth(k) if left else 0
		if up > 0: u.label(hd, "전투력 ▲%s" % Ui.num(up), 20, Color("9cf8a4")).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		u.rich(t, (o.d % tidy(one * n)) + (" → +%s%%" % tidy(one * (n + 1)) if left else ""), 20, Ui.TXT, false)
		var go := u.row(t, 8)
		var on := n % D.STEP
		var pips := plain(go, Vector2(D.STEP * 11, 22))
		pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pips.draw.connect(func():
			for i in D.STEP:
				pips.draw_rect(Rect2(i * 11, 6, 10, 12), Ui.INK)
				pips.draw_rect(Rect2(i * 11 + 2, 8, 6, 8), Color(o.c) if i < on else Color("4a3a50")))
		var b: String = o.m.keys()[0]
		var st: Array = D.STAT.get(b, D.MORE.get(b, ["", true]))
		u.label(go, "%d점: %s +%s%%" % [(n / D.STEP + 1) * D.STEP, {"guard": "피해 감소"}.get(b, st[0]), tidy(o.m[b])], 20, Ui.DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for i in [1, clampi(left, 2, 10)]:
			var x := u.button(w, "+%d" % i, func():
				var was := int(v.save.train.get(k, 0)) / D.STEP
				if not v.drill(k, i): return
				got = k if int(v.save.train.get(k, 0)) / D.STEP > was else ""
				u.sfx.play("unique" if got else "stamp", 1.1)
				u.act.emit("wear", null)
				done.call(), i == 1, left < i, 24)
			x.name = "up%d" % i
			x.custom_minimum_size = Vector2(66, 54)
			x.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if got == k: # 보너스를 채웠다: 줄이 튀어 오르며 빛난다
			Motion.pop(u, c, 0, 1.08, .3)
			(func(): if is_instance_valid(c): Motion.burst(u, c.get_global_rect().get_center(), 24, [Color(o.c), Color.WHITE, Color("ffd23f")], 150)).call_deferred()
	got = ""
static func auto(u: Ui, to: Node, done: Callable) -> Button: # 레벨이 오르면 점수를 저절로 나눌지
	var v := u.v
	var on: bool = v.save.opt.get("grow", false)
	var b := u.button(to, "자동: %s" % ("켬" if on else "끔"), func():
		v.save.opt.grow = not on
		if not on and v.spread(): u.sfx.play("stamp", 1.1)
		v.write()
		u.act.emit("wear", null)
		done.call(), false, false, 20)
	b.name = "grow"
	return b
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
	u.rich(s, "도감에 새로 실릴 때마다 영원한 힘이 쌓입니다. 분해해도 기록은 남습니다.", 20, Ui.TXT, false)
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
	var x := card(id)
	if b in D.CHIEF: # 정예는 한 마리에 하나, 늘 주지는 않는다
		return Loot.odds("elite", u.v.stats().luck, u.v.save.pity)[x.r] * D.ELITE_OWN * minf(1, D.ELITE_DROP * D.drops_up(u.v.run.tier if u.v.run else u.v.save.tier))
	var o := Loot.odds("boss", u.v.stats().luck, u.v.save.pity)
	var mates := D.UNIQ.values().filter(func(q): return q.src == x.src and q.r == x.r).size()
	var p: float = o[x.r] / 100.0 / mates
	var own := Loot.own_rate(x.r, D.region(b), b) if b else 0.0
	if x.r < 7 and x.r > 3 and b != "": p *= own if x.src.begins_with("b") or x.src == "night" else (1 - own) * (D.SET_OWN / (1.0 + D.SET_ANY.size()) if x.src.begins_with("set") else 1.0)
	return (1 - pow(1 - p, D.BOSS_DROP)) * 100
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
		var chiefs: Array = D.ACT[land].chief
		if foe not in foes and foe not in chiefs: foe = v.save.aim if v.save.aim in foes else foes[0]
		for b in foes:
			var met := v.beat(b) > 0
			Desk.item(u, list, {"t": D.BOSS_KO[b], "s": "%d회 토벌" % v.beat(b) if met else "아직 못 이김", "c": Ui.ROSE, "h": 60 if u.tall else 66,
				"draw": func(c, p): face(c, b, p, 48, Color.WHITE if met else Color(.5, .4, .5)), "tag": "노림" if v.save.aim == b else "수배" if v.wanted() == b else ""}, b == foe, func():
				foe = b
				gem = ""
				drops(u, back))
		for b in chiefs: # 정예
			var n: int = v.save.n.get("e_" + b, 0)
			Desk.item(u, list, {"t": D.FOE[b][0], "s": "정예 · %d회 처치" % n if n else "정예 · 아직 못 잡음", "c": Color("ffb060"), "h": 60 if u.tall else 66,
				"draw": func(c, p): face(c, b, p, 44, Color.WHITE if n else Color(.5, .4, .5))}, b == foe, func():
				foe = b
				gem = ""
				drops(u, back))
		top(u, mid, back)
		var chief: bool = foe in D.CHIEF
		var mine := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == ("e_" + foe if chief else "night" if land == D.NIGHT else "b_" + foe))
		ids.append(["이 정예만 주는 장비" if chief else "이 보스만 주는 장비", mine])
		if land < D.NIGHT and not chief:
			ids.append(["이 지역 보스가 주는 장비", D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == "boss%d" % (land + 1) and not mine.any(func(x): return D.UNIQ[x].r == D.UNIQ[k].r))])
			ids.append(["지역 세트", D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == "set%d" % (land + 1 if land < D.SKY else 6))])
	else:
		var any := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src in ["any", "deep", "ancient", "myth", "origin", "shop"]) + Ui.pages().filter(func(p): return p[5] == "plain").map(func(p): return p[0])
		for i in range(D.RAR.size() - 1, -1, -1):
			var of := any.filter(func(k): return card(k).r == i)
			if of.is_empty(): continue
			Desk.item(u, list, {"t": D.RAR[i], "s": "%d / %d개 얻음" % [of.filter(func(k): return v.save.codex.has(k)).size(), of.size()], "c": D.RCOL[i].lightened(.25), "h": 60,
				"draw": func(c, p):
					Cell.frame(c, Rect2(p - Vector2(20, 20), Vector2(40, 40)), D.RCOL[i], i)
					Art.fit(c, "i_" + of[0], p, 28)}, i == rank, func():
				rank = i
				gem = ""
				drops(u, back))
		Desk.part(u, mid, D.RAR[rank] + " 장비", "누르면 자세히" if u.tall else "")
		ids = [["", any.filter(func(k): return card(k).r == rank)]]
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
	l.sort_custom(func(x, y): return card(x).r > card(y).r)
	return l
static func gem_info(u: Ui, d: Node, id: String) -> void:
	var o := card(id)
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
	if foe in D.CHIEF:
		u.title(t, D.FOE[foe][0], 30)
		u.label(t, "정예 · %s. 장비를 %s%% 확률로 하나 떨어뜨립니다" % [D.TIP[foe], tidy(snappedf(minf(1, D.ELITE_DROP * D.drops_up(v.save.tier)) * 100, .1))], 20, Ui.DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		return
	u.title(t, D.BOSS_KO[foe], 30)
	u.label(t, "장비를 %d개 떨어뜨립니다%s" % [D.BOSS_DROP, " · 오늘의 수배범!" if v.wanted() == foe else ""] if land < D.NIGHT else "장비를 %d개 떨어뜨립니다. 달빛 조각 %d개를 모으면 만납니다" % [D.BOSS_DROP, D.MOON], 20, Ui.DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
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
		var o := card(id)
		var got: bool = v.save.codex.has(id)
		var tone: Color = D.SET_COL if o.has("set") else D.RCOL[o.r]
		var ink := tone.lightened(.25)
		rows.append({"c": [[o.n, ink if got else Ui.DIM], [D.RAR[o.r], D.RCOL[o.r].lightened(.25)], [D.KIND_KO[o.k] if o.has("k") else D.SLOT_KO[o.slot], Ui.TXT],
			[Ui.pct(chance(u, id, b)) if b else where(o.src), Ui.CREAM]], "on": id == gem and not u.tall,
			"draw": func(c, p, z):
				Cell.frame(c, Rect2(p - Vector2(z, z) / 2, Vector2(z, z)), tone, 0, got)
				Art.fit(c, "i_" + id, p, z - 10, Color.WHITE if got else Color(.55, .45, .55, .9)),
			"f": func():
				gem = id
				if u.tall: u.leaf(func(d): gem_info(u, d, id))
				else: drops(u, back)})
	Desk.table(u, s, heads, rows, 48)
# ---------- 도감: 전리품 표와 같은 모양. 왼쪽에서 등급을 고르면 가운데 표, 누르면 오른쪽에 자세히 ----------
static func book(u: Ui, all: Node, back: Callable) -> void:
	var v := u.v
	var k: String = u.tab
	var keep := u.seen_at("book")
	var side := u.seen_at("marks")
	var redo := func(): u.codex(back)
	var rows := [] # [열쇠, 이름, 등급, 얻었나, 그림, 빛깔, 둘째 칸, 셋째 칸]
	match k:
		"gear": for p in Ui.pages():
			var set_: bool = p[5].begins_with("set")
			rows.append([p[0], p[1], p[2], v.save.codex.has(p[0]), "i_" + p[0], D.SET_COL if set_ else D.RCOL[p[2]], D.KIND_KO[p[4]] if p[4] else D.SLOT_KO[p[3]], where(p[5])])
		"relic": for id in D.RELIC:
			var o: Dictionary = D.RELIC[id]
			var n: int = D.pairs(id).size()
			rows.append([id, o.n, o.r, v.save.relics.has(id), "r_" + id, D.RCOL[o.r], "%d가지" % n if n else "-", "%d번" % v.save.relics.get(id, 0)])
		"pet": for id in D.PET:
			var o: Dictionary = D.PET[id]
			var has: bool = v.save.pets.has(id)
			rows.append([id, o.n, o.r, has, "p_%s_0" % id, D.RCOL[o.r], "레벨 %d" % v.pet_level(id) if has else "-", "펫 알"])
		"combo": for id in D.COMBO:
			var o: Dictionary = D.COMBO[id]
			rows.append([id, o.n, mini(D.RELIC[o.r[0]].r, D.RELIC[o.r[1]].r), v.save.combo.has(id), "r_" + o.r[0], Ui.GOLD, "", "%d번" % v.save.combo.get(id, 0)])
	var r := Desk.pair(u, all)
	var lp := Desk.pane(u, r, 260, not u.tall)
	var list: Container = u.shelf(lp, 3) if u.tall else Desk.roll(u, lp, "marks", side)
	if list is GridContainer: list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else: list.add_theme_constant_override("separation", 6)
	var some := range(D.RAR.size() - 1, -1, -1).filter(func(i): return rows.any(func(x): return x[2] == i))
	if at.get(k, -1) not in some: at[k] = some[-1]
	for i in some:
		var of := rows.filter(func(x): return x[2] == i)
		var n := of.filter(func(x): return x[3]).size()
		Desk.item(u, list, {"t": D.RAR[i], "s": "%d / %d" % [n, of.size()], "c": D.RCOL[i].lightened(.25), "h": 60, "tag": "완성" if n == of.size() and not u.tall else "",
			"draw": func(c, p):
				Cell.frame(c, Rect2(p - Vector2(20, 20), Vector2(40, 40)), D.RCOL[i], i)
				Art.fit(c, of[0][4], p, 28)}, i == at[k], func():
			at[k] = i
			eye.erase(k)
			redo.call())
	var mine := rows.filter(func(x): return x[2] == at[k])
	var mid := Desk.pane(u, r)
	Desk.part(u, mid, D.RAR[at[k]] + {"gear": " 장비", "relic": " 유물", "pet": " 펫", "combo": " 시너지"}[k], "누르면 자세히" if u.tall else "%d / %d" % [mine.filter(func(x): return x[3]).size(), mine.size()])
	var s := Desk.roll(u, mid, "book", keep)
	if not mine.any(func(x): return x[0] == eye.get(k, "")): eye[k] = mine[0][0]
	var L := HORIZONTAL_ALIGNMENT_LEFT
	var C := HORIZONTAL_ALIGNMENT_CENTER
	var heads := [[{"gear": "장비", "relic": "유물", "pet": "펫", "combo": "시너지"}[k], 0, L], ["등급", 62, C], [{"gear": "부위", "relic": "시너지", "pet": "성장", "combo": ""}[k], 84 if k != "combo" else 1, C], [{"gear": "얻는 곳", "relic": "고른 횟수", "pet": "얻는 곳", "combo": "깨운 횟수"}[k], 108, HORIZONTAL_ALIGNMENT_RIGHT]]
	var show := func(d: Node, id: String) -> void:
		var x: Array = rows.filter(func(q): return q[0] == id)[0]
		if k == "combo": return pair_info(u, d, id, x[3])
		if x[3]: return {"gear": u.gear_leaf.bind(Ui.pages().filter(func(p): return p[0] == id)[0]) if k == "gear" else Callable(), "relic": u.relic_info.bind(id), "pet": u.pet_leaf.bind(id)}[k].call(d)
		var ic := Icon.make(x[4], 132, Icon.DARK, Color(x[5], .25))
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		d.add_child(ic)
		u.label(d, "???", 30, Ui.DIM, C)
		u.label(d, "%s %s" % [D.RAR[x[2]], x[6] if k == "gear" else {"relic": "유물", "pet": "펫"}[k]], 20, D.RCOL[x[2]].lightened(.25), C)
		u.rule(d)
		u.label(d, "아직 얻지 못했습니다", 24, Ui.DIM, C, true)
		if k == "gear": u.origin(d, card(id).src, x[2])
		else: u.label(d, "방을 정리한 뒤 상자에서 고릅니다" if k == "relic" else "보스가 떨어뜨린 알에서 태어납니다", 20, Ui.DIM, C, true)
	Desk.table(u, s, heads, mine.map(func(x): return {"c": [[x[1] if x[3] else "???", x[5].lightened(.25) if x[3] else Ui.DIM], [D.RAR[x[2]], D.RCOL[x[2]].lightened(.25)], [x[6], Ui.TXT], [x[7], Ui.CREAM]], "on": x[0] == eye[k] and not u.tall,
		"draw": func(c, p, z):
			Cell.frame(c, Rect2(p - Vector2(z, z) / 2, Vector2(z, z)), x[5], 0, x[3])
			Art.fit(c, x[4], p, z - 10, Color.WHITE if x[3] else Icon.DARK),
		"f": func():
			eye[k] = x[0]
			if u.tall: u.leaf(func(d): show.call(d, x[0]))
			else: redo.call()}), 48)
	if not u.tall: show.call(Desk.roll(u, Desk.pane(u, r, 300), "gem"), eye[k])
static func pair_info(u: Ui, d: Node, id: String, got: bool) -> void: # 시너지: 짝이 되는 유물 둘과 효과
	var o: Dictionary = D.COMBO[id]
	var C := HORIZONTAL_ALIGNMENT_CENTER
	u.title(d, o.n if got else "???", 28, Ui.ROSE if got else Ui.DIM, C).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for x in o.r:
		var seen: bool = got or u.v.save.relics.has(x)
		var w := u.row(d, 10)
		w.add_child(Icon.make("r_" + x, 64, Color.WHITE if seen else Icon.DARK, Color(D.RCOL[D.RELIC[x].r], .4)))
		var q := u.col(w, 0)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		q.alignment = BoxContainer.ALIGNMENT_CENTER
		u.label(q, D.RELIC[x].n if seen else "???", 20, D.RCOL[D.RELIC[x].r].lightened(.22) if seen else Ui.DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		u.label(q, D.RAR[D.RELIC[x].r] + " 유물", 20, Ui.DIM)
	u.rule(d)
	if got: u.rich(d, o.d)
	else: u.label(d, "두 유물을 함께 지니면 깨어납니다", 20, Ui.DIM, C, true)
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
		{"c": ["행운: 유적 등급 이상이 나올 확률에 곱합니다", ["+%d%%" % luck, Ui.GOOD]]},
		{"c": ["불운 보정: 안 나올수록 오르고, 나오면 0으로" if not short else "불운 보정: 안 나올수록 오릅니다", ["+%.2f%%" % minf(D.PITY_MAX, pt * D.PITY_STEP), Ui.GOOD]]},
		{"c": ["난이도 %d의 장비 드롭률" % v.save.tier, ["+%s%%" % tidy(snappedf((D.drops_up(v.save.tier) - 1) * 100, .1)), Ui.GOOD]]}])
