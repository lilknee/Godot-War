shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, world_vertex_coords;































#include "res://shaders/tree_sway.gdshaderinc"
uniform float imp_flex = 0.0;


#include "res://shaders/men_through_leaves.gdshaderinc"
uniform float imp_see_men : hint_range(0.0, 1.0) = 1.0;



#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/grass_patch.gdshaderinc"

uniform sampler2DArray imp_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2DArray imp_normal : hint_default_white, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2DArray imp_sil : hint_default_white, filter_linear_mipmap, repeat_disable;
uniform int imp_layers = 1;


uniform float imp_metres[48];


uniform float imp_metres_v[48];
uniform vec2 imp_anchor[48];
uniform float imp_sun_metres[48];
uniform vec2 imp_sun_anchor[48];
uniform float imp_height[48];




uniform vec4 imp_box[48];
uniform vec4 imp_sun_box[48];


uniform float imp_src_height = 10.0;


uniform int imp_first = 0;
uniform int imp_count = 1;

uniform float imp_shade : hint_range(0.0, 1.0) = 0.6;
uniform float imp_ao : hint_range(0.0, 1.0) = 0.7;
uniform vec3 imp_tint : source_color = vec3(1.0);
uniform float imp_scissor : hint_range(0.05, 0.95) = 0.5;


uniform float imp_alpha_mip : hint_range(0.0, 1.0) = 0.35;
uniform float imp_sun_lead : hint_range(0.0, 1.0) = 0.4;
uniform float imp_rough : hint_range(0.0, 1.0) = 0.85;

uniform float imp_scale = 1.0;




uniform float imp_true_fit = 0.0;



uniform float imp_layer_alpha = 0.0;




uniform float imp_back : hint_range(0.0, 1.0) = 0.0;


uniform float imp_up : hint_range(0.0, 1.0) = 0.0;















uniform float imp_ground : hint_range(0.0, 1.0) = 0.0;
uniform int imp_dry_first = 0;
uniform int imp_dry_count = 0;

uniform vec3 imp_tint_dry : source_color = vec3(1.0);







uniform float imp_dither : hint_range(0.0, 1.0) = 0.0;



uniform float imp_foot : hint_range(0.0, 1.0) = 0.0;


uniform float imp_shadow : hint_range(0.0, 1.0) = 1.0;













uniform float imp_light_plane = 0.0;
global uniform vec3 canopy_sun;







uniform float imp_fell_flat = 0.0;










uniform float imp_sun_turns = 0.0;
uniform int imp_turn_next[48];
global uniform float canopy_turn;









#ifdef IMP_LIT
uniform float imp_gain = 1.6;



uniform float imp_dapple = 0.0;


uniform float imp_sky = 1.0;
varying float v_sun;

varying flat vec3 v_sd;
varying flat vec3 v_da;
varying flat vec3 v_db;
varying flat vec3 v_base_v;
#endif

varying flat float v_layer;

varying flat vec3 v_base;
varying flat float v_lead;


varying flat float v_dry;
varying flat vec2 v_foot;

float imp_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}





float imp_noise(vec2 px, float lod) {
	vec2 cell = floor(px / exp2(floor(lod)));
	return fract(52.9829189 * fract(dot(cell, vec2(0.06711056, 0.00583715))));
}








float imp_stipple(vec2 px, float lod) {
	return mix(0.5, imp_noise(px, lod), imp_dither * smoothstep(0.8, 2.0, lod));
}


int imp_pick(int first, int count, float h) {
	return first + min(int(floor(h * float(count))), max(count, 1) - 1);
}

void vertex() {
	vec3 base = MODEL_MATRIX[3].xyz;
	float s = length(MODEL_MATRIX[0].xyz);





	bool felled = INSTANCE_CUSTOM.w > 0.5;
	vec2 stood = felled ? INSTANCE_CUSTOM.xy : base.xz;
	float pick = imp_hash(stood * 0.731 + 17.0);
	int li = imp_pick(imp_first, imp_count, pick);
	if (imp_layer_alpha > 0.5) {
		li = int(COLOR.a * 64.0);
	}
	v_dry = 0.0;
	if (imp_ground > 0.0) {


		vec2 pw = canopy_patch(stood);
		if (imp_dry_count > 0 && imp_hash(stood * 1.913 + 3.7) < pw.x * imp_ground) {
			li = imp_pick(imp_dry_first, imp_dry_count, pick);
			v_dry = 1.0;
		}
	}
	li = clamp(li, 0, imp_layers - 1);
#ifdef IMP_LIT
	bool turned = !IN_SHADOW_PASS || !felled;
#else
	bool turned = IN_SHADOW_PASS && !felled;
#endif
	if (turned && imp_sun_turns > 0.5) {
		int q = int(mod(round(canopy_turn / 1.5707964), 4.0) + 0.5);
		if (q > 0) { li = clamp(imp_turn_next[li], 0, imp_layers - 1); }
		if (q > 1) { li = clamp(imp_turn_next[li], 0, imp_layers - 1); }
		if (q > 2) { li = clamp(imp_turn_next[li], 0, imp_layers - 1); }
	}
	v_layer = float(li);


	float mv = imp_metres_v[li] > 0.0 ? imp_metres_v[li] : imp_metres[li];
	v_foot = vec2(imp_anchor[li].y, imp_height[li] * 0.8165 / max(mv, 0.01));
	float k = imp_true_fit > 0.0 ? s * imp_src_height / imp_true_fit
		: s * imp_src_height * imp_scale / max(imp_height[li], 0.1);


	float cut = felled ? INSTANCE_CUSTOM.z : -1.0e6;
	v_base = base;
	v_lead = imp_height[li] * k * imp_sun_lead;

	vec4 box = IN_SHADOW_PASS ? imp_sun_box[li] : imp_box[li];
	UV = mix(box.xy, box.zw, UV);
	if (IN_SHADOW_PASS) {
		vec3 xl = normalize(INV_VIEW_MATRIX[0].xyz);
		vec3 yl = normalize(INV_VIEW_MATRIX[1].xyz);
		vec3 zl = normalize(INV_VIEW_MATRIX[2].xyz);
		float r = (UV.x - imp_sun_anchor[li].x) * imp_sun_metres[li] * k;
		float u = (imp_sun_anchor[li].y - UV.y) * imp_sun_metres[li] * k;
		if (u < cut) {
			u = cut;
			UV.y = imp_sun_anchor[li].y - u / max(imp_sun_metres[li] * k, 0.001);
		}
		VERTEX = base + zl * (imp_height[li] * k * imp_sun_lead) + xl * r + yl * u;
		NORMAL = zl;
		vec3 side = felled ? cross(normalize(MODEL_MATRIX[1].xyz), zl) : vec3(0.0);
		if (felled && imp_fell_flat < 0.5 && length(side) > 1.0e-4) {


			vec3 tr = normalize(MODEL_MATRIX[1].xyz);
			side = normalize(side);
			VERTEX = base + zl * (imp_height[li] * k * imp_sun_lead) + side * r
				+ tr * (u / max(length(zl.xz), 0.25));
			NORMAL = normalize(cross(side, tr));
		}
	} else {
		vec3 fwd = -normalize(INV_VIEW_MATRIX[2].xyz);
		vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
		float cosp = max(length(fwd.xz), 0.25);
		float r = (UV.x - imp_anchor[li].x) * imp_metres[li] * k;
		float u = (imp_anchor[li].y - UV.y) * mv * k;
		if (u < cut * cosp) {
			u = cut * cosp;
			UV.y = imp_anchor[li].y - u / max(mv * k, 0.001);
		}
		VERTEX = base + right * r + vec3(0.0, u / cosp, 0.0);
		NORMAL = normalize(vec3(-fwd.x, 0.0, -fwd.z));
		vec3 side = felled ? cross(normalize(MODEL_MATRIX[1].xyz), -fwd) : vec3(0.0);
		if (felled && imp_fell_flat < 0.5 && length(side) > 1.0e-4) {
			vec3 tr = normalize(MODEL_MATRIX[1].xyz);
			side = normalize(side);
			VERTEX = base + side * r + tr * (u / cosp);
			NORMAL = normalize(cross(side, tr));
		}
	}
	if (felled) {



		vec3 up = normalize(MODEL_MATRIX[1].xyz);
		vec3 ax = vec3(up.z, 0.0, -up.x);
		float sn = length(ax);
		if (imp_fell_flat > 0.5 && sn > 1.0e-5) {
			ax /= sn;
			vec3 o = VERTEX - base;
			VERTEX = base + o * up.y + cross(ax, o) * sn + ax * dot(ax, o) * (1.0 - up.y);
		}
	} else if (imp_flex > 0.0 && veh_clock < tree_blast_live
			&& base.x > tree_blast_box.x && base.z > tree_blast_box.y
			&& base.x < tree_blast_box.z && base.z < tree_blast_box.w) {

		VERTEX += tree_sway_world(VERTEX, base, imp_height[li] * k, imp_flex);
	}


	if (!felled && tree_breeze.x > 0.0) {
		VERTEX += tree_breeze_world(VERTEX, base, imp_height[li] * k, TIME);
	}
#ifdef IMP_LIT
	if (!IN_SHADOW_PASS) {
		vec3 lit_sd = normalize(canopy_sun);
		vec3 lit_sa = normalize(vec3(lit_sd.z, 0.0, -lit_sd.x));
		v_sd = (VIEW_MATRIX * vec4(lit_sd, 0.0)).xyz;
		v_da = (VIEW_MATRIX * vec4(lit_sa, 0.0)).xyz;
		v_db = (VIEW_MATRIX * vec4(cross(lit_sd, lit_sa), 0.0)).xyz;
		v_base_v = (VIEW_MATRIX * vec4(base, 1.0)).xyz;
	}
#endif
}

void fragment() {
	if (IN_SHADOW_PASS) {
		float sa = texture(imp_sil, vec3(UV, v_layer)).r;
		if (imp_shadow < 1.0) {






			vec2 spx = UV * vec2(textureSize(imp_sil, 0).xy);
			float slod = max(0.0, log2(max(length(dFdx(spx)), length(dFdy(spx)))));
			sa = step(imp_noise(spx, slod), sa * imp_shadow);
		}
		ALPHA = sa;
		ALPHA_SCISSOR_THRESHOLD = 0.5;
		ALBEDO = vec3(0.0);
	} else {
		vec4 c = texture(imp_albedo, vec3(UV, v_layer));
		vec2 px = UV * vec2(textureSize(imp_albedo, 0).xy);
		float lod = max(0.0, log2(max(length(dFdx(px)), length(dFdy(px)))));
		float a = c.a * (1.0 + lod * imp_alpha_mip);
		if (imp_dither > 0.0) {
			a = step(imp_stipple(px, lod), a);
		}
		if (imp_foot > 0.0) {



			float up = (v_foot.x - UV.y) / max(v_foot.y, 1.0e-4);
			a *= step(imp_noise(px, lod), smoothstep(-0.12, imp_foot, up));
		}
		ALPHA = a;
		ALPHA_SCISSOR_THRESHOLD = imp_dither > 0.0 ? 0.5 : imp_scissor;
		if (imp_see_men > 0.0
				&& men_leaf_cut(SCREEN_UV, -VERTEX.z, FRAGCOORD.xy, imp_see_men) > 0.5) {
			ALPHA = 0.0;
		}
		vec3 tint = mix(imp_tint, imp_tint_dry, v_dry);
#ifdef IMP_LIT

		float share = texture(imp_normal, vec3(UV, v_layer)).r;
		ALBEDO = c.rgb / imp_gain * imp_sky * tint * COLOR.rgb;
		AO = 1.0 - share;
		v_sun = share / imp_sky;
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
#else
		vec4 n = texture(imp_normal, vec3(UV, v_layer));
		ALBEDO = c.rgb * tint * COLOR.rgb * (1.0 - imp_shade * (1.0 - n.a));
		AO = mix(1.0, n.b, imp_ao);
		AO_LIGHT_AFFECT = 0.35;
		vec2 nxy = n.rg * 2.0 - 1.0;
		NORMAL = normalize(vec3(nxy, sqrt(max(1.0 - dot(nxy, nxy), 0.04))));
		if (imp_up > 0.0) {
			NORMAL = normalize(mix(NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, imp_up));
		}
		BACKLIGHT = ALBEDO * imp_back;
		ROUGHNESS = imp_rough;
		SPECULAR = 0.25;
#endif
		if (imp_light_plane > 0.0) {
#ifndef IMP_LIT
			vec3 sd = normalize(canopy_sun);
			vec3 wp = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
			float push = v_lead + imp_light_plane - dot(wp - v_base, sd);
			LIGHT_VERTEX = VERTEX + (VIEW_MATRIX * vec4(sd, 0.0)).xyz * push;
#else



			vec2 dap = (vec2(fract(c.g * 31.0 + c.r * 7.0), fract(c.r * 23.0 + c.b * 41.0)) - 0.5) * imp_dapple;
			LIGHT_VERTEX = VERTEX + v_sd * (v_lead + imp_light_plane - dot(VERTEX - v_base_v, v_sd))
				+ v_da * dap.x + v_db * dap.y;
#endif
		}
	}
}

#ifdef IMP_LIT
void light() {


	DIFFUSE_LIGHT += ATTENUATION * LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? v_sun : 0.5);
}
#endif
