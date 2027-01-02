class_name Cell
extends Button
# 아이템 한 칸
var it := {}
var on := false      # 착용 중
var unsafe := false  # 미확정
var sel := false
var gain := 0        # 바꿔 입으면 오르는 전투력
var slot := ""
var best := false    # 이 종류의 무기 가운데 가장 세다
var tick := false     # 분해하려고 골랐다
var shut := false     # 지금은 고를 수 없다
var plain := false   # 곁에 품질 딱지가 있을 때: 글자 없이 그림만

static func make(i: Dictionary, z: float, s := "") -> Cell:
	var c := Cell.new()
	c.it = i
	c.slot = s
	c.custom_minimum_size = Vector2(z, z)
	c.flat = true
	c.focus_mode = Control.FOCUS_NONE
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	return c

static func frame(c: CanvasItem, r: Rect2, col: Color, rank: int, lit := true) -> void: # 등급 색 테두리 칸
	c.draw_rect(r, Color("1f1830"))
	c.draw_rect(r.grow(-3), col if lit else Color("5c4a5c"))
	if lit and rank == 9: for i in 6: # 태초는 무지갯빛 테두리
		var w := (r.size.x - 6) / 6
		c.draw_rect(Rect2(r.position.x + 3 + w * i, r.position.y + 3, w, r.size.y - 6), Color.from_hsv(i / 6.0, .55, 1))
	c.draw_rect(r.grow(-6 if rank < 9 else -8), Color("2a1c2e").lerp(col, .14 + .035 * rank) if lit else Color("2a1e2c"))
	if lit and rank in [7, 8]: # 에픽은 하늘빛 겹테, 신화는 진주빛 겹테
		c.draw_rect(r.grow(-5), Color("e0fbff") if rank == 7 else Color("fff4fa"), false, 2)
		if rank == 8: c.draw_rect(r.grow(-9), Color(1, .96, .8, .75), false, 2)
		c.draw_rect(Rect2(r.position + Vector2(8, 8), Vector2(r.size.x - 16, 4)), Color(1, 1, 1, .8))
	if lit and rank >= 4: # 유적 등급부터는 모서리에 보석이 박힌다
		for q in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			var m: Vector2 = q + (r.get_center() - q).sign() * 5
			c.draw_rect(Rect2(m - Vector2(5, 5), Vector2(10, 10)), Color("1f1830"))
			c.draw_rect(Rect2(m - Vector2(3, 3), Vector2(6, 6)), col.lightened(.45))

const EMPTY := {"weapon": "i_sword0", "helm": "i_helm0", "armor": "i_armor0", "cape": "i_cape0", "belt": "i_belt0", "glove": "i_glove0", "boot": "i_boot0", "ring": "i_ring0", "neck": "i_neck0"}
const BIG := [24, 18.0, 27.0]   # 글자 크기, 숫자의 높이, 위 칸의 밑줄
const TINY := [20, 14.0, 24.0]
func marks() -> Array: # 왼쪽 위의 강화 수치와 오른쪽 위의 랭크: [자리, 글꼴, 크기, 글, 빛깔]. 좁으면 글자를 줄이고, 그래도 겹치면 강화 수치를 아래로 내린다
	if it.is_empty() or plain: return []
	var q: Array = D.QUAL[D.q(it)]
	var t := "+%d" % it.plus
	var wide := func(x: String, k: Array) -> float: return Notice.wide(Ui.F11 if k == BIG else Ui.F9, x, k[0])
	var one: Array = BIG
	var two: Array = BIG
	var down := false
	var m := 7.0 # 가장자리와의 사이
	if it.plus:
		for o in [[BIG, BIG], [TINY, BIG], [TINY, TINY]]:
			one = o[0]
			two = o[1]
			m = 7.0 if two == BIG else 5.0
			down = wide.call(t, one) + wide.call(q[0], two) + m * 2 + (10 if two == BIG else 4) > size.x
			if not down: break
	var w: float = wide.call(q[0], two)
	var l := [[Rect2(size.x - m - w, two[2] - two[1], w, two[1]), Ui.F11 if two == BIG else Ui.F9, two[0], q[0], Color(q[3]).lightened(.25)]]
	if it.plus: l.append([Rect2(m, (size.y - (34 if on or gain or best else 7)) - one[1] if down else one[2] - one[1], wide.call(t, one), one[1]), Ui.F11 if one == BIG else Ui.F9, one[0], t, D.plus_col(it.plus)])
	return l
func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var z := minf(size.x, size.y)
	frame(self, r, D.tint(it) if it else Color("5c4a5c"), it.r if it else 0, not it.is_empty())
	if it and it.r >= 3: Art.fit(self, "glow", size / 2, z * .55, Color(D.tint(it), .55))
	Art.fit(self, Icon.of(it) if it else EMPTY.get(slot, "i_ring0"), size / 2, floorf(z * .78 / 24) * 24 if z > 62 else z * .78, Color.WHITE if it else Color(1, .9, 1, .16))
	if sel: draw_rect(r.grow(-1), Color("ffd23f"), false, 4)
	if not it: return
	if plain: return
	if shut: draw_rect(r.grow(-3), Color(.1, .07, .15, .62))
	if tick: # 분해할 것: 어두워지고 붉은 표가 붙는다
		draw_rect(r.grow(-3), Color(.45, .06, .1, .5))
		draw_rect(r.grow(-1), Color("ff5a4a"), false, 4)
	for o in marks(): # 강화 수치와 랭크
		draw_string_outline(o[1], o[0].position + Vector2(0, o[0].size.y), o[3], HORIZONTAL_ALIGNMENT_LEFT, -1, o[2], 8, Color("1f1830"))
	for o in marks(): draw_string(o[1], o[0].position + Vector2(0, o[0].size.y), o[3], HORIZONTAL_ALIGNMENT_LEFT, -1, o[2], o[4])
	if it.lock: Art.fit(self, "u_lock", Vector2(size.x - 15, size.y * .56), 22)
	if on:
		draw_rect(Rect2(3, size.y - 27, size.x - 6, 24), Color("2a9440"))
		draw_string(Ui.F9, Vector2(0, size.y - 6), "착용", HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Color.WHITE)
	elif gain: # 초록 띠에 오르는 만큼
		draw_rect(Rect2(3, size.y - 27, size.x - 6, 24), Color("1c5a2c"))
		draw_string(Ui.F9, Vector2(0, size.y - 6), "▲" + (str(gain) if gain < 10000 else Stall.short(gain)), HORIZONTAL_ALIGNMENT_CENTER, size.x - (18 if unsafe else 0), 20, Color("9cf8a4"))
	elif best:
		draw_rect(Rect2(3, size.y - 27, size.x - 6, 24), Color("b07010"))
		draw_string(Ui.F9, Vector2(0, size.y - 6), "최고", HORIZONTAL_ALIGNMENT_CENTER, size.x - (18 if unsafe else 0), 20, Color("fff6c0"))
	if unsafe:
		draw_colored_polygon(PackedVector2Array([Vector2(size.x - 28, size.y - 3), Vector2(size.x - 3, size.y - 28), Vector2(size.x - 3, size.y - 3)]), Color("1f1830"))
		draw_colored_polygon(PackedVector2Array([Vector2(size.x - 21, size.y - 5), Vector2(size.x - 5, size.y - 21), Vector2(size.x - 5, size.y - 5)]), Color("ff7a3c"))
	if tick:
		var q := size / 2
		draw_circle(q, 17, Color("1f1830"))
		draw_circle(q, 14, Color("ff5a4a"))
		draw_polyline(PackedVector2Array([q + Vector2(-7, 0), q + Vector2(-2, 6), q + Vector2(8, -6)]), Color.WHITE, 4)
