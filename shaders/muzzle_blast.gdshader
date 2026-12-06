shader_type spatial;
























render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never,
		shadows_disabled, skip_vertex_transform;

global uniform float veh_clock;


#include "res://shaders/style_regrade.gdshaderinc"

#include "res://shaders/muzzle_wind.gdshaderinc"

uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_sheet : filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;
uniform vec2 grid = vec2(16.0, 56.0);
uniform float cell_px = 192.0;
uniform float frames = 56.0;

uniform float times[64];




uniform vec4 takes[64];


uniform vec4 takes_b[64];
uniform float depth_m = 9.0;
uniform float flat_lift = 2.5;
uniform float occlude_dist : hint_range(0.0, 4.0) = 0.6;
uniform float soft_dist : hint_range(0.0, 2.0) = 0.25;

uniform float fade_out : hint_range(0.01, 2.0) = 0.5;


uniform float end_from : hint_range(0.0, 1.0) = 0.85;
uniform float end_to : hint_range(0.05, 1.0) = 1.0;
uniform float brightness : hint_range(0.0, 3.0) = 1.0;



uniform float opacity : hint_range(0.0, 1.0) = 1.0;


uniform vec3 drift = vec3(0.0);

uniform float max_lod : hint_range(0.0, 6.0) = 3.0;






uniform bool per_frame = false;
uniform sampler2D frame_rects : filter_nearest, repeat_disable;






uniform bool flow_on = false;
uniform sampler2D flow_sheet : filter_linear, repeat_disable;
uniform float flow_m = 1.0;

varying flat vec4 v_cells;
varying flat vec3 v_ra;
varying flat vec3 v_rb;
varying vec2 v_pos;
varying float v_blend;
varying flat float v_alpha;
varying flat float v_hit_z;
varying flat float v_scale;
varying flat float v_bright;
varying flat float v_depth;



uniform bool use_tint = false;
varying flat vec3 v_tint;










float test_depth(vec3 frag, float z, mat4 proj) {
	z = min(z, -0.05);
	vec3 v = proj[3][3] > 0.5 ? vec3(frag.xy, z) : frag * (z / min(frag.z, -1e-4));
	vec4 clip = proj * vec4(v, 1.0);
	return clip.z / clip.w;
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


	vec2 local = vec2(UV.x - tk.x, tk.y - UV.y) * tk.z;
	v_ra = vec3(0.0);
	v_rb = vec3(0.0);
	if (per_frame) {
		vec3 ra = texelFetch(frame_rects, ivec2(i0, ti), 0).xyz;
		vec3 rb = texelFetch(frame_rects, ivec2(i1, ti), 0).xyz;
		vec2 lo = min(vec2(-ra.x, ra.y - 1.0) * ra.z, vec2(-rb.x, rb.y - 1.0) * rb.z);
		vec2 hi = max(vec2(1.0 - ra.x, ra.y) * ra.z, vec2(1.0 - rb.x, rb.y) * rb.z);
		local = vec2(mix(lo.x, hi.x, UV.x), mix(hi.y, lo.y, UV.y));
		v_ra = ra;
		v_rb = rb;
	}
	v_pos = local;
	vec2 off = rs * local;
	VERTEX = at_view + vec3(off, 0.0);
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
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
	v_tint = use_tint ? COLOR.rgb : vec3(1.0);
	if (age < -0.1 || u_clip > end_to || fo <= 0.0) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}

void fragment() {
	vec4 col;
	vec2 uva;
	vec2 uvb;
	float wa = 1.0 - v_blend;
	float wb = v_blend;
	if (per_frame) {

		vec2 pa_m = v_pos;
		vec2 pb_m = v_pos;
		if (flow_on) {
			vec2 u0 = vec2(v_pos.x / v_ra.z + v_ra.x, v_ra.y - v_pos.y / v_ra.z);
			vec2 fl = (textureLod(flow_sheet, (v_cells.xy + clamp(u0, 0.0, 1.0)) / grid, 0.0).rg * 2.0 - 1.0) * flow_m;
			pa_m = v_pos - v_blend * fl;
			pb_m = v_pos + (1.0 - v_blend) * fl;
		}
		vec2 ua = vec2(pa_m.x / v_ra.z + v_ra.x, v_ra.y - pa_m.y / v_ra.z);
		vec2 ub = vec2(pb_m.x / v_rb.z + v_rb.x, v_rb.y - pb_m.y / v_rb.z);
		float in_a = step(0.0, min(ua.x, ua.y)) * step(max(ua.x, ua.y), 1.0);
		float in_b = step(0.0, min(ub.x, ub.y)) * step(max(ub.x, ub.y), 1.0);
		vec2 pa = ua * cell_px;
		vec2 pb = ub * cell_px;
		float lod_a = clamp(log2(max(max(length(dFdx(pa)), length(dFdy(pa))), 1e-6)), 0.0, max_lod);
		float lod_b = clamp(log2(max(max(length(dFdx(pb)), length(dFdy(pb))), 1e-6)), 0.0, max_lod);
		uva = (v_cells.xy + clamp(ua, 0.0, 1.0)) / grid;
		uvb = (v_cells.zw + clamp(ub, 0.0, 1.0)) / grid;
		wa *= in_a;
		wb *= in_b;
		col = textureLod(sheet, uva, lod_a) * wa + textureLod(sheet, uvb, lod_b) * wb;
	} else {
		vec2 px = UV * cell_px;
		float lod = clamp(log2(max(max(length(dFdx(px)), length(dFdy(px))), 1e-6)), 0.0, max_lod);
		uva = (v_cells.xy + UV) / grid;
		uvb = (v_cells.zw + UV) / grid;
		col = mix(textureLod(sheet, uva, lod), textureLod(sheet, uvb, lod), v_blend);
	}

	float smoke_z;
	if (v_depth > 0.5) {
		float qa = textureLod(depth_sheet, uva, 0.0).r;
		float qb = textureLod(depth_sheet, uvb, 0.0).r;
		float q = per_frame ? (wa * qa + wb * qb) / max(wa + wb, 1e-4) : mix(qa, qb, v_blend);
		smoke_z = v_hit_z - (q * 2.0 - 1.0) * depth_m * v_scale;
	} else {
		smoke_z = v_hit_z + flat_lift * v_scale;
	}
	float d = texture(scene_depth, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;
	float gap = -view.z + smoke_z;
	float seen = smoothstep(-occlude_dist, soft_dist, gap);
	DEPTH = test_depth(VERTEX, smoke_z + occlude_dist, PROJECTION_MATRIX);

	float k = v_alpha * seen * opacity;
	col.rgb = style_regrade(col.rgb, col.a, regrade);
	ALBEDO = col.rgb * v_tint * (v_bright * brightness * k);
	ALPHA = clamp(col.a * k, 0.0, 1.0);
}
