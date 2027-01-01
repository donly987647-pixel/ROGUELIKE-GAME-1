class_name Ui
extends Control
# 메뉴 화면들. 고른 결과는 신호나 넘겨받은 함수로 알린다.
signal act(id: String, arg)
var v: Vault
var sfx: Sfx
var now := ""
var pad := false        # 게임패드로 고르는 중
var shut := false       # 막 열려서 아직 누를 수 없다
var bot := false
var tier := 1
var pick := -1          # 장비창에서 고른 아이템
var look := ""          # 장비창에서 고른 유물
var only := ""          # 부위 거르기
var tab := "gear"       # 도감 쪽
var back := Callable()
var job := "bag"        # 장비창의 쪽: bag 장비 관리, me 내 정보
var tall := false       # 세로 화면
var again := Callable() # 지금 화면을 다시 그린다 (화면을 돌렸을 때)
var note := ""          # 대장간 결과 한 줄
var note_col := Color.WHITE
const INK := Color("4a2036")   # 테두리와 짙은 글씨
const TXT := Color("5a2a44")   # 크림색 판 위의 글씨
const DIM := Color("9a7284")
const ROSE := Color("e8336a")  # 제목
const GOLD := Color("b87400")
const JADE := Color("0c8c7c")
const GOOD := Color("2a9440")
const BAD := Color("e0402c")
const CREAM := Color("fff6ea")

# 글꼴은 도트에 맞춰 10과 12의 배수로만 쓴다
static var F9: Font = load("res://fonts/Galmuri9.ttf")
static var F11: Font = load("res://fonts/Galmuri11.ttf")
static var B11: Font = load("res://fonts/Galmuri11-Bold.ttf")
static var BIG: Font = load("res://fonts/Heading.ttf") # 제목과 단추: 또렷한 고딕
static var LOGO: Font = load("res://fonts/Logo.ttf") # 게임 제목과 외침: 통통한 글씨
static func face(z: int) -> Font: return F9 if z in [10, 20] else F11 if z in [12, 24] else BIG # 도트 글꼴은 도트가 맞는 크기에서만
static func base(r: Rect2, z: int) -> float: # 칸 한가운데에 놓이는 글자의 밑줄. 테두리에 닿아 잘려 보이지 않게 직접 그리는 글은 모두 이것으로 놓는다
	return roundf(r.get_center().y + (9 if z == 20 else 11 if z == 24 else z * .39))
static func snap(z: int) -> int: return 20 if z <= 21 else 24 if z <= 28 else 36 if z <= 42 else 48 if z <= 54 else roundi(z / 12.0) * 12

static var arts := {}
static func art(n: String) -> Texture2D: # art/의 그림
	if not arts.has(n): arts[n] = load("res://art/%s.png" % n)
	return arts[n]
const CUT := {"panel": 24, "card": 24, "note": 24, "dark": 24, "glasscard": 24}
static func skin(n: String, pad := 0, tint := Color.WHITE) -> StyleBoxTexture: # 늘려 쓰는 틀
	var k := "%s%d%s" % [n, pad, tint.to_html()]
	if not arts.has(k):
		var s := StyleBoxTexture.new()
		s.texture = art(n)
		s.set_texture_margin_all(CUT.get(n, 18))
		s.set_content_margin_all(pad)
		s.modulate_color = tint
		arts[k] = s
	return arts[k]

# 설명에서 능력과 숫자를 색으로 칠한다
const TONE := [
	["대시 회복 속도", "0c8c9c"],
	["생명력|회복|일어선다", "1f9a3c"], ["공격력", "e0304c"], ["치명타 확률|치명타 피해|치명타", "d86a00"], ["모든 피해", "e0304c"], ["받는 피해|막아", "7a48d8"], ["방어력", "6a7090"],
	["스킬 피해|스킬|궁극기|재사용 시간|재사용 단축", "2a68e0"], ["공격 속도|이동 속도|대시 회복 속도|대시한|대시할|대시로|대시 횟수|대시를|대시", "0c8c9c"], ["골드 획득|골드|상점 가격", "b87400"], ["행운", "3a9a10"],
	["번개", "b88a00"], ["얼음 폭발|얼음|얼린다|얼리고|느리게|느려진다", "1a90d8"], ["불태운다|불길|태운다", "f0581c"], ["크림 유령|크림 물결|충격파|별똥별|블랙홀|분신|도넛 3개|사탕 4발|팝콘처럼|톡톡 폭탄|폭탄|꿀벌|젤리가|쫓아가|쏟아진|유도|화살 3발|바로 처치|폭발한다|폭발시킨다|폭발", "c02ac0"],
	["[+\\-]?\\d+(?:\\.\\d+)?(?:%|배|초|번째|번|명|장|발|개)?|절반", "e8451a"],
]
static var pens := []
static func paint(t: String) -> String:
	if pens.is_empty(): for o in TONE: pens.append([RegEx.create_from_string(o[0]), o[1]])
	var tone := []
	tone.resize(t.length())
	tone.fill("")
	for o in pens:
		for m in o[0].search_all(t):
			var free := true
			for i in range(m.get_start(), m.get_end()): free = free and tone[i] == ""
			if free: for i in range(m.get_start(), m.get_end()): tone[i] = o[1]
	var out := ""
	var on := ""
	for i in t.length():
		if tone[i] != on:
			if on: out += "[/color]"
			on = tone[i]
			if on: out += "[color=#%s]" % on
		out += t[i]
		if i + 1 < t.length() and t[i] not in [" ", "\n"] and t[i + 1] not in [" ", "\n"]: out += "\u2060"
	return out + ("[/color]" if on else "")

static func num(n) -> String:
	n = int(n)
	for u in [[10000000000000000, "경"], [1000000000000, "조"], [100000000, "억"]]: if n >= u[0]: return "%.1f%s" % [n / float(u[0]), u[1]]
	if n >= 1000000: return "%d만" % (n / 10000)
	var s := str(n)
	for i in range(s.length() - 3, 0, -3): s = s.insert(i, ",")
	return s

static func whole(t: String) -> String: # 한글이 낱말 가운데서 줄이 바뀌지 않게 글자를 붙인다
	var o := ""
	for i in t.length():
		o += t[i]
		if i + 1 < t.length() and t[i] not in [" ", "\n"] and t[i + 1] not in [" ", "\n"]: o += "\u2060"
	return o

func _ready() -> void:
	LOGO.fallbacks = [BIG, B11]
	BIG.fallbacks = [B11] # 화살표나 가운뎃점은 갈무리로
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t := Theme.new()
	t.default_font = F11
	t.default_font_size = 24
	var ring := box(Color.TRANSPARENT, 0, 0, Color("ffd21e"), 5) # 게임패드로 고른 단추의 테
	ring.set_expand_margin_all(5)
	t.set_stylebox("focus", "Button", ring)
	for k in ["grabber", "grabber_highlight", "grabber_pressed"]: t.set_stylebox(k, "VScrollBar", box(Color("ff8ab0"), 0, 0, INK, 3))
	var bg := box(Color("e8ccc4"), 0)
	bg.content_margin_left = 8
	bg.content_margin_right = 8
	t.set_stylebox("scroll", "VScrollBar", bg)
	theme = t

# ---------- 부품 ----------
static func box(c: Color, r := 0, pad := 0, edge := Color.TRANSPARENT, w := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.set_content_margin_all(pad)
	if edge.a > 0:
		s.border_color = edge
		s.set_border_width_all(w)
	return s
func label(to: Node, t: String, z := 24, c := TXT, al := HORIZONTAL_ALIGNMENT_LEFT, wrap := false) -> Label:
	var l := Label.new()
	z = snap(z)
	l.text = whole(t) if wrap else t
	l.add_theme_font_override("font", face(z))
	l.add_theme_font_size_override("font_size", z)
	l.add_theme_color_override("font_color", c)
	l.horizontal_alignment = al
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_constant_override("line_spacing", 5)
	to.add_child(l)
	return l
func rich(to: Node, t: String, z := 24, c := TXT, mid := true) -> RichTextLabel: # 능력과 숫자가 색으로 칠해진 설명
	var l := RichTextLabel.new()
	z = snap(z)
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("normal_font", face(z))
	l.add_theme_font_size_override("normal_font_size", z)
	l.add_theme_color_override("default_color", c)
	l.add_theme_constant_override("line_separation", 5)
	l.text = ("[center]%s[/center]" if mid else "%s") % paint(t)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	to.add_child(l)
	return l
static func tall_of(t: String, w: float, z: int, sep := 5) -> float: # 이 너비에 적으면 차지할 높이
	var f := face(z)
	var n := 1
	var x := 0.0
	for word in t.split(" "):
		var l := f.get_string_size(word + " ", HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
		if x > 0 and x + l > w:
			n += 1
			x = 0
		x += l
	return n * (f.get_height(z) + sep)
func title(to: Node, t: String, z := 40, c := ROSE, al := HORIZONTAL_ALIGNMENT_LEFT) -> Label: # 큰 글씨. 밝은 판 위에서는 진한 색만, 풍경이나 벽지 위에서는 흰 글씨에 얇은 테
	var l := label(to, t, maxi(z, 29), c, al)
	z = maxi(roundi(z * 1.12), 32)
	l.add_theme_font_override("font", BIG)
	l.add_theme_font_size_override("font_size", z)
	var p := to
	while p and p != self and not p.has_meta("light"): p = p.get_parent()
	if p and p != self: l.add_theme_color_override("font_color", c.darkened(clampf(c.get_luminance() - .12, 0, .45)))
	else: sticker(l, c, z)
	return l
static func sticker(l: Control, c: Color, z: int) -> void:
	var w := clampi(roundi(z * .2), 7, 12)
	l.add_theme_color_override("font_color", Color("fffaf0") if c in [ROSE, INK] else Color.from_hsv(c.h, minf(c.s, .3), 1.0))
	for k in ["font_outline_color", "font_shadow_color"]: l.add_theme_color_override(k, INK)
	for k in ["outline_size", "shadow_outline_size"]: l.add_theme_constant_override(k, w)
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", maxi(2, z / 16))
func col(to: Node, gap := 10) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(b)
	return b
func row(to: Node, gap := 10) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override("separation", gap)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(b)
	return b
func helper(to: Node, id: String) -> Button: # 물음표: 이 시설의 길잡이
	var was := again
	var b := button(to, "?", func(): Help.show(self, id, was), false, false, 36)
	b.custom_minimum_size = Vector2(56, 56)
	return b
func gap(to: Node, wide := true) -> void:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wide: c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else: c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	to.add_child(c)
# 하는 일마다 단추의 빛깔과 그림이 정해져 있다: [글의 시작, 빛깔, 그림]. 분홍은 앞으로 나아가는 일에만 쓴다
const ROLE := [[".*: 끔$", "gray", ""], [".*: .*", "btn", ""], ["강화|두드리기", "blue", "u_hammer"], ["합성|레어까지", "blue", "u_join"], ["팔기|장비 팔기|모두 팔기|판매", "gold", "u_gold"], ["다른 의뢰|다시 진열|다시 뽑기|옵션|바꾸기", "grape", "u_dice"],
	["자동 정리", "mint", "q_stash"], ["잠금|풀기", "gray", "u_lock"], ["닫기|돌아가기|취소|나가기|그만|건너뛰기|이대로", "gray", ""], ["사기|얻기", "gold", "u_gold"],
	["착용|꺼내 입기", "", "i_armor1"], ["특수 효과", "btn", "u_power"], ["가장 강하게", "btn", "u_up"], ["출발|오르기|들어가기", "", "q_gate"], ["보상 받기", "", "u_chest"], ["전리품 표", "btn", "u_boss"], ["케이크 탑", "btn", "u_tower"], ["상점", "btn", "u_shop"]]
static var roles := []
static func role(t: String) -> Array:
	if roles.is_empty(): for o in ROLE: roles.append([RegEx.create_from_string("^(?:%s)" % o[0]), o[1], o[2]])
	for o in roles: if o[0].search(t): return [o[1], o[2]]
	return ["", ""]
static var sheet_: Image
static func sign_(n: String) -> Texture2D: # 단추에 붙는 그림
	var k := "sign " + n
	if not arts.has(k):
		if sheet_ == null: # 도트가 흐려지지 않게 미리 키워 둔다
			sheet_ = Art.tex.get_image()
			if sheet_.is_compressed(): sheet_.decompress()
		var a: Array = Atlas.AT[n]
		var i := sheet_.get_region(Rect2i(a[0], a[1], a[2], a[3]))
		var z := 30.0 / maxi(a[2], a[3])
		i.resize(roundi(a[2] * z), roundi(a[3] * z), Image.INTERPOLATE_NEAREST)
		arts[k] = ImageTexture.create_from_image(i)
	return arts[k]
func dress(b: Button, k: String, pad_ := 14) -> void: # 단추의 빛깔
	b.set_meta("tone", k)
	for x in [["normal", ""], ["hover", "_h"], ["pressed", "_p"]]: b.add_theme_stylebox_override(x[0], skin(k + x[1], pad_))
	b.add_theme_stylebox_override("disabled", skin("btn_x", pad_))
	var dark: bool = k in ["red", "blue", "grape", "mint", "sel"]
	for x in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(x, Color.WHITE if dark else TXT)
	b.add_theme_color_override("font_outline_color", {"red": Color("a0184a"), "blue": Color("1c3c88"), "grape": Color("48288c"), "mint": Color("14584c"), "sel": Color("38183c")}.get(k, INK))
	b.add_theme_constant_override("outline_size", 6 if dark and not b.disabled else 0)
func tab_(b: Button, on: bool, pad_ := 14) -> Button: # 지금 펼친 쪽은 진한 자두색. 누르면 일이 벌어지는 분홍과 섞이지 않게
	dress(b, "sel" if on else "btn", pad_)
	return b
func button(to: Node, t: String, f: Callable, main := false, off := false, z := 24) -> Button:
	var b := Button.new()
	z = snap(z)
	b.text = t
	b.disabled = off
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 56)
	b.add_theme_font_override("font", BIG)
	b.add_theme_font_size_override("font_size", 21 if z <= 20 and not main else z if not main else maxi(roundi(z * 1.15), 28))
	var o := role(t)
	dress(b, o[0] if o[0] else "red" if main else "btn")
	if o[1]:
		b.icon = sign_(o[1])
		b.add_theme_constant_override("h_separation", 6)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if t == "" else HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_color_override("icon_disabled_color", Color(1, 1, 1, .4))
	b.add_theme_color_override("font_disabled_color", Color("a08c94"))
	b.set_meta("main", main)
	for x in [["button_down", .94, .05], ["button_up", 1.0, .16]]: b.connect(x[0], func(): # 누르면 눌리고 떼면 튀어 오른다
		b.pivot_offset = b.size / 2
		b.create_tween().tween_property(b, "scale", Vector2.ONE * x[1], x[2]).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	b.pressed.connect(func():
		sfx.play("tap")
		f.call(), CONNECT_DEFERRED) # 눌림 처리가 끝난 뒤에 화면을 바꾼다
	to.add_child(b)
	return b
func panel(to: Node, pad := 20, look := "card", tint := Color.WHITE) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", skin(look, pad, tint))
	if look != "tip": p.set_meta("light", true)
	to.add_child(p)
	return p
func rule(to: Node, w := 0.0) -> void: # 스프링클을 뿌린 줄
	var c := Control.new()
	c.custom_minimum_size = Vector2(w, 12)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var n := int(c.size.x / 24)
		for i in n: c.draw_rect(Rect2((c.size.x - n * 24) / 2 + i * 24 + 6, 4, 12, 4), [Color("ff8ab0"), Color("ffc850"), Color("7ad0f0"), Color("9ae07a")][i % 4]))
	to.add_child(c)
func flow(to: Node, gap_ := 8) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", gap_)
	f.add_theme_constant_override("v_separation", gap_)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(f)
	return f
func scroll(to: Node, zone: Control = null) -> ScrollContainer: # zone: 이 안 어디를 잡고 밀어도 넘어간다
	var s := ScrollContainer.new()
	s.scroll_deadzone = 99999 # 끄는 손짓은 drag_()가 맡는다. 상자나 단추를 잡고 밀어도 되게
	if zone: s.set_meta("zone", zone)
	s.follow_focus = true
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	to.add_child(s)
	edges(s)
	return s
func edges(s: ScrollContainer) -> void: # 더 있는 쪽 가장자리를 흐려서 글줄이 반으로 잘려 보이지 않게 한다
	var bar := s.get_v_scroll_bar()
	var veil := Control.new()
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(veil)
	var q: Node = s
	while q and q != self and not q.has_meta("light"): q = q.get_parent()
	var c := Color("fffaf0") if q and q != self else Color("6b3a5c")
	veil.draw.connect(func():
		var w := s.size.x - bar.size.x
		for e in [[bar.value, 0.0, 1.0], [bar.max_value - bar.page - bar.value, s.size.y, -1.0]]:
			var n := minf(1, e[0] / 30.0)
			if n > 0: for i in 8: veil.draw_rect(Rect2(-w, minf(e[1] + e[2] * i * 4, e[1] + e[2] * (i + 1) * 4), w, 4), Color(c, n * (1 - i / 8.0))))
	bar.value_changed.connect(func(_x): veil.queue_redraw())
	bar.changed.connect(veil.queue_redraw)

func guard() -> void: # 전투 중 두드리던 손이 단추를 잘못 누르지 않게 잠깐 막는다
	var g := Control.new()
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(g)
	shut = true
	var t := g.create_tween() # 화면이 먼저 닫히면 함께 사라진다
	t.tween_interval(.55)
	t.tween_callback(func():
		shut = false
		focus())
	t.tween_callback(g.queue_free)
const GHOST := ["gear", "wear", "codex", "board", "ranch", "dojo", "help", "drops", "guide"] # 닫을 때 스르르 사라지는 창
var page := ""          # 지금 창에서 펼쳐 둔 쪽
func turned(k: String) -> bool: # 같은 창에서 다른 쪽을 펼쳤나
	var was := page
	page = now + "/" + k
	return not bot and was.begins_with(now + "/") and was != page
func clear(next := "") -> void:
	if not bot and now in GHOST and now != next and next not in ["ask", "reroll", "fitting"] and not v.save.opt.low:
		var l := []
		for c in get_children(): if c.has_meta("sheet"): l.append(c)
		for c in l: remove_child(c)
		if l: Motion.ghost(self, l)
	if now != next: page = ""
	now = ""
	shut = false
	for c in get_children():
		remove_child(c)
		c.queue_free()
func picks() -> Array: return find_children("*", "Button", true, false).filter(func(b): return not b.disabled and b.is_visible_in_tree())
func focus(i := -1) -> void: # 게임패드: 고를 단추를 정한다
	if not pad or shut or now == "": return
	var l := picks()
	if l.is_empty(): return
	for b in l: b.focus_mode = Control.FOCUS_ALL
	if i < 0:
		var red := l.filter(func(b): return b.get_meta("main", false))
		l = red if red else l
	l[clampi(i, 0, l.size() - 1)].grab_focus()
func set_pad(on: bool) -> void:
	if pad == on: return
	pad = on
	if on: focus()
	elif get_viewport().gui_get_focus_owner(): get_viewport().gui_release_focus()
func cancel() -> void: # 게임패드의 뒤로 단추
	if shut: return
	for b in picks():
		if b.text in ["닫기", "돌아가기", "취소", "나가기", "계속하기", "지나간다"]:
			b.pressed.emit()
			return
func wall() -> Control: # 다 덮는 메뉴의 벽지: 천천히 흐르는 체크무늬
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.draw.connect(func():
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("6a3656"))
		for y in int(c.size.y / 60) + 1: for x in int(c.size.x / 60) + 1: if (x + y) % 2 == 0: c.draw_rect(Rect2(x * 60, y * 60, 60, 60), Color("733c5e"))
		for x in int(c.size.x / 60) + 1:
			c.draw_circle(Vector2(x * 60 + 30, 0), 30, Color("ff9ab8")) # 위에서 흘러내린 딸기 크림
			c.draw_rect(Rect2(x * 60 + 22, 0, 16, 34 + (x * 7 % 4) * 7), Color("ff9ab8"))
			c.draw_circle(Vector2(x * 60 + 30, 34 + (x * 7 % 4) * 7), 8, Color("ff9ab8")))
	return c
func arrive(m: Control) -> void: # 새 화면은 살짝 튀어 오르며 나타난다
	if bot: return
	m.pivot_offset = get_viewport_rect().size / 2
	m.scale = Vector2(.86, .86)
	m.modulate.a = 0
	var t := m.create_tween().set_parallel()
	t.tween_property(m, "scale", Vector2.ONE, .28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "modulate:a", 1.0, .1)
func screen(id: String, dim := .7) -> MarginContainer: # 화면 하나를 새로 깐다
	var new := now != id
	var aside := now in ["ask", "reroll", "fitting"] # 잠깐 물어본 뒤 돌아온 것이면 조용히
	var at := picks().find(get_viewport().gui_get_focus_owner()) if pad and now == id else -1
	clear(id)
	now = id
	focus.call_deferred(at)
	if id in Hud.FULL:
		add_child(wall())
		get_child(-1).set_meta("sheet", true)
	else:
		var r := ColorRect.new()
		r.color = Color(.24, .08, .2, dim)
		r.set_meta("sheet", true)
		r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if dim <= 0: r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(r)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["left", "right"]: m.add_theme_constant_override("margin_" + k, 36 if not tall else 12)
	for k in ["top", "bottom"]: m.add_theme_constant_override("margin_" + k, 22)
	m.set_meta("sheet", true)
	add_child(m)
	if aside and id in Hud.FULL: pass
	elif new and id in Hud.FULL: Motion.enter.call_deferred(self, m)
	elif new: arrive(m)
	return m
func center(id: String, w: float, dim := .72) -> VBoxContainer: # 가운데 판
	var m := screen(id, dim)
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	var p := panel(c, 36 if not tall else 28, "panel")
	p.custom_minimum_size.x = minf(w, get_viewport_rect().size.x - 24)
	return col(p, 14)
func money(to: Node, gold: int) -> void:
	var r := row(to, 8)
	r.add_child(Icon.make("u_gold", 34, Color.WHITE))
	var b := label(r, num(gold), 24, GOLD)
	if v.run or gold != v.save.gold: return
	if purse >= 0 and purse != gold: Motion.roll(self, b, purse, gold, func(n): return num(n), .8 if gold > purse else .4)
	purse = gold
	if coin_at != Vector2.INF: Motion.coins.call_deferred(self, coin_at, to)
	coin_at = Vector2.INF
var purse := -1.0       # 마지막으로 보여 준 골드
var coin_at := Vector2.INF # 금화가 날아오를 자리
func paid() -> void: coin_at = get_global_mouse_position()
func items_row(to: Node, l: Array, z := 62.0, top := 16) -> void: # 장비 묶음 보여주기
	var f := HFlowContainer.new()
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.add_theme_constant_override("h_separation", 8)
	f.add_theme_constant_override("v_separation", 8)
	to.add_child(f)
	l = l.duplicate()
	l.sort_custom(func(a, b): return a.r > b.r)
	for i in mini(top, l.size()): f.add_child(Cell.make(l[i], z))
	if l.size() > top: label(f, "외 %d개" % (l.size() - top), 22, DIM)

# ---------- 마을 ----------
func unfinished() -> void: # 던전에 두고 온 모험
	again = unfinished
	var c := center("unfinished", 600)
	title(c, "모험이 기다립니다", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var s := "%s %s" % [D.where(v.run), "보스 처치 후" if v.run.phase == "camp" else "보스" if v.run.room == D.rooms(v.run) else "%d번째 방" % (v.run.room + 1)]
	label(c, "%s, %s에서 멈췄습니다" % ["끝없는 탑" if v.run.deep else "난이도 %d" % v.run.tier, s], 24, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	button(c, "이어서 모험", func(): act.emit("resume", null), true, false, 36).custom_minimum_size.y = 78
	button(c, "포기하고 마을에 남기", func(): ask("이번 막에서 얻은 것을 잃습니다. 포기할까요?", "포기", func(): act.emit("quit", null), unfinished))
	guard()

func unlocked(l: Array) -> void: # 새 칭호
	again = func(): unlocked(l)
	var c := center("unlocked", 660)
	title(c, "새 칭호!", 60, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var f := flow(c, 18)
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	for id in l.slice(0, 6):
		var q := col(f, 4)
		q.custom_minimum_size.x = 170
		var ic := Icon.make(D.COSTUME[id].ic, 96, Color.WHITE, Color(1, .8, .4, .6))
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		q.add_child(ic)
		label(q, D.COSTUME[id].n, 24, ROSE, HORIZONTAL_ALIGNMENT_CENTER, true)
	label(c, "마을 명예의 전당에서 골라 쓸 수 있습니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	button(c, "닫기", func(): act.emit("close", null), true)
	guard()

# ---------- 펫 목장 ----------
var pal := "" # 보고 있는 펫
func creature(to: Node, id: String, z: float, live := true, got := true) -> Control: # 숨 쉬는 펫
	var c := Control.new()
	c.custom_minimum_size = Vector2(z, z)
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := {"t": 0.0}
	c.draw.connect(func():
		var up := absf(sin(s.t * 4)) * z * .05 if live and got else 0.0
		Art.put(c, "shade", Vector2(z / 2, z * .86), Vector2.ONE * z / 46, 0, Color(.3, .1, .3, .2))
		Art.put(c, "p_%s_%d" % [id, int(s.t * 4) % 2 if live else 0], Vector2(z / 2, z * .86 - up), Vector2.ONE * floorf(z / 30), 0, Color.WHITE if got else Icon.DARK))
	if live and got: c.create_tween().set_loops().tween_callback(func():
		s.t += .05
		c.queue_redraw()).set_delay(.05)
	to.add_child(c)
	return c
func ranch() -> void:
	again = ranch
	if not D.PET.has(pal): pal = v.save.pet if v.save.pet else D.PET.keys()[0]
	var keep := seen_at("pets")
	var m := screen("ranch", .6)
	var all := col(m, 10)
	var head := row(all, 14)
	title(head, "펫 목장  %d/%d" % [v.save.pets.size(), D.PET.size()], 36)
	gap(head)
	helper(head, "pet")
	button(head, "닫기", func(): act.emit("close", null)).custom_minimum_size.x = 110
	var r: BoxContainer = col(all, 12) if tall else row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var o: Dictionary = D.PET[pal]
	var got: bool = v.save.pets.has(pal)
	var lv: int = maxi(1, v.pet_level(pal))
	var lp := panel(r, 24)
	lp.custom_minimum_size = Vector2(0, 550) if tall else Vector2(430, 0) # 어느 펫을 골라도 칸의 크기와 자리가 그대로다
	var l := col(lp, 10)
	var pic := creature(l, pal, 150 if tall else 180, true, got)
	if turned(pal): Motion.pop(self, pic, 0, .5, .34)
	title(l, o.n if got else "???", 36, ROSE if got else DIM, HORIZONTAL_ALIGNMENT_CENTER)
	if got:
		label(l, "%s · 레벨 %d" % [D.RAR[o.r], lv], 24, D.RCOL[o.r], HORIZONTAL_ALIGNMENT_CENTER)
		var bar := Control.new()
		bar.custom_minimum_size = Vector2(340, 28)
		bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		bar.draw.connect(func():
			var xp: int = v.save.pets[pal]
			var top: bool = lv >= D.PET_XP.size()
			var u: float = 1.0 if top else float(xp - D.PET_XP[lv - 1]) / (D.PET_XP[lv] - D.PET_XP[lv - 1])
			bar.draw_rect(Rect2(0, 0, 340, 28), INK)
			bar.draw_rect(Rect2(4, 4, 332 * u, 20), Color("7ad86a"))
			bar.draw_string_outline(F9, Vector2(0, base(Rect2(0, 0, 340, 28), 20)), "다 자랐어요" if top else "%d / %d" % [xp - D.PET_XP[lv - 1], D.PET_XP[lv] - D.PET_XP[lv - 1]], HORIZONTAL_ALIGNMENT_CENTER, 340, 20, 6, INK)
			bar.draw_string(F9, Vector2(0, base(Rect2(0, 0, 340, 28), 20)), "다 자랐어요" if top else "%d / %d" % [xp - D.PET_XP[lv - 1], D.PET_XP[lv] - D.PET_XP[lv - 1]], HORIZONTAL_ALIGNMENT_CENTER, 340, 20, Color.WHITE))
		l.add_child(bar)
		var w := col(scroll(l, lp), 8) # 긴 설명은 이 안에서만 늘어난다
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rich(w, D.pet_say(pal, lv))
		if lv < D.PET_XP.size(): rich(w, "다음 레벨: " + D.pet_say(pal, lv + 1), 20, DIM)
		var on: bool = v.save.pet == pal
		button(l, "쉬게 하기" if on else "함께 가기", func():
			v.bring(pal)
			sfx.play("relic")
			act.emit("hatched", null)
			ranch(), not on)
	else: label(l, "알에서 태어나기를 기다리고 있어요" if o.r < 4 else "아주 드물게 알에서 태어나거나, 숨은 보스를 물리치면 따라옵니다", 24, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var side := col(r, 12)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var ep := panel(side, 14, "card", Color("fff4d0") if v.save.egg else Color.WHITE)
	var er := row(ep, 14)
	er.add_child(Icon.make("egg0", 64, Color.WHITE if v.save.egg else Icon.DARK))
	var et := col(er, 2)
	et.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	et.alignment = BoxContainer.ALIGNMENT_CENTER
	label(et, "가진 알 %d개" % v.save.egg, 24, GOLD if v.save.egg else DIM)
	label(et, "같은 펫이 또 태어나면 레벨이 1 오릅니다", 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	button(er, "깨우기", func():
		var h := v.hatch()
		if h: hatching(h), v.save.egg == 1, v.save.egg < 1).custom_minimum_size = Vector2(110, 60)
	if v.save.egg > 1: button(er, "모두 깨우기", func(): litter(v.hatch_all()), true).custom_minimum_size = Vector2(160, 60)
	var pn := panel(side, 18)
	pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var ps := scroll(pn)
	ps.name = "pets"
	(func(): if is_instance_valid(ps): ps.set_v_scroll(keep)).call_deferred()
	var f := flow(ps, 10)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id in D.PET:
		var has_: bool = v.save.pets.has(id)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.custom_minimum_size = Vector2(144, 172)
		b.draw.connect(func():
			Cell.frame(b, Rect2(0, 0, 144, 172), D.RCOL[D.PET[id].r], D.PET[id].r, has_)
			b.draw_string(B11, Vector2(0, 160), "???" if not has_ else "함께" if v.save.pet == id else "레벨 %d" % v.pet_level(id), HORIZONTAL_ALIGNMENT_CENTER, 144, 24, DIM if not has_ else GOOD if v.save.pet == id else TXT)
			if id == pal: b.draw_rect(Rect2(2, 2, 140, 168), Color("ff4a78"), false, 5))
		b.pressed.connect(func():
			pal = id
			sfx.play("tap")
			ranch(), CONNECT_DEFERRED)
		f.add_child(b)
		creature(b, id, 116, false, has_).position = Vector2(14, 14)
func litter(l: Array) -> void: # 한꺼번에 깨운 알들
	if l.is_empty(): return
	for o in l:
		o.k = "pet"
		o.r = D.PET[o.id].r
	pal = l[-1].id
	again = ranch
	screen("litter", .6)
	var g := Gacha.new(self, "pet")
	g.close = ranch
	add_child(g)
	g.play(l)
func gacha(from := Callable()) -> void: # 두근두근 뽑기방
	if from.is_valid(): gone = from
	elif now != "gacha": gone = func(): act.emit("close", null)
	again = gacha
	var old := find_child("gacha", false, false)
	var kind: String = old.kind if old else "relic" if v.run else "gear"
	if old and old.st != "idle": return
	screen("gacha")
	var g := Gacha.new(self, kind)
	g.name = "gacha"
	g.close = func(): gone.call()
	add_child(g)
var gone := Callable()
func forge(it: Dictionary) -> void: # 강화 창
	v.lift(it)
	var f := Forge.new(self, it.id)
	f.name = "forge"
	f.close = func():
		if v.find(it.id).is_empty(): pick = -1
		redo()
	add_child(f)
func tale(f: Callable) -> void: # 시작 이야기
	again = Callable()
	screen("story", 1.0)
	add_child(Story.new(self, f))
func hatching(o: Dictionary) -> void: # 알이 흔들리다 깨지고 펫이 튀어나온다
	again = func(): hatching(o)
	pal = o.id
	var c := center("hatch", 620)
	var t0 := title(c, "알이 움직인다...", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var p := Control.new()
	p.custom_minimum_size = Vector2(560, 300)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(p)
	var s := {"t": 0.0}
	var tone: Color = D.RCOL[D.PET[o.id].r]
	p.draw.connect(func():
		var t: float = s.t
		var q := Vector2(280, 250)
		Art.put(p, "shade", q, Vector2(7, 5), 0, Color(.3, .1, .3, .25))
		if t < 1.7:
			var k := fmod(t, .6)
			var w := sin(t * 50) * .16 * float(k > .25) * (.5 + t)
			Art.put(p, "egg1" if t > 1.1 else "egg0", q - Vector2(0, 66), Vector2.ONE * 7, w)
			return
		var u := minf(1, (t - 1.7) * 2.4)
		for i in 14: p.draw_colored_polygon(PackedVector2Array([q - Vector2(0, 80), q - Vector2(0, 80) + Vector2.from_angle(i * TAU / 14 + t * .3) * 260 * u, q - Vector2(0, 80) + Vector2.from_angle(i * TAU / 14 + .2 + t * .3) * 260 * u]), Color(tone.lightened(.5), .35))
		Art.put(p, "p_%s_%d" % [o.id, int(t * 5) % 2], q - Vector2(0, sin(u * PI) * 70 + absf(sin(t * 4)) * 8 * u), Vector2.ONE * (3 + 5 * u))
		if u < 1: p.draw_rect(Rect2(0, 0, 560, 300), Color(1, 1, 1, 1 - u)))
	var b := col(c, 10)
	b.modulate.a = 0
	label(b, "%s · 레벨 %d" % [D.RAR[D.PET[o.id].r], o.lv], 24, tone, HORIZONTAL_ALIGNMENT_CENTER)
	rich(b, D.pet_say(o.id, o.lv) if o.new else "또 만났네요! 다 자란 친구라 대신 %s 골드를 얻었습니다" % num(o.gold) if o.has("gold") else "또 만났네요! 레벨 %d → %d" % [o.was, o.lv])
	button(b, "좋아요", func():
		act.emit("hatched", null)
		ranch(), true)
	var w := p.create_tween().set_loops()
	w.tween_callback(func():
		var was: float = s.t
		s.t += .04
		if was < 1.1 and s.t >= 1.1: sfx.play("hit", .7)
		if was < 1.7 and s.t >= 1.7:
			sfx.play("legend" if D.PET[o.id].r else "unique")
			t0.text = D.PET[o.id].n
			b.create_tween().tween_property(b, "modulate:a", 1.0, .3)
		p.queue_redraw()).set_delay(.04)
	guard()

func hunt() -> void: # 난이도 고르기
	tier = clampi(tier, 1, v.save.tier)
	again = hunt
	var c := center("hunt", 1160)
	var r := row(c, 12)
	button(r, "◀", func():
		tier -= 1
		hunt(), false, tier <= 1).custom_minimum_size.x = 70
	var t := title(r, "던전 난이도 %d" % tier, 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, "▶", func():
		tier += 1
		hunt(), false, tier >= v.save.tier).custom_minimum_size.x = 70
	helper(r, "gate")
	var who: String = v.save.aim if v.save.aim else v.wanted()
	var aim := ("노리는 보스: %s" if who == v.save.aim else "오늘의 수배범: %s. 잡으면 특별 상자!") % D.BOSS_KO.get(who, "")
	if who and not tall: label(c, aim, 22, Color("c8501c"), HORIZONTAL_ALIGNMENT_CENTER) # 넓은 화면은 높이가 모자라 한 줄로
	elif tier >= v.save.tier: label(c, "이 난이도의 3막까지 깨면 다음 난이도가 열립니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	var g := GridContainer.new()
	g.columns = 1 if tall else 2
	g.add_theme_constant_override("h_separation", 50)
	c.add_child(g)
	for x in [["적 생명력", times(D.tier_hp(tier))], ["적 공격력", times(D.tier_dmg(tier))], ["장비 레벨", "%d ~ %d" % [D.ilv(tier, 0), D.ilv(tier, 2)]], ["좋은 장비 행운", "×%.2f" % D.leg_mul(tier)]]:
		var q := row(g)
		q.custom_minimum_size.x = 420 if not tall else 620
		label(q, x[0], 22, DIM)
		gap(q)
		label(q, x[1], 24)
	var on := D.TIER_RULE.values().filter(func(x): return tier >= D.TIER_RULE.find_key(x))
	if tier >= D.DEEP_TIER: on.append("고난도 전용 장비가 나온다")
	var rs := shelf(c, 1 if tall else mini(3, maxi(1, on.size())))
	rs.add_theme_constant_override("h_separation", 40)
	rs.add_theme_constant_override("v_separation", 4)
	on.reverse() # 새로 붙은 것부터 여섯 줄까지. 모두는 물음표에 있다
	for i in mini(on.size(), 6 if on.size() <= 6 else 5): label(rs, "·  " + on[i], 21, BAD)
	if on.size() > 6: label(rs, "·  그 밖에 %d가지 (물음표에서 보기)" % (on.size() - 5), 21, DIM)
	armory(c, hunt)
	if who and tall: # 노리는 보스나 오늘의 수배범
		var wp := row(panel(c, 10, "card", Color("fff0c0")), 12)
		var wf := Control.new()
		wf.custom_minimum_size = Vector2(56, 52)
		wf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wf.draw.connect(func(): Hall.face(wf, who, Vector2(28, 26), 54))
		wp.add_child(wf)
		label(wp, aim, 24, Color("c8501c")).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var mb := row(c)
	button(mb, "전리품 표 · 보스 노리기", func(): Hall.drops(self, hunt), false, false, 24).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(mb, "케이크 탑  최고 %d층" % v.record() if v.tower_open() else "케이크 탑: 3막을 깨면", tower, false, not v.tower_open(), 24).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var b := row(c) if tall else mb # 넓은 화면은 한 줄에: 난이도가 높아도 출발 단추가 밀려나지 않는다
	button(b, "돌아가기", func(): act.emit("close", null)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(b, "출발", func(): act.emit("begin", tier), true).size_flags_horizontal = Control.SIZE_EXPAND_FILL

static func times(x: float) -> String: return "×%.1f" % x if x < 1000 else "×" + num(x)

func armory(c: Node, back_: Callable) -> void: # 이번 모험에 들고 갈 무기 종류: 숙련과 쉰 기운을 보고 돌려 쓰게 한다
	label(c, "무기 종류를 고르고, 들고 갈 무기를 고르세요. 모험 중에는 다른 종류로 바꿀 수 없습니다", 20, Color("b04a10"), HORIZONTAL_ALIGNMENT_CENTER, true)
	var both: BoxContainer = col(c, 10) if tall else row(c, 14)
	var r := row(both, 8 if tall else 5)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	var mine: String = v.at("weapon").get("kind", "")
	for k in D.KINDS:
		var it := v.at("weapon") if k == mine else v.arms(k)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(122 if tall else 104, 164)
		var fresh := v.rested(k)
		b.draw.connect(func():
			var z := b.size
			Cell.frame(b, Rect2(Vector2.ZERO, z), D.tint(it) if it else Color("b8a0a8"), it.r if it else 0, true)
			Art.fit(b, Icon.of(it) if it else "i_%s0" % k, Vector2(z.x / 2, 42), 62)
			b.draw_string(F9, Vector2(0, 94), D.KIND_KO[k] if it else D.KIND_KO[k] + " 빌림", HORIZONTAL_ALIGNMENT_CENTER, z.x, 20, ROSE if k == mine else TXT)
			b.draw_string(F9, Vector2(0, 117), "숙련 %d" % v.master(k), HORIZONTAL_ALIGNMENT_CENTER, z.x, 20, Color("2a68c0"))
			var left := D.mastery_left(int(v.save.skilled.get(k, 0)))
			b.draw_rect(Rect2(14, 122, z.x - 28, 8), INK)
			b.draw_rect(Rect2(16, 124, (z.x - 32) * minf(1, left[0] / float(left[1])), 4), Color("58b0ff"))
			if fresh: # 쉬는 동안 쌓인 기운
				b.draw_rect(Rect2(6, z.y - 31, z.x - 12, 25), Color("2a9a48"))
				b.draw_string(F9, Vector2(0, z.y - 12), ("푹 쉼 " if fresh < 3 else "") + "★".repeat(fresh), HORIZONTAL_ALIGNMENT_CENTER, z.x, 20, Color("fff6c0"))
			if v.save.won.has(k) and tier in v.save.won[k].t: Art.fit(b, "u_medal", Vector2(z.x - 18, 20), 28) # 이 난이도를 이 무기로 깼다
			if k == mine: b.draw_rect(Rect2(Vector2(2, 2), z - Vector2(4, 4)), Color("ff4a78"), false, 5))
		b.pressed.connect(func():
			v.arm(k)
			sfx.play("pick")
			act.emit("wear", null)
			back_.call(), CONNECT_DEFERRED)
		r.add_child(b)
	# 고른 종류로 가진 무기 모두. 누르면 바로 손에 든다
	var its := v.armed(mine)
	var held := v.at("weapon")
	var pn := panel(both, 8, "card", Color("fff0dc"))
	pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sc := scroll(pn, pn)
	sc.custom_minimum_size.y = 148 if not tall or its.size() > 7 else 74
	var f := flow(sc, 6)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var kit := v.kit()
	var pw := v.force(v.stats())
	for it in its:
		var cell := Cell.make(it, 71)
		cell.sel = it.id == held.get("id", -1)
		cell.on = cell.sel
		cell.gain = 0 if cell.sel else maxi(0, v.force(v.stats(it, kit)) - pw)
		cell.pressed.connect(func():
			v.bear(it.id)
			sfx.play("pick")
			act.emit("wear", null)
			back_.call(), CONNECT_DEFERRED)
		f.add_child(cell)
	if held:
		var h := row(c, 8)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		seal(h, held)
		label(h, "%s%s" % [held.n, " +%d" % held.plus if held.plus else ""], 24, D.tint(held).darkened(.25))
		label(h, "공격력 %s" % num(given(held).get("atk", 0)), 24, Color(HUE.atk))
		if not tall: label(h, "내 전투력 %s" % num(pw), 24, DIM)
		if held.u and not D.UNIQ[held.u].has("set"): rich(c, D.UNIQ[held.u].d, 20)
	var n := v.rested(mine)
	if n: label(c, "푹 쉰 %s: 이번 모험 동안 %s" % [D.KIND_KO[mine], rest_text(n)], 20, GOOD, HORIZONTAL_ALIGNMENT_CENTER, true)
func tower() -> void: # 끝없는 탑: 어디서 시작할지 고른다
	tier = clampi(tier, 1, v.save.tier)
	again = tower
	var c := center("tower", 1160)
	if tall:
		var h := row(c, 16)
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(Icon.make("u_tower", 72, Color.WHITE))
		title(h, "끝없는 케이크 탑")
		helper(h, "tower")
	var r := row(c, 14)
	button(r, "◀", func():
		tier -= 1
		tower(), false, tier <= 1).custom_minimum_size.x = 70
	title(r, ("시작 난이도 %d" if tall else "끝없는 케이크 탑 · 난이도 %d") % tier, 36, ROSE, HORIZONTAL_ALIGNMENT_CENTER).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, "▶", func():
		tier += 1
		tower(), false, tier >= v.save.tier).custom_minimum_size.x = 70
	if not tall: helper(r, "tower")
	armory(c, tower)
	line(c, "이 난이도 최고 기록", "%d층" % int(v.save.deep.get(str(tier), 0)), GOLD, 24)
	rule(c)
	var tips := shelf(c, 1 if tall else 2)
	tips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for t in ["한 층은 방 2개와 보스 하나입니다. 끝은 없습니다.", "층이 오를수록 적은 강해지고 장비 레벨도 올라갑니다.", "보스를 잡을 때마다 전리품이 확정되고, 그때 마을로 돌아올 수 있습니다.", "새 기록이 %d층, %d층, %d층…에 닿으면 전설 이상 장비를 하나 받습니다." % [D.DEEP_GIFT, D.DEEP_GIFT * 2, D.DEEP_GIFT * 3]]: rich(tips, "·  " + t, 20, TXT, false)
	var b := row(c)
	button(b, "돌아가기", hunt).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(b, "오르기", func(): act.emit("climb", tier), true).size_flags_horizontal = Control.SIZE_EXPAND_FILL

# ---------- 의뢰 게시판 ----------
var prize := {}         # 방금 받은 보상
var new_note := -1      # 막 새로 붙은 쪽지
func board() -> void:
	again = board
	var m := screen("board")
	var all := col(m, 12)
	var head := row(all, 14)
	title(head, "의뢰 게시판", 36)
	gap(head)
	helper(head, "board")
	money(panel(head, 12, "card"), v.save.gold)
	button(head, "닫기", func():
		prize = {}
		act.emit("close", null)).custom_minimum_size.x = 110
	var l := v.board()
	var arriving := page == "" # 막 열었다: 막대가 차오른다
	page = "board/"
	var wood := panel(all, 22, "card", Color("c08450")) # 코르크 판에 쪽지를 붙인다
	wood.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wood.draw.connect(func():
		for i in 90: wood.draw_rect(Rect2(18 + fmod(i * 97.3, maxf(1, wood.size.x - 40)), 18 + fmod(i * 61.7, maxf(1, wood.size.y - 40)), 6, 3), Color(.36, .18, .1, .28)))
	var r: BoxContainer = col(wood, 16) if tall else row(wood, 16)
	for i in l.size():
		var q: Dictionary = l[i]
		var o: Dictionary = D.QUEST[q.q]
		var n := v.progress(q)
		var done: bool = n >= q.n
		var p := panel(r, 22, "note", Color("ffe68a") if done else [Color("fff6dc"), Color("e4f6e6"), Color("e2effc")][i % 3])
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
		p.draw.connect(func(): # 누름못
			p.draw_circle(Vector2(p.size.x / 2 + 2, 12), 10, Color(0, 0, 0, .25))
			p.draw_circle(Vector2(p.size.x / 2, 8), 10, INK)
			p.draw_circle(Vector2(p.size.x / 2, 8), 7, [Color("f05a70"), Color("3cb06a"), Color("3c88e0")][i % 3])
			p.draw_circle(Vector2(p.size.x / 2 - 2, 6), 2, Color.WHITE))
		var d := col(p, 12)
		d.alignment = BoxContainer.ALIGNMENT_CENTER
		var top: BoxContainer = row(d, 16) if tall else col(d, 8)
		var ic := Icon.make(o.ic, 84 if tall else 108, Color.WHITE, Color(1, .7, .2, .6) if done else Color(0, 0, 0, 0))
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(ic)
		var tx := col(top, 4)
		tx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tx.alignment = BoxContainer.ALIGNMENT_CENTER
		title(tx, o.n, 28, Color("5a2c1c"), HORIZONTAL_ALIGNMENT_LEFT if tall else HORIZONTAL_ALIGNMENT_CENTER)
		rich(tx, o.d % q.n, 24, TXT, not tall)
		if new_note == i: Motion.pin_note(self, p)
		var fill := [1.0]
		var bar := Control.new() # 얼마나 했는지
		bar.custom_minimum_size = Vector2(0, 36)
		bar.draw.connect(func():
			var z := Rect2(Vector2.ZERO, bar.size)
			bar.draw_rect(z, INK)
			bar.draw_rect(z.grow(-4), Color("fffaf0"))
			bar.draw_rect(Rect2(4, 4, (z.size.x - 8) * minf(1, n / float(q.n)) * fill[0], z.size.y - 8), Color("6acb70") if done else Color("ffc04a"))
			bar.draw_string(F9, Vector2(0, base(z, 20)), "완료!" if done else "%d / %d" % [n, q.n], HORIZONTAL_ALIGNMENT_CENTER, z.size.x, 20, INK))
		d.add_child(bar)
		if arriving and n and not bot:
			fill[0] = 0.0
			Motion.play(bar, .3 + i * .1, .6, func(k):
				fill[0] = Motion.soft(k)
				bar.queue_redraw())
		if done: Motion.beat(self, ic, 1.2, .5)
		var low: BoxContainer = row(d, 10) if tall else col(d, 10)
		var w := row(low, 6)
		w.alignment = BoxContainer.ALIGNMENT_BEGIN if tall else BoxContainer.ALIGNMENT_CENTER
		label(w, "보상", 20, DIM)
		for k in [["u_gold", q.gold, GOLD], ["u_xp", q.xp, Color("2a68e0")]]:
			w.add_child(Icon.make(k[0], 34, Color.WHITE))
			label(w, num(k[1]), 24, k[2])
		if tall: gap(low)
		var go: Button
		if done: go = button(low, "보상 받기", func():
			var won := v.claim(i) # 먼저 챙기고 나서 보여 준다
			if won.is_empty(): return
			sfx.play("unique" if won.has("item") else "secure")
			paid()
			Motion.drop_note(self, p, func():
				prize = won
				new_note = i
				board()
				new_note = -1), true)
		else: go = button(low, "다른 의뢰  %s 골드" % Stall.short(v.swap_cost()), func():
			if not v.swap_quest(i):
				board()
				return
			sfx.play("swing", 1.3)
			Motion.drop_note(self, p, func():
				new_note = i
				board()
				new_note = -1), false, v.save.gold < v.swap_cost(), 20)
		if tall: go.custom_minimum_size.x = 250
	var f := panel(all, 16, "card") # 도장 판: 다섯째 칸이 선물 상자
	var fr: BoxContainer = row(f, 18) if not tall else col(f, 8)
	fr.alignment = BoxContainer.ALIGNMENT_CENTER
	var sr := row(fr, 8)
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in D.STAMPS:
		var s := Control.new()
		s.custom_minimum_size = Vector2(60, 60)
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.draw.connect(func():
			s.draw_style_box(box(Color("fff0c0") if i == D.STAMPS - 1 else Color("f4e4d8"), 0, 8, Color("d8a858"), 3), Rect2(0, 0, 60, 60))
			if i == D.STAMPS - 1: Art.fit(s, "u_chest", Vector2(30, 30), 44)
			elif i >= v.save.stamps: s.draw_string(F11, Vector2(0, 41), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 60, 24, Color("c8a890"))
			if i < v.save.stamps: Art.fit(s, "u_stamp", Vector2(30, 30), 50))
		sr.add_child(s)
		if new_note >= 0 and prize and i == (v.save.stamps - 1 if v.save.stamps else D.STAMPS - 1): Motion.stamp(self, s, .45)
	if prize:
		label(fr, "받았습니다! 골드 %s · 경험 %d%s" % [num(prize.gold), prize.xp, " · 레벨이 올랐습니다!" if prize.get("level") else ""], 20, GOOD, HORIZONTAL_ALIGNMENT_CENTER, tall)
		if prize.has("item"):
			var pr := row(fr, 8)
			pr.alignment = BoxContainer.ALIGNMENT_CENTER
			pr.add_child(Cell.make(prize.item, 60))
			if new_note >= 0: Motion.pop(self, pr.get_child(-1), .6, .1, .5)
			label(pr, "특별 상자: %s" % prize.item.n, 20, D.tint(prize.item).darkened(.15))
	else: label(fr, "의뢰를 끝낼 때마다 도장 하나. %d개를 모으면 보스급 장비가 든 상자를 받습니다" % D.STAMPS, 20, TXT, HORIZONTAL_ALIGNMENT_CENTER, tall)

func guide() -> void: # 마을 지도: 고르면 바로 들어간다
	again = guide
	var c := center("guide", 660 if tall else 1120)
	var hd := row(c, 12)
	title(hd, "마을 지도", 42)
	gap(hd)
	helper(hd, "town")
	var top := col(c)
	var g := shelf(c, 1 if tall else 3)
	for id in Arena.PLACES:
		var o: Dictionary = Arena.PLACES[id]
		var b := button(top if id == "gate" else g, "", func(): act.emit("go", id), id == "gate")
		b.custom_minimum_size = Vector2(0, 78 if tall else 88)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.draw.connect(func():
			var lit: bool = id == "gate"
			if tall or lit: Art.fit(b, o.i, Vector2(46, b.size.y / 2 - 3), 52)
			else: Art.fit(b, o.i, Vector2(38, b.size.y / 2 - 3), 44)
			var x0 := 0.0 if tall or lit else 58.0
			b.draw_string(B11, Vector2(x0, b.size.y / 2 - 4), o.n + ("  !" if v.badge(id) else ""), HORIZONTAL_ALIGNMENT_CENTER, b.size.x - x0 - (8 if x0 else 0), 24, Color.WHITE if lit else ROSE if v.badge(id) else TXT)
			b.draw_string(F9, Vector2(x0, b.size.y / 2 + 21), o.d, HORIZONTAL_ALIGNMENT_CENTER, b.size.x - x0 - (8 if x0 else 0), 20, CREAM if lit else DIM))
	button(c, "닫기", func(): act.emit("close", null))

# ---------- 첫 화면 ----------
func intro() -> void:
	again = intro
	var m := screen("intro", 0)
	var c := Opening.make(self)
	add_child(c)
	move_child(c, 0)
	var b := col(m, 12)
	b.alignment = BoxContainer.ALIGNMENT_END
	if tall: m.add_theme_constant_override("margin_bottom", 36 if v.had else 130)
	else: m.add_theme_constant_override("margin_bottom", 44)
	if v.had and tall: passport(b)
	elif v.had:
		var side := VBoxContainer.new()
		side.position = Vector2(20, 18)
		side.custom_minimum_size.x = 324
		side.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(side)
		passport(side)
		Motion.slide(self, side, Vector2(-380, 0), .1, .45)
	var to: BoxContainer = b if tall else row(b, 14) # 가로에서는 성이 보이게 한 줄로
	to.alignment = BoxContainer.ALIGNMENT_CENTER if not tall else BoxContainer.ALIGNMENT_END
	if not tall and v.had: b.move_child(to, 0)
	var add := func(x: String, f: Callable, main: bool, off: bool, z: int, w: float) -> Button:
		var o := button(to, x, f, main, off, z)
		o.custom_minimum_size = Vector2(w if tall else w * .72, 72)
		if main and not off: # 첫 화면의 큰 단추는 분홍 대신 귤빛
			for k in ["normal", "hover", "pressed"]: o.add_theme_stylebox_override(k, skin("sun" + {"normal": "", "hover": "_h", "pressed": "_p"}[k], 14))
			o.add_theme_color_override("font_outline_color", Color("8a4010"))
		o.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		return o
	var has_: bool = v.had
	add.call("이어하기", func(): act.emit("enter", null), true, not has_, 36, 400.0)
	add.call("새로하기", func():
		if has_: ask("처음부터 새로 시작할까요? 지금 기록은 따로 보관되고, 첫 화면의 '이전 기록'으로 되돌릴 수 있습니다.", "새로하기", func(): act.emit("fresh", null), intro)
		else: act.emit("fresh", null), not has_, false, 36, 400.0)
	var r := row(b, 12) if tall else to
	if tall and has_: to.get_child(-2).reparent(r) # 세로에서는 내 정보가 들어갈 자리를 위해 한 줄로 모은다
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	button(r, "설정", func(): options(intro)).custom_minimum_size = Vector2(194, 54 if tall else 72)
	if v.has_old(): button(r, "이전 기록", func(): ask("보관해 둔 이전 기록으로 바꿀까요? 지금 기록은 대신 보관됩니다.", "바꾸기", func(): act.emit("swap", null), intro)).custom_minimum_size = Vector2(194, 54 if tall else 72)
func passport(to: Node) -> void: # 첫 화면의 내 용사: 레벨, 전투력, 입은 장비, 능력치
	var st := v.stats()
	var p := panel(to, 14, "card")
	p.name = "passport"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var all := col(p, 7)
	var top: BoxContainer = row(all, 16) if tall else all
	var who := col(top, 5)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := row(who, 8)
	label(h, "Lv.%d" % v.save.level, 24, Color("2a68e0")).add_theme_font_override("font", B11)
	label(h, D.COSTUME[v.save.costume].n, 20, Color("b07010")).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title(who, "전투력 %s" % num(v.force(st)), 29, ROSE)
	var need := D.xp_need(v.save.level)
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(0, 24)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func(): Hall.u_bar(bar, Rect2(Vector2.ZERO, bar.size), clampf(float(v.save.xp) / need, 0, 1), Color("5ab0ff"), "경험치 %d%%" % roundi(100.0 * v.save.xp / need)))
	who.add_child(bar)
	var purse_ := row(who, 8)
	label(purse_, "난이도 %d" % v.save.tier, 20, TXT)
	gap(purse_)
	purse_.add_child(Icon.make("u_gold", 24, Color.WHITE))
	label(purse_, num(v.save.gold), 20, GOLD)
	var g := shelf(top, 5)
	for s in D.SLOTS:
		var c := Cell.make(v.at(s), 56, s)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.add_child(c)
	var pet := Control.new() # 마지막 칸은 펫
	pet.custom_minimum_size = Vector2(56, 56)
	pet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pet.draw.connect(func():
		var id: String = v.save.pet
		Cell.frame(pet, Rect2(Vector2.ZERO, pet.size), D.RCOL[D.PET[id].r] if id else Color("c8b0a8"), D.PET[id].r if id else 0, id != "")
		Art.fit(pet, "p_%s_0" % id if id else "egg0", pet.size / 2, 40, Color.WHITE if id else Color(.3, .15, .25, .22)))
	g.add_child(pet)
	var q: Container = shelf(all, 3) if tall else col(all, 1)
	for k in ["atk", "hp", "armor", "crit", "aspd", "luck"] if tall else ["atk", "hp", "armor", "crit", "critd", "aspd", "luck"]:
		var b := col(q, 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line(b, D.STAT[k][0], num(roundi(st[k])) + ("%" if D.STAT[k][1] else ""), Color(HUE.get(k, "e0304c")), 20)
static func logo(c: Control, t: float, tall: bool, off := 0.0) -> void: # 로딩 화면도 이 그림을 쓴다 (tools/loading.gd)
	var z := c.size
	var mid := z.x / 2 + off # 왼쪽에 내 정보가 있으면 비켜 선다
	# 제목: 글자 넷이 전리품처럼 떨어져 튄다. 글자마다 등급 빛깔이 있고, 왕관과 검과 금화가 걸려 있다
	var big := 148 if not tall else 190
	var rows: Array = ["줍줍용사"] if not tall else ["줍줍", "용사"]
	var tone := [Color("ffe14a"), Color("ffa63c"), Color("7cf0b4"), Color("fff8ea")]
	var spots := []
	for i in rows.size():
		var step := big * .98
		var x0: float = mid - step * rows[i].length() / 2
		for j in rows[i].length(): spots.append([rows[i][j], Vector2(x0 + step * (j + .5), (160 if not tall else 226) + i * big * 1.2)])
	for pass_ in 4: # 테두리를 먼저 모두 깔고 글씨를 얹는다
		for j in spots.size():
			var u := clampf(t * 2.2 - j * .2, 0, 1)
			if u <= 0: continue
			var fall := -260 * (1 - u) * (1 - u) - absf(sin(u * PI * 2)) * 30 * (1 - u)
			var o: Vector2 = spots[j][1] + Vector2(0, fall + sin(t * 2.2 + j * .9) * 5 + [0, 7, -5, 4][j])
			var wide := LOGO.get_string_size(spots[j][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
			c.draw_set_transform(o - Vector2(0, big * .36), [-.09, .06, -.05, .08][j] + sin(t * 1.7 + j) * .015)
			var p := Vector2(-wide / 2, big * .36)
			var col_: Color = tone[j]
			match pass_:
				0: c.draw_string_outline(LOGO, p + Vector2(0, 12), spots[j][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big, 42, Color("2a1c4a"))
				1: c.draw_string_outline(LOGO, p, spots[j][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big, 26, Color("5a3a9c"))
				2:
					c.draw_string(LOGO, p + Vector2(0, 7), spots[j][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big, col_.darkened(.28))
					c.draw_string(LOGO, p, spots[j][0], HORIZONTAL_ALIGNMENT_LEFT, -1, big, col_)
				3: # 글자마다 걸린 전리품
					var w := minf(1, maxf(0, t * 2.2 - j * .2 - .9) * 4)
					if w > 0: match j:
						0: for k in 3: Art.put(c, "coin", Vector2(-big * .5 + k * 17, -big * .46 - k % 2 * 9), Vector2.ONE * 2.4 * w, 0)
						1: Art.fit(c, "r_diamondsugar", Vector2(big * .4, big * .34), big * .36 * w)
						2: Art.fit(c, "i_o_helm", Vector2(-big * .06, -big * .5), big * .36 * w)
						3: Art.fit(c, "i_o_sword", Vector2(big * .5, big * .02), big * .62 * w)
	c.draw_set_transform(Vector2.ZERO)
	# 리본에 쓴 작은 제목
	var k := clampf(t * 2 - 2, 0, 1)
	if k <= 0: return
	var say := "디저트 왕국에서 무한파밍"
	var sz := 28 if not tall else 34
	var half := (BIG.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x / 2 + 30) * k
	var y := 206.0 if not tall else 536.0
	for e in [-1, 1]:
		c.draw_colored_polygon(PackedVector2Array([Vector2(mid + e * (half - 14), y - 16), Vector2(mid + e * (half + 38), y - 16), Vector2(mid + e * (half + 22), y + 7), Vector2(mid + e * (half + 38), y + 30), Vector2(mid + e * (half - 14), y + 30)]), Color("c8501c"))
	c.draw_rect(Rect2(mid - half - 4, y - 27, half * 2 + 8, 54), INK)
	c.draw_rect(Rect2(mid - half, y - 23, half * 2, 46), Color("ffd24a"))
	c.draw_rect(Rect2(mid - half, y - 23, half * 2, 6), Color("fff0a8"))
	if k >= 1: c.draw_string(BIG, Vector2(off, y + sz * .36), say, HORIZONTAL_ALIGNMENT_CENTER, z.x, sz, Color("5a2a14"))

# ---------- 수련장 ----------
var school := ""       # 수련장에서 보고 있는 무기
var desk := "level"    # 수련장의 쪽: level 레벨업, move 무기 기술
func dojo() -> void:
	again = dojo
	if school == "": school = v.at("weapon").get("kind", "sword")
	var keep := seen_at("moves")
	var m := screen("dojo")
	var all := col(m, 10)
	var head := row(all, 14)
	title(head, "수련장", 36)
	gap(head)
	helper(head, "dojo")
	button(head, "닫기", func(): act.emit("close", null)).custom_minimum_size.x = 110
	var tabs := row(all, 8)
	for k in [["level", "레벨업"], ["move", "무기 기술"]]:
		var b := button(tabs, k[1] + ("  !" if k[0] == "level" and v.points() > 0 else ""), func():
			desk = k[0]
			dojo())
		tab_(b, k[0] == desk)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 50
	if desk == "level": return Hall.levels(self, all, keep)
	var kinds := row(all, 8)
	for k in D.KINDS:
		var b := button(kinds, D.KIND_KO[k], func():
			school = k
			dojo(), false, false, 24)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_(b, k == school, 4)
	var sc := scroll(all)
	sc.name = "moves"
	var g := shelf(sc, 1 if tall else 3)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in ["h_separation", "v_separation"]: g.add_theme_constant_override(k, 10)
	var on := v.moves(school)
	var card := func(ic: String, n: String, sub: String, d: String, tone: Color, dimmed: bool) -> VBoxContainer:
		var p := panel(g, 14, "card", Color.WHITE if not dimmed else Color("eadcdc"))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var q := col(p, 6)
		var top := row(q, 12)
		var pic := Icon.make(ic, 60, Color.WHITE)
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(pic)
		var t := col(top, 2)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		label(t, n, 24, tone)
		label(t, sub, 20, DIM)
		var w := col(q, 0)
		w.size_flags_vertical = Control.SIZE_EXPAND_FILL
		rich(w, d, 20, TXT, false)
		return q
	for id in Vault.book(school):
		var o: Dictionary = D.SKILL[id]
		var at: int = on.find(id)
		var q: VBoxContainer = card.call("u_s_" + id, o.n, "재사용 %s초" % num(o.cd) + ("" if at < 0 else "   기술 %d" % (at + 1)), o.d, ROSE if v.knows(id) else DIM, not v.knows(id))
		var r := row(q, 8)
		if not v.knows(id):
			label(r, "레벨 %d에 배웁니다" % o.lv, 20, Color("2a68e0"), HORIZONTAL_ALIGNMENT_CENTER).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		else: for i in 2:
			var b := button(r, "기술 %d" % (i + 1) + ("에 끼움" if at == i else ""), func():
				v.pair(id, i)
				sfx.play("stamp")
				act.emit("wear", null)
				dojo(), at == i, false, 20)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 46
	var u: VBoxContainer = card.call("u_s_ult_" + school, D.ULT[school].n, "%s 궁극기" % D.KIND_KO[school], D.ULT[school].d, GOLD, false)
	label(u, "게이지가 다 차면 쓸 수 있습니다", 20, DIM)
	sc.set_deferred("scroll_vertical", keep)

# ---------- 수상한 만남 ----------
func event() -> void:
	again = event
	var o: Dictionary = D.EVENT[v.run.event]
	var c := center("event", 760)
	var top := row(c, 18)
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	var face_ := Control.new()
	var at: Array = Atlas.AT[Arena.EV[v.run.event]]
	var z := 3.0 if at[2] < 48 else 2.0
	face_.custom_minimum_size = Vector2(at[2], at[3]) * z
	face_.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	face_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face_.draw.connect(func(): Art.put(face_, Arena.EV[v.run.event], Vector2(at[4], at[5]) * z, Vector2(z, z)))
	top.add_child(face_)
	var t := col(top, 6)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	title(t, o.n, 36, Color("9a48e0"))
	label(t, o.say, 24, TXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	for i in o.o.size():
		var x: Array = o.o[i]
		var ok := v.can(x)
		var p := panel(c, 16, "card", Color.WHITE if ok else Color("e0d4d8"))
		var r := row(p, 14)
		var d := col(r, 2)
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		d.alignment = BoxContainer.ALIGNMENT_CENTER
		rich(d, x[1], 24, TXT if ok else DIM, false)
		if x[2].has("gold"): label(d, "지금 내면 %s 골드" % num(int(v.run.gold * x[2].gold)), 20, GOLD)
		if x[2].has("swap") and ok:
			var id := v.low_relic()
			label(d, "내놓을 유물: %s (%s)" % [D.RELIC[id].n, D.RAR[D.RELIC[id].r]], 20, D.RCOL[D.RELIC[id].r].darkened(.35))
		if not ok: label(d, "치를 것이 모자랍니다", 20, BAD)
		var b := button(r, x[0], func(): act.emit("choose", i), i == 0, not ok)
		b.custom_minimum_size.x = 190
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button(c, "지나간다", func(): act.emit("close", null))
	guard()

# ---------- 자동 정리 ----------
func melt_name() -> String:
	var o: Dictionary = v.save.opt
	return (D.RAR[o.melt] + (" 이하" if o.melt else "") if o.melt >= 0 else "약한 것") if o.melt >= 0 or o.weak else "끔"
func tidy(from: Callable) -> void:
	again = func(): tidy(from)
	var o: Dictionary = v.save.opt
	var set_ := func(k: String, x):
		o[k] = x
		v.write()
		tidy(from)
	var c := center("tidy", 720)
	title(c, "자동 정리", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "던전에서 줍는 순간 바로 팝니다", 24, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	var f := flow(c, 8)
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	for i in range(-1, 4):
		var b := tab_(button(f, "끔" if i < 0 else D.RAR[i] + (" 이하" if i else ""), func(): set_.call("melt", i)), o.melt == i)
		b.custom_minimum_size.x = 140
	button(c, "지금 것보다 약한 장비도 정리: %s" % ("켬" if o.weak else "끔"), func(): set_.call("weak", not o.weak))
	rule(c)
	for s in ["지금 낀 것보다 강한 장비는 언제나 남깁니다", "전설부터는 정리하지 않습니다", "정리한 장비도 도감에는 기록됩니다"]: label(c, "·  " + s, 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	button(c, "닫기", from, true)

# ---------- 저장 옮기기 ----------
func move(from: Callable, msg := "", tone := GOOD) -> void:
	again = func(): move(from, msg, tone)
	var c := center("move", 720)
	title(c, "저장 옮기기", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "저장은 이 브라우저에만 있습니다. 코드로 꺼내 두면 다른 기기로 옮기거나, 지워졌을 때 되살릴 수 있습니다.", 24, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	if msg: label(c, msg, 24, tone, HORIZONTAL_ALIGNMENT_CENTER, true)
	button(c, "내 저장 꺼내기", func():
		Porter.give(v.export_code())
		if not Porter.web(): move(from, "저장 코드를 복사했습니다"), true).custom_minimum_size.y = 66
	button(c, "다른 저장 넣기", func(): Porter.take(func(t):
		if now != "move": return
		var d := Vault.import_code(t)
		if d.is_empty(): move(from, "읽을 수 없는 코드입니다. 처음부터 끝까지 모두 복사했는지 확인해 주세요.", BAD)
		else: moving(d, from))).custom_minimum_size.y = 66
	if v.has_old(): button(c, "옮기기 전의 저장으로 되돌리기", func(): ask("바로 전에 쓰던 저장으로 되돌릴까요?", "되돌리기", func():
		if v.undo(): act.emit("moved", null)
		else: move(from, "되돌리지 못했습니다", BAD), func(): move(from)))
	button(c, "닫기", from)
func moving(d: Dictionary, from: Callable) -> void: # 덮어쓰기 전에 둘을 나란히 보여 준다
	again = func(): moving(d, from)
	var c := center("moving", 720)
	title(c, "이 저장으로 바꿀까요?", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var g := shelf(c, 3)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 40)
	g.add_theme_constant_override("v_separation", 8)
	for t in ["", "지금 저장", "가져온 저장"]: label(g, t, 24, DIM, HORIZONTAL_ALIGNMENT_RIGHT)
	for x in [["열린 난이도", "tier"], ["골드", "gold"], ["장비", "items"], ["모험 횟수", "runs"], ["처치", "kills"]]:
		label(g, x[0], 24)
		for s in [v.save, d]: label(g, num(s.items.size() + s.get("stash", []).size() if x[1] == "items" else s.get(x[1], 0)), 24, TXT if s == v.save else JADE, HORIZONTAL_ALIGNMENT_RIGHT)
	label(c, "지금 저장은 따로 보관해 두므로 되돌릴 수 있습니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var r := row(c)
	button(r, "취소", func(): move(from)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, "바꾸기", func():
		if v.replace(d): act.emit("moved", null)
		else: move(from, "바꾸지 못했습니다. 지금 저장은 그대로입니다.", BAD), true).size_flags_horizontal = Control.SIZE_EXPAND_FILL

# ---------- 장비창 (가방과 판매, 대장간) ----------
const JOB := {"bag": "장비 관리", "fuse": "합성", "me": "내 정보"}
func redo() -> void: gear(Callable(), job)
func say(t: String, c: Color, s := "", p := 1.0) -> void:
	note = t
	note_col = c
	if s: sfx.play(s, p)
var tap_at := -999
func grid(to: Node, id: String, its: Array, st: Dictionary, keep: int) -> void:
	var sc := scroll(to)
	sc.name = id
	its = its.filter(func(i): return (only == "" or i.slot == only) and (arm == "" or i.kind == arm))
	if its.is_empty():
		var o := label(sc, "여기에 넣을 장비가 없습니다" if only == "" else "%s 없습니다" % (D.KIND_KO[arm] + " 무기가" if arm else D.SLOT_KO[only] + " 장비가"), 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return
	var all := col(sc, 6)
	all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var wear: Array = v.worn().values()
	var kit := v.kit()
	var pw := v.force(st)
	var gain := {} # 바꿔 입으면 오르는 전투력. 차림이 그대로면 지난번에 셈한 것을 쓴다
	var sig := str(pw, wear, v.aim_(), v.run.size())
	if sig != gain_for:
		gain_for = sig
		gains = {}
	for i in its:
		var k: int = [i.id, i.r, i.ilv, i.plus, i.rr, D.q(i)].hash()
		if not gains.has(k): gains[k] = v.force(v.stats(i, kit)) - pw
		gain[i.id] = 0 if i.id in wear else gains[k]
	var arms := only == "weapon" # 무기를 볼 때는 종류마다 가장 센 것을 알려 준다
	var best := {}
	if arms: for i in its: if not best.has(i.kind) or gain[i.id] > gain[best[i.kind]]: best[i.kind] = i.id
	its.sort_custom(func(a, b):
		if (a.id in wear) != (b.id in wear): return a.id in wear
		if order == "strong" and gain[a.id] != gain[b.id]: return gain[a.id] > gain[b.id]
		if order == "new": return a.id > b.id
		if v.unsafe(a.id) != v.unsafe(b.id): return v.unsafe(a.id)
		if a.r != b.r: return a.r > b.r
		return a.ilv > b.ilv if a.ilv != b.ilv else a.id > b.id)
	var part := func(i): return i.kind if i.slot == "weapon" else i.slot
	var split: bool = order == "part" or arms and arm == "" # 칸을 나눠 이름표를 단다
	if split:
		var l := []
		for k in D.KINDS + D.SLOTS: l.append_array(its.filter(func(i): return part.call(i) == k))
		its = l
	var spread := {"f": null, "k": "-", "n": 0} # 지금 채우는 줄, 그 이름, 만든 칸 수
	var here := [null]
	var fan: bool = shelf_at != "" and shelf_at != "/".join([only, arm, order]) # 다른 칸을 펼치면 차르르 깔린다
	shelf_at = "/".join([only, arm, order])
	var lay := func(n: int): # 가방에 끝이 없으니 n칸까지만 만들고, 아래로 내리면 이어서 만든다
		while spread.n < mini(n, its.size()):
			var it: Dictionary = its[spread.n]
			var k: String = part.call(it) if split else ""
			if k != spread.k:
				spread.k = k
				if split:
					var l := its.filter(func(i): return part.call(i) == k)
					var hd := row(all, 6)
					hd.add_child(Icon.make(KIND_IC.get(k, Cell.EMPTY.get(k, "")), 30))
					label(hd, "%s %d" % [D.KIND_KO.get(k, D.SLOT_KO.get(k, "")), l.size()], 20, CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
					if D.KINDS.has(k) and l.any(func(i): return i.id in wear): label(hd, "· 지금 쓰는 무기", 20, Color("9cf8a4")).size_flags_vertical = Control.SIZE_SHRINK_CENTER
				spread.f = flow(all, 6)
				spread.f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var c := Cell.make(it, 72)
			c.best = arms and best.get(it.kind, -1) == it.id
			c.gain = gain[it.id] if gain[it.id] > 0 and v.better(it, kit, pw) else 0
			c.on = it.id in wear
			c.unsafe = v.unsafe(it.id)
			c.sel = it.id == pick
			c.pressed.connect(func():
				if pick == it.id and job == "bag" and it.id not in wear and Time.get_ticks_msec() - tap_at < 450:
					twice(it)
					return
				tap_at = Time.get_ticks_msec()
				pick = it.id
				look = ""
				note = ""
				sfx.play("tap")
				redo(), CONNECT_DEFERRED)
			spread.f.add_child(c)
			if c.sel: here[0] = c
			if fan and spread.n < 40: Motion.pop(self, c, c.get_index() * .012, .5, .2)
			spread.n += 1
	var at_ := its.find_custom(func(i): return i.id == pick)
	lay.call(maxi(SHELF, maxi(at_ + 40, laid if keep else 0)))
	laid = spread.n
	var bar := sc.get_v_scroll_bar()
	bar.value_changed.connect(func(x):
		if x + bar.page * 2 < bar.max_value or spread.n >= its.size(): return
		lay.call(spread.n + SHELF)
		laid = spread.n)
	(func():
		if not is_instance_valid(sc): return
		sc.set_v_scroll(keep)
		await get_tree().process_frame
		if is_instance_valid(sc) and is_instance_valid(here[0]): sc.ensure_control_visible(here[0])).call_deferred() # 고른 것이 칸 밖으로 숨지 않게
const SHELF := 150     # 한 번에 만드는 칸
var laid := 0          # 지금까지 만든 칸
var gains := {}        # 장비마다 바꿔 입으면 달라지는 전투력
var gain_for := ""     # 그 값을 셈한 차림
func twice(it: Dictionary) -> void: # 두 번 누르면 바로 입는다
	tap_at = -999
	dressed = it.slot
	v.equip(it.id)
	say("%s 착용" % it.n, GOOD, "pick")
	act.emit("wear", null)
	redo()
func cushion(to: Node, it: Dictionary) -> void: # 누른 자리로 설명 칸이 올라온다. 이어 누른 손가락이 팔기에 닿지 않게 잠깐 덮는다
	var left := 450 - (Time.get_ticks_msec() - tap_at)
	if left <= 0: return
	var c := Control.new()
	c.name = "cushion"
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and it.id not in v.worn().values() and it in v.all(): twice.call_deferred(it))
	to.add_child(c)
	c.create_tween().tween_callback(c.queue_free).set_delay(left / 1000.0)
func flipped(r: Control) -> void: # 쪽을 넘기면 반대쪽에서 들어온다
	if is_instance_valid(r): for c in r.get_children(): Motion.slide(self, c, Vector2(-60, 0), .04 * c.get_index())
var shelf_at := ""      # 지난번에 펼친 칸
var dressed := ""       # 막 갈아입은 부위
var might_at := -1      # 마지막으로 보여 준 전투력
func seen_at(id: String) -> int:
	var o := find_child(id, true, false)
	return o.get_v_scroll() if o else 0

func gear(from: Callable, job_ := "bag") -> void:
	if from.is_valid():
		back = from
		only = ""
		arm = ""
	if job_ == "smith" and not v.find(pick): pick = int(v.save.equip.get("weapon", -1)) # 대장간에 들어서면 무기부터 올려 둔다
	job = job_ if JOB.has(job_) else "bag"
	again = redo
	var keep := seen_at("grid")
	var m := screen("gear")
	var all := col(m, 10)
	var head := row(all, 14)
	var slim: bool = tall and not v.run # 세로 마을에서는 한 줄로 모아 장비가 보이는 자리를 넓힌다
	if slim: head.add_theme_constant_override("separation", 7)
	var tabs := head if not tall or slim else row(all, 8)
	for k in JOB:
		tab_(button(tabs, "장비" if slim and k == "bag" else JOB[k], func():
			note = ""
			only = ""
			arm = ""
			job = k
			redo(), false, false, 20 if slim else 22), k == job).custom_minimum_size = Vector2((96 if k == "me" else 70) if slim else 150, 54)
	if not v.run: button(tabs, "상점", func():
		note = ""
		shop(), false, false, 20 if slim else 22).custom_minimum_size = Vector2(70 if slim else 110, 54)
	if slim: for b in tabs.get_children(): dress(b, b.get_meta("tone"), 6) if b.has_meta("tone") else null
	elif tall:
		for b in tabs.get_children(): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title(head, "장비", 36)
	gap(head)
	money(panel(head, 12, "card"), v.save.gold)
	if v.run: label(panel(head, 12, "card"), "미확정 +%s" % num(v.run.gold), 24, Color("d8601c"))
	helper(head, job)
	button(head, "닫기", func():
		note = ""
		back.call()).custom_minimum_size.x = 84 if slim else 110
	var r: BoxContainer = col(all, 10) if tall else row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var st := v.stats()
	var lp := panel(r, 20)
	var flip := turned(job)
	if job == "me":
		me(r, lp, st)
		if flip: for c in r.get_children(): Motion.slide(self, c, Vector2(60, 0), .04 * c.get_index())
		return
	if job == "fuse":
		lp.free()
		Fuse.page(self, r)
		if flip: for c in r.get_children(): Motion.slide(self, c, Vector2(60, 0), .04 * c.get_index())
		return
	if flip: flipped.call_deferred(r)
	body(lp, st)
	# 가운데: 가방. 입은 것도 함께 보인다
	var mid := col(r, 8)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var h := row(mid, 6)
	var bag: Array = (v.run.bag if v.run else []) + v.save.items
	label(h, "%s %s개" % [(D.KIND_KO[arm] if arm else D.SLOT_KO[only]) if only else "가방", num(bag.filter(func(i): return (only == "" or i.slot == only) and (arm == "" or i.kind == arm)).size())], 24, CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gap(h)
	if v.run: label(h, "◢ 미확정", 20, Color("ff9a5c"))
	elif tall or pick < 0: button(h, "자동 정리", func(): tidy(redo), false, false, 19).custom_minimum_size.y = 46
	chips(mid, bag)
	if v.run and v.run.relics:
		var rf := flow(mid, 5)
		for id in v.run.relics: relic_cell(rf, id, 50, int(v.run.relics[id]), func():
			look = "" if look == id else id
			pick = -1
			sfx.play("tap")
			redo()).queue_redraw()
	grid(mid, "grid", bag, st, keep)
	if pick < 0: bulk(mid) # 고른 것이 있으면 견주는 칸이 넓어지게 접어 둔다
	if not v.run and pick < 0 and v.sold:
		var q := row(mid, 6)
		label(q, "되사기", 20, CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		for i in mini(v.sold.size(), 6):
			var o: Array = v.sold[i]
			var c := Cell.make(o[0], 54)
			c.tooltip_text = "%s  %s 골드" % [o[0].n, num(o[1])]
			c.pressed.connect(func():
				if v.rebuy(i): say("%s 골드에 되샀습니다" % num(o[1]), JADE, "coin")
				else: say("골드가 모자랍니다", BAD, "no")
				redo(), CONNECT_DEFERRED)
			q.add_child(c)
	# 오른쪽: 고른 것
	var rp := panel(r, 20)
	if tall: rp.custom_minimum_size.y = clampf(get_viewport_rect().size.y * .43, 530, 690) if pick >= 0 or look else 0.0
	else: rp.custom_minimum_size.x = 516 if pick >= 0 else 324
	var d := col(rp, 8)
	var it := v.find(pick)
	if not it and v.run and v.run.relics.has(look): return relic_info(d, look)
	if not it: # 아직 고르지 않았다: 할 수 있는 일을 알려 준다
		if note: label(d, note, 24, note_col, HORIZONTAL_ALIGNMENT_CENTER, true)
		label(d, "누르면 자세히 보고 팝니다.\n빠르게 두 번 누르면 입습니다." if v.run else "장비를 누르면 강화와 판매까지 여기서 바로 합니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		if tall: return # 세로에서는 장비가 많이 보이는 것이 먼저다. 발동 중인 힘은 위의 단추로 본다
		rule(d) # 빈 자리에는 지금 발동 중인 힘을 보인다
		var w := col(scroll(d, rp), 10)
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return powers(w, st)
	var ds := col(scroll(d, rp), 10) # 설명은 통째로 넓게, 할 일은 늘 아래에
	ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info(ds, it, st)
	if note: label(d, note, 21, note_col, HORIZONTAL_ALIGNMENT_CENTER, true)
	jobs(d, it)
	if tall: cushion(rp, it)

func seg(to: Node, t: String, on: bool, f: Callable, w := 50) -> Button: # 나란히 붙는 작은 고르개
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, 46)
	b.add_theme_font_override("font", F9)
	b.add_theme_font_size_override("font_size", 20)
	tab_(b, on, 4)
	b.pressed.connect(func():
		sfx.play("tap")
		f.call(), CONNECT_DEFERRED)
	to.add_child(b)
	return b
func bulk(to: Node) -> void: # 등급째로 한꺼번에 판다
	var b := row(to, 5)
	label(b, "모두 팔기", 20, CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gap(b)
	for i in 4: seg(b, ("~" if i else "") + D.RAR[i], false, func():
		var l := v.heap(i)
		if l.is_empty():
			say("치울 것이 없습니다", DIM, "no")
			redo()
			return
		ask("%s 등급%s %s개를 %s 골드에 판매할까요?\n\n입거나 잠근 것, 강화한 것은 남습니다. 갈아입으면 더 강해지는 것과 다른 종류의 무기도 가장 좋은 것 하나씩 남습니다." % [D.RAR[i], " 이하" if i else "", num(l.size()), num(l.reduce(func(a, x): return a + v.value(x), 0))], "팔기", func():
			say("%s 골드를 받았습니다" % num(v.sell_all(i)), GOLD, "coin")
			paid()
			redo(), redo), 64)

static func dps(st: Dictionary) -> float:
	var w: Dictionary = D.WEAPON[st.kind]
	return st.atk * (1 + st.crit / 100.0 * st.critd / 100.0) * (1 + st.all / 100.0) * (1 + st.aspd / 100.0) * w.hits.reduce(func(a, h): return a + h[2], 0.0) / w.hits.reduce(func(a, h): return a + h[0], 0.0)

func body(lp: Node, st: Dictionary) -> void: # 몸에 걸친 자리와 능력치
	lp.custom_minimum_size.x = 324
	var l: BoxContainer = row(lp, 18) if tall else col(lp, 5)
	var g := Control.new()
	var z := .84 if tall else 1.0
	g.custom_minimum_size = Vector2(264, 246) * z
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_child(g)
	var spot := {"cape": Rect2(16, 0, 62, 62), "helm": Rect2(99, 0, 66, 66), "neck": Rect2(190, 6, 56, 56), "weapon": Rect2(6, 68, 78, 112), "armor": Rect2(91, 74, 82, 96), "glove": Rect2(182, 68, 74, 74), "belt": Rect2(16, 186, 60, 60), "boot": Rect2(98, 178, 68, 68), "ring": Rect2(190, 150, 58, 58)}
	for s in D.SLOTS:
		var it := v.at(s)
		var c := Cell.make(it, 50, s)
		c.custom_minimum_size *= z
		c.position = spot[s].position * z
		c.size = spot[s].size * z
		c.sel = only == s
		c.unsafe = it and v.unsafe(it.id)
		c.pressed.connect(func():
			only = "" if only == s else s
			arm = ""
			pick = it.id if it else -1
			look = ""
			note = ""
			sfx.play("tap")
			redo(), CONNECT_DEFERRED)
		g.add_child(c)
		if dressed == s and it: # 갈아입은 자리가 튀어 오르며 빛난다
			Motion.pop(self, c, 0, 1.5, .34)
			(func(): if is_instance_valid(c): Motion.burst(self, c.get_global_rect().get_center(), 18, [D.tint(it).lightened(.3), Color.WHITE, Color("ffd23f")], 110)).call_deferred()
	dressed = ""
	var q := col(l, 4)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var pw := v.force(st)
	var pl := title(q, "전투력 %s" % num(pw), 26, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	if might_at >= 0: Motion.roll(self, pl, might_at, pw, func(n): return "전투력 %s" % num(n))
	might_at = pw
	var two := GridContainer.new()
	two.columns = 2
	two.add_theme_constant_override("h_separation", 14)
	two.add_theme_constant_override("v_separation", 4)
	q.add_child(two)
	for k in ["atk", "hp", "crit", "armor", "aspd", "dps"]:
		var c := row(two, 2)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(c, {"atk": "공격", "hp": "생명", "crit": "치명", "armor": "방어", "aspd": "공속", "dps": "초당"}[k], 24, DIM)
		gap(c)
		label(c, num(dps(st)) if k == "dps" else num(roundi(st[k])) + ("%" if D.STAT[k][1] else ""), 24, Color("e0304c") if k == "dps" else Color(HUE[k]))
	gap(q, false)
	var bs: BoxContainer = row(q, 6) if tall else col(q, 6)
	for b in [button(bs, "특수 효과 %d개" % effects(st).size(), func(): leaf(func(d):
			title(d, "내 특수 효과", 30, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
			var s := scroll(d, d.get_parent())
			s.custom_minimum_size.y = minf(560, get_viewport_rect().size.y - 260)
			var w := col(s, 12)
			w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			powers(w, st))
			, false, false, 20), button(bs, "가장 강하게 입기", fitting, false, false, 20)]:
		b.custom_minimum_size.y = 50
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dress(b, b.get_meta("tone"), 6)

func effects(st: Dictionary) -> Array: # 지금 발동 중인 모든 효과 [그림, 이름, 설명, 빛깔]
	var l := []
	var kit := v.kit()
	for s in D.SLOTS:
		var it: Dictionary = kit[s]
		if it and it.u and not D.UNIQ[it.u].has("set"): l.append([Icon.of(it), it.n, D.UNIQ[it.u].d, D.tint(it)])
	for k in st.sets:
		for i in [2, 4]:
			if st.sets[k] >= i: l.append(["i_%s_helm" % k, "%s %d세트" % [D.SETS[k].n, i], D.SETS[k][i].d, D.SET_COL])
	for k in v.combos(): l.append(["r_" + D.COMBO[k].r[0], "시너지 " + D.COMBO[k].n, D.COMBO[k].d, Color("8a4ad8")])
	var suit: Dictionary = D.COSTUME[v.save.costume]
	l.append([suit.ic, "칭호 " + suit.n, suit.d, Color("b07010")])
	if v.run and v.run.get("rested", 0): l.append(["u_power", "푹 쉰 무기", rest_text(v.run.rested), Color("2a8a3c")])
	return l
func effect_rows(to: Node, l: Array) -> void:
	for o in l:
		var r := row(to, 6)
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var i := Icon.make(o[0], 40)
		i.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		r.add_child(i)
		var c := col(r, 0)
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(c, o[1], 24, (o[3] as Color).darkened(.2), HORIZONTAL_ALIGNMENT_LEFT, true)
		rich(c, o[2], 24, TXT, false)
static func rest_text(n: int) -> String: return "모든 피해 +%d%%, 행운 +%d%%, 골드 획득 +%d%%" % [D.REST_UP.all * n, D.REST_UP.luck * n, D.REST_UP.gold * n]

func fitting() -> void: # 어떻게 입을까: 공격, 균형, 생존마다 세트와 효과까지 셈한 한 벌을 보여 준다
	again = fitting
	var c := center("fitting", 1120 if not tall else 680)
	title(c, "어떻게 입을까요?", 32, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "특수 효과와 세트 효과의 값어치까지 셈해서 고릅니다. 잠근 장비는 벗지 않습니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var r: BoxContainer = row(c, 12) if not tall else col(c, 8)
	var was := Vault.might(v.stats())
	for how in D.AIM:
		var kit := v.best_kit(how)
		var st := v.stats({}, kit)
		var now := Vault.might(st)
		var on: bool = v.aim_() == how
		var p := panel(r, 14, "card", Color("fff0c0") if on else Color.WHITE)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var d := col(p, 5)
		label(d, D.AIM[how][1] + (" (지금 방식)" if on else ""), 24, {"fight": Color("e0304c"), "even": Color("b07010"), "live": Color("1f9a3c")}[how], HORIZONTAL_ALIGNMENT_CENTER).add_theme_font_override("font", B11)
		label(d, D.AIM[how][2], 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
		var f := flow(d, 4)
		f.alignment = FlowContainer.ALIGNMENT_CENTER
		var n := 0
		for s in D.SLOTS:
			var new: bool = kit[s] and kit[s].id != v.worn().get(s, -1)
			n += int(new)
			var cell := Cell.make(kit[s], 58, s)
			cell.sel = new
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			f.add_child(cell)
		for i in 2:
			var x: float = (now[i] / was[i] - 1) * 100
			line(d, ["때리는 힘", "버티는 힘"][i], "%s%.0f%%" % ["▲ " if x > .5 else "▼ " if x < -.5 else "", absf(x)] if absf(x) > .5 else "그대로", GOOD if x > .5 else BAD if x < -.5 else DIM, 24)
		var sets := []
		for k in st.sets: if st.sets[k] >= 2: sets.append("%s %d세트" % [D.SETS[k].n, 4 if st.sets[k] >= 4 else 2])
		label(d, "켜지는 세트: " + (", ".join(sets) if sets else "없음"), 20, D.SET_COL.darkened(.25) if sets else DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		if not tall: gap(d, false)
		var b := button(d, "%d곳 바꿔 입기" % n if n else "이대로 입기", func():
			v.save.opt.aim = how
			var m := v.put_all(kit)
			v.write()
			say("%s으로 %d곳을 바꿔 입었습니다" % [D.AIM[how][1], m] if m else "이미 가장 강한 조합입니다", GOOD, "pick")
			pick = -1
			look = ""
			act.emit("wear", null)
			redo(), on or n > 0, false, 20)
		b.custom_minimum_size.y = 48
	label(c, "고른 방식은 기억해 두고, 모험 중 자동으로 갈아입을 때도 씁니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	button(c, "돌아가기", redo)

var order := "rank"     # 가방의 차례: rank strong new
const ORDER := {"rank": "등급순", "part": "부위별", "strong": "강한 순", "new": "새것 먼저"}
var arm := ""           # 무기를 볼 때 고른 종류
const KIND_IC := {"sword": "i_sword0", "great": "i_great0", "bow": "i_bow0", "wand": "i_wand0", "dual": "i_dual0"}
func chips(to: Node, its: Array) -> void: # 부위 고르기와 차례. 더 좋은 것이 있는 부위에는 초록 점
	var f := flow(to, 4)
	var kit := v.kit()
	var pw := v.force(v.stats())
	var up := {}
	for i in its: if not up.has(i.slot) and i.id not in v.worn().values() and v.better(i, kit, pw): up[i.slot] = true
	for s in [""] + D.SLOTS:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(37, 46) if s else Vector2(56, 46)
		tab_(b, only == s, 4)
		if not s:
			b.text = "전체"
			b.add_theme_font_override("font", F9)
			b.add_theme_font_size_override("font_size", 20)
		else: b.draw.connect(func():
			Art.fit(b, Cell.EMPTY[s], b.size / 2 - Vector2(0, 2), 30)
			if up.has(s):
				b.draw_circle(Vector2(b.size.x - 7, 7), 7, Color("4a2036"))
				b.draw_circle(Vector2(b.size.x - 7, 7), 5, Color("5ad86a")))
		b.pressed.connect(func():
			only = s
			arm = ""
			sfx.play("tap")
			redo(), CONNECT_DEFERRED)
		f.add_child(b)
	button(f, ORDER[order], func():
		var l := ORDER.keys()
		order = l[(l.find(order) + 1) % l.size()]
		redo(), false, false, 20).custom_minimum_size = Vector2(96, 46)
	if only != "weapon": return
	var g := row(to, 4) # 무기 종류: 그림과 개수. 자리가 넓으면 이름까지
	var wide := tall or pick < 0 and not look
	for k in [""] + D.KINDS:
		var n := its.filter(func(i): return i.slot == "weapon" and (k == "" or i.kind == k)).size()
		var b := seg(g, "모두" if k == "" else ("%s %d" % [D.KIND_KO[k], n] if wide else str(n)), arm == k, func():
			arm = k
			redo(), 40)
		b.name = "arm_" + k
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if k and n == 0: b.modulate.a = .55
		if k and not wide:
			b.alignment = HORIZONTAL_ALIGNMENT_RIGHT
			b.draw.connect(func(): Art.fit(b, KIND_IC[k], Vector2(15, b.size.y / 2 - 2), 26))

func me(r: Node, lp: PanelContainer, st: Dictionary) -> void: # 내 정보: 모습, 능력치 세 묶음, 발동 중인 힘
	lp.custom_minimum_size = Vector2(300, 0) if not tall else Vector2(0, 250)
	var l: BoxContainer = col(lp, 8) if not tall else row(lp, 18)
	var suit: Dictionary = D.COSTUME[v.save.costume]
	var p := Control.new()
	p.custom_minimum_size = Vector2(250, 210)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var t0 := Time.get_ticks_msec()
	p.draw.connect(func():
		var c := (Time.get_ticks_msec() - t0) / 1000.0
		var q := Vector2(p.size.x / 2, 196)
		Art.fit(p, "glow", q - Vector2(0, 80), 150, Color(1, .75, .85, .6))
		Art.put(p, "shade", q, Vector2(5, 5), 0, Color(.3, .1, .2, .22))
		figure(p, q, c))
	p.create_tween().set_loops().tween_callback(p.queue_redraw).set_delay(.08)
	l.add_child(p)
	var q := col(l, 6)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.alignment = BoxContainer.ALIGNMENT_CENTER if tall else BoxContainer.ALIGNMENT_BEGIN
	title(q, "전투력 %s" % num(v.force(st)), 29, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(q, "칭호 " + suit.n, 24, TXT, HORIZONTAL_ALIGNMENT_CENTER)
	rich(q, suit.d, 20)
	if v.save.get("pet", ""): label(q, "펫 " + D.PET[v.save.pet].n, 24, TXT, HORIZONTAL_ALIGNMENT_CENTER)
	if not tall: gap(q, false)
	button(q, "가방으로", func():
		job = "bag"
		redo(), true, false, 22)
	var s := col(scroll(r), 10)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var g := row(s, 10)
	var g2 := col(g, 10) if tall else null
	if tall:
		g2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.move_child(g2, -1)
	for o in [["공격", "e0304c", ["atk", "dps", "crit", "critd", "aspd", "skill", "all"]], ["생존", "1f9a3c", ["hp", "armor", "heal", "guard"]], ["보조", "2a68e0", ["mspd", "cdr", "dashr", "gold", "luck"]]]:
		var b := panel(g2 if tall and o[0] != "공격" else g, 16, "card")
		if tall and o[0] == "공격": g.move_child(b, 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1.0
		var c := col(b, 4)
		label(c, o[0], 24, Color(o[1])).add_theme_font_override("font", B11)
		for k in o[2]:
			var x: Array = ["초당 피해", false] if k == "dps" else D.STAT.get(k, D.MORE.get(k))
			var n: float = dps(st) if k == "dps" else float(st[k])
			line(c, x[0].replace("받는 피해 감소", "피해 감소").replace("대시 회복 속도", "대시 회복").replace("처치 시 회복", "처치 회복"), num(roundi(n)) + ("%" if x[1] else "") + (" + %s%%" % str(snappedf(st.kill, .01)) if k == "heal" and st.kill else ""), Color(HUE.get(k, "e0304c")) if n or k == "heal" and st.kill else DIM, 24)
	label(s, "처치 회복은 1초에 최대 생명력의 %s%%까지만 찹니다" % str(D.SIP[0] * 100), 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var b := panel(s, 18, "card")
	powers(col(b, 6), st)
func figure(p: Control, q: Vector2, c: float) -> void: # 지금 차림의 주인공과 펫
	var w := Hero.dress(v)
	Hero.armed(p, q, 9 if fmod(c, 2.9) < .13 else int(c * 2.4) % 2, false, w, 5.0)
	if v.save.pet: Art.put(p, "p_%s_%d" % [v.save.pet, int(c * 3) % 2], q + Vector2(92, 4), Vector2(3, 3))
func jobs(d: Node, it: Dictionary) -> void: # 고른 장비로 할 수 있는 일
	var on: bool = it.id in v.worn().values()
	var wide := func(b: Button): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vend := func(to: Node, main: bool): wide.call(button(to, ("팔기  +%s 골드" if v.run else "팔기  %s골드") % num(v.value(it)), func():
		var go := func():
			var raw := v.unsafe(it.id)
			say("%s%s 골드를 받았습니다" % ["미확정 " if raw else "", num(v.sell(it.id))], GOLD, "coin")
			paid()
			redo()
		if it.r >= 4 or it.plus > 5: ask("%s%s\n%s 골드에 팔까요?" % [it.n, " +%d" % it.plus if it.plus else "", num(v.value(it))], "팔기", go, redo)
		else: go.call(), main, v.safe(it), 20))
	var wear := func():
		dressed = it.slot
		v.equip(it.id)
		say("%s 착용" % it.n, GOOD, "pick")
		act.emit("wear", null)
		redo()
	if v.run:
		if v.barred(it): label(d, "이번 모험은 %s만 쓸 수 있습니다" % D.KIND_KO[v.run.arm], 20, BAD, HORIZONTAL_ALIGNMENT_CENTER, true)
		elif not on: wide.call(button(row(d, 8), "착용", wear, true))
		return vend.call(row(d, 8), false)
	var small := func(b_: Button): # 한 줄에 여럿 들어가게 안쪽 여백을 줄인다
		dress(b_, b_.get_meta("tone"), 6)
		b_.custom_minimum_size = Vector2.ZERO
		wide.call(b_)
	var top := row(d, 8)
	if not on: wide.call(button(top, "착용", wear, true, false, 20))
	else: top.queue_free()
	if on: anvil(d, it)
	elif it.plus < D.PLUS.size(): wide.call(button(top, "강화", func(): forge(it), false, false, 20)) # 견주는 칸을 넓게: 확률은 강화 창에서 본다
	var s := row(d, 8)
	vend.call(s, false)
	var b := row(d, 8)
	small.call(button(b, "옵션 뽑기", func(): reroll(it), false, it.aff.is_empty(), 20))
	latch(b, it)
	small.call(b.get_child(-1))
	var have: int = v.kin(it).size() if it.r < 8 else 0
	if have: # 같은 장비가 몇 개인지 늘 보여 준다. 셋이면 바로 합친다
		var fb := button(b if on else top, "합성 %d/%d" % [have, D.JOIN[it.r]], func(): Fuse.want(self, it), have >= D.JOIN[it.r] and on, have < D.JOIN[it.r], 20)
		small.call(fb)
		fb.name = "join"
		if on: b.move_child(fb, 0)
	if on: s.visible = false # 입은 것은 팔지도 부수지도 못한다
	else: # 견주는 칸이 넓게 한 줄로 모은다
		var n := v.value(it)
		s.get_child(0).text = "팔기 %s" % (num(n) if n < 10000 else Stall.short(n))
		b.get_child(0).text = "옵션"
		b.get_child(1).text = "풀기" if it.lock else "잠금"
		for k in b.get_children(): k.reparent(s, false)
		for k in s.get_children(): small.call(k)
		b.visible = false
		s.add_theme_constant_override("separation", 5)
	for q in [top, s, b]: for k in q.get_children(): k.custom_minimum_size.y = 54 if tall else 48

func anvil(d: Node, it: Dictionary) -> void: # 강화: 확률과 값을 다 보여 주고 두드린다
	if it.plus >= D.PLUS.size():
		label(d, "최고 단계 +%d 달성!" % it.plus, 24, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var p: Array = D.PLUS[it.plus]
	var bad: int = p[1]
	var pc := v.plus_cost(it)
	var k: String = it.base.keys()[0]
	line(d, "+%d → +%d   %s" % [it.plus, it.plus + 1, D.STAT[k][0]], "%s → %s" % [num(roundi(it.base[k] * D.plus(it.plus))), num(roundi(it.base[k] * D.plus(it.plus + 1)))], GOOD)
	var bar := Control.new()
	bar.custom_minimum_size.y = 14
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func():
		var x := 0.0
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size), INK)
		for o in [[p[0], Color("4cc05c")], [100 - p[0] - bad, Color("c8b4b8")], [bad, Color("e0304c")]]:
			var w: float = (bar.size.x - 4) * o[0] / 100
			bar.draw_rect(Rect2(2 + x, 2, w, 10), o[1])
			x += w)
	d.add_child(bar)
	var r := row(d, 6)
	label(r, "성공 %d%%" % p[0], 20, GOOD)
	gap(r)
	if p[0] + bad < 100: label(r, "실패 %d%%" % (100 - p[0] - bad), 20, DIM)
	gap(r)
	label(r, "파괴 %d%%" % bad if bad else "부서지지 않음", 20, BAD if bad else DIM)
	button(d, "강화하기  %s 골드" % num(pc), func(): forge(it), true, false, 20)
func latch(r: Node, it: Dictionary) -> void:
	button(r, "잠금 풀기" if it.lock else "잠금", func():
		it.lock = not it.lock
		v.write()
		redo(), false, false, 20).custom_minimum_size.x = 104

const HUE := {"atk": "e0304c", "hp": "1f9a3c", "armor": "6a7090", "heal": "1f9a3c", "crit": "d86a00", "critd": "d86a00", "aspd": "0c8c9c", "mspd": "0c8c9c", "skill": "2a68e0", "cdr": "2a68e0", "gold": "b87400", "luck": "3a9a10", "all": "e0304c", "guard": "7a48d8", "dashr": "0c8c9c"}
func powers(to: Node, st: Dictionary) -> void: # 기술과 발동 중인 효과
	label(to, "발동 중인 특수 효과", 24, ROSE)
	effect_rows(to, effects(st))
	rule(to)
	label(to, "%s 기술" % D.KIND_KO[st.kind], 24, ROSE)
	for i in 2: rich(to, "· %s: %s" % [D.SKILL[v.moves(st.kind)[i]].n, D.SKILL[v.moves(st.kind)[i]].d], 24, TXT, false)
	rich(to, "· 궁극기 %s: %s" % [D.ULT[st.kind].n, D.ULT[st.kind].d], 24, TXT, false)

func relic_cell(to: Node, id: String, z: float, n: int, f := Callable(), got := true) -> Button:
	var o: Dictionary = D.RELIC[id]
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.custom_minimum_size = Vector2(z, z)
	b.draw.connect(func():
		Cell.frame(b, Rect2(0, 0, z, z), D.RCOL[o.r], o.r, got)
		Art.fit(b, "r_" + id, Vector2(z, z) / 2, snappedf(z * .8, 24) if z >= 60 else z * .8, Color.WHITE if got else Icon.DARK)
		if n > 1:
			b.draw_string_outline(B11, Vector2(0, z - 9), str(n), HORIZONTAL_ALIGNMENT_RIGHT, z - 6, 24, 8, INK)
			b.draw_string(B11, Vector2(0, z - 9), str(n), HORIZONTAL_ALIGNMENT_RIGHT, z - 6, 24, Color("ffe070"))
		if look == id: b.draw_rect(Rect2(1, 1, z - 2, z - 2), Color("ff4a78"), false, 4))
	if f.is_valid(): b.pressed.connect(f, CONNECT_DEFERRED)
	to.add_child(b)
	return b
func relic_info(d: Node, id: String) -> void:
	var o: Dictionary = D.RELIC[id]
	var c: Color = D.RCOL[o.r]
	var mid := HORIZONTAL_ALIGNMENT_CENTER
	var ic := Icon.make("r_" + id, 120, Color.WHITE, Color(c, .5))
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	d.add_child(ic)
	label(d, o.n, 24, c, mid, true).add_theme_font_override("font", B11)
	label(d, "%s 유물" % D.RAR[o.r], 20, DIM, mid)
	rule(d)
	rich(d, o.d)
	synergy(d, id)
	if v.run: label(d, "이번 모험 동안만 함께합니다", 20, DIM, mid)

static func mate(k: String, id: String) -> String: return D.COMBO[k].r[0] if D.COMBO[k].r[1] == id else D.COMBO[k].r[1]
func synergy(to: Node, id: String) -> void: # 이 유물의 시너지: 무엇과 만나 어떤 힘이 나는지. 짝을 누르면 그 유물을 보여 준다
	for k in D.pairs(id):
		var o: Dictionary = D.COMBO[k]
		var m := mate(k, id)
		var q := row(to, 8)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var ic := col(q, 0)
		var two := row(ic, 2)
		var t := col(q, 2)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var has: bool = v.run and v.run.relics.has(m)
		var on: bool = k in v.combos()
		label(t, o.n, 20, ROSE, HORIZONTAL_ALIGNMENT_LEFT, true)
		label(t, "발동 중" if on else "이 유물로 완성!" if has else "%s 필요" % D.RELIC[m].n, 20, JADE if on or has else DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		rich(t, o.d, 20, TXT, false)
		relic_cell(two, id, 44, 1).mouse_filter = Control.MOUSE_FILTER_IGNORE
		peeker(two, m, 44)

# ---------- 유물 쪽지: 그림을 누르면 곁에 작게 뜨고, 아무 데나 누르면 닫힌다 ----------
var note_: PanelContainer
var note_of: Control       # 쪽지를 띄운 그림
var note_t := 0            # 방금 닫힌 때
func peeker(to: Node, id: String, z: float) -> Button:
	var b := relic_cell(to, id, z, 1)
	b.mouse_filter = Control.MOUSE_FILTER_STOP # 카드까지 함께 눌리지 않게
	b.pressed.connect(func():
		if note_of == b and Time.get_ticks_msec() - note_t < 400: return # 같은 그림을 다시 누르면 닫기만 한다
		note_of = b
		sfx.play("tap")
		peek(id, b.get_global_rect()), CONNECT_DEFERRED)
	return b
func peek(id: String, at: Rect2) -> void:
	drop_note()
	var o: Dictionary = D.RELIC[id]
	var p := panel(self, 14)
	note_ = p
	p.z_index = 5
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var c := col(p, 6)
	var h := row(c, 10)
	h.add_child(Icon.make("r_" + id, 48, Color.WHITE, Color(D.RCOL[o.r], .5)))
	var t := col(h, 2)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label(t, o.n, 20, D.RCOL[o.r].darkened(.12), HORIZONTAL_ALIGNMENT_LEFT, true).add_theme_font_override("font", B11)
	var n := int(v.run.relics.get(id, 0)) if v.run else 0
	label(t, "%s 유물 · %s" % [D.RAR[o.r], "지님" if n else "아직 없음"], 20, DIM)
	rich(c, o.d, 20, TXT, false)
	if now == "peek": for k in D.pairs(id): # 싸우는 중에는 시너지가 켜졌는지도 짧게
		var on: bool = k in v.combos()
		rule(c)
		label(c, "시너지 %s · %s" % [D.COMBO[k].n, "발동 중" if on else "%s 필요" % D.RELIC[mate(k, id)].n], 20, JADE if on else DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		if on: rich(c, D.COMBO[k].d, 20, TXT, false)
	var seat := func(): # 그림 아래에, 자리가 없으면 위에
		p.size = Vector2(330, 0)
		var y := at.end.y + 8
		if y + p.size.y > size.y - 8: y = at.position.y - p.size.y - 8
		p.position = Vector2(clampf(at.get_center().x - 165, 8, size.x - 338), maxf(y, 8))
	p.custom_minimum_size.x = 330
	p.minimum_size_changed.connect(seat, CONNECT_DEFERRED)
	seat.call_deferred()
func drop_note() -> void:
	if is_instance_valid(note_): note_.queue_free()
	note_ = null
var hold_ := {}          # 누른 채 미는 중: 어느 칸을, 어디서부터
var glide := 0.0        # 손을 뗀 뒤 미끄러지는 빠르기
func drag_(e: InputEvent) -> void: # 화면 어디를 잡든 위아래로 밀면 그 칸이 넘어간다
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if not e.pressed:
			if hold_.get("on", false): glide = hold_.v if Time.get_ticks_msec() - hold_.t < 90 else 0.0
			if not hold_.get("on", false): hold_ = {}
			else: hold_.up = true
			return
		hold_ = {}
		glide = 0
		var from: Node = self
		for c in get_children(): if c.name.begins_with("leaf") and not c.is_queued_for_deletion(): from = c # 쪽지가 떠 있으면 쪽지만
		for s in from.find_children("*", "ScrollContainer", true, false):
			var z: Control = s.get_meta("zone", s)
			var bar: VScrollBar = s.get_v_scroll_bar()
			if s.is_visible_in_tree() and bar.max_value > bar.page + 1 and z.get_global_rect().has_point(e.position) and not bar.get_global_rect().has_point(e.position):
				hold_ = {"s": s, "at": e.position, "was": s.scroll_vertical, "v": 0.0, "t": 0, "y": e.position.y}
	elif e is InputEventMouseMotion and hold_ and not hold_.get("up", false) and is_instance_valid(hold_.s):
		var d: Vector2 = e.position - hold_.at
		if not hold_.get("on", false):
			if absf(d.y) < 14 or absf(d.y) < absf(d.x): return
			hold_.on = true
			hold_.at.y += signf(d.y) * 14 # 잡은 자리에서 튀지 않게
			propagate_notification(NOTIFICATION_SCROLL_BEGIN) # 누르던 단추는 없던 일로
			d = e.position - hold_.at
		var now_ := Time.get_ticks_msec()
		if now_ > hold_.t: hold_.v = lerpf(hold_.v, clampf((hold_.y - e.position.y) * 1000.0 / maxf(8, now_ - hold_.t), -4000, 4000), .5) if hold_.t else 0.0
		hold_.t = now_
		hold_.y = e.position.y
		hold_.s.scroll_vertical = int(hold_.was - d.y)
func _process(dt: float) -> void:
	if not glide: return
	if not hold_ or not is_instance_valid(hold_.s) or absf(glide) < 30:
		glide = 0
		return
	hold_.far = hold_.get("far", float(hold_.s.scroll_vertical)) + glide * dt
	hold_.s.scroll_vertical = int(hold_.far)
	glide *= exp(-dt * 4.5)

func _input(e: InputEvent) -> void:
	drag_(e)
	if note_ and now != "peek" and e.is_pressed() and (e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventKey or e is InputEventJoypadButton):
		drop_note()
		note_t = Time.get_ticks_msec()
func peek_run(id: String, at: Rect2) -> void: # 싸우다가 가진 유물을 눌렀다. 잠깐 멈추고 쪽지를 띄운다
	again = func(): act.emit("close", null)
	screen("peek", .35)
	var g := Control.new()
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var born := Time.get_ticks_msec()
	g.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and Time.get_ticks_msec() - born > 120: act.emit("peek", e.position)) # 연 손가락이 바로 닫지 않게
	add_child(g)
	peek(id, at)

func stat_text(k: String, n) -> String: return "%s +%s%s" % [D.STAT[k][0], num(n), "%" if D.STAT[k][1] else ""]

func line(to: Node, a: String, b: String, c: Color, z := 20, dim := TXT) -> void: # 이름은 왼쪽, 값은 오른쪽
	var q := row(to, 6)
	label(q, a, z, dim)
	gap(q)
	label(q, b + " ", z, c)
func given(it: Dictionary) -> Dictionary: # 장비 하나가 주는 능력치
	var o := {}
	if it: for k in it.base: o[k] = roundi(it.base[k] * D.plus(v.plus_of(it)))
	if it: for a in it.aff: o[a[0]] = o.get(a[0], 0) + roundi(a[1])
	return o
func what(it: Dictionary) -> String: return "%s %s" % [D.rank(it), D.kind_ko(it)]
func seal(to: Node, it: Dictionary, z := 20) -> Label: # 품질 딱지
	var p := PanelContainer.new()
	var c: Color = D.QUAL[D.q(it)][3]
	p.add_theme_stylebox_override("panel", box(c, 0, 5, INK, 2))
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	to.add_child(p)
	return label(p, D.quality(it), z, Color.WHITE)
func face_card(to: Node, t: String, it: Dictionary, slot: String, c: Color) -> void: # 견주는 두 장비의 머리: 그림, 이름, 등급, 품질
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(c.lerp(CREAM, .84), 0, 8, c, 3))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size.x = 10
	to.add_child(p)
	var d := col(p, 5)
	label(d, t + (" · " + D.KIND_KO[it.kind] if it and slot == "weapon" else ""), 20, c.darkened(.25), HORIZONTAL_ALIGNMENT_CENTER)
	var r := row(d, 10)
	var cell := Cell.make(it, 76, slot)
	cell.plain = true
	r.add_child(cell)
	var q := col(r, 4)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not it:
		label(q, "비어 있음", 24, DIM)
		return
	var s := row(q, 6)
	seal(s, it)
	label(s, "Lv%d" % it.ilv, 20, DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label(q, D.rank(it), 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	label(d, it.n + (" +%d" % it.plus if it.plus else ""), 24, D.tint(it).darkened(.25), HORIZONTAL_ALIGNMENT_LEFT, true)
func info(d: Node, it: Dictionary, st: Dictionary) -> void: # 장비창 오른쪽: 지금 입은 것과 고른 것을 나란히
	var on: bool = it.id in v.worn().values()
	var wear := v.at(it.slot) if not on else {}
	if on: # 입고 있는 것을 눌렀다: 한 점만 자세히
		var h := row(d, 12)
		h.add_child(Cell.make(it, 84))
		var q := col(h, 3)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(q, it.n + (" +%d" % it.plus if it.plus else ""), 24, D.tint(it).darkened(.12), HORIZONTAL_ALIGNMENT_LEFT, true).add_theme_font_override("font", B11)
		var w := row(q, 6)
		seal(w, it)
		label(w, "지금 착용 중", 20, GOOD)
		label(q, "%s · 레벨 %d" % [what(it), it.ilv], 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	else:
		var h := row(d, 8)
		face_card(h, "입은 것", wear, it.slot, Color("8a7a80"))
		face_card(h, "고른 것", it, it.slot, D.tint(it))
		var b := v.stats(it)
		var dp := v.force(b) - v.force(st)
		var tone := DIM if dp == 0 else GOOD if dp > 0 else BAD
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", box(tone.lerp(CREAM, .82), 0, 6, tone, 3))
		d.add_child(p)
		var pc := col(p, 1)
		label(pc, "입으면 전투력 %s %s" % ["▲" if dp >= 0 else "▼", num(absi(dp))], 24, tone.darkened(.15), HORIZONTAL_ALIGNMENT_CENTER)
		for k in D.SETS: for i in [2, 4]: # 세트가 깨지거나 깨어나는 것을 미리 알린다
			var a: bool = st.sets.get(k, 0) >= i
			var z: bool = b.sets.get(k, 0) >= i
			if a != z: label(pc, "%s %d세트 효과가 %s" % [D.SETS[k].n, i, "켜집니다" if z else "꺼집니다"], 20, GOOD if z else BAD, HORIZONTAL_ALIGNMENT_CENTER, true)
	if v.unsafe(it.id): label(d, "미확정: 막 보스를 잡아야 내 것이 됩니다", 20, BAD, HORIZONTAL_ALIGNMENT_LEFT, true)
	var mine := given(it)
	var old := given(wear)
	var g := col(d, 0)
	var n := 0
	for k in mine.keys() + old.keys().filter(func(x): return x not in mine): # 능력 | 지금 → 고른 것 | 차이
		var p := PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", box(Color("f6e4d4") if n % 2 == 0 else Color.TRANSPARENT, 0, 5))
		g.add_child(p)
		n += 1
		var w := row(p, 6)
		var u := "%" if D.STAT[k][1] else ""
		label(w, D.STAT[k][0], 24, TXT if k in mine else DIM).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if not on: label(w, ("%s%s" % [num(old[k]), u] if k in old else "-") + " →", 20, DIM, HORIZONTAL_ALIGNMENT_RIGHT).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		label(w, "%s%s" % [num(mine[k]), u] if k in mine else "-", 24, Color(HUE[k]) if k in mine else DIM, HORIZONTAL_ALIGNMENT_RIGHT).custom_minimum_size.x = 84
		if on: continue
		var x: int = mine.get(k, 0) - old.get(k, 0)
		label(w, "%s%s" % ["▲" if x > 0 else "▼", num(absi(x))] if x else "=", 24, GOOD if x > 0 else BAD if x < 0 else DIM, HORIZONTAL_ALIGNMENT_RIGHT).custom_minimum_size.x = 96
	gifts(d, it)
	if it.slot == "weapon" and v.plus_of(it) > it.plus: label(d, "강화 나눔: 가장 높이 강화한 무기 덕분에 +%d만큼 힘을 냅니다" % v.plus_of(it), 20, Color("b07010"), HORIZONTAL_ALIGNMENT_LEFT, true)
	if it.u: label(d, "얻는 곳: " + D.src_ko(D.UNIQ[it.u].src), 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
func gifts(d: Node, it: Dictionary) -> void:
	var on: bool = it.id in v.worn().values()
	gift_box(d, it, "특수 효과" if on else "고른 것의 특수 효과")
	if not on and v.at(it.slot): gift_box(d, v.at(it.slot), "지금 입은 것의 특수 효과", false)
func gift_box(d: Node, it: Dictionary, t: String, main := true) -> void: # 고유한 힘은 색 상자로
	if not it.u:
		if main: label(d, t + ": 없음", 24, DIM)
		return
	var c: Color = D.tint(it)
	var u := PanelContainer.new()
	u.add_theme_stylebox_override("panel", box(c.lerp(CREAM, .8 if main else .92), 0, 10, c if main else c.lerp(DIM, .5), 3))
	d.add_child(u)
	var w := col(u, 3)
	label(w, t, 24, c.darkened(.25))
	if D.UNIQ[it.u].has("set"): set_text(w, D.UNIQ[it.u].set, not main)
	else: rich(w, D.UNIQ[it.u].d, 24, TXT, false)

func detail(d: Node, it: Dictionary, brief := false) -> void:
	var c: Color = D.tint(it)
	var mid := HORIZONTAL_ALIGNMENT_CENTER
	var ic := Cell.make(it, 62 if brief else 70)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	d.add_child(ic)
	var nm := label(d, it.n + (" +%d" % it.plus if it.plus else ""), 25 if not brief else 22, c, mid, true)
	nm.add_theme_font_override("font", B11)
	var sr := row(d, 8)
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	seal(sr, it)
	label(sr, "%s · 레벨 %d" % [what(it), it.ilv], 20, DIM)
	if v.unsafe(it.id if it.has("id") else -1): label(d, "미확정: 막 보스를 잡아야 내 것이 됩니다", 20, BAD, mid, true)
	rule(d)
	for k in it.base: label(d, stat_text(k, roundi(it.base[k] * D.plus(v.plus_of(it)))), 23, TXT, mid)
	for a in it.aff: label(d, stat_text(a[0], a[1]), 20, Color("2a68e0"), mid, true)
	if it.u:
		rule(d)
		if D.UNIQ[it.u].has("set"): set_text(d, D.UNIQ[it.u].set, brief)
		else: rich(d, D.UNIQ[it.u].d, 20 if brief else 24)
		label(d, D.src_ko(D.UNIQ[it.u].src) + (" (전설 드랍)" if D.UNIQ[it.u].has("set") else ""), 20, DIM, mid)
	if it.get("id", -1) in v.worn().values(): return
	var a := v.stats()
	var b := v.stats(it)
	rule(d)
	var f := HFlowContainer.new()
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.add_theme_constant_override("h_separation", 14)
	d.add_child(f)
	var dp := v.force(b) - v.force(a)
	label(f, "바꾸면 전투력 %s%s" % ["+" if dp >= 0 else "−", num(absi(dp))], 21, GOOD if dp >= 0 else BAD)
	if brief: return
	for k in D.STAT:
		var x := roundi(b[k] - a[k])
		if x: label(f, "%s %s%s%s" % [D.STAT[k][0], "+" if x > 0 else "−", num(absi(x)), "%" if D.STAT[k][1] else ""], 20, GOOD if x > 0 else BAD)

func set_text(d: Node, k: String, brief := false) -> void: # 세트: 모은 부위와 깨어난 힘
	var mid := HORIZONTAL_ALIGNMENT_CENTER
	var n: int = v.stats().sets.get(k, 0)
	label(d, "%s (%d/4)" % [D.SETS[k].n, n], 20, D.SET_COL, mid, true)
	if not brief:
		var wear: Array = v.kit().values().map(func(i): return i.get("u", ""))
		for id in D.UNIQ: if D.UNIQ[id].get("set", "") == k: label(d, D.UNIQ[id].n, 20, D.SET_COL if id in wear else Color("b8a0a8"), mid)
	for i in [2, 4]: rich(d, "%d개: %s" % [i, D.SETS[k][i].d], 20, TXT).modulate.a = 1.0 if n >= i else .5

func reroll(it: Dictionary, at := 0, old := []) -> void: # 바꿀 줄 하나를 고르고 뽑는다. old는 방금 바뀐 줄의 예전 값
	again = func(): reroll(it, at, old)
	var c := center("reroll", 660, .8)
	var p := v.reroll_cost(it)
	at = clampi(at, 0, maxi(0, it.aff.size() - 1))
	var h := row(c, 12)
	h.add_child(Icon.make("u_dice", 48, Color.WHITE))
	title(h, "옵션 뽑기", 36)
	gap(h)
	money(panel(h, 10, "card"), v.save.gold)
	var who := row(c, 12)
	who.add_child(Cell.make(it, 72))
	var wd := col(who, 4)
	wd.alignment = BoxContainer.ALIGNMENT_CENTER
	wd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label(wd, "%s%s" % [it.n, " +%d" % it.plus if it.plus else ""], 24, D.tint(it).darkened(.25), HORIZONTAL_ALIGNMENT_LEFT, true)
	label(wd, "바꿀 옵션을 누르고 아래에서 뽑으세요", 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	var l := col(c, 6)
	for i in it.aff.size():
		var o: Array = it.aff[i]
		var hue := Color(HUE.get(o[0], "4a2036"))
		var luck := Loot.luck(it, o)
		var new_: bool = i == at and not old.is_empty()
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size.y = 62 if tall else 54
		b.name = "opt%d" % i
		b.draw.connect(func():
			var z := b.size
			var on: bool = i == at
			b.draw_style_box(box(Color("eee2ff") if on else Color("fffaf0"), 0, 8, Color("7a50d0") if on else Color("dcc4b8"), 4 if on else 2), Rect2(Vector2.ZERO, z))
			b.draw_rect(Rect2(10, 10, 8, z.y - 20), hue)
			b.draw_string(F11, Vector2(30, z.y / 2 + 11), D.STAT[o[0]][0], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, TXT)
			b.draw_string(F11, Vector2(0, z.y / 2 + 11), "+%s%s" % [num(o[1]), "%" if D.STAT[o[0]][1] else ""], HORIZONTAL_ALIGNMENT_RIGHT, z.x - 176, 24, hue)
			var w := 140.0 # 나올 수 있는 값 가운데 얼마나 좋은가
			b.draw_rect(Rect2(z.x - 156, z.y / 2 + 6, w, 12), INK)
			b.draw_rect(Rect2(z.x - 154, z.y / 2 + 8, (w - 4) * maxf(.04, luck), 8), Color("ffb020") if luck > .85 else Color("58b868") if luck > .5 else Color("b0a0a8"))
			b.draw_string(F9, Vector2(z.x - 156, z.y / 2 - 1), "새 옵션!" if new_ else "최고치" if luck >= 1 else "좋음" if luck > .85 else "괜찮음" if luck > .5 else "낮음", HORIZONTAL_ALIGNMENT_RIGHT, w, 20, Color("7a30d8") if new_ else DIM))
		b.pressed.connect(func():
			sfx.play("tap")
			reroll(it, i), CONNECT_DEFERRED)
		l.add_child(b)
		if new_: # 뽑힌 줄이 튀어나온다
			b.pivot_offset = Vector2(290, 30)
			b.scale = Vector2(1.06, 1.25)
			b.create_tween().tween_property(b, "scale", Vector2.ONE, .3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var t := "%s   →   %s" % [stat_text(old[0], old[1]), stat_text(it.aff[at][0], it.aff[at][1])] if old else "고른 옵션이 다른 종류로 바뀝니다. 뽑을수록 비싸집니다" if v.save.gold >= p else "골드가 모자랍니다"
	rich(c, t, 24 if old else 20)
	var r := row(c, 10)
	button(r, "돌아가기", redo).custom_minimum_size.x = 150
	button(r, "옵션 뽑기  %s 골드" % num(p), func():
		var was: Array = it.aff[at].duplicate()
		if v.reroll(it.id, at):
			sfx.play("forge", 1.2)
			reroll(it, at, was)
		else: reroll(it, at), true, v.save.gold < p or it.aff.is_empty()).size_flags_horizontal = Control.SIZE_EXPAND_FILL

func ask(t: String, yes: String, f: Callable, no: Callable) -> void:
	again = func(): ask(t, yes, f, no)
	var c := center("ask", 520, .84)
	label(c, t, 25, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	var r := row(c)
	button(r, "취소", no).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, yes, f, true).size_flags_horizontal = Control.SIZE_EXPAND_FILL

# ---------- 도감 ----------
static func pages() -> Array: # 도감에 실리는 모든 장비 [자리, 이름, 등급, 부위, 무기 종류, 어디서]
	var l := []
	for k in D.KINDS + D.SLOTS.slice(1): for r in 3: for x in 3: l.append([k + str(r) + ["", "b", "c"][x], D.NAMES[k][r][x], r, "weapon" if k in D.KINDS else k, k if k in D.KINDS else "", "plain"])
	for id in D.UNIQ:
		var u: Dictionary = D.UNIQ[id]
		l.append([id, u.n, u.r, u.slot, u.get("k", ""), u.src])
	return l
func found_gear() -> int: return pages().filter(func(p): return v.save.codex.has(p[0])).size()

func codex(from: Callable) -> void:
	again = func(): codex(from)
	var m := screen("codex", .6)
	var c := col(m, 10)
	var h := row(c)
	title(h, "도감", 36)
	if tall:
		gap(h)
		helper(h, "codex")
		button(h, "닫기", from).custom_minimum_size.x = 110
		h = row(c, 8)
	var tabs: Node = h
	if tall:
		tabs = shelf(c, 3)
		tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in [["gear", "장비 %d/%d" % [found_gear(), pages().size()]], ["relic", "유물 %d/%d" % [v.save.relics.size(), D.RELIC.size()]], ["combo", "시너지 %d/%d" % [v.save.combo.size(), D.COMBO.size()]], ["pet", "펫 %d/%d" % [v.save.pets.size(), D.PET.size()]], ["wins", "기록 %d/5" % v.save.won.size()], ["odds", "확률표"]]:
		var b := button(tabs, k[1], func():
			tab = k[0]
			codex(from))
		b.custom_minimum_size.x = 140 if not tall else 80
		if tall: b.add_theme_font_size_override("font_size", 20)
		if tall: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab_(b, tab == k[0])
	if not tall:
		gap(h)
		helper(h, "codex")
		button(h, "닫기", from).custom_minimum_size.x = 110
	var pn := panel(c, 22)
	pn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if turned(tab): Motion.slide(self, pn, Vector2(70, 0))
	var s := col(scroll(pn), 12)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	match tab:
		"gear": codex_gear(s)
		"relic": codex_relic(s)
		"combo": codex_combo(s)
		"wins": codex_wins(s)
		"pet": codex_pet(s)
		"odds": codex_odds(s)
func shelf(to: Node, n: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = n
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	to.add_child(g)
	return g
func entry(g: Node, id: String, name_: String, r: int, tone: Color, got: bool, sub: String, more: Callable) -> void: # 도감 한 칸. 누르면 자세한 쪽지가 뜬다
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size = Vector2(112, 128)
	b.draw.connect(func():
		var z := b.size
		Cell.frame(b, Rect2(Vector2.ZERO, z), tone, r, got)
		Art.fit(b, id, Vector2(z.x / 2, 48), 62, Color.WHITE if got else Icon.DARK)
		var t := name_ if got else "???"
		var two := [t]
		if F9.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x > z.x - 8 and " " in t: two = [t.substr(0, t.rfind(" ")), t.substr(t.rfind(" ") + 1)]
		for i in two.size(): b.draw_string(F9, Vector2(4, (114 if two.size() == 1 else 98) + i * 20), two[i], HORIZONTAL_ALIGNMENT_CENTER, z.x - 8, 20, TXT if got else DIM))
	b.pressed.connect(func():
		sfx.play("tap")
		leaf(func(d: Node):
			if got: return more.call(d)
			var ic := Icon.make(id, 120, Icon.DARK)
			ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			d.add_child(ic)
			label(d, "???", 24, DIM, HORIZONTAL_ALIGNMENT_CENTER)
			label(d, sub, 20, tone.darkened(.12), HORIZONTAL_ALIGNMENT_CENTER)
			rule(d)
			label(d, "아직 얻지 못했습니다", 24, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)), CONNECT_DEFERRED)
	g.add_child(b)
func leaf(f: Callable) -> void: # 화면 위에 뜨는 쪽지. 바깥을 누르면 닫힌다
	var w := Control.new()
	w.name = "leaf"
	w.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade_ := Button.new()
	shade_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade_.focus_mode = Control.FOCUS_NONE
	for k in ["normal", "hover", "pressed"]: shade_.add_theme_stylebox_override(k, box(Color(.15, .05, .15, .6)))
	shade_.pressed.connect(w.queue_free, CONNECT_DEFERRED)
	w.add_child(shade_)
	var mid := CenterContainer.new()
	mid.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.add_child(mid)
	var p := panel(mid, 24, "panel")
	p.custom_minimum_size.x = minf(480, get_viewport_rect().size.x - 40)
	var c := col(p, 8)
	f.call(c)
	button(c, "닫기", w.queue_free)
	add_child(w)
	if bot: return
	w.modulate.a = 0
	w.create_tween().tween_property(w, "modulate:a", 1.0, .12)
	Motion.pop(self, p, 0, .8, .26)
func origin(d: Node, src: String, r: int) -> void: # 어디서 얻나
	label(d, "기본 장비: 어디서나 나옵니다" if src == "plain" else "얻는 곳: " + D.src_ko(src), 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
func gear_leaf(d: Node, p: Array) -> void:
	var u: Dictionary = D.UNIQ.get(p[0], {})
	var tone: Color = D.SET_COL if u.has("set") else D.RCOL[p[2]]
	var ic := Icon.make("i_" + p[0], 132, Color.WHITE, Color(tone, .6))
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	d.add_child(ic)
	title(d, p[1], 30, tone, HORIZONTAL_ALIGNMENT_CENTER).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label(d, "%s %s" % ["전설 세트" if u.has("set") else D.RAR[p[2]], D.KIND_KO[p[4]] if p[4] else D.SLOT_KO[p[3]]], 24, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	rule(d)
	if u.has("set"): rich(d, "%s 2개: %s\n4개: %s" % [D.SETS[u.set].n, D.SETS[u.set][2].d, D.SETS[u.set][4].d])
	elif u: rich(d, u.d)
	else: rich(d, "특별한 효과는 없지만 옵션 %d개가 붙습니다" % D.AFF_N[p[2]])
	var base: Dictionary = D.BASE[p[4] if p[4] else p[3]]
	line(d, "기본 능력", ", ".join(base.keys().map(func(k): return D.STAT[k][0])), JADE)
	var have: Array = v.save.items.filter(func(i): return D.page(i) == p[0])
	line(d, "지금 가진 것", "%d개%s" % [have.size(), ", 최고 +%d" % have.map(func(i): return i.plus).max() if have else ""], GOLD)
	origin(d, p[5], p[2])
func pet_leaf(d: Node, id: String) -> void:
	var o: Dictionary = D.PET[id]
	var lv: int = v.pet_level(id)
	creature(d, id, 150)
	title(d, o.n, 32, D.RCOL[o.r], HORIZONTAL_ALIGNMENT_CENTER)
	label(d, "%s 펫 · 레벨 %d" % [D.RAR[o.r], lv], 24, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	rule(d)
	rich(d, D.pet_say(id, lv))
	if lv < D.PET_XP.size(): rich(d, "가장 자라면: " + D.pet_say(id, D.PET_XP.size()), 20, DIM)
func codex_gear(s: Node) -> void:
	var all := pages()
	var from := D.SRC_KO.keys()
	from.append_array(D.BOSS.keys().map(func(b): return "b_" + b).filter(func(b): return D.UNIQ.values().any(func(u): return u.src == b)))
	for src in ["plain"] + from:
		title(s, "기본 장비" if src == "plain" else D.src_ko(src), 36)
		if src.begins_with("set"):
			var k: String = D.SETS.keys()[int(src) - 1]
			rich(s, "%s 2개: %s\n4개: %s" % [D.SETS[k].n, D.SETS[k][2].d, D.SETS[k][4].d], 20, TXT, false)
		var g := shelf(s, 5 if tall else 9)
		for p in all:
			if p[5] != src: continue
			var set_: bool = src.begins_with("set")
			var got: bool = v.save.codex.has(p[0])
			entry(g, "i_" + p[0], p[1], p[2], D.SET_COL if set_ else D.RCOL[p[2]], got, "%s · %s" % ["전설 세트" if set_ else D.RAR[p[2]], D.KIND_KO[p[4]] if p[4] else D.SLOT_KO[p[3]]], gear_leaf.bind(p))
func codex_relic(s: Node) -> void:
	rich(s, "유물은 방을 정리할 때마다 상자에서 고릅니다. 한 번이라도 고르면 여기에 남습니다.", 20, TXT, false)
	for r in D.RAR.size():
		title(s, D.RAR[r], 36, D.RCOL[r])
		var g := shelf(s, 5 if tall else 9)
		for id in D.RELIC:
			var o: Dictionary = D.RELIC[id]
			if o.r == r: entry(g, "r_" + id, o.n, r, D.RCOL[r], v.save.relics.has(id), "%s 유물" % D.RAR[r], relic_info.bind(id))
func codex_combo(s: Node) -> void:
	rich(s, "짝이 맞는 유물 둘을 함께 지니면 시너지가 깨어납니다. 한 번 깨우면 여기에 남습니다.", 20, TXT, false)
	var g := shelf(s, 1 if tall else 2)
	for k in D.COMBO:
		var o: Dictionary = D.COMBO[k]
		var got: bool = v.save.combo.has(k)
		var p := panel(g, 14, "card", Color("fff0f6") if got else Color("d8c8cc"))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		var w := row(p, 8)
		for id in o.r:
			var seen_: bool = got or v.save.relics.has(id)
			var cell := relic_cell(w, id, 60, 1, Callable(), seen_)
			cell.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			if seen_: cell.pressed.connect(func(): leaf(relic_info.bind(id)), CONNECT_DEFERRED)
		var q := col(w, 4)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(q, o.n if got else "???", 24, ROSE if got else DIM)
		label(q, " + ".join(o.r.map(func(id): return D.RELIC[id].n if got or v.save.relics.has(id) else "???")), 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		if got: rich(q, o.d, 20, TXT, false)
func codex_pet(s: Node) -> void:
	rich(s, "보스가 떨어뜨린 알을 마을의 펫 목장에서 깨우면 태어납니다. 알이 안 나올 때마다 다음 보스의 확률이 %d%%씩 오릅니다." % D.EGG_UP, 20, TXT, false)
	var g := shelf(s, 5 if tall else 9)
	for id in D.PET:
		var o: Dictionary = D.PET[id]
		entry(g, "p_%s_0" % id, o.n, o.r, D.RCOL[o.r], v.save.pets.has(id), "%s%s" % [D.RAR[o.r], " · 레벨 %d" % v.pet_level(id) if v.save.pets.has(id) else ""], pet_leaf.bind(id))
func codex_wins(s: Node) -> void: # 무기마다의 완주 기록
	rich(s, "3막 보스를 잡을 때 들고 있던 무기로 기록이 남습니다. 무기마다 처음 완주하면 경험 200과 골드를 세 배로 받습니다.", 20, TXT, false)
	var g := shelf(s, 1 if tall else 2)
	for k in D.KINDS:
		var o: Dictionary = v.save.won.get(k, {})
		var p := panel(g, 14, "card", Color("fff4d0") if o else Color("d8c8cc"))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		var w := row(p, 14)
		var ic := Control.new()
		ic.custom_minimum_size = Vector2(84, 84)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ic.draw.connect(func():
			Cell.frame(ic, Rect2(0, 0, 84, 84), Color("ffc850"), 3, not o.is_empty())
			Art.fit(ic, "i_%s2" % k, Vector2(42, 42), 60, Color.WHITE if o else Icon.DARK)
			if o: Art.fit(ic, "u_medal", Vector2(68, 66), 36))
		w.add_child(ic)
		var q := col(w, 3)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(q, D.KIND_KO[k], 24, ROSE if o else DIM)
		if o:
			line(q, "완주", "%d번" % o.n, GOLD, 20)
			line(q, "가장 높은 난이도", str(o.t.max()), Color("a04ae0"), 20)
			line(q, "가장 빠른 완주", clock_text(o.time), GOOD, 20)
		else: label(q, "아직 완주하지 못했습니다", 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		label(q, "이 무기로 잡은 보스 %d" % v.tally("k_" + k), 20, DIM)
	var p := panel(g, 14, "card", Color("fff4d0"))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	var q := col(p, 3)
	label(q, "모든 모험", 24, ROSE)
	for x in [["완주", "%d번" % v.save.wins], ["끝없는 탑 최고", "%d층" % v.record()], ["가장 높은 강화", "+%d" % maxi(v.tally("top_plus"), v.save.items.reduce(func(a, i): return maxi(a, i.plus), 0))], ["부서진 장비", "%d개" % v.tally("broken")]]: line(q, x[0], x[1], GOLD, 20)
static func pct(x: float) -> String: return "-" if x <= 0 else ("%.4f%%" if x < .005 else "%.3f%%" if x < .1 else "%.2f%%" if x < 1 else "%.1f%%") % x
func table(s: Node, l: Array) -> void: # [이름, 등급마다 확률]
	var k: int = l[0][1].size()
	if tall:
		for o in l:
			label(s, o[0], 24)
			var f := flow(s, 20)
			for i in k: if o[1][i] > 0: label(f, "%s %s" % [D.RAR[i], pct(o[1][i])], 20, D.RCOL[i].darkened(.15))
		return
	var g := shelf(s, k + 1)
	g.add_theme_constant_override("h_separation", 18)
	label(g, "", 20)
	for i in k: label(g, D.RAR[i], 24, D.RCOL[i], HORIZONTAL_ALIGNMENT_RIGHT)
	for o in l:
		label(g, o[0], 20)
		for i in k: label(g, pct(o[1][i]), 24, D.RCOL[i].darkened(.15) if o[1][i] > 0 else Color("d0b8c0"), HORIZONTAL_ALIGNMENT_RIGHT)
func codex_odds(s: Node) -> void:
	var t: int = v.save.tier
	var pt: int = v.run.pity if v.run else v.save.pity
	var luck: float = v.stats().luck
	title(s, "유물 상자 (1장마다)", 36)
	table(s, [["보통 방", Loot.relic_odds("room", luck)], ["정예 · 소굴", Loot.relic_odds("elite", luck)], ["막 보스", Loot.relic_odds("boss", luck)]])
	title(s, "펫", 36)
	rich(s, "보스가 알을 떨어뜨릴 확률은 지금 %d%%입니다. 알에서는 %s가 태어납니다." % [mini(100, roundi(D.EGG + D.EGG_UP * v.save.egg_pity)) if v.save.pets or v.save.egg else 100, ", ".join(range(D.RAR.size()).map(func(i): return "%s %s" % [D.RAR[i], pct(D.PET_ODDS[i])]))], 20, TXT, false)
	title(s, "장비 (난이도 %d)" % t, 36)
	table(s, [["작은 적 (장비 %d%%)" % roundi(D.MOB_DROP * 100), "mob"], ["정예 (장비 %d%%)" % roundi(D.ELITE_DROP * 100), "elite"], ["보물 상자 · 소굴", "chest"], ["마법 솥 (살짝)", "altar"], ["마법 솥 (푹)", "altar2"], ["마법 솥 (바닥까지)", "altar3"], ["막 보스 (3개)", "boss"], ["상점 진열장", "shop"], ["장비 뽑기", "pull"], ["반짝 장비 뽑기", "fine"]].map(func(o): return [o[0], Loot.odds(o[1], t, luck, 0 if o[1] in ["shop", "pull", "fine"] else pt)]))
	rich(s, "지금 행운 %d%%와 불운 보정 +%.2f%%가 들어간 값입니다.\n전설 이상이 안 나올 때마다 전설 확률이 %s%%씩 오르고, 나오면 처음으로 돌아갑니다. 최대 %d%%." % [luck, minf(D.PITY_MAX, pt * D.PITY_STEP), D.PITY_STEP, D.PITY_MAX], 20, TXT, false)

# ---------- 판 안 ----------
func odds_row(to: Node, o: Array, from := 0) -> void: # 등급 확률 한 줄. from 등급부터
	var p := panel(to, 14, "tip")
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var r: Container = row(p, 22) if not tall else flow(p, 16)
	if tall: r.custom_minimum_size.x = get_viewport_rect().size.x - 130
	for i in o.size():
		if tall and o[i] <= 0: continue
		var q := row(r, 6)
		label(q, D.RAR[i + from], 20, D.RCOL[i + from].lightened(.35))
		label(q, pct(o[i]), 20, CREAM)

var taste := ""          # 유물 선택 창에서 살펴보는 유물
func relics(l: Array, src: String) -> void: # 상자가 열리고 유물 카드가 하나씩 뒤집힌다
	again = func(): relics(l, src)
	if taste not in l: taste = ""
	var m := screen("relics", .62)
	var c := col(m, 12)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	title(c, "유물을 고르세요", 40, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var r: BoxContainer = row(c, 20) if not tall else col(c, 14)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	var top := 0
	for id in l: top = maxi(top, D.RELIC[id].r)
	var wide := 660.0 if tall else 364.0 if l.size() < 4 else 288.0
	var high := (236.0 if l.size() < 4 else 204.0) if tall else 392.0
	var cards := []
	var fill := [Callable()]
	var s := {"left": l.size()}
	for i in l.size():
		var id: String = l[i]
		var o: Dictionary = D.RELIC[id]
		var tone: Color = D.RCOL[o.r]
		var hold := Control.new() # 카드 자리: 뒷면과 햇살을 직접 그린다
		hold.custom_minimum_size = Vector2(wide, high)
		hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hold.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		r.add_child(hold)
		var st := {"open": false, "back": 1.0, "t": randf() * 9}
		var b := button(hold, "", func():
			taste = id
			for x in cards: x.queue_redraw()
			fill[0].call())
		cards.append(b)
		b.set_meta("card", true)
		b.size = hold.custom_minimum_size
		b.z_index = 1 # 햇살이 옆 카드를 덮지 않게
		b.pivot_offset = b.size / 2
		b.add_theme_stylebox_override("normal", skin("panel", 14, Color.WHITE.lerp(tone, .12)))
		b.add_theme_stylebox_override("hover", skin("panel", 14, Color(1.08, 1.06, 1.0).lerp(tone, .2)))
		b.add_theme_stylebox_override("pressed", skin("panel", 14, Color(.88, .84, .84)))
		b.draw.connect(func():
			b.draw_rect(Rect2(18, 18, wide - 36, 42), tone)
			b.draw_rect(Rect2(18, 18, wide - 36, 6), tone.lightened(.35))
			var head: String = D.RAR[o.r]
			b.draw_string_outline(B11, Vector2(0, 51), head, HORIZONTAL_ALIGNMENT_CENTER, wide, 24, 8, tone.darkened(.5))
			b.draw_string(B11, Vector2(0, 51), head, HORIZONTAL_ALIGNMENT_CENTER, wide, 24, Color.WHITE)
			if taste == id: b.draw_rect(Rect2(6, 6, wide - 12, high - 12), Color("ff4a78"), false, 8))
		var q := col(b, 8) if not tall else col(b, 5)
		q.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		q.offset_left = 24
		q.offset_right = -24
		q.offset_top = 66
		q.offset_bottom = -18
		q.alignment = BoxContainer.ALIGNMENT_CENTER
		var done: Array = v.would(id)
		# 글이 길면 그림과 글씨를 줄여 카드 안에 다 들어가게 한다
		var room := high - 84 - 32 - (0.0 if tall else 56.0 if done or D.pairs(id) else 0.0)
		var size_ := [20, 48]
		for k in ([[24, 0], [20, 0]] if tall else [[24, 120], [24, 96], [20, 96], [24, 72], [20, 72], [20, 48]]):
			if tall_of(o.d, wide - (186 if tall else 52), k[0]) + (k[1] + 8 if k[1] else 0) <= room:
				size_ = k
				break
		var ic := Icon.make("r_" + id, 96 if tall else size_[1], Color.WHITE, Color(tone, .55))
		if tall: # 세로: 그림은 왼쪽, 글은 오른쪽
			b.add_child(ic)
			ic.position = Vector2(30, 68)
			ic.size = Vector2(96, 96)
			q.offset_left = 156
		else: q.add_child(ic)
		label(q, o.n, 24, tone.darkened(.12), HORIZONTAL_ALIGNMENT_CENTER, true).add_theme_font_override("font", B11)
		rich(q, o.d, size_[0])
		q.set_meta("words", true)
		var side := q
		if tall and (done or D.pairs(id)): # 세로에서는 시너지를 그림 밑으로 내려 글 자리를 넓힌다
			side = VBoxContainer.new()
			side.mouse_filter = Control.MOUSE_FILTER_IGNORE
			side.alignment = BoxContainer.ALIGNMENT_CENTER
			b.add_child(side)
			side.position = Vector2(12, 166)
			side.size = Vector2(140, high - 178)
		if done: # 고르면 시너지가 깨어난다
			var cp := PanelContainer.new()
			cp.add_theme_stylebox_override("panel", box(ROSE, 0, 8, INK, 3))
			side.add_child(cp)
			cp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			label(cp, "시너지 완성!" if tall else "완성! %s" % D.COMBO[done[0]].n, 20, Color("ffe070"), HORIZONTAL_ALIGNMENT_CENTER)
		elif D.pairs(id): # 함께하면 좋은 짝
			var sy := row(side, 6)
			sy.alignment = BoxContainer.ALIGNMENT_CENTER
			sy.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not tall: label(sy, "시너지 짝", 20, DIM)
			for k in D.pairs(id): peeker(sy, mate(k, id), 44)
		hold.draw.connect(func():
			if st.open and o.r >= 4: Hud.rays(hold, b.size / 2, 330 + 40 * o.r, Color(tone, .55), st.t * .6, 8 + o.r)
			if st.back > 0:
				var w := wide * float(st.back)
				var k := Rect2((wide - w) / 2, 0, w, high)
				hold.draw_rect(k, INK)
				hold.draw_rect(k.grow(-4), Color("ff8ab0"))
				if w > 60:
					hold.draw_rect(k.grow(-16), Color("ffb8d0"))
					Art.fit(hold, "u_q", b.size / 2, 96 if w > 200 else 48))
		if bot:
			st.open = true
			st.back = 0.0
			continue
		b.scale.x = 0
		b.disabled = true
		hold.create_tween().set_loops().tween_callback(func():
			st.t += .033
			if st.open and o.r >= 4: hold.queue_redraw()).set_delay(.033)
		var t := hold.create_tween()
		t.tween_interval(.2 + i * .16)
		if o.r >= 4: # 좋은 것은 뒤집히기 전에 뜸을 들이며 떤다
			t.tween_callback(func(): sfx.play("roll", 1 + o.r * .1))
			for j in 6 + (o.r - 4) * 3: t.tween_property(hold, "rotation", .03 if j % 2 else -.03, .045)
			t.tween_property(hold, "rotation", 0.0, .03)
		t.tween_method(func(x):
			st.back = x
			hold.queue_redraw(), 1.0, 0.0, .1)
		t.tween_callback(func():
			st.open = true
			sfx.play(["pick", "pick", "rare", "rare", "legend", "unique", "mythic", "mythic", "mythic"][o.r], 1 + .1 * o.r if o.r < 2 else 1.0))
		t.tween_property(b, "scale", Vector2.ONE, .22 if o.r < 4 else .35).from(Vector2(0, 1.1)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_callback(func():
			b.disabled = false
			s.left -= 1
			if s.left == 0: focus())
	# 아래 판: 고른 유물의 시너지와 먹기 단추
	var p := panel(c, 12)
	p.custom_minimum_size = Vector2(wide if tall else 1060.0, (290 if l.size() < 4 else 250) if tall else 160)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var pr: BoxContainer = col(p, 8) if tall else row(p, 18)
	var sc := scroll(pr)
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var info := col(sc, 8)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var side_: BoxContainer = col(pr, 8) if not tall else row(pr, 8)
	side_.alignment = BoxContainer.ALIGNMENT_CENTER
	var eat := button(side_, "", func(): if taste: act.emit("relic", taste), true)
	eat.custom_minimum_size.x = 250
	eat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	eat.set_meta("eat", true)
	if v.run.again > 0: # 까다로운 입맛
		var again_b := button(side_, "다시 뽑기  %d번 남음" % v.run.again, func(): act.emit("again", null), false, false, 20)
		again_b.custom_minimum_size.x = 250
		again_b.set_meta("again", true)
	fill[0] = func():
		for x in info.get_children(): x.queue_free()
		eat.text = "이 유물 먹기" if taste else "유물을 골라 주세요"
		eat.disabled = taste == ""
		if not taste:
			label(info, "유물을 누르면 어떤 유물과 시너지를 내는지,\n완성하면 어떤 힘이 생기는지 보여 줍니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
			return
		label(info, "%s의 시너지" % D.RELIC[taste].n if D.pairs(taste) else D.RELIC[taste].n, 24, D.RCOL[D.RELIC[taste].r].darkened(.12))
		if D.pairs(taste): synergy(info if tall else row(info, 14), taste)
		else: label(info, "다른 유물과 시너지는 없습니다. 적힌 힘을 그대로 얻습니다.", 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		eat.focus_mode = Control.FOCUS_ALL if pad else Control.FOCUS_NONE
		if pad: eat.grab_focus()
	fill[0].call()
	odds_row(c, Loot.relic_odds(src, v.stats().luck))
	guard()

func altar() -> void:
	again = altar
	var c := center("altar", 640)
	title(c, "수상한 마법 솥", 48 if tall else 36, Color("9a48e0"), HORIZONTAL_ALIGNMENT_CENTER)
	rich(c, "생명력을 넣습니다. 오래 저을수록 좋은 것이 나옵니다. 지금 %d%%" % roundi(100.0 * v.run.hp / v.stats().hp), 20)
	for i in D.POT.size():
		var o: Dictionary = D.POT[i]
		var ok: bool = v.run.hp > v.stats().hp * (o.hp + .02)
		var b := col(c, 6)
		button(b, "%s   생명력 -%d%%" % [o.n, roundi(o.hp * 100)] if ok else "%s   생명력이 모자랍니다" % o.n, func(): act.emit("offer", i), true, not ok)
		rich(b, o.d, 20)
		odds_row(b, Loot.odds(o.item, v.run.tier, v.stats().luck, v.run.pity).slice(2), 2)
	button(c, "지나간다", func(): act.emit("close", null))
	guard()

func shop(from := Callable()) -> void: # 던전의 떠돌이 가게와 마을 상점
	if from.is_valid(): back = from
	again = shop
	screen("shop")
	add_child(Stall.new(self))
func leave_shop() -> void:
	if v.run: act.emit("close", null)
	else: back.call()

func vista(a: int, dim: float, zoom := 1.0) -> TextureRect: # 막의 풍경을 화면 가득
	var t := TextureRect.new()
	t.texture = art("scene%d" % a)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate = Color(dim, dim, dim)
	t.pivot_offset = get_viewport_rect().size * Vector2(.5, .45)
	add_child(t)
	move_child(t, 0)
	if zoom != 1: t.create_tween().tween_property(t, "scale", Vector2.ONE * zoom, 9.0).from(Vector2.ONE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return t

func voyage(a: int, from: int) -> void: # 막 소개: 풍경, 여정 지도, 이름
	again = func(): voyage(a, from)
	screen("voyage", 0)
	var land: Dictionary = D.here(v.run)
	vista(D.land(v.run), 1.0, 1.12)
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	var s := {"t": 0.0, "gone": false}
	var go := func():
		if s.gone or s.t < .7: return
		s.gone = true
		act.emit("arrive", null)
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed: go.call())
	c.draw.connect(func():
		var z := c.size
		var t: float = s.t
		var say := func(p: Vector2, x: String, n: int, k: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0):
			c.draw_string_outline(face(n), p, x, al, w, n, 10 if n < 30 else 22, Color(INK, k.a))
			c.draw_string(face(n), p, x, al, w, n, k)
		var show := func(at: float) -> float: return clampf((t - at) * 2.6, 0, 1)
		var hop := func(at: float) -> float: # 통통 튀며 나타난다
			var u := clampf((t - at) * 2.2, 0, 1)
			return -abs(sin(u * PI * 2)) * 26 * (1 - u)
		var y := z.y - (250 if not tall else 360)
		c.draw_rect(Rect2(0, y - 24 + 300 * (1 - show.call(.1)), z.x, 420), Color(INK, .72))
		for i in int(z.x / 48) + 1: c.draw_circle(Vector2(i * 48 + 24, y - 24 + 300 * (1 - show.call(.1))), 24, Color(INK, .72))
		say.call(Vector2(70, y + 40 + hop.call(.35)), ("끝없는 탑  " if v.run.deep else "") + D.where(v.run), 36, Color(1, .88, .45, show.call(.35)))
		say.call(Vector2(66, y + 120 + hop.call(.55)), land.n, 72, Color(1, 1, 1, show.call(.55)))
		var line: String = land.say
		var cut := line.find(". ") + 1 if tall else line.length()
		say.call(Vector2(70, y + 168), line.substr(0, cut), 24, Color(1, .9, .92, show.call(1.0)))
		say.call(Vector2(70, y + 200), line.substr(cut + 1), 24, Color(1, .9, .92, show.call(1.0)))
		# 여정: 꼬마 파티시에가 다음 땅으로 걸어간다
		var k: float = show.call(.4)
		var o := Vector2(z.x - 470, 130)
		if v.run.secret: # 달빛 문 너머: 여정 지도에 없는 곳
			var p := Vector2(z.x - 170, 150) if not tall else Vector2(z.x / 2, 210)
			for i in 12: Art.put(c, "spark", p + Vector2.from_angle(t * .5 + i * TAU / 12) * (104 + 8 * sin(t * 3 + i)), Vector2.ONE * 4, t * 2, Color(1, .94, .62, k))
			Art.fit(c, "night_0", p, 48, Color(.25, .22, .5, k).lerp(Color.WHITE, smoothstep(1.4, 2.4, t) * k))
			return
		var go_on := smoothstep(.9, 2.4, t)
		var head := lerpf(maxf(from, 0), a, go_on)
		for i in 2: for j in 7: c.draw_rect(Rect2(o + Vector2(i * 180 + 50 + j * 13, -4), Vector2(8, 8)), Color(INK if i * 180 + 50 + j * 13 > head * 180 else Color.WHITE, k))
		for i in 3:
			var p := o + Vector2(i * 180, 0)
			var r := Rect2(p - Vector2(42, 42), Vector2(84, 84))
			c.draw_rect(r, Color(INK, k))
			c.draw_rect(r.grow(-5), Color(Color("ffc4d8") if i <= head + .02 else Color("b89aa8"), k))
			Art.fit(c, D.boss(v.run, i) + "_0", p, 24.0 * 72 / Atlas.AT[D.boss(v.run, i) + "_0"][3], Color(Color.WHITE if i == a and go_on >= 1 else Color(.75, .7, .75) if i < a else Color(.3, .2, .3), k))
			if i < a: for d in [Vector2(1, 1), Vector2(1, -1)]: c.draw_line(p - d * 24, p + d * 24, Color(1, .25, .4, k), 9)
			say.call(p + Vector2(-90, 72), D.here(v.run, i).n, 20, Color(1, 1, 1, k), HORIZONTAL_ALIGNMENT_CENTER, 180.0)
		var w := Hero.dress(v)
		Hero.armed(c, o + Vector2(head * 180, -46), 2 + int(t * 8) % 4 if go_on > 0 and go_on < 1 and head > 0 else int(t * 2) % 2, false, w, 2.0, Color(1, 1, 1, k)))
	var m := MarginContainer.new() # 게임패드와 손가락 모두 누를 수 있는 단추
	m.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	m.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	m.grow_vertical = Control.GROW_DIRECTION_BEGIN
	m.add_theme_constant_override("margin_right", 60)
	m.add_theme_constant_override("margin_bottom", 48)
	add_child(m)
	var b := button(m, "들어가기", go, true, false, 36)
	b.custom_minimum_size = Vector2(260, 74)
	b.modulate.a = 0
	b.create_tween().tween_property(b, "modulate:a", 1.0, .4).set_delay(1.1)
	var w := c.create_tween()
	w.tween_method(func(x):
		s.t = x
		c.queue_redraw(), 0.0, 7.0, 7.0)
	w.tween_callback(go)
	sfx.play("chest", .8)

func secured(got: Dictionary, a: int, up: bool) -> void: # 막 보스 처치: 전리품을 하나씩 펼쳐 보인다
	again = func(): secured(got, a, up)
	var m := screen("secured", .0)
	var night: bool = got.boss == "night"
	vista(D.NIGHT if night else D.land(v.run, a) if v.run else land_, .8, 1.06)
	var c := col(m, 14)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	title(c, "%s 처치!" % D.BOSS_KO[got.boss], 36, INK, HORIZONTAL_ALIGNMENT_CENTER)
	var t := title(c, "%s 전리품 확정" % ("숨은 보스" if night else D.where(v.run) if v.run else "%d막" % (a + 1)), 60 if tall and night else 72, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	t.modulate.a = 0
	t.resized.connect(func(): t.pivot_offset = t.size / 2)
	var w := t.create_tween() # 도장처럼 내려찍힌다
	w.tween_interval(.25)
	w.tween_property(t, "scale", Vector2.ONE, .2).from(Vector2.ONE * 2.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	w.parallel().tween_property(t, "modulate:a", 1.0, .12)
	w.tween_callback(func(): sfx.play("stamp"))
	rule(c)
	var pm := panel(c, 16, "card")
	pm.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var r := row(pm, 10)
	r.add_child(Icon.make("u_gold", 48, Color.WHITE))
	var g := label(r, "0", 34, GOLD)
	r.add_child(Icon.make("u_xp", 48, Color.WHITE))
	label(r, num(got.get("xp", 0)), 34, Color("2a68e0"))
	c.create_tween().tween_method(func(k): # 차르륵 올라간다
		g.text = num(got.gold * k)
		if k < 1: sfx.play("coin", .8 + k * .5), 0.0, 1.0, .9).set_delay(.5).set_ease(Tween.EASE_OUT)
	items_row(c, got.items, 78, 20)
	var f: Control = c.get_child(-1)
	for i in f.get_child_count(): # 낮은 등급부터 차례로, 좋은 것은 맨 끝에
		var k: Control = f.get_child(i)
		var n := f.get_child_count() - 1 - i
		k.pivot_offset = Vector2(39, 39)
		k.modulate.a = 0
		var q := k.create_tween()
		q.tween_interval(.7 + n * .07)
		q.tween_callback(func(): sfx.play("legend" if i < got.items.size() and i == 0 and got.items.any(func(it): return it.r >= 4) else "pick", 1.0 if i == 0 else .9 + n * .03))
		q.tween_property(k, "scale", Vector2.ONE, .22).from(Vector2.ONE * 1.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		q.parallel().tween_property(k, "modulate:a", 1.0, .1)
	var deep: int = v.run.deep if v.run else 0
	if deep:
		label(c, "새 기록! %d층" % deep if got.get("record") else "이제 쓰러져도 잃지 않습니다", 24, Color("ffe070") if got.get("record") else CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		if got.get("gift"): label(c, "%d층 기록 선물: %s" % [deep, got.gift.n], 24, D.tint(got.gift).lightened(.3), HORIZONTAL_ALIGNMENT_CENTER, true).add_theme_constant_override("outline_size", 10)
	elif night: label(c, "숨은 보스를 물리쳤습니다! 전용 신화 장비를 손에 넣었습니다.", 24, Color("ffe070"), HORIZONTAL_ALIGNMENT_CENTER, true).add_theme_constant_override("outline_size", 10)
	elif a == 2: label(c, "난이도 %d 클리어!" % v.save.last + ("  다음 난이도가 열렸습니다." if up else ""), 24, Color("ffe070"), HORIZONTAL_ALIGNMENT_CENTER)
	else: label(c, "이제 쓰러져도 잃지 않습니다. 다음 막에서 얻는 것만 걸립니다.", 24, CREAM, HORIZONTAL_ALIGNMENT_CENTER, true).add_theme_constant_override("outline_size", 10)
	c.get_child(-1).add_theme_color_override("font_outline_color", INK)
	extras(c, got)
	if v.run and v.stronger(): # 새로 얻은 것이 더 강하면 여기서 바로 입는다
		var w2 := button(c, "더 강한 장비가 있습니다! 바로 입기", func(): pass, false, false, 24)
		w2.custom_minimum_size = Vector2(440, 60)
		w2.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		w2.pressed.connect(func():
			var was := v.force(v.stats())
			v.best_set()
			act.emit("wear", null)
			sfx.play("rare")
			w2.disabled = true
			w2.text = "갈아입었습니다! 전투력 %s → %s" % [num(was), num(v.force(v.stats()))])
	var b: BoxContainer = row(c, 16) if not tall else col(c, 12)
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	if a == 2 and v.moonlit():
		button(b, "여기서 마치기", func(): act.emit("ending", null), false, false, 24).custom_minimum_size = Vector2(260, 66)
		button(b, "달빛 문으로 들어가기", func(): act.emit("moon", null), true, false, 28).custom_minimum_size = Vector2(400, 66)
	elif a == 2 and not deep: button(b, "계속", func(): act.emit("ending", null), true, false, 28).custom_minimum_size = Vector2(320, 66)
	else:
		button(b, "마을로 귀환", func(): act.emit("home", null), false, false, 24).custom_minimum_size = Vector2(260, 66)
		button(b, "%d층으로" % (deep + 1) if deep else "다음 막: %s" % D.here(v.run, a + 1).n, func(): act.emit("next", null), true, false, 28).custom_minimum_size = Vector2(380, 66)
	b.modulate.a = 0
	b.create_tween().tween_property(b, "modulate:a", 1.0, .3).set_delay(.9)
	guard()

var land_ := 0 # 방금 끝낸 막의 지역. 모험이 끝난 뒤에도 뒤에 깔 풍경을 안다
func extras(c: Node, got: Dictionary) -> void: # 알, 펫, 숨은 문
	var l := []
	if got.get("pet"): l.append(["p_%s_0" % got.pet, "%s가 따라왔습니다!" % D.PET[got.pet].n, D.RCOL[3].lightened(.45)])
	if got.get("egg"): l.append(["egg0", "펫의 알을 주웠습니다. 펫 목장에서 깨워 주세요", Color("ffe9a8")])
	if got.get("grew") and v.save.pet: l.append(["p_%s_0" % v.save.pet, "%s 성장! 레벨 %d" % [D.PET[v.save.pet].n, v.pet_level(v.save.pet)], Color("b8f0a8")])
	if got.get("medal"): l.append(["u_medal", "%s %d회 토벌! 모든 피해 +%s%%" % [D.BOSS_KO[got.boss], v.beat(got.boss), D.MEDAL_UP], Color("ffe070")])
	if got.get("master"): l.append(["w_%s2" % got.master[0], "%s 숙련 %d단계! 어떤 무기를 들어도 %s +1.5%%" % [D.KIND_KO[got.master[0]], got.master[1], "공격력" if got.master[1] % 2 else "최대 생명력"], Color("a8d0ff")])
	if got.get("wanted"): l.append([Icon.of(got.wanted), "수배범 상자: %s %s" % [D.rank(got.wanted), got.wanted.n], D.tint(got.wanted).lightened(.4)])
	if got.get("level"): l.append(["r_rainbow", "용사 레벨 %d! 수련장에서 점수를 쓰세요" % v.save.level, Color("a8f0ff")])
	if got.get("moon"): l.append(["moonbit", "숨은 문이 열리는 중 %d/%d%s" % [got.moon, D.MOON, "  문이 나타났습니다. 져도 얻은 것은 그대로입니다" if v.moonlit() else ""], Color("d8d0ff")])
	if l.is_empty(): return
	var p := panel(c, 12, "tip")
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var g := shelf(p, 1 if tall or l.size() < 3 else 2)
	g.add_theme_constant_override("h_separation", 26)
	g.add_theme_constant_override("v_separation", 4)
	for o in l:
		var r := row(g, 10)
		r.add_child(Icon.make(o[0], 36, Color.WHITE))
		var t := label(r, o[1], 20, o[2], HORIZONTAL_ALIGNMENT_LEFT, true)
		t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		t.custom_minimum_size.x = minf(face(20).get_string_size(o[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 16, 560)

static func clock_text(t: float) -> String: return "%d분 %02d초" % [int(t) / 60, int(t) % 60]
func ending() -> void: # 3막 완주: 노을 진 왕국의 잔치와 이번 모험의 기록
	again = ending
	var o: Dictionary = v.feast
	var m := screen("ending", 0)
	var t := TextureRect.new()
	t.texture = art("title_tall" if tall else "title")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.modulate = Color(.72, .66, .86)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	move_child(t, 0)
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	move_child(c, 1)
	var s := {"t": 0.0}
	c.draw.connect(func(): party(c, s.t))
	c.create_tween().set_loops().tween_callback(func():
		s.t += .033
		c.queue_redraw()).set_delay(.033)
	var b := col(m, 10)
	b.alignment = BoxContainer.ALIGNMENT_BEGIN
	if tall: gap_y(b, 60)
	title(b, "디저트 왕국을 구했다!", 72 if not tall else 48, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var say_ := func(x: String):
		var l := label(b, x, 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, true)
		l.add_theme_constant_override("outline_size", 10)
		l.add_theme_color_override("font_outline_color", INK)
	say_.call("화산의 불꽃이 잦아들고 왕국에 달콤한 바람이 돌아왔습니다.\n숨었던 이웃들이 하나둘 등불을 켭니다. 오늘 밤은 축제입니다!")
	var p := panel(b, 18, "card")
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var q := col(p, 8)
	var h := row(q, 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(Icon.make("i_%s2" % o.kind, 60, Color.WHITE))
	var x := col(h, 2)
	label(x, "%s 난이도 %d 완주" % [{"sword": "검으로", "great": "대검으로", "bow": "활로", "wand": "마법봉으로", "dual": "쌍단검으로"}[o.kind], o.tier], 24, ROSE)
	label(x, "%s · 처치 %s%s" % [clock_text(o.time), num(o.kills), " · 이 무기의 새 기록!" if o.fast else ""], 20, GOOD if o.fast else DIM)
	var g := row(q, 8)
	g.alignment = BoxContainer.ALIGNMENT_CENTER
	label(g, "이웃들의 선물", 20)
	g.add_child(Icon.make("u_gold", 24, Color.WHITE))
	label(g, "+" + num(o.gold), 24, GOLD)
	if o.first: label(q, "이 무기로 처음 완주했습니다!", 20, GOOD, HORIZONTAL_ALIGNMENT_CENTER)
	medals(q)
	if v.crowned() and o.first: label(q, "다섯 무기 모두 완주! 진정한 디저트 영웅입니다", 20, Color("a04ae0"), HORIZONTAL_ALIGNMENT_CENTER, true)
	gap_y(b, 0)
	var go := button(b, "축제로 가기", func(): act.emit("home", null), true, false, 28)
	go.custom_minimum_size = Vector2(320, 66)
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	guard()
func gap_y(to: Node, n: float) -> void:
	var o := Control.new()
	o.custom_minimum_size.y = n
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if n == 0: o.size_flags_vertical = Control.SIZE_EXPAND_FILL
	to.add_child(o)
func medals(to: Node, at := 0) -> void: # 무기마다 완주했는지. at이 있으면 그 난이도만 본다
	var r := row(to, 8)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	for k in D.KINDS:
		var ok: bool = v.save.won.has(k) and (at == 0 or at in v.save.won[k].t)
		var c := Control.new()
		c.custom_minimum_size = Vector2(52, 52)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.draw.connect(func():
			Cell.frame(c, Rect2(0, 0, 52, 52), Color("ffc850"), 2, ok)
			Art.fit(c, "i_%s1" % k, Vector2(26, 26), 36, Color.WHITE if ok else Icon.DARK)
			if ok: Art.fit(c, "u_medal", Vector2(42, 40), 24))
		r.add_child(c)
func party(c: Control, t: float) -> void: # 엔딩의 잔치: 불꽃, 색종이, 뛰노는 이웃들과 주인공
	var z := c.size
	c.draw_rect(Rect2(Vector2.ZERO, z), Color(.12, .05, .3, .25))
	Arena.sparks(c, Rect2(z.x * .04, z.y * .08, z.x * .92, z.y * .42), t, 2.4, 5)
	for i in 50:
		var u := fmod(t * (.06 + .02 * (i % 4)) + i * .173, 1.0)
		c.draw_set_transform(Vector2(fmod(i * 97.0 + sin(t + i) * 24, z.x), u * (z.y + 40) - 20), t * (1 + i % 3) + i)
		c.draw_rect(Rect2(-7, -2.5, 14, 5), Arena.PEN[i % 6])
	c.draw_set_transform(Vector2.ZERO)
	var y := z.y - (118.0 if not tall else 150.0)
	var k := 2.4
	var l := ["jelly", "espresso", "macaron", "choco", "cookie", "waffle", "donut", "brownie", "mochi", "pop"]
	var wide := z.x / (l.size() + 3.0)
	for i in l.size():
		var x := wide * (i + .8 + (2.4 if i >= l.size() / 2 else 0.0))
		var hop := absf(sin(t * 5 + i * 1.1)) * 26
		var q := Vector2(x, y - (18.0 if i % 2 else 0.0))
		Art.put(c, "shade", q, Vector2(k, k) * .9, 0, Color(.2, .05, .2, .3))
		Art.put(c, "%s_%d" % [l[i], int(t * 5 + i) % 2], q - Vector2(0, hop), Vector2(k if x < z.x / 2 else -k, k))
	for i in 3: Art.put(c, "%s_0" % D.boss({"boss": [0, 0, 0]}, i), Vector2(z.x * [.16, .84, .3][i], y - 56), Vector2(k, k) * .55 * (1 + .03 * sin(t * 4 + i)))
	var w := Hero.dress(v)
	Art.put(c, "feast", Vector2(z.x / 2 + 74 * k / 3, y - 20), Vector2(k, k) * .9)
	Art.put(c, "shade", Vector2(z.x / 2 - 60, y), Vector2(k, k), 0, Color(.2, .05, .2, .3))
	Hero.armed(c, Vector2(z.x / 2 - 60, y - absf(sin(t * 5)) * 30), int(t * 4) % 2, false, w, k)

func fallen(lost: Dictionary, sum: Dictionary) -> void: # 사망 정산
	again = func(): fallen(lost, sum)
	var c := center("fallen", 820, .2)
	vista(sum.land, .3).modulate = Color(.62, .5, .66)
	title(c, "배탈이 났어요...", 60 if tall else 48, Color("7a5ad0"), HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "%s · %s · 처치 %d · %d분 %02d초" % ["끝없는 탑" if sum.deep else "난이도 %d" % sum.tier, sum.where, sum.kills, int(sum.time) / 60, int(sum.time) % 60], 21, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	if sum.by[1]: label(c, "%s%s에 %s 피해를 입고 쓰러졌습니다" % [sum.by[0] + "의 " if sum.by[0] else "", sum.by[1], num(sum.by[2])], 22, Color("c8601c"), HORIZONTAL_ALIGNMENT_CENTER, true)
	label(c, "잃은 것 (%s 미확정)" % sum.where, 22, BAD, HORIZONTAL_ALIGNMENT_CENTER)
	var r := row(c)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	money(r, lost.gold)
	if lost.items: items_row(c, lost.items, 54 if tall else 46, 12)
	label(c, "지킨 것 (앞서 확정)", 22, GOOD, HORIZONTAL_ALIGNMENT_CENTER)
	var won: Array = sum.won.map(func(i): return v.find(i)).filter(func(i): return not i.is_empty())
	if won or sum.wong:
		var q := row(c)
		q.alignment = BoxContainer.ALIGNMENT_CENTER
		q.add_child(Icon.make("u_gold", 34, Color.WHITE))
		label(q, num(sum.wong), 24, GOLD)
		if won: items_row(c, won, 54 if tall else 46, 12)
	else: label(c, "이번 판에는 확정한 전리품이 없습니다. 원래 장비는 그대로입니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	var np := panel(c, 14, "card", Color("fff0c8"))
	var nr := row(np, 12)
	nr.alignment = BoxContainer.ALIGNMENT_CENTER
	nr.add_child(Icon.make("u_xp", 48, Color.WHITE))
	var nt := col(nr, 2)
	label(nt, "경험 +%d" % sum.xp, 24, Color("2a68e0"))
	label(nt, "레벨 %d → %d!  점수 %d점을 얻었습니다" % [sum.level, v.save.level, v.save.level - sum.level] if v.save.level > sum.level else "용사 레벨 %d · 져도 경험은 남습니다" % v.save.level, 20, GOOD if v.save.level > sum.level else DIM, HORIZONTAL_ALIGNMENT_LEFT, tall)
	var br := row(c, 14)
	for o in [["마을로", "home", null, false], ["바로 다시 도전", "retry", [sum.base, sum.deep > 0], true]]:
		var b := button(br, o[0], func(): act.emit(o[1], o[2]), o[3], false, 24)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 62 if tall else 54
	guard()

func paused() -> void:
	again = paused
	var c := center("paused", 460)
	title(c, "일시정지" if v.run else "메뉴", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	button(c, "계속하기", func(): act.emit("close", null), true)
	button(c, "장비", func(): gear(paused))
	button(c, "설정", func(): options(paused))
	if not v.run: button(c, "첫 화면으로", func(): act.emit("title", null))
	if v.run: button(c, "포기하고 마을로", func(): ask("이번 막에서 얻은 장비와 골드를 잃습니다. 포기할까요?", "포기", func(): act.emit("quit", null), paused))
	if DisplayServer.is_touchscreen_available(): label(c, "왼쪽 화면 어디든 끌어 이동 · 적에게 다가가면 자동 공격\n오른쪽 단추: 분홍 공격, 파랑 대시, 보라 기술, 노랑 궁극기", 18, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	else: label(c, "이동 WASD · 공격 J/왼클릭 · 대시 Space\n기술 K, L (Q, E) · 궁극기 I (R) · 가방 Tab\n게임패드: X 공격 · A 대시 · Y, B 기술 · RB 궁극기", 18, DIM, HORIZONTAL_ALIGNMENT_CENTER)

func options(from: Callable) -> void:
	again = func(): options(from)
	var c := center("options", 460 if tall else 900)
	title(c, "설정", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var o: Dictionary = v.save.opt
	var g := shelf(c, 1 if tall else 2)
	for k in ["h_separation", "v_separation"]: g.add_theme_constant_override(k, 14)
	for k in [["sound", "효과음"], ["music", "음악"], ["shake", "화면 흔들림과 진동"], ["num", "피해 숫자"], ["auto", "터치 자동 공격"], ["wear", "강한 장비 자동 장착"], ["low", "낮은 화질 (느린 기기용)"]]:
		button(g, "%s: %s" % [k[1], "켬" if o.get(k[0], true) else "끔"], func():
			o[k[0]] = not o.get(k[0], true)
			v.write()
			act.emit("opt", null)
			options(from)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(g, "자동 정리: " + melt_name(), func(): tidy(func(): options(from))).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not v.run: button(g, "저장 옮기기", func(): move(func(): options(from))).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(c, "닫기", from, true)
