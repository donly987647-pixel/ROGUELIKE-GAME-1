extends SceneTree
# 봇이 시즌을 끝까지 달려 오류·막힘·난이도를 확인한다.
# godot --headless -s tests/bot.gd -- [설정 번호 0~3] [시즌 수]   (번호를 빼면 전부)
const D := preload("res://scripts/data.gd")

func _init() -> void:
	var bad := 0
	var arg := OS.get_cmdline_user_args()
	var runs := int(arg[1]) if arg.size() > 1 else 12
	var all := [["능숙한 첫 시즌", {}, 1.0], ["서툰 첫 시즌", {}, .45], ["드리프트 안 씀", {}, 0.0], ["능숙+강화 완료", {"top": 5, "gauge": 5, "life": 2}, 1.0]]
	for cfg in ([all[int(arg[0])]] if arg.size() > 0 else all):
		var wins := 0
		var reach := []
		var place := []
		reach.resize(10); reach.fill(0)
		place.resize(9); place.fill(0.0)
		var cnt := place.duplicate()
		var secs := 0.0
		var races := 0
		var stars := 0
		var boosts := 0
		for i in runs:
			var run := D.new_run("duck", cfg[1])
			while run.lives > 0 and run.stage < D.STAGES:
				var r := Race.new()
				r.setup(run, "boss" if run.stage % 3 == 2 else ["speed", "item", "rain", "gold", "crowd"].pick_random() if run.stage else "speed")
				var t := 0.0
				while not r.over and t < 240:
					drive(r, cfg[2])
					r.step(1 / 60.0)
					for e in r.ev: if e[0] == "boost": boosts += 1
					r.ev.clear()
					t += 1 / 60.0
				if not r.over or not is_finite(r.me.v):
					bad += 1
					print("막힘 ", run.stage, " ", r.me.prog, " ", r.track.length)
				secs += r.time
				races += 1
				place[run.stage] += r.me.rank
				cnt[run.stage] += 1
				run.stars += maxi(0, 4 - r.me.rank)
				if r.me.done <= r.conf.need:
					run.stage += 1
					for id in D.roll_parts(run, 1): run.parts[id] = int(run.parts.get(id, 0)) + 1
				else: run.lives -= 1
			reach[run.stage] += 1
			wins += int(run.stage >= D.STAGES)
			stars += run.stars
		for i in 9: place[i] = snappedf(place[i] / maxf(1, cnt[i]), .1)
		print("%s 우승 %d/%d 경기당 %.0f초 부스터 %.1f회 별 %.0f 도달 %s 평균순위 %s" % [cfg[0], wins, runs, secs / races, boosts / float(races), stars / float(runs), reach, place])
	quit(1 if bad else 0)

static func drive(r: Race, skill: float) -> void:
	var k := r.me
	var ahead := 9 + k.v * .42
	var goal := r.track.at(k.s + ahead, clampf(r.track.bend(k.s + ahead, 20) * 120, -4.5, 4.5))
	var a := angle_difference(k.va if k.drift else k.th, (goal - k.pos).angle())
	var b := r.track.bend(k.s + k.v * .3, 24)
	r.in_steer = 0.0 if absf(a) < .04 else signf(a)
	if randf() < (1 - skill) * .1: r.in_steer = 0
	if k.drift: r.in_drift = absf(b) > .013 and signf(b) == k.drift
	else: r.in_drift = skill > 0 and absf(b) > .026 and signf(b) == signf(a) and randf() < skill * .5
	r.in_boost = absf(r.track.bend(k.s, 60)) < .02
	r.in_item = randf() < .02
