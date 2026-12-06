


































shader_type spatial;
render_mode cull_back, depth_prepass_alpha;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 base_col : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float rough : hint_range(0.0, 1.0) = 0.85;
uniform float metal : hint_range(0.0, 1.0) = 0.0;


uniform float alpha_cut : hint_range(0.0, 1.0) = 0.0;



uniform float has_tex : hint_range(0.0, 1.0) = 1.0;





uniform float vc_srgb : hint_range(0.0, 1.0) = 0.0;

group_uniforms snow;
uniform float snow_lie : hint_range(0.0, 1.0) = 0.85;
uniform vec3 snow_tint : source_color = vec3(0.82, 0.85, 0.90);

uniform vec3 snow_shade : source_color = vec3(0.70, 0.78, 0.94);


uniform float snow_cling : hint_range(0.0, 1.0) = 0.42;
uniform float snow_soft : hint_range(0.02, 0.8) = 0.34;



uniform float snow_scale : hint_range(0.2, 20.0) = 3.4;
uniform float snow_break : hint_range(0.0, 1.0) = 0.42;
uniform float snow_rough : hint_range(0.0, 1.0) = 0.60;
group_uniforms;

varying vec3 world_pos;
varying vec3 world_nrm;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	if (vc_srgb > 0.5) {

		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)),
			COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
}

void fragment() {
	vec4 t = mix(vec4(1.0), texture(tex, UV), has_tex) * base_col * COLOR;
	if (alpha_cut > 0.0 && t.a < alpha_cut) {
		discard;
	}

	vec3 n = normalize(world_nrm);
	float up = smoothstep(snow_cling, min(snow_cling + snow_soft, 1.0), n.y);



	float patch = mix(1.0, fbm2(world_pos.xz * snow_scale
			+ vec2(world_pos.y * snow_scale * 0.5)) * 0.5 + 0.75, snow_break);
	float lying = clamp(snow_lie * up * patch, 0.0, 1.0);




	vec3 lay = mix(snow_shade, snow_tint, smoothstep(0.25, 0.85, lying));
	ALBEDO = mix(t.rgb, lay, lying);
	ROUGHNESS = mix(rough, snow_rough, lying);


	METALLIC = metal * (1.0 - lying);
	SPECULAR = 0.4;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
