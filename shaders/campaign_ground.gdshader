shader_type canvas_item;
render_mode blend_mix, unshaded;







































uniform sampler2D fields : filter_nearest, repeat_disable;



uniform sampler2D trees : hint_default_black, filter_linear_mipmap, repeat_disable;


uniform sampler2D far : hint_default_white, filter_linear_mipmap, repeat_disable;
uniform float has_far = 0.0;

uniform float canopy_on = 1.0;



uniform sampler2D mask : hint_default_white, filter_linear_mipmap, repeat_disable;
uniform float has_data = 0.0;
uniform float fields_px = 112.0;

uniform vec2 origin = vec2(0.0);
uniform vec2 half_size = vec2(280.0);

uniform int board_mode = 0;
uniform vec2 front_size = vec2(13440.0, 8960.0);
uniform float margin = 360.0;
uniform float sector_m = 560.0;

uniform int style = 3;



uniform float desert_map = 0.0;
uniform float autumn_crowns = 0.0;

uniform float hill = 0.0;

global uniform float campaign_night;


global uniform float campaign_far;


global uniform float campaign_zoom;


uniform vec2 lamp = vec2(6720.0, 4480.0);
uniform float lamp_r = 9000.0;
uniform float lamp_k = 0.22;


uniform vec2 sun = vec2(-0.958, 0.286);
uniform float shadow_k : hint_range(0.0, 1.0) = 0.34;
uniform float grain_k : hint_range(0.0, 0.1) = 0.022;
uniform float drift_k : hint_range(0.0, 0.1) = 0.030;

varying vec2 lp;

void vertex() {
	lp = VERTEX;
}

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}


vec3 snow_of(int kind, float tint) {
	float v = (tint - 0.5) * 0.024;
	vec3 lit = vec3(0.948, 0.947, 0.940);
	if (kind == 0) return vec3(0.905, 0.902, 0.895) + v;
	if (kind == 1) return vec3(0.928, 0.925, 0.918) + v;
	if (kind == 2) return vec3(0.936, 0.930, 0.914) + v;
	if (kind == 3) return lit + v;
	if (kind == 4) return vec3(0.940, 0.943, 0.936) + v;
	if (kind == 5) return vec3(0.918, 0.912, 0.902) + v;
	if (kind == 6) return vec3(0.42, 0.405, 0.39);


	return vec3(0.845, 0.843, 0.835);
}

vec3 grass_of(int kind, float tint) {
	float v = (tint - 0.5) * 0.06;
	if (kind == 0) return vec3(0.56, 0.52, 0.40) + v;
	if (kind == 1) return vec3(0.46, 0.38, 0.28) + v;
	if (kind == 2) return vec3(0.70, 0.62, 0.40) + v;
	if (kind == 3) return vec3(0.52, 0.55, 0.34) + v;
	if (kind == 4) return vec3(0.42, 0.54, 0.28) + v;
	if (kind == 5) return vec3(0.58, 0.55, 0.30) + v;
	if (kind == 6) return vec3(0.25, 0.23, 0.21);
	return vec3(0.36, 0.38, 0.24);
}

vec3 desert_of(int kind, float tint) {
	float v = (tint - 0.5) * 0.06;
	if (kind == 0) return vec3(0.74, 0.66, 0.52) + v;
	if (kind == 1) return vec3(0.62, 0.50, 0.38) + v;
	if (kind == 2) return vec3(0.80, 0.70, 0.50) + v;
	if (kind == 3) return vec3(0.76, 0.68, 0.52) + v;
	if (kind == 4) return vec3(0.62, 0.64, 0.42) + v;
	if (kind == 5) return vec3(0.70, 0.62, 0.40) + v;
	if (kind == 6) return vec3(0.28, 0.25, 0.22);
	return vec3(0.52, 0.50, 0.36);
}

vec3 kind_col(int kind, float tint) {
	if (style == 3) return snow_of(kind, tint);
	if (style == 2) return grass_of(kind, tint);
	if (desert_map > 0.5 && kind != 6) {
		vec3 c = desert_of(kind, tint);
		float l = dot(c, vec3(0.30, 0.59, 0.11));
		vec3 sand = desert_of(0, tint);
		return mix(sand, sand * (0.70 + l * 0.42), 0.30);
	}
	return desert_of(kind, tint);
}


vec3 earth() {
	if (style == 3) return vec3(0.50, 0.46, 0.41);
	if (style == 2) return vec3(0.33, 0.27, 0.20);
	return vec3(0.50, 0.40, 0.30);
}

vec3 base_ground() {
	if (style == 3) return vec3(0.935, 0.934, 0.927);
	if (style == 2) return vec3(0.50, 0.52, 0.34);
	return vec3(0.75, 0.67, 0.52);
}



float rows_of(int kind, float ang, vec2 p) {
	float spacing;
	float cover;
	if (kind == 1) { spacing = 1.8; cover = 0.11; }
	else if (kind == 2) { spacing = 0.9; cover = 0.07; }
	else if (kind == 5) { spacing = 2.4; cover = 0.14; }
	else if (kind == 4) { spacing = 1.2; cover = 0.03; }
	else return 0.0;
	vec2 across = vec2(-sin(ang), cos(ang));
	float ph = dot(p, across) / spacing;
	float w = fwidth(ph);
	float fade = 1.0 - smoothstep(0.25, 0.6, w);
	if (fade <= 0.0) return cover * 0.25;
	float s = abs(fract(ph) - 0.5) * 2.0;
	float line = smoothstep(0.55 + w, 0.55 - w, s);

	if (kind == 5) {
		vec2 along = vec2(cos(ang), sin(ang));
		float q = dot(p, along) / 1.1;
		float wq = fwidth(q);
		line *= smoothstep(0.62 + wq, 0.62 - wq, abs(fract(q) - 0.5) * 2.0);
	}
	float broken = smoothstep(0.25, 0.75, vnoise(p * 0.11));
	return mix(cover * 0.25, line * cover * 2.2 * (0.55 + 0.45 * broken), fade);
}



void crown_cols(float conifer, out vec3 dark, out vec3 lit, out float snow) {
	if (style == 3) {
		dark = mix(vec3(0.33, 0.345, 0.38), vec3(0.125, 0.18, 0.15), conifer);
		lit = mix(vec3(0.60, 0.62, 0.665), vec3(0.28, 0.36, 0.30), conifer);
		snow = mix(0.38, 0.5, conifer);
	} else if (style == 2) {
		dark = mix(vec3(0.20, 0.22, 0.12), vec3(0.09, 0.15, 0.08), conifer);
		lit = mix(vec3(0.42, 0.44, 0.24), vec3(0.22, 0.33, 0.15), conifer);

		if (autumn_crowns > 0.0) {
			dark = mix(vec3(0.29, 0.16, 0.07), vec3(0.28, 0.21, 0.07), conifer);
			lit = mix(vec3(0.70, 0.40, 0.13), vec3(0.68, 0.55, 0.16), conifer);
		}
		snow = 0.0;
	} else {
		dark = mix(vec3(0.27, 0.25, 0.17), vec3(0.15, 0.19, 0.10), conifer);
		lit = mix(vec3(0.50, 0.46, 0.30), vec3(0.32, 0.38, 0.20), conifer);
		snow = 0.0;
	}
}







vec4 canopy(vec2 p, float cell, float lod, float px_m, float line_on, out float sh) {
	vec2 g = floor(p / cell);
	float best = 0.0;
	vec3 bc = vec3(0.0);
	sh = 0.0;
	for (int dy = -1; dy <= 1; dy++) {
		for (int dx = -1; dx <= 1; dx++) {
			vec2 c = g + vec2(float(dx), float(dy));
			vec2 hj = vec2(hash(c * 1.37 + cell * 0.113), hash(c * 2.11 - cell * 0.071));
			vec2 ctr = (c + 0.5 + (hj - 0.5) * 0.8) * cell;
			vec2 cuv = clamp((ctr - origin) / (half_size * 2.0) + 0.5, vec2(0.0), vec2(1.0));
			vec3 cv = textureLod(trees, cuv, lod).rgb;
			cv.r *= line_on;

			cv.b = min(cv.b * 1.6, 1.0);
			float keep = max(max(cv.r * 1.4, cv.g), cv.b);
			if (hash(c + vec2(17.3, 5.1) + cell * 0.01) >= keep * 1.25) {
				continue;
			}
			float wood = step(max(cv.r, cv.b), cv.g);
			float hr = hash(c + vec2(3.7, 1.9));


			float r = mix(min(cell * (0.42 + 0.16 * hr), 4.5 + 2.0 * hr), cell * (0.5 + 0.24 * hr), wood);
			vec2 o = (p - ctr) / r;
			float d = length(o);
			vec2 os = (p - (ctr - sun * r * 0.75)) / (r * 1.05);
			sh = max(sh, 1.0 - smoothstep(0.45, 1.0, length(os)));
			float aa = clamp(px_m * 0.8 / r, 0.05, 0.6);
			float a = 1.0 - smoothstep(1.0 - aa, 1.0, d);
			if (a > best) {
				best = a;
				float conifer = wood;
				vec3 dk;
				vec3 lt;
				float sk;
				crown_cols(conifer, dk, lt, sk);
				float lit = clamp(dot(o, sun) * 0.5 + 0.5, 0.0, 1.0);
				vec3 cc = mix(dk, lt, clamp(lit * (1.05 - d * 0.35), 0.0, 1.0));
				float snow = smoothstep(0.5, 0.92, lit + (hash(c + vec2(9.1, 4.4)) - 0.5) * 0.35) * sk;
				vec3 snow_c = vec3(0.86, 0.88, 0.92);
				bc = mix(cc, snow_c, snow);
			}
		}
	}
	return vec4(bc, best);
}

float sdf_of(float byte) {
	return (byte * 255.0 - 128.0) / 10.0;
}

void fragment() {
	vec2 p = origin + lp;
	float px_m = max(fwidth(p.x), fwidth(p.y));
	vec3 col = base_ground();
	float a = 1.0;
	bool painted = has_data > 0.5;
	bool margin_px = false;
	if (board_mode == 1) {

		vec2 q = p;
		bool in_front = q.x >= 0.0 && q.y >= 0.0 && q.x <= front_size.x && q.y <= front_size.y;
		if (!in_front) {
			vec3 paper = (style == 3) ? vec3(0.905, 0.893, 0.862) : vec3(0.88, 0.85, 0.78);
			vec3 ink = vec3(0.16, 0.16, 0.17);
			col = paper;

			vec2 o = max(vec2(0.0) - q, q - front_size);
			float out_d = max(o.x, o.y);
			float aa = px_m * 0.75;


			float heavy = smoothstep(margin * 0.072 + aa, margin * 0.072 - aa, out_d);

			float band_lo = margin * 0.167;
			float band_hi = margin * 0.306;
			float in_band = smoothstep(band_lo - aa, band_lo + aa, out_d) * smoothstep(band_hi + aa, band_hi - aa, out_d);
			float along = (o.x > o.y) ? q.y : q.x;
			float cell = floor(along / sector_m);
			float alt = mod(cell, 2.0);
			float fine1 = smoothstep(aa * 1.5, 0.0, abs(out_d - band_lo)) + smoothstep(aa * 1.5, 0.0, abs(out_d - band_hi));
			col = mix(col, ink, clamp(heavy + in_band * alt * 0.92 + fine1 * 0.8, 0.0, 1.0));

			float rim = margin - out_d;
			col *= mix(0.80, 1.0, smoothstep(0.0, margin * 0.19, rim));
			a = smoothstep(0.0, aa * 2.0, rim);
			painted = false;

			float g = vnoise(p * 0.21) - 0.5;
			col *= 1.0 + g * 0.03;
			margin_px = true;
		}
	}
	float tree_cover = 0.0;
	if (painted && !margin_px) {



		vec2 tc = UV * fields_px - 0.5;
		vec2 i0 = floor(tc);
		vec2 f = tc - i0;
		ivec2 b = ivec2(i0);
		ivec2 mx = ivec2(int(fields_px) - 1);
		vec4 t00 = texelFetch(fields, clamp(b, ivec2(0), mx), 0);
		vec4 t10 = texelFetch(fields, clamp(b + ivec2(1, 0), ivec2(0), mx), 0);
		vec4 t01 = texelFetch(fields, clamp(b + ivec2(0, 1), ivec2(0), mx), 0);
		vec4 t11 = texelFetch(fields, clamp(b + ivec2(1, 1), ivec2(0), mx), 0);
		float w00 = (1.0 - f.x) * (1.0 - f.y);
		float w10 = f.x * (1.0 - f.y);
		float w01 = (1.0 - f.x) * f.y;
		float w11 = f.x * f.y;
		int k00 = int(t00.r * 255.0 + 0.5);
		int k10 = int(t10.r * 255.0 + 0.5);
		int k01 = int(t01.r * 255.0 + 0.5);
		int k11 = int(t11.r * 255.0 + 0.5);
		vec3 strip = vec3(0.0);
		float ws = 0.0;

		vec4 best = t00;
		int bk = k00;
		float be = -1.0;
		if (k00 != 0 && k00 != 7 && t00.a > be) { best = t00; bk = k00; be = t00.a; }
		if (k10 != 0 && k10 != 7 && t10.a > be) { best = t10; bk = k10; be = t10.a; }
		if (k01 != 0 && k01 != 7 && t01.a > be) { best = t01; bk = k01; be = t01.a; }
		if (k11 != 0 && k11 != 7 && t11.a > be) { best = t11; bk = k11; be = t11.a; }
		if (k00 == 0 || k00 == 7) { strip += kind_col(k00, t00.b) * w00; ws += w00; }
		if (k10 == 0 || k10 == 7) { strip += kind_col(k10, t10.b) * w10; ws += w10; }
		if (k01 == 0 || k01 == 7) { strip += kind_col(k01, t01.b) * w01; ws += w01; }
		if (k11 == 0 || k11 == 7) { strip += kind_col(k11, t11.b) * w11; ws += w11; }
		float edge_m = (t00.a * w00 + t10.a * w10 + t01.a * w01 + t11.a * w11) * 255.0 * 0.25;
		vec3 field = kind_col(bk, best.b);
		float rows = (be >= 0.0) ? rows_of(bk, best.g * PI, p) : 0.0;
		field = mix(field, earth(), rows);
		strip = (ws > 0.0) ? strip / ws : field;
		float in_field = (be < 0.0) ? 0.0 : smoothstep(0.2, 0.2 + max(px_m * 1.2, 0.6), edge_m);
		col = mix(strip, field, in_field);


		vec4 fc = texture(far, UV);
		float far_k = (has_far > 0.5) ? smoothstep(0.95, 2.6, px_m) : 0.0;
		col = mix(col, fc.rgb, far_k);

		float yard = (has_far > 0.5) ? clamp(1.0 - fc.a, 0.0, 1.0) : 0.0;
		if (yard > 0.0) {
			vec3 yc = (style == 3) ? vec3(0.76, 0.745, 0.72) : vec3(0.55, 0.49, 0.38);


			float speck = smoothstep(0.62, 0.8, vnoise(p * 0.55)) * 0.12 + (vnoise(p * 1.7) - 0.5) * 0.05;
			yc *= (1.0 - speck) * (1.0 - 0.1 * far_k);
			col = mix(col, yc, clamp(yard * (1.5 + far_k), 0.0, 0.92));
		}
		vec3 cov3 = texture(trees, UV).rgb;
		vec2 cov2 = vec2(cov3.r, cov3.g + cov3.b);
		tree_cover = clamp(cov2.r + cov2.g, 0.0, 1.0);


		vec2 per_uv = 1.0 / (half_size * 2.0);
		float sh = 0.0;
		vec3 s1 = texture(trees, UV + sun * 4.0 * per_uv).rgb;
		vec3 s2 = texture(trees, UV + sun * 10.0 * per_uv).rgb;
		vec3 s3 = texture(trees, UV + sun * 18.0 * per_uv).rgb;
		sh += (s1.r + s1.g + s1.b) * 0.45 + (s2.r + s2.g + s2.b) * 0.35 + (s3.r + s3.g + s3.b) * 0.20;
		sh = clamp(sh - tree_cover * 0.6, 0.0, 1.0) * (1.0 - campaign_far * 0.6);
		vec3 shade = (style == 3) ? vec3(0.70, 0.76, 0.88) : vec3(0.72, 0.74, 0.80);
		col *= mix(vec3(1.0), shade, sh * shadow_k * 1.6);


		vec3 line_tone = (style == 3) ? vec3(0.44, 0.455, 0.48) : vec3(0.27, 0.27, 0.18);
		float clumps = 0.7 + 0.3 * vnoise(p / 11.0);
		col = mix(col, line_tone, clamp(cov2.r * clumps, 0.0, 1.0) * campaign_far * 0.72);

		vec4 m = texture(mask, UV);
		float aa = max(px_m * 0.7, 0.25);
		float rd = sdf_of(m.r);
		float road = smoothstep(aa, -aa, rd) * (1.0 - 0.85 * smoothstep(1.0, 3.5, px_m));
		if (road > 0.0) {


			vec3 rc = (style == 3) ? vec3(0.845, 0.835, 0.815) : vec3(0.55, 0.47, 0.36);

			float rut = smoothstep(0.5, 0.0, abs(rd + 1.1));
			float close = 1.0 - smoothstep(0.15, 0.45, px_m);
			vec3 rutc = (style == 3) ? vec3(0.60, 0.585, 0.56) : vec3(0.40, 0.33, 0.25);
			rc = mix(mix(rc, rutc, 0.35 * (1.0 - close)), rutc, rut * close * 0.85);
			col = mix(col, rc, road * 0.92);
		}


		float ra = sdf_of(m.a);
		float grow = max(0.0, 0.6 * px_m - 2.0);
		float road2 = smoothstep(aa, -aa, ra - grow);
		if (road2 > 0.0) {
			vec3 rc2 = (style == 3) ? vec3(0.79, 0.775, 0.75) : vec3(0.50, 0.42, 0.31);
			float rut2 = smoothstep(0.6, 0.0, abs(ra + 1.5)) * (1.0 - smoothstep(0.15, 0.45, px_m));
			vec3 rutc2 = (style == 3) ? vec3(0.56, 0.54, 0.51) : vec3(0.36, 0.29, 0.21);
			rc2 = mix(rc2, rutc2, rut2 * 0.8);
			col = mix(col, rc2, road2 * mix(0.95, 0.8, far_k));
		}
		float wd = sdf_of(m.g);
		float spoil = smoothstep(aa, -aa, wd);
		float cut = smoothstep(aa, -aa, wd + 1.6);
		vec3 dirt = (style == 3) ? vec3(0.66, 0.62, 0.57) : vec3(0.48, 0.40, 0.31);
		col = mix(col, dirt, spoil * 0.85);
		col = mix(col, vec3(0.20, 0.18, 0.16), cut * 0.92);
		col = mix(col, (style == 3) ? vec3(0.58, 0.555, 0.53) : vec3(0.36, 0.31, 0.26), clamp(m.b, 0.0, 1.0) * 0.55);


		if (campaign_far > 0.001 && canopy_on > 0.5) {
			float cell = max(6.5, 5.0 * px_m);
			float lv = log2(cell / 6.5);
			float l0 = floor(lv);
			float fl = lv - l0;
			float cell_a = 6.5 * exp2(l0);
			float tex_m = half_size.x * 2.0 / fields_px;
			vec3 near_cov = textureLod(trees, UV, max(log2(cell_a * 2.0 / tex_m), 0.0)).rgb;
			if (max(max(near_cov.r, near_cov.g), near_cov.b) > 0.002) {
				float sha;
				vec4 ca = canopy(p, cell_a, max(log2(cell_a / tex_m), 0.0), px_m,
					1.0 - smoothstep(16.0, 30.0, cell_a), sha);
				float shb = 0.0;
				vec4 cb = vec4(0.0);
				if (fl > 0.02) {
					cb = canopy(p, cell_a * 2.0, max(log2(cell_a * 2.0 / tex_m), 0.0), px_m,
						1.0 - smoothstep(16.0, 30.0, cell_a * 2.0), shb);
				}
				float csh = mix(sha, shb, fl);
				vec3 crgb = (ca.a * (1.0 - fl) * ca.rgb + cb.a * fl * cb.rgb) / max(ca.a * (1.0 - fl) + cb.a * fl, 0.001);
				float calpha = mix(ca.a, cb.a, fl) * campaign_far;
				vec3 sh_col = (style == 3) ? vec3(0.66, 0.72, 0.85) : vec3(0.62, 0.62, 0.66);
				col *= mix(vec3(1.0), sh_col, csh * 0.4 * campaign_far);
				col = mix(col, crgb, calpha);
			}
		}
	}


	float drift = vnoise(p / 2300.0) * 0.45 + vnoise(p / 900.0) * 0.35 + vnoise(p / 260.0) * 0.2 - 0.5;
	col *= 1.0 + drift * drift_k * 2.0 * (margin_px ? 0.0 : 1.0);
	float gk = 1.0 - smoothstep(0.6, 2.5, px_m);
	float grain = (vnoise(p * 0.45) - 0.5) * gk + (vnoise(p * 0.06) - 0.5) * 0.6;
	col *= 1.0 + grain * grain_k;

	if (hill > 0.0 && board_mode == 0 && !margin_px) {
		vec2 d = lp / (half_size * 0.9);
		float h = exp(-dot(d, d) * 2.2);
		vec2 grad = -4.4 * d * h;
		float lit = dot(normalize(vec3(grad.x, grad.y, 1.6)), normalize(vec3(-sun.x, -sun.y, 0.9)));
		col *= 1.0 + hill * (lit - 0.55) * 0.10;
	}

	float ld = length(p - lamp) / lamp_r;
	col *= 1.0 - lamp_k * smoothstep(0.25, 1.0, ld);
	col *= mix(vec3(1.012, 1.0, 0.976), vec3(0.975, 0.985, 1.0), smoothstep(0.1, 0.9, ld));


	float dusk = smoothstep(0.0, 0.35, campaign_night) * (1.0 - smoothstep(0.5, 1.0, campaign_night));
	col *= mix(vec3(1.0), vec3(0.968, 0.948, 0.972), dusk);
	vec3 moon = col * vec3(0.30, 0.36, 0.52);
	col = mix(col, moon, campaign_night * campaign_night);
	COLOR = vec4(col, a) * COLOR;
}
