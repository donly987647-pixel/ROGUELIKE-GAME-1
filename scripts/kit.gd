class_name Kit
extends RefCounted
# 메뉴 부품: 판, 제목판, 단추, 카드, 칩, 진행 지도, 3D 전시대
const INK := Color("17223d")
const NAVY := Color("1d2b4f")
const SLATE := Color("34467a")
const YEL := Color("ffc928")
const RED := Color("f03d30")
const PURPLE := Color("7440c8")
const SKY := Color("9fdcff")
static var font: Font = load("res://fonts/Jua.ttf")

static func art(id: String) -> Texture2D:
	return load("res://art/%s.svg" % id)

static func label(b: Control, t: String, z := 28, c := Color.WHITE, align := HORIZONTAL_ALIGNMENT_LEFT, wrap := true) -> Label:
	var l := Label.new()
	l.text = whole(t) if wrap else t
	l.horizontal_alignment = align
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL if wrap else Control.SIZE_FILL
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", z)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(l)
	return l

# 한글이 낱말 중간에서 줄바꿈되지 않게 글자 사이를 붙인다
static func whole(t: String) -> String:
	var o := ""
	for i in t.length():
		o += t[i]
		if i + 1 < t.length() and t[i] != " " and t[i] != "\n" and t[i + 1] != " " and t[i + 1] != "\n": o += "\u2060"
	return o

static func icon(b: Control, id: String, z: float) -> TextureRect:
	var i := TextureRect.new()
	i.texture = art(id)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.custom_minimum_size = Vector2(z, z)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(i)
	return i

static func line(b: Control, vertical := false, gap := 12) -> BoxContainer:
	var r := BoxContainer.new()
	r.vertical = vertical
	r.add_theme_constant_override("separation", gap)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(r)
	return r

static func flat(c: Color, r := 14, pad := 14, edge := Color.TRANSPARENT, low := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.set_content_margin_all(pad)
	s.border_width_bottom = low
	s.border_color = edge
	return s

# 체크무늬 띠를 두른 남색 판
static func board(to: Control, w: float) -> VBoxContainer:
	var p := PanelContainer.new()
	var s := flat(NAVY, 0, 0)
	s.corner_radius_bottom_left = 26
	s.corner_radius_bottom_right = 26
	s.shadow_color = Color(0, 0, 0, .35)
	s.shadow_size = 18
	p.add_theme_stylebox_override("panel", s)
	p.custom_minimum_size.x = w
	to.add_child(p)
	var o := line(p, true, 0)
	var strip := Control.new()
	strip.custom_minimum_size.y = 24
	strip.draw.connect(func():
		strip.draw_rect(Rect2(Vector2.ZERO, strip.size), Color.WHITE)
		for i in int(strip.size.x / 12) + 1: strip.draw_rect(Rect2(i * 12, 12 * (i % 2), 12, 12).intersection(Rect2(Vector2.ZERO, strip.size)), INK))
	o.add_child(strip)
	var m := MarginContainer.new()
	for k in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + k, 22)
	o.add_child(m)
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", 14)
	m.add_child(b)
	return b

# 기울어진 제목판
static func head(b: Control, t: String, c := YEL) -> Label:
	var p := PanelContainer.new()
	var s := flat(c, 6, 6)
	s.content_margin_left = 26
	s.content_margin_right = 30
	s.skew.x = .22
	p.add_theme_stylebox_override("panel", s)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_child(p)
	return label(p, t, 46, INK if c.get_luminance() > .45 else Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, false)

static func skin(q: Button, c: Color, r := 16) -> void:
	var low := c.darkened(.35)
	q.add_theme_stylebox_override("normal", flat(c, r, 14, low, 8))
	q.add_theme_stylebox_override("hover", flat(c.lightened(.08), r, 14, low, 8))
	q.add_theme_stylebox_override("pressed", flat(c.darkened(.12), r, 14, c.darkened(.12), 8))
	q.add_theme_stylebox_override("disabled", flat(Color("66718c"), r, 14, Color("4c566e"), 8))
	var foc := flat(Color.TRANSPARENT, r)
	foc.draw_center = false
	foc.set_border_width_all(4)
	foc.border_color = SKY
	q.add_theme_stylebox_override("focus", foc)

static func button(b: Control, t: String, c: Color, off: bool, z: int, h: int, ic := "") -> Button:
	var q := Button.new()
	q.text = t
	q.disabled = off
	q.custom_minimum_size.y = h
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	q.mouse_filter = Control.MOUSE_FILTER_PASS # 단추 위에서도 목록을 밀 수 있게
	q.add_theme_font_override("font", font)
	q.add_theme_font_size_override("font_size", z)
	var ink := INK if c.get_luminance() > .45 else Color.WHITE
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: q.add_theme_color_override(k, ink)
	q.add_theme_color_override("font_disabled_color", Color("e4e8f0"))
	skin(q, c)
	if ic != "":
		q.icon = art(ic)
		q.expand_icon = false
		q.add_theme_constant_override("icon_max_width", int(z * 1.4))
		q.add_theme_constant_override("h_separation", 10)
	b.add_child(q)
	return q

# 그림 카드. o: icon, col(그림 바탕), title, text, tag(오른쪽 위 표시), pips [지금, 최대], price, on(고름)
static func card(b: Control, o: Dictionary, upright: bool, off := false) -> Button:
	var wrap := PanelContainer.new()
	wrap.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrap.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_child(wrap)
	var q := Button.new()
	q.disabled = off
	q.mouse_filter = Control.MOUSE_FILTER_PASS
	q.set_meta("t", "%s%s" % [o.title, " 코인" if o.has("price") else ""]) # 글자가 자식에 있으므로 이름표를 남긴다
	skin(q, YEL if o.get("on", false) else Color("f4f7ff"))
	q.add_theme_stylebox_override("disabled", flat(Color("a9b3c9"), 16, 14, Color("7f8aa3"), 8))
	wrap.add_child(q)
	var m := MarginContainer.new()
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["left", "right", "top"]: m.add_theme_constant_override("margin_" + k, 14)
	m.add_theme_constant_override("margin_bottom", 22)
	wrap.add_child(m)
	var r := line(m, upright, 10 if upright else 18)
	if o.has("icon"):
		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", flat(o.col, 18, 10))
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		r.add_child(badge)
		icon(badge, o.icon, o.get("z", 76))
	var v := line(r, true, 3)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_EXPAND_FILL if upright else Control.SIZE_SHRINK_CENTER
	var top := line(v, upright, 4 if upright else 10)
	label(top, o.title, 31, INK)
	if o.get("tag", "") != "":
		var t := PanelContainer.new()
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ts := flat(o.get("tag_col", PURPLE), 8, 3)
		ts.content_margin_left = 10
		ts.content_margin_right = 10
		t.add_theme_stylebox_override("panel", ts)
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		t.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		top.add_child(t)
		label(t, o.tag, 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, false)
	label(v, o.text, 25, Color("3b4766"))
	if o.has("pips") or o.has("price"):
		var f := line(v, false, 10)
		if o.has("pips"): pips(f, o.pips[0], o.pips[1])
		if o.has("price"):
			icon(f, o.get("unit", "coin"), 30)
			label(f, o.price, 27, INK, HORIZONTAL_ALIGNMENT_LEFT, false)
	return q

# 단계 표시. 이번에 오를 칸은 주황 테두리
static func pips(b: Control, now: int, top: int) -> void:
	var c := Control.new()
	c.custom_minimum_size = Vector2(top * 32, 22)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		for i in top:
			var x := i * 32.0
			var ps := PackedVector2Array([Vector2(x + 5, 3), Vector2(x + 29, 3), Vector2(x + 24, 19), Vector2(x, 19)])
			c.draw_colored_polygon(ps, Color("2f9e4f") if i < now else Color("c3cbdc"))
			if i == now:
				ps.append(ps[0])
				c.draw_polyline(ps, Color("e08a00"), 4))
	b.add_child(c)

# 그림 + 숫자
static func chip(b: Control, ic: String, t: String) -> void:
	var p := PanelContainer.new()
	var s := flat(INK, 22, 5)
	s.content_margin_left = 12
	s.content_margin_right = 18
	p.add_theme_stylebox_override("panel", s)
	b.add_child(p)
	var r := line(p, false, 8)
	icon(r, ic, 34)
	label(r, t, 30, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, false)

# 시즌 지도: 아홉 경기와 대륙마다의 숙적
static func season(b: Control, stage: int) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = 58
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cols := [Color("2fb4e8"), Color("ee7a34"), Color("e0409a")]
	var crown := art("boss")
	c.draw.connect(func():
		var gap := (c.size.x - 60) / 8.0
		for i in 8: c.draw_line(Vector2(30 + i * gap, 29), Vector2(30 + (i + 1) * gap, 29), cols[int((i + 1) / 3.0)] if i < stage else SLATE, 8)
		for i in 9:
			var p := Vector2(30 + i * gap, 29)
			var col: Color = cols[int(i / 3.0)]
			if i == stage: c.draw_circle(p, 28, Color.WHITE)
			c.draw_circle(p, 23 if i % 3 == 2 or i == stage else 17, col if i <= stage else SLATE)
			if i % 3 == 2: c.draw_texture_rect(crown, Rect2(p - Vector2(16, 17), Vector2(32, 32)), false, Color(1, 1, 1, 1.0 if i <= stage else .45))
			elif i < stage: c.draw_polyline(PackedVector2Array([p + Vector2(-7, 0), p + Vector2(-2, 6), p + Vector2(8, -6)]), Color.WHITE, 5))
	b.add_child(c)

# 3D 전시대. xs: {kind, col, body, parts, x, y(받침 높이), s(크기), spin}
static func stage3d(b: Control, xs: Array, h: float, span: float) -> void:
	var c := SubViewportContainer.new()
	c.stretch = true
	c.custom_minimum_size.y = h
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(c)
	var v := SubViewport.new()
	v.own_world_3d = true
	v.transparent_bg = true
	v.msaa_3d = Viewport.MSAA_4X
	c.add_child(v)
	var cam := Camera3D.new()
	v.add_child(cam)
	cam.fov = 28
	var fit := func(): # 가로로 span만큼은 꼭 담는다
		var need := maxf(3.9, span * c.size.y / maxf(1, c.size.x))
		var d := need / 2 / tan(deg_to_rad(14))
		cam.look_at_from_position(Vector3(0, 1.25 + d * .26, d), Vector3(0, 1.25, 0))
	c.resized.connect(fit)
	for l in [[Vector3(-.8, .5, 0), 1.0], [Vector3(-.3, -1.2, 0), .45]]:
		var sun := DirectionalLight3D.new()
		sun.rotation = l[0]
		sun.light_energy = l[1]
		v.add_child(sun)
	for o in xs:
		var y: float = o.get("y", 0.0)
		var base := Mesher.new()
		base.fin = Vector2(.5, 0)
		base.tube(Vector3(0, -.35, 0), Vector3(0, y, 0), 1.85, 1.75, SLATE.lightened(.1), 28, o.get("top", SLATE.lightened(.25)))
		var bm := MeshInstance3D.new()
		bm.mesh = base.done()
		bm.position.x = o.x
		v.add_child(bm)
		var n := MeshInstance3D.new()
		n.mesh = Models.kart(o.kind, o.col, o.body, o.get("parts", {}))
		n.position = Vector3(o.x, y, 0)
		n.rotation.y = o.get("a", PI - .5)
		n.scale = Vector3.ONE * o.get("s", 1.0)
		v.add_child(n)
		if o.get("spin", false): n.create_tween().set_loops().tween_property(n, "rotation:y", TAU, 7.0).as_relative()

# 순위표 한 줄
static func rank(b: Control, i: int, col: Color, t: String, time: String, mine: bool) -> void:
	var p := PanelContainer.new()
	var s := flat(YEL if mine else SLATE.darkened(.25), 10, 5)
	s.content_margin_left = 14
	s.content_margin_right = 14
	p.add_theme_stylebox_override("panel", s)
	b.add_child(p)
	var r := line(p, false, 14)
	var ink := INK if mine else Color.WHITE
	label(r, str(i), 30, ink, HORIZONTAL_ALIGNMENT_CENTER, false).custom_minimum_size.x = 26
	var dot := Panel.new()
	dot.custom_minimum_size = Vector2(26, 26)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var ds := flat(col, 13, 0)
	ds.set_border_width_all(3)
	ds.border_color = Color.WHITE
	dot.add_theme_stylebox_override("panel", ds)
	r.add_child(dot)
	label(r, t, 28, ink)
	label(r, time, 28, ink, HORIZONTAL_ALIGNMENT_RIGHT, false)

static func logo(b: Control) -> void:
	var c := Control.new()
	c.custom_minimum_size.y = 190
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var t := "뱅글카트 런"
		var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 118).x
		c.draw_set_transform_matrix(Transform2D(Vector2(1, -.07), Vector2(-.16, 1), Vector2(c.size.x / 2 - w / 2 + 14, 142)))
		for i in 26: # 글자 밑 체크무늬 깃발
			for j in 2: c.draw_rect(Rect2(i * w / 26, 18 + j * 13, w / 26 + .5, 13), Color.WHITE if (i + j) % 2 else INK)
		c.draw_string_outline(font, Vector2(0, 8), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 118, 34, INK)
		c.draw_string_outline(font, Vector2.ZERO, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 118, 18, RED)
		c.draw_string(font, Vector2.ZERO, t, HORIZONTAL_ALIGNMENT_LEFT, -1, 118, YEL))
	b.add_child(c)
