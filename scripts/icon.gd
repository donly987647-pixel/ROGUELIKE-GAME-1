class_name Icon
extends Control
# 메뉴에 놓는 도트 아이콘
var id := ""
var col := Color.WHITE
var glow := Color.TRANSPARENT

static func make(i: String, z: float, c := Color.WHITE, g := Color.TRANSPARENT) -> Icon:
	var o := Icon.new()
	o.id = i
	o.col = c
	o.glow = g
	o.custom_minimum_size = Vector2(z, z)
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return o
func _draw() -> void:
	var z := minf(size.x, size.y)
	if glow.a > 0: Art.fit(self, "glow", size / 2, z * .9, glow)
	Art.fit(self, id, size / 2, z, col)

const SKILL := {"sword": ["u_s_spin", "u_s_rush"], "great": ["u_s_slam", "u_s_leap"], "bow": ["u_s_fan", "u_s_rain"]}
const DARK := Color(.16, .08, .16, .55) # 아직 얻지 못한 것의 그림자
static func of(it: Dictionary) -> String: return "i_" + D.page(it)
