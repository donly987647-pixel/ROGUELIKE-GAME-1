class_name Desk
extends RefCounted
# 마을 창들이 함께 쓰는 틀: 머리줄, 쪽 이름표, 왼쪽 목록과 오른쪽 내용, 소제목, 표.
# 전리품 표, 던전 입구, 탑, 펫 목장, 명예의 전당, 도감이 모두 이것으로 그려진다
const DARK := Color("1f1830")
const HEAD := Color("46365a")
const BAND := [Color("2c2238"), Color("352a44")]  # 표의 줄은 두 빛깔이 번갈아 놓인다
const PICK := Color("5a4670")
const GOLD := Color("ffd23f")

static func open(u: Ui, id: String, name_: String, help: String, close: Callable, gold := false) -> VBoxContainer:
	var all := u.col(u.screen(id, .6), 10)
	var h := u.row(all, 12)
	u.title(h, name_, 36)
	u.gap(h)
	if gold: u.money(u.panel(h, 12, "card"), u.v.save.gold)
	u.helper(h, help)
	u.button(h, "닫기", close).custom_minimum_size.x = 110
	return all
static func tabs(u: Ui, all: Node, l: Array, now, pick: Callable) -> void: # l: [열쇠, 글, 못 누름]
	var n := l.size()
	var box: Node = u.row(all, 6) if not u.tall or n < 6 else u.shelf(all, ceili(n / 2.0))
	u.lower(box)
	if box is GridContainer: for k in ["h", "v"]: box.add_theme_constant_override(k + "_separation", 6)
	for o in l:
		var b := u.button(box, o[1], func(): pick.call(o[0]), false, o.size() > 2 and o[2], 20)
		u.tab_(b, o[0] == now, 6)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1
		b.custom_minimum_size = Vector2(10, 48 if not u.tall else 54)
static func pair(u: Ui, all: Node) -> BoxContainer: # 왼쪽과 오른쪽. 세로 화면에서는 위와 아래
	var r: BoxContainer = u.col(all, 10) if u.tall else u.row(all, 12)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return r
static func pane(u: Ui, to: Node, w := 0, high := true) -> VBoxContainer: # 판 하나. w가 0이면 남는 너비를 모두 쓴다
	var p := u.panel(to, 16)
	if w and not u.tall: p.custom_minimum_size.x = w
	else: p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if high: p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return u.col(p, 8)
static func roll(u: Ui, to: Node, id: String, keep := 0) -> VBoxContainer: # 밀어 올리는 자리
	var sc := u.scroll(to)
	sc.name = id
	sc.set_deferred("scroll_vertical", keep)
	var s := u.col(sc, 8)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return s
static func part(u: Ui, to: Node, t: String, right := "") -> void: # 소제목: 금빛 막대와 글, 오른쪽에 덧붙이는 말
	var c := Control.new()
	c.custom_minimum_size.y = 32
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		c.draw_rect(Rect2(0, 5, 6, 22), Ui.GOLD)
		c.draw_string(Ui.F11, Vector2(16, 25), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Ui.ROSE)
		if right: c.draw_string(Ui.F9, Vector2(0, 24), right, HORIZONTAL_ALIGNMENT_RIGHT, c.size.x - 4, 20, Ui.DIM))
	to.add_child(c)
static func say(u: Ui, to: Node, t: String) -> void: u.label(to, t, 20, Ui.DIM, HORIZONTAL_ALIGNMENT_LEFT, true)

static func item(u: Ui, to: Node, o: Dictionary, on: bool, f: Callable) -> Button: # 왼쪽 목록의 한 줄: {t, s, c, draw, tag, lit}
	var b := Hall.plain(to, Vector2(0, o.get("h", 64)))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.draw.connect(func():
		var z := b.size
		var lit: bool = o.get("lit", true)
		b.draw_rect(Rect2(Vector2.ZERO, z), DARK)
		b.draw_rect(Rect2(2, 2, z.x - 4, z.y - 4), PICK if on else BAND[1] if b.is_hovered() else BAND[0])
		if on: b.draw_rect(Rect2(2, 2, 6, z.y - 4), GOLD)
		var x := 16.0
		if o.has("draw"):
			o.draw.call(b, Vector2(x + 26, z.y / 2))
			x += 62
		var col: Color = o.get("c", Ui.TXT)
		if o.get("s", ""):
			b.draw_string(Ui.F9, Vector2(x, z.y / 2 - 4), o.t, HORIZONTAL_ALIGNMENT_LEFT, z.x - x - 8, 20, col if lit else Ui.DIM)
			b.draw_string(Ui.F9, Vector2(x, z.y / 2 + 21), o.s, HORIZONTAL_ALIGNMENT_LEFT, z.x - x - 8, 20, Ui.DIM)
		else: b.draw_string(Ui.F9, Vector2(x, Ui.base(Rect2(Vector2.ZERO, z), 20)), o.t, HORIZONTAL_ALIGNMENT_LEFT, z.x - x - 8, 20, col if lit else Ui.DIM)
		if o.get("tag", ""): chip(b, Vector2(z.x - 8, z.y / 2), o.tag, o.get("tc", GOLD)))
	for k in ["mouse_entered", "mouse_exited"]: b.connect(k, b.queue_redraw)
	b.pressed.connect(func():
		u.sfx.play("tap")
		f.call(), CONNECT_DEFERRED)
	return b
static func chip(c: CanvasItem, at: Vector2, t: String, col: Color) -> void: # 오른쪽 끝에 맞춘 작은 딱지
	var w := Ui.F9.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 14
	var r := Rect2(at - Vector2(w, 13), Vector2(w, 26))
	c.draw_rect(r, DARK)
	c.draw_rect(r.grow(-2), col)
	c.draw_string(Ui.F9, Vector2(r.position.x, Ui.base(r, 20)), t, HORIZONTAL_ALIGNMENT_CENTER, w, 20, Ui.INK)

# ---------- 표 ----------
# heads: [[글, 너비(0이면 남는 너비), 정렬, 빛깔]], rows: {c: [칸...], draw, f, on}. 칸은 글이거나 [글, 빛깔]
static func table(u: Ui, to: Node, heads: Array, rows: Array, h := 40) -> VBoxContainer:
	var s := u.col(to, 0)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if heads.any(func(x): return x[0]): line_(u, s, heads, heads.map(func(x): return [x[0], x[3] if x.size() > 3 else Ui.CREAM]), 36, HEAD, {})
	for i in rows.size(): line_(u, s, heads, rows[i].c, h, BAND[i % 2], rows[i])
	return s
static func line_(u: Ui, to: Node, heads: Array, l: Array, h: int, back: Color, o: Dictionary) -> void:
	var b: Control = Hall.plain(to, Vector2(0, h)) if o.has("f") else Control.new()
	if not o.has("f"):
		b.custom_minimum_size.y = h
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		to.add_child(b)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.draw.connect(func():
		var z := b.size
		b.draw_rect(Rect2(Vector2.ZERO, z), PICK if o.get("on", false) or b is Button and b.is_hovered() else back)
		if o.get("on", false): b.draw_rect(Rect2(0, 0, 5, z.y), GOLD)
		var fix: float = heads.reduce(func(a, x): return a + x[1], 0.0)
		var free := heads.filter(func(x): return x[1] == 0).size()
		var x := 0.0
		for i in heads.size():
			var w: float = heads[i][1] if heads[i][1] else (z.x - fix) / free
			var c = l[i]
			var in_ := 0.0 if heads[i][2] == HORIZONTAL_ALIGNMENT_RIGHT and i else 10.0
			if i == 0 and o.has("draw"):
				o.draw.call(b, Vector2(x + 8 + h / 2.0, h / 2.0), h - 8.0)
				in_ = h + 14.0
			var al: int = heads[i][2]
			b.draw_string(Ui.F9, Vector2(x + in_, Ui.base(Rect2(Vector2.ZERO, z), 20)), c if c is String else c[0], al, w - in_ - (10 if al == HORIZONTAL_ALIGNMENT_RIGHT else 2 if al == HORIZONTAL_ALIGNMENT_LEFT else in_), 20, Ui.TXT if c is String else c[1])
			x += w)
	if b is Button:
		for k in ["mouse_entered", "mouse_exited"]: b.connect(k, b.queue_redraw)
		b.pressed.connect(func():
			u.sfx.play("tap")
			o.f.call(), CONNECT_DEFERRED)
static func odds(u: Ui, to: Node, l: Array) -> void: # 등급 확률표. l: [[이름, [등급마다 %]]]. 넓은 화면은 등급이 가로로, 세로 화면은 등급이 아래로
	var n: int = l[0][1].size()
	var ink := func(i: int) -> Color: return D.RCOL[i].lightened(.25)
	var cell := func(x: float, i: int) -> Array: return [Ui.pct(x) if x > 0 else "·", ink.call(i) if x > 0 else Color("6c5a78")]
	if u.tall:
		var hs := [["등급", 74, HORIZONTAL_ALIGNMENT_LEFT]]
		for o in l: hs.append([o[0], 0, HORIZONTAL_ALIGNMENT_RIGHT])
		table(u, to, hs, range(n).map(func(i): return {"c": [[D.RAR[i], ink.call(i)]] + l.map(func(o): return cell.call(o[1][i], i))}), 36)
		return
	var hs := [["", 104, HORIZONTAL_ALIGNMENT_LEFT]]
	for i in n: hs.append([D.RAR[i], 0, HORIZONTAL_ALIGNMENT_RIGHT, ink.call(i)])
	table(u, to, hs, l.map(func(o): return {"c": [o[0]] + range(n).map(func(i): return cell.call(o[1][i], i))}))
