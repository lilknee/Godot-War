shader_type spatial;













render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/explosion_sheet.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;




uniform sampler2D data_tex : filter_linear;
uniform bool has_data = false;

uniform float fire_energy : hint_range(0.0, 8.0) = 2.8;
uniform float fire_lo : hint_range(0.0, 1.0) = 0.10;
uniform float fire_hi : hint_range(0.0, 1.0) = 0.34;


uniform float white_lo : hint_range(0.0, 1.0) = 0.72;
uniform float white_hi : hint_range(0.0, 1.0) = 0.92;
uniform vec3 smoke_tint : source_color = vec3(0.86, 0.85, 0.83);
uniform float density : hint_range(0.0, 3.0) = 1.0;
uniform float soft_dist : hint_range(0.0, 8.0) = 1.6;



uniform float shade : hint_range(0.0, 1.0) = 0.0;

void vertex() {


	if (billboard) {
		MODELVIEW_MATRIX = billboard_mv(VIEW_MATRIX, INV_VIEW_MATRIX, MODEL_MATRIX, 1.0, upright);
	}
}


global uniform float night_k;

void fragment() {
	vec2 uv = rolled(UV);
	vec2 uv0;
	vec2 uv1;
	float u;
	sheet_frames(uv, uv0, uv1, u);
	vec4 tex = SHEET_FRAME(sheet, uv0, uv1, u);

	float fire;
	if (has_data) {
		fire = SHEET_FRAME(data_tex, uv0, uv1, u).b;
	} else {
		float lum = max(max(tex.r, tex.g), tex.b);
		float mn = min(min(tex.r, tex.g), tex.b);
		float sat = (lum - mn) / max(lum, 1e-4);





		fire = max(smoothstep(fire_lo, fire_hi, sat * lum),
				smoothstep(white_lo, white_hi, lum));
	}

	vec3 col = tex.rgb * fire * fire_energy + tex.rgb * (1.0 - fire) * smoke_tint * night_k;


	float a = tex.a * mix(density, 0.55, fire);

	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;






	col = mix(col, vec3(0.0), shade);
	a = mix(a, tex.a * density, shade);

	float k = fade * proximity(-view.z, -VERTEX.z, soft_dist);
	ALBEDO = col * k;
	ALPHA = clamp(a, 0.0, 1.0) * k;
}
