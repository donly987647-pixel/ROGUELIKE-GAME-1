shader_type spatial;
render_mode specular_schlick_ggx;
// 갑옷·뼈·돌: 물체 좌표로 질감을 입힌다. COLOR.a = 1 - 금속
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
uniform float size = 1.4;
uniform float bump = 1.0;
uniform float rim = 0.0;
uniform vec3 rimcol : source_color = vec3(.55, .62, .8);
uniform float gain = 1.0;
uniform float top = 99.0; // 이 높이로 갈수록 어둠에 잠긴다
uniform float skin = 0.0; // 뼈대 모형: UV에 기본 자세 좌표, UV2.y에 주된 면
varying vec3 op;
varying vec3 ax;
varying vec3 on;
void vertex() {
	op = VERTEX;
	on = NORMAL;
	ax = abs(NORMAL);
	if (skin > .5) {
		op = vec3(UV, UV2.x);
		ax = vec3(UV2.y < .5 ? 1.0 : 0.0, UV2.y > .5 && UV2.y < 1.5 ? 1.0 : 0.0, UV2.y > 1.5 ? 1.0 : 0.0);
	}
}
void fragment() {
	float m = 1.0 - COLOR.a;
	vec3 w = pow(ax + .001, vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 a = texture(tex, vec2(op.z, -op.y) * size).rgb;
	vec3 b = texture(tex, op.xz * size).rgb;
	vec3 c = texture(tex, vec2(op.x, -op.y) * size).rgb;
	float t = a.b * w.x + b.b * w.y + c.b * w.z;
	vec3 n = on + (vec3(0.0, .5 - a.g, a.r - .5) * w.x + vec3(b.r - .5, 0.0, b.g - .5) * w.y + vec3(c.r - .5, .5 - c.g, 0.0) * w.z) * 2.0 * bump * (1.0 - m * .45);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n, 0.0)).xyz);
	vec3 col = pow(COLOR.rgb, vec3(2.2));
	col *= gain;
	col /= max(1.0, max(col.r, max(col.g, col.b)) / .8); // 색은 지키고 밝기만 누른다
	ALBEDO = col * mix(mix(.3, .75, m), mix(1.7, 1.2, m), t) * (1.0 - smoothstep(top * .35, top, op.y));
	METALLIC = m * .55;
	SPECULAR = mix(.3, .8, m);
	ROUGHNESS = clamp(mix(.92, .42, m) + (.5 - t) * .5, .15, 1.0);
	float f = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0);
	EMISSION = rimcol * f * rim * (.3 + t);
}
