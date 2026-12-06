shader_type spatial;






















render_mode blend_mix, unshaded, depth_test_disabled, depth_draw_never, cull_disabled,
		shadows_disabled, fog_disabled, ambient_light_disabled;









uniform bool edge_pass = false;

uniform float ink_half_px : hint_range(0.25, 4.0) = 1.0;

uniform float edge_px : hint_range(0.0, 8.0) = 2.4;
uniform float edge_alpha : hint_range(0.0, 1.0) = 0.42;

uniform float edge_dark : hint_range(0.0, 1.0) = 0.86;

uniform float ink_gain : hint_range(0.5, 2.5) = 1.0;

uniform float dot_scale : hint_range(0.5, 2.5) = 1.25;




uniform float dart_gap_px : hint_range(8.0, 90.0) = 34.0;
uniform float dart_len_px : hint_range(2.0, 24.0) = 12.5;
uniform float dart_half_px : hint_range(1.0, 12.0) = 4.4;
uniform float dart_notch_px : hint_range(0.0, 12.0) = 3.8;


uniform float flow_px_s : hint_range(0.0, 120.0) = 28.0;
uniform float rush_px : hint_range(0.0, 400.0) = 160.0;
uniform float rush_s : hint_range(0.05, 2.0) = 0.3;


uniform float grow_s : hint_range(0.01, 1.5) = 0.26;
uniform float fade_px : hint_range(0.0, 120.0) = 46.0;
uniform float end_fade_px : hint_range(0.0, 60.0) = 16.0;






vec3 to_linear(vec3 c) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return c;
#else
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c));
#endif
}




float cover(float d, float s) {
	return clamp(0.5 - d / s, 0.0, 1.0);
}



float halo(float d) {
	float t = clamp(d / max(edge_px, 1e-3), 0.0, 1.0);
	return (1.0 - t) * (1.0 - t);
}



float seg_dist(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	float h = clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0);
	return length(p - a - ab * h);
}





float dart(vec2 q) {
	vec2 f = vec2(q.x, abs(q.y));
	vec2 tip = vec2(0.5 * dart_len_px, 0.0);
	vec2 wing = vec2(-0.5 * dart_len_px, dart_half_px);
	vec2 notch = vec2(-0.5 * dart_len_px + dart_notch_px, 0.0);
	float d = min(seg_dist(f, tip, wing), seg_dist(f, wing, notch));

	vec2 e1 = wing - tip;
	vec2 e2 = notch - wing;
	float s1 = e1.x * (f.y - tip.y) - e1.y * (f.x - tip.x);
	float s2 = e2.x * (f.y - wing.y) - e2.y * (f.x - wing.x);
	bool inside = s1 >= 0.0 && s2 >= 0.0;
	return inside ? -d : d;
}


void fragment() {
	vec2 p = UV;
	vec2 k = UV2;


	float s = max(length(vec2(dFdx(p.x), dFdy(p.x))), 1e-4);
	vec3 ink = to_linear(COLOR.rgb) * ink_gain;
	float a = COLOR.a;
	float cov_ink;
	float cov_edge;
	if (k.x >= 0.0 && k.y >= 0.0) {

		float len = k.x;
		float age = k.y;

		float w = clamp(age / grow_s, 0.0, 1.0);
		float shown = len * (1.0 - (1.0 - w) * (1.0 - w) * (1.0 - w));
		float wipe = clamp((shown - p.x) / 3.0 + 0.5, 0.0, 1.0);
		float fin = smoothstep(0.0, fade_px, p.x);
		float to_end = len - p.x;
		float fout = smoothstep(0.0, end_fade_px, to_end);


		float phase = flow_px_s * TIME + rush_px * (1.0 - exp(-age / rush_s));
		float x = 0.5 * dart_gap_px - mod(to_end + phase, dart_gap_px);
		float d_dart = dart(vec2(x, p.y));
		float vis = fin * fout * wipe;
		cov_ink = cover(d_dart, s) * vis;
		cov_edge = halo(d_dart) * vis;
	} else {
		float d;
		if (k.x >= 0.0) {
			float len = k.x;
			float off = max(max(-p.x, p.x - len), 0.0);
			float half_w = ink_half_px;
			if (k.y <= -2.0) {

				float per = -k.y;
				float lx = p.x - floor(p.x / per) * per;
				off = max(off, min(lx, per - lx));
				half_w = ink_half_px * dot_scale;
			}
			d = length(vec2(off, p.y)) - half_w;
		} else {


			vec2 ab = vec2(-k.x, abs(k.y));
			vec2 q = p / ab;
			float lq = max(length(q), 1e-5);
			vec2 g = q / (ab * lq);
			float e = (lq - 1.0) / max(length(g), 1e-5);
			d = k.y > 0.0 ? abs(e) - ink_half_px : e;
		}
		cov_ink = cover(d, s);
		cov_edge = halo(d);
	}
	if (edge_pass) {
		ALBEDO = ink * (1.0 - edge_dark);
		ALPHA = edge_alpha * cov_edge * a;
	} else {
		ALBEDO = ink;
		ALPHA = cov_ink * a;
	}
}
