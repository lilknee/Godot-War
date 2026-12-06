shader_type spatial;




render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/snow.gdshaderinc"

uniform bool use_tex = true;
uniform bool orm = false;
uniform bool has_normal = true;

uniform bool use_color = false;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, hint_default_white;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D mr_tex : hint_default_white, filter_linear_mipmap_anisotropic;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float rough_k : hint_range(0.0, 2.0) = 1.0;
uniform float metal_k : hint_range(0.0, 1.0) = 1.0;
uniform float plain_rough : hint_range(0.0, 1.0) = 0.7;
uniform float plain_metal : hint_range(0.0, 1.0) = 0.3;
uniform float scorch : hint_range(0.0, 1.0) = 0.0;
uniform vec3 catch_colour : source_color = vec3(0.90, 0.92, 0.96);
uniform float catch_amount : hint_range(0.0, 1.0) = 0.0;
uniform float catch_face : hint_range(0.0, 1.0) = 0.45;

varying vec3 v_w;
varying vec3 v_wn;
varying vec3 v_custom;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_custom = INSTANCE_CUSTOM.rgb;
}

void fragment() {
	vec3 col = tint;
	float rough = plain_rough;
	float metal = plain_metal;
	float ao = 1.0;
	if (use_tex) {
		col = texture(albedo_tex, UV).rgb * tint;
		vec3 m = texture(mr_tex, UV).rgb;
		if (orm) {
			ao = m.r;
		}
		rough = clamp(m.g * rough_k, 0.04, 1.0);
		metal = m.b * metal_k;
		if (has_normal) {
			NORMAL_MAP = texture(normal_tex, UV).rgb;
		}
	}
	if (use_color) {
		col *= COLOR.rgb;
	}

	col *= 0.9 + 0.2 * v_custom.r;
	float sc = max(scorch, v_custom.g) * smoothstep(0.2, 0.65, fbm2(v_w.xz * 3.1 + v_w.y * 2.0) * 0.5 + 0.5);
	col = mix(col, vec3(0.05, 0.045, 0.04), clamp(sc * 0.9, 0.0, 1.0));
	float up = clamp(v_wn.y, 0.0, 1.0);
	float lie = smoothstep(1.0 - catch_face - 0.2, 1.0 - catch_face * 0.25, up);
	float patch = smoothstep(0.3, 0.66, fbm2(v_w.xz * 4.0) * 0.5 + 0.5);
	float l = clamp(catch_amount * lie * patch, 0.0, 1.0);
	col = mix(col, snow_albedo(catch_colour, 1.0, up, v_w), l);
	ALBEDO = col;
	AO = ao;
	AO_LIGHT_AFFECT = 0.3;
	ROUGHNESS = mix(rough, mix(0.95, snow_gloss, snow_amount), l);
	METALLIC = metal * (1.0 - l);
}
