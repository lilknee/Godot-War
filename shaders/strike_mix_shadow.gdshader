shader_type spatial;












render_mode blend_mul, cull_disabled, depth_draw_never, depth_test_disabled,
		ambient_light_disabled, specular_disabled, fog_disabled, skip_vertex_transform;

global uniform float veh_clock;


global uniform vec3 canopy_sun;

global uniform float night_k;

#include "res://shaders/muzzle_wind.gdshaderinc"
uniform vec3 drift = vec3(0.0);

uniform sampler2D scene_depth : hint_depth_texture, filter_nearest;


uniform sampler2D shadow_sheet : filter_linear, repeat_disable;
uniform vec2 grid = vec2(32.0, 24.0);
uniform float cell_px = 40.0;
uniform float t_max = 6.0;

uniform vec2 baked_slide = vec2(0.0);
uniform float frames = 32.0;
uniform float times[32];
uniform float clip_s = 2.5;


uniform vec4 rects[72];
uniform vec4 heights[72];



uniform float drops[72];

uniform mat3 bake_basis = mat3(vec3(0.70711, 0.0, -0.70711), vec3(-0.40825, 0.8165, -0.40825),
		vec3(0.57735, 0.57735, 0.57735));


uniform vec3 shade : source_color = vec3(0.552, 0.566, 0.622);
uniform float opacity : hint_range(0.0, 1.0) = 1.0;




uniform float scatter_keep : hint_range(0.05, 1.0) = 0.5;
uniform float night_floor : hint_range(0.0, 1.0) = 0.3;
uniform float fade_out : hint_range(0.01, 2.0) = 0.35;



uniform float shadow_from : hint_range(0.0, 1.0) = 0.22;
uniform float shadow_to : hint_range(0.05, 1.0) = 0.60;


uniform sampler2D frame_box : filter_nearest, repeat_disable;

varying flat vec4 v_cells;
varying flat float v_blend;
varying flat float v_k;
varying flat vec3 v_hit;
varying flat float v_scale;
varying flat vec2 v_ds;
varying flat vec3 v_sun;
varying flat vec4 v_rect;
varying flat vec4 v_h;
varying flat float v_floor;

vec3 to_view(vec3 p) {

	return v_hit + v_scale * (p * bake_basis);
}

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	int ti = int(c.x + 0.5);
	float age = (veh_clock - MODEL_MATRIX[0].z) * MODEL_MATRIX[1].z;
	float u_clip = age / clip_s;
	float reuse = MODEL_MATRIX[2].y;
	float fo = reuse > 0.0 ? 1.0 - smoothstep(reuse, reuse + fade_out, veh_clock) : 1.0;
	float night = mix(night_floor, 1.0, clamp((night_k - 0.13) / 0.87, 0.0, 1.0));
	float whole = 1.0 - clamp(MODEL_MATRIX[2].x, 0.0, 1.0);


	v_k = fo * (1.0 - smoothstep(shadow_from, max(shadow_to, shadow_from + 1e-3), u_clip))
			* opacity * night * whole;
	v_scale = MODEL_MATRIX[2].z;

	v_sun = bake_basis * normalize((VIEW_MATRIX * vec4(canopy_sun, 0.0)).xyz);
	v_ds = v_sun.xz / max(v_sun.y, 0.05) - baked_slide;
	v_cells = vec4(0.0);
	v_blend = 0.0;
	v_hit = vec3(0.0);
	v_rect = vec4(0.0);
	v_h = vec4(0.0);
	v_floor = -1.0;
	VERTEX = vec3(0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	POSITION = vec4(4.0, 4.0, 0.5, 1.0);


	float early = c.z > 50.0 ? 0.0 : -0.1;
	if (age >= early && u_clip <= shadow_to && fo > 0.0 && (int(c.w + 0.5) & 3) == 0 && v_sun.y > 0.05 && v_k > 0.002) {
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
		vec3 carried = muzzle_wind(drift, MODEL_MATRIX[0].z, c.x + c.y * 0.5, veh_clock);
		v_hit = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz + carried, 1.0)).xyz;
		VERTEX = v_hit;
		v_rect = rects[ti];
		v_h = heights[ti];
		v_floor = -drops[ti] / max(v_scale, 1e-3);


		vec4 ba = texelFetch(frame_box, ivec2(i0, ti), 0);
		vec4 bb = texelFetch(frame_box, ivec2(i1, ti), 0);
		vec2 ya = texelFetch(frame_box, ivec2(i0, ti + 72), 0).xy;
		vec2 yb = texelFetch(frame_box, ivec2(i1, ti + 72), 0).xy;
		bool ea = ba.z < ba.x;
		bool eb = bb.z < bb.x;
		vec4 box = ea ? bb : (eb ? ba : vec4(min(ba.xy, bb.xy), max(ba.zw, bb.zw)));
		vec2 yr = ea ? yb : (eb ? ya : vec2(min(ya.x, yb.x), max(ya.y, yb.y)));

		float y0 = clamp(yr.x, v_h.x, v_h.w);
		float y1 = clamp(yr.y, v_h.x, v_h.w);
		vec4 hc = PROJECTION_MATRIX * vec4(v_hit, 1.0);
		if (hc.w > 1e-4 && !(ea && eb)) {



			vec2 pts[16];
			for (int i = 0; i < 16; i++) {
				vec3 p = vec3((i & 1) == 0 ? box.x : box.z, (i & 2) == 0 ? y0 : y1,
						(i & 4) == 0 ? box.y : box.w);
				if ((i & 8) != 0) {
					p -= v_sun * ((p.y - v_floor) / v_sun.y);
				}
				vec4 q = PROJECTION_MATRIX * vec4(to_view(p), 1.0);
				pts[i] = q.xy / max(q.w, 1e-4);
			}
			vec2 slide = (pts[8] + pts[15]) - (pts[0] + pts[7]);
			vec2 u = dot(slide, slide) > 1e-10 ? normalize(slide) : vec2(1.0, 0.0);
			vec2 w = vec2(-u.y, u.x);
			vec2 lo = vec2(1e9);
			vec2 hi = vec2(-1e9);
			for (int i = 0; i < 16; i++) {
				vec2 e = vec2(dot(pts[i], u), dot(pts[i], w));
				lo = min(lo, e);
				hi = max(hi, e);
			}
			vec2 e = mix(lo, hi, UV);
			vec2 ndc = u * e.x + w * e.y;
			POSITION = vec4(ndc * hc.w, hc.z, hc.w);
		}
	}
}

vec2 cell_uv(vec2 uv, vec2 cell) {
	return (cell * cell_px + 1.0 + clamp(uv, 0.0, 1.0) * (cell_px - 2.0)) / (grid * cell_px);
}






float layer(vec3 p, float h, float thick, float lo, float hi, vec4 ch, vec2 size) {
	float above = 1.0 - smoothstep(lo, hi, p.y);
	if (above <= 0.0) {
		return 0.0;
	}
	vec2 uv = (p.xz + v_sun.xz * (max(h - p.y, 0.0) / v_sun.y) - v_rect.xy) / size;


	vec2 cell = v_blend < 0.5 ? v_cells.xy : v_cells.zw;
	vec2 off = v_ds * (thick * 0.6) / size;
	if (dot(off, off) < 0.0016) {
		if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
			return 0.0;
		}
		float q = dot(texture(shadow_sheet, cell_uv(uv, cell)), ch);
		return q * q * above;
	}
	float qa = dot(texture(shadow_sheet, cell_uv(uv - off, cell)), ch);
	float qb = dot(texture(shadow_sheet, cell_uv(uv, cell)), ch);
	float qc = dot(texture(shadow_sheet, cell_uv(uv + off, cell)), ch);
	return (qa * qa * 0.3 + qb * qb * 0.4 + qc * qc * 0.3) * above;
}

void fragment() {
	float d = texture(scene_depth, SCREEN_UV).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 vp = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, d) * 2.0 - 1.0, 1.0);
#else
	vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
#endif
	vec3 view = vp.xyz / vp.w;



	vec3 cr = cross(dFdx(view), dFdy(view));
	float cl = length(cr);
	vec3 n = cl > 1e-10 ? cr / cl : vec3(0.0, 0.0, 1.0);

	vec3 p = bake_basis * ((view - v_hit) / v_scale);
	float k = v_k * smoothstep(v_floor, v_floor * 0.55, p.y);

	if (!(k > 0.0)) {
		discard;
	}

	vec2 size = max(v_rect.zw - v_rect.xy, vec2(1e-3));
	vec3 mid = (v_h.xyz + v_h.yzw) * 0.5;
	vec3 gap = v_h.yzw - v_h.xyz;
	float tau = layer(p, v_h.x, gap.x, v_h.x * 1.5 - v_h.y * 0.5, mid.x, vec4(1.0, 0.0, 0.0, 0.0), size)
			+ layer(p, v_h.y, 0.5 * (gap.x + gap.y), mid.x, mid.y, vec4(0.0, 1.0, 0.0, 0.0), size)
			+ layer(p, v_h.z, 0.5 * (gap.y + gap.z), mid.y, mid.z, vec4(0.0, 0.0, 1.0, 0.0), size)
			+ layer(p, v_h.w, gap.z, mid.z, v_h.w * 1.5 - v_h.z * 0.5, vec4(0.0, 0.0, 0.0, 1.0), size);
	float dust = (1.0 - exp(-tau * t_max * scatter_keep / v_sun.y)) * k;
	if (!(dust >= 0.004)) {
		discard;
	}
	ALBEDO = vec3(dust);
	EMISSION = vec3(1.0);
	METALLIC = 0.0;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;


	LIGHT_VERTEX = view;
	NORMAL = dot(n, view) > 0.0 ? -n : n;
}

void light() {



	vec3 sv = normalize((VIEW_MATRIX * vec4(canopy_sun, 0.0)).xyz);
	if (LIGHT_IS_DIRECTIONAL && dot(LIGHT, sv) > 0.999) {
		float nl = max(dot(NORMAL, LIGHT), 0.0);
		vec3 rho = shade / max(vec3(1.0) - shade, vec3(1e-3));
		vec3 share = nl / max(nl + rho * max(canopy_sun.y, 0.05), vec3(1e-4));
		DIFFUSE_LIGHT -= share * ATTENUATION;
	}
}
