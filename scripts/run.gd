class_name Run
extends RefCounted
# 방 순서. room이 D.ROOMS면 보스

const ONCE := ["chest", "spring", "shop", "horde", "hold", "thief", "trap", "event", "quarry", "dark", "rush", "wheel"] # 막마다 한 번씩만
static func doors(run: Dictionary, rng: RandomNumberGenerator) -> Array: # 다음 문들의 종류
	var next: int = run.room + 1
	if next >= D.rooms(run): return ["boss"]
	var w: Dictionary = D.ROOM_W.duplicate()
	for k in ONCE:
		if run.once.has(k) or run.kind == k: w.erase(k)
	if run.tier >= 2: w.elite *= 1.6
	if run.room == 0: w.erase("spring")
	var o := []
	if next == D.rooms(run) - 1 and run.shops == 0: # 막마다 상점을 고를 기회가 있다
		o.append("shop")
		w.erase("shop")
	while o.size() < 2:
		var all := 0.0
		for k in w: all += w[k]
		var x := rng.randf() * all
		for k in w:
			x -= w[k]
			if x < 0:
				o.append(k)
				w.erase(k)
				break
	return o

static func enter(v: Vault, kind: String) -> void:
	v.run.room += 1
	v.run.kind = kind
	v.run.phase = "room"
	if kind in ONCE: v.run.once[kind] = 1
	if kind == "event":
		var l := D.EVENT.keys().filter(func(k): return k not in v.run.met and v.fits(k))
		v.run.event = l[v.rng.randi() % l.size()] if l else "cake"
		v.run.met.append(v.run.event)
	if kind == "shop":
		v.run.shops += 1
		v.stock()
	v.checkpoint()

static func next_act(v: Vault) -> void:
	if v.run.get("deep", 0): # 탑: 세 땅을 돌고 돌며 오른다
		v.run.deep += 1
		v.run.act = (v.run.deep - 1) % 3
		if v.run.act == 0:
			v.run.tier += 1
			v.route()
	else: v.run.act += 1
	v.run.room = 0
	v.run.kind = "fight"
	v.run.phase = "room"
	v.run.once = {}
	v.run.shops = 0 if not v.run.get("deep", 0) else v.run.deep % 2 # 탑에서는 두 층에 한 번
	v.run.hp = minf(v.stats().hp, v.run.hp + v.stats().hp * .5 * D.MILD)
	v.checkpoint()

const GUEST := .34 # 놀러 온 적의 몫
static func elite(l: Dictionary, run: Dictionary, rng: RandomNumberGenerator) -> String: # 셋 가운데 둘은 그 막의 고유 정예. 같은 정예가 잇달아 나오지 않는다
	if rng.randf() > .7: return l.foes[rng.randi() % 5]
	var i: int = rng.randi() % l.chief.size()
	if l.chief[i] == run.get("led", ""): i = (i + 1 + rng.randi() % (l.chief.size() - 1)) % l.chief.size()
	run.led = l.chief[i]
	return l.chief[i]
# 이 방에 나올 적 무리들. 무리마다 [적 종류, 정예 여부]
static func waves(run: Dictionary, rng: RandomNumberGenerator) -> Array:
	var f: Array = D.here(run).foes
	var fresh: bool = run.act == 0 and run.room == 0 and run.get("deep", 0) < 2 # 첫 방은 네 가지만
	var guest: Array = D.here(run).more.duplicate() # 방마다 여섯 가운데 둘이 놀러 온다
	while guest.size() > 2: guest.remove_at(rng.randi() % guest.size())
	var one := func(r: float) -> String: # 가장 흔한 것부터 드문 것까지
		if not fresh:
			if r < GUEST: return guest[int(r / GUEST * 2)]
			r = (r - GUEST) / (1 - GUEST)
		var w := [.38, .25, .12, .07, .11, .07] if not fresh else [.44, .30, .17, .09]
		for i in w.size():
			r -= w[i]
			if r < 0: return f[i]
		return f[0]
	var o := []
	if run.kind == "horde": # 둥지 셋이 작고 빠른 것들을 쏟아 낸다. 사이사이로 떼가 덮친다
		for i in 4:
			var w := []
			if i == 0: for j in 3: w.append(["nest", false])
			for j in 15 + mini(6, run.tier / 2): w.append([D.here(run).small[rng.randi() % 2], false])
			if i: for j in 2 + int(run.tier >= 4): w.append([f[2 + rng.randi() % 3], false])
			o.append(w)
		return o
	if run.kind == "rush": # 시간 안에 먹어 치울 작은 것들
		for i in 9:
			var w := []
			for j in 14: w.append([D.here(run).small[rng.randi() % 2] if rng.randf() < .55 else f[rng.randi() % 2], false])
			o.append(w)
		return o
	if run.kind == "hold": # 버티는 동안 조금씩 끝없이
		for i in D.HOLD * 2 / 5:
			var w := []
			for j in 6 + run.act + mini(4, run.tier / 2):
				var r := rng.randf()
				if r > .85 and rng.randf() < .6: w.append([guest[j % 2], false])
				else: w.append([f[0] if r < .46 else f[1] if r < .78 else f[2] if r < .86 else f[3] if r < .9 else f[4] if r < .97 else f[5], false])
			o.append(w)
		return o
	for i in (2 if run.kind in ["thief", "trap", "quarry"] else 3):
		var w := []
		for j in rng.randi_range(15, 18) + run.room + mini(6, run.tier / 2):
			w.append([one.call(rng.randf()), false])
		if run.kind == "elite" and i == 2:
			w.resize(w.size() - 3)
			w.append([elite(D.here(run), run, rng), true])
			if run.room >= 2: w.append([elite(D.here(run), run, rng), true])
		elif run.tier >= 11 and i == 1: w.append([elite(D.here(run), run, rng), true])
		elif run.tier >= 2 and i == 2 and rng.randf() < .3: w.append([elite(D.here(run), run, rng), true])
		o.append(w)
	return o
