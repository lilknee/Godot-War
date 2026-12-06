shader_type spatial;
render_mode cull_back;







uniform float strand_scale : hint_range(1.0, 40.0) = 20.0;
uniform float strand_stretch : hint_range(1.0, 20.0) = 7.0;
uniform float strand_contrast : hint_range(0.0, 1.0) = 0.55;
uniform float clump_contrast : hint_range(0.0, 1.0) = 0.30;
uniform float gold_glint : hint_range(0.0, 1.0) = 0.35;
uniform float bump_strength : hint_range(0.0, 1.0) = 0.35;

varying vec3 wpos;
varying vec3 wnrm;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}


float straw(vec2 p) {
	vec2 q = vec2(p.x * strand_scale, p.y * strand_scale / strand_stretch);

	q.x += 0.8 * vnoise(vec2(p.x * 2.0, p.y * 1.3));
	float a = vnoise(q);
	float b = vnoise(q * vec2(2.3, 1.7) + 17.0);
	float blade = smoothstep(0.62, 0.95, vnoise(q * vec2(3.1, 0.9) + 41.0));
	return clamp(a * 0.55 + b * 0.30 + blade * 0.45, 0.0, 1.0);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = normalize(wnrm);
	vec3 w = abs(n);
	w = pow(w, vec3(4.0));
	w /= (w.x + w.y + w.z + 1e-4);
	float sx = straw(vec2(wpos.z, wpos.y));
	float sz = straw(vec2(wpos.x, wpos.y));


	float ang = vnoise(wpos.xz * 0.9) * 6.2832;
	vec2 rp = mat2(vec2(cos(ang), sin(ang)), vec2(-sin(ang), cos(ang))) * wpos.xz;
	float sy = straw(rp * vec2(1.0, 0.5));
	float s = sx * w.x + sy * w.y + sz * w.z;

	float clump = vnoise(wpos.xz * 1.6 + vec2(0.0, wpos.y * 2.2)) * 0.6
		+ vnoise(wpos.xy * 3.1 + wpos.z) * 0.4;

	vec3 base = COLOR.rgb;
	float lum = dot(base, vec3(0.299, 0.587, 0.114));
	float sat = max(base.r, max(base.g, base.b)) - min(base.r, min(base.g, base.b));

	float snow = smoothstep(0.55, 0.72, lum) * (1.0 - smoothstep(0.10, 0.22, sat));
	float k = mix(1.0, 0.15, snow);

	float shade = 1.0 + (s - 0.5) * 2.0 * strand_contrast * k + (clump - 0.5) * 2.0 * clump_contrast * k;
	vec3 col = base * shade;

	float glint = smoothstep(0.72, 0.95, s) * gold_glint * k;
	col = mix(col, vec3(0.78, 0.63, 0.34), glint);
	ALBEDO = clamp(col, 0.0, 1.0);
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;



	float bs = bump_strength * k;
	vec3 dpdx = dFdx(VERTEX);
	vec3 dpdy = dFdy(VERTEX);
	float dsx = dFdx(s);
	float dsy = dFdy(s);
	vec3 r1 = cross(dpdy, NORMAL);
	vec3 r2 = cross(NORMAL, dpdx);
	float det = dot(dpdx, r1);
	vec3 grad = sign(det) * (dsx * r1 + dsy * r2);
	NORMAL = normalize(abs(det) * NORMAL - bs * 0.02 * grad);
}
