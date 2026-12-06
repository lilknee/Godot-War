shader_type spatial;



















render_mode unshaded, blend_mix, cull_disabled, depth_draw_always, shadows_disabled,
		specular_disabled;

#include "res://shaders/explosion_sheet.gdshaderinc"

uniform sampler2D soft_sheet : source_color, filter_linear;
uniform bool has_soft = false;
uniform bool has_depth = false;
uniform sampler2D smoke_depth : filter_linear;
uniform vec2 depth_range = vec2(0.0, 1.0);
uniform float depth_scale = 0.0;
uniform float depth_bias = 0.0;
uniform vec3 burst_ground = vec3(0.0);
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;


uniform float hide_alpha : hint_range(0.0, 1.0) = 0.6;






uniform float behind = 0.5;

void vertex() {
	if (billboard) {
		MODELVIEW_MATRIX = billboard_mv(VIEW_MATRIX, INV_VIEW_MATRIX, MODEL_MATRIX, 1.0, upright);
	}
}



float soft_a(vec2 uv0, vec2 uv1, float u) {
	return mix(texture(soft_sheet, uv0).a, texture(soft_sheet, uv1).a, clamp(u, 0.0, 1.0));
}

float sheet_a(vec2 uv0, vec2 uv1, float u) {
	return mix(texture(sheet, uv0).a, texture(sheet, uv1).a, clamp(u, 0.0, 1.0));
}

void fragment() {
	vec2 uv = rolled(UV);
	vec2 uv0;
	vec2 uv1;
	float u;
	sheet_frames(uv, uv0, uv1, u);
	float a = has_soft ? soft_a(uv0, uv1, u) : sheet_a(uv0, uv1, u);
	a *= fade * (1.0 - dissolve);
	if (a < hide_alpha) {
		discard;
	}
	float smoke_z = VERTEX.z;
	if (has_depth) {
		float dd = u <= 0.0 ? texture(smoke_depth, uv0).r
				: (u >= 1.0 ? texture(smoke_depth, uv1).r
				: mix(texture(smoke_depth, uv0).r, texture(smoke_depth, uv1).r, u));
		float d_sim = mix(depth_range.x, depth_range.y, dd);
		float plane_z = (VIEW_MATRIX * vec4(burst_ground, 1.0)).z;
		smoke_z = plane_z - d_sim * depth_scale + depth_bias;
	}




	smoke_z = min(smoke_z, VERTEX.z - behind);


	vec3 smoke_view = PROJECTION_MATRIX[3][3] > 0.5 ? vec3(VERTEX.xy, smoke_z)
			: VERTEX * (smoke_z / min(VERTEX.z, -1e-4));
	vec4 clip = PROJECTION_MATRIX * vec4(smoke_view, 1.0);
	DEPTH = clip.z / clip.w;
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
