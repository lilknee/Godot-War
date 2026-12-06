




























shader_type spatial;
render_mode cull_disabled;

#include "res://shaders/desert_noise.gdshaderinc"

uniform sampler2DArray paint : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D mask : filter_linear_mipmap, repeat_disable;

uniform float lift : hint_range(0.5, 3.0) = 1.0;

uniform float rough_floor : hint_range(0.0, 1.0) = 0.42;
uniform float glass_rough : hint_range(0.0, 1.0) = 0.10;

group_uniforms snow;
uniform float snow_lie : hint_range(0.0, 1.0) = 0.0;
uniform vec3 snow_tint : source_color = vec3(0.82, 0.85, 0.90);
uniform vec3 snow_shade : source_color = vec3(0.70, 0.78, 0.94);
uniform float snow_cling : hint_range(0.0, 1.0) = 0.42;
uniform float snow_soft : hint_range(0.02, 0.8) = 0.34;
uniform float snow_scale : hint_range(0.2, 20.0) = 3.4;
uniform float snow_break : hint_range(0.0, 1.0) = 0.42;
uniform float snow_rough : hint_range(0.0, 1.0) = 0.60;

uniform float drift_h : hint_range(0.0, 0.6) = 0.24;
group_uniforms;

group_uniforms alarm;
uniform vec3 lamp_col : source_color = vec3(1.0, 0.52, 0.08);
uniform float lamp_energy : hint_range(0.0, 16.0) = 6.0;
uniform float flash_hz : hint_range(0.2, 4.0) = 1.35;

uniform vec3 lamp_at[4];
uniform float spill : hint_range(0.0, 2.0) = 0.55;
uniform float spill_reach : hint_range(0.05, 1.5) = 0.42;
group_uniforms;


group_uniforms burnt;
uniform vec3 soot : source_color = vec3(0.040, 0.036, 0.033);
uniform vec3 char_col : source_color = vec3(0.085, 0.070, 0.060);
uniform vec3 blister : source_color = vec3(0.22, 0.16, 0.11);
uniform vec3 ash : source_color = vec3(0.36, 0.34, 0.32);
group_uniforms;

varying vec3 w_pos;
varying vec3 w_nrm;
varying vec3 m_pos;
varying flat vec4 inst;

void vertex() {
	inst = INSTANCE_CUSTOM;
	if (INSTANCE_CUSTOM.g > 2.5) {


		vec3 h = _hash33(VERTEX * 5.0 + vec3(INSTANCE_CUSTOM.a * 37.0));
		VERTEX.xz += (h.xz - 0.5) * 0.16;
		VERTEX.y *= 0.55 + h.y * 0.9;
	}
	m_pos = VERTEX;
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;



	mat3 m = mat3(MODEL_MATRIX);
	vec3 s2 = vec3(dot(m[0], m[0]), dot(m[1], m[1]), dot(m[2], m[2]));
	w_nrm = normalize(m[0] * (NORMAL.x / s2.x) + m[1] * (NORMAL.y / s2.y) + m[2] * (NORMAL.z / s2.z));
}

void fragment() {
	vec3 n = normalize(w_nrm);
	if (!FRONT_FACING) {

		ALBEDO = vec3(0.012, 0.012, 0.013);
		ROUGHNESS = 1.0;
		METALLIC = 0.0;
		SPECULAR = 0.0;
		NORMAL = normalize((VIEW_MATRIX * vec4(-n, 0.0)).xyz);
	} else {
		vec4 mk = texture(mask, UV);
		vec3 col = texture(paint, vec3(UV, inst.r)).rgb * lift;
		float glass = 1.0 - mk.a;
		float rough = mix(max(mk.r, rough_floor), glass_rough, glass);
		float metal = mk.g * (1.0 - glass);

		float flat_k = step(2.5, inst.g);
		float burnt = (inst.g > 0.5 && inst.g < 2.5) || inst.g > 3.5 ? 1.0 : 0.0;
		if (flat_k > 0.5) {

			vec2 q = w_pos.xz * 7.0;
			n = normalize(n + vec3(fbm2(q), 0.0, fbm2(q.yx + 31.0)) * 0.95);
			col *= 0.62 + 0.38 * smoothstep(-0.5, 0.5, fbm2(q * 0.6 + 9.0));
			col = mix(col, vec3(0.035, 0.036, 0.04), glass);
			rough = max(rough, 0.7);
			glass = 0.0;
		}
		if (burnt > 0.0) {



			float n1 = fbm2(w_pos.xz * 1.9 + vec2(w_pos.y * 2.3));
			float n2 = fbm2(w_pos.xz * 6.5 + vec2(w_pos.y * 5.1) + 17.0);
			float lum = dot(col, vec3(0.30, 0.59, 0.11));
			vec3 b = mix(blister, char_col, smoothstep(-0.25, 0.45, n1));
			b = mix(b, ash, smoothstep(0.10, 0.70, n2) * smoothstep(0.35, 0.9, n.y) * 0.55);
			b *= 0.80 + 1.5 * clamp(lum, 0.0, 0.5);
			b = mix(b, soot, max(glass, smoothstep(0.30, 0.85, n1 * 0.5 + 0.5 - n.y * 0.25) * 0.45));
			col = mix(col, b, burnt);
			rough = mix(rough, 0.96, burnt);
			metal *= 1.0 - burnt;
		}



		float lie = snow_lie * (1.0 - step(1.5, inst.g));
		float lying = 0.0;
		if (lie > 0.0) {
			float up = smoothstep(snow_cling, min(snow_cling + snow_soft, 1.0), n.y);
			float patch = mix(1.0, fbm2(w_pos.xz * snow_scale + vec2(w_pos.y * snow_scale * 0.5)) * 0.5 + 0.75,
				snow_break);
			lying = clamp(lie * up * patch, 0.0, 1.0);


			float bank = smoothstep(drift_h, drift_h * 0.25, m_pos.y
				+ fbm2(w_pos.xz * 2.3) * drift_h * 0.45);
			lying = max(lying, clamp(lie * bank * smoothstep(-0.55, 0.15, n.y), 0.0, 1.0));
			vec3 lay = mix(snow_shade, snow_tint, smoothstep(0.25, 0.85, lying));
			col = mix(col, lay, lying);
			rough = mix(rough, snow_rough, lying);
			metal *= 1.0 - lying;
		}

		ALBEDO = col;
		ROUGHNESS = rough;
		METALLIC = metal;
		SPECULAR = 0.4;
		NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);


		if (inst.b > 0.5 && inst.g < 0.5) {
			float on = step(0.5, fract(TIME * flash_hz + inst.a));
			float near = 0.0;
			for (int i = 0; i < 4; i++) {
				vec3 d = m_pos - lamp_at[i];
				near = max(near, exp(-dot(d, d) / (spill_reach * spill_reach)));
			}
			EMISSION = lamp_col * on * (1.0 - lying) * (mk.b * lamp_energy + near * spill * (1.0 - glass));
		}
	}
}
