shader_type spatial;
// 던전 바닥: 돌판 + 오래된 핏자국 + 벽 밑 그늘 + 용암
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm : repeat_enable, filter_linear_mipmap;
uniform sampler2D stain : repeat_enable, filter_linear_mipmap;
uniform float size = .125;
uniform float bright = 1.0;
uniform float lava = 0.0;
uniform float wet = 0.0;
uniform vec2 room = vec2(14.0, 10.0);
uniform vec2 shift = vec2(0.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz * size + shift;
	vec3 c = texture(tex, p).rgb;
	vec3 n = texture(nrm, p).rgb;
	float big = texture(nrm, p * .23 + .3).b;
	c *= mix(.55, 1.35, smoothstep(.35, .85, big)) * bright;
	float s = texture(stain, mat2(vec2(.8, .6), vec2(-.6, .8)) * wp.xz * .052 + shift.yx * 1.7).a * smoothstep(.45, .7, big);
	c = mix(c, vec3(.045, .004, .003), s * .6 * (1.0 - lava));
	vec2 e = room + 1.0 - abs(wp.xz);
	c *= mix(.25, 1.0, smoothstep(0.0, 3.0, min(e.x, e.y)));
	NORMAL = normalize((VIEW_MATRIX * vec4((n.r - .5) * 3.2, 1.0, (n.g - .5) * 3.2, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = clamp(n.b - wet - s * .3, .2, 1.0);
	SPECULAR = .35;
	float hot = smoothstep(.1, .5, c.r - c.b * 3.0) * lava;
	EMISSION = vec3(1.0, .34, .04) * hot * (.42 + .15 * sin(TIME * 1.3 + big * 9.0));
}
