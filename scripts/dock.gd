class_name Dock
extends Control
# 마을의 아래쪽 탭 줄. 마을 화면에서도, 가게 창 안에서도 같은 자리에 떠 있어 눌러서 바로 오간다
const TABS := ["town", "bag", "sell", "gate", "dojo", "wear"] # 강화와 펫은 장비에, 뽑기는 상점에, 도감은 기록에 들어 있다
const MORE := {"town": ["마을", "u_home"], "bag": ["장비", "u_bag"]}
const ROOM := {"hunt": "gate", "tower": "gate", "drops": "gate", "shop": "sell", "gacha": "sell", "dojo": "dojo", "wear": "wear"} # 창마다 불이 켜지는 탭. 장비 창은 쪽에 따라 다르다
const INK := Color("1f1830")
static func name_(id: String) -> String: return MORE[id][0] if MORE.has(id) else Arena.PLACES[id].s
static func icon(id: String) -> String: return MORE[id][1] if MORE.has(id) else Arena.PLACES[id].i
static func high(z: Vector2) -> float: return 92.0 if z.y > z.x else 62.0
static func spots(z: Vector2) -> Dictionary: # 탭마다의 자리
	var h := high(z)
	var w := minf(z.x / TABS.size(), 210)
	var x := (z.x - w * TABS.size()) / 2
	var o := {}
	for id in TABS: o[id] = Rect2(x + w * o.size(), z.y - h, w, h)
	return o
static func back(c: CanvasItem, z: Vector2, y := 0.0) -> void: # 크림이 흘러내린 초콜릿 선반
	var r := Rect2(0, z.y - high(z) + y, z.x, high(z))
	c.draw_rect(Rect2(0, r.position.y - 4, z.x, r.size.y + 4), INK)
	c.draw_rect(r, Color("4c3040"))
	c.draw_rect(Rect2(0, r.position.y + 12, z.x, r.size.y), Color("42293a"))
	c.draw_rect(Rect2(0, r.position.y, z.x, 4), Color("fff0dc"))
	for i in int(z.x / 32) + 1: # 크림 방울
		c.draw_rect(Rect2(i * 32, r.position.y + 4, 20, 4), Color("f4dcc4"))
		c.draw_rect(Rect2(i * 32 + 4, r.position.y + 8, 12, 4), Color("d8b8a4"))
static func cell(c: CanvasItem, id: String, r: Rect2, on: bool, hot: bool, badge: bool, clock: float) -> void:
	var slim := r.size.y > 80 # 세로 화면: 그림 위, 글 아래
	var go := id == "gate" # 던전은 한가운데에 크게 솟아 있다
	var q := Rect2(r.position + Vector2(3, 10), r.size - Vector2(6, 14))
	if go: q = Rect2(r.position + Vector2(1, -12), r.size + Vector2(-2, 8))
	if go: c.draw_style_box(Ui.skin("red_h" if hot or on else "red"), q)
	elif on: c.draw_style_box(Ui.skin("sel"), Rect2(q.position - Vector2(0, 8), q.size + Vector2(0, 8)))
	elif hot: c.draw_rect(q, Color(1, 1, 1, .1))
	var up := -6.0 if on and not go else 0.0
	var ink := INK if on and not go else Color.WHITE if go else Color("dcc8cc")
	if slim:
		Art.fit(c, icon(id), Vector2(q.get_center().x, q.position.y + (36 if go else 26) + (-10.0 if on and not go else 0.0)), 48 if go else 40 if on else 36)
		c.draw_string(Ui.F9, Vector2(q.position.x, r.end.y - 13 - (10 if on and not go else 6 if go else 0)), name_(id), HORIZONTAL_ALIGNMENT_CENTER, q.size.x, 20, ink)
	else:
		var x := q.get_center().x - 20
		Art.fit(c, icon(id), Vector2(x - 8, q.get_center().y + up - 1), 42 if go else 36 if on else 32)
		c.draw_string(Ui.F9, Vector2(x + 18, Ui.base(q, 20) + up), name_(id), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ink)
	if badge:
		var b := Vector2(r.end.x - 15, r.position.y + (2 if go else 14) + sin(clock * 5) * 2)
		c.draw_circle(b, 12, INK)
		c.draw_circle(b, 9, Color("ffd23f"))
		c.draw_string(Ui.F9, b + Vector2(-20, 7), "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 20, INK)

# ---------- 가게 창 안에서 ----------
var ui: Ui
var on_ := ""
var clock := 0.0
static func lit(u: Ui) -> String: return "bag" if u.now == "gear" else ROOM.get(u.now, "")
static func put(u: Ui) -> void:
	var d := Dock.new()
	d.ui = u
	d.name = "dock"
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	u.add_child(d)
func _ready() -> void:
	on_ = lit(ui)
	resized.connect(build)
	build()
func build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var l := spots(size)
	for id in l:
		var b := Hall.plain(self, l[id].size)
		b.name = "tab_" + id
		b.position = l[id].position
		b.size = l[id].size
		b.draw.connect(func(): cell(b, id, Rect2(Vector2.ZERO, b.size), id == on_, b.is_hovered() and DisplayServer.is_touchscreen_available() == false or b.has_focus(), ui.v.badge(id), clock))
		b.pressed.connect(func(): go(id), CONNECT_DEFERRED)
	queue_redraw()
func go(id: String) -> void:
	if ui.shut or id == on_ and ui.now not in ["drops", "tower"]: return
	ui.note = ""
	ui.act.emit("go", id)
func step(n: int) -> void: # 게임패드의 어깨 단추로 옆 탭
	go(TABS[wrapi(TABS.find(on_) + n, 0, TABS.size())])
func _process(dt: float) -> void:
	clock += dt
	for b in get_children(): b.queue_redraw()
func _draw() -> void: back(self, size)
