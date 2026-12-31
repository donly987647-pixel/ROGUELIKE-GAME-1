class_name Vault
extends RefCounted
# 재산과 저장. 확정된 것은 save, 한 판 동안의 것은 run에 있다.
# 막 보스를 잡으면 secure(), 죽거나 포기하면 lose().
const VER := 1
var path := "user://dessert.json"
var save := {}
var run := {} # 비어 있으면 마을
var rng := RandomNumberGenerator.new()

func _init(file := "") -> void:
	if file: path = file
	rng.randomize()
	load_file()

static func blank() -> Dictionary:
	return {"v": VER, "gold": 0, "mats": 0, "items": [], "equip": {}, "tier": 1, "last": 1, "pity": 0, "codex": {}, "relics": {}, "next": 1, "run": {},
		"runs": 0, "wins": 0, "kills": 0, "opt": {"shake": true, "sound": true, "music": true, "low": false, "auto": true}, "seen": false,
		"stash": [], "stash_up": 0, "costume": "chef", "costumes": {"chef": 1}, "n": {}}

# ---------- 파일 ----------
func load_file() -> void:
	save = blank()
	run = {}
	var got := false
	for p in [path, path + ".bak"]:
		if not FileAccess.file_exists(p): continue
		var j := JSON.new()
		if j.parse(FileAccess.get_file_as_string(p)) == OK and j.data is Dictionary and j.data.get("items") is Array and j.data.get("equip") is Dictionary:
			var d: Dictionary = tidy(j.data)
			var opt: Dictionary = save.opt
			opt.merge(d.get("opt", {}), true)
			save.merge(d, true)
			save.opt = opt
			run = save.run.duplicate(true)
			if not d.has("stash"): upgrade()
			got = true
			break
	if not got:
		for k in ["sword", "bow", "great"]:
			var it := Loot.plain("weapon", 0, 1, rng, k)
			own(it)
			if k == "sword": save.equip.weapon = it.id

func upgrade() -> void: # 마을과 창고가 없던 때의 저장: 넘치는 장비는 창고로, 지난 업적은 인정한다
	save.stash_up = clampi(ceili((save.items.size() - D.BAG - D.STASH) / float(D.STASH_UP)), 0, D.STASH_MAX)
	settle()
	if save.wins > 0 or save.tier > 1: for i in 3: save.n["boss%d" % i] = 1
	if save.items.any(func(i): return i.r >= 5): save.n.myth = 1

static func tidy(v): # JSON은 모든 수를 실수로 읽는다
	if v is float and v == floorf(v) and absf(v) < 9e15: return int(v)
	if v is Array: return v.map(func(x): return tidy(x))
	if v is Dictionary:
		var o := {}
		for k in v: o[k] = tidy(v[k])
		return o
	return v

func write() -> void: # save.run은 마지막 checkpoint 그대로다
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if not f: return
	f.store_string(JSON.stringify(save))
	f.close()
	var a := DirAccess.open(path.get_base_dir())
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"): a.remove(path + ".bak")
		a.rename(path, path + ".bak")
	a.rename(path + ".tmp", path)

func checkpoint() -> void: # 방의 시작 상태를 남긴다. 앱을 끄면 여기서 이어진다
	save.run = run.duplicate(true)
	write()

func own(it: Dictionary) -> void:
	stamp(it)
	save.items.append(it)
	save.codex[D.page(it)] = int(save.codex.get(D.page(it), 0)) + 1

func stamp(it: Dictionary) -> void:
	if not it.has("id"):
		it.id = save.next
		save.next += 1

# ---------- 한 판 ----------
func begin(tier: int) -> void:
	save.last = tier
	save.runs += 1
	run = {"tier": tier, "act": 0, "room": 0, "kind": "fight", "phase": "room", "gold": 0, "mats": 0, "bag": [], "worn": save.equip.duplicate(), "relics": {}, "hp": 0.0, "ult": 0.0,
		"pity": save.pity, "shop": [], "shops": 0, "once": {}, "revived": false, "kills": 0, "time": 0.0, "won": [], "wong": 0}
	run.hp = stats().hp
	checkpoint()

func drop(src: String) -> Dictionary: # 추첨과 불운 보정
	var it := Loot.roll(src, run.tier, run.act, stats().luck, run.pity, rng)
	if src != "shop": run.pity = 0 if it.r >= 3 else run.pity + 1
	stamp(it)
	return it

func take(it: Dictionary) -> void:
	run.bag.append(it)
	save.codex[D.page(it)] = int(save.codex.get(D.page(it), 0)) + 1

# 막 보스 처치: 미확정분이 모두 내 것이 된다. 얻은 내역을 돌려준다
func secure() -> Dictionary:
	var got := {"gold": run.gold, "mats": run.mats, "items": run.bag.duplicate(), "melted": 0}
	save.gold += run.gold
	save.mats += run.mats
	save.items.append_array(run.bag)
	save.equip = run.worn.duplicate()
	save.pity = run.pity
	run.won.append_array(run.bag.map(func(i): return i.id))
	run.wong += run.gold
	run.gold = 0
	run.mats = 0
	run.bag = []
	count("boss%d" % run.act)
	if got.items.any(func(i): return i.r >= 5): count("myth")
	got.merge(settle(), true)
	return got

func settle() -> Dictionary: # 가방이 넘치면 낮은 등급부터 창고로, 창고도 차면 분해한다
	var o := {"stashed": 0, "melted": 0}
	var over: int = save.items.size() - D.BAG
	if over <= 0: return o
	var l: Array = save.items.filter(func(i): return i.id not in worn().values() and i.id not in save.equip.values())
	l.sort_custom(func(a, b): return a.r < b.r if a.r != b.r else a.ilv < b.ilv)
	for it in l:
		if over <= 0: break
		if store(it.id): o.stashed += 1
		else:
			if it.lock: continue
			salvage(it.id)
			o.melted += 1
		over -= 1
	return o

# 죽음·포기: 이번 막의 미확정분만 잃는다
func lose() -> Dictionary:
	var lost := {"gold": run.gold, "mats": run.mats, "items": run.bag.duplicate()}
	var mine: Array = save.items.map(func(i): return i.id)
	for s in run.worn:
		if run.worn[s] in mine: save.equip[s] = run.worn[s]
	# 전설을 얻고 잃었다면 보정은 얻기 전으로, 아니면 쌓인 만큼 남는다
	save.pity = maxi(save.pity, run.pity)
	leave()
	return lost

func leave() -> void:
	if run:
		save.kills += run.kills
		run = {}
	save.run = {}
	write()

func win() -> bool: # 3막 클리어. 새 난이도가 열리면 true
	save.wins += 1
	var up: bool = run.tier >= save.tier
	if up: save.tier = run.tier + 1
	return up

# ---------- 장비 ----------
func worn() -> Dictionary: return run.worn if run else save.equip
func unsafe(id: int) -> bool: return run and run.bag.any(func(i): return i.id == id)

func find(id) -> Dictionary:
	if run:
		for i in run.bag: if i.id == id: return i
	for i in save.items: if i.id == id: return i
	return {}

func seek(id) -> Dictionary: # 창고까지 찾는다
	for i in save.stash: if i.id == id: return i
	return find(id)

func at(slot: String) -> Dictionary: return find(worn().get(slot, -1))

func equip(id: int) -> void:
	var it := find(id)
	if not it: return
	var before: float = stats().hp
	worn()[it.slot] = id
	if run: run.hp = clampf(run.hp / before, 0, 1) * stats().hp
	else: write()

func gear(it: Dictionary) -> Dictionary: # 강화까지 더한 장비 한 점의 능력치
	var o := {}
	for k in it.base: o[k] = roundi(it.base[k] * (1.0 + D.PLUS_UP * it.plus))
	for a in it.aff: o[a[0]] = o.get(a[0], 0) + a[1]
	return o

func kit() -> Dictionary: # 부위 → 낀 장비
	var o := {}
	for s in D.SLOTS: o[s] = at(s)
	return o

func better(it: Dictionary, k: Dictionary, now: int) -> bool: # 바꿔 끼면 강해지는가. 무기는 같은 종류끼리만 견준다
	if it.slot == "weapon" and k.weapon and k.weapon.kind != it.kind: return false
	return power(stats(it, k)) > now

func all() -> Array: return (run.bag + save.items) if run else save.items

func best_set() -> int: # 가장 강한 조합으로 갈아입고 바꾼 개수를 준다. 세트를 맞춘 경우도 견준다
	var now := kit()
	var top := climb(now.duplicate())
	for k in D.SETS:
		var o := now.duplicate()
		for s in D.SLOTS:
			var l := all().filter(func(i): return i.slot == s and i.u and D.UNIQ[i.u].get("set", "") == k)
			l.sort_custom(func(a, b): return power(stats(a, now)) > power(stats(b, now)))
			if l: o[s] = l[0]
		o = climb(o)
		if power(stats({}, o)) > power(stats({}, top)): top = o
	var n := 0
	for s in D.SLOTS:
		if top[s] and top[s].id != now[s].get("id", -1):
			equip(top[s].id)
			n += 1
	return n
func climb(k: Dictionary) -> Dictionary: # 한 점씩 더 나은 것으로 바꿔 올라간다
	for turn in 2:
		for it in all(): if better(it, k, power(stats({}, k))): k[it.slot] = it
	return k

func stats(swap := {}, eq := {}) -> Dictionary: # swap: 비교용으로 바꿔 낄 장비, eq: 미리 찾아 둔 kit()
	var s := {"atk": 8, "hp": 100, "armor": 0, "heal": 0, "crit": 5, "critd": 50, "aspd": 0, "mspd": 0, "skill": 0, "cdr": 0, "gold": 0, "luck": 0, "guard": 0, "atkp": 0, "hpp": 0, "all": 0, "kill": 0, "dashr": 0, "rest": 0, "fx": {}, "sets": {}, "kind": "sword"}
	for slot in D.SLOTS:
		var it: Dictionary = swap if swap and swap.slot == slot else eq[slot] if eq else at(slot)
		if not it: continue
		var g := gear(it)
		for k in g: s[k] += g[k]
		if it.u:
			var u: Dictionary = D.UNIQ[it.u]
			gift(s, u)
			if u.has("set"): s.sets[u.set] = s.sets.get(u.set, 0) + 1
		if slot == "weapon": s.kind = it.kind
	for k in s.sets:
		for n in [2, 4]:
			if s.sets[k] < n: continue
			var o: Dictionary = D.SETS[k][n]
			for x in o.s: s[x] += o.s[x]
			for x in o.fx: s.fx[x] = s.fx.get(x, 0) + 1
	if run:
		for b in run.relics:
			var o: Dictionary = D.RELIC[b]
			gift(s, o, run.relics[b])
	gift(s, D.COSTUME[save.costume])
	s.atk *= 1.0 + s.atkp / 100.0
	s.hp *= 1.0 + s.hpp / 100.0
	for k in D.CAP: s[k] = minf(s[k], D.CAP[k])
	return s

static func gift(s: Dictionary, o: Dictionary, n := 1) -> void: # 유물·장비·코스튬의 능력치와 효과를 얹는다
	for k in o.get("s", {}): s[k] += o.s[k] * n
	for k in D.powers(o): s.fx[k] = s.fx.get(k, 0) + 1

static func power(s: Dictionary) -> int: # 한눈에 견주는 전투력
	var dps: float = s.atk * (1 + s.crit / 100.0 * s.critd / 100.0) * (1 + s.aspd / 100.0) * (1 + s.skill / 300.0 + s.cdr / 200.0)
	dps *= 1 + s.all / 100.0
	return roundi(dps * 6 + s.hp * .6 + s.armor * 2.0 + s.fx.size() * dps * .8)

func relic(id: String) -> void:
	var a: float = stats().hp
	run.relics[id] = int(run.relics.get(id, 0)) + 1
	save.relics[id] = int(save.relics.get(id, 0)) + 1
	var b: float = stats().hp
	run.hp = minf(b, run.hp + maxf(0, b - a))

func relic_choices(src: String) -> Array: # 등급을 먼저 뽑고 그 등급에서 하나. 그 등급을 다 모았으면 가까운 등급으로
	var st := stats()
	var o := []
	for i in (4 if st.fx.has("four") else 3):
		var r := Loot.pull(Loot.relic_odds(src, st.luck), rng)
		for gap in [0, -1, 1, -2, 2, -3, 3, -4, 4, -5, 5]:
			var l := D.RELIC.keys().filter(func(k): return D.RELIC[k].r == r + gap and k not in o and int(run.relics.get(k, 0)) < D.RELIC[k].m)
			if l:
				o.append(l[rng.randi() % l.size()])
				break
	return o

# ---------- 마을 ----------
func plus_cost(it: Dictionary) -> Array:
	return [roundi(35 * D.grow(it.ilv) * (it.plus + 1) * (1 + .5 * it.r)), (1 + it.r) * (1 + it.plus / 2)]
func reroll_cost(it: Dictionary) -> Array:
	return [roundi(60 * D.grow(it.ilv) * (1 + .5 * it.r) * pow(1.5, mini(it.rr, 12))), 2 + it.r * 2]
func can_pay(c: Array) -> bool: return save.gold >= c[0] and save.mats >= c[1]
func pay(c: Array) -> void:
	save.gold -= c[0]
	save.mats -= c[1]

func enhance(id: int) -> int: # 1 성공, 0 실패, -1 불가. 실패해도 장비는 그대로다
	var it := find(id)
	if run or not it or it.plus >= D.PLUS.size() or not can_pay(plus_cost(it)): return -1
	pay(plus_cost(it))
	var ok: bool = rng.randf() * 100 < D.PLUS[it.plus]
	if ok: it.plus += 1
	write()
	return 1 if ok else 0

func move_cost(it: Dictionary, n: int) -> int: return roundi(60 * D.grow(it.ilv) * n)
func move_plus(id: int) -> bool: # 낀 장비의 강화를 새 장비로 옮긴다. 원래 것은 +0이 된다
	var it := find(id)
	if run or not it: return false
	var old := at(it.slot)
	if not old or old.id == id or old.plus <= it.plus or save.gold < move_cost(it, old.plus): return false
	save.gold -= move_cost(it, old.plus)
	it.plus = old.plus
	old.plus = 0
	write()
	return true

func reroll(id: int, i: int) -> bool:
	var it := find(id)
	if run or not it or i >= it.aff.size() or not can_pay(reroll_cost(it)): return false
	pay(reroll_cost(it))
	var old: String = it.aff[i][0]
	it.aff[i] = Loot.affix(it, rng, old) # 원래 옵션은 다시 나오지 않는다
	it.rr += 1
	write()
	return true

func salvage(id: int) -> int: # 착용·잠금 장비는 분해하지 않는다
	for i in save.items.size():
		var it: Dictionary = save.items[i]
		if it.id != id: continue
		if it.lock or id in save.equip.values() or (run and id in run.worn.values()): return 0
		var m: int = D.MATS[it.r] + it.plus * (it.r + 1)
		save.items.remove_at(i)
		save.mats += m
		return m
	return 0

func salvage_all(r: int) -> int: # r 등급 이하 모두
	var m := 0
	for it in save.items.duplicate(): if it.r <= r: m += salvage(it.id)
	write()
	return m

# ---------- 팔기 ----------
var sold := [] # 되살 수 있는 최근 물건 [장비, 값]
func value(it: Dictionary) -> int: return roundi(D.PRICE[it.r] * D.SELL * D.grow(it.ilv) * (1 + .15 * it.plus))
func safe(it: Dictionary) -> bool: return it.lock or it.id in save.equip.values()
func sell(id: int) -> int:
	var it := find(id)
	if run or not it or safe(it): return 0
	var g := value(it)
	save.items.erase(it)
	save.gold += g
	sold.push_front([it, g])
	if sold.size() > 8: sold.pop_back()
	count("sold")
	write()
	return g
func sell_all(r: int) -> int: # r 등급 이하 모두
	var g := 0
	for it in save.items.duplicate(): if it.r <= r: g += sell(it.id)
	return g
func rebuy(i: int) -> bool:
	if i >= sold.size() or save.gold < sold[i][1] or save.items.size() >= D.BAG: return false
	save.gold -= sold[i][1]
	save.items.append(sold[i][0])
	sold.remove_at(i)
	write()
	return true

# ---------- 창고 ----------
func room() -> int: return D.STASH + D.STASH_UP * save.stash_up
func store(id: int) -> bool: # 가방에서 창고로
	var it := find(id)
	if not it or it.id in worn().values() or it.id in save.equip.values() or save.stash.size() >= room(): return false
	save.items.erase(it)
	save.stash.append(it)
	return true
func fetch(id: int) -> bool: # 창고에서 가방으로
	if save.items.size() >= D.BAG: return false
	for it in save.stash:
		if it.id != id: continue
		save.stash.erase(it)
		save.items.append(it)
		return true
	return false
func widen_cost() -> int: return roundi(400 * pow(1.7, save.stash_up))
func widen() -> bool:
	if save.stash_up >= D.STASH_MAX or save.gold < widen_cost(): return false
	save.gold -= widen_cost()
	save.stash_up += 1
	write()
	return true

# ---------- 코스튬 ----------
func count(k: String) -> void: save.n[k] = int(save.n.get(k, 0)) + 1
func tally(k: String) -> int: # 해금 기록
	match k:
		"kills", "tier": return save[k]
		"relics": return save.relics.size()
		"gear": return save.codex.keys().filter(func(i): return Atlas.AT.has("i_" + i)).size()
	return int(save.n.get(k, 0))
func news() -> Array: # 새로 풀린 코스튬
	var l := []
	for id in D.COSTUME:
		var o: Dictionary = D.COSTUME[id]
		if save.costumes.has(id) or o.has("cost") or tally(o.need[0]) < o.need[1]: continue
		save.costumes[id] = 1
		l.append(id)
	if l: write()
	return l
func buy_costume(id: String) -> bool:
	var c: int = D.COSTUME[id].get("cost", 0)
	if c == 0 or save.costumes.has(id) or save.gold < c: return false
	save.gold -= c
	save.costumes[id] = 1
	write()
	return true
func put_on(id: String) -> bool:
	if run or not save.costumes.has(id): return false
	save.costume = id
	write()
	return true

# ---------- 상점 (판 안) ----------
func price(it: Dictionary) -> int:
	return roundi(D.PRICE[it.r] * D.grow(it.ilv) * (.7 if stats().fx.has("haggle") else 1.0))
func purse() -> int: return run.gold + save.gold
func spend(n: int) -> bool: # 미확정 골드부터 쓴다
	if purse() < n: return false
	var a := mini(run.gold, n)
	run.gold -= a
	save.gold -= n - a
	return true
func stock() -> void:
	run.shop = []
	for i in 5: run.shop.append(drop("shop"))
func buy(i: int) -> bool:
	var it: Dictionary = run.shop[i]
	if not it or not spend(price(it)): return false
	run.shop[i] = {}
	take(it)
	checkpoint() # 확정 골드가 나갔으니 물건과 함께 저장한다
	return true
func restock_cost() -> int: return roundi(40 * D.grow(D.ilv(run.tier, run.act)) * (1 + int(run.once.get("restock", 0))))
func restock() -> bool:
	if not spend(restock_cost()): return false
	run.once.restock = int(run.once.get("restock", 0)) + 1
	stock()
	checkpoint()
	return true
