shader_type spatial;





























render_mode skip_vertex_transform, cull_back, depth_draw_opaque;

global uniform float veh_clock;
#include "res://shaders/desert_noise.gdshaderinc"

uniform float gravity = 9.8;

uniform float linger = 70.0;
uniform float fade = 5.0;


uniform vec4 shape_a[9];



uniform bool facade_aa = true;

group_uniforms finishes;


uniform vec3 panel_white : source_color = vec3(0.80, 0.79, 0.76);
uniform vec3 panel_grey : source_color = vec3(0.66, 0.66, 0.64);
uniform vec3 panel_cream : source_color = vec3(0.79, 0.74, 0.63);
uniform vec3 brick_sand : source_color = vec3(0.74, 0.70, 0.62);
uniform vec3 brick_red : source_color = vec3(0.50, 0.30, 0.23);
uniform vec3 tile_col : source_color = vec3(0.70, 0.72, 0.72);
uniform vec3 break_col : source_color = vec3(0.60, 0.58, 0.54);
uniform vec3 wood_col : source_color = vec3(0.42, 0.29, 0.18);
uniform vec3 steel_col : source_color = vec3(0.30, 0.19, 0.12);
uniform vec3 glass_col : source_color = vec3(0.10, 0.12, 0.14);
uniform vec3 ceiling_col : source_color = vec3(0.74, 0.73, 0.70);
uniform vec3 dust_col : source_color = vec3(0.62, 0.60, 0.56);

uniform float dusting : hint_range(0.0, 1.0) = 0.35;
group_uniforms;

varying flat int v_kind;
varying flat int v_finish;
varying flat float v_tone;
varying flat float v_down;
varying vec3 v_wn;
varying vec2 v_uv;

vec3 qrot(vec4 q, vec3 v) {
	return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v);
}

vec3 arot(vec3 axis, float a, vec3 v) {
	float c = cos(a);
	float s = sin(a);
	return v * c + cross(axis, v) * s + axis * dot(axis, v) * (1.0 - c);
}

void vertex() {
	vec4 C = INSTANCE_CUSTOM;
	int shape = int(floor(C.z * 0.25));
	int mine = int(UV2.y + 0.5);
	float sc = C.z - float(shape) * 4.0;
	float t = veh_clock - C.x;
	float tl = max(C.y, 0.0);
	vec3 p0 = MODEL_MATRIX[3].xyz;
	vec3 v0 = MODEL_MATRIX[0].xyz;
	vec3 w = MODEL_MATRIX[1].xyz;
	vec3 qx = MODEL_MATRIX[2].xyz;
	vec4 q = vec4(qx, sqrt(max(0.0, 1.0 - dot(qx, qx))));
	vec4 S = shape_a[clamp(shape, 0, 8)];
	float k = max(S.x, 0.02);


	vec3 vt = vec3(0.0, -gravity / k, 0.0);
	float tf = clamp(t, 0.0, tl);
	float ek = exp(-k * tf);
	vec3 pos = p0 + vt * tf + (v0 - vt) * ((1.0 - ek) / k);
	vec3 vl = vt + (v0 - vt) * ek;
	float settle = max(S.y, 0.5);
	float tau = tf;
	float s = max(t - tl, 0.0);
	if (t > tl) {
		tau = tl + (1.0 - exp(-settle * s)) / settle;

		pos += vec3(vl.x, 0.0, vl.z) * S.w * ((1.0 - exp(-7.0 * s)) / 7.0);

		float vy = max(-vl.y, 0.0) * S.z;
		float hop = 2.0 * vy / gravity;
		if (s < hop) {
			pos.y += vy * s - 0.5 * gravity * s * s;
		}
	}

	float wl = length(w);
	vec3 axis = wl > 1e-4 ? w / wl : vec3(0.0, 1.0, 0.0);
	float turn = wl * (tau - (tl + 1.0 / settle));
	float gone = smoothstep(linger, linger + fade, t);
	vec3 lp = arot(axis, turn, qrot(q, VERTEX * sc * (1.0 - 0.6 * gone)));
	vec3 ln = arot(axis, turn, qrot(q, NORMAL));
	pos.y -= gone * 0.35 * sc;
	vec3 world = pos + lp;
	v_wn = ln;
	v_kind = int(UV2.x + 0.5);
	v_finish = int(mod(C.w, 8.0));
	v_tone = floor(C.w / 8.0);
	v_down = t > tl ? 1.0 : 0.0;
	v_uv = UV;
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(ln, 0.0)).xyz);

	if (mine != shape || t < 0.0 || gone >= 0.999) {
		VERTEX = vec3(0.0, 0.0, 1.0e6);
	}
}

vec3 finish_col(int f) {
	if (f == 1) {
		return panel_grey;
	} else if (f == 2) {
		return panel_cream;
	} else if (f == 3) {
		return brick_sand;
	} else if (f == 4) {
		return brick_red;
	} else if (f == 5) {
		return tile_col;
	}
	return panel_white;
}


float pattern_fade(vec2 fw, vec2 cell) {
	if (!facade_aa) {
		return 0.0;
	}
	vec2 n = fw / cell;
	return smoothstep(0.08, 0.3, max(n.x, n.y));
}

void fragment() {
	vec2 p = v_uv;

	vec2 p_fw = fwidth(v_uv);
	float tn = fract(v_tone * 0.618);
	float fine = vnoise(p * 23.0 + v_tone * 3.1);
	float mid = vnoise(p * 6.0 + v_tone * 1.7);
	vec3 col = break_col;
	float rough = 0.95;
	float metal = 0.0;
	float spec = 0.35;
	bool brick = v_finish == 3 || v_finish == 4;
	bool burnt = v_finish == 7;
	int kind = v_kind;

	if (kind == 0 && v_finish >= 6) {
		kind = 2;
	}
	if (kind == 0) {

		col = finish_col(v_finish) * (0.86 + 0.16 * mid);
		if (brick) {
			float course = floor(p.y / 0.077);
			float off = mod(course, 2.0) * 0.5;
			float mx = fract(p.x / 0.25 + off);
			float my = fract(p.y / 0.077);
			float mortar = max(1.0 - smoothstep(0.0, 0.06, mx) * smoothstep(1.0, 0.94, mx),
				1.0 - smoothstep(0.0, 0.14, my) * smoothstep(1.0, 0.86, my));
			vec3 paint = col;
			col = mix(col * (0.85 + 0.25 * hash12(vec2(floor(p.x / 0.25 + off), course))),
				vec3(0.6, 0.58, 0.54), mortar * 0.7);
			col = mix(col, mix(paint * 0.975, vec3(0.6, 0.58, 0.54), 0.19 * 0.7),
				pattern_fade(p_fw, vec2(0.25, 0.077)));
		} else if (v_finish == 5) {
			vec2 tf = fract(p / 0.15);
			float grout = max(1.0 - smoothstep(0.0, 0.1, tf.x) * smoothstep(1.0, 0.9, tf.x),
				1.0 - smoothstep(0.0, 0.1, tf.y) * smoothstep(1.0, 0.9, tf.y));
			vec3 glaze = col;
			col = mix(col, vec3(0.45, 0.45, 0.43), grout * 0.6);
			col = mix(col, mix(glaze, vec3(0.45, 0.45, 0.43), 0.19 * 0.6), pattern_fade(p_fw, vec2(0.15)));
			rough = 0.6;
		}
		col *= 1.0 - 0.18 * smoothstep(0.55, 0.9, fine);
	} else if (kind == 2) {

		vec3 paper = mix(vec3(0.74, 0.66, 0.52), vec3(0.55, 0.62, 0.66), tn);
		paper = mix(paper, vec3(0.72, 0.56, 0.48), step(0.66, fract(tn * 7.0)) * 0.6);
		col = paper * (0.9 + 0.12 * fine);
		col *= 0.97 + 0.05 * sin(p.x * 40.0);
	} else if (kind == 3) {

		col = mix(vec3(0.42, 0.25, 0.18), vec3(0.48, 0.40, 0.30), tn) * (0.85 + 0.2 * fine);
		rough = 0.8;
	} else if (kind == 4) {
		col = ceiling_col * (0.9 + 0.1 * fine);
	} else if (kind == 8 || kind == 12) {

		col = brick ? finish_col(v_finish) * (0.8 + 0.3 * mid) : break_col;
		float stones = smoothstep(0.62, 0.78, vnoise(p * 31.0 + v_tone));
		col = mix(col, col * vec3(0.78, 0.76, 0.74), stones * 0.7);
		float pit = smoothstep(0.7, 0.86, vnoise(p * 13.0 - v_tone));
		col *= 1.0 - 0.35 * pit;
		col *= 0.8 + 0.3 * mid;
		col = mix(col, vec3(0.36, 0.22, 0.14), step(0.9, vnoise(p * 9.0 + 7.0)) * 0.45);
		rough = 1.0;
	} else if (kind == 6) {

		vec3 paint = mix(vec3(0.62, 0.60, 0.56), vec3(0.35, 0.27, 0.20), step(0.5, tn));
		paint = mix(paint, vec3(0.70, 0.70, 0.68), step(0.8, tn));
		float flake = smoothstep(0.55, 0.7, vnoise(p * 17.0 + v_tone));
		col = mix(paint, wood_col * 0.9, flake) * (0.88 + 0.15 * fine);
		rough = 0.75;
	} else if (kind == 13) {

		float grain = sin(p.x * 3.0 + vnoise(vec2(p.x * 0.6, p.y * 40.0)) * 6.0 + p.y * 90.0);
		col = wood_col * (0.75 + 0.5 * tn) * (0.88 + 0.1 * grain + 0.1 * fine);
		rough = 0.85;
	} else if (kind == 11) {
		col = steel_col * (0.7 + 0.5 * fine);
		rough = 0.7;
		metal = 0.35;
	} else if (kind == 10) {
		col = glass_col;
		rough = 0.06;
		spec = 0.8;
		metal = 0.2;
	}
	if (burnt) {
		col *= mix(0.25, 0.6, mid);
	}

	float up = smoothstep(0.55, 0.95, normalize(v_wn).y) * v_down;
	col = mix(col, dust_col * (0.9 + 0.15 * fine), up * dusting);
	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;
}
