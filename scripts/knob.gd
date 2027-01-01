class_name Knob
extends RefCounted
# 전투 단추 하나. 쓸 수 있으면 제 빛깔로 환하고, 식는 중이면 어두워지며 남은 시간이 크게 뜨고 둘레가 차오른다
const INK := Color("1f1830")
const WELL := Color("3a2c4e") # 쉬는 단추의 바탕

static func shape(p: Vector2, r: float, kind: String) -> PackedVector2Array: # 검 동그라미, 대검 네모, 활 나뭇잎, 마법봉 꽃, 쌍단검 땅콩
	var l := PackedVector2Array()
	for i in 64:
		var g := TAU * i / 64
		var z := 1.0
		match kind:
			"great": z = 1.0 / pow(pow(absf(cos(g)), 5) + pow(absf(sin(g)), 5), .2) * .92
			"bow": z = 1.0 / pow(pow(absf(cos(g)), 1.45) + pow(absf(sin(g)), 1.45), 1 / 1.45) * 1.12
			"wand": z = .98 + .08 * cos(g * 7 + PI / 2)
			"dual": z = .94 + .13 * cos(g * 2 - .9)
		l.append(p + Vector2.from_angle(g) * r * z)
	return l
static func pie(h: Hud, p: Vector2, r: float, u: float, c: Color) -> void: # 남은 만큼의 부채꼴. 시계 방향으로 걷힌다
	if u <= .01: return
	var l := PackedVector2Array([p])
	var n := maxi(3, ceili(u * 48))
	for i in n + 1: l.append(p + Vector2.from_angle(-PI / 2 + TAU * (1 - u) + TAU * u * i / n) * r)
	if u > .995: h.draw_circle(p, r, c)
	else: h.draw_colored_polygon(l, c)
static func big(h: Hud, p: Vector2, t: String, z: int, c := Color.WHITE) -> void: # 한가운데 큰 숫자
	var f := Ui.face(z)
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
	var q := Vector2(p.x - w / 2, p.y + (f.get_ascent(z) - f.get_descent(z)) / 2).round()
	h.draw_string_outline(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 12, INK)
	h.draw_string(f, q, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, c)

# o: {p, r, c 빛깔, ic 그림, form 모양, ready, cool 남은 몫 0~1, left 남은 초, fill 차오른 몫(궁극기), pips [가진 수, 전부, 다음 것이 찬 몫], tap 눌린 뒤, ping 다 식은 뒤, on 누르는 중, key 자판}
static func draw(h: Hud, o: Dictionary) -> void:
	var p: Vector2 = o.p
	var r: float = o.r
	var t: float = h.a.clock
	if o.tap < .2: r *= .9 + o.tap * .5 # 눌리면 쏙 들어갔다 나온다
	elif o.ping < .3: r *= 1 + .14 * sin(o.ping / .3 * PI)
	var c: Color = o.c
	var gold: bool = o.has("fill") and o.ready
	if gold: # 필살기가 다 차면 햇살이 돈다
		for i in 10:
			var g := TAU * i / 10 + t * 1.1
			h.draw_colored_polygon(PackedVector2Array([p + Vector2.from_angle(g - .13) * r, p + Vector2.from_angle(g) * (r * 1.34 + 5 * sin(t * 6 + i)), p + Vector2.from_angle(g + .13) * r]), Color(1, .9, .4, .85))
	h.draw_colored_polygon(shape(p + Vector2(0, 5), r + 3, o.form), Color(INK, .45))
	h.draw_colored_polygon(shape(p, r + 3, o.form), INK)
	h.draw_colored_polygon(shape(p, r - 1, o.form), c.darkened(.12) if o.ready else Color("6a5c80"))
	if o.ready: # 안쪽은 제 빛깔, 위쪽이 밝다
		h.draw_colored_polygon(shape(p, r - 6, o.form), c.darkened(.32))
		h.draw_colored_polygon(shape(p - Vector2(0, r * .07), r * .86 - 4, o.form), c.lightened(.08))
	else: h.draw_colored_polygon(shape(p, r - 6, o.form), WELL)
	if o.has("fill") and not o.ready: # 물이 차오르듯
		var z := r - 6
		var l := PackedVector2Array()
		var top: float = z - 2 * z * o.fill
		for i in 49:
			var q := Vector2.from_angle(PI / 2 - PI * i / 48.0 + PI / 2 * 0) * z
			l.append(p + Vector2(q.x, maxf(q.y, top)))
		for i in range(1, 48):
			var q := Vector2.from_angle(-PI / 2 - PI * i / 48.0) * z
			l.append(p + Vector2(q.x, maxf(q.y, top)))
		if o.fill > .04: h.draw_colored_polygon(l, c.darkened(.28))
	var z_: float = r * (1.25 if o.form != "round" or r > 60 else 1.3)
	h.pic(o.ic, p - Vector2(0, 3 if o.on else 0), z_, Color.WHITE if o.ready else Color(.78, .74, .86, .8))
	if o.get("cool", 0.0) > .01: # 식는 중: 걷히는 그늘, 차오르는 테, 큰 숫자
		pie(h, p, r - 6, o.cool, Color(.05, .03, .1, .6))
		h.draw_arc(p, r, -PI / 2, -PI / 2 + TAU * (1 - o.cool), 48, c.lightened(.35), 7 if h.touch else 5)
		big(h, p, str(ceili(o.left)) if o.left >= 1 else "%.1f" % o.left, 48 if r > 44 else 36)
	elif o.has("fill") and not o.ready: big(h, p, "%d%%" % floori(o.fill * 100), 24, Color("ffe9a0"))
	if o.has("pips"): # 대시: 둘레를 횟수만큼 나눈 칸
		var n: int = o.pips[1]
		var w := TAU / n
		for i in n:
			var from := -PI / 2 + w * i + .09
			var full := clampf(1.0 if i < o.pips[0] else o.pips[2] if i == o.pips[0] else 0.0, 0, 1)
			h.draw_arc(p, r + 7, from, from + w - .18, 24, INK, 10)
			h.draw_arc(p, r + 7, from, from + w - .18, 24, Color("55486e"), 5)
			if full > .02: h.draw_arc(p, r + 7, from, from + (w - .18) * full, 24, Color("9ae8ff") if full >= 1 else Color("5aa0c8"), 5)
	if o.ping < .5: # 다시 쓸 수 있다!
		h.draw_arc(p, r * (1 + o.ping * 1.5), 0, TAU, 40, Color(1, 1, .8, 1 - o.ping * 2), 9)
		h.draw_colored_polygon(shape(p, r - 2, o.form), Color(1, 1, 1, .7 * (1 - o.ping * 2)))
	if o.tap < .25: h.draw_arc(p, r * (1.05 + o.tap * 2), 0, TAU, 40, Color(1, 1, 1, 1 - o.tap * 4), 5)
	if o.hold > .08: h.draw_arc(p, r + 14, -PI / 2, -PI / 2 + TAU * minf(1, o.hold), 40, Color("fff6c8"), 6) # 꾹 누르는 중
	if o.key: # 자판 이름
		var w := Notice.wide(Ui.F9, o.key, 20) + 14
		var k := Rect2(p.x - w / 2, p.y + r - 6, w, 26)
		Notice.stairs(h, k.grow(2), INK, 2.0)
		Notice.stairs(h, k, Color("f5ead8"), 2.0)
		h.draw_string(Ui.F9, Vector2(k.position.x, Ui.base(k, 20)), o.key, HORIZONTAL_ALIGNMENT_CENTER, w, 20, INK)
