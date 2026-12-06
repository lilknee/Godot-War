shader_type spatial;














render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never,
		shadows_disabled, skip_vertex_transform;

uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_sheet : filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;
uniform vec2 grid = vec2(12.0, 44.0);
uniform float cell_px = 384.0;
uniform float frames = 132.0;

uniform float times[256];


uniform vec4 takes[8];
uniform float depth_m = 8.0;
uniform float flat_lift = 2.0;
uniform float occlude_dist : hint_range(0.0, 4.0) = 0.6;
uniform float soft_dist : hint_range(0.0, 2.0) = 0.25;
uniform float brightness : hint_range(0.0, 3.0) = 1.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float max_lod : hint_range(0.0, 6.0) = 3.0;
uniform bool flow_on = false;
uniform sampler2D flow_sheet : filter_linear, repeat_disable;
uniform float flow_m = 1.0;

varying flat vec4 v_cells;
varying float v_blend;
varying flat float v_weight;
varying flat float v_hit_z;
varying flat float v_depth;
varying flat float v_cell_m;

float test_depth(vec3 frag, float z, mat4 proj) {
	z = min(z, -0.05);
	vec3 v = proj[3][3] > 0.5 ? vec3(frag.xy, z) : frag * (z / min(frag.z, -1e-4));
	vec4 clip = proj * vec4(v, 1.0);
	return clip.z / clip.w;
}

void vertex() {

	vec4 c = INSTANCE_CUSTOM;
	int ti = int(c.y + 0.5);
	vec4 tk = takes[ti];
	vec3 at_view = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	float s = length(MODEL_MATRIX[0].xyz);
	vec2 off = vec2(UV.x - tk.x, tk.y - UV.y) * tk.z * s;
	VERTEX = at_view + vec3(off, 0.0);
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);

	float t = max(c.x, 0.0);
	int n = int(frames);
	int i0 = 0;
	for (int k = 1; k < 256; k++) {
		if (k < n && t >= times[k]) {
			i0 = k;
		}
	}
	int i1 = min(i0 + 1, n - 1);
	float span = max(times[i1] - times[i0], 1e-4);
	v_blend = (i1 == i0 || t < times[0]) ? 0.0 : clamp((t - times[i0]) / span, 0.0, 1.0);
	float base = float(ti) * frames;
	float a = base + float(i0);
	float b = base + float(i1);
	v_cells = vec4(mod(a, grid.x), floor(a / grid.x), mod(b, grid.x), floor(b / grid.x));
	v_weight = c.z;
	v_hit_z = at_view.z;
	v_depth = tk.w;
	v_cell_m = max(tk.z, 1e-3);
	if (c.z <= 0.001) {
		POSITION = vec4(4.0, 4.0, 0.5, 1.0);
	}
}

void fragment() {
	vec2 px = UV * cell_px;
	float lod = clamp(log2(max(max(length(dFdx(px)), length(dFdy(px))), 1e-6)), 0.0, max_lod);
	vec2 ua = UV;
	vec2 ub = UV;
	if (flow_on && v_blend > 0.0) {

		vec2 fl = (textureLod(flow_sheet, (v_cells.xy + UV) / grid, 0.0).rg * 2.0 - 1.0) * flow_m;
		vec2 du = vec2(fl.x, -fl.y) / v_cell_m;
		ua = UV - v_blend * du;
		ub = UV + (1.0 - v_blend) * du;
	}
	float in_a = step(0.0, min(ua.x, ua.y)) * step(max(ua.x, ua.y), 1.0);
	float in_b = step(0.0, min(ub.x, ub.y)) * step(max(ub.x, ub.y), 1.0);
	vec2 uva = (v_cells.xy + clamp(ua, 0.0, 1.0)) / grid;
	vec2 uvb = (v_cells.zw + clamp(ub, 0.0, 1.0)) / grid;
	vec4 col = textureLod(sheet, uva, lod) * ((1.0 - v_blend) * in_a) + textureLod(sheet, uvb, lod) * (v_blend * in_b);
	float smoke_z;
	if (v_depth > 0.5) {
		float q = mix(textureLod(depth_sheet, uva, 0.0).r, textureLod(depth_sheet, uvb, 0.0).r, v_blend);
		smoke_z = v_hit_z - (q * 2.0 - 1.0) * depth_m;
	} else {
		smoke_z = v_hit_z + flat_lift;
	}
	float d = texture(scene_depth, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;
	float gap = -view.z + smoke_z;
	float seen = smoothstep(-occlude_dist, soft_dist, gap);
	DEPTH = test_depth(VERTEX, smoke_z + occlude_dist, PROJECTION_MATRIX);
	float k = v_weight * seen * opacity;
	ALBEDO = col.rgb * (brightness * k);
	ALPHA = clamp(col.a * k, 0.0, 1.0);
}
