shader_type spatial;














render_mode blend_mul, unshaded, cull_front, depth_draw_never, depth_test_disabled,
		shadows_disabled, fog_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform vec3 centre = vec3(0.0);



uniform vec4 pose = vec4(1.0, 0.0, 1.0, 1.0);

uniform float sun_stop = 0.55;
uniform vec3 sun_toward = vec3(0.3, 0.8, 0.2);


uniform vec3 shade : source_color = vec3(0.24, 0.2, 0.19);
uniform float strength = 0.6;





float chord(vec3 o, vec3 l, float r) {
	float a = dot(l, l);
	float b = dot(o, l);
	float h = b * b - a * (dot(o, o) - r * r);
	if (h <= 0.0) {
		return 0.0;
	}
	h = sqrt(h);
	return max((-b + h) / a, 0.0) - max((-b - h) / a, 0.0);
}


void fragment() {
	float d = textureLod(depth_tex, SCREEN_UV, 0.0).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 view = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, d) * 2.0 - 1.0, 1.0);
#else
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
#endif
	view.xyz /= view.w;
	vec3 w = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	float front = pose.x;
	float hollow_r = pose.y;
	float density = pose.z;
	vec3 o = w - centre;
	vec3 l = normalize(sun_toward);


	if (o.y < 0.0 && l.y > 1e-3) {
		o += l * (-o.y / l.y);
	}
	float ik = 1.0 / max(pose.w, 0.2);
	vec3 os = vec3(o.x, o.y * ik, o.z);
	vec3 ls = vec3(l.x, l.y * ik, l.z);
	float path = chord(os, ls, front) - (hollow_r > 0.0 ? chord(os, ls, hollow_r) : 0.0);
	float a = (1.0 - exp(-density * max(path, 0.0) * sun_stop)) * strength;
	if (a < 0.004) {
		discard;
	}
	ALBEDO = mix(vec3(1.0), shade, clamp(a, 0.0, 1.0));
}
