shader_type spatial;



render_mode blend_add, cull_back, depth_draw_never, fog_disabled, skip_vertex_transform, diffuse_lambert, specular_schlick_ggx;

#include "res://shaders/blood_splat.gdshaderinc"


uniform vec3 thick_wet = vec3(0.082, 0.0074, 0.0061);
uniform vec3 thick_dry = vec3(0.050, 0.0098, 0.0072);
uniform float deep_dark : hint_range(0.1, 1.0) = 0.40;
uniform float sheen : hint_range(0.0, 1.0) = 0.30;
uniform float wet_rough : hint_range(0.05, 1.0) = 0.36;

void fragment() {
	vec3 p;
	float dry;
	float a = blood_depth(SCREEN_UV, VERTEX, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, p, dry);


	if (a <= 0.22) {
		discard;
	}
	vec3 tr = blood_through(a, dry);
	float give = (1.0 - tr.r) * smoothstep(0.22, 0.42, a);
	ALBEDO = mix(thick_wet, thick_dry, dry) * (give * mix(1.12, deep_dark, smoothstep(0.55, 1.65, a)));
	float wet = (1.0 - dry) * smoothstep(0.35, 0.80, give);
	ROUGHNESS = mix(0.92, wet_rough, wet);
	SPECULAR = sheen * wet;
	METALLIC = 0.0;
	NORMAL = v_nv;
	LIGHT_VERTEX = p;
}



void light() {
	DIFFUSE_LIGHT += LIGHT_COLOR * (ATTENUATION * clamp(dot(NORMAL, LIGHT), 0.0, 1.0) / PI);
}
