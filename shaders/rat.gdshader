

























shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

global uniform float veh_clock;

uniform bool is_hole = false;






uniform vec3 fur_back : source_color = vec3(0.44, 0.40, 0.36);
uniform vec3 fur_belly : source_color = vec3(0.56, 0.53, 0.48);
uniform vec3 skin : source_color = vec3(0.52, 0.42, 0.40);

uniform vec3 mud_col : source_color = vec3(0.17, 0.13, 0.10);
uniform float mud : hint_range(0.0, 1.0) = 0.55;


uniform float sheen : hint_range(0.0, 1.0) = 0.12;
uniform float sheen_tint : hint_range(0.0, 1.0) = 0.9;

uniform vec3 hole_rim : source_color = vec3(0.20, 0.16, 0.12);
uniform vec3 hole_throat : source_color = vec3(0.012, 0.010, 0.008);


uniform float pit_ao : hint_range(0.0, 1.0) = 0.5;
uniform float pit_ao_top = -0.12;
uniform float pit_ao_floor = -1.1;
uniform float pit_ao_light : hint_range(0.0, 1.0) = 0.25;

const int A_HIDE = 0;
const int A_MOVE = 1;
const int A_PAUSE = 2;
const int A_SNIFF = 3;
const int A_REAR = 4;
const int A_GROOM = 5;
const int A_NIBBLE = 6;
const int A_FREEZE = 7;



const float STRIDE_WALK = 0.085;
const float STRIDE_RUN = 0.21;
const float RUN_FROM = 0.55;
const float RUN_FULL = 1.15;

const float TURN_T = 0.14;


const vec3 HIP_FL = vec3(0.017, 0.028, 0.012);
const vec3 HIP_FR = vec3(-0.017, 0.028, 0.012);
const vec3 HIP_HL = vec3(0.024, 0.032, -0.070);
const vec3 HIP_HR = vec3(-0.024, 0.032, -0.070);


const vec3 NECK = vec3(0.0, 0.044, 0.030);
const vec3 HAUNCH = vec3(0.0, 0.006, -0.080);
const vec3 EYE_L = vec3(0.0150, 0.0465, 0.0735);
const vec3 EYE_R = vec3(-0.0150, 0.0465, 0.0735);
const vec3 TAIL_ROOT = vec3(0.0, 0.034, -0.112);

varying vec3 v_rest;
varying vec3 v_rest_n;
varying float v_part;
varying float v_along;
varying float v_world_y;

vec3 rot_x(vec3 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(p.x, p.y * c - p.z * s, p.y * s + p.z * c);
}

vec3 rot_y(vec3 p, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c);
}

float hash11(float x) {
	return fract(sin(x * 127.1 + 311.7) * 43758.5453);
}


vec3 pitch_about(vec3 p, vec3 pv, float a) {
	return pv + rot_x(p - pv, -a);
}

vec3 yaw_about(vec3 p, vec3 pv, float a) {
	return pv + rot_y(p - pv, a);
}

void vertex() {
	v_rest = VERTEX;
	v_rest_n = NORMAL;
	v_part = UV.y;
	v_along = UV.x;
	if (is_hole) {
		v_world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	} else {
		float t0 = INSTANCE_CUSTOM.x;
		float dur = max(INSTANCE_CUSTOM.y, 0.001);
		float dist = INSTANCE_CUSTOM.z;
		float code = floor(INSTANCE_CUSTOM.w);
		float seed = INSTANCE_CUSTOM.w - code;
		int act = int(code) / 4;
		int ease = int(code) - act * 4;
		float turn = COLOR.r;
		float rise = COLOR.g;
		float phase0 = COLOR.b;
		float age = max(veh_clock - t0, 0.0);
		float u = clamp(age / dur, 0.0, 1.0);



		float s = u;
		float ds = 1.0;
		if (ease == 1) {
			s = u * u * (2.0 - u);
			ds = 4.0 * u - 3.0 * u * u;
		} else if (ease == 2) {
			s = u * (1.0 + u - u * u);
			ds = 1.0 + 2.0 * u - 3.0 * u * u;
		} else if (ease == 3) {
			s = u * u * (3.0 - 2.0 * u);
			ds = 6.0 * u * (1.0 - u);
		}
		float pace = dist / dur;
		float run = smoothstep(RUN_FROM, RUN_FULL, pace);
		float stride = mix(STRIDE_WALK, STRIDE_RUN, run);
		bool moving = act == A_MOVE && dist > 0.0005;
		float drive = moving ? clamp(ds, 0.0, 1.0) : 0.0;
		float ph = TAU * (phase0 + (moving ? dist * s / stride : 0.0));


		float in_out = smoothstep(0.0, 0.22, age) * smoothstep(dur, dur - 0.22, age);
		vec3 p = VERTEX;
		vec3 n = NORMAL;
		float part = UV.y;
		float along = UV.x;
		bool is_leg = part > 2.5;
		int leg = int(UV2.x + 0.5);
		float on_leg = UV2.y;


		if (is_leg) {
			vec3 hip = leg == 0 ? HIP_FL : (leg == 1 ? HIP_FR : (leg == 2 ? HIP_HL : HIP_HR));
			float off_walk = (leg == 0 || leg == 3) ? 0.0 : 0.5;
			float off_run = (leg < 2 ? 0.0 : 0.5) + (leg == 1 || leg == 3 ? 0.09 : 0.0);
			float lph = ph + TAU * mix(off_walk, off_run, run);
			float swing = sin(lph) * mix(0.42, 0.78, run) * drive;
			float lift = max(cos(lph), 0.0) * mix(0.010, 0.020, run) * drive * on_leg;

			if (leg < 2 && (act == A_REAR || act == A_GROOM)) {
				swing += (act == A_GROOM ? 1.25 : 0.7) * in_out;
				swing += act == A_GROOM ? sin(age * 17.0 + float(leg) * 1.7) * 0.25 * in_out : 0.0;
			}
			if (leg < 2 && act == A_NIBBLE) {
				swing += 0.35 * in_out;
			}
			p = pitch_about(p, hip, swing);
			n = rot_x(n, -swing);
			p.y += lift;
		}


		float bound = sin(ph) * run * drive;
		bool is_tail = part > 0.5 && part < 1.5;
		if (!is_leg && !is_tail) {
			float front_w = smoothstep(0.62, 0.30, along);
			float rear_w = smoothstep(0.40, 0.80, along);
			p = pitch_about(p, vec3(0.0, 0.046, -0.030), bound * 0.10 * front_w - bound * 0.08 * rear_w);
		}

		p.y += abs(sin(ph)) * 0.0025 * drive * (1.0 - run);
		p.y += bound * 0.004 * step(part, 2.5);
		if (!moving) {
			float breath = sin(veh_clock * TAU * 1.7 + seed * 40.0) * 0.012;
			p.xy *= 1.0 + breath * smoothstep(0.9, 0.5, along) * step(part, 0.5);
		}


		float head_w = smoothstep(0.42, 0.22, along) * (part > 1.5 && part < 2.5 ? 0.0 : 1.0);
		if (part > 1.5 && part < 2.5) {
			head_w = 1.0;
		}
		head_w *= is_leg ? 0.0 : 1.0;
		float hp = 0.0;
		float hy = 0.0;
		if (act == A_PAUSE) {
			hy = sin(age * 1.1 + seed * 20.0) * 0.32 * in_out;
			hp = 0.05 * in_out;
		} else if (act == A_SNIFF) {
			hy = sin(age * 2.6 + seed * 20.0) * 0.45 * in_out;
			hp = (0.30 + sin(age * 31.0) * 0.035) * in_out;
		} else if (act == A_REAR) {
			hy = sin(age * 1.9 + seed * 20.0) * 0.40 * in_out;
			hp = (-0.35 + sin(age * 29.0) * 0.03) * in_out;
		} else if (act == A_GROOM) {
			hp = (-0.55 + sin(age * 15.0) * 0.12) * in_out;
			hy = sin(age * 2.1 + seed * 9.0) * 0.25 * in_out;
		} else if (act == A_NIBBLE) {
			hp = (-0.48 + sin(age * 21.0) * 0.06) * in_out;
			hy = sin(age * 1.4 + seed * 9.0) * 0.18 * in_out;
		} else if (act == A_FREEZE) {
			hp = -0.10 * in_out;
		} else if (moving) {

			hp = -0.06 + sin(ph * 0.5) * 0.03 * (1.0 - run);
			hy = sin(ph * 0.5 + 1.0) * 0.10 * (1.0 - run) * drive;
		}
		if (head_w > 0.0) {
			p = mix(p, yaw_about(pitch_about(p, NECK, hp), NECK, hy), head_w);
			n = mix(n, rot_y(rot_x(n, -hp), hy), head_w);
		}

		if ((act == A_SNIFF || act == A_REAR) && along < 0.12) {
			p.y += sin(age * 47.0 + seed * 9.0) * 0.0018 * in_out;
		}


		float body_pitch = 0.0;
		if (act == A_REAR) {
			body_pitch = 0.95 * in_out;
		} else if (act == A_GROOM) {
			body_pitch = 0.55 * in_out;
		}
		if (body_pitch != 0.0) {

			float lift_w = is_tail ? 0.0 : smoothstep(1.0, 0.82, along);
			if (is_leg) {
				lift_w = leg < 2 ? 1.0 : 0.0;
			}
			p = mix(p, pitch_about(p, HAUNCH, body_pitch), lift_w);
			n = mix(n, rot_x(n, -body_pitch), lift_w);
		}
		if (act == A_FREEZE) {
			p.y *= 1.0 - 0.14 * in_out;
		}


		if (is_tail) {
			float k = along - 1.0;
			float sway;
			if (moving) {
				sway = sin(ph * 0.5 - k * 5.0) * 0.010 * (1.0 - 0.55 * run) * k * k * 1.6;
			} else {
				sway = sin(veh_clock * 1.25 + seed * 31.0 - k * 4.0) * 0.022 * k * k;
			}
			p.x += sway;
			p.y += 0.006 * run * drive * (1.0 - k) * step(0.0, k);
		}



		float turn_left = turn * (1.0 - smoothstep(0.0, TURN_T, age));
		float tail_lag = 0.0;
		if (is_tail) {
			tail_lag = turn * (1.0 - smoothstep(0.0, TURN_T * 2.6, age)) - turn_left;
			p = yaw_about(p, TAIL_ROOT, tail_lag * min(along - 1.0, 1.0) * 1.2);
		}
		p = rot_y(p, turn_left);
		n = rot_y(n, turn_left);


		if (moving && abs(rise) > 0.01) {
			float slope = atan(rise, max(dist, 0.001)) * min(drive * 2.0, 1.0);
			p = pitch_about(p, vec3(0.0, 0.03, 0.0), slope);
			n = rot_x(n, -slope);
		}



		float size = max(length(MODEL_MATRIX[0].xyz), 0.001);
		p += vec3(0.0, rise * s, dist * s) / size;
		if (act == A_HIDE) {
			p = vec3(0.0);
		}
		VERTEX = p;
		NORMAL = normalize(n);
		v_world_y = (MODEL_MATRIX * vec4(p, 1.0)).y;
	}
}

void fragment() {
	if (is_hole) {

		float r = clamp(UV.x, 0.0, 1.0);
		ALBEDO = mix(hole_throat, hole_rim, smoothstep(0.25, 1.0, r));
		ROUGHNESS = 1.0;
		SPECULAR = 0.15;
		AO = (1.0 - pit_ao * smoothstep(pit_ao_top, pit_ao_floor, v_world_y)) * mix(0.35, 1.0, r);
		AO_LIGHT_AFFECT = mix(0.9, pit_ao_light, r);
	} else {
		vec3 base;
		float belly = smoothstep(-0.05, -0.55, v_rest_n.y);

		float clump = hash11(floor(v_rest.x * 260.0) + floor(v_rest.z * 210.0) * 17.0
			+ floor(v_rest.y * 240.0) * 131.0);
		float spine = smoothstep(0.012, 0.0, abs(v_rest.x)) * smoothstep(0.2, 0.75, v_rest_n.y);
		base = mix(fur_back, fur_belly, belly) * (0.84 + 0.26 * clump) * (1.0 - 0.18 * spine);
		float skin_part = 0.0;
		if (v_part > 0.5 && v_part < 1.5) {

			skin_part = 1.0;
			base = skin * mix(0.78, 0.95, belly) * (1.0 - 0.18 * clamp(v_along - 1.0, 0.0, 1.0));
		} else if (v_part > 1.5 && v_part < 2.5) {
			skin_part = 1.0;
			base = skin * 0.92;
		} else if (v_part > 2.5) {
			skin_part = 1.0;
			base = mix(base, skin, min(smoothstep(0.35, 0.8, UV2.y) + step(3.5, v_part), 1.0));
		}

		base = mix(base, skin * 1.05, smoothstep(0.035, 0.012, v_along) * (1.0 - skin_part));

		float eye = 1.0 - smoothstep(0.0026, 0.0040, min(distance(v_rest, EYE_L), distance(v_rest, EYE_R)));
		eye *= step(v_part, 0.5);
		base = mix(base, vec3(0.008, 0.007, 0.007), eye);

		float muck = mud * smoothstep(0.030, 0.004, v_rest.y) * (1.0 - eye);
		base = mix(base, mud_col, muck);
		ALBEDO = base;
		ROUGHNESS = mix(mix(0.80, 0.62, skin_part), 0.18, eye);
		SPECULAR = mix(0.30, 0.65, eye);
		RIM = sheen * (1.0 - skin_part * 0.6) * (1.0 - eye);
		RIM_TINT = sheen_tint;
		AO = 1.0 - pit_ao * smoothstep(pit_ao_top, pit_ao_floor, v_world_y);
		AO_LIGHT_AFFECT = pit_ao_light;
	}
}
