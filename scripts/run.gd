class_name Run
extends RefCounted
# 방 순서. room이 D.ROOMS면 보스

const ONCE := ["chest", "spring", "shop", "altar", "horde", "hold", "thief", "trap", "event"] # 막마다 한 번씩만
static func doors(run: Dictionary, rng: RandomNumberGenerator) -> Array: # 다음 문들의 종류
	var next: int = run.room + 1
	if next >= D.ROOMS: return ["boss"]
	var w: Dictionary = D.ROOM_W.duplicate()
	for k in ONCE:
		if run.once.has(k) or run.kind == k: w.erase(k)
	if run.tier >= 2: w.elite *= 1.6
	if run.room == 0: w.erase("spring")
	var o := []
	if next == D.ROOMS - 1 and run.shops == 0: # 막마다 상점을 고를 기회가 있다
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
	v.run.act += 1
	v.run.room = 0
	v.run.kind = "fight"
	v.run.phase = "room"
	v.run.once = {}
	v.run.shops = 0
	v.run.shop = []
	v.run.hp = minf(v.stats().hp, v.run.hp + v.stats().hp * .5 * (.5 if v.run.tier >= 5 else 1.0))
	v.checkpoint()

# 이 방에 나올 적 무리들. 무리마다 [적 종류, 정예 여부]
static func waves(run: Dictionary, rng: RandomNumberGenerator) -> Array:
	var f: Array = D.ACT[run.act].foes
	var o := []
	if run.kind == "horde": # 작고 빠른 것들이 끝없이 몰려온다
		for i in 5:
			var w := []
			for j in 17 + mini(6, run.tier / 2): w.append([D.ACT[run.act].small[rng.randi() % 2], false])
			o.append(w)
		return o
	if run.kind == "hold": # 버티는 동안 조금씩 끝없이
		for i in D.HOLD * 2 / 5:
			var w := []
			for j in 6 + run.act + mini(4, run.tier / 2):
				var r := rng.randf()
				w.append([f[0] if r < .5 else f[1] if r < .84 else f[2] if r < .95 else f[3], false])
			o.append(w)
		return o
	for i in (2 if run.kind in ["thief", "trap"] else 3):
		var w := []
		for j in rng.randi_range(13, 16) + run.room + mini(6, run.tier / 2):
			var r := rng.randf()
			w.append([f[0] if r < .44 else f[1] if r < .74 else f[2] if r < .91 else f[3], false])
		if run.kind == "elite" and i == 2:
			w.resize(w.size() - 3)
			w.append([f[rng.randi() % 4], true])
			if run.room >= 2: w.append([f[rng.randi() % 4], true])
		elif run.tier >= 2 and i == 2 and rng.randf() < .3: w.append([f[rng.randi() % 4], true])
		o.append(w)
	return o
