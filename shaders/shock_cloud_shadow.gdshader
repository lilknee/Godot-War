shader_type spatial;













render_mode blend_mul, unshaded, cull_front, depth_draw_never, depth_test_disabled,
		shadows_disabled, fog_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

uniform vec3 sun_toward = vec3(-0.35, 1.0, -0.25);

uniform vec3 shade : source_color = vec3(0.36, 0.38, 0.46);
uniform float strength = 1.0;

#include "res://shaders/shock_cloud.gdshaderinc"



float seg_tau(vec3 o, vec3 l, vec2 seg, float jitter) {
	float len = seg.y - seg.x;
	if (len <= 0.0) {
		return 0.0;
	}
	int steps = int(clamp(ceil(len / max(0.8, front * 0.045)), 3.0, 12.0));
	float ds = len / float(steps);
	float tau = 0.0;
	for (int i = 0; i < steps; i++) {
		vec3 dir;
		float fl;
		tau += shell_density(o + l * (seg.x + (float(i) + jitter) * ds), dir, fl) * ds;
	}
	return tau;
}


void fragment() {
	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;
	vec3 w = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	vec3 o = w - centre;
	vec3 l = normalize(sun_toward);

	float rmax = front * (1.0 + lobes) + edge;
	float b = dot(o, l);
	float c = dot(o, o) - rmax * rmax;
	float h = b * b - c;
	if (h <= 0.0) {
		discard;
	}
	h = sqrt(h);
	float s0 = max(-b - h, 0.0);
	float s1 = -b + h;


	if (surge > 0.5 && l.y > 1e-3) {
		s1 = min(s1, (surge_h * 5.0 - o.y) / l.y);
	}
	if (s1 <= s0) {
		discard;
	}

	vec2 seg_a = vec2(s0, s1);
	vec2 seg_b = vec2(0.0);
	float rin = max(front * (1.0 - lobes) - width * 4.5, 0.0);
	float hi = b * b - (dot(o, o) - rin * rin);
	if (hi > 0.0 && rin > 0.0) {
		hi = sqrt(hi);
		float e0 = -b - hi;
		float e1 = -b + hi;
		if (e1 > s0) {
			seg_a = vec2(s0, max(e0, s0));
			seg_b = vec2(max(e1, s0), s1);
		}
	}
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float tau = seg_tau(o, l, seg_a, jitter) + seg_tau(o, l, seg_b, jitter);
	float a = clamp((1.0 - exp(-tau)) * strength, 0.0, 1.0);
	if (a < 0.004) {
		discard;
	}
	ALBEDO = mix(vec3(1.0), shade, a);
}
