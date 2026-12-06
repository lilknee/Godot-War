

shader_type spatial;

uniform sampler2D ink : hint_default_black, filter_linear_mipmap_anisotropic;

void fragment() {
	float a = 1.0 - texture(ink, UV).r;
	vec3 card = vec3(0.80, 0.74, 0.60);
	ALBEDO = mix(card, vec3(0.06, 0.05, 0.045), a * 0.92);
	ROUGHNESS = 0.7;
}
