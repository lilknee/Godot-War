shader_type spatial;














render_mode diffuse_burley, specular_schlick_ggx, cull_back;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D cap_albedo : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cap_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel_albedo : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gravel_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_albedo : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D sand_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

group_uniforms pavement;
uniform float gravel_m = 3.2;

uniform vec3 gravel_tint : source_color = vec3(0.78, 0.70, 0.62);
uniform float has_gravel_plate : hint_range(0.0, 1.0) = 1.0;
uniform vec3 gravel_flat : source_color = vec3(0.56, 0.45, 0.34);
group_uniforms;

group_uniforms rock;
uniform float rock_m = 7.0;
uniform vec3 grade_mul : source_color = vec3(0.97, 0.88, 0.77);
uniform float grade_sat : hint_range(0.0, 1.5) = 0.5;
uniform float grade_gain : hint_range(0.5, 1.8) = 1.26;
uniform float grade_lift : hint_range(-0.2, 0.3) = 0.03;

uniform float rock_share : hint_range(0.0, 1.0) = 0.56;
uniform float rock_edge : hint_range(0.02, 0.6) = 0.12;
uniform float lip_rock : hint_range(0.0, 1.0) = 0.55;
group_uniforms;

group_uniforms sand;
uniform float sand_m = 30.0;
uniform float sand_share : hint_range(0.0, 1.0) = 0.3;
uniform vec3 sand_flat : source_color = vec3(0.80, 0.66, 0.48);
uniform float has_sand_plate : hint_range(0.0, 1.0) = 1.0;
group_uniforms;


uniform float macro : hint_range(0.0, 0.4) = 0.16;
uniform float nm_depth : hint_range(0.0, 3.0) = 1.0;

varying vec3 w_pos;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 grade(vec3 c) {
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, grade_sat);
	return clamp(c * grade_mul * grade_gain + grade_lift, 0.0, 1.0);
}

vec2 turn(vec2 p, float a) {
	return vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a));
}

void fragment() {
	vec2 xz = w_pos.xz;
	float lip = clamp(COLOR.r, 0.0, 1.0);

	vec2 g1 = xz / gravel_m;
	vec2 g2 = turn(xz, 0.83) / (gravel_m * 2.3) + vec2(0.17, 0.53);
	float gm = smoothstep(-0.3, 0.3, fbm2(xz / 17.0 + vec2(5.1, 2.3)));
	vec3 gravel = mix(texture(gravel_albedo, g1).rgb, texture(gravel_albedo, g2).rgb, gm) * gravel_tint;
	gravel = mix(gravel_flat, gravel, has_gravel_plate);
	vec3 gn = mix(texture(gravel_normal, g1).rgb, texture(gravel_normal, g2).rgb, gm);
	gn = mix(vec3(0.5, 0.5, 1.0), gn, has_gravel_plate);

	vec2 r1 = xz / rock_m;
	vec2 r2 = turn(xz, -1.21) / (rock_m * 1.9) + vec2(0.61, 0.29);
	float rm = smoothstep(-0.25, 0.35, fbm2(xz / 23.0 + vec2(1.7, 9.4)));
	vec3 rock = grade(mix(texture(cap_albedo, r1).rgb, texture(cap_albedo, r2).rgb, rm));
	vec3 rn = mix(texture(cap_normal, r1).rgb, texture(cap_normal, r2).rgb, rm);

	vec2 suv = xz / sand_m;
	vec3 sand = mix(sand_flat, texture(sand_albedo, suv).rgb, has_sand_plate);
	vec3 sn = mix(vec3(0.5, 0.5, 1.0), texture(sand_normal, suv).rgb, has_sand_plate);


	float n1 = fbm2(xz / 15.0) * 0.65 + fbm2(xz / 4.7 + vec2(3.7, 8.1)) * 0.35;
	float n2 = fbm2(xz / 26.0 + vec2(11.3, 4.4)) * 0.7 + fbm2(xz / 7.9 + vec2(6.2, 1.5)) * 0.3;
	float rk = smoothstep(rock_share - rock_edge, rock_share + rock_edge, n1 * 0.5 + 0.5 + lip * lip_rock);
	float sd = smoothstep(1.0 - sand_share - 0.04, 1.0 - sand_share + 0.04, n2 * 0.5 + 0.5) * (1.0 - lip) * (1.0 - rk);
	float path = clamp(COLOR.g, 0.0, 1.0);
	rk *= 1.0 - path * 0.9;
	sd = max(sd, path * 0.85);
	vec3 col = mix(mix(gravel, sand, sd), rock, rk);

	col *= 1.0 + macro * fbm2(xz / 61.0 + vec2(2.9, 7.7));
	ALBEDO = col;
	ROUGHNESS = mix(mix(0.93, 0.97, sd), 0.84, rk);
	SPECULAR = 0.3;
	NORMAL_MAP = mix(mix(gn, sn, sd), rn, rk);
	NORMAL_MAP_DEPTH = nm_depth;
}
