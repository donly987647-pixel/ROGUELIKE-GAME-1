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
	return {"v": VER, "gold": 0, "items": [], "equip": {}, "tier": 1, "last": 1, "pity": 0, "codex": {}, "relics": {}, "next": 1, "run": {},
		"runs": 0, "wins": 0, "kills": 0, "opt": {"shake": true, "sound": true, "music": true, "low": false, "auto": false, "melt": -1, "weak": false, "wear": true, "aim": "even", "view": 2, "grow": false}, "seen": false,
		"costume": "chef", "costumes": {"chef": 1}, "n": {}, "pulls": {}, "pack": "", "skill": {}, "pair": {}, "combo": {}, "won": {}, "fest": 0,
		"market": {}, "mild": 1, "xp": 0, "level": 1, "train": {}, "wanted": {}, "aim": "",
		"stone": 0, "scroll": 0, "egg": 0, "egg_pity": 0, "pet": "", "pets": {}, "skilled": {}, "rested": {}}

# ---------- 파일 ----------
func load_file() -> void:
	save = blank()
	run = {}
	var got := false
	had = false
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
			if run: run.merge({"arm": at("weapon").get("kind", ""), "met": [], "event": "", "mod": {}, "again": 0, "lunch": 0, "boss": [0, 0, 0], "land": [0, 1, 2], "moon": 0, "good": 0, "secret": false, "done": false, "wares": [], "xp": 0, "trophy": 0, "rested": 0, "stone": 0, "mast": 0, "banked": 0}) # 옛 저장의 모험
			for i in 3: # 첫 보스를 따로 세지 않던 옛 기록
				if not save.n.has("b_" + D.ACT[i].boss[0]) and save.n.has("boss%d" % i): save.n["b_" + D.ACT[i].boss[0]] = maxi(0, int(save.n["boss%d" % i]) - int(save.n.get("b_" + D.ACT[i].boss[1], 0)))
			if run and run.has("mark"): # 방을 다시 시작하면 그 방에서 배운 것도 되돌린다
				save.level = int(run.mark[0])
				save.xp = int(run.mark[1])
				if run.mark.size() > 2: save.train = run.mark[2].duplicate()
			save.train.erase("swift") # 없어진 능력치에 쓴 점수는 돌려준다
			retower()
			unpack()
			if not d.has("costumes"): upgrade()
			if not d.has("mild"): soften()
			reseat()
			if not d.has("skilled"): for k in D.KINDS: save.skilled[k] = tally("k_" + k) * 8 # 숙련이 없던 때의 저장: 잡은 보스만큼 인정한다
			for it in save.items: if it.slot == "weapon": save.n.edge = maxi(int(save.n.get("edge", 0)), it.plus)
			if not save.n.get("hand", 0): # 이제는 직접 치는 것이 기본이다. 자동은 전투 화면의 단추로 켠다
				save.n.hand = 1
				save.opt.auto = false
			reckon()
			widen()
			retire()
			brand()
			level()
			restone()
			got = true
			had = true
			break
	if got: # 나중에 생긴 무기는 옛 저장에도 한 자루씩
		for k in ["wand", "dual"]:
			if save.n.has("gift_" + k): continue
			save.n["gift_" + k] = 1
			var it := Loot.starter(k, rng)
			own(it)
	else:
		save.n.flat = 1
		save.n.wide = 1
		save.n.ten = 1
		save.n.par = 1
		save.n.melt = 1
		save.n.hand = 1
		save.n.brand = 1
		for k in ["wand", "dual"]: save.n["gift_" + k] = 1
		for k in D.KINDS:
			var it := Loot.starter(k, rng)
			own(it)
			if k == "sword": save.equip.weapon = it.id

var had := false       # 이어할 기록이 있다
func fresh() -> void: # 처음부터. 하던 기록은 따로 보관하고 설정은 그대로 둔다
	var opt: Dictionary = save.opt.duplicate()
	var a := DirAccess.open(path.get_base_dir())
	if had:
		write()
		if save.runs > 0 or not has_old(): # 막 시작한 빈 기록으로 소중한 기록을 덮지 않는다
			if has_old(): a.remove(path + ".old")
			if a.copy(path, path + ".old") != OK: return
	for e in ["", ".bak"]: if FileAccess.file_exists(path + e): a.remove(path + e)
	load_file()
	save.opt = opt
	had = true
	write()

func brand() -> void: # 처음 받은 무기라는 표시가 없던 때의 저장: 종류마다 하나씩 찾아 표시한다
	if save.n.get("brand", 0): return
	save.n.brand = 1
	for k in D.KINDS:
		for it in save.items + (run.bag if run else []):
			if it.slot != "weapon" or it.kind != k or it.r or it.u or it.aff.size() != 1 or it.aff[0][0] != "heal" or it.aff[0][1] > 1: continue
			it.gift = true
			break
func soften() -> void: # 처치 회복을 줄이기 전에 얻은 장비도 같은 기준으로
	for it in save.items + (run.bag if run else []) + (save.run.bag if save.run else []):
		for a in it.aff: if a[0] == "heal": a[1] = maxi(1, roundi(a[1] * .5))
func reseat() -> void: # 등급이 늘기 전의 저장: 이름 있는 장비의 등급은 언제나 지금 표를 따른다
	for it in save.items + (run.bag if run else []) + (save.run.bag if save.run else []):
		if not it: continue
		if it.get("u", "") and D.UNIQ.has(it.u):
			it.r = mini(D.RAR.size() - 1, D.UNIQ[it.u].r + int(it.get("up", 0))) # 합성으로 오른 만큼
			it.n = D.UNIQ[it.u].n
		it.q = clampi(D.q(it), 0, D.QUAL.size() - 1)
static func grew(l: int, how: int) -> float: # 장비에 레벨이 있던 때의 성장. how는 그 셈이 몇 번째 것이었나
	if how == 0: return pow(1.09, l - 1)
	var o := [1.09, 1.03, .03] if how == 1 else [1.05, 1.02, .02]
	return pow(o[0], mini(l, 50) - 1) * pow(o[1], clampi(l - 50, 0, 450)) * (1 + o[2] * maxi(0, l - 500))
func reckon() -> void: # 장비 레벨이 있던 때의 저장: 레벨로 부푼 몫을 덜어 낸다. 적도 같은 만큼 낮아져 세기는 비슷하다. 골드도 같은 잣대로
	if save.n.get("flat", 0): return
	save.n.flat = 1
	var how := 2 if save.n.get("calm", 0) else 1 if save.n.get("slow", 0) else 0
	var hurt: float = run.hp / maxf(1, stats().hp) if run else 1.0
	var seen_ := [] # 가방과 저장에 같은 장비가 겹쳐 있을 수 있다
	for it in save.items + (run.bag if run else []) + (save.run.bag if save.run else []):
		if not it or seen_.any(func(x): return is_same(x, it)): continue
		seen_.append(it)
		var k: float = D.QUAL[D.q(it)][1] / D.QUAL_WAS[D.q(it)]
		for a in it.aff: if D.STAT[a[0]][1]: a[1] = maxi(1, roundi(a[1] * k))
		rescale(it, k / grew(int(it.get("ilv", 1)), how))
		it.erase("ilv")
	save.gold = roundi(save.gold / grew((save.tier - 1) * 5 + 2, how))
	for o in [run, save.run]: if o: o.gold = roundi(o.gold / grew((int(o.tier) - 1) * 5 + 1 + int(o.act), how))
	for k in ["slow", "calm"]: save.n.erase(k)
	if run: run.hp = stats().hp * hurt
	if save.run: save.run.hp = run.hp
func widen() -> void: # 전설 이상의 힘과 무기 종류의 균형을 고치기 전의 저장
	if save.n.get("wide", 0): return
	save.n.wide = 1
	var seen_ := []
	for it in save.items + (run.bag if run else []) + (save.run.bag if save.run else []):
		if not it or seen_.any(func(x): return is_same(x, it)): continue
		seen_.append(it)
		if it.r >= 6: rescale(it, (D.RAR_MUL[it.r] if it.r < 9 else 3.4) / D.WIDER[mini(it.r, 8)])
func level() -> void: # 같은 장비라도 기본 능력치가 조금씩 다르고 무기 종류마다 공격력이 다르던 때의 저장: 등급과 랭크가 같으면 똑같게
	if save.n.get("par", 0): return
	save.n.par = 1
	for it in save.items + (run.bag if run else []) + (save.run.bag if save.run else []): if it: Loot.ground(it)
func retower() -> void: # 없어진 케이크 탑을 오르던 중이었다: 지금까지 주운 것을 모두 챙겨 마을로
	if not run or not run.get("deep", 0): return
	save.items.append_array(run.bag)
	save.gold += int(run.gold)
	save.stone += int(run.get("stone", 0))
	save.equip = run.worn.duplicate()
	run = {}
	save.run = {}
func restone() -> void: # 강화석이 귀하던 때의 저장: 가진 강화석과 그때 강화에 쓴 몫을 지금 눈금으로 옮긴다
	if save.n.get("melt", 0): return
	save.n.melt = 1
	save.stone = int(save.stone) * WAS_TO
	for o in [run, save.run]: if o: o.stone = int(o.get("stone", 0)) * WAS_TO
	var old := func(it: Dictionary, n: int) -> float: return range(n).reduce(func(a, i): return a + ceilf(WAS_STONE[it.r] * pow(1.28, i) - .01) * 100.0 / D.PLUS[i][0], 0.0) * WAS_TO
	for it in save.items + (run.bag if run else []) + (save.run.bag if save.run else []):
		if not it or it.has("back"): continue
		if it.plus:
			it.was = it.plus
			it.back = roundi(old.call(it, it.plus) - old.call(it, int(it.get("free", 0))))
		it.erase("free")
const WAS_STONE := [1.0, 1.3, 1.7, 2.2, 3.0, 4.0, 5.5, 7.5, 10.0, 13.0]
const WAS_TO := 5
static func rescale(it: Dictionary, x: float) -> void: # 퍼센트가 아닌 숫자만
	for k in it.base: it.base[k] = maxi(1, roundi(it.base[k] * x))
	for a in it.aff: if not D.STAT[a[0]][1]: a[1] = maxi(1, roundi(a[1] * x))
func retire() -> void: # 지금은 없는 것들을 바꿔 준다
	if save.market.has("shop"): save.market = {} # 상점이 장비를 팔던 때의 저장
	for o in [run, save.run]: if o:
		for k in ["shop", "sale"]: o.erase(k)
		if o.kind == "altar": o.kind = "spring" # 마법 솥이 있던 때의 저장
	if not save.n.get("ten", 0): # 등급이 아홉이던 때의 저장: 태초가 열째가 되며 힘도 조금 오른다
		save.n.ten = 1
		var seen_ := []
		for it in save.items + (run.bag if run else []) + (save.run.bag if save.run else []):
			if it.r < 9 or seen_.any(func(x): return is_same(x, it)): continue
			seen_.append(it)
			rescale(it, D.RAR_MUL[9] / 3.4)
	for k in ["quest", "stamps"]: save.erase(k) # 의뢰 게시판이 있던 때의 저장
	save.gold += roundi(int(save.get("mats", 0)) * 9 + int(save.get("ticket", 0)) * 170) # 재료와 뽑기권이 있던 때의 저장: 그때 값만큼 골드로
	if run: run.gold += roundi(int(run.get("mats", 0)) * 9)
	for o in [save, run, save.run]: for k in ["mats", "ticket"]: o.erase(k)
	# 레시피 조각이 있던 때의 저장: 배운 것과 남은 조각을 모두 경험으로
	if not save.market.get("wares", []).all(func(w): return D.WARE.has(w.k)): save.market = {}
	if run: run.wares = run.get("wares", []).filter(func(w): return w.k == "relic" or D.WARE.has(w.k))
	if not save.has("note"): return
	var old := {"rice": [10, 20, 38, 64, 100], "hand": [12, 24, 44, 74, 115], "step": [14, 34, 70], "lunch": [30, 120], "taste": [20, 60, 120], "rest": [16, 44, 90], "purse": [10, 28, 60], "dough": [18, 48, 100], "spring": [150]}
	var n := int(save.note) + int(run.get("note", 0) if run else 0)
	var cook: Dictionary = save.get("cook", {})
	for k in cook: if old.has(k): for i in mini(int(cook[k]), old[k].size()): n += old[k][i]
	for k in ["note", "cook"]: save.erase(k)
	if n: grow(n * 6)
func unpack() -> void: # 창고가 있던 때의 저장: 맡긴 것을 모두 가방으로 옮기고, 칸을 넓히는 데 쓴 골드는 돌려준다
	save.items.append_array(save.get("stash", []))
	for i in int(save.get("bag_up", 0)): save.gold += roundi(600 * pow(2.0, i))
	for i in int(save.get("stash_up", 0)): save.gold += roundi(400 * pow(1.7, i))
	for k in ["stash", "bag_up", "stash_up"]: save.erase(k)
func upgrade() -> void: # 마을이 없던 때의 저장: 지난 업적은 인정한다
	if save.wins > 0 or save.tier > 1: for i in 3: save.n["boss%d" % i] = 1
	if save.items.any(func(i): return i.r >= 6): save.n.myth = 1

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
	if live: live.call(self)
var live := Callable() # 쓸 때마다 부른다: 서버에도 맡긴다

func brief() -> Dictionary: # 마스터가 명단에서 볼 요약
	var s := stats()
	var gear := []
	for k in D.SLOTS:
		var it := at(k)
		if it: gear.append({"slot": D.SLOT_KO[k], "n": it.n, "r": it.r, "rank": D.quality(it) + " " + D.rank(it), "plus": it.plus})
	var now := [["난이도", save.tier], ["레벨", save.level], ["전투력", power(s)], ["골드", save.gold], ["칭호", D.COSTUME[save.costume].n],
		["모험", "%s %d번째 방 (난이도 %d)" % [D.where(save.run), int(save.run.get("room", 0)) + 1, save.run.get("tier", 1)] if save.run else "마을에서 쉬는 중"]]
	var all: Array = save.items
	return {"lv": save.level, "tier": save.tier, "power": power(s), "now": now, "gear": gear,
		"stats": ["atk", "hp", "armor", "crit", "critd", "aspd", "skill", "luck"].map(func(k): return [D.STAT[k][0], "%s%s" % [roundi(s[k]), "%" if D.STAT[k][1] else ""]]),
		"log": [["모험", save.runs], ["3막 완주", save.wins], ["처치", save.kills], ["잡은 보스", D.BOSS.keys().reduce(func(a, b): return a + beat(b), 0)], ["모은 장비", save.codex.size()], ["만난 유물", save.relics.size()], ["가진 장비", all.size()], ["전설 이상", all.filter(func(i): return i.r >= 6).size()], ["S급 이상", all.filter(func(i): return D.q(i) >= 6).size()], ["무기 숙련", ", ".join(D.KINDS.map(func(k): return "%s %d" % [D.KIND_KO[k], master(k)]))]],
		"pets": save.pets.keys().map(func(p): return "%s 레벨 %d" % [D.PET[p].n, pet_level(p)])}

# ---------- 저장 옮기기 ----------
const MARK := "DESSERT1"
func export_code() -> String: # 저장 전체를 글자로. 눈에 안 보이는 손상은 요약값으로 잡는다
	var raw := JSON.stringify(save).to_utf8_buffer()
	return "%s.%d.%s.%s" % [MARK, raw.size(), raw.get_string_from_utf8().md5_text().left(8), Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_GZIP))]
static func import_code(t: String) -> Dictionary: # 읽을 수 없으면 빈 것
	for c in [" ", "\n", "\r", "\t", "\u200b", "\u2060"]: t = t.replace(c, "")
	var l := t.split(".")
	if l.size() != 4 or l[0] != MARK or not l[1].is_valid_int() or l[3].length() > 4000000: return {}
	var n := int(l[1])
	if n < 10 or n > 20000000 or l[3].length() % 4 or not RegEx.create_from_string("^[A-Za-z0-9+/]+={0,2}$").search(l[3]): return {}
	var zip := Marshalls.base64_to_raw(l[3])
	if zip.size() < 20 or zip[0] != 0x1f or zip[1] != 0x8b: return {}
	var raw := zip.decompress(n, FileAccess.COMPRESSION_GZIP)
	if raw.size() != n: return {}
	var s := raw.get_string_from_utf8()
	if s.md5_text().left(8) != l[2]: return {}
	var j := JSON.new()
	if j.parse(s) != OK or not j.data is Dictionary: return {}
	var d: Dictionary = tidy(j.data)
	return d if sound(d) else {}
static func sound(d: Dictionary) -> bool: # 이 게임이 읽을 수 있는 저장인가
	if int(d.get("v", 0)) != VER: return false
	var base := blank()
	for k in base:
		if not d.has(k): continue
		var num: bool = base[k] is int
		if num and not (d[k] is int or d[k] is float) or not num and typeof(d[k]) != typeof(base[k]): return false
	for k in ["items", "equip", "gold", "tier", "next"]: if not d.has(k): return false
	for i in d.items + d.get("stash", []):
		if not i is Dictionary or not i.has_all(["id", "slot", "kind", "r", "u", "plus", "lock", "rr", "n", "base", "aff"]): return false
		if i.slot not in D.SLOTS or i.slot == "weapon" and i.kind not in D.KINDS or i.u and not D.UNIQ.has(i.u) or not Atlas.AT.has(Icon.of(i)): return false
		if i.has("q") and not (i.q is int or i.q is float): return false
	for k in ["skilled", "rested"]: if not d.get(k, {}).keys().all(func(x): return x in D.KINDS and (d[k][x] is int or d[k][x] is float)): return false
	if d.get("run") and not d.run.get("relics", {}).keys().all(func(k): return D.RELIC.has(k)): return false
	if not d.get("pets", {}).keys().all(func(k): return D.PET.has(k)) or d.get("pet", "") and not D.PET.has(d.pet): return false
	if not d.get("train", {}).keys().all(func(k): return D.TRAIN.has(k)) or d.get("aim", "") and not D.BOSS.has(d.aim): return false
	return D.COSTUME.has(d.get("costume", "chef"))
func replace(d: Dictionary) -> bool: # 지금 저장은 옆에 남겨 두고 바꾼다
	if not sound(d): return false
	write()
	var a := DirAccess.open(path.get_base_dir())
	if FileAccess.file_exists(path + ".old"): a.remove(path + ".old")
	if a.copy(path, path + ".old") != OK: return false
	save = d
	write()
	load_file()
	return true
func has_old() -> bool: return FileAccess.file_exists(path + ".old")
func undo() -> bool: # 옮기기 전의 저장으로. 한 번 더 누르면 다시 바뀐다
	if not has_old(): return false
	var j := JSON.new()
	return j.parse(FileAccess.get_file_as_string(path + ".old")) == OK and j.data is Dictionary and replace(tidy(j.data))

func checkpoint() -> void: # 방의 시작 상태를 남긴다. 앱을 끄면 여기서 이어진다
	run.mark = [save.level, save.xp, save.train.duplicate()]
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
	save.fest = 0
	run = {"tier": tier, "act": 0, "room": 0, "kind": "fight", "phase": "room", "gold": 0, "stone": 0, "bag": [], "worn": save.equip.duplicate(), "relics": {}, "hp": 0.0, "ult": 0.0,
		"pity": save.pity, "shops": 0, "once": {}, "revived": false, "kills": 0, "time": 0.0, "won": [], "wong": 0, "arm": at("weapon").get("kind", ""), "met": [], "event": "", "mod": {}, "again": D.AGAIN, "lunch": lunch(), "boss": [0, 0, 0], 
		"land": [0, 1, 2], "moon": 0, "good": 0, "secret": false, "done": false, "wares": [], "xp": 0, "ups": 0, "trophy": 0, "rested": rested(at("weapon").get("kind", "")), "mast": 0, "banked": 0}
	route()
	if save.pack: # 유물 도시락
		if D.RELIC.has(save.pack): relic(save.pack)
		save.pack = ""
	run.hp = stats().hp
	checkpoint()

func sky_open() -> bool: return save.wins > 0 or save.tier > 1 # 한 번 완주하면 구름섬 길이 열린다
func route() -> void: # 이번 세 막의 지역과 보스
	run.land = [0, 1, 2]
	if sky_open() and (not save.n.get("sky", 0) or rng.randf() < D.SKY_ODDS): run.land[rng.randi() % 3] = D.SKY
	for b in [wanted(), save.aim]: # 노리는 보스가 구름섬에 살면 구름섬으로 간다
		if b and D.region(b) == D.SKY and sky_open() and D.SKY not in run.land: run.land[rng.randi() % 3] = D.SKY
	run.boss = [0, 1, 2].map(rival)
func rival(a: int) -> int: # 노리는 보스, 오늘의 수배범, 그다음은 덜 잡아 본 보스가 막을 지킨다. 처음에는 첫 보스
	var l: Array = D.here(run, a).boss
	for b in [save.aim, wanted()]: if b in l: return l.find(b)
	var got := l.map(func(b): return beat(b))
	var least: int = got.min()
	var same := range(l.size()).filter(func(i): return got[i] == least)
	return same[0] if got.max() == 0 else same[rng.randi() % same.size()]
func beat(b: String) -> int: return int(save.n.get("b_" + b, 0))
func aim(b: String) -> bool: # 다음 모험부터 이 보스를 노린다. 다시 고르면 그만둔다
	if run or D.region(b) >= D.NIGHT or D.region(b) == D.SKY and not sky_open(): return false
	save.aim = "" if save.aim == b else b
	write()
	return true

# ---------- 오늘의 수배범 ----------
# 날마다 보스 하나에게 현상금이 걸린다. 오늘 처음 잡으면 행운이 잔뜩 실린 상자를 준다
static func today() -> String: return Time.get_date_string_from_system()
func wanted() -> String: # 오늘 아직 잡지 않은 수배범. 없으면 빈 글자
	if int(save.n.get("bosses", 0)) < 3 or save.wanted.get("day", "") == today(): return ""
	return criminal()
func criminal() -> String:
	var l := []
	for i in (D.SKY + 1 if sky_open() else D.SKY): l.append_array(D.ACT[i].boss)
	return l[posmod(hash(today()), l.size())]
func arrest(got: Dictionary) -> void:
	save.wanted = {"day": today()}
	count("wanted")
	var it := Loot.roll("boss", run.act, D.WANTED_LUCK, 999, rng, D.land(run), D.boss(run))
	own(it)
	run.won.append(it.id)
	got.wanted = it

# ---------- 용사 레벨 ----------
func study_up() -> int: # 지난 정산 뒤로 오른 레벨 수. 셈을 새로 시작한다
	if not run: return 0
	var up: int = run.ups if run.has("ups") else grow(int(run.get("xp", 0))) # 바로 배우기 전의 저장은 여기서 한꺼번에
	run.xp = 0
	run.ups = 0
	var k: String = run.get("arm", "")
	if k: save.skilled[k] = int(save.skilled.get(k, 0)) + int(run.get("mast", 0))
	run.mast = 0
	return up
func learn(n: int) -> void: # 모험에서 얻은 경험은 그 자리에서 레벨이 된다. xp와 ups는 정산 화면에 보여 줄 몫
	if not run.has("ups"): run.ups = grow(int(run.get("xp", 0)))
	run.xp = int(run.get("xp", 0)) + n
	run.ups += grow(n)
func grow(n: int) -> int: # 경험을 얻는다. 레벨에는 끝이 없다
	save.xp += n
	var was: int = save.level
	while save.xp >= D.xp_need(save.level):
		save.xp -= D.xp_need(save.level)
		save.level += 1
	if save.level > was and save.opt.get("grow", false): share_out() # 점수를 저절로 나눈다
	return save.level - was
func lunch() -> int: return 0 if save.kills == 0 else 2 if save.wins else 1 # 출발할 때 고르는 유물: 한 번 완주하면 좋은 것
func jot(kind: String) -> int: # 방을 깨고 얻은 경험. 져도 잃지 않는다
	var n := roundi((D.GAIN[kind] + run.act * 2) * D.lesson(run.tier))
	learn(n)
	run.mast = int(run.get("mast", 0)) + 1
	return n
# 무기 돌려 쓰기
func master(k: String) -> int: return D.mastery(int(save.skilled.get(k, 0)))
func masters() -> int: return D.KINDS.reduce(func(a, k): return a + master(k), 0)
func rested(k: String) -> int: return clampi(int(save.rested.get(k, 0)), 0, D.RESTED)
func edge() -> int: return floori(int(save.n.get("edge", 0)) * D.SHARE) # 다른 무기에도 통하는 강화
func plus_of(it: Dictionary) -> int: return maxi(it.plus, edge()) if it.slot == "weapon" else it.plus # 실제로 힘을 내는 강화
func lift(it: Dictionary) -> void: # 손에 쥔 무기는 강화 나눔만큼 정말로 올라간다. 거저 오른 만큼은 분해할 때 쳐주지 않는다
	if it and it.slot == "weapon" and it.plus < edge():
		var own_ := roundi(paid(it))
		it.plus = edge()
		it.was = it.plus
		it.back = own_
func points() -> int: return save.level - 1 - save.train.values().reduce(func(a, b): return a + b, 0)
func drill(k: String, n := 1) -> bool: # 점수를 쓴다
	n = mini(n, points())
	if n < 1: return false
	save.train[k] = int(save.train.get(k, 0)) + n
	write()
	return true
func spread() -> bool:
	if points() < 1: return false
	share_out()
	write()
	return true
func share_out() -> void: # 남은 점수를 싸움에 쓰는 네 가지에 고르게 나눈다. 가장 적은 것부터 채운다
	var l := ["power", "body", "craft", "edge"]
	for i in maxi(0, points()):
		var k: String = l.reduce(func(x, y): return y if int(save.train.get(y, 0)) < int(save.train.get(x, 0)) else x)
		save.train[k] = int(save.train.get(k, 0)) + 1
func worth(k: String) -> int: # 이 능력치를 1 올리면 오르는 전투력
	var was := force(stats())
	var n := int(save.train.get(k, 0))
	save.train[k] = n + 1
	var now := force(stats())
	save.train[k] = n
	if n == 0: save.train.erase(k)
	return now - was
func forget() -> bool: # 모두 거두어 다시 나눈다
	if run or save.train.is_empty(): return false
	save.train = {}
	write()
	return true

# ---------- 모은 만큼 강해진다 ----------
func medal(b: String) -> int: return D.MEDAL.filter(func(n): return beat(b) >= n).size() + maxi(0, beat(b) - D.MEDAL[-1]) / D.MEDAL_MORE
func medals() -> int: return D.BOSS.keys().reduce(func(a, b): return a + medal(b), 0)
func shelf(k: String) -> Array: # [모은 가짓수, 전체]
	match k:
		"gear": return [tally("gear"), D.NAMES.values().reduce(func(a, l): return a + l.reduce(func(p, q): return p + q.size(), 0), 0) + D.UNIQ.size()]
		"relic": return [save.relics.size(), D.RELIC.size()]
		"combo": return [save.combo.size(), D.COMBO.size()]
	return [save.pets.size(), D.PET.size()]
var grown_ := {} # 셈해 둔 영구 능력치
var grown_key := []
func grown() -> Dictionary: # 레벨, 메달, 도감이 주는 것
	var key := [save.codex.size(), save.relics.size(), save.combo.size(), save.pets.size(), save.n.get("bosses", 0), save.train.hash(), save.level, save.skilled.hash()]
	if key == grown_key: return grown_
	grown_key = key
	grown_ = {"all": medals() * D.MEDAL_UP}
	for k in D.TRAIN:
		var n := int(save.train.get(k, 0))
		for s in D.TRAIN[k].s: grown_[s] = grown_.get(s, 0.0) + D.TRAIN[k].s[s] * n
		for s in D.TRAIN[k].m: grown_[s] = grown_.get(s, 0.0) + D.TRAIN[k].m[s] * (n / D.STEP)
	for s in D.GROWN: grown_[s] = grown_.get(s, 0.0) + D.GROWN[s] * (save.level - 1)
	for k in D.KINDS: for i in master(k): for s in D.MASTER_UP[i % 2]: grown_[s] = grown_.get(s, 0.0) + D.MASTER_UP[i % 2][s]
	for k in D.SHELF: for s in D.SHELF[k].s: grown_[s] = grown_.get(s, 0.0) + D.SHELF[k].s[s] * int(shelf(k)[0] / D.SHELF[k].each)
	return grown_
func drop(src: String, who := "") -> Dictionary: # 추첨과 불운 보정
	Loot.arm = run.get("arm", "") # 이번 모험에 쓸 수 있는 무기가 더 자주 나온다
	var it := Loot.roll(src, run.act, stats().luck, run.pity, rng, D.land(run), D.boss(run) if src == "boss" else who)
	Loot.arm = ""
	if rng.randf() < D.ECHO: it = echo(it)
	run.pity = 0 if it.r >= 4 else run.pity + 1
	stamp(it)
	return it

func echo(it: Dictionary) -> Dictionary: # 모으던 것이 다시 나온다: 같은 등급에서 짝이 둘에 가까운 것부터. 등급의 확률은 그대로다
	var g := {}
	for i in all(): if i.r == it.r and not i.lock and D.q(i) < 5 and not (i.slot == "weapon" and i.kind != run.get("arm", i.kind)): g.get_or_add(twin(i), []).append(i)
	if g.is_empty(): return it
	var l: Array = g.values()
	l.shuffle()
	l.sort_custom(func(a, b): return a.size() % D.JOIN > b.size() % D.JOIN)
	var o: Dictionary = l[0][0]
	return Loot.unique(o.u, rng, D.q(o)) if o.u else Loot.plain(o.slot, o.r, rng, o.kind, D.q(o), int(o.get("x", 0)))

func take(it: Dictionary) -> void:
	run.bag.append(it)
	seen(it)
func seen(it: Dictionary) -> void:
	if it.r >= 3: count("legends")
	save.codex[D.page(it)] = int(save.codex.get(D.page(it), 0)) + 1

# 자동 분해: 줍자마자 강화석으로 바꿀 장비인가. 유적 등급부터와 지금보다 강한 것은 언제나 남긴다
func junk(it: Dictionary) -> bool:
	var o: Dictionary = save.opt
	if it.r >= 4 or (it.r > o.melt and not o.weak): return false
	if better(it, kit(), score(stats())): return false
	if it.r <= o.melt: return true
	return it.slot != "weapon" or it.kind == at("weapon").get("kind", "") # 약한 것만 정리할 때 다른 종류의 무기는 견줄 수 없으니 남긴다
func mince(it: Dictionary) -> int: # 분해해서 얻은 강화석. 분해할 것이 아니면 0
	if not junk(it): return 0
	seen(it)
	run.stone += value(it)
	count("sold")
	return value(it)

# ---------- 기술 ----------
static func book(kind: String) -> Array: return D.SKILL.keys().filter(func(k): return D.SKILL[k].k == kind)
func knows(id: String) -> bool: return save.level >= D.SKILL[id].lv or save.skill.has(id)
func moves(kind: String) -> Array: # 고른 기술 둘. 모르는 것이 적혀 있으면 기본 기술
	var l: Variant = save.pair.get(kind, [])
	if l is Array and l.size() == 2 and l[0] != l[1] and l.all(func(k): return D.SKILL.has(k) and D.SKILL[k].k == kind and knows(k)): return l
	return book(kind).slice(0, 2)
func pair(id: String, i: int) -> bool: # i번 칸에 끼운다. 다른 칸에 있던 것이면 서로 바꾼다
	if run or not knows(id): return false
	var l := moves(D.SKILL[id].k).duplicate()
	if l[i] == id: return false
	if l[1 - i] == id: l[1 - i] = l[i]
	l[i] = id
	save.pair[D.SKILL[id].k] = l
	write()
	return true

# ---------- 수상한 만남 ----------
func fits(k: String) -> bool: # 치를 것이 있는 만남만 나온다
	match k:
		"fairy", "coin", "peddler", "well": return run.gold >= 60 * D.rich(run)
		"trader": return low_relic() != ""
		"melter": return worst() != ""
	return true
func can(o: Array) -> bool:
	var c: Dictionary = o[2]
	return (not c.has("gold") or run.gold >= 2) and (not c.has("hp") or run.hp > stats().hp * (c.hp + .02)) and (not c.has("swap") or low_relic() != "") and (not c.has("lose") or worst() != "")
func cost(o: Array) -> void:
	var c: Dictionary = o[2]
	if c.has("gold"): run.gold -= int(run.gold * c.gold)
	if c.has("hp"): run.hp -= stats().hp * c.hp
	if c.has("lose"):
		run.relics.erase(worst())
		run.hp = minf(run.hp, stats().hp)
func worst() -> String: # 가장 낮은 등급의 유물
	var l: Array = run.relics.keys()
	l.sort_custom(func(a, b): return D.RELIC[a].r < D.RELIC[b].r)
	return l[0] if l else ""
func low_relic(keep_ := "") -> String: # 바꿀 수 있는 가장 낮은 등급의 유물
	var l: Array = run.relics.keys().filter(func(k): return k != keep_ and up_relics(k).size() > 0)
	l.sort_custom(func(a, b): return D.RELIC[a].r < D.RELIC[b].r)
	return l[0] if l else ""
func up_relics(id: String) -> Array: return D.RELIC.keys().filter(func(k): return D.RELIC[k].r == D.RELIC[id].r + 1 and not run.relics.has(k))
func swap(keep_ := "") -> Array: # [준 유물, 받은 유물]. keep_은 내놓지 않는다
	var a := low_relic(keep_)
	if a == "": return []
	var l := up_relics(a)
	var b: String = l[rng.randi() % l.size()]
	run.relics.erase(a)
	relic(b)
	run.hp = minf(run.hp, stats().hp)
	return [a, b]
func bless(m: Dictionary) -> void: # 이번 판 동안의 변화
	var before: float = stats().hp
	for k in m: run.mod[k] = int(run.mod.get(k, 0)) + m[k]
	run.hp = clampf(run.hp / before, 0, 1) * stats().hp

# 막 보스 처치: 미확정분이 모두 내 것이 된다. 얻은 내역을 돌려준다
func secure() -> Dictionary:
	var got := {"gold": run.gold, "stone": int(run.get("stone", 0)), "items": run.bag.duplicate()}
	save.gold += run.gold
	save.stone += got.stone
	run.stone = 0
	save.items.append_array(run.bag)
	save.equip = run.worn.duplicate()
	save.pity = run.pity
	run.won.append_array(run.bag.map(func(i): return i.id))
	run.wong += run.gold
	run.gold = 0
	run.bag = []
	if not run.get("secret", false):
		count("boss%d" % run.act)
		if D.land(run) == D.SKY: count("sky")
		if run.get("good", 0): # 달빛이 어린 막의 보스를 잡으면 숨은 문이 조금 열린다
			run.moon = mini(D.MOON, int(run.moon) + 1)
			run.good = 0
			got.moon = run.moon
	hatchable(got)
	var was := medal(D.boss(run))
	count("b_" + D.boss(run))
	if medal(D.boss(run)) > was: got.medal = medal(D.boss(run))
	if D.boss(run) == wanted(): arrest(got)
	count("bosses")
	count("k_" + at("weapon").get("kind", "sword"))
	got.boss = D.boss(run)
	var k: String = run.get("arm", "")
	var skill := master(k) if k else 0
	run.mast = int(run.get("mast", 0)) + 4
	run.banked = int(run.get("banked", 0)) + 1
	got.level = study_up()
	if k and master(k) > skill: got.master = [k, master(k)]
	for o in [["myth", 6], ["antique", 7], ["genesis", 9]]: if got.items.any(func(i): return i.r >= o[1]): count(o[0])
	return got

# 죽음·포기: 이번 막에서 주운 장비의 절반을 무작위로 잃는다. 하나뿐이면 지킨다. 골드와 강화석은 들고 온다
func lose() -> Dictionary:
	var kept: Array = run.bag.duplicate()
	var gone := []
	for i in kept.size() / 2: gone.append(kept.pop_at(rng.randi() % kept.size()))
	var lost := {"gold": run.gold, "stone": int(run.get("stone", 0)), "items": gone, "kept": kept}
	save.items.append_array(kept)
	save.gold += run.gold
	save.stone += lost.stone
	run.bag = []
	run.gold = 0
	run.stone = 0
	var mine: Array = save.items.map(func(i): return i.id)
	for s in run.worn:
		if run.worn[s] in mine: save.equip[s] = run.worn[s]
	# 귀한 것을 얻고 잃었다면 보정은 얻기 전으로, 아니면 쌓인 만큼 남는다
	save.pity = maxi(save.pity, run.pity) if not kept.any(func(i): return i.r >= 4) else run.pity
	leave()
	return lost

func leave() -> void:
	if run:
		study_up()
		save.kills += run.kills
		if run.get("banked", 0) and run.get("arm", ""): # 보스를 하나라도 잡았으면 쓴 무기는 지치고 쉰 무기에는 기운이 쌓인다
			for k in D.KINDS: save.rested[k] = 0 if k == run.arm else mini(D.RESTED, rested(k) + 1)
		run = {}
		save.market = {}
	save.run = {}
	write()

# ---------- 숨은 보스 ----------
func moonlit() -> bool: return run and not run.get("secret", false) and run.act == 2 and int(run.get("moon", 0)) >= D.MOON
func into_night() -> void: # 확정한 것은 이미 내 것이다. 져도 잃을 것이 없다
	run.secret = true
	run.kind = "boss"
	run.phase = "room"
	run.room = D.ROOMS
	run.hp = minf(stats().hp, run.hp + stats().hp * .6)
	checkpoint()

# ---------- 펫 ----------
func pet_level(id: String) -> int: return D.pet_lv(int(save.pets.get(id, 0))) if save.pets.has(id) else 0
func train(n: int) -> bool: # 함께 다닌 펫이 자란다. 단계가 오르면 true
	if not save.pet: return false
	var was := pet_level(save.pet)
	save.pets[save.pet] = int(save.pets[save.pet]) + n
	return pet_level(save.pet) > was
func hatchable(got: Dictionary) -> void: # 보스가 알을 떨어뜨렸을까. 펫도 알도 없으면 반드시
	if stats().fx.has("egg2"):
		save.egg += 1
		got.egg = true
	got.grew = train(D.PET_BOSS)
	if run.get("secret", false) and not save.pets.has("owl"): # 숨은 보스의 단짝이 따라온다
		save.pets.owl = 0
		got.pet = "owl"
		if not save.pet: save.pet = "owl"
		return
	if (save.pets.is_empty() and save.egg == 0) or rng.randf() * 100 < D.EGG + D.EGG_UP * save.egg_pity:
		save.egg += 1
		save.egg_pity = 0
		got.egg = true
	else: save.egg_pity += 1
func hatch() -> Dictionary: # 알 하나를 깬다
	if save.egg < 1: return {}
	save.egg -= 1
	var o := born()
	write()
	return o
func hatch_all() -> Array: # 가진 알을 한꺼번에. 한 번에 30개까지
	var l := []
	while save.egg > 0 and l.size() < 30:
		save.egg -= 1
		l.append(born())
	if l: write()
	return l
func born(least := 0) -> Dictionary: # 알에서 펫 하나. 같은 아이면 1단계 오르고, 다 자랐으면 골드
	var x := rng.randf() * 100
	var r := 0
	while r < D.PET_ODDS.size() - 1 and x >= D.PET_ODDS[r]:
		x -= D.PET_ODDS[r]
		r += 1
	r = maxi(r, least)
	var l := D.PET.keys().filter(func(k): return D.PET[k].r == r)
	var fresh := l.filter(func(k): return not save.pets.has(k))
	if fresh and rng.randf() < .6: l = fresh # 아직 없는 아이가 조금 더 잘 나온다
	var id: String = l[rng.randi() % l.size()]
	var o := {"id": id, "new": not save.pets.has(id), "was": pet_level(id)}
	if o.new: save.pets[id] = 0
	elif o.was >= D.PET_XP.size():
		o.gold = roundi(260 * (1 + r) * D.gold_up(save.tier))
		save.gold += o.gold
	else: # 쌓아 둔 경험은 다음 단계에서도 이어진다
		var left: int = int(save.pets[id]) - D.PET_XP[o.was - 1]
		save.pets[id] = D.PET_XP[o.was] + (mini(left, D.PET_XP[o.was + 1] - D.PET_XP[o.was] - 1) if o.was + 1 < D.PET_XP.size() else 0)
	o.lv = pet_level(id)
	if not save.pet: save.pet = id
	return o
func bring(id: String) -> bool: # 데려갈 펫을 고른다. 다시 고르면 쉬게 한다
	if run or not save.pets.has(id): return false
	save.pet = "" if save.pet == id else id
	write()
	return true

func win() -> bool: # 3막 클리어. 새 난이도가 열리면 true
	count("clears")
	save.wins += 1
	var up: bool = run.tier >= save.tier
	if up: save.tier = run.tier + 1
	var k: String = at("weapon").get("kind", "sword")
	var first: bool = not save.won.has(k)
	var o: Dictionary = save.won.get(k, {"n": 0, "time": run.time, "t": []})
	var fast: bool = not first and run.time < o.time
	o.n += 1
	o.time = roundi(minf(o.time, run.time))
	if run.tier not in o.t: o.t.append(run.tier)
	save.won[k] = o
	save.fest = 1 # 다음 모험을 떠날 때까지 마을은 축제다
	feast = {"kind": k, "first": first, "fast": fast, "tier": run.tier, "time": run.time, "kills": run.kills, "gold": roundi((1200 if first else 400) * D.gold_up(run.tier) / 10) * 10, "xp": 2000 if first else 0}
	save.gold += feast.gold
	learn(feast.xp)
	return up
var feast := {} # 방금 끝낸 모험. 엔딩에서 보여 준다
func crowned() -> bool: return D.KINDS.all(func(k): return save.won.has(k))

# ---------- 장비 ----------
func worn() -> Dictionary: return run.worn if run else save.equip
func unsafe(id: int) -> bool: return run and run.bag.any(func(i): return i.id == id)

func find(id) -> Dictionary:
	if run:
		for i in run.bag: if i.id == id: return i
	var l: Array = save.items
	var n: int = spot.get(id, -1) # 가방에 끝이 없으니, 지난번에 본 자리부터 살핀다
	if n >= 0 and n < l.size() and l[n].id == id: return l[n]
	for i in l.size():
		if l[i].id != id: continue
		spot[id] = i
		return l[i]
	return {}
var spot := {}

func at(slot: String) -> Dictionary: return find(worn().get(slot, -1))

func equip(id: int) -> void:
	var it := find(id)
	if not it or barred(it): return
	var before: float = stats().hp
	worn()[it.slot] = id
	lift(it)
	if run: run.hp = clampf(run.hp / before, 0, 1) * stats().hp
	else: write()

func armed(kind: String) -> Array: # 가방에 있는 이 종류의 무기. 센 것부터
	var l: Array = (save.items).filter(func(i): return i.slot == "weapon" and i.kind == kind)
	l.sort_custom(func(a, b): return gear(a).get("atk", 0) > gear(b).get("atk", 0))
	return l
func arms(kind: String) -> Dictionary: # 들고 갈 이 종류의 무기: 직접 골라 둔 것, 없으면 가장 강한 것. 하나도 없으면 빈 것
	var l := armed(kind)
	for i in l: if i.id == int(save.n.get("arm_" + kind, -1)): return i
	return l[0] if l else {}
func bear(id: int) -> void: # 떠나기 전에 무기 한 점을 콕 집어 든다
	var it := find(id)
	if run or not it or it.slot != "weapon": return
	save.n["arm_" + it.kind] = id if id != armed(it.kind)[0].id else -1 # 가장 강한 것을 골랐으면 앞으로도 가장 강한 것
	equip(id)
	write()
func arm(kind: String) -> void: # 모험에 들고 갈 무기 종류를 고른다. 없는 종류는 연습용 무기를 빌려준다
	if run or at("weapon").get("kind", "") == kind: return
	var it := arms(kind)
	if it.is_empty():
		it = Loot.plain("weapon", 0, rng, kind)
		own(it)
	equip(it.id)
	write()
func barred(it: Dictionary) -> bool: return run and it.slot == "weapon" and run.get("arm", "") not in ["", it.kind] # 모험 중에는 들고 온 종류의 무기만 쓴다
func wear(it: Dictionary) -> int: # 자동 장착: 지금 것보다 강하면 바로 입고 오른 전투력을 준다. 잠근 장비는 벗지 않는다. 모험 중의 무기는 자동 장착을 꺼 두어도 바꿔 든다
	if not it or not save.opt.get("wear", true) and not (run and it.slot == "weapon") or it.id in worn().values() or at(it.slot).get("lock", false): return 0
	if not better(it, kit(), score(stats())): return 0
	var was := force(stats())
	equip(it.id)
	return maxi(1, force(stats()) - was)

func gear(it: Dictionary) -> Dictionary: # 강화까지 더한 장비 한 점의 능력치
	var o := {}
	for k in it.base: o[k] = roundi(it.base[k] * D.plus(plus_of(it)))
	for a in it.aff: o[a[0]] = o.get(a[0], 0) + a[1]
	return o

func kit() -> Dictionary: # 부위 → 낀 장비
	var o := {}
	for s in D.SLOTS: o[s] = at(s)
	return o

func better(it: Dictionary, k: Dictionary, now: int) -> bool: # 바꿔 끼면 강해지는가. 무기는 같은 종류끼리만 견준다
	if it.slot == "weapon" and k.weapon and k.weapon.kind != it.kind: return false
	return score(stats(it, k)) > now

func all() -> Array: return (run.bag + save.items) if run else save.items

func stronger() -> bool: # 가장 강하게 입으면 지금보다 나아지는가
	return score(stats({}, best_kit(aim_()))) > score(stats())
func best_set(how := "") -> int: # 가장 강한 조합으로 갈아입고 바꾼 개수를 준다
	if how: save.opt.aim = how
	return put_all(best_kit(aim_()))
func put_all(top: Dictionary) -> int:
	var n := 0
	for s in D.SLOTS:
		if top[s] and top[s].id != worn().get(s, -1):
			equip(top[s].id)
			n += 1
	return n
func best_kit(how: String) -> Dictionary: # 더 나아지지 않을 때까지 되풀이한다
	var top := kit()
	for i in 4:
		var o := kit_from(top, how)
		if o == top: break
		top = o
	return top
func kit_from(now: Dictionary, how: String) -> Dictionary: # 세트와 효과까지 셈한 가장 강한 한 벌. 잠근 채 입은 것과 무기 종류는 그대로 둔다
	var w: float = D.AIM[how][0]
	var pool := {}
	var sets := {}
	for s in D.SLOTS:
		var l: Array = all().filter(func(i): return i.slot == s and not barred(i) and not (now[s] and now[s].lock and at(s) == now[s]) and (s != "weapon" or not now[s] or i.kind == now[s].kind))
		var at_ := {}
		for i in l: at_[i.id] = power(stats(i, now), w)
		l.sort_custom(func(a, b): return at_[a.id] > at_[b.id])
		var best := {}
		for i in l: # 부위마다 좋은 것 다섯과, 세트마다 가장 좋은 하나
			var k: String = D.UNIQ[i.u].get("set", "") if i.u else ""
			if k and not best.has(k):
				best[k] = i
				sets[k] = sets.get(k, 0) + 1
		pool[s] = l.slice(0, 5) + best.values().filter(func(i): return i not in l.slice(0, 5))
	var top := climb(now.duplicate(), pool, w)
	for k in sets:
		if sets[k] < 2: continue
		var o := top.duplicate()
		for s in D.SLOTS: for i in pool[s]: if i.u and D.UNIQ[i.u].get("set", "") == k:
			o[s] = i
			break
		o = climb(o, pool, w)
		if power(stats({}, o), w) > power(stats({}, top), w): top = o
	return top
func climb(k: Dictionary, pool: Dictionary, w: float) -> Dictionary: # 한 점씩 더 나은 것으로 바꿔 올라간다
	var now := power(stats({}, k), w)
	for turn in 3:
		var was := now
		for s in D.SLOTS: for it in pool[s]:
			var x := power(stats(it, k), w)
			if x > now:
				k[s] = it
				now = x
		if now == was: break
	return k

static func naught() -> Dictionary: return {"atk": 0, "hp": 0, "armor": 0, "heal": 0, "crit": 0, "critd": 0, "aspd": 0, "mspd": 0, "skill": 0, "cdr": 0, "gold": 0, "luck": 0, "guard": 0, "atkp": 0, "hpp": 0, "all": 0, "kill": 0, "dashr": 0, "rest": 0, "fx": {}, "sets": {}, "own": [], "kind": "sword"}
static func tidy_(x: float) -> String: return Ui.num(roundi(x)) if absf(x) >= 100 else ("%.1f" % x).trim_suffix(".0")
func parts(k: String) -> Array: # 이 능력치가 어디서 왔나: [[이름, 값]...]
	var l := {}
	for n in ["맨몸", "장비", "지역 세트", "유물", "이번 모험", "칭호", "레벨과 훈련", "펫"]: l[n] = naught()
	l["맨몸"].merge({"atk": 8, "hp": 100, "crit": 5, "critd": 50}, true)
	var sets := {}
	for slot in D.SLOTS:
		var it := at(slot)
		if not it: continue
		var g := gear(it)
		for x in g: l["장비"][x] += g[x]
		if it.u: gift(l["장비"], D.UNIQ[it.u])
		if it.u and D.UNIQ[it.u].has("set"): sets[D.UNIQ[it.u].set] = sets.get(D.UNIQ[it.u].set, 0) + 1
	for x in sets: for n in [2, 4]: if sets[x] >= n: gift(l["지역 세트"], D.SETS[x][n])
	if run:
		for b in run.relics: gift(l["유물"], D.RELIC[b], run.relics[b])
		for x in combos(): gift(l["유물"], D.COMBO[x])
		for x in run.mod: l["이번 모험"][x] += run.mod[x]
		for x in D.REST_UP: l["이번 모험"][x] += D.REST_UP[x] * int(run.get("rested", 0))
	gift(l["칭호"], D.COSTUME[save.costume])
	var up := grown()
	for x in up: l["레벨과 훈련"][x] += up[x]
	if save.pet and D.PET.has(save.pet): for x in D.PET[save.pet].get("s", {}): l["펫"][x] += D.pet_num(D.PET[save.pet].s[x], pet_level(save.pet))
	var more: String = {"atk": "atkp", "hp": "hpp"}.get(k, "")
	var pc := "%" if D.STAT.get(k, D.MORE.get(k))[1] else ""
	var o := []
	for n in l:
		var t := []
		if l[n][k]: t.append("+%s%s" % [tidy_(l[n][k]), pc])
		if more and l[n][more]: t.append("+%s%%" % tidy_(l[n][more]))
		if t: o.append([n, "  ".join(t)])
	return o
func stats(swap := {}, eq := {}) -> Dictionary: # swap: 비교용으로 바꿔 낄 장비, eq: 미리 찾아 둔 kit()
	var s := naught()
	s.merge({"atk": 8, "hp": 100, "crit": 5, "critd": 50}, true)
	for slot in D.SLOTS:
		var it: Dictionary = swap if swap and swap.slot == slot else eq[slot] if eq else at(slot)
		if not it: continue
		var g := gear(it)
		for k in g: s[k] += g[k]
		if it.u:
			var u: Dictionary = D.UNIQ[it.u]
			gift(s, u)
			if Own.has(it.u): s.own.append(it.u)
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
		for k in combos(): gift(s, D.COMBO[k])
		for k in run.mod: s[k] += run.mod[k]
		for k in D.REST_UP: s[k] += D.REST_UP[k] * int(run.get("rested", 0)) # 푹 쉰 무기
	gift(s, D.COSTUME[save.costume])
	var up := grown()
	for k in up: s[k] += up[k]
	if save.pet and D.PET.has(save.pet): # 함께 다니는 펫
		var o: Dictionary = D.PET[save.pet]
		for k in o.get("s", {}): s[k] += D.pet_num(o.s[k], pet_level(save.pet))
	s.atk *= 1.0 + s.atkp / 100.0
	s.hp *= 1.0 + s.hpp / 100.0
	for k in D.CAP: s[k] = minf(s[k], D.CAP[k])
	return s

func givers() -> Dictionary: # 효과마다 그것을 주는 장비와 유물의 그림. 힘이 나올 때 머리 위에 비친다
	var o := {}
	var put := func(l: Array, ic: String): for k in l: if ic not in o.get_or_add(k, []): o[k].append(ic)
	for slot in D.SLOTS:
		var it := at(slot)
		if not it or not it.u: continue
		put.call(D.powers(D.UNIQ[it.u]), "i_" + it.u)
	if run: for b in run.relics: put.call(D.powers(D.RELIC[b]), "r_" + b)
	var worn_: Dictionary = stats().sets
	for id in worn_: # 세트의 힘은 걸친 세트 장비 가운데 하나로
		for n in [2, 4]: if worn_[id] >= n: for slot in D.SLOTS:
			var it := at(slot)
			if it and it.u and D.UNIQ[it.u].get("set", "") == id:
				put.call(D.SETS[id][n].fx, "i_" + it.u)
				break
	return o
static func gift(s: Dictionary, o: Dictionary, n := 1) -> void: # 유물·장비·칭호의 능력치와 효과를 얹는다
	for k in o.get("s", {}): s[k] += o.s[k] * n
	for k in D.powers(o): s.fx[k] = s.fx.get(k, 0) + 1

# 전투력: 공격(실제로 내는 초당 피해)과 버티기(실제로 견디는 피해)를 곱해서 견준다. 같은 차림이면 언제나 같은 값이다
# 공격 = 공격력 × 치명타 × 모든 피해 × (기본 공격 × 공격 속도 + 스킬 × 스킬 피해 ÷ 재사용 + 궁극기 × 스킬 피해) × 특수 효과
# 버티기 = 생명력 × 방어력 × 받는 피해 감소 × (특수 효과 + 회복 + 이동 속도)
static func swing(s: Dictionary) -> Array: # [기본 공격, 스킬, 궁극기]가 지금 능력치로 불어난 몫
	var o: Array = D.PART_OF[s.kind]
	return [o[0] * (1 + s.aspd / 100.0), o[1] * (1 + s.skill / 100.0) / (1 - s.cdr / 100.0), o[2] * (1 + s.skill / 100.0) * (1 + s.aspd / 200.0)]
static func bonus(s: Dictionary) -> Array: # [[효과, 공격 몫, 버티기 몫]...]
	var l := []
	for k in s.fx:
		var o: Array = D.WORTH.get(k, [0, 0])
		var x: float = o[0] * (minf(1, s.crit / 100.0) / .3 if k in D.CRITTY else 1.0)
		if x or o[1]: l.append([k, x, o[1] * (s.fx[k] if k == "dash1" else 1)])
	for id in s.own: l.append(["own:" + id, Own.worth(id)[0], Own.worth(id)[1]])
	return l
static func mend(s: Dictionary) -> float: return .45 * (1 - exp(-.8 * (s.heal / s.hp * 100 + s.kill))) + s.mspd / 180.0 + s.dashr / 500.0 + s.rest / 40.0 # 회복하고 피하는 몫
static func might(s: Dictionary) -> Array: # [공격의 힘, 버티는 힘]
	var off := 1.0
	var tough := 1.0 + mend(s)
	for o in bonus(s):
		off += o[1]
		tough += o[2]
	var w := swing(s)
	var dps: float = s.atk * (1 + minf(1, s.crit / 100.0) * s.critd / 100.0) * (1 + s.all / 100.0) * (w[0] + w[1] + w[2])
	return [dps * off, s.hp * (1 + s.armor / D.TOUGH) / (1 - s.guard / 100.0) * tough]
static func sides(s: Dictionary) -> Array: # 화면에 보이는 공격과 버티기. 전투력과 같은 눈금이다
	var o := might(s)
	return [roundi(9.5 * o[0]), roundi(1.9 * o[1])]
static func power(s: Dictionary, w := .6) -> int:
	var o := might(s)
	return roundi(9.5 * pow(o[0], w) * pow(o[1] / 5.0, 1 - w))
func aim_() -> String: return save.opt.get("aim", "even") if D.AIM.has(save.opt.get("aim", "even")) else "even"
func share(it: Dictionary) -> int: # 이 장비 한 점이 얹어 주는 전투력. 둘의 차이가 바꿔 입을 때 오르내리는 값과 꼭 같다
	var k := kit()
	return force(stats(it, k)) - force(stats({"slot": it.slot, "kind": it.get("kind", ""), "base": {}, "aff": [], "u": "", "plus": 0, "r": 0, "id": -9}, k))
func force(s: Dictionary) -> int: return power(s) # 보여 주는 전투력. 입는 방식을 바꿔도 달라지지 않는다
func score(s: Dictionary) -> int: return power(s, D.AIM[aim_()][0]) # 무엇을 입을지 고를 때의 잣대

func combos() -> Array: return D.COMBO.keys().filter(func(k): return D.COMBO[k].r.all(func(x): return run.relics.has(x))) if run else []
func would(id: String) -> Array: # 이 유물을 고르면 새로 깨어날 조합
	return D.pairs(id).filter(func(k): return not run.relics.has(id) and D.COMBO[k].r.all(func(x): return x == id or run.relics.has(x)))
func relic(id: String) -> Array: # 새로 깨어난 조합을 돌려준다
	var a: float = stats().hp
	var woke := would(id)
	count("picks")
	for k in woke:
		save.combo[k] = int(save.combo.get(k, 0)) + 1
		count("combos")
	run.relics[id] = 1 # 한 판에 같은 유물은 한 번뿐이다
	save.relics[id] = int(save.relics.get(id, 0)) + 1
	var b: float = stats().hp
	run.hp = minf(b, run.hp + maxf(0, b - a))
	for k in D.powers(D.RELIC[id]): woke += windfall(k, id)
	return woke
var extra := [] # 유물이 데려온 유물. 화면이 알린 뒤 비운다
func windfall(k: String, id: String) -> Array: # 얻는 즉시 벌어지는 일
	var woke := []
	match k:
		"gacha": run.again += 3
		"evolve":
			var o := swap(id)
			if o: extra.append(o[1])
		"present", "santa": for i in 2:
			var l := D.RELIC.keys().filter(func(x): return D.RELIC[x].r == (0 if k == "present" else 2) and not run.relics.has(x))
			if l.is_empty(): break
			var x: String = l[rng.randi() % l.size()]
			extra.append(x)
			woke += relic(x)
	return woke

func relic_choices(src: String) -> Array: # 등급을 먼저 뽑고 그 등급에서 하나. 그 등급을 다 모았으면 가까운 등급으로
	var st := stats()
	var o := []
	for i in (4 if st.fx.has("four") else 3):
		var r := Loot.pull(Loot.relic_odds(src, st.luck), rng)
		for gap in [0, -1, 1, -2, 2, -3, 3, -4, 4, -5, 5, -6, 6, -7, 7]:
			var l := D.RELIC.keys().filter(func(k): return D.RELIC[k].r == r + gap and k not in o and not run.relics.has(k))
			if l:
				o.append(l[rng.randi() % l.size()])
				break
	return o

# ---------- 마을 ----------
func plus_cost(it: Dictionary) -> int: return fee(it, it.plus)
static func fee(it: Dictionary, n: int) -> int: return ceili(D.STONE[it.r] * pow(D.PLUS_COST, n) - .01) # +n에서 한 번 두드리는 데 드는 강화석
static func spent(it: Dictionary, n: int) -> float: # 이 장비를 +n까지 올리는 데 보통 드는 강화석
	return range(n).reduce(func(a, i): return a + fee(it, i) * 100.0 / D.PLUS[i][0], 0.0)
static func paid(it: Dictionary) -> float: # 이 장비에 들어간 강화석. 값이 바뀌기 전에 올린 단계는 그때 쓴 만큼
	var was := mini(int(it.get("was", 0)), it.plus)
	return (it.get("back", 0) if was else 0) + spent(it, it.plus) - spent(it, was)
func reroll_cost(it: Dictionary) -> int: return roundi(110 * (1 + .5 * it.r) * pow(1.35, mini(it.rr, 12)))

func risky(it: Dictionary) -> bool: return it.plus < D.PLUS.size() and D.PLUS[it.plus][1] > 0
func enhance(id: int, safe_ := false) -> int: # 1 성공, 0 실패(그대로), -1 불가, -2 파괴. 주문서(safe_)는 결과가 어떻든 한 장 사라진다. 잠근 장비는 주문서 없이 부서질 수 있는 강화를 하지 않는다
	var it := find(id)
	if run or not it or it.plus >= D.PLUS.size() or save.stone < plus_cost(it) or safe_ and save.scroll < 1 or (it.lock and risky(it) and not safe_): return -1
	save.stone -= plus_cost(it)
	if safe_: save.scroll -= 1
	var p: Array = D.PLUS[it.plus]
	var x := rng.randf() * 100
	var o := 1 if x < p[0] else -2 if x >= 100 - p[1] and not safe_ else 0
	if o == 1:
		it.plus += 1
		if it.slot == "weapon": save.n.edge = maxi(int(save.n.get("edge", 0)), it.plus)
		save.n.top_plus = maxi(int(save.n.get("top_plus", 0)), it.plus)
		count("forged")
	elif o == -2: shatter(it)
	write()
	return o
func shatter(it: Dictionary) -> void: # 부서진 장비. 강화석 조각은 건지고, 입던 자리는 남은 것으로 채운다
	save.items.erase(it)
	save.stone += scrap(it)
	count("broken")
	if save.equip.get(it.slot, -1) != it.id: return
	save.equip.erase(it.slot)
	var l: Array = save.items.filter(func(i): return i.slot == it.slot)
	if it.slot == "weapon":
		if not l.any(func(i): return i.kind == it.kind): # 빈손으로는 못 나간다
			var w := Loot.plain("weapon", 0, rng, it.kind)
			own(w)
			l.append(w)
		l = l.filter(func(i): return i.kind == it.kind)
	l.sort_custom(func(a, b): return force(stats(a)) > force(stats(b)))
	if l: save.equip[it.slot] = l[0].id

# ---------- 합성: 이름과 랭크까지 같은 장비 셋을 모아 한 랭크 위로. 등급은 그대로다 ----------
static func twin(it: Dictionary) -> String: # 같은 장비인가: 같은 이름, 같은 등급, 같은 랭크. 흔한 것(일반, 희귀, 영웅)은 생김새가 여섯이나 되니 부위만 같으면 된다
	return "%s %d %d" % [it.u if it.u else it.kind if it.slot == "weapon" else it.slot, it.r, D.q(it)]
func kin(it: Dictionary) -> Array: # 합칠 수 있는 같은 장비들. 첫째가 남을 것: 입은 것, 많이 강화한 것, 좋은 것부터
	var k := twin(it)
	return ranked([] if Loot.given(it) else save.items.filter(func(i): return twin(i) == k and not Loot.given(i) and (not i.lock or i.id == it.id)), it.id)
func like(it: Dictionary) -> int: # 가진 것을 통틀어 같은 장비가 몇 개인가
	var k := twin(it)
	return all().filter(func(i): return twin(i) == k and not i.lock and not Loot.given(i)).size()
func ranked(l: Array, first := -1) -> Array:
	var on: Array = save.equip.values()
	l.sort_custom(func(a, b):
		if (a.id in on) != (b.id in on): return a.id in on
		if (a.id == first) != (b.id == first): return a.id == first
		if a.plus != b.plus: return a.plus > b.plus
		return better_made(a, b))
	return l
static func better_made(a: Dictionary, b: Dictionary) -> bool: # 옵션이 더 좋게 나온 것
	var x := rolled(a)
	var y := rolled(b)
	return x > y if x != y else a.id > b.id
static func rolled(it: Dictionary) -> float: return it.aff.reduce(func(s, a): return s + Loot.luck(it, a), 0.0)
func picks_of(l: Array) -> Array: # 남을 것 하나와 재료들. 재료는 가장 아쉽지 않은 것부터
	return [l[0]] + l.slice(1 - D.JOIN) if ready(l) else []
func joinable(it: Dictionary) -> bool: return not run and D.q(it) < D.QUAL.size() - 1 and kin(it).size() >= D.JOIN
func joined(l: Array) -> Dictionary: # 합친 모습: 랭크만 하나 오른다. 강화는 그 가운데 가장 높은 것, 옵션은 남는 것의 것
	var it: Dictionary = l[0].duplicate(true)
	for o in l: if o.plus > it.plus: # 가장 높은 강화를 이어받는다
		for k in ["was", "back"]:
			it.erase(k)
			if o.has(k): it[k] = o[k]
		it.plus = o.plus
	it.q = mini(D.q(it) + 1, D.QUAL.size() - 1)
	var k: float = D.QUAL[it.q][1] / D.QUAL[D.q(l[0])][1]
	Loot.ground(it)
	for a in it.aff: a[1] = maxi(a[1], roundi(a[1] * k))
	return it
static func refund(l: Array) -> int: # 합성할 때 재료에 들어간 강화석은 모두 돌려받는다. 합성은 손해가 없다
	return roundi(l.reduce(func(a, o): return a + paid(o), 0.0) - paid(joined_(l)))
static func joined_(l: Array) -> Dictionary: return l.reduce(func(a, o): return o if o.plus > a.plus else a, l[0])
func join(id: int, keep := true) -> Dictionary: # 합친다. {k, r, it, new}. 못 하면 빈 것
	var it := find(id)
	if not it or not joinable(it): return {}
	var l := picks_of(kin(it))
	var o := joined(l)
	var back := refund(l)
	save.stone += back
	for i in range(1, l.size()): drop_item(l[i])
	l[0].clear()
	l[0].merge(o)
	count("joined")
	if keep: write()
	return {"k": "gear", "r": l[0].r, "it": l[0], "new": false, "join": true, "stone": back}
func drop_item(it: Dictionary) -> void:
	save.items.erase(it)
	if save.equip.get(it.slot, -1) == it.id: save.equip.erase(it.slot)
func recipes() -> Array: # 둘 이상 모인 같은 장비들 [[장비...], ...]. 합칠 수 있는 것, 높은 등급과 랭크부터
	var g := {}
	for i in save.items: if not i.lock and not Loot.given(i) and D.q(i) < D.QUAL.size() - 1: g.get_or_add(twin(i), []).append(i)
	var l: Array = g.values().filter(func(x): return x.size() > 1).map(func(x): return ranked(x))
	l.sort_custom(func(a, b):
		if ready(a) != ready(b): return ready(a)
		if a[0].r != b[0].r: return a[0].r > b[0].r
		if D.q(a[0]) != D.q(b[0]): return D.q(a[0]) > D.q(b[0])
		return a.size() > b.size() if a.size() != b.size() else twin(a[0]) < twin(b[0]))
	return l
static func ready(l: Array) -> bool: return l.size() >= D.JOIN and D.q(l[0]) < D.QUAL.size() - 1
func join_all() -> Array: # 등급을 가리지 않고 낮은 랭크부터 한꺼번에. 재료에 들어간 강화석은 모두 돌려받는다
	var out := []
	for q in D.QUAL.size() - 1: for x in recipes():
		if D.q(x[0]) != q: continue
		while ready(x):
			out.append(join(x[0].id, false))
			x = kin(x[1]) if x.size() > D.JOIN else []
	if out: write()
	var last := [] # 더 높은 것의 재료가 되었거나 또 오른 것은 한 번만
	for i in out.size(): if save.items.any(func(x): return is_same(x, out[i].it)) and not out.slice(i + 1).any(func(x): return is_same(x.it, out[i].it)): last.append(out[i])
	return last
const AUTO := 4 # 유적 등급부터는 하나씩 합칠 때 한 번 물어본다
func join_count() -> int: return recipes().filter(func(x): return ready(x)).size()

func reroll(id: int, i: int) -> bool:
	var it := find(id)
	if run or not it or i >= it.aff.size() or save.gold < reroll_cost(it): return false
	save.gold -= reroll_cost(it)
	var old: String = it.aff[i][0]
	it.aff[i] = Loot.affix(it, rng, old) # 원래 옵션은 다시 나오지 않는다
	it.rr += 1
	write()
	return true

func scrap(it: Dictionary) -> int: return D.MELT[it.r] * roundi(pow(D.JOIN, D.q(it))) # 몸에서 나오는 강화석. 셋을 합성하면 꼭 세 배다

# ---------- 분해 ----------
func value(it: Dictionary) -> int: return scrap(it) + floori(D.BACK * paid(it) + .001) # 분해하면 나오는 강화석: 몸값과, 강화에 든 것의 70%
func safe(it: Dictionary) -> bool: # 잠갔거나 입은 것. 던전에서는 방에 들어설 때 입고 있던 것도 (꺼졌다 켜지면 그때로 돌아간다)
	return it.lock or Loot.given(it) or it.id in save.equip.values() or it.id in worn().values() or (run and it.id in save.run.get("worn", {}).values())
func heap(r: int) -> Array: # 한꺼번에 치울 것: r 등급 이하. 입거나 잠근 것, 강화한 것은 남기고, 갈아입을 것도 부위와 무기 종류마다 가장 좋은 하나씩 남긴다
	var k := kit()
	var now := score(stats())
	var best := {}
	for i in all():
		var other: bool = i.slot == "weapon" and i.kind != k.weapon.get("kind", "")
		if i.id in worn().values() or not other and not better(i, k, now): continue
		var g: String = i.kind if other else i.slot
		var p := force(stats(i, k))
		if p > best.get(g, [-1])[0]: best[g] = [p, i.id]
	var stay := best.values().map(func(x): return x[1])
	return all().filter(func(i): return i.r <= r and i.plus == 0 and i.id not in stay and not safe(i))
func melt(id: int, keep := true) -> int: # 여러 개를 분해할 때는 저장을 마지막에 한 번만 한다
	var it := find(id)
	if not it or safe(it): return 0
	var g := value(it)
	count("sold")
	if unsafe(id): # 던전에서 주운 것은 이번 막의 강화석이 된다
		run.bag.erase(it)
		run.stone += g
		return g
	save.items.erase(it)
	save.stone += g
	if keep: write()
	return g
func melt_all(r: int) -> int: return melt_these(heap(r).map(func(i): return i.id)) # r 등급 이하 모두
func melt_these(ids: Array) -> int: # 골라 둔 것 모두
	var g := 0
	for id in ids: g += melt(id, false)
	write()
	return g

# ---------- 칭호 ----------
func count(k: String) -> void: save.n[k] = int(save.n.get(k, 0)) + 1
func tally(k: String) -> int: # 해금 기록
	match k:
		"kills", "tier": return save[k]
		"relics": return save.relics.size()
		"bosskinds": return D.BOSS.keys().filter(func(b): return beat(b) > 0).size()
		"petkinds": return save.pets.size()
		"combokinds": return save.combo.size()
		"level": return save.level
		"gear": return save.codex.keys().filter(func(i): return Atlas.AT.has("i_" + i)).size()
	return int(save.n.get(k, 0))
func news() -> Array: # 새로 얻은 칭호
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

func todo() -> String: # 처음 얼마 동안 마을에서 알려 주는 다음 할 일 하나
	if save.kills == 0: return "아래의 던전을 눌러 첫 모험을 떠나세요!"
	if save.level > 15: return ""
	if points() > 0: return "할 일: 수련장에서 레벨 점수를 써 보세요"
	if save.egg > 0: return "할 일: 장비 창의 펫에서 알을 깨워 보세요"
	return ""
func badge(id: String) -> bool: # 마을 건물에 볼일이 생겼다
	match id:
		"dojo": return points() > 0
		"bag", "pet": return save.egg > 0
	return false

# ---------- 상점 (던전의 떠돌이 가게와 마을 가게) ----------
# 진열대 하나: wares 물건 [{k, n, ..}]. 장비는 팔지 않는다
func stand() -> Dictionary:
	if run: return run
	if not save.market.has("wares"): fill_market()
	return save.market
func purse() -> int: return save.gold + (run.gold if run else 0)
func spend(n: int) -> bool: # 모은 골드부터 쓴다
	if purse() < n: return false
	var a := mini(run.gold, n) if run else 0
	if run: run.gold -= a
	save.gold -= n - a
	return true
func stock() -> void: # 떠돌이 가게
	run.wares = []
	for i in 2:
		var had_: Array = run.wares.map(func(w): return w.id)
		var l := []
		var r := Loot.pull(Loot.relic_odds("elite", stats().luck), rng)
		while l.is_empty() and r >= 0:
			l = D.RELIC.keys().filter(func(k): return D.RELIC[k].r == r and k not in had_ and not run.relics.has(k))
			r -= 1
		if l: run.wares.append({"k": "relic", "id": l[rng.randi() % l.size()], "n": 1})
	run.wares.append({"k": "snack", "n": 1})
	run.wares.append({"k": "stone", "n": 3})
	var l := D.TREATS.duplicate()
	for i in 2: run.wares.append({"k": l.pop_at(rng.randi() % l.size()), "n": 1})
func fill_market() -> void: # 마을 가게. 모험을 다녀올 때마다 다시 채워진다. 강화석과 주문서는 떨어지지 않는다
	save.market = {"n": 0, "wares": [{"k": "stone", "n": 99}, {"k": "stones", "n": 99}, {"k": "scroll", "n": 99}, {"k": "cookie", "n": 3}, {"k": "pack", "n": 1}, {"k": "egg", "n": 2}]}
func ware_cost(w: Dictionary) -> int:
	var k: float = D.PRICE[D.RELIC[w.id].r] * .9 + 20 if w.k == "relic" else D.WARE[w.k].cost * (pow(1.3, 3 - w.n) if w.k == "cookie" else 1.0)
	return roundi(k * (.7 if stats().fx.has("haggle") else 1.0))
func buy_ware(i: int) -> Dictionary: # 얻은 것을 돌려준다. 못 샀으면 빈 것
	var w: Dictionary = stand().wares[i]
	if w.n < 1 or stuffed(w) or not spend(ware_cost(w)): return {}
	if w.k not in ["stone", "stones", "scroll"] or run: w.n -= 1
	var o := {"k": w.k}
	match w.k:
		"relic":
			o.id = w.id
			o.woke = relic(w.id)
		"snack": run.hp = minf(stats().hp, run.hp + stats().hp * .4 * D.MILD)
		"parfait": run.hp = stats().hp
		"dice": run.again += 2
		"cookie": o.level = grow(D.cookie(save.tier))
		"pack":
			var l := []
			var r := Loot.pull(Loot.relic_odds("boss", stats().luck), rng)
			while l.is_empty():
				l = D.RELIC.keys().filter(func(k): return D.RELIC[k].r == r)
				r -= 1
			save.pack = l[rng.randi() % l.size()]
			o.id = save.pack
		"egg": save.egg += 1
		"stone", "stones": # 던전에서 산 것은 돌아올 때 마을 것과 합친다
			if run: run.stone += D.WARE[w.k].give
			else: save.stone += D.WARE[w.k].give
		"scroll": save.scroll += 1
	if D.WARE.has(w.k) and D.WARE[w.k].has("mod"): bless(D.WARE[w.k].mod)
	if run: checkpoint()
	else: write()
	return o
func stuffed(w: Dictionary) -> bool: # 지금 사도 소용없는 것
	return w.k in ["snack", "parfait"] and run.hp >= stats().hp - 1 or w.k == "pack" and save.pack != ""
func restock_cost() -> int: return roundi(40 * (1 + int(run.once.get("restock", 0))))
func restock() -> bool: # 떠돌이 가게의 물건을 바꾼다
	if not run or not spend(restock_cost()): return false
	run.once.restock = int(run.once.get("restock", 0)) + 1
	var left: Array = run.wares.duplicate(true)
	stock()
	for w in run.wares: # 이미 산 것은 다시 채워 주지 않는다
		for x in left: if x.k == w.k and w.k != "relic": w.n = x.n
	checkpoint()
	return true

# ---------- 뽑기 ----------
func pull_odds(k: String) -> Array: # 등급마다 확률
	if k == "pet": return D.PET_ODDS
	if k == "relic": return Loot.relic_odds("elite", stats().luck)
	return Loot.odds(D.GACHA[k].src, stats().luck, 0)
func pull_cost(k: String, n := 1) -> int: # 열 번은 한 번 값이 공짜. 던전의 유물 뽑기는 뽑을수록 비싸진다
	var c: float = D.GACHA[k].cost * (.7 if stats().fx.has("haggle") else 1.0)
	if k == "relic": c *= pow(1.5, int(run.once.get("rpull", 0)))
	return clean(c) * (9 if n >= 10 else n)
static func clean(x: float) -> int: # 딱 떨어지는 값: 200, 250, 300 … 1000, 1100 … 2000, 2500
	var z := pow(10, floorf(log(maxf(x, 10)) / log(10) + 1e-6))
	return roundi(snappedf(x, z * (.1 if x < z * 2 else .5)))
func pull_left(k: String) -> int: return D.GACHA[k].cap - int(save.pulls.get(k, 0)) # 이만큼 안에 좋은 것이 반드시 나온다
func pull(k: String, n := 1) -> Array: # 뽑은 것들 [{k, r, it | id, new, lv, was | id, woke}]. 못 뽑으면 빈 것
	var g: Dictionary = D.GACHA[k]
	if k == "relic" and (not run or n > 1) or k != "relic" and k != "gear" and run: return []
	if not spend(pull_cost(k, n)): return []
	var out := []
	for i in n:
		save.pulls[k] = int(save.pulls.get(k, 0)) + 1
		var least: int = g.top if g.cap and save.pulls[k] >= g.cap else g.ten if n >= 10 and i == n - 1 and not out.any(func(o): return o.r >= g.ten) else 0
		var o := {"k": "gear"}
		match k:
			"pet":
				o = born(least)
				o.k = "pet"
				o.r = D.PET[o.id].r
			"relic":
				run.once.rpull = int(run.once.get("rpull", 0)) + 1
				var l := []
				var r := Loot.pull(pull_odds(k), rng)
				for gap in [0, -1, 1, -2, 2, -3, 3, -4, 4, -5, 5, -6, 6, -7, 7, -8, 8, -9, 9]:
					if l.is_empty(): l = D.RELIC.keys().filter(func(x): return D.RELIC[x].r == r + gap and not run.relics.has(x))
				if l.is_empty(): break
				o = {"k": "relic", "id": l[rng.randi() % l.size()]}
				o.new = not save.relics.has(o.id)
				o.woke = relic(o.id)
				o.r = D.RELIC[o.id].r
			_:
				Loot.arm = run.get("arm", "") if run else ""
				for turn in 400: # 보장 차례에는 그 등급부터 나올 때까지
					o.it = Loot.roll(g.src, run.act if run else rng.randi() % 3, stats().luck, 0, rng)
					if o.it.r >= least: break
				Loot.arm = ""
				o.r = o.it.r
				o.new = not save.codex.has(D.page(o.it))
				stamp(o.it)
				if run: take(o.it)
				else:
					own(o.it)
					if o.r >= 3: count("legends")
		if o.r >= g.top: save.pulls[k] = 0
		count("pulled")
		out.append(o)
	if run: checkpoint()
	else: write()
	return out
