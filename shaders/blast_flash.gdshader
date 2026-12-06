shader_type spatial;
















render_mode blend_add, unshaded, depth_test_disabled, depth_draw_never, cull_disabled,
		shadows_disabled, fog_disabled, skip_vertex_transform;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

instance uniform float age = 10.0;
instance uniform float strength = 1.0;
instance uniform float seed = 0.0;

uniform float core_share = 0.18;

uniform float core_hdr = 24.0;
uniform float halo_hdr = 3.0;
uniform float core_tau = 0.028;
uniform float halo_tau = 0.09;
uniform vec3 core_color : source_color = vec3(1.0, 0.93, 0.76);
uniform vec3 halo_color : source_color = vec3(1.0, 0.56, 0.22);

varying vec3 v_src;
varying float v_r;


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
	vec4 e = PROJECTION_MATRIX * vec4(v_src + vec3(v_r * 0.05, 0.0, 0.0), 1.0);
	float du = abs(e.x / e.w * 0.5 + 0.5 - suv.x);



	float tol = v_r * 0.18;
	float seen = 0.0;
	for (int i = 0; i < 5; i++) {
		vec2 o = i == 0 ? vec2(0.0) : vec2(cos(float(i) * 1.5708), sin(float(i) * 1.5708)) * du;

		float front = scene_z(clamp(suv + o, vec2(0.001), vec2(0.999)), INV_PROJECTION_MATRIX) - v_src.z;
		seen += 1.0 - smoothstep(tol, tol + 1.2, front);
	}
	seen *= 0.2;
	if (seen <= 0.001) {
		discard;
	}


	vec2 p = UV * 2.0 - 1.0;
	float ang = atan(p.y, p.x);
	float lop = 1.0 + 0.08 * sin(ang * 3.0 + seed) + 0.05 * sin(ang * 5.0 - seed * 1.7);
	float q = length(p) * lop;
	float grow = mix(0.75, 1.0, smoothstep(0.0, 0.05, age));
	float core = exp(-pow(q / (core_share * grow), 2.0) * 2.0);



	float qh = q / grow;
	float halo = pow(max(1.0 - qh * qh, 0.0), 3.0) * (0.5 + 0.5 * exp(-qh * 5.0));
	float t_core = exp(-max(age, 0.0) / core_tau);
	float t_halo = exp(-max(age, 0.0) / halo_tau);
	vec3 col = core_color * core * core_hdr * t_core + halo_color * halo * halo_hdr * t_halo;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY


	col *= 0.4;
#endif
	ALBEDO = col * strength * seen;
	ALPHA = 1.0;
}
