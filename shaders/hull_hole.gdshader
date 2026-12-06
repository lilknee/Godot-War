shader_type spatial;
























render_mode blend_mix, depth_prepass_alpha, cull_back;

global uniform float veh_clock;

uniform float radius = 1.2;
uniform float depth = 1.3;
uniform float halo = 0.9;


uniform float hot : hint_range(0.0, 1.0) = 1.0;
uniform float born = 0.0;
uniform float burn_time = 120.0;
uniform float seed = 0.0;

uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform vec3 soot : source_color = vec3(0.040, 0.036, 0.033);
uniform vec3 char_col : source_color = vec3(0.10, 0.080, 0.066);
uniform vec3 steel : source_color = vec3(0.34, 0.33, 0.31);
uniform vec3 burnt_paint : source_color = vec3(0.26, 0.19, 0.13);
uniform vec3 ash : source_color = vec3(0.42, 0.40, 0.38);
uniform vec3 snow_tint : source_color = vec3(0.86, 0.88, 0.92);
uniform vec3 glow_col : source_color = vec3(1.0, 0.40, 0.09);
uniform float glow_energy : hint_range(0.0, 12.0) = 2.2;

varying vec3 lp;

void vertex() {
	lp = VERTEX;
}

float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x),
		mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * vn(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = lp.xz;
	float r = length(p);
	vec2 ring = r > 1e-4 ? p / r : vec2(1.0, 0.0);

	float tear = (fbm(ring * 1.6 + seed * 13.0) - 0.5) * 0.24
		+ (vn(ring * 11.0 + seed * 7.0) - 0.5) * 0.12;
	float rr = radius * (1.0 + tear);
	float burnt = clamp((veh_clock - born) / max(burn_time, 1.0), 0.0, 1.0);

	float heat = hot * (1.0 - smoothstep(0.0, 1.0, burnt));
	float t = veh_clock + seed * 31.0;
	float flick = 0.72 + 0.28 * sin(t * 11.0) * sin(t * 7.3 + 1.7) + 0.12 * sin(t * 23.0);

	vec3 alb;
	vec3 em = vec3(0.0);


	vec3 dim = vec3(0.0);
	float a = 1.0;
	float rough = 0.95;
	float spec = 0.5;
	if (r < rr) {

		vec3 dw = mat3(INV_VIEW_MATRIX) * (-VIEW);
		vec3 d = normalize(transpose(mat3(MODEL_MATRIX)) * dw);
		vec2 dxz = d.xz;
		float qa = max(dot(dxz, dxz), 1e-5);
		float qb = 2.0 * dot(p, dxz);
		float qc = dot(p, p) - radius * radius;





		float tt = max((-qb + sqrt(max(qb * qb - 4.0 * qa * qc, 0.0))) / (2.0 * qa), 0.0);
		float down = max(-tt * d.y, 0.0);
		float lip = 1.0 - smoothstep(0.0, 0.07, rr - r);
		if (down < depth) {

			vec2 wp = p + dxz * tt;
			float wa = atan(wp.y, wp.x);
			float streak = vn(vec2(wa * 9.0 + seed, down * 2.5));
			float k = down / depth;
			dim = mix(char_col, soot, k) * mix(0.75, 1.15, streak) * (1.0 - 0.8 * k) * 0.16;


			em = glow_col * heat * flick * pow(max(k, 0.0), 2.4) * 0.22;
		} else {

			vec2 fp = p + dxz * (depth / max(-d.y, 1e-3));


			float bed = smoothstep(0.55, 0.85, vn(fp * 1.4 + seed * 5.0));
			float ember = bed * smoothstep(0.86, 0.97, vn(fp * 11.0 + seed * 3.0 + vec2(0.0, t * 0.12)));
			dim = soot * 0.05;
			em = glow_col * heat * flick * (0.06 * bed + 1.3 * ember);
		}


		alb = steel * 0.7 * lip;
		dim *= 1.0 - lip;

		em += glow_col * lip * hot * (1.0 - smoothstep(0.0, 0.25, burnt)) * 0.18 * flick;
		rough = mix(0.98, 0.6, lip);


		spec = 0.5 * lip;
	} else if (r < rr + halo) {

		float h = (r - rr) / halo;
		float n = fbm(p * 1.9 + seed * 5.0);
		float cover = 1.0 - smoothstep(0.30 + 0.45 * n, 1.0, h);
		vec3 c = mix(soot, char_col, smoothstep(0.15, 0.6, h + (n - 0.5) * 0.4));
		c = mix(c, burnt_paint, smoothstep(0.5, 0.95, h + (n - 0.5) * 0.3) * 0.7);
		float g = h21(floor(p * 22.0) + seed);
		float speck = step(0.93, g);
		float flake = step(0.88, vn(p * 9.0 + seed * 11.0));
		c = mix(c, ash, speck * 0.8 + flake * 0.25);
		c = mix(c, soot * 0.5, step(g, 0.05) * 0.8);

		float glow = step(0.975, vn(p * 13.0 + seed * 2.0)) * (1.0 - smoothstep(0.0, 0.25, h));
		em = glow_col * glow * hot * (1.0 - smoothstep(0.0, 0.25, burnt)) * flick * 0.6;

		float s = snow * (1.0 - hot) * smoothstep(0.55, 0.75, fbm(p * 1.3 + 17.0) + h * 0.3);
		alb = mix(c, snow_tint, s);
		a = cover * 0.96;
		rough = mix(0.97, 0.9, s);
	} else {
		discard;
	}
	ALBEDO = alb;
	ROUGHNESS = rough;
	SPECULAR = spec;
	METALLIC = 0.0;

	vec3 lit_self = em * glow_energy + dim;
	EMISSION = lit_self.r + lit_self.g + lit_self.b < 32.0 ? lit_self : vec3(0.0);
	ALPHA = a;
}
