























#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2DArray albedo_array : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray normal_array : filter_linear_mipmap_anisotropic, repeat_enable;




uniform vec4 layer_param[64];

uniform int style = 0;
uniform vec3 team_color : source_color = vec3(0.07, 0.22, 0.55);





uniform vec4 grp_q[16];
uniform vec4 grp_t[16];
uniform int beacon_mask = 0;


uniform float build = 2.0;
uniform float piece_time = 0.07;



uniform float lamps : hint_range(0.0, 1.0) = 1.0;
uniform float interior : hint_range(0.0, 1.0) = 0.25;
uniform float weld : hint_range(0.0, 1.0) = 0.0;
uniform float beacon_on : hint_range(0.0, 1.0) = 0.0;
uniform vec3 lamp_color : source_color = vec3(1.0, 0.80, 0.56);
uniform vec3 weld_color : source_color = vec3(0.62, 0.78, 1.0);
uniform vec3 beacon_color : source_color = vec3(1.0, 0.52, 0.08);

#ifdef KIT_HOLE










uniform vec3 hole_centre = vec3(0.0, 1.0, 0.0);
uniform float hole_r = 2.95;
uniform float hole_k = 0.12;
#endif

group_uniforms factory_weather;


uniform vec3 snow_tint : source_color = vec3(0.86, 0.89, 0.93);
uniform vec3 snow_shade : source_color = vec3(0.66, 0.75, 0.90);
uniform float snow_cling : hint_range(0.0, 1.0) = 0.36;
uniform float snow_soft : hint_range(0.02, 0.8) = 0.3;
uniform float snow_lie : hint_range(0.0, 1.0) = 1.0;
uniform float snow_break : hint_range(0.0, 1.0) = 0.28;
uniform float snow_rime : hint_range(0.0, 0.5) = 0.10;


uniform vec3 sand_tint : source_color = vec3(0.70, 0.58, 0.41);
uniform float sand_lie : hint_range(0.0, 1.0) = 0.55;
uniform float sand_foot : hint_range(0.0, 2.0) = 0.7;
uniform float bleach : hint_range(0.0, 0.5) = 0.10;

uniform vec3 moss_tint : source_color = vec3(0.22, 0.27, 0.13);
uniform float damp_foot : hint_range(0.0, 2.0) = 0.9;
uniform float damp : hint_range(0.0, 1.0) = 0.35;
group_uniforms;

varying vec3 w_pos;
varying vec3 w_nrm;
varying vec3 l_pos;
varying float v_flash;

vec3 qrot(vec4 q, vec3 v) {
	return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v);
}

void vertex() {
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	vec3 t = TANGENT;
	vec3 b = BINORMAL;
	int g = int(UV2.y + 0.5);
	v_flash = 0.0;
	if (g > 0 && g < 16) {
		vec4 q = grp_q[g];
		v = qrot(q, v) + grp_t[g].xyz;
		n = qrot(q, n);
		t = qrot(q, t);
		b = qrot(q, b);
		if (((beacon_mask >> g) & 1) == 1) {

			vec3 wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
			vec2 e = normalize((CAMERA_POSITION_WORLD - wp).xz + vec2(1e-4));
			vec2 r = normalize(qrot(q, vec3(1.0, 0.0, 0.0)).xz + vec2(1e-4));
			v_flash = pow(max(dot(r, e), 0.0), 7.0) + 0.5 * pow(max(-dot(r, e), 0.0), 18.0);
		}
	}

	if (build < 1.5) {
		float k = clamp((build - COLOR.b) / piece_time, 0.0, 1.0);
		if (k <= 0.0) {
			v = vec3(0.0, -200.0, 0.0);
		} else {
			float e = k * k * (3.0 - 2.0 * k);
			v.y += UV2.x * (1.0 - e);
		}
	}
	VERTEX = v;
	NORMAL = n;
	TANGENT = t;
	BINORMAL = b;
	l_pos = v;
	w_pos = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(n, 0.0)).xyz);
}

void fragment() {
#ifdef KIT_HOLE
	float hole_depth = FRAGCOORD.z;
	if (!IN_SHADOW_PASS && w_pos.y < hole_centre.y - 0.002) {


		bool ortho = PROJECTION_MATRIX[3][3] > 0.5;
		vec3 back = ortho ? normalize(INV_VIEW_MATRIX[2].xyz) : normalize(CAMERA_POSITION_WORLD - w_pos);
		vec3 q = w_pos + back * ((hole_centre.y - w_pos.y) / max(back.y, 1e-3));
		if (length(q.xz - hole_centre.xz) > hole_r) {
			discard;
		}
		float qz = (VIEW_MATRIX * vec4(q, 1.0)).z;
		float z = mix(qz, VERTEX.z, hole_k);
		vec3 at = ortho ? vec3(VERTEX.xy, z) : VERTEX * (z / min(VERTEX.z, -1e-4));
		vec4 clip = PROJECTION_MATRIX * vec4(at, 1.0);
		hole_depth = clip.z / clip.w;
	}
	DEPTH = hole_depth;
#endif
	int layer = int(COLOR.g * 255.0 + 0.5);
	vec4 P = layer_param[layer];
	int kind = int(P.w + 0.5);
	if (kind == 2) {
		layer += style;
		P = layer_param[layer];
	}
	vec3 uvw = vec3(UV, float(layer));
	vec3 col = texture(albedo_array, uvw).rgb;
	vec3 nm = texture(normal_array, uvw).rgb;
	float ao = COLOR.r;
	float outside = COLOR.a;
	float rough = P.x;
	float metal = P.y;
	vec3 emit = vec3(0.0);
	vec3 n = normalize(w_nrm);
	float foot = 1.0 - smoothstep(0.0, 1.0, l_pos.y);

	if (kind == 1) {
		col *= team_color * 1.15;
	}


	float patch = fbm2(w_pos.xz * 2.6 + vec2(w_pos.y * 1.3));
	if (kind == 10) {
	} else if (style == 2) {
		float up = smoothstep(snow_cling, min(snow_cling + snow_soft, 1.0), n.y);
		float lie = snow_lie * up * outside * mix(1.0, patch * 0.5 + 0.75, snow_break);

		lie *= kind == 1 ? 0.15 : 1.0;
		lie *= (kind == 3 || kind == 4 || kind == 5 || kind == 8 || kind == 11) ? 0.0 : 1.0;
		lie = kind == 6 ? 1.0 : clamp(lie, 0.0, 1.0);
		float lit_face = kind == 6 ? smoothstep(-0.35, 0.85, n.y) : smoothstep(0.25, 0.85, lie);
		vec3 lay = mix(snow_shade, snow_tint, lit_face);
		col = mix(col, lay, lie);
		float rime = snow_rime * (1.0 - lie) * outside * smoothstep(0.4, 3.0, l_pos.y)
				* (0.6 + 0.4 * fbm2(w_pos.xz * 7.0 + w_pos.y * 3.0));
		col = mix(col, snow_tint, clamp(rime, 0.0, 1.0));
		float gl = hash12(floor(w_pos.xz * 9.0 + vec2(w_pos.y * 2.3)) + 0.5);
		col += smoothstep(0.95, 1.0, gl) * 0.35 * lie * smoothstep(0.35, 0.9, n.y);
		rough = mix(rough, 0.58, lie);
		metal *= 1.0 - lie;
	} else if (style == 1) {
		float flat_ = smoothstep(0.62, 0.92, n.y);
		float lie = sand_lie * flat_ * outside * smoothstep(0.35, 0.75, patch);
		float up_wall = sand_foot * foot * outside * (1.0 - flat_) * (0.5 + 0.5 * patch);
		float s = clamp(max(lie, up_wall) * (kind == 6 || kind >= 3 && kind <= 5 ? 0.0 : 1.0), 0.0, 1.0);
		col = mix(col, sand_tint, s);
		col = mix(col, col * 1.12 + vec3(0.03, 0.025, 0.015), bleach * outside * smoothstep(0.0, 0.6, n.y + 0.4));
		rough = mix(rough, 0.95, s);
	} else {
		float wet = damp_foot * foot * outside * (0.55 + 0.45 * patch);
		float k = kind >= 3 && kind <= 8 ? 0.0 : clamp(wet, 0.0, 1.0);
		col = mix(col, col * moss_tint * 3.0, k * 0.55);
		col *= 1.0 - damp * k * 0.5;
		rough = mix(rough, 0.55, k * 0.4);
	}




	if (kind == 3) {
		rough = 0.12;
		metal = 0.3;
		emit += lamp_color * 0.025 * lamps + weld_color * weld * 1.2;
	} else if (kind == 4) {
		emit += col * lamp_color * 2.2 * lamps;
	} else if (kind == 5) {


		col = mix(col, beacon_color * 0.9, 0.8);
		emit += beacon_color * (0.18 + 6.0 * v_flash) * beacon_on + beacon_color * 0.08;
	} else if (kind == 8) {
		emit += weld_color * weld * 9.0;
	} else if (kind == 9) {
		emit += col * lamp_color * 0.06 * lamps;
	} else if (kind == 11) {
		emit += col * 1.6 * lamps;
	} else if (kind == 7) {
		rough = min(rough, 0.18);
	}
	emit += col * lamp_color * interior * lamps * (1.0 - outside) * (0.4 + 0.6 * ao);



	ALBEDO = col * mix(1.0, ao, kind == 10 || kind == 6 ? 0.35 : 0.92);
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = kind == 7 ? 0.6 : 0.45;
	EMISSION = emit;
}
