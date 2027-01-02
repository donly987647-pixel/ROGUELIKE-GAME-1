shader_type canvas_item;
// 방 한 판을 그린다: 벽돌 벽으로 둘러싸인 바닥, 문에서 문으로 난 길, 못. 방에 들어갈 때 한 번만 그려 둔다
uniform vec2 size = vec2(720.0, 528.0);
uniform int parts = 1;
uniform vec4 part[10];
uniform float round_[10];
uniform int pits = 0;
uniform vec4 pit[4];
uniform float pitr[4];
uniform sampler2D tiles : repeat_enable, filter_nearest;
uniform sampler2D bricks : repeat_enable, filter_nearest;
uniform sampler2D stage : repeat_disable, filter_nearest;
uniform vec2 stage_half = vec2(0.0);
uniform int ways = 0;
uniform vec2 way[24];
uniform vec3 road : source_color = vec3(0.55, 0.38, 0.27);
uniform vec3 curb : source_color = vec3(0.36, 0.23, 0.19);
uniform float rough = 1.0; // 0이면 곧은 융단
uniform vec3 moss : source_color = vec3(0.3, 0.4, 0.3);
uniform vec3 water : source_color = vec3(0.26, 0.5, 0.65);
uniform float seed = 0.0;
uniform bool empty = false;
const vec3 INK = vec3(0.106, 0.078, 0.157);
float hash(vec2 p) { return fract(sin(dot(p + seed, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float one(vec2 p, vec4 o, float k) {
	vec2 a = abs(p - o.xy) - o.zw + k;
	return min(max(a.x, a.y), 0.0) + length(max(a, 0.0)) - k;
}
float land(vec2 p) {
	float m = 1e6;
	for (int i = 0; i < parts; i++) m = min(m, one(p, part[i], round_[i]));
	return m;
}
bool on(vec2 p) { return land((floor(p / 8.0) + 0.5) * 8.0) <= 0.0; } // 벽은 반듯한 돌 한 장씩 꺾인다
float pool(vec2 p) {
	p = (floor(p / 4.0) + 0.5) * 4.0;
	float m = 1e6;
	for (int i = 0; i < pits; i++) m = min(m, one(p, pit[i], pitr[i]));
	return m;
}
float lane(vec2 p) { // 길 가운데에서 얼마나 떨어졌나
	float m = 1e6;
	for (int i = 0; i + 1 < ways; i++) {
		vec2 a = way[i];
		vec2 d = way[i + 1] - a;
		m = min(m, length(p - a - d * clamp(dot(p - a, d) / max(dot(d, d), 0.01), 0.0, 1.0)));
	}
	return m;
}
vec3 brick(vec2 uv) { return texture(bricks, uv / vec2(96.0, 34.0)).rgb; }
void fragment() {
	vec2 p = floor(UV * size) + 0.5 - size * 0.5;
	vec4 c = vec4(0.0);
	if (!on(p)) {
		float k = 99.0;
		for (int i = 1; i < 36; i++) if (on(p + vec2(0.0, float(i)))) { k = float(i); break; }
		float s = 99.0; // 옆과 아래의 낮은 담
		for (int i = 1; i < 10; i++) {
			float f = float(i);
			if (on(p + vec2(f, 0.0)) || on(p - vec2(f, 0.0)) || on(p - vec2(0.0, f)) || on(p + vec2(f, -f)) || on(p - vec2(f, f))) { s = f; break; }
		}
		float b = 99.0;
		for (int i = 9; i < 24; i++) if (on(p - vec2(0.0, float(i))) || on(p - vec2(8.0, float(i))) || on(p + vec2(8.0, -float(i)))) { b = float(i); break; }
		if (k <= 34.0) { // 뒷벽의 앞면
			c = vec4(brick(vec2(p.x, 34.5 - k)), 1.0);
			if (k < 2.0) c.rgb = INK;
			if (!on(p + vec2(1.0, k)) && !on(p + vec2(1.0, k + 8.0)) || !on(p + vec2(-1.0, k)) && !on(p + vec2(-1.0, k + 8.0))) c.rgb = mix(c.rgb, INK, 0.5);
		} else if (s < 9.0) {
			c = vec4(brick(vec2(p.x + p.y, mod(p.y, 8.0))), 1.0);
			if (s < 2.0 || s > 8.0) c.rgb = INK;
		} else if (b < 24.0) c = vec4(b > 22.0 ? INK : brick(vec2(p.x, b + 6.0)) * 0.55, 1.0);
		else if (k == 35.0) c = vec4(INK, 1.0);
	} else {
		vec3 t = texture(tiles, p / 96.0).rgb;
		vec2 q = floor(p / 3.0) * 3.0;
		float m = noise(q / 34.0 + 7.0) + 0.35 * noise(q / 9.0); // 이끼와 그을음이 낀 자리
		if (m > 0.98) t = mix(t, moss, m > 1.02 ? 0.5 : 0.75);
		if (ways > 1) {
			float d = lane(rough > 0.0 ? q : p) + rough * (noise(q / 11.0) - 0.5) * 16.0;
			if (d < 17.0) {
				vec3 r = mix(road, curb, noise(q / 13.0 + 3.0) > 0.62 ? 0.3 : 0.0);
				if (hash(floor(p / 2.0)) > 0.985) r = mix(r, vec3(1.0, 0.9, 0.75), 0.3);
				if (rough <= 0.0) r = d > 12.0 && d < 14.0 ? vec3(0.78, 0.56, 0.24) : road * (0.96 + 0.08 * step(0.5, fract(p.y / 6.0)));
				t = d > 15.0 ? curb : r;
			}
		}
		if (stage_half.x > 0.0) { vec2 u = (p + stage_half) / stage_half * 0.5; if (all(greaterThan(u, vec2(0.0))) && all(lessThan(u, vec2(1.0)))) { vec4 e = texture(stage, u); t = mix(t, e.rgb, e.a); } }
		if (!on(p - vec2(0.0, 4.0))) t *= 0.55; // 벽이 드리운 그늘
		else if (!on(p - vec2(0.0, 11.0))) t *= 0.74;
		if (!on(p - vec2(4.0, 0.0))) t *= 0.72;
		c = vec4(t, 1.0);
		float w = pool(p);
		if (w > 0.0) {
			if (w < 9.0) c.rgb = w < 2.0 ? INK : w > 7.5 ? t * 0.5 : brick(vec2(p.x + p.y, mod(p.y, 8.0)));
		} else {
			float k = 99.0;
			for (int i = 1; i < 14; i++) if (pool(p - vec2(0.0, float(i))) > 0.0) { k = float(i); break; }
			float wave = sin(p.x * 0.13 + 3.0 * sin(p.y * 0.05)) + sin(p.y * 0.55 + p.x * 0.03);
			vec3 s = wave > 1.6 ? mix(water, vec3(1.0), 0.5) : wave < -1.4 ? water * 0.84 : water;
			c = vec4(s, empty ? 0.0 : 1.0);
			if (k < 11.0) c = vec4(k > 9.0 ? INK : brick(vec2(p.x, k + 12.0)) * 0.6, 1.0);
			else if (k < 14.0 && !empty) c.rgb *= 0.7;
		}
	}
	COLOR = c;
}
