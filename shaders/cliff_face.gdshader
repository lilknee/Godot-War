shader_type spatial;















render_mode diffuse_burley, specular_schlick_ggx, cull_back;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cap_albedo : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cap_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

group_uniforms grade;

uniform vec3 grade_mul : source_color = vec3(0.98, 0.86, 0.72);
uniform float grade_sat : hint_range(0.0, 1.5) = 0.58;
uniform float grade_gain : hint_range(0.5, 1.8) = 1.12;
uniform float grade_lift : hint_range(-0.2, 0.3) = 0.035;


uniform vec3 stone_lit : source_color = vec3(0.80, 0.66, 0.50);
uniform vec3 stone_shade : source_color = vec3(0.45, 0.34, 0.24);
uniform float stone_palette : hint_range(0.0, 1.0) = 0.8;
group_uniforms;

group_uniforms variety;

uniform float break_scale : hint_range(0.2, 1.0) = 0.52;
uniform float break_mix : hint_range(0.0, 1.0) = 0.5;
uniform float break_m = 18.0;

uniform float cap_from : hint_range(0.5, 1.0) = 0.87;
uniform float cap_mix : hint_range(0.0, 1.0) = 0.7;

uniform float strata : hint_range(0.0, 0.5) = 0.16;
uniform float strata_m = 0.62;
group_uniforms;

group_uniforms sand;
uniform vec3 sand_colour : source_color = vec3(0.80, 0.665, 0.49);
uniform float sand_ledges : hint_range(0.0, 1.0) = 0.78;
uniform float sand_foot : hint_range(0.0, 1.0) = 0.6;

uniform float foot_share : hint_range(0.0, 0.6) = 0.2;
group_uniforms;

group_uniforms scree;


uniform float talus_top : hint_range(0.0, 1.0) = 0.45;
uniform float scree_stone : hint_range(0.0, 1.0) = 0.78;
group_uniforms;

group_uniforms light;
uniform float ao_strength : hint_range(0.0, 1.0) = 0.85;
uniform float ao_albedo : hint_range(0.0, 1.0) = 0.3;
uniform float nm_depth : hint_range(0.0, 3.0) = 1.2;

uniform float nm_flip_y : hint_range(0.0, 1.0) = 0.0;
uniform float spec : hint_range(0.0, 1.0) = 0.28;
group_uniforms;

varying vec3 w_pos;
varying vec3 w_nrm;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

vec3 grade(vec3 c) {
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, grade_sat);
	return clamp(c * grade_mul * grade_gain + grade_lift, 0.0, 1.0);
}

void fragment() {
	vec2 uv = UV;
	float y01 = COLOR.g;

	float pick = smoothstep(-0.3, 0.4, fbm2(w_pos.xz / break_m + vec2(w_pos.y * 0.03, 3.1))) * break_mix;
	vec2 uv2 = uv * break_scale + vec2(0.37, 0.61);
	vec3 alb = mix(texture(rock_albedo, uv).rgb, texture(rock_albedo, uv2).rgb, pick);
	vec3 nt = mix(texture(rock_normal, uv).rgb, texture(rock_normal, uv2).rgb, pick);
	vec3 arm = mix(texture(rock_arm, uv).rgb, texture(rock_arm, uv2).rgb, pick);

	float cap = smoothstep(cap_from, min(cap_from + 0.05, 1.0), y01) * cap_mix;
	vec2 uv3 = uv * 0.8 + vec2(0.13, 0.29);
	alb = mix(alb, texture(cap_albedo, uv3).rgb, cap);
	nt = mix(nt, texture(cap_normal, uv3).rgb, cap);
	vec3 col = grade(alb);
	float sl = dot(alb, vec3(0.299, 0.587, 0.114));
	col = mix(col, mix(stone_shade, stone_lit, smoothstep(0.03, 0.42, sl)), stone_palette);

	float bed = floor(w_pos.y / strata_m);
	col *= 1.0 + strata * (hash12(vec2(bed, 7.0)) - 0.5) * 2.0;
	col *= mix(0.94, 1.05, COLOR.b);
	float ao = mix(1.0, COLOR.r, ao_strength) * mix(1.0, arm.r, 0.55);
	col *= mix(1.0, ao, ao_albedo);

	float talus = 1.0 - smoothstep(talus_top - 0.05, talus_top + 0.02, y01);
	float grit = smoothstep(-0.2, 0.5, fbm2(w_pos.xz * 0.9 + vec2(w_pos.y * 1.3, 4.1)));
	vec3 scree = mix(sand_colour * 0.84, col * 0.82, grit * scree_stone);
	col = mix(col, scree, talus * 0.9);

	float patchy = smoothstep(-0.25, 0.45, fbm2(w_pos.xz * 0.33 + vec2(w_pos.y * 0.7, 0.0)));
	float up = smoothstep(0.32, 0.72, w_nrm.y) * (1.0 - talus * 0.7);
	float foot = 1.0 - smoothstep(0.0, max(foot_share, 0.001), y01);
	float sand = clamp(up * sand_ledges * (0.5 + 0.5 * patchy) + foot * foot * sand_foot * (0.55 + 0.45 * patchy),
		0.0, 1.0);
	col = mix(col, sand_colour, sand);
	ALBEDO = col;
	AO = ao;
	ROUGHNESS = mix(mix(clamp(arm.g, 0.55, 1.0), 0.94, talus), 0.96, sand);
	SPECULAR = spec;
	nt.g = mix(nt.g, 1.0 - nt.g, nm_flip_y);
	NORMAL_MAP = mix(nt, vec3(0.5, 0.5, 1.0), sand * 0.75);
	NORMAL_MAP_DEPTH = nm_depth;
}
