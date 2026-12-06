shader_type spatial;















render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never,
		shadows_disabled, skip_vertex_transform;

#include "res://shaders/style_regrade.gdshaderinc"

uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_sheet : filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;
uniform vec2 grid = vec2(12.0, 4.0);
uniform float cell_px = 384.0;
uniform float frames = 48.0;

uniform float times[48];


uniform vec2 anchor = vec2(0.625, 0.570);
uniform float cell_m = 58.0;
uniform bool has_depth = true;
uniform float depth_m = 18.0;


uniform float occlude_dist = 0.8;
uniform float soft_dist = 1.6;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float brightness : hint_range(0.0, 3.0) = 1.0;
uniform float max_lod : hint_range(0.0, 6.0) = 4.0;

varying flat vec4 v_cells;
varying float v_blend;
varying flat float v_alpha;
varying flat float v_hit_z;
varying flat float v_scale;
varying flat float v_tone;

float test_depth(vec3 frag, float z, mat4 proj) {
	z = min(z, -0.05);
	vec3 v = proj[3][3] > 0.5 ? vec3(frag.xy, z) : frag * (z / min(frag.z, -1e-4));
	vec4 clip = proj * vec4(v, 1.0);
	return clip.z / clip.w;
}

void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	vec4 c = INSTANCE_CUSTOM;
	vec3 hit_view = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;


	bool flip = c.w < 0.0;
	float ax = flip ? 1.0 - anchor.x : anchor.x;
	vec2 off = vec2(UV.x - ax, anchor.y - UV.y) * cell_m * s;
	VERTEX = hit_view + vec3(off, 0.0);
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	if (flip) {
		UV.x = 1.0 - UV.x;
	}
	float t = max(c.y, 0.0);
	int i0 = 0;
	for (int k = 1; k < 48; k++) {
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
	v_cells = vec4(mod(float(i0), grid.x), floor(float(i0) / grid.x),
			mod(float(i1), grid.x), floor(float(i1) / grid.x));
	v_alpha = COLOR.a * opacity;
	v_hit_z = hit_view.z;
	v_scale = s;
	v_tone = c.z;
	if (s <= 1e-4 || c.y < 0.0 || v_alpha <= 0.0) {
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
	float smoke_z = v_hit_z;
	if (has_depth) {
		float q = mix(textureLod(depth_sheet, uva, 0.0).r, textureLod(depth_sheet, uvb, 0.0).r, v_blend);
		smoke_z = v_hit_z - (q * 2.0 - 1.0) * depth_m * v_scale;
	}
	float d = texture(scene_depth, SCREEN_UV).x;
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	view.xyz /= view.w;
	float gap = -view.z + smoke_z;
	float seen = smoothstep(-occlude_dist * v_scale, soft_dist * v_scale, gap);
	DEPTH = test_depth(VERTEX, smoke_z + occlude_dist * v_scale, PROJECTION_MATRIX);

	float k = v_alpha * seen;
	col.rgb = style_regrade(col.rgb, col.a, regrade);
	ALBEDO = col.rgb * (brightness * v_tone * k);
	ALPHA = clamp(col.a * k, 0.0, 1.0);
}
