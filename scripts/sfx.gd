class_name Sfx
extends Node
# 효과음과 엔진 소리를 실행할 때 직접 합성한다. 외부 음원 파일이 없다.
var sounds := {}
var voices: Array[AudioStreamPlayer] = []
var engine := AudioStreamPlayer.new()
var screech := AudioStreamPlayer.new()
var music := AudioStreamPlayer.new()
var mute := false
var turn := 0
var last := {}

func _ready() -> void:
	sounds = {
		"count": tone([520, 520], .16, .35), "go": tone([1040, 1040], .5, .4), "boost": tone([160, 620], .55, .4, .55), "snap": tone([300, 780], .2, .3, .4),
		"stock": tone([660, 880, 1320], .24, .3), "coin": tone([1180, 1760], .1, .18), "wall": tone([150, 60], .18, .4, .6), "bump": tone([200, 120], .1, .3, .4),
		"hit": tone([700, 90], .6, .4, .3), "block": tone([900, 1400], .18, .3), "box": tone([600, 760, 900, 1200], .26, .25), "use": tone([420, 840], .14, .3),
		"rocket": tone([1200, 900, 1200, 900], .5, .3), "storm": tone([120, 40], .5, .45, .8), "lap": tone([784, 988, 1175], .35, .3), "jump": tone([260, 700], .3, .3), "pad": tone([300, 900], .35, .35, .3), "turn": tone([500, 400], .2, .3), "finish": tone([523, 659, 784, 1047], .7, .35),
		"pick": tone([523, 659, 784, 1047], .4, .28), "tap": tone([500, 620], .05, .2), "over": tone([392, 311, 247, 165], .9, .35),
	}
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		voices.append(p)
	engine.stream = loop_wave(0.0)
	screech.stream = loop_wave(.8)
	add_child(music)
	music.volume_db = -11
	add_child(engine)
	add_child(screech)

func pack(n: int, f: Callable) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n: data.encode_s16(i * 2, int(clampf(f.call(i), -1, 1) * 32000))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = data
	return w

func tone(freqs: Array, dur: float, vol: float, noise := 0.0) -> AudioStreamWAV:
	var n := int(dur * 22050)
	var ph := [0.0]
	return pack(n, func(i):
		var k := float(i) / n
		ph[0] += (lerpf(freqs[0], freqs[1], k) if freqs.size() == 2 else float(freqs[mini(int(k * freqs.size()), freqs.size() - 1)])) / 22050
		return ((1.0 - 4.0 * absf(fposmod(ph[0], 1.0) - .5)) * (1.0 - noise) + randf_range(-1, 1) * noise) * vol * pow(1.0 - k, 1.4))

func loop_wave(noise: float) -> AudioStreamWAV:
	var n := 8820 # 0.4초. 100Hz의 정수배라 이음매가 없다
	var w := pack(n, func(i):
		var p: float = i * 100.0 / 22050
		if noise > 0: return (randf_range(-1, 1) * .5 + sin(p * 9 * TAU) * .4) * .35
		return (fposmod(p, 1.0) - .5) * .5 + sin(p * TAU) * .3 + (fposmod(p * 1.5, 1.0) - .5) * .25)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_end = n
	return w

# 대륙별 배경음악. 같은 곡이면 이어서 튼다
func song(id: String, pitch := 1.0) -> void:
	if music.get_meta("id", "") != id:
		var w: AudioStreamWAV = load("res://music/%s.wav" % id)
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(round(w.get_length() * w.mix_rate))
		music.stop()
		music.stream = w
		music.set_meta("id", id)
	music.pitch_scale = pitch
	if mute: music.stop()
	elif not music.playing: music.play()

func drive(on: bool, speed: float, drift: bool, boost: bool) -> void:
	on = on and not mute
	if on != engine.playing:
		if on: engine.play()
		else: engine.stop()
	if on:
		engine.pitch_scale = .55 + speed / 34.0 * 1.0 + (.35 if boost else 0.0)
		engine.volume_db = -24
	drift = drift and on
	if drift != screech.playing:
		if drift: screech.play()
		else: screech.stop()
	screech.volume_db = -20

func play(id: String, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec()
	if mute or not sounds.has(id) or now - last.get(id, -99) < 60: return
	last[id] = now
	var v := voices[turn % voices.size()]
	turn += 1
	v.stream = sounds[id]
	v.pitch_scale = pitch
	v.volume_db = -4
	v.play()
