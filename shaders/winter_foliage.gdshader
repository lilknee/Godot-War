
































shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;

#include "res://shaders/desert_noise.gdshaderinc"


#include "res://shaders/tree_sway.gdshaderinc"

#include "res://shaders/men_through_leaves.gdshaderinc"

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;



uniform vec4 base_col : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float alpha_cut : hint_range(0.0, 1.0) = 0.5;
uniform float rough : hint_range(0.0, 1.0) = 0.94;

group_uniforms leaf;








uniform float leaf_warm : hint_range(0.5, 1.0) = 0.88;











uniform float leaf_card : hint_range(0.0, 1.0) = 0.0;
uniform float leaf_at : hint_range(0.0, 1.0) = 0.10;
uniform float leaf_soft : hint_range(0.01, 0.6) = 0.12;



uniform vec3 leaf_dead : source_color = vec3(0.30, 0.24, 0.16);
uniform float leaf_turn : hint_range(0.0, 1.0) = 0.95;







uniform float leaf_value : hint_range(0.1, 1.0) = 0.52;




uniform float leaf_thin : hint_range(0.0, 1.0) = 0.74;



uniform float leaf_clump : hint_range(0.02, 2.0) = 0.34;
group_uniforms;

group_uniforms snow;
uniform float snow_lie : hint_range(0.0, 1.0) = 0.78;
uniform vec3 snow_tint : source_color = vec3(0.82, 0.85, 0.90);


uniform float snow_cling : hint_range(0.0, 1.0) = 0.38;
uniform float snow_break : hint_range(0.0, 1.0) = 0.55;
uniform float snow_scale : hint_range(0.5, 30.0) = 9.0;
uniform float snow_rough : hint_range(0.0, 1.0) = 0.66;
group_uniforms;

varying vec3 world_pos;
varying vec3 world_nrm;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_nrm = normalize(MODEL_NORMAL_MATRIX * NORMAL);



	VERTEX += tree_sway_local(VERTEX, MODEL_MATRIX);
}

void fragment() {
	vec4 t = texture(tex, UV) * base_col * COLOR;
	if (t.a < alpha_cut) {
		discard;
	}


	float mx = max(t.r, max(t.g, t.b));
	float mn = min(t.r, min(t.g, t.b));
	float sat = (mx - mn) / max(mx, 1e-4);













	float gy = t.g - max(t.b, t.r * leaf_warm);









	float leaf = smoothstep(leaf_at, leaf_at + leaf_soft,
			clamp(gy * 5.0, 0.0, 1.0) * (0.35 + 0.65 * sat));



	leaf = max(leaf, leaf_card * smoothstep(0.12, 0.34, sat));







	if (leaf_thin > 0.0 && leaf > 0.01) {
		float f = fbm2(world_pos.xz / max(leaf_clump, 0.02)
				+ vec2(world_pos.y * 3.1)) * 0.5 + 0.5;
		if (f < leaf_thin * leaf) {
			discard;
		}
	}





	float see_men = max(leaf, leaf_card);
	if (!IN_SHADOW_PASS && see_men > 0.01
			&& men_leaf_cut(SCREEN_UV, -VERTEX.z, FRAGCOORD.xy, see_men) > 0.5) {
		discard;
	}








	float lum = dot(t.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 dead = leaf_dead * (lum / max(dot(leaf_dead,
			vec3(0.2126, 0.7152, 0.0722)), 1e-3));
	vec3 col = mix(t.rgb, dead * leaf_value, leaf * leaf_turn);


	col = mix(col * vec3(0.90, 0.93, 0.98), col, leaf);


	vec3 n = normalize(world_nrm);
	float lying = 0.0;
	if (snow_lie > 0.0) {
		float up = smoothstep(snow_cling, min(snow_cling + 0.30, 1.0), n.y);



		float patch = mix(1.0, fbm2(world_pos.xz * snow_scale
				+ vec2(world_pos.y * snow_scale)) * 0.5 + 0.5, snow_break);
		lying = clamp(snow_lie * up * patch * 1.6, 0.0, 1.0);
		col = mix(col, snow_tint, lying);
	}

	ALBEDO = col;
	ROUGHNESS = mix(rough, snow_rough, lying);
	METALLIC = 0.0;
	SPECULAR = 0.3;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
