extends SceneTree
# 고유 효과 24개가 전투에서 실제로 일어나는지 본다: godot --headless --fixed-fps 60 --path . -s tests/effects.gd
var m: Node
var bad := 0
var done := 0         # 끝까지 돈 묶음. 도중에 오류로 끊기면 모자란다
var part := ""         # 나눠서 함께 돌린다: 뒤에 -- base / new / boss / room, 없으면 전부
var n := 0
func ok(c: bool, t: String) -> void:
	print(("  통과 " if c else "  실패 ") + t)
	if not c: bad += 1
func _initialize() -> void:
	seed(3)
	m = load("res://scripts/main.gd").new()
	m.bot = true
	Plan.force = "hall" # 자리를 숫자로 적은 시험이라 네모난 방에서 한다
	part = (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]
	m.file = "user://test_fx%s.json" % part
	for e in ["", ".bak"]: if FileAccess.file_exists(m.file + e): DirAccess.remove_absolute(m.file + e)
	root.add_child(m)

var a: Arena
var h: Hero
func still() -> void: # 공격은 몸을 움직이지도, 걸음을 늦추지도 않는다. 맞혀서 화면이 멎는 찰나에도
	for k in D.WEAPON:
		stage("", [Vector2(2.2, 0)])
		a.pots.clear(); a.goo.clear()
		a.paused = false; a.hush = 0; a.stop = 0
		h.kind = k; m.v.run.arm = k
		a.foes[0].hp = 1e12; a.foes[0].top = 1e12
		a.pad.move = Vector2.ZERO
		h.own = D.SKILL.keys().filter(func(s): return D.SKILL[s].k == k).slice(0, 2)
		var at := h.p
		var n: int = h.blows
		for i in 90:
			h.want.atk = .3
			h.safe = 1.0
			a._process(1 / 60.0)
		ok(h.blows - n >= 3 and h.p.distance_to(at) < .02, "%s: 서서 때리면 제자리 (%d번, %.2f)" % [k, h.blows - n, h.p.distance_to(at)])
		for walk_ in [Vector2(0, 1), Vector2(-1, 0)]:
			h.act = {}; h.slip = Vector2.ZERO; h.p = Vector2.ZERO; a.stop = 0; a.slowmo = 0
			a.foes[0].p = Vector2(1.6, 0)
			at = h.p; n = h.blows
			a.pad.move = walk_
			for i in 30:
				h.want.atk = .3
				h.safe = 1.0
				a._process(1 / 60.0)
			a.pad.move = Vector2.ZERO
			var far_ := (h.p - at).dot(walk_)
			ok(h.blows > n and absf(far_ - 6.6 * (1.0 + h.st.mspd / 100.0) * .5) < .25, "%s: 때리며 걸어도 빠르기 그대로 (%.2f칸)" % [k, far_])
	for s in ["fan", "snipe", "roller"]:
		stage("", [Vector2(3, 0)]); a.pots.clear(); a.goo.clear(); h.kind = D.SKILL[s].k; m.v.run.arm = h.kind; h.own = [s, s]; h.cd = [0.0, 0.0]; h.safe = 9
		var at := h.p; h.want.s1 = .2; run(.7)
		ok(h.cd[0] > 0 and h.p.distance_to(at) < .02, "%s: 쏘아도 뒤로 밀리지 않는다" % D.SKILL[s].n)
func stage(id: String, foes: Array, crit := 0) -> void: # 이 장비만 끼고 허수아비를 세운다
	var v: Vault = m.v
	if v.run: v.leave()
	v.save.equip = {}
	v.save.gold = 0
	var u: Dictionary = D.UNIQ.get(id, {})
	if u:
		var it := Loot.unique(id, v.rng)
		it.aff = []
		v.own(it)
		v.save.equip[it.slot] = it.id
	v.save.opt.wear = false # 주운 장비가 시험을 흐리지 않게
	Toys.force = ["none"]
	v.begin(1)
	m.play()
	a = m.arena
	a.set_process(false)
	a.live = false
	a.waves.clear()
	h = a.hero
	h.p = Vector2.ZERO
	a.rocks.clear()
	h.face = Vector2(0, 1)
	h.st.crit = crit
	for q in foes:
		var f := a.spawn("donut", q)
		f.born = 0
		f.top = 1e6
		f.hp = 1e6
		f.stun = 99
func run(t: float) -> void:
	for i in int(t * 60):
		for f in a.foes: f.stun = maxf(f.stun, .5)
		a.step(1 / 60.0)
func lost(i := 0) -> float: return 1e6 - a.foes[i].hp
func swing3() -> void: # 연타 한 바퀴
	for i in 3:
		h.want.atk = .3
		run(.6)

func _process(_d: float) -> bool:
	n += 1
	if n == 3: go()
	if n > 2000:
		print("결과: 실패 (도중에 멈춤)")
		quit(1)
	return false
func go() -> void: # 화면을 기다리는 시험이 있어도 끝까지 돈다
	if part in ["", "base"]: await base()
	if part in ["", "base", "rule"]: rules()
	if part in ["", "new"]: fresh()
	if part in ["", "boss"]: bosses([0, 1, 2])
	for i in 5: if part == "boss%d" % i: bosses([i])
	if part in ["", "sky"]: bosses([D.SKY, D.NIGHT])
	if part in ["", "pet"]: pets()
	if part in ["", "room"]: rooms()
	ok(done == (1 if part else 7) + int(part == "base"), "묶음을 끝까지 돌았다 (%d)" % done)
	print("결과: ", "모두 통과" if bad == 0 else "실패 %d" % bad)
	quit(bad)
func base() -> void:
	var F := Vector2(0, 2.4)
	stage("stormboots", [Vector2(0, 1.2)]); h.face = Vector2(0, -1); h.want.dash = .2; run(.4); ok(lost() > 0, "따끔따끔 장화: 대시 자리에 번개")
	stage("tribow", [Vector2(0, 5)], 100); h.want.atk = .3; run(.05); run(.5); var c := a.hits; ok(lost() > h.st.atk * 1.5 * 1.3, "세 갈래 프레첼: 치명타 추가 화살")
	stage("bloodhelm", []); var r0 := h.rate(); h.hp = h.st.hp * .1; ok(h.rate() > r0 + .5, "매운 고추 모자: 빈사일 때 빨라짐")
	stage("stormring", [F, F + Vector2(5, 0)]); for i in 5: a.hurt(a.foes[0], .1, {"main": true})
	ok(lost(1) > 0, "별사탕 폭풍: 떨어진 적에게 번개")
	var avg := func(id: String) -> float:
		stage(id, [F])
		a.foes[0].boss = true
		h.st.atk = 100
		for i in 200: a.hurt(a.foes[0], 1.0, {"sec": true})
		return lost() / 200
	var base: float = avg.call("")
	ok(absf(avg.call("hunterneck") / base - 1.35) < .05, "왕사탕 메달: 보스 피해 +35%")
	stage("mirror", [F]); h.harm(10, F); ok(lost() > 0, "설탕유리 갑옷: 맞으면 충격파")
	stage("emberhand", [F]); a.hurt(a.foes[0], .1, {"main": true}); var w := lost(); run(1.2); ok(lost() > w, "크렘브륄레 장갑: 불탐")
	stage("windblade", [Vector2(0, 7)]); h.face = Vector2(0, 1); swing3(); run(.6); ok(lost() > 0, "솜사탕 바람검: 멀리 검기")
	stage("earthrend", [Vector2(0, 8.5)]); swing3(); run(.6); ok(lost() > 0, "거인의 밀대: 앞쪽 폭발")
	stage("reaper", [F, Vector2(4, 3)]); a.foes[0].hp = 1; a.hurt(a.foes[0], 1); run(1.5); ok(lost(0) > 0, "케이크 대왕의 포크: 유령이 추적")
	stage("deadring", [F]); h.hp = 50; a.foes[0].hp = 1; a.hurt(a.foes[0], 1); ok(h.hp > 50, "체리 쌍둥이 반지: 처치 회복")
	stage("gravemail", []); h.harm(1e6, F); var alive := not h.dead; h.safe = 0; h.harm(1e6, F); ok(alive and h.dead, "생일 케이크 예복: 한 번만 부활")
	stage("frostblade", [F]); a.hurt(a.foes[0], .1, {"main": true}); var sl := a.foes[0].slow > 0; for i in 5: a.hurt(a.foes[0], .1, {"main": true})
	ok(sl and a.foes[0].frozen > 0, "소다 얼음검: 느려지고 얼어붙음")
	stage("glacier", []); ok(h.max_charges() == 3, "빙판 스케이트: 대시 3회")
	stage("everfrost", [Vector2(-3, 0)]); h.want.s1 = .2; run(.05); ok(a.foes[0].frozen > 0, "눈꽃 빙수 목걸이: 스킬이 얼림")
	stage("abyssbow", [Vector2(5, 5)]); a.pad.mouse = true; a.pad.aim = Vector2(0, 5); h.want.atk = .3; run(1.0); a.pad.mouse = false; ok(lost() > 0, "용의 눈 초코활: 빗나간 화살이 휨")
	stage("", [F]); a.hurt(a.foes[0], 1, {"main": true}); var u0 := h.ult; stage("lordhand", [F]); a.hurt(a.foes[0], 1, {"main": true}); ok(is_equal_approx(h.ult, u0 * 1.6), "용암 초코 장갑: 궁극기 충전 +60%")
	stage("abysscrown", [F, F + Vector2(1.9, 0)], 100); a.hurt(a.foes[0], 1, {"main": true}); ok(lost(1) > 0, "초코 드래곤 왕관: 치명타 폭발")
	stage("midas", [F]); h.st.atk = 100; a.hurt(a.foes[0], 1, {"sec": true}); w = lost(); m.v.run.gold = 100000; a.hurt(a.foes[0], 1, {"sec": true}); ok(lost() - w > w * 1.2, "금화 초콜릿 반지: 골드만큼 피해")
	stage("", []); var p0: int = m.v.ware_cost({"k": "stone", "n": 1}); stage("haggle", []); ok(absf(m.v.ware_cost({"k": "stone", "n": 1}) / float(p0) - .7) < .02, "단골손님 조끼: 30% 할인")
	stage("gambler", [F]); h.st.atk = 100; var lo := 1e9; var hi := 0.0
	for i in 200:
		w = lost(); a.hurt(a.foes[0], 1, {"sec": true}); lo = minf(lo, lost() - w); hi = maxf(hi, lost() - w)
	ok(lo < 70 and hi > 200, "초코 주사위 목걸이: %d~%d" % [lo, hi])
	stage("doom", [F]); h.cd = [5.0, 5.0]; a.foes[0].hp = 1; a.hurt(a.foes[0], 1); ok(h.cd[0] == 4.0, "대왕 뿅망치: 처치마다 재사용 -1초")
	stage("shard", [F]); h.start_dash(Vector2.UP); h.harm(10, F); ok(a.slow_foes > 1, "모래시계 반지: 회피하면 적이 느려짐")
	stage("phoenix", [Vector2(2, 0)]); run(1.0); ok(lost() > 0, "불닭 갑옷: 가까운 적을 태움")
	stage("shard", []); h.harm(1, F); h.safe = .3; h.harm(1, F); ok(a.slow_foes <= 0, "모래시계 반지: 맞은 뒤 무적에는 발동하지 않음")
	print("유물 효과")
	var with := func(id: String, foes: Array, crit := 0): # 유물 하나만 가지고 다시 선다
		stage("", foes, crit)
		m.v.relic(id)
		h.refresh()
		h.st.crit = crit
	with.call("donut", [Vector2(2, 0), Vector2(-2, 0)]); run(3.0); ok(lost() + lost(1) > 0, "꼬마 도넛들: 돌면서 때림")
	with.call("shield", []); run(.1); h.harm(10, F); var h1 := h.hp; h.safe = 0; h.harm(10, F); ok(h1 == h.st.hp and h.hp < h.st.hp, "마카롱 방패: 한 번만 막음")
	with.call("rainbow", [Vector2(0, 7)]); h.face = Vector2(0, -1); swing3(); run(1.5); ok(lost() > 0, "무지개 왕사탕: 사탕이 쫓아감")
	with.call("knife", [F]); a.foes[0].hp = 2e5; a.hurt(a.foes[0], .1, {"main": true}); ok(a.foes.is_empty() or a.foes[0].dead, "전설의 빵칼: 생명력 25% 아래 즉시 처치")
	with.call("tart", [F]); h.st.atk = 100; a.hurt(a.foes[0], 1, {"sec": true}); w = lost(); h.hp = h.st.hp * .3; a.hurt(a.foes[0], 1, {"sec": true}); ok(lost() - w > w * 1.6, "불사조 타르트: 위험할 때 2배")
	with.call("twins", [Vector2(1.5, 0)]); h.face = Vector2(0, -1); h.want.dash = .2; run(3.0); ok(lost() > 0, "생강쿠키 쌍둥이: 분신이 싸움")
	with.call("meteor", [Vector2(6, 0)]); a.live = true; run(3.0); ok(lost() > 0, "별똥별 사탕비")
	with.call("hole", [F, Vector2(3, 3)]); var d0: float = a.foes[1].p.distance_to(F); swing3(); run(1.5); ok(lost() > 0 and a.foes[1].p.distance_to(F) < d0, "블랙홀 도넛: 끌어당김")
	with.call("infinity", [F]); ok(h.full(0) <= D.SKILL.spin.cd * .5, "무한 젤리: 재사용 절반")
	with.call("dice", []); ok(m.v.relic_choices("room").size() == 4, "초코 주사위: 4장")
	stage("", []); h.cd = [5.0, 5.0]; a.zone({"p": Vector2.ZERO, "r": 9.0, "t": .1, "dmg": 10.0}); var g0 := a.grazes; h.want.dash = .2; run(.13); ok(h.cd[0] < 4.0 and a.grazes == g0 + 1, "아슬아슬 회피: 스킬이 빨리 돌아옴")
	print("새 효과")
	with.call("popcorn", [F, Vector2(1.5, 1.5)]); a.kill(a.foes[0]); run(.3); ok(lost() > 0, "팝콘 한 통: 폭발")
	with.call("shoe", [F]); a.hurt(a.foes[0], 1, {"sec": true}); w = lost(); h.want.dash = .2; run(.05); a.hurt(a.foes[0], 1, {"sec": true}); ok(lost() - w > w * 1.3, "롤러스케이트: 대시 뒤 +60%")
	with.call("cocoa", []); h.hp = 10; run(2.2); ok(h.hp > 11, "코코아: 가만히 서면 회복")
	with.call("kettle", []); m.play(); ok(m.arena.hero.ult >= 35, "주전자: 궁극기 35%")
	with.call("bite", [F]); a.hurt(a.foes[0], 1, {"sec": true}); w = lost(); a.hurt(a.foes[0], 1, {"sec": true}); ok(lost() - w < w * .8, "첫 입 쿠키: 처음만 +80%")
	with.call("bung", [F]); a.hurt(a.foes[0], 1, {"sec": true}); w = lost(); h.harm(1, F); a.hurt(a.foes[0], 1, {"sec": true}); ok(lost() - w > w * 1.2, "붕어빵: 맞으면 +50%")
	with.call("bomb", [Vector2(1, 0)]); h.face = Vector2(0, -1); h.want.dash = .2; run(1.2); ok(lost() > 0, "톡톡 폭탄")
	with.call("bee", [Vector2(4, 0)]); run(2.0); ok(lost() > 0, "꿀벌 친구")
	with.call("tower", [F, Vector2(9, 9)]); h.stack = 25; a.hurt(a.foes[0], 1, {"sec": true}); w = lost(); h.stack = 0; a.hurt(a.foes[0], 1, {"sec": true}); ok(w > (lost() - w) * 1.2, "탑 쌓기: 최대 +50%")
	with.call("butterfly", []); h.hp = 10; h.graze(); ok(h.hp > 11, "나비 젤리: 회피하면 회복")
	with.call("popsicle", [F]); for i in 20: a.hurt(a.foes[0], .1, {"main": true})
	w = lost(); run(.3); ok(lost() > w, "쌍쌍바: 한 번 더")
	with.call("dryice", [F]); run(.1); ok(a.foes[0].slow > 0, "드라이아이스: 느려짐")
	with.call("spatula", [F]); var free := 0
	for i in 40:
		h.cd = [0.0, 0.0]; h.act = {}; h.skill(0)
		if h.cd[0] == 0: free += 1
	ok(free > 3 and free < 25, "마법 주걱: 가끔 바로 다시 (%d/40)" % free)
	with.call("piggy", []); for i in 60:
		a.spawn("jelly", Vector2(3, 3)); a.kill(a.foes[-1])
	ok(a.drops.size() > 60 * .55 + 8, "저금통 푸딩: 골드가 쏟아짐")
	for id in D.UNIQ:
		if D.UNIQ[id].src != "origin": continue
		stage(id, [F, Vector2(3, 0)]); a.live = true; for i in 3: swing3()
		h.want.dash = .2; h.want.s1 = .2; run(1.5); ok(h.st.fx.size() >= D.UNIQ[id].fx.size() and not h.dead, "%s: 효과 %d가지" % [D.UNIQ[id].n, D.UNIQ[id].fx.size()])
	print("마을")
	if m.v.run: m.v.leave()
	m.v.save.equip = {}
	m.town(); a = m.arena; h = a.hero; m.ui.clear(); a.paused = false
	ok(a.home and a.foes.size() == Arena.POSTS.size() and a.foes.all(func(f): return f is Dummy) and h.hp == h.st.hp, "적은 없고 연습용 허수아비만 있는 마을에 선다")
	for id in Arena.PLACES:
		h.p = Vector2(0, 7); a.goal = id; a.route.clear(); a.goal_t = 9.0; m.ui.clear(); a.paused = false
		for i in 400: if m.ui.now == "": a._process(1 / 60.0)
		ok(m.ui.now != "" and a.paused, "%s: 누르면 걸어가 들어간다 (%s)" % [Arena.PLACES[id].n, m.ui.now])
	m.ui.clear(); a.paused = false; a.goal = ""; a.route.clear(); h.p = Arena.RANGE + Vector2(0, 2.0); var keep_ := var_to_str(m.v.save) # 훈련장
	for i in 10: a._process(1 / 60.0)
	h.want.atk = .3; h.want.s1 = .3
	for i in 120: a._process(1 / 60.0)
	ok(a.yard and a.score.sum > 0 and a.foes.size() == Arena.POSTS.size() and h.hp == h.st.hp, "훈련장: 허수아비를 때리면 피해가 쌓인다 (%d)" % a.score.sum)
	h.p = Vector2(0, -2); for i in 20: a._process(1 / 60.0)
	ok(not a.yard and not m.v.run and var_to_str(m.v.save) == keep_, "훈련장을 나오면 평소의 마을이고 기록은 그대로다")
	var stuck := false
	for i in 300:
		var q := a.fit(Vector2(randf_range(-22, 22), randf_range(-12, 12)), h.r)
		for w_ in a.walls: if w_.grow(h.r - .02).has_point(q): stuck = true
	ok(not stuck, "건물 속으로 들어가지 않는다")
	for z in [Vector2(1280, 720), Vector2(720, 1280), Vector2(1600, 720)]: # 바로 가기 줄은 화면 안에서 서로 겹치지 않는다
		m.hud.set_anchors_preset(Control.PRESET_TOP_LEFT); m.hud.size = z; m.hud.touch = true
		var l: Array = m.hud.dock().values() + m.hud.corner().values() + [Rect2(14, 14, 420, 92)]
		ok(l.size() == Dock.TABS.size() + 3 and range(l.size()).all(func(i): return Rect2(Vector2.ZERO, z).encloses(l[i]) and range(i).all(func(j): return not l[i].intersects(l[j]))), "바로 가기 줄 %s" % z)
	for id in Dock.TABS:
		m.ui.clear(); a.paused = false; m.hud.hop(m.hud.dock()[id].get_center())
		ok((m.ui.now != "" and a.paused) == (id != "town"), "바로 가기: %s" % id)
	m.hud.size = Vector2(1280, 720)
	for id in ["u_gold", "u_stone"]:
		m.ui.clear(); a.paused = false; m.hud.hop(m.hud.purse_at()[id].get_center()); ok(m.ui.find_children("*", "Label", true, false).any(func(l): return l.is_visible_in_tree()), "%s을 누르면 설명이 뜬다" % id)
	m.ui.clear(); a.paused = false; m.hud.hop(Vector2(40, 30)); ok(m.ui.now == "gear" and m.ui.job == "me", "레벨을 누르면 내 정보")
	m.ui.clear(); m.v.save.costumes = {"chef": 1, "boba": 1}; m.ui.hunt(); m.ui.find_children("suit", "Button", true, false)[-1].pressed.get_connections()[0].callable.call()
	m.ui.find_child("suit_boba", true, false).pressed.get_connections()[0].callable.call(); ok(m.v.save.costume == "boba" and m.ui.now == "hunt", "던전 입구에서 칭호를 바꾼다")
	for z in [Vector2(1280, 720), Vector2(720, 1280)]: for id in D.COSTUME:
		m.hud.size = z; m.v.save.costume = id
		if not Rect2(Vector2.ZERO, z).encloses(m.hud.suit_tag()) or not Atlas.AT.has(D.COSTUME[id].ic): ok(false, "칭호 이름표: " + id)
	m.v.save.costume = "chef"; m.ui.clear(); a.paused = false; Hall.tab = "shelf"; m.hud.tap(m.hud.suit_tag().get_center())
	ok(m.ui.now == "wear" and Hall.tab == "title" and a.paused, "칭호 이름표를 누르면 칭호 창이 열린다")
	m.hud.touch = false; m.hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.ui.gear(m.resume, "bag")
	for k in ["me", "bag"]:
		m.ui.find_children("*", "Button", true, false).filter(func(b): return b.text == m.ui.JOB[k])[0].pressed.get_connections()[0].callable.call(); ok(m.ui.job == k and m.ui.now == "gear", "장비 창에서 %s(으)로 바로" % m.ui.JOB[k])
	for z in [Vector2(1280, 720), Vector2(720, 1280), Vector2(1560, 720)]: for fing in [false, true]: # 맨 윗줄이 서로 겹치지 않는다
		m.hud.set_anchors_preset(Control.PRESET_TOP_LEFT); m.hud.size = z; m.hud.tall = z.y > z.x; m.hud.touch = fing
		ok(m.hud.purse().position.x >= 352 and m.hud.purse().end.x <= m.hud.corner().bag.position.x, "번 것 칸 자리 %s" % z)
	m.hud.touch = false; m.hud.tall = false; m.hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.v.leave() if m.v.run else null; m.v.begin(1); m.v.relic("honey"); m.ui.taste = ""; m.ui.relics(["butter", "tea", "hole"], "room")
	var cards_: Array = m.ui.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("card"))
	var eat_: Button = m.ui.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("eat"))[0]
	ok(cards_.size() == 3 and eat_.disabled, "유물을 고르기 전에는 먹을 수 없다")
	cards_[0].pressed.get_connections().map(func(c): return c.callable)[0].call()
	ok(m.ui.taste == "butter" and not eat_.disabled and not m.v.run.relics.has("butter"), "누르면 살펴보기만 한다")
	ok(m.ui.find_children("*", "Label", true, false).any(func(l): return l.text == Ui.whole("이 유물로 완성!")), "완성될 시너지를 알려 준다")
	m.v.leave()
	m.v.begin(1); m.v.relic("honey"); m.v.relic("milk"); m.play(); m.ui.clear(); m.hud.a.paused = false; m.hud.a.home = false
	ok(m.hud.shelf().size() == 2 and m.hud.pick_relic(m.hud.shelf()["milk"].get_center()) and m.ui.now == "peek" and m.hud.a.paused, "싸우다가 유물을 누르면 멈추고 쪽지가 뜬다")
	m.on_act("peek", m.hud.shelf()["honey"].get_center()); ok(m.ui.now == "peek" and m.ui.note_ != null, "다른 유물을 누르면 쪽지가 바뀐다")
	m.on_act("peek", Vector2(900, 500)); ok(m.ui.now == "" and not m.hud.a.paused, "빈 곳을 누르면 이어서 싸운다")
	m.v.leave(); m.hud.a.home = true
	ok(Arena.BEAM.size() == D.RAR.size(), "모든 등급에 빛기둥")
	var u: Ui = m.ui
	var tap := func(w: String): u.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with(w) and not b.disabled and not b.is_queued_for_deletion())[0].pressed.get_connections().map(func(c): return c.callable)[0].call()
	var put := func() -> Dictionary:
		var new_ := Loot.plain("armor", 0, m.v.rng); m.v.own(new_); m.v.save.gold = 99999; u.pick = new_.id; u.redo(); return new_
	m.v.save.stone = 9999; var got: Dictionary = put.call(); tap.call("강화")
	var fg: Forge = u.find_child("forge", false, false)
	for k in 8: if got.plus == 0: # 첫 단계는 95%라 드물게 헛친다
		fg.hit()
		for i in 200: fg._process(1 / 60.0) # 망치질이 끝나야 붙는다
	ok(got.plus == 1, "강화 창에서 두드린다"); fg.close.call(); fg.free(); u.redo()
	var st_: int = m.v.save.stone; tap.call("분해"); if got.id and m.ui.now == "ask": tap.call("분해")
	ok(m.v.find(got.id).is_empty() and m.v.save.stone > st_, "한 화면에서 분해")
	got = put.call(); ok(not m.ui.find_children("*", "Button", true, false).any(func(b): return "팔기" in b.text), "파는 단추는 없다")
	got = put.call(); tap.call("착용"); ok(m.v.save.equip.armor == got.id, "한 화면에서 입기"); m.v.save.equip.erase("armor"); m.v.save.items.erase(got)
	m.ui.clear()
	a.set_process(false)
	stage("", []); m.v.save.level = 5; var pts_: int = m.v.points(); m.ui.sprout(); var up_: Array = m.ui.find_children("*", "Button", true, false).filter(func(b): return b.text.begins_with("+"))
	var atk_: float = h.st.atk; up_[0].pressed.get_connections().map(func(c): return c.callable).filter(func(c): return c.is_custom())[0].call()
	ok(pts_ > 0 and up_.size() == D.TRAIN.size() and m.v.points() == pts_ - 1 and h.st.atk > atk_, "모험 중에도 능력치를 찍으면 바로 세진다"); m.ui.clear(); m.v.save.level = 1; m.v.save.train = {}
	stage("", []); a.fx.texts.clear(); a.fx.coin(h.p, 2); a.fx.coin(h.p, 3); ok(a.fx.texts.size() == 1 and a.fx.texts[0][2] == "+5G", "골드를 주우면 +G가 뜨고 잇달아 주우면 더한다")
	m.ui.wheel(); var go_: Button = m.ui.find_children("*", "Button", true, false).filter(func(b): return b.text == "돌리기!")[0] # 유물 돌림판
	var got_ := [-1]; var catch := func(k, x): if k == "spun": got_[0] = x
	m.ui.act.connect(catch); go_.pressed.emit(); for i in 90: await process_frame
	m.ui.act.disconnect(catch); ok(got_[0] >= 0 and not m.ui.busy, "유물 돌림판은 돌리면 멈추고 상품을 준다"); m.ui.clear(); a.paused = false
	stage("", []); m.v.relic("cherry"); h.refresh(); h.signs.clear(); h.shown.clear(); var any_ := "" # 힘을 낸 유물과 장비가 머리 위에 비친다
	for r_ in D.RELIC: if not any_: for x_ in D.powers(D.RELIC[r_]): if x_ == "thorns": any_ = r_
	if any_: m.v.relic(any_); h.refresh(); h.shown.clear(); h.wake("thorns"); h.wake("thorns")
	ok(h.signs.size() == 1 and h.signs[0][0] == "r_" + any_, "힘이 나오면 그 유물의 그림이 한 번 비친다 %s" % [any_]); run(1.3); ok(h.signs.is_empty(), "곧 사라진다")
	var own_: String = Own.GIFT.keys()[0]; h.signs.clear(); h.clock += 9; Own.cast(h, own_); ok(h.signs.any(func(s): return s[0] == "i_" + own_), "고유 능력이 나오면 그 장비의 그림이 비친다")
	ok(D.UNIQ.keys().all(func(k): return Art.has("i_" + k)) and D.RELIC.keys().all(func(k): return Art.has("r_" + k)), "장비와 유물마다 비칠 그림이 있다")
	done += 1
func rules() -> void:
	var F := Vector2(0, 2.4)
	print("전투 규칙")
	stage("earthrend", [F]); h.want.s1 = .2; run(.05); h.want.dash = .2; run(.05); ok(h.cd[0] == 0 and lost() == 0, "나가기 전에 대시로 끊은 기술은 돌려받음")
	stage("", [F]); h.start_dash(Vector2.UP); var hp0 := h.hp; m.v.run.kind = "fight"
	# 손으로 누른 공격도 가까운 적을 향하고, 적이 없으면 가는 쪽으로 나간다
	stage("", [Vector2(0, 2.0)]); a.pad.mouse = false; a.pad.move = Vector2(1, 0); a.pad.hand = true; h.want.atk = .3; run(.05); ok(h.face.dot((a.foes[0].p - h.p).normalized()) > .8, "손으로 누른 공격도 가까운 적에게")
	stage("", []); a.pad.move = Vector2(1, 0); h.want.atk = .3; run(.05); var x0 := h.p.x; run(.3); ok(h.face.x > .9 and h.p.x - x0 > 1.6, "적이 없으면 가는 쪽으로, 때리는 동안에도 제 걸음"); a.pad.move = Vector2.ZERO; a.pad.hand = false
	still()
	stage("", []); a.drops.clear(); a.pots = [[Vector2(1, 0), "jar0"]]; for i in 20: a.pots.append([Vector2(1, 0), "jar0"])
	a.smash(Vector2(1, 0), 1.0); ok(a.pots.is_empty() and a.drops.is_empty(), "항아리는 깨지기만 하고 골드는 나오지 않는다")
	stage("", [Vector2(0, 2.0)]); h.face = Vector2(1, 0); a.pad.hand = false; a.pad.hold = true; run(.12); ok(h.face.dot(Vector2(0, 1)) > .9, "자동 공격은 가까운 적에게"); a.pad.hold = false
	m.reward("room", m.resume); ok(m.ui.shut and m.ui.get_child(-1).mouse_filter == Control.MOUSE_FILTER_STOP, "유물 화면은 잠깐 눌리지 않음"); m.ui.clear()
	stage("", [F]); a.zone({"p": Vector2.ZERO, "r": 3.0, "t": .3, "dmg": 10.0, "src": a.foes[0]}); a.kill(a.foes[0]); run(.5); ok(h.hp == h.st.hp, "죽은 적의 공격은 취소")
	stage("", []); a.zone({"p": Vector2.ZERO, "r": 9.0, "t": .1, "dmg": 10.0}); h.want.dash = .2; run(.13); ok(h.hp == h.st.hp, "대시 중 무적")
	done += 1
func fresh() -> void:
	var F := Vector2(0, 2.4)
	print("기술과 궁극기")
	var arm := func(k: String, s: String, foes: Array): # 이 무기와 이 기술로
		if m.v.run: m.v.leave()
		m.v.save.skill[s] = 1
		m.v.save.pair = {k: [s, Vault.book(k).filter(func(x): return x != s)[0]]}
		stage("", [])
		var w_ := Loot.plain("weapon", 0, m.v.rng, k)
		m.v.save.equip = {}
		m.v.run.worn = {}
		w_.id = 9999
		m.v.save.items.append(w_)
		m.v.save.equip.weapon = 9999
		m.v.run.worn.weapon = 9999
		h.refresh()
		h.p = Vector2.ZERO
		h.face = Vector2(0, 1)
		h.st.crit = 0
		h.crew = []
		a.shots.clear()
		for q in foes:
			var f := a.spawn("donut", q)
			f.born = 0
			f.top = 1e6
			f.hp = 1e6
			f.stun = 99
	for id in D.SKILL:
		arm.call(D.SKILL[id].k, id, [F, Vector2(.4, 5)])
		h.want.s1 = .2
		if id == "jam": h.want.atk = 3.0 # 칼에 바르는 기술이라 베어야 드러난다
		run(3.2)
		var one: float = lost(0) / h.st.atk
		ok(h.kind == D.SKILL[id].k and h.own[0] == id and h.cd[0] > 0 and one > .5 and one < 17 and not h.dead, "%s: 공격력의 %.0f%% + %.0f%%" % [D.SKILL[id].n, one * 100, lost(1) / h.st.atk * 100])
		m.v.save.items.pop_back()
	for k in D.KINDS:
		arm.call(k, Vault.book(k)[0], [F, Vector2(.4, 5)])
		h.ult = 100; h.want.ult = .3; run(.3); ok(h.ult < 5, "%s 게이지를 쓴다" % D.ULT[k].n); run(4.0)
		var one: float = lost(0) / h.st.atk
		ok(one > 7 and one < 40 and lost(1) > 0, "%s: 공격력의 %.0f%% + %.0f%%" % [D.ULT[k].n, one * 100, lost(1) / h.st.atk * 100])
		m.v.save.items.pop_back()
	arm.call("sword", "guard", [F]); a.foes[0].stun = 9; h.hp = h.st.hp; h.want.s1 = .2; run(.2); h.harm(50, F); ok(h.hp == h.st.hp and lost() > h.st.atk * 4, "설탕 방패: 막으면 받아친다 (%.0f / %.0f, %.2f배)" % [h.hp, h.st.hp, lost() / h.st.atk])
	m.v.save.items.pop_back(); m.v.save.pair = {}; m.v.leave(); m.v.save.equip = {}
	print("새 적")
	var meet := func(id: String, q: Vector2) -> Foe:
		var f := a.spawn(id, q); f.born = 0; f.cool = 0; return f
	stage("", []); var hurt_: Foe = meet.call("donut", Vector2(6, 0)); hurt_.hp = hurt_.top * .3; hurt_.stun = 99; var doc: Foe = meet.call("cup", Vector2(6, 2)); for i in 180: h.safe = 1; a.step(1 / 60.0)
	ok(hurt_.hp > hurt_.top * .5, "컵케이크 요정: 다친 친구를 낫게 한다"); a.kill(doc, true)
	stage("", []); var mo: Foe = meet.call("mochi", Vector2(4, 0)); a.kill(mo); ok(a.foes.size() == 2 and a.foes.all(func(f): return f.kid and f.top < mo.top * .5), "찰떡 모찌: 둘로 갈라진다"); for f in a.foes.duplicate(): a.kill(f)
	ok(a.foes.is_empty(), "작은 모찌는 더 갈라지지 않는다")
	for id in ["roll", "boba", "wisp", "fount", "fake"]:
		stage("", []); var f_: Foe = meet.call(id, Vector2(6, 3)); var hit := false; f_.top = 1e6; f_.hp = 1e6
		for i in 60 * 8:
			h.safe = 0; h.hp = h.st.hp; a.step(1 / 60.0); hit = hit or h.hp < h.st.hp
		ok(hit and f_.p.abs() <= a.half + Vector2.ONE * .1, "%s: 서 있으면 맞는다" % D.FOE[id][0])
	print("막마다 더 사는 적")
	var all_: Array = []
	for l in D.ACT: for id in l.more + l.chief: if id not in all_: all_.append(id)
	ok(all_.size() == 36 and all_.all(func(id): return D.FOE.has(id) and D.TIP.has(id) and Foe.JAM.has(id) and Atlas.AT.has(id + "_8")), "막마다 더 사는 잡몹 스물넷과 고유 정예 열둘: 그림과 말과 능력이 다 있다")
	for id in all_:
		if id == "wind": continue
		stage("", []); a.goo.clear(); a.pools.clear(); a.gusts.clear()
		var f_: Foe
		if id in D.CHIEF: f_ = a.spawn(id, Vector2(5, 3), true); f_.born = 0; f_.cool = 0; f_.elite = []
		else: f_ = meet.call(id, Vector2(5, 3))
		if id == "smore": var g_: Foe = meet.call(id, Vector2(-4, 2)); f_.trick.pal = g_; g_.trick.pal = f_
		var hit := 0; var out := 0; f_.top = 1e6; f_.hp = 1e6
		for i in 60 * 12:
			h.safe = 0; h.hp = h.st.hp; h.p = Vector2.ZERO; a.clock += 1 / 60.0; a.step(1 / 60.0); watch(id); hit += int(h.hp < h.st.hp); out += int(f_.p.abs() > a.half + Vector2.ONE * .2)
			if f_.dead: break
		ok(hit > 0 and out == 0 and a.shots.size() < 90, "%s: 가만히 있으면 맞는다 (12초에 %d번)" % [D.FOE[id][0], hit])
	for id in D.FOE: if id not in all_ and not D.BOSS_KO.has(id) and id != "nest":
		stage("", []); var f_: Foe = meet.call(id, Vector2(5, 3)); f_.top = 1e6; f_.hp = 1e6
		for i in 60 * 6: h.safe = 0; h.hp = h.st.hp; h.p = Vector2.ZERO; a.step(1 / 60.0); watch(id)
		a.kill(f_, true); for i in 30: h.hp = h.st.hp; a.step(1 / 60.0); watch(id)
	ok(sly.is_empty() and lanes.size() >= 0, "사방으로 탄을 뿌리는 잡몹과 정예는 없다 %s" % [sly])
	stage("", []); var w_: Foe = meet.call("wind", Vector2(5, 0)); var far_ := 0.0; for i in 420: a.step(1 / 60.0); far_ = maxf(far_, h.p.length())
	ok(far_ > 1.5 and h.hp == h.st.hp, "바람개비 새: 아프지 않게 %.1f만큼 민다" % far_); a.kill(w_, true)
	stage("", []); a.gusts.clear(); var x_: Foe = meet.call("igloo", Vector2(6, 0)); x_.trick.c_ = 0; x_.trick.t_ = 0; a.step(1 / 60.0); var hp_ := x_.hp; h.st.atk = 10; a.hurt(x_, .2, {"sec": true}); var shut := hp_ - x_.hp
	for i in 180: h.safe = 1; a.step(1 / 60.0); if x_.guard > 1: break
	hp_ = x_.hp; a.hurt(x_, .2, {"sec": true}); ok(x_.guard > 1 and hp_ - x_.hp > shut * 4, "빙수 이글루: 닫히면 단단하고 열리면 아파한다"); a.kill(x_, true)
	stage("", []); x_ = meet.call("sprout", Vector2(6, 0)); x_.under = 1.0; hp_ = x_.hp; a.hurt(x_, 1); ok(x_.hp == hp_, "딸기 두더지싹: 땅속에서는 안 맞는다"); a.kill(x_, true)
	stage("", []); a.shots.clear(); x_ = meet.call("ice", Vector2(6, 0)); a.kill(x_); ok(a.shots.is_empty() and a.zones.size() == 1, "각얼음: 탄이 튀지 않고 깨진 자리에 예고가 뜬다")
	stage("", []); x_ = meet.call("churro", Vector2(6, 0)); x_.tail[3] = Vector2(1.5, 0); hp_ = x_.hp; a.strike(Vector2(1, 0), 1.0, .01); ok(x_.hp < hp_, "츄러스 지렁이: 마디를 때려도 아프다"); a.kill(x_, true)
	stage("", []); a.goo.clear(); h.p = Vector2.ZERO; a.pad.move = Vector2.RIGHT; for i in 30: a.step(1 / 60.0)
	var free_ := h.p.x; h.p = Vector2.ZERO; a.goo.append([Vector2.ZERO, 9.0, 9.0, Color.WHITE]); for i in 30: a.step(1 / 60.0)
	ok(h.p.x < free_ * .7 and h.hp == h.st.hp, "끈적한 자국: 느려질 뿐 아프지 않다"); a.goo.clear(); a.pad.move = Vector2.ZERO
	for k_ in D.DYE: stage("", []); x_ = meet.call("cookie", Vector2(6, 0)); hp_ = x_.top; x_.paint(k_); a.drops.clear(); a.shots.clear(); ok(x_.hp == x_.top and x_.top != hp_, "색다른 쿠키 %s" % k_); a.kill(x_); if k_ == "burst": ok(a.shots.is_empty() and a.zones.size() == 1, "파란 것은 터질 자리를 먼저 보여 준다")
	done += 1
func pets() -> void:
	print("펫")
	for id in D.PET:
		m.v.save.pets = {id: 0}; m.v.save.pet = id
		stage("", [Vector2(0, 3), Vector2(1, 3.4)]); a.pet.p = Vector2(0, .5); a.pet.cool = 0
		if id == "hamster": a.drops.append({"at": Vector2(8, 0), "p": Vector2(8, 0), "from": Vector2(8, 0), "gold": 5, "t": 1.0, "h": 0.0})
		run(3.5)
		if D.PET[id].get("act", "") == "heal":
			a.live = true; h.hp = h.st.hp * .5; a.pet.cool = 0; a.pet.tick(1 / 60.0); ok(absf(h.hp / h.st.hp - .53) < .004, "%s: 생명력을 채워 준다" % D.PET[id].n); a.live = false
		elif D.PET[id].has("pow"): ok(lost() + lost(1) > 0, "%s: 적을 친다 (%.0f)" % [D.PET[id].n, lost() + lost(1)])
		elif id != "hamster": ok(a.pet.id == id, "%s: 따라온다" % D.PET[id].n)
		else: ok(a.drops.is_empty() and m.v.run.gold >= 5, "%s: 멀리 있는 골드를 물어 온다" % D.PET[id].n)
		h.p = Vector2(9, 5); run(2.5); ok(a.pet.p.distance_to(h.p) < 4 or id == "hamster", "   곁으로 돌아온다")
	m.v.save.pet = ""
	done += 1
var lanes := []  # 보여 준 탄의 길 [자리, 방향, 본 때]
var tick := 0
var sly := {}    # 길을 보여 주지 않고 사방으로 쏜 것
func watch(who: String) -> void: # 한 걸음마다: 사방으로 나가는 탄은 모두 미리 보여 준 길로 간다
	tick += 1
	for o in a.zones: if o.has("path") and not o.has("w_"):
		o.w_ = 1
		lanes.append([o.p, o.dir, tick])
	while lanes and lanes[0][2] < tick - 240: lanes.pop_front()
	var by := {}
	for s in a.shots: if s.has("dmg") and not s.has("w_"):
		s.w_ = 1
		if s.v.length() > 1: by.get_or_add(s.p.snappedf(1.0) if s.get("src") == null else s.src, []).append(s)
	for l in by.values():
		if l.size() < 4: continue
		var g: Array = l.map(func(s): return s.v.angle())
		g.sort()
		var gap: float = TAU - g[-1] + g[0]
		for i in g.size() - 1: gap = maxf(gap, g[i + 1] - g[i])
		if gap > PI: continue
		if not l.all(func(s): return lanes.any(func(o): return o[0].distance_to(s.p) < .8 and absf(o[1].angle_to(s.v)) < .05)): sly[who] = [l.size(), l[0].r, l[0].v.length(), l.map(func(s): return lanes.any(func(o): return o[0].distance_to(s.p) < .8 and absf(o[1].angle_to(s.v)) < .05))]
func bosses(lands: Array) -> void:
	print("새 보스")
	for i in lands: for j in D.ACT[i].boss.size():
		var id: String = D.ACT[i].boss[j]
		stage("", []); m.v.run.act = mini(i, 2); m.v.run.land = [i, i, i] if i < D.NIGHT else [0, 1, 2]; m.v.run.secret = i == D.NIGHT; m.v.run.boss = [j, j, j]; m.v.run.kind = "boss"; m.play(); a = m.arena; a.set_process(false); h = a.hero; m.ui.clear(); a.paused = false
		for x in 240: h.hp = h.st.hp; h.safe = 1; if not a.foes.any(func(f): return f.boss and not f.gone()): a.step(1 / 60.0)
		var b: Foe = a.foes.filter(func(f): return f.boss)[0]
		var seen_ := {}; var struck_ := false; var hid := 0
		var right := true
		for n in D.TURN.size(): # 두 번 나누어 싸운다: 한 방에 죽여도 문턱마다 멈춘다
			b.stun = 9; b.under = 0; b.guard = 1; a.hurt(b, 1e7); a.hurt(b, 1e7)
			right = right and is_equal_approx(b.hp, b.top * D.TURN[n]) and not b.dead
			h.safe = 9; for x in 6: a.step(1 / 60.0)
			right = right and b.phase == n + 1 and b.turn_t > 1; a.hurt(b, 1e7); right = right and is_equal_approx(b.hp, b.top * D.TURN[n])
			for x in 60 * 3: h.hp = h.st.hp; h.safe = 1; a.paused = false; a.step(1 / 60.0)
			right = right and b.turn_t <= 0
		b.under = 0; b.guard = 1; var then_ := b.hp; a.hurt(b, .01); ok(right and b.hp < then_, "%s: 두 가지 모습을 차례로 거친다" % D.BOSS_KO[id])
		b.hp = b.top; b.stun = 0
		h.st.hp = 1e5 # 처음 장비로는 한 대에 쓰러질 수 있다
		for x in 60 * 45:
			h.st.hp = 1e5; h.hp = h.st.hp; h.safe = 0; h.p = a.fit(h.p + Vector2(sin(x * .01), cos(x * .013)) * .06, h.r); a.paused = false; a.step(1 / 60.0)
			if b.under > 0: hid += 1
			struck_ = struck_ or h.hp < h.st.hp
			if x % 600 == 0: for f in a.foes.duplicate(): if f != b: a.kill(f, true)
		ok(b.id == id and struck_ and not b.dead and b.p.abs() <= a.half and hid < 60 * 25, "%s: 45초 동안 공격을 되풀이한다" % D.BOSS_KO[id])
		b.under = 0; b.plan.clear(); b.busy = 99; b.mode = "move"; a.rigs.cool = 0
		var g_: Array = a.rigs.list[0]; g_[1] = 0.0; b.p = Vector2(9, 5); a.rigs.poke(g_[0], .5); ok(g_[1] == 0.0, "   보스가 멀면 장치는 쓰이지 않는다")
		b.p = g_[0] + Vector2(3, 0); h.p = g_[0] + Vector2(0, 2.2); h.face = Vector2.UP; b.hp = b.top; if j: b.under = 99
		a.pools.append([Vector2(5, 5), 1.0, 9.0, 1.0]); a.shot({"p": Vector2(5, -5), "v": Vector2.RIGHT, "r": .3, "dmg": 1.0, "life": 9.0, "mesh": "orb0", "src": null}); a.strike(h.p, 3.0, 1.0, {"arc": 2.2, "dir": h.face, "main": true})
		ok(g_[1] > 0 and b.stun > 1.5 and b.under <= 0 and b.hp < b.top * .97 and (id != "fondue" or a.pools.is_empty()) and (id != "gelato" or not a.shots.any(func(s): return s.has("dmg"))), "   장치: %s" % D.RIG[id][1])
		a.pools.clear(); a.shots.clear(); a.rigs.cool = 0; b.stun = 0; var g2: Array = a.rigs.list[3]; g2[1] = 0.0; b.p = g2[0] - Vector2(2.6, 0); b.face = Vector2.RIGHT; b.lunge(20, .3); h.safe = 1; a.step(1 / 60.0); ok(g2[1] > 0 and b.stun > 0, "   돌진하다 장치를 들이받아도 비틀거린다")
		b.stun = 0; b.busy = 0; for x in 60 * 27: h.hp = h.st.hp; h.safe = 1; a.paused = false; a.step(1 / 60.0)
		ok(not b.dead and not h.dead and a.rigs.list.any(func(o): return o[1] <= 0), "   쓴 장치는 다시 선다")
		b.plan.clear(); a.shots.clear(); a.zones.clear(); lanes.clear()
		for k_ in (5 if i < D.NIGHT else 6):
			b.under = 0; b.plan.clear(); b.busy = 0; (b.brawl if b.brawl else b).call("%s%d" % [id, k_]); for x in 260: h.hp = h.st.hp; h.safe = 1; a.step(1 / 60.0); watch("%s%d" % [id, k_])
		ok(sly.is_empty(), "   사방으로 나가는 탄은 길을 먼저 보여 준다 %s" % [sly]); sly.clear()
		b.under = 0; a.hurt(b, 1e9, {"sec": true}); for x in 240: a.paused = false; if m.ui.now == "": a.step(1 / 60.0)
		ok(m.ui.now == "secured", "   쓰러뜨리면 전리품을 가져간다")
	m.ui.clear(); a.paused = false
	stage("", []); a.pools.append([h.p, 2.0, 3.0, 9.0]); h.safe = 0; a.step(1 / 60.0); ok(h.hp < h.st.hp, "치즈 웅덩이를 밟으면 뜨겁다"); h.hp = 1e5; run(3.2); ok(a.pools.is_empty(), "웅덩이는 식는다")
	done += 1
func rooms() -> void:
	var F := Vector2(0, 2.4)
	print("특별한 방")
	var room := func(k: String, ev := ""):
		stage("", []); m.v.run.kind = k; m.v.run.event = ev; m.play(); a = m.arena; a.set_process(false); h = a.hero; m.ui.clear(); a.paused = false
	room.call("hold"); var most := 0; var kinds := 0
	for i in 60 * (D.HOLD + 3):
		h.hp = h.st.hp; h.safe = 1; a.paused = false; if m.ui.now != "relics": a.step(1 / 60.0)
		most = maxi(most, a.foes.size())
		if i == 60 * (D.HOLD - 4): for f in a.foes.duplicate(): a.kill(f, true)
		if i == 60 * (D.HOLD - 3): kinds = int(a.live)
	ok(most > 9 and most < 40 and kinds == 1 and m.ui.now == "relics" and a.foes.is_empty() and m.v.run.xp > 0, "버티기: 시간이 다 돼야 끝나고 유물이 나온다 (한때 %d마리)" % most)
	room.call("horde"); var most_ := 0; var nest_ := []
	for i in 60 * 20: h.hp = h.st.hp; h.safe = 1; h.p = Vector2.ZERO; a.paused = false; a.step(1 / 60.0); most_ = maxi(most_, a.foes.size()); if i == 90: nest_ = a.foes.filter(func(f): return f.kind == "nest")
	ok(nest_.size() == 3 and most_ > 25 and most_ < 60 and nest_.all(func(f): return f.p == f.home_), "소굴: 둥지 셋이 제자리에서 적을 쏟아 낸다 (한때 %d마리)" % most_)
	for i in 60 * 6:
		a.paused = false; for f in a.foes.duplicate(): if f.kind != "nest": a.kill(f, true)
		h.safe = 1; if m.ui.now == "": a.step(1 / 60.0)
	ok(a.live and a.foes.size() >= 3, "둥지가 남아 있으면 끝나지 않는다")
	for i in 60 * 12:
		a.paused = false; for f in a.foes.duplicate(): a.kill(f)
		h.safe = 1; if m.ui.now == "": a.step(1 / 60.0)
	ok(not a.live and m.ui.now == "relics", "둥지를 모두 부수면 끝난다")
	stage("", []); a.foes.clear(); h.kind = "sword"; h.face = Vector2.RIGHT; for q_ in [Vector2(2, 0), Vector2(-2, 0)]: a.shot({"p": h.p + q_, "v": Vector2.ZERO, "r": .3, "dmg": 1.0, "life": 9.0, "mesh": "orb0", "src": null})
	h.parry_shots(3.4, 2.4); ok(a.shots.size() == 1 and a.shots[0].p.x < h.p.x, "검: 앞에서 오는 탄을 벤다")
	a.zones.clear(); a.shots.clear(); for i in 40: a.tight_ = a.zones.size() > 2 and a.gaps() < 8; a.zone({"p": h.p + Vector2.from_angle(i * 2.4) * (i % 5), "r": 2.1, "t": 1.0, "dmg": 1.0, "spare": true})
	ok(a.gaps() >= 5 and a.zones.size() > 2 and a.zones.size() < 30, "예고가 겹쳐도 피할 틈이 남는다 (%d곳, 예고 %d개)" % [a.gaps(), a.zones.size()]); a.zones.clear()
	room.call("thief"); var th: Foe = a.thief; run(2.5); var far := th.p.distance_to(h.p)
	ok(far > 2 and a.timer < D.THIEF and th.p.abs() <= a.half, "황금 도둑: 멀리 달아난다")
	a.hurt(th, .1, {"sec": true}); for f in a.foes.duplicate(): if f != th: a.kill(f, true)
	a.kill(th); ok(a.thief == null and a.timer == 0 and a.drops.any(func(o): return o.has("it")) and a.drops.size() > 10, "잡으면 골드와 장비")
	room.call("thief"); th = a.thief; a.waves.clear(); for i in 60 * (D.THIEF + 3): h.hp = h.st.hp; h.safe = 1; h.p = Vector2(-9, 9); a.paused = false; if m.ui.now != "relics": a.step(1 / 60.0)
	ok(a.thief == null and m.ui.now == "relics" and not a.drops.any(func(o): return o.has("it")), "놓치면 장비 없이 끝난다")
	room.call("trap"); var rolled := false; var struck := false
	for i in 60 * 9:
		h.hp = h.st.hp; h.safe = 1; a.step(1 / 60.0)
		rolled = rolled or a.shots.any(func(s): return s.has("roll"))
		struck = struck or a.foes.any(func(f): return f.hp < f.top)
	ok(rolled and struck, "함정: 사탕이 굴러와 적도 친다 %s %s %s %d" % [rolled, struck, a.live, a.foes.size()])
	a.foes.clear(); a.waves.clear(); a.shots.clear(); a.zones.clear(); a.shot({"p": h.p, "v": Vector2(.01, 0), "r": 1.0, "dmg": 9.0, "life": 1.0, "mesh": "roll0", "roll": true}); h.safe = 0; h.hp = h.st.hp; a.step(1 / 60.0); ok(h.hp < h.st.hp and a.shots.size() == 1, "사탕에 치이면 다치고 사탕은 계속 구른다")
	for k in D.MUST: # 볼일을 마쳐야 문이 열린다
		room.call(k, D.EVENT.keys()[0] if k == "event" else ""); h.safe = 99
		h.p = Vector2(0, 7); for j in 90: a.paused = false; h.p = Vector2(0, 7); a.step(1 / 60.0)
		var shut_: bool = a.locked and a.gates.is_empty() and not a.live
		if k == "event": m.on_act("pass", null)
		elif k == "wheel": m.on_act("spun", 0)
		else: h.p = Vector2(0, .5)
		var picks := 0
		for j in 240:
			if m.ui.now == "relics":
				picks += 1
				shut_ = shut_ and a.gates.is_empty()
				m.on_act("relic", m.v.relic_choices("room")[0])
			a.paused = false; a.step(1 / 60.0)
		ok(shut_ and a.gates.size() > 0 and picks == 1, "%s: 쓰기 전에는 문이 닫혀 있고, 유물을 하나 고르면 열린다 %s" % [D.ROOM_KO[k], [shut_, a.gates.size(), picks]])
	stage("", []); m.v.run.arm = "bow"; h.kind = "bow"; a.foes.clear(); a.waves.clear(); a.live = true; a.spawn(D.ACT[0].foes[0], h.p + Vector2(7, 0)).born = 0; a.kl = 0; a.pad.move = Vector2(-1, 0)
	ok(h.eager() and h.aim(16).x > .9, "활: 물러나면서도 가까운 적에게 저절로 쏜다"); a.pad.move = Vector2.ZERO; h.kind = "sword"; ok(not h.eager(), "칼: 먼 적에게는 헛손질하지 않는다"); a.foes.clear()
	for i in D.WHEEL.size(): # 어느 칸이든 유물이 나온다
		room.call("wheel", ""); h.safe = 99; var n_: int = m.v.run.relics.size(); m.on_act("spun", i)
		for round_ in 3: if m.ui.now == "relics": m.on_act("relic", m.v.relic_choices("room")[0])
		ok(m.v.run.relics.size() >= n_ + (2 if D.WHEEL[i][4].has("twice") else 1) and m.ui.now == "", "돌림판 %s" % D.WHEEL[i][0])
	for k in D.EVENT:
		for i in D.EVENT[k].o.size():
			room.call("event", k); m.v.run.gold = 200; m.v.relic("sugar"); h.refresh(); h.p = Vector2(0, .5)
			for j in 20: if m.ui.now == "": a.step(1 / 60.0)
			var open: bool = m.ui.now == "event"
			m.on_act("choose", i)
			var fight := a.live
			if fight:
				run(1.5)
				for f in a.foes.duplicate(): a.kill(f)
			var given_ := 0
			for round_ in 3:
				for j in 200: if m.ui.now == "": a.paused = false; a.step(1 / 60.0)
				if m.ui.now == "relics": given_ += 1; m.on_act("relic", m.v.relic_choices("room")[0])
			ok(given_ == (2 if D.EVENT[k].o[i][3].has("relic") else 1) and open and a.thing_used and not a.locked and a.gates.size() == 2 and not h.dead and h.hp <= h.st.hp + .01, "%s: %s%s" % [D.EVENT[k].n, D.EVENT[k].o[i][0], " (싸움)" if fight else ""])
	m.v.save.level = 12; m.v.save.kills = maxi(1, m.v.save.kills); stage("", []); m.v.save.level = 1
	ok(m.ui.now == "relics" and m.v.run.again == D.AGAIN, "모험 도시락: 출발하며 유물을 고른다"); m.on_act("again", null); ok(m.ui.now == "relics" and m.v.run.again == D.AGAIN - 1, "유물 다시 뽑기"); m.on_act("relic", "honey"); ok(m.ui.now == "" and m.v.run.relics.has("honey"), "고르면 이어진다")
	stage("", []); m.v.save.opt.melt = 2; m.v.save.opt.weak = true; var junk := Loot.plain("weapon", 0, m.v.rng, m.v.at("weapon").get("kind", "sword")); junk.base = {"atk": 1}; junk.aff = []; m.v.save.equip.weapon = m.v.save.items[0].id; m.v.run.worn.weapon = m.v.save.items[0].id; a.put({"it": junk}, h.p, 1); a.sweep(); ok(m.v.run.bag.is_empty() and m.v.run.stone > 0, "자동 분해: 주우면 강화석"); m.v.save.opt.melt = -1; m.v.save.opt.weak = false
	stage("", []); m.v.save.items.clear(); m.v.run.worn = {}; m.v.save.items = []; var best := Loot.plain("armor", 3, m.v.rng); m.v.own(best)
	m.ui.secured({"gold": 1, "xp": 1, "items": [best], "melted": 0, "boss": "cake"}, 0, false)
	var cell: Cell = m.ui.find_children("*", "Button", true, false).filter(func(b): return b is Cell)[0]
	var was_: int = m.ui.get_child_count(); cell.pressed.emit(); ok(m.ui.get_child_count() > was_, "전리품을 누르면 자세한 정보가 뜬다"); m.ui.get_node("leaf").free()
	var wb: Array = m.ui.find_children("*", "Button", true, false).filter(func(b): return "바로 입기" in b.text)
	for c in wb[0].pressed.get_connections(): c.callable.call()
	ok(wb[0].disabled and m.v.at("armor").id == best.id and not m.v.stronger(), "보스를 잡은 화면에서 바로 입기"); m.ui.clear()
	stage("", []); m.ui.clear(); a.paused = false; var rung := [0]
	a.later(.1, func(): rung[0] += 1; a.paused = true); a.later(.1, func(): rung[0] += 1)
	for i in 8: a.paused = false; a.step(1 / 60.0)
	ok(rung[0] == 2, "같은 때에 겹친 일은 하나가 화면을 멈춰도 사라지지 않는다")
	stage("", []); m.v.jot("fight"); var n0: int = m.v.save.xp; h.harm(1e6, F, "딸기 젤리", "몸통 박치기"); var st: Dictionary = m.v.run; a.fx.wipe(); for i in 90: if m.ui.now != "fallen": a.step(1 / 60.0)
	ok(m.ui.find_children("*", "Label", true, false).any(func(l): return "쓰러졌습니다" in l.text.replace("\u2060", "")) == (h.last[1] != ""), "쓰러진 까닭 표시")
	var rt: Array = m.ui.find_children("*", "Button", true, false).filter(func(b): return b.text == "바로 다시 도전"); ok(rt.size() == 1, "다시 도전 단추")
	ok(m.ui.now == "fallen" and m.v.run.is_empty() and m.v.save.xp + m.v.save.level * 100 >= n0 + 100, "사망 정산 화면, 첫 방에서 져도 경험이 남는다")
	stage("", []); a.home = false; a.lv_was = m.v.save.level; m.hud.toasts.clear(); h = a.hero; h.hp = h.st.hp * .5; var hp0 := h.hp; var atk0: float = h.st.atk; m.v.learn(D.xp_need(m.v.save.level)); for i in 3: a.step(1 / 60.0)
	ok(h.st.atk > atk0 and h.hp > hp0 and a.fx.glints.any(func(g): return g.k == "ring") and m.hud.toasts.size() == 1, "모험 중 레벨 업: 바로 강해지고 회복하며 고리와 카드가 뜬다")
	m.hud.toasts.clear(); for i in 3: m.hud.junk(Loot.plain("boot", 0, m.v.rng), 50)
	ok(m.hud.toasts.size() == 1 and m.hud.toasts[0].sold == [3, 150], "잇달아 정리한 장비는 카드 한 장에 더한다")
	m.bot = true; m.on_act("retry", 2); ok(m.v.run.tier == 2 and m.ui.now in ["", "relics"], "바로 다시 도전")
	done += 1
