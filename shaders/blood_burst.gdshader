shader_type spatial;























render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never,
		shadows_disabled, skip_vertex_transform;

global uniform float veh_clock;

global uniform float night_k;

#include "res://shaders/style_regrade.gdshaderinc"


#include "res://shaders/muzzle_wind.gdshaderinc"

uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_sheet : filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;
uniform vec2 grid = vec2(16.0, 28.0);
uniform float cell_px = 128.0;
uniform float frames = 28.0;

uniform float times[64];


uniform vec4 takes[64];

uniform vec4 takes_b[64];
uniform float depth_m = 1.5;
uniform float flat_lift = 0.3;
uniform float occlude_dist : hint_range(0.0, 2.0) = 0.12;
uniform float soft_dist : hint_range(0.0, 1.0) = 0.06;
uniform float fade_out : hint_range(0.01, 2.0) = 0.3;
uniform float end_from : hint_range(0.0, 1.0) = 0.72;
uniform float end_to : hint_range(0.05, 1.0) = 1.0;
uniform float brightness : hint_range(0.0, 3.0) = 1.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;

uniform vec3 drift = vec3(0.0);
uniform float max_lod : hint_range(0.0, 6.0) = 2.0;
uniform bool use_tint = false;

varying flat vec4 v_cells;
varying float v_blend;
varying flat float v_alpha;
varying flat float v_hit_z;
varying flat float v_scale;
varying flat float v_bright;
varying flat float v_depth;

varying flat vec4 v_tint;



float test_depth(vec3 frag, float z, mat4 proj) {
	z = min(z, -0.05);
	vec3 v = proj[3][3] > 0.5 ? vec3(frag.xy, z) : frag * (z / min(frag.z, -1e-4));
	vec4 clip = proj * vec4(v, 1.0);
	float ndc = clip.z / clip.w;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	return ndc * 0.5 + 0.5;
#else
	return ndc;
#endif
}

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	int ti = int(c.y);
	vec4 tk = takes[ti];
	float age = (veh_clock - c.x) * c.z;
	float s = length(MODEL_MATRIX[0].xyz);
	mat2 rs = mat2(MODEL_MATRIX[0].xy, MODEL_MATRIX[1].xy);

	bool live = age >= -0.1 && age <= tk.w * end_to;
	vec3 carried = live ? muzzle_wind(drift, c.x, c.y, veh_clock) : vec3(0.0);
	vec3 at_view = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz + carried, 1.0)).xyz;
	vec2 off = rs * (vec2(UV.x - tk.x, tk.y - UV.y) * tk.z);
	VERTEX = at_view + vec3(off, 0.0);
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);

	float t = max(age, 0.0);
	int i0 = 0;
	for (int k = 1; k < 64; k++) {
		if (float(k) < frames && t >= times[k]) {
			i0 = k;
		}
	}
	int i1 = min(i0 + 1, int(frames) - 1);
	float span = max(times[i1] - times[i0], 1e-4);
	v_blend = i1 == i0 ? 0.0 : clamp((t - times[i0]) / span, 0.0, 1.0);
	if (t < times[0]) {
		v_blend = 0.0;
	}
	float base = float(ti) * frames;
	float a = base + float(i0);
	float b = base + float(i1);
	v_cells = vec4(mod(a, grid.x), floor(a / grid.x), mod(b, grid.x), floor(b / grid.x));

	float fo = c.w > 0.0 ? 1.0 - smoothstep(c.w, c.w + fade_out, veh_clock) : 1.0;
	float u_clip = age / max(tk.w, 1e-3);
	v_alpha = fo * (1.0 - smoothstep(end_from, max(end_to, end_from + 1e-3), u_clip));
	v_hit_z = at_view.z;
	v_scale = s;
	v_bright = fract(c.y) * 2.0;
	v_depth = takes_b[ti].x;
	v_tint = use_tint ? COLOR : vec4(1.0);
	if (age < -0.1 || u_clip > end_to || fo <= 0.0) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}

void fragment() {
	vec2 px = UV * cell_px;
	float lod = clamp(log2(max(max(length(dFdx(px)), length(dFdy(px))), 1e-6)), 0.0, max_lod);
	vec2 uva = (v_cells.xy + UV) / grid;
	vec2 uvb = (v_cells.zw + UV) / grid;
	vec4 col = mix(textureLod(sheet, uva, lod), textureLod(sheet, uvb, lod), v_blend);

	if (col.a < 0.003) {
		discard;
	}

	float smoke_z;
	if (v_depth > 0.5) {
		float q = mix(textureLod(depth_sheet, uva, 0.0).r, textureLod(depth_sheet, uvb, 0.0).r, v_blend);
		smoke_z = v_hit_z - (q * 2.0 - 1.0) * depth_m * v_scale;
	} else {
		smoke_z = v_hit_z + flat_lift * v_scale;
	}
	float d = texture(scene_depth, SCREEN_UV).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 view = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, d) * 2.0 - 1.0, 1.0);
#else
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
#endif
	view.xyz /= view.w;
	float gap = -view.z + smoke_z;
	float seen = smoothstep(-occlude_dist, soft_dist, gap);
	DEPTH = test_depth(VERTEX, smoke_z + occlude_dist, PROJECTION_MATRIX);

	float k = v_alpha * seen * opacity * v_tint.a;
	col.rgb = style_regrade(col.rgb, col.a, regrade);
	ALBEDO = col.rgb * v_tint.rgb * (v_bright * brightness * k * night_k);
	ALPHA = clamp(col.a * k, 0.0, 1.0);
}
