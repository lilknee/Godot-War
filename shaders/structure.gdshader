shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
















































#include "res://shaders/desert_noise.gdshaderinc"

uniform vec3 albedo : source_color = vec3(0.61, 0.59, 0.53);
uniform float rough : hint_range(0.0, 1.0) = 0.9;
uniform float metal : hint_range(0.0, 1.0) = 0.0;


uniform float grain_metres = 0.09;
uniform float grain : hint_range(0.0, 1.0) = 0.10;



uniform float bump : hint_range(0.0, 2.0) = 0.35;


uniform float blotch_metres = 2.6;
uniform float blotch : hint_range(0.0, 1.0) = 0.16;
uniform vec3 blotch_tint : source_color = vec3(0.55, 0.52, 0.47);


uniform float grime : hint_range(0.0, 1.0) = 0.35;


uniform float grime_height = 1.6;
uniform vec3 grime_tint : source_color = vec3(0.38, 0.34, 0.29);


uniform float dust : hint_range(0.0, 1.0) = 0.30;
uniform vec3 dust_tint : source_color = vec3(0.76, 0.66, 0.48);



























uniform float wash : hint_range(0.0, 1.0) = 0.0;


uniform float wash_width = 0.42;

uniform float wash_fall = 2.2;
uniform vec3 wash_tint : source_color = vec3(0.34, 0.31, 0.27);

group_uniforms snow;














uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.80, 0.83, 0.88);



uniform float snow_cling : hint_range(0.0, 1.0) = 0.55;
uniform float snow_rough : hint_range(0.0, 1.0) = 0.62;
group_uniforms;


uniform float rust : hint_range(0.0, 1.0) = 0.0;
uniform vec3 rust_tint : source_color = vec3(0.36, 0.19, 0.10);


uniform float rust_from = 1.2;













uniform float course_metres = 0.0;
uniform float course_ratio = 2.4;
uniform float course : hint_range(0.0, 1.0) = 0.5;



uniform float course_vert : hint_range(0.0, 1.0) = 1.0;



uniform float course_vary : hint_range(0.0, 1.0) = 0.10;


uniform float cavity : hint_range(0.0, 1.0) = 0.35;



















uniform float spill : hint_range(0.0, 1.0) = 0.0;
uniform vec3 spill_a = vec3(0.0);
uniform vec3 spill_b = vec3(0.0);
uniform float spill_reach = 7.0;
uniform float spill_track = 0.55;
uniform float spill_gauge = 2.4;
uniform vec3 spill_tint : source_color = vec3(0.37, 0.30, 0.21);
















uniform int deck_style = 0;
uniform float deck_half_w = 3.7;
uniform float deck_half = 13.0;
uniform float deck_span = 8.7;
uniform float deck_stone = 0.36;
uniform float deck_joint : hint_range(0.0, 1.0) = 0.80;
uniform float deck_vary : hint_range(0.0, 1.0) = 0.55;
uniform float deck_wear : hint_range(0.0, 1.0) = 0.65;
uniform float deck_gutter : hint_range(0.0, 1.0) = 0.85;
uniform float deck_stain : hint_range(0.0, 1.0) = 0.60;
uniform float deck_tilt : hint_range(0.0, 0.4) = 0.10;



uniform float deck_mud : hint_range(0.0, 1.0) = 0.55;
uniform vec3 deck_joint_tint : source_color = vec3(0.16, 0.13, 0.10);
uniform vec3 deck_moss_tint : source_color = vec3(0.20, 0.23, 0.10);
uniform vec3 deck_stain_tint : source_color = vec3(0.22, 0.20, 0.17);
uniform vec3 deck_tar_tint : source_color = vec3(0.07, 0.07, 0.07);







uniform float cope_metres = 0.0;
uniform float lichen : hint_range(0.0, 1.0) = 0.0;
uniform vec3 lichen_tint : source_color = vec3(0.52, 0.52, 0.34);

uniform float paint_glow : hint_range(0.0, 4.0) = 0.0;
uniform vec3 glow_tint : source_color = vec3(1.0, 1.0, 1.0);


uniform float glow_flicker = 0.0;

varying vec3 w_pos;
varying vec3 w_nrm;
varying vec2 m_uv;




float up_face(vec3 n) {
	return clamp(n.y, 0.0, 1.0);
}

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	m_uv = UV;
}

void fragment() {
	vec3 an = abs(w_nrm);



	vec2 uv;
	vec3 ax;
	vec3 ay;
	if (an.y >= an.x && an.y >= an.z) {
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

	float inv = 1.0 / max(grain_metres, 0.005);
	float e = grain_metres * 0.5;
	float g0 = fbm2(uv * inv);
	float gu = fbm2((uv + vec2(e, 0.0)) * inv);
	float gv = fbm2((uv + vec2(0.0, e)) * inv);










	vec3 wn = normalize(w_nrm - (ax * (gu - g0) + ay * (gv - g0)) / e * bump * 0.018);

	float bl = fbm2(uv / max(blotch_metres, 0.05)) * 0.5 + 0.5;
	float up = up_face(w_nrm);
	float down = clamp(-w_nrm.y, 0.0, 1.0);

	vec3 col = albedo * (1.0 + g0 * grain);
	col = mix(col, blotch_tint, blotch * smoothstep(0.35, 0.9, bl));





	float joint = 0.0;
	if (course_metres > 0.001) {
		float ch = uv.y / course_metres;
		float row = floor(ch);




		float cw = uv.x / (course_metres * course_ratio) + mod(row, 2.0) * 0.5;
		float jy = abs(fract(ch) - 0.5);
		float jx = abs(fract(cw) - 0.5);
		joint = max(smoothstep(0.42, 0.5, jy),
			smoothstep(0.44, 0.5, jx) * course_vert);
		joint *= 1.0 - smoothstep(0.35, 0.85, up_face(w_nrm));




		float unit = hash12(vec2(floor(cw) * 3.7, row * 11.3));
		col *= 1.0 + (unit - 0.5) * course_vary * 2.0;
		col *= 1.0 - joint * course * 0.45;
	}



	float low = 1.0 - smoothstep(0.0, max(grime_height, 0.05), w_pos.y);
	float dirt = grime * clamp(max(low * 0.85, down * 0.7) * (0.55 + 0.75 * bl), 0.0, 1.0);
	col = mix(col, grime_tint, dirt);



	if (wash > 0.001) {




		float across = an.x > an.z ? w_pos.z : w_pos.x;


		float band = floor(across / max(wash_width, 0.02));
		float seed = hash12(vec2(band * 5.7, 3.1));



		float top = 0.4 + seed * 2.4;
		float run = smoothstep(0.0, 0.35, top - w_pos.y)
			* (1.0 - smoothstep(0.0, max(wash_fall, 0.1),
				top - w_pos.y));



		float prof = smoothstep(0.5, 0.06, abs(fract(across
			/ max(wash_width, 0.02)) - 0.5));


		float wet = wash * run * prof * (1.0 - up) * (1.0 - down)
			* step(0.42, seed) * (0.6 + 0.5 * bl);
		col = mix(col, wash_tint, clamp(wet, 0.0, 1.0));
	}


	float cope_j = 0.0;
	if (cope_metres > 0.001) {
		float topf = smoothstep(0.6, 0.85, up);
		float cfu = m_uv.x / cope_metres;
		float cpx = fwidth(m_uv.x) + 1e-4;
		float cjd = (0.5 - abs(fract(cfu) - 0.5)) * cope_metres;
		float cjw = 0.018;
		float cjp = max(cjw, cpx * 0.8);
		cope_j = (1.0 - smoothstep(cjp * 0.5, cjp * 1.5, cjd)) * (cjw / cjp) * topf
			* (1.0 - smoothstep(cope_metres * 0.12, cope_metres * 0.35, cpx));
		col *= 1.0 + (hash12(vec2(floor(cfu) * 3.1, floor(m_uv.y * 1.7) + 9.0)) - 0.5)
			* 0.16 * topf;
		col = mix(col, grime_tint * 0.7, cope_j * 0.75);
	}
	if (lichen > 0.001) {

		float ln = fbm2(w_pos.xz * 2.6 + w_pos.y * 1.3 + vec2(4.4, 0.7)) * 0.5 + 0.5;
		float lf = smoothstep(0.58, 0.74, ln) * mix(0.35, 1.0, smoothstep(0.3, 0.8, up));
		col = mix(col, lichen_tint * (0.9 + 0.2 * bl), lf * lichen);
	}


	float deck_r = 0.0;
	float deck_o = 0.0;
	float deck_on = 0.0;
	if (deck_style > 0) {
		deck_on = 1.0;
		vec2 sa = spill_a.xz;
		vec2 sab = spill_b.xz - sa;
		float sl = max(length(sab), 0.01);
		vec2 su = sab / sl;
		vec2 sn = vec2(-su.y, su.x);
		vec2 sq = w_pos.xz - sa;

		float al = dot(sq, su) - sl * 0.5;
		float ac = dot(sq, sn);
		float top = smoothstep(0.5, 0.8, up);



		float pxm = max(fwidth(al), fwidth(ac)) + 1e-4;
		float edge_d = deck_half_w - abs(ac);
		vec3 su3 = vec3(su.x, 0.0, su.y);
		vec3 sn3 = vec3(sn.x, 0.0, sn.y);
		float big = fbm2(vec2(al, ac) * 0.31 + vec2(7.1, 3.3)) * 0.5 + 0.5;
		float mid_n = fbm2(vec2(al, ac) * 1.3 + vec2(1.7, 9.2)) * 0.5 + 0.5;


		float wl = abs(abs(ac) - spill_gauge * 0.5) + (mid_n - 0.5) * 0.25;
		float wheel = 1.0 - smoothstep(0.18, 0.62, wl);
		float drip = (1.0 - smoothstep(0.12, 0.50, abs(ac))) * smoothstep(0.42, 0.78, mid_n);


		float gut = 1.0 - smoothstep(0.04, 0.50 + 0.65 * big, edge_d);


		float runs = fbm2(vec2(al * 0.55, ac * 3.2) + vec2(2.3, 8.1)) * 0.5 + 0.5;
		float track = (1.0 - smoothstep(0.10, 0.48, wl)) * smoothstep(0.30, 0.62, runs)
			* mix(0.55, 1.0, smoothstep(0.0, max(deck_half, 1.0), abs(al)));
		if (deck_style == 1) {





			vec2 cs = vec2(max(deck_stone, 0.1), max(deck_stone, 0.1) * 0.86);
			vec2 cp = vec2(al, ac) / cs;
			vec2 ci = floor(cp);
			vec2 cf = cp - ci;
			float f1 = 8.0;
			float f2 = 8.0;
			vec2 near_o = vec2(0.0);
			vec2 near_id = ci;
			for (int y = -1; y <= 1; y++) {
				for (int x = -1; x <= 1; x++) {
					vec2 g = vec2(float(x), float(y));
					vec2 o = g + 0.5 + (hash22(ci + g + vec2(31.0, 7.0)) - 0.5) * 0.74 - cf;
					float d = length(o);
					if (d < f1) {
						f2 = f1;
						f1 = d;
						near_o = o;
						near_id = ci + g;
					} else if (d < f2) {
						f2 = d;
					}
				}
			}
			float h1 = hash12(near_id * vec2(1.7, 3.3) + vec2(5.0, 1.0));
			float h2 = hash12(near_id * vec2(2.9, 1.3) + vec2(11.0, 4.0));
			float h3 = hash12(near_id * vec2(0.7, 4.1) + vec2(2.0, 13.0));
			float pat = 1.0 - smoothstep(cs.y * 0.10, cs.y * 0.32, pxm);



			float gap = (f2 - f1) * 0.5 * cs.y;
			float jw = 0.030 + h2 * 0.035;
			float jwp = max(jw, pxm * 0.8);
			float jm = (1.0 - smoothstep(jwp * 0.4, jwp * 1.4, gap)) * (jw / jwp) * pat;


			vec2 dm = -near_o * cs;
			float rr = clamp(length(dm) / (cs.y * 0.5), 0.0, 1.0);
			wn = normalize(wn + (su3 * dm.x + sn3 * dm.y) * deck_tilt * 18.0
				* mix(0.55, 1.2, h3) * pat * top);

			col *= 1.0 + (h1 - 0.5) * deck_vary * 1.2 * pat;
			col = mix(col, col * vec3(1.08, 1.0, 0.88), (h2 - 0.4) * deck_vary * pat);

			float wear = wheel * deck_wear * (0.6 + 0.4 * h3);
			col = mix(col, col * 1.14 + vec3(0.012), wear * 0.55);
			deck_r -= wear * 0.26;


			float bury = smoothstep(0.55, 0.88, big * 0.60 + mid_n * 0.25 + rr * 0.25 * pat)
				* (1.0 - wear * 0.8);
			col = mix(col, mix(spill_tint * (0.92 + 0.25 * mid_n), col * 0.82, 0.3),
				bury * 0.65 * top);

			float gone = step(h3, 0.03) * pat * (1.0 - wheel * 0.6);

			float moss = clamp(gut * 1.4 + (1.0 - smoothstep(0.4, 1.5, edge_d)) * 0.45, 0.0, 1.0)
				* smoothstep(0.30, 0.68, mid_n);
			vec3 jt = mix(deck_joint_tint, deck_moss_tint, moss);
			col = mix(col, jt, clamp(jm * deck_joint + gone * 0.8, 0.0, 1.0) * top);


			col = mix(col, jt, deck_joint * 0.16 * (1.0 - pat) * top);
			deck_o += (jm * 0.30 + gone * 0.35 + rr * rr * 0.12 * pat) * top;
		} else {


			float as = al + deck_half;
			float span = max(deck_span, 1.0);
			float bay = span / max(round(span / 3.0), 1.0);
			float pat = 1.0 - smoothstep(0.10, 0.40, pxm);
			float ej = (0.5 - abs(fract(as / span) - 0.5)) * span;
			float ejw = 0.055;
			float ejp = max(ejw, pxm * 0.8);
			float em = (1.0 - smoothstep(ejp * 0.5, ejp * 1.5, ej)) * (ejw / ejp);

			float nose = (1.0 - smoothstep(0.0, max(0.028, pxm), abs(ej - 0.09))) * pat;
			float sj = min((0.5 - abs(fract(as / bay) - 0.5)) * bay, abs(ac));
			float sjw = 0.016;
			float sjp = max(sjw, pxm * 0.8);
			float sm = (1.0 - smoothstep(sjp * 0.5, sjp * 1.5, sj)) * (sjw / sjp) * pat;

			vec2 bid = vec2(floor(as / bay), step(0.0, ac));
			float b1 = hash12(bid * vec2(3.1, 7.7) + vec2(1.0, 2.0));
			float b2 = hash12(bid * vec2(5.3, 2.9) + vec2(8.0, 3.0));
			col *= 1.0 + (b1 - 0.5) * deck_vary * 0.9;
			wn = normalize(wn + (su3 * (b2 - 0.5) + sn3 * (b1 - 0.5)) * deck_tilt * 0.3 * top);

			vec2 bc = vec2((fract(as / bay) - 0.5) * bay, ac - (step(0.0, ac) - 0.5) * deck_half_w);
			vec2 pc = vec2((b1 - 0.5) * bay * 0.4, (b2 - 0.5) * deck_half_w * 0.5);
			vec2 ps = vec2(0.35 + 0.6 * b2, 0.3 + 0.7 * b1);
			vec2 pd = abs(bc - pc) - ps;
			float in_p = (1.0 - smoothstep(-pxm, pxm, max(pd.x, pd.y)))
				* step(b2 * 0.7 + b1 * 0.3, 0.30);
			vec3 ptint = b1 > 0.5 ? mix(deck_tar_tint, col, 0.45) : col * vec3(1.08, 1.09, 1.13);
			col = mix(col, ptint * (0.9 + 0.2 * mid_n), in_p * 0.80 * top);



			float cn = vnoise(vec2(al * 0.42, ac * 2.1) + vec2(b1 * 9.0, 3.0));
			float cz = clamp(smoothstep(0.52, 0.72, big) + wheel * 0.45, 0.0, 1.0);
			float cwid = 0.010 + fwidth(cn) * 1.2;
			float crack = (1.0 - smoothstep(0.0, cwid, abs(cn - 0.5))) * (0.010 / cwid)
				* cz * pat;
			float tn = vnoise(vec2(al * 0.23, ac * 0.9) + vec2(4.0, b2 * 7.0));
			float twid = 0.022 + fwidth(tn) * 1.2;
			float tar = (1.0 - smoothstep(0.0, twid, abs(tn - 0.5))) * (0.022 / twid)
				* smoothstep(0.45, 0.7, mid_n) * pat;

			float wear = wheel * deck_wear;
			col = mix(col, col * 1.10 + vec3(0.01), wear * 0.5);
			deck_r -= wear * 0.10;

			float drn = (1.0 - smoothstep(0.10, 0.10 + pxm, abs(fract(as / 4.4 + 0.25) - 0.5) * 4.4))
				* (1.0 - smoothstep(0.22, 0.22 + pxm, edge_d)) * pat;
			col = mix(col, deck_tar_tint * 1.4, clamp(em * deck_joint + drn * 0.9, 0.0, 1.0) * top);
			col = mix(col, col * 1.35 + vec3(0.03), nose * 0.45 * top);
			col = mix(col, deck_joint_tint, clamp(sm * deck_joint * 0.8 + crack * 0.75, 0.0, 1.0) * top);
			col = mix(col, deck_tar_tint, tar * 0.9 * top);
			deck_r += tar * -0.30 + in_p * 0.02;
			deck_o += (em * 0.35 + sm * 0.2 + crack * 0.25 + drn * 0.4) * top;
		}

		float stain = smoothstep(0.50, 0.84, big + (mid_n - 0.5) * 0.45) * deck_stain;
		col = mix(col, deck_stain_tint * (0.85 + 0.3 * mid_n), stain * 0.62 * top);
		col = mix(col, deck_stain_tint * 0.6, drip * deck_stain * 0.30 * top);
		col = mix(col, mix(spill_tint * (0.78 + 0.3 * runs), col * 0.7, 0.25),
			track * deck_mud * top);
		deck_r += track * deck_mud * 0.04;


		float gm = gut * deck_gutter * top;
		vec3 silt = mix(spill_tint * 0.92, deck_moss_tint, smoothstep(0.38, 0.78, mid_n) * 0.75);
		col = mix(col, silt, gm * (0.62 + 0.38 * big));
		deck_r += gm * 0.05;
		deck_o += gm * 0.12;
	}




	float drift = smoothstep(0.30, 0.85, fbm2(w_pos.xz * 0.42) * 0.5 + 0.5);
	float sand = dust * smoothstep(0.25, 0.8, up) * (0.35 + 0.65 * drift)
		* (1.0 - 0.7 * deck_on);
	col = mix(col, dust_tint, sand);

	float mud = 0.0;
	if (spill > 0.001) {
		vec2 sa = spill_a.xz;
		vec2 sab = spill_b.xz - sa;
		float sl = max(length(sab), 0.01);
		vec2 su = sab / sl;
		vec2 sq = w_pos.xz - sa;
		float along = dot(sq, su);
		float across = dot(sq, vec2(-su.y, su.x));
		float in_from = min(along, sl - along);

		float wob = fbm2(vec2(across * 0.42, in_from * 0.11) + vec2(3.7, 1.1)) * 0.5 + 0.5;
		float reach = spill_reach * (0.35 + 0.85 * wob);
		float tongue = 1.0 - smoothstep(reach * 0.55, reach, in_from);

		float lane = abs(abs(across) - spill_gauge * 0.5);
		float wheel = (1.0 - smoothstep(0.22, 0.55, lane))
			* (1.0 - smoothstep(0.0, sl * 0.5 * spill_track, in_from));
		float streak = fbm2(vec2(along * 0.85, across * 5.0) + vec2(9.1, 2.3)) * 0.5 + 0.5;
		mud = max(tongue, wheel * (0.35 + 0.65 * streak) * 0.85);

		mud *= 0.55 + 0.6 * smoothstep(0.2, 0.75, fbm2(w_pos.xz * 1.6) * 0.5 + 0.5);
		mud = clamp(mud * smoothstep(0.25, 0.8, up) * spill, 0.0, 1.0);
		col = mix(col, spill_tint * (0.86 + 0.28 * (g0 * 0.5 + 0.5)), mud);
	}



	float lying = 0.0;
	if (snow > 0.001) {
		lying = snow * smoothstep(snow_cling, snow_cling + 0.22, up)
			* (0.55 + 0.45 * drift);
		col = mix(col, snow_tint, lying);
	}





	float rusty = 0.0;
	if (rust > 0.001) {
		float streak = fbm2(vec2(uv.x * 7.0, w_pos.y * 0.30)) * 0.5 + 0.5;
		float src = smoothstep(0.42, 0.95, fbm2(uv * 0.55) * 0.5 + 0.5);
		float from = smoothstep(rust_from - 1.6, rust_from + 0.4, w_pos.y);
		rusty = clamp(streak * src * (0.35 + 0.85 * from) * 1.7 - 0.12, 0.0, 1.0) * rust;
		col = mix(col, rust_tint, rusty);
	}

	ALBEDO = col;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);




	ROUGHNESS = mix(clamp(rough + dirt * 0.25 + rusty * 0.3 + sand * 0.2
		+ joint * course * 0.2 + mud * 0.08 + deck_r, 0.0, 1.0), snow_rough, lying);
	METALLIC = metal * (1.0 - rusty * 0.8);









	AO = clamp(1.0 - cavity * smoothstep(0.0, -0.75, g0) - joint * course * 0.30
		- deck_o - cope_j * 0.25, 0.0, 1.0);
	AO_LIGHT_AFFECT = 0.45;
	if (paint_glow > 0.001) {
		float pulse = 1.0;
		if (glow_flicker > 0.001) {



			pulse = 0.86 + 0.14 * sin(TIME * glow_flicker * TAU)
				+ 0.10 * sin(TIME * glow_flicker * 2.7 + 1.3);
		}
		EMISSION = albedo * glow_tint * paint_glow * pulse;
	}
}
