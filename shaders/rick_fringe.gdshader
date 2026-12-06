shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
















uniform sampler2D rick_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rick_normal : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float wisp_cut : hint_range(0.0, 1.0) = 0.5;



uniform float wisp_mip_keep : hint_range(0.0, 1.0) = 0.08;


uniform float wisp_ragged : hint_range(0.0, 1.0) = 0.45;

uniform float wisp_back : hint_range(0.0, 1.0) = 0.3;


uniform float wisp_top : hint_range(0.0, 1.0) = 0.8;
#include "res://shaders/rick.gdshaderinc"

varying vec3 v_wpos;

varying vec3 v_wnrm;

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {





	vec3 out_n = normalize((VIEW_MATRIX * vec4(v_wnrm, 0.0)).xyz);
	vec4 al = texture(rick_albedo, UV);
	vec4 nm = texture(rick_normal, UV);


	vec2 tsz = vec2(textureSize(rick_albedo, 0));
	vec2 udx = dFdx(UV * tsz);
	vec2 udy = dFdy(UV * tsz);
	float lod = max(0.5 * log2(max(max(dot(udx, udx), dot(udy, udy)), 1e-8)), 0.0);
	ALPHA = clamp(al.a * (1.0 + lod * wisp_mip_keep), 0.0, 1.0);
	ALPHA_SCISSOR_THRESHOLD = wisp_cut + (rk_noise(v_wpos.xz * 41.0 + vec2(v_wpos.y * 37.0, 3.0))
		- 0.5) * wisp_ragged;
	vec3 alb;
	float rough;
	float spec;
	float snow;
	rk_surface(al.rgb, nm.a, wisp_top, COLOR, v_wpos, UV, alb, rough, spec, snow);
	ALBEDO = alb;
	ROUGHNESS = rough;
	SPECULAR = spec;
	NORMAL = rk_lift(out_n, VERTEX, UV, nm.rgb, normal_depth * (1.0 - snow * 0.85));

	NORMAL = rk_bump(NORMAL, VERTEX, rk_snow_height(v_wpos) * snow);
	BACKLIGHT = alb * wisp_back * (1.0 - snow);
}
