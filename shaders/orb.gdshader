shader_type canvas_item;
// 구슬 속에서 일렁이는 액체
uniform sampler2D tex : repeat_enable, filter_linear;
uniform float level = 1.0;
uniform float ghost = 1.0;
uniform float hot = 0.0;
uniform vec3 col : source_color = vec3(.75, .03, .02);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	vec2 q = p / (1.0 + .35 * sqrt(max(0.0, 1.0 - r * r)));
	float n = texture(tex, q * .35 + vec2(TIME * .03, TIME * .05)).b;
	float m = texture(tex, q * .6 + vec2(-TIME * .05, TIME * .08) + n * .3).b;
	float y = (1.0 - UV.y) + sin(UV.x * 9.0 + TIME * 2.2) * .008 + (n - .5) * .03;
	float full = smoothstep(-.006, .006, level - y);
	float lost = smoothstep(-.006, .006, ghost - y) - full;
	float v = pow(clamp(n * m * 2.6, 0.0, 1.5), 1.6);
	vec3 c = col * (.22 + v * 1.5 + .35 * (1.0 - UV.y));
	c += col * smoothstep(.75, 1.2, n + m * .5) * .8;
	c += (col + .25) * smoothstep(.03, .0, abs(level - y)) * .9 * full;
	c += col * hot * (.5 + .4 * sin(TIME * 5.0));
	vec3 back = vec3(.035, .025, .025) + .03 * n;
	c = mix(back, c, full) + vec3(.75, .6, .45) * max(lost, 0.0) * .5;
	c *= mix(1.0, .25, smoothstep(.55, 1.0, r));
	COLOR = vec4(c, smoothstep(1.0, .97, r));
}
