shader_type canvas_item;
// 도트 효과를 한 칸씩 계산해 그린다: 충격파, 폭발, 칼 궤적, 찌르기, 타격, 연기, 웅덩이, 보호막.
// UV에 여러 값을 접어 넣는다. 정수 부분의 짝수 몫이 x는 진행(0~63), y는 종류 + 16 × 씨앗, 나머지가 그림 안의 자리다.
// 낮은 해상도 화면에 그리므로 여기의 한 점이 곧 도트 하나다. 빛깔은 늘 몇 단계로 끊는다
float hash(vec2 p) { p = fract(p * vec2(0.1031, 0.1030) + 0.07); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float cloud(vec2 p) { return noise(p) * 0.66 + noise(p * 2.1 + 17.0) * 0.34; }
vec3 lite(vec3 c) { return mix(c, vec3(1.0, 1.0, 0.94), 0.55); }
vec3 deep(vec3 c) { return c * vec3(0.66, 0.46, 0.72); }
vec4 tone(vec3 c, float x) { // 1 흰빛, 2 밝은 빛, 3 제 빛깔, 4 그늘, 그 아래는 빈칸
	if (x < 0.0) return vec4(0.0);
	if (x < 0.25) return vec4(deep(c), 0.85);
	if (x < 0.55) return vec4(c, 1.0);
	if (x < 0.8) return vec4(lite(c), 1.0);
	return vec4(1.0);
}
varying vec2 land; // 땅의 도트 자리
void vertex() { land = VERTEX; }
void fragment() {
	vec2 k = floor(UV / 2.0);
	vec2 uv = UV - k * 2.0;
	float t = k.x / 63.0;
	float seed = floor(k.y / 16.0);
	int kind = int(k.y - seed * 16.0 + 0.5);
	vec2 q = uv * 2.0 - 1.0;
	float size = 1.0 / max(0.0001, 2.0 * length(vec2(dFdx(UV.x), dFdy(UV.x)))); // 반지름의 도트 수
	float tall = 1.0 / max(0.0001, 2.0 * length(vec2(dFdx(UV.y), dFdy(UV.y))));
	vec3 c = COLOR.rgb;
	float d = length(q);
	float a = atan(q.y, q.x);
	vec2 cell = floor(q * size) / 9.0 + seed * 7.3;
	float one = 1.0 / size;
	vec4 o = vec4(0.0);
	if (kind == 0) { // 충격파: 얇은 흰 날이 앞서고 빛깔이 뒤따르다 조각조각 끊긴다
		float r = 0.98 * (1.0 - pow(1.0 - t, 3.0));
		float w = max(one * 1.6, min(0.26, 11.0 * one) * (1.0 - t) * (1.0 - t)); // 아무리 커도 굵기는 그만그만하다
		float e = (r - d) / w;
		float cut = noise(vec2(a * 5.0 + seed * 3.0, seed)) * 0.9 + 0.2;
		if (e > 0.0 && e < 1.0 && cut > t * t * 1.15) o = tone(c, (1.0 - e) * (1.15 - t * 0.6));
	} else if (kind == 1) { // 폭발: 번쩍, 뭉게뭉게, 가운데부터 비어 고리로 흩어진다
		float r = 0.62 + 0.36 * (1.0 - pow(1.0 - t, 3.0));
		float n = cloud(cell * 1.5 - q * t * 2.0);
		float body = (r - d) / 0.42 + (n - 0.5) * 1.1;
		float hole = smoothstep(0.1, 1.0, t) * 1.35 - d;
		float x = min(body, 1.0) - max(0.0, hole) * 1.6 - t * 0.55;
		if (t < 0.1) x = d < 0.45 + t * 2.0 + (n - 0.5) * 0.5 ? (d < 0.34 ? 1.0 : 0.6) : -1.0;
		o = tone(c, x);
	} else if (kind == 2 || kind == 3 || kind == 4) { // 칼 궤적: 머리가 앞서 돌고 꼬리는 결을 따라 갈라진다. 3 묵직하게, 4 가늘게
		float wide = kind == 3 ? 1.75 : kind == 4 ? 1.15 : 1.4;
		float head = mix(-wide, wide, 1.0 - pow(1.0 - min(1.0, t * 2.3 + 0.12), 2.0));
		float tail = mix(-wide, wide, pow(t, 1.5));
		float s = (a - tail) / max(0.05, head - tail);
		if (s > 0.0 && s < 1.0) {
			float w = (kind == 3 ? 0.5 : kind == 4 ? 0.2 : 0.34) * pow(s, 0.8) * min(1.0, (1.0 - s) * 7.0 + 0.25);
			w = max(w, one * 1.5) * (1.0 - t * 0.35);
			float e = (0.97 - d) / w; // 0이 바깥 날
			float vein = noise(vec2(d * size * 0.55, seed * 5.0 + s * 1.3));
			if (e > 0.0 && e < 1.0 && s > vein * (0.35 + t * 0.75) * (0.35 + e)) o = tone(c, 1.06 - e * 0.85 - (1.0 - s) * 0.4);
		}
	} else if (kind == 5) { // 찌르기: 앞으로 뻗는 창날 모양의 빛
		float head = 1.0 - pow(1.0 - min(1.0, t * 3.0 + 0.3), 3.0);
		float tail = t * t * 0.95;
		float s = (uv.x - tail) / max(0.02, head - tail);
		if (s > 0.0 && s < 1.0) {
			float w = min(1.0, (1.0 - s) * 5.0) * (0.35 + 0.65 * pow(s, 0.6)) * (1.0 - t * 0.5);
			float vein = noise(vec2(floor(q.y * tall) * 0.9 + seed * 11.0, uv.x * 3.0));
			float e = abs(q.y) / max(w, 1.0 / tall);
			if (e < 1.0 && s > vein * (0.2 + t)) o = tone(c, 1.05 - e * 0.75 - (1.0 - s) * 0.3);
		}
	} else if (kind == 6) { // 타격: 길고 짧은 빛살이 밖으로 달아나고 작은 고리가 남는다
		float n = 7.0;
		float g = a / 6.2831853 * n + seed * 0.37;
		float i = floor(g);
		float len = 0.5 + 0.5 * hash(vec2(i, seed + 2.0));
		if (abs(q.x) > d * 0.94) len = 1.05; // 때린 쪽으로 가장 길다
		float in_ = t * 0.95 * len;
		float side = abs(fract(g) - 0.5) * 2.0;
		float w = (1.0 - t * 0.6) * 0.5 * (1.0 - smoothstep(0.0, len, d)) + 0.06;
		if (d > in_ && d < len && side < w) o = tone(c, 1.1 - side / w * 0.5 - t * 0.35);
		if (t < 0.3 && d < 0.3 - t * 0.8) o = vec4(1.0);
	} else if (kind == 7) { // 연기: 위가 밝고 아래가 그늘진 뭉치. 작아지지 않고 삭아 없어진다
		float n = cloud(cell * 2.0 + vec2(0.0, t));
		float r = (0.55 + 0.4 * sqrt(t)) + (n - 0.5) * 0.4;
		if (d < r && n > t * 1.1 - 0.18) {
			float l = -q.y * 0.7 - q.x * 0.4 + (n - 0.5) * 0.5;
			o = vec4(l > 0.18 ? mix(c, vec3(1.0), 0.5) : l > -0.3 ? c : c * vec3(0.74, 0.7, 0.86), 1.0);
		}
	} else if (kind == 8 || kind == 9 || kind == 14) { // 끈적한 자국과 뜨거운 웅덩이: 여럿이 겹쳐도 무늬가 이어지게 땅의 자리로 결을 낸다. 14는 테두리를 뺀 속
		float n = cloud(cell * 1.3);
		float r = 0.9 + (n - 0.5) * 0.22 - (1.0 - t) * 0.5;
		if (d < r) {
			float e = (r - d) * size;
			float wave = cloud(floor(land) / 8.0 + vec2(TIME * 0.35, TIME * 0.2));
			if (kind == 14 && e < 1.5) discard;
			if (kind != 9) o = vec4(e < 1.5 ? deep(c) * 0.8 : wave > 0.66 ? lite(c) : wave < 0.36 ? c * vec3(0.84, 0.77, 0.86) : c, 1.0);
			 else o = vec4(e < 2.0 ? vec3(1.0, 0.12, 0.2) : wave > 0.66 ? vec3(1.0, 0.95, 0.6) : wave > 0.5 ? vec3(1.0, 0.76, 0.24) : wave > 0.32 ? vec3(1.0, 0.5, 0.12) : vec3(0.85, 0.26, 0.1), 1.0);
		}
	} else if (kind == 10) { // 정예의 발밑: 끊어진 두 겹 고리가 서로 반대로 돈다
		float g = fract((a + TIME * 1.6) / 6.2831853 * 6.0);
		float h = fract((a - TIME * 2.2) / 6.2831853 * 3.0);
		float e = (0.97 - d) * size;
		if (e > 0.0 && e < 2.0 && g < 0.62) o = vec4(e < 1.0 ? lite(c) : c, 1.0);
		else if (e > 3.0 && e < 4.2 && h < 0.5) o = vec4(c, 0.8);
		else if (e > 2.0) o = vec4(c, 0.12 + 0.14 * d * d);
	} else if (kind == 11) { // 보호막 방울: 가장자리가 진하고 빛 조각이 훑고 지나간다
		float e = (0.97 - d) * size;
		float sweep = fract((q.x + q.y) * 0.35 - TIME * 0.5);
		if (e > 0.0) o = e < 1.3 ? vec4(lite(c), 1.0) : e < 2.6 ? vec4(c, 0.7) : vec4(sweep < 0.09 ? vec3(1.0) : c, sweep < 0.09 ? 0.45 : 0.08 + 0.2 * d * d * d);
		if (d < 0.8 && d > 0.62 && a < -1.75 && a > -2.6) o = vec4(1.0, 1.0, 1.0, 0.85);
	} else if (kind == 12) { // 날아가는 것의 꼬리: 끝으로 갈수록 가늘고 이글거린다
		float s = uv.x; // 1이 머리
		float w = pow(s, 1.3) * (0.75 + 0.4 * noise(vec2(s * 5.0 - TIME * 22.0 + seed, seed)));
		float e = abs(q.y + (noise(vec2(s * 3.0 - TIME * 14.0, seed + 9.0)) - 0.5) * (1.0 - s) * 0.9) / max(w, 0.01);
		if (e < 1.0) o = tone(c, 1.0 - e * 0.5 - (1.0 - s) * 0.75);
		o.a *= smoothstep(0.0, 0.25, s);
	} else if (kind == 13) { // 빛기둥: 가운데가 희고 옆은 계단처럼 옅어진다. 위로 결이 흐른다
		float w = min(1.0, t * 7.0) * (1.0 - t * t);
		float e = abs(q.x) / max(w, 0.01);
		float up = uv.y;
		float vein = noise(vec2(floor(q.x * size) * 0.8 + seed, uv.y * 4.0 + TIME * 7.0));
		if (e < 1.0) o = vec4(e < 0.3 ? vec3(1.0) : e < 0.62 ? lite(c) : c, (e < 0.3 ? 0.85 : e < 0.62 ? 0.6 : 0.35) * smoothstep(0.0, 0.5, up) * (vein > 0.35 ? 1.0 : 0.55));
	}
	COLOR = vec4(o.rgb, o.a * COLOR.a);
}
