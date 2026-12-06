


























































uniform int coat_kind = 0;
uniform float coat_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec3 coat_tint : source_color = vec3(0.86, 0.88, 0.92);

uniform float coat_unit = 1.0;
uniform float coat_cell = 0.62;
uniform float coat_low_m = 1.15;




global uniform float veh_clock;

#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
uniform float coat_loss = 0.0;


uniform vec4 coat_shake = vec4(-1.0e9, 0.0, 0.0, 0.0);
uniform vec4 scar0 = vec4(0.0);
uniform vec4 scar1 = vec4(0.0);
uniform vec4 scar2 = vec4(0.0);
uniform vec4 scar3 = vec4(0.0);

uniform vec4 gear_cut = vec4(0.0);
uniform vec4 flat_a = vec4(0.0);
uniform vec4 flat_b = vec4(0.0);
#else
instance uniform vec4 coat_shake : instance_index(5) = vec4(-1.0e9, 0.0, 0.0, 0.0);
instance uniform float coat_loss : instance_index(8) = 0.0;
instance uniform vec4 scar0 : instance_index(9) = vec4(0.0);
instance uniform vec4 scar1 : instance_index(10) = vec4(0.0);
instance uniform vec4 scar2 : instance_index(11) = vec4(0.0);
instance uniform vec4 scar3 : instance_index(12) = vec4(0.0);
instance uniform vec4 gear_cut : instance_index(13) = vec4(0.0);
instance uniform vec4 flat_a : instance_index(14) = vec4(0.0);
instance uniform vec4 flat_b : instance_index(15) = vec4(0.0);
#endif




const float COAT_SHAKE_V = 14.0;
const float COAT_SHAKE_LIFT = 0.55;
const float COAT_SHAKE_SLIDE = 0.75;
const float COAT_SHAKE_MAX = 1.8;



const float COAT_SHAKE_JOLT = 0.3;
const float COAT_SHAKE_KICK = 0.1;

const float COAT_BUMP_M = 0.045;

float coat_hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float coat_noise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(coat_hash3(i), coat_hash3(i + vec3(1.0, 0.0, 0.0)), f.x),
			mix(coat_hash3(i + vec3(0.0, 1.0, 0.0)), coat_hash3(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(coat_hash3(i + vec3(0.0, 0.0, 1.0)), coat_hash3(i + vec3(1.0, 0.0, 1.0)), f.x),
			mix(coat_hash3(i + vec3(0.0, 1.0, 1.0)), coat_hash3(i + vec3(1.0, 1.0, 1.0)), f.x), f.y),
		f.z);
}







vec3 coat_scar(vec4 s, vec3 mp) {
	if (s.w <= 0.0) {
		return vec3(0.0);
	}
	bool gouge = s.w >= 100.0;
	float reach = gouge ? s.w - 100.0 : s.w;
	vec3 dv = mp - s.xyz;
	float d = length(dv) / max(reach, 1e-3);
	if (d >= 1.0) {
		return vec3(0.0);
	}
	float n = coat_noise(mp * 9.0 + s.xyz * 3.0);
	if (gouge) {
		float scrape = 1.0 - smoothstep(0.25 + 0.35 * n, 0.95, d);
		return vec3(0.0, scrape, 0.0);
	}

	float rays = coat_noise(normalize(dv + vec3(1e-4)) * 3.7 + s.xyz * 1.3);
	float soot = 1.0 - smoothstep(0.22 + 0.3 * (n - 0.5), 1.0, d);
	soot = max(soot, (1.0 - smoothstep(0.15, 1.0, d)) * smoothstep(0.52, 0.78, rays) * 0.9);
	float ring = smoothstep(0.16, 0.30, d) * (1.0 - smoothstep(0.40, 0.62 + 0.18 * n, d));
	float n2 = coat_noise(mp * 26.0 + 5.0);
	float hole = 1.0 - smoothstep(0.09 + 0.07 * n2, 0.15 + 0.07 * n2, d);
	return vec3(soot, ring, hole);
}




vec3 coat_field(vec3 mp) {
	return vec3(
		coat_noise(mp / coat_cell),
		coat_noise(mp / (coat_cell * 0.31) + 7.0),
		coat_noise(mp * 14.0 + 3.0));
}





float coat_cover(float cov, float up, float low, vec3 f, float streak, out vec3 tint) {
	float s = 0.0;
	tint = coat_tint;
	if (coat_kind == 2) {





		float drift = f.x * 0.56 + f.y * 0.30 + f.z * 0.14;
		float lie = smoothstep(0.58, 0.96, up);



		float t = 1.0 - cov * 0.76;
		float thick = smoothstep(t - 0.02, t + 0.16, drift * 0.82 + lie * 0.18);
		s = lie * thick;


		float dust = smoothstep(0.35, 0.72, up) * (1.0 - lie)
			* smoothstep(0.42, 0.78, f.y * 0.55 + f.z * 0.45) * 0.55
			* smoothstep(0.45, 0.85, cov);
		s = max(s, dust);
		tint = mix(vec3(0.72, 0.78, 0.90), coat_tint * (0.93 + 0.10 * f.z),
			smoothstep(0.10, 0.62, s));
	} else if (coat_kind == 1 || coat_kind == 3) {




		float film = f.x * 0.55 + f.y * 0.25 + streak * 0.20;
		float top = smoothstep(0.35, 0.92, up);
		float veil = cov * (0.18 + 0.28 * top + 0.22 * low) * (0.7 + 0.3 * film);
		float want = cov * (0.25 + 0.32 * low + 0.35 * top);
		float patch = smoothstep(1.0 - want, 1.0 - want + 0.5, film + 0.12);
		s = clamp(veil + patch * 0.45, 0.0, 0.85);
		tint = coat_tint * (0.96 + 0.06 * f.z);
	}
	return s;
}







float coat_fragment(vec3 lpos, vec3 wpos, vec3 wn_vertex, inout vec3 alb, inout float rough,
		out vec3 bump) {
	vec3 mp = lpos * coat_unit;
	bump = vec3(0.0);





	vec3 dp1 = dFdx(wpos);
	vec3 dp2 = dFdy(wpos);
	vec3 wn = cross(dp1, dp2);
	wn = dot(wn, wn) > 1e-12 ? normalize(wn) : wn_vertex;
	if (dot(wn, wn_vertex) < 0.0) {
		wn = -wn;
	}
	vec3 sc = max(max(coat_scar(scar0, mp), coat_scar(scar1, mp)),
		max(coat_scar(scar2, mp), coat_scar(scar3, mp)));
	float burn = sc.x;
	float ring = sc.y;
	float hole = sc.z;
	float s = 0.0;
	float lift = 0.0;
	float loose = 0.0;
	vec3 f = vec3(0.0);
	vec3 tint = coat_tint;

	vec3 was = coat_tint;
	if (coat_kind != 0) {
		f = coat_field(mp);
		float streak = coat_kind == 2 ? 0.0
			: coat_noise(vec3(mp.x * 3.4, mp.y * 0.5, mp.z * 3.4) + 3.0);
		float up = clamp(wn.y, 0.0, 1.0);
		float low = 1.0 - smoothstep(0.15, coat_low_m, wpos.y);
		float cov = coat_amount * (1.0 - coat_loss * 0.75);
		s = coat_cover(cov, up, low, f, streak, tint);


















		float age = veh_clock - coat_shake.x;
		if (age >= 0.0 && age < COAT_SHAKE_MAX) {
			float cov_old = coat_amount * (1.0 - coat_shake.y * 0.75);
			vec2 away = mp.xz - coat_shake.zw;
			float dist = length(away);
			away = dist > 0.01 ? away / dist : vec2(0.0, 1.0);
			float kick = 1.0 - min(age / COAT_SHAKE_KICK, 1.0);
			float jolt = COAT_SHAKE_JOLT * (1.0 - kick * kick);
			float p = jolt + max(age - dist / COAT_SHAKE_V, 0.0) / COAT_SHAKE_LIFT;

			loose = smoothstep(0.0, COAT_SHAKE_JOLT, p);
			if (p < 1.0) {
				float slide = p * p * COAT_SHAKE_SLIDE;
				vec3 mp2 = mp - vec3(away.x, 0.0, away.y) * slide;
				vec3 f2 = coat_field(mp2);
				vec3 t2;
				float left_s = coat_cover(cov, up, low, f2, streak, t2);
				float gone = max(coat_cover(cov_old, up, low, f2, streak, was) - left_s, 0.0);



				vec2 perp = vec2(-away.y, away.x);
				float fizz = coat_noise(vec3(dot(mp2.xz, perp) * 26.0, mp2.y * 26.0,
					dot(mp2.xz, away) * 6.0 - age * 9.0));
				float grains = smoothstep(p * 0.9 - 0.10, p * 0.9 + 0.12, fizz);
				lift = gone * grains * (1.0 - 0.55 * p);
			}
		}
	}
	float drawn = clamp(s + lift, 0.0, 1.0);


	vec3 air = coat_kind == 2 ? vec3(0.96, 0.97, 1.0) : coat_tint * 1.12 + 0.04;
	tint = mix(tint, mix(was, air, loose), lift / max(drawn, 1e-3));
	drawn *= 1.0 - max(burn, ring);
	alb = mix(alb, tint, drawn);
	rough = mix(rough, coat_kind == 2 ? 0.90 : 0.96, drawn);
	if (coat_kind == 2) {








		float h = drawn * (1.0 + 0.55 * f.y + 0.30 * f.z);
		float hx = dFdx(h);
		float hy = dFdy(h);
		vec3 dp2perp = cross(dp2, wn);
		vec3 dp1perp = cross(wn, dp1);
		float det = dot(dp1, dp2perp);
		if (abs(det) > 1e-10) {
			vec3 grad = (dp2perp * hx + dp1perp * hy) / det * COAT_BUMP_M;
			float gl = length(grad);
			if (gl > 1.1) {
				grad *= 1.1 / gl;
			}
			bump = grad * drawn;
		}
	}

	vec3 soot = vec3(0.050, 0.044, 0.040);
	vec3 steel = vec3(0.30, 0.29, 0.28);
	float grain = f.y * 0.5 + 0.5;
	alb = mix(alb, soot, burn * (0.55 + 0.45 * grain));
	alb = mix(alb, steel, ring * 0.60 * grain);
	rough = mix(rough, 0.92, burn);

	alb = mix(alb, vec3(0.012, 0.011, 0.010), hole);
	rough = mix(rough, 1.0, hole);
	return drawn;
}
