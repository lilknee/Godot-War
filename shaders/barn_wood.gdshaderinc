


uniform vec3 tint : source_color = vec3(1.0, 1.0, 1.0);
uniform float bump : hint_range(0.0, 3.0) = 1.15;

uniform float vary : hint_range(0.0, 0.5) = 0.13;
uniform float renewed : hint_range(0.0, 0.3) = 0.05;
uniform vec3 new_col : source_color = vec3(0.70, 0.56, 0.39);

uniform float bleach : hint_range(0.0, 1.0) = 0.35;
uniform vec3 bleach_col : source_color = vec3(0.60, 0.59, 0.56);

uniform float eave_y = 4.0;
uniform float eave_band = 1.1;

uniform float foot_h = 0.95;
uniform float foot_dark : hint_range(0.0, 1.0) = 0.45;
uniform vec3 foot_col : source_color = vec3(0.34, 0.29, 0.23);
uniform float green : hint_range(0.0, 1.0) = 0.35;
uniform vec3 algae : source_color = vec3(0.20, 0.25, 0.13);

uniform float board_foot = 0.46;

uniform vec3 rails = vec3(0.78, 2.05, 3.30);
uniform float rust : hint_range(0.0, 1.0) = 0.55;
uniform vec3 rust_col : source_color = vec3(0.30, 0.15, 0.07);

uniform float dust : hint_range(0.0, 1.0) = 0.0;
uniform vec3 dust_col : source_color = vec3(0.70, 0.60, 0.46);

uniform float ledge_snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_col : source_color = vec3(0.86, 0.89, 0.94);

uniform float inside : hint_range(0.0, 1.0) = 0.0;
uniform vec3 inside_col : source_color = vec3(0.96, 0.89, 0.79);

uniform float girts : hint_range(0.0, 1.0) = 0.0;


uniform float shade_ao : hint_range(0.0, 1.0) = 0.62;

uniform float ghost : hint_range(0.0, 1.0) = 1.0;


uniform float base_y = 0.0;

varying vec3 v_world;
varying vec3 v_wn;
varying vec3 v_grain;
varying vec3 v_tint;


float lum(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}




vec3 nail_row(vec3 alb, float ry, float y, float lf, float bw, float rnd, float r_ix, float tone) {
	if (ry <= 0.0 || y > ry + 0.03 || y < ry - 0.75) {
		return alb;
	}
	for (int s = 0; s < 2; s++) {
		float nx = s == 0 ? 0.24 : 0.76;
		float off = (lf - nx) * bw;
		float head = 1.0 - smoothstep(0.004, 0.009, length(vec2(off, y - ry)));
		alb = mix(alb, vec3(0.10, 0.08, 0.07), head * 0.9);
		float runs = hash12(vec2(rnd * 91.0 + r_ix, float(s))) * 0.6 + 0.1;
		float down = clamp((ry - y) / runs, 0.0, 1.0);
		float width = 0.006 + 0.010 * down;
		float line = (1.0 - smoothstep(width * 0.5, width, abs(off + sin(y * 23.0) * 0.002)))
				* (1.0 - down) * step(y, ry);
		alb = mix(alb, rust_col * (0.8 + 0.6 * tone), line * rust * 0.7);
	}
	return alb;
}




vec3 girt(vec3 alb, float y, float ry) {
	float d = y - ry;
	float band = 1.0 - smoothstep(0.068, 0.078, abs(d));
	alb = mix(alb, alb * vec3(0.80, 0.72, 0.62) + vec3(0.02, 0.015, 0.01), band);
	alb *= 1.0 + 0.22 * band * smoothstep(0.035, 0.07, d);
	alb *= 1.0 - 0.5 * (1.0 - smoothstep(0.0, 0.05, -d - 0.078)) * step(d, -0.078);
	return alb;
}



void wood_surface(vec3 p_world, vec3 n_in, vec3 grain_in, vec3 tint_in, float y_base, out vec3 alb_out,
		out float rough_out, out vec3 n_out, out float ao_out) {
	vec3 wn = normalize(n_in);

	vec3 ga = abs(grain_in);
	vec3 g = ga.y >= max(ga.x, ga.z) ? vec3(0.0, sign(grain_in.y), 0.0)
			: (ga.x >= ga.z ? vec3(sign(grain_in.x), 0.0, 0.0) : vec3(0.0, 0.0, sign(grain_in.z)));
	float end_grain = smoothstep(0.55, 0.85, abs(dot(wn, g)));
	vec3 t = cross(g, wn);
	if (dot(t, t) < 0.04) {

		t = abs(wn.y) > 0.5 ? vec3(1.0, 0.0, 0.0) : normalize(cross(vec3(0.0, 1.0, 0.0), wn));
		g = normalize(cross(wn, t));
	}
	t = normalize(t);
	float u = dot(p_world, t);
	float v = dot(p_world, g);

	float salt = dot(floor(wn * 1.5 + 0.5), vec3(17.0, 5.0, 3.0));
	vec4 a;
	vec4 nr;
	float rnd;
	float lf;
	float bw;
	board_read(u, v, salt, a, nr, rnd, lf, bw);

	vec3 alb = a.rgb * tint * tint_in;
	float rough = nr.b;
	float ao_tex = nr.a;
	float y = p_world.y - y_base;
	float up = wn.y;

	alb *= 1.0 + (rnd - 0.5) * 2.0 * vary;
	float fresh = step(1.0 - renewed, fract(rnd * 7.31 + 0.13));
	alb = mix(alb, new_col * (0.75 + 0.5 * lum(a.rgb)) * (0.85 + 0.3 * fract(rnd * 3.7)), fresh * 0.72);

	alb *= 1.0 - 0.35 * end_grain;

	float stand = 1.0 - smoothstep(0.55, 0.9, abs(up));
	float outside = 1.0 - inside;
	float foot = 0.0;
	if (outside > 0.0 && stand > 0.0) {
		float along = u;

		float under = smoothstep(eave_y - eave_band, eave_y - 0.15, y);
		float sun = bleach * (1.0 - under) * (0.65 + 0.35 * vnoise(vec2(along * 0.4, y * 0.3) + 4.1)) * (1.0 - fresh * 0.7);
		alb = mix(alb, bleach_col * (0.55 + 0.9 * lum(alb)), sun);
		alb = mix(alb, alb * vec3(1.06, 0.97, 0.86), under * 0.5);

		float edge = foot_h * (0.65 + 0.7 * vnoise(vec2(along * 1.1, 2.3)));
		foot = 1.0 - smoothstep(edge * 0.25, edge, y);
		float wet = foot * foot_dark * (0.75 + 0.25 * vnoise(vec2(along * 4.1, y * 3.0)));
		alb = mix(alb, alb * foot_col * 2.2, wet);
		float alg = foot * green * smoothstep(0.35, 0.75, vnoise(vec2(along * 2.3, y * 1.7) + 7.7));
		alb = mix(alb, algae * (0.7 + 0.6 * lum(a.rgb)), alg * 0.85);
		rough = mix(rough, 0.6, wet * 0.5);

		float bend = board_foot + 0.05 * hash12(vec2(floor(u / max(bw, 0.05)), 3.3)) + 0.03 * vnoise(vec2(u * 9.0, 1.0));
		float below = 1.0 - smoothstep(bend - 0.012, bend, y);
		alb = mix(alb, alb * 0.25, below * step(y, board_foot + 0.12) * step(0.5, 1.0 - end_grain));

		float tone = lum(a.rgb);
		alb = nail_row(alb, rails.x, y, lf, bw, rnd, 0.0, tone);
		alb = nail_row(alb, rails.y, y, lf, bw, rnd, 1.0, tone);
		alb = nail_row(alb, rails.z, y, lf, bw, rnd, 2.0, tone);

		if (dust > 0.0) {
			float low = 1.0 - smoothstep(0.25, 0.6, a.a);
			float d = dust * clamp(low * 0.6 + (1.0 - smoothstep(0.0, 0.8, y)) * 0.8, 0.0, 1.0);
			alb = mix(alb, dust_col * (0.85 + 0.3 * vnoise(vec2(u * 3.0, y * 3.0))), d * 0.7);
		}

		if (overgrowth > 0.0) {
			overgrow(alb, rough, along, y, up, p_world.xz);
		}
	}

	alb = mix(alb, alb * inside_col, inside);
	if (inside > 0.5 && girts > 0.5 && stand > 0.5) {
		alb = girt(alb, y, rails.x);
		alb = girt(alb, y, rails.y);
		alb = girt(alb, y, rails.z);
	}

	float lie = ledge_snow * outside * smoothstep(0.6, 0.9, up) * (0.7 + 0.3 * vnoise(p_world.xz * 6.0));
	alb = mix(alb, snow_col, lie);
	rough = mix(rough, 0.8, lie);

	alb_out = alb;
	rough_out = clamp(max(rough, 0.72), 0.0, 1.0);
	vec2 nxy = (nr.rg * 2.0 - 1.0) * bump * (1.0 - lie * 0.8);
	n_out = normalize(wn + t * nxy.x + g * nxy.y);
	ao_out = clamp(mix(1.0, ao_tex, 0.85) * (1.0 - stand * (1.0 - shade_ao)) * (1.0 - foot * 0.08), 0.18, 1.0);
}
