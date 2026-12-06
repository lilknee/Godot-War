shader_type particles;







































render_mode disable_velocity, disable_force;

#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/grass_patch.gdshaderinc"

#ifdef SNOW_TUFTS

uniform sampler2D sand_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D ground_albedo : source_color, filter_linear_mipmap, repeat_enable;
uniform float sand_metres = 80.0;
uniform float sand_turn = 0.0;
uniform float ground_metres = 25.0;
uniform int slabs = 1;
uniform float sand_cover = 0.58;
uniform float sand_softness = 0.38;
uniform float east_cov_lo = 0.35;
uniform float east_cov_hi = 0.41;
uniform float east_cov_far = 0.45;
uniform float east_cov_lod = 4.5;
uniform float east_cov_fine = 0.35;
uniform float east_even = 0.65;
uniform float east_even_scale = 0.0042;
uniform vec2 east_town_c = vec2(0.0, 0.0);
uniform float east_town_r = 1.0e6;


#ifdef EAST_TOWNS
uniform vec4 east_towns[12];
uniform int east_towns_n = 0;
#endif
uniform float east_smooth = 0.85;
uniform float east_smooth_lo = 0.62;
uniform float east_smooth_soft = 0.08;
uniform float east_smooth_cover = 0.92;
uniform float east_plain = 1.0;
uniform float east_plain_from = 0.62;
uniform float east_plain_to = 0.97;
uniform float east_alt = 1.0;
uniform float east_alt_turn = 2.1;
uniform float east_alt_size = 1.13;
uniform float east_alt_scale = 0.011;
uniform float east_alt_soft = 0.06;
uniform sampler2D east_path_sdf : hint_default_white, filter_linear, repeat_disable;
uniform float east_path_on = 0.0;
uniform float east_path_range = 4.0;
uniform float east_path_w = 0.5;
uniform float east_fence_drift = 0.95;
uniform float east_fence_reach = 1.8;




uniform vec3 snow_tuft_lie = vec3(0.05, 0.20, 0.45);
uniform float snow_tuft_show = 0.10;


uniform vec3 snow_tuft_keep = vec3(0.55, 0.10, 0.55);





uniform vec2 snow_tuft_dark = vec2(0.60, 0.38);
uniform float snow_tuft_patch_m = 8.5;
uniform float snow_tuft_patchy = 0.55;


uniform vec2 snow_tuft_straw = vec2(0.22, 0.52);
uniform float snow_tuft_mud = 0.5;












uniform float snow_tuft_sections = 1.0;
uniform float snow_tuft_lod = 7.0;
uniform vec2 snow_tuft_edge = vec2(0.62, 0.012);
uniform vec2 snow_tuft_field = vec2(0.805, 0.643);
uniform float snow_tuft_shrink = 0.14;
uniform float snow_tuft_thick = 1.5;

#endif


uniform int tuft_rows = 48;
uniform float tuft_s0 = 0.085;
uniform int tuft_level = 0;
uniform int tuft_top = 9;




uniform vec3 tuft_height = vec3(0.30, 0.85, 1.35);
uniform float tuft_area_m = 44.0;
uniform float tuft_area_soft = 0.10;
uniform vec2 tuft_area_cut = vec2(0.36, 0.66);




uniform float tuft_height_over = 1.95;
uniform float tuft_over_m = 26.0;
uniform float tuft_over_cut = 0.69;
uniform float tuft_height_cap = 2.3;

uniform float tuft_clump_m = 1.5;
uniform float tuft_clump_boost = 0.45;
uniform float tuft_clump_thin = 0.35;

uniform float tuft_bare = 0.14;
uniform float tuft_bare_m = 6.0;

uniform float tuft_vary = 0.18;

uniform float tuft_width = 0.012;

uniform float tuft_verge = 3.0;
uniform float tuft_verge_rag = 1.6;
uniform float blade_debug = 0.0;


#ifndef SNOW_TUFTS
uniform sampler2DArray canopy_albedo : source_color, filter_linear_mipmap, repeat_enable;
#endif
uniform float canopy_metres = 16.0;
uniform vec3 canopy_lush_tint : source_color = vec3(1.0);
uniform vec3 canopy_dry_tint : source_color = vec3(1.0);
#ifndef SNOW_TUFTS
uniform sampler2D canopy_rank : hint_default_black, filter_linear_mipmap, repeat_disable;
#endif
uniform float canopy_rank_half = 260.0;
uniform vec2 canopy_rank_band = vec2(0.45, 0.60);
global uniform float canopy_turn;
global uniform vec2 canopy_slide;


uniform float map_half = 84.0;
uniform sampler2D road_sdf : hint_default_white, filter_linear, repeat_disable;
uniform float road_range = 26.0;
uniform float road_half_w = 4.3;
uniform sampler2D trench_sdf : hint_default_white, filter_linear, repeat_disable;
uniform float trench_range = 9.0;






uniform sampler2D farm_dug : hint_default_white, filter_linear, repeat_disable;
uniform float farm_dug_range = 3.4;
uniform float farm_dug_on = 0.0;


uniform float trench_reach = 2.4;
uniform float trench_soft = 2.2;
uniform float trench_wobble = 2.9;
uniform float trench_wobble_scale = 0.085;
uniform float trench_hold = 0.0;






uniform float tuft_cut_clear = 0.45;
uniform float tuft_cut_short = 0.3;
uniform float tuft_cut_tall = 3.2;
uniform float tuft_runs = 1.0;
uniform float farm_active = 0.0;
uniform sampler2D farm_map : hint_default_black, filter_linear, repeat_disable;
uniform float farm_half = 736.0;
uniform float farm_px = 294.0;
uniform float farm_edge_bias = 0.0;
uniform float farm_headland = 7.0;
uniform float farm_fallow_cover = 0.85;
uniform float farm_plough_cover = 0.06;
uniform float farm_stubble_cover = 0.92;
uniform float farm_shoots_cover = 0.40;
uniform float farm_sunflower_cover = 0.22;
uniform float farm_scorch_cover = 0.10;
uniform float crater_exact = 0.0;
uniform sampler2D crater_cells : hint_default_black, filter_nearest, repeat_disable;
uniform sampler2D crater_list : hint_default_black, filter_nearest, repeat_disable;
uniform float crater_cell_n = 128.0;
uniform float crater_half = 21.0;
uniform float crater_q_max = 1.6;
uniform float track_active = 0.0;
uniform sampler2D track_map : hint_default_black, filter_linear, repeat_disable;
uniform float track_half = 84.0;

uniform sampler2D blade_keep : hint_default_black, filter_linear, repeat_disable;
uniform float blade_keep_half = 84.0;











#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
uniform sampler2D blade_low : hint_default_black, filter_linear, repeat_disable;
#endif
uniform float blade_low_range = 3.0;
uniform float blade_low_on = 0.0;
uniform float blade_wet = 2.25;
uniform vec3 tuft_marsh = vec3(0.92, 1.3, 0.6);

const int CRATER_LIST_W = 256;

const mat2 TURN = mat2(vec2(0.89, 0.45), vec2(-0.45, 0.89));

#ifdef SNOW_TUFTS

vec2 east_turn(vec2 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(c * p.x - s * p.y, s * p.x + c * p.y);
}

float e_vn2(vec2 p) {
	return vnoise(p) * 0.62 + vnoise(mat2(vec2(0.86, 0.51), vec2(-0.51, 0.86)) * p * 2.03 + vec2(17.1, 3.3)) * 0.38;
}







vec4 snow_cover(vec2 p, out float lum_s) {
	const vec3 W = vec3(0.2126, 0.7152, 0.0722);
	vec2 pw = vec2(p.x, -p.y);
	vec2 suv = east_turn(pw / sand_metres, sand_turn);
	vec2 suv3 = east_turn(pw, east_alt_turn) / (sand_metres * east_alt_size) + vec2(0.61, 0.17);
	float m3 = smoothstep(0.5 - east_alt_soft, 0.5 + east_alt_soft,
			vnoise(east_turn(p, 0.61) * east_alt_scale + vec2(5.3, 1.9))) * east_alt;
	float b1 = mix(dot(textureLod(sand_albedo, suv, east_cov_lod).rgb, W),
			dot(textureLod(sand_albedo, suv3, east_cov_lod).rgb, W), m3);
	float f1 = mix(dot(textureLod(sand_albedo, suv, 2.5).rgb, W), dot(textureLod(sand_albedo, suv3, 2.5).rgb, W), m3);
	vec2 uv2 = east_turn(pw, 0.83) / (sand_metres * 2.6) + vec2(0.29, 0.71);
	float b2 = dot(textureLod(sand_albedo, uv2, east_cov_lod).rgb, W);
	float l1 = mix(b1, f1, east_cov_fine);

	lum_s = mix(mix(dot(textureLod(sand_albedo, suv, snow_tuft_lod).rgb, W),
			dot(textureLod(sand_albedo, suv3, snow_tuft_lod).rgb, W), m3),
			dot(textureLod(sand_albedo, uv2, max(snow_tuft_lod - 1.38, 0.0)).rgb, W), east_cov_far);
	float even = smoothstep(0.54, 0.70, e_vn2(p * east_even_scale + vec2(7.1, 2.9))) * east_even;
	float town = 0.0;
#ifdef EAST_TOWNS

	float tk = distance(p, east_town_c) / max(east_town_r, 1.0);
	for (int i = 0; i < east_towns_n; i++) {
		tk = min(tk, distance(p, east_towns[i].xy) / max(east_towns[i].z, 1.0));
	}
	if (tk < 1.35) {
		town = (1.0 - smoothstep(0.7, 1.35, tk))
#else
	float td = distance(p, east_town_c);
	if (td < east_town_r * 1.35) {
		town = (1.0 - smoothstep(east_town_r * 0.7, east_town_r * 1.35, td))
#endif
				* (0.6 + 0.4 * smoothstep(0.30, 0.75, e_vn2(p * 0.05 + vec2(2.3, 8.1))));
	}
	float cov = smoothstep(east_cov_lo + 0.03 * town, east_cov_hi + 0.03 * town, mix(l1, b2, east_cov_far));
	cov = mix(cov, max(cov, 0.80), even);
	float sm = smoothstep(east_smooth_lo, east_smooth_lo + east_smooth_soft, e_vn2(p / 37.0 + vec2(3.7, 1.3))) * east_smooth;
	float plain = smoothstep(east_plain_from, east_plain_to, max(abs(p.x), abs(p.y)) / max(map_half, 1.0)) * east_plain;
	sm = max(sm, plain * 0.9);
	cov = mix(cov, max(cov, east_smooth_cover), sm);
	cov = mix(cov, 1.0, plain * 0.8);
	float deep = max(max(even, sm), plain);
	return vec4(smoothstep(0.0, 1.0, clamp((cov + sand_cover - 1.0) / sand_softness + 0.5, 0.0, 1.0)), deep, town,
			mix(l1, b2, east_cov_far));
}


float whole_of(float c) {
	return smoothstep(0.25, 0.85, c);
}



vec3 snow_earth(vec2 p) {
	vec2 pw = vec2(p.x, -p.y);
	float em = smoothstep(0.40, 0.60, e_vn2(p / 37.0 + vec2(3.7, 1.3)));

	vec2 uv = pw / ground_metres;
	vec2 st = fract(uv) + floor(hash22(floor(uv) + 3.71) * float(slabs)) / float(slabs);
	vec3 a = textureLod(ground_albedo, st, 4.0).rgb;
	vec3 b = textureLod(ground_albedo, east_turn(pw, 1.91) / ground_metres + vec2(0.37, 0.61), 4.0).rgb;
	return mix(a, b, em);
}
#endif


uint hash_u(ivec3 v) {
	uvec3 x = uvec3(v) * uvec3(1597334677u, 3812015801u, 2798796415u);
	uint n = (x.x ^ x.y ^ x.z) * 1597334677u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	n *= 3266489917u;
	n ^= n >> 16u;
	return n;
}

float hash_f(ivec3 v) {
	return float(hash_u(v) >> 8u) / 16777216.0;
}


ivec2 level_blocks(int k) {
	return ivec2(1 << ((k + 1) >> 1), 1 << (k >> 1));
}


int pick(ivec2 b, int k) {
	return int(hash_u(ivec3(b, k + 101)) & 1u);
}


ivec2 rep_cell(ivec2 b, int L) {
	for (int k = L; k >= 1; k--) {
		int c = pick(b, k);
		b = (k & 1) == 1 ? ivec2(b.x * 2 + c, b.y) : ivec2(b.x, b.y * 2 + c);
	}
	return b;
}


int tuft_lambda(ivec2 b, int L, int top) {
	int lam = L;
	for (int k = L + 1; k <= top; k++) {
		bool odd = (k & 1) == 1;
		int c = odd ? (b.x & 1) : (b.y & 1);
		ivec2 parent = odd ? ivec2(b.x >> 1, b.y) : ivec2(b.x, b.y >> 1);
		if (pick(parent, k) != c) {
			break;
		}
		lam = k;
		b = parent;
	}
	return lam;
}


float clump_d(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = hash22(i + g + vec2(19.7, 3.1)) * 0.85 + 0.075;
			d = min(d, length(g + o - f));
		}
	}
	return d;
}



vec2 battle_at(vec2 p, float u) {
	float stand = 1.0;
	float tall = 1.0;
	vec2 muv = p / (map_half * 2.0) + 0.5;
	float dug = texture(trench_sdf, muv).r * trench_range;
	stand *= smoothstep(1.1, 2.4, dug);



	if (farm_dug_on * tuft_runs > 0.0) {
		float rd = texture(farm_dug, p / (farm_half * 2.0) + 0.5).r;
		if (rd < 0.995) {
			float cut = rd * farm_dug_range;
			float d = cut + smoothstep(0.85, 1.0, rd) * 10.0;
			float hold = trench_hold > 0.0 ? smoothstep(trench_hold * 0.25, trench_hold, d) : 1.0;
			d += fbm2(p * trench_wobble_scale) * trench_wobble * hold;

			float band = 1.0 - smoothstep(trench_reach - trench_soft * 0.6, trench_reach + trench_soft, d);

			float ku = fract(u * 13.7 + 0.31) * 0.88;
			stand *= smoothstep(ku, ku + 0.12, 1.0 - band) * smoothstep(tuft_cut_clear, tuft_cut_clear + 0.3, cut);
			tall *= mix(tuft_cut_short, 1.0, smoothstep(tuft_cut_clear, tuft_cut_tall, cut));
		}
	}
	if (crater_exact > 0.0) {
		vec2 cells = (p / (crater_half * 2.0) + 0.5) * crater_cell_n;
		vec4 head = texelFetch(crater_cells, clamp(ivec2(cells), ivec2(0), ivec2(int(crater_cell_n) - 1)), 0);
		int n = min(int(head.b * 255.0 + 0.5), 24);
		int off = int(head.r * 255.0 + 0.5) + int(head.g * 255.0 + 0.5) * 256;
		for (int i = 0; i < n; i++) {
			int e = off + i;
			vec4 c = texelFetch(crater_list, ivec2(e % CRATER_LIST_W, e / CRATER_LIST_W), 0);
			float span = max(c.z * crater_q_max, 0.01);
			float q = length(p - c.xy) / span;
			stand *= smoothstep(0.42, 0.62, q);
			tall *= mix(0.3, 1.0, smoothstep(0.62, 1.0, q));
		}
	}

	if (track_active > 0.0) {
		vec4 tk = texture(track_map, p / (track_half * 2.0) + 0.5);
		float worn = tk.r * smoothstep(0.20, 0.80, tk.a);
		tall *= 1.0 - 0.8 * clamp(worn * 1.6, 0.0, 1.0);
	}
	return vec2(stand, tall);
}

void start() {

	int R = max(tuft_rows, 1);
	ivec2 bs = level_blocks(tuft_level);
	vec2 bm = vec2(bs) * tuft_s0;
	ivec2 b0 = ivec2(round(EMISSION_TRANSFORM[3].xz / bm));
	int ix = int(INDEX) % R;
	int iz = int(INDEX) / R;
	ivec2 b = b0 + ivec2(ix, iz);
	ivec2 fc = rep_cell(b, tuft_level);
	int lam = tuft_lambda(b, tuft_level, tuft_top);
	float rank = exp2(-float(lam)) * (0.5 + 0.5 * hash_f(ivec3(fc, 7)));
	vec2 root = (vec2(fc) + 0.5 + (vec2(hash_f(ivec3(fc, 1)), hash_f(ivec3(fc, 2))) - 0.5) * 0.92) * tuft_s0;
	float own = hash_f(ivec3(fc, 3));


	float stand = 1.0;
	float tall = 1.0;
	vec2 muv = root / (map_half * 2.0) + 0.5;


	float road_d = texture(road_sdf, muv).r * road_range;
	float rag = (vnoise(TURN * root * 0.35 + vec2(5.1, 2.7)) - 0.5) * tuft_verge_rag;
	float verge = road_d - road_half_w - rag;
	stand *= smoothstep(0.1, tuft_verge, verge);
	tall *= mix(0.35, 1.0, smoothstep(0.0, tuft_verge + 2.5, verge));

	float even = 0.0;
	float field_cut = 0.0;
#ifdef SNOW_TUFTS

	float field_in = 0.0;
	float field_snow = 0.0;
	float field_grass = 0.0;
#endif
	if (farm_active > 0.0) {
		vec2 fuv = root / (farm_half * 2.0) + 0.5;
		int fpx = int(farm_px);
		vec4 fid = texelFetch(farm_map, clamp(ivec2(fuv * farm_px), ivec2(0), ivec2(fpx - 1)), 0);
		int kind = int(fid.r * 255.0 + 0.5);
		float fedge = texture(farm_map, fuv).a * 63.75 - farm_edge_bias;
		if (kind >= 1 && kind <= 6 && fedge > 0.0) {
			float fin = smoothstep(0.0, farm_headland * 0.5, fedge);
			float cover = kind == 1 ? farm_plough_cover : (kind == 2 ? farm_stubble_cover : (kind == 3 ? farm_fallow_cover
					: (kind == 4 ? farm_shoots_cover : (kind == 5 ? farm_sunflower_cover : farm_scorch_cover))));
#ifdef SNOW_TUFTS



			field_in = fin;
			field_snow = cover;
			field_grass = kind == 1 ? 0.03 : (kind == 2 ? 0.9 : (kind == 3 ? 1.0 : (kind == 4 ? 0.25
					: (kind == 5 ? 0.35 : 0.15))));

			stand *= mix(1.0, mix(field_grass, 1.0, step(0.5, snow_tuft_sections)), fin);
			tall *= mix(1.0, kind == 3 ? 1.0 : (kind == 2 ? 0.55 : 0.6), fin);
#else
			stand *= mix(1.0, smoothstep(0.15, 0.6, cover), fin);

			tall *= mix(1.0, kind == 3 ? 1.05 : (kind == 2 ? 0.32 : 0.45), fin);
#endif
			even = fin * (kind == 2 || kind == 4 ? 1.0 : 0.0);
			field_cut = fin * (kind == 3 ? 0.0 : 1.0);
		}
	}

	float low = 0.0;
	float marsh = 0.0;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (blade_low_on > 0.5) {
		low = texture(blade_low, root / (blade_keep_half * 2.0) + 0.5).r * blade_low_range;
		marsh = smoothstep(0.12, 0.7, low);
		stand = mix(stand, max(stand, tuft_marsh.x), marsh);
		tall *= mix(1.0, tuft_marsh.y, marsh);
		stand *= 1.0 - smoothstep(blade_wet - 0.32, blade_wet - 0.1, low);
	}
#endif

	stand *= 1.0 - smoothstep(0.25, 0.6, texture(blade_keep, root / (blade_keep_half * 2.0) + 0.5).r);


	vec2 q = TURN * root;
	float area = vnoise(q / tuft_area_m + vec2(13.1, 4.9)) * 0.7 + vnoise(q / (tuft_area_m * 0.41) + vec2(2.3, 8.8)) * 0.3;
#ifdef SNOW_TUFTS


	vec3 earth = snow_earth(root);
	float warm = (earth.r - earth.b) / max(dot(earth, vec3(0.3333)), 1.0e-3);
	float straw = smoothstep(snow_tuft_straw.x, snow_tuft_straw.y, warm);
	float rank_drift = smoothstep(0.55, 0.85, vnoise(q / 61.0 + vec2(4.4, 9.1)));
	float w_dry = clamp(0.25 + 0.6 * smoothstep(0.3, 0.75, vnoise(q / 17.0 + vec2(8.2, 1.7))) + 0.25 * straw, 0.0, 1.0);
#else
	float rank_drift = smoothstep(canopy_rank_band.x, canopy_rank_band.y,
			textureLod(canopy_rank, root / (canopy_rank_half * 2.0) + 0.5, 0.0).r);
	float w_dry = canopy_patch(root).x;
#endif

	float kind_k = clamp(area + rank_drift * 0.35 + w_dry * 0.12, 0.0, 1.0);
	float h = mix(tuft_height.x, tuft_height.y, smoothstep(tuft_area_cut.x - tuft_area_soft, tuft_area_cut.x + tuft_area_soft, kind_k));
	h = mix(h, tuft_height.z, smoothstep(tuft_area_cut.y - tuft_area_soft, tuft_area_cut.y + tuft_area_soft, kind_k));

	float og_n = vnoise(q / tuft_over_m + vec2(23.1, 41.7)) * 0.7 + vnoise(q / (tuft_over_m * 0.38) + vec2(9.2, 3.3)) * 0.3;
	float overgrown = smoothstep(tuft_over_cut - 0.04, tuft_over_cut + 0.04, og_n + rank_drift * 0.22) * (1.0 - field_cut);
	h = mix(h, tuft_height_over, overgrown);


	w_dry = mix(w_dry, max(w_dry, 0.8), overgrown);
#ifdef SNOW_TUFTS

	vec3 ground = mix(earth, earth * vec3(1.12, 1.02, 0.82), straw);
	h *= mix(0.8, 1.1, straw);
#else

	vec2 pw = vec2(root.x, -root.y);
	float ct = cos(canopy_turn);
	float cs = sin(canopy_turn);
	vec2 cuv = (vec2(ct * pw.x + cs * pw.y, -cs * pw.x + ct * pw.y) + canopy_slide) / canopy_metres;
	vec4 a_l = textureLod(canopy_albedo, vec3(cuv, 0.0), 3.0);
	vec4 a_d = textureLod(canopy_albedo, vec3(cuv + vec2(0.37, 0.61), 1.0), 3.0);

	w_dry = mix(w_dry, w_dry * (1.0 - tuft_marsh.z), marsh);
	vec3 ground = mix(a_l.rgb * canopy_lush_tint, a_d.rgb * canopy_dry_tint, w_dry);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (canopy_aerial_on > 0.0) {
		ground *= mix(vec3(1.0), canopy_aerial_at(root).rgb * 2.0, canopy_aerial_on * canopy_aerial_near);
	}
#endif
	float photo_h = mix(a_l.a, a_d.a, w_dry);
	h *= mix(0.85, 1.15, clamp(photo_h * 1.6, 0.0, 1.0));
#endif

	float cd = clump_d(q / tuft_clump_m);
	float heart = 1.0 - smoothstep(0.05, 0.62, cd);
	h *= mix(1.0, 0.82 + tuft_clump_boost * heart, 1.0 - even);
	stand *= mix(1.0, mix(1.0 - tuft_clump_thin * (1.0 - 0.8 * overgrown), 1.0, heart), 1.0 - even);

	float bare_n = vnoise(q / tuft_bare_m + vec2(31.7, 12.2)) * 0.65 + vnoise(q / (tuft_bare_m * 0.33) + vec2(7.4, 1.6)) * 0.35;
	stand *= mix(smoothstep(tuft_bare - 0.06, tuft_bare + 0.06, bare_n), 1.0, max(even * 0.7, overgrown));

	h *= 1.0 + (hash_f(ivec3(fc, 4)) - 0.5) * 2.0 * tuft_vary * (1.0 - 0.6 * even);
	tall = min(tall * h, tuft_height_cap);
#ifdef SNOW_TUFTS


	float lum_s = 0.5;
	vec4 sc = snow_cover(root, lum_s);
	float cov = mix(sc.x, field_snow, field_in);
	float deep = sc.y * (1.0 - field_in);
	if (east_path_on > 0.0) {
		vec2 pf = texture(east_path_sdf, muv).rg * east_path_range;
		float fence = (1.0 - smoothstep(0.1, east_fence_reach, pf.y)) * east_fence_drift;
		cov = max(cov, fence);
		deep = max(deep, fence);
		stand *= smoothstep(east_path_w * 0.7, east_path_w * 1.6, pf.x);
	}

	float dark = clamp((1.0 - smoothstep(snow_tuft_dark.y, snow_tuft_dark.x, sc.w)) * (1.0 - field_in)
			+ (1.0 - whole_of(cov)) * 0.5, 0.0, 1.0);
	float pn = vnoise(q / snow_tuft_patch_m + vec2(17.3, 5.9)) * 0.62
			+ vnoise(q / (snow_tuft_patch_m * 0.36) + vec2(3.1, 11.4)) * 0.38;
	float v_open = mix(dark, pn, snow_tuft_patchy) + (dark - 0.5) * 0.35;
	float patch_k = smoothstep(0.51, 0.60, v_open);

	float whole = whole_of(cov);


	float thin_by = 1.0 - mix(1.0, snow_tuft_keep.y, deep) * mix(1.0, snow_tuft_keep.z, sc.z)
			* mix(1.0, mix(snow_tuft_mud, 1.0, straw), 1.0 - whole);
	float cut = mix(snow_tuft_edge.x, mix(snow_tuft_field.x, snow_tuft_field.y, field_grass), field_in)
			+ thin_by * snow_tuft_shrink;
	float dark_s = clamp((1.0 - smoothstep(snow_tuft_dark.y, snow_tuft_dark.x, lum_s)) * (1.0 - field_in)
			+ (1.0 - whole) * 0.5, 0.0, 1.0);
	float v_sect = mix(dark_s, pn, snow_tuft_patchy) + (dark_s - 0.5) * 0.35;
	float sect = smoothstep(cut, cut + snow_tuft_edge.y, mix(v_sect, pn, field_in));

	float sect_in = smoothstep(cut, cut + 0.08, mix(v_sect, pn, field_in));
	float lie = mix(snow_tuft_lie.x, mix(snow_tuft_lie.y, snow_tuft_lie.z, deep), whole) * (1.0 - 0.5 * dark);
	float out_of = tall - lie;
	stand *= smoothstep(snow_tuft_show * 0.4, snow_tuft_show, out_of);
	tall = max(out_of, 0.0) + min(lie, tall) * 0.3;
	if (snow_tuft_sections > 0.5) {

		stand *= sect;
		tall *= mix(0.6, 1.25, sect_in);
		patch_k = sect_in;
	} else {


		stand *= mix(max(patch_k, 1.0 - whole) * mix(1.0, snow_tuft_keep.y, deep), 1.0, field_in);
		stand *= mix(1.0, snow_tuft_keep.z, sc.z);

		stand *= mix(1.0, mix(snow_tuft_mud, 1.0, straw), 1.0 - whole);

		tall *= mix(0.85, 1.25, patch_k * patch_k);
		patch_k = 0.0;
	}
#endif



	vec3 dbg = vec3(1.0 - clamp(stand, 0.0, 1.0), clamp(overgrown, 0.0, 1.0), clamp(rank * 4.0, 0.0, 1.0));
	if (blade_debug > 0.5) {
		stand = 1.0;
		tall = max(tall, 0.4);
	}


	float keep_u = hash_f(ivec3(fc, 5));
	float alive = smoothstep(keep_u, keep_u + 0.12, stand);
	float ang = hash_f(ivec3(fc, 6)) * 6.2831853;
	float w = tuft_width * (0.8 + 0.4 * own);
#ifdef SNOW_TUFTS

	w *= mix(1.0, snow_tuft_thick, patch_k * patch_k);
#endif
	float H = tall * mix(0.7, 1.0, alive);
	TRANSFORM = mat4(
		vec4(cos(ang) * w, 0.0, -sin(ang) * w, 0.0),
		vec4(0.0, H, 0.0, 0.0),
		vec4(sin(ang) * w, 0.0, cos(ang) * w, 0.0),
		vec4(root.x, -low, root.y, 1.0));
	COLOR = vec4(blade_debug > 1.5 ? dbg : ground, w_dry);
	vec2 battle = battle_at(root, own);
	CUSTOM = vec4(rank, own, battle.x * alive, battle.y);

	if (alive * H < 0.01) {
		ACTIVE = false;
	}
}

void process() {


	vec2 battle = battle_at(TRANSFORM[3].xz, CUSTOM.y);
	CUSTOM.z = min(CUSTOM.z, battle.x);
	CUSTOM.w = battle.y;
}
