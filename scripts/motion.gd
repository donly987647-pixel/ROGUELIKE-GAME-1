class_name Motion
extends RefCounted
# 창의 움직임: 미끄러져 들어오기, 튀어 오르기, 숫자 구르기, 날아가는 금화, 사라지는 옛 화면.
# 시험(bot)에서는 아무것도 움직이지 않는다. 상자가 자리를 다시 잡아도 어긋나지 않게 끝나면 제자리를 다시 찾는다.
const CANDY := [Color("ffd23f"), Color("ff8ab8"), Color("8ae0ff"), Color("fff6ea"), Color("9af08a")]

static func play(c: Control, wait: float, time: float, f: Callable) -> Tween: # f(k): k는 0에서 1로
	var t := c.create_tween()
	if wait > 0: t.tween_interval(wait)
	t.tween_method(f, 0.0, 1.0, time)
	return t
static func back(k: float, s := 1.7) -> float: return 1 + (s + 1) * pow(k - 1, 3) + s * pow(k - 1, 2) # 살짝 지나쳤다 돌아온다
static func soft(k: float) -> float: return 1 - pow(1 - k, 3)

static func slide(u: Ui, c: Control, off: Vector2, wait := 0.0, time := .26) -> void: # 옆이나 아래에서 미끄러져 들어온다
	if u.bot or not c: return
	var a := c.modulate.a
	var s := {}
	c.modulate.a = 0
	play(c, wait, time, func(k):
		if s.is_empty(): s.home = c.position
		c.position = s.home + off * (1 - back(k, 1.1))
		c.modulate.a = a * minf(1, k * 2.5)).tween_callback(func(): if c.get_parent() is Container: c.get_parent().queue_sort())
static func pop(u: Ui, c: Control, wait := 0.0, from := .6, time := .24) -> void: # 제자리에서 튀어 오른다
	if u.bot or not c: return
	var a := c.modulate.a
	c.modulate.a = 0
	play(c, wait, time, func(k):
		c.pivot_offset = c.size / 2
		c.scale = Vector2.ONE * lerpf(from, 1, back(k))
		c.modulate.a = a * minf(1, k * 3))
static func beat(u: Ui, c: Control, big := 1.25, time := .3) -> void: # 한 번 크게 뛴다
	if u.bot or not c: return
	play(c, 0, time, func(k):
		c.pivot_offset = c.size / 2
		c.scale = Vector2.ONE * (1 + (big - 1) * sin(k * PI) * (1 - k * .4)))

static func enter(u: Ui, m: Control) -> void: # 온 화면을 덮는 창: 머리는 위에서, 알맹이는 차례로 아래에서
	if u.bot or not is_instance_valid(m) or m.get_child_count() == 0: return
	var l := [m.get_child(0)]
	if l[0] is BoxContainer: l = l[0].get_children()
	var i := 0
	for c in l:
		if not c is Control or not c.visible: continue
		if i == 0 and l.size() > 1: slide(u, c, Vector2(0, -60), 0, .28)
		elif c is BoxContainer and c.size_flags_vertical & Control.SIZE_EXPAND:
			for q in c.get_children():
				if not q is Control: continue
				slide(u, q, Vector2(0, 46), .03 + i * .045, .3)
				i += 1
		else: slide(u, c, Vector2(0, 46), .03 + i * .045, .3)
		i += 1

static func ghost(u: Ui, l: Array) -> void: # 닫힌 화면은 잠깐 남아 작아지며 사라진다
	var g := Control.new()
	g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	g.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	g.theme = u.theme
	g.pivot_offset = u.size / 2
	for c in l: g.add_child(c)
	u.add_sibling(g)
	var t := g.create_tween().set_parallel()
	t.tween_property(g, "modulate:a", 0.0, .16)
	t.tween_property(l[-1], "position:y", 30.0, .16).as_relative().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.chain().tween_callback(g.queue_free)

static func roll(u: Ui, b: Label, from: float, to: float, f: Callable, time := .5) -> void: # 숫자가 차르륵 굴러간다
	if u.bot or from == to: return
	b.text = f.call(roundi(from))
	play(b, 0, time, func(k): b.text = f.call(roundi(lerpf(from, to, soft(k)))))
	beat(u, b, 1.18 if to > from else 1.06, time)

static func top(u: Ui) -> Control: # 맨 위에 덧그리는 판
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.z_index = 20
	u.add_child(c)
	return c
static func burst(u: Ui, at: Vector2, n := 16, cols := CANDY, far := 150.0) -> void: # 사탕 가루
	if u.bot: return
	var c := top(u)
	var l := []
	for i in (n if not u.v.save.opt.low else n / 2): l.append([Vector2.from_angle(randf() * TAU) * randf_range(.35, 1) * far, cols[i % cols.size()], randf_range(5, 11)])
	var s := [0.0]
	c.draw.connect(func():
		var k: float = s[0]
		c.draw_arc(at, far * .75 * soft(k), 0, TAU, 40, Color(1, .95, .7, .8 * (1 - k)), 8 * (1 - k) + 1)
		for o in l:
			var z: float = o[2] * (1 - k * .7)
			c.draw_rect(Rect2((at + o[0] * soft(k) + Vector2(0, 90 * k * k)).round() - Vector2(z, z) / 2, Vector2(z, z)), Color(o[1], minf(1, (1 - k) * 3))))
	play(c, 0, .6, func(k):
		s[0] = k
		c.queue_redraw()).tween_callback(c.queue_free)
static func coins(u: Ui, from: Vector2, to: Control, n := 9) -> void: # 금화가 지갑으로 날아간다
	if u.bot or not is_instance_valid(to): return
	var c := top(u)
	var l := []
	for i in n: l.append([Vector2(randf_range(-70, 70), randf_range(-80, 20)), i * .035])
	var s := [0.0]
	c.draw.connect(func():
		if not is_instance_valid(to): return
		var end := to.get_global_rect().get_center()
		for o in l:
			var k := clampf((s[0] * .95 - o[1]) / .55, 0, 1)
			if k <= 0 or k >= 1: continue
			var q: Vector2 = from + o[0] * soft(minf(1, k * 3))
			Art.fit(c, "u_gold", q.lerp(end, k * k), 34 - 8 * k))
	play(c, 0, .95, func(k):
		s[0] = k
		c.queue_redraw()).tween_callback(c.queue_free)
	play(to, .5, .01, func(_k): pass).tween_callback(beat.bind(u, to, 1.15, .28))

static func drop_note(u: Ui, p: Control, f: Callable) -> void: # 쪽지가 누름못에서 떨어진다. 다 떨어지면 f
	if u.bot:
		f.call()
		return
	p.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	p.z_index = 5
	var home := p.position
	play(p, 0, .34, func(k):
		p.pivot_offset = Vector2(p.size.x * .5, 8)
		p.rotation = sin(minf(1, k * 2.2) * PI) * -.05 + k * k * .55
		p.position = home + Vector2(-50 * k * k, 620 * k * k * k)
		p.modulate.a = 1 - k * k * k).tween_callback(f)
static func pin_note(u: Ui, p: Control, wait := 0.0) -> void: # 새 쪽지가 꽂히고 대롱거린다
	if u.bot: return
	var s := {}
	p.modulate.a = 0
	p.z_index = 5
	play(p, wait, .75, func(k):
		if s.is_empty(): s.home = p.position
		var a := minf(1, k / .3)
		p.pivot_offset = Vector2(p.size.x * .5, 8)
		p.scale = Vector2.ONE * lerpf(1.5, 1, soft(a))
		p.position = s.home + Vector2(0, -60) * (1 - soft(a))
		p.modulate.a = a
		p.rotation = sin(maxf(0, k - .2) * 17) * .09 * pow(1 - k, 1.6)
		if a >= 1 and not s.has("hit"):
			s.hit = true
			u.sfx.play("pick")
			burst(u, p.global_position + Vector2(p.size.x * .5, 8), 12, CANDY, 90)).tween_callback(func(): p.z_index = 0)
static func stamp(u: Ui, c: Control, wait := .25) -> void: # 도장이 쾅 찍힌다
	if u.bot: return
	c.modulate.a = 0
	c.z_index = 5
	play(c, wait, .22, func(k):
		c.pivot_offset = c.size / 2
		c.scale = Vector2.ONE * lerpf(3, 1, k * k)
		c.rotation = (1 - k) * -.5
		c.modulate.a = k).tween_callback(func():
			c.z_index = 0
			u.sfx.play("stamp")
			burst(u, c.get_global_rect().get_center(), 14, CANDY, 80))
