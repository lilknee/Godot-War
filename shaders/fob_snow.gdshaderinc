





















#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 base_col : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float has_tex : hint_range(0.0, 1.0) = 1.0;
uniform float rough : hint_range(0.0, 1.0) = 0.85;
uniform float metal : hint_range(0.0, 1.0) = 0.0;

uniform float cap : hint_range(0.0, 1.0) = 0.0;

group_uniforms fob_snow;
uniform float fob_snow_lie : hint_range(0.0, 1.0) = 0.88;
uniform vec3 fob_snow_tint : source_color = vec3(0.86, 0.89, 0.93);

uniform vec3 fob_snow_shade : source_color = vec3(0.66, 0.75, 0.90);


uniform float fob_snow_cling : hint_range(0.0, 1.0) = 0.46;
uniform float fob_snow_soft : hint_range(0.02, 0.8) = 0.30;
uniform float fob_snow_scale : hint_range(0.2, 20.0) = 2.6;
uniform float fob_snow_break : hint_range(0.0, 1.0) = 0.40;
uniform float fob_snow_rough : hint_range(0.0, 1.0) = 0.58;



uniform float fob_snow_sparkle : hint_range(0.0, 1.0) = 0.35;
uniform float fob_snow_sparkle_scale : hint_range(1.0, 40.0) = 9.0;
uniform float fob_snow_sparkle_bite : hint_range(0.5, 0.999) = 0.95;


uniform float fob_snow_rime : hint_range(0.0, 0.5) = 0.10;
group_uniforms;

#ifdef FOB_SNOW_GHOST
uniform float ghost : hint_range(0.0, 1.0) = 1.0;
#endif

varying vec3 world_pos;
varying vec3 world_nrm;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec4 t = mix(vec4(1.0), texture(tex, UV), has_tex) * base_col * COLOR;
	vec3 n = normalize(world_nrm);
	float up = smoothstep(fob_snow_cling, min(fob_snow_cling + fob_snow_soft, 1.0), n.y);

	float patch = mix(1.0, fbm2(world_pos.xz * fob_snow_scale
			+ vec2(world_pos.y * fob_snow_scale * 0.5)) * 0.5 + 0.75, fob_snow_break);
	float lying = cap > 0.5 ? 1.0 : clamp(fob_snow_lie * up * patch, 0.0, 1.0);


	float lit_face = cap > 0.5 ? smoothstep(-0.35, 0.85, n.y) : smoothstep(0.25, 0.85, lying);
	vec3 lay = mix(fob_snow_shade, fob_snow_tint, lit_face);
	vec3 col = mix(t.rgb, lay, lying);

	float rime = fob_snow_rime * (1.0 - lying) * (1.0 - cap)
			* smoothstep(0.2, 1.6, world_pos.y) * (0.6 + 0.4 * fbm2(world_pos.xz * 7.0 + world_pos.y * 3.0));
	col = mix(col, fob_snow_tint, clamp(rime, 0.0, 1.0));
	float g = hash12(floor(world_pos.xz * fob_snow_sparkle_scale + vec2(world_pos.y * 2.3)) + 0.5);
	float glint = smoothstep(fob_snow_sparkle_bite, 1.0, g) * fob_snow_sparkle * lying
			* smoothstep(0.35, 0.9, n.y);
	ALBEDO = col + glint;
	ROUGHNESS = mix(rough, fob_snow_rough, lying);

	METALLIC = metal * (1.0 - lying);
	SPECULAR = mix(0.4, 0.55, lying);
#ifdef FOB_SNOW_GHOST
	ALPHA = ghost;
#endif
}
