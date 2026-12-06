shader_type spatial;






render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, blend_mix,
	fog_disabled, shadows_disabled, ambient_light_disabled;
stencil_mode read, compare_not_equal, 5;

uniform vec3 tint : source_color = vec3(1.0, 0.44, 0.15);



uniform float ring_px : hint_range(0.5, 6.0) = 2.0;
uniform float least_px : hint_range(0.5, 3.0) = 1.25;


uniform float near_ppm : hint_range(8.0, 80.0) = 30.0;
uniform float zoom_lo : hint_range(0.4, 1.0) = 0.8;
uniform float zoom_hi : hint_range(1.0, 2.5) = 1.5;
uniform float alpha : hint_range(0.0, 1.0) = 0.95;

void vertex() {
	vec4 clip = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));


	vec2 d = (PROJECTION_MATRIX * vec4(MODELVIEW_NORMAL_MATRIX * NORMAL, 0.0)).xy * VIEWPORT_SIZE;
	float l = length(d);
	d = l > 1e-6 ? d / l : vec2(0.0);




	float ppm = abs(PROJECTION_MATRIX[1][1]) * 450.0;
	float by_zoom = clamp(sqrt(ppm / near_ppm), zoom_lo, zoom_hi);
	float px = max(least_px, ring_px * by_zoom * VIEWPORT_SIZE.y / 900.0);
	clip.xy += d * (px * 2.0 / VIEWPORT_SIZE) * clip.w;
	POSITION = clip;
}

void fragment() {
	ALBEDO = tint;
	ALPHA = alpha;
}
