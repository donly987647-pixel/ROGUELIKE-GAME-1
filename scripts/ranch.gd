class_name Ranch
extends RefCounted
# 펫 목장: 왼쪽은 펫 도감, 오른쪽은 고른 펫
const TABS := {"all": "모두", "have": "모은 펫", "none": "못 만난 펫"}
static var tab := "all"

static func open(u: Ui) -> void:
	u.again = u.ranch
	var v := u.v
	if not D.PET.has(u.pal): u.pal = v.save.pet if v.save.pet else D.PET.keys()[0]
	var keep := u.seen_at("pets")
	var all := Desk.open(u, "ranch", "펫 목장", "pet", func(): u.act.emit("close", null))
	var has_: Dictionary = v.save.pets
	var l := D.PET.keys()
	l.sort_custom(func(a, b): return D.PET[a].r < D.PET[b].r if D.PET[a].r != D.PET[b].r else D.PET.keys().find(a) < D.PET.keys().find(b))
	var of := {"all": l, "have": l.filter(func(x): return has_.has(x)), "none": l.filter(func(x): return not has_.has(x))}
	Desk.tabs(u, all, TABS.keys().map(func(k): return [k, "%s %d" % [TABS[k], of[k].size()]]), tab, func(k):
		tab = k
		open(u))
	var r := Desk.pair(u, all)
	if u.tall: pal(u, r)
	var side := Desk.pane(u, r)
	eggs(u, side)
	var s := Desk.roll(u, side, "pets", keep)
	var g := u.shelf(s, 5 if u.tall else 6)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id in of[tab]: tile(u, g, id)
	if of[tab].is_empty(): u.label(s, "아직 없습니다. 보스가 떨어뜨린 알을 깨워 보세요" if tab == "have" else "모든 펫을 만났습니다!", 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	if not u.tall: pal(u, r)
static func tile(u: Ui, g: Node, id: String) -> void:
	var v := u.v
	var got: bool = v.save.pets.has(id)
	var o: Dictionary = D.PET[id]
	var b := Hall.plain(g, Vector2(100, 128))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.draw.connect(func():
		var z := b.size
		Cell.frame(b, Rect2(Vector2.ZERO, z), D.RCOL[o.r], o.r, got)
		Art.fit(b, "p_%s_0" % id, Vector2(z.x / 2, 52), 24.0 * big(id, 72), Color.WHITE if got else Icon.DARK)
		b.draw_string(Ui.F9, Vector2(4, 112), "레벨 %d" % v.pet_level(id) if got else "???", HORIZONTAL_ALIGNMENT_CENTER, z.x - 8, 20, Ui.TXT if got else Ui.DIM)
		if v.save.pet == id: Desk.chip(b, Vector2(z.x - 8, 22), "함께", Ui.GOOD)
		if id == u.pal: b.draw_rect(Rect2(Vector2(2, 2), z - Vector2(4, 4)), Desk.GOLD, false, 4))
	b.pressed.connect(func():
		u.pal = id
		u.sfx.play("tap")
		open(u), CONNECT_DEFERRED)
static func big(id: String, z: float) -> float: # 도트가 깨지지 않게 z 안에 꽉 차는 배수
	var r: Array = Atlas.AT["p_%s_0" % id]
	return clampf(floorf(z / maxf(r[2], r[3])), 1, 6)
static func eggs(u: Ui, to: Node) -> void: # 가진 알과 깨우기
	var v := u.v
	var n: int = v.save.egg
	var r := u.row(to, 10)
	r.custom_minimum_size.y = 56
	r.add_child(Icon.make("egg0", 48, Color.WHITE if n else Icon.DARK))
	var t := u.label(r, "알 %d개" % n if n else "알이 없습니다. 보스가 가끔 떨어뜨립니다", 24 if n else 20, Ui.GOLD if n else Ui.DIM)
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	u.gap(r)
	if n: u.button(r, "깨우기", func():
		var h := v.hatch()
		if h: u.hatching(h), n == 1, false, 22).custom_minimum_size = Vector2(110, 52)
	if n > 1: u.button(r, "모두 깨우기", func(): u.litter(v.hatch_all()), true, false, 22).custom_minimum_size = Vector2(150, 52)
static func pal(u: Ui, to: Node) -> void: # 고른 펫
	var v := u.v
	var id: String = u.pal
	var o: Dictionary = D.PET[id]
	var got: bool = v.save.pets.has(id)
	var lv: int = maxi(1, v.pet_level(id))
	var d := Desk.pane(u, to, 360, not u.tall)
	var at: Node = d
	if u.tall:
		d.get_parent().custom_minimum_size.y = 400 # 어느 펫을 골라도 칸의 크기가 그대로다
		at = u.row(d, 14)
	var pic := u.creature(at, id, 130 if u.tall else 170, true, got)
	if u.turned("pal" + id): Motion.pop(u, pic, 0, .5, .34)
	var l: BoxContainer = u.col(at, 6) if u.tall else d
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if u.tall: l.alignment = BoxContainer.ALIGNMENT_CENTER
	u.title(l, o.n if got else "???", 32, Ui.ROSE if got else Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER)
	u.label(l, D.RAR[o.r] + (" · 레벨 %d" % lv if got else ""), 24, D.RCOL[o.r].lightened(.2), HORIZONTAL_ALIGNMENT_CENTER)
	if not got:
		u.label(d, "알에서 태어나기를 기다리고 있어요" if o.r < 4 else "아주 드물게 알에서 태어나거나, 숨은 보스를 물리치면 따라옵니다", 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		return
	var bar := Control.new()
	bar.custom_minimum_size.y = 30
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var xp: int = v.save.pets[id]
	var full: bool = lv >= D.PET_XP.size()
	bar.draw.connect(func():
		var a: int = xp - D.PET_XP[lv - 1]
		var b: int = 1 if full else D.PET_XP[lv] - D.PET_XP[lv - 1]
		Hall.u_bar(bar, Rect2(Vector2.ZERO, bar.size), 1.0 if full else float(a) / b, Color("5cb85a"), "다 자랐어요" if full else "%d / %d" % [a, b]))
	l.add_child(bar)
	var s := Desk.roll(u, d, "pal") # 긴 설명은 이 안에서만 늘어난다
	Desk.part(u, s, "지금 효과")
	u.rich(s, D.pet_say(id, lv), 20, Ui.TXT, false)
	if not full:
		Desk.part(u, s, "다음 레벨", "같은 펫이 또 나와도 오릅니다" if u.tall else "")
		u.rich(s, D.pet_say(id, lv + 1), 20, Ui.DIM, false)
	var on: bool = v.save.pet == id
	u.button(d, "쉬게 하기" if on else "함께 가기", func():
		v.bring(id)
		u.sfx.play("relic")
		u.act.emit("hatched", null)
		open(u), not on, false, 24)
