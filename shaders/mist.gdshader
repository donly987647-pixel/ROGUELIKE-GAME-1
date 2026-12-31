shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
uniform vec4 tint : source_color = vec4(.4, .45, .55, .2);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float a = texture(tex, wp.xz * .05 + vec2(TIME * .012, TIME * .006)).b;
	float b = texture(tex, wp.xz * .083 - vec2(TIME * .016, 0.0)).b;
	ALBEDO = tint.rgb;
	ALPHA = smoothstep(.62, 1.15, a + b * .6) * tint.a;
}
