shader_type spatial;











render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, blend_mix,
	fog_disabled, shadows_disabled, ambient_light_disabled;
stencil_mode write, compare_always, 5;

uniform vec3 tint : source_color = vec3(1.0, 0.44, 0.15);
uniform float fill : hint_range(0.0, 0.5) = 0.0;

void fragment() {
	ALBEDO = tint;
	ALPHA = fill;
}
