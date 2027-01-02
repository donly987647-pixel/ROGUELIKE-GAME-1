class_name Notice
extends RefCounted
# 알림 그리기: 주운 것 카드, 리본 현수막, 도움말 카드. 모두 어두운 자줏빛 바탕에 밝은 실선을 두른 한 벌이다
const INK := Color("1f1830")
const PLATE := Color("2f1f30")
const PALE := Color("fbf1ea")
const BLUE := Color("2f7de8")
const GREEN := Color("2f9a48")
const GOLD := Color("e09a10")

static func wide(f: Font, t: String, z: int) -> float: return f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
static func stairs(c: CanvasItem, r: Rect2, k: Color, s := 3.0) -> void: # 계단으로 깎은 네모
	for i in 3: c.draw_rect(Rect2(r.position + Vector2(s * i, s * (2 - i)), r.size - Vector2(s * i, s * (2 - i)) * 2), k)
static func pill(c: CanvasItem, r: Rect2, fill: Color, a := 1.0, drop := 4.0) -> void: # 그림자, 테두리, 바탕, 윗줄 빛
	if drop: stairs(c, Rect2(r.position + Vector2(0, drop), r.size), Color(.06, .05, .12, .35 * a))
	stairs(c, r, Color(INK, a * a)) # 겹친 곳이 얼룩지지 않게 흐려질 때는 더 옅게
	stairs(c, r.grow(-2), Color((Color("a58fa6") if fill == PLATE else fill.lightened(.35)), a * a), 2.0)
	stairs(c, r.grow(-4), Color(fill, a * a), 2.0)
	c.draw_rect(Rect2(r.position + Vector2(9, 5), Vector2(r.size.x - 18, 2)), Color(1, 1, 1, .1 * a))
static func chip(c: CanvasItem, p: Vector2, t: String, k: Color, a := 1.0) -> float: # 작은 꼬리표. 너비를 준다
	var w := wide(Ui.F9, t, 20) + 18
	stairs(c, Rect2(p, Vector2(w, 30)), Color(k.darkened(.35), a), 2.0)
	stairs(c, Rect2(p + Vector2(2, 2), Vector2(w - 4, 26)), Color(k, a), 2.0)
	c.draw_string(Ui.F9, p + Vector2(9, 24), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, a))
	return w
static func tier_wide(n: int, z := 26) -> float: return wide(Ui.face(20), "난이도", 20) + wide(Ui.LOGO, str(n), z) + 26
static func tier(c: CanvasItem, at: Vector2, n: int, z := 26, big := false) -> void: # 난이도 표: 글자는 그대로, 숫자만 통통한 금빛 글씨. at은 가운데
	var t := str(n)
	var fs := 28 if big else 20
	var f := Ui.face(fs)
	var nw := wide(Ui.LOGO, t, z)
	var gap := 12.0 if big else 7.0
	var w := wide(f, "난이도", fs) + gap + nw
	if not big: pill(c, Rect2(at - Vector2(w / 2 + 9, 16), Vector2(w + 18, 32)), PLATE, 1.0, 0.0)
	var x := at.x - w / 2
	c.draw_string(f, Vector2(x, at.y + f.get_ascent(fs) / 2 - (2 if big else 3)), "난이도", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, PALE if not big else Ui.ROSE)
	var k := heat(n)
	var q := Vector2(at.x + w / 2 - nw, at.y + z * .36)
	c.draw_string_outline(Ui.LOGO, q + Vector2(0, 2), t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 10 if big else 6, INK)
	c.draw_string_outline(Ui.LOGO, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 8 if big else 5, INK)
	c.draw_string(Ui.LOGO, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, k)
static func heat(n: int) -> Color: # 높을수록 뜨거운 빛깔
	return [Color("8be07a"), Color("ffd84a"), Color("ffb03a"), Color("ff8a3a"), Color("ff6a4a"), Color("ff5a8a"), Color("d878ff")][0 if n < 2 else 1 if n < 4 else 2 if n < 6 else 3 if n < 9 else 4 if n < 13 else 5 if n < 20 else 6]
static func ease_out(u: float) -> float: # 살짝 넘쳤다 돌아온다
	u = clampf(u, 0, 1) - 1
	return 1 + 2.2 * u * u * u + 1.2 * u * u

# 주운 것 카드 {ic, n 이름, s 윗줄, c 빛깔, r 등급, t 지난 시간, all 머무는 시간, tag [글, 빛깔], big, y}
static func tall(o: Dictionary) -> float: return 62.0 if o.big else 38.0
static func card(h: Hud, o: Dictionary, x: float) -> void:
	var z := tall(o)
	var inn := ease_out(o.t / .28)
	var out := clampf((o.all - o.t) / .25, 0, 1)
	var fs := 24 if o.big else 20
	var f: Font = Ui.F11 if o.big else Ui.F9
	var w := maxf(wide(f, o.n, fs), wide(Ui.F9, o.s, 20) if o.big else 0.0) + z + 16
	if o.tag: w += wide(Ui.F9, o.tag[0], 20) + 28
	var r := Rect2((x - (w + 40) * (1 - inn) - 60 * (1 - out)), o.y - z, w, z)
	pill(h, r, PLATE, out)
	var d: Color = o.c.lightened(.3)
	h.draw_rect(Rect2(r.position + Vector2(3, 9), Vector2(5, z - 18)), Color(o.c, out))
	var box := Rect2(r.position + Vector2(12, 7 if o.big else 5), Vector2.ONE * (z - (14 if o.big else 10)))
	if out >= 1:
		if o.r >= 0: Cell.frame(h, box, o.c, o.r)
		if o.big and o.r >= 4 and o.t < .7: # 좋은 것은 빛이 한 번 훑고 지나간다
			var q: float = r.position.x + r.size.x * o.t / .7
			h.draw_rect(Rect2(clampf(q, r.position.x + 4, r.end.x - 20), r.position.y + 5, 14, z - 10), Color(1, 1, 1, .7))
	Art.fit(h, o.ic, box.get_center(), (40 if o.big else 24) * (1 + .5 * maxf(0, 1 - absf(o.t - .28) / .14)), Color(1, 1, 1, out))
	var tx := r.position.x + z + 8
	if o.big: h.draw_string(Ui.F9, Vector2(tx, r.position.y + 27), o.s, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(d, out))
	h.draw_string(f, Vector2(tx, r.end.y - (9 if o.big else 10)), o.n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(PALE if o.big else d, out))
	if o.tag: chip(h, Vector2(r.end.x - wide(Ui.F9, o.tag[0], 20) - 28, r.position.y + (z - 30) / 2), o.tag[0], o.tag[1], out)

# 리본 현수막: 양끝이 접힌 리본에 큰 글, 아래 쪽지에 작은 글
static func ribbon(h: Hud, y: float, t: String, s: String, ic: String, c: Color, age: float, left: float, big := true) -> void:
	var k := ease_out(age / .3)
	var a := clampf(left / .25, 0, 1)
	var z := 48 if big else 36
	if wide(Ui.BIG, t, z) + 170 > h.size.x: z = 36
	var full := wide(Ui.BIG, t, z) + (112 if big else 92)
	var w := maxf(40, full * k)
	var hh := 74.0 if big else 56.0
	var m := Vector2(h.size.x / 2, y)
	var r := Rect2(m - Vector2(w, hh) / 2, Vector2(w, hh))
	if s and k > .9: # 쪽지가 리본 밑에서 내려온다
		var e := clampf((age - .22) * 6, 0, 1)
		var l := Notice.lines(s, h.size.x - 60, 24)
		var sw: float = l.reduce(func(x, i): return maxf(x, wide(Ui.F11, i, 24)), 0.0) + 44
		var sh := 34.0 + 30 * l.size() # 윗부분은 리본 꼬리 밑에 들어간다
		var q := Rect2(m.x - sw / 2, r.end.y + 1 - (1 - e) * 30, sw, sh + 2)
		pill(h, q, PLATE, a * e)
		if e >= 1: for i in l.size(): h.draw_string(Ui.F11, q.position + Vector2(0, 48 + i * 30), l[i], HORIZONTAL_ALIGNMENT_CENTER, sw, 24, Color(PALE, a))
	for d in [-1, 1]: # 접힌 꼬리
		var x: float = m.x + d * (w / 2 - 16)
		var tail := PackedVector2Array([Vector2(x, r.position.y + 14), Vector2(x + d * 54 * k, r.position.y + 14), Vector2(x + d * 38 * k, r.get_center().y + 14), Vector2(x + d * 54 * k, r.end.y + 12), Vector2(x, r.end.y + 12)])
		h.draw_colored_polygon(tail, Color(c.darkened(.32), a))
		tail.append(tail[0])
		h.draw_polyline(tail, Color(INK, a), 3)
	pill(h, r, c, a, 5)
	for i in 2: # 바느질 자국
		var x := r.position.x + 14
		while x < r.end.x - 20:
			h.draw_rect(Rect2(x, r.position.y + 9 + i * (hh - 21), 8, 3), Color(c.lightened(.5), a))
			x += 16
	if k < .9: return
	var tx := wide(Ui.BIG, t, z)
	var b := m.x - tx / 2 - 2
	if ic: # 왼쪽 끝에 동그란 배지
		var o := Vector2(r.position.x + 6, m.y)
		var pop := 1 + .35 * maxf(0, 1 - absf(age - .32) / .12)
		h.draw_circle(o, 35 * pop if big else 29 * pop, Color(INK, a))
		h.draw_circle(o, 31 * pop if big else 25 * pop, Color(c.lightened(.3), a))
		h.draw_circle(o, 26 * pop if big else 21 * pop, Color(PLATE, a))
		Art.fit(h, ic, o, (48 if big else 36) * pop, Color(1, 1, 1, a))
		b += 20 if big else 14
	h.draw_string_outline(Ui.BIG, Vector2(b, m.y + z * .36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 10, Color(c.darkened(.6), a))
	h.draw_string(Ui.BIG, Vector2(b, m.y + z * .36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color(1, 1, 1, a))

static func lines(t: String, w: float, z: int) -> Array: # 넘치면 두 줄로
	if wide(Ui.F11, t, z) <= w: return [t]
	var k := t.find(". ") + 1
	if k < 8 or k > t.length() - 6: k = t.find(" ", t.length() / 2)
	return [t] if k < 1 else [t.substr(0, k), t.substr(k).strip_edges()]
static func tip(h: Hud, t: String, y: float, key := "", ic := "") -> void: # 아래쪽에 뜨는 도움말. key: 누를 단추
	var l := lines(t, h.size.x - 120, 24)
	var w: float = l.reduce(func(x, i): return maxf(x, wide(Ui.F11, i, 24)), 0.0) + 76
	var kw := wide(Ui.F11, key, 24) + 26 if key else 0.0
	if key: w += kw + 12
	var r := Rect2((h.size.x - w) / 2, y, w, 24 + 30 * l.size())
	pill(h, r, PLATE)
	var o := Vector2(r.position.x + 4, r.get_center().y) # 왼쪽 배지
	h.draw_circle(o, 24, INK)
	h.draw_circle(o, 20, Color("ffcf4a"))
	if ic: Art.fit(h, ic, o, 36)
	else:
		h.draw_rect(Rect2(o + Vector2(-3, -12), Vector2(6, 15)), INK)
		h.draw_rect(Rect2(o + Vector2(-3, 7), Vector2(6, 6)), INK)
	for i in l.size(): h.draw_string(Ui.F11, r.position + Vector2(42, 38 + i * 30), l[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, PALE)
	if key: # 자판 모양
		var q := Rect2(r.end.x - kw - 14, r.get_center().y - 20, kw, 40)
		stairs(h, q, INK, 2.0)
		stairs(h, Rect2(q.position + Vector2(3, 3), q.size - Vector2(6, 10)), Color("ffffff"), 2.0)
		h.draw_rect(Rect2(q.position + Vector2(5, q.size.y - 7), Vector2(q.size.x - 10, 4)), Color("d8c0a8"))
		h.draw_string(Ui.F11, q.position + Vector2(0, 29), key, HORIZONTAL_ALIGNMENT_CENTER, kw, 24, INK)
