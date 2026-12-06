
























uniform float canopy_on = 0.0;
uniform float canopy_macro_on = 0.0;


uniform float canopy_rank_on = 0.0;
uniform float canopy_rank_half = 260.0;
uniform vec2 canopy_rank_band = vec2(0.45, 0.60);


uniform float canopy_rank_height : hint_range(0.0, 3.0) = 1.1;


uniform float canopy_rank_shadow : hint_range(0.0, 1.0) = 0.55;
uniform float canopy_rank_relief : hint_range(0.0, 4.0) = 0.6;

global uniform vec3 canopy_sun;




uniform float canopy_flowers : hint_range(0.0, 1.0) = 0.7;
uniform float canopy_flower_cell : hint_range(0.3, 3.0) = 0.62;
uniform float canopy_flower_share : hint_range(0.0, 1.0) = 0.85;
uniform vec3 canopy_flower_white : source_color = vec3(0.93, 0.92, 0.86);
uniform vec3 canopy_flower_yellow : source_color = vec3(0.92, 0.80, 0.30);
uniform float canopy_macro_metres = 24.0;


uniform vec2 canopy_macro_blend = vec2(0.03, 0.065);





#ifndef GL_LEAN
uniform sampler2DArray canopy_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray canopy_normal : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;









uniform sampler2D canopy_rank : hint_default_black, filter_linear_mipmap, repeat_disable;
uniform sampler2DArray canopy_macro_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray canopy_macro_normal : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
#define CANOPY_ON canopy_on
#else
#define CANOPY_ON 0.0
#endif
uniform float canopy_metres = 6.0;



uniform float canopy_relief : hint_range(0.0, 4.0) = 1.0;

uniform float canopy_ao : hint_range(0.0, 1.0) = 0.85;





uniform float canopy_shade : hint_range(0.0, 1.0) = 0.55;









uniform vec3 canopy_lean_x = vec3(0.0);
uniform vec3 canopy_lean_y = vec3(0.0);
uniform vec3 canopy_far_lean_x = vec3(0.0);
uniform vec3 canopy_far_lean_y = vec3(0.0);



#include "res://shaders/grass_patch.gdshaderinc"

uniform float canopy_verge : hint_range(0.0, 16.0) = 4.5;

uniform float canopy_blend : hint_range(0.0, 1.0) = 0.35;
uniform float canopy_one : hint_range(0.0, 1.0) = 0.0;


uniform float canopy_edge : hint_range(0.0, 1.0) = 0.55;
uniform vec3 canopy_lush_tint : source_color = vec3(1.0);
uniform vec3 canopy_dry_tint : source_color = vec3(1.0);
uniform vec3 canopy_short_tint : source_color = vec3(1.0);



uniform float canopy_edge_sharp : hint_range(1.0, 6.0) = 2.6;






uniform float canopy_tussock : hint_range(0.0, 2.0) = 0.4;
uniform float canopy_tussock_size : hint_range(0.3, 3.0) = 1.3;
uniform float canopy_tussock_height : hint_range(0.0, 2.0) = 0.5;
uniform float canopy_tussock_gap : hint_range(0.0, 1.0) = 0.35;




uniform float canopy_tussock_patch : hint_range(0.0, 1.0) = 0.5;

uniform vec2 canopy_far = vec2(0.014, 0.06);

global uniform float canopy_turn;







global uniform vec2 canopy_slide;









uniform float canopy_wind : hint_range(0.0, 2.0) = 1.0;
uniform float canopy_wind_speed : hint_range(0.0, 20.0) = 5.5;

uniform vec2 canopy_wind_band = vec2(0.11, 0.035);
uniform float canopy_wind_sheen : hint_range(0.0, 1.0) = 0.45;


uniform float canopy_bend : hint_range(0.0, 1.0) = 0.5;
uniform float canopy_lean : hint_range(0.0, 3.0) = 1.8;
uniform float canopy_sway : hint_range(0.0, 1.0) = 0.25;






uniform float canopy_shock : hint_range(0.0, 2.0) = 1.0;




uniform float canopy_shock_sheen : hint_range(0.0, 1.0) = 0.45;
uniform float canopy_shock_lean : hint_range(0.0, 2.0) = 0.45;






















const float CANOPY_H_METRES = 1.2;

uniform float canopy_depth : hint_range(0.0, 1.5) = 0.8;

uniform float canopy_depth_grazed : hint_range(0.0, 1.0) = 0.7;

uniform float canopy_depth_men : hint_range(0.0, 1.0) = 0.12;
#ifdef CANOPY_SKIRT_ON
global uniform sampler2D men_mask;
global uniform float men_mask_on;
#endif
#define BLOOD_NO_CLOCK
global uniform float veh_clock;
global uniform mat4 tree_blast0;
global uniform mat4 tree_blast1;
global uniform mat4 tree_blast2;
global uniform float tree_blast_n;

global uniform mat4 tree_blast_c;
global uniform float tree_blast_live;
global uniform vec4 tree_blast_box;




vec3 canopy_tussocks(vec2 p, float s) {
	vec2 q = p / s;
	vec2 i = floor(q);
	vec2 f = fract(q);
	float best = 8.0;
	vec2 bv = vec2(0.0);
	float br = 0.45;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 h = hash22(i + g);
			vec2 o = g + 0.1 + 0.8 * h - f;
			float d = dot(o, o);
			if (d < best) {
				best = d;
				bv = o;
				br = 0.30 + 0.30 * fract(h.x * 7.13 + h.y * 3.71);
			}
		}
	}
	float d = sqrt(best);
	float t = clamp(1.0 - d / br, 0.0, 1.0);
	float hgt = t * t * (3.0 - 2.0 * t);
	float dh = 6.0 * t * (1.0 - t) / br;
	return vec3(hgt, bv / max(d, 1e-4) * dh / s);
}



float canopy_rank_at(vec2 wxz) {
#ifdef GL_LEAN
	return 0.0;
#else
	vec2 ru = (wxz + canopy_rank_half) / (canopy_rank_half * 2.0);
#ifdef FAR_GROUND




	ru = 1.0 - abs(mod(ru, 2.0) - 1.0);
#endif
	float n = texture(canopy_rank, ru).r;
	return smoothstep(canopy_rank_band.x, canopy_rank_band.y, n);
#endif
}





void canopy_fetch(bool macro, vec2 cuv, vec2 dx, vec2 dy, float layer, out vec4 a,
		out vec4 n) {
#ifdef GL_LEAN
	a = vec4(0.0);
	n = vec4(0.5, 0.5, 1.0, 1.0);
#else
	if (macro) {
		a = textureGrad(canopy_macro_albedo, vec3(cuv, layer), dx, dy);
		n = textureGrad(canopy_macro_normal, vec3(cuv, layer), dx, dy);
	} else {
		a = textureGrad(canopy_albedo, vec3(cuv, layer), dx, dy);
		n = textureGrad(canopy_normal, vec3(cuv, layer), dx, dy);
	}
#endif
}





void canopy_scale(bool macro, vec2 cuv, vec2 dx, vec2 dy, float wl, float wd, float ws,
		out vec3 alb, out vec4 n, out float h, out float es) {


	if (canopy_one > 0.0) {
		vec4 a1;


		float fp = max(length(dx), length(dy)) * 0.72;
		canopy_fetch(macro, cuv, vec2(fp, 0.0), vec2(0.0, fp), 0.0, a1, n);
		n.rg -= (macro ? vec2(canopy_far_lean_x.x, canopy_far_lean_y.x) : vec2(canopy_lean_x.x, canopy_lean_y.x)) * 0.5;
		h = a1.a;
		es = 0.0;
		alb = a1.rgb * mix(canopy_lush_tint, canopy_dry_tint, wd / max(wl + wd + ws, 1e-3));
		return;
	}
	vec4 a_l = vec4(0.0), n_l = vec4(0.5, 0.5, 1.0, 1.0);
	vec4 a_d = vec4(0.0), n_d = vec4(0.5, 0.5, 1.0, 1.0);
	vec4 a_s = vec4(0.0), n_s = vec4(0.5, 0.5, 1.0, 1.0);

	if (wl > 0.01) canopy_fetch(macro, cuv, dx, dy, 0.0, a_l, n_l);
	if (wd > 0.01) canopy_fetch(macro, cuv + vec2(0.37, 0.61), dx, dy, 1.0, a_d, n_d);
	if (ws > 0.01) canopy_fetch(macro, cuv + vec2(0.71, 0.19), dx, dy, 2.0, a_s, n_s);

	vec3 lx = macro ? canopy_far_lean_x : canopy_lean_x;
	vec3 ly = macro ? canopy_far_lean_y : canopy_lean_y;
	n_l.rg -= vec2(lx.x, ly.x) * 0.5;
	n_d.rg -= vec2(lx.y, ly.y) * 0.5;
	n_s.rg -= vec2(lx.z, ly.z) * 0.5;
	float sl = wl + a_l.a * canopy_blend * step(0.01, wl);
	float sd = wd + a_d.a * canopy_blend * step(0.01, wd);
	float ss = ws + a_s.a * canopy_blend * step(0.01, ws);
	float top = max(sl, max(sd, ss)) - 0.18;
	float el = max(sl - top, 0.0) * step(0.01, wl);
	float ed = max(sd - top, 0.0) * step(0.01, wd);
	es = max(ss - top, 0.0) * step(0.01, ws);
	float et = max(el + ed + es, 1e-4);
	el /= et;
	ed /= et;
	es /= et;
	n = n_l * el + n_d * ed + n_s * es;
	h = a_l.a * el + a_d.a * ed + a_s.a * es;
	alb = a_l.rgb * canopy_lush_tint * el + a_d.rgb * canopy_dry_tint * ed
			+ a_s.rgb * canopy_short_tint * es;
}




void canopy_sample(vec2 pw, vec2 wxz, float edge_d, float t, inout float cover,
		out vec3 alb, out vec2 grad, out float ao, out float height) {
	float ct = cos(canopy_turn);
	float cs = sin(canopy_turn);



	vec2 bend = vec2(0.0);
	vec2 shove = vec2(0.0);
	vec2 lean = vec2(0.0);
	float sheen = 0.0;
	if (canopy_wind > 0.0 && wind_amount > 0.0) {
		vec2 w = wind_axis();
		float along = dot(wxz, w);
		float across = dot(wxz, vec2(-w.y, w.x));
		float g = fbm2(vec2((along - canopy_wind_speed * t) * canopy_wind_band.x,
				across * canopy_wind_band.y)) * 0.5 + 0.5;

		g = smoothstep(0.32, 0.78, g) * (0.55 + 0.45 * wind_gust_at(wxz, t));
		float b = canopy_wind * wind_amount * (0.2 + 0.8 * g);
		bend += w * (b * canopy_bend);




		float dg = g - 0.25;
		lean += w * (canopy_wind * wind_amount * 0.8 * dg * canopy_bend);
		sheen += dg * canopy_wind_sheen * wind_amount;





		float ph = vnoise(wxz * 1.4 + vec2(5.3, -2.1)) * 18.0;
		float fl = sin(t * (5.4 + 1.6 * fract(ph)) + ph)
				* canopy_wind * wind_amount * (0.05 + 0.10 * g);
		lean += w * fl;
		sheen += fl * 0.25;
	}
	if (canopy_shock > 0.0 && veh_clock < tree_blast_live
			&& wxz.x > tree_blast_box.x && wxz.y > tree_blast_box.y
			&& wxz.x < tree_blast_box.z && wxz.y < tree_blast_box.w) {
		int n = min(int(tree_blast_n + 0.5), 12);
		for (int i = 0; i < n; i++) {
			vec4 sl = i < 4 ? tree_blast0[i] : (i < 8 ? tree_blast1[i - 4] : tree_blast2[i - 8]);
			vec2 d = wxz - sl.xy;
			float dist = length(d);
			if (dist >= sl.w) {
				continue;
			}

			float slow = tree_blast_c[i / 4][i - (i / 4) * 4];
			float ta = veh_clock - sl.z - dist * (slow > 0.0 ? slow : 1.0 / 340.0);
			if (ta <= 0.0 || ta > 3.5) {
				continue;
			}
			float q = 1.0 - dist / max(sl.w, 0.01);



			float ring = exp(-7.0 * ta)
					+ 0.45 * exp(-1.9 * ta) * cos(ta * 6.8 + fract(sl.z * 7.31) * 0.8)
					* smoothstep(0.0, 0.12, ta);
			float amp = q * sqrt(q) * ring * (1.0 - smoothstep(2.5, 3.5, ta));
			vec2 u = dist > 0.01 ? d / dist : vec2(1.0, 0.0);
			shove += u * (amp * canopy_shock * 0.6);
			sheen += max(amp, 0.0) * canopy_shock * canopy_shock_sheen;
		}
	}

	vec2 bend_pw = vec2(bend.x, -bend.y);
	vec2 shove_pw = vec2(shove.x, -shove.y);
	vec2 pv = pw - (bend_pw + shove_pw) * canopy_sway;
	vec2 cuv = (vec2(ct * pv.x + cs * pv.y, -cs * pv.x + ct * pv.y) + canopy_slide) / canopy_metres;
	vec2 cdx = dFdx(cuv);
	vec2 cdy = dFdy(cuv);


	float fp = max(length(dFdx(wxz)), length(dFdy(wxz)));



	vec2 patch_w = canopy_patch(wxz);
	float w_dry = patch_w.x;
	float w_short = patch_w.y;




	float rank_h = 1.0;
	if (canopy_rank_on > 0.0) {
		rank_h = canopy_rank_at(wxz);
	}

	w_short = max(w_short, (1.0 - smoothstep(0.0, canopy_verge, edge_d)) * 0.85);

	float wl = (1.0 - w_dry) * (1.0 - w_short);
	float wd = w_dry * (1.0 - w_short);
	float ws = w_short;


	float mw = canopy_macro_on * smoothstep(canopy_macro_blend.x, canopy_macro_blend.y, fp);
	vec3 alb_n = vec3(0.0), alb_m = vec3(0.0);
	vec4 n_n = vec4(0.5, 0.5, 1.0, 1.0), n_m = vec4(0.5, 0.5, 1.0, 1.0);
	float h_n = 0.0, h_m = 0.0, es_n = 0.0, es_m = 0.0;
	if (mw < 0.999) {
		canopy_scale(false, cuv, cdx, cdy, wl, wd, ws, alb_n, n_n, h_n, es_n);
	}
	if (mw > 0.001) {
		vec2 muv = cuv * (canopy_metres / canopy_macro_metres) + vec2(0.13, 0.47);
		canopy_scale(true, muv, cdx * (canopy_metres / canopy_macro_metres),
				cdy * (canopy_metres / canopy_macro_metres), wl, wd, ws, alb_m, n_m, h_m, es_m);
	}
	alb = mix(alb_n, alb_m, mw);
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY


	if (canopy_aerial_on > 0.0) {
		vec3 at = canopy_aerial_at(wxz).rgb * 2.0;
		alb *= mix(vec3(1.0), at, canopy_aerial_on * mix(canopy_aerial_near, canopy_aerial_far, smoothstep(0.03, 0.14, fp)));
	}
#endif
	vec4 n = mix(n_n, n_m, mw);
	height = mix(h_n, h_m, mw);
	float es = mix(es_n, es_m, mw);


	float grazed = (canopy_rank_on > 0.0) ? 1.0 - rank_h : 0.0;
	alb *= 1.0 - canopy_shade * mix(1.0, 0.72, grazed) * (1.0 - n.a);
	ao = mix(1.0, n.b, canopy_ao * mix(1.0, 0.78, grazed));



	float luma = dot(alb, vec3(0.3, 0.59, 0.11));
	alb = mix(alb, vec3(luma) * vec3(1.10, 1.0, 0.72), 0.32 * grazed);

	vec2 nxy = n.rg * 2.0 - 1.0;
	nxy = vec2(ct * nxy.x - cs * nxy.y, cs * nxy.x + ct * nxy.y);
	float nz = sqrt(max(1.0 - dot(nxy, nxy), 0.09));
	grad = nxy / nz * canopy_relief * mix(1.0, 0.7, grazed);


	grad += vec2(lean.x, -lean.y) * canopy_lean + shove_pw * canopy_shock_lean;
	alb *= 1.0 + sheen;



	float far = smoothstep(canopy_far.x, canopy_far.y, fp)
			* (1.0 - smoothstep(canopy_tussock_size * 0.35, canopy_tussock_size * 1.3, fp));
	float clump = smoothstep(1.0 - canopy_tussock_patch - 0.12,
			1.0 - canopy_tussock_patch + 0.18, vnoise(wxz * 0.15 + vec2(9.1, 2.3)));
	float tus_amt = canopy_tussock * far * (1.0 - 0.75 * es) * clump * (1.0 - mw);
	if (tus_amt > 0.001) {
		vec3 tu = canopy_tussocks(pw, canopy_tussock_size);

		grad -= tu.yz * canopy_tussock_height * tus_amt;
		float gap = 1.0 - tu.x;
		alb *= 1.0 - canopy_tussock_gap * gap * tus_amt * 0.6;
		alb *= 1.0 + 0.10 * tu.x * tus_amt;
		ao *= 1.0 - canopy_tussock_gap * gap * tus_amt * 0.5;
		height = mix(height, max(height, tu.x * 0.5), tus_amt);
	}





	if (canopy_rank_on > 0.0) {
		float hh = canopy_rank_height;
		float e = 0.9;
		float rx = canopy_rank_at(wxz + vec2(e, 0.0));
		float rz = canopy_rank_at(wxz + vec2(0.0, e));
		vec2 dh = vec2(rx - rank_h, rz - rank_h) * (hh / e);
		grad -= vec2(dh.x, -dh.y) * canopy_rank_relief;
		vec2 sxz = canopy_sun.xz;
		float sl = length(sxz);
		if (sl > 0.05 && canopy_sun.y > 0.05) {
			vec2 toward = sxz / sl;
			float rise = canopy_sun.y / sl;
			float here = rank_h * hh;
			float shade = 0.0;
			for (int i = 1; i <= 3; i++) {
				float d = float(i) * 0.85;
				float there = canopy_rank_at(wxz + toward * d) * hh;
				shade = max(shade, smoothstep(0.0, 0.25, there - here - d * rise));
			}
			alb *= 1.0 - canopy_rank_shadow * shade;
			ao *= 1.0 - 0.3 * shade;
		}
	}



	if (canopy_flowers > 0.0) {
		float patch = smoothstep(0.40, 0.68, vnoise(wxz * 0.065 + vec2(31.1, 7.7)));
		float fm = patch * (0.55 + 0.45 * grazed) * (1.0 - es);
		if (fm > 0.01) {
			vec2 q = wxz / canopy_flower_cell;
			vec2 ci = floor(q);
			vec2 h = hash22(ci + vec2(3.7, 11.9));
			if (h.x < canopy_flower_share * fm) {
				vec2 cpos = 0.2 + 0.6 * hash22(ci + vec2(17.3, 5.1));
				float d = length((fract(q) - cpos) * canopy_flower_cell);



				float r = 0.06 + 0.05 * h.y;
				float rp = max(r, fp * 0.75);
				float cov = (1.0 - smoothstep(rp * 0.55, rp, d)) * (r * r) / (rp * rp);
				vec3 fc = h.y > 0.85 ? canopy_flower_yellow : canopy_flower_white;
				alb = mix(alb, fc, cov * canopy_flowers);
			}
		}
	}




	float lip = (vnoise(wxz * 0.9 + vec2(-2.7, 5.1)) - 0.5) * 0.5;
	cover = clamp((cover - 0.5) * canopy_edge_sharp + 0.5
			+ ((height - 0.22) * 2.0 + lip) * canopy_edge
			* (1.0 - abs(cover * 2.0 - 1.0)), 0.0, 1.0);
}


#ifdef CANOPY_SKIRT_ON






float canopy_lift(vec2 wxz, float h, float cover, vec2 screen_uv) {
	float rank = canopy_rank_on > 0.0 ? canopy_rank_at(wxz) : 1.0;
	float m = h * CANOPY_H_METRES * canopy_depth * mix(canopy_depth_grazed, 1.0, rank)
			* clamp(cover, 0.0, 1.0);
	if (men_mask_on > 0.0) {
		float men = texture(men_mask, screen_uv).g;
		m = mix(m, min(m, canopy_depth_men), smoothstep(0.0, 0.4, men));
	}
	return m;
}













float canopy_skirt_bound(vec2 pw, vec2 patch) {
	vec2 wxz = vec2(pw.x, -pw.y);
	float fp = max(length(dFdx(wxz)), length(dFdy(wxz)));
	if (fp >= canopy_far.x
			|| canopy_macro_on * smoothstep(canopy_macro_blend.x, canopy_macro_blend.y, fp) > 0.001) {
		return 2.0;
	}
	float ct = cos(canopy_turn);
	float cs = sin(canopy_turn);
	vec2 cuv = (vec2(ct * pw.x + cs * pw.y, -cs * pw.x + ct * pw.y) + canopy_slide) / canopy_metres;
	vec2 dx = dFdx(cuv);
	vec2 dy = dFdy(cuv);


	float h = textureGrad(canopy_albedo, vec3(cuv + vec2(0.71, 0.19), 2.0), dx, dy).a;
	if ((1.0 - patch.x) * (1.0 - patch.y) > 0.005) {
		h = max(h, textureGrad(canopy_albedo, vec3(cuv, 0.0), dx, dy).a);
	}
	if (patch.x * (1.0 - patch.y) > 0.005) {
		h = max(h, textureGrad(canopy_albedo, vec3(cuv + vec2(0.37, 0.61), 1.0), dx, dy).a);
	}
	return h * CANOPY_H_METRES * canopy_depth + 0.05;
}
#endif
