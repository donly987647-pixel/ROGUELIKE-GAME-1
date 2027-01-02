class_name Art
extends RefCounted
# 도트 그림 꺼내 그리기. 모든 그림은 art/atlas.png 한 장에 있다 (tools/make_pixels.py)
const U := 16.0 # 땅 1칸의 도트 수
static var tex: Texture2D = load("res://art/atlas.png")

static func has(n: String) -> bool: return Atlas.AT.has(n)
static func put(c: CanvasItem, n: String, p: Vector2, z := Vector2.ONE, rot := 0.0, col := Color.WHITE) -> void: # p는 그림의 원점이 놓일 도트 자리
	var r: Array = Atlas.AT[n]
	c.draw_set_transform(p.round(), rot, z)
	c.draw_texture_rect_region(tex, Rect2(-r[4], -r[5], r[2], r[3]), Rect2(r[0], r[1], r[2], r[3]), col)
	c.draw_set_transform(Vector2.ZERO)
static func fit(c: CanvasItem, n: String, p: Vector2, z: float, col := Color.WHITE) -> void: # 가운데를 p에 맞추고 24도트 아이콘이 z 크기가 되게
	var r: Array = Atlas.AT[n]
	var s := Vector2(r[2], r[3]) * z / 24.0
	c.draw_texture_rect_region(tex, Rect2((p - s / 2).round(), s), Rect2(r[0], r[1], r[2], r[3]), col)
