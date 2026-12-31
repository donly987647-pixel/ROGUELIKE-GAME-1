shader_type spatial;
render_mode depth_draw_never, shadows_disabled;
uniform sampler2D tex : filter_linear_mipmap;
varying float cell;
void vertex() { cell = INSTANCE_CUSTOM.x; }
void fragment() {
	vec2 o = vec2(mod(cell, 2.0), floor(cell / 2.0)) * .5;
	float a = texture(tex, UV * .5 + o).a;
	ALBEDO = COLOR.rgb;
	ROUGHNESS = .28;
	SPECULAR = .5;
	ALPHA = a * COLOR.a;
}
