shader_type spatial;



















render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform, fog_disabled;


uniform vec3 col : source_color = vec3(1.35, 1.16, 0.61);

uniform float heat : hint_range(0.0, 1.0) = 1.0;


uniform float quad_k : hint_range(2.0, 12.0) = 4.4;

uniform float tail_w : hint_range(0.0, 1.0) = 0.5;
uniform float taper_to : hint_range(0.05, 1.0) = 0.7;

uniform float fade_to : hint_range(0.0, 1.0) = 0.5;
uniform float head_from : hint_range(0.0, 1.0) = 0.62;

uniform vec3 tail_tint = vec3(1.0, 0.5, 0.32);


uniform float head_white_day : hint_range(0.0, 1.0) = 0.15;
uniform float head_white_night : hint_range(0.0, 1.0) = 0.5;

uniform float halo_k : hint_range(0.2, 2.0) = 0.7;
uniform float halo_day : hint_range(0.0, 2.0) = 0.25;
uniform float halo_night : hint_range(0.0, 2.0) = 0.35;


global uniform float night_k;

varying float v_am;
varying float v_len;
varying float v_w;
varying float v_core;
varying float v_value;


void vertex() {
	vec3 tail = MODEL_MATRIX[3].xyz;
	vec3 streak = MODEL_MATRIX[0].xyz;
	float core = length(MODEL_MATRIX[1].xyz);
	float value = length(MODEL_MATRIX[2].xyz);
	vec3 tv = (VIEW_MATRIX * vec4(tail, 1.0)).xyz;
	vec3 hv = (VIEW_MATRIX * vec4(tail + streak, 1.0)).xyz;
	vec2 along = hv.xy - tv.xy;
	float al = length(along);
	vec2 dir = al > 1e-6 ? along / al : vec2(1.0, 0.0);
	vec2 side = vec2(-dir.y, dir.x);
	float w = core * quad_k;

	float ext = 0.5 * w;
	float t = VERTEX.x;
	vec3 p = mix(tv, hv, t);
	p.xy += dir * (t * 2.0 - 1.0) * ext + side * (VERTEX.y * w);
	VERTEX = p;
	v_am = t * al + (t * 2.0 - 1.0) * ext;
	v_len = max(al, 1e-4);
	v_w = w;
	v_core = core;
	v_value = value;
}


void fragment() {

	float xm = (UV.y - 0.5) * v_w;
	float pm = max(fwidth(xm), 1e-6);
	float a = clamp(v_am / v_len, 0.0, 1.0);

	float half_core = 0.5 * v_core * mix(tail_w, 1.0, smoothstep(0.0, taper_to, a));
	float over = max(v_am - v_len, 0.0) + max(-v_am, 0.0);
	float d = length(vec2(over, xm));
	float solid = 1.0 - smoothstep(half_core - 0.5 * pm, half_core + 0.5 * pm, d);
	float sigma = max(halo_k * v_core, pm);
	float halo = exp(-0.5 * (d / sigma) * (d / sigma));

	float fade = smoothstep(0.0, fade_to, a) * v_value;
	float head = smoothstep(head_from, 1.0, a) * heat;
	float night = clamp((1.0 - night_k) / 0.87, 0.0, 1.0);
	float peak = max(col.r, max(col.g, col.b));
	vec3 tail_col = col * tail_tint;
	vec3 body = mix(tail_col, col, smoothstep(0.0, taper_to, a));
	vec3 hot = mix(col, vec3(peak), mix(head_white_day, head_white_night, night));
	vec3 c = mix(body, hot, head);
	float hide = solid * fade;
	ALBEDO = c * hide + body * halo * (1.0 - hide) * mix(halo_day, halo_night, night) * fade;
	ALPHA = hide;
}
