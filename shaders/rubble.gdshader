











shader_type spatial;
render_mode cull_back;

#include "res://shaders/rubble_scan.gdshaderinc"


uniform vec3 brick_tone : source_color = vec3(0.40, 0.30, 0.26);
uniform float mud_dark : hint_range(0.4, 1.2) = 0.8;

uniform float dust_up : hint_range(0.0, 0.5) = 0.18;

uniform float grain_scale = 9.0;

varying vec3 w_pos;
varying vec3 w_nrm;
varying vec4 tint;
varying vec2 plane;
varying flat int v_kind;
varying flat int v_layer;

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);



	tint = vec4(mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb)), COLOR.a);
	plane = UV;
	v_kind = int(UV2.x + 0.5);
	v_layer = int(UV2.y + 0.5);
}

float r_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float r_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(r_hash(i), r_hash(i + vec2(1.0, 0.0)), u.x),
		mix(r_hash(i + vec2(0.0, 1.0)), r_hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	vec3 n = normalize(w_nrm);
	vec3 d_px = dFdx(w_pos);
	vec3 d_py = dFdy(w_pos);
	vec2 d_ux = dFdx(plane);
	vec2 d_uy = dFdy(plane);
	vec3 col = tint.rgb;
	float rough = 0.95;
	float ao = 1.0;
	vec3 wn = n;
	vec2 tn = vec2(0.0);
	bool planar = false;
	if (v_kind == 0) {


		float lb = v_layer == 1 ? 2.0 : 1.0;
		float mt = smoothstep(0.55, 0.8, r_noise(w_pos.xz * 0.27 + vec2(17.3, 5.1)));
		vec3 tone_b = v_layer == 1 ? brick_tone : tint.rgb * mud_dark;
		if (v_layer == 3) {
			mt = smoothstep(0.3, 0.7, r_noise(w_pos.xz * 0.6 + vec2(3.1, 9.7)));
			tone_b = tint.rgb * 0.82;
		}
		float h;
		col = rubble_heap_col2(w_pos, n, 0.0, lb, mt, tint.rgb, tone_b, ao, rough, h, wn);
	} else if (v_kind == 1) {

		planar = true;
		col = rubble_plane_col(plane * 1.6 + vec2(float(v_layer) * 0.37, 0.0), float(v_layer), tint.rgb, ao, rough, tn);
	} else if (v_kind == 2) {

		float g = r_noise(vec2(plane.x * 0.8, plane.y * grain_scale));
		float knots = smoothstep(0.82, 0.95, r_noise(plane * vec2(1.7, 3.1) + 7.0));
		col = tint.rgb * (0.78 + 0.32 * g) * (1.0 - 0.35 * knots);
		rough = 0.85;
		planar = true;
		float a2;
		vec2 t2;
		vec3 dust = rubble_plane_col(plane, 0.0, vec3(1.0), a2, rough, t2);
		col *= mix(vec3(1.0), dust, 0.35);
		tn = t2 * 0.25;
	} else if (v_kind == 3) {

		float ridge = 0.5 + 0.5 * sin(plane.x * 6.2832 / 0.2);
		col = tint.rgb * (0.86 + 0.18 * ridge);
		planar = true;
		float a2;
		vec2 t2;
		vec3 dust = rubble_plane_col(plane, 0.0, vec3(1.0), a2, rough, t2);
		col *= mix(vec3(1.0), dust, 0.45);
		ao = a2;
		rough = 0.72;
		tn = vec2(cos(plane.x * 6.2832 / 0.2) * 0.25, 0.0) + t2 * 0.2;
	} else {

		planar = true;
		float a2;
		vec2 t2;
		vec3 dust = rubble_plane_col(plane * 0.8, 0.0, vec3(1.0), a2, rough, t2);
		col = tint.rgb * mix(vec3(1.0), dust, 0.4);
		ao = mix(1.0, a2, 0.6);
		tn = t2 * 0.35;
	}
	col *= ao;

	col = mix(col, col * 1.08 + 0.025, smoothstep(0.45, 1.0, n.y) * dust_up * 2.0);
	if (planar && FRONT_FACING) {
		vec3 dp2perp = cross(d_py, n);
		vec3 dp1perp = cross(n, d_px);
		vec3 t_ax = dp2perp * d_ux.x + dp1perp * d_uy.x;
		vec3 b_ax = dp2perp * d_ux.y + dp1perp * d_uy.y;
		float inv = inversesqrt(max(max(dot(t_ax, t_ax), dot(b_ax, b_ax)), 1e-20));
		wn = normalize(n + (t_ax * tn.x + b_ax * tn.y) * inv);
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.3;
}
