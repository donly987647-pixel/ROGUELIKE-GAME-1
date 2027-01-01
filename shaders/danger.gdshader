shader_type canvas_item;
// 적의 공격 예고. 다른 화면에 그린 약속된 색을 읽어 칠한다: r 있음, g 진하기, b 급한 정도.
// 거기서는 늘 불투명하게 그리므로 겹쳐도 쌓이지 않고 더 급한 것이 덮는다.
// 테두리도 여기서 찾는다: 여러 개가 겹치면 바깥 윤곽 하나만 남는다
uniform vec2 from; // 화면 왼쪽 위의 도트 자리
float dice(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 9631.7); }
float cloud(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, p - i);
	return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE;
	vec4 c = texture(TEXTURE, UV);
	float on = step(0.5, c.r);
	float all = 1.0;
	float any = 0.0;
	float gap = 0.0;
	for (int i = 0; i < 4; i++) {
		vec2 d = i == 0 ? vec2(1.0, 0.0) : i == 1 ? vec2(-1.0, 0.0) : i == 2 ? vec2(0.0, 1.0) : vec2(0.0, -1.0);
		vec4 n = texture(TEXTURE, UV + d * px);
		float k = step(0.5, n.r);
		all = min(all, k);
		any = max(any, max(k, step(0.5, texture(TEXTURE, UV + d * px * 2.0).r)));
		gap = max(gap, k * step(0.2, c.b - n.b)); // 더 급한 자리의 테두리
	}
	vec2 at = from + floor(UV / px);
	float line = step(0.5, fract((at.x + at.y) / 12.0 - TIME * 0.6));
	vec3 tone = mix(vec3(1.0, 0.3, 0.45), vec3(1.0, 0.02, 0.2), c.b);
	float blast = step(0.95, c.g);
	float heat = cloud(at / 9.0 + vec2(TIME * 3.0, -TIME * 9.0)) * 0.65 + cloud(at / 4.0 - vec2(0.0, TIME * 14.0)) * 0.35; // 터지는 순간의 불길
	vec3 fire = heat > 0.56 ? vec3(1.0, 0.95, 0.9) : heat > 0.43 ? vec3(1.0, 0.68, 0.7) : vec3(1.0, 0.3, 0.42);
	vec4 body = vec4(mix(tone, fire, blast), min(1.0, c.g + 0.12 * line * (1.0 - blast)));
	body = mix(body, vec4(1.0, 0.72, 0.78, 0.9), gap);
	body = mix(body, vec4(1.0, 0.95, 0.95, 0.75 + 0.25 * c.b), 1.0 - all);
	COLOR = mix(vec4(0.36, 0.0, 0.12, 0.75 * any), body, on);
}
