shader_type spatial;










render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/explosion_sheet.gdshaderinc"





uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
#include "res://shaders/over_water.gdshaderinc"
uniform sampler2D data_tex : filter_linear;
uniform bool has_data = false;




uniform float swell : hint_range(1.0, 3.0) = 1.45;



uniform float strength : hint_range(0.0, 0.2) = 0.014;
uniform float strength_falloff : hint_range(0.0, 40.0) = 12.0;

uniform float churn : hint_range(0.0, 8.0) = 2.2;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float soft_dist : hint_range(0.0, 8.0) = 1.6;

void vertex() {
	if (billboard) {
		MODELVIEW_MATRIX = billboard_mv(VIEW_MATRIX, INV_VIEW_MATRIX, MODEL_MATRIX, swell, upright);
	}
}

void fragment() {




	vec2 uv = rolled((UV - 0.5) * swell + 0.5);
	vec2 uv0;
	vec2 uv1;
	float u;
	sheet_frames(uv, uv0, uv1, u);
	vec4 tex = SHEET_FRAME(sheet, uv0, uv1, u);

	vec2 dir;
	float heat;
	if (has_data) {
		vec4 d = SHEET_FRAME(data_tex, uv0, uv1, u);
		dir = d.rg * 2.0 - 1.0;
		heat = d.b;
	} else {



		dir = normalize(uv - 0.5 + 1e-4);
		heat = max(max(tex.r, tex.g), tex.b);
	}


	float ang = TIME * churn;
	dir = vec2(dir.x * cos(ang) - dir.y * sin(ang), dir.x * sin(ang) + dir.y * cos(ang));




	float mask = heat * fade * opacity;

	float dist = max(-VERTEX.z, 0.1);
	vec2 push = dir * strength * mask / (1.0 + dist / max(strength_falloff, 1e-3));

	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;
	float k = proximity(-view.z, -VERTEX.z, soft_dist);





	vec2 at = clamp(SCREEN_UV + push * k, vec2(0.0), vec2(1.0));
	float d2 = texture(depth_tex, at).x;
	vec4 v2 = INV_PROJECTION_MATRIX * vec4(at * 2.0 - 1.0, d2, 1.0);
	v2.xyz /= v2.w;
	if (-v2.z < -VERTEX.z) {
		at = SCREEN_UV;
	}


	if (over_dry(depth_tex, at, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX) < 0.5) {
		at = SCREEN_UV;
	}

	ALBEDO = texture(screen_tex, at).rgb;
	ALPHA = clamp(mask, 0.0, 1.0) * k * over_dry(depth_tex, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
}
