shader_type canvas_item;
// 도트를 정수배가 아닌 크기로 늘릴 때: 도트 속은 또렷하게 두고 도트와 도트 사이 한 픽셀만 섞어 크기가 들쭉날쭉해 보이지 않게 한다
uniform float lift = 0.89;
uniform float k = 2.0; // 도트 하나의 실제 픽셀 수
void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 f = fract(p) - .5;
	float r = .5 - .5 / max(k, 1.0);
	vec3 c = texture(TEXTURE, (floor(p) + .5 + sign(f) * clamp((abs(f) - r) * k, 0.0, .5)) * TEXTURE_PIXEL_SIZE).rgb;
	COLOR = vec4(pow(c, vec3(lift)) * 1.02, 1.0); // 그늘만 살짝 걷어 낸다. 밝은 곳은 그대로
}
