

























#ifndef BLOOD_GROUND_INC
#define BLOOD_GROUND_INC

#ifndef BLOOD_NO_CLOCK
global uniform float veh_clock;
#endif


uniform float blood_on = 0.0;





uniform float blood_organic = 1.0;





uniform float blood_spatter_more = 1.0;
uniform float blood_half = 21.0;
uniform float blood_tile = 16.0;
uniform float blood_grid = 1.0;
uniform sampler2D blood_page : hint_default_black, filter_nearest, repeat_disable;
uniform sampler2DArray blood_cells : hint_default_black, filter_nearest, repeat_disable;
uniform sampler2DArray blood_prims : hint_default_black, filter_nearest, repeat_disable;










uniform vec3 blood_deep : source_color = vec3(0.23, 0.050, 0.042);
uniform vec3 blood_thin : source_color = vec3(0.34, 0.085, 0.065);
uniform vec3 blood_dried : source_color = vec3(0.21, 0.095, 0.075);




uniform vec3 blood_stain = vec3(0.40, 0.17, 0.14);




uniform vec3 blood_in_snow = vec3(0.86, 0.20, 0.21);
uniform float blood_gloss : hint_range(0.0, 1.0) = 0.92;

uniform float blood_soak : hint_range(0.0, 1.0) = 0.55;

uniform float blood_snow : hint_range(0.0, 1.0) = 0.0;

uniform float blood_grow_s = 16.0;
uniform float blood_dry_s = 300.0;




const int BLOOD_CELLS = 16;
const int BLOOD_ROWS = 64;


vec3 blood_hash3(vec2 p) {


	vec3 q = vec3(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)),
		dot(p, vec2(419.2, 371.9)));
	return fract(sin(q) * 43758.5453);
}


float blood_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = blood_hash3(i).x;
	float b = blood_hash3(i + vec2(1.0, 0.0)).x;
	float c = blood_hash3(i + vec2(0.0, 1.0)).x;
	float d = blood_hash3(i + vec2(1.0, 1.0)).x;
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}




float blood_smin(float a, float b, float k) {
	float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
	return mix(b, a, h) - k * h * (1.0 - h);
}















void blood_pool_organic(vec4 A, vec4 B, vec4 C, float age, float seed, vec2 q,
		inout float cov, inout float thick, inout float wet, inout float halo,
		inout vec2 tilt, inout float tone) {
	vec2 ax = A.zw - A.xy;
	float asp = max(length(ax), 1.0);
	vec2 a = ax / asp;
	vec2 an = vec2(-a.y, a.x);
	float rmax = max(B.x, 0.02);
	float spread = C.y;
	vec2 run = C.zw;
	float runl = length(run);


	float rb = rmax * (1.0 + 0.8 * asp) + spread + 0.08;
	if (dot(q, q) > rb * rb) {
		if (runl < 0.01) {
			return;
		}
		vec2 rd0 = run / runl;
		if (length(q - rd0 * clamp(dot(q, rd0), 0.0, runl)) > 0.31 * rmax + 0.12) {
			return;
		}
	}
	float grow = max(C.x > 0.0 ? min(age, C.x - B.y) : age, 0.0);
	float gs = max(blood_grow_s, 0.1);


	float inv = 1.0 / rmax;
	vec2 wq = q * inv * 1.1 + seed;
	vec2 qw = q + (vec2(blood_vn(wq), blood_vn(wq + 17.3)) - 0.5) * rmax * 0.50;
	vec2 wq2 = q * inv * 3.2 + seed * 1.9 + 5.0;
	qw += (vec2(blood_vn(wq2), blood_vn(wq2 + 9.1)) - 0.5) * rmax * 0.18;
	vec2 uv = vec2(dot(qw, a) / asp, dot(qw, an));
	float sd = 1e4;
	float best = 1e4;
	vec2 out_dir = vec2(0.0);
	for (int i = 0; i < 4; i++) {
		vec3 h = blood_hash3(vec2(seed + float(i) * 1.618, seed * 0.37 + float(i) * 2.71));


		vec2 c = i == 0 ? vec2(0.0) : vec2(
			((h.x * 2.0 - 1.0) * spread + (h.y - 0.5) * 0.6 * rmax) / asp,
			(h.z - 0.5) * 0.7 * rmax);
		float ri = rmax * (i == 0 ? 0.90 : 0.30 + 0.38 * h.y);
		float tau = gs * (i == 0 ? 1.0 : 0.6 + 1.6 * h.z);
		float r = ri * (1.0 - exp(-grow / tau));
		vec2 d = uv - c;
		float di = length(d) - r;
		if (di < best) {
			best = di;
			out_dir = a * (d.x * asp) + an * d.y;
		}
		sd = blood_smin(sd, di, 0.32 * rmax + 0.005);
	}
	float sd_pool = sd;

	float in_run = 0.0;
	if (runl > 0.01) {
		vec2 rd = run / runl;
		vec2 rn = vec2(-rd.y, rd.x);
		float kr = 1.0 - exp(-grow / (gs * 2.6));
		float L = runl * kr;
		float t = clamp(dot(q, rd), 0.0, L);
		float tt = L > 1e-3 ? t / L : 0.0;
		vec2 pq = q - rd * t - rn * ((blood_vn(vec2(t * 6.0 + seed * 3.1, seed)) - 0.5) * 0.07 * kr);
		float hb = (tt - 0.97) * 7.0;
		float wr = (mix(0.30 * rmax + 0.012, 0.05 * rmax + 0.007, tt)
			+ 0.06 * rmax * exp(-hb * hb)) * min(kr * 4.0, 1.0);
		float dr = length(pq) - wr;
		if (dr < best) {
			best = dr;
			out_dir = pq;
		}
		sd = blood_smin(sd, dr, 0.03 + 0.08 * rmax);
		in_run = clamp((sd_pool - dr) / (0.04 + 0.1 * rmax), 0.0, 1.0);
	}
	float r_now = rmax * (1.0 - exp(-grow / gs));

	sd += ((blood_vn(q * 14.0 + seed * 4.0) - 0.5) * 0.018
		+ (blood_vn(q * 36.0 + seed * 7.0) - 0.5) * 0.009
		+ (blood_vn(q * 92.0 + seed * 3.0) - 0.5) * 0.004) * clamp(r_now * 6.0, 0.0, 1.0);


	float sat = 1e4;
	if (age > 0.3) {
		for (int i = 0; i < 6; i++) {
			vec3 h = blood_hash3(vec2(seed * 2.3 + float(i) * 3.7, float(i) * 1.3 - seed));
			float ang = 6.2831853 * h.x;
			vec2 cs = vec2(cos(ang), sin(ang)) * (rmax * (1.0 + 0.7 * h.y) + 0.04);
			sat = min(sat, length(q - cs) - (0.006 + 0.020 * h.z * h.z));
		}
	}
	float aa = fwidth(sd) * 0.9 + 0.0015;
	float c1 = 1.0 - smoothstep(-aa, aa, sd);
	float aas = fwidth(sat) * 0.9 + 0.001;
	float c2 = (1.0 - smoothstep(-aas, aas, sat)) * (1.0 - c1);



	float th = 0.5 + 0.5 * clamp(-sd / (0.010 + 0.04 * rmax), 0.0, 1.0);
	th = min(th, mix(1.0, 0.70, in_run));
	cov = max(cov, max(c1, c2));
	thick = max(thick, max(c1 * th, c2 * 0.48));


	float clot = smoothstep(0.30, 0.85, blood_vn(q * inv * 2.4 + seed * 5.0)) * 0.55
		+ 0.30 * clamp(-sd / (0.25 * rmax + 0.02), 0.0, 1.0);
	tone = max(tone, c1 * clot * (1.0 - in_run));

	float w1 = 1.0 - smoothstep(0.30, 1.0, (age - 25.0 * th) / max(blood_dry_s, 1.0));
	wet = max(wet, max(c1 * w1, c2 * (1.0 - smoothstep(15.0, 150.0, age))));

	halo = max(halo, (1.0 - smoothstep(0.0, 0.015 + 0.05 * rmax, sd)) * (1.0 - c1)
		* clamp(r_now * 8.0, 0.0, 1.0));


	float band = (1.0 - smoothstep(0.0, 0.006, -sd)) * c1;
	float ol = length(out_dir);
	tilt += (ol > 1e-4 ? out_dir / ol : vec2(0.0)) * band * w1 * 0.4;
}













void blood_smear_flow(vec4 A, vec4 B, vec4 C, float age, float seed, vec2 q,
		inout float cov, inout float thick, inout float wet, inout float halo,
		inout float tone) {
	vec2 dv = A.zw - A.xy;
	float L = max(length(dv), 1e-3);
	vec2 f = dv / L;
	float al = dot(q, f);
	float s = al + C.w;

	float ac = dot(q, vec2(-f.y, f.x)) - (blood_vn(vec2(s * 0.8, seed)) - 0.5) * 0.08;
	float amt = mix(C.y, C.z, clamp(al / L, 0.0, 1.0));

	float hw = 0.5 * B.x * (0.70 + 0.50 * blood_vn(vec2(s * 1.3 + 3.0, seed)))
		* (0.60 + 0.40 * amt);
	float dl = al < 0.0 ? -al : max(al - L, 0.0);
	float edge = length(vec2(dl * 1.6, ac)) - hw;
	if (edge > 0.15) {
		return;
	}

	float st = blood_vn(vec2(s * 0.55 + seed, ac * 26.0)) * 0.50
		+ blood_vn(vec2(s * 1.6 + 7.0, ac * 64.0 + seed)) * 0.32
		+ blood_vn(vec2(s * 3.1 + 2.0, ac * 150.0)) * 0.18;


	float stc = smoothstep(0.30, 0.70, st);

	float rag = edge - 0.09 * (stc - 0.5) - 0.014 * (blood_vn(vec2(s * 9.0, seed + 5.0)) - 0.5);
	float aa = fwidth(rag) * 0.8 + 0.002;
	float inside = 1.0 - smoothstep(-aa, aa, rag);




	float fill = smoothstep(0.15, 0.60, amt);
	float mid = 1.0 - smoothstep(0.20, 0.80, abs(ac) / max(hw, 1e-3));
	float thr = mix(0.80, 0.30, amt) - 0.50 * mid * fill;
	float body = inside * smoothstep(thr - 0.10, thr + 0.10, stc);

	body *= mix(0.55, 1.0, max(stc, mid * fill));




	float rg = (rag + 0.012) / 0.009;
	float ridge = exp(-rg * rg) * (1.0 - smoothstep(0.0, 0.03, dl));
	float film = min(amt * (0.24 + 0.36 * stc) + ridge * 0.22 * amt, 0.56);

	float gsz = 0.09;
	float gi = floor(s / gsz);
	float bestd = -1.0;
	for (int i = -1; i <= 1; i++) {
		float cell = gi + float(i);
		vec3 h = blood_hash3(vec2(cell, seed * 1.7));
		if (h.x > 0.20 * amt + 0.03) {
			continue;
		}
		float side = h.y < 0.5 ? -1.0 : 1.0;
		vec2 p0 = vec2((cell + h.z) * gsz - C.w, side * (hw + 0.015 + 0.10 * fract(h.y * 7.3)));
		bestd = max(bestd, 0.0035 + 0.008 * h.z * h.z - length(vec2(al, ac) - p0));
	}
	float drop = smoothstep(-0.0015, 0.0015, bestd) * (1.0 - body);
	cov = max(cov, max(body, drop));
	thick = max(thick, max(body * clamp(film, 0.0, 1.0), drop * 0.45));
	tone = max(tone, body * max(stc * stc, ridge) * (0.30 + 0.60 * amt));
	wet = max(wet, max(body, drop) * (1.0 - smoothstep(25.0, 220.0, age)));
	halo = max(halo, (1.0 - smoothstep(-0.01, 0.05, rag)) * (1.0 - body)
		* (0.20 + 0.40 * amt));
}








void blood_prim(int idx, vec3 wp, inout float cov, inout float thick,
		inout float wet, inout float halo, inout vec2 tilt, inout float tone) {
	int layer = idx / BLOOD_ROWS;
	int row = idx - layer * BLOOD_ROWS;
	vec4 B = texelFetch(blood_prims, ivec3(1, row, layer), 0);


	if (abs(wp.y - B.w) > 0.45) {
		return;
	}
	float age = veh_clock - B.y;
	if (age < 0.0) {
		return;
	}
	vec4 A = texelFetch(blood_prims, ivec3(0, row, layer), 0);
	int kind = int(B.z);
	float seed = fract(B.z) * 97.0;
	vec2 q = wp.xz - A.xy;

	if (kind == 0 && blood_organic > 0.5) {
		vec4 C = texelFetch(blood_prims, ivec3(2, row, layer), 0);
		blood_pool_organic(A, B, C, age, seed, q, cov, thick, wet, halo, tilt, tone);
	} else if (kind == 0) {





		vec4 C = texelFetch(blood_prims, ivec3(2, row, layer), 0);
		vec2 ax = A.zw - A.xy;
		float asp = max(length(ax), 1.0);
		vec2 a = ax / asp;
		float grow = C.x > 0.0 ? min(age, C.x - B.y) : age;
		float rmax = B.x;
		float r = rmax * (1.0 - exp(-max(grow, 0.0) / max(blood_grow_s, 0.1)));
		float u = dot(q, a) / asp;
		float v = dot(q, vec2(-a.y, a.x));
		float rho = length(vec2(u, v));
		if (rho > rmax * 1.5 + 0.30) {
			return;
		}




		vec2 np = wp.xz * 2.1 + seed;
		float lobe = blood_vn(np) * 0.62 + blood_vn(np * 2.3 + 11.7) * 0.38;
		float fine = blood_vn(wp.xz * 26.0 + seed) - 0.5;
		float re = r * (0.66 + 0.68 * lobe) + fine * 0.022 * clamp(r * 4.0, 0.0, 1.0);
		float sd = rho - re;
		float aa = fwidth(sd) * 0.9 + 0.002;
		float c1 = 1.0 - smoothstep(-aa, aa, sd);



		float th = clamp(-sd / (0.03 + 0.14 * r), 0.0, 1.0);
		cov = max(cov, c1);
		thick = max(thick, c1 * th);

		float w1 = 1.0 - smoothstep(0.30, 1.0, (age - 25.0 * th) / max(blood_dry_s, 1.0));
		wet = max(wet, c1 * w1);

		halo = max(halo, (1.0 - smoothstep(0.0, 0.03 + 0.07 * r, sd)) * (1.0 - c1)
			* clamp(r * 5.0, 0.0, 1.0));



		float band = (1.0 - smoothstep(0.0, 0.016, -sd)) * c1;
		float ql = length(q);
		tilt += (ql > 1e-4 ? q / ql : vec2(0.0)) * band * w1;
	} else if (kind == 1) {





		vec4 C = texelFetch(blood_prims, ivec3(2, row, layer), 0);
		vec2 dv = A.zw - A.xy;
		float L = max(length(dv), 0.05);
		vec2 f = dv / L;
		float al = dot(q, f);
		float ac = dot(q, vec2(-f.y, f.x));
		if (al < -0.40 || al > L + 0.45 || abs(ac) > 0.30 + 0.50 * L) {
			return;
		}
		bool more = blood_spatter_more > 0.5;
		if (age < (more ? 0.07 : 0.12)) {
			return;
		}
		float amount = C.y;
		float mu = 0.30 * L;
		float gs = 0.045;
		vec2 g = vec2(al, ac) / gs;
		vec2 gi = floor(g);
		float best = -1.0;
		for (int j = -1; j <= 1; j++) {
			for (int i = -1; i <= 1; i++) {
				vec2 cell = gi + vec2(float(i), float(j));
				vec2 cc = (cell + 0.5) * gs;
				float spread = 0.14 + 0.24 * max(cc.x, 0.0);
				float dens = exp(-pow((cc.x - mu) / (0.60 * L + 0.10), 2.0)
					- pow(cc.y / spread, 2.0)) * amount;
				float size = 1.0;
				if (more) {


					float fx = (cc.x - mu) / (0.60 * L + 0.10);
					float fy = cc.y / spread;
					dens = exp(-fx * fx - fy * fy) * amount;

					dens *= step(0.10 + 0.20 * max(cc.x, 0.0), age);

					float feet = exp(-dot(cc, cc) / 0.026) * amount * 0.85 * step(0.22, age);

					float bx = (cc.x + 0.16) / 0.12;
					float by = cc.y / (0.05 + 0.30 * max(-cc.x, 0.0));
					float back = exp(-bx * bx - by * by) * amount * 0.45 * step(cc.x, 0.02);
					size = (feet > dens && feet > back) ? 1.35 : (back > dens ? 0.7 : 1.0);
					dens = max(dens, max(feet, back)) * 1.2;
				}
				vec3 h = blood_hash3(cell + vec2(seed, seed * 0.37));
				if (h.x > dens * 1.5) {
					continue;
				}
				vec2 p0 = (cell + 0.15 + 0.70 * h.yz) * gs;
				float big = h.y * h.z;
				float rr = gs * (0.09 + 0.60 * big * big) * size;
				float el = 1.0 + 2.4 * clamp(cc.x / (L + 0.1), 0.0, 1.0) * (0.3 + 0.7 * h.z);
				vec2 dq = vec2(al, ac) - p0;
				dq.x /= el;
				best = max(best, rr - length(dq));
			}
		}
		float aa = fwidth(al) * 0.8 + 0.001;
		float c1 = smoothstep(-aa, aa, best);
		cov = max(cov, c1);
		thick = max(thick, c1 * 0.30);
		wet = max(wet, c1 * (1.0 - smoothstep(15.0, 150.0, age)));
	} else if (kind == 2) {




		vec4 C = texelFetch(blood_prims, ivec3(2, row, layer), 0);
		vec2 dv = A.zw - A.xy;
		float L = length(dv);
		vec2 f = L > 1e-4 ? dv / L : vec2(1.0, 0.0);
		float al = dot(q, f);
		float ac = dot(q, vec2(-f.y, f.x));
		float wid = B.x;
		if (al < -0.08 || al > L + 0.08 || abs(ac) > wid + 0.06) {
			return;
		}
		float amount = C.y;
		float gs = 0.07;
		float gi = floor(al / gs);
		float best = -1.0;
		for (int i = -1; i <= 1; i++) {
			float cell = gi + float(i);
			vec3 h = blood_hash3(vec2(cell, seed));
			if (h.x > amount) {
				continue;
			}
			vec2 p0 = vec2((cell + h.y) * gs, (h.z - 0.5) * 2.0 * wid * (0.25 + 0.75 * h.y));
			float rr = 0.005 + 0.013 * h.z * h.z;
			vec2 dq = vec2(al, ac) - p0;
			dq.x /= 1.0 + 0.9 * h.y;
			best = max(best, rr - length(dq));
			for (int k = 0; k < 3; k++) {
				float ang = 6.2831853 * fract(h.y * 7.13 + float(k) * 0.37 + h.z);
				vec2 sp = p0 + vec2(cos(ang), sin(ang)) * rr * (2.0 + 1.5 * fract(h.x * 13.1 + float(k) * 0.61));
				best = max(best, rr * 0.26 - length(vec2(al, ac) - sp));
			}
		}
		float aa = fwidth(al) * 0.8 + 0.001;
		float c1 = smoothstep(-aa, aa, best);
		cov = max(cov, c1);
		thick = max(thick, c1 * 0.40);
		wet = max(wet, c1 * (1.0 - smoothstep(20.0, 160.0, age)));
	} else if (blood_organic > 0.5) {
		vec4 C = texelFetch(blood_prims, ivec3(2, row, layer), 0);
		blood_smear_flow(A, B, C, age, seed, q, cov, thick, wet, halo, tone);
	} else {






		vec4 C = texelFetch(blood_prims, ivec3(2, row, layer), 0);
		vec2 dv = A.zw - A.xy;
		float L = max(length(dv), 1e-3);
		vec2 f = dv / L;
		float al = dot(q, f);
		float ac = dot(q, vec2(-f.y, f.x));
		float hw = 0.5 * B.x * (0.55 + 0.75 * blood_vn(vec2(al * 2.6, seed)));
		float dl = al < 0.0 ? -al : max(al - L, 0.0);
		float edge = length(vec2(dl * 1.8, ac)) - hw;
		if (edge > 0.10) {
			return;
		}
		float t = clamp(al / L, 0.0, 1.0);
		float amt = mix(C.y, C.z, t);
		vec2 sp = vec2(al * 0.85 + seed, ac * 36.0);
		float st = blood_vn(sp) * 0.6 + blood_vn(sp * vec2(2.3, 2.9) + 5.1) * 0.4;
		float press = smoothstep(0.28, 0.72, blood_vn(vec2(al * 2.4 + seed * 1.7, seed + 11.0)));
		float thr = mix(0.88, 0.32, amt * mix(0.5, 1.0, press));
		float ragged = edge + 0.035 * (blood_vn(vec2(al * 7.0, seed + 3.0)) - 0.5);
		float body = smoothstep(thr - 0.10, thr + 0.10, st)
			* (1.0 - smoothstep(-0.03, 0.01, ragged));
		cov = max(cov, body);

		thick = max(thick, body * amt * mix(0.14, 0.46, press * st));
		wet = max(wet, body * (1.0 - smoothstep(30.0, 200.0, age)));
		halo = max(halo, (1.0 - smoothstep(-0.02, 0.05, ragged)) * (1.0 - body) * amt
			* 0.40 * press);
	}
}







void blood_ground(vec3 wp, float up, float snowy, inout vec3 alb, inout float rough,
		out float level, out vec2 tilt) {
	level = 0.0;
	tilt = vec2(0.0);
	if (blood_on < 0.5 || up < 0.55) {
		return;
	}
	vec2 tc = (wp.xz + blood_half) / blood_tile;
	if (tc.x < 0.0 || tc.y < 0.0 || tc.x >= blood_grid || tc.y >= blood_grid) {
		return;
	}
	float blk = texelFetch(blood_page, ivec2(tc), 0).r * 255.0;
	if (blk < 0.5) {
		return;
	}
	int b = int(blk + 0.5) - 1;
	ivec2 ci = clamp(ivec2(fract(tc) * float(BLOOD_CELLS)), ivec2(0), ivec2(BLOOD_CELLS - 1));

	vec4 ids = texelFetch(blood_cells, ivec3(ci.x * 2, ci.y, b), 0);
	vec4 ids2 = texelFetch(blood_cells, ivec3(ci.x * 2 + 1, ci.y, b), 0);
	float cov = 0.0;
	float thick = 0.0;
	float wet = 0.0;
	float halo = 0.0;
	float tone = 0.0;
	for (int k = 0; k < 8; k++) {
		float id = k < 4 ? ids[k] : ids2[k - 4];
		if (id > 0.5) {
			blood_prim(int(id + 0.5) - 1, wp, cov, thick, wet, halo, tilt, tone);
		}
	}
	if (cov + halo < 0.002) {
		return;
	}
	float snow = clamp(blood_snow * snowy, 0.0, 1.0);

	float soak = halo * blood_soak;
	alb = mix(alb, alb * mix(vec3(0.58, 0.47, 0.44), vec3(0.97, 0.70, 0.72), snow), soak);
	rough = mix(rough, rough * 0.92, soak);




	float deep = smoothstep(0.18, 0.70, thick);
	vec3 soaked = alb * mix(blood_stain, blood_in_snow, snow);


	soaked *= mix(vec3(1.0), vec3(1.06, 0.78, 0.76), wet * blood_organic * (1.0 - snow));
	vec3 pooled = mix(blood_thin, blood_deep, smoothstep(0.35, 1.0, thick));
	vec3 wetc = mix(soaked, pooled, deep);
	vec3 dryc = mix(alb * vec3(0.46, 0.20, 0.16), blood_dried * 0.55, deep);


	wetc *= 1.0 - 0.38 * tone;
	dryc *= 1.0 - 0.25 * tone;
	alb = mix(alb, mix(dryc, wetc, wet), cov);







	float gloss = smoothstep(0.60, 0.64, thick) * wet * blood_gloss;
	rough = mix(rough, mix(max(rough, 0.86), mix(0.22, 0.06, smoothstep(0.7, 1.0, thick)), gloss), cov);

	level = cov * smoothstep(0.60, 0.64, thick) * wet;
	tilt *= 0.25 * wet;
}

#endif
