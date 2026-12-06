
























shader_type particles;
render_mode disable_force, disable_velocity;


uniform vec3 centre = vec3(0.0);


uniform vec4 shock = vec4(23.4, 152.1, 46.8, 0.3);

uniform float burst_h = 52.65;

uniform float r_min = 26.0;
uniform float r_end = 275.0;
uniform int count = 480;




uniform vec2 size = vec2(1.1, 0.7);
uniform float rate = 2.4;
uniform float clip_start = 0.3;
uniform float clip_end = 16.0;
uniform vec2 out_speed = vec2(42.0, 14.0);
uniform float out_tau = 0.7;




uniform float burst = 0.42;
uniform float haze = 0.26;





uniform float side = 0.0;
uniform vec2 view_fwd = vec2(0.0, -1.0);

uniform vec3 wind = vec3(0.0);

uniform float map_half = 1e6;

uint gw_hash(uint x) {
	x ^= x >> 16u;
	x *= 0x7feb352du;
	x ^= x >> 15u;
	x *= 0x846ca68bu;
	x ^= x >> 16u;
	return x;
}

float gw_rnd(inout uint s) {
	s = gw_hash(s);
	return float(s & 0xFFFFFFu) / 16777216.0;
}

float shock_r(float t) {
	return t <= 0.0 ? 0.0 : shock.x + shock.y * t + shock.z * (1.0 - exp(-t / shock.w));
}


float front_time(float r) {
	float rs = sqrt(r * r + burst_h * burst_h);
	if (rs <= shock.x) {
		return 0.0;
	}
	float t = (rs - shock.x) / (shock.y + shock.z / shock.w * 0.5);
	for (int i = 0; i < 6; i++) {
		float f = shock_r(t) - rs;
		float df = shock.y + shock.z / shock.w * exp(-t / shock.w);
		t = max(t - f / df, 0.0);
	}
	return t;
}





void deal(uint index, uint seed, out vec3 p0, out vec2 dir, out float born, out float sz,
		out float lf, out float k, out float tone, out float flip, out float start) {

	uint s = gw_hash(index * 0x9E3779B9u + seed * 0x85EBCA6Bu + 41u);


	float u = gw_rnd(s);
	float r = sqrt(mix(r_min * r_min, r_end * r_end, u));
	float a = gw_rnd(s) * TAU;
	dir = vec2(cos(a), sin(a));
	p0 = vec3(centre.x + dir.x * r, centre.y, centre.z + dir.y * r);
	born = front_time(r);

	k = clamp((r - r_min) / max(r_end - r_min, 1.0), 0.0, 1.0);
	sz = mix(size.x, size.y, pow(k, 0.7)) * mix(0.8, 1.2, gw_rnd(s));
	lf = clip_end * mix(1.0, 0.75, k) * mix(0.85, 1.1, gw_rnd(s));
	tone = mix(0.9, 1.06, gw_rnd(s));
	flip = gw_rnd(s) < 0.5 ? -1.0 : 1.0;
	start = clip_start * mix(0.6, 1.4, gw_rnd(s));
	if (max(abs(p0.x), abs(p0.z)) > map_half - 4.0) {
		lf = 0.0;
	}
}

void start() {
	if (int(INDEX) >= count) {
		ACTIVE = false;
	} else {
		vec3 p0;
		vec2 dir;
		float born, sz, lf, k, tone, flip, start_k;
		deal(INDEX, RANDOM_SEED, p0, dir, born, sz, lf, k, tone, flip, start_k);
		CUSTOM = vec4(0.0, -1.0, tone, flip);
		COLOR = vec4(1.0, 1.0, 1.0, 0.0);
		VELOCITY = vec3(0.0);
		TRANSFORM = mat4(vec4(0.0), vec4(0.0), vec4(0.0), vec4(p0, 1.0));
	}
}

void process() {
	float age = CUSTOM.x + DELTA;
	vec3 p0;
	vec2 dir;
	float born, sz, lf, k, tone, flip, start_k;
	deal(INDEX, RANDOM_SEED, p0, dir, born, sz, lf, k, tone, flip, start_k);
	float tau = age - born;


	float t_clip = start_k + tau * rate / sqrt(max(sz, 0.1));
	if (lf <= 0.0 || tau < 0.0 || t_clip > lf) {

		CUSTOM = vec4(age, -1.0, tone, flip);
		TRANSFORM = mat4(vec4(0.0), vec4(0.0), vec4(0.0), vec4(p0, 1.0));
		COLOR = vec4(1.0, 1.0, 1.0, 0.0);
	} else {

		float v0 = mix(out_speed.x, out_speed.y, k);
		float run = v0 * out_tau * (1.0 - exp(-tau / out_tau));
		vec3 pos = p0 + vec3(dir.x, 0.0, dir.y) * run + wind * tau;
		if (side * dot(pos.xz - centre.xz, view_fwd) < 0.0) {

			sz = 0.0;
		}
		TRANSFORM = mat4(vec4(sz, 0.0, 0.0, 0.0), vec4(0.0, sz, 0.0, 0.0),
				vec4(0.0, 0.0, sz, 0.0), vec4(pos, 1.0));
		CUSTOM = vec4(age, t_clip, tone, flip);



		float up = smoothstep(0.0, 0.06, tau);
		float wall = haze + (1.0 - haze) * exp(-tau / burst);
		float fade = 1.0 - smoothstep(0.6, 1.0, t_clip / lf);
		COLOR = vec4(1.0, 1.0, 1.0, up * wall * fade * mix(1.0, 0.75, k));
	}
}
