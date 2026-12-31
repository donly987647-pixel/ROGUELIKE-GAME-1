shader_type canvas_item;
// 화면이 불티를 내며 타들어 갔다가 다시 걷힌다. k 0 = 걷힘, 1 = 가림
uniform float k = 0.0;
uniform float wide = 1.78;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 43758.55); }
float n(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = (UV - 0.5) * vec2(wide, 1.0);
	float d = 1.0 - length(p) / (0.5 * length(vec2(wide, 1.0)));
	float m = d * 0.72 + (n(p * 7.0) * 0.6 + n(p * 19.0) * 0.28 + n(p * 47.0) * 0.12) * 0.28;
	float e = k * 1.12 - m;
	float edge = smoothstep(-0.06, 0.0, e) * (1.0 - smoothstep(0.0, 0.035, e)) * step(0.001, k);
	float dark = smoothstep(-0.02, 0.01, e) * step(0.001, k);
	COLOR = vec4(mix(vec3(0.016, 0.01, 0.012), vec3(1.0, 0.42, 0.08) * 1.3, edge), max(dark, edge * 0.9));
}
