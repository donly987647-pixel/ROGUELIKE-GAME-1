class_name Opening
extends RefCounted
# 첫 화면의 작은 연극: 적을 베면 장비가 쏟아지고, 주워 입을 때마다 모습과 전투력이 달라진다. 시간만으로 그린다
# [적, 크기, [[부위, 그림]…], 등급, 이름, 전투력]
const ACT := [
	["jelly", 4, [["weapon", "sword1"]], 1, "딸기 막대 검", 340],
	["cookie", 4, [["armor", "armor2c"]], 2, "소다 갑옷", 1280],
	["cone", 4, [["weapon", "windblade"]], 4, "솜사탕 바람검", 5600],
	["macaron", 4, [["helm", "popcornhat"]], 5, "팝콘 통 모자", 14900],
	["donut", 4, [["armor", "a_armor"], ["cape", "a_cape"]], 7, "고대 황금 누가 갑옷", 48200],
	["cake", 4, [["helm", "o_helm"], ["weapon", "o_sword"], ["armor", "o_armor"], ["cape", "o_cape"]], 8, "태초의 장비", 999999]]
const LEN := 2.15  # 적 하나에 드는 시간
const LAST := 6.0  # 보스와 마무리
const IN := .6     # 용사가 달려 들어오는 시간
static func total() -> float: return IN + LEN * (ACT.size() - 1) + LAST

static func road(z: Vector2, tall: bool) -> float: # 화면을 꽉 채운 배경 그림에서 길이 놓인 높이 (web/shell.html의 로딩 화면도 같은 셈)
	return z.y / 2 + (176 * maxf(z.x / 720, z.y / 1280) if tall else 152 * maxf(z.x / 1280, z.y / 720))

static func draw(c: Control, t: float, tall: bool) -> void:
	var g := fmod(t, total())
	var n := clampi(int((g - IN) / LEN), 0, ACT.size() - 1) if g > IN else 0
	var u := g - IN - n * LEN # 이 적과 마주한 지 몇 초
	var boss := n == ACT.size() - 1
	var left := total() - g
	var y := road(c.size, tall)
	var hx := 204.0 if tall else 420.0
	var fx := 530.0 if tall else 850.0
	var mid := (hx + fx) / 2 + (0.0 if tall else -10.0)
	var die := 1.25 if boss else .55
	var pick := die + (1.7 if boss else 1.05)
	var on := pick + .2 # 몸에 걸치는 순간
	var o: Array = ACT[n]
	# 차림새와 전투력
	var gear := {"weapon": "sword0"}
	for i in n + int(u >= on): for k in ACT[i][2]: gear[k[0]] = k[1]
	var was: float = ACT[n - 1][5] if n else 187.0
	var power := lerpf(was, o[5], smoothstep(0, 1, clampf((u - on) / (.9 if boss else .35), 0, 1)))
	# 쌓이는 금화
	var heap := n * 7 + (7 if u > on else 0) + (14 if boss and u > on else 0)
	for i in heap:
		var row := 0
		var k := i
		while k >= 11 - row and row < 10:
			k -= 11 - row
			row += 1
		Art.put(c, "coin", Vector2(hx - 190 + k * 15 + row * 7.5, y + 8 - row * 11), Vector2(2, 2), 0, Color(1, 1, 1, minf(1, left * 2)))
	# 기다리는 적들
	for i in range(mini(ACT.size() - 1, n + 3), n, -1):
		var gap := (118.0 if tall else 132.0)
		var q := Vector2(fx + (i - n) * gap + (90 if i == ACT.size() - 1 else 0) + gap * (1 - smoothstep(0, 1, clampf(u / .3, 0, 1))), y)
		foe(c, ACT[i], q, t + i * .6, Color.WHITE, 3.0 if tall and i == ACT.size() - 1 else 4.0)
	# 용사
	var run := g < IN or left < .8 or (u < .3 and not boss and n > 0)
	var hits := [.3, .5] if not boss else [.3, .5, .7, .9, 1.1]
	var swing := -1.0
	var side := 1.0
	for i in hits.size(): if u >= hits[i] - .06 and u < hits[i] + .14:
		swing = (u - hits[i] + .06) / .2
		side = 1.0 if i % 2 == 0 else -1.0
	var x := hx
	if g < IN: x = lerpf(-90, hx, g / IN)
	elif left < .8: x = lerpf(c.size.x + 140, hx, left / .8)
	elif u < die + .1: x = hx + (fx - hx - (190 if boss and not tall else 150 if boss else 105)) * smoothstep(0, 1, clampf(u / .28, 0, 1))
	elif u < die + .4: x = lerpf(hx + fx - hx - (190 if boss and not tall else 150 if boss else 105), hx, smoothstep(0, 1, (u - die - .1) / .3))
	# 마주한 적
	if u < die and g > IN * .4:
		var hurt := hits.any(func(h): return u > h and u < h + .09)
		var q := Vector2(fx + (10 if hurt else 0), y)
		foe(c, o, q, t, Color(2.2, 2.2, 2.2) if hurt else Color.WHITE, 3.0 if tall and boss else 4.0)
	elif u >= die and u < die + .5: # 펑
		var e := (u - die) / .5
		for i in (22 if boss else 12):
			var d := Vector2.from_angle(i * 2.4) * (30 + (i * 37) % 60) * (2.2 if boss else 1.3) * sqrt(e)
			c.draw_rect(Rect2(Vector2(fx, y - 50) + d, Vector2.ONE * (1 - e) * 16), [Color("fff6d0"), Color("ffd24a"), Color.WHITE][i % 3])
	# 쏟아지는 금화
	if u >= die and u < on:
		for i in (20 if boss else 7):
			var e := clampf((u - die - i * .015) / .45, 0, 1)
			var at := Vector2(lerpf(fx, mid + (i * 53 % 21 - 10) * (15.0 if boss else 9.0), e), y + 10 + i * 7 % 18 - sin(e * PI) * (90 + i * 31 % 90))
			if u > pick - .1: at = at.lerp(Vector2(hx, y - 50), smoothstep(0, 1, clampf((u - pick + .1 - i * .006) / .22, 0, 1)))
			Art.put(c, "coin", at, Vector2(2, 2))
	# 장비와 빛기둥
	var col: Color = D.RCOL[o[3]]
	if u >= die and u < on:
		var h: float = (70 + o[3] * 24) * minf(1, maxf(0, u - die - .3) * 6) * (1 - clampf((u - pick) / .2, 0, 1))
		for i in o[2].size():
			var dx: float = (i - (o[2].size() - 1) / 2.0) * (84.0 if tall else 100.0)
			var e := clampf((u - die) / .38, 0, 1)
			var at := Vector2(lerpf(fx, mid + dx, e), y - 20 - sin(e * PI) * 130 - absf(sin(u * 4 + i)) * 8 * int(e >= 1))
			if h > 1:
				for j in 3:
					var w: float = (16 + o[3] * 3) * [1.0, .6, .25][j]
					var k: Color = [col, col.lightened(.35), Color("fffbe6")][j]
					c.draw_polygon(PackedVector2Array([Vector2(mid + dx - w, y + 10), Vector2(mid + dx + w, y + 10), Vector2(mid + dx + w * .7, y - h), Vector2(mid + dx - w * .7, y - h)]), PackedColorArray([Color(k, .75), Color(k, .75), Color(k, 0), Color(k, 0)]))
				for j in 6:
					var r := fmod(t * .8 + j * .17, 1.0)
					Art.put(c, "spark", Vector2(mid + dx + sin(t * 3 + j * 2) * 24, y - r * h), Vector2.ONE * 3 * (1 - r), t * 3, Color(col.lightened(.6), 1 - r))
			if u > pick: at = at.lerp(Vector2(hx, y - 60), smoothstep(0, 1, (u - pick) / .2))
			Art.fit(c, "i_" + o[2][i][1], at, 76.0 if boss else 68.0)
	# 입은 순간의 빛
	var wear := u - on
	if wear >= 0 and boss: # 태초의 빛살
		for i in 12:
			var d := Vector2.from_angle(t * .5 + i * TAU / 12)
			var s := d.orthogonal() * 20
			var r := 230 * minf(1, wear * 5)
			c.draw_polygon(PackedVector2Array([Vector2(x, y - 62), Vector2(x, y - 62) + d * r + s, Vector2(x, y - 62) + d * r - s]), PackedColorArray([Color(1, .96, .7, .75 * minf(1, left)), Color(1, .9, .4, 0), Color(1, .9, .4, 0)]))
	Art.put(c, "shade", Vector2(x, y + 2), Vector2(4, 4), 0, Color(.15, .2, .1, .3))
	var look := Hero.outfit(gear)
	var i_ := 2 + int(t * 11) % 4 if run else 6 if swing >= 0 and swing < .4 else 7 if swing >= 0 or (boss and wear > 0 and wear < 1.1) else 9 if fmod(t, 2.9) < .13 else int(t * 2.4) % 2
	var hop := sin(clampf(wear / (.5 if boss else .3), 0, 1) * PI) * (46 if boss else 22) if wear > 0 else 0.0
	var q := Vector2(x, y - hop)
	var sq := Vector2(1 + .18 * (1 - wear / .2), 1 - .14 * (1 - wear / .2)) if wear > 0 and wear < .2 else Vector2.ONE
	Hero.doll(c, q, i_, false, look, 4.0, Color(1.9, 1.9, 1.9) if wear > 0 and wear < .1 else Color.WHITE, sq)
	var turn := -1.05 + sin(t * 3) * .05
	if swing >= 0: turn = lerpf(-1.9, 1.3, smoothstep(0, 1, swing)) * side
	elif boss and wear > 0 and left > .8: turn = -PI / 2
	Art.put(c, look.arm, q + Vector2(24, -32), Vector2(4, 4 * (side if swing >= 0 else 1.0)), turn)
	if swing >= 0: # 베는 자국
		for j in 3: c.draw_arc(q + Vector2(30, -44), 104 - j * 9, -1.5 * side + 2.6 * side * maxf(0, swing - .35), -1.5 * side + 2.8 * side * swing, 18, Color([Color.WHITE, Color("fff0b0"), (D.RCOL[ACT[n - 1][3]] as Color).lightened(.3) if n else Color("ffe070")][j], .9 * (1 - swing * .6)), 11 - j * 2)
	if wear >= 0 and wear < .5:
		var r := 70 + wear * 260
		c.draw_arc(Vector2(x, y - 60), r, 0, TAU, 40, Color(col.lightened(.4), 1 - wear * 2), 9 * (1 - wear * 2) + 1)
		for j in 10: Art.put(c, "star", Vector2(x, y - 60) + Vector2.from_angle(j * TAU / 10) * r * .9, Vector2.ONE * 1.6 * (1 - wear * 2), t * 4, col.lightened(.5))
	# 글씨
	var big: Font = Ui.LOGO
	if left > .8 and g > IN:
		var bump := 1 + .35 * (1 - clampf(wear / .3, 0, 1)) if wear >= 0 else 1.0
		say(c, big, Vector2(x, y - 178 - hop), "전투력 " + Ui.num(power), roundi(28 * bump), Color("ffe680") if wear >= 0 else Color("fffaf0"))
		if wear >= 0 and wear < 1.2: say(c, big, Vector2(hx, y - 214 - hop - wear * 26), "▲ " + Ui.num(o[5] - was), 24, Color(Color("a8f080"), minf(1, (1.2 - wear) * 3)))
	if u >= die + .3 and u < pick + .15:
		var pop := 1 + .5 * (1 - clampf((u - die - .3) / .14, 0, 1))
		say(c, big, Vector2(mid, y - (230 if not tall else 268)), D.RAR[o[3]] + "!", roundi((52 if boss else 32 + o[3] * 1.5) * pop), col.lightened(.25))
		say(c, big, Vector2(mid, y - (194 if not tall else 228)), o[4], 26, Color("fffaf0"))

static func foe(c: Control, o: Array, q: Vector2, t: float, col: Color, z: float) -> void:
	Art.put(c, "shade", q, Vector2(z, z) * (1.0 if o[0] != "cake" else 2.0), 0, Color(.15, .2, .1, .28))
	Art.put(c, "%s_%d" % [o[0], int(t * 4) % 2], q - Vector2(0, maxf(0, sin(t * 5)) * 10), Vector2(-z, z), 0, col)
static func say(c: Control, f: Font, at: Vector2, t: String, z: int, col: Color) -> void:
	if z < 34: f = Ui.BIG # 작은 글씨는 또렷한 쪽으로
	var p := at - Vector2(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x / 2, 0)
	c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 10, Color(Color("2a2440"), col.a))
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
