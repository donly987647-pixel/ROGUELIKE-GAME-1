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
const INK := Color("1f1830")   # 테두리와 짙은 글씨
const TXT := Color("f2e6ec")   # 어두운 판 위의 글씨
const PLUM := Color("3a2636")  # 판의 바탕
const DIM := Color("b8a4b4")
const ROSE := Color("ffd88a")  # 제목
const GOLD := Color("ffc23c")
const JADE := Color("5ce0c0")
const GOOD := Color("74e07c")
const BAD := Color("ff6a58")
const CREAM := Color("f9f0de")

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
const CANDY := ["btn", "red", "sun", "blue", "grape", "gold", "mint", "gray", "sel"]
static func skin(n: String, pad := 0, tint := Color.WHITE) -> StyleBoxTexture: # 늘려 쓰는 틀
	var k := "%s%d%s" % [n, pad, tint.to_html()]
	if not arts.has(k):
		var s := StyleBoxTexture.new()
		s.texture = art(n)
		s.set_texture_margin_all(CUT.get(n, 18))
		if n.get_slice("_", 0) in CANDY: # 과자 단추: 가로는 24씩 이어 붙여 무늬가 늘어지지 않는다
			s.texture_margin_left = 24
			s.texture_margin_right = 24
			s.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		s.set_content_margin_all(pad)
		s.modulate_color = tint
		arts[k] = s
	return arts[k]

# 설명에서 능력과 숫자를 색으로 칠한다
const TONE := [
	["대시 회복 속도", "5cd8e0"],
	["생명력|회복|일어선다", "72dc7c"], ["공격력", "ff6478"], ["치명타 확률|치명타 피해|치명타", "ffa040"], ["모든 피해", "ff6478"], ["받는 피해|막아", "c89cff"], ["방어력", "a8b4d8"],
	["스킬 피해|스킬|궁극기|재사용 시간|재사용 단축", "6cb4ff"], ["공격 속도|이동 속도|대시 회복 속도|대시한|대시할|대시로|대시 횟수|대시를|대시", "5cd8e0"], ["골드 획득|골드|상점 가격", "b87400"], ["행운", "3a9a10"],
	["번개", "ffd84a"], ["얼음 폭발|얼음|얼린다|얼리고|느리게|느려진다", "6cccff"], ["불태운다|불길|태운다", "ff8a4c"], ["크림 유령|크림 물결|충격파|별똥별|블랙홀|분신|도넛 3개|사탕 4발|팝콘처럼|톡톡 폭탄|폭탄|꿀벌|젤리가|쫓아가|쏟아진|유도|화살 3발|바로 처치|폭발한다|폭발시킨다|폭발", "c02ac0"],
	["[+\\-]?\\d+(?:\\.\\d+)?(?:%|배|초|번째|번|명|장|발|개)?|절반", "ffd070"],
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
	for k in ["grabber", "grabber_highlight", "grabber_pressed"]: t.set_stylebox(k, "VScrollBar", box(Color("8c9cc0"), 0, 0, INK, 3))
	var bg := box(Color("261a30"), 0)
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
func title(to: Node, t: String, z := 40, c := ROSE, al := HORIZONTAL_ALIGNMENT_LEFT) -> Label: # 큰 글씨. 판 위에서는 밝은 색만, 풍경이나 벽지 위에서는 흰 글씨에 얇은 테
	var l := label(to, t, maxi(z, 29), c, al)
	z = maxi(roundi(z * 1.12), 32)
	l.add_theme_font_override("font", BIG)
	l.add_theme_font_size_override("font_size", z)
	var p := to
	while p and p != self and not p.has_meta("light"): p = p.get_parent()
	if p and p != self: l.add_theme_color_override("font_color", c.lightened(clampf(.62 - c.get_luminance(), 0, .5)))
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
# 하는 일마다 단추의 빛깔과 그림이 정해져 있다: [글의 시작, 빛깔, 그림]. 빨강은 앞으로 나아가는 일에만 쓴다
const ROLE := [["다음 막|바로 다시", "red", ""], [".*: 끔$", "gray", ""], [".*: .*", "btn", ""], ["강화|두드리기", "blue", "u_hammer"], ["합성|일괄", "blue", "u_join"], ["분해|장비 분해|모두 분해|골라 분해|분해하기|\\d+개 분해", "gold", "u_stone"], ["다시 진열|다시 뽑기|옵션|바꾸기", "grape", "u_dice"], ["두근두근|뽑기|돌리기|\\d+번 ", "grape", "q_gacha"],
	["자동 정리", "mint", "q_stash"], ["잠금|풀기", "gray", "u_lock"], ["닫기|돌아가기|취소|나가기|그만|건너뛰기|이대로", "gray", ""], ["사기|얻기", "gold", "u_gold"],
	["착용|꺼내 입기", "", "i_armor1"], ["특수 효과", "btn", "u_power"], ["전투력", "btn", "u_power"], ["가장 강하게|더 강한", "mint", "u_up"], ["알아서", "mint", "u_up"], ["깨우기|모두 깨우기", "mint", "q_pet"], ["쉬게", "gray", "q_pet"], ["가방으로", "btn", "u_bag"], ["이어서|계속|마을로|달빛", "", "q_gate"], ["허수아비", "btn", "q_dojo"], ["포기|끔|지나간다|첫 화면", "gray", ""], ["출발|오르기|들어가기", "", "q_gate"], ["보상 받기", "", "u_chest"], ["전리품 표", "btn", "u_boss"], ["케이크 탑", "btn", "u_tower"], ["상점", "btn", "u_shop"]]
static var roles := []
static func role(t: String) -> Array:
	if roles.is_empty(): for o in ROLE: roles.append([RegEx.create_from_string("^(?:%s)" % o[0]), o[1], o[2]])
	for o in roles: if o[0].search(t): return [o[1], o[2]]
	return ["", ""]
static var sheet_: Image
static func sign_(n: String, big := 34.0) -> Texture2D: # 단추에 붙는 그림
	var k := "sign %s%d" % [n, big]
	if not arts.has(k):
		if sheet_ == null: # 도트가 흐려지지 않게 미리 키워 둔다
			sheet_ = Art.tex.get_image()
			if sheet_.is_compressed(): sheet_.decompress()
		var a: Array = Atlas.AT[n]
		var i := sheet_.get_region(Rect2i(a[0], a[1], a[2], a[3]))
		var z := big / maxi(a[2], a[3])
		i.resize(roundi(a[2] * z), roundi(a[3] * z), Image.INTERPOLATE_NEAREST)
		arts[k] = ImageTexture.create_from_image(i)
	return arts[k]
func dress(b: Button, k: String, pad_ := 14) -> void: # 단추의 빛깔
	b.set_meta("tone", k)
	b.set_meta("pad", pad_)
	var more: float = b.get_meta("fee", 0.0) # 값표가 앉을 자리
	for x in [["normal", k], ["hover", k + "_h"], ["pressed", k + "_p"], ["disabled", "btn_x"]]:
		var s := skin(x[1], pad_)
		if more:
			s = s.duplicate()
			s.content_margin_right = pad_ + more
		b.add_theme_stylebox_override(x[0], s)
	var pale: bool = k == "sel"
	for x in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(x, INK if pale else Color.WHITE)
	b.add_theme_color_override("font_outline_color", INK)
	b.add_theme_constant_override("outline_size", 6 if not pale and not b.disabled else 0)
func tab_(b: Button, on: bool, pad_ := 14) -> Button: # 지금 펼친 쪽은 흰색. 누르면 일이 벌어지는 빨강과 섞이지 않게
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
const FEE := {"u_gold": [Color("ffe070"), "G"], "u_stone": [Color("a8dcff"), "개"], "u_scroll": [Color("ffd8a0"), "장"]}
static func fee_wide(t: String, ic: String, z: int) -> float: return 22 + z + face(z).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x + F9.get_string_size(FEE[ic][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 6
static func fee_draw(c: CanvasItem, r: Rect2, t: String, ic: String, z: int, poor := false, dim := 1.0) -> void: # 값표: 어두운 홈 안에 [그림, 도트 숫자, 작은 단위]. 값은 어디서나 이 모양이다
	var o := c.draw_rect.bind(Color(INK, .92 * dim))
	o.call(r.grow_individual(-3, 0, -3, 0))
	o.call(r.grow_individual(0, -3, 0, -3))
	c.draw_rect(r.grow_individual(-3, -r.size.y + 6, -3, -3), Color(1, 1, 1, .1 * dim))
	Art.fit(c, ic, Vector2(r.position.x + 8 + z / 2.0, r.get_center().y), z + 2, Color(1, 1, 1, dim))
	var x := r.position.x + 12 + z
	var y := base(r, z)
	c.draw_string(face(z), Vector2(x, y), t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color("ff9a8a") if poor else Color(FEE[ic][0], dim))
	c.draw_string(F9, Vector2(x + face(z).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x + 5, y), FEE[ic][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(.92, .86, .9, .85 * dim))
func fee(b: Button, n: int, ic := "u_gold", sign_of := "", z := 24) -> Button: # 단추에 값표를 단다. 하는 일은 굵은 고딕, 값은 오른쪽 홈 안의 도트 숫자. 받는 값에는 +를 붙인다
	var t := sign_of + Stall.short(n)
	var w := fee_wide(t, ic, z)
	if not b.has_meta("fee"): b.draw.connect(func():
		var v_: Array = b.get_meta("fee_")
		var wide: float = b.get_meta("fee") - 8.0
		var h: float = minf(v_[2] + 14, b.size.y - 18)
		fee_draw(b, Rect2(b.size.x - b.get_meta("pad") - wide, (b.size.y - h) / 2 - 2, wide, h), v_[0], v_[1], v_[2], b.disabled and v_[3], .8 if b.disabled else 1.0))
	b.set_meta("fee", w + 8)
	b.set_meta("fee_", [t, ic, z, sign_of == ""])
	if role(b.text)[1] == ic: b.icon = null # 금화나 강화석이 두 번 나오지 않게
	dress(b, b.get_meta("tone"), b.get_meta("pad"))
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
		for i in n: c.draw_rect(Rect2((c.size.x - n * 24) / 2 + i * 24 + 6, 4, 12, 4), [Color("d8a048"), Color("ffc850"), Color("7ad0f0"), Color("9ae07a")][i % 4]))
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
	var c := Color("42293c") if q and q != self else Color("261a30")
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
const GHOST := ["gear", "wear", "codex", "dojo", "help", "drops", "guide"] # 닫을 때 스르르 사라지는 창
var page := ""          # 지금 창에서 펼쳐 둔 쪽
func turned(k: String) -> bool: # 같은 창에서 다른 쪽을 펼쳤나
	var was := page
	page = now + "/" + k
	return not bot and was.begins_with(now + "/") and was != page
var sway := 0           # 마을의 탭을 바꾸는 중: 새 탭이 오른쪽이면 1, 왼쪽이면 -1
func clear(next := "") -> void:
	if sway and not bot and not v.save.opt.low and next in ["", "gear"] + Dock.ROOM.keys():
		var l := get_children().filter(func(c): return c.has_meta("sheet") and not (next and c.has_meta("wall")))
		for c in l: remove_child(c)
		if l: Motion.away(self, l, sway)
	elif not bot and now in GHOST and now != next and next not in ["ask", "reroll", "fitting"] and not v.save.opt.low:
		var l := []
		for c in get_children(): if c.has_meta("sheet"): l.append(c)
		for c in l: remove_child(c)
		if l: Motion.ghost(self, l)
	if now != next: page = ""
	if next == "": sway = 0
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
		if b.text in ["닫기", "돌아가기", "취소", "나가기", "계속하기"]:
			b.pressed.emit()
			return
func wall() -> Control: # 다 덮는 메뉴의 벽지: 천천히 흐르는 체크무늬
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	c.draw.connect(func():
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("2c3350"))
		for y in int(c.size.y / 60) + 1: for x in int(c.size.x / 60) + 1: if (x + y) % 2 == 0: c.draw_rect(Rect2(x * 60, y * 60, 60, 60), Color("313958"))
		for x in int(c.size.x / 60) + 1:
			c.draw_circle(Vector2(x * 60 + 30, 0), 30, Color("6c4c78")) # 위에서 흘러내린 캐러멜
			c.draw_rect(Rect2(x * 60 + 22, 0, 16, 34 + (x * 7 % 4) * 7), Color("6c4c78"))
			c.draw_circle(Vector2(x * 60 + 30, 34 + (x * 7 % 4) * 7), 8, Color("6c4c78")))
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
	var bare := get_children().filter(func(c): return c.has_meta("wall")).is_empty() # 마을에서 곧장 들어왔다
	var aside := now in ["ask", "reroll", "fitting"] # 잠깐 물어본 뒤 돌아온 것이면 조용히
	var at := picks().find(get_viewport().gui_get_focus_owner()) if pad and now == id else -1
	clear(id)
	now = id
	focus.call_deferred(at)
	if id in Hud.FULL:
		add_child(wall())
		get_child(-1).set_meta("sheet", true)
		get_child(-1).set_meta("wall", true)
	else:
		var r := ColorRect.new()
		r.color = Color(.07, .06, .14, dim)
		r.set_meta("sheet", true)
		r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if dim <= 0: r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(r)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["left", "right"]: m.add_theme_constant_override("margin_" + k, 36 if not tall else 12)
	for k in ["top", "bottom"]: m.add_theme_constant_override("margin_" + k, 22)
	if docked(): # 마을의 창에는 아래에 탭이 늘 떠 있다
		m.add_theme_constant_override("margin_top", 16 if not tall else 22)
		m.add_theme_constant_override("margin_bottom", roundi(Dock.high(get_viewport_rect().size)) + 16)
	m.set_meta("sheet", true)
	add_child(m)
	if docked(): Dock.put(self)
	var way := sway
	sway = 0
	if way and not v.save.opt.low:
		Motion.glide(self, get_children().filter(func(c): return c.has_meta("sheet") and (bare or not c.has_meta("wall"))), way)
	elif aside and id in Hud.FULL: pass
	elif new and id in Hud.FULL: Motion.enter.call_deferred(self, m)
	elif new: arrive(m)
	return m
func lower(n: Control) -> void: # 세로 화면: 자주 누르는 줄은 엄지가 닿는 아래쪽, 내용의 밑으로 내린다
	if not tall: return
	var id := n.get_instance_id()
	(func():
		var x := instance_from_id(id) as Control
		if x and x.get_parent(): x.get_parent().move_child(x, -1)).call_deferred()
var at_home := Callable()
var den := "bag"        # 장비 창을 어디로 들어왔나: bag 가방, smith 대장간
func docked() -> bool: return v.run.is_empty() and (now == "gear" or Dock.ROOM.has(now)) and at_home.is_valid() and at_home.call()
func center(id: String, w: float, dim := .72) -> VBoxContainer: # 가운데 판
	var m := screen(id, dim)
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	var p := panel(c, 36 if not tall else 28, "panel")
	p.custom_minimum_size.x = minf(w, get_viewport_rect().size.x - 24)
	return col(p, 14)
func money(to: Node, gold: int) -> void:
	var b := chip(to, "u_gold", gold)
	if v.run or gold != v.save.gold: return
	if purse >= 0 and purse != gold: Motion.roll(self, b, purse, gold, func(n): return gp(n), .8 if gold > purse else .4)
	purse = gold
	if coin_at != Vector2.INF: Motion.coins.call_deferred(self, coin_at, to)
	coin_at = Vector2.INF
static func gp(n) -> String: return num(n) + " G"
const PURSE := {"u_gold": Color("ffd23f"), "u_stone": Color("a8dcff"), "u_scroll": Color("ffd8a0")}
func chip(to: Node, id: String, n) -> Button: # 가진 것 하나. 누르면 무엇인지 알려 준다
	var b := Button.new()
	b.text = gp(n) if id == "u_gold" else num(n)
	b.icon = sign_(id)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	b.add_theme_font_override("font", F11)
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_constant_override("h_separation", 6)
	for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, PURSE[id])
	for k in [["normal", 0.0], ["hover", .12], ["pressed", .2]]: b.add_theme_stylebox_override(k[0], box(Color(1, 1, 1, k[1]), 6, 4))
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func():
		sfx.play("tap")
		leaf(about_.bind(id)), CONNECT_DEFERRED)
	to.add_child(b)
	return b
const ABOUT := {
	"u_gold": ["골드", "왕국 어디서나 쓰는 돈입니다. 쓰러져도 잃지 않습니다.", [["얻는 곳", "몬스터 처치, 상자, 현상수배"], ["쓰는 곳", "뽑기, 상점, 옵션 뽑기"]]],
	"u_stone": ["강화석", "장비를 강화할 때 드는 돌입니다. 등급과 강화가 높을수록 많이 듭니다. 쓰러져도 잃지 않습니다.", [["얻는 곳", "장비 분해, 정예와 보스, 광산 방, 상점"], ["쓰는 곳", "장비 강화"]]],
	"u_scroll": ["파괴방지 주문서", "강화에 실패해도 장비가 부서지지 않게 막아 줍니다. 5강부터는 실패하면 부서질 수 있습니다.", [["얻는 곳", "보스, 상점"], ["쓰는 곳", "높은 강화"]]]}
func about_(d: Node, id: String) -> void:
	var o: Array = ABOUT[id]
	var ic := Icon.make(id, 110, Color.WHITE, Color(PURSE[id], .5))
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	d.add_child(ic)
	title(d, o[0], 32, PURSE[id], HORIZONTAL_ALIGNMENT_CENTER)
	var n: int = {"u_gold": v.save.gold, "u_stone": v.save.stone, "u_scroll": v.save.scroll}[id]
	label(d, "가진 것  %s" % (gp(n) if id == "u_gold" else num(n) + "개"), 24, TXT, HORIZONTAL_ALIGNMENT_CENTER)
	rule(d)
	label(d, o[1], 20, TXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	for x in o[2]:
		var r := row(d, 12)
		label(r, x[0], 20, GOLD)
		label(r, x[1], 20, TXT, HORIZONTAL_ALIGNMENT_LEFT, true).size_flags_horizontal = Control.SIZE_EXPAND_FILL
func coin_note(id: String) -> void: # 마을에서 골드나 강화석을 눌렀다
	again = func(): coin_note(id)
	var c := center("coin", 480, .5)
	about_(c, id)
	button(c, "닫기", func(): act.emit("close", null))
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
	for i in mini(top, l.size()):
		var k := Cell.make(l[i], z)
		k.pressed.connect(func(): inspect(l[i])) # 누르면 자세히
		f.add_child(k)
	if l.size() > top: label(f, "외 %d개" % (l.size() - top), 22, DIM)

func inspect(it: Dictionary) -> void: # 전리품 하나를 자세히
	sfx.play("tap")
	leaf(func(d): detail(d, it, not tall))

# ---------- 마을 ----------
func unfinished() -> void: # 던전에 두고 온 모험
	again = unfinished
	var c := center("unfinished", 600)
	title(c, "모험이 기다립니다", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var s := "%s %s" % [D.where(v.run), "보스 처치 후" if v.run.phase == "camp" else "보스" if v.run.room == D.rooms(v.run) else "%d번째 방" % (v.run.room + 1)]
	label(c, "난이도 %d, %s에서 멈췄습니다" % [v.run.tier, s], 24, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	button(c, "이어서 모험", func(): act.emit("resume", null), true, false, 36).custom_minimum_size.y = 78
	button(c, "포기하고 마을에 남기", func(): ask("이번 막에서 주운 장비의 절반을 무작위로 잃습니다. 골드는 들고 갑니다. 포기할까요?", "포기", func(): act.emit("quit", null), unfinished))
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
	label(c, "던전 입구나 기록 탭에서 골라 쓸 수 있습니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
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
		Art.put(c, "p_%s_%d" % [id, int(s.t * 4) % 2 if live else 0], Vector2(z / 2, z * .86 - up), Vector2.ONE * Ranch.big(id, z * .82), 0, Color.WHITE if got else Icon.DARK))
	if live and got: c.create_tween().set_loops().tween_callback(func():
		s.t += .05
		c.queue_redraw()).set_delay(.05)
	to.add_child(c)
	return c
func ranch() -> void: gear(Callable(), "pet")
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
func gacha(from := Callable(), kind := "") -> void: # 상점의 뽑기 쪽
	if from.is_valid(): gone = from
	elif now not in ["gacha", "shop"] or not gone.is_valid(): gone = func(): act.emit("close", null)
	again = gacha
	var old := find_child("gacha", false, false)
	if kind == "": kind = old.kind if old else "gear"
	if old and old.st != "idle": return
	screen("gacha")
	var g := Gacha.new(self, kind)
	g.name = "gacha"
	g.close = func(): gone.call()
	add_child(g)
func market(to: Control, on: String) -> void: # 상점과 뽑기를 오가는 쪽
	for k in ["shop"] + Gacha.kinds(v):
		var b := button(to, "상점" if k == "shop" else D.GACHA[k].n, func():
			if k == "shop": shop()
			else: gacha(back, k), false, false, 22)
		tab_(b, k == on, 8)
		b.custom_minimum_size = Vector2(130, 56 if not tall else 62)
		if tall: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	rich(b, D.pet_say(o.id, o.lv) if o.new else "또 만났네요! 다 자란 친구라 대신 %s G를 얻었습니다" % num(o.gold) if o.has("gold") else "또 만났네요! 레벨 %d → %d" % [o.was, o.lv])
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

func hunt() -> void: Gate.open(self) # 난이도와 무기 고르기
static func times(x: float) -> String: return "×%.1f" % x if x < 1000 else "×" + num(x)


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
		if main and not off: # 첫 화면의 큰 단추는 빨강 대신 귤빛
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
	if tall and r.get_child_count() == 1: r.get_child(0).custom_minimum_size.x = 400
	elif tall: for o in r.get_children(): # 나란한 단추가 화면보다 넓어지지 않게 나눠 갖는다
		o.custom_minimum_size = Vector2(0, 66)
		o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		o.add_theme_font_size_override("font_size", 28)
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
	label(h, "Lv.%d" % v.save.level, 24, Color("6cb4ff")).add_theme_font_override("font", B11)
	label(h, D.COSTUME[v.save.costume].n, 20, Color("ffc84a")).size_flags_vertical = Control.SIZE_SHRINK_CENTER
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
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.name = "worn_" + s
		c.pressed.connect(func(): about(c, func(d: Node):
			if c.it: detail(d, c.it, true)
			else:
				label(d, D.SLOT_KO[s], 24, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
				label(d, "아직 입은 것이 없습니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)))
		g.add_child(c)
	var pet := Button.new() # 마지막 칸은 펫
	pet.flat = true
	pet.name = "worn_pet"
	pet.focus_mode = Control.FOCUS_NONE
	pet.custom_minimum_size = Vector2(56, 56)
	pet.pressed.connect(func(): about(pet, func(d: Node):
		var id: String = v.save.pet
		label(d, "%s · 레벨 %d" % [D.PET[id].n, v.pet_level(id)] if id else "펫", 24, D.RCOL[D.PET[id].r].lightened(.22) if id else ROSE, HORIZONTAL_ALIGNMENT_CENTER, true).add_theme_font_override("font", B11)
		if id: label(d, D.RAR[D.PET[id].r] + " 펫", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
		rich(d, D.pet_say(id, v.pet_level(id)) if id else "아직 함께 다니는 펫이 없습니다", 20, TXT)))
	pet.draw.connect(func():
		var id: String = v.save.pet
		Cell.frame(pet, Rect2(Vector2.ZERO, pet.size), D.RCOL[D.PET[id].r] if id else Color("5c4a5c"), D.PET[id].r if id else 0, id != "")
		Art.fit(pet, "p_%s_0" % id if id else "egg0", pet.size / 2, 40, Color.WHITE if id else Color(.3, .15, .25, .22)))
	g.add_child(pet)
	var q: Container = shelf(all, 3) if tall else col(all, 1)
	for k in ["atk", "hp", "armor", "crit", "aspd", "luck"] if tall else ["atk", "hp", "armor", "crit", "critd", "aspd", "luck"]:
		var b := col(q, 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line(b, D.STAT[k][0], num(roundi(st[k])) + ("%" if D.STAT[k][1] else ""), Color(HUE.get(k, "ff6478")), 20)
func about(from: Control, fill: Callable) -> void: # 첫 화면에서 누른 칸의 정보 쪽지. 아무 데나 누르면 닫힌다
	drop_note()
	sfx.play("tap")
	var back := Control.new()
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.z_index = 5
	back.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: drop_note())
	add_child(back)
	note_ = back
	var p := panel(back, 16)
	p.name = "about"
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.custom_minimum_size.x = 380
	var d := col(p, 6)
	fill.call(d)
	var at := from.get_global_rect()
	var seat := func(): # 가로는 정보 카드 오른쪽, 세로는 칸 위쪽
		p.size = Vector2(380, 0)
		var q := Vector2(at.get_center().x - 190, at.position.y - p.size.y - 10) if tall else Vector2(356, at.position.y - p.size.y * .3)
		p.position = q.clamp(Vector2(8, 8), (size - p.size - Vector2(8, 8)).max(Vector2(8, 8)))
	seat.call()
	seat.call_deferred()
	Motion.pop(self, p, 0, .8, .14)
const BAIT := ["i_sword1", "i_buttonring", "u_gold", "i_popcornhat", "i_windblade", "u_stone", "i_armor2c", "i_o_sword"] # 제목 글자들이 받아먹는 것
static func logo(c: Control, t: float, tall: bool, off := 0.0, pose := -1) -> void: # 로딩 화면도 이 그림을 쓴다 (tools/loading.gd: pose 0, 1은 번갈아 뛰는 모습)
	var z := c.size
	var mid := z.x / 2 + off # 왼쪽에 내 정보가 있으면 비켜 선다
	# 제목: 살아 있는 젤리 글자 넷이 떨어져 튀고, 이따금 하늘에서 떨어지는 전리품을 하나씩 받아먹는다
	var q := 3.0
	var y := (150.0 if tall else 104.0) if pose >= 0 else 198.0 if tall else 114.0 # 세로 첫 화면은 위쪽 계정 단추를 비켜 선다
	var step := 165.0
	var turn := (t - 3.4) / 1.5 # 한 입에 1.5초
	var who: int = [0, 2, 1, 3][int(turn) % 4] if turn > 0 and pose < 0 else -1
	var f := fmod(turn, 1.0)
	for j in 4:
		var u := clampf(t * 2.2 - j * .2, 0, 1)
		if u <= 0: continue
		var fall := -280 * (1 - u) * (1 - u) - absf(sin(u * PI * 2)) * 30 * (1 - u)
		var sq := 1.0 - .12 * sin(clampf((t * 2.2 - j * .2 - 1) * 4, 0, 1) * PI) # 닿을 때 살짝 눌린다
		var bite := j == pose % 2 or j == pose % 2 + 2 if pose >= 0 else t > 3 and fmod(t + j * 1.7, 5.3) < .14 # 눈 깜빡임
		if bite and pose >= 0: fall -= 9
		if j == who:
			bite = f > .26 and f < .8
			if f > .22 and f < .42: fall -= 24 * sin((f - .22) / .2 * PI * .5) # 마중 나가 뛰어오른다
			elif f >= .42 and f < .56: fall -= 24 * cos((f - .42) / .14 * PI * .5)
			elif f >= .56 and f < .76: sq -= .14 * sin((f - .56) / .2 * PI)
		var p := Vector2(mid + (j - 1.5) * step, y + [-5, 5, -2, 3][j] + fall + (roundf(sin(t * 2.2 + j * .9)) * q if pose < 0 else 0.0))
		var at := (p + Vector2(0, 82 * (1 - sq))).round()
		Art.put(c, "logo_%d%s" % [j, "b" if bite else ""], at, Vector2(q * (2 - sq), q * sq))
		if j == 2: Art.put(c, "logo_crown", at + Vector2(0, -65 * sq - (12 * sin(clampf((f - .4) / .3, 0, 1) * PI) if j == who else 0.0)).round(), Vector2(q, q))
	if who >= 0:
		var x := mid + (who - 1.5) * step
		if f < .42: # 떨어지는 전리품
			var g := f / .42
			Art.fit(c, BAIT[int(turn) % BAIT.size()], Vector2(x + (1 - g) * 70 * (1 if who % 2 else -1), lerpf(-50, y - 62, g * g)).round(), 54)
		elif f < .95: # 꿀꺽
			var g := (f - .42) / .53
			for i in 6: Art.put(c, "spark", Vector2(x, y - 50) + Vector2.from_angle(i * TAU / 6 + .5) * (30 + 70 * sqrt(g)), Vector2.ONE * 1.8 * (1 - g)) if Art.has("spark") else null
			var say_: String = ["줍!", "줍줍!", "냠!", "득템!"][(int(turn) + int(turn) / 4) % 4]
			var at := Vector2(x + 34, y - 46 - 26 * sqrt(g)).round()
			var fade := clampf((1 - g) * 3, 0, 1)
			c.draw_string_outline(LOGO, at, say_, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 12, Color("2a1838", fade))
			c.draw_string(LOGO, at, say_, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color("fff0a0", fade))
	# 리본에 쓴 작은 제목
	var k := clampf(t * 2 - 2, 0, 1)
	if k <= 0: return
	var say := "디저트 왕국에서 무한파밍"
	var sz := 24 if not tall else 36
	var half := snappedf((F11.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x / 2 + 22) * k, q)
	var r: Array = Atlas.AT["logo_ribbon"]
	var hi: float = r[3] * q
	var ry := y + (80.0 if not tall else 88.0)
	var from := mid - half - 12 * q
	c.draw_texture_rect_region(Art.tex, Rect2(from, ry, 24 * q, hi), Rect2(r[0], r[1], 24, r[3]))
	var wide := maxf(0, half * 2 - 24 * q)
	for i in ceili(wide / (8 * q)): # 가운데 칸은 바늘땀이 끊기지 않게 이어 붙인다
		var w := minf(8 * q, wide - i * 8 * q)
		c.draw_texture_rect_region(Art.tex, Rect2(from + 24 * q + i * 8 * q, ry, w, hi), Rect2(r[0] + 24, r[1], w / q, r[3]))
	c.draw_texture_rect_region(Art.tex, Rect2(from + 24 * q + wide, ry, 24 * q, hi), Rect2(r[0] + 32, r[1], 24, r[3]))
	if k >= 1:
		var ty_ := Vector2(off, ry + 30 + sz * .36)
		c.draw_string_outline(F11, ty_, say, HORIZONTAL_ALIGNMENT_CENTER, z.x, sz, 8, Color("5a1830"))
		c.draw_string(F11, ty_, say, HORIZONTAL_ALIGNMENT_CENTER, z.x, sz, Color("fff4d8"))

# ---------- 수련장 ----------
var school := ""       # 수련장에서 보고 있는 무기
var desk := "level"    # 수련장의 쪽: level 레벨업, move 무기 기술
func sprout() -> void: # 모험 중에 레벨이 올랐을 때 그 자리에서 능력치를 올리는 작은 창
	var s := center("sprout", 640 if tall else 1080, .5)
	var hd := row(s, 10)
	title(hd, "능력치 올리기", 36)
	gap(hd)
	label(hd, "남은 점수 %d" % v.points(), 24, GOOD if v.points() else DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var q := shelf(s, 1 if tall else 2)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Hall.stats(self, q, sprout)
	var w := row(s, 10)
	Hall.auto(self, w, sprout).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for o in [["알아서 나누기", func():
		if v.spread(): sfx.play("stamp", 1.1)
		act.emit("wear", null)
		sprout(), v.points() < 1], ["닫기", func(): act.emit("close", null), false]]:
		button(w, o[0], o[1], false, o[2]).size_flags_horizontal = Control.SIZE_EXPAND_FILL
func dojo() -> void:
	again = dojo
	if school == "": school = v.at("weapon").get("kind", "sword")
	var keep := seen_at("moves")
	var m := screen("dojo")
	var all := col(m, 10)
	var head := row(all, 14)
	title(head, "수련장", 36)
	gap(head)
	button(head, "허수아비 치러 가기" if not tall else "허수아비", func(): act.emit("yard", null), false, false, 20)
	helper(head, "dojo")
	button(head, "닫기", func(): act.emit("close", null)).custom_minimum_size.x = 110
	var tabs := row(all, 8)
	for k in [["level", "레벨업"], ["move", "무기 기술"]]:
		var b := button(tabs, k[1], func():
			desk = k[0]
			dojo())
		mark(tab_(b, k[0] == desk), k[0] == "level" and v.points() > 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 50 if not tall else 58
	if desk == "level":
		lower(tabs)
		return Hall.levels(self, all, keep)
	var kinds := row(all, 8)
	lower(kinds)
	lower(tabs)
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
			label(r, "레벨 %d에 배웁니다" % o.lv, 20, Color("6cb4ff"), HORIZONTAL_ALIGNMENT_CENTER).size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	title(t, o.n, 36, Color("cf98ff"))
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
		if x[2].has("gold"): label(d, "지금 %s" % gp(int(v.run.gold * x[2].gold)), 20, GOLD)
		if x[2].has("lose") and ok: label(d, "녹일 유물: %s (%s)" % [D.RELIC[v.worst()].n, D.RAR[D.RELIC[v.worst()].r]], 20, D.RCOL[D.RELIC[v.worst()].r].lightened(.22))
		if x[2].has("swap") and ok:
			var id := v.low_relic()
			label(d, "내놓을 유물: %s (%s)" % [D.RELIC[id].n, D.RAR[D.RELIC[id].r]], 20, D.RCOL[D.RELIC[id].r].lightened(.22))
		if not ok: label(d, "치를 것이 모자랍니다", 20, BAD)
		var b := button(r, x[0], func(): act.emit("choose", i), i == 0, not ok)
		b.custom_minimum_size.x = 190
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button(c, "그냥 지나간다", func(): act.emit("pass", null))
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
	title(c, "자동 분해", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "던전에서 줍는 순간 바로 강화석으로 바꿉니다", 24, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	var f := flow(c, 8)
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	for i in range(-1, 4):
		var b := tab_(button(f, "끔" if i < 0 else D.RAR[i] + (" 이하" if i else ""), func(): set_.call("melt", i)), o.melt == i)
		b.custom_minimum_size.x = 140
	button(c, "지금 것보다 약한 장비도 분해: %s" % ("켬" if o.weak else "끔"), func(): set_.call("weak", not o.weak))
	rule(c)
	for s in ["지금 낀 것보다 강한 장비는 언제나 남깁니다", "유적 등급부터는 분해하지 않습니다", "분해한 장비도 도감에는 기록됩니다"]: label(c, "·  " + s, 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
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

# ---------- 장비창 (가방과 분해, 대장간) ----------
const JOB := {"bag": "장비 관리", "fuse": "합성", "pet": "펫", "me": "내 정보"}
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
	var mark_ := v.score(st)
	var gain := {} # 바꿔 입으면 오르는 전투력. 차림이 그대로면 지난번에 셈한 것을 쓴다
	var sig := str(pw, wear, v.aim_(), v.run.size())
	if sig != gain_for:
		gain_for = sig
		gains = {}
	for i in its:
		var k: int = [i.id, i.r, i.plus, i.rr, D.q(i)].hash()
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
		return D.q(a) > D.q(b) if D.q(a) != D.q(b) else a.id > b.id)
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
			c.gain = gain[it.id] if gain[it.id] > 0 and v.better(it, kit, mark_) else 0
			c.on = it.id in wear
			c.unsafe = v.unsafe(it.id)
			c.sel = it.id == pick
			c.tick = sifting and sift.has(it.id)
			c.shut = sifting and v.safe(it)
			c.pressed.connect(func():
				if sifting:
					sort_out(it, c)
					return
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
	rank_ = its.map(func(i): return i.id)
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
var rank_ := []        # 가방에 놓인 차례
func next_of(id: int) -> int: # 이것을 분해하면 이어서 볼 것: 바로 다음, 없으면 앞. 분해할 수 있는 것 가운데서
	var n := rank_.find(id)
	if n < 0: return -1
	var back_ := rank_.slice(0, n)
	back_.reverse()
	for i in rank_.slice(n + 1) + back_: if v.find(i) and not v.safe(v.find(i)): return i
	return -1
# 골라 분해: 켜면 누르는 장비마다 표가 붙고, 한 번에 분해한다
var sifting := false
var sift := {}         # 골라 둔 것
var tally_up := Callable() # 고른 수와 강화석을 다시 적는다
func sort_out(it: Dictionary, c: Cell) -> void:
	if v.safe(it):
		sfx.play("no")
		if tally_up.is_valid(): tally_up.call("입거나 잠근 것은 분해하지 않습니다")
		return
	if not sift.erase(it.id): sift[it.id] = true
	sfx.play("tap", 1.2 if sift.has(it.id) else .9)
	c.tick = sift.has(it.id)
	c.queue_redraw()
	if tally_up.is_valid(): tally_up.call("")
func sift_on(l := []) -> void:
	sifting = true
	sift = {}
	for i in l: sift[i.id] = true
	pick = -1
	look = ""
	note = ""
	redo()
func sift_off() -> void:
	sifting = false
	sift = {}
	redo()
func sifted() -> Array: return sift.keys().map(func(i): return v.find(i)).filter(func(i): return i and not v.safe(i))
func sift_page(d: Node) -> void: # 고르는 동안의 오른쪽(세로는 아래) 칸: 몇 개, 강화석 얼마, 분해하기
	title(d, "골라 분해", 28, Color("a8dcff"), HORIZONTAL_ALIGNMENT_CENTER)
	var say_ := label(d, "", 24, TXT, HORIZONTAL_ALIGNMENT_CENTER)
	say_.name = "sifted"
	if not tall:
		label(d, "분해할 장비를 누르세요.\n다시 누르면 빠집니다.\n\n아래의 등급 단추는 그 등급까지 한꺼번에 고릅니다. 더 강해지는 장비와 강화한 것은 빼고 고릅니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		gap(d, false)
	var b: BoxContainer = row(d, 8) if tall else col(d, 8)
	var go := func():
		var l := sifted()
		var n := l.size()
		var done := func():
			sifting = false
			say("%s개를 분해해 강화석 %s개를 받았습니다" % [num(n), num(v.melt_these(l.map(func(i): return i.id)))], Color("a8dcff"), "crack")
			sift = {}
			paid()
			redo()
		var dear: Array = l.filter(costly)
		if dear.is_empty(): return done.call()
		ask("고른 것 가운데 귀한 장비가 %d개 있습니다.\n%s%s\n\n모두 %s개를 분해할까요?" % [dear.size(), ", ".join(dear.slice(0, 4).map(func(i): return i.n + (" +%d" % i.plus if i.plus else ""))), " …" if dear.size() > 4 else "", num(n)], "분해하기", done, redo)
	var main_ := button(b, "분해하기", go, false, true, 24)
	main_.name = "sift_go"
	main_.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_.size_flags_stretch_ratio = 1.6
	main_.custom_minimum_size.y = 60
	button(b, "취소", sift_off).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tally_up = func(no: String):
		if not is_instance_valid(say_) or not is_instance_valid(main_): return
		var l := sifted()
		say_.text = "%s개 고름 · 강화석 +%s개" % [num(l.size()), num(l.reduce(func(a, i): return a + v.value(i), 0))] if l else "분해할 장비를 누르세요" if tall else "0개 고름"
		say_.add_theme_color_override("font_color", BAD if no else TXT)
		if no: say_.text = no
		main_.disabled = l.is_empty()
		main_.add_theme_constant_override("outline_size", 0 if main_.disabled else 6)
	tally_up.call("")
static func costly(it: Dictionary) -> bool: return it.r >= 4 or it.plus > 0 or D.q(it) >= 4 # 분해하기 전에 한 번 물어볼 것
func cross(to: Node, f: Callable) -> Button: # 오른쪽 위의 X
	var b := button(to, "", f)
	b.name = "cross"
	b.tooltip_text = "닫기"
	dress(b, "btn", 4)
	b.custom_minimum_size = Vector2(48, 44)
	b.draw.connect(func():
		var q := b.size / 2 - Vector2(0, 2)
		for w in [[9.0, INK], [4.0, Color.WHITE]]: for s in [Vector2(8, 8), Vector2(8, -8)]: b.draw_line(q - s * (1.15 if w[0] > 5 else 1.0), q + s * (1.15 if w[0] > 5 else 1.0), w[1], w[0]))
	return b
func shut_bar(d: Node, t: String) -> void: # 고른 것의 정보 칸 맨 위: 무엇인지와 X
	var h := row(d, 8)
	label(h, t, 20, DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gap(h)
	cross(h, func():
		pick = -1
		look = ""
		note = ""
		redo())
var melted := 0        # 막 분해했다: 이어서 뜬 장비를 잘못 누르지 않게
func cushion(to: Node, it: Dictionary) -> void: # 누른 자리로 설명 칸이 올라온다. 이어 누른 손가락이 분해에 닿지 않게 잠깐 덮는다
	var left := 450 - (Time.get_ticks_msec() - tap_at)
	if left <= 0: return
	var c := Control.new()
	c.name = "cushion"
	c.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and Time.get_ticks_msec() - melted > 600 and it.id not in v.worn().values() and it in v.all(): twice.call_deferred(it))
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
		den = "smith" if job_ == "smith" else "bag"
		sifting = false
	if job_ == "smith" and not v.find(pick): pick = int(v.save.equip.get("weapon", -1)) # 대장간에 들어서면 무기부터 올려 둔다
	job = job_ if JOB.has(job_) else "bag"
	again = redo
	var keep := seen_at("grid")
	var kept := seen_at("pets")
	var m := screen("gear")
	var all := col(m, 10)
	var head := row(all, 14)
	var slim: bool = tall and not v.run # 세로 마을에서는 한 줄로 모아 장비가 보이는 자리를 넓힌다
	if slim: head.add_theme_constant_override("separation", 7)
	var tabs := head if not tall else row(all, 8)
	lower(tabs)
	for k in JOB:
		if k == "pet" and v.run: continue # 펫은 마을에서 고른다
		mark(tab_(button(tabs, "장비" if tall and k == "bag" else JOB[k], func():
			note = ""
			only = ""
			arm = ""
			job = k
			sifting = false
			redo(), false, false, 22), k == job), k == "pet" and v.badge("pet")).custom_minimum_size = Vector2(130 if not tall else 100, 54 if not tall else 58)
	if tall:
		for b in tabs.get_children(): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title(head, {"bag": "장비", "fuse": "합성", "pet": "펫", "me": "내 정보"}.get(job, "장비"), 36)
	gap(head)
	var w_ := row(panel(head, 12, "card"), 12)
	money(w_, v.save.gold)
	if not v.run: # 가진 강화석과 주문서
		for x in [["u_stone", v.save.stone, Color("a8dcff")], ["u_scroll", v.save.scroll, Color("ffd8a0")]]: if x[0] == "u_stone" or x[1]: chip(w_, x[0], x[1])
	if v.run: label(panel(head, 12, "card"), "이번 막 +%s" % gp(v.run.gold), 24, GOLD)
	helper(head, job)
	button(tabs if tall and v.run else head, "닫기", func():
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
	if job in ["fuse", "pet"]:
		lp.free()
		if job == "pet": Ranch.page(self, r, kept)
		else: Fuse.page(self, r)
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
	if v.run: label(h, "◢ 보스를 잡으면 안전", 20, Color("ff9a5c"))
	elif pick < 0 and not sifting: button(h, "자동 분해", func(): tidy(redo), false, false, 19).custom_minimum_size.y = 46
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
	# 오른쪽: 고른 것
	var rp := panel(r, 20)
	if tall: rp.custom_minimum_size.y = (clampf(get_viewport_rect().size.y * .385, 486, 620) if docked() else clampf(get_viewport_rect().size.y * .43, 530, 690)) if pick >= 0 or look else 0.0
	else: rp.custom_minimum_size.x = 516 if pick >= 0 else 324
	var d := col(rp, 8)
	var it := v.find(pick)
	if sifting: return sift_page(d)
	if not it and v.run and v.run.relics.has(look):
		shut_bar(d, "유물 정보")
		return relic_info(d, look)
	if not it: # 아직 고르지 않았다: 할 수 있는 일을 알려 준다
		if note: label(d, note, 24, note_col, HORIZONTAL_ALIGNMENT_CENTER, true)
		label(d, "누르면 자세히 보고 분해합니다.\n빠르게 두 번 누르면 입습니다." if v.run else "장비를 누르면 강화와 분해까지 여기서 바로 합니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		if tall: return # 세로에서는 장비가 많이 보이는 것이 먼저다. 발동 중인 힘은 위의 단추로 본다
		rule(d) # 빈 자리에는 지금 발동 중인 힘을 보인다
		var w := col(scroll(d, rp), 10)
		w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return powers(w, st)
	shut_bar(d, "입은 장비" if it.id in v.worn().values() else "고른 장비")
	var ds := col(scroll(d, rp), 10) # 설명은 통째로 넓게, 할 일은 늘 아래에
	ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info(ds, it, st)
	if note: label(d, note, 21, note_col, HORIZONTAL_ALIGNMENT_CENTER, true)
	jobs(d, it)
	if tall or Time.get_ticks_msec() - melted < 600: cushion(rp, it)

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
func bulk(to: Node) -> void: # 분해할 것 고르기: 하나씩, 또는 등급째로. 고른 것은 가방에 표가 붙는다
	var b := row(to, 5)
	label(b, "고르기" if sifting else "분해", 20, CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gap(b)
	if sifting: seg(b, "비우기", false, func(): sift_on(), 64)
	else: seg(b, "골라서", false, func(): sift_on(), 76).name = "sift"
	for i in 4: seg(b, ("~" if i else "") + D.RAR[i], false, func():
		var l := v.heap(i)
		if l.is_empty():
			say("치울 것이 없습니다", DIM, "no")
			if sifting: tally_up.call("치울 것이 없습니다")
			else: redo()
			return
		sift_on(l), 64).name = "heap%d" % i

static func dps(st: Dictionary) -> float:
	var w: Dictionary = D.WEAPON[st.kind]
	return st.atk * D.HAND[st.kind] * (1 + st.crit / 100.0 * st.critd / 100.0) * (1 + st.all / 100.0) * (1 + st.aspd / 100.0) * w.hits.reduce(func(a, h): return a + h[2], 0.0) / w.hits.reduce(func(a, h): return a + h[0], 0.0)

func body(lp: Node, st: Dictionary) -> void: # 몸에 걸친 자리와 능력치
	lp.custom_minimum_size.x = 324
	var l: BoxContainer = row(lp, 18) if tall else col(lp, 5)
	var g := Control.new()
	var z := (.84 if get_viewport_rect().size.y > 1400 else .74) if tall else 1.0 if not docked() else .9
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
			pick = it.id if it and not sifting else -1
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
	halves(q, st)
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
		label(c, num(dps(st)) if k == "dps" else num(roundi(st[k])) + ("%" if D.STAT[k][1] else ""), 24, Color("ff6478") if k == "dps" else Color(HUE[k]))
	var me := Control.new() # 갈아입은 모습이 바로 보인다
	me.size_flags_vertical = Control.SIZE_EXPAND_FILL
	me.mouse_filter = Control.MOUSE_FILTER_IGNORE
	me.custom_minimum_size.y = 74 if tall or not docked() else 54
	me.visible = not (tall and pick >= 0 and get_viewport_rect().size.y < 1450) # 고른 장비를 보는 동안은 가방에 자리를 내준다
	q.add_child(me)
	var w_ := Hero.dress(v)
	me.draw.connect(func():
		var c := Time.get_ticks_msec() / 1000.0
		var k := clampf(floorf(me.size.y / 24), 2, 3)
		Art.put(me, "shade", Vector2(me.size.x / 2, me.size.y - 6), Vector2(.8, .9) * k, 0, Color(.1, .04, .18, .5))
		Hero.armed(me, Vector2(me.size.x / 2, me.size.y - 8), 9 if fmod(c, 2.9) < .13 else int(c * 2.4) % 2, false, w_, k))
	get_tree().process_frame.connect(me.queue_redraw)
	me.tree_exiting.connect(func(): get_tree().process_frame.disconnect(me.queue_redraw))
	var bs := row(q, 6)
	for b in [button(bs, ("특수 효과 %d개" if tall else "효과 %d개") % effects(st).size(), func(): leaf(func(d):
			title(d, "내 특수 효과", 30, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
			var s := scroll(d, d.get_parent())
			s.custom_minimum_size.y = minf(560, get_viewport_rect().size.y - 260)
			var w := col(s, 12)
			w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			powers(w, st))
			, false, false, 20), button(bs, "가장 강하게 입기", fitting, false, false, 20)]:
		b.custom_minimum_size = Vector2(0, 50)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		dress(b, b.get_meta("tone"), 6)

func halves(to: Node, st: Dictionary) -> void: # 전투력을 이루는 둘
	var o := Vault.sides(st)
	var r := row(to, 6)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 2:
		label(r, ["공격", "버티기"][i], 20, DIM)
		label(r, num(o[i]), 20, [Color("ff8a98"), Color("8ae894")][i])
func ledger(d: Node, st: Dictionary) -> void: # 전투력이 어떻게 나왔는지 한 줄씩
	var o := Vault.sides(st)
	title(d, "전투력 %s" % num(v.force(st)), 30, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(d, "공격과 버티기를 6 : 4로 섞은 값. 실제로 싸워 잰 피해로 셈합니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var w := col(scroll(d, d.get_parent()), 10)
	(w.get_parent() as Control).custom_minimum_size.y = minf(520, get_viewport_rect().size.y - 270)
	w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mul := func(x: float) -> String: return "× %.2f" % x
	var wing := Vault.swing(st)
	var own_: Array = D.PART_OF[st.kind]
	var add := [[], []]
	var sum := [0.0, 0.0]
	for x in Vault.bonus(st): for i in 2: if x[i + 1] >= .005:
		add[i].append([D.fx_name(x[0]), x[i + 1]])
		sum[i] += x[i + 1]
	var care := Vault.mend(st)
	if care >= .005:
		add[1].append(["회복과 이동 속도", care])
		sum[1] += care
	var rows := [[["공격력", num(roundi(st.atk))], ["치명타 %d%%, 피해 +%d%%" % [st.crit, st.critd], mul.call(1 + minf(1, st.crit / 100.0) * st.critd / 100.0)],
		["공격 속도와 스킬", mul.call(wing[0] + wing[1] + wing[2])], [["　기본 공격 %d%% · 속도 +%d%%" % [roundi(own_[0] * 100), st.aspd], DIM], [mul.call(wing[0] / own_[0]), DIM]],
		[["　스킬 %d%% · +%d%%, 쿨 -%d%%" % [roundi(100 - own_[0] * 100), st.skill, st.cdr], DIM], [mul.call((wing[1] + wing[2]) / (own_[1] + own_[2])), DIM]],
		["모든 피해 +%d%%" % st.all, mul.call(1 + st.all / 100.0)]],
		[["최대 생명력", num(roundi(st.hp))], ["방어력 %s" % num(roundi(st.armor)), mul.call(1 + st.armor / D.TOUGH)], ["받는 피해 감소 %d%%" % st.guard, mul.call(1 / (1 - st.guard / 100.0))]]]
	for i in 2:
		Desk.part(self, w, ["공격", "버티기"][i], num(o[i]))
		var l: Array = rows[i].filter(func(x): return not x[1] is String or x[1] != "× 1.00")
		if add[i]:
			l.append(["특수 효과 %d가지" % add[i].size(), mul.call(1 + sum[i])])
			add[i].sort_custom(func(a, b): return a[1] > b[1])
			for x in add[i]: l.append([["　" + x[0], DIM], ["+%d%%" % roundi(x[1] * 100), DIM]])
		Desk.table(self, w, [["", 0, HORIZONTAL_ALIGNMENT_LEFT], ["", 110, HORIZONTAL_ALIGNMENT_RIGHT]], l.map(func(x): return {"c": x}), 34)

func effects(st: Dictionary) -> Array: # 지금 발동 중인 모든 효과 [그림, 이름, 설명, 빛깔]
	var l := []
	var kit := v.kit()
	for s in D.SLOTS:
		var it: Dictionary = kit[s]
		if it and it.u and not D.UNIQ[it.u].has("set"): l.append([Icon.of(it), it.n + (" · " + Own.GIFT[it.u][0] if Own.has(it.u) else ""), (Own.tell(it.u) + ". " if Own.has(it.u) else "") + D.UNIQ[it.u].d, D.tint(it)])
	for k in st.sets:
		for i in [2, 4]:
			if st.sets[k] >= i: l.append(["i_%s_helm" % k, "%s %d세트" % [D.SETS[k].n, i], D.SETS[k][i].d, D.SET_COL])
	for k in v.combos(): l.append(["r_" + D.COMBO[k].r[0], "시너지 " + D.COMBO[k].n, D.COMBO[k].d, Color("c89cff")])
	var suit: Dictionary = D.COSTUME[v.save.costume]
	l.append([suit.ic, "칭호 " + suit.n, suit.d, Color("ffc84a")])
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
		label(c, o[1], 24, (o[3] as Color).lightened(.22), HORIZONTAL_ALIGNMENT_LEFT, true)
		rich(c, o[2], 24, TXT, false)
static func rest_text(n: int) -> String: return "모든 피해 +%d%%, 행운 +%d%%, 골드 획득 +%d%%" % [D.REST_UP.all * n, D.REST_UP.luck * n, D.REST_UP.gold * n]

func fitting() -> void: # 어떻게 입을까: 공격, 균형, 생존마다 세트와 효과까지 셈한 한 벌을 보여 준다
	again = fitting
	var c := center("fitting", 1120 if not tall else 680)
	title(c, "어떻게 입을까요?", 30, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "특수 효과와 세트 효과까지 셈해서 고릅니다. 잠근 장비는 벗지 않습니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var r: BoxContainer = row(c, 12) if not tall else col(c, 8)
	var was := Vault.might(v.stats())
	var pw := v.force(v.stats())
	for how in D.AIM:
		var kit := v.best_kit(how)
		var st := v.stats({}, kit)
		var now := Vault.might(st)
		var on: bool = v.aim_() == how
		var p := panel(r, 14, "card", Color("fff0c0") if on else Color.WHITE)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if not tall: p.custom_minimum_size.x = 352
		var d := col(p, 5)
		label(d, D.AIM[how][1] + (" (지금 방식)" if on else ""), 24, {"fight": Color("ff6478"), "even": Color("ffc84a"), "live": Color("72dc7c")}[how], HORIZONTAL_ALIGNMENT_CENTER).add_theme_font_override("font", B11)
		label(d, D.AIM[how][2], 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
		var up := v.force(st) - pw
		label(d, "전투력 %s" % num(v.force(st)) + (" (%s%s)" % ["+" if up > 0 else "−", num(absi(up))] if up else ""), 24, GOOD if up > 0 else BAD if up < 0 else CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		var f := flow(d, 4)
		f.alignment = FlowContainer.ALIGNMENT_CENTER
		var n := 0
		for s in D.SLOTS:
			var new: bool = kit[s] and kit[s].id != v.worn().get(s, -1)
			n += int(new)
			var cell := Cell.make(kit[s], 54, s)
			cell.sel = new
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			f.add_child(cell)
		for i in 2:
			var x: float = (now[i] / was[i] - 1) * 100
			line(d, ["공격", "버티기"][i], "%s%.0f%%" % ["▲ " if x > .5 else "▼ " if x < -.5 else "", absf(x)] if absf(x) > .5 else "그대로", GOOD if x > .5 else BAD if x < -.5 else DIM, 24)
		var sets := []
		for k in st.sets: if st.sets[k] >= 2: sets.append("%s %d세트" % [D.SETS[k].n, 4 if st.sets[k] >= 4 else 2])
		if sets: label(d, "세트 " + ", ".join(sets), 20, D.SET_COL.lightened(.22), HORIZONTAL_ALIGNMENT_LEFT, true)
		if not tall: gap(d, false)
		var b := button(d, "%d곳 바꿔 입기" % n if n else "이대로 입기", func():
			v.save.opt.aim = how
			var m := v.put_all(kit)
			v.write()
			say("%d곳을 바꿔 입었습니다. 전투력 %s" % [m, num(v.force(v.stats()))] if m else "이미 가장 강한 조합입니다", GOOD, "pick")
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
	var pw := v.score(v.stats())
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
				b.draw_circle(Vector2(b.size.x - 7, 7), 7, Color("1f1830"))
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
	var need := D.xp_need(v.save.level)
	label(q, "레벨 %d" % v.save.level, 24, Color("9cd0ff"), HORIZONTAL_ALIGNMENT_CENTER)
	var xb := Control.new() # 경험 막대
	xb.custom_minimum_size.y = 24
	xb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	xb.draw.connect(func():
		xb.draw_rect(Rect2(Vector2.ZERO, xb.size), INK)
		xb.draw_rect(Rect2(Vector2(3, 3), xb.size - Vector2(6, 6)), Color("4a4a78"))
		xb.draw_rect(Rect2(3, 3, (xb.size.x - 6) * clampf(float(v.save.xp) / need, 0, 1), xb.size.y - 6), Color("3f96ea"))
		xb.draw_string(F9, Vector2(0, base(Rect2(Vector2.ZERO, xb.size), 20)), "경험 %s / %s" % [num(v.save.xp), num(need)], HORIZONTAL_ALIGNMENT_CENTER, xb.size.x, 20, Color.WHITE))
	q.add_child(xb)
	title(q, "전투력 %s" % num(v.force(st)), 29, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	halves(q, st)
	button(q, "전투력 계산", func(): leaf(func(d): ledger(d, st)), false, false, 20).custom_minimum_size.y = 46
	label(q, "칭호 " + suit.n, 24, TXT, HORIZONTAL_ALIGNMENT_CENTER)
	rich(q, suit.d, 20)
	if v.save.get("pet", ""): label(q, "펫 " + D.PET[v.save.pet].n, 24, TXT, HORIZONTAL_ALIGNMENT_CENTER)
	if not tall: gap(q, false)
	if tall or not docked(): button(q, "가방으로", func():
		job = "bag"
		redo(), true, false, 22)
	var s := col(scroll(r), 10)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var g := row(s, 10)
	var g2 := col(g, 10) if tall else null
	if tall:
		g2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.move_child(g2, -1)
	for o in [["공격", "ff6478", ["atk", "dps", "crit", "critd", "aspd", "skill", "all"]], ["생존", "72dc7c", ["hp", "armor", "heal", "guard"]], ["보조", "6cb4ff", ["mspd", "cdr", "dashr", "gold", "luck"]]]:
		var b := panel(g2 if tall and o[0] != "공격" else g, 16, "card")
		if tall and o[0] == "공격": g.move_child(b, 0)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.size_flags_stretch_ratio = 1.0
		var c := col(b, 4)
		label(c, o[0], 24, Color(o[1])).add_theme_font_override("font", B11)
		for k in o[2]:
			var x: Array = ["초당 피해", false] if k == "dps" else D.STAT.get(k, D.MORE.get(k))
			var n: float = dps(st) if k == "dps" else float(st[k])
			stat_row(c, k, x[0].replace("받는 피해 감소", "피해 감소").replace("대시 회복 속도", "대시 회복").replace("처치 시 회복", "처치 회복"), num(roundi(n)) + ("%" if x[1] else "") + (" + %s%%" % str(snappedf(st.kill, .01)) if k == "heal" and st.kill else ""), Color(HUE.get(k, "ff6478")) if n or k == "heal" and st.kill else DIM)
	label(s, "능력치를 누르면 자세한 설명이 나옵니다", 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var b := panel(s, 18, "card")
	powers(col(b, 6), st)
func stat_row(to: Node, k: String, a: String, b: String, c: Color) -> void: # 누르면 설명이 뜨는 능력치 한 줄
	var x := Hall.plain(to, Vector2(Notice.wide(F9, a, 20) + Notice.wide(F9, b, 24) + 34, 40 if tall else 36))
	x.name = "stat_" + k
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.draw.connect(func():
		var r := Rect2(Vector2.ZERO, x.size)
		x.draw_rect(r.grow_individual(0, -2, 0, -2), Color(1, 1, 1, .14 if x.is_hovered() or x.button_pressed else .05))
		x.draw_rect(Rect2(0, 4, 3, r.size.y - 8), Color(c, .8))
		x.draw_string(F9, Vector2(10, base(r, 20)), a, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, TXT)
		x.draw_string(F9, Vector2(0, base(r, 24)), b, HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 20, 24, c)
		x.draw_string(F9, Vector2(0, base(r, 20)), ">", HORIZONTAL_ALIGNMENT_RIGHT, r.size.x - 4, 20, DIM))
	x.pressed.connect(func():
		sfx.play("tap")
		leaf(func(d): stat_leaf(d, k)))
func stat_leaf(d: Node, k: String) -> void: # 능력치 하나: 무슨 뜻이고, 지금 얼마나 듣고, 어디서 왔나
	var st := v.stats()
	var c := Color(HUE.get(k, "ff6478"))
	var x: Array = ["초당 피해", false] if k == "dps" else D.STAT.get(k, D.MORE.get(k))
	var n: float = dps(st) if k == "dps" else float(st[k])
	title(d, x[0], 30, c, HORIZONTAL_ALIGNMENT_CENTER)
	label(d, num(roundi(n)) + ("%" if x[1] else ""), 36, TXT, HORIZONTAL_ALIGNMENT_CENTER)
	rule(d)
	var hit: float = D.WEAPON[st.kind].hits[0][2] * D.HAND[st.kind] * st.atk
	var beat: float = D.WEAPON[st.kind].hits.reduce(func(s, h): return s + h[0], 0.0) / 3
	var say_: Array = {
		"atk": ["모든 피해의 바탕입니다. 기본 공격, 기술, 궁극기가 모두 이 값에 곱해집니다.", "기본 공격 한 대에 약 %s 피해" % num(roundi(hit))],
		"dps": ["쉬지 않고 때렸을 때 1초에 주는 평균 피해입니다. 공격력, 치명타, 공격 속도, 기술을 모두 함께 셈합니다.", ""],
		"crit": ["때릴 때마다 이 확률로 치명타가 터져 훨씬 아프게 들어갑니다.", "약 %s번에 한 번 터집니다" % ("%.1f" % (100 / maxf(1, st.crit)))],
		"critd": ["치명타가 터졌을 때 덧붙는 피해입니다. 치명타 확률이 높을수록 값집니다.", "치명타는 보통 공격의 %.2f배" % (1 + st.critd / 100.0)],
		"aspd": ["기본 공격을 휘두르는 빠르기입니다. 궁극기도 그만큼 빨리 찹니다.", "1초에 약 %.1f번 공격" % ((1 + st.aspd / 100.0) / beat)],
		"skill": ["기술과 궁극기의 피해만 올립니다. 기본 공격에는 듣지 않습니다.", "기술 피해 %.2f배" % (1 + st.skill / 100.0)],
		"all": ["기본 공격, 기술, 궁극기, 특수 효과까지 모든 피해에 마지막으로 한 번 더 곱합니다.", "모든 피해 %.2f배" % (1 + st.all / 100.0)],
		"hp": ["다 떨어지면 쓰러집니다. 회복하는 양도 최대 생명력을 따라 커집니다.", ""],
		"armor": ["맞을 때의 피해를 줄입니다. %d이면 절반이 되고, 쌓을수록 오르는 폭은 작아집니다." % D.TOUGH, "지금 받는 피해 %.1f%% 감소" % (st.armor / (st.armor + D.TOUGH) * 100)],
		"heal": ["적을 쓰러뜨릴 때마다 되찾는 생명력입니다. 1초에 최대 생명력의 %s%%까지만 찹니다." % str(D.SIP[0] * 100), "지금은 1초에 최대 %s까지" % num(roundi(st.hp * D.SIP[0]))],
		"guard": ["방어력으로 줄이고 남은 피해를 한 번 더 줄입니다. 유물과 칭호에서 얻습니다.", ""],
		"mspd": ["걷는 빠르기입니다. 빨라지면 바닥 예고에서 벗어나기 쉽습니다.", ""],
		"cdr": ["기술을 다시 쓸 때까지의 시간을 줄입니다.", "10초짜리 기술이 %.1f초" % (10 * (1 - st.cdr / 100.0))],
		"dashr": ["대시가 다시 차는 빠르기입니다.", "한 번 차는 데 %.2f초" % (.9 / (1 + st.dashr / 100.0))],
		"gold": ["몬스터와 상자에서 나오는 골드가 늘어납니다.", "골드 %.2f배" % (1 + st.gold / 100.0)],
		"luck": ["유적 등급 이상의 장비와 유물이 나올 확률을 높입니다. 행운 100%면 그 확률이 두 배입니다.", "막 보스의 유적 등급 이상 %.2f%%" % Loot.tops(Loot.odds("boss")) + (" → %.2f%%" % Loot.tops(Loot.odds("boss", st.luck)) if st.luck else "")]}[k]
	label(d, say_[0], 20, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	if say_[1]: label(d, say_[1], 24, c, HORIZONTAL_ALIGNMENT_CENTER, true)
	if D.CAP.has(k): label(d, "최대 %d%%까지 오릅니다" % D.CAP[k], 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	if k == "dps": return
	rule(d)
	for o in v.parts(k): line(d, o[0], o[1], c)
func figure(p: Control, q: Vector2, c: float) -> void: # 지금 차림의 주인공과 펫
	var w := Hero.dress(v)
	Hero.armed(p, q, 9 if fmod(c, 2.9) < .13 else int(c * 2.4) % 2, false, w, 5.0)
	if v.save.pet: Art.put(p, "p_%s_%d" % [v.save.pet, int(c * 3) % 2], q + Vector2(92, 4), Vector2(3, 3))
func jobs(d: Node, it: Dictionary) -> void: # 고른 장비로 할 수 있는 일
	var on: bool = it.id in v.worn().values()
	var wide := func(b: Button): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var go := func(): # 분해하면 다음 장비가 이어서 뜬다
		var next := next_of(it.id)
		say("강화석 +%s개" % num(v.melt(it.id)), Color("a8dcff"), "crack")
		pick = next
		melted = Time.get_ticks_msec()
		tap_at = melted
		paid()
		redo()
	var part_ := func():
		if costly(it): ask("%s%s\n분해하고 강화석 %s개를 받을까요?%s" % [it.n, " +%d" % it.plus if it.plus else "", num(v.value(it)), "\n\n강화에 든 강화석의 70%를 돌려받습니다" if it.plus else ""], "분해", go, redo)
		else: go.call()
	var vend := func(to: Node, main: bool):
		if Loot.given(it): wide.call(button(to, "분해 불가", redo, false, true, 20)) # 처음 받은 무기는 분해할 수 없다
		else: wide.call(fee(button(to, "분해", part_, main, v.safe(it), 20), v.value(it), "u_stone", "+", 20))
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
	var have: int = v.kin(it).size() if it.r < 9 else 0
	if have: # 같은 장비가 몇 개인지 늘 보여 준다. 셋이면 바로 합친다
		var fb := button(b if on else top, "합성 %d/%d" % [have, D.JOIN], func(): Fuse.want(self, it), have >= D.JOIN and on, have < D.JOIN, 20)
		small.call(fb)
		fb.name = "join"
		if on: b.move_child(fb, 0)
	if on: s.visible = false # 입은 것은 분해하지 못한다
	else: # 견주는 칸이 넓게 한 줄로 모은다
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
	var bad: float = p[1]
	var pc := v.plus_cost(it)
	var k: String = it.base.keys()[0]
	line(d, "+%d → +%d   %s" % [it.plus, it.plus + 1, D.STAT[k][0]], "%s → %s" % [num(roundi(it.base[k] * D.plus(it.plus))), num(roundi(it.base[k] * D.plus(it.plus + 1)))], GOOD)
	var bar := Control.new()
	bar.custom_minimum_size.y = 14
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func():
		var x := 0.0
		bar.draw_rect(Rect2(Vector2.ZERO, bar.size), INK)
		for o in [[p[0], Color("4cc05c")], [100 - p[0] - bad, Color("c8b4b8")], [bad, Color("ff6478")]]:
			var w: float = (bar.size.x - 4) * o[0] / 100
			bar.draw_rect(Rect2(2 + x, 2, w, 10), o[1])
			x += w)
	d.add_child(bar)
	var r := row(d, 6)
	label(r, "성공 " + per(p[0]), 20, GOOD)
	gap(r)
	if p[0] + bad < 100: label(r, "실패 " + per(100 - p[0] - bad), 20, DIM)
	gap(r)
	label(r, "파괴 " + per(bad) if bad else "부서지지 않음", 20, BAD if bad else DIM)
	fee(button(d, "강화하기", func(): forge(it), true, false, 20), pc, "u_stone")
func latch(r: Node, it: Dictionary) -> void:
	button(r, "잠금 풀기" if it.lock else "잠금", func():
		it.lock = not it.lock
		v.write()
		redo(), false, false, 20).custom_minimum_size.x = 104

const HUE := {"atk": "ff6478", "hp": "72dc7c", "armor": "a8b4d8", "heal": "72dc7c", "crit": "ffa040", "critd": "ffa040", "aspd": "5cd8e0", "mspd": "5cd8e0", "skill": "6cb4ff", "cdr": "6cb4ff", "gold": "ffc850", "luck": "9ad84a", "all": "ff6478", "guard": "c89cff", "dashr": "5cd8e0"}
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
		if look == id: b.draw_rect(Rect2(1, 1, z - 2, z - 2), Color("ffd23f"), false, 4))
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
	title(d, o.n, 29, c.lightened(.3), mid).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
var note_: Control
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
	label(t, o.n, 20, D.RCOL[o.r].lightened(.22), HORIZONTAL_ALIGNMENT_LEFT, true).add_theme_font_override("font", B11)
	var n := int(v.run.relics.get(id, 0)) if v.run else 0
	label(t, "지닌 유물" if n else "아직 없는 유물", 20, DIM)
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
	p.add_theme_stylebox_override("panel", box(c.lerp(PLUM, .84), 0, 8, c, 3))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size.x = 10
	to.add_child(p)
	var d := col(p, 5)
	label(d, t + (" · " + D.KIND_KO[it.kind] if it and slot == "weapon" else ""), 20, c.lightened(.22), HORIZONTAL_ALIGNMENT_CENTER)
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
	label(q, D.rank(it), 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	label(d, it.n + (" +%d" % it.plus if it.plus else ""), 24, D.tint(it).lightened(.22), HORIZONTAL_ALIGNMENT_LEFT, true)
func info(d: Node, it: Dictionary, st: Dictionary) -> void: # 장비창 오른쪽: 지금 입은 것과 고른 것을 나란히
	var on: bool = it.id in v.worn().values()
	var wear := v.at(it.slot) if not on else {}
	if on: # 입고 있는 것을 눌렀다: 한 점만 자세히
		var h := row(d, 12)
		h.add_child(Cell.make(it, 84))
		var q := col(h, 3)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(q, it.n + (" +%d" % it.plus if it.plus else ""), 24, D.tint(it).lightened(.22), HORIZONTAL_ALIGNMENT_LEFT, true).add_theme_font_override("font", B11)
		var w := row(q, 6)
		seal(w, it)
		label(w, "지금 착용 중", 20, GOOD)
		label(q, what(it), 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	else:
		var h := row(d, 8)
		face_card(h, "입은 것", wear, it.slot, Color("8a7a80"))
		face_card(h, "고른 것", it, it.slot, D.tint(it))
		var b := v.stats(it)
		var dp := v.force(b) - v.force(st)
		var tone := DIM if dp == 0 else GOOD if dp > 0 else BAD
		var p := PanelContainer.new()
		p.add_theme_stylebox_override("panel", box(tone.lerp(PLUM, .82), 0, 6, tone, 3))
		d.add_child(p)
		var pc := col(p, 1)
		label(pc, "입으면 전투력 %s %s" % ["▲" if dp >= 0 else "▼", num(absi(dp))], 24, tone.lightened(.22), HORIZONTAL_ALIGNMENT_CENTER)
		for k in D.SETS: for i in [2, 4]: # 세트가 깨지거나 깨어나는 것을 미리 알린다
			var a: bool = st.sets.get(k, 0) >= i
			var z: bool = b.sets.get(k, 0) >= i
			if a != z: label(pc, "%s %d세트 효과가 %s" % [D.SETS[k].n, i, "켜집니다" if z else "꺼집니다"], 20, GOOD if z else BAD, HORIZONTAL_ALIGNMENT_CENTER, true)
	if v.unsafe(it.id): label(d, "막 보스를 잡으면 안전합니다", 20, BAD, HORIZONTAL_ALIGNMENT_LEFT, true)
	var pp := PanelContainer.new() # 세부 능력치 맨 위: 이 한 점이 얹어 주는 전투력
	pp.add_theme_stylebox_override("panel", box(Color("4a3450"), 0, 7, Color("c89a50"), 2))
	pp.name = "share"
	var pr := row(pp, 6)
	label(pr, "이 장비의 전투력", 24, GOLD).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if not on and wear: label(pr, num(v.share(wear)) + " →", 20, DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label(pr, num(v.share(it)), 24, GOLD, HORIZONTAL_ALIGNMENT_RIGHT).add_theme_font_override("font", B11)
	d.add_child(pp)
	if it.u: own(d, it.u, 20, false)
	var mine := given(it)
	var old := given(wear)
	var g := col(d, 0)
	var n := 0
	for k in mine.keys() + old.keys().filter(func(x): return x not in mine): # 능력 | 지금 → 고른 것 | 차이
		var p := PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_theme_stylebox_override("panel", box(Color("5c4054") if n % 2 == 0 else Color.TRANSPARENT, 0, 5))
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
	if it.slot == "weapon" and v.plus_of(it) > it.plus: label(d, "강화 나눔: 가장 높이 강화한 무기 덕분에 +%d만큼 힘을 냅니다" % v.plus_of(it), 20, Color("ffc84a"), HORIZONTAL_ALIGNMENT_LEFT, true)
	if it.u: label(d, "얻는 곳: " + D.src_ko(D.UNIQ[it.u].src), 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
func gifts(d: Node, it: Dictionary) -> void:
	var on: bool = it.id in v.worn().values()
	gift_box(d, it, "특수 효과" if on else "고른 것의 특수 효과")
	if not on and v.at(it.slot): gift_box(d, v.at(it.slot), "지금 입은 것의 특수 효과", false)
func own(d: Node, id: String, z := 24, mid := true) -> void: # 고유 능력: 이름표와 설명
	if not Own.has(id): return
	var c := Own.tone(id)
	var b := PanelContainer.new()
	b.add_theme_stylebox_override("panel", box(c.lerp(INK, .78), 0, 8, c.lerp(INK, .25), 2))
	d.add_child(b)
	var w := col(b, 2)
	var h := row(w, 6)
	if mid: h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(Icon.make(Own.look(id), 30))
	label(h, "고유 능력", 20, DIM)
	label(h, Own.GIFT[id][0], z, c.lightened(.25))
	rich(w, Own.tell(id), z, TXT, mid)
func gift_box(d: Node, it: Dictionary, t: String, main := true) -> void: # 고유한 힘은 색 상자로
	if not it.u:
		if main: label(d, t + ": 없음", 24, DIM)
		return
	var c: Color = D.tint(it)
	var u := PanelContainer.new()
	u.add_theme_stylebox_override("panel", box(c.lerp(PLUM, .8 if main else .92), 0, 10, c if main else c.lerp(DIM, .5), 3))
	d.add_child(u)
	var w := col(u, 3)
	label(w, t, 24, c.lightened(.22))
	if D.UNIQ[it.u].has("set"): set_text(w, D.UNIQ[it.u].set, not main)
	else:
		if not main: own(w, it.u, 20, false)
		rich(w, D.UNIQ[it.u].d, 24, TXT, false)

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
	label(sr, what(it), 20, DIM)
	if v.unsafe(it.id if it.has("id") else -1): label(d, "막 보스를 잡으면 안전합니다", 20, BAD, mid, true)
	rule(d)
	for k in it.base: label(d, stat_text(k, roundi(it.base[k] * D.plus(v.plus_of(it)))), 23, TXT, mid)
	for a in it.aff: label(d, stat_text(a[0], a[1]), 20, Color("6cb4ff"), mid, true)
	if it.u:
		rule(d)
		if D.UNIQ[it.u].has("set"): set_text(d, D.UNIQ[it.u].set, brief)
		else:
			own(d, it.u, 20 if brief else 24)
			rich(d, D.UNIQ[it.u].d, 20 if brief else 24)
		label(d, D.src_ko(D.UNIQ[it.u].src) + (" (지역 세트)" if D.UNIQ[it.u].has("set") else ""), 20, DIM, mid)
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
		for id in D.UNIQ: if D.UNIQ[id].get("set", "") == k: label(d, D.UNIQ[id].n, 20, D.SET_COL if id in wear else Color("5c4a5c"), mid)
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
	label(wd, "%s%s" % [it.n, " +%d" % it.plus if it.plus else ""], 24, D.tint(it).lightened(.22), HORIZONTAL_ALIGNMENT_LEFT, true)
	label(wd, "바꿀 옵션을 누르고 아래에서 뽑으세요", 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	var l := col(c, 6)
	for i in it.aff.size():
		var o: Array = it.aff[i]
		var hue := Color(HUE.get(o[0], "1f1830"))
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
			b.draw_style_box(box(Color("5a4080") if on else Color("4a3044"), 0, 8, Color("c89cff") if on else Color("6c4c5c"), 4 if on else 2), Rect2(Vector2.ZERO, z))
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
	fee(button(r, "옵션 뽑기", func():
		var was: Array = it.aff[at].duplicate()
		if v.reroll(it.id, at):
			sfx.play("forge", 1.2)
			reroll(it, at, was)
		else: reroll(it, at), true, v.save.gold < p or it.aff.is_empty()), p).size_flags_horizontal = Control.SIZE_EXPAND_FILL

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
	for k in D.KINDS + D.SLOTS.slice(1): for r in 3: for x in D.LOOK.size(): l.append([k + str(r) + D.LOOK[x], D.NAMES[k][r][x], r, "weapon" if k in D.KINDS else k, k if k in D.KINDS else "", "plain"])
	for id in D.UNIQ:
		var u: Dictionary = D.UNIQ[id]
		l.append([id, u.n, u.r, u.slot, u.get("k", ""), u.src])
	return l
func found_gear() -> int: return pages().filter(func(p): return v.save.codex.has(p[0])).size()

func codex(from: Callable) -> void: # 기록 창의 도감 쪽 (모험 중에도 볼 수 있다)
	Hall.from = from
	Hall.tab = "odds" if tab == "odds" else "book"
	Hall.open(self)
func book(c: Node) -> void: # 도감: 장비, 유물, 시너지, 펫, 완주 기록
	if tab == "odds": tab = "gear"
	Desk.tabs(self, c, [["gear", "장비 %d/%d" % [found_gear(), pages().size()]], ["relic", "유물 %d/%d" % [v.save.relics.size(), D.RELIC.size()]], ["combo", "시너지 %d/%d" % [v.save.combo.size(), D.COMBO.size()]], ["pet", "펫 %d/%d" % [v.save.pets.size(), D.PET.size()]], ["wins", "완주 %d/%d" % [v.save.won.size(), D.KINDS.size()]]], tab, func(k):
		tab = k
		Hall.open(self))
	if tab != "wins": return Hall.book(self, c, Hall.from)
	page_(c, codex_wins)
func page_(c: Node, f: Callable) -> void:
	var pn := panel(c, 22)
	pn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var s := col(scroll(pn), 12)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.call(s)
func shelf(to: Node, n: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = n
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	to.add_child(g)
	return g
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
	label(d, "%s %s" % ["지역 세트" if u.has("set") else D.RAR[p[2]], D.KIND_KO[p[4]] if p[4] else D.SLOT_KO[p[3]]], 24, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	rule(d)
	if u.has("set"): rich(d, "%s 2개: %s\n4개: %s" % [D.SETS[u.set].n, D.SETS[u.set][2].d, D.SETS[u.set][4].d])
	elif u:
		own(d, p[0])
		rich(d, u.d)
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
func codex_wins(s: Node) -> void: # 무기마다의 완주 기록
	rich(s, "3막 보스를 잡을 때 들고 있던 무기로 기록이 남습니다. 무기마다 처음 완주하면 경험 200과 골드를 세 배로 받습니다.", 20, TXT, false)
	var g := shelf(s, 1 if tall else 2)
	for k in D.KINDS:
		var o: Dictionary = v.save.won.get(k, {})
		var p := panel(g, 14, "card", Color(1.1, 1.05, .9) if o else Color(.66, .62, .7))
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
			line(q, "가장 높은 난이도", str(o.t.max()), Color("cf98ff"), 20)
			line(q, "가장 빠른 완주", clock_text(o.time), GOOD, 20)
		else: label(q, "아직 완주하지 못했습니다", 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		label(q, "이 무기로 잡은 보스 %d" % v.tally("k_" + k), 20, DIM)
	var p := panel(g, 14, "card", Color(1.1, 1.05, .9))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	var q := col(p, 3)
	label(q, "모든 모험", 24, ROSE)
	for x in [["완주", "%d번" % v.save.wins], ["열린 난이도", "%d" % v.save.tier], ["가장 높은 강화", "+%d" % maxi(v.tally("top_plus"), v.save.items.reduce(func(a, i): return maxi(a, i.plus), 0))], ["부서진 장비", "%d개" % v.tally("broken")]]: line(q, x[0], x[1], GOLD, 20)
static func pct(x: float) -> String: return "-" if x <= 0 else ("%.4f%%" if x < .005 else "%.3f%%" if x < .1 else "%.2f%%" if x < 1 else "%.1f%%") % x

func codex_odds(s: Node) -> void: Hall.odds(self, s)
# ---------- 판 안 ----------
var taste := ""          # 유물 선택 창에서 살펴보는 유물
static func relic_card(b: Control, pane: Rect2, r: int, on: bool, hot: bool) -> void: # 글자 없이 빛깔과 장식만으로 등급을 알아보는 유물 카드
	var t: Color = D.RCOL[r]
	var z := b.size
	b.draw_rect(Rect2(Vector2.ZERO, z), INK)
	b.draw_rect(Rect2(4, 4, z.x - 8, z.y - 8), t.lightened(.3) if hot else t)
	b.draw_rect(Rect2(4, 4, z.x - 8, 4), t.lightened(.5))
	b.draw_rect(Rect2(4, z.y - 8, z.x - 8, 4), t.darkened(.35))
	b.draw_rect(Rect2(12, 12, z.x - 24, z.y - 24), INK)
	b.draw_rect(Rect2(16, 16, z.x - 32, z.y - 32), PLUM.lerp(t, .2))
	b.draw_rect(pane, t.darkened(.5).lerp(PLUM, .1)) # 그림 자리는 짙은 등급 빛깔, 가운데로 갈수록 밝다
	for i in 3:
		var g := pane.grow_individual(-pane.size.x * (.14 + .1 * i), -8.0 * (i + 1), -pane.size.x * (.14 + .1 * i), -8.0 * (i + 1))
		if g.size.y > 0: b.draw_rect(g, Color(t.lightened(.15), .2 + .08 * i))
	if r >= 3: # 고대부터 모서리에 보석이 박히고, 귀할수록 커진다
		var s := 8.0 + 2 * mini(r - 3, 4)
		for c in [Vector2(8, 8), Vector2(z.x - 8, 8), Vector2(8, z.y - 8), z - Vector2(8, 8)]:
			for k in [[s + 4, INK], [s, t.lightened(.25)], [s * .45, Color.WHITE]]: b.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -k[0]), c + Vector2(k[0], 0), c + Vector2(0, k[0]), c + Vector2(-k[0], 0)]), k[1])
	if on: # 고른 카드
		b.draw_rect(Rect2(-5, -5, z.x + 10, z.y + 10), Color("fff3c0"), false, 8)
static func card_back(c: Control, wide: float, high: float, k: float) -> void: # 유물 카드 뒷면. k는 펼친 너비
	c.draw_set_transform(Vector2(wide / 2 * (1 - k), 0), 0, Vector2(k, 1))
	var r := Rect2(0, 0, wide, high)
	Notice.stairs(c, r, INK, 4.0)
	Notice.stairs(c, r.grow(-4), Color("d8962c"), 4.0)
	c.draw_rect(Rect2(12, 4, wide - 24, 4), Color("ffe9a0"))
	Notice.stairs(c, r.grow(-12), INK, 4.0)
	var q := r.grow(-16)
	c.draw_rect(q, Color("35306a"))
	var z := 32.0 # 마름모 무늬
	for y in int(q.size.y / z) + 1: for x in int(q.size.x / z) + 1:
		var o := (q.get_center() + Vector2(x - int(q.size.x / z / 2), y - int(q.size.y / z / 2)) * z)
		if not q.grow(-12).has_point(o): continue
		var e := 9.0 if (x + y) % 2 else 5.0
		c.draw_colored_polygon(PackedVector2Array([o - Vector2(0, e), o + Vector2(e, 0), o + Vector2(0, e), o - Vector2(e, 0)]), Color("4a4590") if (x + y) % 2 else Color("6a62b8"))
	for i in 4: # 네 귀의 금장식
		var o := Vector2(q.position.x if i % 2 == 0 else q.end.x, q.position.y if i < 2 else q.end.y)
		var d := Vector2(1 if i % 2 == 0 else -1, 1 if i < 2 else -1)
		c.draw_colored_polygon(PackedVector2Array([o, o + Vector2(34 * d.x, 0), o + Vector2(0, 34 * d.y)]), Color("d8962c"))
		c.draw_colored_polygon(PackedVector2Array([o, o + Vector2(22 * d.x, 0), o + Vector2(0, 22 * d.y)]), Color("ffd860"))
	c.draw_circle(r.get_center(), 86 if high > 300 else 74, Color("2a2658"))
	c.draw_set_transform(Vector2.ZERO)
	var s: Array = Atlas.AT.crest
	var g := Vector2(s[2] * k, s[3]) * 3
	c.draw_texture_rect_region(Art.tex, Rect2((r.get_center() - g / 2).round(), g), Rect2(s[0], s[1], s[2], s[3]))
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
	var high := (236.0 if l.size() < 4 else 204.0) if tall else 416.0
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
		var st := {"open": false, "back": 1.0, "t": randf() * 9, "hot": 0.0}
		var b := button(hold, "", func():
			taste = id
			for x in cards: x.queue_redraw()
			fill[0].call())
		cards.append(b)
		b.set_meta("card", true)
		b.size = hold.custom_minimum_size
		b.z_index = 1 # 햇살이 옆 카드를 덮지 않게
		b.pivot_offset = b.size / 2
		for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
		var pane := [Rect2(16, 16, 128, high - 32) if tall else Rect2(16, 16, wide - 32, 0)] # 그림이 놓이는 등급 빛깔의 자리
		b.draw.connect(func(): relic_card(b, pane[0], o.r, taste == id, b.is_hovered()))
		var q := col(b, 8) if not tall else col(b, 5)
		q.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		q.offset_left = 24
		q.offset_right = -24
		q.offset_top = 20
		q.offset_bottom = -20
		q.alignment = BoxContainer.ALIGNMENT_CENTER
		var done: Array = v.would(id)
		# 글이 길면 그림과 글씨를 줄여 카드 안에 다 들어가게 한다
		var size_ := [20, 56]
		var room := high - 40 - 44 - 20 - (0.0 if tall else 56.0 if done or D.pairs(id) else 0.0)
		for k in ([[24, 0], [20, 0]] if tall else [[24, 104], [24, 88], [20, 88], [24, 72], [20, 72], [20, 56]]):
			if tall_of(o.d, wide - (208 if tall else 52), k[0]) + (k[1] + 28 if k[1] else 0) <= room:
				size_ = k
				break
		var ic := Icon.make("r_" + id, 96 if tall else size_[1], Color.WHITE)
		if tall: # 세로: 그림은 왼쪽, 글은 오른쪽
			b.add_child(ic)
			ic.size = Vector2(96, 96)
			ic.position = Vector2(32, 36 if done or D.pairs(id) else (high - 96) / 2)
			q.offset_left = 164
		else:
			pane[0].size.y = size_[1] + 24
			ic.position = Vector2((wide - size_[1]) / 2, 28)
			ic.size = Vector2.ONE * size_[1]
			b.add_child(ic)
			q.offset_top = pane[0].end.y + 6
		var nl := label(q, o.n, 24, tone.lightened(.42), HORIZONTAL_ALIGNMENT_CENTER, true)
		nl.add_theme_font_override("font", BIG)
		var big_ := 32 # 이름은 한 줄에 들어가는 가장 큰 글씨로
		while big_ > 22 and BIG.get_string_size(o.n, HORIZONTAL_ALIGNMENT_LEFT, -1, big_).x > wide - (212 if tall else 56): big_ -= 2
		nl.add_theme_font_size_override("font_size", big_)
		gap_y(q, 6)
		rich(q, o.d, size_[0])
		q.set_meta("words", true)
		var side := q
		if tall and (done or D.pairs(id)): # 세로에서는 시너지를 그림 밑으로 내려 글 자리를 넓힌다
			side = VBoxContainer.new()
			side.mouse_filter = Control.MOUSE_FILTER_IGNORE
			side.alignment = BoxContainer.ALIGNMENT_CENTER
			b.add_child(side)
			side.position = Vector2(16, 136)
			side.size = Vector2(128, high - 156)
		if done: # 고르면 시너지가 깨어난다
			var cp := PanelContainer.new()
			cp.add_theme_stylebox_override("panel", box(Color("a8323c"), 0, 8, INK, 3))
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
				if st.back >= 1 and st.hot > 0: Hud.rays(hold, b.size / 2, (260 + 30 * o.r) * float(st.hot), Color(tone, .6 * float(st.hot)), st.t, 12) # 빛이 새어 나온다
				card_back(hold, wide, high, float(st.back)))
		if bot:
			st.open = true
			st.back = 0.0
			continue
		b.scale.x = 0
		b.disabled = true
		hold.create_tween().set_loops().tween_callback(func():
			st.t += .033
			if (st.open or st.hot > 0) and o.r >= 4: hold.queue_redraw()).set_delay(.033)
		var t := hold.create_tween()
		t.tween_interval(.2 + i * .16)
		if o.r >= 4: # 좋은 것은 뒤집히기 전에 뜸을 들이며 떤다
			t.tween_callback(func(): sfx.play("roll", 1 + o.r * .1))
			for j in 6 + (o.r - 4) * 3: t.tween_callback(func(): st.hot = minf(1, st.hot + .16))
			for j in 6 + (o.r - 4) * 3: t.tween_property(hold, "rotation", .03 if j % 2 else -.03, .045)
			t.tween_property(hold, "rotation", 0.0, .03)
		t.tween_method(func(x):
			st.back = x
			hold.queue_redraw(), 1.0, 0.0, .1)
		t.tween_callback(func():
			st.open = true
			if o.r >= 2: Motion.burst(self, hold.get_global_rect().get_center(), 10 + o.r * 4, [tone, tone.lightened(.5), Color.WHITE, Color("ffe070")], 150 + 20 * o.r)
			sfx.play(["pick", "pick", "rare", "rare", "legend", "unique", "mythic", "mythic", "mythic", "mythic"][o.r], 1 + .1 * o.r if o.r < 2 else 1.0))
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
		label(info, "%s의 시너지" % D.RELIC[taste].n if D.pairs(taste) else D.RELIC[taste].n, 24, D.RCOL[D.RELIC[taste].r].lightened(.22))
		if D.pairs(taste): synergy(info if tall else row(info, 14), taste)
		else: label(info, "다른 유물과 시너지는 없습니다. 적힌 힘을 그대로 얻습니다.", 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		eat.focus_mode = Control.FOCUS_ALL if pad else Control.FOCUS_NONE
		if pad: eat.grab_focus()
	fill[0].call()
	guard()

var busy := false     # 돌림판이 도는 동안에는 나갈 수 없다
func wheel() -> void: # 유물 돌림판: 한 번 돌려 멈춘 칸의 것을 얻는다
	again = wheel
	busy = false
	var c := center("wheel", 620)
	title(c, "유물 돌림판", 48 if tall else 40, Color("ff9ad0"), HORIZONTAL_ALIGNMENT_CENTER)
	var s := {"a": 0.0, "won": -1}
	var w := Control.new()
	var z := 196.0 if tall else 166.0
	w.custom_minimum_size = Vector2(z * 2 + 40, z * 2 + 36)
	w.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(w)
	var n := D.WHEEL.size()
	w.draw.connect(func():
		var o := Vector2(w.size.x / 2, z + 26)
		w.draw_circle(o, z + 8, INK)
		w.draw_circle(o, z + 2, Color("ffe0a8"))
		for i in n:
			var g0: float = s.a + i * TAU / n - PI / 2 - PI / n
			var l := PackedVector2Array([o])
			for j in 9: l.append(o + Vector2.from_angle(g0 + j * TAU / n / 8) * (z - 8))
			var k := Color(D.WHEEL[i][3])
			w.draw_colored_polygon(l, k.darkened(.12) if s.won != i else k.lightened(.3))
			w.draw_line(o, l[1], INK, 4)
			var at_ := o + Vector2.from_angle(g0 + PI / n) * z * .66
			Art.fit(w, D.WHEEL[i][1], at_, 62 if tall else 54)
			if D.WHEEL[i][5]: Art.fit(w, D.WHEEL[i][5], at_ + Vector2(22, 20), 36 if tall else 32)
		for i in 16: w.draw_circle(o + Vector2.from_angle(i * TAU / 16) * (z + 1), 5, Color("ffffff") if (i + int(s.a * 6)) % 2 else Color("ff7aa8"))
		w.draw_circle(o, 32, INK)
		w.draw_circle(o, 26, Color("ff9ad0"))
		Art.fit(w, "star", o, 32, Color("fff6d0"))
		w.draw_colored_polygon(PackedVector2Array([Vector2(o.x - 20, 0), Vector2(o.x + 20, 0), Vector2(o.x, 46)]), INK)
		w.draw_colored_polygon(PackedVector2Array([Vector2(o.x - 13, 5), Vector2(o.x + 13, 5), Vector2(o.x, 36)]), Color("ffe070")))
	var say := label(c, "어느 칸이든 유물이 나옵니다!", 24, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	var r := row(c, 12)
	var go := button(r, "돌리기!", func(): pass, true, false, 28)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var no := button(r, "닫기", func(): act.emit("close", null))
	go.pressed.connect(func():
		if busy: return
		busy = true
		go.disabled = true
		no.disabled = true
		var x: float = v.rng.randf() * D.WHEEL.reduce(func(t, e): return t + e[2], 0.0)
		var hit := 0
		for i in n:
			x -= D.WHEEL[i][2]
			if x < 0:
				hit = i
				break
		var to: float = TAU * 6 - hit * TAU / n + randf_range(-.36, .36) * TAU / n
		var last := {"k": 0}
		var t := w.create_tween()
		t.tween_method(func(k: float):
			s.a = k
			w.queue_redraw()
			if int(k / (TAU / n)) != last.k: # 칸이 넘어갈 때마다 딸깍
				last.k = int(k / (TAU / n))
				sfx.play("tap", 1.5), 0.0, to, .1 if bot else 3.4).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		t.tween_callback(func():
			s.won = hit
			w.queue_redraw()
			say.text = D.WHEEL[hit][0] + ("!" if not D.WHEEL[hit][0].ends_with("!") else "")
			say.add_theme_color_override("font_color", Color(D.WHEEL[hit][3]).lightened(.2))
			sfx.play("rare" if hit < 6 else "legend"))
		t.tween_interval(.9 if not bot else .05)
		t.tween_callback(func():
			busy = false
			act.emit("spun", hit)))
	guard()
static func per(x: float) -> String: return "%d%%" % roundi(x) if absf(x - roundf(x)) < .01 else "%.1f%%" % x # 강화 확률
func shop(from := Callable()) -> void: # 던전의 떠돌이 가게와 마을 상점
	if from.is_valid(): back = from
	again = shop
	screen("shop")
	var s := Stall.new(self)
	s.name = "stall"
	add_child(s)
	if docked(): s.offset_bottom = -Dock.high(get_viewport_rect().size)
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

func voyage(a: int, from: int) -> void: Finish.voyage(self, a, from)

func secured(got: Dictionary, a: int, up: bool) -> void: Finish.secured(self, got, a, up)

var land_ := 0 # 방금 끝낸 막의 지역. 모험이 끝난 뒤에도 뒤에 깔 풍경을 안다
func extras(c: Node, got: Dictionary) -> void: # 알, 펫, 숨은 문
	var l := []
	if got.get("pet"): l.append(["p_%s_0" % got.pet, "%s가 따라왔습니다!" % D.PET[got.pet].n, D.RCOL[3].lightened(.45)])
	if got.get("egg"): l.append(["egg0", "펫의 알을 주웠습니다. 장비 창의 펫에서 깨워 주세요", Color("ffe9a8")])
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
	t.texture = art("town")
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
	if v.crowned() and o.first: label(q, "다섯 무기 모두 완주! 진정한 디저트 영웅입니다", 20, Color("cf98ff"), HORIZONTAL_ALIGNMENT_CENTER, true)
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

func fallen(lost: Dictionary, sum: Dictionary) -> void: Finish.fallen(self, lost, sum)

func haul(to: Node, t: String, ic: String, c: Color) -> VBoxContainer: # 정산 창의 한 칸: 머리띠와 그 아래 내용
	var p := panel(to, 14, "card")
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size.x = 10
	var d := col(p, 6)
	var h := row(d, 8)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(Icon.make(ic, 34, Color.WHITE))
	label(h, t, 24, c).add_theme_font_override("font", B11)
	rule(d)
	return d
func tally_row(to: Node, o: Array) -> void: # [그림, 이름, 값, 단위, 빛깔]
	var q := row(to, 8)
	q.add_child(Icon.make(o[0], 30, Color.WHITE))
	label(q, o[1], 20, DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gap(q)
	label(q, o[2], 24, o[4])
	if o[3]: label(q, o[3], 20, DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER

func paused() -> void:
	again = paused
	var c := center("paused", 460)
	title(c, "일시정지" if v.run else "메뉴", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	button(c, "계속하기", func(): act.emit("close", null), true)
	button(c, "장비", func(): gear(paused))
	button(c, "설정", func(): options(paused))
	if not v.run: button(c, "첫 화면으로", func(): act.emit("title", null))
	if v.run: button(c, "포기하고 마을로", func(): ask("이번 막에서 주운 장비의 절반을 무작위로 잃습니다. 골드는 들고 갑니다. 포기할까요?", "포기", func(): act.emit("quit", null), paused))
	if DisplayServer.is_touchscreen_available(): label(c, "왼쪽 화면 어디든 끌어 이동 · AUTO 단추로 자동 공격\n오른쪽 단추: 빨강 공격, 파랑 대시, 보라 기술, 노랑 궁극기", 18, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	else: label(c, "이동 WASD · 공격 J/왼클릭 · 대시 Space\n기술 K, L (Q, E) · 궁극기 I (R) · 가방 Tab · 자동 공격 V\n게임패드: X 공격 · A 대시 · Y, B 기술 · RB 궁극기", 18, DIM, HORIZONTAL_ALIGNMENT_CENTER)

func options(from: Callable) -> void:
	again = func(): options(from)
	var c := center("options", 560 if tall else 900)
	if not tall: c.add_theme_constant_override("separation", 8)
	title(c, "설정", 42 if tall else 32, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var o: Dictionary = v.save.opt
	var g := shelf(c, 1 if tall else 2)
	for k in [["sound", "r_speaker", "효과음", "때리고 줍는 소리"], ["music", "r_jukebox", "음악", "마을과 던전의 배경 음악"], ["shake", "r_drum", "화면 흔들림", "때릴 때 흔들림과 진동"], ["num", "u_s_atk", "피해 숫자", "때릴 때 뜨는 숫자"], ["names", "u_note", "아이템 이름", "바닥 장비의 이름을 늘 보기"],
			["auto", "u_s_dance", "자동 공격", "가까운 적을 알아서 공격"], ["wear", "u_up", "자동 장착", "더 강한 장비를 바로 입기"], ["low", "r_snail" if Art.has("r_snail") else "u_s_flit", "낮은 화질", "느린 기기에서 켜세요"]]:
		switch(g, k[1], k[2], k[3], o.get(k[0], true), func():
			o[k[0]] = not o.get(k[0], true)
			v.write()
			act.emit("opt", null)
			options(from)).name = "opt_" + k[0]
	lens(c)
	switch(g, "u_chest", "자동 분해", "필요 없는 장비를 강화석으로", melt_name(), func(): tidy(func(): options(from)))
	var e := row(c, 12)
	if not v.run: button(e, "저장 옮기기", func(): move(func(): options(from))).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var x := button(e, "닫기", from, true)
	x.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	x.size_flags_stretch_ratio = 1.4
func lens(to: Node) -> Button: # 시점: 밀거나 눌러서 다섯 단계. 미는 동안 창이 옅어져 뒤의 화면이 바로 보인다
	var b := Button.new()
	b.name = "view"
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(10, 110)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = "시점"
	for k in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	var all: Array = Arena.VIEW
	var at := func() -> int: return clampi(int(v.save.opt.get("view", 2)), 0, all.size() - 1)
	var spot := func(i: int) -> float: return lerpf(56, b.size.x - 56, i / float(all.size() - 1))
	b.draw.connect(func():
		var z := b.size
		var now_: int = at.call()
		b.draw_rect(Rect2(Vector2.ZERO, z), Desk.DARK)
		b.draw_rect(Rect2(3, 3, z.x - 6, z.y - 6), Desk.BAND[1] if b.is_hovered() else Desk.BAND[0])
		Art.fit(b, "u_map", Vector2(30, 24), 30)
		b.draw_string(F11, Vector2(54, 33), "시점", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, TXT)
		b.draw_string(F11, Vector2(0, 33), all[now_][0] + ("보기" if now_ != 2 else ""), HORIZONTAL_ALIGNMENT_RIGHT, z.x - 16, 24, GOOD)
		b.draw_rect(Rect2(50, 55, z.x - 100, 14), INK)
		b.draw_rect(Rect2(53, 58, z.x - 106, 8), Color("4a3a50"))
		b.draw_rect(Rect2(53, 58, spot.call(now_) - 53, 8), Color("4f9e4a"))
		for i in all.size():
			var x: float = spot.call(i)
			if i == now_:
				b.draw_rect(Rect2(x - 15, 46, 30, 32), INK)
				b.draw_rect(Rect2(x - 11, 50, 22, 24), Color("fff4e0"))
				b.draw_rect(Rect2(x - 11, 69, 22, 5), Color("d8c0a0"))
			else:
				b.draw_rect(Rect2(x - 6, 54, 12, 16), INK)
				b.draw_rect(Rect2(x - 3, 57, 6, 10), Color("a08ca4"))
			b.draw_string(F9, Vector2(x - 60, 100), all[i][0], HORIZONTAL_ALIGNMENT_CENTER, 120, 20, GOOD if i == now_ else DIM))
	for k in ["mouse_entered", "mouse_exited"]: b.connect(k, b.queue_redraw)
	var put := func(i: int):
		if i == at.call(): return
		v.save.opt.view = i
		sfx.play("tap", .8 + i * .1)
		b.queue_redraw()
	var hold := [false, -9999]
	var fade := func(a: float): # 다른 줄과 장막을 옅게
		for x in to.get_children(): if x != b: x.modulate.a = a
		to.get_parent().self_modulate.a = a
		for x in get_children(): if x is ColorRect and x.has_meta("sheet"): x.modulate.a = a
	b.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			hold[0] = e.pressed
			hold[1] = Time.get_ticks_msec()
			fade.call(.12 if e.pressed else 1.0)
			if not e.pressed:
				v.write()
				act.emit("opt", null)
		if (e is InputEventMouseMotion or e is InputEventMouseButton) and hold[0]: put.call(clampi(roundi((e.position.x - 56) / (b.size.x - 112) * (all.size() - 1)), 0, all.size() - 1)))
	b.pressed.connect(func(): # 게임패드: 누를 때마다 다음 단계
		if Time.get_ticks_msec() - hold[1] < 400: return
		put.call((at.call() + 1) % all.size())
		v.write())
	to.add_child(b)
	return b
func switch(to: Node, ic: String, t: String, d_: String, on, f: Callable) -> Button: # 설정 한 줄: 그림, 이름, 설명, 오른쪽에 딸깍이. on이 글이면 그 글을 보인다
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(10, 74 if tall else 66)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = t
	for k in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	b.draw.connect(func():
		var z := b.size
		b.draw_rect(Rect2(Vector2.ZERO, z), Desk.DARK)
		b.draw_rect(Rect2(3, 3, z.x - 6, z.y - 6), Desk.BAND[1] if b.is_hovered() else Desk.BAND[0])
		Art.fit(b, ic, Vector2(36, z.y / 2), 40)
		b.draw_string(F11, Vector2(68, z.y / 2 - 4), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, TXT)
		b.draw_string(F9, Vector2(68, z.y / 2 + 21), d_, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, DIM)
		if on is String: # 고를 것이 여럿인 줄
			b.draw_string(F11, Vector2(0, z.y / 2 + 9), on + " >", HORIZONTAL_ALIGNMENT_RIGHT, z.x - 16, 24, GOOD if on != "끔" else DIM)
			return
		var s := Rect2(z.x - 82, z.y / 2 - 17, 66, 34)
		b.draw_rect(s, INK)
		b.draw_rect(s.grow(-4), Color("4f9e4a") if on else Color("3a2c40"))
		b.draw_rect(Rect2(s.position + Vector2(4, 4), Vector2(s.size.x - 8, 5)), Color(0, 0, 0, .2))
		var n := Rect2(s.position + Vector2(36 if on else 4, 4), Vector2(26, 26))
		b.draw_rect(n, Color("fff4e0") if on else Color("a08ca4"))
		b.draw_rect(Rect2(n.position + Vector2(0, 20), Vector2(26, 6)), Color("d8c0a0") if on else Color("74607c"))
		b.draw_string(F9, Vector2(s.position.x + (4 if on else 30), s.position.y + 24), "켬" if on else "끔", HORIZONTAL_ALIGNMENT_CENTER, 32, 20, Color.WHITE if on else DIM))
	for k in ["mouse_entered", "mouse_exited"]: b.connect(k, b.queue_redraw)
	b.pressed.connect(func():
		sfx.play("tap")
		f.call(), CONNECT_DEFERRED)
	to.add_child(b)
	return b
func mark(b: Button, on: bool) -> Button: # 볼일이 있는 단추의 오른쪽 위에 노란 느낌표
	if on: b.draw.connect(func():
		var q := Vector2(b.size.x - 8, 6)
		b.draw_circle(q, 12, INK)
		b.draw_circle(q, 9, Color("ffd23f"))
		b.draw_string(F9, q + Vector2(-20, 7), "!", HORIZONTAL_ALIGNMENT_CENTER, 40, 20, INK))
	return b
