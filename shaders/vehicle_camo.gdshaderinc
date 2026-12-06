








































uniform int camo_style = 0;
uniform bool camo_ok = false;


uniform bool camo_daub = false;
uniform float camo_flat = 0.0;



uniform float camo_ref = 0.12;
uniform float camo_scale = 1.0;

uniform vec3 camo_blue_a : source_color = vec3(0.205, 0.240, 0.158);
uniform vec3 camo_blue_b : source_color = vec3(0.215, 0.162, 0.108);
uniform vec3 camo_blue_c : source_color = vec3(0.040, 0.040, 0.036);

uniform vec3 camo_red_a : source_color = vec3(0.160, 0.190, 0.112);
uniform vec3 camo_red_b : source_color = vec3(0.340, 0.280, 0.170);
uniform vec3 camo_red_c : source_color = vec3(0.036, 0.036, 0.032);


uniform vec3 camo_reb_a : source_color = vec3(0.130, 0.150, 0.080);
uniform vec3 camo_reb_b : source_color = vec3(0.170, 0.125, 0.075);
uniform vec3 camo_reb_c : source_color = vec3(0.210, 0.200, 0.130);


uniform float camo_keep = 0.22;

uniform float camo_rough = 0.80;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
uniform vec4 camo_hull = vec4(0.0);
#else

instance uniform vec4 camo_hull : instance_index(3) = vec4(0.0);
#endif



float camo_fbm(vec3 p) {
	return coat_noise(p) * 0.64 + coat_noise(p * 2.07 + 11.3) * 0.36;
}


float camo_step(float t, float n) {
	float w = max(fwidth(n) * 0.75, 1e-4);
	return smoothstep(t - w, t + w, n);
}



vec3 camo_tone(vec3 mp, int scheme, float seed, out float keep_old) {
	keep_old = 0.0;
	vec3 s = vec3(seed * 71.3, seed * 37.9, seed * 53.1);
	if (scheme == 1) {


		vec3 p = mp / (1.6 * camo_scale) + s;
		p += vec3(coat_noise(p * 0.8 + 5.1) - 0.5, 0.0, coat_noise(p * 0.8 + 9.7) - 0.5) * 1.1;
		float brown = camo_step(0.565, camo_fbm(p));
		float black = camo_step(0.645, camo_fbm(p * 1.31 + 19.7));
		return mix(mix(camo_blue_a, camo_blue_b, brown), camo_blue_c, black);
	} else if (scheme == 2) {

		vec3 p = vec3(mp.x / 1.25, mp.y / 1.25, mp.z / 2.9) / camo_scale + s;
		float sand = camo_step(0.565, camo_fbm(p));
		float black = camo_step(0.640, camo_fbm(p * vec3(1.4, 1.4, 1.1) + 31.3));
		return mix(mix(camo_red_a, camo_red_b, sand), camo_red_c, black);
	}


	float ang = seed * 6.2832;
	vec2 dir = vec2(cos(ang), sin(ang));
	vec3 q = vec3(dot(mp.xz, dir), mp.y, dot(mp.xz, vec2(-dir.y, dir.x)));
	vec3 p = vec3(q.x / 2.6, q.y / 0.9, q.z / 0.9) / camo_scale + s;
	float dry = coat_noise(mp * 7.0 + s) * 0.10;
	float green = smoothstep(0.50, 0.56, camo_fbm(p) + dry);
	float brown = smoothstep(0.58, 0.64, camo_fbm(p * 1.2 + 7.7) + dry);
	keep_old = (1.0 - green) * (1.0 - brown);
	return mix(mix(camo_reb_c, camo_reb_a, green), camo_reb_b, brown);
}





float camo_paint(vec3 mp, vec3 lo, float ref, inout vec3 alb) {
	int scheme = int(camo_hull.x + 0.5);
	if (camo_style == 0 || !camo_ok || scheme == 0) {
		return 0.0;
	}
	float L = dot(alb, vec3(0.2126, 0.7152, 0.0722));
	float Lb = dot(lo, vec3(0.2126, 0.7152, 0.0722));
	float keep_old;
	vec3 tone = camo_tone(mp, scheme, camo_hull.y, keep_old);
	float det;
	float mask;
	if (camo_flat > 0.5) {

		det = (0.90 + 0.20 * coat_noise(mp * 6.0 + 3.0))
			* pow(clamp(L / max(camo_ref, 1e-3), 0.2, 2.5), 0.35);
		mask = 1.0;
	} else {
		det = clamp(pow(L / max(Lb, 1e-4), 0.9), 0.55, 1.5)
			* pow(clamp(Lb / max(ref, 1e-3), 0.35, 2.2), camo_keep);




		mask = smoothstep(0.006, 0.022, Lb) * (1.0 - smoothstep(0.70, 0.90, Lb));
	}
	vec3 painted = tone * det;
	if (camo_daub) {




		vec3 sd = vec3(camo_hull.y * 71.3, camo_hull.y * 37.9, camo_hull.y * 53.1);
		float Lp = dot(alb, vec3(0.2126, 0.7152, 0.0722));
		vec3 dull = mix(vec3(Lp), alb, 0.72) * (1.0 - 0.32 * smoothstep(0.25, 0.75, Lp));
		dull = mix(dull, vec3(0.30, 0.27, 0.20) * (0.8 + 0.4 * Lp), 0.18);
		float mud = (1.0 - smoothstep(0.20, 0.95,
				mp.y + (camo_fbm(mp * vec3(2.2, 1.2, 2.2) + sd) - 0.5) * 0.7))
			* smoothstep(0.35, 0.55, camo_fbm(mp * 3.5 + sd + 9.0) + 0.12);
		vec3 dirt = vec3(0.105, 0.085, 0.058) * (0.85 + 0.3 * coat_noise(mp * 9.0 + 3.0));
		float s = clamp(camo_hull.z, 0.0, 1.0) * mask;
		alb = mix(alb, dull, s);
		alb = mix(alb, dirt, mud * 0.9 * s);
		return mud * 0.9 * s;
	}
	if (scheme == 3) {



		float was = camo_flat > 0.5 ? 1.0
			: pow(clamp(Lb / max(ref, 1e-3), 0.3, 2.5), 0.5);
		painted = mix(painted, camo_reb_c * det * was, keep_old);
	}
	float k = mask * clamp(camo_hull.z, 0.0, 1.0);
	alb = mix(alb, painted, k);
	return k;
}
