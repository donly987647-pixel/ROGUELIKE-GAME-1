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
	var c: Color = D.RCOL[it.r] if it else Color("4a3f48")
	draw_rect(r, Color("120d14"))
	if it: draw_rect(r.grow(-2), Color(c, .16 + .05 * it.r))
	Icon.put(self, Icon.of(it) if it else slot, size / 2, size.x * .6, c.lightened(.25) if it else Color("382f38"))
	draw_rect(r.grow(-1), c if not sel else Color.WHITE, false, 3 if sel or (it and it.r >= 3) else 2)
	if not it: return
	var f := get_theme_font("font")
	if it.plus: draw_string_outline(f, Vector2(6, 21), "+%d" % it.plus, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, 6, Color("120d14"))
	if it.plus: draw_string(f, Vector2(6, 21), "+%d" % it.plus, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color.WHITE)
	if it.lock: Icon.put(self, "lock", Vector2(size.x - 14, 14), 18, Color("f0e4cc"))
	if on:
		draw_rect(Rect2(4, size.y - 24, 40, 20), Color("2f6b4a"))
		draw_string(f, Vector2(4, size.y - 8), "착용", HORIZONTAL_ALIGNMENT_CENTER, 40, 16, Color.WHITE)
	elif up:
		draw_colored_polygon(PackedVector2Array([Vector2(4, size.y - 5), Vector2(14, size.y - 22), Vector2(24, size.y - 5)]), Color("120d14"))
		draw_colored_polygon(PackedVector2Array([Vector2(7, size.y - 7), Vector2(14, size.y - 19), Vector2(21, size.y - 7)]), Color("7dff8a"))
	if unsafe: draw_colored_polygon(PackedVector2Array([Vector2(size.x - 24, size.y - 2), Vector2(size.x - 2, size.y - 24), Vector2(size.x - 2, size.y - 2)]), Color("ff7f27"))
