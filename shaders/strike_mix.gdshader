shader_type spatial;






























render_mode blend_premul_alpha, unshaded, cull_disabled, depth_draw_never,
		shadows_disabled, skip_vertex_transform;

global uniform float veh_clock;
#include "res://shaders/muzzle_wind.gdshaderinc"

uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_sheet : filter_linear, repeat_disable;
uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;
uniform vec2 grid = vec2(39.0, 1.0);
uniform float cell_px = 208.0;
uniform float frames = 32.0;

uniform float times[32];


uniform vec4 takes[72];
uniform float clip_s = 2.5;
uniform float depth_m = 1.6;
uniform float occlude_dist : hint_range(0.0, 2.0) = 0.25;
uniform float soft_dist : hint_range(0.0, 1.0) = 0.06;
uniform float fade_out : hint_range(0.01, 2.0) = 0.35;

uniform float end_from : hint_range(0.0, 1.0) = 0.62;
uniform float end_to : hint_range(0.05, 1.0) = 0.96;

uniform float dim : hint_range(0.0, 2.0) = 1.0;
uniform float brightness : hint_range(0.0, 3.0) = 1.0;

uniform vec3 shade_tint = vec3(0.60, 0.64, 0.72);


uniform vec3 hour_sun = vec3(1.0);
uniform vec3 hour_shade = vec3(1.0);

uniform vec3 drift = vec3(0.0);
uniform float max_lod : hint_range(0.0, 6.0) = 3.0;

uniform float relief : hint_range(0.0, 1.0) = 1.0;

varying flat vec4 v_cells;
varying flat float v_blend;
varying flat float v_alpha;
varying flat vec3 v_tint;


const float TILT_C = 0.81649658;
const float TILT_S = 0.57735027;

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	int ti = int(c.x + 0.5);
	vec4 tk = takes[ti];
	float birth = MODEL_MATRIX[0].z;
	float rate = MODEL_MATRIX[1].z;
	float reuse = MODEL_MATRIX[2].y;
	float scale = MODEL_MATRIX[2].z;
	float age = (veh_clock - birth) * rate;
	float u_clip = age / clip_s;
	float fo = reuse > 0.0 ? 1.0 - smoothstep(reuse, reuse + fade_out, veh_clock) : 1.0;
	bool frag = c.z > 50.0;
	float drop = frag ? c.z - 100.0 : c.z;
	int lit = int(c.w + 0.5);
	bool still = (lit & 2) != 0;


	float early = frag ? 0.0 : -0.1;
	v_blend = 0.0;
	v_cells = vec4(0.0);
	v_alpha = 0.0;
	v_tint = vec3(0.0);
	VERTEX = vec3(0.0);
	POSITION = vec4(4.0, 4.0, 0.5, 1.0);

	if (age >= early && u_clip <= end_to && fo > 0.0) {
		float t = max(age, 0.0);
		int i0 = 0;
		for (int k = 1; k < 32; k++) {
			if (t >= times[k]) {
				i0 = k;
			}
		}
		int i1 = min(i0 + 1, int(frames) - 1);
		float span = max(times[i1] - times[i0], 1e-4);
		v_blend = i1 == i0 ? 0.0 : clamp((t - times[i0]) / span, 0.0, 1.0);
		float base = float(ti) * frames;
		float a = base + float(i0);
		float b = base + float(i1);
		v_cells = vec4(mod(a, grid.x), floor(a / grid.x), mod(b, grid.x), floor(b / grid.x));
		v_alpha = fo * (1.0 - smoothstep(end_from, max(end_to, end_from + 1e-3), u_clip));
		v_tint = mix(vec3(1.0), COLOR.rgb, tk.w) * ((lit & 1) != 0 ? shade_tint : vec3(1.0)) * (lit != 0 ? hour_shade : hour_sun) * c.y;
		vec3 hit = MODEL_MATRIX[3].xyz;
		mat2 rs = mat2(MODEL_MATRIX[0].xy, MODEL_MATRIX[1].xy);
		vec2 off = rs * (vec2(UV.x - tk.x, tk.y - UV.y) * tk.z);
		vec3 carried = still ? vec3(0.0) : muzzle_wind(drift, birth, c.x + c.y * 0.5, veh_clock);
		if (relief > 0.5) {

			vec3 right = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
			vec3 near_dir = vec3(-right.z, 0.0, right.x);
			vec3 up0 = vec3(0.0, TILT_C, 0.0) - near_dir * TILT_S;
			vec3 back0 = near_dir * TILT_C + vec3(0.0, TILT_S, 0.0);
			vec2 cuv = clamp(UV, vec2(0.006), vec2(0.994));
			float q = mix(textureLod(depth_sheet, (v_cells.xy + cuv) / grid, 0.0).r,
					textureLod(depth_sheet, (v_cells.zw + cuv) / grid, 0.0).r, v_blend);
			vec3 p = right * off.x + up0 * off.y - back0 * ((q * 2.0 - 1.0) * depth_m * scale);


			float ang = COLOR.a * 6.2831853;
			vec3 face = COLOR.a > 1.5 ? vec3(0.0, 1.0, 0.0) : vec3(cos(ang), 0.0, sin(ang));
			float bf = dot(back0, face);
			p += back0 * (max(0.02 - dot(p, face), 0.0) / (bf < 0.0 ? min(bf, -0.25) : max(bf, 0.25)));
			p += back0 * (max(0.02 - drop - p.y, 0.0) / TILT_S);
			VERTEX = (VIEW_MATRIX * vec4(hit + carried + p, 1.0)).xyz;
		} else {
			VERTEX = (VIEW_MATRIX * vec4(hit + carried, 1.0)).xyz + vec3(off, 0.0);
		}

		vec3 v = VERTEX;
		if (PROJECTION_MATRIX[3][3] > 0.5) {
			v.z += occlude_dist;
		} else {
			v *= max(1.0 - occlude_dist / max(-v.z, 0.3), 0.1);
		}
		POSITION = PROJECTION_MATRIX * vec4(v, 1.0);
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
	float d = texture(scene_depth, SCREEN_UV).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 view = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, d) * 2.0 - 1.0, 1.0);
#else
	vec4 view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
#endif
	view.xyz /= view.w;
	float gap = -view.z + VERTEX.z;
	float seen = smoothstep(-occlude_dist, soft_dist, gap);
	float k = v_alpha * seen;
	ALBEDO = col.rgb * v_tint * (brightness * dim * k);
	ALPHA = clamp(col.a * k, 0.0, 1.0);
}
