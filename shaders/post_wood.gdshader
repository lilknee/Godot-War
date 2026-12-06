shader_type spatial;


















render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/snow.gdshaderinc"

uniform sampler2D wood_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wood_nrm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float tile_m = 2.0;
uniform float joints[16];
uniform int joint_n = 1;

group_uniforms look;
uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float bump : hint_range(0.0, 3.0) = 1.2;
uniform float vary : hint_range(0.0, 1.0) = 0.42;
uniform float silver : hint_range(0.0, 1.0) = 0.45;
uniform float crease : hint_range(0.0, 1.0) = 0.55;
uniform float rough_add : hint_range(-0.5, 0.5) = 0.0;
uniform float metal_k : hint_range(0.0, 1.0) = 0.0;

group_uniforms ground;
uniform float foot_y = -1.2;
uniform float foot_h = 0.42;
uniform float mud : hint_range(0.0, 1.0) = 0.75;
uniform vec3 mud_colour : source_color = vec3(0.17, 0.135, 0.10);

group_uniforms lying;
uniform vec3 catch_colour : source_color = vec3(0.90, 0.92, 0.96);
uniform float catch_amount : hint_range(0.0, 1.0) = 0.0;
uniform float catch_face : hint_range(0.0, 1.0) = 0.4;

uniform float trod : hint_range(0.0, 1.0) = 0.0;


uniform float catch_from = -0.16;
group_uniforms;

varying vec3 v_w;
varying vec3 v_wn;
varying vec3 v_custom;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_custom = INSTANCE_CUSTOM.rgb;
}

void fragment() {
	float k = floor(UV.x);
	float lf = UV.x - k;
	int ki = int(mod(k + floor(v_custom.r * 7.0), float(max(joint_n, 1))));
	float j0 = joints[ki];
	float j1 = joints[ki + 1];
	vec2 uv = vec2(mix(j0, j1, lf), -UV.y / tile_m + k * 0.371 + v_custom.r * 3.7);
	vec2 g = vec2(j1 - j0, -1.0 / tile_m);
	vec2 dx = dFdx(UV) * g;
	vec2 dy = dFdy(UV) * g;
	vec4 a = textureGrad(wood_albedo, uv, dx, dy);
	vec4 n = textureGrad(wood_nrm, uv, dx, dy);
	float tone = UV2.x;
	float shade = UV2.y;
	vec3 col = a.rgb * tint;

	col *= 1.0 - vary * 0.5 + vary * tone + (v_custom.r - 0.5) * 0.12;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	float sil = silver * fract(tone * 7.31 + v_custom.r * 3.1);
	col = mix(col, vec3(lum) * vec3(1.04, 1.03, 1.0), sil);

	col *= mix(1.0, 0.45 + 0.65 * a.a, crease);
	float rough = clamp(n.b + 0.08 + rough_add, 0.12, 1.0);
	float ao = n.a;
	float up = clamp(v_wn.y, 0.0, 1.0);

	float ny = fbm2(v_w.xz * 2.6 + vec2(v_w.y * 1.9, -v_w.y * 1.1)) * 0.5 + 0.5;
	float h = v_w.y - foot_y;
	float m = 1.0 - smoothstep(0.02, foot_h * (0.55 + 0.9 * ny), h);
	m = clamp(m * mud + mud * 0.16 * smoothstep(0.55, 0.85, ny), 0.0, 1.0);
	vec3 mc = mud_colour * (0.8 + 0.4 * ny);
	col = mix(col, mc, m);
	float wet = clamp(v_custom.b + m * (1.0 - smoothstep(0.0, 0.16, h)), 0.0, 1.0);
	col *= 1.0 - 0.30 * wet;
	rough = mix(rough, rough * 0.62, wet * 0.7);
	rough = mix(rough, 0.92, m * (1.0 - wet) * 0.8);

	ao *= 1.0 - 0.30 * shade;

	float sc = v_custom.g * smoothstep(0.2, 0.62, fbm2(v_w.xz * 2.1 + v_w.y * 1.7) * 0.5 + 0.5);
	col = mix(col, vec3(0.045, 0.04, 0.036), clamp(sc * 0.92, 0.0, 1.0));

	float lie = smoothstep(1.0 - catch_face - 0.2, 1.0 - catch_face * 0.25, up);
	float patch = smoothstep(0.32, 0.62, fbm2(v_w.xz * 3.3 + v_custom.r * 9.0) * 0.5 + 0.5);
	float l = clamp(catch_amount * lie * mix(1.0, patch, 0.75) * (1.0 - trod), 0.0, 1.0);
	l *= smoothstep(catch_from - 0.15, catch_from + 0.25, v_w.y) * (1.0 - clamp(v_custom.g * 1.3, 0.0, 1.0));
	col = mix(col, snow_albedo(catch_colour, 1.0, up, v_w), l);
	rough = mix(rough, mix(0.95, snow_gloss, snow_amount), l);
	ALBEDO = col;
	AO = ao;
	AO_LIGHT_AFFECT = 0.2;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
	METALLIC = metal_k * (1.0 - l) * (1.0 - m);
	NORMAL_MAP = vec3(n.r, 1.0 - n.g, 1.0);
	NORMAL_MAP_DEPTH = bump * (1.0 - 0.7 * l) * (1.0 - 0.6 * m);
}
