shader_type spatial;

render_mode blend_mul, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;

#include "res://shaders/blood_splat.gdshaderinc"

void fragment() {
	vec3 p;
	float dry;
	float a = blood_depth(SCREEN_UV, VERTEX, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, p, dry);
	if (a <= 0.006) {
		discard;
	}
	ALBEDO = blood_through(a, dry);
}
