extends SceneTree
# 화면 캡처: xvfb-run godot --path . -s tests/shots.gd -- <폴더>
var m: Node
var n := 0
var dir := ""
var step := 0
var wait := 40
func _initialize() -> void:
	dir = OS.get_cmdline_user_args()[0]
	seed(4)
	m = load("res://scripts/main.gd").new()
	m.bot = true
	m.file = "user://test_shots.json"
	for e in ["", ".bak"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)
func snap(t: String) -> void:
	print("%s 그리기 %d 삼각형 %d" % [t, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	root.get_texture().get_image().save_png("%s/%02d_%s.png" % [dir, step, t])
func fake(n: int) -> void:
	for i in n: m.v.own(Loot.roll("boss" if i % 4 == 0 else "elite", 2, i % 3, 60, 0, m.v.rng))
func bag(n: int) -> void:
	for i in n: m.v.take(m.v.drop("elite"))
func crowd() -> void: # 예고가 겹겹이 쌓인 때
	var a: Arena = m.arena
	var p := a.hero.p
	for i in 9: a.zone({"p": p + Vector2.from_angle(i * 2.4) * (1.0 + i * .75), "r": 2.1, "t": .25 + i * .13, "dmg": 1.0, "boom": true})
	for i in 2: a.zone({"p": p + Vector2(-7 + i * 14, -3), "line": 9.5, "w": 1.8, "dir": Vector2(1 - i * 2, .4).normalized(), "t": .5 + i * .3, "dmg": 0.0})
	a.zone({"p": p + Vector2(5, 4), "line": 12.0, "w": .3, "dir": Vector2(-1, -.4).normalized(), "t": .5, "dmg": 0.0})
	a.zone({"p": p + Vector2(-4, 3), "r": 2.6, "arc": 1.7, "dir": Vector2(1, -.5).normalized(), "t": .3, "dmg": 1.0, "swing": true})
	for o in a.zones: o.all = 1.1; o.u = clampf(1 - o.t / 1.1, 0, 1)
	for i in 8: a.shot({"p": p + Vector2.from_angle(i * .8 + .3) * (3 + i * .4), "v": Vector2.from_angle(i * .8) * 7, "r": .3, "dmg": 1.0, "life": 1.4, "mesh": "orb0", "src": null})
func go(act: int, room: int, kind: String) -> void:
	m.v.run.act = act
	m.v.run.room = room
	m.v.run.kind = kind
	if kind == "shop": m.v.stock()
	m.play()
func _process(_d: float) -> bool:
	wait -= 1
	# 기다리는 동안은 그리지 않아 빨리 끝난다. --fixed-fps가 꼭 필요하다
	RenderingServer.render_loop_enabled = wait < 5
	var a: Arena = m.arena
	if a.hero and not a.paused and wait > 0:
		a.hero.hp = a.hero.st.hp
		var near: Foe = null
		for f in a.foes: if not f.gone() and (not near or f.p.distance_to(a.hero.p) < near.p.distance_to(a.hero.p)): near = f
		a.pad.hold = near != null and near.p.distance_to(a.hero.p) < 3.5
		a.pad.move = (near.p - a.hero.p).normalized() if near and not a.pad.hold else Vector2.ZERO
	if wait > 0: return false
	var v: Vault = m.v
	match step:
		40: snap("town2"); a.hero.p = Vector2(16, 6); m.hud.logo = 0; v.save.costume = "wizard"; a.hero.refresh(); wait = 20
		41: snap("town3"); m.ui.hunt(); wait = 3; step = 0
		0: snap("town"); a.hero.p = a.door("smith"); wait = 20; step = 39
		1: snap("hunt"); m.ui.codex(m.resume); wait = 3
		2:
			snap("codex")
			fake(46)
			v.own(Loot.unique("o_glove", 5, v.rng)); v.own(Loot.unique("o_armor", 5, v.rng))
			v.save.gold = 45210; v.save.mats = 238
			for i in ["choco_helm", "choco_armor", "choco_glove"]: v.own(Loot.unique(i, 9, v.rng)); v.equip(v.save.items[-1].id)
			for s in D.SLOTS.slice(0, 5): # 반지·목걸이는 비워 더 강한 것 표시를 본다
				for it in v.save.items: if it.slot == s and it.r >= 2 and Vault.power(v.stats(it)) > Vault.power(v.stats()): v.equip(it.id)
			m.ui.pick = v.save.equip.glove
			m.ui.gear(m.resume); wait = 3
		3:
			snap("gear"); step = 49; m.ui.gear(m.resume, "smith"); wait = 3
		50: snap("smith"); v.sell(v.save.items[3].id); v.sell(v.save.items[5].id); m.ui.pick = v.save.items[6].id; m.ui.gear(m.resume, "sell"); wait = 3
		51:
			snap("sell")
			for i in 20: v.store(v.save.items[i].id)
			m.ui.pick = v.save.stash[2].id; m.ui.gear(m.resume, "stash"); wait = 3
		52:
			snap("stash")
			for i in ["berry", "cat", "king", "wizard"]: v.save.costumes[i] = 1
			m.ui.suit = "king"; m.ui.wardrobe(); wait = 3
		53: snap("wear"); m.ui.unlocked(["cat", "king"]); wait = 3
		54:
			snap("unlocked"); v.save.costume = "chef"; v.begin(2); v.save.seen = true
			for i in ["honey", "chili", "donut", "twins", "sugar", "sugar", "fondue"]: v.relic(i)
			m.ui.pick = -1; m.ui.look = "twins"; m.ui.gear(m.resume); wait = 3; step = 29
		30: snap("gear2"); step = 3; m.play(); a.hero.p = Vector2(0, 2); wait = 95
		4: snap("act1"); a.hero.want.s1 = .2; a.hero.cd = [0, 0]; wait = 8
		5: snap("skill"); a.put({"it": Loot.unique("o_ring", 3, v.rng)}, a.hero.p, 3); a.put({"it": Loot.unique("windblade", 3, v.rng)}, a.hero.p, 3); a.put({"it": Loot.roll("chest", 1, 0, 0, 0, v.rng)}, a.hero.p, 3); wait = 16
		6: snap("legend"); go(0, 4, "boss"); wait = 190
		7: snap("boss1"); go(1, 3, "elite"); wait = 120
		8: snap("act2"); go(1, 4, "boss"); wait = 200
		9: snap("boss2"); go(2, 2, "fight"); wait = 130
		10: snap("act3"); go(2, 4, "boss"); wait = 210
		11: snap("boss3"); go(0, 3, "shop"); wait = 60
		12: snap("shoproom"); m.hold(m.ui.shop); wait = 4
		13: snap("shop"); m.resume(); m.ui.bot = false; m.ui.relics(["sugar", "pudding", "hole"], "elite"); wait = 75
		14: snap("relics"); m.ui.bot = true; v.run.gold = 1240; v.run.mats = 9; bag(9); m.arena.paused = false; m.on_boss(); wait = 95
		15: snap("secured"); Run.next_act(v); v.run.gold = 300; bag(4); m.arena.paused = true; m.hud.visible = false; m.ui.voyage(1, 0); wait = 105
		16: snap("voyage"); m.on_act("arrive", null); m.hud.touch = true; wait = 130
		17: snap("touch"); m.on_died(); wait = 5
		18: snap("fallen"); m.on_act("home", null); v.begin(1); v.save.seen = false; m.hud.touch = false; go(1, 2, "horde"); wait = 150
		19: snap("horde"); go(0, 2, "altar"); wait = 70
		20: snap("altarroom"); a.hero.p = Vector2(0, -a.half.y + 4.2); wait = 30
		21: snap("gates"); m.hold(m.ui.altar); wait = 45
		22: snap("altar"); a.quality(true); m.resume(); go(0, 1, "fight"); wait = 90
		23: snap("low"); m.resume(); m.ui.tab = "relic"; m.hold(func(): m.ui.codex(m.ui.paused)); wait = 5
		24: snap("codex2"); m.ui.tab = "odds"; m.ui.codex(m.ui.paused); wait = 4
		25: snap("odds"); v.save.seen = true; m.ui.clear(); go(0, 1, "fight"); wait = 80
		26: crowd(); wait = 3
		27: snap("busy0"); go(1, 1, "fight"); wait = 80
		28: crowd(); wait = 3
		29: snap("busy1"); step = 59; go(2, 1, "fight"); wait = 80
		60: crowd(); wait = 3
		61: snap("busy2"); a.hero.safe = 0; a.hero.harm(60, a.hero.p + Vector2(-3, 1)); wait = 4
		62: snap("hurt"); go(2, 4, "boss"); m.hud.intro = 2.3; wait = 48
		63: snap("intro"); v.run.kind = "event"; v.run.event = "fairy"; v.run.gold = 640; go(0, 2, "event"); wait = 60
		64: snap("eventroom"); m.hold(m.ui.event); wait = 45
		65: snap("event"); m.resume(); go(0, 1, "hold"); wait = 200
		66: snap("hold"); go(1, 1, "thief"); wait = 110
		67: snap("thief"); go(2, 1, "trap"); wait = 72
		68: snap("trap"); v.run.event = "twins"; m.hold(m.ui.event); wait = 5
		69: snap("event2"); m.resume(); v.lose(); m.town(); m.ui.clear(); a.paused = false; v.save.note = 47; v.save.cook = {"rice": 2, "hand": 1, "lunch": 1}; a.hero.p = a.door("cook"); wait = 20
		70: snap("town4"); m.ui.kitchen(); wait = 4
		71: snap("cook"); m.ui.tidy(m.resume); wait = 4
		72: snap("tidy"); m.ui.move(m.resume, "읽을 수 없는 코드입니다. 처음부터 끝까지 모두 복사했는지 확인해 주세요.", Ui.BAD); wait = 4
		73: snap("move"); m.ui.moving(Vault.blank(), m.resume); wait = 4
		74: snap("moving"); m.ui.options(m.resume); wait = 4
		75: snap("options"); v.save.note = 30; v.save.skill = {"gale": 1}; m.ui.dojo(); wait = 4
		76: snap("dojo"); m.ui.school = "bow"; m.ui.dojo(); wait = 4
		77: snap("dojo2"); m.ui.clear(); a.paused = false; a.hero.p = a.door("dojo"); wait = 20
		78: snap("town5"); v.save.cook = {}; v.begin(1); v.run.boss = [1, 1, 1]; go(0, 4, "boss"); wait = 330
		79: snap("mole"); go(1, 4, "boss"); wait = 420
		80: snap("gelato"); go(2, 4, "boss"); wait = 330
		81: snap("fondue"); go(0, 2, "fight"); wait = 60
		82: a.waves.clear(); for i in 12: a.spawn(["cup", "roll", "boba", "mochi", "wisp", "fount"][i % 6], a.hero.p + Vector2.from_angle(i * .53) * 6.5); wait = 90
		83: snap("newfoes"); a.hero.ult = 100; a.hero.want.ult = .3; wait = 40
		84: snap("ult1"); a.hero.kind = "great"; a.hero.ult = 100; a.hero.act = {}; a.hero.want.ult = .3; wait = 52
		85: snap("ult2"); a.hero.kind = "bow"; a.hero.ult = 100; a.hero.act = {}; a.hero.want.ult = .3; wait = 80
		86: snap("ult3"); a.hero.own = ["buddy", "snipe"]; a.hero.cd = [0, 0]; a.hero.act = {}; a.hero.want.s1 = .3; wait = 50
		87: snap("buddy"); m.ui.pick = -1; m.ui.gear(m.resume); wait = 4
		88: snap("gear3"); m.resume(); m.ui.clear(); m.ui.voyage(1, 0); wait = 60
		89: snap("voyage2"); quit(); return true
	step += 1
	return false
