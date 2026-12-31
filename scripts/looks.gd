class_name Looks
extends RefCounted
# 셰이더 재질 모음. 색은 꼭짓점 색, 재질감은 UV(x: 광택 0~1, 2는 금속 / y: 스스로 내는 빛)로 넘긴다.
static var mats := {}
static var tex: Texture2D

const CODE := {
# 카트, 소품, 가드레일
"lit": "shader_type spatial;
uniform vec3 sky_a : source_color = vec3(.3, .6, .9);
uniform vec3 sky_b : source_color = vec3(.8, .9, 1.);
uniform vec3 land : source_color = vec3(.5, .45, .4);
uniform float wet = 0.;
varying vec3 wn;
void vertex() { wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; }
void fragment() {
	vec3 n = normalize(wn);
	float metal = step(1.5, UV.x);
	float gloss = metal > .5 ? .85 : max(UV.x, wet * .35);
	vec3 col = COLOR.rgb * mix(.74, 1.06, n.y * .5 + .5);
	vec3 r = reflect(-normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.)).xyz), n);
	vec3 env = mix(land * .55, mix(sky_b, sky_a, smoothstep(.05, .7, r.y)), smoothstep(-.06, .06, r.y));
	float f = .05 + .6 * pow(1. - clamp(dot(NORMAL, VIEW), 0., 1.), 4.);
	float k = gloss * mix(f, .55, metal);
	ALBEDO = col * (1. - k);
	EMISSION = env * k * mix(vec3(1.), col * 1.8, metal) + COLOR.rgb * UV.y;
	ROUGHNESS = mix(1., .22, gloss);
	SPECULAR = mix(.12, .6, gloss);
}",
# 길: UV = (중심에서 옆으로 m, 따라간 거리 m), 알파 = 타이어 때(1이면 페인트)
"road": "shader_type spatial;
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
uniform vec3 sky_a : source_color = vec3(.3, .6, .9);
uniform vec3 sky_b : source_color = vec3(.8, .9, 1.);
uniform vec3 land : source_color = vec3(.5, .45, .4);
uniform vec3 edge_l : source_color = vec3(0.);
uniform vec3 edge_r : source_color = vec3(0.);
uniform float wet = 0.;
uniform float rain = 0.;
uniform float neon = 0.;
uniform float half_w = 9.;
void vertex() { }
void fragment() {
	float x = UV.x, s = UV.y, ax = abs(x);
	float paint = step(.9, COLOR.a);
	float grain = texture(tex, UV * .31).r;
	float blot = texture(tex, UV * vec2(.043, .031)).g;
	float streak = texture(tex, vec2(x * .33, s * .011)).b;
	vec3 col = COLOR.rgb * (.66 + .68 * grain) * (.8 + .4 * blot);
	float lane = exp(-pow((ax - 2.7) * .75, 2.)) + .5 * exp(-pow((ax - 5.6) * .9, 2.));
	float grime = lane * streak * (.4 + 1.3 * COLOR.a);
	col *= 1. - (1. - paint) * clamp(grime, 0., .55);
	float joint = abs(fract(s / 22.) - .5) * 22.;
	col *= 1. - (1. - paint) * .35 * (1. - smoothstep(.03, .12, joint));
	col = mix(col, COLOR.rgb * mix(.62, 1., smoothstep(.25, .5, grain + blot * .4)), paint);
	col = mix(col, land * .8, (1. - paint) * .5 * smoothstep(half_w - 2.4, half_w, ax) * smoothstep(.35, .7, blot));
	float pud = smoothstep(.42, .56, texture(tex, UV * vec2(.052, .024) + .37).g);
	float shine = wet * mix(.35, 1., pud);
	vec2 cell = UV * 1.3;
	vec2 id = floor(cell);
	float h = fract(sin(dot(id, vec2(12.99, 78.23))) * 437.58);
	float age = fract(TIME * 1.5 + h);
	float ring = 1. - smoothstep(0., .07, abs(length(fract(cell) - .5) - age * .45));
	float fr = .1 + .9 * pow(1. - clamp(dot(NORMAL, VIEW), 0., 1.), 3.);
	vec3 spill = neon * (edge_l * exp(-(half_w + x) * .55) + edge_r * exp(-(half_w - x) * .55));
	ALBEDO = col * (1. - .45 * shine);
	EMISSION = mix(sky_a, sky_b, clamp(fr * 1.3, 0., 1.)) * shine * fr * 1.05 + rain * ring * (1. - age) * .16 * pud
		+ spill * (.14 + .7 * shine) * (.7 + .6 * streak);
	ROUGHNESS = mix(.95, .4, shine);
	SPECULAR = mix(.15, .22, shine);
}",
"ground": "shader_type spatial;
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
uniform vec3 land : source_color = vec3(.5, .45, .4);
varying vec2 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz; }
void fragment() {
	float a = texture(tex, w * .011).g, b = texture(tex, w * .067).g, c = texture(tex, w * .29).r;
	ALBEDO = land * (.72 + .3 * a + .2 * b) * (.86 + .28 * c);
	ROUGHNESS = 1.; SPECULAR = .1;
}",
# 바다: UV.x = 물가에서 떨어진 거리
"sea": "shader_type spatial;
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
uniform vec3 sky_b : source_color = vec3(.8, .9, 1.);
uniform vec3 sun_dir = vec3(0., 1., 0.);
varying vec2 w;
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz; }
void fragment() {
	float a = texture(tex, w * .021 + vec2(TIME * .012, TIME * .006)).g;
	float b = texture(tex, w * .047 - vec2(TIME * .009, TIME * .016)).g;
	vec3 n = normalize(vec3((a - .5) * .7, 1., (b - .5) * .7));
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.)).xyz);
	vec3 col = mix(vec3(.12, .62, .62), vec3(.01, .2, .42), smoothstep(0., 70., UV.x + (a - .5) * 30.));
	float fr = pow(1. - clamp(dot(n, v), 0., 1.), 4.);
	float shore = UV.x + sin(TIME * .8) * 2. + (b - .5) * 14.;
	float foam = smoothstep(4.5, 1.5, shore) + .8 * smoothstep(.1, .0, abs(fract(shore * .07 - TIME * .05) - .5)) * smoothstep(34., 6., UV.x);
	foam = max(foam, smoothstep(.62, .7, a * .5 + b * .5) * .7);
	float spark = pow(max(dot(reflect(-v, n), sun_dir), 0.), 90.);
	ALBEDO = mix(col, vec3(.95), clamp(foam, 0., 1.));
	EMISSION = sky_b * fr * .5 + vec3(1., .95, .8) * spark * .8;
	ROUGHNESS = .8; SPECULAR = .1;
}",
"sky": "shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never, shadows_disabled;
uniform vec3 sky_a : source_color = vec3(.3, .6, .9);
uniform vec3 sky_b : source_color = vec3(.8, .9, 1.);
uniform vec3 sun_col : source_color = vec3(1., .95, .8);
uniform vec3 sun_dir = vec3(0., 1., 0.);
varying vec3 d;
void vertex() { d = VERTEX; }
void fragment() {
	vec3 q = normalize(d);
	vec3 c = mix(sky_b, sky_a, smoothstep(-.02, .62, q.y));
	float s = max(dot(q, sun_dir), 0.);
	c += sun_col * (pow(s, 6.) * .16 + pow(s, 60.) * .3 + smoothstep(.9975, .9985, s));
	ALBEDO = c + (fract(sin(dot(FRAGCOORD.xy, vec2(12.99, 78.23))) * 43758.5) - .5) / 160.;
}",
# 카메라를 보는 연기
"smoke": "shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, skip_vertex_transform, shadows_disabled;
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
varying vec2 off;
void vertex() {
	off = vec2(float(INSTANCE_ID) * .37, float(INSTANCE_ID) * .71);
	VERTEX = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.)).xyz + vec3(VERTEX.xy * length(MODEL_MATRIX[0].xyz) * 2.6, 0.);
}
void fragment() {
	vec2 p = UV * 2. - 1.;
	float n = texture(tex, UV * .45 + off).g;
	float a = smoothstep(1., .15, length(p) + (n - .5) * 1.1) * smoothstep(1., .8, length(p));
	ALBEDO = COLOR.rgb * mix(1.05, .72, UV.y * .7 + n * .3);
	ALPHA = COLOR.a * a;
}",
# 진행 방향으로 늘어나는 불꽃
"spark": "shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, skip_vertex_transform, fog_disabled, shadows_disabled;
void vertex() {
	vec3 c = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.)).xyz;
	vec3 ax = (VIEW_MATRIX * vec4(MODEL_MATRIX[0].xyz, 0.)).xyz;
	vec3 side = normalize(cross(ax, c) + vec3(0., .0001, 0.)) * length(MODEL_MATRIX[1].xyz);
	VERTEX = c + ax * VERTEX.x * 2. + side * VERTEX.y * 2.;
}
void fragment() {
	float d = clamp(1. - length(UV * 2. - 1.), 0., 1.);
	ALBEDO = mix(COLOR.rgb * d, vec3(1.), smoothstep(.45, .9, d));
	ALPHA = COLOR.a * d;
}",
"flame": "shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D tex : repeat_enable, filter_linear_mipmap;
varying vec3 l;
void vertex() {
	l = VERTEX;
	VERTEX.x += sin(TIME * 38. + l.z * 5.) * .07 * l.z;
	VERTEX.y += cos(TIME * 31. + l.z * 4.) * .06 * l.z;
}
void fragment() {
	float z = clamp(l.z / 2.4, 0., 1.);
	float n = texture(tex, vec2(l.x * .3 + l.y * .2, l.z * .22 - TIME * 1.9)).g;
	float f = pow(abs(dot(NORMAL, VIEW)), 1.6);
	float a = f * smoothstep(1., .25, z + (n - .5) * .9);
	ALBEDO = mix(vec3(.8, .95, 1.), vec3(.08, .4, 1.), smoothstep(0., .4, z));
	ALPHA = a * .8;
}",
# 바닥에 까는 부드러운 얼룩: 그림자
"soft": "shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled;
uniform float power = 1.;
void fragment() { float d = length(UV * 2. - 1.); ALBEDO = vec3(.01, .01, .04); ALPHA = power * smoothstep(1., .15, d); }",
# 전조등, 부스터 불빛
"beam": "shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform vec3 col : source_color = vec3(1., .9, .6);
uniform float power = .4;
void fragment() { float d = clamp(1. - length(UV * 2. - 1.), 0., 1.); ALBEDO = col; ALPHA = power * d * d; }",
}

static func mat(id: String, key := "") -> ShaderMaterial:
	var k := id + key
	var src: String = CODE["ground" if id == "bank" else id]
	if id == "bank": src = src.replace("shader_type spatial;", "shader_type spatial;\nrender_mode shadows_disabled;") # 비탈은 해와 거의 나란해 그림자가 줄무늬로 깨진다
	if not mats.has(k):
		var m := ShaderMaterial.new()
		var first: ShaderMaterial = mats.get(id)
		if first: m.shader = first.shader
		else:
			m.shader = Shader.new()
			m.shader.code = src
		if "uniform sampler2D tex" in src: m.set_shader_parameter("tex", noise())
		mats[k] = m
	return mats[k]

static func paint(id: String, p: Dictionary) -> void:
	for k in p: mat(id).set_shader_parameter(k, p[k])

# r: 고운 알갱이, g: 구름무늬, b: 줄무늬용 얼룩. 이음매 없는 무늬를 한 번만 만든다
static func noise() -> Texture2D:
	if tex: return tex
	var f := FastNoiseLite.new()
	f.seed = 5
	f.frequency = .035
	f.fractal_octaves = 3
	var g := f.get_seamless_image(128, 128).get_data()
	f.seed = 9
	f.frequency = .09
	var b := f.get_seamless_image(128, 128).get_data()
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var d := PackedByteArray()
	d.resize(128 * 128 * 3)
	for i in 128 * 128:
		d[i * 3] = int((rng.randf() + rng.randf()) * 127)
		d[i * 3 + 1] = g[i]
		d[i * 3 + 2] = b[i]
	var im := Image.create_from_data(128, 128, false, Image.FORMAT_RGB8, d)
	im.generate_mipmaps()
	tex = ImageTexture.create_from_image(im)
	return tex
