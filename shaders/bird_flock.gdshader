


































shader_type particles;
render_mode disable_force, disable_velocity;


uniform vec4 perches[6];
uniform int perch_n = 1;
uniform int count = 12;
uniform vec3 blast = vec3(0.0);

uniform vec3 origin = vec3(0.0);
uniform float ground_y = 0.0;


uniform float heading = 0.0;
uniform float curve = 0.0;
uniform float cruise = 12.0;

uniform float altitude = 12.0;

uniform float spacing = 2.5;

uniform float span = 0.9;

uniform float flap_hz = 4.0;

uniform vec3 plumage = vec3(0.04);

uniform float wave = 0.2;

uniform float react = 0.35;



uniform float shock_slow = 0.0029411765;

uint bf_hash(uint x) {
	x ^= x >> 16u;
	x *= 0x7feb352du;
	x ^= x >> 15u;
	x *= 0x846ca68bu;
	x ^= x >> 16u;
	return x;
}

float bf_rnd(inout uint s) {
	s = bf_hash(s);
	return float(s & 0xFFFFFFu) / 16777216.0;
}


vec3 flock_at(float t, out vec3 vel) {
	float tv = 1.1;
	float e = exp(-t / tv);
	float dist = cruise * (t - tv * (1.0 - e));
	float speed = cruise * (1.0 - e);
	float th = heading + curve * dist;
	vec3 p;
	if (abs(curve) < 1e-5) {
		p = origin + vec3(cos(heading), 0.0, sin(heading)) * dist;
	} else {
		p = origin + vec3(sin(th) - sin(heading), 0.0, cos(heading) - cos(th)) / curve;
	}
	float h0 = origin.y - ground_y;
	float ty = 1.5;
	float ey = exp(-t / ty);
	p.y = ground_y + altitude + (h0 - altitude) * ey;
	vel = vec3(cos(th) * speed, (altitude - h0) / ty * ey, sin(th) * speed);
	return p;
}

void start() {
	if (int(INDEX) >= count || perch_n <= 0) {
		ACTIVE = false;
	} else {
		uint s = bf_hash(INDEX * 0x9E3779B9u + RANDOM_SEED * 0x85EBCA6Bu + 3u);
		int pi = min(int(bf_rnd(s) * float(perch_n)), perch_n - 1);
		vec4 pr = perches[pi];
		float a = bf_rnd(s) * TAU;
		float r = sqrt(bf_rnd(s)) * pr.w * 0.8;
		vec3 p = vec3(pr.x + cos(a) * r, pr.y + (bf_rnd(s) - 0.35) * pr.w * 0.5, pr.z + sin(a) * r);

		vec2 away = p.xz - blast.xz;
		float ab = length(away) > 0.01 ? atan(away.y, away.x) : bf_rnd(s) * TAU;
		float dir = ab + (bf_rnd(s) - 0.5) * 3.4;
		float climb = mix(0.5, 1.15, bf_rnd(s));
		float speed = cruise * mix(0.45, 0.8, bf_rnd(s));
		VELOCITY = normalize(vec3(cos(dir), climb, sin(dir))) * speed;
		float delay = distance(p.xz, blast.xz) * shock_slow + mix(0.08, react, bf_rnd(s));
		float tone = mix(0.8, 1.2, bf_rnd(s));
		CUSTOM = vec4(0.0, floor(flap_hz * mix(0.9, 1.12, bf_rnd(s)) * 10.0) + bf_rnd(s) * 0.999,
				delay, 0.0);
		COLOR = vec4(plumage * tone, 1.0);
		TRANSFORM = mat4(vec4(0.0), vec4(0.0), vec4(0.0), vec4(p, 1.0));
	}
}

void bf_step(inout mat4 xf, inout vec3 vel, inout vec4 cust, inout vec4 col, float dt,
		float life) {
	float age = cust.x + dt;
	cust.x = age;
	float delay = cust.z;
	vec3 pos = xf[3].xyz;
	if (age < delay) {
		xf = mat4(vec4(0.0), vec4(0.0), vec4(0.0), vec4(pos, 1.0));
		return;
	}
	uint s = bf_hash(uint(fract(cust.y) * 16777216.0) + 577u);

	vec3 u = vec3(bf_rnd(s) * 2.0 - 1.0, bf_rnd(s) * 2.0 - 1.0, bf_rnd(s) * 2.0 - 1.0);
	u = normalize(u + vec3(1e-4)) * pow(bf_rnd(s), 0.33);
	float rad = spacing * pow(float(count), 0.3333) * 0.75;
	vec3 slot = u * vec3(rad * 1.35, rad * 0.4, rad * 0.95);
	float w1 = TAU * mix(0.08, 0.2, bf_rnd(s));
	float w2 = TAU * mix(0.1, 0.24, bf_rnd(s));
	float w3 = TAU * mix(0.07, 0.18, bf_rnd(s));
	vec3 phs = vec3(bf_rnd(s), bf_rnd(s), bf_rnd(s)) * TAU;
	float tb = age - delay;

	vec3 cv;
	vec3 c = flock_at(age, cv);
	vec3 fwd = normalize(vec3(cv.x, 0.0, cv.z) + vec3(1e-4, 0.0, 0.0));
	vec3 side = vec3(-fwd.z, 0.0, fwd.x);
	vec3 wob = vec3(sin(w1 * age + phs.x), 0.5 * sin(w2 * age + phs.y),
			sin(w3 * age + phs.z)) * (spacing * 0.8);
	float squeeze = 1.0 + wave * 0.32 * sin(age * 1.9 - slot.x * 0.55 - slot.z * 0.2);
	vec3 place = slot * squeeze + wob;
	vec3 target = c + fwd * place.x + vec3(0.0, place.y, 0.0) + side * place.z;


	float join = smoothstep(0.3, 1.5, tb);
	vec3 want = cv + (target - pos) * 0.85;
	float top = cruise * 1.45;
	float wl = length(want);
	if (wl > top) {
		want *= top / wl;
	}
	vec3 v = vel;
	vec3 acc = (want - v) * (2.6 * join);

	acc += vec3(0.0, 7.5, 0.0) * (1.0 - join) * exp(-tb * 1.8);
	v += acc * dt;
	float sp = length(v);
	float least = cruise * 0.42;
	if (sp < least) {
		v = (sp > 1e-3 ? v / sp : fwd) * least;
	}
	pos += v * dt;
	if (pos.y < ground_y + 1.5) {
		pos.y = ground_y + 1.5;
		v.y = max(v.y, 0.0);
	}
	vel = v;


	vec3 f = normalize(v);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), f) + vec3(1e-5));
	vec3 up = cross(f, right);
	vec3 lat = acc - f * dot(acc, f);
	float bank_want = -clamp(dot(lat, right) * 0.075, -1.0, 1.0);
	float bank = mix(cust.w, bank_want, clamp(dt * 5.0, 0.0, 1.0));
	cust.w = bank;
	vec3 r2 = right * cos(bank) + up * sin(bank);
	vec3 u2 = up * cos(bank) - right * sin(bank);


	float drive = clamp(0.45 + v.y * 0.16 + length(lat) * 0.05 + (1.0 - join) * 0.6, 0.12, 1.0);
	col.a = mix(col.a, drive, clamp(dt * 4.0, 0.0, 1.0));

	float k = span * clamp((life - age) / 1.5, 0.0, 1.0);
	xf = mat4(vec4(r2 * k, 0.0), vec4(u2 * k, 0.0), vec4(f * k, 0.0), vec4(pos, 1.0));
}


void process() {
	bf_step(TRANSFORM, VELOCITY, CUSTOM, COLOR, DELTA, LIFETIME);
}
