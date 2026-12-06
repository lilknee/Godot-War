












































shader_type spatial;
render_mode cull_back;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D albedo_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_a : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D orm_a : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D albedo_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_b : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_b : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float has_b : hint_range(0.0, 1.0) = 1.0;


uniform float tone : hint_range(0.2, 1.5) = 0.90;
uniform vec3 dust : source_color = vec3(0.56, 0.53, 0.47);
uniform float dust_amt : hint_range(0.0, 1.0) = 0.10;
uniform float normal_depth : hint_range(0.0, 3.0) = 1.6;

uniform float wear_soft : hint_range(0.01, 0.5) = 0.12;
uniform float wear_scale : hint_range(0.05, 4.0) = 0.42;
instance uniform float damage : hint_range(0.0, 1.0) = 0.0;


uniform float wear_base : hint_range(0.0, 1.0) = 0.22;

group_uniforms shells;
uniform sampler2D break_albedo : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D break_normal : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 break_tone : source_color = vec3(0.52, 0.50, 0.46);

uniform float break_hue : hint_range(0.0, 1.0) = 0.30;
uniform float break_relief : hint_range(0.0, 3.0) = 1.5;

uniform float break_deep : hint_range(0.0, 1.0) = 0.52;
uniform vec2 break_span = vec2(1.25, 1.85);
uniform sampler2D crack_map : hint_default_white, filter_linear_mipmap_anisotropic;
uniform float has_crack : hint_range(0.0, 1.0) = 0.0;
uniform float crack_dark : hint_range(0.0, 1.0) = 0.90;
uniform float scorch_dark : hint_range(0.0, 1.0) = 0.62;
uniform vec3 thrown_dust : source_color = vec3(0.62, 0.60, 0.56);
uniform float thrown_amt : hint_range(0.0, 1.0) = 0.38;

uniform float margin_amt : hint_range(0.0, 1.0) = 0.6;
group_uniforms;

group_uniforms roof_top;


uniform float has_top : hint_range(0.0, 1.0) = 0.0;
uniform float break_uv_scale = 1.0;
uniform float top_relief : hint_range(0.0, 3.0) = 1.25;


uniform float top_snow_cover : hint_range(0.0, 1.0) = 0.50;
uniform float top_snow_wander : hint_range(0.0, 1.5) = 0.42;
uniform float top_snow_edge : hint_range(0.002, 0.3) = 0.034;

uniform float top_snow_dusting : hint_range(0.0, 1.0) = 0.30;
uniform float top_wet : hint_range(0.0, 1.0) = 0.32;


uniform float top_dust : hint_range(0.0, 1.0) = 0.5;
uniform vec3 top_dust_tint : source_color = vec3(0.60, 0.54, 0.42);
group_uniforms;

group_uniforms snow;
uniform float snow : hint_range(0.0, 1.0) = 0.0;

uniform float snow_lie : hint_range(0.0, 1.0) = 0.72;
uniform vec3 snow_tint : source_color = vec3(0.82, 0.85, 0.90);
uniform vec3 snow_shade : source_color = vec3(0.70, 0.78, 0.94);
uniform float snow_cling : hint_range(0.0, 1.0) = 0.55;
uniform float snow_soft : hint_range(0.02, 0.8) = 0.30;
uniform float snow_scale : hint_range(0.2, 20.0) = 1.6;
uniform float snow_break : hint_range(0.0, 1.0) = 0.70;
uniform float snow_rough : hint_range(0.0, 1.0) = 0.62;
group_uniforms;

varying vec3 world_pos;
varying vec3 world_nrm;

varying vec4 bag_own;
varying float bag_low;

group_uniforms bag_own;
uniform vec3 bag_mud : source_color = vec3(0.27, 0.23, 0.18);
uniform float bag_mud_amt : hint_range(0.0, 1.0) = 0.62;
uniform float bag_own_on : hint_range(0.0, 1.0) = 0.0;
group_uniforms;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	bag_own = INSTANCE_CUSTOM;
	bag_low = 1.0 - clamp(VERTEX.y / 0.21, 0.0, 1.0);
}

void fragment() {
	vec3 alb;
	vec3 nm;
	vec3 orm;

	float hgt = 0.5;
	float late = 0.0;

	vec4 a4 = texture(albedo_a, UV);
	vec3 n3 = texture(normal_a, UV).rgb;
	vec4 o4 = texture(orm_a, UV);
	alb = a4.rgb;
	if (has_top > 0.5) {
		nm = vec3(o4.rg, 1.0);
		orm = vec3(1.0, o4.b, 0.0);
		hgt = a4.a;

		late = clamp((o4.a - (1.0 - 0.92 * damage)) / 0.10, 0.0, 1.0);
	} else {
		nm = n3;
		orm = o4.rgb;
	}

	float brk = clamp(1.0 - COLOR.r, 0.0, 1.0);
	vec2 buv = UV * break_uv_scale;
	vec4 b_alb = texture(break_albedo, buv);
	vec3 b_nrm = texture(break_normal, buv).rgb;
	vec4 cm = texture(crack_map, UV2);


	float crack = max(pow(1.0 - cm.r, mix(1.0, 0.55, damage)) * has_crack, late) * (1.0 - brk);
	float scorch = min((1.0 - cm.g) * (1.0 + 0.9 * damage), 1.0) * has_crack * (1.0 - brk);
	float thrown = (1.0 - cm.b) * has_crack * (1.0 - brk);

	brk = max(brk, (1.0 - cm.a) * has_crack * margin_amt * (1.0 - crack));
	float worn = max(damage, wear_base);
	if (has_top < 0.5 && has_b > 0.5 && worn > 0.001) {

		float w = fbm2(world_pos.xz * wear_scale + vec2(world_pos.y * 0.7)) * 0.5 + 0.5;
		float m = smoothstep(w - wear_soft, w + wear_soft, worn * 1.15);
		alb = mix(alb, texture(albedo_b, UV).rgb, m);
		nm = mix(nm, texture(normal_b, UV).rgb, m);
		orm = mix(orm, texture(orm_b, UV).rgb, m);
	}
	alb = mix(alb * tone, dust * tone, dust_amt);

	float own = step(0.0005, bag_own.a) * bag_own_on;
	alb = mix(alb, alb * bag_own.rgb, own);
	alb = mix(alb, bag_mud * tone, own * clamp(bag_own.a - 0.02, 0.0, 1.0) * bag_mud_amt * smoothstep(0.25, 0.9, bag_low));

	alb = mix(alb, thrown_dust * tone, thrown * thrown_amt);
	alb *= 1.0 - scorch * scorch_dark;
	alb *= 1.0 - crack * crack_dark;
	orm.g = mix(orm.g, 1.0, max(crack, scorch * 0.6));

	vec3 grain = b_alb.rgb * 2.0;
	grain = mix(vec3(dot(grain, vec3(0.3333))), grain, break_hue);
	float deep = mix(break_deep, 1.0, smoothstep(break_span.x, break_span.y, world_pos.y));
	alb = mix(alb, break_tone * grain * mix(0.6, 1.0, b_alb.a) * deep, brk);
	nm = mix(nm, vec3(b_nrm.rg, 1.0), brk);
	orm = mix(orm, vec3(1.0, mix(0.86, 1.0, b_nrm.b), 0.0), brk);

	float lying = 0.0;

	float drift = 1.0;
	vec3 n = normalize(world_nrm);
	float up = smoothstep(snow_cling, min(snow_cling + snow_soft, 1.0), n.y);
	if (has_top > 0.5) {


		float field = (1.0 - hgt) + top_snow_wander * (fbm2(world_pos.xz * 0.42) * 0.5);
		if (snow > 0.5) {
			float th = 1.0 - top_snow_cover;

			float heaped = smoothstep(th - top_snow_edge, th + top_snow_edge, field);
			lying = up * max(heaped, smoothstep(th - 0.10, th + 0.01, field) * top_snow_dusting);
			drift = clamp((field - th) / 0.20, 0.0, 1.0);

			float wet = smoothstep(th - 0.13, th - 0.01, field) * (1.0 - lying) * up * (1.0 - brk);
			alb *= 1.0 - top_wet * wet;
			orm.g = mix(orm.g, 0.5, 0.6 * wet);
		} else {
			float settle = smoothstep(0.58, 0.76, field) * up * (1.0 - brk) * (1.0 - crack);
			alb = mix(alb, top_dust_tint * tone, settle * top_dust);
			orm.g = mix(orm.g, 1.0, settle * top_dust);
		}
	} else if (snow > 0.5) {
		float patch = mix(1.0, fbm2(world_pos.xz * snow_scale + vec2(world_pos.y * snow_scale * 0.5)) * 0.5 + 0.75, snow_break);
		lying = clamp(snow_lie * up * patch, 0.0, 1.0);
	}

	lying *= (1.0 - 0.85 * scorch) * (1.0 - 0.8 * crack) * (1.0 - 0.6 * brk);


	vec3 lay = mix(snow_shade, snow_tint, smoothstep(0.25, 0.85, lying) * mix(0.5, 1.0, drift));
	if (has_top > 0.5) {
		lay *= 0.975 + 0.035 * fbm2(world_pos.xz * 1.9 + vec2(7.0, 3.0));
	}
	ALBEDO = mix(alb, lay, lying);
	ROUGHNESS = mix(orm.g, snow_rough, lying);
	METALLIC = orm.b * (1.0 - lying);
	SPECULAR = 0.4;
	NORMAL_MAP = mix(nm, vec3(0.5, 0.5, 1.0), lying);
	NORMAL_MAP_DEPTH = mix(mix(normal_depth, top_relief, has_top), break_relief, brk);
}
