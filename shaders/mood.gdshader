shader_type canvas_item;
// 가장자리를 막의 빛깔로 살짝 어둡게
uniform vec4 tint : source_color = vec4(0.2, 0.1, 0.3, 0.35);
void fragment() {
	vec2 p = UV - 0.5;
	COLOR = vec4(tint.rgb, tint.a * smoothstep(0.36, 0.8, length(p * vec2(1.0, 0.95))));
}
