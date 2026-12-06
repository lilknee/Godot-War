



shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, shadows_disabled;

uniform vec3 glass_tint = vec3(0.85, 0.88, 0.90);
uniform float glass_alpha : hint_range(0.0, 1.0) = 0.10;
uniform float glass_rough : hint_range(0.0, 1.0) = 0.04;
uniform float glass_spec : hint_range(0.0, 1.0) = 0.9;

void fragment() {
	ALBEDO = glass_tint;
	ALPHA = glass_alpha;
	ROUGHNESS = glass_rough;
	SPECULAR = glass_spec;
}
