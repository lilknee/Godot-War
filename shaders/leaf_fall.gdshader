

































shader_type particles;
render_mode disable_force, disable_velocity;


uniform vec4 trees[8];



uniform vec4 crowns[8];

uniform vec4 col_a[8];
uniform vec4 col_b[8];
uniform int tree_n = 0;

uniform int count = 0;
uniform vec3 blast = vec3(0.0);

uniform vec3 wind = vec3(0.0);



uniform float gust = 18.0;

uniform float snow = 0.0;


uniform float leaf_size = 0.13;

uniform float release = 2.6;



uniform float shock_slow = 0.0029411765;

uint lf_hash(uint x) {
	x ^= x >> 16u;
	x *= 0x7feb352du;
	x ^= x >> 15u;
	x *= 0x846ca68bu;
	x ^= x >> 16u;
	return x;
}

float lf_rnd(inout uint s) {
	s = lf_hash(s);
	return float(s & 0xFFFFFFu) / 16777216.0;
}

mat3 lf_turn(vec3 axis, float a) {
	float c = cos(a);
	float s = sin(a);
	float k = 1.0 - c;
	vec3 u = axis;
	return mat3(
		vec3(c + u.x * u.x * k, u.y * u.x * k + u.z * s, u.z * u.x * k - u.y * s),
		vec3(u.x * u.y * k - u.z * s, c + u.y * u.y * k, u.z * u.y * k + u.x * s),
		vec3(u.x * u.z * k + u.y * s, u.y * u.z * k - u.x * s, c + u.z * u.z * k));
}

void start() {
	if (int(INDEX) >= count || tree_n <= 0) {
		ACTIVE = false;
	} else {
		uint s = lf_hash(INDEX * 0x9E3779B9u + RANDOM_SEED * 0x85EBCA6Bu + 17u);
		float pick = lf_rnd(s);
		int ti = 0;
		for (int i = 0; i < 7; i++) {
			if (i < tree_n - 1 && pick > crowns[i].z) {
				ti = i + 1;
			}
		}
		vec4 t = trees[ti];
		vec4 c = crowns[ti];


		vec3 b = vec3(lf_rnd(s) * 2.0 - 1.0, lf_rnd(s) * 2.0 - 1.0, lf_rnd(s) * 2.0 - 1.0);
		b = normalize(b + vec3(1e-4)) * pow(lf_rnd(s), 0.4);
		vec3 p = vec3(t.x, t.y + t.w * c.x, t.z) + b * vec3(c.y, t.w * 0.24, c.y);
		float kind = lf_rnd(s) < snow ? 1.0 : 0.0;
		float delay = lf_rnd(s) < 0.58 ? lf_rnd(s) * 0.07 : pow(lf_rnd(s), 1.5) * release;
		delay += distance(p.xz, blast.xz) * shock_slow;
		float seed = lf_rnd(s);
		CUSTOM = vec4(0.0, float(ti) + seed * 0.999, delay, 0.0);
		vec3 col = mix(col_a[ti].rgb, col_b[ti].rgb, lf_rnd(s)) * (0.82 + 0.36 * lf_rnd(s));
		COLOR = vec4(col, kind);
		VELOCITY = vec3(0.0);
		TRANSFORM = mat4(vec4(0.0), vec4(0.0), vec4(0.0), vec4(p, 1.0));
	}
}

void lf_step(inout mat4 xf, inout vec3 vel, inout vec4 cust, inout vec4 col, float dt,
		float life) {
	float age = cust.x + dt;
	cust.x = age;
	int ti = clamp(int(cust.y), 0, 7);
	uint s = lf_hash(uint(fract(cust.y) * 16777216.0) + 911u);
	float r_spin = lf_rnd(s);
	float r_sign = lf_rnd(s);
	float r_turn = lf_rnd(s);
	vec3 axis = normalize(vec3(lf_rnd(s) - 0.5, lf_rnd(s) - 0.5, lf_rnd(s) - 0.5) + vec3(1e-3));
	float r_size = lf_rnd(s);
	float r_flut = lf_rnd(s);
	float r_amp = lf_rnd(s);
	float r_ph = lf_rnd(s);
	float r_yaw = lf_rnd(s);
	vec2 swing = vec2(cos(r_yaw * TAU), sin(r_yaw * TAU));
	bool is_snow = col.a > 0.5;
	vec4 t = trees[ti];
	float ground = t.y + 0.02;
	vec3 pos = xf[3].xyz;
	float delay = cust.z;
	float sz = leaf_size * mix(0.72, 1.3, r_size) * (is_snow ? 0.9 : 1.0);

	if (age < delay) {

		xf = mat4(vec4(0.0), vec4(0.0), vec4(0.0), vec4(pos, 1.0));
		return;
	}
	if (cust.w > 0.0) {

		float k = is_snow ? clamp(1.0 - (age - cust.w) / 0.3, 0.0, 1.0)
				: clamp((life - age) / 1.6, 0.0, 1.0);
		mat3 lie = lf_turn(vec3(0.0, 1.0, 0.0), r_turn * TAU)
				* lf_turn(vec3(1.0, 0.0, 0.0), -1.5708 + (r_spin - 0.5) * 0.5);
		xf = mat4(vec4(lie[0] * sz * k, 0.0), vec4(lie[1] * sz * k, 0.0),
				vec4(lie[2] * sz * k, 0.0), vec4(pos, 1.0));
		return;
	}
	float tau = age - delay;


	vec4 c = crowns[ti];
	float tb = age - distance(pos.xz, blast.xz) * shock_slow;
	vec3 away = pos - blast;
	away.y = max(away.y, 0.0) * 0.35 + 1.0;
	away = normalize(away);
	float g = gust * c.w;
	float tbp = max(tb, 0.0);
	float flow = g * exp(-tbp / 0.42) - 0.28 * g * (tbp / 0.7) * exp(1.0 - tbp / 0.7);
	vec3 air = away * flow + wind;


	float drag = is_snow ? 0.36 : mix(0.13, 0.19, r_flut);
	vec3 v = vel + ((air - vel) / drag + vec3(0.0, -9.8, 0.0)) * dt;
	vel = v;


	float fw = TAU * mix(0.55, 1.15, r_flut);
	float fa = is_snow ? 0.0 : mix(0.10, 0.28, r_amp) * smoothstep(0.0, 0.6, tau);
	float ph = r_ph * TAU;
	float now_s = sin(fw * tau + ph);
	float was_s = sin(fw * max(tau - dt, 0.0) + ph);
	vec3 flut = vec3(swing.x, 0.0, swing.y) * (fa * (now_s - was_s));
	pos += v * dt + flut;
	if (pos.y <= ground) {
		pos.y = ground;
		cust.w = age;
		vel = vec3(0.0);
	}

	float spin = mix(2.2, 7.5, r_spin) * (r_sign < 0.5 ? -1.0 : 1.0);
	mat3 r = lf_turn(axis, spin * tau + r_turn * TAU);
	xf = mat4(vec4(r[0] * sz, 0.0), vec4(r[1] * sz, 0.0), vec4(r[2] * sz, 0.0),
			vec4(pos, 1.0));
}


void process() {
	lf_step(TRANSFORM, VELOCITY, CUSTOM, COLOR, DELTA, LIFETIME);
}
