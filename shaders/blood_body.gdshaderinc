
























#ifndef BLOOD_BODY_INC
#define BLOOD_BODY_INC

#ifndef BLOOD_NO_CLOCK
global uniform float veh_clock;
#endif







instance uniform vec4 blood_w0a;
instance uniform vec4 blood_w0b;
instance uniform vec4 blood_w1a;
instance uniform vec4 blood_w1b;
instance uniform vec4 blood_w2a;
instance uniform vec4 blood_w2b;
instance uniform vec4 blood_w3a;
instance uniform vec4 blood_w3b;
instance uniform vec4 blood_w4a;
instance uniform vec4 blood_w4b;


instance uniform vec4 blood_pool;


instance uniform vec4 blood_lie;

varying vec3 v_blood_bind;







uniform vec3 blood_soaked = vec3(0.36, 0.14, 0.12);

uniform vec3 blood_on_skin : source_color = vec3(0.40, 0.075, 0.06);
uniform vec3 blood_crust : source_color = vec3(0.27, 0.12, 0.095);
uniform float blood_body_grow_s = 18.0;
uniform float blood_body_dry_s = 260.0;




#define BLOOD_BODY_VERTEX v_blood_bind = CUSTOM1.xyz


float bb_hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}


float bb_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float n000 = bb_hash(i);
	float n100 = bb_hash(i + vec3(1.0, 0.0, 0.0));
	float n010 = bb_hash(i + vec3(0.0, 1.0, 0.0));
	float n110 = bb_hash(i + vec3(1.0, 1.0, 0.0));
	float n001 = bb_hash(i + vec3(0.0, 0.0, 1.0));
	float n101 = bb_hash(i + vec3(1.0, 0.0, 1.0));
	float n011 = bb_hash(i + vec3(0.0, 1.0, 1.0));
	float n111 = bb_hash(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y),
		mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y), u.z);
}





void bb_wound(vec4 wa, vec4 wb, vec3 pb, float upm, float fab, inout float cov,
		inout float core, inout float wet, inout float hole) {
	if (wa.w == 0.0) {
		return;
	}
	float age = max(veh_clock - wa.w, 0.0);
	float L = max(length(wb.xyz), 1e-6);
	vec3 dir = wb.xyz / L;


	float slack = 0.08 * upm;
	float t = clamp(dot(pb - wa.xyz, dir), -slack, L + slack);
	vec3 d = (pb - (wa.xyz + dir * t)) / upm;
	float u = clamp(t / L, 0.0, 1.0);
	float exitw = wb.w * smoothstep(0.35, 0.8, u);
	float h = bb_hash(wa.xyz * 91.7 / upm);


	float rmax = mix(0.050, 0.095, exitw) * (0.75 + 0.5 * h);
	float r = mix(0.010, rmax, 1.0 - exp(-age / max(blood_body_grow_s, 0.1)))
		+ 0.030 * clamp(age / 120.0, 0.0, 1.0);
	if (length(d) > r * 3.2 + 0.05) {
		return;
	}



	vec3 qv = d;
	qv.y = d.y > 0.0 ? d.y * 1.7 : d.y * mix(0.95, 0.38, clamp(age / 30.0, 0.0, 1.0));
	float dist = length(qv);
	float edge = r * (0.66 + 0.68 * fab);
	float aa = fwidth(dist) * 1.1 + 0.0015;
	float c1 = 1.0 - smoothstep(edge - aa, edge + aa, dist);
	cov = max(cov, c1);
	core = max(core, c1 * (1.0 - smoothstep(0.0, edge, dist)));
	wet = max(wet, c1 * (1.0 - smoothstep(0.35, 1.0, age / max(blood_body_dry_s, 1.0))));


	float hr = mix(0.0045, 0.009, exitw);
	hole = max(hole, 1.0 - smoothstep(hr * 0.6, hr, length(d)));
}




void blood_body(inout vec3 alb, inout float rough, inout float spec, float skin,
		vec3 world_pos) {
	float upm = max(blood_lie.z, 1e-6);
	vec3 pm = v_blood_bind / upm;
	float fab = bb_noise(pm * 31.0) * 0.65 + bb_noise(pm * 88.0 + 7.3) * 0.35;
	float cov = 0.0;
	float core = 0.0;
	float wet = 0.0;
	float hole = 0.0;
	bb_wound(blood_w0a, blood_w0b, v_blood_bind, upm, fab, cov, core, wet, hole);
	bb_wound(blood_w1a, blood_w1b, v_blood_bind, upm, fab, cov, core, wet, hole);
	bb_wound(blood_w2a, blood_w2b, v_blood_bind, upm, fab, cov, core, wet, hole);
	bb_wound(blood_w3a, blood_w3b, v_blood_bind, upm, fab, cov, core, wet, hole);
	bb_wound(blood_w4a, blood_w4b, v_blood_bind, upm, fab, cov, core, wet, hole);


	if (blood_pool.w > 0.0) {
		float age = max(veh_clock - blood_pool.w, 0.0);
		float grow = blood_lie.w > 0.0 ? min(age, blood_lie.w - blood_pool.w) : age;
		float pr = blood_pool.z * (1.0 - exp(-max(grow, 0.0) / 16.0));
		float dxz = length(world_pos.xz - blood_pool.xy);
		float inpool = 1.0 - smoothstep(pr * 0.8, pr * 1.05 + 0.06, dxz);
		float hgt = world_pos.y - blood_lie.x;
		float low = 1.0 - smoothstep(0.02, 0.08 + 0.05 * fab, hgt);
		float s = inpool * low * blood_lie.y;
		cov = max(cov, s);
		core = max(core, s * 0.5);
		wet = max(wet, s * (1.0 - smoothstep(0.4, 1.0, age / max(blood_body_dry_s * 1.5, 1.0))));
	}
	if (cov <= 0.002) {
		return;
	}


	vec3 soaked = alb * blood_soaked + vec3(0.010, 0.0015, 0.0012);
	soaked = mix(soaked, vec3(0.035, 0.006, 0.005), core * 0.6);
	vec3 film = mix(blood_on_skin, blood_on_skin * 0.35, core);
	vec3 fresh = mix(soaked, film, skin);
	vec3 crust = mix(alb * blood_crust * 1.6, blood_crust * 0.6, skin);
	vec3 bc = mix(crust, fresh, wet);
	bc = mix(bc, vec3(0.012, 0.002, 0.0015), hole);
	alb = mix(alb, bc, cov);

	rough = mix(rough, mix(0.45, 0.16, skin), cov * wet);
	spec = mix(spec, 0.5, cov * wet);
}

#endif
