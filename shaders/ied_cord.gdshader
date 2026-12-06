shader_type spatial;






render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_opaque;

uniform vec3 colour : source_color = vec3(0.34, 0.32, 0.27);

uniform float show_below = 18.0;

void fragment() {

	float size = 2.0 / max(abs(PROJECTION_MATRIX[1][1]), 1e-4);
	if (size > show_below) {
		discard;
	}
	ALBEDO = colour;
}
