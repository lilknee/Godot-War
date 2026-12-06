shader_type canvas_item;
render_mode blend_mix, unshaded;






















uniform sampler2D own_a : filter_linear, repeat_disable;
uniform sampler2D own_b : filter_linear, repeat_disable;
uniform float slide = 1.0;
uniform vec2 cells = vec2(135.0, 90.0);
uniform float cell_m = 100.0;
uniform vec2 extent = vec2(13440.0, 8960.0);
uniform sampler2D clouds : hint_default_black, filter_linear, repeat_disable;

uniform vec2 clouds_m = vec2(13450.0, 8975.0);
uniform float clouds_on = 1.0;

uniform int mine = 0;


uniform mat2 to_px = mat2(vec2(1.0, 0.0), vec2(0.0, 1.0));
uniform float bands_on = 1.0;

uniform vec4 ours_col : source_color = vec4(0.24, 0.54, 0.86, 1.0);
uniform vec4 theirs_col : source_color = vec4(0.84, 0.26, 0.23, 1.0);

uniform float band_px : hint_range(1.0, 16.0) = 6.0;
uniform float glow_px : hint_range(0.0, 40.0) = 16.0;
uniform float band_alpha : hint_range(0.0, 1.0) = 0.92;
uniform float glow_alpha : hint_range(0.0, 1.0) = 0.36;
uniform float seam_alpha : hint_range(0.0, 1.0) = 0.55;
uniform float fresh_alpha : hint_range(0.0, 1.0) = 0.26;
uniform float cloud_alpha : hint_range(0.0, 1.0) = 0.19;
uniform float cloud_rim : hint_range(0.0, 1.0) = 0.10;
uniform float cloud_lo : hint_range(0.0, 2.0) = 0.42;
uniform float cloud_hi : hint_range(0.0, 2.0) = 0.62;

uniform float cloud_k = 1.0;



uniform float paper = 0.0;

uniform vec4 ours_pencil : source_color = vec4(0.09, 0.27, 0.60, 1.0);
uniform vec4 theirs_pencil : source_color = vec4(0.60, 0.10, 0.08, 1.0);
global uniform float campaign_night;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}




vec4 bspline_fast(sampler2D t, vec2 c) {
	vec2 st = c - 0.5;
	vec2 i = floor(st);
	vec2 f = st - i;
	vec2 f2 = f * f;
	vec2 f3 = f2 * f;
	vec2 w0 = (1.0 - 3.0 * f + 3.0 * f2 - f3) / 6.0;
	vec2 w1 = (4.0 - 6.0 * f2 + 3.0 * f3) / 6.0;
	vec2 w2 = (1.0 + 3.0 * f + 3.0 * f2 - 3.0 * f3) / 6.0;
	vec2 w3 = f3 / 6.0;
	vec2 g0 = w0 + w1;
	vec2 g1 = w2 + w3;
	vec2 h0 = (i - 1.0 + w1 / g0 + 0.5) / cells;
	vec2 h1 = (i + 1.0 + w3 / g1 + 0.5) / cells;
	vec4 a = textureLod(t, vec2(h0.x, h0.y), 0.0);
	vec4 b = textureLod(t, vec2(h1.x, h0.y), 0.0);
	vec4 c2 = textureLod(t, vec2(h0.x, h1.y), 0.0);
	vec4 d = textureLod(t, vec2(h1.x, h1.y), 0.0);
	return g0.y * (g0.x * a + g1.x * b) + g1.y * (g0.x * c2 + g1.x * d);
}





void bspline_exact(sampler2D t, vec2 c, out vec4 v, out vec4 dx, out vec4 dy) {
	vec2 st = c - 0.5;
	vec2 i = floor(st);
	vec2 f = st - i;
	vec2 f2 = f * f;
	vec2 f3 = f2 * f;
	vec4 wx = vec4((1.0 - 3.0 * f.x + 3.0 * f2.x - f3.x), (4.0 - 6.0 * f2.x + 3.0 * f3.x),
		(1.0 + 3.0 * f.x + 3.0 * f2.x - 3.0 * f3.x), f3.x) / 6.0;
	vec4 wy = vec4((1.0 - 3.0 * f.y + 3.0 * f2.y - f3.y), (4.0 - 6.0 * f2.y + 3.0 * f3.y),
		(1.0 + 3.0 * f.y + 3.0 * f2.y - 3.0 * f3.y), f3.y) / 6.0;
	vec4 dwx = vec4(-(1.0 - f.x) * (1.0 - f.x), 3.0 * f2.x - 4.0 * f.x,
		-3.0 * f2.x + 2.0 * f.x + 1.0, f2.x) * 0.5;
	vec4 dwy = vec4(-(1.0 - f.y) * (1.0 - f.y), 3.0 * f2.y - 4.0 * f.y,
		-3.0 * f2.y + 2.0 * f.y + 1.0, f2.y) * 0.5;
	ivec2 b = ivec2(i) - ivec2(1);
	ivec2 mx = ivec2(cells) - ivec2(1);
	v = vec4(0.0);
	dx = vec4(0.0);
	dy = vec4(0.0);
	for (int y = 0; y < 4; y++) {
		vec4 row = vec4(0.0);
		vec4 drow = vec4(0.0);
		for (int x = 0; x < 4; x++) {
			vec4 tx = texelFetch(t, clamp(b + ivec2(x, y), ivec2(0), mx), 0);
			row += tx * wx[x];
			drow += tx * dwx[x];
		}
		v += row * wy[y];
		dy += row * dwy[y];
		dx += drow * wy[y];
	}
}


vec4 over(vec4 dst, vec3 c, float a) {
	float oa = a + dst.a * (1.0 - a);
	vec3 oc = (c * a + dst.rgb * dst.a * (1.0 - a)) / max(oa, 1e-5);
	return vec4(oc, oa);
}




vec4 on_paper(vec2 p, vec2 fp, float dm, float dt, float am, float at, float fresh, float nk) {
	vec4 o = vec4(0.0);
	vec3 cm = ours_pencil.rgb;
	vec3 ct = theirs_pencil.rgb;
	vec3 wm = mix(ours_col.rgb, cm, 0.4);
	vec3 wt = mix(theirs_col.rgb, ct, 0.4);
	if (clouds_on > 0.5) {
		vec2 cl = texture(clouds, p / clouds_m).rg;
		float n = (vnoise(p / 150.0) - 0.5) * 0.16 + (vnoise(p / 45.0) - 0.5) * 0.06;
		float c1 = smoothstep(cloud_lo, cloud_hi, cl.r + n);
		float c2 = smoothstep(cloud_lo, cloud_hi, cl.g + n);
		o = over(o, wt, c2 * 0.10 * cloud_k);
		o = over(o, wm, c1 * 0.10 * cloud_k);
	}
	if (bands_on < 0.5) {
		return o;
	}
	float band = max(band_px * 0.62, 2.2);
	float wob = (vnoise(p / 70.0) - 0.5) * 1.8 + (vnoise(p / 19.0) - 0.5) * 0.6;
	float dmw = dm + wob;
	float dtw = dt + wob;

	if (am > 0.0) {
		o = over(o, wm, (0.055 + 0.085 * exp(-max(dmw, 0.0) / 34.0)) * nk);
	}
	if (at > 0.0) {
		o = over(o, wt, (0.055 + 0.085 * exp(-max(dtw, 0.0) / 34.0)) * nk);
	}
	if (fresh > 0.004) {
		float w = 0.16 * smoothstep(0.0, 1.0, fresh);
		if (am > 0.0) o = over(o, wm, w * smoothstep(0.0, 0.25, am));
		if (at > 0.0) o = over(o, wt, w * smoothstep(0.0, 0.25, at));
	}

	float hm = smoothstep(0.35, 0.6, fract((fp.x + fp.y) / 6.5)) * (1.0 - smoothstep(0.6, 0.85, fract((fp.x + fp.y) / 6.5)));
	float ht = smoothstep(0.35, 0.6, fract((fp.x - fp.y) / 6.5)) * (1.0 - smoothstep(0.6, 0.85, fract((fp.x - fp.y) / 6.5)));
	float near_m = step(band, dmw) * exp(-max(dmw - band, 0.0) / 7.5);
	float near_t = step(band, dtw) * exp(-max(dtw - band, 0.0) / 7.5);
	o = over(o, cm, hm * near_m * 0.30 * nk);
	o = over(o, ct, ht * near_t * 0.30 * nk);

	float grain = vnoise(fp * 0.85) * 0.55 + vnoise(fp * 0.27) * 0.45;
	float press = 0.78 + 0.22 * vnoise(p / 90.0);
	float aa = 0.75;
	float bm = smoothstep(-aa, aa, dmw) * smoothstep(band + aa, band - aa, dmw);
	float bt = smoothstep(-aa, aa, dtw) * smoothstep(band + aa, band - aa, dtw);
	o = over(o, ct, bt * mix(0.45, 1.0, grain) * press * 0.95);
	o = over(o, cm, bm * mix(0.45, 1.0, grain) * press * 0.95);
	return o;
}

void fragment() {
	vec2 p = UV * extent;
	vec2 c = p / cell_m;

	vec4 h = bspline_fast(own_b, c);
	if (slide < 0.999) {
		h = mix(bspline_fast(own_a, c), h, slide);
	}
	float far_r = abs(h.r - 0.5);
	float far_g = abs(h.g - 0.5);
	bool near = far_r < 0.4985 || far_g < 0.4985;



	float dm = -1e4;
	float dt = -1e4;
	float am = ((mine == 0) ? h.r : h.g) - 0.5;
	float at = ((mine == 0) ? h.g : h.r) - 0.5;
	if (near && bands_on > 0.5) {
		vec4 v;
		vec4 gx;
		vec4 gy;
		bspline_exact(own_b, c, v, gx, gy);
		if (slide < 0.999) {
			vec4 v0;
			vec4 gx0;
			vec4 gy0;
			bspline_exact(own_a, c, v0, gx0, gy0);
			v = mix(v0, v, slide);
			gx = mix(gx0, gx, slide);
			gy = mix(gy0, gy, slide);
		}
		h = v;
		vec2 grad_m = (mine == 0) ? vec2(gx.r, gy.r) : vec2(gx.g, gy.g);
		vec2 grad_t = (mine == 0) ? vec2(gx.g, gy.g) : vec2(gx.r, gy.r);
		am = ((mine == 0) ? v.r : v.g) - 0.5;
		at = ((mine == 0) ? v.g : v.r) - 0.5;
		dm = am / max(length(to_px * (grad_m / cell_m)), 1e-7);
		dt = at / max(length(to_px * (grad_t / cell_m)), 1e-7);
	} else {
		dm = am > 0.0 ? 1e4 : -1e4;
		dt = at > 0.0 ? 1e4 : -1e4;
	}
	float fresh = h.b;
	vec4 o = vec4(0.0);
	float nk = 1.0 + campaign_night * 0.8;
	if (paper > 0.5) {
		o = on_paper(p, FRAGCOORD.xy, dm, dt, am, at, fresh, nk);
	} else {

	if (clouds_on > 0.5) {
		vec2 cl = texture(clouds, p / clouds_m).rg;
		float n = (vnoise(p / 150.0) - 0.5) * 0.16 + (vnoise(p / 45.0) - 0.5) * 0.06;
		float cm = smoothstep(cloud_lo, cloud_hi, cl.r + n);
		float ct = smoothstep(cloud_lo, cloud_hi, cl.g + n);

		float rm = cm * (1.0 - smoothstep(cloud_hi, cloud_hi + 0.5, cl.r + n));
		float rt = ct * (1.0 - smoothstep(cloud_hi, cloud_hi + 0.5, cl.g + n));
		o = over(o, theirs_col.rgb, (ct * cloud_alpha + rt * cloud_rim) * cloud_k * nk);
		o = over(o, ours_col.rgb, (cm * cloud_alpha + rm * cloud_rim) * cloud_k * nk);
	}
	if (bands_on > 0.5) {

		if (fresh > 0.004) {
			float w = fresh_alpha * smoothstep(0.0, 1.0, fresh);
			if (am > 0.0) o = over(o, ours_col.rgb, w * smoothstep(0.0, 0.25, am));
			if (at > 0.0) o = over(o, theirs_col.rgb, w * smoothstep(0.0, 0.25, at));
		}
		float aa = 0.8;

		vec3 gl_m = mix(ours_col.rgb, vec3(1.0), 0.35);
		vec3 gl_t = mix(theirs_col.rgb, vec3(1.0), 0.35);
		float lift = 1.0 + fresh * 1.2;
		float gw = glow_px * lift;
		float glm = (dm > band_px) ? exp(-3.0 * (dm - band_px) / max(gw, 0.5)) * step(0.0, am) : 0.0;
		float glt = (dt > band_px) ? exp(-3.0 * (dt - band_px) / max(gw, 0.5)) * step(0.0, at) : 0.0;
		o = over(o, gl_t, glt * glow_alpha * nk);
		o = over(o, gl_m, glm * glow_alpha * nk);
		float bm = smoothstep(-aa, aa, dm) * smoothstep(band_px + aa, band_px - aa, dm);
		float bt = smoothstep(-aa, aa, dt) * smoothstep(band_px + aa, band_px - aa, dt);
		vec3 cbm = mix(ours_col.rgb, vec3(1.0), fresh * 0.30);
		vec3 cbt = mix(theirs_col.rgb, vec3(1.0), fresh * 0.30);
		o = over(o, cbt, bt * band_alpha);
		o = over(o, cbm, bm * band_alpha);

		float meet = smoothstep(-1.5, 0.5, dm) * smoothstep(-1.5, 0.5, dt);
		float seam = (1.0 - smoothstep(0.0, 1.1, min(abs(dm), abs(dt)))) * meet;
		o = over(o, vec3(0.98, 0.98, 0.96), seam * seam_alpha);
	}
	}
	COLOR = vec4(o.rgb, o.a) * COLOR;
}
