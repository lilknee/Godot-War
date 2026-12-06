shader_type spatial;





















render_mode unshaded, blend_premul_alpha, depth_draw_never, depth_test_disabled, cull_back,
		shadows_disabled, fog_disabled;


uniform vec3 core = vec3(1.0, 1.0, 1.0);
uniform vec3 crack_color = vec3(1.0, 0.32, 0.06);

uniform float energy = 8.0;

uniform float boil = 0.0;

uniform float cover = 1.0;

uniform float t = 0.0;
uniform float seed = 0.0;

varying vec3 v_obj;


void vertex() {
	v_obj = VERTEX;
}


float hash31(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}


float vnoise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash31(i), hash31(i + vec3(1.0, 0.0, 0.0)), f.x),
			mix(hash31(i + vec3(0.0, 1.0, 0.0)), hash31(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(hash31(i + vec3(0.0, 0.0, 1.0)), hash31(i + vec3(1.0, 0.0, 1.0)), f.x),
			mix(hash31(i + vec3(0.0, 1.0, 1.0)), hash31(i + vec3(1.0, 1.0, 1.0)), f.x), f.y), f.z);
}


float fbm(vec3 p) {
	float v = vnoise3(p) * 0.5;
	v += vnoise3(p * 2.03 + vec3(3.1, 7.7, 1.3)) * 0.27;
	v += vnoise3(p * 4.11 + vec3(8.4, 2.2, 5.9)) * 0.15;
	v += vnoise3(p * 8.37 + vec3(1.9, 6.1, 9.4)) * 0.08;
	return v;
}


void fragment() {
	vec3 n = normalize(v_obj);

	float mu = clamp(dot(NORMAL, VIEW), 0.0, 1.0);


	vec3 p = n * 2.6 + vec3(seed * 0.37, seed * 0.11, seed * 0.23);
	float warp = fbm(p + vec3(0.0, -t * 0.45, t * 0.12));
	float cells = fbm(p * 2.1 + vec3(warp * 1.6) + vec3(0.0, -t * 0.3, 0.0));
	float lit = smoothstep(0.34, 0.66, cells);



	float limb = mix(mix(1.0, 1.15, 1.0 - mu), 0.45 + 0.55 * pow(mu, 0.7), boil);
	vec3 col = mix(core, mix(crack_color, core, lit), boil);
	float lum = mix(1.0, mix(0.3, 1.3, lit), boil) * limb;

	float edge = smoothstep(0.0, 0.22, mu);
	float a = clamp(cover * edge, 0.0, 1.0);


	ALBEDO = col * energy * lum * edge * max(a, 0.25 * edge);
	ALPHA = a;
}
