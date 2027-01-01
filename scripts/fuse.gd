class_name Fuse
extends RefCounted
# 합성: 같은 장비를 모아 한 등급 위의 같은 장비로. 장비창의 한 쪽이고, 결과는 뽑기와 같은 연출로 나온다
static func page(ui: Ui, r: Node) -> void: # 왼쪽(세로는 위) 둘 이상 모인 같은 장비들, 오른쪽(아래) 규칙과 한꺼번에 합치기
	var v := ui.v
	var p := ui.panel(r, 16, "card")
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var sc := ui.scroll(p)
	sc.name = "fuse"
	var to := ui.col(sc, 8)
	to.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l := v.recipes()
	if l.is_empty(): ui.label(to, "아직 같은 장비가 둘 이상 모이지 않았습니다.\n던전에서 주운 장비를 팔지 말고 모아 보세요.", 20, Ui.DIM, HORIZONTAL_ALIGNMENT_CENTER, true)
	for g in l.slice(0, 40): recipe(ui, to, g)
	var d := ui.col(ui.panel(r, 20), 10)
	if not ui.tall: d.custom_minimum_size.x = 330
	ui.title(d, "같은 장비를 모아 한 등급 위로!", 24, Color("d86a00"), HORIZONTAL_ALIGNMENT_CENTER)
	for t in ["레어까지는 %d개, 영웅과 전설은 %d개, 그 위로는 %d개가 필요합니다." % [D.JOIN[0], D.JOIN[2], D.JOIN[4]], "무기는 종류와 등급, 방어구와 장신구는 부위와 등급이 같으면 같은 장비입니다.", "레어를 모으면 이름 있는 영웅 장비로 다시 태어납니다.", "영웅부터는 이름이 같은 것끼리 합칩니다. 고유한 힘은 그대로이고 능력치가 커집니다.", "레벨, 품질, 강화는 모은 것 가운데 가장 높은 것을 이어받습니다."]: ui.label(d, "· " + t, 20, Ui.TXT, HORIZONTAL_ALIGNMENT_LEFT, true)
	if ui.note: ui.label(d, ui.note, 20, ui.note_col, HORIZONTAL_ALIGNMENT_CENTER, true)
	ui.gap(d, false)
	var n := v.join_count()
	var b := ui.button(d, "레어까지 모두 합성" if n else "지금은 합칠 것이 없습니다", func():
		var o := v.join_all()
		if o: show(ui, o), n > 0, n == 0, 24)
	b.name = "all"
	b.custom_minimum_size.y = 62
static func recipe(ui: Ui, to: Node, g: Array) -> void:
	var v := ui.v
	var ok := Vault.ready(g)
	var it: Dictionary = g[0]
	var use: Array = v.picks_of(g) if ok else g
	var o := v.joined(use)
	var r := ui.row(ui.panel(to, 8, "card", Color("fff0c0") if ok else Color("f4e8e2")), 6)
	var need: int = D.JOIN[it.r]
	var z := 60.0 if need < 4 else 48.0
	for i in need:
		var c := Cell.make(use[i] if i < use.size() else {}, z, it.slot)
		c.on = i == 0 and it.id in v.save.equip.values()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r.add_child(c)
	ui.label(r, ">", 24, Color("d86a00") if ok else Ui.DIM).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var w := Cell.make(o, z, it.slot)
	w.mouse_filter = Control.MOUSE_FILTER_IGNORE
	w.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not ok: w.modulate.a = .55
	r.add_child(w)
	var t := ui.col(r, 2)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ui.label(t, it.n if it.u else D.kind_ko(it), 20, D.tint(it).darkened(.2), HORIZONTAL_ALIGNMENT_LEFT, true)
	ui.label(t, "%s → %s" % [D.rank(it), D.rank(o)], 20, D.RCOL[o.r].darkened(.2), HORIZONTAL_ALIGNMENT_LEFT, true)
	var b := ui.button(r, "합성!" if ok else "%d/%d" % [g.size(), need], func(): want(ui, it), ok, not ok, 24)
	if ok: b.name = "join%d" % to.get_child_count()
	b.custom_minimum_size = Vector2(104, 56)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
static func gains(was: Dictionary, o: Dictionary) -> Array: # 합치면 달라지는 것들
	var l := []
	for k in o.base: l.append("%s %s → %s" % [D.STAT[k][0], Ui.num(roundi(was.base[k] * D.plus(was.plus))), Ui.num(roundi(o.base[k] * D.plus(o.plus)))])
	if o.ilv > was.ilv: l.append("레벨 %d → %d" % [was.ilv, o.ilv])
	if D.q(o) > D.q(was): l.append("품질 %s → %s" % [D.QUAL[D.q(was)][0], D.QUAL[D.q(o)][0]])
	if D.AFF_N[o.r] > was.aff.size(): l.append("옵션 %d개 → %d개" % [was.aff.size(), D.AFF_N[o.r]])
	return l
static func want(ui: Ui, it: Dictionary) -> void: # 영웅부터, 그리고 강화한 것이 재료로 들어갈 때는 한 번 물어본다
	var l := ui.v.picks_of(ui.v.kin(it))
	if l.is_empty(): return
	var o := ui.v.joined(l)
	var go := func():
		var x := ui.v.join(it.id)
		if x: show(ui, [x])
		else: ui.redo()
	if ui.job == "fuse" and it.r < 3 and l.slice(1).all(func(i): return i.plus == 0): return go.call()
	ui.ask("같은 %s %d개를 합쳐 %s 등급으로 올릴까요?\n\n%s%s" % [it.n if it.u else D.kind_ko(it), D.JOIN[it.r], D.RAR[o.r], "\n".join(gains(l[0], o)), "\n\n이름 있는 장비로 다시 태어납니다" if it.r == 2 and not it.u else ""], "합성", go, ui.redo)
static func show(ui: Ui, l: Array) -> void: # 뽑기처럼 터지는 결과. 다 보면 장비창으로
	l.sort_custom(func(a, b): return a.r < b.r)
	ui.screen("join", .6)
	ui.again = ui.redo
	var g := Gacha.new(ui, "join")
	g.close = ui.redo
	ui.add_child(g)
	g.play(l)
