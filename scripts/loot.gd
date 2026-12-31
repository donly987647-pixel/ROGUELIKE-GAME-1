class_name Loot
extends RefCounted
# 등급 추첨과 아이템 생성. 화면도 저장도 모른다.

# 전설 이상을 m배로, 전설에 add를 더하고 늘어난 몫은 가장 낮은 등급부터 뺀다
static func lift(o: Array, m: float, add := 0.0) -> Array:
	var over := add
	for i in range(3, o.size()):
		over += o[i] * (m - 1)
		o[i] *= m
	o[3] += add
	for i in 3:
		var cut := minf(o[i], over)
		o[i] -= cut
		over -= cut
	if over > 0: # 낮은 등급이 바닥나면 전설부터 100%에 맞춘다
		for i in range(3, o.size()):
			var cut := minf(o[i], over)
			o[i] -= cut
			over -= cut
	return o
# 장비 등급별 확률(%)
static func odds(src: String, tier := 1, luck := 0.0, pity := 0) -> Array:
	return lift(D.DROP[src].duplicate(), D.leg_mul(tier) * (1.0 + luck / 100.0), minf(D.PITY_MAX, pity * D.PITY_STEP))
# 유물 등급별 확률(%)
static func relic_odds(src: String, luck := 0.0) -> Array: return lift(D.RELIC_DROP[src].duplicate(), 1.0 + luck / 100.0)

static func pull(o: Array, rng: RandomNumberGenerator) -> int:
	var x := rng.randf() * 100.0
	for i in range(o.size() - 1, 0, -1):
		x -= o[i]
		if x < 0: return i
	for i in o.size(): if o[i] > 0: return i
	return 0
static func rarity(src: String, tier: int, luck: float, pity: int, rng: RandomNumberGenerator) -> int: return pull(odds(src, tier, luck, pity), rng)

# src: mob elite chest boss shop altar. act는 0부터, land는 지역 (없으면 막과 같다)
static func roll(src: String, tier: int, act: int, luck: float, pity: int, rng: RandomNumberGenerator, lv := 0, land := -1) -> Dictionary:
	var r := rarity(src, tier, luck, pity, rng)
	if lv == 0: lv = D.ilv(tier, act)
	if r >= 3: return unique(pick_unique(src, r, tier, act if land < 0 else land, rng), lv, rng)
	return plain(D.SLOTS[rng.randi() % 7], r, lv, rng)

static func pick_unique(src: String, r: int, tier: int, land: int, rng: RandomNumberGenerator) -> String:
	var pool := "any"
	if r == 6: pool = "origin"
	elif src == "boss" and rng.randf() < D.BOSS_OWN: pool = "boss%d" % (land + 1) if land < D.NIGHT else "night" if r == 5 else "any"
	elif src == "shop" and rng.randf() < D.SHOP_OWN: pool = "shop"
	elif src != "shop" and r == 3 and rng.randf() < D.SET_OWN: 
		var sets := [land + 1 if land < D.SKY else 6]
		for k in D.SET_TIER: if tier >= D.SET_TIER[k]: sets.append(k)
		pool = "set%d" % sets[rng.randi() % sets.size()]
	elif tier >= D.DEEP_TIER and rng.randf() < D.DEEP_OWN: pool = "deep"
	var c := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == pool and D.UNIQ[k].r == r)
	return c[rng.randi() % c.size()]

static func plain(slot: String, r: int, ilv: int, rng: RandomNumberGenerator, kind := "") -> Dictionary:
	var it := {"slot": slot, "kind": kind, "r": r, "ilv": ilv, "u": "", "plus": 0, "lock": false, "rr": 0, "x": rng.randi() % 3 if kind == "" else 0}
	if slot == "weapon" and kind == "": it.kind = D.KINDS[rng.randi() % D.KINDS.size()]
	fill(it, rng)
	var l: Array = D.NAMES[it.kind if slot == "weapon" else slot]
	it.n = l[mini(r, 2)][it.x]
	if it.aff: it.n = D.PRE[it.aff[0][0]] + " " + it.n
	return it

static func unique(id: String, ilv: int, rng: RandomNumberGenerator) -> Dictionary:
	var u: Dictionary = D.UNIQ[id]
	var it := {"slot": u.slot, "kind": u.get("k", ""), "r": u.r, "ilv": ilv, "u": id, "plus": 0, "lock": false, "rr": 0, "n": u.n}
	fill(it, rng)
	return it

static func fill(it: Dictionary, rng: RandomNumberGenerator) -> void:
	it.base = {}
	var b: Dictionary = D.BASE[it.kind if it.slot == "weapon" else it.slot]
	for k in b: it.base[k] = maxi(1, roundi(b[k] * D.grow(it.ilv) * D.RAR_MUL[it.r] * rng.randf_range(.92, 1.08)))
	it.aff = []
	for i in D.AFF_N[it.r]: it.aff.append(affix(it, rng))

static func affix(it: Dictionary, rng: RandomNumberGenerator, skip := "") -> Array:
	var used: Array = it.aff.map(func(a): return a[0])
	var free := D.AFFIX.keys().filter(func(k): return k not in used and k != skip)
	var k: String = free[rng.randi() % free.size()]
	var v := rng.randf_range(D.AFFIX[k][0], D.AFFIX[k][1])
	if D.STAT[k][1]: v *= 1.0 + .1 * maxi(0, it.r - 2) * .7
	else: v *= D.grow(it.ilv) * D.RAR_MUL[it.r]
	return [k, maxi(1, roundi(v))]
