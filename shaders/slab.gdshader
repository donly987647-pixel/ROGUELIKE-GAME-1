shader_type canvas_item;
// 방 바닥 한 판을 그린다: 케이크처럼 옆면이 보이는 바닥, 물결 크림 테두리, 연못. 방에 들어갈 때 한 번만 그려 둔다
uniform vec2 size = vec2(720.0, 528.0);
uniform int parts = 1;
uniform vec4 part[10];
uniform float round_[10];
uniform int pits = 0;
uniform vec4 pit[4];
uniform float pitr[4];
uniform sampler2D tiles : repeat_enable, filter_nearest;
uniform sampler2D stage : repeat_disable, filter_nearest;
uniform vec2 stage_half = vec2(0.0);
uniform int motif = 0;
uniform vec3 cream : source_color = vec3(1.0);
uniform vec3 sponge : source_color = vec3(0.9, 0.7, 0.4);
uniform vec3 jam : source_color = vec3(1.0, 0.5, 0.6);
uniform vec3 water : source_color = vec3(0.4, 0.8, 0.9);
uniform bool empty = false;
const vec3 INK = vec3(0.29, 0.125, 0.21);
vec2 one(vec2 p, vec4 o, float k) { // 거리와 가장자리를 따라 잰 길이
	vec2 d = p - o.xy;
	vec2 a = abs(d) - o.zw + k;
	vec2 b = max(a, 0.0);
	float t = (b.x > 0.0 && b.y > 0.0) ? atan(b.y, b.x) * k : (a.x > a.y ? d.y : d.x);
	return vec2(min(max(a.x, a.y), 0.0) + length(b) - k, t);
}
vec2 land(vec2 p) {
	vec2 m = vec2(1e6, 0.0);
	for (int i = 0; i < parts; i++) { vec2 e = one(p, part[i], round_[i]); if (e.x < m.x) m = e; }
	return m;
}
vec2 pool(vec2 p) {
	vec2 m = vec2(1e6, 0.0);
	for (int i = 0; i < pits; i++) { vec2 e = one(p, pit[i], pitr[i]); if (e.x < m.x) m = e; }
	return m;
}
vec3 cake(float k, float x) { // 옆면: 흘러내린 크림, 빵, 잼, 빵
	float drip = 5.0 + 3.0 * sin(x * 0.42) + 2.0 * sin(x * 0.17 + 1.0);
	if (k < drip) return k > drip - 1.5 ? cream * 0.8 : cream * 0.94;
	if (k < drip + 1.0) return sponge * 0.62;
	if (k > 12.0 && k < 15.0) return jam;
	return k > 19.0 ? sponge * 0.72 : sponge * 0.88;
}
void fragment() {
	vec2 p = floor(UV * size) + 0.5 - size * 0.5;
	vec2 g = land(p);
	vec4 c = vec4(0.0);
	if (g.x > 0.0) {
		float k = 99.0;
		for (int i = 1; i < 32; i++) if (land(p - vec2(0.0, float(i))).x <= 0.0) { k = float(i); break; }
		if (k < 23.0) c = vec4(k > 21.0 ? INK : cake(k, p.x), 1.0);
		else if (k < 32.0) c = vec4(INK, 0.25);
		if (g.x < 2.0 && k > 23.0) c = vec4(INK, 1.0);
	} else {
		vec3 t = texture(tiles, p / 96.0).rgb;
		// 방마다 다른 바닥 무늬. 예고가 잘 보이도록 옅게
		vec2 q = p / 48.0;
		float m = 0.0;
		if (motif == 1) m = mod(floor(q.x) + floor(q.y), 2.0);
		else if (motif == 2) m = step(0.5, fract((p.x + p.y) / 68.0));
		else if (motif == 3) m = step(length(fract(q + vec2(0.5 * mod(floor(q.y), 2.0), 0.0)) - 0.5), 0.24);
		else if (motif == 4) m = step(0.5, fract(length(p * vec2(1.0, 1.15)) / 64.0));
		else if (motif == 5) m = step(0.5, fract(-g.x / 52.0));
		t *= 1.0 - 0.055 * m;
		if (stage_half.x > 0.0) { vec2 u = (p + stage_half) / stage_half * 0.5; if (all(greaterThan(u, vec2(0.0))) && all(lessThan(u, vec2(1.0)))) { vec4 e = texture(stage, u); t = mix(t, e.rgb, e.a); } }
		vec2 w = pool(p);
		float lip = 5.0 + 4.0 * abs(sin(g.y * 0.2618));
		if (abs(g.x + 22.0) < 1.0 && fract(g.y / 12.0) < 0.6) t = mix(t, cream, 0.4); // 안쪽의 점선 장식
		if (g.x > -lip - 5.0) t *= 0.86;
		if (w.x > 0.0 && w.x < 5.0 + 3.0 * abs(sin(w.y * 0.2618)) + 4.0) t *= 0.88;
		if (g.x > -lip) t = g.x > -1.5 ? mix(cream, vec3(1.0), 0.4) : cream;
		if (g.x <= -lip && g.x > -lip - 1.2) t = mix(cream, INK, 0.45);
		c = vec4(t, 1.0);
		float rim = 5.0 + 3.0 * abs(sin(w.y * 0.2618));
		if (w.x > 0.0 && w.x < rim) c.rgb = w.x > rim - 1.2 ? mix(cream, INK, 0.45) : cream;
		if (w.x <= 0.0) {
			float k = 99.0;
			for (int i = 1; i < 16; i++) if (pool(p - vec2(0.0, float(i))).x > 0.0) { k = float(i); break; }
			vec3 s = water;
			float wave = sin(p.x * 0.13 + 3.0 * sin(p.y * 0.05)) + sin(p.y * 0.55 + p.x * 0.03);
			if (wave > 1.55) s = mix(water, vec3(1.0), 0.45);
			else if (wave < -1.5) s = water * 0.88;
			if (w.x > -4.0) s = mix(s, vec3(1.0), 0.25);
			c = vec4(s, empty ? 0.0 : 1.0);
			if (k < 10.0) c = vec4(cake(k + 3.0, p.x) * 0.8, 1.0);
			else if (k < 13.0 && !empty) c.rgb *= 0.75;
			if (w.x > -1.5 || k > 9.0 && k < 11.0) c = vec4(INK, 1.0);
		}
	}
	COLOR = c;
}
