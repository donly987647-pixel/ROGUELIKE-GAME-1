class_name Dummy
extends Foe
# 마을 연습장의 허수아비. 맞기만 하고, 쓰러지지 않으며, 얼마나 아팠는지 세어 준다
var lean := 0.0
func stand(ar: Arena, at: Vector2, z: float) -> void:
	a = ar
	id = "dummy"
	kind = "dummy"
	p = at
	home_ = at
	big = z
	r = .62 * z
	top = 1e12
	hp = top
	born = 0
func chill() -> void: frozen = 1.4
func struck() -> void:
	flash = .1
	lean = clampf(last_d.x, -1, 1) * .28 if absf(last_d.x) > .1 else .2
	a.tally(last_m * top)
func tick(dt: float) -> void:
	flash -= dt
	clock += dt
	hop = maxf(0, hop - dt)
	stun = maxf(0, stun - dt)
	slow = maxf(0, slow - dt)
	frozen = maxf(0, frozen - dt)
	push = Vector2.ZERO
	p = p.lerp(home_, minf(1, dt * 7)) # 끌려가도 제자리로 돌아온다
	lean = lerpf(lean, 0, minf(1, dt * 7)) if absf(lean) > .01 else 0.0
	if a.clock - a.score.last > 3: hp = top # 쉬면 처음 상태로. 첫 타격 효과도 다시 볼 수 있다
	if burn > 0:
		burn -= dt
		burn_t -= dt
		if burn_t <= 0:
			burn_t = .5
			a.fx.burst(p, Color("ff8a2a"), 3, 3, 1.0)
			a.hurt(self, .28, {"sec": true, "mute": true, "dot": true})
func draw(c: CanvasItem) -> void:
	var q := p * Art.U
	Art.put(c, "shade", q, Vector2.ONE * r * 2.2, 0, Color(.16, .05, .2, .34))
	var col := Color(2.4, 2.4, 2.4) if flash > 0 else Color(.6, .88, 1.4) if frozen > 0 else Color(1.4, .95, .75) if burn > 0 and int(clock * 12) % 3 == 0 else Color.WHITE
	var s := maxf(0, flash) * 1.6
	Art.put(c, "toy_dummy%d" % int(flash > 0 or absf(lean) > .06), q, Vector2(1 + s, 1 - s) * big, lean * cos(clock * 22) if absf(lean) > .01 else 0.0, col)
	if stun > .3: for k in 2: Art.put(c, "star", q + Vector2(cos(clock * 6 + k * PI) * 9, -38 * big + sin(clock * 6 + k * PI) * 3), Vector2.ONE * .5)
