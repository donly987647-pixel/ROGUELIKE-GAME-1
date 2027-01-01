class_name Loot
extends RefCounted
# 등급 추첨과 아이템 생성. 화면도 저장도 모른다.

# 영웅부터는 이름 있는 장비다. 전설 이상을 m배로, 전설에 add를 더하고 늘어난 몫은 가장 낮은 등급부터 뺀다
static func lift(o: Array, m: float, add := 0.0) -> Array:
	var over := add
	for i in range(4, o.size()):
		over += o[i] * (m - 1)
		o[i] *= m
	o[4] += add
	for i in 4:
		var cut := minf(o[i], over)
		o[i] -= cut
		over -= cut
	if over > 0: # 낮은 등급이 바닥나면 전설부터 100%에 맞춘다
		for i in range(4, o.size()):
			var cut := minf(o[i], over)
			o[i] -= cut
			over -= cut
	return o
# 장비 등급별 확률(%)
static func odds(src: String, tier := 1, luck := 0.0, pity := 0) -> Array:
	return rein(src, raw(src, tier, luck, pity))
static func raw(src: String, tier: int, luck: float, pity: int) -> Array: return lift(D.DROP[src].duplicate(), D.leg_mul(tier) * (1.0 + luck / 100.0), minf(D.PITY_MAX, pity * D.PITY_STEP))
static func tops(o: Array) -> float: return o.slice(4).reduce(func(a, b): return a + b, 0.0)
static func spill(src: String, tier: int, luck: float, pity: int) -> float: # 전설의 천장을 넘은 행운
	var base: Array = D.DROP[src]
	if tops(base) >= D.cap(src)[0]: return 0.0 # 본디 전설 이상만 주는 곳
	var m := D.leg_mul(tier) * (1.0 + luck / 100.0)
	return maxf(0, tops(base) * m + minf(D.PITY_MAX, pity * D.PITY_STEP) - D.cap(src)[0])
static func extra(over: float) -> float: return minf(D.SPILL_MAX, over / D.SPILL) # 그 행운으로 품질을 더 뽑는 횟수
static func rein(src: String, o: Array) -> Array: # 전설 이상을 천장에 맞춘다. 신화 이상은 행운만큼 그대로 오르고 전설이 자리를 내준다
	var all := tops(o)
	var cap := D.cap(src)
	if all <= cap[0] or tops(D.DROP[src]) >= cap[0]: return o
	var left: float = 100.0 - cap[0]
	for i in [3, 2, 1, 0]: # 남는 자리는 높은 등급부터 본디 몫만큼. 행운이 늘어 나쁜 것이 되살아나는 일은 없다
		o[i] = minf(left, D.DROP[src][i])
		left -= o[i]
	var myth: float = o[6] + o[7] + o[8]
	var k := minf(1.0, cap[2] / myth)
	for i in [6, 7, 8]: o[i] *= k
	o[5] = minf(o[5], cap[1])
	o[4] = cap[0] - o[5] - myth * k
	return o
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
static func roll(src: String, tier: int, act: int, luck: float, pity: int, rng: RandomNumberGenerator, lv := 0, land := -1, boss := "") -> Dictionary:
	var r := rarity(src, tier, luck, pity, rng)
	if lv == 0: lv = D.ilv(tier, act)
	var q := quality(rng, src in D.FINE, extra(spill(src, tier, luck, pity)))
	if r >= 3: return unique(pick_unique(src, r, tier, act if land < 0 else land, rng, boss), lv, rng, q)
	return plain(D.SLOTS[rng.randi() % D.SLOTS.size()], r, lv, rng, "", q)
static func quality(rng: RandomNumberGenerator, twice := false, more := 0.0) -> int: # 만듦새 추첨
	var o := 0
	for i in (2 if twice else 1) + int(more) + int(rng.randf() < fmod(more, 1)): o = maxi(o, pull(D.QUAL.map(func(x): return x[2]), rng))
	return o

static func pick_unique(src: String, r: int, tier: int, land: int, rng: RandomNumberGenerator, boss := "") -> String:
	var pool := "any"
	if r == 3: pool = "any" # 영웅은 어디서나
	elif r >= 7: pool = ["ancient", "origin"][r - 7]
	elif src == "boss" and rng.randf() < own_rate(r, land, boss): pool = own_pool(r, land, boss)
	elif src == "shop" and rng.randf() < D.SHOP_OWN: pool = "shop"
	elif src != "shop" and r == 4 and rng.randf() < D.SET_OWN: 
		var sets := [land + 1 if land < D.SKY else 6]
		for k in D.SET_TIER: if tier >= D.SET_TIER[k]: sets.append(k)
		pool = "set%d" % sets[rng.randi() % sets.size()]
	elif tier >= D.DEEP_TIER and rng.randf() < D.DEEP_OWN: pool = "deep"
	var c := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == pool and D.UNIQ[k].r == r)
	var id: String = c[rng.randi() % c.size()]
	if arm and pool in ["any", "shop", "deep"] and D.UNIQ[id].slot == "weapon" and D.UNIQ[id].k != arm and rng.randf() < .6:
		var mine := c.filter(func(k): return D.UNIQ[k].get("k", "") == arm)
		if mine: return mine[rng.randi() % mine.size()]
	return id

static func own_rate(r: int, land: int, boss: String) -> float: return D.LAND_OWN if r == 4 and own_pool(r, land, boss).begins_with("boss") else D.BOSS_OWN
static func own_pool(r: int, land: int, boss: String) -> String: # 그 보스만 주는 것, 없는 등급이면 그 지역 것
	if land >= D.NIGHT: return "night" if r == 6 else "any"
	var mine := "b_" + boss
	return mine if D.UNIQ.values().any(func(u): return u.src == mine and u.r == r) else "boss%d" % (land + 1)
static var arm := "" # 이 종류의 무기가 더 자주 나온다 (모험 중)
static func plain(slot: String, r: int, ilv: int, rng: RandomNumberGenerator, kind := "", q := 3) -> Dictionary:
	var it := {"slot": slot, "kind": kind, "q": q, "r": r, "ilv": ilv, "u": "", "plus": 0, "lock": false, "rr": 0, "x": rng.randi() % 3 if kind == "" else 0}
	if slot == "weapon" and kind == "": it.kind = arm if arm and rng.randf() < .6 else D.KINDS[rng.randi() % D.KINDS.size()]
	fill(it, rng)
	var l: Array = D.NAMES[it.kind if slot == "weapon" else slot]
	it.n = l[mini(r, 2)][it.x]
	if it.aff: it.n = D.PRE[it.aff[0][0]] + " " + it.n
	return it

static func unique(id: String, ilv: int, rng: RandomNumberGenerator, q := 3) -> Dictionary:
	var u: Dictionary = D.UNIQ[id]
	var it := {"slot": u.slot, "kind": u.get("k", ""), "q": q, "r": u.r, "ilv": ilv, "u": id, "plus": 0, "lock": false, "rr": 0, "n": u.n}
	fill(it, rng)
	return it

static func fill(it: Dictionary, rng: RandomNumberGenerator) -> void:
	it.base = {}
	var b: Dictionary = D.BASE[it.kind if it.slot == "weapon" else it.slot]
	for k in b: it.base[k] = maxi(1, roundi(b[k] * D.grow(it.ilv) * D.RAR_MUL[it.r] * D.QUAL[D.q(it)][1] * rng.randf_range(.97, 1.03)))
	it.aff = []
	for i in D.AFF_N[it.r]: it.aff.append(affix(it, rng))

static func affix(it: Dictionary, rng: RandomNumberGenerator, skip := "") -> Array:
	var used: Array = it.aff.map(func(a): return a[0])
	var free := D.AFFIX.keys().filter(func(k): return k not in used and k != skip)
	var k: String = free[rng.randi() % free.size()]
	return [k, sized(it, k, rng.randf_range(D.AFFIX[k][0], D.AFFIX[k][1]))]
static func sized(it: Dictionary, k: String, v: float) -> int: # 장비의 등급과 레벨과 품질에 맞춘 옵션 값
	if D.STAT[k][1]: v *= 1.0 + .1 * maxi(0, it.r - 3) * .7
	else: v *= D.grow(it.ilv) * D.RAR_MUL[it.r]
	return maxi(1, roundi(v * D.QUAL[D.q(it)][1]))
static func luck(it: Dictionary, a: Array) -> float: # 이 옵션이 나올 수 있는 값 가운데 어디쯤인가 (0 ~ 1)
	var lo := sized(it, a[0], D.AFFIX[a[0]][0])
	var hi := sized(it, a[0], D.AFFIX[a[0]][1])
	return 1.0 if hi <= lo else clampf((a[1] - lo) / float(hi - lo), 0, 1)
