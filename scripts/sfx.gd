class_name Sfx
extends Node
# 효과음은 켤 때 직접 합성한다. 배경음악은 tools/make_music.py가 만든 파일.
var bank := {}
var voices: Array[AudioStreamPlayer] = []
var music := AudioStreamPlayer.new()
var on := true
var tune := true
var turn := 0
var last := {}
var now := ""

func _ready() -> void:
	# [주파수들, 길이, 크기, 잡음 섞기, 저역 통과]
	var l := {
		"swing": [[500, 140], .13, .3, .92, .25], "heavy": [[260, 70], .26, .45, .9, .14], "bow": [[900, 300], .1, .28, .6, .4], "dash": [[380, 900], .14, .26, .55, .5],
		"gate": [[330, 520], .3, .35, .3, .5], "stamp": [[130, 36], .5, .9, .4, .2], "thud": [[88, 32], .3, .85, .3, .16], "crack": [[420, 90], .16, .4, .85, .45],
		"punch": [[170, 48], .1, .7, .3, .2], "hit": [[340, 120], .11, .6, .35, .5], "crit": [[760, 150], .17, .62, .35, .6], "die": [[300, 900], .13, .34, .25, .7], "hurt": [[420, 120], .26, .55, .3, .4],
		"slam": [[95, 34], .36, .6, .6, .12], "boom": [[110, 28], .6, .8, .6, .12], "bolt": [[1400, 90], .24, .4, .75, .6], "skill": [[180, 620], .3, .38, .35, .5], "cast": [[620, 380], .16, .22, .2, .5],
		"ult": [[70, 520], .8, .6, .4, .4], "roar": [[210, 70], .9, .7, .45, .16], "fall": [[300, 40], 1.3, .6, .2, .3], "coin": [[1500, 2100], .08, .14, 0, 1], "pick": [[520, 780], .12, .25, 0, 1],
		"rare": [[659, 880, 1175], .35, .3, 0, 1], "legend": [[523, 659, 784, 1047, 1319, 1568], 1.0, .4, 0, 1], "unique": [[440, 554, 659, 880, 1109, 1319, 1760], 1.3, .42, 0, 1], "mythic": [[392, 523, 659, 784, 1047, 1319, 1568, 2093, 2637], 1.9, .44, 0, 1],
		"graze": [[1200, 2400], .16, .22, .05, 1], "roll": [[900, 1000], .05, .2, .2, .8], "chest": [[300, 760], .3, .3, .3, .6],
		"clear": [[440, 554, 659], .5, .3, 0, 1], "heal": [[523, 659, 784, 1047], .6, .28, 0, 1], "tap": [[620, 480], .05, .2, .1, .7], "no": [[200, 150], .16, .3, .1, .4], "forge": [[1900, 1500], .3, .35, .3, .8],
		"level": [[392, 523, 659, 784, 1047, 1319], .9, .4, 0, 1], "secure": [[262, 392, 523, 659, 784, 1047, 1319, 1568], 1.8, .42, 0, 1], "jackpot": [[784, 988, 1175, 1568, 1976, 2349, 3136], 1.5, .4, .02, 1], "relic": [[587, 740, 880, 1175], .55, .3, 0, 1],
	}
	for k in l: bank[k] = make(l[k][0], l[k][1], l[k][2], l[k][3], l[k][4])
	for i in 14:
		var p := AudioStreamPlayer.new()
		add_child(p)
		voices.append(p)
	add_child(music)
	music.volume_db = -10

func make(fs: Array, dur: float, vol: float, noise: float, low: float) -> AudioStreamWAV:
	var n := int(dur * 22050)
	var data := PackedByteArray()
	data.resize(n * 2)
	var ph := 0.0
	var lp := 0.0
	var many := fs.size() > 2
	for i in n:
		var u := float(i) / n
		var s := 0.0
		if many: # 음을 차례로 쌓는 종소리
			for j in fs.size():
				var t := float(i) / 22050 - dur * .55 * j / fs.size()
				if t > 0: s += sin(t * fs[j] * TAU) * exp(-t * 5.0 / dur) * .42
		else:
			ph += lerpf(fs[0], fs[1], sqrt(u)) / 22050
			s = (sin(ph * TAU) + .4 * sin(ph * TAU * 2.02)) * (1.0 - noise) + randf_range(-1, 1) * noise
			s *= pow(1.0 - u, 1.8) * minf(1, i / 60.0)
		lp += (s - lp) * low
		data.encode_s16(i * 2, int(clampf(lp * vol * (1.0 + (1.0 - low) * 1.6), -1, 1) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = data
	return w

func play(id: String, pitch := 1.0) -> void:
	var t := Time.get_ticks_msec()
	if not on or t - last.get(id, -99) < 45: return
	last[id] = t
	var p := voices[turn % voices.size()]
	turn += 1
	p.stream = bank[id]
	p.pitch_scale = pitch
	p.volume_db = -5
	p.play()

func song(id: String) -> void:
	if id != now:
		now = id
		var w: AudioStreamWAV = load("res://music/%s.wav" % id)
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
		music.stop()
		music.stream = w
	if not tune: music.stop()
	elif not music.playing: music.play()
