shader_type spatial;

render_mode blend_mul, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;

#include "res://shaders/blood_floor.gdshaderinc"


uniform float alone = 0.0;

void fragment() {
	vec3 p;
	float cov;
	float thick;
	float wet;
	float halo;
	vec2 tilt;
	float tone;
	if (!floor_blood(SCREEN_UV, VERTEX, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, p, cov, thick, wet, halo, tilt, tone)) {
		discard;
	}

	float deep = smoothstep(0.18, 0.70, thick);
	vec3 soaked = blood_stain * mix(vec3(1.0), vec3(1.06, 0.78, 0.76), wet * blood_organic);
	vec3 film = mix(vec3(0.46, 0.20, 0.16) * (1.0 - 0.25 * tone), soaked * (1.0 - 0.38 * tone), wet);
	vec3 m = film * (1.0 - deep);
	if (alone > 0.5) {
		m += deep * mix(vec3(0.12, 0.045, 0.035), mix(vec3(0.24, 0.032, 0.026), vec3(0.15, 0.022, 0.019), smoothstep(0.35, 1.0, thick)), wet);
	}
	ALBEDO = mix(vec3(1.0), vec3(0.58, 0.47, 0.44), halo * blood_soak) * mix(vec3(1.0), m, cov);
}
