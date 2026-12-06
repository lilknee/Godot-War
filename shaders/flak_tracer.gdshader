shader_type spatial;























render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;



uniform float intensity : hint_range(0.0, 8.0) = 2.2;
uniform float day_intensity : hint_range(0.0, 8.0) = 1.25;

uniform float halo_light : hint_range(0.0, 4.0) = 0.8;
uniform float core_hide : hint_range(0.0, 1.0) = 1.0;




uniform float core_m : hint_range(0.0, 0.5) = 0.07;
uniform float core_min_px : hint_range(0.0, 8.0) = 2.5;
uniform float halo_m : hint_range(0.0, 0.5) = 0.06;
uniform float halo_min_px : hint_range(0.0, 8.0) = 1.6;


uniform float quad_px : hint_range(0.0, 120.0) = 48.0;
uniform float min_len_px : hint_range(0.0, 120.0) = 40.0;
uniform vec3 hot_col : source_color = vec3(1.0, 0.80, 0.46);
uniform vec3 day_hot_col : source_color = vec3(1.0, 0.52, 0.18);
uniform vec3 body_col : source_color = vec3(1.0, 0.38, 0.08);
uniform vec3 tail_col : source_color = vec3(0.95, 0.14, 0.03);


global uniform float night_k;

varying float v_along;
varying float v_value;
varying float v_heat;
varying float v_w;


void vertex() {
	vec3 head = MODEL_MATRIX[3].xyz;
	vec3 streak = MODEL_MATRIX[0].xyz;
	vec3 hv = (VIEW_MATRIX * vec4(head, 1.0)).xyz;
	vec3 tv = (VIEW_MATRIX * vec4(head - streak, 1.0)).xyz;
	float depth = max(-0.5 * (hv.z + tv.z), 0.05);
	bool ortho = PROJECTION_MATRIX[3][3] > 0.5;
	float px = (ortho ? 2.0 : 2.0 * depth) / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);


	float al0 = length(hv.xy - tv.xy);
	float stretch = clamp(min_len_px * px / max(al0, 1e-6), 1.0, 6.0);
	tv = hv - (hv - tv) * stretch;
	vec2 along = hv.xy - tv.xy;
	float al = length(along);
	vec2 side = al > 1e-5 ? vec2(-along.y, along.x) / al : vec2(1.0, 0.0);
	float w = max(INSTANCE_CUSTOM.w, quad_px * px);
	float t = VERTEX.y + 0.5;
	vec3 p = mix(tv, hv, t);
	p.xy += side * (VERTEX.x * w);
	VERTEX = p;
	v_along = t;
	v_value = INSTANCE_CUSTOM.x;
	v_heat = INSTANCE_CUSTOM.y;
	v_w = w;
}


void fragment() {

	float xm = (UV.x - 0.5) * v_w;
	float pm = max(fwidth(xm), 1e-6);

	float half_core = 0.5 * max(core_m, core_min_px * pm);
	float solid = 1.0 - smoothstep(half_core, half_core + pm, abs(xm));
	float sigma = max(halo_m, halo_min_px * pm);
	float halo = exp(-0.5 * (xm / sigma) * (xm / sigma));
	float a = v_along;

	float body = smoothstep(0.0, 0.45, a);
	float head = smoothstep(0.72, 1.0, a);
	float night = clamp((1.0 - night_k) / 0.87, 0.0, 1.0);
	vec3 glow = mix(tail_col, body_col, smoothstep(0.15, 0.8, a));
	vec3 core_col = mix(glow, mix(day_hot_col, hot_col, night), 0.35 + 0.65 * head);
	float k = body * v_value * v_heat;
	float hide = solid * core_hide * k;
	ALBEDO = core_col * hide * mix(day_intensity, intensity, night)
		+ glow * halo * (1.0 - hide) * 0.5 * halo_light * night * k;
	ALPHA = hide;
}
