class_name Ui
extends Control
# 메뉴 화면들. 고른 결과는 신호나 넘겨받은 함수로 알린다.
signal act(id: String, arg)
var v: Vault
var sfx: Sfx
var big: Font = load("res://fonts/BlackHanSans-Regular.ttf")
var now := ""
var shut := false       # 막 열려서 아직 누를 수 없다
var tier := 1
var pick := -1          # 장비창에서 고른 아이템
var only := ""          # 부위 거르기
var back := Callable()
var note := ""          # 대장간 결과 한 줄
var note_col := Color.WHITE
const INK := Color("17111a")
const BONE := Color("f0e4cc")
const DIM := Color("b3a499")
const EMBER := Color("c9502a")
const GOLD := Color("ffd257")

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
	var sb := box(Color("6a5648"), 5)
	for k in ["grabber", "grabber_highlight", "grabber_pressed"]: t.set_stylebox(k, "VScrollBar", sb)
	var bg := box(Color("241b26"), 5)
	bg.content_margin_left = 6
	bg.content_margin_right = 6
	t.set_stylebox("scroll", "VScrollBar", bg)
	theme = t

# ---------- 부품 ----------
static func box(c: Color, r := 4, pad := 0, edge := Color.TRANSPARENT, w := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.set_content_margin_all(pad)
	if edge.a > 0:
		s.border_color = edge
		s.set_border_width_all(w)
	return s
func label(to: Node, t: String, z := 21, c := BONE, al := HORIZONTAL_ALIGNMENT_LEFT, wrap := false) -> Label:
	var l := Label.new()
	l.text = whole(t) if wrap else t
	l.add_theme_font_size_override("font_size", z)
	l.add_theme_color_override("font_color", c)
	l.horizontal_alignment = al
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	to.add_child(l)
	return l
func title(to: Node, t: String, z := 40, c := Color("ffcf8a"), al := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := label(to, t, z, c, al)
	l.add_theme_font_override("font", big)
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
func button(to: Node, t: String, f: Callable, main := false, off := false, z := 23) -> Button:
	var b := Button.new()
	b.text = t
	b.disabled = off
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 54)
	b.add_theme_font_size_override("font_size", z)
	var c := EMBER if main else Color("3a2d38")
	b.add_theme_stylebox_override("normal", box(c, 4, 12, c.lightened(.22)))
	b.add_theme_stylebox_override("hover", box(c.lightened(.1), 4, 12, Color("ffcf8a")))
	b.add_theme_stylebox_override("pressed", box(c.darkened(.2), 4, 12, Color("ffcf8a")))
	b.add_theme_stylebox_override("disabled", box(Color("241c25"), 4, 12, Color("3a2f3a")))
	b.add_theme_color_override("font_color", Color.WHITE if main else BONE)
	b.add_theme_color_override("font_disabled_color", Color("857780"))
	b.pressed.connect(func():
		sfx.play("tap")
		f.call(), CONNECT_DEFERRED) # 눌림 처리가 끝난 뒤에 화면을 바꾼다
	to.add_child(b)
	return b
func panel(to: Node, pad := 18, c := INK, edge := Color("5a463e")) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(c, 6, pad, edge))
	to.add_child(p)
	return p
func scroll(to: Node) -> ScrollContainer:
	var s := ScrollContainer.new()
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
	t.tween_callback(func(): shut = false)
	t.tween_callback(g.queue_free)
func clear() -> void:
	now = ""
	shut = false
	for c in get_children():
		remove_child(c)
		c.queue_free()
func screen(id: String, dim := .7) -> MarginContainer: # 화면 하나를 새로 깐다
	clear()
	now = id
	var r := ColorRect.new()
	r.color = Color(.05, .035, .055, dim)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if dim <= 0: r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["left", "right"]: m.add_theme_constant_override("margin_" + k, 36)
	for k in ["top", "bottom"]: m.add_theme_constant_override("margin_" + k, 22)
	add_child(m)
	return m
func center(id: String, w: float, dim := .72) -> VBoxContainer: # 가운데 판
	var m := screen(id, dim)
	var c := CenterContainer.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(c)
	var p := panel(c, 26)
	p.custom_minimum_size.x = w
	return col(p, 14)
func money(to: Node, gold: int, mats: int) -> void:
	var r := row(to, 8)
	r.add_child(Icon.make("coin", 26, GOLD))
	label(r, num(gold), 24, Color("ffe08a"))
	r.add_child(Icon.make("shard", 28, Color("8fe0d0")))
	label(r, num(mats), 24, Color("bff0e6"))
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
func town() -> void:
	var m := screen("town", 0)
	var r := row(m)
	var c := col(r, 12)
	c.custom_minimum_size.x = 330
	var t := title(c, "잿불\n사냥꾼", 84, Color("ffb95e"))
	t.add_theme_constant_override("line_spacing", -14)
	t.add_theme_color_override("font_outline_color", INK)
	t.add_theme_constant_override("outline_size", 16)
	gap(c, false)
	if v.run:
		var s := "%d막 %s" % [v.run.act + 1, "보스 처치 후" if v.run.phase == "camp" else "보스" if v.run.room == 6 else "%d번째 방" % (v.run.room + 1)]
		label(c, "진행 중: 난이도 %d, %s" % [v.run.tier, s], 21, DIM)
		button(c, "이어서 사냥", func(): act.emit("resume", null), true, false, 28).custom_minimum_size.y = 72
		button(c, "포기하고 마을에 남기", func(): ask("이번 막에서 얻은 것을 잃습니다. 포기할까요?", "포기", func(): act.emit("quit", null), town))
	else:
		button(c, "사냥 시작", func(): act.emit("hunt", null), true, false, 28).custom_minimum_size.y = 72
		button(c, "장비 · 대장간", func(): gear(town))
	button(c, "도감", func(): codex(town))
	button(c, "설정", func(): options(town))
	gap(r)
	var e := col(r, 10)
	e.alignment = BoxContainer.ALIGNMENT_END
	var p := col(panel(e, 14, Color("17111a", .86)), 6)
	money(p, v.save.gold, v.save.mats)
	var st := v.stats()
	label(p, "전투력 %s" % num(Vault.power(st)), 24)
	label(p, "열린 난이도 %d  ·  클리어 %d회" % [v.save.tier, v.save.wins], 20, DIM)

func hunt() -> void: # 난이도 고르기
	tier = clampi(tier, 1, v.save.tier)
	var c := center("hunt", 760)
	title(c, "난이도 선택")
	var r := row(c, 14)
	button(r, "◀", func():
		tier -= 1
		hunt(), false, tier <= 1).custom_minimum_size.x = 70
	var t := title(r, "난이도 %d" % tier, 52, BONE, HORIZONTAL_ALIGNMENT_CENTER)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, "▶", func():
		tier += 1
		hunt(), false, tier >= v.save.tier).custom_minimum_size.x = 70
	if tier >= v.save.tier: label(c, "이 난이도의 3막까지 깨면 다음 난이도가 열립니다", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 50)
	c.add_child(g)
	for x in [["적 생명력", "×%.1f" % pow(D.TIER_HP, tier - 1)], ["적 공격력", "×%.1f" % pow(D.TIER_DMG, tier - 1)], ["장비 레벨", "%d ~ %d" % [D.ilv(tier, 0), D.ilv(tier, 2)]], ["전설 이상 확률", "×%.2f" % D.leg_mul(tier)]]:
		var q := row(g)
		q.custom_minimum_size.x = 320
		label(q, x[0], 22, DIM)
		gap(q)
		label(q, x[1], 24)
	for k in D.TIER_RULE: if tier >= k: label(c, "·  " + D.TIER_RULE[k], 21, Color("ff9a7a"))
	if tier >= D.DEEP_TIER: label(c, "·  고난도 전용 장비가 나온다", 21, D.RCOL[4])
	label(c, "막 보스를 잡으면 그 막에서 얻은 장비와 골드가 내 것이 됩니다.\n그 전에 쓰러지면 그 막에서 얻은 것만 잃습니다.", 21, Color("ffb07a"), HORIZONTAL_ALIGNMENT_LEFT, true)
	var b := row(c)
	button(b, "돌아가기", town).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(b, "출발", func(): act.emit("begin", tier), true).size_flags_horizontal = Control.SIZE_EXPAND_FILL

# ---------- 장비창 (마을과 판 안에서 함께 쓴다) ----------
func gear(from: Callable) -> void:
	if from.is_valid(): back = from
	var old := find_child("grid", true, false)
	var keep: int = old.get_v_scroll() if old else 0
	var m := screen("gear", .82)
	var all := col(m, 10)
	var head := row(all, 14)
	title(head, "장비 · 대장간" if not v.run else "장비", 36)
	gap(head)
	money(head, v.save.gold, v.save.mats)
	button(head, "닫기", func():
		note = ""
		back.call()).custom_minimum_size.x = 110
	var r := row(all, 14)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# 왼쪽: 착용과 능력치
	var st := v.stats()
	var lp := panel(r, 14)
	lp.custom_minimum_size.x = 296
	var l := col(lp, 7)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 7)
	g.add_theme_constant_override("v_separation", 7)
	l.add_child(g)
	for s in D.SLOTS:
		var it := v.at(s)
		var c := Cell.make(it, 61, s)
		c.sel = only == s
		c.unsafe = it and v.unsafe(it.id)
		c.pressed.connect(func():
			only = "" if only == s else s
			pick = it.id if it else -1
			gear(Callable()), CONNECT_DEFERRED)
		g.add_child(c)
	label(l, "전투력 %s" % num(Vault.power(st)), 23)
	var ls := col(scroll(l), 3)
	ls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k in D.STAT:
		var q := row(ls)
		label(q, D.STAT[k][0], 19, DIM)
		gap(q)
		label(q, num(roundi(st[k])) + ("%" if D.STAT[k][1] else "") + " ", 19)
	# 가운데: 보유 장비
	var mid := col(r, 8)
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h := row(mid)
	label(h, ("%s " % D.SLOT_KO[only] if only else "모든 장비 ") + "%d / %d" % [v.save.items.size(), D.STASH], 21, DIM)
	if only: button(h, "전체 보기", func():
		only = ""
		gear(Callable()), false, false, 19).custom_minimum_size.y = 40
	gap(h)
	button(h, "가장 강하게 입기", func():
		var n := v.best_set()
		note = "%d곳을 바꿔 입었습니다" % n if n else "이미 가장 강한 조합입니다"
		note_col = Color("9fe8a0")
		pick = -1
		sfx.play("pick")
		act.emit("wear", null)
		gear(Callable()), false, false, 19).custom_minimum_size.y = 40
	if v.run: label(h, "◢ 미확정", 20, Color("ff7f27"))
	var sc := scroll(mid)
	sc.name = "grid"
	var f := HFlowContainer.new()
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	f.add_theme_constant_override("h_separation", 7)
	f.add_theme_constant_override("v_separation", 7)
	sc.add_child(f)
	var its: Array = (v.run.bag if v.run else []) + v.save.items
	its = its.filter(func(i): return only == "" or i.slot == only)
	var wear: Array = v.worn().values()
	its.sort_custom(func(a, b):
		if v.unsafe(a.id) != v.unsafe(b.id): return v.unsafe(a.id)
		if a.r != b.r: return a.r > b.r
		return a.ilv > b.ilv if a.ilv != b.ilv else a.id > b.id)
	var kit := v.kit()
	var pw := Vault.power(st)
	for it in its:
		var c := Cell.make(it, 76)
		c.up = it.id not in wear and v.better(it, kit, pw)
		c.on = it.id in wear
		c.unsafe = v.unsafe(it.id)
		c.sel = it.id == pick
		c.pressed.connect(func():
			pick = it.id
			note = ""
			sfx.play("tap")
			gear(Callable()), CONNECT_DEFERRED)
		f.add_child(c)
	(func(): if is_instance_valid(sc): sc.set_v_scroll(keep)).call_deferred()
	if not v.run:
		var b := row(mid, 8)
		label(b, "한꺼번에 분해", 20, DIM)
		for i in 3: button(b, D.RAR[i] + (" 이하" if i else ""), func():
			ask("잠그거나 착용한 것을 빼고 %s 등급 이하를 모두 분해할까요?" % D.RAR[i], "분해", func():
				note = "재료 %d개를 얻었습니다" % v.salvage_all(i)
				note_col = Color("bff0e6")
				sfx.play("forge", .7)
				gear(Callable()), func(): gear(Callable())), false, false, 19).custom_minimum_size.y = 46
	# 오른쪽: 고른 장비
	var rp := panel(r, 16)
	rp.custom_minimum_size.x = 372
	var it := v.find(pick)
	if not it:
		label(rp, note if note else "장비를 누르면 자세히 보고\n착용하거나 강화할 수 있습니다.", 21, note_col if note else DIM, HORIZONTAL_ALIGNMENT_CENTER)
		return
	var d := col(rp, 7)
	var ds := col(scroll(d), 6)
	ds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail(ds, it)
	if note: label(d, note, 21, note_col, HORIZONTAL_ALIGNMENT_CENTER, true)
	var on: bool = it.id in wear
	button(d, "착용 중" if on else "착용", func():
		v.equip(it.id)
		sfx.play("pick")
		act.emit("wear", null)
		gear(Callable()), true, on)
	if v.run: return
	var pc := v.plus_cost(it)
	if it.plus < 10:
		button(d, "+%d 강화  %d%%   골드 %s · 재료 %d" % [it.plus + 1, D.PLUS[it.plus], num(pc[0]), pc[1]], func():
			var ok := v.enhance(it.id)
			note = "강화 성공! +%d" % it.plus if ok == 1 else "강화 실패. 장비는 그대로입니다."
			note_col = Color("9fe8a0") if ok == 1 else Color("ff9a7a")
			sfx.play("forge" if ok == 1 else "no", 1.0 + it.plus * .05)
			gear(Callable()), false, not v.can_pay(pc), 20)
	else: label(d, "최대 강화", 21, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var worn := v.at(it.slot)
	if not on and worn and worn.plus > it.plus:
		var mc := v.move_cost(it, worn.plus)
		button(d, "낀 장비의 +%d 옮겨 오기   골드 %s" % [worn.plus, num(mc)], func():
			v.move_plus(it.id)
			note = "강화 +%d을 옮겼습니다" % it.plus
			note_col = Color("9fe8a0")
			sfx.play("forge", 1.3)
			gear(Callable()), false, v.save.gold < mc, 20)
	var b := row(d, 8)
	button(b, "옵션 뽑기", func(): reroll(it), false, it.aff.is_empty(), 20).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(b, "잠금 풀기" if it.lock else "잠금", func():
		it.lock = not it.lock
		v.write()
		gear(Callable()), false, false, 20).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(b, "분해", func():
		var go := func():
			note = "재료 %d개를 얻었습니다" % v.salvage(it.id)
			note_col = Color("bff0e6")
			v.write()
			sfx.play("forge", .7)
			gear(Callable())
		if it.r >= 3: ask("%s 등급입니다. 정말 분해할까요?" % D.RAR[it.r], "분해", go, func(): gear(Callable()))
		else: go.call(), false, on or it.lock, 20).size_flags_horizontal = Control.SIZE_EXPAND_FILL

func stat_text(k: String, n) -> String: return "%s +%s%s" % [D.STAT[k][0], num(n), "%" if D.STAT[k][1] else ""]

func detail(d: Node, it: Dictionary, brief := false) -> void:
	var c: Color = D.RCOL[it.r]
	var h := row(d, 8)
	var ic := Cell.make(it, 54 if brief else 70)
	ic.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(ic)
	var t := col(h, 0)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label(t, it.n + (" +%d" % it.plus if it.plus else ""), 24, c, HORIZONTAL_ALIGNMENT_LEFT, true)
	label(t, "%s %s · 레벨 %d" % [D.RAR[it.r], D.KIND_KO[it.kind] if it.slot == "weapon" else D.SLOT_KO[it.slot], it.ilv], 19, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	if v.unsafe(it.id if it.has("id") else -1): label(d, "미확정: 막 보스를 잡아야 내 것이 됩니다", 19, Color("ff9a5a"), HORIZONTAL_ALIGNMENT_LEFT, true)
	for k in it.base: label(d, stat_text(k, roundi(it.base[k] * (1 + D.PLUS_UP * it.plus))), 23)
	for a in it.aff: label(d, "·  " + stat_text(a[0], a[1]), 20, Color("a9c8ff"))
	if it.u:
		label(d, D.UNIQ[it.u].d, 21, c.lightened(.25), HORIZONTAL_ALIGNMENT_LEFT, true)
		label(d, D.SRC_KO[D.UNIQ[it.u].src], 18, DIM)
	if it.get("id", -1) in v.worn().values(): return
	var a := v.stats()
	var b := v.stats(it)
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 14)
	d.add_child(f)
	var dp := Vault.power(b) - Vault.power(a)
	label(f, "바꾸면 전투력 %s%s" % ["+" if dp >= 0 else "−", num(absi(dp))], 21, Color("9fe8a0") if dp >= 0 else Color("ff8a7a"))
	if brief: return
	for k in D.STAT:
		var x := roundi(b[k] - a[k])
		if x: label(f, "%s %s%s%s" % [D.STAT[k][0], "+" if x > 0 else "−", num(absi(x)), "%" if D.STAT[k][1] else ""], 18, Color("9fe8a0") if x > 0 else Color("ff8a7a"))

func reroll(it: Dictionary) -> void:
	var c := center("reroll", 560)
	title(c, "바꿀 옵션을 고르세요", 32)
	var p := v.reroll_cost(it)
	label(c, "골드 %s · 재료 %d. 뽑을수록 비싸집니다.\n고른 옵션은 다른 종류로 바뀝니다." % [num(p[0]), p[1]], 21, DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	for i in it.aff.size():
		button(c, stat_text(it.aff[i][0], it.aff[i][1]), func():
			v.reroll(it.id, i)
			sfx.play("forge", 1.2)
			reroll(it), false, not v.can_pay(p))
	if not v.can_pay(p): label(c, "골드나 재료가 모자랍니다", 20, Color("ff9a7a"))
	button(c, "닫기", func(): gear(Callable()), true)

func ask(t: String, yes: String, f: Callable, no: Callable) -> void:
	var c := center("ask", 520, .84)
	label(c, t, 25, BONE, HORIZONTAL_ALIGNMENT_CENTER, true)
	var r := row(c)
	button(r, "취소", no).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, yes, f, true).size_flags_horizontal = Control.SIZE_EXPAND_FILL

# ---------- 도감 ----------
func codex(from: Callable) -> void:
	var m := screen("codex", .84)
	var c := col(m, 10)
	var h := row(c)
	title(h, "도감  %d / %d" % [v.save.codex.size(), D.UNIQ.size()], 36)
	gap(h)
	button(h, "닫기", from).custom_minimum_size.x = 110
	var s := col(scroll(c), 10)
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for src in D.SRC_KO:
		title(s, D.SRC_KO[src], 25, Color("ffb07a"))
		var g := GridContainer.new()
		g.columns = 3
		g.add_theme_constant_override("h_separation", 10)
		g.add_theme_constant_override("v_separation", 10)
		s.add_child(g)
		for id in D.UNIQ:
			var u: Dictionary = D.UNIQ[id]
			if u.src != src: continue
			var got: bool = v.save.codex.has(id)
			var p := panel(g, 12, INK, D.RCOL[u.r] if got else Color("3a2f3a"))
			p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			p.mouse_filter = Control.MOUSE_FILTER_PASS
			var r := row(p, 12)
			r.add_child(Icon.make(u.get("k", u.slot), 46, D.RCOL[u.r] if got else Color("5a4c58")))
			var q := col(r, 2)
			q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label(q, u.n if got else "???", 22, D.RCOL[u.r] if got else DIM)
			label(q, u.d if got else "%s %s" % [D.RAR[u.r], D.KIND_KO[u.k] if u.has("k") else D.SLOT_KO[u.slot]], 18, BONE if got else DIM, HORIZONTAL_ALIGNMENT_LEFT, true)
	var t: int = v.save.tier
	title(s, "등급 확률 (난이도 %d, 불운 보정 +%.1f%%p 포함)" % [t, minf(D.PITY_MAX, v.save.pity * D.PITY_STEP)], 25, Color("ffb07a"))
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 46)
	s.add_child(g)
	label(g, "", 20)
	for i in 5: label(g, D.RAR[i], 21, D.RCOL[i])
	for k in {"mob": 1, "elite": 1, "chest": 1, "altar": 1, "boss": 1, "shop": 1}:
		label(g, {"mob": "일반 적 (드랍 12%)", "elite": "정예", "chest": "보물 상자·소굴", "altar": "제단", "boss": "막 보스 (3개)", "shop": "상점"}[k], 21, DIM)
		for x in Loot.odds(k, t, 0, 0 if k == "shop" else v.save.pity): label(g, ("%.2f%%" if x < 1 and x > 0 else "%.1f%%") % x, 21)

# ---------- 판 안 ----------
func boons(l: Array) -> void:
	var m := screen("boons", .66)
	var c := col(m, 20)
	c.alignment = BoxContainer.ALIGNMENT_CENTER
	title(c, "축복을 고르세요", 44, Color("ffcf8a"), HORIZONTAL_ALIGNMENT_CENTER)
	var r := row(c, 22)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in l.size():
		var id: String = l[i]
		var o: Dictionary = D.BOON[id]
		var b := button(r, "", func(): act.emit("boon", id))
		b.custom_minimum_size = Vector2(280, 300)
		var q := col(b, 12)
		q.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		q.offset_left = 18
		q.offset_right = -18
		q.alignment = BoxContainer.ALIGNMENT_CENTER
		var ic := Icon.make(Icon.BOON[id], 96, Color("ffb95e"))
		q.add_child(ic)
		title(q, o.n, 34, BONE, HORIZONTAL_ALIGNMENT_CENTER)
		label(q, o.d, 22, Color("e0d0b8"), HORIZONTAL_ALIGNMENT_CENTER, true)
		label(q, "%d / %d단계   [%d]" % [v.run.boons.get(id, 0) + 1, o.m, i + 1] if o.m > 1 else "[%d]" % (i + 1), 18, DIM, HORIZONTAL_ALIGNMENT_CENTER)
		b.pivot_offset = Vector2(140, 150)
		b.scale = Vector2(.8, .8)
		b.modulate.a = 0
		var t := create_tween().set_parallel()
		t.tween_property(b, "scale", Vector2.ONE, .25).set_delay(i * .07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(b, "modulate:a", 1.0, .15).set_delay(i * .07)
	guard()

func altar() -> void:
	var c := center("altar", 620)
	title(c, "피의 제단", 42, Color("ff6a7a"), HORIZONTAL_ALIGNMENT_CENTER)
	var ok: bool = v.run.hp > v.stats().hp * (D.ALTAR_HP + .02)
	label(c, "생명력 %d%%를 바치면 희귀 이상의 장비 하나를 얻습니다.\n전설 이상이 나올 확률은 %.0f%%입니다." % [D.ALTAR_HP * 100, Loot.odds("altar", v.run.tier, v.stats().luck, v.run.pity)[3] + Loot.odds("altar", v.run.tier, v.stats().luck, v.run.pity)[4]], 23, BONE, HORIZONTAL_ALIGNMENT_CENTER, true)
	if not ok: label(c, "생명력이 모자랍니다", 20, Color("ff9a7a"), HORIZONTAL_ALIGNMENT_CENTER)
	var r := row(c)
	button(r, "지나간다", func(): act.emit("close", null)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(r, "피를 바친다", func(): act.emit("offer", null), true, not ok).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guard()

func shop() -> void:
	var m := screen("shop", .88)
	var c := col(m, 12)
	var h := row(c, 14)
	title(h, "떠돌이 상점", 38)
	gap(h)
	label(h, "미확정", 20, Color("ffb07a"))
	money(h, v.run.gold, v.run.mats)
	label(h, "확정 골드 %s" % num(v.save.gold), 21, DIM)
	button(h, "나가기", func(): act.emit("close", null)).custom_minimum_size.x = 120
	var r := row(c, 10)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for i in v.run.shop.size():
		var it: Dictionary = v.run.shop[i]
		var p := panel(r, 12, INK, D.RCOL[it.r] if it else Color("3a2f3a"))
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_stretch_ratio = 1
		p.custom_minimum_size.x = 100
		if not it:
			label(p, "팔렸음", 22, DIM, HORIZONTAL_ALIGNMENT_CENTER)
			continue
		var q := col(p, 8)
		var s := col(scroll(q), 5)
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		detail(s, it, true)
		var cost := v.price(it)
		button(q, num(cost) + " 골드", func():
			if v.buy(i):
				sfx.play("pick")
				act.emit("bought", it)
				shop(), true, v.purse() < cost, 22)
	var f := row(c, 14)
	label(f, "미확정 골드를 먼저 쓰고 모자라면 확정 골드를 씁니다. 산 장비도 보스를 잡아야 확정됩니다.", 19, DIM)
	gap(f)
	button(f, "다시 진열  %s 골드" % num(v.restock_cost()), func():
		if v.restock(): sfx.play("coin")
		shop(), false, v.purse() < v.restock_cost(), 21)

func secured(got: Dictionary, a: int, up: bool) -> void: # 막 보스 처치
	var c := center("secured", 820, .6)
	title(c, "%d막 전리품 확정!" % (a + 1), 54, GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	var r := row(c, 10)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	money(r, got.gold, got.mats)
	items_row(c, got.items, 66, 18)
	if got.melted: label(c, "보관함이 가득 차 낮은 등급 %d개를 자동으로 분해했습니다" % got.melted, 20, Color("ff9a7a"), HORIZONTAL_ALIGNMENT_CENTER)
	if a == 2:
		label(c, "난이도 %d 클리어!" % v.save.last + ("  다음 난이도가 열렸습니다." if up else ""), 26, Color("9fe8a0"), HORIZONTAL_ALIGNMENT_CENTER)
		button(c, "마을로", func(): act.emit("home", null), true)
	else:
		label(c, "이제 이 전리품은 죽어도 잃지 않습니다. 다음 막에서 얻는 것만 걸립니다.", 21, DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
		var b := row(c)
		button(b, "마을로 귀환", func(): act.emit("home", null)).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button(b, "다음 막: %s" % D.ACT[a + 1].n, func(): act.emit("next", null), true).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in c.get_child_count():
		var k: Control = c.get_child(i)
		k.modulate.a = 0
		create_tween().tween_property(k, "modulate:a", 1.0, .25).set_delay(.15 * i)
	guard()

func fallen(lost: Dictionary, sum: Dictionary) -> void: # 사망 정산
	var c := center("fallen", 820, .7)
	title(c, "쓰러졌습니다", 54, Color("ff6a5a"), HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "난이도 %d · %d막 · 처치 %d · %d분 %02d초" % [sum.tier, sum.act + 1, sum.kills, int(sum.time) / 60, int(sum.time) % 60], 21, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	label(c, "잃은 것 (%d막 미확정)" % (sum.act + 1), 22, Color("ff9a7a"), HORIZONTAL_ALIGNMENT_CENTER)
	var r := row(c)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	money(r, lost.gold, lost.mats)
	if lost.items: items_row(c, lost.items, 54, 12)
	label(c, "지킨 것 (앞서 확정)", 22, Color("9fe8a0"), HORIZONTAL_ALIGNMENT_CENTER)
	var won: Array = sum.won.map(func(i): return v.find(i)).filter(func(i): return not i.is_empty())
	if won or sum.wong:
		var q := row(c)
		q.alignment = BoxContainer.ALIGNMENT_CENTER
		q.add_child(Icon.make("coin", 26, GOLD))
		label(q, num(sum.wong), 24, Color("ffe08a"))
		if won: items_row(c, won, 54, 12)
	else: label(c, "이번 판에는 확정한 전리품이 없습니다. 원래 장비는 그대로입니다.", 20, DIM, HORIZONTAL_ALIGNMENT_CENTER)
	button(c, "마을로", func(): act.emit("home", null), true)
	guard()

func paused() -> void:
	var c := center("paused", 460)
	title(c, "일시정지", 42, Color("ffcf8a"), HORIZONTAL_ALIGNMENT_CENTER)
	button(c, "계속하기", func(): act.emit("close", null), true)
	button(c, "장비", func(): gear(paused))
	button(c, "설정", func(): options(paused))
	button(c, "포기하고 마을로", func(): ask("이번 막에서 얻은 장비와 골드를 잃습니다. 포기할까요?", "포기", func(): act.emit("quit", null), paused))
	label(c, "이동 WASD · 공격 J/왼클릭 · 대시 Space\n기술 K, L (Q, E) · 궁극기 I (R) · 가방 Tab", 18, DIM, HORIZONTAL_ALIGNMENT_CENTER)

func options(from: Callable) -> void:
	var c := center("options", 460)
	title(c, "설정", 42, Color("ffcf8a"), HORIZONTAL_ALIGNMENT_CENTER)
	var o: Dictionary = v.save.opt
	for k in [["sound", "효과음"], ["music", "음악"], ["shake", "화면 흔들림"], ["low", "낮은 화질 (느린 기기용)"]]:
		button(c, "%s: %s" % [k[1], "켬" if o[k[0]] else "끔"], func():
			o[k[0]] = not o[k[0]]
			v.write()
			act.emit("opt", null)
			options(from))
	button(c, "닫기", from, true)
