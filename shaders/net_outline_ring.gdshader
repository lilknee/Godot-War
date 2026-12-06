shader_type spatial;






render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, blend_mix,
	fog_disabled, shadows_disabled, ambient_light_disabled;
stencil_mode read, compare_equal, 3;

uniform vec3 tint : source_color = vec3(0.40, 0.78, 1.0);
uniform float ring_px : hint_range(0.5, 6.0) = 2.0;
uniform float alpha : hint_range(0.0, 1.0) = 0.95;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	vec2 d = (MODELVIEW_NORMAL_MATRIX * NORMAL).xy;
	float l = length(d);
	d = l > 1e-4 ? d / l : vec2(0.0);
	clip.xy += d * (ring_px * 2.0 / VIEWPORT_SIZE) * clip.w;
	POSITION = clip;
}

void fragment() {
	ALBEDO = tint;
	ALPHA = alpha;
}
