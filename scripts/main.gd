extends Node
# 화면과 전투와 저장을 잇는다.
var v: Vault
var sfx := Sfx.new()
var arena := Arena.new()
var hud := Hud.new()
var ui := Ui.new()
var veil := ColorRect.new()
var sign_ := Control.new() # 장막이 닫힌 동안 다음에 갈 곳의 팻말
var post := []             # [그림, 이름, 빛깔]
var post_k := 0.0
var bot := false        # 시험용: 입력을 밖에서 준다
var file := ""
var fade: Tween
var fresh := false     # 막 소개를 막 보고 왔다

func _ready() -> void:
	if not file: file = Porter.desk()
	v = Vault.new(file)
	if Porter.online(): v.live = Porter.sync
	add_child(sfx)
	arena.v = v
	arena.sfx = sfx
	add_child(arena)
	var l := CanvasLayer.new()
	add_child(l)
	hud.a = arena
	hud.v = v
	hud.ui = ui
	hud.touch = DisplayServer.is_touchscreen_available()
	hud.visible = false
	l.add_child(hud)
	ui.v = v
	ui.at_home = func(): return arena.home and not arena.hero.dead
	ui.sfx = sfx
	ui.bot = bot
	l.add_child(ui)
	veil.material = ShaderMaterial.new()
	veil.material.shader = load("res://shaders/veil.gdshader")
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_child(veil)
	sign_.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sign_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sign_.draw.connect(draw_sign)
	l.add_child(sign_)
	ui.act.connect(on_act)
	hud.pause.connect(func(): hold(ui.paused))
	hud.leave.connect(func(): arena.walk_to("leave"))
	hud.bag.connect(open_bag)
	hud.relic.connect(func(id): hold(func(): ui.peek_run(id, hud.shelf()[id])))
	hud.map.connect(func(): hold(ui.guide))
	hud.visit.connect(visit)
	hud.about.connect(func(id): hold(func(): ui.coin_note(id)))
	hud.grow.connect(func(): hold(ui.sprout))
	hud.still = func(k): return KEYS.keys().any(func(x): return KEYS[x] == k and Input.is_physical_key_pressed(x)) or JOY.keys().any(func(x): return JOY[x] == k and Input.is_joy_button_pressed(0, x))
	arena.got.connect(got)
	arena.jackpot.connect(hud.wow)
	arena.showy = not bot
	arena.cleared.connect(on_clear)
	arena.falling.connect(func(): if not bot:
		var t := create_tween() # 쓰러지면 주인공만 남기고 어두워진다
		t.tween_interval(.25)
		t.tween_callback(func():
			shade(0, .72, .7)
			veil.material.set_shader_parameter("paint", Color("3a1c34"))))
	arena.died.connect(on_died)
	arena.boss_down.connect(on_boss)
	arena.merchant.connect(func(): hold(ui.shop))
	arena.wheel.connect(func(): hold(ui.wheel))
	arena.event.connect(func(): hold(ui.event))
	arena.junked.connect(hud.junk)
	arena.treat.connect(func(): reward("room", resume)) # 상자, 샘, 만남에서도 유물을 하나 고른다
	arena.taken.connect(func(k, at, c, ic, n): if not bot: hud.fly(k, at, c, ic, n))
	arena.leveled.connect(hud.level_up)
	arena.leave.connect(func():
		sfx.play("gate")
		drop(arena.EXIT))
	arena.boss_dead.connect(func(): hud.say(D.BOSS_KO[D.boss(v.run)], "냠냠! 전리품이 쏟아진다", "u_boss", Color("d8901c")))
	arena.enter.connect(func(k):
		if v.run.kind not in D.FIGHTS: v.jot(v.run.kind)
		Run.enter(v, k)
		play())
	options()
	arena.visited.connect(visit)
	get_window().size_changed.connect(turn)
	turn()
	ui.tier = v.save.last
	if bot: town()
	else: opening()

func got(it: Dictionary) -> void: # 장비를 주웠거나 샀다. 더 강하면 바로 입는다
	var n := v.wear(it)
	if n:
		arena.hero.rearm()
		arena.pet.set_up()
		if not hud.tall: arena.fx.text(arena.hero.p, "장비 교체 ▲%s" % Ui.num(n), Color("9cf0a0"), 30, 3.4)
		sfx.play("rare", 1.4)
	gifts()
	hud.toast(it, n == 0 and v.better(it, v.kit(), v.score(v.stats())), n)
func gifts() -> void: # 유물이 데려온 유물
	for id in v.extra: hud.gift(id)
	v.extra.clear()
func opening() -> void: # 첫 화면
	ui.clear()
	arena.town()
	arena.paused = true
	arena.sleep(true)
	hud.visible = false
	sfx.song("town")
	ui.intro()
	Porter.title(true)
	lift()

func turn() -> void: # 화면을 돌리면 글자 크기는 그대로 두고 배치만 바꾼다
	var w := get_window()
	var tall := w.size.y > w.size.x * 1.1
	if tall == ui.tall: return
	ui.tall = tall
	hud.tall = tall
	w.content_scale_size = Vector2i(720, 1280) if tall else Vector2i(1280, 720)
	hud.release()
	if ui.now and ui.again.is_valid(): ui.again.call_deferred()

func options() -> void:
	var o: Dictionary = v.save.opt
	sfx.on = o.sound
	sfx.tune = o.music
	arena.fx.can_shake = o.shake
	arena.fx.can_num = o.get("num", true)
	arena.quality(o.low)
	if sfx.now: sfx.song(sfx.now)

func lift() -> void: # 장막이 걷힌다
	shade(1, 0, .7)
func lift_to(ic: String, n: String, c: Color) -> void: # 팻말을 잠깐 보여 주고 걷힌다. 그동안 싸움은 시작하지 않는다
	if bot: return lift()
	shade(1, 0, .7, .34)
	post = [ic, n, c]
	post_k = 0
	arena.paused = true
	var t := create_tween()
	t.tween_method(func(k):
		post_k = k
		sign_.queue_redraw(), 0.0, 1.0, .26)
	t.tween_interval(.1)
	t.tween_callback(func(): if ui.now == "" and arena.hero and not arena.hero.dead: arena.paused = false)
	t.tween_method(func(k):
		post_k = k
		sign_.queue_redraw(), 1.0, 2.0, .2)
	t.tween_callback(func():
		post = []
		sign_.queue_redraw())
func draw_sign() -> void:
	if not post: return
	var k := Notice.ease_out(minf(1, post_k * 1.2)) if post_k <= 1 else 1 + (post_k - 1) * .5
	var al := minf(1, post_k * 4) if post_k <= 1 else 2 - post_k
	var o := sign_.size / 2 - Vector2(0, 34)
	Hud.rays(sign_, o, 250 * k, Color(1, .95, .75, .22 * al), post_k * .5, 10)
	for z in [[66, Color("1f1830")], [60, Color("fff6e0")], [52, post[2]], [44, Color("2f1f30")]]: sign_.draw_circle(o, z[0] * k, Color(z[1], al))
	Art.fit(sign_, post[0], o, 72 * k, Color(1, 1, 1, al))
	var w := Notice.wide(Ui.BIG, post[1], 40)
	var at := Vector2(o.x - w / 2, o.y + 122)
	sign_.draw_string_outline(Ui.BIG, at, post[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 40, 14, Color(Color("1f1830"), al))
	sign_.draw_string(Ui.BIG, at, post[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 40, Color(1, 1, 1, al))
func drop(s: float) -> void: shade(0, 1, s) # 장막이 내려온다
func shade(x: float, y: float, s: float, wait := 0.0) -> void:
	if fade: fade.kill()
	veil.material.set_shader_parameter("wide", get_viewport().get_visible_rect().size.aspect())
	veil.material.set_shader_parameter("k", x)
	var mid := Vector2(.5, .5) # 구멍은 주인공에게서 닫히고 주인공에게서 열린다
	if hud.visible and arena.hero: mid = (arena.to_screen(arena.hero.p, .8) / get_viewport().get_visible_rect().size).clamp(Vector2(.1, .1), Vector2(.9, .9))
	veil.material.set_shader_parameter("mid", mid)
	veil.material.set_shader_parameter("paint", Color("2e4a48") if not v.run else [Color("3c6448"), Color("4c7090"), Color("6c3830"), Color("5c5c98"), Color("2a2858")][D.land(v.run)])
	fade = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if x > y else Tween.EASE_IN)
	if wait: fade.tween_interval(wait)
	fade.tween_method(func(k): veil.material.set_shader_parameter("k", k), x, y, s)
func pass_by(f: Callable) -> void: # 장막을 내리고, 바꾸고, 걷는다
	if bot: return f.call()
	Porter.title(false)
	drop(.4)
	ui.guard()
	fade.tween_callback(f)

func travel(from: int) -> void: # 막과 막 사이: 다음 땅의 풍경과 여정
	if bot: return play()
	pass_by(func():
		hud.visible = false
		sfx.song(D.here(v.run).song)
		ui.voyage(v.run.act, from)
		lift())

func town() -> void:
	ui.clear()
	hud.visible = true
	hud.release()
	arena.sleep(false)
	arena.town()
	arena.paused = false
	sfx.song("town")
	lift()
	greet()
func greet() -> void: # 마을에 들어서면 알려 줄 것
	if v.run: return hold(ui.unfinished)
	var l := v.news()
	if l.is_empty(): return
	sfx.play("unique")
	hold(func(): ui.unlocked(l))
func visit(id: String) -> void: # 마을 건물에 들어간다
	ui.sway = 1
	sfx.play("gate" if id == "gate" else "tap")
	hold(func(): enter(id))
func enter(id: String) -> void:
	match id:
		"gate": ui.hunt()
		"wear":
			Hall.suit = ""
			Hall.from = resume
			Hall.open(ui)
		"codex": ui.codex(resume)
		"gacha": ui.gacha(resume)
		"pet":
			ui.pal = ""
			ui.gear(resume, "pet")
		"dojo":
			if v.points() > 0: ui.desk = "level"
			ui.dojo()
		"sell": ui.shop(resume)
		"town": resume()
		_: ui.gear(resume, id)

func play() -> void:
	ui.clear()
	hud.visible = true
	hud.release()
	hud.blag = 1
	arena.start()
	arena.frame()
	if not bot: arena.into = .34
	arena.paused = false
	sfx.song("night" if v.run.secret else "boss" if v.run.kind == "boss" and v.run.phase != "camp" else D.here(v.run).song)
	if v.run.phase == "camp" or v.run.kind == "boss": lift()
	else: lift_to(Arena.SIGN[v.run.kind], D.ROOM_KO[v.run.kind], hud.ROOM_C.get(v.run.kind, Color("2aa09a")))
	if v.run.phase == "camp":
		arena.paused = true
		ui.secured({"gold": v.run.wong, "xp": 0, "items": v.run.won.map(func(i): return v.find(i)).filter(func(i): return not i.is_empty()), "melted": 0, "boss": D.boss(v.run)}, v.run.act, false)
	elif v.run.kind == "boss": hud.intro = 2.3
	elif v.run.kind == "horde": hud.say("간식 소굴", "둥지 셋이 적을 쏟아 낸다. 둥지부터 부숴라", "u_horde", hud.ROOM_C.horde)
	elif v.run.kind == "hold": hud.say("버텨라!", "%d초만 살아남으면 된다" % D.HOLD, "u_hold", hud.ROOM_C.hold)
	elif v.run.kind == "thief": hud.say("황금 도둑이다!", "도망치기 전에 잡아라", "u_thief", hud.ROOM_C.thief)
	elif v.run.kind == "trap": hud.say("사탕 볼링장", "굴러오는 사탕을 피하고, 적을 치이게 하라", "u_trap", hud.ROOM_C.trap)
	elif v.run.kind == "quarry": hud.say("강화석 광산", "반짝이는 바위를 쳐서 깨라", "u_quarry", hud.ROOM_C.quarry)
	elif v.run.kind == "dark": hud.say("깜깜한 창고", "가까운 곳만 보인다. 빨간 눈을 조심하라", "u_dark", hud.ROOM_C.dark)
	elif v.run.kind == "rush": hud.say("빨리 먹기 대회", "%d초 안에 %d마리! 해내면 보물과 좋은 유물" % [D.RUSH, D.RUSH_N], "u_rush", hud.ROOM_C.rush)
	elif v.run.room == 0 and not fresh: hud.say("%s  %s" % [D.where(v.run), D.here(v.run).n], "난이도 %d" % v.run.tier, "u_map")
	hud.card = 9.0 # 방 이름은 장막 위의 팻말이 알려 준다
	fresh = false
	if v.run.lunch and v.run.phase != "camp": # 모험 도시락
		var good: bool = v.run.lunch > 1
		v.run.lunch = 0
		reward("elite" if good else "room", resume)

func hold(f: Callable) -> void:
	if arena.paused or arena.hero.dead: return
	arena.paused = true
	hud.release()
	f.call()
func open_bag() -> void:
	if arena.home: ui.sway = 1
	hold(func(): ui.gear(resume, "bag"))
func resume() -> void:
	ui.clear()
	arena.hero.refresh()
	arena.paused = false
	if arena.home: greet()

func on_clear() -> void:
	var n := v.jot(v.run.kind)
	v.count("room_" + v.run.kind)
	Quirk.cleared(arena)
	if not hud.tall: arena.fx.text(arena.hero.p, "경험 +%d" % n, Color("a8e0ff"), 24, 3.0)
	var go := func():
		resume()
		arena.open_gates()
	if v.run.kind == "event":
		v.run.event = ""
		if not arena.prize: return reward("room", go)
	if v.train(D.PET_ROOM): arena.grow()
	if v.run.kind in D.GOOD_ROOMS and not v.run.good: # 숨은 보스로 가는 실마리
		v.run.good = 1
		hud.bump.moon = 1.0
		arena.fx.text(arena.hero.p, "달빛이 어렸다", Color("c8c0ff"), 28, 4.2)
		sfx.play("relic", 1.4)
	reward("elite" if v.run.kind in D.GOOD_ROOMS or arena.prize else "room", go)
func choose(i: int) -> void: # 수상한 만남에서 고른 것
	var o: Array = D.EVENT[v.run.event].o[i]
	if arena.thing_used or not v.can(o): return
	var purse: int = v.run.gold
	v.cost(o)
	arena.thing_used = true
	resume()
	var h := arena.hero
	var got: Dictionary = o[3]
	if got.has("flip"):
		if v.rng.randf() < .5: got = {"item": "chest"}
		else:
			shout("장난이었다!", Color("ff8a6a"))
			return arena.duel(1, false)
	if got.has("duel"): return arena.duel(got.duel, true)
	v.run.event = ""
	if o[2].has("swap"):
		var l := v.swap()
		if l:
			hud.bump[l[1]] = 1.0
			hud.gift(l[1])
			awake(v.combos().filter(func(k): return l[1] in D.COMBO[k].r))
			shout("%s → %s" % [D.RELIC[l[0]].n, D.RELIC[l[1]].n], Color("d8b0ff"))
	gain(got, purse - int(v.run.gold))
	arena.owe = 1.3 # 무엇을 골랐든 유물 하나는 덤으로
func shout(t: String, c: Color) -> void: # 주인공 머리 위에 크게
	var p := arena.hero.p
	arena.fx.text(p, t, c, 36, 2.8)
	arena.fx.ring(p, 4, c, .5)
	arena.fx.candy(p, 20, 8)
	sfx.play("relic")
func gain(got: Dictionary, paid: int) -> void: # 만남과 돌림판이 주는 것. paid는 건 골드
	var h := arena.hero
	if got.has("duel"): return arena.duel(got.duel, true)
	if got.has("wish"): got = [{"heal": .5}, {"xp": 300}, {"stone": 50}][v.rng.randi() % 3]
	if got.has("coin"):
		if v.rng.randf() < .5:
			v.run.gold += paid * 2
			shout("앞면! +%s G" % Ui.num(paid * 2), Color("ffe070"))
		else:
			shout("뒷면…", Color("b8c0d8"))
			sfx.play("fall")
	if got.has("gold"):
		var g := roundi(got.gold * D.rich(v.run))
		for i in 8: arena.put({"gold": maxi(1, g / 8)}, Vector2(0, .5), 4)
		sfx.play("coin")
	if got.has("stone"):
		arena.pebbles(got.stone, Vector2(0, .5), 3)
		sfx.play("rare")
	if got.has("again"):
		v.run.again += got.again
		shout("유물 다시 뽑기 +%d번" % got.again, Color("c8a8ff"))
	if got.has("egg"):
		if v.rng.randf() < got.egg:
			v.save.egg += 1
			shout("알을 얻었다!", Color("9cf0a0"))
			sfx.play("unique")
		else: shout("알은 깨어나지 못했다…", Color("b8c0d8"))
	if got.has("item"):
		arena.put({"it": v.drop(got.item)}, Vector2(0, .5), 3)
		arena.fx.candy(Vector2(0, -.5), 30, 9)
		sfx.play("rare")
	if got.has("mod"):
		v.bless(got.mod)
		shout("몸이 달라졌다!", Color("ffd080"))
	if got.has("heal"):
		v.run.hp = h.hp
		h.heal(h.st.hp * got.heal)
		v.run.hp = h.hp
		shout("생명력 회복", Color("ff9aa4"))
	if got.has("xp"):
		v.learn(got.xp)
		shout("경험 +%d" % got.xp, Color("a8e0ff"))
	h.refresh()
	if got.has("relic"): reward(got.relic, resume if not got.has("twice") else func(): reward(got.relic, resume))
func awake(l: Array) -> void: # 유물 조합이 깨어났다
	if l.is_empty(): return
	for k in l: for id in D.COMBO[k].r: hud.bump[id] = 1.0
	hud.say(D.COMBO[l[0]].n, "유물 시너지! " + D.COMBO[l[0]].d, "u_relic", Color("8a4ad8"))
	sfx.play("legend", 1.2)
	if arena.hero:
		arena.fx.ring(arena.hero.p, 6, Color("ff90c8"), .6)
		arena.fx.candy(arena.hero.p, 40, 12)
var after := Callable()
var chest := ""        # 열어 둔 유물 상자의 종류
func reward(src: String, then: Callable) -> void: # 유물 상자를 연다
	var l := v.relic_choices(src)
	if l.is_empty(): return then.call()
	after = then
	chest = src
	arena.paused = true
	hud.release()
	sfx.play("chest")
	ui.taste = ""
	ui.relics(l, src)

func on_boss() -> void:
	arena.sweep()
	arena.paused = true
	hud.release()
	var a: int = v.run.act
	ui.land_ = D.land(v.run)
	v.jot("boss")
	if v.run.secret: v.moon_gift()
	var xp := int(v.run.get("xp", 0))
	var got := v.secure()
	got.xp = xp
	var up := false
	if v.run.secret: v.leave()
	elif a == 2:
		up = v.win()
		ui.tier = v.save.tier
		if v.moonlit(): # 달빛 조각을 다 모았다: 떠나기 전에 문이 하나 더 있다
			v.run.phase = "camp"
			v.run.done = true
			v.checkpoint()
		else: v.leave()
	else:
		v.run.phase = "camp"
		v.checkpoint()
	hud.visible = false
	sfx.play("secure")
	ui.secured(got, a, up)

func on_died() -> void:
	arena.paused = true
	hud.visible = false
	v.count("falls")
	var sum := tally_()
	ui.fallen(v.lose(), sum)
	if not bot: shade(.72, 0, .5)
func tally_() -> Dictionary: # 끝난 모험을 한눈에 보여 줄 숫자들. 정산하기 전에 적어 둔다
	return {"tier": v.run.tier, "act": v.run.act, "land": D.land(v.run), "secret": v.run.secret, "where": D.where(v.run), "kills": v.run.kills, "time": v.run.time, "won": v.run.won, "wong": v.run.wong, "by": arena.hero.last if arena.hero else ["", "", 0], "xp": int(v.run.get("xp", 0)), "level": v.save.level}

func on_act(id: String, arg) -> void:
	match id:
		"begin":
			v.begin(arg)
			fresh = true
			travel(-1)
		"enter": pass_by(town)
		"peek": # 유물 쪽지가 떠 있을 때 다른 곳을 눌렀다
			for k in hud.shelf(): if hud.shelf()[k].grow(2).has_point(arg): return ui.peek_run(k, hud.shelf()[k])
			resume()
		"fresh":
			v.fresh()
			ui.tier = v.save.last
			pass_by(func():
				ui.tale(func(): pass_by(town))
				lift())
		"swap":
			v.undo()
			options()
			ui.tier = v.save.last
			ui.intro()
		"title": pass_by(opening)
		"go":
			sfx.play("gate" if arg == "gate" else "tap")
			ui.sway = signi(Dock.TABS.find(arg) - Dock.TABS.find(Dock.lit(ui)))
			if arg == "town": return resume()
			ui.now = ""
			enter(arg)
		"resume": pass_by(play)
		"arrive": pass_by(play)
		"retry": # 쓰러진 난이도에 곧바로 다시
			v.begin(arg)
			fresh = true
			travel(-1)
		"quit":
			var sum := tally_()
			sum.quit = true
			arena.paused = true
			hud.visible = false
			ui.fallen(v.lose(), sum)
		"moon": # 달빛 문
			sfx.play("gate", .7)
			reward("boss", func():
				v.into_night()
				fresh = true
				travel(2))
		"hatched":
			arena.hero.refresh()
			arena.pet.set_up()
		"ending":
			if v.run: v.leave()
			sfx.play("secure")
			if v.feast.is_empty(): return pass_by(town) # 앱을 껐다 켰으면 잔치는 지나갔다
			pass_by(func():
				ui.ending()
				lift())
		"home":
			if v.run: v.leave()
			pass_by(town)
		"next":
			reward("boss", func():
				Run.next_act(v)
				fresh = true
				travel(v.run.act - 1))
		"relic":
			sfx.play("relic")
			var woke := v.relic(arg)
			hud.bump[arg] = 1.0
			arena.hero.refresh()
			after.call()
			gifts()
			awake(woke)
		"again": # 까다로운 입맛: 유물 다시 뽑기
			if v.run.again <= 0: return
			v.run.again -= 1
			sfx.play("chest")
			ui.now = ""
			ui.taste = ""
			ui.relics(v.relic_choices(chest), chest)
		"choose": choose(arg)
		"pass": # 만남을 그냥 지나친다. 그래도 유물은 하나 고른다
			arena.thing_used = true
			arena.owe = .5
			v.run.event = ""
			resume()
		"moved": # 저장을 바꿨다
			options()
			ui.tier = v.save.last
			town()
		"wear":
			gifts()
			arena.hero.refresh()
			arena.pet.set_up()
		"bought": got(arg)
		"spun": # 돌림판이 멈췄다
			arena.thing_used = true
			arena.owed = false
			resume()
			gain(D.WHEEL[arg][4], 0)
		"close": resume()
		"yard": # 연습장으로 걸어간다
			resume()
			arena.walk_to("yard")
		"opt": options()

var slow_t := 0.0
func watch(dt: float) -> void: # 계속 느리면 한 번만 화질을 낮춰 준다
	if v.save.opt.low or v.save.opt.get("tried", false): return
	slow_t = maxf(0, slow_t + (dt if dt > 1 / 32.0 else -dt * 2))
	if slow_t < 5: return
	v.save.opt.low = true
	v.save.opt.tried = true
	v.write()
	options()

func _process(dt: float) -> void:
	if bot or arena.paused or not arena.hero: return
	watch(dt)
	var m := Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT)),
		float(Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN)) - float(Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP)))
	var j := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if j.length() > .3 and not m: m = j # 게임패드 왼쪽 스틱
	arena.touch = hud.touch
	arena.pad.move = m.normalized() if m else hud.move()
	if arena.home and not arena.yard: return
	arena.pad.hand = Input.is_physical_key_pressed(KEY_J) or Input.is_joy_button_pressed(0, JOY_BUTTON_X) or "atk" in hud.held.values() or (not hud.touch and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	arena.pad.hold = arena.pad.hand or (v.save.opt.auto and arena.hero.eager())
	if arena.pad.mouse:
		arena.pad.aim = arena.to_ground(get_viewport().get_mouse_position()) + Vector2(0, .5) - arena.hero.p

const KEYS := {KEY_SPACE: "dash", KEY_SHIFT: "dash", KEY_J: "atk", KEY_K: "s1", KEY_Q: "s1", KEY_L: "s2", KEY_E: "s2", KEY_I: "ult", KEY_R: "ult"}
const JOY := {JOY_BUTTON_A: "dash", JOY_BUTTON_X: "atk", JOY_BUTTON_Y: "s1", JOY_BUTTON_B: "s2", JOY_BUTTON_RIGHT_SHOULDER: "ult", JOY_BUTTON_LEFT_SHOULDER: "dash"}
func _input(e: InputEvent) -> void: # 마지막에 만진 것으로 조작 안내를 바꾼다
	var joy := e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf(e.axis_value) > .5)
	if joy:
		arena.pad.joy = true
		arena.pad.mouse = false
		hud.touch = false
		ui.set_pad(true)
		if e is InputEventJoypadButton and e.pressed and e.button_index == JOY_BUTTON_A and arena.paused: # 고른 단추 누르기
			get_viewport().set_input_as_handled()
			var b := get_viewport().gui_get_focus_owner()
			if b is Button and not b.disabled and not ui.shut: b.pressed.emit()
	elif e is InputEventKey or e is InputEventMouseButton or e is InputEventScreenTouch or (e is InputEventMouseMotion and e.relative.length() > 3):
		arena.pad.joy = false
		ui.set_pad(false)
func joy(b: int) -> void:
	if arena.paused:
		var d: Dock = ui.find_child("dock", false, false)
		if d and b in [JOY_BUTTON_LEFT_SHOULDER, JOY_BUTTON_RIGHT_SHOULDER]: return d.step(1 if b == JOY_BUTTON_RIGHT_SHOULDER else -1)
		if b == JOY_BUTTON_B or arena.home and b == JOY_BUTTON_BACK or (b in [JOY_BUTTON_START, JOY_BUTTON_BACK] and ui.now in ["paused", "gear"]): ui.cancel()
	elif b == JOY_BUTTON_START: hold(ui.paused)
	elif b == JOY_BUTTON_BACK: open_bag()
	elif arena.home and b == JOY_BUTTON_Y: hold(ui.guide)
	elif b == JOY_BUTTON_DPAD_UP and hud.bubble(): hold(ui.sprout)
	elif b == JOY_BUTTON_LEFT_STICK and hud.auto_at().size: hud.flip_auto()
	elif JOY.has(b): hud.press(JOY[b])
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventJoypadButton and e.pressed: joy(e.button_index)
	if e is InputEventMouseButton and e.pressed and e.device != InputEvent.DEVICE_ID_EMULATION and not arena.paused:
		if arena.home and not arena.yard:
			if e.button_index == MOUSE_BUTTON_LEFT: arena.poke(get_viewport().get_mouse_position())
			return
		arena.pad.mouse = true
		if e.button_index == MOUSE_BUTTON_LEFT: hud.press("atk")
		elif e.button_index == MOUSE_BUTTON_RIGHT: hud.press("s1")
	if not (e is InputEventKey) or not e.pressed or e.echo: return
	var k: int = e.physical_keycode
	if arena.paused:
		if ui.now == "relics" and not ui.shut and k in [KEY_ENTER, KEY_KP_ENTER]:
			if ui.taste: ui.act.emit("relic", ui.taste)
		elif ui.now == "relics" and not ui.shut and k >= KEY_1 and k <= KEY_4:
			var l := ui.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("card"))
			if k - KEY_1 < l.size() and not l[k - KEY_1].disabled: l[k - KEY_1].pressed.emit()
		elif arena.home and k in [KEY_ESCAPE, KEY_TAB]: ui.cancel()
		elif k in [KEY_ESCAPE, KEY_TAB] and hud.visible and ui.now in ["paused", "gear", "shop", "wheel", "event", "peek", "sprout"] and not ui.busy: resume()
		return
	if k in [KEY_J, KEY_K, KEY_L, KEY_I]: arena.pad.mouse = false # 자판만 쓰면 자동 조준
	if arena.home and k in [KEY_ENTER, KEY_KP_ENTER, KEY_F]: return arena.use()
	if arena.home and k >= KEY_0 and k <= KEY_9: return visit(Arena.PLACES.keys()[(k - KEY_0 + 9) % 10]) # 숫자로 바로 가기
	if k == KEY_T and hud.bubble(): return hold(ui.sprout)
	if k == KEY_V and hud.auto_at().size: return hud.flip_auto()
	if KEYS.has(k):
		hud.touch = false
		hud.press(KEYS[k])
	elif k in [KEY_ESCAPE, KEY_P]: hold(ui.paused)
	elif k in [KEY_TAB, KEY_B]: open_bag()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not bot and hud.visible and not arena.home: hold(ui.paused)
