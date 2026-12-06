shader_type spatial;








render_mode diffuse_burley, specular_schlick_ggx, cull_back;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D rock_albedo : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

group_uniforms grade;
uniform vec3 grade_mul : source_color = vec3(1.0, 0.88, 0.74);
uniform float grade_sat : hint_range(0.0, 1.5) = 0.72;
uniform float grade_gain : hint_range(0.5, 1.8) = 1.12;
uniform float grade_lift : hint_range(-0.2, 0.3) = 0.02;
group_uniforms;

group_uniforms sand;
uniform vec3 sand_colour : source_color = vec3(0.80, 0.665, 0.49);
uniform float foot_m = 1.4;
uniform float foot_amount : hint_range(0.0, 1.0) = 0.85;
uniform float dust_up : hint_range(0.0, 1.0) = 0.55;
group_uniforms;

uniform float ao_amount : hint_range(0.0, 1.0) = 0.8;
uniform float nm_depth : hint_range(0.0, 3.0) = 1.1;

varying vec3 w_pos;
varying vec3 w_nrm;
varying float base_y;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	base_y = INSTANCE_CUSTOM.x;
}

vec3 grade(vec3 c) {
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(l), c, grade_sat);
	return clamp(c * grade_mul * grade_gain + grade_lift, 0.0, 1.0);
}

void fragment() {
	vec3 alb = grade(texture(rock_albedo, UV).rgb);
	vec3 arm = texture(rock_arm, UV).rgb;
	float patchy = smoothstep(-0.3, 0.45, fbm2(w_pos.xz * 0.37 + vec2(w_pos.y * 0.4, 1.3)));

	float h = w_pos.y - base_y;
	float foot = (1.0 - smoothstep(0.0, foot_m * (0.6 + 0.8 * patchy), h)) * foot_amount;
	float up = smoothstep(0.55, 0.9, w_nrm.y) * dust_up * (0.5 + 0.5 * patchy);
	float sand = clamp(max(foot, up), 0.0, 1.0);
	alb = mix(alb, sand_colour, sand);
	ALBEDO = alb;
	AO = mix(1.0, arm.r, ao_amount);
	ROUGHNESS = mix(clamp(arm.g, 0.6, 1.0), 0.96, sand);
	SPECULAR = 0.32;
	NORMAL_MAP = mix(texture(rock_normal, UV).rgb, vec3(0.5, 0.5, 1.0), sand * 0.8);
	NORMAL_MAP_DEPTH = nm_depth;
}
