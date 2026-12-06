shader_type spatial;











render_mode blend_premul_alpha, unshaded, depth_test_disabled, depth_draw_never, cull_disabled,
		shadows_disabled, fog_disabled, skip_vertex_transform;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

instance uniform float age = 10.0;
instance uniform float life = 0.2;
instance uniform float seed = 0.0;
instance uniform float strength = 1.0;

uniform float ball_share : hint_range(0.1, 1.0) = 0.56;

uniform vec3 col_white = vec3(6.5, 6.0, 4.4);
uniform vec3 col_yellow = vec3(5.0, 3.4, 0.9);
uniform vec3 col_orange = vec3(2.4, 0.95, 0.18);
uniform vec3 col_ember = vec3(0.32, 0.12, 0.05);

uniform float halo_hdr : hint_range(0.0, 8.0) = 1.4;
uniform vec3 halo_col = vec3(1.0, 0.62, 0.25);

uniform float white_end : hint_range(0.0, 1.0) = 0.28;
uniform float out_from : hint_range(0.0, 1.0) = 0.5;

varying vec3 v_src;
varying float v_r;


float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}


float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}


float fbm(vec2 p) {
	return vnoise(p) * 0.55 + vnoise(p * 2.07 + 5.3) * 0.3 + vnoise(p * 4.31 + 1.7) * 0.15;
}


void vertex() {

	v_src = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	v_r = length((MODEL_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	VERTEX = v_src + vec3(VERTEX.xy * v_r, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}



float scene_z(vec2 suv, mat4 inv_proj) {
	float d = textureLod(depth_tex, suv, 0.0).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 v = inv_proj * vec4(vec3(suv, d) * 2.0 - 1.0, 1.0);
#else
	vec4 v = inv_proj * vec4(suv * 2.0 - 1.0, d, 1.0);
#endif
	return v.z / v.w;
}


void fragment() {


	vec4 c = PROJECTION_MATRIX * vec4(v_src, 1.0);
	vec2 suv = c.xy / c.w * 0.5 + 0.5;
	vec4 e = PROJECTION_MATRIX * vec4(v_src + vec3(v_r * 0.06, 0.0, 0.0), 1.0);
	float du = abs(e.x / e.w * 0.5 + 0.5 - suv.x);
	float tol = v_r * 0.35;
	float seen = 0.0;
	for (int i = 0; i < 5; i++) {
		vec2 o = i == 0 ? vec2(0.0) : vec2(cos(float(i) * 1.5708), sin(float(i) * 1.5708)) * du;
		float front = scene_z(clamp(suv + o, vec2(0.001), vec2(0.999)), INV_PROJECTION_MATRIX) - v_src.z;
		seen += 1.0 - smoothstep(tol, tol + 1.0, front);
	}
	seen *= 0.2;
	if (seen <= 0.001) {
		discard;
	}

	float t = clamp(age / max(life, 1e-3), 0.0, 1.0);
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);

	vec2 dir = r > 1e-4 ? p / r : vec2(1.0, 0.0);
	float rim = fbm(dir * 2.2 + vec2(seed * 7.3, seed * 3.1) + vec2(age * 6.0, -age * 4.0));

	float grow = mix(0.62, 1.0, smoothstep(0.0, 0.22, t)) * mix(1.0, 0.72, smoothstep(0.45, 1.0, t));
	float edge = ball_share * grow * (0.78 + 0.44 * rim);
	float q = r / max(edge, 1e-3);

	float lumps = fbm(p * 3.4 + vec2(seed * 11.0, seed * 5.0) + vec2(0.0, age * 3.0));
	float body = 1.0 - smoothstep(0.62, 1.0, q + (lumps - 0.5) * 0.35);

	float heart = exp(-q * q * 2.4);
	float heat = (1.0 - t) * (0.55 + 0.45 * heart) * (0.8 + 0.4 * lumps);
	vec3 col = mix(col_ember, col_orange, smoothstep(0.05, 0.35, heat));
	col = mix(col, col_yellow, smoothstep(0.3, 0.62, heat));
	col = mix(col, col_white, smoothstep(0.62, 0.92, heat) * (1.0 - smoothstep(white_end * 0.6, white_end, t) * 0.7));

	float going = 1.0 - smoothstep(out_from, 1.0, t + (1.0 - heart) * 0.25);
	float a = body * going;

	float halo = pow(max(1.0 - r, 0.0), 2.4) * exp(-t * 5.0) * halo_hdr;
	ALBEDO = (col * a + halo_col * halo * (1.0 - a)) * strength * seen;
	ALPHA = clamp(a * seen, 0.0, 1.0);
}
