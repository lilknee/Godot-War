shader_type spatial;















render_mode cull_back, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/snow.gdshaderinc"

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic;

group_uniforms ground;
uniform vec3 earth_tint : source_color = vec3(0.55, 0.46, 0.35);
uniform float earth_k : hint_range(0.0, 1.0) = 0.55;
uniform float moss_keep : hint_range(0.0, 1.0) = 1.0;
uniform vec3 liner_tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float mud : hint_range(0.0, 1.0) = 0.45;
uniform float mud_height = 0.42;
uniform vec3 mud_colour : source_color = vec3(0.30, 0.25, 0.19);
uniform float shade_spread : hint_range(0.0, 0.4) = 0.16;
uniform float normal_k : hint_range(0.0, 2.0) = 1.0;

group_uniforms lying;
uniform vec3 catch_colour : source_color = vec3(0.90, 0.92, 0.96);
uniform float catch_face : hint_range(0.0, 1.0) = 0.5;
uniform float catch_amount : hint_range(0.0, 1.0) = 0.0;
uniform float catch_patch : hint_range(0.0, 1.0) = 0.55;

uniform float catch_patch_m : hint_range(0.05, 2.0) = 0.21;

uniform float catch_spread : hint_range(0.0, 1.0) = 0.0;

group_uniforms burnt;
uniform vec3 scorch_colour : source_color = vec3(0.07, 0.06, 0.055);
uniform float scorch_k : hint_range(0.0, 1.0) = 0.82;
group_uniforms;

varying vec3 v_w;
varying vec3 v_wn;
varying float v_h;
varying vec3 v_custom;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_h = VERTEX.y;
	v_custom = INSTANCE_CUSTOM.rgb;
}

void fragment() {
	vec4 a = texture(albedo_tex, UV);
	vec3 col = a.rgb;
	float seed = v_custom.r;
	float up = clamp(v_wn.y, 0.0, 1.0);

	col *= 1.0 - shade_spread * 0.5 + shade_spread * seed;
	col = mix(col, col * vec3(1.04, 1.0, 0.94), fract(seed * 7.13) * 0.7);

	float green = clamp((col.g - max(col.r, col.b)) * 7.0, 0.0, 1.0);
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	col = mix(col, vec3(lum) * normalize(earth_tint + 0.001) * 1.55, green * (1.0 - moss_keep));

	float fill = smoothstep(0.35, 0.75, up) * step(0.5, UV.x);
	col = mix(col, col * earth_tint / max(dot(earth_tint, vec3(0.333)), 0.05) * 0.62, fill * earth_k);

	col = mix(col, col * liner_tint, 1.0 - fill);

	float foot = 1.0 - smoothstep(0.02, mud_height, v_h);
	foot *= smoothstep(0.25, 0.7, fbm2(v_w.xz * 2.3 + v_w.y * 1.7 + seed * 11.0) * 0.5 + 0.5 + 0.25);
	col = mix(col, mud_colour * (0.75 + 0.5 * earth_tint), foot * mud);

	float sc = v_custom.g * smoothstep(0.2, 0.62, fbm2(v_w.xz * 1.4 + v_w.y * 2.1 + seed * 17.0) * 0.5 + 0.5);
	col = mix(col, scorch_colour, clamp(sc * scorch_k, 0.0, 1.0));

	float wet = v_custom.b;
	col *= 1.0 - 0.28 * wet;
	vec3 orm = texture(orm_tex, UV).rgb;
	float rough = mix(orm.g, orm.g * 0.6, wet);

	float lie = smoothstep(1.0 - catch_face - 0.2, 1.0 - catch_face * 0.25, up);
	float patch = smoothstep(0.28, 0.62, fbm2(v_w.xz / catch_patch_m + seed * 5.0) * 0.5 + 0.5);
	float held = catch_amount * (1.0 - catch_spread * fract(seed * 3.71));


	float l = clamp(held * lie * mix(1.0, patch, catch_patch), 0.0, 1.0) * (1.0 - clamp(v_custom.g * 1.25, 0.0, 1.0));
	col = mix(col, snow_albedo(catch_colour, 1.0, up, v_w), l);
	rough = mix(rough, mix(0.95, snow_gloss, snow_amount), l);
	ALBEDO = col;
	AO = orm.r;
	AO_LIGHT_AFFECT = 0.35;
	ROUGHNESS = clamp(rough, 0.05, 1.0);
	METALLIC = orm.b * (1.0 - l);
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_k * (1.0 - 0.7 * l);
}
