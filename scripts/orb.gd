class_name Orb
extends Control
# 액체가 일렁이는 구슬 (생명력, 분노)
var ink := ColorRect.new()
var mat: ShaderMaterial
var text := ""
var top := Top.new()

class Top extends Control:
	var o: Orb
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_texture_rect(Ui.art("glass"), r, false)
		draw_texture_rect(Ui.art("orb"), r, false)
		var f := get_theme_default_font()
		var z := int(size.x * .125)
		var y := size.y * .5 + z * .35
		draw_string_outline(f, Vector2(0, y), o.text, HORIZONTAL_ALIGNMENT_CENTER, size.x, z, 8, Color("0a0505"))
		draw_string(f, Vector2(0, y), o.text, HORIZONTAL_ALIGNMENT_CENTER, size.x, z, Color("f4e6cc"))

static func make(c: Color) -> Orb:
	var o := Orb.new()
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	o.mat = Mesher.shade("orb", {"tex": "detail", "col": c})
	o.ink.material = o.mat
	o.top.o = o
	for k in [o.ink, o.top]:
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		o.add_child(k)
	return o

func put(p: Vector2, r: float, u: float, ghost: float, t: String, hot := 0.0) -> void:
	position = p - Vector2(r, r)
	size = Vector2(r, r) * 2
	top.size = size
	ink.position = Vector2(r, r) * .2
	ink.size = size * .8
	mat.set_shader_parameter("level", clampf(u, 0, 1))
	mat.set_shader_parameter("ghost", clampf(ghost, 0, 1))
	mat.set_shader_parameter("hot", hot)
	if t != text or top.get_meta("z", 0.0) != r:
		text = t
		top.set_meta("z", r)
		top.queue_redraw()
