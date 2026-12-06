shader_type spatial;















render_mode unshaded, depth_test_disabled, depth_draw_never, cull_back, blend_mix,
	fog_disabled, shadows_disabled, ambient_light_disabled;
stencil_mode read, write, compare_less, 2;

uniform vec3 tint : source_color = vec3(0.32, 0.72, 1.0);


uniform float fill : hint_range(0.0, 1.0) = 0.20;
uniform float edge : hint_range(0.0, 1.0) = 0.45;

void fragment() {
	float turn = 1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	ALBEDO = tint;
	ALPHA = fill + (edge - fill) * smoothstep(0.55, 0.9, turn);
}
