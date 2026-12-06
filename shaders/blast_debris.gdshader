shader_type spatial;








































render_mode skip_vertex_transform, cull_back, depth_draw_opaque;

global uniform float veh_clock;
#include "res://shaders/desert_noise.gdshaderinc"
#include "res://shaders/blast_debris_path.gdshaderinc"


uniform float linger = 45.0;
uniform float fade = 4.0;


uniform vec4 shape_a[16];


uniform vec4 shape_b[16];

uniform float air_k[8];

uniform float twirl_max = 9.0;

group_uniforms look;



uniform vec3 mason_in0 : source_color = vec3(0.52, 0.30, 0.22);
uniform vec3 mason_in1 : source_color = vec3(0.55, 0.36, 0.28);
uniform vec3 mason_in3 : source_color = vec3(0.58, 0.57, 0.54);
uniform vec3 steel_col : source_color = vec3(0.33, 0.32, 0.31);
uniform vec3 rust_col : source_color = vec3(0.33, 0.17, 0.09);
uniform vec3 wood_col : source_color = vec3(0.40, 0.28, 0.17);
uniform vec3 split_col : source_color = vec3(0.70, 0.58, 0.40);
uniform vec3 sheet_col : source_color = vec3(0.46, 0.47, 0.47);
uniform vec3 cloth_col : source_color = vec3(0.55, 0.47, 0.33);

uniform vec3 dust_col : source_color = vec3(0.62, 0.58, 0.50);
uniform float dusting : hint_range(0.0, 1.0) = 0.22;

uniform float soot : hint_range(0.0, 1.0) = 0.7;

uniform float glow : hint_range(0.0, 12.0) = 1.5;
uniform float cool : hint_range(0.2, 12.0) = 2.2;
group_uniforms;

varying flat int v_kind;
varying flat float v_tone;
varying flat float v_heat;
varying flat float v_seed;
varying flat float v_down;
varying flat float v_t;
varying flat vec3 v_col;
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
	int code = int(floor(C.z * 0.25));
	int shape = code - (code / 16) * 16;
	int mine = int(UV2.y + 0.5);
	float t = veh_clock - C.x;
	float gone = smoothstep(linger, linger + fade, t);
	v_kind = int(UV2.x + 0.5);
	v_uv = UV;
	v_wn = vec3(0.0, 1.0, 0.0);
	v_tone = 0.0;
	v_heat = 0.0;
	v_seed = 0.0;
	v_down = 0.0;
	v_t = t;
	v_col = COLOR.rgb;


	if (mine != shape || t < 0.0 || gone >= 0.999) {
		VERTEX = vec3(0.0, 0.0, 1.0e6);
		NORMAL = vec3(0.0, 0.0, 1.0);
	} else {
		shape = clamp(shape, 0, 15);
		float sc = C.z - float(code) * 4.0;
		float drag = max(shape_a[shape].x, 0.02) * max(air_k[clamp(code / 16, 0, 7)], 1.0);
		float pk = C.w;
		float tone = mod(pk, 64.0);
		pk = floor(pk / 64.0);
		float heat = mod(pk, 64.0) / 63.0;
		pk = floor(pk / 64.0);
		float twirl = (mod(pk, 64.0) - 32.0) / 31.0 * twirl_max;
		float seed = floor(pk / 64.0) / 63.0;
		float live = C.y < 0.0 ? 0.0 : 1.0;
		float tl = abs(C.y);
		vec3 p0 = MODEL_MATRIX[3].xyz;
		vec3 v0 = MODEL_MATRIX[0].xyz;
		vec3 w = MODEL_MATRIX[1].xyz;
		vec3 qx = MODEL_MATRIX[2].xyz;
		vec4 q = vec4(qx, sqrt(max(0.0, 1.0 - dot(qx, qx))));
		vec4 S = shape_a[shape];
		vec4 T = shape_b[shape];
		vec3 vel;
		float ts;
		vec3 pos = bd_path(p0, v0, drag, tl, S.z * live, S.w * live, max(T.x, 0.5),
			t, vel, ts);


		float settle = max(S.y, 0.5);
		float s3 = max(t - ts, 0.0);
		float tau = t <= ts ? t : ts + (1.0 - exp(-settle * s3)) / settle;
		float tend = ts + 1.0 / settle;
		float wl = length(w);
		vec3 axis = wl > 1.0e-4 ? w / wl : vec3(0.0, 1.0, 0.0);
		float sa = seed * 6.2832;
		vec3 bax = normalize(vec3(cos(sa), 0.45, sin(sa)));
		float ta = wl * (tau - tend);
		float tb = twirl * (tau - tend);
		vec3 lp = qrot(q, VERTEX * sc * (1.0 - 0.6 * gone));
		vec3 ln = qrot(q, NORMAL);
		lp = arot(bax, tb, arot(axis, ta, lp));
		ln = arot(bax, tb, arot(axis, ta, ln));


		if (t > ts) {
			pos.y -= T.y * sc * (1.0 - exp(-settle * s3));
		}
		pos.y -= gone * 0.35 * sc;
		vec3 world = pos + lp;
		v_wn = ln;
		v_tone = tone;
		v_heat = heat;
		v_seed = seed;
		v_down = t > ts ? 1.0 : 0.0;
		VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
		NORMAL = normalize((VIEW_MATRIX * vec4(ln, 0.0)).xyz);
	}
}


vec3 mason_in(int style, vec3 face) {
	return style == 0 ? mason_in0 : (style == 1 ? mason_in1 : (style == 2 ? face * 0.86 : mason_in3));
}

void fragment() {
	vec2 p = v_uv;
	int style = int(mod(v_tone, 4.0));
	float tn = fract(v_tone * 0.127 + v_seed * 0.61);
	float fine = vnoise(p * 27.0 + v_seed * 31.0);
	float mid = vnoise(p * 7.0 + v_seed * 17.0);
	float big = vnoise(p * 2.3 + v_seed * 7.0);
	vec3 col = steel_col;
	float rough = 0.85;
	float metal = 0.0;
	float spec = 0.4;

	float glows = 0.0;
	int kind = v_kind;
	if (kind == 0) {


		col = v_col * (0.82 + 0.3 * mid);
		float chip = smoothstep(0.60, 0.70, vnoise(p * 15.0 + v_seed * 5.0) * 0.7 + 0.3 * big);
		col = mix(col, steel_col * (0.6 + 0.5 * fine), chip * 0.8);
		float rusty = smoothstep(0.55, 0.8, vnoise(p * 4.0 - v_seed * 3.0));
		col = mix(col, rust_col * (0.8 + 0.4 * fine), rusty * 0.25);
		rough = mix(0.8, 0.55, chip);
		metal = chip * 0.6;
		glows = 0.06 + 0.45 * chip;
	} else if (kind == 1) {


		float shear = smoothstep(0.35, 0.75, vnoise(vec2(p.x * 40.0, p.y * 6.0) + v_seed * 9.0));
		col = steel_col * (0.55 + 0.9 * shear);
		vec3 temper = mix(vec3(0.32, 0.30, 0.46), vec3(0.50, 0.38, 0.20), mid);
		col = mix(col, temper, 0.35 * smoothstep(0.3, 0.8, big));
		col = mix(col, rust_col, 0.3 * smoothstep(0.6, 0.85, fine));
		rough = mix(0.62, 0.38, shear);
		metal = 0.75;
		spec = 0.6;
		glows = 1.0;
	} else if (kind == 2) {

		col = vec3(0.045, 0.045, 0.05) * (0.8 + 0.6 * fine);
		col = mix(col, vec3(0.16, 0.15, 0.14), 0.3 * smoothstep(0.5, 0.9, mid));
		rough = 0.95;
		spec = 0.2;
		glows = 0.15;
	} else if (kind == 3) {

		float worn = smoothstep(0.55, 0.85, vnoise(p * 11.0 + v_seed * 3.0));
		col = mix(vec3(0.13, 0.12, 0.11), steel_col * 1.25, worn * 0.7);
		col = mix(col, rust_col * 0.9, 0.4 * smoothstep(0.4, 0.8, mid));
		rough = mix(0.85, 0.5, worn);
		metal = 0.5 + 0.3 * worn;
		glows = 0.5;
	} else if (kind == 4) {


		col = v_col * (0.84 + 0.2 * mid);
		if (style == 1) {
			float course = floor(p.y / 0.077);
			float off = mod(course, 2.0) * 0.5;
			float mx = fract(p.x / 0.25 + off);
			float my = fract(p.y / 0.077);
			float mortar = max(1.0 - smoothstep(0.0, 0.06, mx) * smoothstep(1.0, 0.94, mx),
				1.0 - smoothstep(0.0, 0.14, my) * smoothstep(1.0, 0.86, my));
			vec2 fw = fwidth(p) / vec2(0.25, 0.077);
			float far = smoothstep(0.08, 0.3, max(fw.x, fw.y));
			vec3 brick = col * (0.85 + 0.25 * hash12(vec2(floor(p.x / 0.25 + off), course)));
			col = mix(mix(brick, vec3(0.62, 0.60, 0.56), mortar * 0.7),
				mix(col * 0.975, vec3(0.62, 0.60, 0.56), 0.13), far);
		} else {
			float crack = smoothstep(0.47, 0.5, abs(vnoise(p * 5.0 + v_seed * 13.0) - 0.5) * 2.0 + 0.45);
			col *= 1.0 - 0.25 * (1.0 - crack);
			col = mix(col, mason_in(style, v_col), 0.5 * smoothstep(0.66, 0.8, big * 0.6 + mid * 0.4));
		}
		col *= 1.0 - 0.15 * smoothstep(0.55, 0.9, fine);
		rough = 0.95;
	} else if (kind == 5) {

		col = mason_in(style, v_col) * (0.75 + 0.4 * mid);
		float mortar = smoothstep(0.58, 0.7, vnoise(p * 9.0 + v_seed * 21.0));
		col = mix(col, vec3(0.66, 0.64, 0.60) * (0.85 + 0.2 * fine), mortar * (style < 2 ? 0.6 : 0.2));
		col *= 1.0 - 0.3 * smoothstep(0.7, 0.9, vnoise(p * 19.0 - v_seed * 11.0));
		rough = 1.0;
	} else if (kind == 6) {

		col = vec3(0.60, 0.59, 0.56) * (0.8 + 0.3 * mid);
		float stones = smoothstep(0.62, 0.78, vnoise(p * 31.0 + v_seed * 3.0));
		col = mix(col, col * vec3(0.76, 0.74, 0.72), stones * 0.7);
		col *= 1.0 - 0.3 * smoothstep(0.7, 0.86, vnoise(p * 13.0 - v_seed * 5.0));
		col = mix(col, rust_col, step(0.9, vnoise(p * 9.0 + 7.0)) * 0.4);
		rough = 1.0;
	} else if (kind == 7) {

		col = rust_col * (0.7 + 0.6 * fine);
		rough = 0.75;
		metal = 0.4;
		glows = 0.6;
	} else if (kind == 8) {

		float grain = sin(p.x * 3.0 + vnoise(vec2(p.x * 0.6, p.y * 40.0) + v_seed * 3.0) * 6.0 + p.y * 90.0);
		col = wood_col * (0.75 + 0.5 * tn) * (0.86 + 0.1 * grain + 0.12 * fine);
		col = mix(col, vec3(0.36, 0.34, 0.31), 0.35 * smoothstep(0.4, 0.8, big));
		rough = 0.88;
		glows = 0.1;
	} else if (kind == 9) {

		float fib = vnoise(vec2(p.x * 3.0, p.y * 70.0) + v_seed * 7.0);
		col = split_col * (0.7 + 0.5 * fib) * (0.9 + 0.2 * tn);
		rough = 0.9;
		glows = 0.15;
	} else if (kind == 10) {


		float rib = 0.5 + 0.5 * sin(p.x * 82.0);
		col = sheet_col * (0.72 + 0.34 * rib) * (0.9 + 0.15 * mid);
		float run = smoothstep(0.55, 0.8, vnoise(vec2(p.x * 9.0, p.y * 1.6) + v_seed * 5.0));
		col = mix(col, rust_col * (0.9 + 0.3 * fine), run * 0.7);
		rough = mix(0.5, 0.85, run);
		metal = 0.6 * (1.0 - run);
		glows = 0.3;
	} else {

		float weave = 0.5 + 0.25 * sin(p.x * 260.0) + 0.25 * sin(p.y * 260.0);
		col = cloth_col * (0.8 + 0.25 * weave) * (0.85 + 0.25 * mid);
		rough = 1.0;
	}

	float burnt = v_heat * soot * smoothstep(0.25, 0.75, mid * 0.6 + big * 0.5);
	col = mix(col, col * vec3(0.16, 0.15, 0.14), burnt);
	rough = mix(rough, 0.95, burnt * 0.7);

	float up = smoothstep(0.5, 0.95, normalize(v_wn).y) * v_down;
	col = mix(col, dust_col * (0.9 + 0.15 * fine), up * dusting * smoothstep(0.3, 0.7, mid + 0.2));
	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = spec;

	float hot = v_heat * exp(-max(v_t, 0.0) / (cool * (0.35 + 0.65 * v_heat))) * glows;

	hot *= 0.08 + 1.1 * smoothstep(0.45, 0.85, vnoise(p * 6.0 + v_seed * 41.0) * 0.7 + 0.3 * fine);
	vec3 fire = mix(vec3(0.55, 0.05, 0.0), vec3(1.0, 0.38, 0.06), smoothstep(0.08, 0.45, hot));
	fire = mix(fire, vec3(1.0, 0.82, 0.45), smoothstep(0.45, 0.95, hot));
	EMISSION = fire * hot * glow;
}
