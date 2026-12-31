class_name Icon
extends Control
# 코드로 그리는 아이콘. 어디서든 Icon.put(그릴 곳, 이름, 가운데, 크기, 색)
var id := ""
var col := Color.WHITE

static func make(i: String, z: float, c := Color("f0e4cc")) -> Icon:
	var o := Icon.new()
	o.id = i
	o.col = c
	o.custom_minimum_size = Vector2(z, z)
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return o
func _draw() -> void: put(self, id, size / 2, minf(size.x, size.y), col)

const POLY := { # -50~50 좌표
	"sword": [[[32, -46], [40, -38], [-8, 16], [-18, 6]], [[-30, 0], [-22, -8], [10, 24], [2, 32]], [[-20, 14], [-12, 22], [-36, 44], [-44, 36]]],
	"great": [[[24, -48], [48, -24], [0, 24], [-22, 2]], [[-36, 0], [-26, -10], [12, 28], [2, 38]], [[-20, 14], [-10, 24], [-36, 48], [-46, 38]]],
	"helm": [[[-32, 38], [-34, -8], [-18, -38], [18, -38], [34, -8], [32, 38], [10, 38], [10, 8], [26, 2], [26, -8], [-26, -8], [-26, 2], [-10, 8], [-10, 38]]],
	"armor": [[[-40, -34], [-14, -42], [0, -28], [14, -42], [40, -34], [32, -2], [28, 40], [-28, 40], [-32, -2]]],
	"glove": [[[-24, 44], [-24, 10], [-40, -10], [-30, -18], [-18, -6], [-18, -40], [28, -40], [30, 8], [22, 20], [22, 44]]],
	"boot": [[[-26, -44], [8, -44], [8, 6], [38, 22], [38, 42], [-28, 42]]],
	"dash": [[[-46, -30], [-8, 0], [-46, 30], [-32, 0]], [[-6, -30], [32, 0], [-6, 30], [8, 0]]],
	"bolt": [[[10, -48], [-28, 8], [-4, 8], [-12, 48], [28, -12], [4, -12]]],
	"flame": [[[0, -48], [14, -20], [30, -8], [34, 16], [20, 40], [0, 46], [-20, 40], [-34, 16], [-26, -10], [-14, 2], [-8, -20]]],
	"heart": [[[0, 42], [-42, 0], [-42, -22], [-26, -36], [-10, -34], [0, -20], [10, -34], [26, -36], [42, -22], [42, 0]]],
	"shield": [[[-34, -38], [0, -46], [34, -38], [32, 8], [0, 46], [-32, 8]]],
	"star": [[[0, -48], [12, -14], [48, -12], [20, 10], [30, 44], [0, 24], [-30, 44], [-20, 10], [-48, -12], [-12, -14]]],
	"fang": [[[-36, -36], [36, -36], [24, 44], [14, -12], [-14, -12], [-24, 44]]],
	"wing": [[[-44, 30], [-20, -36], [44, -40], [20, -18], [34, -16], [8, 4], [20, 8], [-10, 24]]],
	"shard": [[[0, -46], [24, -8], [0, 46], [-24, -8]]],
	"bag": [[[-14, -40], [14, -40], [8, -24], [34, 6], [36, 34], [22, 44], [-22, 44], [-36, 34], [-34, 6], [-8, -24]]],
	"skull": [[[-34, 4], [-34, -22], [-16, -42], [16, -42], [34, -22], [34, 4], [20, 18], [20, 42], [-20, 42], [-20, 18]]],
	"pause": [[[-28, -34], [-8, -34], [-8, 34], [-28, 34]], [[8, -34], [28, -34], [28, 34], [8, 34]]],
	"arrow": [[[-44, -7], [12, -7], [12, -26], [46, 0], [12, 26], [12, 7], [-44, 7]]],
	"chest": [[[-42, -6], [-34, -34], [34, -34], [42, -6]], [[-42, 2], [-8, 2], [-8, 14], [8, 14], [8, 2], [42, 2], [42, 38], [-42, 38]]],
	"lock": [[[-28, -4], [28, -4], [28, 40], [-28, 40]]],
	"wave": [[[-10, -46], [30, -26], [42, 0], [30, 26], [-10, 46], [14, 22], [20, 0], [14, -22]]],
}
static func put(c: CanvasItem, i: String, p: Vector2, z: float, k: Color) -> void:
	var u := z / 100.0
	for poly in POLY.get(i, []):
		var v := PackedVector2Array()
		for q in poly: v.append(p + Vector2(q[0], q[1]) * u)
		c.draw_colored_polygon(v, k)
	match i:
		"bow":
			c.draw_arc(p + Vector2(-16, 0) * u, 44 * u, -1.3, 1.3, 16, k, 9 * u, true)
			c.draw_line(p + Vector2(-4, -42) * u, p + Vector2(-4, 42) * u, k, 3 * u, true)
			c.draw_line(p + Vector2(-40, 0) * u, p + Vector2(34, 0) * u, k, 5 * u, true)
		"ring":
			c.draw_arc(p + Vector2(0, 10) * u, 27 * u, 0, TAU, 28, k, 10 * u, true)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -46) * u, p + Vector2(16, -32) * u, p + Vector2(0, -14) * u, p + Vector2(-16, -32) * u]), k)
		"neck":
			c.draw_arc(p + Vector2(0, -20) * u, 32 * u, .25, PI - .25, 20, k, 6 * u, true)
			c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, 8) * u, p + Vector2(16, 24) * u, p + Vector2(0, 46) * u, p + Vector2(-16, 24) * u]), k)
		"ult", "burst":
			for j in 8:
				var a := TAU * j / 8
				c.draw_line(p + Vector2.from_angle(a) * 20 * u, p + Vector2.from_angle(a) * (46 if j % 2 == 0 else 36) * u, k, 7 * u, true)
			c.draw_circle(p, 13 * u, k)
		"spin":
			for j in 2: c.draw_arc(p, 34 * u, PI * j, PI * j + 2.3, 18, k, 12 * u, true)
		"fan":
			for j in 3: c.draw_line(p + Vector2(0, 40) * u, p + Vector2(0, 40) * u + Vector2.from_angle(-PI / 2 + (j - 1) * .5) * 82 * u, k, 8 * u, true)
		"rain":
			for j in 3: c.draw_line(p + Vector2(-26 + j * 28, -40 + (j % 2) * 18) * u, p + Vector2(-34 + j * 28, 22 + (j % 2) * 18) * u, k, 9 * u, true)
		"eye":
			c.draw_arc(p, 34 * u, 0, TAU, 28, k, 7 * u, true)
			for j in 4: c.draw_line(p + Vector2.from_angle(PI / 2 * j) * 20 * u, p + Vector2.from_angle(PI / 2 * j) * 48 * u, k, 7 * u, true)
		"clock":
			c.draw_arc(p, 38 * u, 0, TAU, 28, k, 8 * u, true)
			c.draw_line(p, p + Vector2(0, -26) * u, k, 8 * u, true)
			c.draw_line(p, p + Vector2(18, 8) * u, k, 8 * u, true)
		"snow":
			for j in 3: c.draw_line(p + Vector2.from_angle(PI / 3 * j) * 44 * u, p - Vector2.from_angle(PI / 3 * j) * 44 * u, k, 8 * u, true)
		"coin":
			c.draw_circle(p, 40 * u, k)
			c.draw_arc(p, 27 * u, 0, TAU, 24, k.darkened(.35), 6 * u, true)
		"lock": c.draw_arc(p + Vector2(0, -6) * u, 20 * u, PI, TAU, 14, k, 9 * u, true)

const BOON := {"fury": "great", "haste": "wing", "vital": "heart", "swift": "boot", "keen": "eye", "cruel": "fang", "arcane": "star", "focus": "clock", "stone": "shield", "blink": "dash",
	"bolt": "bolt", "ember": "flame", "rime": "snow", "arc": "bolt", "feast": "fang", "zeal": "burst", "echo": "wave", "spike": "burst"}
const SKILL := {"sword": ["spin", "dash"], "great": ["burst", "wing"], "bow": ["fan", "rain"]}
static func of(it: Dictionary) -> String: return it.kind if it.slot == "weapon" else it.slot
