extends "res://tests/power.gd"
# 고유 능력 저울: 봇이 떼 싸움과 보스 싸움을 하며 능력이 몇 초에 한 번 벌어지고 얼마나 때리는지 잰다 (Own.WHEN과 Own.HITS를 여기서 정한다)
# godot --headless --fixed-fps 30 --path . -s tests/own.gd -- <무기> <초> <능력,능력…|all:몇/몇|when:몇/몇|act:몇/몇>
# act는 때를 기다리지 않고 3초마다 벌여 한 번에 몇 대나 때리는지만 잰다
# 줄마다: 무기 능력 언제 무엇 | 떼: 몇 초에 한 번, 한 번에 몇 대 몫 | 보스: 같은 것
var line := []
var force := false
var casts := 0
func _initialize() -> void:
	super()
	var w := OS.get_cmdline_user_args()[2]
	force = w.begins_with("act")
	if not ":" in w: return
	var i := 1 if w.begins_with("when") else 2 # 무엇이(또는 언제) 벌어지나마다 대표 하나씩
	var seen := {}
	for k in Own.GIFT: if not seen.has(Own.GIFT[k][i]) and (i == 1 or Own.HITS.has(Own.GIFT[k][2])): seen[Own.GIFT[k][i]] = k
	var p := w.get_slice(":", 1).split("/")
	var l := seen.values()
	jobs = range(l.size()).filter(func(n): return n % int(p[1]) == int(p[0])).map(func(n): return l[n])
func set_up() -> void:
	super()
	own_st.fx.clear()
	own_st.crit = 25.0 # 고대 등급을 입을 무렵의 치명타
	own_st.own = [jobs[0]] if Own.GIFT.has(jobs[0]) else []
	m.arena.hero.beat.clear()
	casts = 0
	if force: own_st.own = []
func _process(dt: float) -> bool:
	var g: Dictionary = m.arena.gauge
	var was := mode
	var id: String = jobs[0]
	if force and g and t > casts * 3 + 1 and t < span - 2 and not m.arena.foes.is_empty() and m.arena.closest(m.arena.hero.p, 13):
		casts += 1
		Own.cast(m.arena.hero, id)
	var out := super(dt)
	if out or mode != was:
		if Own.GIFT.has(id):
			var n: int = casts if force else g.get("n" + Own.GIFT[id][1], 0)
			line.append("%6.1f초 %5.1f대 (초당 %.2f / 전체 %.2f)" % [span / maxf(n, .01), g.etc / maxf(1, n) / Own.force(id), g.etc / span, (g.main + g.skill + g.ult + g.etc) / span])
		if was == 1:
			print("## %s %s %s %s | %s" % [hand, id, Own.GIFT.get(id, ["", "-", "-"])[1], Own.GIFT.get(id, ["", "-", "-"])[2], " | ".join(line)])
			line.clear()
	return out
