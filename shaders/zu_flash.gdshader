shader_type spatial;





















render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;



uniform float age : hint_range(0.0, 1.0) = 1.0;
uniform float seed = 0.0;
uniform float roll = 0.0;
uniform float size : hint_range(0.0, 4.0) = 1.0;
uniform float jet_len : hint_range(0.0, 3.0) = 1.0;
uniform float petal_len : hint_range(0.0, 3.0) = 1.0;


uniform float jet_w : hint_range(0.0, 1.5) = 1.0;
uniform float star_w : hint_range(0.0, 1.5) = 1.0;
uniform float ball_w : hint_range(0.0, 1.5) = 0.0;


uniform float intensity : hint_range(0.0, 8.0) = 3.2;
uniform float day_intensity : hint_range(0.0, 8.0) = 1.7;
uniform float halo_light : hint_range(0.0, 4.0) = 0.9;
uniform float core_hide : hint_range(0.0, 1.0) = 0.92;

uniform float min_px : hint_range(0.0, 12.0) = 3.0;
uniform vec3 hot_col : source_color = vec3(1.0, 0.97, 0.86);
uniform vec3 day_hot_col : source_color = vec3(1.0, 0.90, 0.62);
uniform vec3 yellow_col : source_color = vec3(1.0, 0.80, 0.34);
uniform vec3 mid_col : source_color = vec3(1.0, 0.50, 0.11);
uniform vec3 cool_col : source_color = vec3(0.88, 0.30, 0.06);
uniform vec3 ember_col : source_color = vec3(0.24, 0.13, 0.08);


global uniform float night_k;

varying float v_part;
varying float v_seed;
varying float v_w;


float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}


float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}


float fbm(vec2 p) {
	return vnoise(p) * 0.6 + vnoise(p * 2.13 + 7.1) * 0.28 + vnoise(p * 4.37 + 3.3) * 0.12;
}


void vertex() {
	float part = floor(COLOR.r * 8.0 + 0.5);
	v_part = part;
	v_seed = COLOR.g;


	float night_v = clamp((1.0 - night_k) / 0.87, 0.0, 1.0);
	float grow = size * (0.80 + 0.32 * smoothstep(0.0, 0.5, age) + 0.12 * age) * (1.0 + 0.32 * night_v);
	vec3 axis = CUSTOM0.xyz;
	float len = CUSTOM0.w;
	vec3 start = CUSTOM1.xyz;
	float width = CUSTOM1.w;
	if (part > 0.5 && part < 1.5) {

		float c = cos(roll);
		float s = sin(roll);
		axis = vec3(axis.x * c - axis.y * s, axis.x * s + axis.y * c, axis.z);
		len *= petal_len * (0.75 + 0.5 * fract(COLOR.g * 7.13 + seed * 3.7));
	} else if (part < 0.5) {
		len *= jet_len;
	}
	vec3 cv = (MODELVIEW_MATRIX * vec4(start * grow, 1.0)).xyz;
	float depth = max(-cv.z, 0.05);
	bool ortho = PROJECTION_MATRIX[3][3] > 0.5;
	float px = (ortho ? 2.0 : 2.0 * depth) / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	vec3 p;
	float w;
	if (part < 1.5) {

		vec3 hv = (MODELVIEW_MATRIX * vec4(start * grow + axis * len * grow, 1.0)).xyz;
		vec2 along = hv.xy - cv.xy;
		float al = length(along);

		float want = max(al, min_px * 3.0 * px);
		vec2 dir2 = al > 1e-6 ? along / al : vec2(1.0, 0.0);
		hv.xy = cv.xy + dir2 * want;
		vec2 side = vec2(-dir2.y, dir2.x);
		w = max(width * grow, min_px * px);
		float t = VERTEX.y;
		p = mix(cv, hv, t);
		p.xy += side * (VERTEX.x * w);
	} else {

		w = max(width * grow, min_px * px);
		p = cv;
		p.xy += vec2(VERTEX.x, VERTEX.y * 2.0 - 1.0) * w;
	}
	v_w = w;
	VERTEX = p;
}


void fragment() {
	float u = UV.y;
	float x = UV.x * 2.0 - 1.0;
	float sd = v_seed * 13.7 + seed * 5.3;

	float cool = smoothstep(0.08, 1.0, age);
	float e = 1.0 - smoothstep(0.20, 0.82, age);
	float mask = 0.0;
	float temp = 0.0;
	if (v_part < 0.5) {

		float swell = 1.0 + 0.7 * exp(-pow((u - 0.16) / 0.11, 2.0));
		float prof = smoothstep(0.0, 0.09, u) * pow(max(1.0 - u, 0.0), 0.75) * swell * 0.62;
		float n = fbm(vec2(u * 5.5 - age * 2.5 + sd, x * 2.1 + sd * 0.7));
		float w = prof * (0.62 + 0.62 * n);
		float d = abs(x) / max(w, 1e-3);
		mask = 1.0 - smoothstep(0.45, 1.0, d);

		mask *= smoothstep(0.06, 0.30, prof * (0.45 + n));
		temp = (1.0 - pow(min(d, 1.0), 1.4)) * pow(max(1.0 - u, 0.0), 0.85) * (0.85 + 0.35 * n);
		mask *= jet_w;
	} else if (v_part < 1.5) {

		float prof = smoothstep(0.0, 0.05, u) * pow(max(1.0 - u, 0.0), 1.35);
		float n = fbm(vec2(u * 4.2 + sd, x * 2.6 + sd));
		float w = prof * (0.65 + 0.55 * n);
		float d = abs(x) / max(w, 1e-3);
		mask = 1.0 - smoothstep(0.30, 1.0, d);
		mask *= smoothstep(0.05, 0.22, prof * (0.55 + n * 0.8));
		temp = (1.0 - min(d, 1.0)) * pow(max(1.0 - u, 0.0), 1.1) * 0.98;
		mask *= star_w;
		e *= 1.0 - smoothstep(0.15, 0.6, age);
	} else if (v_part < 2.5) {

		vec2 q = vec2(x, u * 2.0 - 1.0);
		float n = fbm(q * 2.6 + sd);
		float r = length(q) * (0.88 + 0.30 * n);
		mask = 1.0 - smoothstep(0.30, 1.0, r);
		temp = 1.25 - r * 0.75;
		e *= 1.0 - smoothstep(0.0, 0.45, age);
	} else {

		vec2 q = vec2(x, u * 2.0 - 1.0);
		float n = fbm(q * 2.0 + sd + vec2(0.0, age * 2.0));
		float r = length(q) * (0.70 + 0.65 * n);
		mask = (1.0 - smoothstep(0.35, 1.0, r)) * ball_w;
		temp = (1.0 - r) * 0.70;
		e *= 1.0 - smoothstep(0.0, 0.32, age);
	}

	temp = clamp(temp * (1.0 - 0.65 * cool), 0.0, 1.3);
	mask = clamp(mask * e, 0.0, 1.0);
	float night = clamp((1.0 - night_k) / 0.87, 0.0, 1.0);
	vec3 hot = mix(day_hot_col, hot_col, night);
	vec3 col = mix(ember_col, cool_col, smoothstep(0.02, 0.22, temp));
	col = mix(col, mid_col, smoothstep(0.22, 0.48, temp));
	col = mix(col, yellow_col, smoothstep(0.48, 0.72, temp));
	col = mix(col, hot, smoothstep(0.72, 1.0, temp));
	float light = mix(day_intensity, intensity, night) * (0.45 + 1.35 * temp * temp);

	float hide = mask * smoothstep(0.07, 0.46, temp) * core_hide;
	ALBEDO = col * light * hide + col * mask * (1.0 - hide) * halo_light * night * 0.6;
	ALPHA = hide;
}
