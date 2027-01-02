class_name Loot
extends RefCounted
# 등급 추첨과 아이템 생성. 화면도 저장도 모른다.

# 고대부터는 이름 있는 장비다. 유적 등급 이상을 m배로, 유적에 add를 더하고 늘어난 몫은 가장 낮은 등급부터 뺀다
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
	if over > 0: # 낮은 등급이 바닥나면 유적 등급부터 100%에 맞춘다
		for i in range(4, o.size()):
			var cut := minf(o[i], over)
			o[i] -= cut
			over -= cut
	return o
# 장비 등급별 확률(%)
static func odds(src: String, luck := 0.0, pity := 0) -> Array:
	return rein(src, raw(src, luck, pity))
static func raw(src: String, luck: float, pity: int) -> Array: return lift(D.DROP[src].duplicate(), 1.0 + luck / 100.0, minf(D.PITY_MAX, pity * D.PITY_STEP))
static func tops(o: Array) -> float: return o.slice(4).reduce(func(a, b): return a + b, 0.0)
static func spill(src: String, luck: float, pity: int) -> float: # 유물의 천장을 넘은 행운
	var base: Array = D.DROP[src]
	if tops(base) >= D.cap(src)[0]: return 0.0 # 본디 유적 등급 이상만 주는 곳
	var m := 1.0 + luck / 100.0
	return maxf(0, tops(base) * m + minf(D.PITY_MAX, pity * D.PITY_STEP) - D.cap(src)[0])
static func extra(over: float) -> float: return minf(D.SPILL_MAX, over / D.SPILL) # 그 행운으로 품질을 더 뽑는 횟수
static func rein(src: String, o: Array) -> Array: # 유적 등급 이상을 천장에 맞춘다. 전설 이상은 행운만큼 그대로 오르고 유적이 자리를 내준다
	var all := tops(o)
	var cap := D.cap(src)
	if all <= cap[0] or tops(D.DROP[src]) >= cap[0]: return o
	var left: float = 100.0 - cap[0]
	for i in [3, 2, 1, 0]: # 남는 자리는 높은 등급부터 본디 몫만큼. 행운이 늘어 나쁜 것이 되살아나는 일은 없다
		o[i] = minf(left, D.DROP[src][i])
		left -= o[i]
	var myth: float = o[6] + o[7] + o[8] + o[9]
	var k := minf(1.0, cap[2] / myth)
	for i in [6, 7, 8, 9]: o[i] *= k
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
static func rarity(src: String, luck: float, pity: int, rng: RandomNumberGenerator) -> int: return pull(odds(src, luck, pity), rng)

# src: mob elite chest boss pull. act는 0부터, land는 지역 (없으면 막과 같다)
static func roll(src: String, act: int, luck: float, pity: int, rng: RandomNumberGenerator, land := -1, boss := "") -> Dictionary:
	var r := rarity(src, luck, pity, rng)
	var q := quality(rng, src in D.FINE, extra(spill(src, luck, pity)))
	if r >= 3: return unique(pick_unique(src, r, act if land < 0 else land, rng, boss), rng, q)
	return plain(D.SLOTS[rng.randi() % D.SLOTS.size()], r, rng, "", q)
static func quality(rng: RandomNumberGenerator, twice := false, more := 0.0) -> int: # 만듦새 추첨
	var o := 0
	for i in (2 if twice else 1) + int(more) + int(rng.randf() < fmod(more, 1)): o = maxi(o, pull(D.QUAL.map(func(x): return x[2]), rng))
	return o

static func pick_unique(src: String, r: int, land: int, rng: RandomNumberGenerator, boss := "") -> String:
	var pool := "any"
	if src == "elite" and boss in D.CHIEF and r <= 6 and rng.randf() < D.ELITE_OWN: # 고유 정예만 주는 것
		var own := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == "e_" + boss and D.UNIQ[k].r == r)
		if own: return own[rng.randi() % own.size()]
	if r == 3: pool = "any" # 고대 등급은 어디서나
	elif r >= 7: pool = ["ancient", "myth", "origin"][r - 7]
	elif src == "boss" and rng.randf() < own_rate(r, land, boss): pool = own_pool(r, land, boss)
	elif src == "pull" and rng.randf() < D.PULL_OWN: pool = "shop"
	elif r == 4 and rng.randf() < D.SET_OWN: 
		var sets := [land + 1 if land < D.SKY else 6]
		sets.append_array(D.SET_ANY)
		pool = "set%d" % sets[rng.randi() % sets.size()]
	elif rng.randf() < D.DEEP_OWN: pool = "deep"
	var c := D.UNIQ.keys().filter(func(k): return D.UNIQ[k].src == pool and D.UNIQ[k].r == r)
	var id: String = c[rng.randi() % c.size()]
	if arm and pool in ["any", "shop", "deep"] and D.UNIQ[id].slot == "weapon" and D.UNIQ[id].k != arm and rng.randf() < .6:
		var mine := c.filter(func(k): return D.UNIQ[k].get("k", "") == arm)
		if mine: return mine[rng.randi() % mine.size()]
	return id

static func own_rate(r: int, land: int, boss: String) -> float: return 1.0 if land >= D.NIGHT else D.LAND_OWN if r == 4 and own_pool(r, land, boss).begins_with("boss") else D.BOSS_OWN
static func own_pool(r: int, land: int, boss: String) -> String: # 그 보스만 주는 것, 없는 등급이면 그 지역 것
	if land >= D.NIGHT: return "night" if r == 6 else "any"
	var mine := "b_" + boss
	return mine if D.UNIQ.values().any(func(u): return u.src == mine and u.r == r) else "boss%d" % (land + 1)
static var arm := "" # 이 종류의 무기가 더 자주 나온다 (모험 중)
static func plain(slot: String, r: int, rng: RandomNumberGenerator, kind := "", q := 3, x := -1) -> Dictionary: # x: 생김새
	var it := {"slot": slot, "kind": kind, "q": q, "r": r, "u": "", "plus": 0, "lock": false, "rr": 0, "x": x if x >= 0 else rng.randi() % D.LOOK.size() if kind == "" else 0}
	if slot == "weapon" and kind == "": it.kind = arm if arm and rng.randf() < .6 else D.KINDS[rng.randi() % D.KINDS.size()]
	fill(it, rng)
	var l: Array = D.NAMES[it.kind if slot == "weapon" else slot]
	it.n = l[mini(r, 2)][it.x]
	if it.aff: it.n = D.PRE[it.aff[0][0]] + " " + it.n
	return it

static func starter(kind: String, rng: RandomNumberGenerator) -> Dictionary: # 처음 쥐여 주는 무기. 종류만 다르고 값어치는 모두 같다
	var it := plain("weapon", 0, rng, kind)
	it.aff = [["heal", 1]]
	it.n = D.PRE.heal + " " + D.NAMES[kind][0][it.x]
	it.gift = true # 팔지도 합치지도 못한다
	return it
static func given(it: Dictionary) -> bool: return it.get("gift", false)

static func unique(id: String, rng: RandomNumberGenerator, q := 3) -> Dictionary:
	var u: Dictionary = D.UNIQ[id]
	var it := {"slot": u.slot, "kind": u.get("k", ""), "q": q, "r": u.r, "u": id, "plus": 0, "lock": false, "rr": 0, "n": u.n}
	fill(it, rng)
	return it

static func fill(it: Dictionary, rng: RandomNumberGenerator) -> void:
	ground(it)
	it.aff = []
	for i in D.AFF_N[it.r]: it.aff.append(affix(it, rng))

static func ground(it: Dictionary) -> void: # 기본 능력치. 등급과 랭크가 같으면 언제나 같다
	it.base = {}
	var b: Dictionary = D.BASE[it.kind if it.slot == "weapon" else it.slot]
	for k in b:
		var x := 0
		for i in D.q(it) + 1: x = maxi(x + 1, roundi(b[k] * D.RAR_MUL[it.r] * D.QUAL[i][1])) # 작은 숫자도 랭크가 오를 때마다 적어도 1은 오른다
		it.base[k] = x

static func affix(it: Dictionary, rng: RandomNumberGenerator, skip := "") -> Array:
	var used: Array = it.aff.map(func(a): return a[0])
	var free := D.AFFIX.keys().filter(func(k): return k not in used and k != skip)
	var k: String = free[rng.randi() % free.size()]
	return [k, sized(it, k, rng.randf_range(D.AFFIX[k][0], D.AFFIX[k][1]))]
static func sized(it: Dictionary, k: String, v: float) -> int: # 장비의 등급과 랭크에 맞춘 옵션 값
	if D.STAT[k][1]: v *= 1.0 + .1 * maxi(0, it.r - 3) * .7
	else: v *= D.RAR_MUL[it.r]
	return maxi(1, roundi(v * D.QUAL[D.q(it)][1]))
static func luck(it: Dictionary, a: Array) -> float: # 이 옵션이 나올 수 있는 값 가운데 어디쯤인가 (0 ~ 1)
	var lo := sized(it, a[0], D.AFFIX[a[0]][0])
	var hi := sized(it, a[0], D.AFFIX[a[0]][1])
	return 1.0 if hi <= lo else clampf((a[1] - lo) / float(hi - lo), 0, 1)
