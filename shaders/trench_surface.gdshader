shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

































































#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/blood_ground.gdshaderinc"

uniform float rough : hint_range(0.0, 1.0) = 0.95;
uniform float spec : hint_range(0.0, 1.0) = 0.12;




uniform float earth_clod_m = 0.66;
uniform float earth_clod : hint_range(0.0, 1.0) = 0.30;
uniform float earth_grit_m = 0.115;
uniform float earth_grit : hint_range(0.0, 1.0) = 0.34;
uniform float earth_speck_m = 0.034;
uniform float earth_speck : hint_range(0.0, 1.0) = 0.34;




uniform float earth_bump : hint_range(0.0, 3.0) = 1.15;












uniform vec3 earth_damp_mul : source_color = vec3(0.46, 0.435, 0.40);
uniform float earth_damp : hint_range(0.0, 1.0) = 0.55;
uniform float earth_damp_m = 0.85;

uniform float earth_damp_gloss : hint_range(0.0, 1.0) = 0.15;



uniform vec3 earth_stone_tint : source_color = vec3(0.295, 0.252, 0.192);
uniform float earth_stone : hint_range(0.0, 1.0) = 0.22;


uniform vec3 earth_dust_tint : source_color = vec3(0.44, 0.375, 0.268);
uniform float earth_dust : hint_range(0.0, 1.0) = 0.09;






uniform float face_on : hint_range(0.0, 1.0) = 1.0;


uniform vec3 face_topsoil_mul : source_color = vec3(0.72, 0.69, 0.66);
uniform float face_topsoil : hint_range(0.0, 1.0) = 0.85;
uniform float face_topsoil_h = 0.26;
uniform float face_topsoil_wander = 0.12;



uniform float face_spade_m = 0.09;
uniform float face_spade : hint_range(0.0, 1.0) = 0.6;
uniform float face_spade_bump : hint_range(0.0, 3.0) = 1.6;

uniform float face_damp_h = 0.42;
uniform float face_damp : hint_range(0.0, 1.0) = 0.7;

uniform float face_roots : hint_range(0.0, 1.0) = 0.35;







uniform float pit_ao : hint_range(0.0, 1.0) = 0.5;
uniform float pit_ao_top = -0.12;
uniform float pit_ao_floor = -1.1;
uniform float pit_ao_light : hint_range(0.0, 1.0) = 0.25;


uniform float wood_grain_m = 0.052;
uniform float wood_grain : hint_range(0.0, 1.0) = 0.36;



uniform float wood_stretch : hint_range(1.0, 24.0) = 9.0;



uniform float wood_check : hint_range(0.0, 1.0) = 0.34;
uniform float wood_knot : hint_range(0.0, 1.0) = 0.32;
uniform float wood_knot_m = 0.30;
uniform float wood_bump : hint_range(0.0, 3.0) = 0.85;



uniform vec3 wood_grime_tint : source_color = vec3(0.070, 0.058, 0.046);
uniform float wood_grime : hint_range(0.0, 1.0) = 0.50;


uniform float wood_grime_h = 0.75;
uniform float wood_grime_floor = -1.35;



uniform float wood_tread : hint_range(0.0, 1.0) = 0.55;


uniform float bag_lump_m = 0.175;
uniform float bag_lump : hint_range(0.0, 1.0) = 0.30;
uniform float bag_bump : hint_range(0.0, 3.0) = 1.25;
uniform float bag_dust : hint_range(0.0, 1.0) = 0.26;







uniform float cut_y = 1000000000.0;



uniform float snow_cover : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.92, 0.94, 0.97);

uniform float snow_up_lo : hint_range(0.0, 1.0) = 0.42;
uniform float snow_up_hi : hint_range(0.0, 1.0) = 0.82;

uniform float snow_floor : hint_range(0.0, 1.0) = 0.015;
uniform float snow_lip : hint_range(0.0, 1.0) = 0.55;
uniform float snow_patch_m = 1.6;
uniform float snow_patch : hint_range(0.0, 1.0) = 0.40;



uniform float snow_wood : hint_range(0.0, 1.0) = 0.3;
uniform float snow_bag : hint_range(0.0, 1.0) = 0.15;








uniform float sand_cover : hint_range(0.0, 1.0) = 0.0;
uniform vec3 sand_tint : source_color = vec3(0.58, 0.48, 0.33);


uniform float sand_up_lo : hint_range(0.0, 1.0) = 0.30;
uniform float sand_up_hi : hint_range(0.0, 1.0) = 0.70;

uniform float sand_floor : hint_range(0.0, 1.0) = 0.70;
uniform float sand_patch_m = 1.3;
uniform float sand_patch : hint_range(0.0, 1.0) = 0.30;

uniform float sand_wood : hint_range(0.0, 1.0) = 0.25;
uniform float sand_bag : hint_range(0.0, 1.0) = 0.45;


uniform float sand_dig : hint_range(0.0, 1.0) = 0.85;



uniform float sand_dig_lift : hint_range(0.0, 1.0) = 0.6;




uniform float revet_board_h = 0.26;
uniform float revet_board_len = 2.4;
uniform float revet_gap : hint_range(0.0, 1.0) = 0.62;


uniform float revet_tone : hint_range(0.3, 1.5) = 0.72;
uniform float revet_bevel : hint_range(0.0, 3.0) = 1.1;

uniform float revet_floor = -1.2;












uniform float trench_detail : hint_range(0.0, 1.0) = 0.0;




uniform float dug_roots : hint_range(0.0, 1.0) = 0.35;
uniform float dug_roots_m = 0.03;
uniform float dug_topsoil : hint_range(0.0, 1.0) = 0.85;
uniform float dug_topsoil_h = 0.26;
uniform float dug_damp : hint_range(0.0, 1.0) = 0.7;



uniform float face_runnel : hint_range(0.0, 1.0) = 0.45;
uniform float face_runnel_m = 0.45;


uniform float face_stone : hint_range(0.0, 1.0) = 0.5;
uniform float face_stone_m = 0.17;



uniform float floor_puddle : hint_range(0.0, 1.0) = 0.6;
uniform float puddle_ice : hint_range(0.0, 1.0) = 0.0;
uniform vec3 puddle_mul : source_color = vec3(0.50, 0.50, 0.53);
uniform vec3 ice_mul = vec3(1.55, 1.70, 1.95);


uniform float face_rime : hint_range(0.0, 1.0) = 0.0;




uniform float floor_boots : hint_range(0.0, 1.0) = 0.7;
uniform float track_fine_on = 0.0;
uniform float track_half = 736.0;
uniform float track_fine_tile = 32.0;
uniform float track_fine_n = 256.0;
uniform float track_fine_grid = 1.0;


uniform float post_snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 post_straw : source_color = vec3(0.50, 0.43, 0.28);
uniform float post_straw_amt : hint_range(0.0, 1.0) = 0.5;
uniform float post_ao : hint_range(0.0, 1.0) = 0.35;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define GL_LEAN
#endif
#ifndef GL_LEAN
uniform sampler2DArray track_fine : hint_default_black, filter_linear, repeat_disable;
uniform sampler2D track_page : hint_default_black, filter_nearest, repeat_disable;
#endif

varying vec3 w_pos;
varying vec3 w_nrm;








float legible(float metres, float px) {
	return 1.0 - smoothstep(metres * 0.55, metres * 2.0, px);
}







uniform float far_skip : hint_range(0.0, 1.0) = 1.0;











uniform int hatch_n = 0;
uniform vec4 hatch_at[8];
uniform float hatch_half = 0.565;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {

	if (w_pos.y > cut_y && COLOR.a < 0.10) {
		discard;
	}

	for (int hi = 0; hi < hatch_n; hi++) {
		vec2 hd = w_pos.xz - hatch_at[hi].xy;
		float hc = cos(hatch_at[hi].w);
		float hs = sin(hatch_at[hi].w);
		vec2 hl = abs(vec2(hd.x * hc + hd.y * hs, hd.y * hc - hd.x * hs));
		float hy = w_pos.y - hatch_at[hi].z;
		if (max(hl.x, hl.y) < hatch_half && hy < 0.03 && hy > -0.60) {
			discard;
		}
	}
	float kind = COLOR.a;


	float k_sw = trench_detail * (1.0 - step(0.012, abs(kind - 0.12)));
	float k_fl = trench_detail * (1.0 - step(0.012, abs(kind - 0.18)));
	float k_pf = trench_detail * (1.0 - step(0.009, abs(kind - 0.207)));
	k_fl = max(k_fl, k_pf);
	float k_rv = trench_detail * step(0.605, kind) * step(kind, 0.672);
	vec3 an = abs(w_nrm);




	vec2 uv;
	vec3 ax;
	vec3 ay;
	if (k_sw + k_rv > 0.5) {





		uv = vec2(UV.x, w_pos.y);
		vec3 al = vec3(w_nrm.z, 0.0, -w_nrm.x);
		float al_n = length(al);
		ax = al_n > 1e-4 ? al / al_n : vec3(1.0, 0.0, 0.0);
		ay = vec3(0.0, 1.0, 0.0);
	} else if (an.y >= an.x && an.y >= an.z) {
		uv = w_pos.xz;
		ax = vec3(1.0, 0.0, 0.0);
		ay = vec3(0.0, 0.0, 1.0);
	} else if (an.x >= an.z) {
		uv = w_pos.zy;
		ax = vec3(0.0, 0.0, 1.0);
		ay = vec3(0.0, 1.0, 0.0);
	} else {
		uv = w_pos.xy;
		ax = vec3(1.0, 0.0, 0.0);
		ay = vec3(0.0, 1.0, 0.0);
	}


	float px = fwidth(uv.x) + fwidth(uv.y);

	float up = clamp(w_nrm.y, 0.0, 1.0);

	float is_earth = 1.0 - smoothstep(0.22, 0.30, kind);
	float is_wood = smoothstep(0.32, 0.40, kind) * (1.0 - smoothstep(0.55, 0.63, kind));
	float is_bag = smoothstep(0.66, 0.74, kind) * (1.0 - smoothstep(0.88, 0.94, kind));

	vec3 col = COLOR.rgb;
	float rgh = rough;




	vec2 slope = vec2(0.0);


	float pn = 0.5;
	if (snow_cover > 0.0) {
		pn = fbm2(w_pos.xz / max(snow_patch_m, 0.05)) * 0.5 + 0.5;
	}

	float trod = 0.0;


	if (is_earth > 0.001) {
		float lg = legible(earth_grit_m, px);
		float ls = legible(earth_speck_m, px);

		float clod = fbm2(uv / max(earth_clod_m, 0.02));
		float ginv = 1.0 / max(earth_grit_m, 0.005);
		float e = earth_grit_m * 0.5;


		bool all_taken = far_skip < 0.5;
		float g0 = 0.0;
		float gu = 0.0;
		float gv = 0.0;
		float sp = 0.0;
		if (all_taken || lg > 0.0 || k_pf > 0.5) {
			g0 = fbm2(uv * ginv);
		}
		if (all_taken || lg > 0.0) {
			gu = fbm2((uv + vec2(e, 0.0)) * ginv);
			gv = fbm2((uv + vec2(0.0, e)) * ginv);
		}
		if (all_taken || ls > 0.0) {
			sp = fbm2(uv / max(earth_speck_m, 0.004));
		}

		vec3 ec = col * (1.0
			+ clod * earth_clod
			+ g0 * earth_grit * lg
			+ sp * earth_speck * ls);




		float wn = fbm2(uv / max(earth_damp_m, 0.05)) * 0.5 + 0.5;
		float wet = smoothstep(0.30, 0.74, wn);
		wet *= 0.12 + 0.88 * up;
		ec *= mix(vec3(1.0), earth_damp_mul, earth_damp * wet);
		float ergh = mix(rough, rough * (1.0 - earth_damp_gloss), wet);




		float st = smoothstep(0.66, 0.88, sp * 0.5 + 0.5) * ls;
		ec = mix(ec, earth_stone_tint, earth_stone * st);

		ec = mix(ec, earth_dust_tint, earth_dust * up
			* smoothstep(0.30, 0.85, fbm2(uv * 0.9) * 0.5 + 0.5));



		float face = (1.0 - smoothstep(0.32, 0.58, up)) * face_on;
		if (face > 0.001) {
			float hgt = w_pos.y;


			float f_top = mix(face_topsoil, dug_topsoil, k_sw);
			float f_toph = mix(face_topsoil_h, dug_topsoil_h, k_sw);
			float f_roots = mix(face_roots, dug_roots, k_sw);
			float f_rootm = mix(0.03, dug_roots_m, k_sw);
			float f_damp = mix(face_damp, dug_damp, k_sw);

			float tf = -f_toph + face_topsoil_wander
				* fbm2(vec2(uv.x * 1.3, 7.7));
			float topsoil = smoothstep(tf - 0.05, tf + 0.05, hgt);
			ec *= mix(vec3(1.0), face_topsoil_mul, topsoil * f_top * face);

			float lrt = legible(f_rootm, px);
			float rl = 0.0;
			if (all_taken || lrt > 0.0) {
				rl = smoothstep(0.86, 0.98, fbm2(vec2(uv.x
					* mix(9.0, 0.27 / max(dug_roots_m, 0.01), k_sw), 2.3)) * 0.5 + 0.5);
			}
			float rd = smoothstep(tf - 0.22, tf, hgt) * rl * f_roots
				* lrt;
			ec *= 1.0 - 0.55 * rd * face;

			float ls = legible(face_spade_m, px);
			vec2 suv = vec2(uv.x / face_spade_m, uv.y / (face_spade_m * 3.5));
			float s0 = 0.0;
			float s1 = 0.0;
			if (all_taken || ls > 0.0 || (k_sw > 0.001 && face_rime * snow_cover > 0.0)) {
				s0 = fbm2(suv + vec2(5.1, 1.3));
			}
			if (all_taken || ls > 0.0) {
				s1 = fbm2(suv + vec2(5.6, 1.3));
			}
			ec *= 1.0 + s0 * face_spade * ls * face * (1.0 - topsoil * 0.6);
			slope += vec2((s1 - s0) * 2.0, 0.0) * face_spade_bump * 0.12 * ls * face;

			float wf = 1.0 - smoothstep(revet_floor + 0.05,
				revet_floor + face_damp_h * (0.7 + 0.6 * (fbm2(vec2(uv.x * 1.7, 4.1)) * 0.5 + 0.5)),
				hgt);
			ec *= mix(vec3(1.0), earth_damp_mul, f_damp * wf * face);
			if (k_sw > 0.001) {



				float rcol = uv.x / max(face_runnel_m, 0.05);
				float rh = hash12(vec2(floor(rcol), 3.7));
				float rx = fract(rcol) - 0.5 - (rh - 0.5) * 0.5
					+ 0.05 * sin(hgt * 6.0 + rh * 6.2832);
				float rw = 0.10 + 0.08 * rh;
				float on_r = step(0.5, rh) * face_runnel * k_sw * face
					* legible(face_runnel_m * rw * 2.0, px);
				float down = smoothstep(-1.08, -0.70, hgt) * (1.0 - topsoil * 0.8);
				float groove = (1.0 - smoothstep(rw * 0.35, rw, abs(rx))) * down * on_r;
				float side = smoothstep(rw * 0.15, rw * 0.55, abs(rx))
					* (1.0 - smoothstep(rw * 0.55, rw, abs(rx))) * down * on_r;
				ec *= 1.0 - 0.20 * groove;
				slope.x += sign(rx) * side * 0.35;
				float fan = (1.0 - smoothstep(rw, rw * 3.2, abs(rx))) * wf * on_r;
				ec *= 1.0 + 0.16 * fan;


				float rime = face_rime * snow_cover * topsoil * face * k_sw
					* smoothstep(0.5, 0.85, pn) * smoothstep(-0.1, 0.5, s0);
				ec = mix(ec, snow_tint * 0.82, clamp(rime, 0.0, 1.0));
			}
		}



		if (k_sw > 0.001) {
			vec2 sc = vec2(uv.x, w_pos.y) / max(face_stone_m, 0.03);
			vec2 ci = floor(sc);
			float sh = hash12(ci + vec2(17.3, 5.1));
			vec2 so = hash22(ci);


			vec2 sd = (fract(sc) - 0.5 - (so - 0.5) * 0.45)
				* vec2(1.0 + 0.9 * so.y, 1.0 + 0.9 * (1.0 - so.y)) / (0.18 + 0.14 * sh);
			float stone = (1.0 - smoothstep(0.45, 1.0, dot(sd, sd))) * step(0.86, sh)
				* face_stone * k_sw * legible(face_stone_m * 0.5, px)
				* (1.0 - 0.7 * smoothstep(-0.40, -0.15, w_pos.y));
			ec *= 1.0 + stone * (0.25 + 0.35 * so.x);
			slope -= sd * stone * 0.22;
		}


		float flat_k = 1.0;
		if (k_fl > 0.001) {
			float pud = smoothstep(0.80, 0.88, wn) * floor_puddle * k_fl
				* smoothstep(0.85, 0.95, up);
			ec *= mix(vec3(1.0), mix(puddle_mul, ice_mul, puddle_ice), pud);
			ergh = mix(ergh, mix(0.12, 0.30, puddle_ice), pud);
			float boot = 0.0;
#ifndef GL_LEAN
			if (track_fine_on > 0.5 && floor_boots > 0.0) {
				vec2 ftc = (w_pos.xz + track_half) / track_fine_tile;
				if (ftc.x >= 0.0 && ftc.y >= 0.0 && ftc.x < track_fine_grid
						&& ftc.y < track_fine_grid) {
					float fl = floor(texelFetch(track_page, ivec2(ftc), 0).r * 255.0 + 0.5);
					if (fl > 0.5) {
						vec2 fuv = (fract(ftc) * track_fine_n + 1.0) / (track_fine_n + 2.0);
						float g = textureLod(track_fine, vec3(fuv, fl - 1.0), 0.0).g;
						boot = g * smoothstep(0.030, 0.12, g);
					}
				}
			}
#endif



			trod = clamp(boot * 2.5, 0.0, 1.0) * floor_boots * k_fl;
			ec *= mix(vec3(1.0), earth_damp_mul * 1.2, trod * 0.75);
			ergh = mix(ergh, ergh * 0.8, trod);
			flat_k = (1.0 - 0.9 * pud) * (1.0 - 0.6 * trod);
			if (k_pf > 0.5) {

				float drift = smoothstep(0.50, 0.72, fbm2(w_pos.xz * 0.85 + vec2(4.7, 1.3)) * 0.5 + 0.5);
				vec2 sq = vec2(w_pos.x * 0.8 + w_pos.z * 0.6, w_pos.z * 0.8 - w_pos.x * 0.6);
				float lst = legible(0.032, px);
				float st1 = 0.0;
				float st2 = 0.0;
				if (all_taken || lst > 0.0) {
					st1 = smoothstep(0.58, 0.76, fbm2(vec2(sq.x * 3.1, sq.y * 33.0)) * 0.5 + 0.5);
					st2 = smoothstep(0.60, 0.78, fbm2(vec2(sq.y * 3.5 + 9.0, sq.x * 30.0)) * 0.5 + 0.5);
				}
				float straw = drift * mix(0.30, max(st1, st2), lst);
				ec = mix(ec, post_straw * (0.62 + 0.38 * g0), post_straw_amt * straw * (1.0 - pud) * (1.0 - 0.55 * trod));
			}
		}










		vec2 gs = vec2(gu - g0, gv - g0) / e * earth_bump * 0.018 * lg;

		slope += gs * is_earth * flat_k;

		col = mix(col, ec, is_earth);
		rgh = mix(rgh, ergh, is_earth);
	}


	if (is_wood > 0.001) {














		float flat_mix = smoothstep(0.45, 0.85, up);
		float stretch = mix(wood_stretch, 2.4, flat_mix);
		vec2 wuv = vec2(uv.x / stretch, uv.y) / max(wood_grain_m, 0.004);
		float lw = legible(wood_grain_m, px);

		float e = 0.5;

		bool wood_taken = far_skip < 0.5;
		float g0 = 0.0;
		float gu = 0.0;
		float gv = 0.0;
		if (wood_taken || lw > 0.0) {
			g0 = fbm2(wuv);
			gu = fbm2(wuv + vec2(e, 0.0));
			gv = fbm2(wuv + vec2(0.0, e));
		}

		vec3 wc = col * (1.0 + g0 * wood_grain * lw);



		float ck = smoothstep(0.46, 0.50, abs(fract(g0 * 2.6) - 0.5)) * lw;
		wc *= 1.0 - wood_check * ck * 0.85;



		float lkn = legible(wood_knot_m, px);
		float kn = 0.0;
		if (wood_taken || lkn > 0.0) {
			kn = smoothstep(0.63, 0.90,
				fbm2(uv / max(wood_knot_m, 0.02)) * 0.5 + 0.5) * lkn;
		}
		wc *= 1.0 - wood_knot * kn;


		float h = clamp((w_pos.y - wood_grime_floor) / max(wood_grime_h, 0.05), 0.0, 1.0);
		wc = mix(wc, wood_grime_tint, wood_grime * (1.0 - h) * (1.0 - up * 0.4));





		float lg = legible(earth_grit_m, px);
		float lts = legible(earth_speck_m, px);
		float tread = wood_tread * flat_mix;


		float tg = 0.0;
		float tsp = 0.0;
		float tdamp = 0.0;
		if (wood_taken || (tread > 0.0 && lg > 0.0)) {
			tg = fbm2(uv / max(earth_grit_m, 0.005));
		}
		if (wood_taken || (tread > 0.0 && lts > 0.0)) {
			tsp = fbm2(uv / max(earth_speck_m, 0.004));
		}
		if (wood_taken || tread > 0.0) {
			tdamp = smoothstep(0.25, 0.75, fbm2(uv / max(earth_damp_m, 0.05)) * 0.5 + 0.5);
		}
		wc *= 1.0 + tg * earth_grit * 0.8 * lg * tread;
		wc *= mix(vec3(1.0), earth_damp_mul, earth_damp * 0.55 * tread
			* tdamp);
		wc = mix(wc, earth_stone_tint,
			earth_stone * 0.5 * tread * smoothstep(0.55, 0.82, tsp * 0.5 + 0.5)
			* lts);

		vec2 ws = vec2(gu - g0, gv - g0) * wood_bump * 0.018 * lw
			/ max(wood_grain_m, 0.004) * 0.5;


		ws += vec2(0.0, ck * wood_check * 0.10);
		slope += ws * is_wood;

		col = mix(col, wc, is_wood);
	}









	float is_revet = smoothstep(0.59, 0.62, kind) * (1.0 - smoothstep(0.66, 0.69, kind));



	float rv_w = k_rv * (1.0 - step(0.632, kind));
	float rv_s = k_rv * step(0.647, kind);
	if (is_revet > 0.001 && rv_w + rv_s > 0.5) {
		float hgt = w_pos.y - revet_floor;
		vec3 rc;
		if (rv_w > 0.5) {



			float lw = legible(0.035, px);
			float wcrs = hgt / 0.068;
			float wi = floor(wcrs);
			float wfr = fract(wcrs);
			float weave = sin((uv.x / 0.45 + wi * 0.5) * 6.2832);
			rc = col * revet_tone * (0.74 + 0.5 * hash12(vec2(wi * 3.1, floor(uv.x / 1.6))));
			rc *= 1.0 + 0.20 * weave * lw;
			float wgap = 1.0 - smoothstep(0.0, 0.2, wfr) * (1.0 - smoothstep(0.8, 1.0, wfr));
			rc *= 1.0 - 0.45 * wgap * lw;
			slope += vec2(0.0, (0.5 - wfr) * 0.9) * lw * is_revet;
		} else {


			float pa = uv.x / 0.82;
			float pf = fract(pa);
			rc = col * revet_tone * (0.84 + 0.32 * hash12(vec2(floor(pa), 9.1)));
			float lc = legible(0.038, px);
			float cw = uv.x * 6.2832 / 0.076;
			rc *= 1.0 + 0.10 * sin(cw) * lc;
			slope += vec2(cos(cw) * 0.35, 0.0) * lc * is_revet;
			rc *= 1.0 - 0.45 * (1.0 - smoothstep(0.0, 0.025, pf)) * legible(0.03, px);
			float rs = smoothstep(0.30, 0.78, fbm2(vec2(uv.x * 4.0, hgt * 0.6)) * 0.5 + 0.5);
			rc *= mix(vec3(1.0), vec3(1.30, 0.92, 0.66), rs * 0.65);
		}
		float gh = clamp((w_pos.y - wood_grime_floor) / max(wood_grime_h, 0.05), 0.0, 1.0);
		rc = mix(rc, wood_grime_tint, wood_grime * (1.0 - gh));
		col = mix(col, rc, is_revet);
	} else if (is_revet > 0.001) {
		float lr = legible(revet_board_h * 0.5, px);
		float hgt = w_pos.y - revet_floor;
		float course = hgt / max(revet_board_h, 0.05);
		float ci = floor(course);
		float cf = fract(course);
		float along = uv.x / max(revet_board_len, 0.1) + ci * 0.43;
		float ai = floor(along);
		float af = fract(along);
		float pt = hash12(vec2(ci * 7.13 + 1.7, ai * 3.31 + 5.3));
		vec3 rc = col * revet_tone * (0.66 + 0.68 * pt);
		float lrg = legible(wood_grain_m, px);
		float rg = 0.0;
		if (far_skip < 0.5 || lrg > 0.0) {
			rg = fbm2(vec2(uv.x / max(wood_stretch, 1.0), hgt) / max(wood_grain_m, 0.004));
		}
		rc *= 1.0 + rg * wood_grain * lrg;
		float gap_c = 1.0 - smoothstep(0.0, 0.07, cf) * (1.0 - smoothstep(0.93, 1.0, cf));
		float gap_a = 1.0 - smoothstep(0.0, 0.012, af) * (1.0 - smoothstep(0.988, 1.0, af));
		rc *= 1.0 - revet_gap * max(gap_c, gap_a) * lr;
		float gh = clamp((w_pos.y - wood_grime_floor) / max(wood_grime_h, 0.05), 0.0, 1.0);
		rc = mix(rc, wood_grime_tint, wood_grime * (1.0 - gh));
		float edge_lo = 1.0 - smoothstep(0.0, 0.16, cf);
		float edge_hi = smoothstep(0.84, 1.0, cf);
		slope += vec2(0.0, (edge_lo - edge_hi) * revet_bevel * 0.35) * lr * is_revet;
		col = mix(col, rc, is_revet);
	}


	if (is_bag > 0.001) {
		float lb = legible(bag_lump_m, px);
		float inv = 1.0 / max(bag_lump_m, 0.01);
		float e = bag_lump_m * 0.5;

		float g0 = 0.0;
		float gu = 0.0;
		float gv = 0.0;
		if (far_skip < 0.5 || lb > 0.0) {
			g0 = fbm2(uv * inv);
			gu = fbm2((uv + vec2(e, 0.0)) * inv);
			gv = fbm2((uv + vec2(0.0, e)) * inv);
		}

		vec3 bc = col * (1.0 + g0 * bag_lump * lb);
		bc = mix(bc, earth_dust_tint, bag_dust * up
			* smoothstep(0.20, 0.80, fbm2(uv * 1.4) * 0.5 + 0.5));

		slope += vec2(gu - g0, gv - g0) / e * bag_bump * 0.018 * lb * is_bag;
		col = mix(col, bc, is_bag);
	}







	if (snow_cover > 0.0) {
		float lie = smoothstep(snow_up_lo, snow_up_hi, up);
		float deep = smoothstep(-0.25, -0.75, w_pos.y);

		lie *= mix(1.0, mix(snow_floor, post_snow * (1.0 - 0.7 * trod), k_pf), deep);
		float lip = 1.0 - smoothstep(0.10, 0.28, w_pos.y);
		lie *= mix(1.0, snow_lip, lip * (1.0 - deep));


		lie *= mix(1.0, smoothstep(0.22, 0.70, pn), snow_patch);
		lie *= mix(1.0, smoothstep(0.40, 0.66, pn), k_pf);

		lie *= mix(1.0, snow_wood, is_wood);
		lie *= mix(1.0, snow_bag, is_bag);
		float s = clamp(lie * snow_cover, 0.0, 1.0);
		col = mix(col, snow_tint * mix(1.0, 0.74, k_pf), s);
		rgh = mix(rgh, 0.82, s);

		slope *= 1.0 - s * 0.75;
	}







	if (sand_cover > 0.0) {
		vec3 lw = vec3(0.2126, 0.7152, 0.0722);
		float dl = mix(dot(col, lw), dot(sand_tint, lw) * 0.62, sand_dig_lift);
		vec3 dug = sand_tint * (dl / max(dot(sand_tint, lw), 1e-4));
		col = mix(col, dug, sand_dig * sand_cover * (is_earth + is_bag * 0.5 * sand_bag));
		float lie = smoothstep(sand_up_lo, sand_up_hi, up);
		float deep = smoothstep(-0.25, -0.75, w_pos.y);
		lie *= mix(1.0, sand_floor, deep);

		lie *= 1.0 - 0.5 * trod;
		float pn = fbm2(w_pos.xz / max(sand_patch_m, 0.05)) * 0.5 + 0.5;
		lie *= mix(1.0, smoothstep(0.18, 0.66, pn), sand_patch);
		lie *= mix(1.0, sand_wood, is_wood);
		lie *= mix(1.0, sand_bag, is_bag);
		float s = clamp(lie * sand_cover, 0.0, 1.0);
		col = mix(col, sand_tint, s);
		rgh = mix(rgh, 0.93, s);

		slope *= 1.0 - s * 0.45;
	}




	{
		float b_flat;
		vec2 b_tilt;
		blood_ground(w_pos, up, snow_cover, col, rgh, b_flat, b_tilt);
		slope *= 1.0 - b_flat;
		slope -= b_tilt;
	}

	ALBEDO = max(col, vec3(0.0));
	NORMAL = normalize(w_nrm - (ax * slope.x + ay * slope.y));
	ROUGHNESS = clamp(rgh, 0.04, 1.0);
	SPECULAR = spec;
	METALLIC = 0.0;

	AO = 1.0 - pit_ao * mix(1.0, post_ao, k_pf) * smoothstep(pit_ao_top, pit_ao_floor, w_pos.y);
	AO_LIGHT_AFFECT = pit_ao_light;
}
