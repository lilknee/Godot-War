shader_type spatial;





render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/snow.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform float alpha_cut : hint_range(0.0, 1.0) = 0.45;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float wind : hint_range(0.0, 3.0) = 1.0;
uniform float sway_m = 0.045;

uniform vec2 hang = vec2(1.12, 1.65);
uniform float torn : hint_range(0.0, 1.0) = 0.0;
uniform float scorch : hint_range(0.0, 1.0) = 0.0;
uniform vec3 catch_colour : source_color = vec3(0.90, 0.92, 0.96);
uniform float catch_amount : hint_range(0.0, 1.0) = 0.0;

varying vec3 v_w;
varying vec3 v_wn;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float free = 1.0 - smoothstep(hang.x, hang.y, VERTEX.y);
	float t = TIME;
	float swell = sin(t * 0.9 + wp.x * 0.35 + wp.z * 0.21) * 0.6 + sin(t * 1.7 + wp.x * 0.9 - wp.z * 0.7) * 0.3;
	float flutter = sin(t * 5.3 + wp.x * 3.1 + wp.z * 2.3) * 0.12;
	VERTEX.y += (swell + flutter) * sway_m * wind * (0.35 + 0.65 * free);
	v_w = wp;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec4 a = texture(albedo_tex, UV);

	float hole = smoothstep(1.0 - torn * 0.55, 1.02 - torn * 0.55, fbm2(v_w.xz * 0.62) * 0.5 + 0.5);
	ALPHA = a.a * (1.0 - hole);
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	vec3 col = a.rgb * tint;
	float sc = scorch * smoothstep(0.3, 0.7, fbm2(v_w.xz * 0.9 + 3.0) * 0.5 + 0.5 + scorch * 0.3);
	col = mix(col, vec3(0.05, 0.045, 0.04), clamp(sc, 0.0, 1.0));
	vec3 n = FRONT_FACING ? v_wn : -v_wn;
	float up = clamp(n.y, 0.0, 1.0);
	float patch = smoothstep(0.35, 0.7, fbm2(v_w.xz * 1.9) * 0.5 + 0.5);
	float l = clamp(catch_amount * smoothstep(0.55, 0.9, up) * patch * (1.0 - sc), 0.0, 1.0);
	col = mix(col, snow_albedo(catch_colour, 1.0, up, v_w), l);
	ALBEDO = col;
	ROUGHNESS = mix(0.94, snow_gloss, l * snow_amount);
	SPECULAR = 0.25;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
