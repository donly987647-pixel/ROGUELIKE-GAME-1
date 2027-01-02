shader_type canvas_item;
// 크림과 시럽이 겹겹이 흘러 구멍이 닫혔다 열린다. k 0 = 걷힘, 1 = 가림. 구멍은 mid(주인공 자리)로 모인다
uniform float k = 0.0;
uniform float wide = 1.78;
uniform vec2 mid = vec2(0.5, 0.5);
uniform vec3 paint : source_color = vec3(1.0, 0.66, 0.77);
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 9973.7); }
float drip(float a, float n, float s) { return pow(abs(sin(a * n * 0.5 + s)), 0.55) * 0.05 + 0.014 * sin(a * 3.0 - s); } // 둥글게 흘러내린 물결
void fragment() {
	vec2 p = floor((UV - mid) * vec2(wide, 1.0) * 180.0) / 180.0;
	float far = length((abs(mid - 0.5) + 0.5) * vec2(wide, 1.0)) + 0.32;
	float r = (1.0 - k) * far;
	float a = atan(p.y, p.x);
	float d = length(p);
	float shut = step(0.999, k); // 다 닫히면 테두리를 그리지 않는다
	float on = max(step(r, d + drip(a, 16.0, k * 2.0)), shut) * step(0.001, k);
	float d1 = d + drip(a, 16.0, k * 2.0) - r + shut * 9.0; // 첫 겹의 가장자리에서 안쪽으로
	float d2 = d + 0.05 - drip(a, 12.0, 1.7 - k * 1.6) - r - 0.085 + shut * 9.0;
	float d3 = d + 0.05 - drip(a, 20.0, 3.1 + k * 1.2) - r - 0.17 + shut * 9.0;
	vec3 c = vec3(1.0, 0.97, 0.92); // 맨 앞은 크림
	c = mix(c, vec3(0.86, 0.79, 0.78), step(0.0, d2 + 0.016)); // 겹 밑의 그림자
	vec3 mid_c = paint * 1.45 + 0.1;
	c = mix(c, mid_c * 1.2, step(0.0, d2));
	c = mix(c, mid_c, step(0.009, d2));
	c = mix(c, paint * 0.62, step(0.0, d3 + 0.016));
	// 바탕: 은은한 빗살과 흩뿌린 스프링클
	vec3 base = paint * (1.0 + 0.07 * step(0.5, fract((p.x + p.y) * 3.0 + k * 0.5)));
	vec2 q = p * 6.0;
	vec2 cell = floor(q);
	float h = hash(cell);
	vec2 o = fract(q) - 0.5 - (vec2(hash(cell + 3.0), hash(cell + 7.0)) - 0.5) * 0.5;
	float t = h * 6.283;
	o = vec2(o.x * cos(t) + o.y * sin(t), o.y * cos(t) - o.x * sin(t));
	float bit = step(length(vec2(max(abs(o.x) - 0.1, 0.0), o.y)), 0.05) * step(0.35, hash(cell + 11.0));
	vec3 tint = h < 0.25 ? vec3(1.0, 0.82, 0.4) : h < 0.5 ? vec3(1.0, 0.55, 0.55) : h < 0.75 ? vec3(0.55, 0.85, 1.0) : vec3(1.0, 0.97, 0.92);
	base = mix(base, mix(paint, tint, 0.5), bit);
	c = mix(c, paint * 1.3 + 0.04, step(0.0, d3));
	c = mix(c, base, step(0.008, d3));
	COLOR = vec4(c, on);
}
