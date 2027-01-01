class_name Story
extends Control
# 처음 시작할 때의 짧은 이야기. 누르면 넘어가고 언제든 건너뛴다
const SAY := [
	["옛날 옛적, 뭐든지 달콤한 디저트 왕국이 있었어요.", "임금님 보물 창고는 번쩍번쩍, 오늘도 꽉꽉!"],
	["그런데 대왕 케이크가 그만 재채기를…", "에취이이이!!"],
	["왕국의 보물이 온 세상으로 날아가 버렸답니다.", "몬스터들: \"앗싸, 공짜다!\""],
	["그때 나타난 꼬마 용사. 특기는 '떨어진 것 줍기'.", "\"저기요… 주운 사람이 임자 맞죠?\""],
	["줍고! 입고! 또 줍고!", "몬스터들: \"쟤가 내 거 또 주워 간다!!\""],
]
const LOOT := ["i_windblade", "i_a_armor", "i_popcornhat", "i_o_sword", "i_kingboot", "i_o_helm", "r_rainbowcake", "r_diamondsugar", "coin", "egg0", "i_star_armor", "i_steamboot"]
var ui: Ui
var page := 0
var t := 0.0
var end: Callable
func _init(u: Ui, f: Callable) -> void:
	ui = u
	end = f
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
func _ready() -> void:
	var c := Button.new()
	c.flat = true
	c.focus_mode = Control.FOCUS_NONE
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.set_meta("main", true)
	c.pressed.connect(next, CONNECT_DEFERRED)
	add_child(c)
	var r := ui.row(self, 0)
	r.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	r.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	r.offset_right = -16
	r.offset_top = 16
	ui.button(r, "건너뛰기", func(): end.call()).custom_minimum_size = Vector2(150, 56)
func next() -> void:
	if t < 1.1: # 글이 다 나오게 먼저 채운다
		t = 1.6
		return
	page += 1
	t = 0
	if page >= SAY.size():
		page = SAY.size() - 1
		set_process(false)
		return end.call()
	ui.sfx.play(["gate", "boom", "coin", "pick", "jackpot"][page], 1.0 if page != 1 else .8)
func _process(dt: float) -> void:
	var was := t
	t += dt
	if page == 1 and was < 1.0 and t >= 1.0: ui.sfx.play("boom", .7)
	queue_redraw()
func _draw() -> void:
	var z := size
	var y := z.y * (.66 if not ui.tall else .6)
	var x := z.x / 2
	var s_ := .66 if ui.tall else 1.0 # 세로에서는 좁게 모인다
	var night := page == 2
	var sky: Color = [Color("9ad8f4"), Color("f8c890"), Color("54509c"), Color("a8e4d0"), Color("ffd890")][page]
	for i in 12: draw_rect(Rect2(0, i * y / 12, z.x, y / 12 + 1), sky.lerp(Color("fff8e0"), i / 18.0))
	for i in 5: # 뭉게구름
		var q := Vector2(fmod(i * 330 + t * 12, z.x + 200) - 100, 90 + i * 61 % 130)
		for k in 3: draw_circle(q + Vector2(k * 34, -14 * (k % 2)), 30 - 4 * (k % 2), Color(1, 1, 1, .85 if not night else .25))
	draw_rect(Rect2(0, y, z.x, z.y - y), Color("8ccc74") if not night else Color("4c7a68"))
	for i in int(z.x / 40) + 1: draw_circle(Vector2(i * 40, y + 4), 24, Color("8ccc74") if not night else Color("4c7a68"))
	match page:
		0:
			Art.put(self, "b_gate", Vector2(x, y + 14), Vector2.ONE * 3)
			for i in 9: Art.put(self, "coin", Vector2(x - 300 + i * 20 + (i / 5) * 10, y + 30 - (i / 5) * 16), Vector2.ONE * 2.4)
			for i in 3: beast(["sheep", "jelly", "mallow"][i], Vector2(x + [-330, 290, 370][i] * s_, y + 46), 4, i, i == 0)
		1:
			var k := clampf(t, 0, 1)
			var sq := 1 + .12 * sin(t * 30) * k if t < 1 else 1 - .3 * maxf(0, 1.4 - t)
			var q := Vector2(x + (sin(t * 50) * 6 * k if t < 1 else 0.0), y + 60)
			Art.put(self, "cake_%d" % (int(t * 4) % 2), q, Vector2(4.6 * (2 - sq), 4.6 * sq))
			if t >= 1:
				var e := t - 1
				for i in 14: draw_circle(q + Vector2.from_angle(PI + i * PI / 13) * (80 + 700 * e) - Vector2(0, 150), 40 * maxf(0, 1 - e * 1.2), Color(1, 1, 1, .8))
				for i in LOOT.size(): Art.fit(self, LOOT[i], q - Vector2(0, 150) + Vector2.from_angle(PI + (i + .5) * PI / LOOT.size()) * 620 * minf(1.4, e * 1.3), 64)
				if e < .15: draw_rect(Rect2(Vector2.ZERO, z), Color(1, 1, 1, .8 - e * 5))
		2:
			for i in LOOT.size() * 2: # 별똥별처럼 떨어지는 보물
				var u := fmod(t * .45 + i * .137, 1.0)
				var q := Vector2(fmod(i * 173.0, z.x + 200) - u * 240 + 60, u * (y + 30) - 20)
				draw_line(q, q + Vector2(50, -90), Color(1, .95, .6, .5), 8)
				Art.fit(self, LOOT[i % LOOT.size()], q, 48)
			for i in 4: beast(["jelly", "cookie", "donut", "macaron"][i], Vector2(x + (-330 + i * 220) * s_, y + 60), 4, i * .7, i % 2 == 0)
		3:
			var k := clampf(t / .9, 0, 1)
			var hx := lerpf(-60, x - 110 * s_, k)
			Art.fit(self, "glow", Vector2(x + 70, y + 10), 190 + 20 * sin(t * 5), Color(1, .9, .5, .8))
			Art.fit(self, "i_sword1", Vector2(x + 70, y + 16 - absf(sin(t * 3)) * 8), 84)
			hero(Vector2(hx, y + 50), {"weapon": "sword0"}, 7, 2 + int(t * 9) % 4 if k < 1 else int(t * 2) % 2)
			beast("sheep", Vector2(x + 300 * s_, y + 50), 5 * (s_ + .1), 0, true)
		4:
			for i in 30: Art.put(self, "coin", Vector2(fmod(i * 97.0, z.x), fmod(i * 61 + t * 260, y + 30)), Vector2.ONE * 2.2)
			var hx := x - 140 * s_ + sin(t * 2) * 20
			for i in 7: Art.fit(self, LOOT[i], Vector2(hx - 90 - (i % 3) * 40, y - 46 - i * 34 + sin(t * 9 + i) * 5), 62) # 등에 진 보물 더미
			hero(Vector2(hx, y + 54), {"weapon": "o_sword", "helm": "o_helm", "armor": "a_armor"}, 7, 2 + int(t * 11) % 4)
			for i in 3: beast(["jelly", "cookie", "donut"][i], Vector2(x + (180 + i * 130) * s_ + sin(t * 2) * 20, y + 54), 4, t + i, false)
	# 말
	var b := Rect2(x - minf(1000, z.x - 28) / 2, z.y - (168 if not ui.tall else 320), minf(1000, z.x - 28), 138 if not ui.tall else 190)
	draw_style_box(Ui.skin("panel"), b)
	var left := int(t * 34)
	for i in 2:
		var s: String = SAY[page][i]
		var f: Font = Ui.F11 if i == 0 else Ui.BIG
		var fz := 24 if i == 0 else 32 if not ui.tall else 28
		var shown := s.substr(0, maxi(0, left))
		left -= s.length()
		if ui.tall: draw_multiline_string(f, b.position + Vector2(24, 48 + i * 74), shown, HORIZONTAL_ALIGNMENT_CENTER, b.size.x - 48, fz, 2, Ui.TXT if i == 0 else Color("c8501c"))
		else: draw_string(f, b.position + Vector2(24, 50 + i * 50), shown, HORIZONTAL_ALIGNMENT_CENTER, b.size.x - 48, fz, Ui.TXT if i == 0 else Color("c8501c"))
	for i in SAY.size(): draw_circle(Vector2(x - 40 + i * 20, b.end.y + 14), 6, Color("ff9a3c") if i == page else Color(1, 1, 1, .7))
func beast(n: String, q: Vector2, k: float, off: float, flip: bool) -> void:
	Art.put(self, "shade", q, Vector2(k, k), 0, Color(.15, .2, .1, .28))
	var two := int((t + off) * 4) % 2
	if n == "sheep": k *= .6
	Art.put(self, "sheep%d" % (two * 2) if n == "sheep" else "%s_%d" % [n, two], q - Vector2(0, absf(sin((t + off) * 5)) * 14), Vector2(-k if flip else k, k))
func hero(q: Vector2, gear: Dictionary, k: float, f: int) -> void:
	Art.put(self, "shade", q + Vector2(0, 2), Vector2(k, k), 0, Color(.15, .2, .1, .3))
	var look := Hero.outfit(gear)
	Hero.doll(self, q, f, false, look, k)
	Art.put(self, look.arm, q + Vector2(6, -8) * k, Vector2(k, k), -1.0 + sin(t * 4) * .1)
