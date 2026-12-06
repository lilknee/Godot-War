shader_type spatial;


render_mode blend_add, cull_back, depth_draw_never, fog_disabled, skip_vertex_transform, diffuse_lambert, specular_schlick_ggx;

#include "res://shaders/blood_floor.gdshaderinc"


uniform float indoor_shine : hint_range(0.0, 1.0) = 0.22;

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
	float own = cov * deep;
	if (own <= 0.01) {
		discard;
	}
	vec3 pooled = mix(blood_thin, blood_deep, smoothstep(0.35, 1.0, thick)) * (1.0 - 0.38 * tone);
	ALBEDO = own * mix(blood_dried * 0.55 * (1.0 - 0.25 * tone), pooled, wet);
	float gloss = smoothstep(0.60, 0.64, thick) * wet * blood_gloss;
	ROUGHNESS = mix(0.90, mix(0.22, 0.10, smoothstep(0.7, 1.0, thick)), gloss);
	SPECULAR = indoor_shine * gloss * cov;
	METALLIC = 0.0;
	vec3 n = normalize(vec3(tilt.x * 0.25 * wet, 1.0, tilt.y * 0.25 * wet));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	LIGHT_VERTEX = p;
}



void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR * (ATTENUATION * clamp(dot(NORMAL, LIGHT), 0.0, 1.0) / PI);
}
