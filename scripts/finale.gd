class_name Finale
extends Brawl
# 보스의 마지막 모습: 세 번째 공격마다 온 무대를 쓰는 큰 기술 하나. 모두 바닥에 먼저 보이고, 언제나 설 자리가 남는다
const KIND := {"cake": "halo", "pancake": "halo", "moon": "halo", "golem": "halo", "sundae": "comb", "toast": "comb", "train": "comb", "harp": "comb",
	"dragon": "halves", "fondue": "halves", "yeti": "halves", "kraken": "halves", "mole": "meteor", "snowman": "meteor", "pepper": "meteor", "eclair": "meteor",
	"gelato": "petals", "queenbee": "petals", "genie": "petals", "night": "petals", "rex": "pinwheel", "penguin": "pinwheel", "clown": "pinwheel", "ballet": "pinwheel", "whale": "pinwheel"}
const NAME := {"halo": "달콤한 물결", "comb": "줄줄이 와르르", "halves": "무대 뒤집기", "meteor": "간식 소나기", "petals": "꽃잎 탄막", "pinwheel": "바람개비"}
func go() -> void:
	var k: String = KIND.get(f.id, "halo")
	a.fx.text(f.p, NAME[k] + "!", Color("ffd84a"), 54, f.r * 3.4)
	a.fx.ring(f.p, 5, Color(1, .8, .4, 1), .6)
	a.sfx.play("roar", 1.25)
	call(k)
func halo() -> void: # 고리가 번갈아: 안전한 띠에 섰다가, 터지면 옆 띠로
	for j in 3: f.then(j * 1.25, func(): for i in range(j % 2, 5, 2): ring(f.p, 3.4 * i, 3.4 * (i + 1), 1.15, i == j % 2))
	end(4.1)
func comb() -> void: # 세로줄, 그 사이, 가로줄
	grid(false, 8, .96, 1.2, 0, 2)
	f.then(1.2, func(): grid(false, 8, .96, 1.15, 1, 2))
	f.then(2.4, func(): grid(true, 6, .96, 1.15, randi() % 2, 2))
	end(4.0)
func halves() -> void: # 무대가 절반씩 무너진다. 좌우, 그리고 위아래
	var s := 1 if randf() < .5 else -1
	for i in 3: f.then(i * 1.3, func():
		var d := Vector2.RIGHT * s * (1 if i == 0 else -1) if i < 2 else Vector2.DOWN * s
		f.warn({"p": Vector2.ZERO, "line": a.half.x if i < 2 else a.half.y, "w": (a.half.y if i < 2 else a.half.x) * 2, "dir": d, "t": t(1.25), "boom": true}))
	end(4.3)
func meteor() -> void: # 발밑으로 줄줄이 떨어지고, 끝에 커다란 것 하나
	for i in 7: f.then(i * .34, func(): spot(a.hero.p, 1.9, .85, {"boom": i % 2 == 0}))
	f.then(2.7, func(): spot(a.hero.p, 4.2, 1.2))
	end(4.3)
func petals() -> void: # 여섯 갈래 길이 조금씩 돌며 세 번
	f.spin(4, 6, .26, 7.0, .1, .95)
	end(4.4)
func pinwheel() -> void: # 마주 보는 두 조각씩 돌아가며
	var b := f.look().angle()
	for j in 4: f.then(j * 1.0, func(): for i in 2: slice(b + PI * i + PI / 2 * j + (PI / 4 if j > 1 else 0.0), PI / 2, 15.0, 1.0, i == 0))
	end(4.6)
