shader_type spatial;




























render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;


uniform float now = 0.0;

uniform vec3 wind = vec3(0.0);

uniform vec3 sun_dir = vec3(0.35, 0.80, 0.45);

uniform float grow_max = 8.0;
uniform float drag_max = 16.0;
uniform float fall_lo = -2.0;
uniform float fall_hi = 10.0;
uniform float life_max = 2.0;
uniform float size_max = 1.0;


uniform sampler2D billow_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D detail_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;




uniform vec3 mist_dark = vec3(0.22, 0.020, 0.018);
uniform vec3 mist_bright = vec3(0.46, 0.055, 0.048);
uniform vec3 mist_pink = vec3(0.58, 0.22, 0.21);
uniform float pinken : hint_range(0.0, 1.0) = 0.55;
uniform vec3 drop_dark = vec3(0.17, 0.010, 0.009);
uniform vec3 drop_bright = vec3(0.42, 0.030, 0.024);

uniform vec3 dust_lit = vec3(0.60, 0.52, 0.40);
uniform vec3 dust_shade = vec3(0.29, 0.25, 0.19);
uniform float density : hint_range(0.0, 3.0) = 1.2;


uniform float erode_end : hint_range(0.0, 1.0) = 0.55;
uniform float edge : hint_range(0.01, 1.0) = 0.34;
uniform float lump : hint_range(0.0, 1.5) = 0.75;

uniform float warp : hint_range(0.0, 1.0) = 0.42;

uniform float streak_s : hint_range(0.0, 0.1) = 0.035;
uniform float drop_min_px : hint_range(0.0, 4.0) = 2.0;

uniform float soft_dist : hint_range(0.0, 2.0) = 0.25;


global uniform float night_k;

varying float v_age;
varying float v_t;
varying float v_seed;
varying float v_alpha;
varying float v_kind;
varying float v_shade;
varying float v_roll;
varying vec3 v_light;


void vertex() {
	float life = max(INSTANCE_CUSTOM.x * life_max, 0.01);
	float birth = length(MODEL_MATRIX[2].xyz) - 1.0;
	float t = now - birth;
	float age = t / life;
	if (t < 0.0 || age >= 1.0 || COLOR.r <= 0.0) {

		VERTEX = vec3(0.0, 0.0, 10.0);
		v_age = 1.0;
		v_t = 0.0;
		v_seed = 0.0;
		v_alpha = 0.0;
		v_kind = 0.0;
		v_shade = 0.0;
		v_roll = 0.0;
		v_light = vec3(0.0, 1.0, 0.0);
	} else {
		float kind = floor(length(MODEL_MATRIX[1].xyz) - 0.5);
		float k = max(COLOR.b * drag_max, 0.05);
		float fall = mix(fall_lo, fall_hi, COLOR.a);
		vec3 g = vec3(0.0, -fall, 0.0);
		vec3 p0 = MODEL_MATRIX[3].xyz;
		vec3 v0 = MODEL_MATRIX[0].xyz;
		float e = exp(-k * t);


		float carried = kind > 1.5 ? 0.1 : (kind > 0.5 ? 1.0 : 0.8);
		vec3 pos = p0 + (v0 + g / k) * (1.0 - e) / k - (g / k) * t + wind * (carried * t);
		float seed = INSTANCE_CUSTOM.y;
		float s = INSTANCE_CUSTOM.z * size_max;
		float a = COLOR.r;
		vec3 vp = (VIEW_MATRIX * vec4(pos, 1.0)).xyz;
		vec2 c = VERTEX.xy;
		float roll = 0.0;
		if (kind > 1.5) {

			vec3 vel = (v0 + g / k) * e - g / k;
			vec2 vv = (VIEW_MATRIX * vec4(vel, 0.0)).xy;
			float sp = length(vv);
			vec2 dir = sp > 1e-3 ? vv / sp : vec2(1.0, 0.0);
			vec2 side = vec2(-dir.y, dir.x);
			s *= mix(1.0, 0.7, age);


			float w = PROJECTION_MATRIX[2][3] * vp.z + PROJECTION_MATRIX[3][3];
			float ppm = abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * 0.5 / max(abs(w), 1e-3);
			float px = s * ppm;
			if (px < drop_min_px) {
				a *= mix(1.0, px / drop_min_px, 0.5);
				s = drop_min_px / max(ppm, 1e-3);
			}
			float stretch = min(1.0 + sp * streak_s / max(s, 1e-4), 8.0);
			VERTEX = vp + vec3((dir * (c.x * stretch) + side * c.y) * s, 0.0);
		} else {

			float grow = max(COLOR.g * grow_max, 1.0);
			float open = 1.0 - exp(-(k * 0.6 + 2.0) * t);
			s *= mix(1.0, grow, open) * (1.0 + 0.15 * age);
			roll = seed * 6.2831853 + (seed - 0.5) * 1.4 * t;
			vec2 rc = vec2(c.x * cos(roll) - c.y * sin(roll), c.x * sin(roll) + c.y * cos(roll));
			VERTEX = vp + vec3(rc * s, 0.0);
		}
		v_age = age;
		v_t = t;
		v_seed = seed;
		v_alpha = a;
		v_kind = kind;
		v_shade = INSTANCE_CUSTOM.w;
		v_roll = roll;
		v_light = normalize((VIEW_MATRIX * vec4(sun_dir, 0.0)).xyz);
	}
}


void fragment() {
	if (v_alpha <= 0.0) {
		discard;
	}
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r >= 1.0) {
		discard;
	}
	float age = v_age;
	vec3 col;
	float a;
	if (v_kind > 1.5) {

		float d = 1.0 - smoothstep(0.30, 1.0, r);
		col = mix(drop_dark, drop_bright, v_shade);
		a = d * v_alpha * (1.0 - smoothstep(0.65, 1.0, age));
		if (a < 0.004) {
			discard;
		}
	} else {
		vec2 off = vec2(fract(v_seed * 17.31), fract(v_seed * 29.17));
		float n1 = texture(billow_tex, p * (0.40 - 0.08 * age) + off + vec2(0.0, v_t * 0.07)).r;
		float n2 = texture(detail_tex, p * 0.75 + off.yx * 1.7 + vec2(v_t * 0.10, 0.0)).r;
		float n = smoothstep(0.15, 0.85, n1 * 0.6 + n2 * 0.4);


		vec2 q = p + (vec2(n2, n1) - 0.5) * warp * (0.6 + 0.8 * age);
		float body = 1.0 - smoothstep(0.10, 1.0, length(q) + (n - 0.5) * lump);
		body *= 1.0 - smoothstep(0.80, 1.0, r);
		float erode = mix(0.02, erode_end, smoothstep(0.10, 1.0, age));
		float d = smoothstep(erode, erode + edge, body * (0.55 + 0.6 * n)) * mix(0.6, 1.0, n);

		float fade = smoothstep(0.0, 0.04, age) * (1.0 - smoothstep(0.45, 1.0, age));
		a = clamp(d * density * v_alpha * fade, 0.0, 1.0);


		if (a < 0.004) {
			discard;
		}


		vec2 pv = vec2(p.x * cos(v_roll) - p.y * sin(v_roll), p.x * sin(v_roll) + p.y * cos(v_roll));
		vec3 nrm = normalize(vec3(pv * 0.9 + vec2(n1 - 0.5, n2 - 0.5) * 0.8,
			sqrt(max(1.0 - r * r, 0.04))));
		vec3 L = normalize(vec3(v_light.xy, v_light.z * 0.35));
		float lit = clamp(dot(nrm, L) * 0.75 + 0.40, 0.0, 1.0);
		if (v_kind > 0.5) {
			col = mix(dust_shade, dust_lit, lit) * mix(0.86, 1.10, v_shade);
		} else {
			vec3 red = mix(mist_dark, mist_bright, v_shade);
			col = mix(red, mist_pink, pinken * smoothstep(0.0, 0.8, age) * (0.45 + 0.55 * v_shade));
			col *= mix(0.80, 1.06, lit);
		}

		col *= 1.0 - 0.15 * d;


		float depth = texture(depth_tex, SCREEN_UV).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
		vec4 view = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, depth) * 2.0 - 1.0, 1.0);
#else
		vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
#endif
		view.xyz /= view.w;
		a *= smoothstep(0.0, 1.0, clamp((-view.z + VERTEX.z) / max(soft_dist, 1e-3), 0.0, 1.0));
	}
	ALBEDO = col * night_k;
	ALPHA = a;
}
