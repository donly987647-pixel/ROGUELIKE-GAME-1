class_name Run
extends RefCounted
# 방 순서. room 0~5는 방, 6은 보스

static func doors(run: Dictionary, rng: RandomNumberGenerator) -> Array: # 다음 문들의 종류
	var next: int = run.room + 1
	if next >= D.ROOMS: return ["boss"]
	if next == D.ROOMS - 1 and run.shops == 0: return ["shop"] # 막마다 상점 최소 한 번
	var w: Dictionary = D.ROOM_W.duplicate()
	for k in ["chest", "spring", "shop", "altar", "horde"]:
		if run.once.has(k) or run.kind == k: w.erase(k)
	if run.tier >= 2: w.elite *= 1.6
	if run.room == 0: w.erase("spring")
	var o := []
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
	if kind in ["chest", "spring", "shop", "altar", "horde"]: v.run.once[kind] = 1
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
	var n := 3 if run.room < 3 else 4
	var o := []
	if run.kind == "horde": # 작고 빠른 것들이 끝없이 몰려온다
		for i in 5:
			var w := []
			for j in 8 + mini(3, run.tier / 3): w.append([D.ACT[run.act].small[rng.randi() % 2], false])
			o.append(w)
		return o
	for i in n:
		var w := []
		for j in rng.randi_range(5, 7) + run.room / 2 + mini(4, run.tier / 2):
			var r := rng.randf()
			w.append([f[0] if r < .38 else f[1] if r < .68 else f[2] if r < .88 else f[3] , false])
		if run.kind == "elite" and i == n - 1:
			w.resize(maxi(3, w.size() - 2))
			w.append([f[rng.randi() % 4], true])
			if run.room >= 4: w.append([f[rng.randi() % 4], true])
		elif run.tier >= 2 and i == n - 1 and rng.randf() < .3: w.append([f[rng.randi() % 4], true])
		o.append(w)
	return o
