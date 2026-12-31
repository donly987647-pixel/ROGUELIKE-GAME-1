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
var job := "bag"        # 장비창을 연 곳: bag smith sell stash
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
static func face(z: int) -> Font: return F9 if z <= 20 else F11 if z <= 24 else B11
static func snap(z: int) -> int: return 20 if z <= 21 else 24 if z <= 28 else 36 if z <= 42 else 48 if z <= 54 else roundi(z / 12.0) * 12

static var arts := {}
static func art(n: String) -> Texture2D: # art/의 그림
	if not arts.has(n): arts[n] = load("res://art/%s.png" % n)
	return arts[n]
const CUT := {"panel": 24, "card": 24, "dark": 24, "glasscard": 24}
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
	if n >= 100000000: return "%.1f억" % (n / 1e8)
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
func title(to: Node, t: String, z := 40, c := ROSE, al := HORIZONTAL_ALIGNMENT_LEFT) -> Label: # 흰 테를 두른 큰 글씨
	var l := label(to, t, maxi(z, 29), c, al)
	l.add_theme_font_override("font", B11)
	l.add_theme_color_override("font_outline_color", CREAM)
	l.add_theme_constant_override("outline_size", 14)
	return l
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
func gap(to: Node, wide := true) -> void:
	var c := Control.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wide: c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	else: c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	to.add_child(c)
func button(to: Node, t: String, f: Callable, main := false, off := false, z := 24) -> Button:
	var b := Button.new()
	z = snap(z)
	b.text = t
	b.disabled = off
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 56)
	b.add_theme_font_override("font", face(z) if not main else B11)
	b.add_theme_font_size_override("font_size", z if not main else maxi(z, 24))
	var k := "red" if main else "btn"
	b.add_theme_stylebox_override("normal", skin(k, 14))
	b.add_theme_stylebox_override("hover", skin(k + "_h", 14))
	b.add_theme_stylebox_override("pressed", skin(k + "_p", 14))
	b.add_theme_stylebox_override("disabled", skin("btn_x", 14))
	for x in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(x, Color.WHITE if main else TXT)
	b.add_theme_color_override("font_disabled_color", Color("a08c94"))
	if main:
		b.add_theme_color_override("font_outline_color", Color("8c1440"))
		b.add_theme_constant_override("outline_size", 8)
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
func scroll(to: Node) -> ScrollContainer:
	var s := ScrollContainer.new()
	s.follow_focus = true
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	to.add_child(s)
	return s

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
func clear() -> void:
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
	m.scale = Vector2(.94, .94)
	m.modulate.a = 0
	var t := m.create_tween().set_parallel()
	t.tween_property(m, "scale", Vector2.ONE, .2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(m, "modulate:a", 1.0, .1)
func screen(id: String, dim := .7) -> MarginContainer: # 화면 하나를 새로 깐다
	var new := now != id
	var at := picks().find(get_viewport().gui_get_focus_owner()) if pad and now == id else -1
	clear()
	now = id
	focus.call_deferred(at)
	if id in Hud.FULL: add_child(wall())
	else:
		var r := ColorRect.new()
		r.color = Color(.24, .08, .2, dim)
		r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if dim <= 0: r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(r)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["left", "right"]: m.add_theme_constant_override("margin_" + k, 36 if not tall else 12)
	for k in ["top", "bottom"]: m.add_theme_constant_override("margin_" + k, 22)
	add_child(m)
	if new: arrive(m)
	return m
func center(id: String, w: float, dim := .72) -> VBoxContainer: # 가운데 판
	var m := screen(id, dim)
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	var p := panel(c, 36 if not tall else 28, "panel")
	p.custom_minimum_size.x = minf(w, get_viewport_rect().size.x - 24)
	return col(p, 14)
func money(to: Node, gold: int, mats: int) -> void:
	var r := row(to, 8)
	r.add_child(Icon.make("u_gold", 34, Color.WHITE))
	label(r, num(gold), 24, GOLD)
	r.add_child(Icon.make("u_mats", 32, Color.WHITE))
	label(r, num(mats), 24, JADE)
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

func dummy(to: Node, id: String, z: float, k: float, live := true, got := true) -> Control: # 코스튬을 입은 모습
	var c := Control.new()
	c.custom_minimum_size = Vector2(z, z)
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := {"t": 0}
	c.draw.connect(func():
		var o := Vector2(c.size.x / 2, c.size.y - 6 * k)
		if got: Art.put(c, "shade", o, Vector2(k, k), 0, Color(.2, .1, .2, .25))
		var col_ := Color.WHITE if got else Icon.DARK
		if id == "chef":
			var h: Dictionary = v.at("helm")
			var a: Dictionary = v.at("armor")
			Hero.doll(c, o, s.t % 2, false, "i_" + D.page(h) if h else "", Color(Hero.CLOTH[D.page(a)]) if a else Color("7ab8f0"), k, col_)
		else: Art.put(c, "c_%s_%d" % [id, s.t % 2], o, Vector2(k, k), 0, col_))
	if live: c.create_tween().set_loops().tween_callback(func():
		s.t += 1
		c.queue_redraw()).set_delay(.4)
	to.add_child(c)
	return c

func unlocked(l: Array) -> void: # 새 코스튬
	again = func(): unlocked(l)
	var c := center("unlocked", 660)
	title(c, "새 코스튬!", 60, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var f := flow(c, 18)
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	for id in l.slice(0, 6):
		var q := col(f, 4)
		q.custom_minimum_size.x = 170
		dummy(q, id, 156, 3.0)
		label(q, D.COSTUME[id].n, 24, ROSE, HORIZONTAL_ALIGNMENT_CENTER, true)
	label(c, "마을 의상실에서 갈아입을 수 있습니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	button(c, "닫기", func(): act.emit("close", null), true)
	guard()

var suit := ""          # 의상실에서 고른 코스튬
func wardrobe() -> void:
	again = wardrobe
	if not D.COSTUME.has(suit): suit = v.save.costume
	var m := screen("wear", .6)
	var all := col(m, 10)
	var head := row(all, 14)
	title(head, "의상실  %d/%d" % [v.save.costumes.size(), D.COSTUME.size()], 36)
	gap(head)
	money(panel(head, 12, "card"), v.save.gold, v.save.mats)
	button(head, "닫기", func(): act.emit("close", null)).custom_minimum_size.x = 110
	var r: BoxContainer = col(all, 12) if tall else row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var o: Dictionary = D.COSTUME[suit]
	var got: bool = v.save.costumes.has(suit)
	var lp := panel(r, 24)
	lp.custom_minimum_size.x = 0 if tall else 400
	var l := col(lp, 10)
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	dummy(l, suit, 190 if tall else 230, 4.0 if tall else 5.0, true, got)
	title(l, o.n, 36, ROSE if got else DIM, HORIZONTAL_ALIGNMENT_CENTER)
	rich(l, o.d)
	rule(l)
	if got:
		var on: bool = v.save.costume == suit
		label(l, "얻은 법: " + o.how, 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		button(l, "입고 있어요" if on else "갈아입기", func():
			v.put_on(suit)
			sfx.play("relic")
			act.emit("wear", null)
			wardrobe(), true, on)
	elif o.has("cost"): button(l, "구입  %s 골드" % num(o.cost), func():
		if v.buy_costume(suit):
			sfx.play("unique")
			wardrobe(), true, v.save.gold < o.cost)
	else:
		label(l, "얻는 법: " + o.how, 24, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
		if o.need[1] > 1 and o.need[0] != "tier": label(l, "%s / %s" % [num(mini(v.tally(o.need[0]), o.need[1])), num(o.need[1])], 24, JADE, HORIZONTAL_ALIGNMENT_CENTER)
	var pn := panel(r, 20)
	pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var f := flow(scroll(pn), 10)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id in D.COSTUME:
		var has_: bool = v.save.costumes.has(id)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.custom_minimum_size = Vector2(144, 180)
		b.draw.connect(func():
			Cell.frame(b, Rect2(0, 0, 144, 180), Color("ff8ab0"), 1, has_)
			if v.save.costume == id: b.draw_string(B11, Vector2(0, 170), "착용", HORIZONTAL_ALIGNMENT_CENTER, 144, 24, GOOD)
			if id == suit: b.draw_rect(Rect2(2, 2, 140, 176), Color("ff4a78"), false, 5))
		b.pressed.connect(func():
			suit = id
			sfx.play("tap")
			wardrobe(), CONNECT_DEFERRED)
		f.add_child(b)
		var d := dummy(b, id, 124, 3.0, false, has_)
		d.position = Vector2(10, 38)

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
	var m := screen("ranch", .6)
	var all := col(m, 10)
	var head := row(all, 14)
	title(head, "펫 목장  %d/%d" % [v.save.pets.size(), D.PET.size()], 36)
	gap(head)
	button(head, "닫기", func(): act.emit("close", null)).custom_minimum_size.x = 110
	var r: BoxContainer = col(all, 12) if tall else row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var o: Dictionary = D.PET[pal]
	var got: bool = v.save.pets.has(pal)
	var lv: int = maxi(1, v.pet_level(pal))
	var lp := panel(r, 24)
	lp.custom_minimum_size.x = 0 if tall else 430
	var l := col(lp, 10)
	l.alignment = BoxContainer.ALIGNMENT_CENTER
	creature(l, pal, 150 if tall else 180, true, got)
	title(l, o.n if got else "???", 36, ROSE if got else DIM, HORIZONTAL_ALIGNMENT_CENTER)
	if got:
		label(l, "%s · %d단계" % [D.PET_KO[o.r], lv], 24, D.PET_COL[o.r], HORIZONTAL_ALIGNMENT_CENTER)
		var bar := Control.new()
		bar.custom_minimum_size = Vector2(340, 28)
		bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		bar.draw.connect(func():
			var xp: int = v.save.pets[pal]
			var top: bool = lv >= D.PET_XP.size()
			var u: float = 1.0 if top else float(xp - D.PET_XP[lv - 1]) / (D.PET_XP[lv] - D.PET_XP[lv - 1])
			bar.draw_rect(Rect2(0, 0, 340, 28), INK)
			bar.draw_rect(Rect2(4, 4, 332 * u, 20), Color("7ad86a"))
			bar.draw_string_outline(F9, Vector2(0, 21), "다 자랐어요" if top else "%d / %d" % [xp - D.PET_XP[lv - 1], D.PET_XP[lv] - D.PET_XP[lv - 1]], HORIZONTAL_ALIGNMENT_CENTER, 340, 20, 6, INK)
			bar.draw_string(F9, Vector2(0, 21), "다 자랐어요" if top else "%d / %d" % [xp - D.PET_XP[lv - 1], D.PET_XP[lv] - D.PET_XP[lv - 1]], HORIZONTAL_ALIGNMENT_CENTER, 340, 20, Color.WHITE))
		l.add_child(bar)
		rich(l, D.pet_say(pal, lv))
		if lv < D.PET_XP.size(): rich(l, "다음 단계: " + D.pet_say(pal, lv + 1), 20, DIM)
		var on: bool = v.save.pet == pal
		button(l, "쉬게 하기" if on else "함께 가기", func():
			v.bring(pal)
			sfx.play("relic")
			act.emit("hatched", null)
			ranch(), not on)
	else: label(l, "알에서 태어나기를 기다리고 있어요" if o.r < 2 else "아주 드물게 알에서 태어나거나, 숨은 보스를 물리치면 따라옵니다", 24, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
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
	label(et, "보스가 알을 떨어뜨립니다. 같은 펫이 또 태어나면 그만큼 자랍니다", 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	button(er, "깨우기", func():
		var h := v.hatch()
		if h: hatching(h), true, v.save.egg < 1).custom_minimum_size = Vector2(130, 60)
	var pn := panel(side, 18)
	pn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var f := flow(scroll(pn), 10)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id in D.PET:
		var has_: bool = v.save.pets.has(id)
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.custom_minimum_size = Vector2(144, 172)
		b.draw.connect(func():
			Cell.frame(b, Rect2(0, 0, 144, 172), D.PET_COL[D.PET[id].r], D.PET[id].r + 1, has_)
			b.draw_string(B11, Vector2(0, 160), "???" if not has_ else "함께" if v.save.pet == id else "%d단계" % v.pet_level(id), HORIZONTAL_ALIGNMENT_CENTER, 144, 24, DIM if not has_ else GOOD if v.save.pet == id else TXT)
			if id == pal: b.draw_rect(Rect2(2, 2, 140, 168), Color("ff4a78"), false, 5))
		b.pressed.connect(func():
			pal = id
			sfx.play("tap")
			ranch(), CONNECT_DEFERRED)
		f.add_child(b)
		creature(b, id, 116, false, has_).position = Vector2(14, 14)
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
	var tone: Color = D.PET_COL[D.PET[o.id].r]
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
	label(b, "%s · %d단계" % [D.PET_KO[D.PET[o.id].r], o.lv], 24, tone, HORIZONTAL_ALIGNMENT_CENTER)
	rich(b, D.pet_say(o.id, o.lv) if o.new else "또 만났네요! 경험 %d을 얻었습니다%s" % [D.PET_TWIN, ". 단계가 올랐습니다!" if o.lv > o.was else ""])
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
	var c := center("hunt", 760)
	title(c, "디저트 던전")
	var r := row(c, 14)
	button(r, "◀", func():
		tier -= 1
		hunt(), false, tier <= 1).custom_minimum_size.x = 70
	var t := title(r, "난이도 %d" % tier, 48, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, "▶", func():
		tier += 1
		hunt(), false, tier >= v.save.tier).custom_minimum_size.x = 70
	if tier >= v.save.tier: label(c, "이 난이도의 3막까지 깨면 다음 난이도가 열립니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	medals(c, tier)
	var g := GridContainer.new()
	g.columns = 1 if tall else 2
	g.add_theme_constant_override("h_separation", 50)
	c.add_child(g)
	for x in [["적 생명력", "×%.1f" % pow(D.TIER_HP, tier - 1)], ["적 공격력", "×%.1f" % pow(D.TIER_DMG, tier - 1)], ["장비 레벨", "%d ~ %d" % [D.ilv(tier, 0), D.ilv(tier, 2)]], ["전설 이상 확률", "×%.2f" % D.leg_mul(tier)]]:
		var q := row(g)
		q.custom_minimum_size.x = 320 if not tall else 620
		label(q, x[0], 22, DIM)
		gap(q)
		label(q, x[1], 24)
	var rs := shelf(c, 1 if tall or tier < 5 else 2)
	rs.add_theme_constant_override("h_separation", 40)
	rs.add_theme_constant_override("v_separation", 4)
	for k in D.TIER_RULE: if tier >= k: label(rs, "·  " + D.TIER_RULE[k], 21, BAD)
	if tier >= D.DEEP_TIER: label(rs, "·  고난도 전용 장비가 나온다", 20, D.RCOL[4])
	label(c, "막 보스를 잡으면 그 막에서 얻은 장비와 골드가 내 것이 됩니다.\n그 전에 쓰러지면 그 막에서 얻은 것만 잃습니다.", 20, TXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	button(c, "끝없는 케이크 탑   최고 %d층" % v.record() if v.tower_open() else "끝없는 케이크 탑: 3막을 처음 깨면 열립니다", tower, false, not v.tower_open(), 24)
	var b := row(c)
	button(b, "돌아가기", func(): act.emit("close", null)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(b, "출발", func(): act.emit("begin", tier), true).size_flags_horizontal = Control.SIZE_EXPAND_FILL

func tower() -> void: # 끝없는 탑: 어디서 시작할지 고른다
	tier = clampi(tier, 1, v.save.tier)
	again = tower
	var c := center("tower", 760)
	var h := row(c, 16)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(Icon.make("u_tower", 72, Color.WHITE))
	title(h, "끝없는 케이크 탑")
	var r := row(c, 14)
	button(r, "◀", func():
		tier -= 1
		tower(), false, tier <= 1).custom_minimum_size.x = 70
	title(r, "시작 난이도 %d" % tier, 36, ROSE, HORIZONTAL_ALIGNMENT_CENTER).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, "▶", func():
		tier += 1
		tower(), false, tier >= v.save.tier).custom_minimum_size.x = 70
	line(c, "이 난이도 최고 기록", "%d층" % int(v.save.deep.get(str(tier), 0)), GOLD, 24)
	rule(c)
	for t in ["한 층은 방 2개와 보스 하나입니다. 끝은 없습니다.", "층이 오를수록 적은 강해지고 장비 레벨도 올라갑니다.", "세 층마다 다음 난이도의 규칙이 더해집니다.", "보스를 잡을 때마다 전리품이 확정되고, 그때 마을로 돌아올 수 있습니다.", "새 기록이 %d층, %d층, %d층…에 닿으면 유니크 이상 장비를 하나 받습니다." % [D.DEEP_GIFT, D.DEEP_GIFT * 2, D.DEEP_GIFT * 3]]: rich(c, "·  " + t, 20, TXT, false)
	var b := row(c)
	button(b, "돌아가기", hunt).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(b, "오르기", func(): act.emit("climb", tier), true).size_flags_horizontal = Control.SIZE_EXPAND_FILL

# ---------- 의뢰 게시판 ----------
var prize := {}         # 방금 받은 보상
func board() -> void:
	again = board
	var m := screen("board")
	var all := col(m, 12)
	var head := row(all, 14)
	title(head, "의뢰 게시판", 36)
	gap(head)
	money(panel(head, 12, "card"), v.save.gold, v.save.mats)
	button(head, "닫기", func():
		prize = {}
		act.emit("close", null)).custom_minimum_size.x = 110
	var l := v.board()
	var r: BoxContainer = col(all, 12) if tall else row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for i in l.size():
		var q: Dictionary = l[i]
		var o: Dictionary = D.QUEST[q.q]
		var n := v.progress(q)
		var done: bool = n >= q.n
		var p := panel(r, 20, "panel", Color("fff4c0") if done else Color.WHITE)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var d := col(p, 8)
		d.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := Icon.make(o.ic, 72 if tall else 96, Color.WHITE, Color(1, .7, .4, .5) if done else Color(0, 0, 0, 0))
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		if not tall: d.add_child(ic)
		title(d, o.n, 24, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
		rich(d, o.d % q.n)
		var bar := Control.new() # 얼마나 했는지
		bar.custom_minimum_size = Vector2(0, 34)
		bar.draw.connect(func():
			var z := Rect2(Vector2.ZERO, bar.size)
			bar.draw_rect(z, INK)
			bar.draw_rect(z.grow(-4), Color("e8d4cc"))
			bar.draw_rect(Rect2(4, 4, (z.size.x - 8) * n / q.n, z.size.y - 8), Color("6acb70") if done else Color("ff9ab8"))
			bar.draw_string(F9, Vector2(0, 24), "%d / %d" % [n, q.n], HORIZONTAL_ALIGNMENT_CENTER, z.size.x, 20, INK))
		d.add_child(bar)
		var w := row(d, 6)
		w.alignment = BoxContainer.ALIGNMENT_CENTER
		for k in [["u_gold", q.gold, GOLD], ["u_mats", q.mats, JADE], ["u_note", q.note, Color("c8601c")]]:
			w.add_child(Icon.make(k[0], 30, Color.WHITE))
			label(w, num(k[1]), 20, k[2])
		if done: button(d, "보상 받기", func():
			prize = v.claim(i)
			sfx.play("unique" if prize.has("item") else "secure")
			board(), true)
		else: button(d, "다른 의뢰로  %s 골드" % num(v.swap_cost()), func():
			if v.swap_quest(i): sfx.play("coin")
			board(), false, v.save.gold < v.swap_cost(), 20)
	var f := panel(all, 14, "card")
	var fr: BoxContainer = row(f, 14) if not tall else col(f, 8)
	fr.alignment = BoxContainer.ALIGNMENT_CENTER
	var sr := row(fr, 6)
	sr.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in D.STAMPS: sr.add_child(Icon.make("u_stamp", 48, Color.WHITE if i < v.save.stamps else Color(.35, .2, .3, .25)))
	if prize:
		label(fr, "받았습니다! 골드 %s · 재료 %d · 조각 %d" % [num(prize.gold), prize.mats, prize.note], 20, GOOD, HORIZONTAL_ALIGNMENT_CENTER, tall)
		if prize.has("item"):
			var pr := row(fr, 8)
			pr.alignment = BoxContainer.ALIGNMENT_CENTER
			pr.add_child(Cell.make(prize.item, 60))
			label(pr, "특별 상자: %s" % prize.item.n, 20, D.tint(prize.item).darkened(.15))
	else: label(fr, "도장 %d개를 모으면 보스급 장비가 든 특별 상자를 받습니다" % D.STAMPS, 20, TXT, HORIZONTAL_ALIGNMENT_CENTER, tall)

func guide() -> void: # 마을 지도: 고르면 바로 들어간다
	again = guide
	var c := center("guide", 660 if tall else 900)
	title(c, "마을 지도", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var top := col(c)
	var g := shelf(c, 1 if tall else 3)
	for id in Arena.PLACES:
		var o: Dictionary = Arena.PLACES[id]
		var b := button(top if id == "gate" else g, "", func(): act.emit("go", id), id == "gate")
		b.custom_minimum_size = Vector2(0, 78 if tall else 88)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.draw.connect(func():
			var lit: bool = id == "gate"
			b.draw_string(B11, Vector2(0, b.size.y / 2 - 6), o.n + ("  !" if v.badge(id) else ""), HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 24, Color.WHITE if lit else ROSE if v.badge(id) else TXT)
			b.draw_string(F9, Vector2(0, b.size.y / 2 + 22), o.d, HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 20, CREAM if lit else DIM))
	button(c, "닫기", func(): act.emit("close", null))

# ---------- 첫 화면 ----------
func intro() -> void:
	again = intro
	var m := screen("intro", 0)
	var t := TextureRect.new()
	t.texture = art("title_tall" if tall else "title")
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(t)
	move_child(t, 0)
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	move_child(c, 1)
	var s := {"t": 0.0}
	c.draw.connect(func(): stage(c, s.t))
	c.create_tween().set_loops().tween_callback(func():
		s.t += .04
		c.queue_redraw()).set_delay(.04)
	var b := col(m, 12)
	b.alignment = BoxContainer.ALIGNMENT_END
	if tall: m.add_theme_constant_override("margin_bottom", 130)
	else: m.add_theme_constant_override("margin_bottom", 44)
	var to: BoxContainer = b if tall else row(b, 14) # 가로에서는 성이 보이게 한 줄로
	to.alignment = BoxContainer.ALIGNMENT_CENTER if not tall else BoxContainer.ALIGNMENT_END
	if not tall and v.had: b.move_child(to, 0)
	var add := func(x: String, f: Callable, main: bool, off: bool, z: int, w: float) -> Button:
		var o := button(to, x, f, main, off, z)
		o.custom_minimum_size = Vector2(w if tall else w * .72, 72)
		o.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		return o
	var has_: bool = v.had
	add.call("이어하기", func(): act.emit("enter", null), true, not has_, 36, 400.0)
	if has_: label(b, "난이도 %d · 전투력 %s · 골드 %s" % [v.save.tier, num(Vault.power(v.stats())), num(v.save.gold)], 20, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER).add_theme_constant_override("outline_size", 10)
	if has_: b.get_child(-1).add_theme_color_override("font_outline_color", INK)
	add.call("새로하기", func():
		if has_: ask("처음부터 새로 시작할까요? 지금 기록은 따로 보관되고, 첫 화면의 '이전 기록'으로 되돌릴 수 있습니다.", "새로하기", func(): act.emit("fresh", null), intro)
		else: act.emit("fresh", null), not has_, false, 36, 400.0)
	var r := row(b, 12) if tall else to
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	button(r, "설정", func(): options(intro)).custom_minimum_size = Vector2(194, 54 if tall else 72)
	if v.has_old(): button(r, "이전 기록", func(): ask("보관해 둔 이전 기록으로 바꿀까요? 지금 기록은 대신 보관됩니다.", "바꾸기", func(): act.emit("swap", null), intro)).custom_minimum_size = Vector2(194, 54 if tall else 72)
func stage(c: Control, t: float) -> void: # 첫 화면의 움직이는 것들: 떨어지는 설탕, 쫓고 쫓기는 무리, 통통 튀는 제목
	var z := c.size
	for i in 40:
		var u := fmod(t * (.05 + .02 * (i % 4)) + i * .173, 1.0)
		var p := Vector2(fmod(i * 97.0 + sin(t + i) * 24, z.x), u * (z.y + 40) - 20)
		c.draw_set_transform(p, t * (1 + i % 3) + i)
		c.draw_rect(Rect2(-7, -2.5, 14, 5), [Color("ff7aa0"), Color("ffe070"), Color("8ae0d0"), Color("b090ff"), Color.WHITE][i % 5])
	c.draw_set_transform(Vector2.ZERO)
	var y := z.y - (26 if not tall else 120)
	var x := fmod(t * 120, z.x + 760) - 120 # 쫓기는 간식 떼와 쫓아가는 꼬마 파티시에
	var foes := ["jelly", "cookie", "mallow", "donut", "cone"]
	for i in foes.size():
		var hop := absf(sin(t * 7 + i * 1.3)) * 22
		Art.put(c, "shade", Vector2(x - i * 74, y), Vector2(2.6, 2.6), 0, Color(.2, .05, .2, .3))
		Art.put(c, "%s_%d" % [foes[i], int(t * 6 + i) % 2], Vector2(x - i * 74, y - hop), Vector2(3, 3))
	var w := Hero.dress(v)
	Art.put(c, "shade", Vector2(x - 500, y), Vector2(3, 3), 0, Color(.2, .05, .2, .3))
	Hero.doll(c, Vector2(x - 500, y), 2 + int(t * 9) % 4, false, w[0], w[1], 3.0, Color.WHITE)
	var big := 84 if not tall else 96
	for i in 2 if tall else 1:
		var line_: String = ["디저트 왕국", "대소동"][i] if tall else "디저트 왕국 대소동"
		var wide := B11.get_string_size(line_, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
		var q := Vector2((z.x - wide) / 2, (120 if not tall else 270) + i * (big + 6))
		for pass_ in 3: # 테두리를 먼저 모두 깔고 글씨를 얹는다
			var at := q
			for j in line_.length():
				var ch := line_[j]
				var u := clampf(t * 2.4 - (i * 5 + j) * .16, 0, 1)
				var o := at + Vector2(0, -170 * (1 - u) * (1 - u) - absf(sin(u * PI * 2)) * 24 * (1 - u) + sin(t * 2 + j + i) * 4)
				if u > 0:
					if pass_ == 0: c.draw_string_outline(B11, o + Vector2(0, 8), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 40, INK)
					elif pass_ == 1: c.draw_string_outline(B11, o, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, big, 24, Color("ff4a7a"))
					else:
						c.draw_string(B11, o + Vector2(0, 6), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, big, Color("ffc0d4"))
						c.draw_string(B11, o, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, big, Color("fffaf0"))
				at.x += B11.get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x

# ---------- 비밀 주방 ----------
static func dish(id: String, n: int) -> String: # n단계일 때의 설명
	var o: Dictionary = D.COOK[id]
	return o.d[n - 1] if o.d is Array else o.d % (o.k * n)
func kitchen() -> void:
	again = kitchen
	var keep := seen_at("dishes")
	var m := screen("cook")
	var all := col(m, 10)
	var head := row(all, 14)
	title(head, "비밀 주방", 36)
	var hint := "방을 깰 때마다 레시피 조각이 모이고, 쓰러져도 잃지 않습니다"
	if not tall: label(head, hint, 20, CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gap(head)
	var mr := row(panel(head, 12, "card"), 8)
	mr.add_child(Icon.make("u_note", 34, Color.WHITE))
	label(mr, "조각 %s" % num(v.save.note), 24, GOLD)
	button(head, "닫기", func(): act.emit("close", null)).custom_minimum_size.x = 110
	if tall: label(all, hint, 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER, true)
	var sc := scroll(all)
	sc.name = "dishes"
	var g := shelf(sc, 1 if tall else 3)
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in ["h_separation", "v_separation"]: g.add_theme_constant_override(k, 10)
	for id in D.COOK:
		var o: Dictionary = D.COOK[id]
		var n := v.cook(id)
		var full: bool = n >= o.cost.size()
		var p := panel(g, 16 if tall else 12, "card", Color.WHITE if v.ready(id) or n else Color("eadcdc"))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var q: BoxContainer = row(p, 14) if tall else col(p, 6)
		var top := row(q, 12) if not tall else q
		var ic := Icon.make("u_k_" + id, 64, Color.WHITE)
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		top.add_child(ic)
		var t := col(top, 4)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.alignment = BoxContainer.ALIGNMENT_CENTER
		label(t, o.n, 24, ROSE)
		var dots := Control.new() # 단계만큼 채워지는 사탕
		dots.custom_minimum_size = Vector2(150, 18)
		dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dots.draw.connect(func():
			for i in o.cost.size():
				dots.draw_rect(Rect2(i * 26, 0, 20, 16), INK)
				dots.draw_rect(Rect2(i * 26 + 3, 3, 14, 10), Color("ff8a3c") if i < n else Color("d8c4c0")))
		t.add_child(dots)
		var w := col(t if tall else q, 2)
		w.size_flags_vertical = Control.SIZE_EXPAND_FILL
		if n: rich(w, "지금  " + dish(id, n), 20, TXT, false)
		if not full: rich(w, "다음  " + dish(id, n + 1), 20, DIM, false)
		var b := button(q, "다 배웠어요" if full else "배우기  %d" % o.cost[n], func():
			if v.learn(id):
				sfx.play("relic")
				act.emit("wear", null)
				kitchen(), v.ready(id), not v.ready(id))
		b.custom_minimum_size = Vector2(170 if tall else 0, 52 if tall else 46)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sc.set_deferred("scroll_vertical", keep)

# ---------- 수련장 ----------
var school := ""       # 수련장에서 보고 있는 무기
func dojo() -> void:
	again = dojo
	if school == "": school = v.at("weapon").get("kind", "sword")
	var keep := seen_at("moves")
	var m := screen("dojo")
	var all := col(m, 10)
	var head := row(all, 14)
	title(head, "수련장", 36)
	if not tall: label(head, "무기마다 기술 둘을 골라 갑니다", 20, CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	gap(head)
	var mr := row(panel(head, 12, "card"), 8)
	mr.add_child(Icon.make("u_note", 34, Color.WHITE))
	label(mr, "조각 %s" % num(v.save.note), 24, GOLD)
	button(head, "닫기", func(): act.emit("close", null)).custom_minimum_size.x = 110
	var kinds := row(all, 8)
	for k in D.KINDS:
		var b := button(kinds, D.KIND_KO[k], func():
			school = k
			dojo(), false, false, 24)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if k == school: for x in [["normal", "red"], ["hover", "red_h"]]: b.add_theme_stylebox_override(x[0], skin(x[1], 4))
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
			var b := button(r, "배우기  조각 %d" % o.cost, func():
				if v.study(id): sfx.play("relic")
				dojo(), v.save.note >= o.cost, v.save.note < o.cost)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 46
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
	return (D.RAR[o.melt] + (" 이하" if o.melt else "") if o.melt >= 0 else "약한 것") + (" → 골드" if o.cash else " → 재료") if o.melt >= 0 or o.weak else "끔"
func tidy(from: Callable) -> void:
	again = func(): tidy(from)
	var o: Dictionary = v.save.opt
	var set_ := func(k: String, x):
		o[k] = x
		v.write()
		tidy(from)
	var c := center("tidy", 720)
	title(c, "자동 정리", 42, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "던전에서 줍는 순간 바로 골드나 재료로 바꿉니다", 24, TXT, HORIZONTAL_ALIGNMENT_CENTER, true)
	var w := row(c, 8)
	for k in [[true, "골드로 팔기"], [false, "재료로 분해"]]: button(w, k[1], func(): set_.call("cash", k[0]), o.cash == k[0]).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var f := flow(c, 8)
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	for i in range(-1, 3):
		var b := button(f, "끔" if i < 0 else D.RAR[i] + (" 이하" if i else ""), func(): set_.call("melt", i), o.melt == i)
		b.custom_minimum_size.x = 140
	button(c, "지금 것보다 약한 장비도 정리: %s" % ("켬" if o.weak else "끔"), func(): set_.call("weak", not o.weak), o.weak)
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

# ---------- 장비창 (가방, 대장간, 판매점, 창고) ----------
const JOB := {"bag": "가방", "me": "내 정보", "smith": "대장간", "sell": "판매", "stash": "창고"}
func redo() -> void: gear(Callable(), job)
func say(t: String, c: Color, s := "", p := 1.0) -> void:
	note = t
	note_col = c
	if s: sfx.play(s, p)
var tap_at := -999
func grid(to: Node, id: String, its: Array, st: Dictionary, keep: int) -> void:
	var sc := scroll(to)
	sc.name = id
	its = its.filter(func(i): return only == "" or i.slot == only)
	if its.is_empty():
		var o := label(sc, "여기에 넣을 장비가 없습니다" if only == "" else "%s 장비가 없습니다" % D.SLOT_KO[only], 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
		o.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return
	var f := flow(sc, 6)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var wear: Array = v.worn().values()
	var kit := v.kit()
	var pw := Vault.power(st)
	var gain := {} # 바꿔 입으면 오르는 전투력
	for i in its: gain[i.id] = 0 if i.id in wear else Vault.power(v.stats(i, kit)) - pw
	its.sort_custom(func(a, b):
		if (a.id in wear) != (b.id in wear): return a.id in wear
		if order == "strong" and gain[a.id] != gain[b.id]: return gain[a.id] > gain[b.id]
		if order == "new": return a.id > b.id
		if v.unsafe(a.id) != v.unsafe(b.id): return v.unsafe(a.id)
		if a.r != b.r: return a.r > b.r
		return a.ilv > b.ilv if a.ilv != b.ilv else a.id > b.id)
	for it in its:
		var c := Cell.make(it, 72)
		c.gain = gain[it.id] if gain[it.id] > 0 and v.better(it, kit, pw) else 0
		c.on = it.id in wear
		c.unsafe = v.unsafe(it.id)
		c.sel = it.id == pick
		c.pressed.connect(func():
			if pick == it.id and job == "bag" and it.id not in wear and Time.get_ticks_msec() - tap_at < 450: # 두 번 누르면 바로 입는다
				v.equip(it.id)
				say("%s 착용" % it.n, GOOD, "pick")
				act.emit("wear", null)
				redo()
				return
			tap_at = Time.get_ticks_msec()
			pick = it.id
			look = ""
			note = ""
			sfx.play("tap")
			redo(), CONNECT_DEFERRED)
		f.add_child(c)
	(func(): if is_instance_valid(sc): sc.set_v_scroll(keep)).call_deferred()
func seen_at(id: String) -> int:
	var o := find_child(id, true, false)
	return o.get_v_scroll() if o else 0

func gear(from: Callable, job_ := "bag") -> void:
	if from.is_valid():
		back = from
		only = ""
	job = job_
	again = redo
	var keep := [seen_at("grid"), seen_at("grid2")]
	var m := screen("gear")
	var all := col(m, 10)
	var head := row(all, 14)
	if v.run: title(head, "장비", 36)
	else: # 장비 가게끼리는 닫지 않고 바로 옮겨 다닌다
		var tabs := head if not tall else row(all, 8)
		for k in JOB:
			var b := button(tabs, JOB[k], func():
				note = ""
				only = ""
				job = k
				redo(), k == job, false, 22)
			b.custom_minimum_size = Vector2(120, 54)
			if tall: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if tall: title(head, "장비", 36)
	gap(head)
	money(panel(head, 12, "card"), v.save.gold, v.save.mats)
	if v.run: label(panel(head, 12, "card"), "미확정 +%s" % num(v.run.gold), 24, Color("d8601c"))
	button(head, "닫기", func():
		note = ""
		back.call()).custom_minimum_size.x = 110
	var r: BoxContainer = col(all, 10) if tall else row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var st := v.stats()
	var lp := panel(r, 20)
	if job == "me": return me(r, lp, st)
	if job == "stash": stock(lp, st, keep[1])
	else: body(lp, st)
	# 가운데: 보유 장비. 입은 것도 함께 보인다
	var mid := col(r, 8)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var h := row(mid)
	label(h, (D.SLOT_KO[only] + "만 보는 중" if only else "가방 %d / %d" % [v.save.items.size(), v.pocket()]), 20, CREAM if v.save.items.size() < v.pocket() else Color("ff9a8a"))
	gap(h)
	if v.run: label(h, "◢ 미확정", 20, Color("ff9a5c"))
	if job == "sell": button(h, "사러 가기", shop, true, false, 19).custom_minimum_size.y = 46
	if job in ["sell", "stash"] and not only and v.save.bag_up < D.BAG_MAX: button(h, "+%d칸  %s 골드" % [D.BAG_UP, num(v.sew_cost())], func():
		if v.sew(): say("가방이 넓어졌습니다", JADE, "stamp")
		redo(), false, v.save.gold < v.sew_cost(), 19).custom_minimum_size.y = 46
	if job == "bag" and not only and not v.run: button(h, "자동 정리", func(): tidy(redo), false, false, 19).custom_minimum_size.y = 46
	if job == "bag": button(h, "가장 강하게 입기", func():
		var n := v.best_set()
		say("%d곳을 바꿔 입었습니다" % n if n else "이미 가장 강한 조합입니다", GOOD, "pick")
		pick = -1
		look = ""
		act.emit("wear", null)
		redo(), false, false, 19).custom_minimum_size.y = 46
	chips(mid)
	if v.run and v.run.relics:
		var rf := flow(mid, 5)
		for id in v.run.relics: relic_cell(rf, id, 50, int(v.run.relics[id]), func():
			look = "" if look == id else id
			pick = -1
			sfx.play("tap")
			redo()).queue_redraw()
	grid(mid, "grid", (v.run.bag if v.run else []) + v.save.items, st, keep[0])
	match job:
		"smith": bulk(mid, "모두 분해", "분해", func(i): return "재료 %s개" % num(v.heap(i).reduce(func(a, x): return a + v.scrap(x), 0)), func(i): say("재료 %d개를 얻었습니다" % v.salvage_all(i), JADE, "forge", .7))
		"bag": bulk(mid, "모두 팔기", "팔기", cash, sweep)
		"sell":
			if v.sold:
				var q := row(mid, 6)
				label(q, "되사기", 20, CREAM)
				for i in mini(v.sold.size(), 5 if not tall else 8):
					var o: Array = v.sold[i]
					var c := Cell.make(o[0], 54)
					c.tooltip_text = "%s  %s 골드" % [o[0].n, num(o[1])]
					c.pressed.connect(func():
						if v.rebuy(i): say("%s 골드에 되샀습니다" % num(o[1]), JADE, "coin")
						else: say("골드나 가방 칸이 모자랍니다", BAD, "no")
						redo(), CONNECT_DEFERRED)
					q.add_child(c)
			bulk(mid, "모두 팔기", "팔기", cash, sweep)
		"stash": bulk(mid, "모두 넣기", "", Callable(), func(i):
			var n := 0
			for it in v.save.items.duplicate(): if it.r <= i and v.store(it.id): n += 1
			v.write()
			say("%d개를 창고에 넣었습니다" % n, JADE, "pick"))
	# 오른쪽: 고른 것
	var rp := panel(r, 20)
	if tall: rp.custom_minimum_size.y = 440 if pick >= 0 or look else 270
	else: rp.custom_minimum_size.x = 384 if job != "stash" else 350
	var d := col(rp, 8)
	var it := v.seek(pick)
	if not it and v.run and v.run.relics.has(look): return relic_info(d, look)
	if not it: # 아직 고르지 않았다: 할 수 있는 일을 알려 준다
		if note: label(d, note, 24, note_col, HORIZONTAL_ALIGNMENT_CENTER, true)
		if job == "bag": # 빈 자리에는 지금 발동 중인 힘을 보인다
			label(d, "장비를 누르면 자세히 보고,\n빠르게 두 번 누르면 바로 입습니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
			rule(d)
			var w := col(scroll(d), 4)
			w.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			return powers(w, st)
		d.alignment = BoxContainer.ALIGNMENT_CENTER
		label(d, {"smith": "장비를 누르면 강화하고\n옵션을 바꾸거나\n분해할 수 있습니다.", "sell": "장비를 누르면\n팔 수 있습니다.", "stash": "장비를 누르면\n넣거나 꺼냅니다."}[job], 20, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		return
	var ds := col(scroll(d), 4)
	ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info(ds, it, st)
	if note: label(d, note, 21, note_col, HORIZONTAL_ALIGNMENT_CENTER, true)
	jobs(d, it)

func cash(i: int) -> String: return "%s 골드" % num(v.heap(i).reduce(func(a, x): return a + v.value(x), 0))
func sweep(i: int) -> void: say("%s 골드를 받았습니다" % num(v.sell_all(i)), GOLD, "coin")
func bulk(to: Node, t: String, yes: String, worth: Callable, f: Callable) -> void: # 등급째로 한꺼번에
	var b := flow(to, 6)
	label(b, t, 20, CREAM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for i in 4 if yes else 3: button(b, ("~" if i else "") + D.RAR[i], func():
		var go := func():
			f.call(i)
			redo()
		var n := v.heap(i).size() if yes else 0
		if not yes: go.call()
		elif n: ask("%s 등급%s %d개를 %s에 %s할까요?\n\n입거나 잠근 것, 강화한 것은 남습니다. 갈아입으면 더 강해지는 것과 다른 종류의 무기도 가장 좋은 것 하나씩 남습니다." % [D.RAR[i], " 이하" if i else "", n, worth.call(i), "분해" if yes == "분해" else "판매"] if yes != "분해" else "%s 등급%s %d개를 분해해 %s를 얻을까요?\n\n입거나 잠근 것, 강화한 것은 남습니다. 갈아입으면 더 강해지는 것과 다른 종류의 무기도 가장 좋은 것 하나씩 남습니다." % [D.RAR[i], " 이하" if i else "", n, worth.call(i)], yes, go, redo)
		else:
			say("치울 것이 없습니다", DIM, "no")
			redo(), false, false, 19).custom_minimum_size.y = 46

static func dps(st: Dictionary) -> float:
	var w: Dictionary = D.WEAPON[st.kind]
	return st.atk * (1 + st.crit / 100.0 * st.critd / 100.0) * (1 + st.all / 100.0) * (1 + st.aspd / 100.0) * w.hits.reduce(func(a, h): return a + h[2], 0.0) / w.hits.reduce(func(a, h): return a + h[0], 0.0)

func body(lp: Node, st: Dictionary) -> void: # 몸에 걸친 자리와 능력치
	lp.custom_minimum_size.x = 308
	var l: BoxContainer = row(lp, 18) if tall else col(lp, 7)
	var g := Control.new()
	g.custom_minimum_size = Vector2(264, 246)
	g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_child(g)
	var spot := {"helm": Rect2(99, 0, 66, 66), "neck": Rect2(177, 14, 52, 52), "weapon": Rect2(4, 58, 78, 122), "armor": Rect2(91, 74, 82, 96), "glove": Rect2(182, 76, 78, 78), "ring": Rect2(194, 166, 54, 54), "boot": Rect2(98, 178, 68, 68)}
	for s in D.SLOTS:
		var it := v.at(s)
		var c := Cell.make(it, 50, s)
		c.position = spot[s].position
		c.size = spot[s].size
		c.sel = only == s
		c.unsafe = it and v.unsafe(it.id)
		c.pressed.connect(func():
			only = "" if only == s else s
			pick = it.id if it else -1
			look = ""
			note = ""
			sfx.play("tap")
			redo(), CONNECT_DEFERRED)
		g.add_child(c)
	var q := col(l, 7)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if not tall: rule(q)
	title(q, "전투력 %s" % num(Vault.power(st)), 26, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var ls := col(q, 1)
	for k in ["atk", "hp", "armor", "crit", "aspd"]: line(ls, D.STAT[k][0], num(roundi(st[k])) + ("%" if D.STAT[k][1] else ""), Color(HUE[k]), 24)
	line(ls, "초당 피해", num(dps(st)), Color("e0304c"), 24)
	gap(q, false)
	button(q, "내 정보 자세히", func():
		job = "me"
		redo(), false, false, 20).custom_minimum_size.y = 48

var order := "rank"     # 가방의 차례: rank strong new
const ORDER := {"rank": "등급순", "strong": "강한 순", "new": "새것 먼저"}
func chips(to: Node) -> void: # 부위 고르기와 차례
	var f := flow(to, 4)
	for s in [""] + D.SLOTS:
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(41, 46) if s else Vector2(56, 46)
		for x in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(x, skin("red" if only == s else "btn", 4))
		if not s:
			b.text = "전체"
			b.add_theme_font_override("font", F9)
			b.add_theme_font_size_override("font_size", 20)
			for x in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(x, Color.WHITE if only == s else TXT)
		else: b.draw.connect(func(): Art.fit(b, Cell.EMPTY[s], b.size / 2 - Vector2(0, 2), 30))
		b.pressed.connect(func():
			only = s
			sfx.play("tap")
			redo(), CONNECT_DEFERRED)
		f.add_child(b)
	button(f, ORDER[order], func():
		var l := ORDER.keys()
		order = l[(l.find(order) + 1) % l.size()]
		redo(), false, false, 20).custom_minimum_size = Vector2(96, 46)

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
	title(q, "전투력 %s" % num(Vault.power(st)), 29, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	label(q, "코스튬 " + suit.n, 24, TXT, HORIZONTAL_ALIGNMENT_CENTER)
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
	Hero.doll(p, q, 9 if fmod(c, 2.9) < .13 else int(c * 2.4) % 2, false, w[0], w[1], 5.0, Color.WHITE)
	if v.save.pet: Art.put(p, "p_%s_%d" % [v.save.pet, int(c * 3) % 2], q + Vector2(92, 4), Vector2(3, 3))
func stock(lp: Node, st: Dictionary, keep: int) -> void: # 창고 칸
	lp.custom_minimum_size = Vector2(0, 380) if tall else Vector2(392, 0)
	var l := col(lp, 8)
	var h := row(l)
	label(h, "창고 %d / %d" % [v.save.stash.size(), v.room()], 24, ROSE).add_theme_font_override("font", B11)
	gap(h)
	if v.save.stash_up < D.STASH_MAX: button(h, "+%d칸  %s 골드" % [D.STASH_UP, num(v.widen_cost())], func():
		if v.widen(): say("창고가 넓어졌습니다", JADE, "stamp")
		redo(), false, v.save.gold < v.widen_cost(), 19).custom_minimum_size.y = 46
	if v.save.stash: grid(l, "grid2", v.save.stash.duplicate(), st, keep)
	else: label(l, "비어 있습니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)

func jobs(d: Node, it: Dictionary) -> void: # 고른 장비로 할 수 있는 일
	var on: bool = it.id in v.worn().values()
	var kept: bool = it in v.save.stash
	var wide := func(b: Button): b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var vend := func(to: Node, main: bool): wide.call(button(to, "팔기  +%s 골드" % num(v.value(it)), func():
		var go := func():
			var raw := v.unsafe(it.id)
			say("%s%s 골드를 받았습니다" % ["미확정 " if raw else "", num(v.sell(it.id))], GOLD, "coin")
			redo()
		if it.r >= 3 or it.plus > 5: ask("%s%s\n%s 골드에 팔까요?" % [it.n, " +%d" % it.plus if it.plus else "", num(v.value(it))], "팔기", go, redo)
		else: go.call(), main, v.safe(it), 20))
	var r := row(d, 8)
	if job == "stash" and not v.run:
		if kept: wide.call(button(r, "꺼내기", func():
			say("가방으로 옮겼습니다", GOOD, "pick") if v.fetch(it.id) else say("가방이 가득 찼습니다", BAD, "no")
			v.write()
			redo(), true))
		else: wide.call(button(r, "창고에 넣기", func():
			say("창고에 넣었습니다", GOOD, "pick") if v.store(it.id) else say("창고가 가득 찼습니다", BAD, "no")
			v.write()
			redo(), true, on))
	elif job == "sell" and not v.run: vend.call(r, true)
	elif not on and job != "smith": wide.call(button(r, "착용", func():
		v.equip(it.id)
		sfx.play("pick")
		act.emit("wear", null)
		redo(), true))
	if job == "bag": # 어디서든 바로 판다
		var s := row(d, 8)
		vend.call(s, false)
		if not v.run: latch(s, it)
	if v.run or job == "bag": return
	if job != "smith": return latch(r, it)
	r.queue_free()
	anvil(d, it)
	var worn := v.at(it.slot)
	if not on and worn and Vault.moved(worn.plus) > it.plus:
		var mc := v.move_cost(it, worn)
		button(d, "낀 장비의 +%d 옮겨 오기   골드 %s" % [worn.plus, num(mc)] if Vault.moved(worn.plus) == worn.plus else "낀 장비의 +%d을 +%d로 옮기기   골드 %s" % [worn.plus, Vault.moved(worn.plus), num(mc)], func():
			v.move_plus(it.id)
			say("강화 +%d을 옮겼습니다" % it.plus, GOOD, "forge", 1.3)
			redo(), false, v.save.gold < mc, 20)
	var b := row(d, 8)
	wide.call(button(b, "옵션 뽑기", func(): reroll(it), false, it.aff.is_empty(), 20))
	wide.call(button(b, "분해", func():
		var go := func():
			say("재료 %d개를 얻었습니다" % v.salvage(it.id), JADE, "forge", .7)
			v.write()
			redo()
		if it.r >= 3: ask("%s 등급입니다. 정말 분해할까요?" % D.rank(it), "분해", go, redo)
		else: go.call(), false, on or it.lock, 20))
	latch(b, it)

var dared := ""         # 파괴 위험을 알고도 두드리기로 한 장비와 단계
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
	var c := row(d, 6)
	c.add_child(Icon.make("u_gold", 24, Color.WHITE))
	label(c, num(pc[0]), 20, GOLD if v.save.gold >= pc[0] else BAD)
	gap(c)
	if not v.can_pay(pc): label(c, "골드가 모자랍니다", 20, BAD)
	elif bad and it.lock: label(c, "잠금을 풀어야 합니다", 20, BAD)
	var id := "%d+%d" % [it.id, it.plus]
	button(d, "+%d 강화%s" % [it.plus + 1, "  (파괴 위험)" if bad else ""], func():
		if bad and dared != id: ask("실패하면 그대로지만, %d%% 확률로 장비가 부서져 사라집니다.\n\n%s +%d을 두드릴까요?" % [bad, it.n, it.plus], "두드리기", func():
			dared = id
			redo()
			strike(it), redo)
		else: strike(it), true, not v.can_pay(pc) or (bad and it.lock), 20)
func strike(it: Dictionary) -> void: # 두드린다. 부서질 수 있으면 잠깐 뜸을 들인다
	var face_: Control = find_child("face", true, false)
	var at := face_.get_global_rect().get_center() if face_ and face_.size.x > 0 else hit_at
	hit_at = at
	var hot := v.risky(it)
	var o := Control.new()
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_STOP if hot else Control.MOUSE_FILTER_IGNORE
	add_child(o)
	var s := {"t": 0.0, "r": 9, "n": 0}
	var end := func():
		var name_: String = it.n + " +%d" % it.plus
		var got := v.scrap(it)
		s.r = v.enhance(it.id)
		s.t = 0.0
		match s.r:
			1: say("강화 성공! +%d" % it.plus, GOOD, "forge" if it.plus < 11 else "legend" if it.plus < 20 else "unique", 1.0 + it.plus * .03)
			0: say("강화 실패. 장비는 그대로입니다.", BAD, "no")
			-2:
				pick = -1
				say("%s\n장비가 부서졌습니다...\n조각에서 재료 %d개를 건졌습니다." % [name_, got], BAD, "fall")
				act.emit("wear", null)
		remove_child(o) # 새로 까는 화면 위에 그대로 남긴다
		redo()
		add_child(o)
		o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	o.draw.connect(func():
		var t: float = s.t
		if s.r == 9: # 망치질
			var u := fmod(t * 3.0, 1.0)
			o.draw_rect(Rect2(Vector2.ZERO, o.size), Color(.1, 0, .1, .35 * minf(1, t * 4)))
			Art.fit(o, "glow", at, 130 + 40 * t, Color(1, .75, .3, .6))
			Art.fit(o, Icon.of(it), at + Vector2(sin(t * 70) * 3 * (1 - u), 0), 72, Color.WHITE)
			Art.fit(o, "u_hammer", at + Vector2(46, -60 + 46 * u * u), 72, Color.WHITE)
			for i in 6: o.draw_rect(Rect2(at + Vector2.from_angle(i * 1.05 + s.n) * (20 + 60 * (1 - u)) * (1.0 if u < .4 and s.n else 0.0), Vector2(6, 6)), Color(1, .8, .3, 1 - u))
			return
		var k := clampf(t / .8, 0, 1)
		if s.r == 1:
			for i in 12: o.draw_line(at + Vector2.from_angle(i * TAU / 12 + t) * (30 + 60 * k), at + Vector2.from_angle(i * TAU / 12 + t) * (50 + 100 * k), Color(1, .85, .3, 1 - k), 6)
			for i in 16: o.draw_rect(Rect2(at + Vector2.from_angle(i * 2.4) * (30 + 130 * sqrt(k)) + Vector2(0, 60 * k * k), Vector2(8, 8)), Color([Color("ffe070"), Color("ff8ac0"), Color("8ae0d0")][i % 3], 1 - k))
		elif s.r == -2:
			o.draw_rect(Rect2(Vector2.ZERO, o.size), Color(.15, .02, .1, .5 * (1 - k)))
			for i in 9: # 여러 조각으로 흩어진다
				o.draw_set_transform(at + Vector2.from_angle(i * .7 + .3) * 90 * k + Vector2(0, 220 * k * k), t * (i - 4) * 2, Vector2.ONE)
				o.draw_colored_polygon(PackedVector2Array([Vector2(-12, -8), Vector2(10, -11), Vector2(6, 12)]), Color([Color("fff0e0"), D.tint(it), Color("8a6a7a")][i % 3], 1 - k * k))
			o.draw_set_transform(Vector2.ZERO)
		else: for i in 7: o.draw_circle(at + Vector2.from_angle(i * .9) * 50 * k - Vector2(0, 30 * k), 16 * (1 - k), Color(.75, .68, .72, .8 * (1 - k))))
	var w := o.create_tween()
	if hot:
		shut = true # 뜸을 들이는 동안 게임패드로 또 누르지 못하게
		o.tree_exiting.connect(func(): shut = false, CONNECT_ONE_SHOT)
		for i in 3:
			w.tween_callback(func():
				s.n = i
				sfx.play("forge", .7 + .15 * i))
			w.tween_method(func(x):
				s.t = x
				o.queue_redraw(), i / 3.0, (i + .98) / 3.0, .26)
	w.tween_callback(end)
	w.tween_method(func(x):
		s.t = x
		o.queue_redraw(), 0.0, .8, .8)
	w.tween_callback(o.queue_free)
var hit_at := Vector2(1060, 160)

func latch(r: Node, it: Dictionary) -> void:
	button(r, "잠금 풀기" if it.lock else "잠금", func():
		it.lock = not it.lock
		v.write()
		redo(), false, false, 20).custom_minimum_size.x = 104

const HUE := {"atk": "e0304c", "hp": "1f9a3c", "armor": "6a7090", "heal": "1f9a3c", "crit": "d86a00", "critd": "d86a00", "aspd": "0c8c9c", "mspd": "0c8c9c", "skill": "2a68e0", "cdr": "2a68e0", "gold": "b87400", "luck": "3a9a10", "all": "e0304c", "guard": "7a48d8", "dashr": "0c8c9c"}
func powers(to: Node, st: Dictionary) -> void: # 기술과 발동 중인 효과
	label(to, "%s 기술" % D.KIND_KO[st.kind], 20, ROSE)
	for i in 2: rich(to, "· %s: %s" % [D.SKILL[v.moves(st.kind)[i]].n, D.SKILL[v.moves(st.kind)[i]].d], 20, TXT, false)
	rich(to, "· 궁극기 %s: %s" % [D.ULT[st.kind].n, D.ULT[st.kind].d], 20, TXT, false)
	var on := []
	on.append("%s: %s" % [D.COSTUME[v.save.costume].n, D.COSTUME[v.save.costume].d])
	for it in v.kit().values(): if it and it.u and D.UNIQ[it.u].has("fx"): on.append(D.UNIQ[it.u].d)
	for k in st.sets: for i in [2, 4]: if st.sets[k] >= i: on.append("%s %d세트: %s" % [D.SETS[k].n, i, D.SETS[k][i].d])
	for k in v.combos(): on.append("유물 조합 %s: %s" % [D.COMBO[k].n, D.COMBO[k].d])
	if on:
		rule(to)
		label(to, "발동 중인 효과", 20, ROSE)
		for t in on: rich(to, "· " + t, 20, TXT, false)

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
			b.draw_string_outline(B11, Vector2(0, z - 5), str(n), HORIZONTAL_ALIGNMENT_RIGHT, z - 6, 24, 8, INK)
			b.draw_string(B11, Vector2(0, z - 5), str(n), HORIZONTAL_ALIGNMENT_RIGHT, z - 6, 24, Color("ffe070"))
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
	if o.m > 1: label(d, "%d / %d개 보유" % [v.run.relics.get(id, 0) if v.run else 0, o.m], 20, DIM, mid)
	for k in D.pairs(id): # 이 유물이 든 조합
		var q: Dictionary = D.COMBO[k]
		var mate: String = q.r[0] if q.r[1] == id else q.r[1]
		if k in v.combos(): rich(d, "조합 %s: %s" % [q.n, q.d], 20)
		else: label(d, "%s과(와) 함께하면 조합" % (D.RELIC[mate].n if v.save.combo.has(k) or v.save.relics.has(mate) else "???"), 20, ROSE, mid, true)
	if v.run: label(d, "이번 모험 동안만 함께합니다", 20, DIM, mid)

func stat_text(k: String, n) -> String: return "%s +%s%s" % [D.STAT[k][0], num(n), "%" if D.STAT[k][1] else ""]

func line(to: Node, a: String, b: String, c: Color, z := 20, dim := TXT) -> void: # 이름은 왼쪽, 값은 오른쪽
	var q := row(to, 6)
	label(q, a, z, dim)
	gap(q)
	label(q, b + " ", z, c)
func given(it: Dictionary) -> Dictionary: # 장비 하나가 주는 능력치
	var o := {}
	if it: for k in it.base: o[k] = roundi(it.base[k] * D.plus(it.plus))
	if it: for a in it.aff: o[a[0]] = o.get(a[0], 0) + roundi(a[1])
	return o
func info(d: Node, it: Dictionary, st: Dictionary) -> void: # 장비창 오른쪽: 결론 먼저, 자세한 것은 아래로
	var c: Color = D.tint(it)
	var on: bool = it.id in v.worn().values()
	var h := row(d, 12)
	var fc := Cell.make(it, 84)
	fc.name = "face"
	h.add_child(fc)
	var q := col(h, 3)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label(q, it.n + (" +%d" % it.plus if it.plus else ""), 24, c.darkened(.12), HORIZONTAL_ALIGNMENT_LEFT, true).add_theme_font_override("font", B11)
	label(q, "%s %s · 레벨 %d" % [D.rank(it), D.KIND_KO[it.kind] if it.slot == "weapon" else D.SLOT_KO[it.slot], it.ilv], 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	var b := v.stats(it)
	var dp := Vault.power(b) - Vault.power(st)
	var tone := DIM if on or dp == 0 else GOOD if dp > 0 else BAD
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(tone.lerp(CREAM, .82), 0, 8, tone, 3))
	d.add_child(p)
	label(p, "지금 착용 중" if on else "입으면 전투력 %s %s" % ["▲" if dp >= 0 else "▼", num(absi(dp))], 24, tone.darkened(.15), HORIZONTAL_ALIGNMENT_CENTER)
	if v.unsafe(it.id): label(d, "미확정: 막 보스를 잡아야 내 것이 됩니다", 20, BAD, HORIZONTAL_ALIGNMENT_LEFT, true)
	var wear := v.at(it.slot) if not on else {}
	if not on:
		var w := row(d, 6)
		label(w, "지금" if wear else "지금은 빈 칸", 20, DIM)
		if wear: label(w, wear.n + (" +%d" % wear.plus if wear.plus else ""), 20, D.tint(wear).darkened(.2)).clip_text = true
		if wear: w.get_child(1).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mine := given(it)
	var old := given(wear)
	for k in mine.keys() + old.keys().filter(func(x): return x not in mine): # 한 줄에 능력, 값, 지금 것과의 차이
		var w := row(d, 6)
		label(w, D.STAT[k][0], 24 if k in it.base else 20, TXT if k in mine else DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		gap(w)
		label(w, "+%s%s" % [num(mine[k]), "%" if D.STAT[k][1] else ""] if k in mine else "없음", 24 if k in mine else 20, Color(HUE[k]) if k in mine else DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if on: continue
		var x: int = mine.get(k, 0) - old.get(k, 0)
		var e := label(w, "%s%s" % ["▲" if x > 0 else "▼", num(absi(x))] if x else "=", 20, GOOD if x > 0 else BAD if x < 0 else DIM, HORIZONTAL_ALIGNMENT_RIGHT)
		e.custom_minimum_size.x = 74
		e.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if it.u:
		var u := PanelContainer.new() # 고유한 힘은 색 상자로
		u.add_theme_stylebox_override("panel", box(c.lerp(CREAM, .8), 0, 12, c, 3))
		d.add_child(u)
		var w := col(u, 4)
		if D.UNIQ[it.u].has("set"): set_text(w, D.UNIQ[it.u].set)
		else: rich(w, D.UNIQ[it.u].d, 20, TXT, false)
	if it.u: label(d, "얻는 곳: " + D.SRC_KO[D.UNIQ[it.u].src], 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)

func detail(d: Node, it: Dictionary, brief := false) -> void:
	var c: Color = D.tint(it)
	var mid := HORIZONTAL_ALIGNMENT_CENTER
	var ic := Cell.make(it, 62 if brief else 70)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	d.add_child(ic)
	var nm := label(d, it.n + (" +%d" % it.plus if it.plus else ""), 25 if not brief else 22, c, mid, true)
	nm.add_theme_font_override("font", B11)
	label(d, "%s %s · 레벨 %d" % [D.rank(it), D.KIND_KO[it.kind] if it.slot == "weapon" else D.SLOT_KO[it.slot], it.ilv], 20, DIM, mid, true)
	if v.unsafe(it.id if it.has("id") else -1): label(d, "미확정: 막 보스를 잡아야 내 것이 됩니다", 20, BAD, mid, true)
	rule(d)
	for k in it.base: label(d, stat_text(k, roundi(it.base[k] * D.plus(it.plus))), 23, TXT, mid)
	for a in it.aff: label(d, stat_text(a[0], a[1]), 20, Color("2a68e0"), mid, true)
	if it.u:
		rule(d)
		if D.UNIQ[it.u].has("set"): set_text(d, D.UNIQ[it.u].set, brief)
		else: rich(d, D.UNIQ[it.u].d, 20 if brief else 24)
		label(d, D.SRC_KO[D.UNIQ[it.u].src] + (" (전설 드랍)" if D.UNIQ[it.u].has("set") else ""), 20, DIM, mid)
	if it.get("id", -1) in v.worn().values(): return
	var a := v.stats()
	var b := v.stats(it)
	rule(d)
	var f := HFlowContainer.new()
	f.alignment = FlowContainer.ALIGNMENT_CENTER
	f.add_theme_constant_override("h_separation", 14)
	d.add_child(f)
	var dp := Vault.power(b) - Vault.power(a)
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

func reroll(it: Dictionary) -> void:
	again = func(): reroll(it)
	var c := center("reroll", 560)
	title(c, "바꿀 옵션을 고르세요", 32)
	var p := v.reroll_cost(it)
	label(c, "골드 %s · 재료 %d. 뽑을수록 비싸집니다.\n고른 옵션은 다른 종류로 바뀝니다." % [num(p[0]), p[1]], 21, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	for i in it.aff.size():
		button(c, stat_text(it.aff[i][0], it.aff[i][1]), func():
			v.reroll(it.id, i)
			sfx.play("forge", 1.2)
			reroll(it), false, not v.can_pay(p))
	if not v.can_pay(p): label(c, "골드나 재료가 모자랍니다", 20, BAD)
	button(c, "닫기", redo, true)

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
		button(h, "닫기", from).custom_minimum_size.x = 110
		h = row(c, 8)
	var tabs: Node = h
	if tall:
		tabs = shelf(c, 3)
		tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in [["gear", "장비 %d/%d" % [found_gear(), pages().size()]], ["relic", "유물 %d/%d" % [v.save.relics.size(), D.RELIC.size()]], ["combo", "조합 %d/%d" % [v.save.combo.size(), D.COMBO.size()]], ["pet", "펫 %d/%d" % [v.save.pets.size(), D.PET.size()]], ["wins", "기록 %d/5" % v.save.won.size()], ["odds", "확률표"]]:
		var b := button(tabs, k[1], func():
			tab = k[0]
			codex(from))
		b.custom_minimum_size.x = 140 if not tall else 80
		if tall: b.add_theme_font_size_override("font_size", 20)
		if tall: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if tab == k[0]: b.add_theme_stylebox_override("normal", skin("red_h", 14)); b.add_theme_color_override("font_color", Color.WHITE)
	if not tall:
		gap(h)
		button(h, "닫기", from).custom_minimum_size.x = 110
	var pn := panel(c, 22)
	pn.size_flags_vertical = Control.SIZE_EXPAND_FILL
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
func entry(g: Node, id: String, name_: String, r: int, tone: Color, got: bool, sub: String, d: String) -> void:
	var p := panel(g, 14, "card", Color.WHITE.lerp(tone, .16) if got else Color("d8c8cc"))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.mouse_filter = Control.MOUSE_FILTER_PASS
	var w := row(p, 12)
	var ic := Control.new()
	ic.custom_minimum_size = Vector2(72, 72)
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.draw.connect(func():
		Cell.frame(ic, Rect2(0, 0, 72, 72), tone, r, got)
		Art.fit(ic, id, Vector2(36, 36), 48, Color.WHITE if got else Icon.DARK))
	w.add_child(ic)
	var q := col(w, 4)
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label(q, name_ if got else "???", 24, tone if got else DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	label(q, sub, 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	if got and d: rich(q, d, 20, TXT, false)
func codex_gear(s: Node) -> void:
	var all := pages()
	for src in ["plain"] + D.SRC_KO.keys():
		title(s, "기본 장비" if src == "plain" else D.SRC_KO[src], 36)
		if src.begins_with("set"):
			var k: String = D.SETS.keys()[int(src) - 1]
			rich(s, "%s 2개: %s\n4개: %s" % [D.SETS[k].n, D.SETS[k][2].d, D.SETS[k][4].d], 20, TXT, false)
		var g := shelf(s, 2 if tall else 3)
		for p in all:
			if p[5] != src: continue
			var set_: bool = src.begins_with("set")
			var got: bool = v.save.codex.has(p[0])
			entry(g, "i_" + p[0], p[1], p[2], D.SET_COL if set_ else D.RCOL[p[2]], got, "%s · %s" % ["전설 세트" if set_ else D.RAR[p[2]], D.KIND_KO[p[4]] if p[4] else D.SLOT_KO[p[3]]], "" if src == "plain" or set_ else D.UNIQ[p[0]].d)
func codex_relic(s: Node) -> void:
	rich(s, "유물은 방을 정리할 때마다 상자에서 고릅니다. 한 번이라도 고르면 여기에 남습니다.", 20, TXT, false)
	for r in 6:
		title(s, D.RAR[r], 36, D.RCOL[r])
		var g := shelf(s, 2 if tall else 3)
		for id in D.RELIC:
			var o: Dictionary = D.RELIC[id]
			if o.r == r: entry(g, "r_" + id, o.n, r, D.RCOL[r], v.save.relics.has(id), "%s 유물%s" % [D.RAR[r], " · 최대 %d개" % o.m if o.m > 1 else ""], o.d)
func codex_combo(s: Node) -> void:
	rich(s, "짝이 맞는 유물 둘을 함께 지니면 숨은 조합이 깨어납니다. 한 번 깨우면 여기에 남습니다.", 20, TXT, false)
	var g := shelf(s, 1 if tall else 2)
	for k in D.COMBO:
		var o: Dictionary = D.COMBO[k]
		var got: bool = v.save.combo.has(k)
		var p := panel(g, 14, "card", Color("fff0f6") if got else Color("d8c8cc"))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		var w := row(p, 8)
		for id in o.r: relic_cell(w, id, 60, 1, Callable(), got or v.save.relics.has(id)).size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var q := col(w, 4)
		q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(q, o.n if got else "???", 24, ROSE if got else DIM)
		label(q, " + ".join(o.r.map(func(id): return D.RELIC[id].n if got or v.save.relics.has(id) else "???")), 20, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
		if got: rich(q, o.d, 20, TXT, false)
func codex_pet(s: Node) -> void:
	rich(s, "보스가 떨어뜨린 알을 마을의 펫 목장에서 깨우면 태어납니다. 알이 안 나올 때마다 다음 보스의 확률이 12%씩 오릅니다.", 20, TXT, false)
	var g := shelf(s, 2 if tall else 3)
	for id in D.PET:
		var o: Dictionary = D.PET[id]
		entry(g, "p_%s_0" % id, o.n, o.r + 1, D.PET_COL[o.r], v.save.pets.has(id), "%s%s" % [D.PET_KO[o.r], " · %d단계" % v.pet_level(id) if v.save.pets.has(id) else ""], D.pet_say(id, maxi(1, v.pet_level(id))))
func codex_wins(s: Node) -> void: # 무기마다의 완주 기록
	rich(s, "3막 보스를 잡을 때 들고 있던 무기로 기록이 남습니다. 무기마다 처음 완주하면 레시피 조각 20개를 받습니다.", 20, TXT, false)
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
	for x in [["완주", "%d번" % v.save.wins], ["끝없는 탑 최고", "%d층" % v.record()], ["가장 높은 강화", "+%d" % maxi(v.tally("top_plus"), (v.save.items + v.save.stash).reduce(func(a, i): return maxi(a, i.plus), 0))], ["부서진 장비", "%d개" % v.tally("broken")]]: line(q, x[0], x[1], GOLD, 20)
static func pct(x: float) -> String: return "-" if x <= 0 else ("%.3f%%" if x < .1 else "%.2f%%" if x < 1 else "%.1f%%") % x
func table(s: Node, l: Array) -> void: # [이름, 등급마다 확률]
	var k: int = l[0][1].size()
	if tall:
		for o in l:
			label(s, o[0], 24)
			var f := flow(s, 20)
			for i in k: if o[1][i] > 0: label(f, "%s %s" % [D.RAR[i], pct(o[1][i])], 20, D.RCOL[i].darkened(.15))
		return
	var g := shelf(s, k + 1)
	g.add_theme_constant_override("h_separation", 30)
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
	rich(s, "보스가 알을 떨어뜨릴 확률은 지금 %d%%입니다. 알에서는 %s가 태어납니다." % [mini(100, roundi(D.EGG + D.EGG_UP * v.save.egg_pity)) if v.save.pets or v.save.egg else 100, ", ".join(range(3).map(func(i): return "%s %d%%" % [D.PET_KO[i], D.PET_ODDS[i]]))], 20, TXT, false)
	title(s, "장비 (난이도 %d)" % t, 36)
	table(s, [["작은 적 (장비 %d%%)" % roundi(D.MOB_DROP * 100), "mob"], ["정예", "elite"], ["보물 상자 · 소굴", "chest"], ["마법 솥", "altar"], ["막 보스 (3개)", "boss"], ["상점", "shop"]].map(func(o): return [o[0], Loot.odds(o[1], t, luck, 0 if o[1] == "shop" else pt)]))
	rich(s, "지금 행운 %d%%와 불운 보정 +%.1f%%가 들어간 값입니다.\n전설 이상이 안 나올 때마다 전설 확률이 0.1%%씩 오르고, 나오면 처음으로 돌아갑니다. 최대 5%%." % [luck, minf(D.PITY_MAX, pt * D.PITY_STEP)], 20, TXT, false)

# ---------- 판 안 ----------
func odds_row(to: Node, o: Array) -> void: # 등급 확률 한 줄
	var p := panel(to, 14, "tip")
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var r: Container = row(p, 22) if not tall else flow(p, 16)
	if tall: r.custom_minimum_size.x = get_viewport_rect().size.x - 130
	for i in o.size():
		if tall and o[i] <= 0: continue
		var q := row(r, 6)
		label(q, D.RAR[i], 20, D.RCOL[i].lightened(.35))
		label(q, pct(o[i]), 20, CREAM)

func relics(l: Array, src: String) -> void: # 상자가 열리고 유물 카드가 하나씩 뒤집힌다
	again = func(): relics(l, src)
	var m := screen("relics", .62)
	var c := col(m, 16)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	title(c, "유물을 고르세요", 48, ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	var r: BoxContainer = row(c, 20) if not tall else col(c, 14)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	var top := 0
	for id in l: top = maxi(top, D.RELIC[id].r)
	var wide := 660.0 if tall else 292.0 if l.size() < 4 else 270.0
	var high := 236.0 if tall else 392.0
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
		var b := button(hold, "", func(): act.emit("relic", id))
		b.size = hold.custom_minimum_size
		b.z_index = 1 # 햇살이 옆 카드를 덮지 않게
		b.pivot_offset = b.size / 2
		b.add_theme_stylebox_override("normal", skin("panel", 14, Color.WHITE.lerp(tone, .12)))
		b.add_theme_stylebox_override("hover", skin("panel", 14, Color(1.08, 1.06, 1.0).lerp(tone, .2)))
		b.add_theme_stylebox_override("pressed", skin("panel", 14, Color(.88, .84, .84)))
		b.draw.connect(func():
			b.draw_rect(Rect2(18, 18, wide - 36, 42), tone)
			b.draw_rect(Rect2(18, 18, wide - 36, 6), tone.lightened(.35))
			b.draw_string_outline(B11, Vector2(0, 49), D.RAR[o.r], HORIZONTAL_ALIGNMENT_CENTER, wide, 24, 8, tone.darkened(.5))
			b.draw_string(B11, Vector2(0, 49), D.RAR[o.r], HORIZONTAL_ALIGNMENT_CENTER, wide, 24, Color.WHITE))
		var q := col(b, 8) if not tall else col(b, 5)
		q.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		q.offset_left = 24
		q.offset_right = -24
		q.offset_top = 66
		q.offset_bottom = -20
		q.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := Icon.make("r_" + id, 120, Color.WHITE, Color(tone, .55))
		if tall: # 세로: 그림은 왼쪽, 글은 오른쪽
			b.add_child(ic)
			ic.position = Vector2(26, 86)
			ic.size = Vector2(120, 120)
			q.offset_left = 156
		else: q.add_child(ic)
		label(q, o.n, 24, tone.darkened(.12), HORIZONTAL_ALIGNMENT_CENTER, true).add_theme_font_override("font", B11)
		rich(q, o.d)
		for k in v.would(id): # 고르면 조합이 깨어난다
			var cp := PanelContainer.new()
			cp.add_theme_stylebox_override("panel", box(ROSE, 0, 8, INK, 3))
			q.add_child(cp)
			cp.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cp.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			label(cp, "조합 완성! %s" % D.COMBO[k].n, 20, Color("ffe070"), HORIZONTAL_ALIGNMENT_CENTER)
		var have := int(v.run.relics.get(id, 0))
		label(q, ("%d/%d개째 " % [have + 1, o.m] if o.m > 1 else "") + "[%d]" % (i + 1), 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
		hold.draw.connect(func():
			if st.open and o.r >= 3: Hud.rays(hold, b.size / 2, 330 + 40 * o.r, Color(tone, .55), st.t * .6, 8 + o.r)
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
			if st.open and o.r >= 3: hold.queue_redraw()).set_delay(.033)
		var t := hold.create_tween()
		t.tween_interval(.2 + i * .16)
		if o.r >= 3: # 좋은 것은 뒤집히기 전에 뜸을 들이며 떤다
			t.tween_callback(func(): sfx.play("roll", 1 + o.r * .1))
			for j in 6 + (o.r - 3) * 3: t.tween_property(hold, "rotation", .03 if j % 2 else -.03, .045)
			t.tween_property(hold, "rotation", 0.0, .03)
		t.tween_method(func(x):
			st.back = x
			hold.queue_redraw(), 1.0, 0.0, .1)
		t.tween_callback(func():
			st.open = true
			sfx.play(["pick", "pick", "rare", "legend", "unique", "mythic"][o.r], 1 + .1 * o.r if o.r < 2 else 1.0))
		t.tween_property(b, "scale", Vector2.ONE, .22 if o.r < 3 else .35).from(Vector2(0, 1.1)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_callback(func():
			b.disabled = false
			s.left -= 1
			if s.left == 0: focus())
	odds_row(c, Loot.relic_odds(src, v.stats().luck))
	if v.run.again > 0: # 까다로운 입맛
		var again_b := button(c, "다시 뽑기  %d번 남음" % v.run.again, func(): act.emit("again", null))
		again_b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		again_b.custom_minimum_size.x = 260
		again_b.set_meta("again", true)
	guard()

func altar() -> void:
	again = altar
	var c := center("altar", 640)
	title(c, "수상한 마법 솥", 48, Color("9a48e0"), HORIZONTAL_ALIGNMENT_CENTER)
	var ok: bool = v.run.hp > v.stats().hp * (D.ALTAR_HP + .02)
	rich(c, "생명력 %d%%를 넣고 저으면 레어 이상의 장비 1개가 나옵니다." % [D.ALTAR_HP * 100])
	odds_row(c, Loot.odds("altar", v.run.tier, v.stats().luck, v.run.pity))
	if not ok: label(c, "생명력이 모자랍니다", 20, BAD, HORIZONTAL_ALIGNMENT_CENTER)
	var r := row(c)
	button(r, "지나간다", func(): act.emit("close", null)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, "휘휘 젓는다", func(): act.emit("offer", null), true, not ok).size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
		Hero.doll(c, o + Vector2(head * 180, -46), 2 + int(t * 8) % 4 if go_on > 0 and go_on < 1 and head > 0 else int(t * 2) % 2, false, w[0], w[1], 2.0, Color(1, 1, 1, k)))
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
	r.add_child(Icon.make("u_mats", 48, Color.WHITE))
	var h := label(r, "0", 34, JADE)
	r.add_child(Icon.make("u_note", 48, Color.WHITE))
	label(r, num(got.get("note", 0)), 34, Color("c8601c"))
	c.create_tween().tween_method(func(k): # 차르륵 올라간다
		g.text = num(got.gold * k)
		h.text = num(got.mats * k)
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
		q.tween_callback(func(): sfx.play("legend" if i < got.items.size() and i == 0 and got.items.any(func(it): return it.r >= 3) else "pick", 1.0 if i == 0 else .9 + n * .03))
		q.tween_property(k, "scale", Vector2.ONE, .22).from(Vector2.ONE * 1.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		q.parallel().tween_property(k, "modulate:a", 1.0, .1)
	if got.get("stashed"): label(c, "가방이 가득 차 %d개를 창고로 보냈습니다%s" % [got.stashed, "" if v.save.opt.melt >= 0 or v.save.opt.weak else ". 자동 정리를 켜거나 가방에서 바로 팔 수 있습니다"], 20, CREAM, HORIZONTAL_ALIGNMENT_CENTER)
	if got.melted: label(c, "창고까지 가득 차 낮은 등급 %d개를 %s 골드에 팔았습니다" % [got.melted, num(got.get("cash", 0))], 20, BAD, HORIZONTAL_ALIGNMENT_CENTER)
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
			var was := Vault.power(v.stats())
			v.best_set()
			act.emit("wear", null)
			sfx.play("rare")
			w2.disabled = true
			w2.text = "갈아입었습니다! 전투력 %s → %s" % [num(was), num(Vault.power(v.stats()))])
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
func extras(c: Node, got: Dictionary) -> void: # 알, 펫, 달빛 조각
	var l := []
	if got.get("pet"): l.append(["p_%s_0" % got.pet, "%s가 따라왔습니다!" % D.PET[got.pet].n, D.PET_COL[2].lightened(.45)])
	if got.get("egg"): l.append(["egg0", "펫의 알을 주웠습니다. 마을의 펫 목장에서 깨워 주세요", Color("ffe9a8")])
	if got.get("grew") and v.save.pet: l.append(["p_%s_0" % v.save.pet, "%s 성장! %d단계" % [D.PET[v.save.pet].n, v.pet_level(v.save.pet)], Color("b8f0a8")])
	if got.get("moon"): l.append(["moonbit", "달빛 조각 %d/%d%s" % [got.moon, D.MOON, "  숨은 문이 나타났습니다. 져도 얻은 것은 그대로입니다" if v.moonlit() else ""], Color("d8d0ff")])
	for o in l:
		var r := row(c, 10)
		r.alignment = BoxContainer.ALIGNMENT_CENTER
		r.add_child(Icon.make(o[0], 44, Color.WHITE))
		var t := label(r, o[1], 24, o[2], HORIZONTAL_ALIGNMENT_LEFT, true)
		t.add_theme_constant_override("outline_size", 10)
		t.add_theme_color_override("font_outline_color", INK)
		t.custom_minimum_size.x = minf(face(24).get_string_size(o[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 16, 560 if tall else 1000)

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
	if o.note:
		g.add_child(Icon.make("u_note", 24, Color.WHITE))
		label(g, "+%d" % o.note, 24, Color("c8601c"))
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
	Hero.doll(c, Vector2(z.x / 2 - 60, y - absf(sin(t * 5)) * 30), int(t * 4) % 2, false, w[0], w[1], k, Color.WHITE)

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
	money(r, lost.gold, lost.mats)
	if lost.items: items_row(c, lost.items, 54 if tall else 46, 12)
	label(c, "지킨 것 (앞서 확정)", 22, GOOD, HORIZONTAL_ALIGNMENT_CENTER)
	var won: Array = sum.won.map(func(i): return v.seek(i)).filter(func(i): return not i.is_empty())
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
	nr.add_child(Icon.make("u_note", 48, Color.WHITE))
	var nt := col(nr, 2)
	label(nt, "레시피 조각 +%d" % sum.note, 24, Color("c8601c"))
	label(nt, "비밀 주방에서 배울 수 있는 것이 있습니다!" if D.COOK.keys().any(v.ready) else "져도 남습니다. 모두 %s개" % num(v.save.note), 20, GOOD if D.COOK.keys().any(v.ready) else DIM)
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
