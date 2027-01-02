shader_type canvas_item;
// 도넛 모양 구멍이 닫혔다 열린다. k 0 = 걷힘, 1 = 가림. 구멍은 mid(주인공 자리)로 모인다
uniform float k = 0.0;
uniform float wide = 1.78;
uniform vec2 mid = vec2(0.5, 0.5);
uniform vec3 paint : source_color = vec3(1.0, 0.66, 0.77);
void fragment() {
	vec2 p = floor((UV - mid) * vec2(wide, 1.0) * 180.0) / 180.0;
	float far = length((abs(mid - 0.5) + 0.5) * vec2(wide, 1.0)) + 0.1;
	float r = (1.0 - k) * far;
	float a = atan(p.y, p.x);
	float d = length(p) + 0.02 * sin(a * 12.0 + k * 7.0);
	float on = step(r, d) * step(0.001, k);
	float edge = on * (1.0 - step(r + 0.03, d));
	float lip = on * (1.0 - step(r + 0.05, d)) * (1.0 - edge);
	vec2 g = fract(p * 7.0 + vec2(k * 0.6, 0.0)) - 0.5;
	vec3 base = mix(paint, paint * 1.07 + 0.03, step(length(g), 0.24));
	COLOR = vec4(mix(mix(base, paint * 0.72, lip), vec3(1.0, 0.97, 0.92), edge), on);
}
