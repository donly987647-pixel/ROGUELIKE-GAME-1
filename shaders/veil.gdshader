shader_type canvas_item;
// 도넛 모양 구멍이 닫혔다 열린다. k 0 = 걷힘, 1 = 가림
uniform float k = 0.0;
uniform float wide = 1.78;
void fragment() {
	vec2 p = floor((UV - 0.5) * vec2(wide, 1.0) * 180.0) / 180.0;
	float r = (1.0 - k) * (0.52 * length(vec2(wide, 1.0)) + 0.08);
	float a = atan(p.y, p.x);
	float d = length(p) + 0.018 * sin(a * 14.0 + k * 9.0);
	float on = step(r, d) * step(0.001, k);
	float edge = on * (1.0 - step(r + 0.035, d));
	vec2 g = fract(p * 9.0) - 0.5;
	vec3 base = mix(vec3(1.0, 0.62, 0.74), vec3(1.0, 0.7, 0.8), step(length(g), 0.26));
	COLOR = vec4(mix(base, vec3(1.0, 0.97, 0.92), edge), on);
}
