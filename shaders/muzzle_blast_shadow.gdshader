shader_type spatial;

















render_mode blend_mul, unshaded, cull_front, depth_draw_never, depth_test_disabled,
		shadows_disabled, fog_disabled;

global uniform float veh_clock;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform sampler2D shadow_sheet : filter_linear, repeat_disable;
uniform vec2 grid = vec2(16.0, 48.0);
uniform float frames = 48.0;
uniform float times[64];

uniform vec4 takes[32];
uniform vec3 shade : source_color = vec3(0.55, 0.58, 0.66);
uniform float opacity : hint_range(0.0, 1.0) = 0.85;
uniform float fade_out : hint_range(0.01, 2.0) = 0.5;
uniform float end_from : hint_range(0.0, 1.0) = 0.85;
uniform float end_to : hint_range(0.05, 1.0) = 1.0;


uniform vec3 drift = vec3(0.0);
#include "res://shaders/muzzle_wind.gdshaderinc"

varying flat vec4 v_cells;
varying float v_blend;
varying flat float v_alpha;
varying flat vec3 v_origin;
varying flat vec3 v_ax;
varying flat vec3 v_ay;
varying flat vec3 v_az;

void vertex() {


	POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(VERTEX, 1.0));
	vec4 c = INSTANCE_CUSTOM;
	int ti = int(c.y);
	float age = (veh_clock - c.x) * c.z;
	float t = max(age, 0.0);
	int i0 = 0;
	for (int k = 1; k < 64; k++) {
		if (float(k) < frames && t >= times[k]) {
			i0 = k;
		}
	}
	int i1 = min(i0 + 1, int(frames) - 1);
	float span = max(times[i1] - times[i0], 1e-4);
	v_blend = i1 == i0 || t < times[0] ? 0.0 : clamp((t - times[i0]) / span, 0.0, 1.0);
	float base = float(ti) * frames;
	float a = base + float(i0);
	float b = base + float(i1);
	v_cells = vec4(mod(a, grid.x), floor(a / grid.x), mod(b, grid.x), floor(b / grid.x));
	float fo = c.w > 0.0 ? 1.0 - smoothstep(c.w, c.w + fade_out, veh_clock) : 1.0;
	float u_clip = age / max(takes[ti].w, 1e-3);
	v_alpha = fo * (1.0 - smoothstep(end_from, max(end_to, end_from + 1e-3), u_clip));


	v_origin = MODEL_MATRIX[3].xyz + muzzle_wind(drift, c.x, c.y, veh_clock);
	v_ax = MODEL_MATRIX[0].xyz / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 1e-6);
	v_ay = MODEL_MATRIX[1].xyz / max(dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), 1e-6);
	v_az = MODEL_MATRIX[2].xyz / max(dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz), 1e-6);
	if (age < -0.1 || u_clip > end_to || fo <= 0.0) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}

vec2 cell_uv(vec2 uv, vec2 cell) {
	return (clamp(uv, vec2(0.004), vec2(0.996)) + cell) / grid;
}

void fragment() {
	float d = texture(depth_tex, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;
	vec3 w = (INV_VIEW_MATRIX * vec4(view.xyz, 1.0)).xyz;
	vec3 r = w - v_origin;
	vec3 l = vec3(dot(r, v_ax), dot(r, v_ay), dot(r, v_az));
	if (abs(l.x) > 0.5 || abs(l.y) > 0.5 || abs(l.z) > 0.5) {
		discard;
	}

	vec2 uv = vec2(l.x + 0.5, l.z + 0.5);
	float s = mix(texture(shadow_sheet, cell_uv(uv, v_cells.xy)).r,
			texture(shadow_sheet, cell_uv(uv, v_cells.zw)).r, v_blend);
	vec2 edge = min(uv, 1.0 - uv);
	float feather = smoothstep(0.0, 0.04, min(edge.x, edge.y));
	float k = clamp(s * opacity * v_alpha * feather, 0.0, 1.0);
	if (k < 0.002) {
		discard;
	}
	ALBEDO = mix(vec3(1.0), shade, k);
}
