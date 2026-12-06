





uniform vec3 centre = vec3(0.0);

uniform float front = 1.0;

uniform float fire_r = 3.0;

uniform float width = 2.0;

uniform float edge = 0.4;

uniform float density = 0.2;

uniform float breakup = 0.0;

uniform float lobes = 0.07;

uniform float fluff_scale = 2.4;
uniform float seed = 0.0;




uniform float surge = 0.0;
uniform float surge_h = 22.0;



uniform float map_half = 1e6;



uniform float cap_thin = 0.0;


float hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}


float vnoise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float n000 = hash31(i);
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(n000, n100, f.x), mix(n010, n110, f.x), f.y),
			mix(mix(n001, n101, f.x), mix(n011, n111, f.x), f.y), f.z);
}


float fluff(vec3 p) {
	float v = vnoise3(p) * 0.55;
	v += vnoise3(p * 2.07 + vec3(4.1, 1.7, 8.3)) * 0.3;
	v += vnoise3(p * 4.31 + vec3(9.2, 5.5, 2.9)) * 0.15;
	return v;
}




float front_at(vec3 dir) {
	float coarse = vnoise3(dir * 2.3 + vec3(seed * 0.37, seed * 0.11, seed * 0.23));
	return front * (1.0 + (coarse - 0.5) * 2.0 * lobes);
}




float shell_density(vec3 q, out vec3 dir, out float fl) {
	float r = max(length(q), 0.001);
	dir = q / r;
	fl = 0.5;
	float rf = front_at(dir);
	float d = rf - r;
	if (d < -edge) {
		return 0.0;
	}

	float rise = smoothstep(-edge, edge * 0.6, d);
	float body = exp(-max(d, 0.0) / max(width, 0.05));

	float hot = smoothstep(fire_r, fire_r * 1.35 + 0.5, r);



	if (surge > 0.5) {
		float hgt = q.y;
		vec3 w = q + centre;
		float off_map = max(abs(w.x), abs(w.z)) - map_half;
		if (hgt > surge_h * 5.0 || hgt < -2.0 || off_map > 14.0) {
			return 0.0;
		}
		float low = exp(-max(hgt, 0.0) / surge_h);
		float fs = fluff(q / fluff_scale + vec3(seed, seed * 0.7, -seed * 0.3));
		fl = fs;
		float up = clamp(hgt / (surge_h * 3.0), 0.0, 1.0);
		float thr = mix(0.18, 0.62, up) + breakup * 0.25;
		float billow = smoothstep(thr - 0.1, thr + 0.16, fs);
		float on_map = 1.0 - smoothstep(-14.0, 14.0, off_map);
		return density * rise * body * hot * low * billow * on_map;
	}

	float foot = mix(1.3, 0.85, smoothstep(0.0, 0.7, dir.y))
			* (1.0 - cap_thin * smoothstep(0.05, 0.75, dir.y));


	float f = fluff(q / fluff_scale + vec3(seed, seed * 0.7, -seed * 0.3));
	fl = f;
	float thr = mix(0.36, 0.8, breakup);
	float damp = smoothstep(thr - 0.08, thr + 0.14, f);


	float sheet = exp(-max(d, 0.0) / max(width * 0.22, 0.05)) * (1.0 - breakup);
	damp = mix(damp, 1.0, sheet);
	return density * rise * body * hot * foot * damp;
}
