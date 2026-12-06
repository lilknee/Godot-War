shader_type spatial;























render_mode blend_mix, unshaded, cull_disabled, depth_draw_never,
	skip_vertex_transform;

uniform float fx_clock = 0.0;
uniform float water_y = -2.25;

uniform vec2 wind = vec2(0.0);

uniform float soft = 0.7;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;

varying float v_a;
varying float v_kind;
varying float v_x;
varying float v_seed;
varying float v_var;
varying float v_y;
varying vec4 v_col;


float h2(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}


float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x),
		mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}


float fbm2(vec2 p) {
	return 0.55 * n2(p) + 0.30 * n2(p * 2.07 + 7.3) + 0.15 * n2(p * 4.31 + 1.7);
}


float scene_z(vec2 uv, mat4 inv_proj) {
	float d = texture(scene_depth, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 v = inv_proj * vec4(vec3(uv, d) * 2.0 - 1.0, 1.0);
#else
	vec4 v = inv_proj * vec4(uv * 2.0 - 1.0, d, 1.0);
#endif
	return v.z / v.w;
}


void vertex() {
	vec3 v0 = MODEL_MATRIX[0].xyz;
	vec3 tk = MODEL_MATRIX[1].xyz;
	vec3 sz = MODEL_MATRIX[2].xyz;
	vec3 p0 = MODEL_MATRIX[3].xyz;
	float life = tk.y;
	float t = fx_clock - tk.x;
	float kind = tk.z;
	v_kind = kind;
	v_seed = INSTANCE_CUSTOM.x;
	v_var = INSTANCE_CUSTOM.z;
	v_col = COLOR;
	if (life <= 0.0 || t < 0.0 || t > life) {

		v_a = 0.0;
		v_x = 1.0;
		v_y = 0.0;
		VERTEX = (VIEW_MATRIX * vec4(p0, 1.0)).xyz;
	} else {
		float x = t / life;
		float g = sz.z;
		float k = max(INSTANCE_CUSTOM.w, 0.05);

		vec3 vt = vec3(0.0, -g / k, 0.0);
		float e = exp(-k * t);
		vec3 p = p0 + vt * t + (v0 - vt) * ((1.0 - e) / k);
		vec3 vel = vt + (v0 - vt) * e;
		float share = kind < 0.5 ? 0.25 : (kind < 2.5 ? 1.0 : (kind < 3.5 ? 0.0 : 0.3));
		p.xz += wind * (t * share);

		float s = mix(sz.x, sz.y, 1.0 - (1.0 - x) * (1.0 - x));
		vec3 right = normalize(INV_VIEW_MATRIX[0].xyz);
		vec3 up = normalize(INV_VIEW_MATRIX[1].xyz);
		vec3 wp;
		if (kind > 2.5 && kind < 3.5) {

			wp = vec3(p.x, water_y + 0.025, p.z) + vec3(VERTEX.x, 0.0, VERTEX.y) * s;
		} else {


			vec2 sv = vec2(dot(vel, right), dot(vel, up));
			float sl = length(sv);
			vec2 d = sl > 1e-3 ? sv / sl : vec2(0.0, 1.0);
			float len = s * (1.0 + INSTANCE_CUSTOM.y * sl);
			vec3 al = right * d.x + up * d.y;
			vec3 aw = right * (-d.y) + up * d.x;
			wp = p + al * (VERTEX.y * len) + aw * (VERTEX.x * s);
		}



		float a = 1.0;
		if (kind < 0.5) {
			a = 1.0 - smoothstep(0.62, 1.0, x);
		} else if (kind < 2.5) {
			a = smoothstep(0.0, 0.12, x) * pow(max(1.0 - x, 0.0), 1.4);
		} else if (kind < 3.5) {
			a = smoothstep(0.0, 0.05, x) * pow(max(1.0 - x, 0.0), 1.25);
		} else {
			a = smoothstep(0.0, 0.04, x) * (1.0 - smoothstep(0.45, 1.0, x));
		}


		if (kind < 0.5 || kind > 3.5) {
			a *= smoothstep(water_y - 0.08, water_y + 0.22, p.y);
		} else if (kind < 2.5) {
			a *= smoothstep(water_y - 0.2, water_y + 0.6, p.y);
		}
		v_a = a;
		v_x = x;
		v_y = p.y;
		VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	}
}


void fragment() {
	if (v_a <= 0.002) {
		discard;
	}
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q);
	float sd = v_seed * 61.7;
	float a = 0.0;
	vec3 col = v_col.rgb;
	if (v_kind < 0.5) {
		a = 1.0 - smoothstep(0.35, 1.0, r);
	} else if (v_kind < 2.5) {


		float w = fbm2(q * 1.7 + vec2(sd, sd * 0.37) + v_x * 0.9);
		a = 1.0 - smoothstep(0.30, 1.0, r + (w - 0.5) * 0.62);
		a *= 0.62 + 0.38 * fbm2(q * 3.3 - vec2(sd * 0.61, sd) - v_x * 1.3);

		col *= mix(0.80, 1.07, clamp(0.5 + 0.55 * q.y, 0.0, 1.0));
	} else if (v_kind < 3.5) {

		float lace = smoothstep(0.46, 0.70, fbm2(q * 4.2 + vec2(sd, -sd) + v_x * 0.8));
		if (v_var < 0.5) {


			float wob = fbm2(q * 1.6 + vec2(-sd, sd)) - 0.5;
			float patch = 1.0 - smoothstep(0.05, 0.9, r + wob * 0.55 + v_x * 0.3);
			float rim = exp(-pow((r + wob * 0.3 - 0.78) / 0.10, 2.0));
			a = (patch * lace + rim * lace * 0.6) * (1.0 - smoothstep(0.9, 1.0, r));
		} else {

			float wob = fbm2(q * 2.4 + vec2(sd * 0.3, -sd)) - 0.5;
			float ring = exp(-pow((r + wob * 0.12 - 0.84) / 0.09, 2.0));
			a = ring * smoothstep(0.35, 0.65, fbm2(q * 3.1 - vec2(sd)));
		}
	} else {

		float w = fbm2(vec2(q.x * 3.2, q.y * 1.1) + vec2(sd));
		a = 1.0 - smoothstep(0.15, 1.0, r + (w - 0.5) * 0.8);

		a *= smoothstep(0.30, 0.62, fbm2(vec2(q.x * 7.0, q.y * 1.6) - vec2(sd)));
		col *= mix(0.86, 1.04, clamp(0.5 + 0.5 * q.y, 0.0, 1.0));
	}
	if (v_kind > 0.5 && v_kind < 2.5) {
		float sz = scene_z(SCREEN_UV, INV_PROJECTION_MATRIX);
		a *= clamp((VERTEX.z - sz) / max(soft, 0.01), 0.0, 1.0);
	}
	ALBEDO = col;
	ALPHA = clamp(a * v_a * v_col.a, 0.0, 1.0);
}
