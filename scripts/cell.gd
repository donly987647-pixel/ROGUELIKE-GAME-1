class_name Cell
extends Button
# 아이템 한 칸
var it := {}
var on := false      # 착용 중
var unsafe := false  # 미확정
var sel := false
var up := false      # 지금 것보다 강하다
var slot := ""

static func make(i: Dictionary, z: float, s := "") -> Cell:
	var c := Cell.new()
	c.it = i
	c.slot = s
	c.custom_minimum_size = Vector2(z, z)
	c.flat = true
	c.focus_mode = Control.FOCUS_NONE
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	return c

func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	var z := minf(size.x, size.y)
	var c: Color = D.RCOL[it.r] if it else Color("4a3f48")
	draw_texture_rect(Ui.art("slot_g" if it and it.r >= 3 else "slot"), r, false)
	var q := r.grow(-z * .11)
	if it: # 등급 색이 밑에서 배어 나온다
		var lo := Color(c, .12 + .09 * it.r)
		var hi := Color(c, .02 + .02 * it.r)
		draw_polygon(PackedVector2Array([q.position, Vector2(q.end.x, q.position.y), q.end, Vector2(q.position.x, q.end.y)]), PackedColorArray([hi, hi, lo, lo]))
	Icon.put(self, Icon.of(it) if it else slot, size / 2, z * .76, Color.WHITE if it else Color(.32, .27, .25, .55))
	if it: draw_rect(q, Color(c, .55 if it.r else .2), false, 1.5)
	if sel: draw_rect(r.grow(-1), Color("ffe2a8"), false, 3)
	if not it: return
	var f := get_theme_font("font")
	if it.plus:
		draw_string_outline(f, Vector2(9, 25), "+%d" % it.plus, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 7, Color("0a0505"))
		draw_string(f, Vector2(9, 25), "+%d" % it.plus, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("ffe2a8"))
	if it.lock: Icon.put(self, "lock", Vector2(size.x - 16, 17), 17, Color("d8c8a8"))
	if on:
		var w := Rect2(8, size.y - 26, 38, 18)
		draw_rect(w, Color("0a0505", .85))
		draw_string(f, Vector2(8, size.y - 12), "착용", HORIZONTAL_ALIGNMENT_CENTER, 38, 14, Color("9fd88a"))
	elif up:
		draw_colored_polygon(PackedVector2Array([Vector2(7, size.y - 8), Vector2(17, size.y - 26), Vector2(27, size.y - 8)]), Color("0a0505"))
		draw_colored_polygon(PackedVector2Array([Vector2(11, size.y - 10), Vector2(17, size.y - 22), Vector2(23, size.y - 10)]), Color("7de07a"))
	if unsafe: draw_colored_polygon(PackedVector2Array([Vector2(size.x - 26, size.y - 6), Vector2(size.x - 6, size.y - 26), Vector2(size.x - 6, size.y - 6)]), Color("d8541a"))
