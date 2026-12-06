



#include "res://shaders/desert_noise.gdshaderinc"











uniform vec3 render_a : source_color = vec3(0.74, 0.65, 0.52);
uniform vec3 render_b : source_color = vec3(0.68, 0.58, 0.46);
uniform vec3 earth : source_color = vec3(0.58, 0.49, 0.38);

uniform vec3 sand : source_color = vec3(0.86, 0.74, 0.56);



uniform float render_loss : hint_range(0.0, 1.0) = 0.70;

uniform float splash : hint_range(0.0, 1.0) = 0.30;
uniform float splash_h = 0.42;

uniform float streaks : hint_range(0.0, 1.0) = 0.40;
uniform float streak_dark : hint_range(0.0, 0.6) = 0.14;


uniform float macro_tone : hint_range(0.0, 0.5) = 0.0;

uniform float top_sand : hint_range(0.0, 1.0) = 0.26;
uniform float foot_sand : hint_range(0.0, 1.0) = 0.35;

uniform float grain : hint_range(0.0, 1.0) = 0.10;





uniform sampler2D plate : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 plate_mean : source_color = vec3(0.661, 0.55, 0.439);
uniform float plate_metres = 1.6;


uniform float plate_grain : hint_range(0.0, 2.0) = 0.35;
uniform float bump : hint_range(0.0, 3.0) = 0.0;









uniform float course_h = 0.28;
uniform float brick_l = 0.52;
uniform float joint_w = 0.05;
uniform float joint_dark : hint_range(0.0, 1.0) = 0.40;
uniform float joint_depth = 0.014;
uniform float brick_vary : hint_range(0.0, 0.5) = 0.22;


uniform float brick_pillow = 0.012;



uniform float shade_ao : hint_range(0.0, 1.0) = 0.62;
uniform float joint_ao : hint_range(0.0, 1.0) = 0.35;





uniform float brick_lean : hint_range(0.0, 0.6) = 0.0;
uniform float brick_shade : hint_range(0.0, 0.4) = 0.0;
uniform float brick_gone : hint_range(0.0, 0.3) = 0.0;
uniform float render_lump : hint_range(0.0, 0.4) = 0.0;

uniform float cope_bed : hint_range(0.0, 1.0) = 0.0;
uniform vec3 brick_col : source_color = vec3(0.72, 0.62, 0.49);

uniform float snow_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_col : source_color = vec3(0.93, 0.95, 0.99);





uniform sampler2D destr_map : hint_default_black, filter_nearest, repeat_disable;
uniform float destr_half = 21.0;
uniform float destr_active = 0.0;
uniform float destr_core = 1.0;
uniform float destr_breach_at = 0.55;
uniform float destr_rollover = 3600.0;
uniform float destr_wander = 0.55;
#include "res://shaders/destr_field.gdshaderinc"
uniform float slump_time = 0.55;

uniform float heap_h = 0.42;
uniform float heap_spread = 0.75;



instance uniform float base_y = 0.0;

varying vec3 v_world;
varying float v_slump;
varying float v_part;



float legible(float metres, float px) {
	return 1.0 - smoothstep(metres * 0.55, metres * 2.4, px);
}



vec2 destr_uv(vec3 p) {
	float span = destr_half * 2.0;
	float cell = destr_cell_m();
	float amp = min(0.85 * cell, destr_wander);
	vec2 q = p.xz * 0.9 + vec2(p.y * 0.7, -p.y * 0.45);
	vec2 i = floor(q);
	vec2 f = fract(q);
	f = f * f * (3.0 - 2.0 * f);
	vec2 j = mix(mix(hash22(i), hash22(i + vec2(1.0, 0.0)), f.x),
			mix(hash22(i + vec2(0.0, 1.0)), hash22(i + vec2(1.0, 1.0)), f.x), f.y);
	return (p.xz + (j - 0.5) * (2.0 * amp)) / span + 0.5;
}

float destr_age(float stamped, float now) {
	float age = now - stamped;
	return age + ((age < -0.5 * destr_rollover) ? destr_rollover : 0.0);
}

void vertex() {
	v_slump = 0.0;
	v_part = UV2.x;
#ifndef MUD_CUT
	if (destr_active > 0.5) {


		vec3 foot = vec3(VERTEX.x, 0.0, VERTEX.z);
		vec4 d = destr_read(destr_uv(foot));
		if (d.g > destr_breach_at) {
			float age = destr_age(d.r, TIME);
			float k = clamp(age / slump_time, 0.0, 1.0);
			k = k * k * (3.0 - 2.0 * k);


			float lump = vnoise(VERTEX.xz * 1.9) * 0.6 + vnoise(VERTEX.xz * 5.3) * 0.4;
			float h = heap_h * (0.45 + 0.75 * lump) * clamp(d.g * 1.3, 0.0, 1.0);
			float was = VERTEX.y - base_y;
			float y = min(was, h * (0.55 + 0.45 * clamp(was / 2.4, 0.0, 1.0)));
			VERTEX.y = base_y + mix(was, y, k);

			vec2 out_dir = NORMAL.xz;
			if (length(out_dir) < 0.2) {
				out_dir = normalize(hash22(floor(VERTEX.xz * 3.0)) - 0.5);
			}
			VERTEX.xz += normalize(out_dir) * k * heap_spread
				* (0.25 + 0.75 * clamp(was / 2.4, 0.0, 1.0)) * (0.6 + 0.4 * lump);
			NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), k * 0.75));
			v_slump = k;
		}
	}
#endif
	v_world = VERTEX;
}



vec3 bump_normal(vec3 n, vec3 pos, float hgt, float amount) {
	vec3 dpdx = dFdx(pos);
	vec3 dpdy = dFdy(pos);
	float dhx = dFdx(hgt);
	float dhy = dFdy(hgt);
	vec3 r1 = cross(dpdy, n);
	vec3 r2 = cross(n, dpdx);
	float det = dot(dpdx, r1);
	vec3 grad = sign(det) * (dhx * r1 + dhy * r2);
	return normalize(abs(det) * n - grad * amount);
}

void fragment() {
	vec3 wp = v_world;
	float along = UV.x;
	float up = UV.y;
	float part = v_part;
#ifdef MUD_CUT





	bool cut_stump = false;
	if (destr_active > 0.5 && v_part < 2.5) {
		vec4 dcut = destr_read(destr_uv(wp));
		if (dcut.g > destr_breach_at && destr_age(dcut.r, TIME) >= 0.0) {
			float stump = heap_h * (0.35 + 0.8 * (vnoise(wp.xz * 2.3) * 0.6 + vnoise(wp.xz * 6.1) * 0.4));
			if (wp.y - base_y > stump) {
				discard;
			}
			cut_stump = true;
		}
	}




#ifndef MUD_SHADOW
	if (!FRONT_FACING) {
		bool near_cut = false;
		if (destr_active > 0.5) {
			for (int k = 0; k < 5; k++) {
				vec3 o = (k == 1) ? vec3(0.6, 0.0, 0.0) : ((k == 2) ? vec3(-0.6, 0.0, 0.0)
					: ((k == 3) ? vec3(0.0, 0.0, 0.6) : ((k == 4) ? vec3(0.0, 0.0, -0.6) : vec3(0.0))));
				if (destr_read(destr_uv(wp + o)).g > destr_breach_at) {
					near_cut = true;
				}
			}
		}
		if (!near_cut) {
			discard;
		}
	}
#endif
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
		ALBEDO = earth * 0.42 * (0.85 + 0.3 * vnoise(wp.xz * 3.1 + wp.y * 2.0));
		ROUGHNESS = 1.0;
		SPECULAR = 0.1;
		AO = 0.45;
		AO_LIGHT_AFFECT = 0.6;
	} else {
#endif

	bool coping = part > 0.5 && part < 1.5;
	bool mound = part > 2.5;
	float h01 = COLOR.a * 1.2;
	vec3 wn = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;




	vec2 puv = (abs(wn.y) > 0.6) ? wp.xz
		: ((abs(wn.x) > abs(wn.z)) ? wp.zy : wp.xy);
	vec3 pl = texture(plate, puv / plate_metres + COLOR.g * 3.7).rgb;
	vec3 grain_mul = mix(vec3(1.0), pl / max(plate_mean, vec3(0.05)), plate_grain);


	float blot = fbm2(vec2(along * 0.18, up * 0.30) + COLOR.g * 17.0) * 0.5 + 0.5;
	vec3 col = mix(render_a, render_b, clamp(COLOR.r * 0.8 + (blot - 0.5) * 0.6, 0.0, 1.0));
	col *= mix(vec3(1.0), pl / max(plate_mean, vec3(0.05)), 0.8);
	col *= 0.9 + 0.2 * (fbm2(vec2(along, up) * 2.3 + COLOR.g * 7.0) * 0.5 + 0.5);




	float px = max(fwidth(along), fwidth(up));
	float lg = legible(course_h * 0.5, px);
	float yc = up + (vnoise(vec2(along * 0.7, 2.1)) - 0.5) * 0.06;
	float row = floor(yc / course_h);

	float ch = course_h;
	float cy = fract(yc / course_h) * ch;
	float bl = brick_l * (0.62 + 0.76 * hash12(vec2(row, 7.9) + COLOR.g * 5.0));
	float bx = along / bl + hash12(vec2(row, 3.7) + COLOR.g * 11.0);
	float cix = floor(bx);

	float fx = fract(bx);
	float split = 0.35 + 0.3 * hash12(vec2(cix, row) + 4.4);
	bool second = hash12(vec2(cix, row) + 8.8) < 0.45 && fx > split;
	float sx = second ? (fx - split) / (1.0 - split) : (hash12(vec2(cix, row) + 8.8) < 0.45 ? fx / split : fx);
	float slen = bl * (second ? (1.0 - split) : (hash12(vec2(cix, row) + 8.8) < 0.45 ? split : 1.0));
	cix += second ? 0.5 : 0.0;
	vec2 fr = vec2(sx * slen, cy);
	vec2 dm = min(fr, vec2(slen, ch) - fr);
	float edge_d = min(dm.x, dm.y);
	float aa = max(px, 0.001);
	float jl = 1.0 - smoothstep(joint_w * 0.5 - aa, joint_w * 0.5 + aa, edge_d);
	float cover = clamp(joint_w / course_h + joint_w / bl, 0.0, 1.0);
	float joint = mix(cover, jl, lg);
	float pillow = smoothstep(joint_w * 0.5, joint_w * 0.5 + 0.06, edge_d);
	float bh = hash12(vec2(cix, row) + COLOR.g * 13.0);
	float lg_tone = legible(course_h * 0.22, px);
	float tone = (bh - 0.5) * 2.0 * brick_vary * lg_tone;


	vec3 brick = brick_col * (1.0 + tone);


	float kind_h = hash12(vec2(cix, row) + 21.7);
	brick = mix(brick, vec3(dot(brick, vec3(0.33))) * vec3(0.98, 0.93, 0.86),
		step(kind_h, 0.12) * 0.40 * lg);
	brick *= mix(vec3(1.0), vec3(1.06, 0.93, 0.85), step(0.84, kind_h) * lg);

	brick *= 1.0 - (1.0 - pillow) * 0.06 * lg;

	brick *= 1.0 + (cy / ch - 0.5) * 2.0 * brick_shade * pillow * lg_tone;
	float worn = step(hash12(vec2(cix, row) + 61.1), brick_gone) * lg;
	brick *= 1.0 - worn * 0.24;
	brick *= 1.0 - joint * joint_dark;







	float patch_n = fbm2(vec2(along * 0.28, up * 0.42) + vec2(COLOR.g * 31.0, 3.0)) * 0.5 + 0.5;
	float bare = smoothstep(0.62 - render_loss * 0.5, 0.70 - render_loss * 0.5, patch_n);
	if (coping || mound) {
		bare = 0.0;
	}
	col = mix(col, brick, bare);


	float run = vnoise(vec2(along * 1.1, up * 0.12 + COLOR.g * 5.0));
	float streak = smoothstep(0.6, 0.92, run) * streaks * smoothstep(0.2, 0.95, h01);
	col *= 1.0 - streak * streak_dark * (1.0 - step(0.5, part));
	col *= 1.0 + macro_tone * (vnoise(vec2(along * 0.045, COLOR.g * 9.0 + up * 0.06)) - 0.5) * 2.0;


	float band = splash_h * (0.75 + 0.5 * vnoise(vec2(along * 0.9, 4.0)));
	float wet = (1.0 - smoothstep(band * 0.5, band, up)) * splash;
	col = mix(col, col * vec3(0.80, 0.76, 0.71), wet);





	vec2 sf = vec2(along, up * 1.4);
	float lumps = vnoise(sf * 3.3) * 0.6 + vnoise(sf * 9.1 + vec2(7.7, 1.3)) * 0.4;
	if (mound) {
		vec3 rubble = mix(earth, brick_col, smoothstep(0.45, 0.8, lumps));

		vec2 cell = floor(sf / 0.22);
		vec2 cf = fract(sf / 0.22) - 0.5;
		float frag = step(hash12(cell + 3.3), 0.33)
			* (1.0 - smoothstep(0.16, 0.24, max(abs(cf.x), abs(cf.y))));
		rubble = mix(rubble, brick_col * (0.85 + 0.3 * hash12(cell)), frag * 0.8
			* legible(0.22, max(fwidth(sf.x), fwidth(sf.y))));
		col = mix(rubble, sand, 0.18 * smoothstep(0.3, 0.8, wn.y)) * grain_mul
			* (0.86 + 0.24 * lumps);
	}


	float foot = (1.0 - smoothstep(0.0, 0.34, up)) * foot_sand
		* (0.55 + 0.45 * vnoise(wp.xz * 0.8));
	col = mix(col, sand * grain_mul, foot);
	if (coping) {
		float lie = top_sand * (0.6 + 0.4 * vnoise(wp.xz * 1.4)) * (1.0 - cope_bed * 0.8);
		col = mix(col * mix(1.03, 0.78, cope_bed), sand * grain_mul, lie);
	}



	vec3 heap_col = mix(earth, sand, 0.35) * grain_mul * (0.85 + 0.25 * vnoise(wp.xz * 3.0));
	if (cope_bed > 0.0 && v_slump > 0.01) {
		vec2 hf = wp.xz * 4.2;
		vec2 hcell = floor(hf);
		float hfrag = step(hash12(hcell + 5.1), 0.42)
			* (1.0 - smoothstep(0.28, 0.46, length(fract(hf) - 0.5)));
		float hlump = vnoise(wp.xz * 2.6) * 0.6 + vnoise(wp.xz * 7.3) * 0.4;
		vec3 bits = mix(earth * 0.78, brick_col * (0.8 + 0.3 * hash12(hcell)), hfrag
			* legible(0.24, max(fwidth(hf.x), fwidth(hf.y)) / 4.2));
		heap_col = mix(heap_col, bits * grain_mul * (0.72 + 0.32 * hlump), cope_bed);
	}
	col = mix(col, heap_col, v_slump);


	if (snow_amount > 0.0) {
		float lay = smoothstep(0.45, 0.8, wn.y) * snow_amount;
		lay *= 0.75 + 0.25 * vnoise(wp.xz * 2.0);
		col = mix(col, snow_col, lay);
	}




	float hgt = dot(pl, vec3(0.30, 0.59, 0.11)) * 0.004 * bump
		+ (pillow * brick_pillow - jl * joint_depth) * lg * bare
		+ (1.0 - bare) * 0.008 * (coping ? 0.0 : 1.0);
	if (mound) {
		hgt = lumps * 0.03 + dot(pl, vec3(0.30, 0.59, 0.11)) * 0.004 * bump;
	}
	hgt += (vnoise(wp.xz * 2.6) * 0.6 + vnoise(wp.xz * 7.3) * 0.4) * 0.05 * v_slump * cope_bed;
	NORMAL = bump_normal(NORMAL, VERTEX, hgt, 1.0);

	if (!coping && !mound && abs(wn.y) < 0.6 && (brick_lean > 0.0 || render_lump > 0.0)) {
		vec3 along_w = normalize(cross(vec3(0.0, 1.0, 0.0), wn) + vec3(1e-4, 0.0, 0.0));
		vec3 up_w = vec3(0.0, 1.0, 0.0);
		vec2 lean = (vec2(hash12(vec2(cix, row) + 31.3), hash12(vec2(cix, row) + 47.9)) - 0.5)
			* 2.0 * brick_lean * pillow * lg_tone * bare * (1.0 - worn * 0.5);
		vec2 lump = (vec2(vnoise(vec2(along, up) * 1.7 + COLOR.g * 3.1), vnoise(vec2(along, up) * 1.7 + 9.4)) - 0.5)
			* 2.0 * render_lump * (1.0 - bare);
		vec3 tilt_w = along_w * (lean.x + lump.x) + up_w * (lean.y + lump.y);
		NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(tilt_w, 0.0)).xyz);
	}

	ALBEDO = col;
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;


	float stand = 1.0 - smoothstep(0.55, 0.9, abs(wn.y));
	AO = clamp(1.0 - stand * (1.0 - shade_ao) - jl * lg * bare * joint_ao * stand - wet * 0.12 * stand
		- worn * bare * 0.25 * stand, 0.25, 1.0);
	AO_LIGHT_AFFECT = 0.0;
#ifdef MUD_CUT

	if (cut_stump) {
		vec2 hf = wp.xz * 4.2 + wp.y * 1.3;
		vec2 hcell = floor(hf);
		float hfrag = step(hash12(hcell + 5.1), 0.45)
			* (1.0 - smoothstep(0.28, 0.46, length(fract(hf) - 0.5)));
		ALBEDO = mix(earth * 0.82, brick_col * (0.78 + 0.3 * hash12(hcell)), hfrag) * grain_mul
			* (0.75 + 0.3 * vnoise(wp.xz * 5.0));
		AO = min(AO, 0.8);
	}
	}
#endif
}
