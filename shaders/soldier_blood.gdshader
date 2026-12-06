shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;















#include "res://shaders/blood_body.gdshaderinc"

uniform vec4 albedo_col : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float roughness_val : hint_range(0.0, 1.0) = 0.78;
uniform float metallic_val : hint_range(0.0, 1.0) = 0.0;
uniform float specular_val : hint_range(0.0, 1.0) = 0.5;

uniform bool use_detail = false;
uniform sampler2D detail_mask_tex : hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D detail_albedo_tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool use_normal = false;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float normal_depth = 1.0;

uniform float blood_skin : hint_range(0.0, 1.0) = 0.0;


void vertex() {
	BLOOD_BODY_VERTEX;
}


void fragment() {
	vec3 alb = albedo_col.rgb * texture(albedo_tex, UV).rgb;
	if (use_detail) {
		vec4 dt = texture(detail_albedo_tex, UV);
		float dm = texture(detail_mask_tex, UV).r;
		alb = mix(alb, mix(alb, dt.rgb, dt.a), dm);
	}
	float rough = roughness_val;
	float spec = specular_val;
	vec3 wp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	blood_body(alb, rough, spec, blood_skin, wp);
	ALBEDO = alb;
	ROUGHNESS = rough;
	METALLIC = metallic_val;
	SPECULAR = spec;
	if (use_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = normal_depth;
	}
}
