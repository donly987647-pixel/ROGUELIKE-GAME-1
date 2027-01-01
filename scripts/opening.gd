class_name Opening
extends Control
# 첫 화면의 행진: 용사가 흐르는 왕국을 달리며 적을 쓸어 버리고 전리품을 줍는다.
# 처음 온 사람에게는 주워 입으며 강해지는 모습을, 기록이 있으면 지금 내 용사와 펫을 그대로 보여 준다
# [적, 크기, [[부위, 그림]…], 등급, 이름, 전투력]
const ACT := [
	["jelly", 4, [["weapon", "sword1"]], 1, "딸기 막대 검", 340],
	["cookie", 4, [["armor", "armor2c"]], 2, "소다 갑옷", 1280],
	["cone", 4, [["weapon", "windblade"]], 4, "솜사탕 바람검", 5600],
	["macaron", 4, [["helm", "popcornhat"]], 5, "팝콘 통 모자", 14900],
	["donut", 4, [["armor", "a_armor"], ["cape", "a_cape"]], 7, "고대 황금 누가 갑옷", 48200],
	["cake", 4, [["helm", "o_helm"], ["weapon", "o_sword"], ["armor", "o_armor"], ["cape", "o_cape"]], 8, "태초의 장비", 999999]]
const SKY := [ # 노을, 밤, 새벽, 늦은 오후: 하늘 여섯 줄과 땅에 입히는 빛깔
	["3c4c88", "5c68a0", "8c84a8", "c49c9c", "ecb88c", "fcdca0", "fff0dc"],
	["10142e", "182046", "24305e", "344878", "4c6490", "7088a4", "8c98cc"],
	["48588c", "6878a4", "90a0b8", "b8bcc0", "dcccb4", "f4e0b8", "e8ecf4"],
	["4c80a8", "6c9cb8", "90b8c4", "b4ccc4", "d8dcbc", "f0e4b8", "fffae8"]]
const DAY := 9.0     # 하늘빛 하나가 머무는 시간
const PACE := 330.0  # 달리는 빠르기
const GROUP := ["jelly", "cookie", "cone", "macaron", "donut"]
var u: Ui
var tall := false
var mine := false    # 내 용사로 달린다
var t := 0.0
var far := 0.0       # 달려온 거리
var pace := PACE
var hx := 420.0
var look := {}
var gear := {"weapon": "sword0"}
var step_ := 0       # 몇 번째 장비까지 입었나
var power := 187.0
var power_to := 187.0
var foes := []       # {k, x, y, z, hp, boss, hit, out, v, rot}
var bits := []       # 금화와 장비 {p, v, t, it}
var dust := []       # 조각 {p, v, t, all, c, z}
var says := []       # 떠오르는 글씨 {p, t, s, z, c}
var rings := []      # {p, t, c, r}
var bolts := []      # 멀리 쏘는 무기의 탄 {p, v}
var wait := .4
var wave := 0
var cool := 0.0
var swing := 9.0
var side := 1.0
var hop := 0.0
var hop_v := 0.0
var rush := 0.0
var slow := 0.0
var flash := 0.0
var jolt := 0.0
var combo := 0
var combo_t := 0.0
var glee := 0.0      # 좋은 것을 주워 신난 시간

static func make(ui: Ui) -> Opening:
	var o := Opening.new()
	o.u = ui
	o.tall = ui.tall
	o.mine = ui.v.had
	o.look = Hero.dress(ui.v) if o.mine else Hero.outfit(o.gear)
	o.hx = 196.0 if o.tall else 560.0 if o.mine else 400.0
	o.t = 3.0 if OS.has_feature("web") else 0.0 # 웹에서는 로딩 화면의 제목이 그대로 이어진다
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return o
static func road(z: Vector2, up: bool) -> float: # 길이 놓인 높이 (web/shell.html의 로딩 화면도 같은 셈)
	return z.y / 2 + (176 * maxf(z.x / 720, z.y / 1280) if up else 152 * maxf(z.x / 1280, z.y / 720))

# ---------- 움직임 ----------
func _process(real: float) -> void:
	t += real
	slow = maxf(0, slow - real)
	var dt := minf(real, .05) * (.25 if slow > 0 else 1.0)
	act(dt)
	queue_redraw()
func far_hand() -> bool: return mine and look.get("kind", "sword") in D.FAR
func act(dt: float) -> void:
	var y := road(size, tall)
	var boss: Dictionary = {}
	for f in foes: if f.boss and not f.out: boss = f
	var edge: float = hx + (230 if far_hand() else 150) + (30 if not tall else 0)
	var held: bool = not boss.is_empty() and boss.x <= edge + 2
	rush = maxf(0, rush - dt)
	pace = move_toward(pace, 0.0 if held else 1150.0 if rush > 0 else PACE, dt * (4200 if held or rush > 0 else 1500))
	far += pace * dt
	flash = maxf(0, flash - dt * 2.5)
	jolt = maxf(0, jolt - dt * 2.2)
	glee = maxf(0, glee - dt)
	combo_t = maxf(0, combo_t - dt)
	if combo_t <= 0: combo = 0
	swing += dt
	cool -= dt
	hop_v += 2300 * dt
	hop = minf(0, hop + hop_v * dt)
	if hop >= 0: hop_v = 0
	power = lerpf(power, power_to, minf(1, dt * 7))
	# 나타나는 적
	wait -= dt * (1.0 if pace > 60 else 0.0)
	if wait <= 0 and boss.is_empty():
		wave += 1
		if wave % 6 == 0:
			foes.append({"k": "cake", "x": size.x + 190, "y": 0.0, "z": 3.0 if tall else 4.0, "hp": 11, "boss": true, "hit": 0.0, "out": false, "v": Vector2.ZERO, "rot": 0.0, "at": t})
			wait = 1.6
		else:
			var k: String = GROUP[randi() % GROUP.size()]
			var high := randf() < .25
			for i in randi_range(2, 4): foes.append({"k": k, "x": size.x + 80 + i * 92, "y": -120.0 if high else 0.0, "z": 4.0, "hp": 1, "boss": false, "hit": 0.0, "out": false, "v": Vector2.ZERO, "rot": 0.0, "at": t + i * .3})
			wait = randf_range(1.0, 1.5)
			if wave % 6 == 3: rush = .55 # 바람처럼 꿰뚫고 지나간다
	var near: Dictionary = {}
	for f in foes:
		f.hit = maxf(0, f.hit - dt)
		if f.out:
			f.v.y += 1900 * dt
			f.x += (f.v.x - pace) * dt
			f.y += f.v.y * dt
			f.rot += dt * 13
			continue
		f.x = maxf(edge, f.x - (pace + 60) * dt) if f.boss else f.x - (pace + 50) * dt
		if near.is_empty() or f.x < near.x: near = f
	foes = foes.filter(func(f): return f.x > -160 and f.y < 500 and f.x < size.x + 1200)
	# 베기
	var reach := 470.0 if far_hand() else 190.0 if not boss.is_empty() else 150.0
	if near and near.x - hx < reach and near.x < size.x + 20 and cool <= 0:
		if near.y < -50 and hop >= 0 and not far_hand():
			hop_v = -720
			hop = -1
		swing = 0
		side = -side
		cool = .13 if near.boss or rush > 0 else .17
		if far_hand(): bolts.append({"p": Vector2(hx + 50, y - 46 + hop), "to": near})
		else: strike(near, y)
	for b in bolts.duplicate():
		var to := Vector2(b.to.x, y - 50 + b.to.y)
		b.p = b.p.move_toward(to, 1700 * dt)
		if b.p.distance_to(to) < 30 or b.to.out:
			bolts.erase(b)
			if not b.to.out: strike(b.to, y)
	# 금화와 장비
	for b in bits.duplicate():
		b.t += dt
		var rest: float = .5 if b.it.is_empty() else 1.0
		if b.t < rest:
			b.v.y += 1700 * dt
			b.p += (b.v - Vector2(pace * (.0 if b.it else .35), 0)) * dt
			if b.p.y > y - 12 + b.low: b.p.y = y - 12 + b.low; b.v *= Vector2(.6, -.45)
		else:
			b.p = b.p.move_toward(Vector2(hx, y - 54 + hop), (500 + (b.t - rest) * 3600) * dt)
			if b.p.distance_to(Vector2(hx, y - 54 + hop)) < 26:
				bits.erase(b)
				if b.it: got(b.it, y)
	for l in [dust, says, rings]:
		for o in l:
			o.t += dt
			if o.has("v"):
				o.v.y += 1100 * dt
				o.p += (o.v - Vector2(pace * .5, 0)) * dt
	dust = dust.filter(func(o): return o.t < o.all)
	says = says.filter(func(o): return o.t < .8)
	rings = rings.filter(func(o): return o.t < .45)
	if pace > 200 and hop >= 0 and randf() < dt * 14: dust.append({"p": Vector2(hx - 20, y), "v": Vector2(-60, -130 * randf()), "t": 0.0, "all": .35, "c": Color("fff6dc"), "z": 9.0})
func strike(f: Dictionary, y: float) -> void:
	var at := Vector2(f.x, y - 46 * f.z / 4 * (2.2 if f.boss else 1.0) + f.y)
	f.hp -= 1
	f.hit = .09
	combo += 1
	combo_t = 1.6
	jolt = maxf(jolt, .2)
	says.append({"p": at + Vector2(randf_range(-26, 26), -44), "t": 0.0, "s": Ui.num(roundi(power_to * randf_range(.8, 1.6) * (3 if f.hp <= 0 else 1))), "z": 34 if f.hp <= 0 else 26, "c": Color("ffe34a") if f.hp <= 0 else Color.WHITE})
	for i in 6: dust.append({"p": at, "v": Vector2(randf_range(40, 420), randf_range(-420, 160)), "t": 0.0, "all": .4, "c": [Color("fff6d0"), Color("ffd24a"), Color.WHITE][i % 3], "z": 12.0})
	if f.hp > 0: return
	f.out = true
	f.v = Vector2(randf_range(620, 980) + pace, randf_range(-880, -560)) if not f.boss else Vector2(pace + 380, -900)
	rings.append({"p": at, "t": 0.0, "c": Color("fff0b0"), "r": 260.0 if f.boss else 90.0})
	for i in 26 if f.boss else 4: bits.append({"p": at, "v": Vector2(randf_range(-160, 420), randf_range(-760, -260)), "t": randf() * .1, "low": randf() * 26, "it": {}})
	if f.boss:
		slow = .5
		flash = .7
		jolt = 1
		rush = .9
		for i in 40: dust.append({"p": at, "v": Vector2.from_angle(randf() * TAU) * randf_range(200, 760), "t": 0.0, "all": .8, "c": [Color("ffe070"), Color("8cf0c8"), Color.WHITE, Color("ff9a4a")][i % 4], "z": 16.0})
	if f.boss or combo % 9 == 0: loot(at, f.boss)
func loot(at: Vector2, big: bool) -> void:
	var l := []
	if not mine: l = ACT[step_ % ACT.size()][2].map(func(k): return {"ic": k[1], "slot": k[0]})
	else:
		for i in 3 if big else 1:
			var r: int = [3, 4, 4, 5, 6, 7, 8][randi() % 7] if big else [2, 3, 3, 4][randi() % 4]
			var ids := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].r == maxi(3, r))
			var id: String = ids[randi() % ids.size()]
			l.append({"ic": id, "r": D.UNIQ[id].r, "n": D.UNIQ[id].n})
	for i in l.size():
		if not mine: l[i].merge({"r": ACT[step_ % ACT.size()][3], "n": ACT[step_ % ACT.size()][4] if i == 0 else "", "last": i == l.size() - 1})
		bits.append({"p": at, "v": Vector2((i - (l.size() - 1) / 2.0) * 190 + 60, -640), "t": 0.0, "low": 0.0, "it": l[i]})
func got(it: Dictionary, y: float) -> void: # 주웠다
	var c: Color = D.RCOL[it.r]
	rings.append({"p": Vector2(hx, y - 54 + hop), "t": 0.0, "c": c.lightened(.35), "r": 110.0 + it.r * 14})
	glee = .5
	if it.n: says.append({"p": Vector2(hx, y - 190), "t": -.5, "s": "%s! %s" % [D.RAR[it.r], it.n], "z": 30, "c": c.lightened(.3)})
	if hop >= 0:
		hop_v = -430
		hop = -1
	if mine: return
	if step_ % ACT.size() == 0 and it.slot == "weapon": gear = {} # 처음부터 다시 자란다
	gear[it.slot] = it.ic
	look = Hero.outfit(gear)
	if it.last:
		power_to = ACT[step_ % ACT.size()][5]
		step_ += 1

# ---------- 그리기 ----------
func sky_at(i: int) -> Color:
	var w := fmod(t / DAY, SKY.size())
	return Color(SKY[int(w)][i]).lerp(Color(SKY[(int(w) + 1) % SKY.size()][i]), smoothstep(.55, 1, fmod(w, 1)))
func band(n: String, top: float, rate: float, col: Color, drift := 0.0) -> void: # 옆으로 끝없이 이어지는 띠
	var tex := Ui.art(n)
	var z := tex.get_size() * 2
	var x := -fposmod(far * rate + t * drift, z.x)
	while x < size.x:
		draw_texture_rect(tex, Rect2(Vector2(floorf(x), roundf(top)), z + Vector2(1, 0)), false, col)
		x += z.x
func _draw() -> void:
	var y := road(size, tall)
	var mood := sky_at(6)
	var w := fmod(t / DAY, SKY.size())
	var night := 1 - clampf(absf(w - 2.3) * 1.6 - .5, 0, 1)
	for i in 15: # 하늘
		var k := i / 14.0 * 5
		draw_rect(Rect2(0, i * (y - 60) / 15 - 1, size.x, (y - 60) / 15 + 2), sky_at(int(k)).lerp(sky_at(mini(5, int(k) + 1)), fmod(k, 1)))
	if night > 0:
		for i in 46: draw_rect(Rect2(fposmod(i * 197.3 - far * .006, size.x), i * 83 % int(y - 200), 4 if i % 5 else 6, 4 if i % 5 else 6), Color(1, 1, .9, night * (.5 + .5 * sin(t * 3 + i * 1.7))))
		var s := fmod(t, 2.6) / .6 # 별똥별
		if s < 1: for i in 9: draw_rect(Rect2(Vector2(size.x * (.95 - .2 * (int(t / 2.6) % 3)), 40) + Vector2(-420, 210) * (s - i * .035), Vector2.ONE * (8 - i * .7)), Color(1, 1, .8, night * (1 - i / 9.0)))
	var orb := Vector2(size.x * (.84 if not tall else .82), (150 if not tall else 640) + 46 * sin(w * PI / 2)) # 해와 달
	for i in 3: draw_circle(orb, 74 - i * 14, Color(Color("fff4b0").lerp(Color("e8ecff"), night), [.18, .35, 1.0][i]))
	if night > 0: draw_circle(orb + Vector2(18, -10), 36, Color(sky_at(1), night))
	for i in 14: # 제목 뒤의 햇살
		var a := i * TAU / 14 + t * .12
		var m := Vector2(size.x / 2, 96 if not tall else 260)
		draw_polygon(PackedVector2Array([m, m + Vector2.from_angle(a - .12) * 620, m + Vector2.from_angle(a + .12) * 620]), PackedColorArray([Color(1, 1, .9, .5 - night * .3), Color(1, 1, .9, 0), Color(1, 1, .9, 0)]))
	band("run_cloud", 16, .05, Color(mood, .96), 9)
	if tall: band("run_cloud", y - 560, .08, Color(mood, .96), 14)
	var shake := Vector2(sin(t * 71), cos(t * 57)) * jolt * 9
	band("run_far", y - 286 + shake.y * .3, .14, mood)
	band("run_mid", y - 206 + shake.y * .6, .42, mood)
	band("run_road", y - 60 + shake.y, 1.0, mood)
	if rush > 0 or pace > 600: for i in 12: # 바람줄기
		var x := fposmod(i * 311.0 - far * 2.2, size.x + 400) - 200
		draw_rect(Rect2(x, y - 190 + i * 53 % 190, 190, 4), Color(1, 1, 1, .5))
	draw_set_transform(Vector2.ZERO)
	for b in bits: if b.it and b.t < 1.0: beam(b, y)
	for f in foes:
		var q := Vector2(f.x, y + f.y) + shake
		if not f.out: Art.put(self, "shade", Vector2(f.x, y + 2), Vector2(f.z, f.z) * (2.0 if f.boss else 1.0), 0, Color(.15, .2, .1, .28))
		Art.put(self, "%s_%d" % [f.k, int((t + f.at) * 5) % 2], q - Vector2(0, 0.0 if f.out else absf(sin((t + f.at) * 6)) * 12), Vector2(-f.z, f.z) * (1.06 if f.hit > 0 else 1.0), f.rot, Color(2.4, 2.4, 2.4) if f.hit > 0 else Color.WHITE)
		if f.boss and not f.out:
			var r := Rect2(f.x - 90, y - 262 * f.z / 4, 180, 16)
			draw_rect(r.grow(4), Color("2a1c38"))
			draw_rect(Rect2(r.position, Vector2(r.size.x * f.hp / 11.0, r.size.y)), Color("ff8a3c"))
	hero_(y, shake)
	for b in bolts:
		Art.fit(self, "glow", b.p, 60, Color(1, .9, .5, .8))
		Art.put(self, "star", b.p, Vector2.ONE * 3, t * 12)
	for b in bits:
		if b.it: Art.fit(self, "i_" + b.it.ic, b.p + Vector2(0, -24), 76)
		else: Art.put(self, "coin", b.p, Vector2(2.4, 2.4))
	for o in rings: draw_arc(o.p, o.r * (.3 + o.t / .45 * .9), 0, TAU, 40, Color(o.c, 1 - o.t / .45), 12 * (1 - o.t / .45) + 1)
	for o in dust: draw_rect(Rect2(o.p, Vector2.ONE * o.z * (1 - o.t / o.all)), o.c)
	for o in says: if o.t > -.5: say(self, Ui.LOGO, o.p - Vector2(0, maxf(0, o.t) * 70), o.s, o.z, Color(o.c, minf(1, (.8 - o.t) * 4)))
	if combo > 4:
		var pop := 1 + .35 * clampf((combo_t - 1.45) / .15, 0, 1)
		say(self, Ui.LOGO, Vector2(hx + (150 if tall else 170), y - 226), "%d연타!" % combo, roundi(36 * pop), Color("ffb03c") if combo < 20 else Color("7cf0d0"))
	if not mine: say(self, Ui.LOGO, Vector2(hx, y - 150 + hop), "전투력 " + Ui.num(power), 28, Color("ffe680") if power_to - power > 5 else Color("fffaf0"))
	if flash > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, .94, flash * .7))
	Ui.logo(self, t, tall, 168.0 if mine and not tall else 0.0)
func beam(b: Dictionary, y: float) -> void: # 등급 빛기둥
	var col: Color = D.RCOL[b.it.r]
	var h: float = (80 + b.it.r * 26) * clampf((b.t - .2) * 6, 0, 1) * clampf((1.0 - b.t) * 8, 0, 1)
	if h < 2: return
	for j in 3:
		var w: float = (16 + b.it.r * 3) * [1.0, .6, .25][j]
		var k: Color = [col, col.lightened(.35), Color("fffbe6")][j]
		draw_polygon(PackedVector2Array([Vector2(b.p.x - w, y + 10), Vector2(b.p.x + w, y + 10), Vector2(b.p.x + w * .7, y - h), Vector2(b.p.x - w * .7, y - h)]), PackedColorArray([Color(k, .75), Color(k, .75), Color(k, 0), Color(k, 0)]))
func hero_(y: float, shake: Vector2) -> void:
	var q := Vector2(hx, y + hop)
	Art.put(self, "shade", Vector2(hx, y + 2), Vector2(4, 4) * (1 + hop / 400), 0, Color(.15, .2, .1, .3))
	if mine and u.v.save.pet: Art.put(self, "p_%s_%d" % [u.v.save.pet, int(t * 6) % 2], Vector2(hx - (104 if tall else 124), y + 4 - absf(sin(t * 7)) * 16), Vector2(3, 3))
	var hit := swing < .16
	var i := 2 + int(t * 13) % 4 if pace > 40 and not hit else (6 if swing < .07 else 7) if hit else 7 if glee > 0 else int(t * 2.4) % 2
	if rush > 0 or pace > 500: for k in [3, 2, 1]: Hero.doll(self, q - Vector2(k * 44, 0), i, false, look, 4.0, Color(.6, .95, 1, .5 - k * .12), Vector2.ONE, false)
	if far_hand():
		Hero.armed(self, q - Vector2(8 if hit else 0, 0), i, false, look, 4.0)
		return
	var turn := lerpf(-1.9, 1.3, smoothstep(0, 1, swing / .16)) * side if hit else -PI / 2 if glee > 0 and pace < 60 else -1.05 + sin(t * 13) * .08
	var long: float = Hero.GRIP[look.get("kind", "sword")][3] if mine else 1.0
	Hero.doll(self, q, i, false, look, 4.0)
	Art.put(self, look.arm, q + Vector2(24, -32), Vector2(4, 4 * (side if hit else 1.0)) * long, turn)
	if mine and look.get("kind", "") == "dual": Art.put(self, look.arm, q + Vector2(-20, -32), Vector2(4, 4), turn + PI * .6 if not hit else -turn)
	if swing < .2:
		var e := swing / .2
		for j in 3: draw_arc(q + Vector2(30, -46), 116 - j * 10, -1.6 * side + 2.6 * side * maxf(0, e - .35), -1.6 * side + 3.0 * side * e, 20, Color([Color.WHITE, Color("fff0b0"), Color("ffe070")][j], .95 * (1 - e * .6)), 13 - j * 3)

static func say(c: Control, f: Font, at: Vector2, t: String, z: int, col: Color) -> void:
	if z < 34: f = Ui.BIG # 작은 글씨는 또렷한 쪽으로
	var p := at - Vector2(f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x / 2, 0)
	c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, 10, Color(Color("2a2440"), col.a))
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
